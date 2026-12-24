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

/// Menambah koma ribuan hanya untuk tampilan: 10000 -> 10,000
String tampil(String s) => s.replaceAllMapped(
      RegExp(r'(?<![\d.])\d{4,}'),
      (m) => m[0]!.replaceAll(RegExp(r'\B(?=(\d{3})+$)'), ','),
    );

/// Hasil ditampilkan minimal dua angka desimal: 10,000 -> 10,000.00
String duaDesimal(String s) {
  if (s.contains('e')) return s;
  final bagian = s.split('.');
  final desimal = bagian.length > 1 ? bagian[1] : '';
  return '${bagian[0]}.${desimal.padRight(2, '0')}';
}
