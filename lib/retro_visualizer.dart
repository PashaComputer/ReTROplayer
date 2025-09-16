import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import 'audio_handler.dart';

class RetroVisualizer extends ConsumerStatefulWidget {
  const RetroVisualizer({super.key});

  @override
  ConsumerState<RetroVisualizer> createState() => _RetroVisualizerState();
}

class _RetroVisualizerState extends ConsumerState<RetroVisualizer> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(audioPlayerProvider);
    if (!player.playing) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return CustomPaint(
          painter: _BarsPainter(progress: _controller.value),
          size: const Size(240, 240),
        );
      },
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    final barCount = 32;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..shader = const SweepGradient(colors: [Color(0xFF00FFFF), Color(0xFFFF00FF), Color(0xFF00FFFF)])
          .createShader(Rect.fromCircle(center: center, radius: radius));

    for (var i = 0; i < barCount; i++) {
      final t = (i / barCount + progress) % 1.0;
      final amp = 0.2 + 0.8 * (0.5 + 0.5 * math.sin(2 * math.pi * (t)));
      final start = center + Offset.fromDirection(2 * math.pi * i / barCount, radius * 0.6);
      final end = center + Offset.fromDirection(2 * math.pi * i / barCount, radius * (0.6 + 0.25 * amp));
      canvas.drawLine(start, end, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter oldDelegate) => oldDelegate.progress != progress;
}


