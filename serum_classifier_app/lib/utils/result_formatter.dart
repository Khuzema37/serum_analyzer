/// result_formatter.dart – helpers to format values in conventional and SI units.
library;

class ResultFormatter {
  static String hbConventional(double valGdL) => '${valGdL.toStringAsFixed(1)} g/dL';
  static String hbSI(double valGdL) => '${(valGdL * 10.0).toStringAsFixed(0)} g/L';

  static String bilConventional(double valMgDL) => '${valMgDL.toStringAsFixed(2)} mg/dL';
  static String bilSI(double valMgDL) => '${(valMgDL * 17.104).toStringAsFixed(1)} µmol/L';
}
