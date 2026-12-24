import 'package:flutter/material.dart';

class LayarHasil extends StatelessWidget {
  const LayarHasil({super.key, required this.ekspresi, required this.hasil});

  final String ekspresi;
  final String hasil;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      alignment: Alignment.bottomRight,
      padding: const EdgeInsets.all(8),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              ekspresi.isEmpty ? '0' : ekspresi.replaceAll('.', ','),
              style: const TextStyle(fontSize: 48),
            ),
            Text(hasil, style: TextStyle(fontSize: 30, color: warna.primary)),
          ],
        ),
      ),
    );
  }
}
