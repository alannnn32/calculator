import 'format.dart';
import 'hitung.dart';

/// Menyimpan isi layar dan mengatur aksi setiap tombol.
class KalkulatorController {
  String ekspresi = '';
  bool selesai = false; // true setelah tombol = ditekan

  String get hasil {
    final v = hitung(ekspresi);
    if (v == null) return '';
    if (!v.isFinite) return 'Tidak bisa dibagi 0';
    return format(v).replaceAll('.', ',');
  }

  void tekan(String k) => _proses(k);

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
}
