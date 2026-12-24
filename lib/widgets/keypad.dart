import 'package:flutter/material.dart';

import 'tombol_kalkulator.dart';

class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onTekan});

  final ValueChanged<String> onTekan;

  static const tombol = [
    ['C', '⌫', '%', '÷'],
    ['7', '8', '9', '×'],
    ['4', '5', '6', '−'],
    ['1', '2', '3', '+'],
    ['00', '0', ',', '='],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final baris in tombol)
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final k in baris)
                  TombolKalkulator(label: k, onTekan: () => onTekan(k)),
              ],
            ),
          ),
      ],
    );
  }
}
