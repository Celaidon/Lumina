import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';
import '../study/study_screen.dart';
import '../syllabus/syllabus_screen.dart';
import '../today/today_screen.dart';
import 'notebook_nav_bar.dart';

// ─── MAIN SHELL ──────────────────────────────────────────────────────────────

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      const TodayScreen(),
      const StudyScreen(),
      const SyllabusScreen(),
    ];

    final ct = context.ct;
    return Scaffold(
      backgroundColor: ct.bg,
      body: screens[_currentIndex],
      bottomNavigationBar: NotebookNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}
