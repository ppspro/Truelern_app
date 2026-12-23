import 'package:flutter/material.dart';

import 'onboarding_clay_stage.dart';

const List<FloatingClayIconSpec> _kGrowFloatingIcons = [
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_trophy.png',
    alignment: Alignment(-0.84, -0.78),
    sizeFactor: 0.22,
    parallaxSpeed: 105.0,
    bobCycles: 3,
    phaseOffset: 0.20,
    bobAmplitude: 8.5,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_lightbulb.png',
    alignment: Alignment(0.86, -0.66),
    sizeFactor: 0.24,
    parallaxSpeed: 145.0,
    bobCycles: 4,
    phaseOffset: 0.55,
    bobAmplitude: 10.0,
  ),
  FloatingClayIconSpec(
    assetPath: 'assets/images/icon_puzzle.png',
    alignment: Alignment(-0.84, 0.56),
    sizeFactor: 0.23,
    parallaxSpeed: 165.0,
    bobCycles: 3,
    phaseOffset: 0.80,
    bobAmplitude: 7.5,
  ),
];

/// Animated claymorphic illustration for the "Grow Every Day" onboarding step.
class GrowEveryDayIllustration extends StatelessWidget {
  const GrowEveryDayIllustration({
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
      heroAssetPath: 'assets/images/hero_book_plant.png',
      heroSizeFactor: 0.78,
      heroBobAmplitude: 6.5,
      heroParallaxSpeed: 36.0,
      floatingIcons: _kGrowFloatingIcons,
    );
  }
}
