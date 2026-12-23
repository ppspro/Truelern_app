import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shared motion tokens across TrueLern.
///
/// Curves:
/// - [easeOutExpo] for container transforms, horizontal slides, sheets, and tab fade-through.
/// - [easeInOut] for balanced state switches.
/// - [spring] for active tab pill and quiz/assignment completion pop.
abstract final class AppMotion {
  static const Curve easeOutExpo = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeInOut = Cubic(0.65, 0.0, 0.35, 1.0);
  static const Curve spring = Cubic(0.34, 1.56, 0.64, 1.0);

  /// Micro-interactions.
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration normal = Duration(milliseconds: 280);
  static const Duration reveal = Duration(milliseconds: 420);
  static const Duration pill = Duration(milliseconds: 380);

  /// Route & flow transitions:
  static const Duration containerTransform = Duration(milliseconds: 320);
  static const Duration horizontalSlide = Duration(milliseconds: 275);
  static const Duration modalSheet = Duration(milliseconds: 250);
  static const Duration tabFadeThrough = Duration(milliseconds: 220);
  static const Duration rewardPop = Duration(milliseconds: 350);

  /// Smooth bottom modal sheet (250ms slide-up + fade scrim).
  static Future<T?> showSmoothBottomSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    Color? backgroundColor,
    bool isScrollControlled = true,
    bool showDragHandle = true,
    ShapeBorder? shape,
  }) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: reduce ? Duration.zero : modalSheet,
      pageBuilder: (dialogContext, _, _) {
        final effectiveBg =
            backgroundColor ?? Theme.of(dialogContext).colorScheme.surface;
        final child = Material(
          color: effectiveBg,
          clipBehavior: Clip.antiAlias,
          shape:
              shape ??
              const RoundedRectangleBorder(
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showDragHandle)
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 4),
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Theme.of(dialogContext)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              Flexible(child: builder(dialogContext)),
            ],
          ),
        );

        return SafeArea(
          top: isScrollControlled,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(dialogContext).bottom,
              ),
              child: child,
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        if (reduce) return child;
        final curved = CurvedAnimation(
          parent: animation,
          curve: easeOutExpo,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.0, 0.25),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

/// 1. Container Transform page transition (Dashboard → Course / Topic / Assignment Detail).
/// Smoothly expands from a rounded elevated card (92% → 100%, 24px → 0px) over 320ms.
CustomTransitionPage<T> buildContainerTransformPage<T>({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: AppMotion.containerTransform,
    reverseTransitionDuration: const Duration(milliseconds: 260),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: AppMotion.easeOutExpo,
        reverseCurve: Curves.easeInCubic,
      );
      return AnimatedBuilder(
        animation: curved,
        child: child,
        builder: (context, child) {
          final t = curved.value.clamp(0.0, 1.0);
          final radius = 24.0 * (1.0 - t);
          return Opacity(
            opacity: t.clamp(0.0, 1.0),
            child: Transform.scale(
              scale: 0.92 + (0.08 * t),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(radius),
                child: child,
              ),
            ),
          );
        },
      );
    },
  );
}

/// 2. Horizontal Slide X-Axis page transition (Lesson → Next Lesson / Quiz / Runner).
/// Crisp 275ms slide along the X axis with subtle parallax on the previous screen.
CustomTransitionPage<T> buildHorizontalSlidePage<T>({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<T>(
    key: state.pageKey,
    transitionDuration: AppMotion.horizontalSlide,
    reverseTransitionDuration: const Duration(milliseconds: 230),
    child: child,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
          end: const Offset(-0.18, 0.0),
        ).animate(secondary),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(primary),
          child: FadeTransition(
            opacity: Tween<double>(begin: 0.85, end: 1.0).animate(primary),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Default smooth page transition for standard Android/desktop pushes.
/// iOS/macOS keep native [CupertinoPageTransitionsBuilder] for swipe-back gestures.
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

/// 4. Bottom Tab Fade-Through wrapper (92% → 100%, 220ms) that preserves
/// the underlying [StatefulNavigationShell] state without rebuilding tabs.
class TabFadeThrough extends StatefulWidget {
  const TabFadeThrough({
    super.key,
    required this.activeIndex,
    required this.child,
  });

  final int activeIndex;
  final Widget child;

  @override
  State<TabFadeThrough> createState() => _TabFadeThroughState();
}

class _TabFadeThroughState extends State<TabFadeThrough>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.tabFadeThrough,
    value: 1.0,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.easeOutExpo,
  );

  @override
  void didUpdateWidget(covariant TabFadeThrough oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeIndex != widget.activeIndex) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1.0;
      } else {
        _controller.forward(from: 0.0);
      }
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
          opacity: 0.35 + (0.65 * t),
          child: Transform.scale(
            scale: 0.92 + (0.08 * t),
            child: child,
          ),
        );
      },
    );
  }
}

/// Lightweight GPU-composited entrance reveal (opacity + subtle rise).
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

/// 5a. Spring Scale-Up Pop (350ms) for quiz/assignment completion and rewards.
class ScalePopReveal extends StatefulWidget {
  const ScalePopReveal({
    super.key,
    required this.child,
    this.duration = AppMotion.rewardPop,
    this.beginScale = 0.78,
  });

  final Widget child;
  final Duration duration;
  final double beginScale;

  @override
  State<ScalePopReveal> createState() => _ScalePopRevealState();
}

class _ScalePopRevealState extends State<ScalePopReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: AppMotion.spring,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else {
      _controller.forward();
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
        final raw = _progress.value;
        final opacity = raw.clamp(0.0, 1.0);
        final scale = widget.beginScale + ((1.0 - widget.beginScale) * raw);
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
    );
  }
}

/// 5b. Zero-dependency confetti burst overlay played once on quiz/assignment completion.
class ConfettiBurstOverlay extends StatefulWidget {
  const ConfettiBurstOverlay({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  State<ConfettiBurstOverlay> createState() => _ConfettiBurstOverlayState();
}

class _ConfettiBurstOverlayState extends State<ConfettiBurstOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1650),
  );
  late final List<_ConfettiPiece> _pieces = _generatePieces(36);
  bool _started = false;

  static List<_ConfettiPiece> _generatePieces(int count) {
    final rng = math.Random(42);
    const palette = <Color>[
      Color(0xFF0037B1),
      Color(0xFF22D3EE),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFF8A4CFC),
      Color(0xFFEF4444),
    ];
    return List.generate(count, (i) {
      final angle = -math.pi / 2 + (rng.nextDouble() - 0.5) * 1.45;
      final speed = 260 + rng.nextDouble() * 340;
      return _ConfettiPiece(
        color: palette[i % palette.length],
        vx: math.cos(angle) * speed,
        vy: math.sin(angle) * speed,
        width: 6 + rng.nextDouble() * 6,
        height: 4 + rng.nextDouble() * 4,
        spin: (rng.nextDouble() - 0.5) * 12,
        startXOffset: (rng.nextDouble() - 0.5) * 120,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || !widget.enabled) return;
    _started = true;
    if (!MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.enabled)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  if (_controller.value == 0 || _controller.isCompleted) {
                    return const SizedBox.shrink();
                  }
                  return CustomPaint(
                    painter: _ConfettiPainter(
                      pieces: _pieces,
                      progress: _controller.value,
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.color,
    required this.vx,
    required this.vy,
    required this.width,
    required this.height,
    required this.spin,
    required this.startXOffset,
  });

  final Color color;
  final double vx;
  final double vy;
  final double width;
  final double height;
  final double spin;
  final double startXOffset;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter({required this.pieces, required this.progress});

  final List<_ConfettiPiece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 1.65; // seconds elapsed
    final originX = size.width / 2;
    final originY = size.height * 0.24;
    const gravity = 520.0;
    final alpha = (1.0 - math.pow(progress, 2.2)).clamp(0.0, 1.0).toDouble();

    final paint = Paint()..style = PaintingStyle.fill;
    for (final p in pieces) {
      final x = originX + p.startXOffset + p.vx * t;
      final y = originY + p.vy * t + 0.5 * gravity * t * t;
      if (y > size.height + 24) continue;
      paint.color = p.color.withValues(alpha: alpha);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: p.width, height: p.height),
          const Radius.circular(1.5),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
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
