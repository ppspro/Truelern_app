import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Smooth 60fps 2D skeletal / puppet-rig classroom animation showing smiling
/// students enthusiastically raising their hands on staggered cycles.
///
/// Built with a pure `CustomPainter` hierarchical bone rig (pelvis -> torso ->
/// head/hair -> shoulder -> elbow -> wrist/hand) so it renders razor-sharp at
/// every screen density with zero GIF bloat and respects reduced-motion
/// preferences.
class AnimatedClassroomHero extends StatefulWidget {
  const AnimatedClassroomHero({super.key, this.height = 192.0});

  final double height;

  @override
  State<AnimatedClassroomHero> createState() => _AnimatedClassroomHeroState();
}

class _AnimatedClassroomHeroState extends State<AnimatedClassroomHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    )..repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
      _controller.value = 0.25; // Peak cheerful hand-raised pose.
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _ClassroomRigPainter(
                progress: _controller.value,
                isDark: isDark,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _ClassroomRigPainter extends CustomPainter {
  _ClassroomRigPainter({required this.progress, required this.isDark});

  final double progress;
  final bool isDark;

  static const double _twoPi = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final phase = progress * _twoPi;

    // 1. Warm sunlit classroom wall backdrop
    final bgRect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? const [Color(0xFF1E293B), Color(0xFF283548), Color(0xFF1B2434)]
            : const [Color(0xFFFFF8E7), Color(0xFFFEF3D6), Color(0xFFEAF2FF)],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // 2. Left window with soft sky & diagonal sunbeams
    _drawWindowAndRays(canvas, w, h, phase);

    // 3. Back wall whiteboard & bookshelf
    _drawWhiteboard(canvas, w, h);
    _drawBookshelf(canvas, w, h);

    // 4. Floor band
    final floorY = h * 0.78;
    canvas.drawRect(
      Rect.fromLTWH(0, floorY, w, h - floorY),
      Paint()..color = isDark ? const Color(0xFF2A241E) : const Color(0xFFE5C9A1),
    );

    // 5. Potted plant on far right
    _drawPlant(canvas, w * 0.92, h * 0.73, h * 0.22, phase);

    // 6. Back-row articulated student rigs (staggered raise cycles)
    _drawStudentRig(
      canvas: canvas,
      anchor: Offset(w * 0.20, h * 0.74),
      scale: h / 245,
      phase: phase + 2.1,
      sweaterColor: const Color(0xFF2563EB), // Royal blue hoodie
      sleeveShade: const Color(0xFF1D4ED8),
      skinColor: const Color(0xFFD8A07A),
      hairColor: const Color(0xFF2B1B12),
      raiseLeftHand: false,
      hasPonytail: false,
      isHero: false,
      blinkOffset: 0.37,
    );

    _drawStudentRig(
      canvas: canvas,
      anchor: Offset(w * 0.80, h * 0.74),
      scale: h / 245,
      phase: phase + 4.2,
      sweaterColor: const Color(0xFF0D9488), // Teal cardigan
      sleeveShade: const Color(0xFF0F766E),
      skinColor: const Color(0xFFC88A65),
      hairColor: const Color(0xFF1F1612),
      raiseLeftHand: true,
      hasPonytail: true,
      isHero: false,
      blinkOffset: 0.71,
    );

    // Back-row wooden desks
    _drawDesk(canvas, w * 0.08, h * 0.73, w * 0.24, h * 0.06, isBack: true);
    _drawDesk(canvas, w * 0.68, h * 0.73, w * 0.24, h * 0.06, isBack: true);

    // 7. Hero center articulated student rig (mustard sweater matching TrueLern hero)
    _drawStudentRig(
      canvas: canvas,
      anchor: Offset(w * 0.50, h * 0.82),
      scale: h / 188,
      phase: phase,
      sweaterColor: const Color(0xFFE5A024), // Warm mustard knit sweater
      sleeveShade: const Color(0xFFC98512),
      skinColor: const Color(0xFFF2C6A0),
      hairColor: const Color(0xFF5A3825),
      raiseLeftHand: true,
      hasPonytail: true,
      isHero: true,
      blinkOffset: 0.14,
    );

    // 8. Hero foreground desk + open notebook + pencil cup
    _drawHeroDesk(canvas, w, h);

    // 9. Animated sparkles floating near the raised hands
    _drawSparkles(canvas, w, h, phase);

    // Subtle soft edge vignette for crisp card framing
    final vignette = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.black.withValues(alpha: 0.04),
          Colors.transparent,
          Colors.black.withValues(alpha: isDark ? 0.20 : 0.06),
        ],
        stops: const [0.0, 0.75, 1.0],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, vignette);
  }

  void _drawWindowAndRays(Canvas canvas, double w, double h, double phase) {
    final winRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.04, h * 0.07, w * 0.20, h * 0.44),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      winRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF334155), Color(0xFF475569)]
              : const [Color(0xFFBAE6FD), Color(0xFFE0F2FE)],
        ).createShader(winRect.outerRect),
    );
    final framePaint = Paint()
      ..color = isDark ? const Color(0xFF475569) : const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawRRect(winRect, framePaint);
    canvas.drawLine(
      Offset(w * 0.14, h * 0.07),
      Offset(w * 0.14, h * 0.51),
      framePaint,
    );
    canvas.drawLine(
      Offset(w * 0.04, h * 0.29),
      Offset(w * 0.24, h * 0.29),
      framePaint,
    );

    // Soft pulsing diagonal sunbeam
    final rayAlpha = (isDark ? 0.05 : 0.22) + (math.sin(phase) * 0.04);
    final rayPath = Path()
      ..moveTo(w * 0.04, h * 0.07)
      ..lineTo(w * 0.24, h * 0.07)
      ..lineTo(w * 0.72, h)
      ..lineTo(w * 0.28, h)
      ..close();
    canvas.drawPath(
      rayPath,
      Paint()..color = const Color(0xFFFFF3B0).withValues(alpha: rayAlpha),
    );
  }

  void _drawWhiteboard(Canvas canvas, double w, double h) {
    final boardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.30, h * 0.09, w * 0.42, h * 0.34),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      boardRect,
      Paint()..color = isDark ? const Color(0xFF334155) : Colors.white,
    );
    canvas.drawRRect(
      boardRect,
      Paint()
        ..color = isDark ? const Color(0xFF475569) : const Color(0xFFD6DCE8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Subtle decorative lines on whiteboard
    final markerColor = isDark
        ? const Color(0xFF93C5FD).withValues(alpha: 0.45)
        : const Color(0xFF1E4ED8).withValues(alpha: 0.28);
    final linePaint = Paint()
      ..color = markerColor
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.35, h * 0.19),
      Offset(w * 0.56, h * 0.19),
      linePaint,
    );
    canvas.drawLine(
      Offset(w * 0.35, h * 0.26),
      Offset(w * 0.50, h * 0.26),
      linePaint..color = const Color(0xFF10B981).withValues(alpha: 0.35),
    );
    // Little lightbulb icon on board
    canvas.drawCircle(
      Offset(w * 0.64, h * 0.23),
      h * 0.042,
      Paint()..color = const Color(0xFFF59E0B).withValues(alpha: 0.35),
    );
  }

  void _drawBookshelf(Canvas canvas, double w, double h) {
    final sx = w * 0.76;
    final sy = h * 0.14;
    final sw = w * 0.16;
    final sh = h * 0.34;
    final shelfBg = Paint()
      ..color = isDark ? const Color(0xFF3B2F25) : const Color(0xFFD9B082);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(sx, sy, sw, sh),
        const Radius.circular(4),
      ),
      shelfBg,
    );

    final bookColors = [
      const Color(0xFFEF4444),
      const Color(0xFF3B82F6),
      const Color(0xFF10B981),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
    ];
    for (var row = 0; row < 2; row++) {
      final shelfY = sy + (row + 1) * (sh / 2) - 4;
      canvas.drawRect(
        Rect.fromLTWH(sx + 3, shelfY, sw - 6, 4),
        Paint()..color = isDark ? const Color(0xFF271F19) : const Color(0xFFC19263),
      );
      for (var b = 0; b < 5; b++) {
        final bh = 16.0 + ((b + row) % 3) * 4.0;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(sx + 6 + b * ((sw - 14) / 5), shelfY - bh, 7, bh),
            const Radius.circular(1.5),
          ),
          Paint()
            ..color = bookColors[(b + row * 2) % bookColors.length]
                .withValues(alpha: isDark ? 0.65 : 0.85),
        );
      }
    }
  }

  void _drawPlant(Canvas canvas, double cx, double baseY, double size, double phase) {
    final sway = math.sin(phase * 0.7) * 0.06;
    canvas.save();
    canvas.translate(cx, baseY);
    // Leaves
    final leafPaint = Paint()..color = const Color(0xFF16A34A);
    for (var i = -1; i <= 1; i++) {
      canvas.save();
      canvas.rotate(i * 0.45 + sway);
      canvas.drawOval(
        Rect.fromCenter(center: Offset(0, -size * 0.55), width: size * 0.30, height: size * 0.70),
        leafPaint..color = i == 0 ? const Color(0xFF15803D) : const Color(0xFF22C55E),
      );
      canvas.restore();
    }
    // Pot
    final potPath = Path()
      ..moveTo(-size * 0.28, -size * 0.16)
      ..lineTo(size * 0.28, -size * 0.16)
      ..lineTo(size * 0.20, size * 0.25)
      ..lineTo(-size * 0.20, size * 0.25)
      ..close();
    canvas.drawPath(potPath, Paint()..color = const Color(0xFFD97706));
    canvas.restore();
  }

  void _drawDesk(Canvas canvas, double x, double y, double w, double h, {bool isBack = false}) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        const Radius.circular(4),
      ),
      Paint()
        ..color = isDark
            ? const Color(0xFF473728)
            : (isBack ? const Color(0xFFD6A87A) : const Color(0xFFC89666)),
    );
  }

  void _drawHeroDesk(Canvas canvas, double w, double h) {
    final deskTop = h * 0.80;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.16, deskTop, w * 0.68, h * 0.20),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? const [Color(0xFF5A4331), Color(0xFF3E2D20)]
              : const [Color(0xFFD4A276), Color(0xFFBC8A5F)],
        ).createShader(Rect.fromLTWH(w * 0.16, deskTop, w * 0.68, h * 0.20)),
    );
    // Subtle desk bevel
    canvas.drawRect(
      Rect.fromLTWH(w * 0.16, deskTop, w * 0.68, 4),
      Paint()..color = Colors.white.withValues(alpha: isDark ? 0.08 : 0.25),
    );

    // Open white notebook
    final bookLeft = Path()
      ..moveTo(w * 0.37, deskTop + 4)
      ..lineTo(w * 0.50, deskTop + 8)
      ..lineTo(w * 0.48, deskTop + 26)
      ..lineTo(w * 0.33, deskTop + 22)
      ..close();
    final bookRight = Path()
      ..moveTo(w * 0.50, deskTop + 8)
      ..lineTo(w * 0.63, deskTop + 4)
      ..lineTo(w * 0.67, deskTop + 22)
      ..lineTo(w * 0.52, deskTop + 26)
      ..close();
    canvas.drawPath(bookLeft, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawPath(bookRight, Paint()..color = const Color(0xFFF1F5F9));

    // Pencil cup on left
    final cupX = w * 0.23;
    final cupY = deskTop - 10;
    canvas.drawLine(
      Offset(cupX + 5, cupY),
      Offset(cupX + 1, cupY - 14),
      Paint()
        ..color = const Color(0xFFEF4444)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      Offset(cupX + 12, cupY),
      Offset(cupX + 16, cupY - 17),
      Paint()
        ..color = const Color(0xFF2563EB)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cupX, cupY - 2, 18, 20),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF6366F1),
    );
  }

  /// Hierarchical 2D skeletal puppet rig for a smiling student raising one hand.
  void _drawStudentRig({
    required Canvas canvas,
    required Offset anchor,
    required double scale,
    required double phase,
    required Color sweaterColor,
    required Color sleeveShade,
    required Color skinColor,
    required Color hairColor,
    required bool raiseLeftHand,
    required bool hasPonytail,
    required bool isHero,
    required double blinkOffset,
  }) {
    // Smooth periodic hand-raise curve (0.0 resting -> 1.0 enthusiastically high)
    final raiseCycle = (math.sin(phase) * 0.5 + 0.5);
    final raiseAmount = Curves.easeInOutCubic.transform(
      raiseCycle.clamp(0.18, 1.0),
    );
    final breathe = math.sin(phase * 1.0) * 2.4;
    final wave = math.sin(phase * 3.0) * 0.16 * raiseAmount;
    final torsoTilt = (raiseLeftHand ? -0.05 : 0.05) * raiseAmount;
    final headBob = math.sin(phase * 2.0) * 0.045;

    // Blink detector (brief natural blink every cycle)
    final blinkDist = ((progress - blinkOffset) % 1.0).abs();
    final isBlinking = blinkDist < 0.032 || blinkDist > 0.968;

    canvas.save();
    canvas.translate(anchor.dx, anchor.dy);
    canvas.scale(scale, scale);

    // ── Bone 1: Pelvis -> Torso ──
    canvas.save();
    canvas.translate(0, -14 + breathe * 0.5);
    canvas.rotate(torsoTilt);

    // Hair back layer (if ponytail / long hair)
    if (hasPonytail) {
      final tailSwing = math.sin(phase - 0.6) * 0.12;
      canvas.save();
      canvas.translate(0, -68);
      canvas.rotate(tailSwing);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-26, -6, 52, 46),
          const Radius.circular(24),
        ),
        Paint()..color = hairColor,
      );
      canvas.restore();
    }

    // Torso sweater shape
    final torsoPath = Path()
      ..moveTo(-26, 16)
      ..quadraticBezierTo(-28, -28, -20, -40)
      ..lineTo(20, -40)
      ..quadraticBezierTo(28, -28, 26, 16)
      ..close();
    canvas.drawPath(torsoPath, Paint()..color = sweaterColor);

    // Crisp white collared shirt neckline
    final collar = Path()
      ..moveTo(-11, -40)
      ..lineTo(0, -29)
      ..lineTo(11, -40)
      ..close();
    canvas.drawPath(collar, Paint()..color = Colors.white);

    // Lanyard detail on hero student
    if (isHero) {
      final lanyard = Paint()
        ..color = const Color(0xFF1E3A8A)
        ..strokeWidth = 2.6
        ..style = PaintingStyle.stroke;
      canvas.drawLine(const Offset(-9, -38), const Offset(0, -8), lanyard);
      canvas.drawLine(const Offset(9, -38), const Offset(0, -8), lanyard);
    }

    // ── Bone 2A: Resting Arm (on desk) ──
    // In Flutter y-down canvas, (0, +L) rotated by +theta swings toward -x (left).
    final restDir = raiseLeftHand ? 1.0 : -1.0;
    _drawArticulatedArm(
      canvas: canvas,
      shoulder: Offset(restDir * 22, -31),
      upperAngle: -restDir * 0.55,
      elbowAngle: restDir * 0.48,
      wristAngle: 0.0,
      upperLen: 26,
      foreLen: 22,
      sleeveColor: sleeveShade,
      skinColor: skinColor,
      openHand: false,
    );

    // ── Bone 2B: Articulated Raised Arm (Shoulder -> Elbow -> Wrist/Open Hand) ──
    final raiseDir = raiseLeftHand ? -1.0 : 1.0;
    // Outward-and-up: viewer's left (-1) uses positive angle (+2.85 rad);
    // viewer's right (+1) uses negative angle (-2.85 rad).
    final upperAngle =
        -raiseDir * (0.55 + (2.30 * raiseAmount)) + (wave * 0.35);
    final elbowAngle = -raiseDir * (-0.30 + (0.20 * raiseAmount)) + (wave * 0.45);
    final wristAngle = wave * 0.80;
    _drawArticulatedArm(
      canvas: canvas,
      shoulder: Offset(raiseDir * 22, -32),
      upperAngle: upperAngle,
      elbowAngle: elbowAngle,
      wristAngle: wristAngle,
      upperLen: 30,
      foreLen: 28,
      sleeveColor: sweaterColor,
      skinColor: skinColor,
      openHand: true,
    );

    // ── Bone 3: Neck -> Head Rig ──
    canvas.save();
    canvas.translate(0, -40);
    canvas.rotate(headBob + (raiseLeftHand ? 0.04 : -0.04) * raiseAmount);

    // Neck
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6.5, -10, 13, 14),
        const Radius.circular(4),
      ),
      Paint()..color = skinColor,
    );

    // Head oval
    const headCenter = Offset(0, -28);
    canvas.drawOval(
      Rect.fromCenter(center: headCenter, width: 42, height: 46),
      Paint()..color = skinColor,
    );

    // Ears
    canvas.drawCircle(const Offset(-20, -27), 4.5, Paint()..color = skinColor);
    canvas.drawCircle(const Offset(20, -27), 4.5, Paint()..color = skinColor);

    // Rosy joyful cheeks
    final cheekPaint = Paint()
      ..color = const Color(0xFFF43F5E).withValues(alpha: 0.24);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(-11.5, -21), width: 9, height: 5.5),
      cheekPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(11.5, -21), width: 9, height: 5.5),
      cheekPaint,
    );

    // Hair cap & bangs
    final hairPath = Path()
      ..moveTo(-22, -28)
      ..quadraticBezierTo(-24, -55, 0, -54)
      ..quadraticBezierTo(24, -55, 22, -28)
      ..quadraticBezierTo(15, -42, 4, -40)
      ..quadraticBezierTo(-6, -37, -14, -41)
      ..quadraticBezierTo(-19, -37, -22, -28)
      ..close();
    canvas.drawPath(hairPath, Paint()..color = hairColor);

    // Animated Eyes (blinking / sparkling)
    final eyePaint = Paint()
      ..color = const Color(0xFF1F2937)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    if (isBlinking) {
      canvas.drawLine(const Offset(-11, -28), const Offset(-5, -28), eyePaint);
      canvas.drawLine(const Offset(5, -28), const Offset(11, -28), eyePaint);
    } else {
      final dotPaint = Paint()..color = const Color(0xFF1F2937);
      canvas.drawCircle(const Offset(-8, -28), 2.8, dotPaint);
      canvas.drawCircle(const Offset(8, -28), 2.8, dotPaint);
      // Tiny eye catchlights
      canvas.drawCircle(const Offset(-7.1, -29.1), 1.0, Paint()..color = Colors.white);
      canvas.drawCircle(const Offset(8.9, -29.1), 1.0, Paint()..color = Colors.white);
    }

    // Happy Eyebrows
    final browPaint = Paint()
      ..color = hairColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(-8, -33.5), width: 9, height: 5),
      math.pi * 1.15,
      math.pi * 0.70,
      false,
      browPaint,
    );
    canvas.drawArc(
      Rect.fromCenter(center: const Offset(8, -33.5), width: 9, height: 5),
      math.pi * 1.15,
      math.pi * 0.70,
      false,
      browPaint,
    );

    // Big bright joyful smile!
    final smileOpen = 4.0 + (raiseAmount * 3.0);
    final smilePath = Path()
      ..moveTo(-9, -18)
      ..quadraticBezierTo(0, -18 + smileOpen * 1.9, 9, -18)
      ..close();
    canvas.drawPath(smilePath, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = const Color(0xFFB91C1C).withValues(alpha: 0.78)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore(); // End head
    canvas.restore(); // End torso
    canvas.restore(); // End student anchor
  }

  void _drawArticulatedArm({
    required Canvas canvas,
    required Offset shoulder,
    required double upperAngle,
    required double elbowAngle,
    required double wristAngle,
    required double upperLen,
    required double foreLen,
    required Color sleeveColor,
    required Color skinColor,
    required bool openHand,
  }) {
    final sleevePaint = Paint()
      ..color = sleeveColor
      ..strokeWidth = 12.5
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.translate(shoulder.dx, shoulder.dy);
    canvas.rotate(upperAngle);
    // Upper arm bone
    canvas.drawLine(Offset.zero, Offset(0, upperLen), sleevePaint);

    // Elbow joint
    canvas.translate(0, upperLen);
    canvas.rotate(elbowAngle);
    // Forearm bone
    canvas.drawLine(Offset.zero, Offset(0, foreLen), sleevePaint);
    // Cuff
    canvas.drawCircle(Offset(0, foreLen - 1), 5.6, Paint()..color = Colors.white.withValues(alpha: 0.9));

    // Wrist -> Hand
    canvas.translate(0, foreLen + 2);
    canvas.rotate(wristAngle);
    if (openHand) {
      // Friendly open waving hand with splayed fingers
      final handPaint = Paint()..color = skinColor;
      canvas.drawOval(
        Rect.fromCenter(center: const Offset(0, 5), width: 11.5, height: 12.5),
        handPaint,
      );
      final fingerPaint = Paint()
        ..color = skinColor
        ..strokeWidth = 2.8
        ..strokeCap = StrokeCap.round;
      for (final angle in const [-0.55, -0.25, 0.0, 0.25, 0.55]) {
        final dx = math.sin(angle) * 9.5;
        final dy = 6 + math.cos(angle) * 8.5;
        canvas.drawLine(Offset(dx * 0.35, 6), Offset(dx, dy), fingerPaint);
      }
    } else {
      canvas.drawCircle(const Offset(0, 4), 5.8, Paint()..color = skinColor);
    }
    canvas.restore();
  }

  void _drawSparkles(Canvas canvas, double w, double h, double phase) {
    final points = [
      (Offset(w * 0.39, h * 0.20), 0.0, 7.0),
      (Offset(w * 0.62, h * 0.26), 1.7, 5.5),
      (Offset(w * 0.27, h * 0.33), 3.1, 4.8),
      (Offset(w * 0.72, h * 0.32), 4.4, 5.0),
    ];
    for (final (origin, offset, maxR) in points) {
      final pulse = math.sin(phase * 1.5 + offset) * 0.5 + 0.5;
      final r = maxR * (0.45 + 0.55 * pulse);
      final center = origin.translate(0, -pulse * 6.0);
      final paint = Paint()
        ..color = const Color(0xFFF59E0B).withValues(alpha: 0.35 + 0.45 * pulse);
      final star = Path()
        ..moveTo(center.dx, center.dy - r)
        ..quadraticBezierTo(center.dx, center.dy, center.dx + r, center.dy)
        ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + r)
        ..quadraticBezierTo(center.dx, center.dy, center.dx - r, center.dy)
        ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - r)
        ..close();
      canvas.drawPath(star, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ClassroomRigPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
