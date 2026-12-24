import 'package:flutter/material.dart';

import 'logic/penyimpanan.dart';
import 'pages/kalkulator_page.dart';

enum TemaCyber {
  cyber('CYBER'),
  netrunner('NET'),
  arasaka('ARASAKA');

  const TemaCyber(this.label);
  final String label;
}

class CyberPalette extends ThemeExtension<CyberPalette> {
  const CyberPalette({
    required this.bg,
    required this.surface,
    required this.keyBg,
    required this.keyBorder,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.danger,
    required this.textPrimary,
    required this.textMuted,
    required this.kodeSistem,
  });

  final Color bg;
  final Color surface;
  final Color keyBg;
  final Color keyBorder;
  final Color primary;
  final Color onPrimary;
  final Color secondary;
  final Color danger;
  final Color textPrimary;
  final Color textMuted;
  final String kodeSistem;

  static CyberPalette dariTema(TemaCyber tema) => switch (tema) {
        TemaCyber.cyber => const CyberPalette(
            bg: Color(0xFF07080D),
            surface: Color(0xFF0F121C),
            keyBg: Color(0xFF141824),
            keyBorder: Color(0xFF262D42),
            primary: Color(0xFFFCEE0A),
            onPrimary: Color(0xFF07080D),
            secondary: Color(0xFF00F0FF),
            danger: Color(0xFFFF003C),
            textPrimary: Color(0xFFF2F5FF),
            textMuted: Color(0xFF7B849B),
            kodeSistem: 'NC-2077 // V1',
          ),
        TemaCyber.netrunner => const CyberPalette(
            bg: Color(0xFF04090D),
            surface: Color(0xFF0A141D),
            keyBg: Color(0xFF0E1B26),
            keyBorder: Color(0xFF1D3547),
            primary: Color(0xFF00F0FF),
            onPrimary: Color(0xFF04090D),
            secondary: Color(0xFFFF2A85),
            danger: Color(0xFFFF5E3A),
            textPrimary: Color(0xFFE6FAFF),
            textMuted: Color(0xFF6B8A9E),
            kodeSistem: 'NETRUN // V4',
          ),
        TemaCyber.arasaka => const CyberPalette(
            bg: Color(0xFF0A0507),
            surface: Color(0xFF150A0E),
            keyBg: Color(0xFF1C0E13),
            keyBorder: Color(0xFF3A1A24),
            primary: Color(0xFFFF003C),
            onPrimary: Color(0xFFFFFFFF),
            secondary: Color(0xFFDCE6F2),
            danger: Color(0xFFFFB800),
            textPrimary: Color(0xFFFFF0F3),
            textMuted: Color(0xFF94707A),
            kodeSistem: 'ARASAKA // MK9',
          ),
      };

  @override
  CyberPalette copyWith({
    Color? bg,
    Color? surface,
    Color? keyBg,
    Color? keyBorder,
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? danger,
    Color? textPrimary,
    Color? textMuted,
    String? kodeSistem,
  }) {
    return CyberPalette(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      keyBg: keyBg ?? this.keyBg,
      keyBorder: keyBorder ?? this.keyBorder,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      danger: danger ?? this.danger,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      kodeSistem: kodeSistem ?? this.kodeSistem,
    );
  }

  @override
  CyberPalette lerp(ThemeExtension<CyberPalette>? other, double t) {
    if (other is! CyberPalette) return this;
    return CyberPalette(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      keyBg: Color.lerp(keyBg, other.keyBg, t)!,
      keyBorder: Color.lerp(keyBorder, other.keyBorder, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      kodeSistem: t < 0.5 ? kodeSistem : other.kodeSistem,
    );
  }
}

extension CyberThemeContext on BuildContext {
  CyberPalette get cyber => Theme.of(this).extension<CyberPalette>()!;
}

class KalkulatorApp extends StatefulWidget {
  const KalkulatorApp({super.key});

  @override
  State<KalkulatorApp> createState() => _KalkulatorAppState();
}

class _KalkulatorAppState extends State<KalkulatorApp> {
  TemaCyber _temaAktif = TemaCyber.cyber;

  @override
  void initState() {
    super.initState();
    Penyimpanan.muatTema().then((nama) {
      final tema = TemaCyber.values.asNameMap()[nama];
      if (tema != null && mounted) setState(() => _temaAktif = tema);
    });
  }

  @override
  Widget build(BuildContext context) {
    final palet = CyberPalette.dariTema(_temaAktif);

    return MaterialApp(
      title: 'NC-CALC // 2077',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: palet.bg,
        colorScheme: ColorScheme.dark(
          primary: palet.primary,
          onPrimary: palet.onPrimary,
          secondary: palet.secondary,
          surface: palet.surface,
          error: palet.danger,
        ),
        fontFamily: 'monospace',
        extensions: [palet],
      ),
      home: KalkulatorPage(
        temaAktif: _temaAktif,
        onGantiTema: (tema) {
          setState(() => _temaAktif = tema);
          Penyimpanan.simpanTema(tema.name);
        },
      ),
    );
  }
}