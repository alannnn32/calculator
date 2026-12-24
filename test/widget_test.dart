import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kalkulator_sederhana/app.dart';
import 'package:kalkulator_sederhana/logic/kalkulator_controller.dart';

KalkulatorController ketik(List<String> tombol) {
  final c = KalkulatorController();
  tombol.forEach(c.tekan);
  return c;
}

void main() {
  test('hasil besar tetap bisa dihitung', () {
    final c = ketik([...'1000000×1000000'.split(''), '=']);
    expect(c.ekspresi, '1e+12');
    c.tekan('=');
    expect(c.riwayat.length, 1);
    c.tekan('×');
    c.tekan('2');
    expect(c.hasil, '2e+12');
  });

  test('hasil negatif dikuadratkan jadi positif', () {
    final c = ketik(['2', '−', '5', '=', 'x²']);
    expect(c.hasil, '9.00');
  });

  test('pemisah ribuan otomatis', () {
    final c = ketik(['1', '0', '0', '0', '0']);
    expect(c.hasil, '10,000.00');
  });

  testWidgets('aplikasi bisa dibuka', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(430, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const KalkulatorApp());
    expect(find.text('NC-CALC'), findsOneWidget);
  });
}
