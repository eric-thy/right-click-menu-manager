import 'package:flutter/material.dart';

class Motion {
  static const Duration fast = Duration(milliseconds: 110);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 340);

  static const Curve pressIn = Curves.easeOutCubic;
  static const Curve springOut = Curves.easeOutBack;
  static const Curve smooth = Curves.easeOutCubic;
}

/// Scales its child on pointer down and springs back on release while leaving
/// the actual tap handling to the wrapped button. This gives every normal
/// Material button a soft, tactile response without replacing it.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.94,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _down = false;

  void _onDown(PointerDownEvent event) {
    if (!widget.enabled) return;
    setState(() => _down = true);
  }

  void _onUp() {
    if (!_down) return;
    setState(() => _down = false);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _onDown,
      onPointerUp: (_) => _onUp(),
      onPointerCancel: (_) => _onUp(),
      child: AnimatedScale(
        scale: _down ? widget.pressedScale : 1,
        duration: _down ? Motion.fast : const Duration(milliseconds: 320),
        curve: _down ? Motion.pressIn : Motion.springOut,
        child: widget.child,
      ),
    );
  }
}

/// A hover-aware surface used by list rows and compact cards.
class HoverSurface extends StatefulWidget {
  const HoverSurface({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 14,
    this.baseColor = Colors.transparent,
    this.hoverColor = const Color(0xFFF7F8FA),
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color baseColor;
  final Color hoverColor;

  @override
  State<HoverSurface> createState() => _HoverSurfaceState();
}

class _HoverSurfaceState extends State<HoverSurface> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor:
          widget.onTap == null ? MouseCursor.defer : SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: Motion.normal,
          curve: Motion.smooth,
          color: _hover ? widget.hoverColor : widget.baseColor,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Fade + subtle upward slide used whenever the main content swaps.
class SmoothSwitcher extends StatelessWidget {
  const SmoothSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      reverseDuration: const Duration(milliseconds: 160),
      switchInCurve: Motion.smooth,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Motion.smooth,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.012),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
