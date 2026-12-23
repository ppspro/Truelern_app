import 'package:flutter/material.dart';

/// Shared motion tokens inspired by `smart-home` (HAVEN) and `wellbeing-os`
/// in the bundled awesome-web-prompts collection.
abstract final class AppMotion {
  /// Crisp deceleration for page transitions, drawers, and content reveals.
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);

  /// Balanced curve for stateful switches and color transitions.
  static const Curve easeInOut = Cubic(0.65, 0.0, 0.35, 1.0);

  /// Subtle spring curve for active tab pill and micro-interactions.
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1.0);

  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration page = Duration(milliseconds: 340);
  static const Duration reveal = Duration(milliseconds: 420);
  static const Duration pill = Duration(milliseconds: 380);
}

/// Smooth Android/desktop page transition: subtle slide + fade using
/// [AppMotion.easeOutExpo]. iOS keeps native [CupertinoPageTransitionsBuilder]
/// so swipe-back gestures remain native.
class SmoothPageTransitionsBuilder extends PageTransitionsBuilder {
  const SmoothPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;

    final primary = CurvedAnimation(
      parent: animation,
      curve: AppMotion.easeOutExpo,
      reverseCurve: Curves.easeInCubic,
    );
    final secondary = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.easeOutExpo,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(-0.04, 0.0),
      ).animate(secondary),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(primary),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.06, 0.0),
            end: Offset.zero,
          ).animate(primary),
          child: child,
        ),
      ),
    );
  }
}

/// Lightweight GPU-composited entrance reveal (opacity + subtle rise).
/// Respects system reduced-motion settings automatically.
class FadeRiseReveal extends StatefulWidget {
  const FadeRiseReveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.reveal,
    this.offsetY = 14.0,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;

  @override
  State<FadeRiseReveal> createState() => _FadeRiseRevealState();
}

class _FadeRiseRevealState extends State<FadeRiseReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.easeOutExpo,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      return;
    }
    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      Future.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _progress,
      child: widget.child,
      builder: (context, child) {
        final t = _progress.value.clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1.0 - t)),
            child: child,
          ),
        );
      },
    );
  }
}

/// Tactile press-down scale wrapper for interactive cards and CTAs.
class PressScale extends StatefulWidget {
  const PressScale({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.975,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _setPressed(true),
      onTapUp: (_) => _setPressed(false),
      onTapCancel: () => _setPressed(false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: (_pressed && !reduce) ? widget.scale : 1.0,
        duration: AppMotion.fast,
        curve: _pressed ? Curves.easeOutCubic : AppMotion.spring,
        child: widget.child,
      ),
    );
  }
}
