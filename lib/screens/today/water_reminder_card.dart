import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';

// ─── WATER REMINDER CARD ──────────────────────────────────────────────────────

class WaterReminderCard extends StatelessWidget {
  const WaterReminderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFDEEDF4),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFB0D4E0)),
        boxShadow: const [
          BoxShadow(
            color: CeladonColors.softShadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        children: [
          Text('💧', style: TextStyle(fontSize: 20)),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Drink Water!',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF3A6E8A),
                  ),
                ),
                Text(
                  'Stay hydrated today 💙',
                  style: TextStyle(fontSize: 9.5, color: Color(0xFF6A9EB0)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
