import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../theme/celadon_theme.dart';
import '../../widgets/notebook_background.dart';

// ── Welcome overlay + page-flip route
class WelcomeOverlay extends StatefulWidget {
  final String userName;
  final Widget destination;
  const WelcomeOverlay({super.key, required this.userName, required this.destination});
  @override
  State<WelcomeOverlay> createState() => _WelcomeOverlayState();
}

class _WelcomeOverlayState extends State<WelcomeOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fade;
  late final Animation<double> _slide;
  bool _showMain = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800));
    _fade  = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.4)));
    _slide = Tween<double>(begin: 30, end: 0).animate(CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.5, curve: Curves.easeOut)));
    _ctrl.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _showMain = true);
      });
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    if (_showMain) return widget.destination;
    return Scaffold(
      backgroundColor: CeladonColors.cream,
      body: NotebookBackground(
        child: Center(
          child: AnimatedBuilder(
            animation: _ctrl,
            builder: (_, __) => Transform.translate(
              offset: Offset(0, _slide.value),
              child: Opacity(
                opacity: _fade.value,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('✦', style: TextStyle(fontSize: 28, color: CeladonColors.terracotta)),
                    const SizedBox(height: 12),
                    Text(
                      'Welcome back,',
                      style: const TextStyle(fontSize: 14, color: CeladonColors.mutedSage, letterSpacing: 1),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.userName,
                      style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: CeladonColors.inkBrown),
                    ),
                    const SizedBox(height: 16),
                    const Text('Your journal is ready 📖', style: TextStyle(fontSize: 12, color: CeladonColors.mutedSage)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Page flip route (3-D Y-axis flip transition)
class PageFlipRoute extends PageRouteBuilder {
  final Widget page;
  final String userName;

  PageFlipRoute({required this.page, required this.userName})
      : super(
          transitionDuration: const Duration(milliseconds: 900),
          reverseTransitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (context, animation, secondaryAnimation) =>
              WelcomeOverlay(userName: userName, destination: page),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final flip = Tween<double>(begin: math.pi / 2, end: 0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );
            return AnimatedBuilder(
              animation: flip,
              builder: (_, c) => Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(flip.value),
                child: c,
              ),
              child: child,
            );
          },
        );
}
