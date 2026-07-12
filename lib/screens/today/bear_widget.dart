import 'dart:async';
import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';

// ─── BEAR WIDGET ──────────────────────────────────────────────────────────────

class BearWidget extends StatefulWidget {
  const BearWidget({super.key});

  @override
  State<BearWidget> createState() => _BearWidgetState();
}

class _BearWidgetState extends State<BearWidget> {
  static const _quotes = [
    '"You\'re doing amazing!\nKeep going! 🌟"',
    '"Every step forward\nbrings you closer! 📚"',
    '"Believe in yourself —\nyou\'ve got this! 💪"',
    '"Focus now,\nshine later! ✨"',
    '"One task at a time,\nyou\'ll get there! 🎯"',
    '"Your hard work\nwill pay off! 🌱"',
    '"Stay curious,\nstay brilliant! 🔍"',
    '"Great things take time.\nBe patient! ⏳"',
  ];

  int _quoteIdx = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted) setState(() => _quoteIdx = (_quoteIdx + 1) % _quotes.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Rotating motivational quote — sits above the bear
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          transitionBuilder: (child, anim) =>
              FadeTransition(opacity: anim, child: child),
          child: Container(
            key: ValueKey(_quoteIdx),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: CeladonColors.sageLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: CeladonColors.mutedSage.withAlpha(80)),
            ),
            child: Text(
              _quotes[_quoteIdx],
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: CeladonColors.inkBrown,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Bear image — white background removed via ColorFilter multiply
        Expanded(
          child: ColorFiltered(
            colorFilter: const ColorFilter.matrix(<double>[
              // R  G  B  A  offset
               1, 0, 0, 0, 0,
               0, 1, 0, 0, 0,
               0, 0, 1, 0, 0,
              -1,-1,-1, 1, 3, // alpha = 1 - average(rgb)  → white→transparent
            ]),
            child: Image.asset(
              'assets/bear.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ],
    );
  }
}
