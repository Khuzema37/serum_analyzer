/// single_image_picker.dart – Dashed-border serum upload area with automatic
/// tube cropping, manual Crop adjustment, Change, and Remove actions.
library;

import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import '../services/inference_service.dart';
import '../theme/app_theme.dart';
import 'xfile_image.dart';

class SingleImagePicker extends StatefulWidget {
  final XFile? image;
  final void Function(XFile? original, XFile? cropped) onChanged;
  final ValueChanged<XFile?> onCroppedOnly;

  const SingleImagePicker({
    super.key,
    required this.image,
    required this.onChanged,
    required this.onCroppedOnly,
  });

  @override
  State<SingleImagePicker> createState() => _SingleImagePickerState();
}

class _SingleImagePickerState extends State<SingleImagePicker> {
  final _inferenceService = InferenceService();
  bool _isCropping = false;

  Future<void> _pickAndAutoCrop(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 92);
    if (picked == null) return;

    setState(() => _isCropping = true);
    try {
      final autoCropped = await _inferenceService.autoCropSerum(picked);
      widget.onChanged(picked, autoCropped);
    } finally {
      if (mounted) {
        setState(() => _isCropping = false);
      }
    }
  }

  Future<void> _manualCrop() async {
    if (widget.image == null) return;
    final croppedFile = await ImageCropper().cropImage(
      sourcePath: widget.image!.path,
      uiSettings: [
        WebUiSettings(context: context),
        AndroidUiSettings(
          toolbarTitle: 'Crop Serum Tube',
          toolbarColor: AppColors.textPrimary,
          toolbarWidgetColor: Colors.white,
          activeControlsWidgetColor: AppColors.primaryTeal,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: false,
        ),
        IOSUiSettings(
          title: 'Crop Serum Tube',
        ),
      ],
    );
    if (croppedFile != null) {
      final croppedImage = kIsWeb
          ? XFile.fromData(
              await croppedFile.readAsBytes(),
              name: widget.image!.name,
            )
          : XFile(croppedFile.path);
      widget.onCroppedOnly(croppedImage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget content;
    if (_isCropping) {
      content = _buildLoadingState();
    } else if (widget.image == null) {
      content = _buildEmptyState();
    } else {
      content = _buildPreviewState();
    }

    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.96, end: 1.0).animate(animation),
              child: child,
            ),
          );
        },
        child: content,
      ),
    );
  }

  Widget _buildLoadingState() {
    final isDark = AppColors.isDark(context);
    return Container(
      key: const ValueKey('loading_state'),
      height: 176,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.primaryTeal,
          ),
          const SizedBox(height: 12),
          Text(
            'Preparing serum image…',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    final isDark = AppColors.isDark(context);
    final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final secondaryText = isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;
    final subtleSurface = isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle;

    return Column(
      key: const ValueKey('empty_state'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CustomPaint(
          painter: _DashedRectPainter(
            color: AppColors.primaryTeal.withValues(alpha: isDark ? 0.55 : 0.45),
            radius: 16,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primaryTeal.withValues(alpha: isDark ? 0.12 : 0.06),
                  AppColors.secondaryBlue.withValues(alpha: isDark ? 0.08 : 0.03),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTeal.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: AppColors.primaryTeal,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Upload Serum Image',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: primaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  'Capture or select a clear image of the serum.',
                  style: TextStyle(
                    fontSize: 13,
                    color: secondaryText,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppShadows.subtle(context),
                ),
                child: OutlinedButton.icon(
                  onPressed: () => _pickAndAutoCrop(ImageSource.gallery),
                  icon: Icon(
                    Icons.photo_library_outlined,
                    size: 18,
                    color: isDark ? AppColors.secondaryBlueLight : AppColors.secondaryBlue,
                  ),
                  label: Text(
                    'Gallery',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: BorderSide(color: borderColor),
                    backgroundColor: subtleSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: AppShadows.subtle(context),
                ),
                child: OutlinedButton.icon(
                  onPressed: () => _pickAndAutoCrop(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined,
                      size: 18, color: AppColors.primaryTeal),
                  label: Text(
                    'Camera',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: primaryText,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    side: BorderSide(color: borderColor),
                    backgroundColor: subtleSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreviewState() {
    final isDark = AppColors.isDark(context);
    final primaryText = isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return Column(
      key: ValueKey('preview_${widget.image!.path}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            border: Border.all(color: borderColor),
            borderRadius: BorderRadius.circular(16),
            boxShadow: AppShadows.soft(context),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: XFileImage(file: widget.image!, fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.subtle(context),
                ),
                child: OutlinedButton.icon(
                  onPressed: _manualCrop,
                  icon: const Icon(Icons.crop_rounded,
                      size: 17, color: AppColors.primaryTeal),
                  label: Text(
                    'Crop',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryText),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: AppShadows.subtle(context),
                ),
                child: OutlinedButton.icon(
                  onPressed: () => _pickAndAutoCrop(ImageSource.gallery),
                  icon: Icon(Icons.swap_horiz_rounded,
                      size: 17,
                      color: isDark ? AppColors.secondaryBlueLight : AppColors.secondaryBlue),
                  label: Text(
                    'Change',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: primaryText),
                  ),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    side: BorderSide(color: borderColor),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: AppShadows.subtle(context),
              ),
              child: IconButton.outlined(
                onPressed: () => widget.onChanged(null, null),
                tooltip: 'Remove image',
                icon: Icon(Icons.delete_outline_rounded,
                    color: isDark ? AppColors.darkErrorText : AppColors.errorText,
                    size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.surfaceSubtle,
                  side: BorderSide(color: borderColor),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double radius;

  const _DashedRectPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dashWidth = 7.0;
    const dashSpace = 5.0;

    for (final PathMetric metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashWidth).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRectPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
