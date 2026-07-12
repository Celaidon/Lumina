import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';

// ─── PROGRESS BAR ────────────────────────────────────────────────────────────

class ProgressBar extends StatelessWidget {
  final int done;
  final int total;
  const ProgressBar({super.key, required this.done, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$done of $total tasks complete',
                style: const TextStyle(fontSize: 12, color: CeladonColors.inkBrown, fontWeight: FontWeight.w500)),
            Text('${(pct * 100).round()}%',
                style: const TextStyle(fontSize: 12, color: CeladonColors.sage, fontWeight: FontWeight.w700)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: CeladonColors.ruleLine,
            valueColor: const AlwaysStoppedAnimation(CeladonColors.sage),
          ),
        ),
      ],
    );
  }
}
