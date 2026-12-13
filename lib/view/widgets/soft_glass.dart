import 'dart:ui';

import 'package:flutter/material.dart';

/// Token visual Soft Gradient Glass v2.2.
class SoftGlass {
  static const emerald = Color(0xFF075B48);
  static const green = Color(0xFF358D69);
  static const mint = Color(0xFF9DD9C5);
  static const lime = Color(0xFFC9F58F);
  static const canvas = Color(0xFFEDF5EB);
  static const ink = Color(0xFF153B2C);
  static const muted = Color(0xFF50685E);
}

class GlassBackground extends StatelessWidget {
  final Widget child;
  final bool light;
  const GlassBackground({super.key, required this.child, this.light = false});
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: light
                ? const [
                    Color(0xFFB8E1CD),
                    Color(0xFFD1EBDD),
                    Color(0xFFE0F1E9),
                    SoftGlass.canvas,
                    Color(0xFFDCEFD2),
                  ]
                : const [
                    SoftGlass.emerald,
                    SoftGlass.green,
                    SoftGlass.mint,
                    SoftGlass.canvas,
                    Color(0xFFDCEFD2),
                  ],
            stops: const [0, .24, .47, .68, 1],
          ),
        ),
      ),
      const Positioned.fill(
        child: IgnorePointer(child: CustomPaint(painter: _GlassWaves())),
      ),
      child,
    ],
  );
}

class _GlassWaves extends CustomPainter {
  const _GlassWaves();
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final p = Path()
      ..moveTo(w, h * .04)
      ..cubicTo(w * .23, h * .09, w * .79, h * .35, 0, h * .39)
      ..lineTo(0, h * .52)
      ..cubicTo(w * .6, h * .45, w * .45, h * .23, w, h * .24)
      ..close();
    canvas.drawPath(
      p,
      Paint()..color = const Color(0xFFC9F58F).withValues(alpha: .13),
    );
    final q = Path()
      ..moveTo(0, h * .91)
      ..cubicTo(w * .45, h * .7, w * .7, h * .98, w, h * .82)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(q, Paint()..color = SoftGlass.mint.withValues(alpha: .36));
  }

  @override
  bool shouldRepaint(covariant _GlassWaves oldDelegate) => false;
}

/// Blur selektif: gunakan hanya pada kartu utama dan navigasi.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final bool dark, blur;
  final double radius;
  final EdgeInsetsGeometry padding;
  const GlassSurface({
    super.key,
    required this.child,
    this.dark = false,
    this.blur = false,
    this.radius = 24,
    this.padding = const EdgeInsets.all(16),
  });
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? [
                  Colors.white.withValues(alpha: .24),
                  SoftGlass.emerald.withValues(alpha: .42),
                ]
              : [
                  Colors.white.withValues(alpha: .88),
                  Colors.white.withValues(alpha: .61),
                ],
        ),
        border: Border.all(color: Colors.white.withValues(alpha: .65)),
      ),
      child: child,
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: [
          BoxShadow(
            color: SoftGlass.emerald.withValues(alpha: .08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: blur
            ? BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                child: panel,
              )
            : panel,
      ),
    );
  }
}
