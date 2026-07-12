import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';
import '../../widgets/pressable.dart';

class NotebookNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const NotebookNavBar({super.key, required this.currentIndex, required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.today_rounded, 'Today'),
      (Icons.menu_book_rounded, 'Study'),
      (Icons.route_rounded, 'Roadmap'),
    ];

    final ct = context.ct;
    return Container(
      decoration: BoxDecoration(
        color: ct.surfaceAlt,
        border: Border(top: BorderSide(color: ct.border, width: 1.5)),
        boxShadow: [BoxShadow(color: ct.shadow, blurRadius: 12, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (int i = 0; i < items.length; i++)
                Pressable(
                  hoverScale: 1.08,
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: currentIndex == i ? ct.sageLight : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 1.0, end: currentIndex == i ? 1.18 : 1.0),
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutBack,
                          builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
                          child: Icon(items[i].$1,
                              color: currentIndex == i ? ct.sage : ct.textSecondary,
                              size: 22),
                        ),
                        const SizedBox(height: 3),
                        Text(items[i].$2,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: currentIndex == i ? FontWeight.w700 : FontWeight.w400,
                              color: currentIndex == i ? ct.sage : ct.textSecondary,
                              letterSpacing: 0.3,
                            )),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
