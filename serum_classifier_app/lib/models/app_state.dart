/// app_state.dart – ChangeNotifier holding single-image input & prediction state.
library;

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/biomarker_result.dart';

enum AppStatus { idle, loading, done, error }

class AppState extends ChangeNotifier {
  AppStatus status = AppStatus.idle;
  ThemeMode themeMode = ThemeMode.light;
  XFile? originalImage;
  XFile? selectedImage;
  int sex = 0; // 0 = Female, 1 = Male
  int ageMonths = 24;

  PredictionResult? result;
  String errorMessage = '';

  void toggleTheme() {
    themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setImages({XFile? original, XFile? cropped}) {
    originalImage = original;
    selectedImage = cropped;
    notifyListeners();
  }

  void setImage(XFile? file) {
    selectedImage = file;
    if (file == null) {
      originalImage = null;
    }
    notifyListeners();
  }

  void setSex(int v) {
    sex = v;
    notifyListeners();
  }

  void setAge(int v) {
    ageMonths = v.clamp(1, 300);
    notifyListeners();
  }

  void setLoading() {
    status = AppStatus.loading;
    result = null;
    errorMessage = '';
    notifyListeners();
  }

  void setResult(PredictionResult r) {
    status = AppStatus.done;
    result = r;
    notifyListeners();
  }

  void setError(String msg) {
    status = AppStatus.error;
    errorMessage = msg;
    notifyListeners();
  }

  void reset() {
    status = AppStatus.idle;
    result = null;
    errorMessage = '';
    notifyListeners();
  }

  void resetAll() {
    status = AppStatus.idle;
    originalImage = null;
    selectedImage = null;
    sex = 0;
    ageMonths = 24;
    result = null;
    errorMessage = '';
    notifyListeners();
  }
}
