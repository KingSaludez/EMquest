import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';

/// Paints the scene for an [AvatarBackground] tier behind the character.
///
/// Scenes get progressively fancier with the tier:
/// * `basic`   — plain sky + sun
/// * `good`    — sky, clouds, rolling hills
/// * `better`  — sunset, silhouette hills, birds
/// * `amazing` — rainbow, fluffy clouds, flowery hill
/// * `fabulous`— glowing neon night city
/// * `epic`    — deep space with planets & nebula
/// * `legendary`— aurora borealis over mountains
///
/// Must be placed in a bounded box (Stack/Positioned.fill/ClipRRect).
class AvatarBackgroundView extends StatelessWidget {
  const AvatarBackgroundView({super.key, required this.background});

  final AvatarBackground background;

  @override
  Widget build(BuildContext context) =>
      SizedBox.expand(child: CustomPaint(painter: _ScenePainter(background)));
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.bg);

  final AvatarBackground bg;

  static Paint _fill(Color c) => Paint()..color = c;

  static Shader _vGradient(Rect r, List<Color> colors) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: colors,
  ).createShader(r);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;
    final rect = Offset.zero & size;
    final rnd = math.Random(bg.index * 977 + 13);

    switch (bg) {
      case AvatarBackground.none:
        break;
      case AvatarBackground.basic:
        _basic(canvas, rect, w, h);
        break;
      case AvatarBackground.good:
        _good(canvas, rect, w, h);
        break;
      case AvatarBackground.better:
        _better(canvas, rect, w, h, rnd);
        break;
      case AvatarBackground.amazing:
        _amazing(canvas, rect, w, h);
        break;
      case AvatarBackground.fabulous:
        _fabulous(canvas, rect, w, h, rnd);
        break;
      case AvatarBackground.epic:
        _epic(canvas, rect, w, h, rnd);
        break;
      case AvatarBackground.legendary:
        _legendary(canvas, rect, w, h, rnd);
        break;
    }
  }

  // ---- Basic: plain sky + sun ----------------------------------------------
  void _basic(Canvas canvas, Rect rect, double w, double h) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF79C7FF),
          Color(0xFFDDF3FF),
        ]),
    );
    final sunC = Offset(w * 0.76, h * 0.24);
    final r = math.min(w, h) * 0.13;
    canvas.drawCircle(
      sunC,
      r * 1.9,
      _fill(const Color(0xFFFFE082).withValues(alpha: 0.35)),
    );
    canvas.drawCircle(sunC, r, _fill(const Color(0xFFFFD54F)));
    canvas.drawCircle(sunC, r * 0.78, _fill(const Color(0xFFFFE9A3)));
  }

  // ---- Good: sky, sun, clouds, rolling hills -------------------------------
  void _good(Canvas canvas, Rect rect, double w, double h) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF6EC6FF),
          Color(0xFFEAF9FF),
        ]),
    );
    // Sun.
    final sunC = Offset(w * 0.2, h * 0.2);
    final r = math.min(w, h) * 0.1;
    canvas.drawCircle(
      sunC,
      r * 2.1,
      _fill(const Color(0xFFFFE082).withValues(alpha: 0.3)),
    );
    canvas.drawCircle(sunC, r, _fill(const Color(0xFFFFD54F)));
    // Clouds.
    _cloud(canvas, Offset(w * 0.68, h * 0.22), w * 0.14, 1.0);
    _cloud(canvas, Offset(w * 0.32, h * 0.4), w * 0.1, 0.8);
    // Rolling hills.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.3, h * 1.04),
        width: w * 1.4,
        height: h * 0.52,
      ),
      _fill(const Color(0xFF66C36A)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.85, h * 1.1),
        width: w * 1.3,
        height: h * 0.5,
      ),
      _fill(const Color(0xFF4CAF50)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.94, w, h * 0.06),
      _fill(const Color(0xFF43A047)),
    );
  }

  // ---- Better: sunset, silhouette hills, birds -----------------------------
  void _better(Canvas canvas, Rect rect, double w, double h, math.Random rnd) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF4A2E8F),
          Color(0xFFD2548C),
          Color(0xFFFFB26B),
        ]),
    );
    // Low sun with glow.
    final sunC = Offset(w * 0.5, h * 0.68);
    final r = math.min(w, h) * 0.17;
    canvas.drawCircle(
      sunC,
      r * 2.2,
      _fill(const Color(0xFFFFDCA8).withValues(alpha: 0.28)),
    );
    canvas.drawCircle(sunC, r, _fill(const Color(0xFFFFE7A8)));
    // A few early stars.
    for (var i = 0; i < 14; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h * 0.4;
      canvas.drawCircle(
        Offset(x, y),
        0.8 + rnd.nextDouble() * 1.6,
        _fill(Colors.white.withValues(alpha: 0.6 + rnd.nextDouble() * 0.4)),
      );
    }
    // Birds.
    for (final (bx, by, bs) in [
      (0.22, 0.3, 1.0),
      (0.32, 0.24, 0.75),
      (0.7, 0.34, 0.85),
    ]) {
      final p = Offset(w * bx, h * by);
      final u = w * 0.035 * bs;
      final bird = Path()
        ..moveTo(p.dx - u, p.dy)
        ..quadraticBezierTo(
          p.dx - u * 0.4,
          p.dy - u * 0.7,
          p.dx,
          p.dy - u * 0.1,
        )
        ..quadraticBezierTo(p.dx + u * 0.4, p.dy - u * 0.7, p.dx + u, p.dy);
      canvas.drawPath(
        bird,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, w * 0.008)
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF3A2260),
      );
    }
    // Silhouette hills.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.2, h * 1.06),
        width: w * 1.3,
        height: h * 0.5,
      ),
      _fill(const Color(0xFF35205C)),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.9, h * 1.1),
        width: w * 1.4,
        height: h * 0.52,
      ),
      _fill(const Color(0xFF2A184D)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.93, w, h * 0.07),
      _fill(const Color(0xFF241445)),
    );
  }

  // ---- Amazing: rainbow, clouds, flowery hill --------------------------------
  void _amazing(Canvas canvas, Rect rect, double w, double h) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF45B6FE),
          Color(0xFFD6F3FF),
        ]),
    );
    // Sun in the corner.
    final sunC = Offset(w * 0.14, h * 0.16);
    final r = math.min(w, h) * 0.1;
    canvas.drawCircle(
      sunC,
      r * 2.2,
      _fill(const Color(0xFFFFE082).withValues(alpha: 0.35)),
    );
    canvas.drawCircle(sunC, r, _fill(const Color(0xFFFFEB3B)));

    // Rainbow arcs springing from the bottom.
    const bands = [
      Color(0xFFEF5350),
      Color(0xFFFFA726),
      Color(0xFFFFEE58),
      Color(0xFF66BB6A),
      Color(0xFF42A5F5),
      Color(0xFF5C6BC0),
      Color(0xFFAB47BC),
    ];
    final cx = w * 0.5;
    final cy = h * 1.25;
    final maxR = math.max(w, h) * 1.15;
    final bandW = maxR * 0.06;
    for (var i = 0; i < bands.length; i++) {
      final rr = maxR - i * bandW;
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: rr),
        math.pi,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = bandW
          ..color = bands[i].withValues(alpha: 0.72),
      );
    }

    // Fluffy clouds.
    _cloud(canvas, Offset(w * 0.74, h * 0.2), w * 0.15, 1.0);
    _cloud(canvas, Offset(w * 0.3, h * 0.42), w * 0.1, 0.75);

    // Flowery green hill.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 1.16),
        width: w * 1.6,
        height: h * 0.55,
      ),
      _fill(const Color(0xFF6FBF52)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.9, w, h * 0.1),
      _fill(const Color(0xFF57A94A)),
    );
    // Flowers.
    const petals = [
      Color(0xFFFFE082),
      Color(0xFFF48FB1),
      Color(0xFFCE93D8),
      Colors.white,
    ];
    for (var i = 0; i < 10; i++) {
      final x = (i + 0.5) / 10 * w + (i.isEven ? -w * 0.02 : w * 0.02);
      final y = h * (0.93 + (i % 3) * 0.022);
      canvas.drawCircle(
        Offset(x, y),
        math.max(1.5, w * 0.012),
        _fill(petals[i % petals.length]),
      );
      canvas.drawCircle(
        Offset(x, y),
        math.max(0.8, w * 0.005),
        _fill(const Color(0xFFFFB300)),
      );
    }
  }

  // ---- Fabulous: glowing neon night city -------------------------------------
  void _fabulous(
    Canvas canvas,
    Rect rect,
    double w,
    double h,
    math.Random rnd,
  ) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF160B33),
          Color(0xFF3A1266),
          Color(0xFF621B84),
        ]),
    );
    // Stars.
    for (var i = 0; i < 34; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h * 0.6;
      canvas.drawCircle(
        Offset(x, y),
        0.7 + rnd.nextDouble() * 1.5,
        _fill(Colors.white.withValues(alpha: 0.4 + rnd.nextDouble() * 0.6)),
      );
    }
    // Crescent moon.
    final moonC = Offset(w * 0.8, h * 0.18);
    final mr = math.min(w, h) * 0.1;
    canvas.drawCircle(
      moonC,
      mr * 1.7,
      _fill(const Color(0xFFFDE68A).withValues(alpha: 0.16)),
    );
    canvas.drawCircle(moonC, mr, _fill(const Color(0xFFFDE68A)));
    canvas.drawCircle(
      moonC + Offset(-mr * 0.4, -mr * 0.25),
      mr,
      _fill(const Color(0xFF241046)),
    );

    // Skyline.
    const towerColors = [
      Color(0xFF2B1157),
      Color(0xFF351766),
      Color(0xFF241046),
    ];
    const windowGlow = [
      Color(0xFFFF4FD8),
      Color(0xFF33E1FF),
      Color(0xFFFFD166),
    ];
    var x = -w * 0.03;
    var i = 0;
    while (x < w) {
      final bw = w * (0.1 + rnd.nextDouble() * 0.1);
      final bh = h * (0.2 + rnd.nextDouble() * 0.28);
      final top = h - bh;
      canvas.drawRect(
        Rect.fromLTWH(x, top, bw, bh),
        _fill(towerColors[i % towerColors.length]),
      );
      // Lit windows.
      final cols = math.max(2, (bw / (w * 0.05)).floor());
      final rows = math.max(2, (bh / (h * 0.07)).floor());
      for (var c = 0; c < cols; c++) {
        for (var rIdx = 0; rIdx < rows; rIdx++) {
          if (rnd.nextDouble() < 0.45) continue;
          final wx = x + bw * (0.18 + c * 0.64 / cols);
          final wy = top + bh * (0.12 + rIdx * 0.8 / rows);
          canvas.drawRect(
            Rect.fromCenter(
              center: Offset(wx, wy),
              width: math.max(2, bw * 0.14),
              height: math.max(2, h * 0.022),
            ),
            _fill(windowGlow[(i + c + rIdx) % windowGlow.length]),
          );
        }
      }
      x += bw * 1.04;
      i++;
    }
    // Neon ground line with glow.
    canvas.drawRect(
      Rect.fromLTWH(0, h - h * 0.03, w, h * 0.03),
      _fill(const Color(0xFF120724)),
    );
    canvas.drawLine(
      Offset(0, h - h * 0.03),
      Offset(w, h - h * 0.03),
      Paint()
        ..strokeWidth = math.max(2, h * 0.014)
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFF2FB3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawLine(
      Offset(0, h - h * 0.03),
      Offset(w, h - h * 0.03),
      Paint()
        ..strokeWidth = math.max(1, h * 0.006)
        ..color = const Color(0xFFFF9BE2),
    );
  }

  // ---- Epic: deep space, planet, nebula ---------------------------------------
  void _epic(Canvas canvas, Rect rect, double w, double h, math.Random rnd) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF05030F),
          Color(0xFF101B4D),
          Color(0xFF1B1150),
        ]),
    );
    // Nebula clouds.
    for (final (nx, ny, nr, c) in [
      (0.25, 0.3, 0.5, Color(0xFFE040FB)),
      (0.78, 0.62, 0.55, Color(0xFF00E5FF)),
      (0.55, 0.15, 0.4, Color(0xFF7C4DFF)),
    ]) {
      final c0 = Offset(w * nx, h * ny);
      final rad = math.max(w, h) * nr;
      canvas.drawCircle(
        c0,
        rad,
        Paint()
          ..shader = RadialGradient(
            colors: [c.withValues(alpha: 0.32), c.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: c0, radius: rad)),
      );
    }
    // Stars.
    for (var i = 0; i < 60; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h;
      final sz = 0.6 + rnd.nextDouble() * 2.0;
      canvas.drawCircle(
        Offset(x, y),
        sz,
        _fill(Colors.white.withValues(alpha: 0.5 + rnd.nextDouble() * 0.5)),
      );
      if (sz > 2.0) {
        // Sparkle cross on the biggest stars.
        final p = Paint()
          ..strokeWidth = 0.8
          ..strokeCap = StrokeCap.round
          ..color = Colors.white.withValues(alpha: 0.7);
        canvas.drawLine(Offset(x - sz * 2, y), Offset(x + sz * 2, y), p);
        canvas.drawLine(Offset(x, y - sz * 2), Offset(x, y + sz * 2), p);
      }
    }
    // Ringed planet.
    final pc = Offset(w * 0.74, h * 0.3);
    final pr = math.min(w, h) * 0.16;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = pr * 0.22
      ..color = const Color(0xFFB39DDB).withValues(alpha: 0.85);
    canvas.save();
    canvas.translate(pc.dx, pc.dy);
    canvas.rotate(-0.5);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: pr * 3.2, height: pr * 1.0),
      ring,
    );
    canvas.restore();
    canvas.drawCircle(
      pc,
      pr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(const Color(0xFF7C4DFF), Colors.white, 0.25)!,
            const Color(0xFF3A1C71),
          ],
        ).createShader(Rect.fromCircle(center: pc, radius: pr)),
    );
    canvas.drawArc(
      Rect.fromCircle(center: pc, radius: pr),
      math.pi * 0.6,
      math.pi * 0.9,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = pr * 0.16
        ..color = Colors.black.withValues(alpha: 0.25),
    );
    // Small moon.
    final mc = Offset(w * 0.2, h * 0.68);
    final mr = math.min(w, h) * 0.055;
    canvas.drawCircle(mc, mr, _fill(const Color(0xFFCFD8DC)));
    canvas.drawCircle(
      mc + Offset(-mr * 0.3, mr * 0.2),
      mr * 0.24,
      _fill(const Color(0xFF90A4AE)),
    );
    canvas.drawCircle(
      mc + Offset(mr * 0.35, -mr * 0.25),
      mr * 0.16,
      _fill(const Color(0xFF90A4AE)),
    );
    // Comet streak.
    final start = Offset(w * 0.1, h * 0.14);
    final end = Offset(w * 0.34, h * 0.3);
    canvas.drawLine(
      start,
      end,
      Paint()
        ..strokeWidth = math.max(1.5, w * 0.01)
        ..strokeCap = StrokeCap.round
        ..shader =
            LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0),
                Colors.white.withValues(alpha: 0.9),
              ],
            ).createShader(
              Rect.fromLTWH(
                start.dx,
                start.dy,
                end.dx - start.dx,
                end.dy - start.dy,
              ),
            ),
    );
    canvas.drawCircle(end, math.max(1.5, w * 0.014), _fill(Colors.white));
  }

  // ---- Legendary: aurora over mountains ---------------------------------------
  void _legendary(
    Canvas canvas,
    Rect rect,
    double w,
    double h,
    math.Random rnd,
  ) {
    canvas.drawRect(
      rect,
      Paint()
        ..shader = _vGradient(rect, const [
          Color(0xFF040718),
          Color(0xFF0A1240),
          Color(0xFF132A5E),
        ]),
    );
    // Stars.
    for (var i = 0; i < 48; i++) {
      final x = rnd.nextDouble() * w;
      final y = rnd.nextDouble() * h * 0.75;
      canvas.drawCircle(
        Offset(x, y),
        0.6 + rnd.nextDouble() * 1.7,
        _fill(Colors.white.withValues(alpha: 0.4 + rnd.nextDouble() * 0.6)),
      );
    }
    // Aurora ribbons.
    final aurora = [Color(0xFF4ADE80), Color(0xFF22D3EE), Color(0xFFA78BFA)];
    for (var i = 0; i < aurora.length; i++) {
      final baseY = h * (0.18 + i * 0.11);
      final path = Path()..moveTo(-w * 0.05, baseY);
      final amp = h * 0.07;
      for (var seg = 1; seg <= 6; seg++) {
        final x0 = -w * 0.05 + w * 1.1 * (seg - 0.5) / 6;
        final x1 = -w * 0.05 + w * 1.1 * seg / 6;
        final y1 = baseY + math.sin(seg * 1.7 + i * 2.1) * amp;
        path.quadraticBezierTo(
          x0,
          baseY - math.cos(seg * 1.3 + i) * amp,
          x1,
          y1,
        );
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = h * 0.06
          ..strokeCap = StrokeCap.round
          ..color = aurora[i].withValues(alpha: 0.4)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
      );
    }
    // Glowing moon.
    final moonC = Offset(w * 0.8, h * 0.18);
    final mr = math.min(w, h) * 0.1;
    canvas.drawCircle(
      moonC,
      mr * 2.4,
      _fill(const Color(0xFFE3F2FD).withValues(alpha: 0.14)),
    );
    canvas.drawCircle(moonC, mr, _fill(const Color(0xFFF5F7FA)));
    canvas.drawCircle(
      moonC + Offset(mr * 0.3, -mr * 0.2),
      mr * 0.85,
      _fill(const Color(0xFF0A1240)),
    );

    // Mountains.
    _mountain(canvas, w * 0.1, h, w * 0.55, h * 0.42, const Color(0xFF101A3A));
    _mountain(canvas, w * 0.72, h, w * 0.7, h * 0.36, const Color(0xFF0B1230));
    _mountain(canvas, w * 0.45, h, w * 0.62, h * 0.3, const Color(0xFF080D24));
    // Snow caps.
    _snowCap(canvas, w * 0.1, h - h * 0.42, w * 0.55 * 0.26, h * 0.42);
    _snowCap(canvas, w * 0.72, h - h * 0.36, w * 0.7 * 0.24, h * 0.36);
    // Shooting star.
    final start = Offset(w * 0.62, h * 0.1);
    final end = Offset(w * 0.34, h * 0.26);
    canvas.drawLine(
      start,
      end,
      Paint()
        ..strokeWidth = math.max(1.5, w * 0.01)
        ..strokeCap = StrokeCap.round
        ..shader =
            LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromLTWH(
                end.dx,
                end.dy,
                start.dx - end.dx,
                start.dy - end.dy,
              ),
            ),
    );
  }

  // ---- Shared scene pieces ----------------------------------------------------
  /// A soft cartoon cloud made of overlapping circles.
  void _cloud(Canvas canvas, Offset c, double size, double scale) {
    final p = _fill(Colors.white.withValues(alpha: 0.92));
    canvas.drawOval(
      Rect.fromCenter(
        center: c,
        width: size * 2.0 * scale,
        height: size * 0.8 * scale,
      ),
      p,
    );
    canvas.drawCircle(
      c + Offset(-size * 0.5 * scale, -size * 0.16 * scale),
      size * 0.46 * scale,
      p,
    );
    canvas.drawCircle(
      c + Offset(size * 0.15 * scale, -size * 0.3 * scale),
      size * 0.56 * scale,
      p,
    );
    canvas.drawCircle(
      c + Offset(size * 0.7 * scale, -size * 0.1 * scale),
      size * 0.4 * scale,
      p,
    );
  }

  /// A triangle mountain rising from the bottom edge.
  void _mountain(
    Canvas canvas,
    double cx,
    double baseY,
    double width,
    double height,
    Color color,
  ) {
    final path = Path()
      ..moveTo(cx - width / 2, baseY)
      ..lineTo(cx, baseY - height)
      ..lineTo(cx + width / 2, baseY)
      ..close();
    canvas.drawPath(path, _fill(color));
  }

  /// A little snow triangle near a mountain peak.
  void _snowCap(
    Canvas canvas,
    double cx,
    double peakY,
    double width,
    double height,
  ) {
    final path = Path()
      ..moveTo(cx - width / 2, peakY + height * 0.28)
      ..lineTo(cx, peakY)
      ..lineTo(cx + width / 2, peakY + height * 0.28)
      ..lineTo(cx + width * 0.22, peakY + height * 0.18)
      ..lineTo(cx + width * 0.1, peakY + height * 0.3)
      ..lineTo(cx - width * 0.12, peakY + height * 0.16)
      ..lineTo(cx - width * 0.24, peakY + height * 0.3)
      ..close();
    canvas.drawPath(
      path,
      _fill(const Color(0xFFE8EEF8).withValues(alpha: 0.92)),
    );
  }

  @override
  bool shouldRepaint(covariant _ScenePainter old) => old.bg != bg;
}
