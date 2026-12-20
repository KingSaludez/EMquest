import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'spectrum_builder.dart';

/// Interactive playground: an electric field lab and a live circuit bench.
///
/// This is the only screen that runs in landscape - it flips the device on
/// entry and restores portrait when the student leaves.
class SimulatorScreen extends StatefulWidget {
  const SimulatorScreen({super.key, this.contextLabel});

  /// Optional EMQuest quest label, for example "Week 4 - Field Finder".
  final String? contextLabel;

  @override
  State<SimulatorScreen> createState() => _SimulatorScreenState();
}

class _SimulatorScreenState extends State<SimulatorScreen> {
  static const _landscape = [
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];
  static const _portrait = [DeviceOrientation.portraitUp];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(_landscape);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(_portrait);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 48,
          title: const Text('EM Simulator'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            labelPadding: EdgeInsets.symmetric(horizontal: 16),
            tabs: [
              Tab(
                height: 40,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.explore, size: 18),
                    SizedBox(width: 8),
                    Text('Electric Field'),
                  ],
                ),
              ),
              Tab(
                height: 40,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.cable, size: 18),
                    SizedBox(width: 8),
                    Text('Circuit Lab'),
                  ],
                ),
              ),
              Tab(
                height: 40,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.graphic_eq, size: 18),
                    SizedBox(width: 8),
                    Text('Spectrum'),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            FieldExplorer(contextLabel: widget.contextLabel),
            const OhmsLawBench(),
            const SpectrumBuilder(),
          ],
        ),
      ),
    );
  }
}

class _Charge {
  _Charge(this.sign, this.pos);

  int sign; // +1 or -1
  Offset pos;
  double strength = 1.0;
}

enum _FieldPreset { dipole, likeCharges, singlePositive, singleNegative }

/// Place, drag, and inspect positive and negative charges.
class FieldExplorer extends StatefulWidget {
  const FieldExplorer({super.key, this.contextLabel});

  final String? contextLabel;

  @override
  State<FieldExplorer> createState() => _FieldExplorerState();
}

class _FieldExplorerState extends State<FieldExplorer>
    with SingleTickerProviderStateMixin {
  final math.Random _random = math.Random();
  final List<_Charge> _charges = [
    _Charge(1, const Offset(0.34, 0.5)),
    _Charge(-1, const Offset(0.66, 0.5)),
  ];

  Offset _testCharge = const Offset(0.5, 0.27);
  _Charge? _selected;
  _Charge? _draggingCharge;
  bool _draggingTest = false;
  bool _showFieldLines = true;
  bool _showVectors = false;
  bool _testReleased = false;
  int _nextSign = 1;

  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(days: 1),
  )..addListener(_stepTestCharge);

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  Offset _fieldAt(Offset p) {
    var ex = 0.0;
    var ey = 0.0;
    for (final charge in _charges) {
      final d = p - charge.pos;
      final r2 = d.distanceSquared + 0.0018;
      final strength = charge.sign * charge.strength / r2;
      ex -= d.dx * strength;
      ey -= d.dy * strength;
    }
    return Offset(ex, ey);
  }

  void _stepTestCharge() {
    if (!_testReleased || !mounted) return;
    final field = _fieldAt(_testCharge);
    final length = field.distance;
    if (length < 0.00001) return;
    final next = _testCharge + field / length * 0.0045;
    var stop =
        next.dx < 0.02 || next.dx > 0.98 || next.dy < 0.02 || next.dy > 0.98;
    for (final charge in _charges) {
      if ((next - charge.pos).distance < 0.035) stop = true;
    }
    setState(() {
      _testCharge = next;
      if (stop) {
        _testReleased = false;
        _ticker.stop();
      }
    });
  }

  void _toggleRelease() {
    setState(() {
      _testReleased = !_testReleased;
      if (_testReleased) {
        _ticker.repeat();
      } else {
        _ticker.stop();
      }
    });
  }

  void _applyPreset(_FieldPreset preset) {
    _ticker.stop();
    setState(() {
      _testReleased = false;
      _testCharge = const Offset(0.5, 0.27);
      _selected = null;
      _charges
        ..clear()
        ..addAll(switch (preset) {
          _FieldPreset.dipole => [
            _Charge(1, const Offset(0.34, 0.5)),
            _Charge(-1, const Offset(0.66, 0.5)),
          ],
          _FieldPreset.likeCharges => [
            _Charge(1, const Offset(0.32, 0.5)),
            _Charge(1, const Offset(0.68, 0.5)),
          ],
          _FieldPreset.singlePositive => [_Charge(1, const Offset(0.5, 0.5))],
          _FieldPreset.singleNegative => [_Charge(-1, const Offset(0.5, 0.5))],
        });
    });
  }

  String get _tryThis {
    if (_charges.isEmpty) {
      return 'Add a charge and watch the field lines move.';
    }
    if (_charges.length == 1) {
      return 'Add a second charge. What happens to the field around it?';
    }
    final signs = _charges.map((c) => c.sign).toSet();
    if (signs.length > 1) {
      return 'Drag the amber probe between opposite charges. Where is the field strongest?';
    }
    return 'With like charges, find the spot between them where the field is weakest.';
  }

  Offset _normalized(Offset local, Size size) => Offset(
    (local.dx / size.width).clamp(0.02, 0.98),
    (local.dy / size.height).clamp(0.02, 0.98),
  );

  _Charge? _chargeNear(Offset p) {
    _Charge? nearest;
    var best = 0.075;
    for (final charge in _charges) {
      final distance = (charge.pos - p).distance;
      if (distance < best) {
        best = distance;
        nearest = charge;
      }
    }
    return nearest;
  }

  void _onTap(Offset local, Size size) {
    final p = _normalized(local, size);
    final charge = _chargeNear(p);
    if (charge != null) {
      setState(() => _selected = charge);
      return;
    }
    setState(() {
      final added = _Charge(_nextSign, p);
      _charges.add(added);
      _selected = added;
      _nextSign = -_nextSign;
    });
  }

  void _onPanStart(Offset local, Size size) {
    final p = _normalized(local, size);
    final charge = _chargeNear(p);
    setState(() {
      if (charge != null) {
        _selected = charge;
        _draggingCharge = charge;
      } else if ((p - _testCharge).distance < 0.06) {
        _testReleased = false;
        _ticker.stop();
        _draggingTest = true;
      }
    });
  }

  void _onPanUpdate(Offset local, Size size) {
    final p = _normalized(local, size);
    if (_draggingCharge == null && !_draggingTest) return;
    setState(() {
      if (_draggingCharge != null) {
        _draggingCharge!.pos = p;
      } else {
        _testCharge = p;
      }
    });
  }

  void _onPanEnd() {
    setState(() {
      _draggingCharge = null;
      _draggingTest = false;
    });
  }

  void _addCharge(int sign) {
    setState(() {
      final added = _Charge(
        sign,
        Offset(
          0.2 + _random.nextDouble() * 0.6,
          0.2 + _random.nextDouble() * 0.6,
        ),
      );
      _charges.add(added);
      _selected = added;
    });
  }

  void _deleteSelected() {
    if (_selected == null) return;
    setState(() {
      _charges.remove(_selected);
      _selected = null;
    });
  }

  void _reset() {
    _ticker.stop();
    setState(() {
      _testReleased = false;
      _charges
        ..clear()
        ..addAll([
          _Charge(1, const Offset(0.34, 0.5)),
          _Charge(-1, const Offset(0.66, 0.5)),
        ]);
      _testCharge = const Offset(0.5, 0.27);
      _selected = null;
      _nextSign = 1;
    });
  }

  void _clear() {
    setState(() {
      _charges.clear();
      _selected = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final field = _fieldAt(_testCharge);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 430;
        return Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(
                compact ? 8 : 12,
                6,
                compact ? 8 : 12,
                4,
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    style: _toolbarStyle(),
                    onPressed: () => _addCharge(1),
                    icon: const Icon(Icons.add, color: Colors.red, size: 18),
                    label: const Text('Add +'),
                  ),
                  const SizedBox(width: 6),
                  OutlinedButton.icon(
                    style: _toolbarStyle(),
                    onPressed: () => _addCharge(-1),
                    icon: const Icon(Icons.add, color: Colors.blue, size: 18),
                    label: const Text('Add -'),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<_FieldPreset>(
                    tooltip: 'Preset charge setups',
                    onSelected: _applyPreset,
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _FieldPreset.dipole,
                        child: Text('Dipole (+ / -)'),
                      ),
                      PopupMenuItem(
                        value: _FieldPreset.likeCharges,
                        child: Text('Like charges (+ / +)'),
                      ),
                      PopupMenuItem(
                        value: _FieldPreset.singlePositive,
                        child: Text('Single + charge'),
                      ),
                      PopupMenuItem(
                        value: _FieldPreset.singleNegative,
                        child: Text('Single - charge'),
                      ),
                    ],
                    child: Chip(
                      avatar: const Icon(Icons.auto_awesome, size: 16),
                      label: const Text('Presets'),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (widget.contextLabel case final label?)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Chip(
                        avatar: const Icon(Icons.school_outlined, size: 16),
                        label: Text(label),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  FilterChip(
                    label: const Text('Field lines'),
                    selected: _showFieldLines,
                    onSelected: (value) =>
                        setState(() => _showFieldLines = value),
                  ),
                  const SizedBox(width: 6),
                  FilterChip(
                    label: const Text('Vectors'),
                    selected: _showVectors,
                    onSelected: (value) => setState(() => _showVectors = value),
                  ),
                  const SizedBox(width: 4),
                  SizedBox(
                    width: 168,
                    child: Row(
                      children: [
                        Text('q', style: theme.textTheme.labelLarge),
                        Expanded(
                          child: Slider(
                            value: _selected?.strength ?? 1,
                            min: 0.5,
                            max: 2,
                            divisions: 15,
                            onChanged: _selected == null
                                ? null
                                : (value) => setState(
                                    () => _selected!.strength = value,
                                  ),
                          ),
                        ),
                        Text(
                          _selected?.strength.toStringAsFixed(1) ?? '-',
                          style: theme.textTheme.labelLarge,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Flip selected charge',
                    onPressed: _selected == null
                        ? null
                        : () => setState(
                            () => _selected!.sign = -_selected!.sign,
                          ),
                    icon: const Icon(Icons.swap_horiz),
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Delete selected charge',
                    onPressed: _selected == null ? null : _deleteSelected,
                    icon: const Icon(Icons.delete_outline),
                  ),
                  IconButton(
                    tooltip: 'Reset the lab',
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt),
                  ),
                  IconButton(
                    tooltip: 'Remove all charges',
                    onPressed: _charges.isEmpty ? null : _clear,
                    icon: const Icon(Icons.layers_clear_outlined),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      '${_charges.length} charges',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(10, 0, 10, compact ? 6 : 10),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final size = Size(c.maxWidth, c.maxHeight);
                      return Stack(
                        children: [
                          Positioned.fill(
                            child: GestureDetector(
                              key: const ValueKey('field-canvas'),
                              behavior: HitTestBehavior.opaque,
                              onTapUp: (details) =>
                                  _onTap(details.localPosition, size),
                              onPanStart: (details) =>
                                  _onPanStart(details.localPosition, size),
                              onPanUpdate: (details) =>
                                  _onPanUpdate(details.localPosition, size),
                              onPanEnd: (_) => _onPanEnd(),
                              child: CustomPaint(
                                painter: _FieldPainter(
                                  charges: _charges,
                                  testCharge: _testCharge,
                                  selected: _selected,
                                  showFieldLines: _showFieldLines,
                                  showVectors: _showVectors,
                                  testReleased: _testReleased,
                                  theme: theme,
                                ),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: IgnorePointer(
                              child: _ReadoutChip(
                                icon: Icons.speed,
                                label:
                                    'E = ${(field.distance * 1000).toStringAsFixed(1)}',
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          if (size.width > 560)
                            Positioned(
                              left: 10,
                              bottom: 8,
                              child: IgnorePointer(
                                child: _Legend(theme: theme),
                              ),
                            ),
                          Positioned(
                            right: 10,
                            bottom: 8,
                            child: FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                              ),
                              onPressed: _toggleRelease,
                              icon: Icon(
                                _testReleased ? Icons.pause : Icons.play_arrow,
                                size: 18,
                              ),
                              label: Text(
                                _testReleased ? 'Stop probe' : 'Release probe',
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
            if (!compact)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Try this: $_tryThis',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  ButtonStyle _toolbarStyle() => OutlinedButton.styleFrom(
    visualDensity: VisualDensity.compact,
    padding: const EdgeInsets.symmetric(horizontal: 10),
  );
}

class _ReadoutChip extends StatelessWidget {
  const _ReadoutChip({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 240),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _LegendItem(color: Colors.red.shade600, label: '+'),
          _LegendItem(color: Colors.blue.shade600, label: '-'),
          _LegendItem(color: Colors.amber.shade700, label: 'test'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}

class _FieldPainter extends CustomPainter {
  _FieldPainter({
    required this.charges,
    required this.testCharge,
    required this.selected,
    required this.showFieldLines,
    required this.showVectors,
    required this.testReleased,
    required this.theme,
  });

  final List<_Charge> charges;
  final Offset testCharge;
  final _Charge? selected;
  final bool showFieldLines;
  final bool showVectors;
  final bool testReleased;
  final ThemeData theme;

  Offset _fieldAt(Offset p) {
    var ex = 0.0;
    var ey = 0.0;
    for (final charge in charges) {
      final d = p - charge.pos;
      final r2 = d.distanceSquared + 0.0018;
      final strength = charge.sign * charge.strength / r2;
      ex -= d.dx * strength;
      ey -= d.dy * strength;
    }
    return Offset(ex, ey);
  }

  Offset _toPixels(Offset p, Size size) =>
      Offset(p.dx * size.width, p.dy * size.height);

  @override
  void paint(Canvas canvas, Size size) {
    final surface = theme.colorScheme.surfaceContainerLow;
    final background = Paint()
      ..shader = RadialGradient(
        radius: 0.9,
        colors: [theme.colorScheme.surface, surface],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, background);

    _drawGrid(canvas, size);
    if (showFieldLines) _drawFieldLines(canvas, size);
    if (showVectors) _drawVectors(canvas, size);
    _drawCharges(canvas, size);
    _drawTestCharge(canvas, size);
  }

  void _drawGrid(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = theme.colorScheme.outlineVariant.withValues(alpha: 0.32)
      ..strokeWidth = 1;
    const step = 42.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  void _drawFieldLines(Canvas canvas, Size size) {
    if (charges.isEmpty) return;
    final positives = charges.where((c) => c.sign > 0).toList();
    final seeds = positives.isNotEmpty
        ? positives
        : charges.where((c) => c.sign < 0).toList();
    if (seeds.isEmpty) return;
    final direction = positives.isNotEmpty ? 1.0 : -1.0;
    final paint = Paint()
      ..color = theme.colorScheme.primary.withValues(alpha: 0.38)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;

    for (final source in seeds) {
      for (var k = 0; k < 12; k++) {
        final angle = 2 * math.pi * k / 12;
        var p = source.pos + Offset(math.cos(angle), math.sin(angle)) * 0.026;
        final path = Path();
        final start = _toPixels(p, size);
        path.moveTo(start.dx, start.dy);

        for (var step = 0; step < 300; step++) {
          final field = _fieldAt(p);
          final length = field.distance;
          if (length < 0.000001) break;
          p += field / length * (0.006 * direction);
          if (p.dx < -0.08 || p.dx > 1.08 || p.dy < -0.08 || p.dy > 1.08) {
            break;
          }
          final pixel = _toPixels(p, size);
          path.lineTo(pixel.dx, pixel.dy);

          var reached = false;
          for (final charge in charges) {
            if (identical(charge, source)) continue;
            if ((p - charge.pos).distance < 0.024) {
              reached = true;
              break;
            }
          }
          if (reached) break;
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  void _drawVectors(Canvas canvas, Size size) {
    const cell = 64.0;
    for (var x = cell / 2; x < size.width; x += cell) {
      for (var y = cell / 2; y < size.height; y += cell) {
        final normalized = Offset(x / size.width, y / size.height);
        final field = _fieldAt(normalized);
        final magnitude = field.distance;
        if (magnitude < 0.00001) continue;
        final dir = field / magnitude;
        final t = (math.log(1 + magnitude * 120) / math.log(121)).clamp(
          0.0,
          1.0,
        );
        final color = Color.lerp(
          theme.colorScheme.outline,
          theme.colorScheme.tertiary,
          t,
        )!;
        final paint = Paint()
          ..color = color.withValues(alpha: 0.72)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
        final center = Offset(x, y);
        final half = 6 + 10 * t;
        final start = center - dir * half;
        final end = center + dir * half;
        canvas.drawLine(start, end, paint);

        final perp = Offset(-dir.dy, dir.dx);
        final head = Path()
          ..moveTo(end.dx, end.dy)
          ..lineTo((end - dir * 5 + perp * 3).dx, (end - dir * 5 + perp * 3).dy)
          ..lineTo((end - dir * 5 - perp * 3).dx, (end - dir * 5 - perp * 3).dy)
          ..close();
        canvas.drawPath(head, paint);
      }
    }
  }

  void _drawCharges(Canvas canvas, Size size) {
    for (final charge in charges) {
      final pos = _toPixels(charge.pos, size);
      final radius = 14 + charge.strength * 2;
      final color = charge.sign > 0
          ? Colors.red.shade600
          : Colors.blue.shade600;
      if (identical(charge, selected)) {
        canvas.drawCircle(
          pos,
          radius + 6,
          Paint()
            ..color = theme.colorScheme.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3,
        );
      }
      canvas.drawShadow(
        Path()..addOval(Rect.fromCircle(center: pos, radius: radius)),
        color,
        4,
        false,
      );
      canvas.drawCircle(pos, radius, Paint()..color = color);
      final sign = TextPainter(
        text: TextSpan(
          text: charge.sign > 0 ? '+' : '-',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      sign.paint(canvas, pos - Offset(sign.width / 2, sign.height / 2));
    }
  }

  void _drawTestCharge(Canvas canvas, Size size) {
    final pos = _toPixels(testCharge, size);
    final field = _fieldAt(testCharge);
    final magnitude = field.distance;

    if (testReleased) {
      canvas.drawCircle(
        pos,
        18,
        Paint()..color = Colors.amber.withValues(alpha: 0.24),
      );
    }
    canvas.drawCircle(
      pos,
      14,
      Paint()..color = Colors.amber.withValues(alpha: 0.18),
    );
    canvas.drawCircle(pos, 9, Paint()..color = Colors.amber.shade600);
    canvas.drawCircle(
      pos,
      9,
      Paint()
        ..color = Colors.black87
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    if (magnitude > 0.00001) {
      final dir = field / magnitude;
      final arrowPaint = Paint()
        ..color = Colors.black87
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round;
      final end = pos + dir * 24;
      canvas.drawLine(pos, end, arrowPaint);
      final perp = Offset(-dir.dy, dir.dx);
      final head = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo((end - dir * 7 + perp * 4).dx, (end - dir * 7 + perp * 4).dy)
        ..lineTo((end - dir * 7 - perp * 4).dx, (end - dir * 7 - perp * 4).dy)
        ..close();
      canvas.drawPath(head, arrowPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FieldPainter oldDelegate) => true;
}

/// Live V / R / I playground with an animated circuit.
class OhmsLawBench extends StatefulWidget {
  const OhmsLawBench({super.key});

  @override
  State<OhmsLawBench> createState() => _OhmsLawBenchState();
}

class _OhmsLawBenchState extends State<OhmsLawBench> {
  double _voltage = 12;
  double _resistance = 4;

  void _reset() {
    setState(() {
      _voltage = 12;
      _resistance = 4;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = _voltage / _resistance;
    final power = _voltage * current;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 430;
        final wide = constraints.maxWidth >= 760;
        final circuit = Card(
          elevation: 0,
          color: theme.colorScheme.surfaceContainerLow,
          child: Padding(
            padding: EdgeInsets.all(compact ? 10 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.electrical_services,
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Live circuit',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _ReadoutChip(
                      icon: Icons.bolt,
                      label: '${current.toStringAsFixed(2)} A',
                      color: Colors.amber.shade800,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: _CircuitPainterBox(
                    voltage: _voltage,
                    resistance: _resistance,
                  ),
                ),
              ],
            ),
          ),
        );

        final controls = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Ohm's Law Bench",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Move the sliders and watch current, power, and bulb brightness respond.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: compact ? 10 : 18),
            _slider(
              label: 'Voltage',
              symbol: 'V',
              value: _voltage,
              min: 1,
              max: 24,
              divisions: 46,
              color: Colors.red.shade600,
              onChanged: (value) => setState(() => _voltage = value),
            ),
            _slider(
              label: 'Resistance',
              symbol: 'R',
              value: _resistance,
              min: 1,
              max: 20,
              divisions: 38,
              color: Colors.blue.shade600,
              onChanged: (value) => setState(() => _resistance = value),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    label: 'Current',
                    value: '${current.toStringAsFixed(2)} A',
                    formula: 'I = V / R',
                    color: Colors.amber.shade800,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MetricCard(
                    label: 'Power',
                    value: '${power.toStringAsFixed(1)} W',
                    formula: 'P = V x I',
                    color: Colors.deepPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Double the voltage -> double the current.\n'
                    'Double the resistance -> half the current.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset'),
                ),
              ],
            ),
          ],
        );

        if (wide) {
          return Padding(
            padding: EdgeInsets.all(compact ? 10 : 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 5, child: circuit),
                SizedBox(width: compact ? 12 : 20),
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(child: controls),
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: EdgeInsets.all(compact ? 12 : 20),
          children: [
            SizedBox(height: 210, child: circuit),
            const SizedBox(height: 16),
            controls,
          ],
        );
      },
    );
  }

  Widget _slider({
    required String label,
    required String symbol,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color color,
    required ValueChanged<double> onChanged,
  }) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '$label ($symbol)',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
            Text(
              value.toStringAsFixed(1),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: color,
          label: value.toStringAsFixed(1),
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.formula,
    required this.color,
  });

  final String label;
  final String value;
  final String formula;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            formula,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircuitPainterBox extends StatefulWidget {
  const _CircuitPainterBox({required this.voltage, required this.resistance});

  final double voltage;
  final double resistance;

  @override
  State<_CircuitPainterBox> createState() => _CircuitPainterBoxState();
}

class _CircuitPainterBoxState extends State<_CircuitPainterBox>
    with SingleTickerProviderStateMixin {
  double _offset = 0;
  late final AnimationController _ticker = AnimationController(
    vsync: this,
    duration: const Duration(days: 1),
  )..addListener(_tick);

  @override
  void initState() {
    super.initState();
    _ticker.repeat();
  }

  void _tick() {
    if (!mounted) return;
    final current = widget.voltage / widget.resistance;
    setState(() => _offset = (_offset + current * 0.0026) % 1.0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final current = widget.voltage / widget.resistance;
    final power = widget.voltage * current;
    return RepaintBoundary(
      child: CustomPaint(
        painter: _CircuitPainter(
          offset: _offset,
          electronColor: theme.colorScheme.primary,
          surfaceColor: theme.colorScheme.surfaceContainerLow,
          wireColor: theme.colorScheme.outline,
          current: current,
          power: power,
        ),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _CircuitPainter extends CustomPainter {
  _CircuitPainter({
    required this.offset,
    required this.electronColor,
    required this.surfaceColor,
    required this.wireColor,
    required this.current,
    required this.power,
  });

  final double offset;
  final Color electronColor;
  final Color surfaceColor;
  final Color wireColor;
  final double current;
  final double power;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 80 || size.height < 60) return;
    final rect = Rect.fromLTWH(24, 20, size.width - 48, size.height - 40);
    final wire = Paint()
      ..color = wireColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(18)),
      wire,
    );

    _drawBattery(canvas, rect);
    _drawResistor(canvas, rect);
    _drawBulb(canvas, rect);
    _drawElectrons(canvas, rect);
  }

  void _drawBattery(Canvas canvas, Rect rect) {
    final center = Offset(rect.center.dx, rect.top);
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 34, height: 12),
      Paint()..color = surfaceColor,
    );
    final dark = Paint()
      ..color = wireColor
      ..strokeWidth = 3;
    canvas.drawLine(
      center + const Offset(-8, -9),
      center + const Offset(-8, 9),
      dark,
    );
    canvas.drawLine(
      center + const Offset(8, -5),
      center + const Offset(8, 5),
      dark,
    );
    _label(canvas, '+', center + const Offset(-20, -18), wireColor, 12);
    _label(canvas, '-', center + const Offset(10, -18), wireColor, 12);
  }

  void _drawResistor(Canvas canvas, Rect rect) {
    final center = Offset(rect.center.dx, rect.bottom);
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 82, height: 14),
      Paint()..color = surfaceColor,
    );
    final paint = Paint()
      ..color = wireColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final path = Path()..moveTo(center.dx - 40, center.dy);
    for (var i = 0; i < 8; i++) {
      final x = center.dx - 36 + i * 9;
      final y = center.dy + (i.isEven ? -7 : 7);
      path.lineTo(x, y);
    }
    path.lineTo(center.dx + 40, center.dy);
    canvas.drawPath(path, paint);
    _label(canvas, 'R', center + const Offset(0, 12), wireColor, 11);
  }

  void _drawBulb(Canvas canvas, Rect rect) {
    final center = Offset(rect.right, rect.center.dy);
    final brightness = (power / 90).clamp(0.0, 1.0);
    canvas.drawCircle(center, 18, Paint()..color = surfaceColor);
    if (brightness > 0.01) {
      canvas.drawCircle(
        center,
        28,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.amber.withValues(alpha: 0.55 * brightness),
              Colors.amber.withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: 28)),
      );
    }
    canvas.drawCircle(
      center,
      16,
      Paint()
        ..color = wireColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    final filament = Paint()
      ..color = Color.lerp(wireColor, Colors.amber.shade700, brightness)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final path = Path()
      ..moveTo(center.dx - 8, center.dy + 6)
      ..lineTo(center.dx - 3, center.dy - 6)
      ..lineTo(center.dx + 3, center.dy + 6)
      ..lineTo(center.dx + 8, center.dy - 6);
    canvas.drawPath(path, filament);
    _label(canvas, 'I', center + const Offset(22, -6), wireColor, 11);
  }

  void _drawElectrons(Canvas canvas, Rect rect) {
    final perimeter = 2 * (rect.width + rect.height);
    final dot = Paint()..color = electronColor;
    final count = perimeter < 700 ? 8 : 12;
    for (var i = 0; i < count; i++) {
      final t = (offset + i / count) % 1.0;
      final point = _pointOnRect(rect, t * perimeter);
      canvas.drawCircle(point, 4, dot);
    }
  }

  void _label(
    Canvas canvas,
    String text,
    Offset position,
    Color color,
    double size,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, position);
  }

  Offset _pointOnRect(Rect rect, double distance) {
    var d = distance;
    if (d < rect.width) return Offset(rect.left + d, rect.top);
    d -= rect.width;
    if (d < rect.height) return Offset(rect.right, rect.top + d);
    d -= rect.height;
    if (d < rect.width) return Offset(rect.right - d, rect.bottom);
    d -= rect.width;
    return Offset(rect.left, rect.bottom - d);
  }

  @override
  bool shouldRepaint(covariant _CircuitPainter oldDelegate) =>
      oldDelegate.offset != offset ||
      oldDelegate.current != current ||
      oldDelegate.power != power ||
      oldDelegate.electronColor != electronColor ||
      oldDelegate.surfaceColor != surfaceColor ||
      oldDelegate.wireColor != wireColor;
}
