import 'package:flutter/material.dart';

/// Descriptor for a floating claymorphic icon layered around a central hero.
class FloatingClayIconSpec {
  const FloatingClayIconSpec({
    required this.assetPath,
    required this.alignment,
    required this.sizeFactor,
    required this.parallaxSpeed,
    required this.bobCycles,
    required this.phaseOffset,
    required this.bobAmplitude,
  });

  final String assetPath;
  final Alignment alignment;
  final double sizeFactor;
  final double parallaxSpeed;
  final int bobCycles;
  final double phaseOffset;
  final double bobAmplitude;
}

/// Shared animated claymorphic stage providing continuous staggered
/// [Curves.easeInOutSine] bobbing, [PageController] horizontal swipe parallax,
/// and an optional hero-only launch transition.
class OnboardingClayStage extends StatefulWidget {
  const OnboardingClayStage({
    super.key,
    required this.size,
    required this.pageController,
    required this.pageIndex,
    required this.heroAssetPath,
    required this.floatingIcons,
    this.heroSizeFactor = 0.78,
    this.heroBobAmplitude = 6.5,
    this.heroParallaxSpeed = 36.0,
    this.heroOnTop = false,
    this.launchAnimation,
  });

  final double size;
  final PageController pageController;
  final int pageIndex;
  final String heroAssetPath;
  final List<FloatingClayIconSpec> floatingIcons;
  final double heroSizeFactor;
  final double heroBobAmplitude;
  final double heroParallaxSpeed;
  final bool heroOnTop;
  final Animation<double>? launchAnimation;

  @override
  State<OnboardingClayStage> createState() => _OnboardingClayStageState();
}

class _OnboardingClayStageState extends State<OnboardingClayStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  static double _smoothBob({
    required double t,
    required int cycles,
    required double phaseOffset,
    required double amplitude,
  }) {
    final wrapped = (t * cycles + phaseOffset) % 1.0;
    final tri = wrapped < 0.5 ? wrapped * 2.0 : 2.0 * (1.0 - wrapped);
    final eased = Curves.easeInOutSine.transform(tri);
    return (eased - 0.5) * 2.0 * amplitude;
  }

  double _currentPageDelta() {
    if (!widget.pageController.hasClients ||
        !widget.pageController.position.haveDimensions) {
      return 0.0;
    }
    final page = widget.pageController.page;
    if (page == null) return 0.0;
    return (page - widget.pageIndex).clamp(-1.5, 1.5);
  }

  ({Offset offset, double opacity, double scale}) _launchTransform(
    double stageSize,
  ) {
    final launchValue = widget.launchAnimation?.value ?? 0.0;
    if (launchValue <= 0.0) {
      return (offset: Offset.zero, opacity: 1.0, scale: 1.0);
    }

    // Brief anticipation dip before diagonal upward blast-off.
    const dipEnd = 0.22;
    const dipX = -10.0;
    const dipY = 14.0;

    if (launchValue <= dipEnd) {
      final dipT = Curves.easeOut.transform(launchValue / dipEnd);
      return (
        offset: Offset(dipX * dipT, dipY * dipT),
        opacity: 1.0,
        scale: 1.0 - 0.03 * dipT,
      );
    }

    final blastT = Curves.easeInCubic.transform(
      ((launchValue - dipEnd) / (1.0 - dipEnd)).clamp(0.0, 1.0),
    );
    final dx = dipX + (stageSize * 0.95 - dipX) * blastT;
    final dy = dipY - (stageSize * 1.15 + dipY) * blastT;

    final fadeT = ((launchValue - 0.50) / 0.50).clamp(0.0, 1.0);
    final opacity = (1.0 - Curves.easeIn.transform(fadeT)).clamp(0.0, 1.0);

    return (
      offset: Offset(dx, dy),
      opacity: opacity,
      scale: 0.97 + 0.05 * blastT,
    );
  }

  @override
  Widget build(BuildContext context) {
    final stageSize = widget.size;
    final listenables = <Listenable>[
      widget.pageController,
      _floatController,
      if (widget.launchAnimation != null) widget.launchAnimation!,
    ];

    return SizedBox(
      width: stageSize,
      height: stageSize,
      child: AnimatedBuilder(
        animation: Listenable.merge(listenables),
        builder: (context, _) {
          final t = _floatController.value;
          final pageDelta = _currentPageDelta();
          final heroBobY = _smoothBob(
            t: t,
            cycles: 2,
            phaseOffset: 0.0,
            amplitude: widget.heroBobAmplitude,
          );
          final launch = _launchTransform(stageSize);
          final heroOpacity =
              ((1.0 - pageDelta.abs() * 0.45) * launch.opacity).clamp(
                0.0,
                1.0,
              );
          final heroScale =
              ((1.0 - pageDelta.abs() * 0.07) * launch.scale).clamp(0.84, 1.08);

          final heroLayer = Opacity(
            opacity: heroOpacity,
            child: Transform.translate(
              offset: Offset(
                -pageDelta * widget.heroParallaxSpeed + launch.offset.dx,
                heroBobY + launch.offset.dy,
              ),
              child: Transform.scale(
                scale: heroScale,
                child: Image.asset(
                  widget.heroAssetPath,
                  width: stageSize * widget.heroSizeFactor,
                  height: stageSize * widget.heroSizeFactor,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          );

          final iconLayers = <Widget>[
            for (final icon in widget.floatingIcons)
              _FloatingParallaxIcon(
                spec: icon,
                stageSize: stageSize,
                pageDelta: pageDelta,
                bobY: _smoothBob(
                  t: t,
                  cycles: icon.bobCycles,
                  phaseOffset: icon.phaseOffset,
                  amplitude: icon.bobAmplitude,
                ),
              ),
          ];

          return Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: widget.heroOnTop
                ? [...iconLayers, heroLayer]
                : [heroLayer, ...iconLayers],
          );
        },
      ),
    );
  }
}

class _FloatingParallaxIcon extends StatelessWidget {
  const _FloatingParallaxIcon({
    required this.spec,
    required this.stageSize,
    required this.pageDelta,
    required this.bobY,
  });

  final FloatingClayIconSpec spec;
  final double stageSize;
  final double pageDelta;
  final double bobY;

  @override
  Widget build(BuildContext context) {
    final iconSize = stageSize * spec.sizeFactor;
    final opacity = (1.0 - pageDelta.abs() * 0.65).clamp(0.0, 1.0);
    final parallaxX = -pageDelta * spec.parallaxSpeed;
    final parallaxY = pageDelta.abs() * 12.0;

    return Align(
      alignment: spec.alignment,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(parallaxX, bobY + parallaxY),
          child: Image.asset(
            spec.assetPath,
            width: iconSize,
            height: iconSize,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}

const List<FloatingClayIconSpec> _kLearnFunFloatingIcons = [
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_plane.png',
    alignment: Alignment(-0.84, -0.74),
    sizeFactor: 0.22,
    parallaxSpeed: 135.0,
    bobCycles: 3,
    phaseOffset: 0.12,
    bobAmplitude: 8.5,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_reader_math_left.png',
    alignment: Alignment(-0.88, -0.04),
    sizeFactor: 0.20,
    parallaxSpeed: 105.0,
    bobCycles: 4,
    phaseOffset: 0.38,
    bobAmplitude: 7.5,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_magnifier.png',
    alignment: Alignment(-0.82, 0.64),
    sizeFactor: 0.21,
    parallaxSpeed: 155.0,
    bobCycles: 3,
    phaseOffset: 0.65,
    bobAmplitude: 8.0,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_globe.png',
    alignment: Alignment(0.84, -0.72),
    sizeFactor: 0.22,
    parallaxSpeed: 120.0,
    bobCycles: 2,
    phaseOffset: 0.28,
    bobAmplitude: 7.0,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_reader_star_note_right.png',
    alignment: Alignment(0.88, 0.04),
    sizeFactor: 0.22,
    parallaxSpeed: 165.0,
    bobCycles: 4,
    phaseOffset: 0.82,
    bobAmplitude: 9.0,
  ),
];

/// Animated claymorphic illustration for Screen 1 ("Learn with Fun").
class LearnWithFunIllustration extends StatelessWidget {
  const LearnWithFunIllustration({
    super.key,
    required this.size,
    required this.pageController,
    required this.pageIndex,
  });

  final double size;
  final PageController pageController;
  final int pageIndex;

  @override
  Widget build(BuildContext context) {
    return OnboardingClayStage(
      size: size,
      pageController: pageController,
      pageIndex: pageIndex,
      heroAssetPath: 'assets/images/hero_student_reader.png',
      heroSizeFactor: 0.78,
      heroBobAmplitude: 6.5,
      heroParallaxSpeed: 36.0,
      floatingIcons: _kLearnFunFloatingIcons,
    );
  }
}

const List<FloatingClayIconSpec> _kLimitsFloatingIcons = [
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_star_left.png',
    alignment: Alignment(-0.84, -0.22),
    sizeFactor: 0.32,
    parallaxSpeed: 110.0,
    bobCycles: 3,
    phaseOffset: 0.16,
    bobAmplitude: 8.5,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_star_top.png',
    alignment: Alignment(0.56, -0.84),
    sizeFactor: 0.21,
    parallaxSpeed: 145.0,
    bobCycles: 4,
    phaseOffset: 0.44,
    bobAmplitude: 7.5,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_cloud_right.png',
    alignment: Alignment(0.86, -0.44),
    sizeFactor: 0.24,
    parallaxSpeed: 165.0,
    bobCycles: 2,
    phaseOffset: 0.68,
    bobAmplitude: 9.0,
  ),
];

/// Animated claymorphic illustration for Screen 3 ("Learning Without Limits").
class LearningWithoutLimitsIllustration extends StatelessWidget {
  const LearningWithoutLimitsIllustration({
    super.key,
    required this.size,
    required this.pageController,
    required this.pageIndex,
    required this.launchAnimation,
  });

  final double size;
  final PageController pageController;
  final int pageIndex;
  final Animation<double> launchAnimation;

  @override
  Widget build(BuildContext context) {
    return OnboardingClayStage(
      size: size,
      pageController: pageController,
      pageIndex: pageIndex,
      heroAssetPath: 'assets/images/hero_astronaut_rocket.png',
      heroSizeFactor: 0.80,
      heroBobAmplitude: 6.5,
      heroParallaxSpeed: 36.0,
      heroOnTop: true,
      floatingIcons: _kLimitsFloatingIcons,
      launchAnimation: launchAnimation,
    );
  }
}
