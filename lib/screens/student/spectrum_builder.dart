import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/sound_service.dart';

/// A basic PhET-style spectrum builder: drag each wave into its correct
/// place on the electromagnetic spectrum.
class SpectrumBuilder extends StatefulWidget {
  const SpectrumBuilder({super.key});

  @override
  State<SpectrumBuilder> createState() => _SpectrumBuilderState();
}

class _SpectrumBand {
  const _SpectrumBand({
    required this.id,
    required this.label,
    required this.shortLabel,
    required this.emoji,
    required this.example,
    required this.wavelength,
    required this.color,
  });

  final String id;
  final String label;
  final String shortLabel;
  final String emoji;
  final String example;
  final String wavelength;
  final Color color;
}

const List<_SpectrumBand> _bands = [
  _SpectrumBand(
    id: 'radio',
    label: 'Radio Waves',
    shortLabel: 'Radio',
    emoji: '📡',
    example: 'Radio tower',
    wavelength: '> 1 m',
    color: Color(0xFF43A047),
  ),
  _SpectrumBand(
    id: 'microwave',
    label: 'Microwaves',
    shortLabel: 'Microwave',
    emoji: '🍲',
    example: 'Microwave oven',
    wavelength: '1 mm - 1 m',
    color: Color(0xFFD81B60),
  ),
  _SpectrumBand(
    id: 'infrared',
    label: 'Infrared Waves',
    shortLabel: 'Infrared',
    emoji: '🔥',
    example: 'Heat and remote',
    wavelength: '700 nm - 1 mm',
    color: Color(0xFFE53935),
  ),
  _SpectrumBand(
    id: 'visible',
    label: 'Visible Light',
    shortLabel: 'Visible',
    emoji: '💡',
    example: 'Light bulb',
    wavelength: '400 - 700 nm',
    color: Color(0xFFF9A825),
  ),
  _SpectrumBand(
    id: 'ultraviolet',
    label: 'Ultraviolet Waves',
    shortLabel: 'UV',
    emoji: '☀️',
    example: 'Sun / sterilizer',
    wavelength: '10 - 400 nm',
    color: Color(0xFF8E24AA),
  ),
  _SpectrumBand(
    id: 'xray',
    label: 'X-Rays',
    shortLabel: 'X-Ray',
    emoji: '🩻',
    example: 'Medical imaging',
    wavelength: '0.01 - 10 nm',
    color: Color(0xFF1E88E5),
  ),
  _SpectrumBand(
    id: 'gamma',
    label: 'Gamma Rays',
    shortLabel: 'Gamma',
    emoji: '☢️',
    example: 'Nuclear energy',
    wavelength: '< 0.01 nm',
    color: Color(0xFF283593),
  ),
];

class _SpectrumBuilderState extends State<SpectrumBuilder> {
  final Map<int, _SpectrumBand> _placed = {};
  final math.Random _random = math.Random();
  late List<_SpectrumBand> _remaining = _shuffled();
  _SpectrumBand? _selected;
  String? _message;
  bool _complete = false;

  List<_SpectrumBand> _shuffled() => [..._bands]..shuffle(_random);

  void _reset() {
    setState(() {
      _placed.clear();
      _remaining = _shuffled();
      _selected = null;
      _message = null;
      _complete = false;
    });
    SoundService.instance.tap();
  }

  void _tryPlace(int slot, _SpectrumBand band) {
    if (_placed.containsKey(slot)) return;
    if (_bands[slot].id == band.id) {
      setState(() {
        _placed[slot] = band;
        _remaining.remove(band);
        _selected = null;
        _message = 'Correct! ${band.label} belongs here.';
        _complete = _placed.length == _bands.length;
      });
      if (_complete) {
        SoundService.instance.complete();
      } else {
        SoundService.instance.correct();
      }
    } else {
      setState(() {
        _message = 'Not quite - ${band.label} belongs in another slot.';
      });
      SoundService.instance.wrong();
    }
  }

  void _select(_SpectrumBand band) {
    setState(() {
      _selected = _selected?.id == band.id ? null : band;
      _message = _selected == null ? null : 'Now tap a slot for ${band.label}.';
    });
    SoundService.instance.tap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 380;
        return Padding(
          padding: EdgeInsets.all(compact ? 8 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Draggable EM Spectrum',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.shuffle, size: 18),
                    label: const Text('Shuffle'),
                  ),
                ],
              ),
              Text(
                'Drag a wave card into the matching slot, or tap a card and then a slot.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: compact ? 5 : 9),
              SizedBox(
                height: compact ? 30 : 42,
                child: CustomPaint(
                  painter: _SpectrumWavePainter(
                    colors: [for (final band in _bands) band.color],
                  ),
                ),
              ),
              SizedBox(height: compact ? 5 : 9),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < _bands.length; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: _slot(i, theme, compact),
                        ),
                      ),
                  ],
                ),
              ),
              if (_message != null) ...[
                SizedBox(height: compact ? 3 : 6),
                Text(
                  _message!,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _complete
                        ? Colors.green.shade700
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              SizedBox(height: compact ? 5 : 9),
              if (_complete)
                Card(
                  elevation: 0,
                  color: Colors.green.withValues(alpha: 0.12),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.emoji_events, color: Colors.amber.shade800),
                        const SizedBox(width: 8),
                        Text(
                          'Spectrum complete! All seven waves are in order.',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                Row(
                  children: [
                    Text('Wave cards', style: theme.textTheme.titleSmall),
                    const Spacer(),
                    Text(
                      '${_remaining.length} left',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 3 : 5),
                SizedBox(
                  height: compact ? 56 : 78,
                  child: SingleChildScrollView(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final band in _remaining)
                          Draggable<_SpectrumBand>(
                            data: band,
                            feedback: Material(
                              color: Colors.transparent,
                              child: _BandChip(
                                band: band,
                                selected: false,
                                compact: compact,
                              ),
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _BandChip(
                                band: band,
                                selected: false,
                                compact: compact,
                              ),
                            ),
                            child: GestureDetector(
                              onTap: () => _select(band),
                              child: _BandChip(
                                band: band,
                                selected: _selected?.id == band.id,
                                compact: compact,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _slot(int index, ThemeData theme, bool compact) {
    final expected = _bands[index];
    final placed = _placed[index];
    return DragTarget<_SpectrumBand>(
      onAcceptWithDetails: (details) => _tryPlace(index, details.data),
      builder: (context, candidate, rejected) {
        final hovering = candidate.isNotEmpty;
        final color = placed?.color ?? expected.color;
        return GestureDetector(
          onTap: _selected == null ? null : () => _tryPlace(index, _selected!),
          child: AnimatedContainer(
            key: ValueKey('spectrum-slot-$index'),
            duration: const Duration(milliseconds: 150),
            padding: EdgeInsets.all(compact ? 4 : 7),
            decoration: BoxDecoration(
              color: placed == null
                  ? theme.colorScheme.surfaceContainerLow
                  : color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: hovering
                    ? theme.colorScheme.primary
                    : placed == null
                    ? theme.colorScheme.outlineVariant
                    : color,
                width: hovering ? 2 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${index + 1}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: compact ? 2 : 4),
                Text(
                  placed?.emoji ?? '〰️',
                  style: TextStyle(fontSize: compact ? 18 : 24),
                ),
                SizedBox(height: compact ? 1 : 3),
                Text(
                  placed?.shortLabel ?? 'Drop',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: placed == null
                        ? theme.colorScheme.onSurfaceVariant
                        : color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  placed?.wavelength ?? expected.wavelength,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: compact ? 7 : 8,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _BandChip extends StatelessWidget {
  const _BandChip({
    required this.band,
    required this.selected,
    required this.compact,
  });

  final _SpectrumBand band;
  final bool selected;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 5 : 7,
      ),
      decoration: BoxDecoration(
        color: band.color.withValues(alpha: selected ? 0.26 : 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? band.color : band.color.withValues(alpha: 0.45),
          width: selected ? 2 : 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(band.emoji, style: TextStyle(fontSize: compact ? 14 : 16)),
          const SizedBox(width: 4),
          Text(
            band.shortLabel,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpectrumWavePainter extends CustomPainter {
  _SpectrumWavePainter({required this.colors});

  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final axis = Paint()
      ..color = const Color(0xFFB0BEC5).withValues(alpha: 0.35)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      axis,
    );

    final wave = Paint()
      ..shader = LinearGradient(colors: colors).createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    final path = Path();
    for (var x = 0.0; x <= size.width; x += 1) {
      final t = x / size.width;
      final cycles = 2 + 34 * t;
      final amplitude = (size.height * 0.34) * (1 - t * 0.55);
      final y =
          size.height / 2 + math.sin(2 * math.pi * cycles * t) * amplitude;
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, wave);
  }

  @override
  bool shouldRepaint(covariant _SpectrumWavePainter oldDelegate) =>
      oldDelegate.colors != colors;
}
