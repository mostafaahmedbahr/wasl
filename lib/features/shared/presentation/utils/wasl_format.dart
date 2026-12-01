/// Small presentation-only formatters shared by donor and org surfaces.
abstract final class WaslFormat {
  static String money(double value, {required bool arabic}) =>
      '${value.toStringAsFixed(0)} ${arabic ? 'ج.م' : 'EGP'}';

  static String progress(int value) => '$value%';
}
