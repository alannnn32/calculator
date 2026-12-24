import 'package:flutter/material.dart';

void main() => runApp(const KalkulatorApp());

class KalkulatorApp extends StatelessWidget {
  const KalkulatorApp({super.key});

  ThemeData _tema(Brightness b) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1F6F78),
          brightness: b,
        ),
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Kalkulator',
        debugShowCheckedModeBanner: false,
        theme: _tema(Brightness.light),
        darkTheme: _tema(Brightness.dark),
        home: const KalkulatorPage(),
      );
}

// ---------- Logika hitung (tanpa package tambahan) ----------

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

// ---------- Tampilan ----------

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({super.key});

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  String ekspresi = '';
  bool selesai = false; // true setelah tombol = ditekan

  static const tombol = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['00', '0', ',', '='],
  ];

  String get hasil {
    final v = hitung(ekspresi);
    if (v == null) return '';
    if (!v.isFinite) return 'Tidak bisa dibagi 0';
    return format(v).replaceAll('.', ',');
  }

  void tekan(String k) => setState(() => _proses(k));

  void _proses(String k) {
    if (k == 'C') {
      ekspresi = '';
      selesai = false;
      return;
    }
    if (k == '⌫') {
      if (ekspresi.isNotEmpty) {
        ekspresi = ekspresi.substring(0, ekspresi.length - 1);
      }
      selesai = false;
      return;
    }
    if (k == '=') {
      final v = hitung(ekspresi);
      if (v != null && v.isFinite) {
        final teks = format(v);
        // Angka berbentuk eksponen tetap ditampilkan sebagai hasil saja.
        if (!teks.contains('e')) {
          ekspresi = teks;
          selesai = true;
        }
      }
      return;
    }

    final angkaBaru = !operatorList.contains(k) && k != '%';
    if (selesai && angkaBaru) ekspresi = '';
    selesai = false;
    if (ekspresi.length >= 40) return;

    if (operatorList.contains(k)) {
      _tambahOperator(k);
      return;
    }

    final akhir = ekspresi.isEmpty ? '' : ekspresi[ekspresi.length - 1];
    if (k == '%') {
      if (RegExp(r'[\d%]').hasMatch(akhir)) ekspresi += '%';
      return;
    }

    if (akhir == '%') ekspresi += '×';
    final angka = RegExp(r'[\d.]*$').stringMatch(ekspresi) ?? '';

    if (k == ',') {
      if (!angka.contains('.')) ekspresi += angka.isEmpty ? '0.' : '.';
    } else if (angka == '0') {
      // Hindari angka seperti 007.
      if (k != '00') {
        ekspresi = ekspresi.substring(0, ekspresi.length - 1) + k;
      }
    } else {
      ekspresi += (angka.isEmpty && k == '00') ? '0' : k;
    }
  }

  void _tambahOperator(String op) {
    // Izinkan angka negatif setelah × atau ÷, contoh: 5×−2
    if (op == '−' && (ekspresi.endsWith('×') || ekspresi.endsWith('÷'))) {
      ekspresi += op;
      return;
    }
    while (ekspresi.isNotEmpty &&
        (operatorList.contains(ekspresi[ekspresi.length - 1]) ||
            ekspresi.endsWith('.'))) {
      ekspresi = ekspresi.substring(0, ekspresi.length - 1);
    }
    if (ekspresi.isNotEmpty || op == '−') ekspresi += op;
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                flex: 2,
                child: Container(
                  width: double.infinity,
                  alignment: Alignment.bottomRight,
                  padding: const EdgeInsets.all(8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ekspresi.isEmpty
                              ? '0'
                              : ekspresi.replaceAll('.', ','),
                          style: const TextStyle(fontSize: 48),
                        ),
                        Text(
                          selesai ? '' : hasil,
                          style: TextStyle(fontSize: 30, color: warna.primary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(),
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    for (final baris in tombol)
                      Expanded(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [for (final k in baris) _tombol(k, warna)],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tombol(String k, ColorScheme warna) {
    final (latar, teks) = switch (k) {
      '=' => (warna.primary, warna.onPrimary),
      '+' || '−' || '×' || '÷' => (
          warna.primaryContainer,
          warna.onPrimaryContainer
        ),
      'C' || '⌫' || '%' => (
          warna.tertiaryContainer,
          warna.onTertiaryContainer
        ),
      _ => (warna.surfaceContainerHighest, warna.onSurface),
    };
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: latar,
            foregroundColor: teks,
            padding: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          onPressed: () => tekan(k),
          child: Text(k, style: const TextStyle(fontSize: 26)),
        ),
      ),
    );
  }
}