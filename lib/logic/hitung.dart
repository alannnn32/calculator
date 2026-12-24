const operatorList = ['+', '−', '×', '÷'];

/// Mengembalikan null jika ekspresi kosong atau tidak valid.
/// Perkalian dan pembagian dikerjakan lebih dulu.
double? hitung(String input) {
  var s = input;
  while (s.isNotEmpty &&
      (operatorList.contains(s[s.length - 1]) || s.endsWith('.'))) {
    s = s.substring(0, s.length - 1);
  }
  if (s.isEmpty) return null;

  var i = 0;
  bool cocok(String c) {
    if (i < s.length && s[i] == c) {
      i++;
      return true;
    }
    return false;
  }

  double faktor() {
    if (cocok('−')) return -faktor();
    final m = RegExp(r'\d+(\.\d*)?').matchAsPrefix(s, i);
    if (m == null) throw const FormatException();
    i = m.end;
    var nilai = double.parse(m.group(0)!);
    while (cocok('%')) {
      nilai /= 100;
    }
    return nilai;
  }

  double suku() {
    var nilai = faktor();
    while (true) {
      if (cocok('×')) {
        nilai *= faktor();
      } else if (cocok('÷')) {
        nilai /= faktor();
      } else {
        return nilai;
      }
    }
  }

  try {
    var nilai = suku();
    while (true) {
      if (cocok('+')) {
        nilai += suku();
      } else if (cocok('−')) {
        nilai -= suku();
      } else {
        break;
      }
    }
    return i == s.length ? nilai : null;
  } on FormatException {
    return null;
  }
}
