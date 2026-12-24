import 'dart:math' as math;

const operatorList = ['+', '−', '×', '÷'];

/// Mengembalikan null jika ekspresi kosong atau tidak valid.
/// Mendukung +, −, ×, ÷, %, ², √, π, tanda kurung, dan perkalian implisit.
double? hitung(String input) {
  var s = input;

  // Bersihkan token tidak lengkap di akhir ekspresi saat pratinjau langsung.
  while (s.isNotEmpty &&
      (operatorList.contains(s[s.length - 1]) ||
          s.endsWith('.') ||
          s.endsWith('√') ||
          s.endsWith('('))) {
    s = s.substring(0, s.length - 1);
  }
  if (s.isEmpty) return null;

  // Tutup otomatis kurung yang belum ditutup agar pratinjau tetap muncul.
  final buka = '('.allMatches(s).length;
  final tutup = ')'.allMatches(s).length;
  if (buka > tutup) {
    s += ')' * (buka - tutup);
  }

  var i = 0;

  bool cocok(String c) {
    if (i < s.length && s[i] == c) {
      i++;
      return true;
    }
    return false;
  }

  late double Function() tambahKurang;
  late double Function() unary;

  double atom() {
    if (cocok('√')) {
      final v = unary();
      if (v < 0) return double.nan;
      return math.sqrt(v);
    }
    if (cocok('π')) return math.pi;
    if (cocok('(')) {
      final v = tambahKurang();
      if (!cocok(')')) throw const FormatException();
      return v;
    }
    final m = RegExp(r'\d+(\.\d*)?(e[+−]?\d+)?').matchAsPrefix(s, i);
    if (m == null) throw const FormatException();
    i = m.end;
    return double.parse(m.group(0)!.replaceAll('−', '-'));
  }

  double postfix() {
    var nilai = atom();
    while (true) {
      if (cocok('%')) {
        nilai /= 100;
      } else if (cocok('²')) {
        nilai *= nilai;
      } else {
        return nilai;
      }
    }
  }

  unary = () {
    if (cocok('−')) return -unary();
    if (cocok('+')) return unary();
    return postfix();
  };

  double suku() {
    var nilai = unary();
    while (i < s.length) {
      if (cocok('×')) {
        nilai *= unary();
      } else if (cocok('÷')) {
        nilai /= unary();
      } else if (RegExp(r'[\d(π√]').hasMatch(s[i])) {
        // Perkalian implisit, contoh: 2π, 2(3+1), (2)(3)
        nilai *= unary();
      } else {
        return nilai;
      }
    }
    return nilai;
  }

  tambahKurang = () {
    var nilai = suku();
    // 200+10% berarti 200 ditambah 10% dari 200.
    final persen =
        RegExp(r'^(\d+(\.\d*)?(e[+−]?\d+)?|\([^()]*\))%$');
    double sukuBerikut() {
      final awal = i;
      final v = suku();
      return persen.hasMatch(s.substring(awal, i)) ? nilai * v : v;
    }

    while (true) {
      if (cocok('+')) {
        nilai += sukuBerikut();
      } else if (cocok('−')) {
        nilai -= sukuBerikut();
      } else {
        return nilai;
      }
    }
  };

  try {
    final nilai = tambahKurang();
    return i == s.length ? nilai : null;
  } on FormatException {
    return null;
  }
}