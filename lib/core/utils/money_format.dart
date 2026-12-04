/// `12,500` / `12,500.5`: thousands grouped, at most two decimals, no
/// trailing zeros.
String formatMoney(num value) {
  final fixed = value.abs().toStringAsFixed(2).split('.');
  final whole = fixed.first;
  final grouped = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) grouped.write(',');
    grouped.write(whole[i]);
  }
  final fraction = fixed.last.replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? '$grouped' : '$grouped.$fraction';
}
