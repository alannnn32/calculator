String format(double v) {
  var s = v.toStringAsPrecision(12);
  // Buang nol berlebih di belakang koma, termasuk pada notasi eksponen.
  final bagian = s.split('e');
  if (bagian[0].contains('.')) {
    bagian[0] = bagian[0]
        .replaceFirst(RegExp(r'0+$'), '')
        .replaceFirst(RegExp(r'\.$'), '');
  }
  s = bagian.join('e');
  if (s == '-0') return '0';
  return s.replaceAll('-', '−');
}
