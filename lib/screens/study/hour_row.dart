import 'dart:math' as math;
import 'package:flutter/material.dart';

// ─── HOUR ROW (total card) ───────────────────────────────────────────────────

class HourRow extends StatelessWidget {
  final String label;
  final double hours;
  final Color color;
  final IconData icon;
  final bool editable;
  const HourRow({super.key, required this.label, required this.hours, required this.color, required this.icon, this.editable = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text(
          '${hours.toStringAsFixed(1)} hrs',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: color),
        ),
        if (editable) ...[
          const SizedBox(width: 4),
          Icon(Icons.edit_rounded, size: 11, color: color.withAlpha(140)),
        ],
      ],
    );
  }
}

// ─── PROGRESS RING PAINTER ───────────────────────────────────────────────────

class ProgressRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  ProgressRingPainter({required this.progress, required this.trackColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 6;
    const strokeWidth = 8.0;

    // Track
    canvas.drawCircle(
      center, radius,
      Paint()..color = trackColor..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round,
    );

    // Fill arc
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, sweepAngle,
      false,
      Paint()..color = fillColor..style = PaintingStyle.stroke..strokeWidth = strokeWidth..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(ProgressRingPainter old) => old.progress != progress || old.fillColor != fillColor;
}
