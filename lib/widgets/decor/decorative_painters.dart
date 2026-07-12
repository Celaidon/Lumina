import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';

// ── CustomPainters ───────────────────────────────────────────────────────────
// NOTE: These painters (and the small widgets that use a couple of them) are
// not currently wired into any screen in the app — they were present in the
// original single-file source as unused/leftover decorative pieces. They are
// preserved here verbatim so no functionality is lost during the file split.

class LeatherTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint()..color = Colors.white.withAlpha(4);
    for (int i = 0; i < 400; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final w = rng.nextDouble() * 60 + 10;
      canvas.drawLine(Offset(x, y), Offset(x + w, y + rng.nextDouble() * 4 - 2), paint);
    }
  }
  @override bool shouldRepaint(_) => false;
}

class FaintLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4A84B).withAlpha(12)
      ..strokeWidth = 0.5;
    for (double y = 40; y < size.height; y += 24) {
      canvas.drawLine(Offset(40, y), Offset(size.width - 40, y), paint);
    }
  }
  @override bool shouldRepaint(_) => false;
}

class RuledPagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = CeladonColors.ruleLine
      ..strokeWidth = 0.7;
    for (double y = 32; y < size.height; y += 22) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }
  @override bool shouldRepaint(_) => false;
}

class SpiralHolesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFE8E0D0);
    final ring = Paint()..color = const Color(0xFFB8A898)..style = PaintingStyle.stroke..strokeWidth = 1;
    for (double y = 30; y < size.height; y += 40) {
      canvas.drawCircle(Offset(12, y), 6, bg);
      canvas.drawCircle(Offset(12, y), 6, ring);
    }
  }
  @override bool shouldRepaint(_) => false;
}

/// Helper widget wrapping [SpiralHolesPainter] to avoid passing painters into
/// a const context.
class SpiralHolesWidget extends StatelessWidget {
  const SpiralHolesWidget({super.key});
  @override
  Widget build(BuildContext context) => CustomPaint(painter: SpiralHolesPainter());
}

class DustMote {
  final double x;
  final double yBase;
  final double size;
  final double speed;
  final double phase;
  DustMote(int seed)
      : x     = (seed * 137.5 % 1.0),
        yBase  = (seed * 91.3  % 1.0),
        size   = (seed * 53.7  % 0.8) + 0.8,
        speed  = (seed * 37.1  % 0.6) + 0.4,
        phase  = (seed * 73.9  % 1.0);
}

class DustPainter extends CustomPainter {
  final List<DustMote> motes;
  final double t;
  DustPainter(this.motes, this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFD4A84B).withAlpha(40);
    for (final m in motes) {
      final y = ((m.yBase + t * m.speed + m.phase) % 1.0) * size.height;
      final x = m.x * size.width + math.sin(t * 2 * math.pi + m.phase * 6) * 20;
      canvas.drawCircle(Offset(x, y), m.size, paint);
    }
  }
  @override bool shouldRepaint(DustPainter old) => old.t != t;
}

class CornerEmboss extends StatelessWidget {
  final bool flip;
  final bool bottom;
  const CornerEmboss({super.key, this.flip = false, this.bottom = false});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scaleX: flip ? -1 : 1,
      scaleY: bottom ? -1 : 1,
      child: SizedBox(
        width: 32, height: 32,
        child: CustomPaint(painter: CornerPainter()),
      ),
    );
  }
}

class CornerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFD4A84B).withAlpha(160)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawLine(const Offset(0, 12), const Offset(0, 0), p);
    canvas.drawLine(const Offset(0, 0), const Offset(12, 0), p);
    canvas.drawLine(const Offset(4, 18), const Offset(4, 4), p);
    canvas.drawLine(const Offset(4, 4), const Offset(18, 4), p);
  }
  @override bool shouldRepaint(_) => false;
}
