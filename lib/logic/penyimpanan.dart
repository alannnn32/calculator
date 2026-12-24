import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'kalkulator_controller.dart';

/// Menyimpan riwayat dan tema agar tidak hilang saat aplikasi ditutup.
class Penyimpanan {
  static Future<List<RiwayatItem>> muatRiwayat() async {
    final p = await SharedPreferences.getInstance();
    return [
      for (final s in p.getStringList('riwayat') ?? <String>[])
        RiwayatItem.dariJson(jsonDecode(s) as Map<String, dynamic>),
    ];
  }

  static Future<void> simpanRiwayat(List<RiwayatItem> data) async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList(
      'riwayat',
      [for (final item in data) jsonEncode(item.keJson())],
    );
  }

  static Future<String?> muatTema() async =>
      (await SharedPreferences.getInstance()).getString('tema');

  static Future<void> simpanTema(String nama) async =>
      (await SharedPreferences.getInstance()).setString('tema', nama);
}
