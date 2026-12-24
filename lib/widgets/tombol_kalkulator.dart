import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';

class TombolKalkulator extends StatefulWidget {
  const TombolKalkulator({
    super.key,
    required this.label,
    required this.onTekan,
    this.kecil = false,
  });

  final String label;
  final VoidCallback onTekan;
  final bool kecil;

  @override
  State<TombolKalkulator> createState() => _TombolKalkulatorState();
}

class _TombolKalkulatorState extends State<TombolKalkulator> {
  bool _ditekan = false;

  @override
  Widget build(BuildContext context) {
    final c = context.cyber;
    final label = widget.label;

    final isSamaDengan = label == '=';
    final isOperator = const ['+', '−', '×', '÷'].contains(label);
    final isBahaya = const ['C', '⌫'].contains(label);
    final isFungsi = const ['%', '(', ')', 'x²', '√', 'π'].contains(label);

    final Color latar;
    final Color teks;
    final Color border;
    final Color? glow;

    if (isSamaDengan) {
      latar = c.primary;
      teks = c.onPrimary;
      border = c.primary;
      glow = c.primary.withAlpha(115);
    } else if (isOperator) {
      latar = c.secondary.withAlpha(24);
      teks = c.secondary;
      border = c.secondary.withAlpha(140);
      glow = _ditekan ? c.secondary.withAlpha(90) : null;
    } else if (isBahaya) {
      latar = c.danger.withAlpha(24);
      teks = c.danger;
      border = c.danger.withAlpha(145);
      glow = _ditekan ? c.danger.withAlpha(90) : null;
    } else if (isFungsi) {
      latar = c.surface;
      teks = c.primary;
      border = c.primary.withAlpha(90);
      glow = _ditekan ? c.primary.withAlpha(65) : null;
    } else {
      latar = c.keyBg;
      teks = c.textPrimary;
      border = _ditekan ? c.primary.withAlpha(180) : c.keyBorder;
      glow = _ditekan ? c.primary.withAlpha(55) : null;
    }

    final cut = widget.kecil ? 8.0 : 12.0;
    final bentuk = BeveledRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(cut),
        bottomRight: Radius.circular(cut),
      ),
      side: BorderSide(color: border, width: isSamaDengan ? 1.5 : 1.1),
    );

    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(widget.kecil ? 3.5 : 4.5),
        child: AnimatedScale(
          scale: _ditekan ? 0.94 : 1.0,
          duration: const Duration(milliseconds: 80),
          child: DecoratedBox(
            decoration: ShapeDecoration(
              color: latar,
              shape: bentuk,
              shadows: glow != null
                  ? [
                      BoxShadow(
                        color: glow,
                        blurRadius: isSamaDengan ? 14 : 10,
                        spreadRadius: isSamaDengan ? 0.5 : 0,
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              shape: bentuk,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                splashColor: teks.withAlpha(45),
                highlightColor: teks.withAlpha(20),
                onTapDown: (_) => setState(() => _ditekan = true),
                onTapUp: (_) => setState(() => _ditekan = false),
                onTapCancel: () => setState(() => _ditekan = false),
                onTap: () {
                  if (isSamaDengan) {
                    HapticFeedback.mediumImpact();
                  } else {
                    HapticFeedback.lightImpact();
                  }
                  widget.onTekan();
                },
                child: Stack(
                  children: [
                    // Aksen mikro HUD di sudut kanan atas untuk tombol spesial
                    if (isOperator || isBahaya || isSamaDengan)
                      Positioned(
                        top: 5,
                        right: 6,
                        child: Container(
                          width: 10,
                          height: 2,
                          color: isSamaDengan
                              ? c.onPrimary.withAlpha(140)
                              : teks.withAlpha(160),
                        ),
                      ),
                    Center(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: widget.kecil
                              ? 16
                              : (label == '00' ? 21 : 24),
                          fontWeight: isSamaDengan || isOperator || isBahaya
                              ? FontWeight.w800
                              : FontWeight.w600,
                          letterSpacing: 0.8,
                          color: teks,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}