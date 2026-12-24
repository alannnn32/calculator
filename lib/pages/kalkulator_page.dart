import 'package:flutter/material.dart';

import '../app.dart';
import '../logic/format.dart';
import '../logic/kalkulator_controller.dart';
import '../widgets/keypad.dart';
import '../widgets/layar_hasil.dart';

class KalkulatorPage extends StatefulWidget {
  const KalkulatorPage({
    super.key,
    required this.temaAktif,
    required this.onGantiTema,
  });

  final TemaCyber temaAktif;
  final ValueChanged<TemaCyber> onGantiTema;

  @override
  State<KalkulatorPage> createState() => _KalkulatorPageState();
}

class _KalkulatorPageState extends State<KalkulatorPage> {
  final controller = KalkulatorController();

  void _bukaRiwayat() {
    final c = context.cyber;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: c.surface,
      shape: BeveledRectangleBorder(
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        side: BorderSide(color: c.primary.withAlpha(150), width: 1.2),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(width: 4, height: 18, color: c.primary),
                        const SizedBox(width: 10),
                        Text(
                          'RIWAYAT // LOG',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.0,
                            color: c.primary,
                          ),
                        ),
                        const Spacer(),
                        if (controller.riwayat.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              setState(() => controller.hapusRiwayat());
                              setSheetState(() {});
                            },
                            child: Text(
                              'HAPUS',
                              style: TextStyle(
                                color: c.danger,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.4,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Divider(color: c.keyBorder),
                    if (controller.riwayat.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 36),
                        child: Text(
                          'NO_DATA // BELUM ADA PERHITUNGAN',
                          style: TextStyle(
                            color: c.textMuted,
                            fontSize: 12,
                            letterSpacing: 1.4,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: controller.riwayat.length,
                          separatorBuilder: (_, __) =>
                              Divider(color: c.keyBorder.withAlpha(120)),
                          itemBuilder: (_, idx) {
                            final item = controller.riwayat[idx];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              onTap: () {
                                setState(
                                  () => controller.muatDariRiwayat(item),
                                );
                                Navigator.pop(ctx);
                              },
                              title: Text(
                                tampil(item.ekspresi),
                                style: TextStyle(
                                  color: c.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                              subtitle: Text(
                                '= ${duaDesimal(tampil(item.hasil))}',
                                style: TextStyle(
                                  color: c.secondary,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              trailing: Text(
                                item.waktu,
                                style: TextStyle(
                                  color: c.textMuted,
                                  fontSize: 11,
                                  letterSpacing: 1,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cyber;

    return Scaffold(
      body: Stack(
        children: [
          // Latar grid taktis Cyberpunk
          Positioned.fill(
            child: CustomPaint(
              painter: _CyberGridPainter(
                warnaGaris: c.keyBorder.withAlpha(60),
                warnaAksen: c.primary.withAlpha(22),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                  child: Column(
                    children: [
                      // Header HUD atas
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 26,
                            decoration: BoxDecoration(
                              color: c.primary,
                              boxShadow: [
                                BoxShadow(
                                  color: c.primary.withAlpha(140),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NC-CALC',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.4,
                                  color: c.primary,
                                ),
                              ),
                              Text(
                                c.kodeSistem,
                                style: TextStyle(
                                  fontSize: 10,
                                  letterSpacing: 1.6,
                                  color: c.textMuted,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          _CyberChip(
                            label: controller.modeExt ? 'EXT' : 'STD',
                            aktif: controller.modeExt,
                            warnaAksen: c.secondary,
                            onTap: () => setState(controller.toggleModeExt),
                          ),
                          const SizedBox(width: 8),
                          _CyberChip(
                            label: controller.riwayat.isEmpty
                                ? 'LOG'
                                : 'LOG [${controller.riwayat.length}]',
                            aktif: controller.riwayat.isNotEmpty,
                            warnaAksen: c.primary,
                            onTap: _bukaRiwayat,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Bar pemilih 3 tema Night City
                      Row(
                        children: [
                          for (final tema in TemaCyber.values) ...[
                            Expanded(
                              child: _CyberChip(
                                label: tema.label,
                                aktif: widget.temaAktif == tema,
                                warnaAksen:
                                    CyberPalette.dariTema(tema).primary,
                                onTap: () => widget.onGantiTema(tema),
                              ),
                            ),
                            if (tema != TemaCyber.values.last)
                              const SizedBox(width: 6),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Panel layar hasil
                      Expanded(
                        flex: 3,
                        child: LayarHasil(
                          ekspresi: controller.ekspresi,
                          hasil: controller.selesai ? '' : controller.hasil,
                          selesai: controller.selesai,
                          adaError: controller.adaError,
                          modeExt: controller.modeExt,
                        ),
                      ),
                      // Garis pemisah teknis HUD
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 1,
                                color: c.primary.withAlpha(90),
                              ),
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Text(
                                'INPUT // MATRIX',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.0,
                                  color: c.textMuted,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                height: 1,
                                color: c.secondary.withAlpha(90),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Keypad utama
                      Expanded(
                        flex: 6,
                        child: Keypad(
                          modeExt: controller.modeExt,
                          onTekan: (k) => setState(() => controller.tekan(k)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CyberChip extends StatelessWidget {
  const _CyberChip({
    required this.label,
    required this.aktif,
    required this.warnaAksen,
    required this.onTap,
  });

  final String label;
  final bool aktif;
  final Color warnaAksen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cyber;
    final bentuk = BeveledRectangleBorder(
      borderRadius: const BorderRadius.only(
        topLeft: Radius.circular(6),
        bottomRight: Radius.circular(6),
      ),
      side: BorderSide(
        color: aktif ? warnaAksen : c.keyBorder,
        width: aktif ? 1.2 : 1.0,
      ),
    );

    return Material(
      color: aktif ? warnaAksen.withAlpha(32) : c.surface,
      shape: bentuk,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
                color: aktif ? warnaAksen : c.textMuted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CyberGridPainter extends CustomPainter {
  const _CyberGridPainter({
    required this.warnaGaris,
    required this.warnaAksen,
  });

  final Color warnaGaris;
  final Color warnaAksen;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = warnaGaris
      ..strokeWidth = 0.7;

    const jarak = 28.0;
    for (double x = 0; x < size.width; x += jarak) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += jarak) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Efek pendar neon lembut di sudut kanan atas
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.85),
        radius: 0.9,
        colors: [warnaAksen, Colors.transparent],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _CyberGridPainter oldDelegate) =>
      oldDelegate.warnaGaris != warnaGaris ||
      oldDelegate.warnaAksen != warnaAksen;
}