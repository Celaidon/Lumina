import 'package:flutter/material.dart';

import '../theme/celadon_theme.dart';

// ─── NOTEBOOK BACKGROUND ──────────────────────────────────────────────────────

class NotebookBackground extends StatelessWidget {
  final Widget child;
  const NotebookBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final ct = context.ct;
    return CustomPaint(
      painter: _RuledLinePainter(lineColor: ct.border, marginColor: ct.border.withAlpha(80)),
      child: child,
    );
  }
}

class _RuledLinePainter extends CustomPainter {
  final Color lineColor;
  final Color marginColor;
  const _RuledLinePainter({required this.lineColor, required this.marginColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.8;
    const lineSpacing = 28.0;
    const startY = 80.0;
    for (double y = startY; y < size.height; y += lineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    final marginPaint = Paint()
      ..color = marginColor
      ..strokeWidth = 1.2;
    canvas.drawLine(const Offset(52, 0), Offset(52, size.height), marginPaint);
  }

  @override
  bool shouldRepaint(covariant _RuledLinePainter old) =>
      old.lineColor != lineColor || old.marginColor != marginColor;
}
