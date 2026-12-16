import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/models.dart';
import '../models/avatar_outfit.dart';
import 'avatar_backgrounds.dart';

/// Chibi character in the style of the Kai & Lia character sheets.
///
/// By default the character wears a plain T-shirt, shorts and slippers.
/// Every other piece (hoodie, jacket, cargo pants, sneakers, backpack,
/// theme headwear, accessory) is an optional choice from the creator.
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    super.key,
    this.style,
    required this.color,
    required this.accessory,
    required this.hair,
    required this.skin,
    required this.hairColor,
    this.top = AvatarTop.tshirt,
    this.bottom = AvatarBottom.shorts,
    this.shoes = AvatarShoes.slippers,
    this.backpack = AvatarBackpack.none,
    this.size = 120,
  });

  /// Optional themed headwear (astronaut, robot, ...). null = none.
  final AvatarStyle? style;
  final int color;
  final AvatarAccessory accessory;
  final AvatarHair hair;
  final int skin;
  final int hairColor;
  final AvatarTop top;
  final AvatarBottom bottom;
  final AvatarShoes shoes;
  final AvatarBackpack backpack;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _AvatarPainter(
      style,
      Color(color),
      accessory,
      hair,
      Color(skin),
      Color(hairColor),
      top,
      bottom,
      shoes,
      backpack,
    ),
  );
}

/// Hero display of the created character: gently floats above a
/// glowing platform with an aura behind it.
class CharacterShowcase extends StatefulWidget {
  const CharacterShowcase({
    super.key,
    this.style,
    required this.color,
    required this.accessory,
    required this.hair,
    required this.skin,
    required this.hairColor,
    this.top = AvatarTop.tshirt,
    this.bottom = AvatarBottom.shorts,
    this.shoes = AvatarShoes.slippers,
    this.backpack = AvatarBackpack.none,
    this.size = 220,
    this.background = AvatarBackground.none,
    this.label,
    this.subtitle,
    this.labelColor,
    this.subtitleColor,
  });

  final AvatarStyle? style;
  final int color;
  final AvatarAccessory accessory;
  final AvatarHair hair;
  final int skin;
  final int hairColor;
  final AvatarTop top;
  final AvatarBottom bottom;
  final AvatarShoes shoes;
  final AvatarBackpack backpack;
  final double size;

  /// Optional scene painted behind the character (none = cosmic page).
  final AvatarBackground background;
  final String? label;
  final String? subtitle;
  final Color? labelColor;
  final Color? subtitleColor;

  @override
  State<CharacterShowcase> createState() => _CharacterShowcaseState();
}

class _CharacterShowcaseState extends State<CharacterShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(widget.color);
    final s = widget.size;

    final bg = widget.background;
    final stage = SizedBox(
      width: s,
      height: s * 1.12,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOut.transform(_controller.value);
          return Transform.translate(
            offset: Offset(0, -s * 0.045 * t),
            child: child,
          );
        },
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (bg != AvatarBackground.none)
              Positioned.fill(child: AvatarBackgroundView(background: bg)),
            // Aura behind the character.
            Container(
              width: s * 0.98,
              height: s * 0.98,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    color.withValues(alpha: 0.38),
                    color.withValues(alpha: 0.06),
                    color.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
            CharacterAvatar(
              style: widget.style,
              color: widget.color,
              accessory: widget.accessory,
              hair: widget.hair,
              skin: widget.skin,
              hairColor: widget.hairColor,
              top: widget.top,
              bottom: widget.bottom,
              shoes: widget.shoes,
              backpack: widget.backpack,
              size: s * 0.96,
            ),
          ],
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (bg != AvatarBackground.none)
          ClipRRect(borderRadius: BorderRadius.circular(s * 0.09), child: stage)
        else
          stage,
        // Glowing platform under the feet.
        Container(
          width: s * 0.52,
          height: s * 0.09,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.65),
                color.withValues(alpha: 0.12),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.55),
                blurRadius: 22,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        if (widget.label != null) ...[
          SizedBox(height: s * 0.06),
          Text(
            widget.label!,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color:
                  widget.labelColor ??
                  (theme.brightness == Brightness.dark
                      ? Colors.white
                      : theme.colorScheme.onSurface),
              fontWeight: FontWeight.w800,
              shadows: const [Shadow(blurRadius: 8, color: Colors.black54)],
            ),
          ),
        ],
        if (widget.subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            widget.subtitle!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color:
                  widget.subtitleColor ??
                  (theme.brightness == Brightness.dark
                      ? Colors.white70
                      : theme.colorScheme.onSurfaceVariant),
              shadows: const [Shadow(blurRadius: 6, color: Colors.black54)],
            ),
          ),
        ],
      ],
    );
  }
}

/// Draws a classic tiny chibi (à la Roblox/Adopt-Me style base avatars):
/// a big round head taking ~half the height, a small torso, and short
/// stubby rounded limbs. The face is minimal (big eyes, tiny mouth), and
/// the outfit (tee/hoodie/jacket, shorts/pants, shoes, bag, theme
/// headwear, accessory) is layered over the soft body.
class _AvatarPainter extends CustomPainter {
  _AvatarPainter(
    this.style,
    this.color,
    this.accessory,
    this.hair,
    this.skinColor,
    this.hairColor,
    this.top,
    this.bottom,
    this.shoes,
    this.backpack,
  );

  final AvatarStyle? style;
  final Color color;
  final AvatarAccessory accessory;
  final AvatarHair hair;
  final Color skinColor;
  final Color hairColor;
  final AvatarTop top;
  final AvatarBottom bottom;
  final AvatarShoes shoes;
  final AvatarBackpack backpack;

  // ---- Shared palette ------------------------------------------------------
  static const _hoodie = Color(0xFFF7F8FA);
  static const _hoodieShade = Color(0xFFDCE0E6);
  static const _pants = Color(0xFF242A34);
  static const _pantsShade = Color(0xFF171C24);
  static const _shorts = Color(0xFFC9CFDA);
  static const _metal = Color(0xFFB0BEC5);
  static const _metalDark = Color(0xFF78909C);

  Color get _skin => skinColor;
  Color get _skinShade => Color.lerp(skinColor, const Color(0xFF8A4B2A), 0.18)!;
  Color get _hair => hairColor;
  Color get _hairHi => Color.lerp(hairColor, Colors.white, 0.38)!;
  Color get _outline => Color.lerp(skinColor, const Color(0xFF4E2A17), 0.55)!;

  // Vertical layout of the blocky avatar (fractions of the canvas height).
  // Proportions follow the classic Roblox figure: a smaller head, a boxy
  // torso and straight block limbs.
  static const _headCy = 0.235;
  static const _headRx = 0.135;
  static const _headRy = 0.128;
  static const _bodyTop = 0.370;
  static const _bodyBot = 0.645;
  static const _footY = 0.875;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final cx = size.width / 2;
    Offset at(double x, double y) => Offset(cx + x * s, y * s);
    double X(double x) => cx + x * s;
    double Y(double y) => y * s;

    Paint fill(Color c) => Paint()..color = c;
    Paint line(double w, Color c) => Paint()
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = c;
    RRect box(double x, double y, double w, double h, double r) =>
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: at(x, y), width: s * w, height: s * h),
          Radius.circular(s * r),
        );

    final jacket = color;
    final jacketDark = Color.lerp(color, Colors.black, 0.32)!;
    final sleeveColor = Color.lerp(color, Colors.black, 0.28)!;
    final light = Color.lerp(color, Colors.white, 0.5)!;
    final tee = Color.lerp(color, Colors.white, 0.72)!;
    final teeShade = Color.lerp(color, Colors.white, 0.5)!;

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.009
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _outline;

    // Soft aura behind the character.
    final glow = Paint()
      ..shader = RadialGradient(
        colors: [jacket.withValues(alpha: 0.28), jacket.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: at(0, 0.5), radius: s * 0.5));
    canvas.drawCircle(at(0, 0.5), s * 0.5, glow);

    // Hair that falls behind the body (long, ponytail, braids, bob, curls).
    _drawHairBack(canvas, at, s);

    // ---- Backpack (behind the body) ----------------------------------------
    final hasBag = backpack != AvatarBackpack.none;
    final bagColor = backpack == AvatarBackpack.school
        ? const Color(0xFF2B2F36)
        : const Color(0xFFF1E4D3);
    if (hasBag) {
      final bag = box(0, 0.510, 0.270, 0.260, 0.050);
      canvas.drawRRect(bag, fill(bagColor));
      canvas.drawRRect(bag, stroke);
      if (backpack == AvatarBackpack.cute) {
        final hx = at(0.10, 0.565).dx;
        final hy = at(0.10, 0.565).dy;
        final r = s * 0.02;
        final heart = Path()
          ..moveTo(hx, hy + r)
          ..quadraticBezierTo(hx - r * 1.6, hy - r * 0.2, hx, hy - r * 0.65)
          ..quadraticBezierTo(hx + r * 1.6, hy - r * 0.2, hx, hy + r)
          ..close();
        canvas.drawPath(heart, fill(const Color(0xFFFF5C8A)));
      }
    }

    // ---- Legs (straight Roblox blocks) -------------------------------------
    final isShorts = bottom == AvatarBottom.shorts;
    final isJeans = bottom == AvatarBottom.jeans;
    final pantsColor = isJeans ? const Color(0xFF3E5C8C) : _pants;
    const legX = 0.058;
    const legW = 0.104;
    const legTop = _bodyBot;
    const legBottom = _footY;

    // Bare legs (always drawn; trousers cover them).
    for (final dx in const [-1.0, 1.0]) {
      final leg = box(
        dx * legX,
        (legTop + legBottom) / 2,
        legW,
        legBottom - legTop,
        0.018,
      );
      canvas.drawRRect(leg, fill(_skin));
      canvas.drawRRect(leg, stroke);
    }

    if (bottom == AvatarBottom.skirt) {
      // Flared skirt over the bare legs.
      final skirtColor = Color.lerp(color, Colors.white, 0.42)!;
      final skirt = Path()
        ..moveTo(X(-0.105), Y(0.638))
        ..lineTo(X(-0.178), Y(0.755))
        ..lineTo(X(0.178), Y(0.755))
        ..lineTo(X(0.105), Y(0.638))
        ..close();
      canvas.drawPath(skirt, fill(skirtColor));
      for (final dx in const [-0.14, -0.07, 0.0, 0.07, 0.14]) {
        canvas.drawLine(
          Offset(X(dx * 0.6), Y(0.646)),
          Offset(X(dx), Y(0.748)),
          Paint()
            ..strokeWidth = s * 0.006
            ..strokeCap = StrokeCap.round
            ..color = Color.lerp(skirtColor, Colors.black, 0.16)!,
        );
      }
      canvas.drawPath(skirt, stroke);
    } else if (isShorts) {
      // Hip block + short leg blocks.
      for (final dx in const [-1.0, 1.0]) {
        final shortLeg = box(dx * legX, 0.695, legW + 0.014, 0.100, 0.016);
        canvas.drawRRect(shortLeg, fill(_shorts));
        canvas.drawRRect(shortLeg, stroke);
      }
      final hips = box(0, 0.652, 0.235, 0.055, 0.016);
      canvas.drawRRect(hips, fill(_shorts));
      canvas.drawRRect(hips, stroke);
    } else {
      // Full-length trousers.
      for (final dx in const [-1.0, 1.0]) {
        final leg = box(
          dx * legX,
          (legTop + legBottom) / 2,
          legW + 0.008,
          legBottom - legTop,
          0.018,
        );
        canvas.drawRRect(leg, fill(pantsColor));
        canvas.save();
        canvas.clipRRect(leg);
        canvas.drawRect(
          Rect.fromLTRB(
            X(dx * legX + 0.018),
            Y(0.66),
            X(dx * legX + 0.07),
            Y(0.90),
          ),
          fill(Color.lerp(pantsColor, Colors.black, 0.22)!),
        );
        canvas.restore();
        canvas.drawRRect(leg, stroke);
        if (bottom == AvatarBottom.cargoPants) {
          final pocket = box(dx * 0.075, 0.760, 0.050, 0.055, 0.010);
          canvas.drawRRect(pocket, fill(_pantsShade));
          canvas.drawRRect(pocket, stroke);
        }
      }
      final hips = box(0, 0.652, 0.235, 0.060, 0.016);
      canvas.drawRRect(hips, fill(pantsColor));
      canvas.drawRRect(hips, stroke);
    }

    // ---- Shoes (chunky, under the feet) ------------------------------------
    for (final dx in const [-1.0, 1.0]) {
      _drawShoe(canvas, at, s, dx, stroke, jacket);
    }

    // ---- Neck ---------------------------------------------------------------
    final neck = box(0, 0.355, 0.078, 0.055, 0.012);
    canvas.drawRRect(neck, fill(_skinShade));
    canvas.drawRRect(neck, stroke);

    // ---- Torso (a straight block, like a Roblox avatar) --------------------
    final isTee = top == AvatarTop.tshirt;
    final isJacket = top == AvatarTop.jacket;
    final bodyBase = isTee ? tee : _hoodie;

    final torso = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: at(0, (_bodyTop + _bodyBot) / 2),
        width: s * 0.230,
        height: s * (_bodyBot - _bodyTop),
      ),
      Radius.circular(s * 0.022),
    );
    canvas.drawRRect(torso, fill(bodyBase));
    // Flat side shade so the block reads as 3D without looking round.
    canvas.save();
    canvas.clipRRect(torso);
    canvas.drawRect(
      Rect.fromLTRB(X(0.062), Y(_bodyTop - 0.01), X(0.16), Y(_bodyBot + 0.01)),
      fill(Color.lerp(bodyBase, const Color(0xFF8894A6), 0.30)!),
    );
    canvas.restore();
    canvas.drawRRect(torso, stroke);

    if (isTee) {
      // Collar.
      canvas.drawArc(
        Rect.fromCenter(
          center: at(0, _bodyTop + 0.012),
          width: s * 0.09,
          height: s * 0.045,
        ),
        0,
        math.pi,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.008
          ..color = teeShade,
      );
      // Little chest bolt.
      final b = at(-0.052, 0.500);
      final bolt = Path()
        ..moveTo(b.dx, b.dy - s * 0.026)
        ..lineTo(b.dx + s * 0.020, b.dy - s * 0.026)
        ..lineTo(b.dx + s * 0.005, b.dy)
        ..lineTo(b.dx + s * 0.022, b.dy)
        ..lineTo(b.dx - s * 0.006, b.dy + s * 0.032)
        ..lineTo(b.dx + s * 0.003, b.dy + s * 0.004)
        ..lineTo(b.dx - s * 0.015, b.dy + s * 0.004)
        ..close();
      canvas.drawPath(bolt, fill(jacketDark));
    } else {
      // Hoodie pouch pocket + drawstrings.
      canvas.drawRRect(
        box(0, 0.575, 0.130, 0.050, 0.014),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.008
          ..color = _hoodieShade,
      );
      canvas.drawLine(
        at(0, 0.390),
        at(0, 0.620),
        line(s * 0.006, _hoodieShade),
      );
      for (final dx in const [-1.0, 1.0]) {
        canvas.drawLine(
          at(dx * 0.030, 0.385),
          at(dx * 0.034, 0.455),
          line(s * 0.009, _hoodieShade),
        );
        canvas.drawCircle(at(dx * 0.034, 0.460), s * 0.011, fill(_hoodieShade));
      }
    }

    // ---- Arms (straight blocks with block hands) ---------------------------
    for (final dx in const [-1.0, 1.0]) {
      final sleeveColor2 = isTee ? tee : (isJacket ? sleeveColor : _hoodie);
      // Bare arm block.
      final arm = box(dx * 0.162, 0.515, 0.094, 0.260, 0.014);
      canvas.drawRRect(arm, fill(_skin));
      canvas.drawRRect(arm, stroke);
      // Sleeve overlays the arm: short for a tee, full length otherwise.
      final sleeveH = isTee ? 0.085 : 0.260;
      final sleeve = box(
        dx * 0.162,
        0.385 + sleeveH / 2,
        0.102,
        sleeveH,
        0.016,
      );
      canvas.drawRRect(sleeve, fill(sleeveColor2));
      canvas.drawRRect(sleeve, stroke);
      // Blocky hand.
      final hand = box(dx * 0.162, 0.675, 0.096, 0.062, 0.012);
      canvas.drawRRect(hand, fill(_skin));
      canvas.drawRRect(hand, stroke);

      if (isJacket) {
        // Open jacket panel over the torso.
        final panel = box(dx * 0.088, 0.505, 0.095, 0.270, 0.018);
        canvas.drawRRect(panel, fill(jacket));
        canvas.drawRRect(panel, stroke);
        canvas.drawLine(
          at(dx * 0.045, 0.390),
          at(dx * 0.045, 0.635),
          line(s * 0.008, jacketDark),
        );
      }
    }

    // Backpack straps over the front.
    if (hasBag) {
      final strap = backpack == AvatarBackpack.school
          ? const Color(0xFF1B1E22)
          : const Color(0xFFD9C3A8);
      for (final dx in const [-1.0, 1.0]) {
        canvas.drawLine(
          at(dx * 0.062, 0.380),
          at(dx * 0.078, 0.600),
          line(s * 0.024, strap),
        );
        canvas.drawLine(
          at(dx * 0.062, 0.380),
          at(dx * 0.078, 0.600),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = s * 0.007
            ..color = _outline,
        );
      }
    }

    // ---- Theme chest details (optional) ------------------------------------
    final st = style;
    if (st != null) {
      switch (st) {
        case AvatarStyle.astronaut:
          canvas.drawCircle(at(-0.060, 0.480), s * 0.028, fill(Colors.white));
          canvas.drawCircle(
            at(-0.060, 0.480),
            s * 0.028,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.008
              ..color = jacketDark,
          );
        case AvatarStyle.scientist:
          for (final dx in const [-1.0, 1.0]) {
            final coat = box(dx * 0.083, 0.505, 0.095, 0.260, 0.016);
            canvas.drawRRect(coat, fill(Colors.white));
            canvas.drawRRect(coat, stroke);
          }
        case AvatarStyle.robot:
          final panel = box(0, 0.480, 0.120, 0.055, 0.014);
          canvas.drawRRect(panel, fill(_metalDark));
          canvas.drawRRect(
            panel,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = s * 0.009
              ..color = _outline,
          );
          const leds = [
            Color(0xFF40C4FF),
            Color(0xFF69F0AE),
            Color(0xFFFFC107),
          ];
          for (var i = 0; i < 3; i++) {
            canvas.drawCircle(
              at(-0.03 + i * 0.03, 0.480),
              s * 0.012,
              fill(leds[i]),
            );
          }
        case AvatarStyle.alien:
          canvas.drawCircle(
            at(-0.060, 0.480),
            s * 0.024,
            fill(const Color(0xFF8BC34A)),
          );
          canvas.drawCircle(
            at(-0.060, 0.480),
            s * 0.011,
            fill(const Color(0xFFDCE775)),
          );
        case AvatarStyle.cyborg:
          final sleeve = box(0.162, 0.505, 0.102, 0.240, 0.014);
          canvas.drawRRect(sleeve, fill(_metal));
          canvas.drawRRect(sleeve, stroke);
          for (var i = 0; i < 3; i++) {
            canvas.drawLine(
              at(0.136, 0.450 + i * 0.035),
              at(0.188, 0.455 + i * 0.035),
              line(s * 0.007, _metalDark),
            );
          }
        case AvatarStyle.explorer:
          for (final dx in const [-1.0, 1.0]) {
            final vest = box(dx * 0.085, 0.505, 0.092, 0.250, 0.016);
            canvas.drawRRect(vest, fill(const Color(0xFFA1887F)));
            canvas.drawRRect(vest, stroke);
          }
      }
    }

    // ---- Head (big & round) -------------------------------------------------
    final headC = at(0, _headCy);
    final rx = s * _headRx;
    final ry = s * _headRy;
    final headR = s * ((_headRx + _headRy) / 2); // for headwear/accessories.
    _drawHead(canvas, headC, rx, ry, s);

    // ---- Theme headwear (optional) -----------------------------------------
    if (st != null) {
      switch (st) {
        case AvatarStyle.astronaut:
          _astronautHelmet(canvas, headC, headR, s, light);
        case AvatarStyle.scientist:
          _glasses(canvas, headC, headR);
        case AvatarStyle.robot:
          _robotHeadband(canvas, headC, headR, s, light);
        case AvatarStyle.alien:
          _alienCap(canvas, headC, headR, s);
        case AvatarStyle.cyborg:
          _cyborgFacePlate(canvas, headC, headR, s);
        case AvatarStyle.explorer:
          _safariHat(canvas, headC, headR, s);
      }
    }

    // ---- Accessory on top ---------------------------------------------------
    _drawAccessory(canvas, headC, headR, s, stroke);
  }

  // ---- Small body parts ----------------------------------------------------

  Paint fill(Color c) => Paint()..color = c;

  /// Blocky shoe with a white sole, like a Roblox foot.
  void _drawShoe(
    Canvas canvas,
    Offset Function(double, double) at,
    double s,
    double dx,
    Paint stroke,
    Color accent,
  ) {
    final x = dx * 0.058;
    // White sole.
    final sole = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: at(x, 0.916),
        width: s * 0.124,
        height: s * 0.026,
      ),
      Radius.circular(s * 0.008),
    );
    canvas.drawRRect(sole, fill(const Color(0xFFF4F5F7)));
    canvas.drawRRect(sole, stroke);
    // Straight upper block.
    final upper = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: at(x, 0.890),
        width: s * 0.116,
        height: s * 0.060,
      ),
      Radius.circular(s * 0.012),
    );
    canvas.drawRRect(upper, fill(accent));
    canvas.drawRRect(upper, stroke);
    // Simple lace stripe.
    canvas.drawLine(
      at(x - 0.034, 0.884),
      at(x + 0.034, 0.884),
      Paint()
        ..strokeWidth = s * 0.010
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFF4F5F7),
    );
  }

  // ---- Head ----------------------------------------------------------------

  /// Big round head with a minimal, soft face.
  void _drawHead(Canvas canvas, Offset c, double rx, double ry, double s) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.009
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = _outline;

    // A clean cylinder silhouette, like a Roblox head.
    final face = Path()
      ..addOval(Rect.fromCenter(center: c, width: rx * 2, height: ry * 2));
    canvas.drawPath(face, fill(_skin));
    // Gentle shadow along the lower-right of the head.
    canvas.save();
    canvas.clipPath(face);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx + rx * 0.2, c.dy - ry)
        ..cubicTo(
          c.dx + rx * 1.1,
          c.dy - ry * 0.6,
          c.dx + rx * 1.1,
          c.dy + ry * 0.6,
          c.dx + rx * 0.2,
          c.dy + ry * 1.1,
        )
        ..lineTo(c.dx + rx * 1.3, c.dy + ry * 1.1)
        ..lineTo(c.dx + rx * 1.3, c.dy - ry)
        ..close(),
      fill(_skinShade.withValues(alpha: 0.45)),
    );
    canvas.restore();
    canvas.drawPath(face, stroke);

    // Hair sits over the forehead, then the face is drawn on top.
    _drawHairFront(canvas, c, rx, ry, s);

    _chibiFace(canvas, c, rx, ry);
  }

  /// Minimal soft face: two big eyes, a tiny mouth, light blush.
  void _chibiFace(Canvas canvas, Offset c, double rx, double ry) {
    for (final dx in const [-1.0, 1.0]) {
      final eyeC = c + Offset(dx * rx * 0.40, ry * 0.20);
      final ew = rx * 0.34;
      final eh = ry * 0.44;
      // Eye (big dark oval).
      canvas.drawOval(
        Rect.fromCenter(center: eyeC, width: ew, height: eh),
        fill(const Color(0xFF3A2A20)),
      );
      // Big round highlight (upper).
      canvas.drawCircle(
        eyeC + Offset(-dx * ew * 0.12, -eh * 0.16),
        ew * 0.22,
        fill(Colors.white),
      );
      // Small lower highlight.
      canvas.drawCircle(
        eyeC + Offset(dx * ew * 0.16, eh * 0.20),
        ew * 0.10,
        fill(Colors.white.withValues(alpha: 0.85)),
      );
      // Soft blush.
      canvas.drawOval(
        Rect.fromCenter(
          center: c + Offset(dx * rx * 0.66, ry * 0.44),
          width: rx * 0.32,
          height: ry * 0.16,
        ),
        fill(const Color(0xFFFF9E9E).withValues(alpha: 0.5)),
      );
    }

    // Tiny mouth: a soft little "u".
    final mouth = Path()
      ..moveTo(c.dx - rx * 0.12, c.dy + ry * 0.50)
      ..quadraticBezierTo(
        c.dx,
        c.dy + ry * 0.60,
        c.dx + rx * 0.12,
        c.dy + ry * 0.50,
      );
    canvas.drawPath(
      mouth,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ry * 0.055
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFF8A5A44),
    );
  }

  /// Short, softly scalloped hair with a gentle fringe.
  void _boyHair(Canvas canvas, Offset c, double rx, double ry) {
    final hair = fill(_hair);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.05
      ..strokeJoin = StrokeJoin.round
      ..color = _outline;

    // Rounded hair cap over the top of the head.
    final cap = Path()
      ..moveTo(c.dx - rx * 1.02, c.dy + ry * 0.06)
      ..quadraticBezierTo(
        c.dx - rx * 1.18,
        c.dy - ry * 0.80,
        c.dx,
        c.dy - ry * 1.08,
      )
      ..quadraticBezierTo(
        c.dx + rx * 1.18,
        c.dy - ry * 0.80,
        c.dx + rx * 1.02,
        c.dy + ry * 0.06,
      )
      // Soft scalloped fringe across the forehead.
      ..quadraticBezierTo(
        c.dx + rx * 0.92,
        c.dy - ry * 0.30,
        c.dx + rx * 0.70,
        c.dy - ry * 0.06,
      )
      ..quadraticBezierTo(
        c.dx + rx * 0.52,
        c.dy + ry * 0.16,
        c.dx + rx * 0.30,
        c.dy - ry * 0.08,
      )
      ..quadraticBezierTo(
        c.dx + rx * 0.08,
        c.dy + ry * 0.16,
        c.dx - rx * 0.14,
        c.dy - ry * 0.08,
      )
      ..quadraticBezierTo(
        c.dx - rx * 0.36,
        c.dy + ry * 0.14,
        c.dx - rx * 0.58,
        c.dy - ry * 0.08,
      )
      ..quadraticBezierTo(
        c.dx - rx * 0.78,
        c.dy + ry * 0.10,
        c.dx - rx * 1.02,
        c.dy + ry * 0.06,
      )
      ..close();
    canvas.drawPath(cap, hair);
    canvas.drawPath(cap, stroke);

    // Soft shine highlight.
    final shine = Path()
      ..moveTo(c.dx - rx * 0.55, c.dy - ry * 0.66)
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.92,
        c.dx + rx * 0.55,
        c.dy - ry * 0.66,
      )
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.78,
        c.dx - rx * 0.55,
        c.dy - ry * 0.66,
      )
      ..close();
    canvas.drawPath(shine, fill(_hairHi.withValues(alpha: 0.6)));
  }

  /// Long soft hair falling behind the body.
  void _girlHairBack(
    Canvas canvas,
    Offset Function(double, double) at,
    double s,
  ) {
    final c = at(0, _headCy);
    final rx = s * _headRx;
    final ry = s * _headRy;
    final hair = fill(_hair);
    final back = Path()
      ..moveTo(c.dx - rx * 0.95, c.dy - ry * 0.3)
      ..quadraticBezierTo(
        c.dx - rx * 1.35,
        c.dy + ry * 1.2,
        c.dx - rx * 1.15,
        c.dy + ry * 2.6,
      )
      ..quadraticBezierTo(
        c.dx - rx * 0.6,
        c.dy + ry * 2.95,
        c.dx,
        c.dy + ry * 2.9,
      )
      ..quadraticBezierTo(
        c.dx + rx * 0.6,
        c.dy + ry * 2.95,
        c.dx + rx * 1.15,
        c.dy + ry * 2.6,
      )
      ..quadraticBezierTo(
        c.dx + rx * 1.35,
        c.dy + ry * 1.2,
        c.dx + rx * 0.95,
        c.dy - ry * 0.3,
      )
      ..close();
    canvas.drawPath(back, hair);
    canvas.drawPath(
      back,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009
        ..strokeJoin = StrokeJoin.round
        ..color = _outline,
    );
    // Soft shine band.
    final shine = Path()
      ..moveTo(c.dx - rx * 0.5, c.dy - ry * 0.7)
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.9,
        c.dx + rx * 0.5,
        c.dy - ry * 0.7,
      )
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.78,
        c.dx - rx * 0.5,
        c.dy - ry * 0.7,
      )
      ..close();
    canvas.drawPath(shine, fill(_hairHi.withValues(alpha: 0.5)));
  }

  /// Soft rounded fringe with a side sweep.
  void _girlBangs(Canvas canvas, Offset c, double rx, double ry) {
    final hair = fill(_hair);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.045
      ..strokeJoin = StrokeJoin.round
      ..color = _outline;
    final bangs = Path()
      ..moveTo(c.dx - rx * 1.0, c.dy + ry * 0.08)
      ..quadraticBezierTo(
        c.dx - rx * 1.12,
        c.dy - ry * 0.8,
        c.dx,
        c.dy - ry * 1.04,
      )
      ..quadraticBezierTo(
        c.dx + rx * 1.12,
        c.dy - ry * 0.8,
        c.dx + rx * 1.0,
        c.dy + ry * 0.08,
      )
      // Soft side-swept fringe.
      ..quadraticBezierTo(
        c.dx + rx * 0.9,
        c.dy - ry * 0.26,
        c.dx + rx * 0.58,
        c.dy - ry * 0.02,
      )
      ..quadraticBezierTo(
        c.dx + rx * 0.2,
        c.dy + ry * 0.2,
        c.dx - rx * 0.24,
        c.dy - ry * 0.02,
      )
      ..quadraticBezierTo(
        c.dx - rx * 0.62,
        c.dy - ry * 0.2,
        c.dx - rx * 1.0,
        c.dy + ry * 0.08,
      )
      ..close();
    canvas.drawPath(bangs, hair);
    canvas.drawPath(bangs, stroke);

    // Soft shine.
    final shine = Path()
      ..moveTo(c.dx - rx * 0.5, c.dy - ry * 0.62)
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.84,
        c.dx + rx * 0.5,
        c.dy - ry * 0.62,
      )
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.72,
        c.dx - rx * 0.5,
        c.dy - ry * 0.62,
      )
      ..close();
    canvas.drawPath(shine, fill(_hairHi.withValues(alpha: 0.6)));
  }

  /// Two soft strands framing the face.
  void _girlSideLocks(Canvas canvas, Offset c, double rx, double ry) {
    final hair = fill(_hair);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = rx * 0.04
      ..strokeJoin = StrokeJoin.round
      ..color = _outline;
    for (final dx in const [-1.0, 1.0]) {
      final lock = Path()
        ..moveTo(c.dx + dx * rx * 0.86, c.dy - ry * 0.12)
        ..quadraticBezierTo(
          c.dx + dx * rx * 1.06,
          c.dy + ry * 0.5,
          c.dx + dx * rx * 0.9,
          c.dy + ry * 1.15,
        )
        ..quadraticBezierTo(
          c.dx + dx * rx * 0.74,
          c.dy + ry * 0.5,
          c.dx + dx * rx * 0.72,
          c.dy - ry * 0.06,
        )
        ..close();
      canvas.drawPath(lock, hair);
      canvas.drawPath(lock, stroke);
    }
  }

  // ---- Hair styles ---------------------------------------------------------

  Paint _hairStroke(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = _outline;

  /// Hair drawn behind the head and torso.
  void _drawHairBack(
    Canvas canvas,
    Offset Function(double, double) at,
    double s,
  ) {
    final c = at(0, _headCy);
    final rx = s * _headRx;
    final ry = s * _headRy;
    final hairFill = fill(_hair);
    final stroke = _hairStroke(s * 0.009);

    switch (hair) {
      case AvatarHair.short:
      case AvatarHair.bun:
        break;
      case AvatarHair.bob:
        final back = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(c.dx, c.dy + ry * 0.50),
            width: rx * 2.10,
            height: ry * 2.10,
          ),
          Radius.circular(rx * 0.52),
        );
        canvas.drawRRect(back, hairFill);
        canvas.drawRRect(back, stroke);
      case AvatarHair.long:
        _girlHairBack(canvas, at, s);
      case AvatarHair.ponytail:
        _ponytailBack(canvas, c, rx, ry, hairFill, stroke);
      case AvatarHair.curly:
        _curlyBack(canvas, c, rx, ry, hairFill, stroke);
      case AvatarHair.braids:
        _braidsBack(canvas, c, rx, ry, s, hairFill, stroke);
    }
  }

  /// Hair drawn over the forehead, before the face.
  void _drawHairFront(Canvas canvas, Offset c, double rx, double ry, double s) {
    final hairFill = fill(_hair);
    final stroke = _hairStroke(rx * 0.05);

    switch (hair) {
      case AvatarHair.short:
        _boyHair(canvas, c, rx, ry);
      case AvatarHair.bob:
        _bobHair(canvas, c, rx, ry, hairFill, stroke);
      case AvatarHair.long:
        _girlBangs(canvas, c, rx, ry);
        _girlSideLocks(canvas, c, rx, ry);
      case AvatarHair.ponytail:
        _ponyHair(canvas, c, rx, ry, hairFill, stroke);
      case AvatarHair.bun:
        _bunHair(canvas, c, rx, ry, hairFill, stroke);
      case AvatarHair.curly:
        _curlyFront(canvas, c, rx, ry, hairFill);
      case AvatarHair.braids:
        _braidsFront(canvas, c, rx, ry, hairFill, stroke);
    }
  }

  /// Smooth hair cap with a soft fringe (or a straight edge).
  Path _capPath(Offset c, double rx, double ry, {bool scalloped = true}) {
    final p = Path()
      ..moveTo(c.dx - rx * 1.02, c.dy + ry * 0.06)
      ..quadraticBezierTo(
        c.dx - rx * 1.18,
        c.dy - ry * 0.80,
        c.dx,
        c.dy - ry * 1.08,
      )
      ..quadraticBezierTo(
        c.dx + rx * 1.18,
        c.dy - ry * 0.80,
        c.dx + rx * 1.02,
        c.dy + ry * 0.06,
      );
    if (scalloped) {
      p
        ..quadraticBezierTo(
          c.dx + rx * 0.88,
          c.dy - ry * 0.26,
          c.dx + rx * 0.64,
          c.dy - ry * 0.02,
        )
        ..quadraticBezierTo(
          c.dx + rx * 0.46,
          c.dy + ry * 0.18,
          c.dx + rx * 0.24,
          c.dy - ry * 0.04,
        )
        ..quadraticBezierTo(
          c.dx + rx * 0.04,
          c.dy + ry * 0.16,
          c.dx - rx * 0.18,
          c.dy - ry * 0.04,
        )
        ..quadraticBezierTo(
          c.dx - rx * 0.42,
          c.dy + ry * 0.14,
          c.dx - rx * 0.64,
          c.dy - ry * 0.02,
        )
        ..quadraticBezierTo(
          c.dx - rx * 0.86,
          c.dy + ry * 0.10,
          c.dx - rx * 1.02,
          c.dy + ry * 0.06,
        );
    } else {
      p.quadraticBezierTo(
        c.dx,
        c.dy + ry * 0.04,
        c.dx - rx * 1.02,
        c.dy + ry * 0.06,
      );
    }
    return p..close();
  }

  void _hairShine(Canvas canvas, Offset c, double rx, double ry) {
    final shine = Path()
      ..moveTo(c.dx - rx * 0.55, c.dy - ry * 0.66)
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.92,
        c.dx + rx * 0.55,
        c.dy - ry * 0.66,
      )
      ..quadraticBezierTo(
        c.dx,
        c.dy - ry * 0.78,
        c.dx - rx * 0.55,
        c.dy - ry * 0.66,
      )
      ..close();
    canvas.drawPath(shine, fill(_hairHi.withValues(alpha: 0.6)));
  }

  /// Chin-length bob with a soft fringe and side panels.
  void _bobHair(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
    Paint stroke,
  ) {
    final p = Path()
      ..moveTo(c.dx - rx * 1.03, c.dy + ry * 0.02)
      ..quadraticBezierTo(
        c.dx - rx * 1.20,
        c.dy - ry * 0.82,
        c.dx,
        c.dy - ry * 1.07,
      )
      ..quadraticBezierTo(
        c.dx + rx * 1.20,
        c.dy - ry * 0.82,
        c.dx + rx * 1.03,
        c.dy + ry * 0.02,
      )
      ..lineTo(c.dx + rx * 0.99, c.dy + ry * 0.74)
      ..quadraticBezierTo(
        c.dx + rx * 0.97,
        c.dy + ry * 0.98,
        c.dx + rx * 0.78,
        c.dy + ry * 0.92,
      )
      ..lineTo(c.dx + rx * 0.72, c.dy + ry * 0.10)
      ..quadraticBezierTo(
        c.dx + rx * 0.50,
        c.dy - ry * 0.22,
        c.dx + rx * 0.22,
        c.dy - ry * 0.04,
      )
      ..quadraticBezierTo(
        c.dx,
        c.dy + ry * 0.12,
        c.dx - rx * 0.22,
        c.dy - ry * 0.04,
      )
      ..quadraticBezierTo(
        c.dx - rx * 0.50,
        c.dy - ry * 0.22,
        c.dx - rx * 0.72,
        c.dy + ry * 0.10,
      )
      ..lineTo(c.dx - rx * 0.78, c.dy + ry * 0.92)
      ..quadraticBezierTo(
        c.dx - rx * 0.97,
        c.dy + ry * 0.98,
        c.dx - rx * 0.99,
        c.dy + ry * 0.74,
      )
      ..close();
    canvas.drawPath(p, hairFill);
    canvas.drawPath(p, stroke);
    _hairShine(canvas, c, rx, ry);
  }

  /// Short crop with a high side ponytail sweeping down behind the shoulder.
  void _ponyHair(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
    Paint stroke,
  ) {
    final cap = _capPath(c, rx, ry, scalloped: false);
    canvas.drawPath(cap, hairFill);
    canvas.drawPath(cap, stroke);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - rx * 0.84, c.dy - ry * 0.36),
        width: rx * 0.30,
        height: ry * 0.18,
      ),
      fill(const Color(0xFFEF6C9B)),
    );
    _hairShine(canvas, c, rx, ry);
  }

  void _ponytailBack(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
    Paint stroke,
  ) {
    final tail = Path()
      ..moveTo(c.dx - rx * 0.80, c.dy - ry * 0.55)
      ..cubicTo(
        c.dx - rx * 1.95,
        c.dy - ry * 0.55,
        c.dx - rx * 1.95,
        c.dy + ry * 1.05,
        c.dx - rx * 1.72,
        c.dy + ry * 1.95,
      )
      ..cubicTo(
        c.dx - rx * 1.55,
        c.dy + ry * 2.25,
        c.dx - rx * 1.20,
        c.dy + ry * 2.15,
        c.dx - rx * 1.22,
        c.dy + ry * 1.70,
      )
      ..cubicTo(
        c.dx - rx * 1.25,
        c.dy + ry * 1.05,
        c.dx - rx * 1.12,
        c.dy + ry * 0.25,
        c.dx - rx * 0.80,
        c.dy - ry * 0.55,
      )
      ..close();
    canvas.drawPath(tail, hairFill);
    canvas.drawPath(tail, stroke);
  }

  /// A tidy top bun with a little pink tie.
  void _bunHair(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
    Paint stroke,
  ) {
    final cap = _capPath(c, rx, ry, scalloped: true);
    canvas.drawPath(cap, hairFill);
    canvas.drawPath(cap, stroke);
    final bun = Offset(c.dx + rx * 0.04, c.dy - ry * 1.10);
    canvas.drawCircle(bun, rx * 0.34, hairFill);
    canvas.drawCircle(bun, rx * 0.34, _hairStroke(rx * 0.045));
    canvas.drawArc(
      Rect.fromCircle(center: bun, radius: rx * 0.20),
      math.pi * 1.08,
      math.pi * 0.62,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = rx * 0.07
        ..strokeCap = StrokeCap.round
        ..color = _hairHi.withValues(alpha: 0.8),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx, c.dy - ry * 0.78),
        width: rx * 0.32,
        height: ry * 0.13,
      ),
      fill(const Color(0xFFEF6C9B)),
    );
    _hairShine(canvas, c, rx, ry);
  }

  void _curlyBack(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
    Paint stroke,
  ) {
    var cloud = Path();
    for (var i = 0; i <= 8; i++) {
      final a = math.pi + i * (math.pi / 8);
      final p = Offset(
        c.dx + math.cos(a) * rx * 0.82,
        c.dy + math.sin(a) * ry * 0.82,
      );
      cloud = Path.combine(
        PathOperation.union,
        cloud,
        Path()..addOval(Rect.fromCircle(center: p, radius: rx * 0.46)),
      );
    }
    canvas.drawPath(cloud, hairFill);
    canvas.drawPath(cloud, stroke);
  }

  void _curlyFront(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
  ) {
    final cap = _capPath(c, rx, ry, scalloped: true);
    canvas.drawPath(cap, hairFill);
    var cloud = Path();
    for (var i = 0; i <= 7; i++) {
      final a = math.pi * 1.08 + i * (math.pi * 0.84 / 7);
      final p = Offset(
        c.dx + math.cos(a) * rx * 0.98,
        c.dy + math.sin(a) * ry * 0.98,
      );
      cloud = Path.combine(
        PathOperation.union,
        cloud,
        Path()..addOval(Rect.fromCircle(center: p, radius: rx * 0.33)),
      );
    }
    canvas.drawPath(cloud, hairFill);
    canvas.drawPath(cloud, _hairStroke(rx * 0.04));
  }

  /// Centre-parted cap with two braids falling behind the shoulders.
  void _braidsFront(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    Paint hairFill,
    Paint stroke,
  ) {
    final cap = _capPath(c, rx, ry, scalloped: true);
    canvas.drawPath(cap, hairFill);
    canvas.drawPath(cap, stroke);
    canvas.drawLine(
      Offset(c.dx, c.dy - ry * 1.04),
      Offset(c.dx, c.dy - ry * 0.48),
      _hairStroke(rx * 0.035),
    );
    _hairShine(canvas, c, rx, ry);
  }

  void _braidsBack(
    Canvas canvas,
    Offset c,
    double rx,
    double ry,
    double s,
    Paint hairFill,
    Paint stroke,
  ) {
    for (final dx in const [-1.0, 1.0]) {
      final top = Offset(c.dx + dx * rx * 1.05, c.dy + ry * 0.55);
      final bottom = Offset(c.dx + dx * rx * 1.62, c.dy + ry * 2.15);
      final braid = Path()
        ..moveTo(top.dx - rx * 0.20, top.dy)
        ..quadraticBezierTo(
          top.dx + dx * rx * 0.04,
          top.dy + (bottom.dy - top.dy) * 0.55,
          bottom.dx - rx * 0.13,
          bottom.dy,
        )
        ..quadraticBezierTo(
          bottom.dx,
          bottom.dy + ry * 0.20,
          bottom.dx + rx * 0.13,
          bottom.dy,
        )
        ..quadraticBezierTo(
          top.dx + dx * rx * 0.26,
          top.dy + (bottom.dy - top.dy) * 0.55,
          top.dx + rx * 0.20,
          top.dy,
        )
        ..close();
      canvas.drawPath(braid, hairFill);
      canvas.drawPath(braid, stroke);
      for (var i = 1; i <= 4; i++) {
        final t = i / 5;
        final y = top.dy + (bottom.dy - top.dy) * t;
        final half = rx * (0.19 - 0.06 * t);
        canvas.drawLine(
          Offset(top.dx + dx * rx * 0.03 - half, y),
          Offset(top.dx + dx * rx * 0.03 + half, y),
          _hairStroke(s * 0.007)..color = _outline.withValues(alpha: 0.45),
        );
      }
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(bottom.dx, bottom.dy + ry * 0.10),
          width: rx * 0.30,
          height: ry * 0.16,
        ),
        fill(const Color(0xFFEF6C9B)),
      );
    }
  }

  // ---- Theme headwear ------------------------------------------------------

  void _astronautHelmet(
    Canvas canvas,
    Offset c,
    double r,
    double s,
    Color light,
  ) {
    canvas.drawCircle(c, r * 1.18, fill(Colors.white.withValues(alpha: 0.14)));
    canvas.drawCircle(
      c,
      r * 1.18,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.024
        ..color = Colors.white,
    );
    canvas.drawCircle(
      c,
      r * 1.18,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009
        ..color = _outline,
    );
    final shine = Path()
      ..moveTo(c.dx - r * 0.8, c.dy - r * 0.45)
      ..quadraticBezierTo(
        c.dx - r * 0.5,
        c.dy - r * 1.0,
        c.dx + r * 0.1,
        c.dy - r * 1.05,
      )
      ..quadraticBezierTo(
        c.dx - r * 0.3,
        c.dy - r * 0.75,
        c.dx - r * 0.64,
        c.dy - r * 0.35,
      )
      ..close();
    canvas.drawPath(shine, fill(Colors.white.withValues(alpha: 0.5)));
    canvas.drawCircle(c + Offset(r * 0.9, -r * 0.7), s * 0.015, fill(light));
  }

  void _glasses(Canvas canvas, Offset c, double r) {
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.08
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF37474F);
    for (final dx in const [-1.0, 1.0]) {
      canvas.drawCircle(
        c + Offset(dx * r * 0.4, r * 0.18),
        r * 0.28,
        fill(Colors.white.withValues(alpha: 0.18)),
      );
      canvas.drawCircle(c + Offset(dx * r * 0.4, r * 0.18), r * 0.28, rim);
    }
    canvas.drawLine(
      c + Offset(-r * 0.12, r * 0.18),
      c + Offset(r * 0.12, r * 0.18),
      rim,
    );
    for (final dx in const [-1.0, 1.0]) {
      canvas.drawLine(
        c + Offset(dx * r * 0.68, r * 0.16),
        c + Offset(dx * r * 0.96, r * 0.08),
        rim,
      );
    }
  }

  void _robotHeadband(
    Canvas canvas,
    Offset c,
    double r,
    double s,
    Color light,
  ) {
    final band = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: c - Offset(0, r * 0.6),
        width: r * 1.9,
        height: r * 0.24,
      ),
      Radius.circular(r * 0.12),
    );
    canvas.drawRRect(band, fill(_metalDark));
    canvas.drawLine(
      c + Offset(r * 0.1, -r * 0.72),
      c + Offset(r * 0.28, -r * 1.15),
      Paint()
        ..strokeWidth = r * 0.09
        ..strokeCap = StrokeCap.round
        ..color = _metalDark,
    );
    canvas.drawCircle(
      c + Offset(r * 0.3, -r * 1.2),
      r * 0.14,
      Paint()
        ..color = light
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawCircle(
      c + Offset(r * 0.3, -r * 1.2),
      r * 0.09,
      fill(const Color(0xFF40C4FF)),
    );
  }

  void _alienCap(Canvas canvas, Offset c, double r, double s) {
    final cap = Path()
      ..moveTo(c.dx - r * 1.0, c.dy - r * 0.05)
      ..quadraticBezierTo(
        c.dx - r * 1.06,
        c.dy - r * 0.85,
        c.dx,
        c.dy - r * 1.02,
      )
      ..quadraticBezierTo(
        c.dx + r * 1.06,
        c.dy - r * 0.85,
        c.dx + r * 1.0,
        c.dy - r * 0.05,
      )
      ..quadraticBezierTo(c.dx + r * 0.5, c.dy - r * 0.4, c.dx, c.dy - r * 0.32)
      ..quadraticBezierTo(
        c.dx - r * 0.5,
        c.dy - r * 0.4,
        c.dx - r * 1.0,
        c.dy - r * 0.05,
      )
      ..close();
    canvas.drawPath(cap, fill(const Color(0xFF8BC34A)));
    canvas.drawPath(
      cap,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.009
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF558B2F),
    );
    for (final dx in const [-1.0, 1.0]) {
      canvas.drawLine(
        c + Offset(dx * r * 0.35, -r * 0.95),
        c + Offset(dx * r * 0.55, -r * 1.28),
        Paint()
          ..strokeWidth = r * 0.07
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF558B2F),
      );
      canvas.drawCircle(
        c + Offset(dx * r * 0.57, -r * 1.32),
        r * 0.1,
        fill(const Color(0xFFDCE775)),
      );
    }
  }

  void _cyborgFacePlate(Canvas canvas, Offset c, double r, double s) {
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(c.dx, c.dy - r * 1.3, r * 2, r * 2.6));
    canvas.drawCircle(c, r * 0.96, fill(_metal));
    canvas.drawCircle(
      c,
      r * 0.96,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.05
        ..color = _outline,
    );
    final sensor = c + Offset(r * 0.38, r * 0.2);
    canvas.drawCircle(
      sensor,
      r * 0.24,
      Paint()
        ..color = Colors.redAccent
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(sensor, r * 0.18, fill(Colors.red));
    canvas.drawCircle(
      sensor + Offset(-r * 0.05, -r * 0.05),
      r * 0.05,
      fill(Colors.white),
    );
    for (var i = 0; i < 3; i++) {
      canvas.drawLine(
        c + Offset(r * 0.5, r * (0.5 + i * 0.12)),
        c + Offset(r * 0.8, r * (0.5 + i * 0.12)),
        Paint()
          ..strokeWidth = r * 0.045
          ..strokeCap = StrokeCap.round
          ..color = _metalDark,
      );
    }
    canvas.restore();
    canvas.drawLine(
      c - Offset(0, r * 0.92),
      c + Offset(0, r * 0.92),
      Paint()
        ..strokeWidth = r * 0.05
        ..strokeCap = StrokeCap.round
        ..color = _metalDark,
    );
    for (final dy in const [-0.6, 0.0, 0.6]) {
      canvas.drawCircle(c + Offset(0, dy * r), r * 0.05, fill(_outline));
    }
  }

  void _safariHat(Canvas canvas, Offset c, double r, double s) {
    final khaki = fill(const Color(0xFFA1887F));
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.009
      ..strokeJoin = StrokeJoin.round
      ..color = _outline;
    final brim = Rect.fromCenter(
      center: c - Offset(0, r * 0.68),
      width: r * 2.5,
      height: r * 0.6,
    );
    canvas.drawOval(brim, khaki);
    canvas.drawOval(brim, outline);
    final crown = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: c - Offset(0, r * 1.0),
        width: r * 1.3,
        height: r * 0.8,
      ),
      Radius.circular(r * 0.3),
    );
    canvas.drawRRect(crown, khaki);
    canvas.drawRRect(crown, outline);
    canvas.drawRect(
      Rect.fromCenter(
        center: c - Offset(0, r * 0.78),
        width: r * 1.3,
        height: r * 0.18,
      ),
      fill(const Color(0xFF6D4C41)),
    );
  }

  // ---- Accessories ---------------------------------------------------------

  void _drawAccessory(
    Canvas canvas,
    Offset c,
    double r,
    double s,
    Paint stroke,
  ) {
    switch (accessory) {
      case AvatarAccessory.none:
        break;
      case AvatarAccessory.goggles:
        final band = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.14
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF6D4C41);
        canvas.drawLine(
          c + Offset(-r * 0.95, -r * 0.5),
          c + Offset(r * 0.95, -r * 0.5),
          band,
        );
        for (final dx in const [-0.42, 0.42]) {
          canvas.drawCircle(
            c + Offset(dx * r, -r * 0.5),
            r * 0.26,
            fill(const Color(0xFFFFCC80)),
          );
          canvas.drawCircle(
            c + Offset(dx * r, -r * 0.5),
            r * 0.26,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = r * 0.08
              ..color = const Color(0xFF6D4C41),
          );
          canvas.drawCircle(
            c + Offset((dx - 0.08) * r, -r * 0.58),
            r * 0.07,
            fill(Colors.white.withValues(alpha: 0.7)),
          );
        }
      case AvatarAccessory.headphones:
        final arc = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.12
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF37474F);
        canvas.drawArc(
          Rect.fromCenter(center: c, width: r * 2.4, height: r * 2.4),
          math.pi,
          math.pi,
          false,
          arc,
        );
        for (final dx in const [-1.0, 1.0]) {
          final cup = RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: c + Offset(dx * r * 1.05, r * 0.12),
              width: r * 0.38,
              height: r * 0.6,
            ),
            Radius.circular(r * 0.14),
          );
          canvas.drawRRect(cup, fill(const Color(0xFF37474F)));
          canvas.drawRRect(
            cup,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = r * 0.06
              ..color = _outline,
          );
        }
      case AvatarAccessory.antenna:
        canvas.drawLine(
          c + Offset(r * 0.55, -r * 0.88),
          c + Offset(r * 0.8, -r * 1.25),
          Paint()
            ..strokeWidth = r * 0.07
            ..strokeCap = StrokeCap.round
            ..color = _metalDark,
        );
        canvas.drawCircle(
          c + Offset(r * 0.83, -r * 1.3),
          r * 0.13,
          Paint()
            ..color = const Color(0xFF64FFDA)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
        canvas.drawCircle(
          c + Offset(r * 0.83, -r * 1.3),
          r * 0.08,
          fill(const Color(0xFFB2FF59)),
        );
      case AvatarAccessory.visor:
        final visor = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c + Offset(0, r * 0.16),
            width: r * 2.1,
            height: r * 0.6,
          ),
          Radius.circular(r * 0.28),
        );
        canvas.drawRRect(
          visor,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.cyan.shade200, Colors.cyan.shade800],
            ).createShader(visor.outerRect),
        );
        canvas.drawRRect(
          visor,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.07
            ..color = const Color(0xFF37474F),
        );
        canvas.drawLine(
          c + Offset(-r * 0.7, r * 0.32),
          c + Offset(-r * 0.24, -r * 0.04),
          Paint()
            ..strokeWidth = r * 0.06
            ..strokeCap = StrokeCap.round
            ..color = Colors.white.withValues(alpha: 0.6),
        );
      case AvatarAccessory.headset:
        final arc = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.1
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFF37474F);
        canvas.drawArc(
          Rect.fromCenter(center: c, width: r * 2.4, height: r * 2.4),
          math.pi,
          math.pi,
          false,
          arc,
        );
        final cup = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: c + Offset(r * 1.05, r * 0.12),
            width: r * 0.38,
            height: r * 0.6,
          ),
          Radius.circular(r * 0.14),
        );
        canvas.drawRRect(cup, fill(const Color(0xFF37474F)));
        final boom = Path()
          ..moveTo(c.dx + r * 1.1, c.dy + r * 0.34)
          ..quadraticBezierTo(
            c.dx + r * 0.98,
            c.dy + r * 0.92,
            c.dx + r * 0.4,
            c.dy + r * 0.8,
          );
        canvas.drawPath(
          boom,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = r * 0.06
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xFF37474F),
        );
        canvas.drawCircle(
          c + Offset(r * 0.36, r * 0.8),
          r * 0.09,
          fill(const Color(0xFF37474F)),
        );
        canvas.drawCircle(
          c + Offset(r * 0.36, r * 0.8),
          r * 0.04,
          fill(const Color(0xFF64FFDA)),
        );
      case AvatarAccessory.bow:
        final bx = c.dx - r * 0.72;
        final by = c.dy - r * 0.78;
        final pink = fill(const Color(0xFFF06292));
        final rim = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.05
          ..strokeJoin = StrokeJoin.round
          ..color = _outline;
        for (final dx in const [-1.0, 1.0]) {
          final loop = Path()
            ..moveTo(bx, by + r * 0.04)
            ..lineTo(bx + dx * r * 0.46, by - r * 0.24)
            ..lineTo(bx + dx * r * 0.44, by + r * 0.30)
            ..close();
          canvas.drawPath(loop, pink);
          canvas.drawPath(loop, rim);
        }
        canvas.drawCircle(Offset(bx, by + r * 0.03), r * 0.10, pink);
        canvas.drawCircle(Offset(bx, by + r * 0.03), r * 0.10, rim);
      case AvatarAccessory.flower:
        final fx = c.dx + r * 0.68;
        final fy = c.dy - r * 0.82;
        for (var i = 0; i < 5; i++) {
          final a = -math.pi / 2 + i * (math.pi * 2 / 5);
          canvas.drawCircle(
            Offset(fx + math.cos(a) * r * 0.15, fy + math.sin(a) * r * 0.15),
            r * 0.14,
            fill(const Color(0xFFFFB3D9)),
          );
        }
        canvas.drawCircle(
          Offset(fx, fy),
          r * 0.11,
          fill(const Color(0xFFFFD54F)),
        );
      case AvatarAccessory.catEars:
        for (final dx in const [-1.0, 1.0]) {
          final ear = Path()
            ..moveTo(c.dx + dx * r * 0.30, c.dy - r * 0.96)
            ..lineTo(c.dx + dx * r * 0.66, c.dy - r * 1.38)
            ..lineTo(c.dx + dx * r * 0.92, c.dy - r * 0.84)
            ..close();
          canvas.drawPath(ear, fill(_hair));
          canvas.drawPath(
            ear,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = r * 0.05
              ..strokeJoin = StrokeJoin.round
              ..color = _outline,
          );
          final inner = Path()
            ..moveTo(c.dx + dx * r * 0.44, c.dy - r * 1.0)
            ..lineTo(c.dx + dx * r * 0.64, c.dy - r * 1.24)
            ..lineTo(c.dx + dx * r * 0.80, c.dy - r * 0.94)
            ..close();
          canvas.drawPath(inner, fill(const Color(0xFFF8BBD0)));
        }
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarPainter old) =>
      old.style != style ||
      old.color != color ||
      old.accessory != accessory ||
      old.hair != hair ||
      old.skinColor != skinColor ||
      old.hairColor != hairColor ||
      old.top != top ||
      old.bottom != bottom ||
      old.shoes != shoes ||
      old.backpack != backpack;
}
