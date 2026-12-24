import 'package:flutter/material.dart';

import 'tombol_kalkulator.dart';

class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.onTekan,
    required this.modeExt,
  });

  final ValueChanged<String> onTekan;
  final bool modeExt;

  static const tombolExt = ['(', ')', 'x²', '√', 'π'];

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
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 220),
          crossFadeState:
              modeExt ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          firstChild: SizedBox(
            height: 54,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final k in tombolExt)
                  TombolKalkulator(
                    label: k,
                    kecil: true,
                    onTekan: () => onTekan(k),
                  ),
              ],
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
        if (modeExt) const SizedBox(height: 4),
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