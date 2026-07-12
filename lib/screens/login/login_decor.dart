import 'package:flutter/material.dart';

// NOTE: NotebookCoverPanel is not currently wired into LoginScreen's build
// method — it was present in the original single-file source as an unused
// leftover widget. Preserved here verbatim (renamed from the private
// `_NotebookCoverPanel`) so no functionality is lost during the file split.

// ── Notebook cover panel
class NotebookCoverPanel extends StatelessWidget {
  final Animation<double> claspPulse;
  final bool coverOpen;
  final VoidCallback? onTap;
  const NotebookCoverPanel({super.key, required this.claspPulse, required this.coverOpen, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox.expand(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF5C2E0A), Color(0xFF3B1E08), Color(0xFF4A2510), Color(0xFF2E1506)],
            ),
          ),
        child: Stack(
          children: [
            // Embossed border frame
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: const Color(0xFFD4A84B).withAlpha(80), width: 1),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: const Color(0xFFD4A84B).withAlpha(40), width: 0.5),
                  ),
                ),
              ),
            ),

            // Title block
            Positioned(
              top: 60, left: 0, right: 0,
              child: Column(
                children: [
                  // Decorative line
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Row(
                      children: [
                        Expanded(child: Container(height: 0.5, color: const Color(0xFFD4A84B).withAlpha(100))),
                        const SizedBox(width: 10),
                        Icon(Icons.auto_stories_rounded, size: 14, color: const Color(0xFFD4A84B).withAlpha(180)),
                        const SizedBox(width: 10),
                        Expanded(child: Container(height: 0.5, color: const Color(0xFFD4A84B).withAlpha(100))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'CELADON',
                    style: TextStyle(
                      fontSize: 28, letterSpacing: 10, fontWeight: FontWeight.w700,
                      color: const Color(0xFFD4A84B).withAlpha(230),
                      shadows: [Shadow(color: Colors.black.withAlpha(120), blurRadius: 8)],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Study Companion',
                    style: TextStyle(
                      fontSize: 11, letterSpacing: 3,
                      color: const Color(0xFFD4A84B).withAlpha(140),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 40),
                    child: Row(
                      children: [
                        Expanded(child: Container(height: 0.5, color: const Color(0xFFD4A84B).withAlpha(100))),
                        const SizedBox(width: 10),
                        Icon(Icons.stars_rounded, size: 10, color: const Color(0xFFD4A84B).withAlpha(180)),
                        const SizedBox(width: 10),
                        Expanded(child: Container(height: 0.5, color: const Color(0xFFD4A84B).withAlpha(100))),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Pen/pencil illustration (simple)
            Positioned(
              bottom: 90, left: 0, right: 0,
              child: CustomPaint(painter: _PenIllustrationPainter(), child: const SizedBox(height: 60)),
            ),

            // Open me hint
            if (!coverOpen)
              Positioned(
                bottom: 36, left: 0, right: 0,
                child: Column(
                  children: [
                    ScaleTransition(
                      scale: claspPulse,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFD4A84B).withAlpha(180)),
                          borderRadius: BorderRadius.circular(20),
                          color: const Color(0xFFD4A84B).withAlpha(18),
                        ),
                        child: const Text(
                          '✦  Open  ✦',
                          style: TextStyle(
                            fontSize: 11, letterSpacing: 3,
                            color: Color(0xFFD4A84B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        ),
      ),
    );
  }
}

class _PenIllustrationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gold = Paint()..color = const Color(0xFFD4A84B).withAlpha(140)..strokeWidth = 2..style = PaintingStyle.stroke;
    final goldFill = Paint()..color = const Color(0xFFD4A84B).withAlpha(80);
    final cx = size.width / 2;
    final cy = size.height / 2;
    // Pen body
    final path = Path()
      ..moveTo(cx - 60, cy - 4)
      ..lineTo(cx + 50, cy - 4)
      ..lineTo(cx + 50, cy + 4)
      ..lineTo(cx - 60, cy + 4)
      ..close();
    canvas.drawPath(path, goldFill);
    canvas.drawPath(path, gold);
    // Nib
    final nib = Path()
      ..moveTo(cx + 50, cy - 4)
      ..lineTo(cx + 70, cy)
      ..lineTo(cx + 50, cy + 4)
      ..close();
    canvas.drawPath(nib, goldFill);
    canvas.drawPath(nib, gold);
    // Clip ring
    canvas.drawRect(Rect.fromLTWH(cx - 62, cy - 7, 8, 14), goldFill);
    canvas.drawRect(Rect.fromLTWH(cx - 62, cy - 7, 8, 14), gold);
  }
  @override bool shouldRepaint(_) => false;
}
