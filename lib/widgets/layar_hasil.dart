import 'package:flutter/material.dart';

import '../app.dart';
import '../logic/format.dart';

class LayarHasil extends StatelessWidget {
  const LayarHasil({
    super.key,
    required this.ekspresi,
    required this.hasil,
    required this.selesai,
    required this.adaError,
    required this.modeExt,
  });

  final String ekspresi;
  final String hasil;
  final bool selesai;
  final bool adaError;
  final bool modeExt;

  @override
  Widget build(BuildContext context) {
    final c = context.cyber;
    final bentuk = BeveledRectangleBorder(
      borderRadius: const BorderRadius.only(
        topRight: Radius.circular(18),
        bottomLeft: Radius.circular(18),
      ),
      side: BorderSide(
        color: adaError ? c.danger : c.primary.withAlpha(155),
        width: 1.4,
      ),
    );

    final statusTeks = adaError
        ? 'ERR.FAULT'
        : selesai
            ? 'EXEC.OK'
            : ekspresi.isEmpty
                ? 'SYS.READY'
                : 'CALC.LIVE';

    final statusWarna = adaError
        ? c.danger
        : selesai
            ? c.primary
            : c.secondary;

    final angka = tampil(ekspresi);
    final teksUtama = ekspresi.isEmpty
        ? '0'
        : selesai
            ? duaDesimal(angka)
            : angka;

    return Container(
      width: double.infinity,
      decoration: ShapeDecoration(
        color: c.surface,
        shape: bentuk,
        shadows: [
          BoxShadow(
            color: (adaError ? c.danger : c.primary).withAlpha(32),
            blurRadius: 18,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipPath(
        clipper: ShapeBorderClipper(shape: bentuk),
        child: CustomPaint(
          painter: _ScanlinePainter(c.primary.withAlpha(10)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Baris status mikro HUD di bagian atas layar
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: statusWarna,
                        boxShadow: [
                          BoxShadow(color: statusWarna, blurRadius: 8),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusTeks,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.8,
                        color: statusWarna,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.bg.withAlpha(190),
                        border: Border.all(
                          color: c.secondary.withAlpha(120),
                        ),
                      ),
                      child: Text(
                        modeExt ? 'MODE // EXT' : 'MODE // STD',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: c.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                // Tampilan ekspresi utama
                Align(
                  alignment: Alignment.centerRight,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      teksUtama,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: selesai ? 44 : 38,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: selesai ? c.primary : c.textPrimary,
                        shadows: selesai
                            ? [
                                Shadow(
                                  color: c.primary.withAlpha(110),
                                  blurRadius: 14,
                                ),
                              ]
                            : null,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                // Pratinjau hasil langsung atau pesan error
                SizedBox(
                  height: 32,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        hasil.isEmpty ? ' ' : '= $hasil',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: adaError ? c.danger : c.secondary,
                          shadows: [
                            Shadow(
                              color: (adaError ? c.danger : c.secondary)
                                  .withAlpha(105),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScanlinePainter extends CustomPainter {
  const _ScanlinePainter(this.warna);

  final Color warna;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = warna
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ScanlinePainter oldDelegate) =>
      oldDelegate.warna != warna;
}