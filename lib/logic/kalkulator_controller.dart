import 'format.dart';
import 'hitung.dart';

class RiwayatItem {
  const RiwayatItem({
    required this.ekspresi,
    required this.hasil,
    required this.waktu,
  });

  factory RiwayatItem.dariJson(Map<String, dynamic> j) => RiwayatItem(
        ekspresi: j['e'] as String,
        hasil: j['h'] as String,
        waktu: j['w'] as String,
      );

  Map<String, dynamic> keJson() => {'e': ekspresi, 'h': hasil, 'w': waktu};

  final String ekspresi;
  final String hasil;
  final String waktu;
}

/// Menyimpan isi layar, riwayat log, dan mengatur aksi setiap tombol.
class KalkulatorController {
  String ekspresi = '';
  bool selesai = false; // true setelah tombol = ditekan
  bool _hasilUtuh = false; // isi layar adalah satu angka hasil/riwayat
  // Angka bentuk eksponen di akhir ekspresi, contoh: 1e+12
  static final _eksponen = RegExp(r'\d+(\.\d*)?e[+−]?\d+$');
  bool modeExt = false; // true jika baris ilmiah EXT aktif
  final List<RiwayatItem> riwayat = [];

  double? get _nilaiSaatIni => hitung(ekspresi);

  bool get adaError {
    final v = _nilaiSaatIni;
    return v != null && (!v.isFinite || v.isNaN);
  }

  String get hasil {
    final v = _nilaiSaatIni;
    if (v == null) return '';
    if (v.isNaN) return 'ERR // INVALID';
    if (!v.isFinite) return 'ERR // DIV 0';
    return duaDesimal(tampil(format(v)));
  }

  void toggleModeExt() => modeExt = !modeExt;

  void muatDariRiwayat(RiwayatItem item) {
    ekspresi = item.hasil;
    selesai = false;
    _hasilUtuh = true;
  }

  void hapusRiwayat() => riwayat.clear();

  void tekan(String k) => _proses(k);

  void _proses(String k) {
    final hasilUtuh = _hasilUtuh;
    _hasilUtuh = false;

    if (k == 'C') {
      ekspresi = '';
      selesai = false;
      return;
    }
    if (k == '⌫') {
      if (ekspresi.isNotEmpty) {
        final m = _eksponen.firstMatch(ekspresi);
        ekspresi = ekspresi.substring(0, m?.start ?? ekspresi.length - 1);
      }
      selesai = false;
      return;
    }
    if (k == '=') {
      final v = hitung(ekspresi);
      if (v != null && v.isFinite && !v.isNaN) {
        final teks = format(v);
        final ekspresiTampil = ekspresi;
        final hasilTampil = teks;

        // Simpan ke log jika memang ada perhitungan yang terjadi.
        if (ekspresiTampil != hasilTampil) {
          final now = DateTime.now();
          final jam = now.hour.toString().padLeft(2, '0');
          final menit = now.minute.toString().padLeft(2, '0');
          riwayat.insert(
            0,
            RiwayatItem(
              ekspresi: ekspresiTampil,
              hasil: hasilTampil,
              waktu: '$jam:$menit',
            ),
          );
          if (riwayat.length > 30) riwayat.removeLast();
        }

        ekspresi = teks;
        selesai = true;
        _hasilUtuh = true;
      }
      return;
    }

    final akhir = ekspresi.isEmpty ? '' : ekspresi[ekspresi.length - 1];

    // Tombol kuadrat (postfix)
    if (k == 'x²') {
      selesai = false;
      if (ekspresi.length < 48 && RegExp(r'[\d)π%²]').hasMatch(akhir)) {
        // Hasil negatif dikurung agar (−3)² = 9, bukan −9.
        if (hasilUtuh && ekspresi.startsWith('−')) ekspresi = '($ekspresi)';
        ekspresi += '²';
      }
      return;
    }

    // Tombol tutup kurung
    if (k == ')') {
      selesai = false;
      final buka = '('.allMatches(ekspresi).length;
      final tutup = ')'.allMatches(ekspresi).length;
      if (ekspresi.length < 48 &&
          buka > tutup &&
          RegExp(r'[\d)π%²]').hasMatch(akhir)) {
        ekspresi += ')';
      }
      return;
    }

    final angkaBaru = !operatorList.contains(k) && k != '%';
    if (selesai && angkaBaru) ekspresi = '';
    selesai = false;
    if (ekspresi.length >= 48) return;

    if (operatorList.contains(k)) {
      _tambahOperator(k);
      return;
    }

    final akhirBaru = ekspresi.isEmpty ? '' : ekspresi[ekspresi.length - 1];

    if (k == '%') {
      if (RegExp(r'[\d)π%²]').hasMatch(akhirBaru)) ekspresi += '%';
      return;
    }

    if (k == '(' || k == '√' || k == 'π') {
      ekspresi += k;
      return;
    }

    if (RegExp(r'[%)π²]').hasMatch(akhirBaru) ||
        _eksponen.hasMatch(ekspresi)) {
      ekspresi += '×';
    }

    final angka = RegExp(r'[\d.]*$').stringMatch(ekspresi) ?? '';

    if (k == '.') {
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
    // Izinkan angka negatif setelah ×, ÷, (, atau √
    if (op == '−' &&
        (ekspresi.endsWith('×') ||
            ekspresi.endsWith('÷') ||
            ekspresi.endsWith('(') ||
            ekspresi.endsWith('√'))) {
      ekspresi += op;
      return;
    }

    while (ekspresi.isNotEmpty &&
        (operatorList.contains(ekspresi[ekspresi.length - 1]) ||
            ekspresi.endsWith('.'))) {
      ekspresi = ekspresi.substring(0, ekspresi.length - 1);
    }

    final bolehTambah = ekspresi.isNotEmpty &&
        !ekspresi.endsWith('(') &&
        !ekspresi.endsWith('√');

    if (bolehTambah || op == '−') {
      ekspresi += op;
    }
  }
}