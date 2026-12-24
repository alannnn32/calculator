import 'package:flutter/material.dart';

class TombolKalkulator extends StatelessWidget {
  const TombolKalkulator({super.key, required this.label, required this.onTekan});

  final String label;
  final VoidCallback onTekan;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    final (latar, teks) = switch (label) {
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
          onPressed: onTekan,
          child: Text(label, style: const TextStyle(fontSize: 26)),
        ),
      ),
    );
  }
}
