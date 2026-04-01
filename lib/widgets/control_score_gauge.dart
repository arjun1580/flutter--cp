import 'package:flutter/material.dart';
import 'dart:math';

class ControlScoreGauge extends StatelessWidget {
  final double score; // 0 to 100

  const ControlScoreGauge({required this.score, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(
                painter: GaugePainter(score: score, color: _getScoreColor(score)),
              ),
            ),
            Column(
              children: [
                Text(
                  score.toInt().toString(),
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
                ),
                const Text('Control Score', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Color _getScoreColor(double score) {
    if (score > 80) return Colors.green;
    if (score > 50) return Colors.orange;
    return Colors.red;
  }
}

class GaugePainter extends CustomPainter {
  final double score;
  final Color color;

  GaugePainter({required this.score, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 12.0;

    final backgroundPaint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Background arc (from 135 to 405 degrees)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      3 * pi / 4,
      3 * pi / 2,
      false,
      backgroundPaint,
    );

    // Progress arc
    final sweepAngle = (score / 100) * (3 * pi / 2);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
      3 * pi / 4,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
