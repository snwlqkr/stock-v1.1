import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 당일 가격 흐름을 그리는 작은 선 그래프.
class Sparkline extends StatelessWidget {
  const Sparkline({super.key, required this.data, required this.color});

  final List<double> data;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (data.length < 2) return const SizedBox.shrink();
    return CustomPaint(painter: _SparklinePainter(data, color));
  }
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.data, this.color);

  final List<double> data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = data.reduce(max);
    final minV = data.reduce(min);
    final range = maxV - minV;
    final stepX = size.width / (data.length - 1);

    // 값이 모두 같으면 가운데 수평선
    double yOf(double v) => range == 0
        ? size.height / 2
        : size.height - (v - minV) / range * size.height;

    final path = Path()..moveTo(0, yOf(data.first));
    for (var i = 1; i < data.length; i++) {
      path.lineTo(i * stepX, yOf(data[i]));
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter old) =>
      old.color != color || !listEquals(old.data, data);
}
