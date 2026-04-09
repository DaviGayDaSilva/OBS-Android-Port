import 'package:flutter/material.dart';

/// Audio level meter widget for the mixer panel
class AudioMeterWidget extends StatelessWidget {
  final double level;
  final bool isVertical;

  const AudioMeterWidget({
    super.key,
    required this.level,
    this.isVertical = true,
  });

  @override
  Widget build(BuildContext context) {
    return isVertical
        ? _buildVerticalMeter()
        : _buildHorizontalMeter();
  }

  Widget _buildVerticalMeter() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        final levelHeight = height * level.clamp(0.0, 1.0);
        
        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Background
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Level bar
              AnimatedContainer(
                duration: const Duration(milliseconds: 50),
                width: double.infinity,
                height: levelHeight,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: _getLevelColors(),
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Peak indicator
              if (level > 0.9)
                Positioned(
                  bottom: levelHeight - 2,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    color: Colors.red,
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHorizontalMeter() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final levelWidth = width * level.clamp(0.0, 1.0);
        
        return Container(
          height: 20,
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Stack(
            children: [
              // Background
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Level bar
              AnimatedContainer(
                duration: const Duration(milliseconds: 50),
                width: levelWidth,
                height: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: _getLevelColors(),
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Color> _getLevelColors() {
    if (level > 0.9) {
      return [Colors.red, Colors.red];
    } else if (level > 0.7) {
      return [Colors.orange, Colors.orange];
    } else if (level > 0.5) {
      return [Colors.yellow, Colors.yellow];
    } else {
      return [Colors.green, Colors.green];
    }
  }
}

/// Waveform visualizer for audio
class AudioWaveformWidget extends StatelessWidget {
  final List<double> samples;
  final Color color;
  final double height;

  const AudioWaveformWidget({
    super.key,
    required this.samples,
    this.color = Colors.green,
    this.height = 60,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: WaveformPainter(samples: samples, color: color),
    );
  }
}

class WaveformPainter extends CustomPainter {
  final List<double> samples;
  final Color color;

  WaveformPainter({required this.samples, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (samples.isEmpty) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final centerY = size.height / 2;
    final step = size.width / samples.length;

    final path = Path();
    path.moveTo(0, centerY);

    for (int i = 0; i < samples.length; i++) {
      final x = i * step;
      final y = centerY - (samples[i] * centerY);
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WaveformPainter oldDelegate) {
    return oldDelegate.samples != samples;
  }
}

/// VU meter with peak hold
class VuMeterWidget extends StatefulWidget {
  final double level;
  final double peakLevel;
  final bool isVertical;

  const VuMeterWidget({
    super.key,
    required this.level,
    this.peakLevel = 0,
    this.isVertical = true,
  });

  @override
  State<VuMeterWidget> createState() => _VuMeterWidgetState();
}

class _VuMeterWidgetState extends State<VuMeterWidget> {
  double _peakHold = 0;
  DateTime? _peakTime;

  @override
  void didUpdateWidget(VuMeterWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.level > _peakHold) {
      _peakHold = widget.level;
      _peakTime = DateTime.now();
    } else if (_peakTime != null && 
        DateTime.now().difference(_peakTime!).inMilliseconds > 2000) {
      _peakHold = widget.level;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AudioMeterWidget(
      level: widget.level,
      isVertical: widget.isVertical,
    );
  }
}