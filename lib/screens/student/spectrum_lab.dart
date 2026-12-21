import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../services/sound_service.dart';

/// An open-ended electromagnetic spectrum experiment.
///
/// Two sources can be moved across the spectrum, combined, and compared.
class SpectrumLab extends StatefulWidget {
  const SpectrumLab({super.key});

  @override
  State<SpectrumLab> createState() => _SpectrumLabState();
}

class _Band {
  const _Band({
    required this.label,
    required this.color,
    required this.logWavelength,
  });

  final String label;
  final Color color;
  final double logWavelength;
}

const List<_Band> _bands = [
  _Band(label: 'Radio', color: Color(0xFF43A047), logWavelength: 0),
  _Band(label: 'Microwave', color: Color(0xFFD81B60), logWavelength: -2),
  _Band(label: 'Infrared', color: Color(0xFFE53935), logWavelength: -5),
  _Band(label: 'Visible', color: Color(0xFFF9A825), logWavelength: -6.301),
  _Band(label: 'Ultraviolet', color: Color(0xFF8E24AA), logWavelength: -7),
  _Band(label: 'X-Ray', color: Color(0xFF1E88E5), logWavelength: -10),
  _Band(label: 'Gamma', color: Color(0xFF283593), logWavelength: -12),
];

const double _speedOfLight = 299792458;

class _SpectrumLabState extends State<SpectrumLab> {
  double _positionA = 3;
  double _positionB = 3;
  double _amplitudeA = 0.9;
  double _amplitudeB = 0.9;
  bool _invertA = false;
  bool _invertB = false;

  double _wavelength(double position) {
    final lower = position.floor().clamp(0, 5).toInt();
    final fraction = position - lower;
    final log =
        _bands[lower].logWavelength +
        (_bands[lower + 1].logWavelength - _bands[lower].logWavelength) *
            fraction;
    return math.pow(10, log).toDouble();
  }

  _Band _bandFor(double wavelength) {
    if (wavelength >= 0.1) return _bands[0];
    if (wavelength >= 1e-3) return _bands[1];
    if (wavelength >= 7e-7) return _bands[2];
    if (wavelength >= 4e-7) return _bands[3];
    if (wavelength >= 1e-8) return _bands[4];
    if (wavelength >= 1e-11) return _bands[5];
    return _bands[6];
  }

  Color _colorFor(double wavelength) {
    final nm = wavelength * 1e9;
    if (nm < 380 || nm > 750) return _bandFor(wavelength).color;
    if (nm < 440) {
      return Color.lerp(
        const Color(0xFF7B1FA2),
        const Color(0xFF3949AB),
        (nm - 380) / 60,
      )!;
    }
    if (nm < 490) {
      return Color.lerp(
        const Color(0xFF3949AB),
        const Color(0xFF00BCD4),
        (nm - 440) / 50,
      )!;
    }
    if (nm < 510) {
      return Color.lerp(
        const Color(0xFF00BCD4),
        const Color(0xFF43A047),
        (nm - 490) / 20,
      )!;
    }
    if (nm < 580) {
      return Color.lerp(
        const Color(0xFF43A047),
        const Color(0xFFFDD835),
        (nm - 510) / 70,
      )!;
    }
    if (nm < 645) {
      return Color.lerp(
        const Color(0xFFFDD835),
        const Color(0xFFFB8C00),
        (nm - 580) / 65,
      )!;
    }
    return Color.lerp(
      const Color(0xFFFB8C00),
      const Color(0xFFE53935),
      (nm - 645) / 105,
    )!;
  }

  String _formatLength(double meters) {
    if (meters >= 1) return '${meters.toStringAsFixed(1)} m';
    if (meters >= 1e-3) return '${(meters * 1e3).toStringAsFixed(1)} mm';
    if (meters >= 1e-6) return '${(meters * 1e6).toStringAsFixed(1)} um';
    return '${(meters * 1e9).toStringAsFixed(1)} nm';
  }

  String _formatFrequency(double hertz) {
    if (hertz >= 1e18) return '${(hertz / 1e18).toStringAsFixed(1)} EHz';
    if (hertz >= 1e15) return '${(hertz / 1e15).toStringAsFixed(1)} PHz';
    if (hertz >= 1e12) return '${(hertz / 1e12).toStringAsFixed(1)} THz';
    if (hertz >= 1e9) return '${(hertz / 1e9).toStringAsFixed(1)} GHz';
    if (hertz >= 1e6) return '${(hertz / 1e6).toStringAsFixed(1)} MHz';
    if (hertz >= 1e3) return '${(hertz / 1e3).toStringAsFixed(1)} kHz';
    return '${hertz.toStringAsFixed(1)} Hz';
  }

  String _formatEnergy(double hertz) {
    final ev = 4.135667696e-15 * hertz;
    if (ev >= 1000) return '${(ev / 1000).toStringAsFixed(2)} keV';
    if (ev >= 1) return '${ev.toStringAsFixed(2)} eV';
    if (ev >= 0.01) return '${ev.toStringAsFixed(3)} eV';
    return '${ev.toStringAsExponential(2)} eV';
  }

  String get _summary {
    final wavelengthA = _wavelength(_positionA);
    final wavelengthB = _wavelength(_positionB);
    final bandA = _bandFor(wavelengthA);
    final bandB = _bandFor(wavelengthB);
    final close = (_positionA - _positionB).abs() < 0.3;
    final samePhase = _invertA == _invertB;

    if (close && samePhase) {
      return 'Constructive interference: the two fields add together, so the '
          'combined wave is stronger. Both sources are still ${bandA.label}.';
    }
    if (close && !samePhase) {
      return 'Destructive interference: the fields point in opposite '
          'directions and partly cancel. The combined wave is weaker.';
    }
    return 'Different frequencies: the waves still add, but the result is a '
        'beat pattern - not a new EM band. A detector would see '
        '${bandA.label} plus ${bandB.label}.';
  }

  void _preset(String name) {
    setState(() {
      switch (name) {
        case 'Same wave':
          _positionB = _positionA;
          _invertB = _invertA;
          _amplitudeB = _amplitudeA;
          break;
        case 'Out of phase':
          _positionB = _positionA;
          _invertB = !_invertA;
          _amplitudeB = _amplitudeA;
          break;
        case 'Visible + UV':
          _positionA = 3;
          _positionB = 4;
          _invertA = false;
          _invertB = false;
          break;
        case 'Radio + Gamma':
          _positionA = 0;
          _positionB = 6;
          _invertA = false;
          _invertB = false;
          break;
      }
    });
    SoundService.instance.tap();
  }

  void _reset() {
    setState(() {
      _positionA = 3;
      _positionB = 3;
      _amplitudeA = 0.9;
      _amplitudeB = 0.9;
      _invertA = false;
      _invertB = false;
    });
    SoundService.instance.tap();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final wavelengthA = _wavelength(_positionA);
    final wavelengthB = _wavelength(_positionB);
    final bandA = _bandFor(wavelengthA);
    final bandB = _bandFor(wavelengthB);
    final frequencyA = _speedOfLight / wavelengthA;
    final frequencyB = _speedOfLight / wavelengthB;

    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 390;
        final wide = constraints.maxWidth >= 680;
        return SingleChildScrollView(
          padding: EdgeInsets.all(compact ? 8 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    'Spectrum Lab',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt, size: 18),
                    label: const Text('Reset'),
                  ),
                ],
              ),
              Text(
                'Slide two sources across the EM spectrum and see what combining them does.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: compact ? 5 : 9),
              _SpectrumStrip(
                positionA: _positionA,
                positionB: _positionB,
                colorA: _colorFor(wavelengthA),
                colorB: _colorFor(wavelengthB),
                height: compact ? 34 : 44,
              ),
              SizedBox(height: compact ? 6 : 10),
              Container(
                padding: EdgeInsets.all(compact ? 8 : 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Combined field',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        _LegendDot(color: Colors.blue.shade600, label: 'A'),
                        const SizedBox(width: 8),
                        _LegendDot(color: Colors.pink.shade400, label: 'B'),
                        const SizedBox(width: 8),
                        _LegendDot(
                          color: theme.colorScheme.onSurface,
                          label: 'A+B',
                        ),
                      ],
                    ),
                    SizedBox(height: compact ? 2 : 5),
                    SizedBox(
                      height: compact ? 58 : 82,
                      child: CustomPaint(
                        painter: _WavePainter(
                          positionA: _positionA,
                          positionB: _positionB,
                          amplitudeA: _amplitudeA,
                          amplitudeB: _amplitudeB,
                          invertA: _invertA,
                          invertB: _invertB,
                          axisColor: theme.colorScheme.outlineVariant,
                          combinedColor: theme.colorScheme.onSurface,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: compact ? 6 : 10),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _sourceCard(
                        theme,
                        label: 'Wave A',
                        color: Colors.blue.shade600,
                        position: _positionA,
                        amplitude: _amplitudeA,
                        invert: _invertA,
                        band: bandA,
                        wavelength: wavelengthA,
                        frequency: frequencyA,
                        onPosition: (value) =>
                            setState(() => _positionA = value),
                        onAmplitude: (value) =>
                            setState(() => _amplitudeA = value),
                        onInvert: () => setState(() => _invertA = !_invertA),
                        sliderKey: const ValueKey('spectrum-a-slider'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _sourceCard(
                        theme,
                        label: 'Wave B',
                        color: Colors.pink.shade400,
                        position: _positionB,
                        amplitude: _amplitudeB,
                        invert: _invertB,
                        band: bandB,
                        wavelength: wavelengthB,
                        frequency: frequencyB,
                        onPosition: (value) =>
                            setState(() => _positionB = value),
                        onAmplitude: (value) =>
                            setState(() => _amplitudeB = value),
                        onInvert: () => setState(() => _invertB = !_invertB),
                        sliderKey: const ValueKey('spectrum-b-slider'),
                      ),
                    ),
                  ],
                )
              else ...[
                _sourceCard(
                  theme,
                  label: 'Wave A',
                  color: Colors.blue.shade600,
                  position: _positionA,
                  amplitude: _amplitudeA,
                  invert: _invertA,
                  band: bandA,
                  wavelength: wavelengthA,
                  frequency: frequencyA,
                  onPosition: (value) => setState(() => _positionA = value),
                  onAmplitude: (value) => setState(() => _amplitudeA = value),
                  onInvert: () => setState(() => _invertA = !_invertA),
                  sliderKey: const ValueKey('spectrum-a-slider'),
                ),
                const SizedBox(height: 8),
                _sourceCard(
                  theme,
                  label: 'Wave B',
                  color: Colors.pink.shade400,
                  position: _positionB,
                  amplitude: _amplitudeB,
                  invert: _invertB,
                  band: bandB,
                  wavelength: wavelengthB,
                  frequency: frequencyB,
                  onPosition: (value) => setState(() => _positionB = value),
                  onAmplitude: (value) => setState(() => _amplitudeB = value),
                  onInvert: () => setState(() => _invertB = !_invertB),
                  sliderKey: const ValueKey('spectrum-b-slider'),
                ),
              ],
              SizedBox(height: compact ? 6 : 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final name in const [
                    'Same wave',
                    'Out of phase',
                    'Visible + UV',
                    'Radio + Gamma',
                  ])
                    ActionChip(
                      label: Text(name),
                      onPressed: () => _preset(name),
                    ),
                ],
              ),
              SizedBox(height: compact ? 6 : 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.38,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.insights,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'What happens?',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _summary,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.35),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'A: ${bandA.label} - ${_formatLength(wavelengthA)} - '
                          '${_formatFrequency(frequencyA)} - ${_formatEnergy(frequencyA)}',
                          style: theme.textTheme.labelSmall,
                        ),
                        Text(
                          'B: ${bandB.label} - ${_formatLength(wavelengthB)} - '
                          '${_formatFrequency(frequencyB)} - ${_formatEnergy(frequencyB)}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'The wave drawing is scaled for viewing. Real gamma waves '
                'oscillate far faster than radio waves.',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sourceCard(
    ThemeData theme, {
    required String label,
    required Color color,
    required double position,
    required double amplitude,
    required bool invert,
    required _Band band,
    required double wavelength,
    required double frequency,
    required ValueChanged<double> onPosition,
    required ValueChanged<double> onAmplitude,
    required VoidCallback onInvert,
    required Key sliderKey,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: band.color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  band.label,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: band.color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
            ),
            child: Slider(
              key: sliderKey,
              value: position,
              min: 0,
              max: 6,
              divisions: 60,
              activeColor: color,
              onChanged: onPosition,
            ),
          ),
          Text(
            '${_formatLength(wavelength)}  |  ${_formatFrequency(frequency)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Row(
            children: [
              Text('Amplitude', style: theme.textTheme.labelSmall),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 2,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 5,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 10,
                    ),
                  ),
                  child: Slider(
                    value: amplitude,
                    min: 0.2,
                    max: 1.5,
                    divisions: 13,
                    activeColor: color,
                    onChanged: onAmplitude,
                  ),
                ),
              ),
              IconButton(
                tooltip: invert ? 'Restore phase' : 'Invert phase',
                visualDensity: VisualDensity.compact,
                onPressed: onInvert,
                icon: Icon(
                  invert ? Icons.flip : Icons.flip_outlined,
                  size: 18,
                  color: invert ? color : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpectrumStrip extends StatelessWidget {
  const _SpectrumStrip({
    required this.positionA,
    required this.positionB,
    required this.colorA,
    required this.colorB,
    required this.height,
  });

  final double positionA;
  final double positionB;
  final Color colorA;
  final Color colorB;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final markerSize = height * 0.55;
          double markerLeft(double position) =>
              (position / 6 * width - markerSize / 2)
                  .clamp(0, width - markerSize)
                  .toDouble();
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: height * 0.55,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Row(
                    children: [
                      for (final band in _bands)
                        Expanded(
                          child: Container(
                            color: band.color.withValues(alpha: 0.78),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: markerLeft(positionA),
                top: 0,
                child: _Marker(label: 'A', color: colorA, size: markerSize),
              ),
              Positioned(
                left: markerLeft(positionB),
                top: 0,
                child: _Marker(label: 'B', color: colorB, size: markerSize),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Marker extends StatelessWidget {
  const _Marker({required this.label, required this.color, required this.size});

  final String label;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 1.4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter({
    required this.positionA,
    required this.positionB,
    required this.amplitudeA,
    required this.amplitudeB,
    required this.invertA,
    required this.invertB,
    required this.axisColor,
    required this.combinedColor,
  });

  final double positionA;
  final double positionB;
  final double amplitudeA;
  final double amplitudeB;
  final bool invertA;
  final bool invertB;
  final Color axisColor;
  final Color combinedColor;

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final axis = Paint()
      ..color = axisColor.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, centerY), Offset(size.width, centerY), axis);

    final pathA = Path();
    final pathB = Path();
    final pathCombined = Path();
    final scale = size.height * 0.14;
    final cyclesA = 2 + positionA * 5;
    final cyclesB = 2 + positionB * 5;

    for (var x = 0.0; x <= size.width; x += 1) {
      final t = x / size.width;
      final yA =
          math.sin(2 * math.pi * cyclesA * t + (invertA ? math.pi : 0)) *
          amplitudeA *
          scale;
      final yB =
          math.sin(2 * math.pi * cyclesB * t + (invertB ? math.pi : 0)) *
          amplitudeB *
          scale;
      final yCombined = (yA + yB) * 0.62;
      if (x == 0) {
        pathA.moveTo(x, centerY + yA);
        pathB.moveTo(x, centerY + yB);
        pathCombined.moveTo(x, centerY + yCombined);
      } else {
        pathA.lineTo(x, centerY + yA);
        pathB.lineTo(x, centerY + yB);
        pathCombined.lineTo(x, centerY + yCombined);
      }
    }

    canvas.drawPath(
      pathA,
      Paint()
        ..color = Colors.blue.shade600.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawPath(
      pathB,
      Paint()
        ..color = Colors.pink.shade400.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawPath(
      pathCombined,
      Paint()
        ..color = combinedColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.positionA != positionA ||
      oldDelegate.positionB != positionB ||
      oldDelegate.amplitudeA != amplitudeA ||
      oldDelegate.amplitudeB != amplitudeB ||
      oldDelegate.invertA != invertA ||
      oldDelegate.invertB != invertB ||
      oldDelegate.axisColor != axisColor ||
      oldDelegate.combinedColor != combinedColor;
}
