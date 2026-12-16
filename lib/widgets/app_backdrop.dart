import 'package:flutter/material.dart';

/// Branded page backdrop.
///
/// Dark mode keeps the deep blue night sky. Light mode uses a clean white
/// surface with a faint diamond lattice, matching the class handout style.
/// The welcome screen keeps its full cosmic artwork.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, this.child, this.forceDark = false});

  final Widget? child;

  /// Used by the avatar studio, which is intentionally a dark design canvas.
  final bool forceDark;

  @override
  Widget build(BuildContext context) {
    final dark = forceDark || Theme.of(context).brightness == Brightness.dark;

    if (dark) {
      return DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF06071A), Color(0xFF0A0A28), Color(0xFF0D0D33)],
            stops: [0.0, 0.55, 1.0],
          ),
        ),
        child: child,
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 1.15,
              colors: [Colors.white, Color(0xFFF6F8FC), Color(0xFFEBEFF6)],
            ),
          ),
        ),
        const CustomPaint(painter: _DiamondLatticePainter()),
        ?child,
      ],
    );
  }
}

/// Very faint diagonal lattice, like the patterned paper in the handout.
class _DiamondLatticePainter extends CustomPainter {
  const _DiamondLatticePainter();

  @override
  void paint(Canvas canvas, Size size) {
    const step = 46.0;
    final line = Paint()
      ..color = const Color(0xFFDDE4EF).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), line);
      canvas.drawLine(Offset(x, 0), Offset(x - size.height, size.height), line);
    }

    final rect = Offset.zero & size;
    final highlight = Paint()
      ..shader = const RadialGradient(
        radius: 0.85,
        colors: [Colors.white, Color(0x00FFFFFF)],
      ).createShader(rect);
    canvas.drawRect(rect, highlight);
  }

  @override
  bool shouldRepaint(covariant _DiamondLatticePainter oldDelegate) => false;
}
