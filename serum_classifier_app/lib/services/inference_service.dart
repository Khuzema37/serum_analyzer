/// inference_service.dart
///
/// Scans uploaded image for serum presence, then runs on-device inference on
/// Android using the bundled 5-fold multimodal regression `.ptl` model.
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart' show MediaType;
import 'package:image_picker/image_picker.dart';
import '../models/biomarker_result.dart';

enum SerumScanStatus { detected, uncertain, notDetected }

class SerumScanResult {
  final SerumScanStatus status;
  final double probability;
  const SerumScanResult({required this.status, required this.probability});
}

class InferenceService {
  static const MethodChannel _channel =
      MethodChannel('com.serumlab/pytorch_mobile');

  /// Bundled PyTorch Mobile Lite (.ptl) asset paths.
  static const String modelAssetPath =
      'assets/models/mobilenetv3_small_multimodal_reg_combined.ptl';
  static const String gatekeeperAssetPath =
      'assets/models/serum_gatekeeper.ptl';

  /// Optional remote FastAPI fallback (disabled by default for standalone APK).
  static bool useRemoteBackend = false;
  static const String _configuredBaseUrl =
      String.fromEnvironment('SERUM_API_BASE_URL');
  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) return _configuredBaseUrl;
    return kIsWeb ? Uri.base.origin : 'http://127.0.0.1:8000';
  }

  /// Automatically crops tightly around the detected serum tube on-device.
  Future<XFile> autoCropSerum(XFile image) async {
    if (!kIsWeb && !useRemoteBackend && Platform.isAndroid) {
      final croppedPath = await _channel.invokeMethod<String>('autoCropSerum', {
        'imagePath': image.path,
      });
      if (croppedPath != null && croppedPath.isNotEmpty) {
        return XFile(croppedPath);
      }
    }
    return image;
  }

  /// Scans the image using `serum_gatekeeper.ptl` to confirm an Eppendorf / serum tube.
  Future<SerumScanResult> checkSerum(XFile image,
      {XFile? originalImage}) async {
    if (kIsWeb || useRemoteBackend) {
      return _checkSerumRemote(image: image, originalImage: originalImage);
    }
    if (!kIsWeb && !useRemoteBackend && Platform.isAndroid) {
      final res =
          await _channel.invokeMapMethod<String, dynamic>('checkSerum', {
        'imagePath': image.path,
        'originalPath': originalImage?.path,
        'gatekeeperAssetPath': gatekeeperAssetPath,
      });
      final rawStatus = (res?['status'] as String?) ?? 'not_detected';
      final prob = (res?['probability'] as num?)?.toDouble() ?? 0.0;
      final status = switch (rawStatus) {
        'detected' => SerumScanStatus.detected,
        'uncertain' => SerumScanStatus.uncertain,
        _ => SerumScanStatus.notDetected,
      };
      return SerumScanResult(status: status, probability: prob);
    }
    return _checkSerumRemote(image: image, originalImage: originalImage);
  }

  Future<SerumScanResult> _checkSerumRemote({
    required XFile image,
    XFile? originalImage,
  }) async {
    final request =
        http.MultipartRequest('POST', Uri.parse('$baseUrl/check-serum'));

    Future<void> addImage(XFile file) async {
      final extension = file.name.split('.').last.toLowerCase();
      final subtype = switch (extension) {
        'png' => 'png',
        'webp' => 'webp',
        _ => 'jpeg',
      };
      request.files.add(http.MultipartFile.fromBytes(
        'images',
        await file.readAsBytes(),
        filename: file.name,
        contentType: MediaType('image', subtype),
      ));
    }

    await addImage(image);
    if (originalImage != null &&
        !identical(originalImage, image) &&
        (originalImage.path != image.path || originalImage.path.isEmpty)) {
      await addImage(originalImage);
    }

    final streamed = await request.send().timeout(const Duration(seconds: 180));
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw Exception(
          'Serum check failed ${response.statusCode}: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final rawStatus = json['status'] as String?;
    final probability = (json['probability'] as num?)?.toDouble();
    if (probability == null) {
      throw const FormatException('Serum check response has no probability.');
    }
    final status = switch (rawStatus) {
      'detected' => SerumScanStatus.detected,
      'uncertain' => SerumScanStatus.uncertain,
      'not_detected' => SerumScanStatus.notDetected,
      _ => throw FormatException('Unknown serum check status: $rawStatus'),
    };
    return SerumScanResult(status: status, probability: probability);
  }

  Future<PredictionResult> predict({
    required XFile image,
    required int sex, // 0 = Female, 1 = Male
    required int ageMonths,
  }) async {
    if (!kIsWeb && !useRemoteBackend && Platform.isAndroid) {
      return _predictOnDevice(image: image, sex: sex, ageMonths: ageMonths);
    }
    return _predictRemote(image: image, sex: sex, ageMonths: ageMonths);
  }

  Future<PredictionResult> _predictOnDevice({
    required XFile image,
    required int sex,
    required int ageMonths,
  }) async {
    final res = await _channel.invokeMapMethod<String, dynamic>('predict', {
      'assetPath': modelAssetPath,
      'imagePath': image.path,
      'sex': sex,
      'ageMonths': ageMonths,
    });

    if (res == null) {
      throw Exception('On-device model returned null.');
    }

    final biliMgDl = (res['bilirubinMgDl'] as num).toDouble();
    final hbGdL = (res['hemoglobinGdL'] as num).toDouble();
    final modelName = (res['modelName'] as String?) ??
        'mobilenetv3_small_multimodal_reg_combined.ptl';

    return PredictionResult(
      modelName: modelName,
      modelType: 'on_device_multimodal_reg',
      hemoglobin: HemoglobinResult(valueGdL: hbGdL),
      bilirubin: BilirubinResult(valueMgDL: biliMgDl),
    );
  }

  Future<PredictionResult> _predictRemote({
    required XFile image,
    required int sex,
    required int ageMonths,
  }) async {
    final uri = Uri.parse('$baseUrl/predict');
    final request = http.MultipartRequest('POST', uri);
    request.files.add(http.MultipartFile.fromBytes(
      'images',
      await image.readAsBytes(),
      filename: image.name,
      contentType: MediaType('image', 'jpeg'),
    ));
    request.fields['sex'] = sex.toString();
    request.fields['age_months'] = ageMonths.toString();

    final streamed = await request.send().timeout(const Duration(seconds: 180));
    final response = await http.Response.fromStream(streamed);
    if (response.statusCode != 200) {
      throw Exception('Backend error ${response.statusCode}: ${response.body}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final hb = json['hemoglobin'] as Map<String, dynamic>;
    final bil = json['bilirubin'] as Map<String, dynamic>;

    return PredictionResult(
      modelName: (json['model_name'] as String?) ?? '',
      modelType: (json['model_type'] as String?) ?? '',
      hemoglobin: HemoglobinResult(
        valueGdL: (hb['value'] as num?)?.toDouble() ?? 0.0,
      ),
      bilirubin: BilirubinResult(
        valueMgDL: (bil['value'] as num?)?.toDouble() ?? 0.0,
      ),
    );
  }
}
