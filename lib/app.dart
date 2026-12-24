import 'package:flutter/material.dart';

import 'pages/kalkulator_page.dart';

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
