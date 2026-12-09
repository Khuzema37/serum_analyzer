/// Biomarker result models with conventional/SI unit conversions and range status.
library;

enum RangeStatus { below, within, above }

extension RangeStatusExt on RangeStatus {
  String get label {
    switch (this) {
      case RangeStatus.below:
        return 'Below range';
      case RangeStatus.within:
        return 'Within range';
      case RangeStatus.above:
        return 'Above range';
    }
  }
}

// ---------------------------------------------------------------------------
// Hemoglobin
//   Conventional unit : g/dL   (Normal Ref: 9 – 15 g/dL)
//   SI unit           : g/L    (multiply by 10, Normal Ref: 90 – 150 g/L)
// ---------------------------------------------------------------------------
class HemoglobinResult {
  final double valueGdL;

  const HemoglobinResult({required this.valueGdL});

  double get valueGL => valueGdL * 10.0;

  RangeStatus get rangeStatus {
    if (valueGdL < 9.0) return RangeStatus.below;
    if (valueGdL <= 15.0) return RangeStatus.within;
    return RangeStatus.above;
  }

  static const String refConventional = '9 – 15 g/dL';
  static const String refSI = '90 – 150 g/L';
  static const String unit = 'g/dL';
  static const String siUnit = 'g/L';
}

// ---------------------------------------------------------------------------
// Bilirubin
//   Conventional unit : mg/dL   (Normal Ref: 0.1 – 0.7 mg/dL)
//   SI unit           : µmol/L  (multiply by 17.104, Normal Ref: 1.7 – 12.0 µmol/L)
// ---------------------------------------------------------------------------
class BilirubinResult {
  final double valueMgDL;

  const BilirubinResult({required this.valueMgDL});

  double get valueUmolL => valueMgDL * 17.104;

  RangeStatus get rangeStatus {
    if (valueMgDL < 0.1) return RangeStatus.below;
    if (valueMgDL <= 0.7) return RangeStatus.within;
    return RangeStatus.above;
  }

  static const String refConventional = '0.1 – 0.7 mg/dL';
  static const String refSI = '1.7 – 12.0 µmol/L';
  static const String unit = 'mg/dL';
  static const String siUnit = 'µmol/L';
}

// ---------------------------------------------------------------------------
// Combined prediction result
// ---------------------------------------------------------------------------
class PredictionResult {
  final HemoglobinResult hemoglobin;
  final BilirubinResult bilirubin;
  final String modelName;
  final String modelType;

  const PredictionResult({
    required this.hemoglobin,
    required this.bilirubin,
    this.modelName = '',
    this.modelType = '',
  });
}
