import 'package:flutter/material.dart';

// ─── PRESSABLE (shared hover-lift animation) ────────────────────────────────
//
// Wrap any tappable widget to get a tactile hover response on devices with a
// pointer (web/desktop/trackpad/stylus) — scales up slightly and lifts with a
// soft shadow while the pointer rests over it, settling back when it leaves.
// onTap still fires normally for touch devices, which have no hover state.
// Centralized here so every card / chip / button in the app feels consistent.

class Pressable extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double hoverScale;
  final Duration duration;

  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.hoverScale = 1.04,
    this.duration = const Duration(milliseconds: 180),
  });

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _lift;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.duration);
    _scale = Tween<double>(begin: 1.0, end: widget.hoverScale)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _lift = Tween<double>(begin: 0.0, end: 6.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _onEnter(_) => _ctrl.forward();
  void _onExit(_) => _ctrl.reverse();

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: _onExit,
      cursor: widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -_lift.value),
            child: Transform.scale(scale: _scale.value, child: child),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
