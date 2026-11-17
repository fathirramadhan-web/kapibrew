import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

enum CapybaraPose {
  idle,
  walk,
  wave,
  brew,
  celebrate,
  sheepish,
  drained,
  sweep,
  sip,
  stretch,
  sleepy,
  write,
}

enum _EarStyle { capyRound, pandaTufted, lopDrop }

enum _HeadgearStyle {
  sprout,
  baristaBeret,
  onsenTowelYuzu,
  chefToque,
  pandaCrest,
  sakuraBow,
}

enum _TailStyle { none, ringedTail, cottonPuff }

enum _ChestOutfit {
  none,
  cafeScarf,
  onsenBand,
  chefKerchiefApron,
  knitScarf,
  pastelCollar,
}

class _SkinPalette {
  final Color fur;
  final Color belly;
  final Color muzzle;
  final Color earInner;
  final Color sprout;
  final Color pawColor;
  final Color outfitMain;
  final Color outfitAccent;
  final _EarStyle earStyle;
  final _HeadgearStyle headgear;
  final _TailStyle tailStyle;
  final _ChestOutfit chestOutfit;
  final bool hasEyeMask;
  final bool hasFreckles;
  final bool hasBunnyNose;

  const _SkinPalette({
    required this.fur,
    required this.belly,
    required this.muzzle,
    required this.earInner,
    required this.sprout,
    required this.pawColor,
    required this.outfitMain,
    required this.outfitAccent,
    required this.earStyle,
    required this.headgear,
    required this.tailStyle,
    required this.chestOutfit,
    this.hasEyeMask = false,
    this.hasFreckles = false,
    this.hasBunnyNose = false,
  });
}

_SkinPalette _paletteForSkin(String skinId) {
  switch (skinId) {
    case 'matcha':
      return const _SkinPalette(
        fur: Color(0xFF9AC27B),
        belly: Color(0xFFF6F0DF),
        muzzle: Color(0xFF6B8E54),
        earInner: Color(0xFFF2AEAC),
        sprout: Color(0xFF659E3D),
        pawColor: Color(0xFF9AC27B),
        outfitMain: Color(0xFFFAF3E2),
        outfitAccent: Color(0xFF5D8743),
        earStyle: _EarStyle.capyRound,
        headgear: _HeadgearStyle.baristaBeret,
        tailStyle: _TailStyle.none,
        chestOutfit: _ChestOutfit.cafeScarf,
        hasFreckles: true,
      );
    case 'yuzu_latte':
      return const _SkinPalette(
        fur: Color(0xFFE5AB57),
        belly: Color(0xFFFFF4DC),
        muzzle: Color(0xFFAD712C),
        earInner: Color(0xFFF5B29A),
        sprout: Color(0xFF83BC4C),
        pawColor: Color(0xFFE5AB57),
        outfitMain: Color(0xFFFFFBF0),
        outfitAccent: Color(0xFFF2AA3B),
        earStyle: _EarStyle.capyRound,
        headgear: _HeadgearStyle.onsenTowelYuzu,
        tailStyle: _TailStyle.none,
        chestOutfit: _ChestOutfit.onsenBand,
      );
    case 'croissant_chef':
      return const _SkinPalette(
        fur: Color(0xFFD19660),
        belly: Color(0xFFFDF3DF),
        muzzle: Color(0xFF966134),
        earInner: Color(0xFFF4ADA0),
        sprout: Color(0xFF88C351),
        pawColor: Color(0xFFD19660),
        outfitMain: Color(0xFFFFFCF5),
        outfitAccent: Color(0xFFD9644A),
        earStyle: _EarStyle.capyRound,
        headgear: _HeadgearStyle.chefToque,
        tailStyle: _TailStyle.none,
        chestOutfit: _ChestOutfit.chefKerchiefApron,
      );
    case 'red_panda':
      return const _SkinPalette(
        fur: Color(0xFFC85F3B),
        belly: Color(0xFFFFF3DF),
        muzzle: Color(0xFFFFF3DF),
        earInner: Color(0xFFFFF3DF),
        sprout: Color(0xFF83BC4C),
        pawColor: Color(0xFF4A3428),
        outfitMain: Color(0xFFF9EED8),
        outfitAccent: Color(0xFFD9695B),
        earStyle: _EarStyle.pandaTufted,
        headgear: _HeadgearStyle.pandaCrest,
        tailStyle: _TailStyle.ringedTail,
        chestOutfit: _ChestOutfit.knitScarf,
        hasEyeMask: true,
      );
    case 'boba_bunny':
      return const _SkinPalette(
        fur: Color(0xFFF5DFD9),
        belly: Color(0xFFFFF9F5),
        muzzle: Color(0xFFEBC8C4),
        earInner: Color(0xFFF3A4AE),
        sprout: Color(0xFF88C351),
        pawColor: Color(0xFFF5DFD9),
        outfitMain: Color(0xFFF296A8),
        outfitAccent: Color(0xFF93BA72),
        earStyle: _EarStyle.lopDrop,
        headgear: _HeadgearStyle.sakuraBow,
        tailStyle: _TailStyle.cottonPuff,
        chestOutfit: _ChestOutfit.pastelCollar,
        hasBunnyNose: true,
      );
    default:
      return const _SkinPalette(
        fur: Color(0xFFB37955),
        belly: Color(0xFFF5E0C9),
        muzzle: Color(0xFF805036),
        earInner: Color(0xFFF2A49C),
        sprout: Color(0xFF88C351),
        pawColor: Color(0xFFB37955),
        outfitMain: Color(0xFFFBF7EE),
        outfitAccent: Color(0xFF88C351),
        earStyle: _EarStyle.capyRound,
        headgear: _HeadgearStyle.sprout,
        tailStyle: _TailStyle.none,
        chestOutfit: _ChestOutfit.none,
      );
  }
}

class CapybaraCharacter extends StatefulWidget {
  final String skinId;
  final CapybaraPose pose;
  final double size;
  final bool animate;
  final bool facingLeft;
  final Color? nightTint;

  const CapybaraCharacter({
    super.key,
    required this.skinId,
    this.pose = CapybaraPose.idle,
    this.size = 120,
    this.animate = true,
    this.facingLeft = false,
    this.nightTint,
  });

  @override
  State<CapybaraCharacter> createState() => _CapybaraCharacterState();
}

class _CapybaraCharacterState extends State<CapybaraCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: Duration(
        milliseconds: widget.pose == CapybaraPose.walk ? 750 : 2200,
      ),
    );
    if (widget.animate) {
      _ctrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CapybaraCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
    final desiredMs = widget.pose == CapybaraPose.walk ? 750 : 2200;
    if (_ctrl.duration?.inMilliseconds != desiredMs) {
      _ctrl.duration = Duration(milliseconds: desiredMs);
      if (widget.animate) {
        _ctrl.repeat();
      }
    }
    if (widget.animate && !_ctrl.isAnimating) {
      _ctrl.repeat();
    } else if (!widget.animate && _ctrl.isAnimating) {
      _ctrl.stop();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _CapybaraPainter(
            skinId: widget.skinId,
            pose: widget.pose,
            t: _ctrl.value,
            facingLeft: widget.facingLeft,
            nightTint: widget.nightTint,
          ),
        );
      },
    );
  }
}

class _CapybaraPainter extends CustomPainter {
  final String skinId;
  final CapybaraPose pose;
  final double t;
  final bool facingLeft;
  final Color? nightTint;

  const _CapybaraPainter({
    required this.skinId,
    required this.pose,
    required this.t,
    required this.facingLeft,
    this.nightTint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120.0;
    canvas.save();
    canvas.scale(s, s);

    if (facingLeft) {
      canvas.translate(120, 0);
      canvas.scale(-1, 1);
    }

    final pal = _paletteForSkin(skinId);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    Color applyTint(Color c) {
      if (nightTint == null) return c;
      return Color.lerp(c, nightTint!, 0.22)!;
    }

    final furPaint = Paint()..color = applyTint(pal.fur);
    final bellyPaint = Paint()..color = applyTint(pal.belly);
    final muzzlePaint = Paint()..color = applyTint(pal.muzzle);
    final earPaint = Paint()..color = applyTint(pal.earInner);
    final pawPaint = Paint()..color = applyTint(pal.pawColor);
    final outfitMainPaint = Paint()..color = applyTint(pal.outfitMain);
    final outfitAccentPaint = Paint()..color = applyTint(pal.outfitAccent);
    final cheekPaint = Paint()..color = applyTint(const Color(0xFFF39395));

    final isWalking = pose == CapybaraPose.walk;
    final bob = isWalking
        ? math.sin(t * math.pi * 4).abs() * -3.5
        : (pose == CapybaraPose.stretch
            ? math.sin(t * math.pi * 2) * -3.0
            : math.sin(t * math.pi * 2) * (pose == CapybaraPose.brew ? 2.5 : 1.5));
    final tilt = pose == CapybaraPose.sweep
        ? math.sin(t * math.pi * 2) * 0.06
        : (isWalking ? math.sin(t * math.pi * 2) * 0.04 : 0.0);

    final shadowPaint = Paint()..color = const Color(0x284A3428);
    final shadowW = isWalking ? 60 - math.sin(t * math.pi * 4).abs() * 6 : 64.0;
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(60, 109), width: shadowW, height: 10),
      shadowPaint,
    );

    canvas.save();
    canvas.translate(60, 74 + bob);
    canvas.rotate(tilt);
    canvas.translate(-60, -74);

    if (pose == CapybaraPose.celebrate || pose == CapybaraPose.stretch) {
      _drawSparkles(canvas, t);
    }

    _drawTail(canvas, pal, furPaint, bellyPaint, outline, t);

    final leftFootOffset = isWalking ? math.sin(t * math.pi * 2) * 5.0 : 0.0;
    final rightFootOffset = isWalking ? -math.sin(t * math.pi * 2) * 5.0 : 0.0;
    final leftFootX = 35.0 + (isWalking ? math.cos(t * math.pi * 2) * 3.0 : 0.0);
    final rightFootX = 69.0 + (isWalking ? -math.cos(t * math.pi * 2) * 3.0 : 0.0);

    canvas.drawOval(
      Rect.fromLTWH(leftFootX, 98 + leftFootOffset.clamp(-5.0, 2.0), 16, 10),
      pawPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(leftFootX, 98 + leftFootOffset.clamp(-5.0, 2.0), 16, 10),
      outline,
    );

    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(31, 60, 58, 44),
      const Radius.circular(24),
    );
    canvas.drawRRect(bodyRect, furPaint);
    canvas.drawRRect(bodyRect, outline);

    canvas.drawOval(const Rect.fromLTWH(42, 68, 36, 28), bellyPaint);

    canvas.drawOval(
      Rect.fromLTWH(rightFootX, 98 + rightFootOffset.clamp(-5.0, 2.0), 16, 10),
      pawPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(rightFootX, 98 + rightFootOffset.clamp(-5.0, 2.0), 16, 10),
      outline,
    );

    _drawChestOutfit(
      canvas,
      pal,
      outfitMainPaint,
      outfitAccentPaint,
      outline,
      hideBellyLayer: pose == CapybaraPose.brew,
    );

    if (pose == CapybaraPose.brew) {
      _drawApron(canvas, outline);
      if (pal.chestOutfit != _ChestOutfit.none &&
          pal.chestOutfit != _ChestOutfit.onsenBand) {
        _drawChestOutfit(
          canvas,
          pal,
          outfitMainPaint,
          outfitAccentPaint,
          outline,
          hideBellyLayer: true,
        );
      }
    }

    _drawHead(
      canvas,
      pal,
      furPaint,
      muzzlePaint,
      earPaint,
      cheekPaint,
      outfitMainPaint,
      outfitAccentPaint,
      applyTint,
      outline,
    );
    _drawArmsAndProps(canvas, pal, pawPaint, outline, t);

    canvas.restore();
    canvas.restore();
  }

  void _drawTail(
    Canvas canvas,
    _SkinPalette pal,
    Paint furPaint,
    Paint bellyPaint,
    Paint outline,
    double t,
  ) {
    if (pal.tailStyle == _TailStyle.ringedTail) {
      final wag = math.sin(t * math.pi * 2) * 0.1;
      canvas.save();
      canvas.translate(34, 92);
      canvas.rotate(wag);
      final tailPath = Path()
        ..moveTo(0, -4)
        ..quadraticBezierTo(-22, -16, -26, -2)
        ..quadraticBezierTo(-27, 12, -10, 12)
        ..quadraticBezierTo(-2, 11, 2, 4)
        ..close();
      canvas.drawPath(tailPath, furPaint);
      canvas.save();
      canvas.clipPath(tailPath);
      final ringPaint = Paint()..color = KapiColors.inkEspresso;
      canvas.drawRect(const Rect.fromLTWH(-18, -16, 5, 32), ringPaint);
      canvas.drawRect(const Rect.fromLTWH(-28, -16, 6, 32), bellyPaint);
      canvas.restore();
      canvas.drawPath(tailPath, outline);
      canvas.restore();
    } else if (pal.tailStyle == _TailStyle.cottonPuff) {
      canvas.drawCircle(const Offset(27, 92), 7.5, bellyPaint);
      canvas.drawCircle(const Offset(27, 92), 7.5, outline);
    }
  }

  void _drawChestOutfit(
    Canvas canvas,
    _SkinPalette pal,
    Paint mainPaint,
    Paint accentPaint,
    Paint outline, {
    required bool hideBellyLayer,
  }) {
    switch (pal.chestOutfit) {
      case _ChestOutfit.none:
        return;
      case _ChestOutfit.cafeScarf:
        final scarf = Path()
          ..moveTo(42, 67)
          ..lineTo(78, 67)
          ..lineTo(60, 82)
          ..close();
        canvas.drawPath(scarf, accentPaint);
        canvas.drawPath(scarf, outline);
        canvas.drawCircle(const Offset(60, 72), 3.2, mainPaint);
        canvas.drawCircle(const Offset(60, 72), 3.2, outline);
        return;
      case _ChestOutfit.onsenBand:
        if (hideBellyLayer) return;
        final band = RRect.fromRectAndRadius(
          const Rect.fromLTWH(34, 78, 52, 18),
          const Radius.circular(8),
        );
        canvas.drawRRect(band, mainPaint);
        canvas.drawRect(const Rect.fromLTWH(36, 84, 48, 5), accentPaint);
        canvas.drawRRect(band, outline);
        return;
      case _ChestOutfit.chefKerchiefApron:
        if (!hideBellyLayer) {
          final apron = Path()
            ..moveTo(41, 74)
            ..lineTo(79, 74)
            ..lineTo(82, 98)
            ..quadraticBezierTo(60, 103, 38, 98)
            ..close();
          canvas.drawPath(apron, mainPaint);
          canvas.drawPath(apron, outline);
          canvas.drawLine(const Offset(53, 76), const Offset(53, 98), outline);
          canvas.drawLine(const Offset(67, 76), const Offset(67, 98), outline);
        }
        final kerchief = Path()
          ..moveTo(43, 66)
          ..lineTo(77, 66)
          ..lineTo(66, 75)
          ..lineTo(54, 75)
          ..close();
        canvas.drawPath(kerchief, accentPaint);
        canvas.drawPath(kerchief, outline);
        final knot = RRect.fromRectAndRadius(
          const Rect.fromLTWH(56, 68, 8, 8),
          const Radius.circular(3),
        );
        canvas.drawRRect(knot, accentPaint);
        canvas.drawRRect(knot, outline);
        return;
      case _ChestOutfit.knitScarf:
        final scarfBand = RRect.fromRectAndRadius(
          const Rect.fromLTWH(38, 63, 44, 10),
          const Radius.circular(5),
        );
        final tailEnd = RRect.fromRectAndRadius(
          const Rect.fromLTWH(42, 69, 10, 15),
          const Radius.circular(4),
        );
        canvas.drawRRect(tailEnd, accentPaint);
        canvas.drawRRect(tailEnd, outline);
        canvas.drawRRect(scarfBand, mainPaint);
        canvas.drawRRect(scarfBand, outline);
        return;
      case _ChestOutfit.pastelCollar:
        final leftLeaf = Path()
          ..moveTo(60, 68)
          ..quadraticBezierTo(47, 63, 41, 72)
          ..quadraticBezierTo(50, 79, 60, 71)
          ..close();
        final rightLeaf = Path()
          ..moveTo(60, 68)
          ..quadraticBezierTo(73, 63, 79, 72)
          ..quadraticBezierTo(70, 79, 60, 71)
          ..close();
        canvas.drawPath(leftLeaf, mainPaint);
        canvas.drawPath(leftLeaf, outline);
        canvas.drawPath(rightLeaf, mainPaint);
        canvas.drawPath(rightLeaf, outline);
        canvas.drawCircle(const Offset(60, 71), 3.4, accentPaint);
        canvas.drawCircle(const Offset(60, 71), 3.4, outline);
        return;
    }
  }

  void _drawApron(Canvas canvas, Paint outline) {
    final apron = Path()
      ..moveTo(41, 67)
      ..lineTo(79, 67)
      ..lineTo(83, 98)
      ..quadraticBezierTo(60, 104, 37, 98)
      ..close();
    canvas.drawPath(apron, Paint()..color = const Color(0xFFFBF7EE));
    canvas.drawPath(apron, outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(51, 79, 18, 12),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFE7DEC9),
    );
  }

  void _drawHead(
    Canvas canvas,
    _SkinPalette pal,
    Paint furPaint,
    Paint muzzlePaint,
    Paint earPaint,
    Paint cheekPaint,
    Paint outfitMainPaint,
    Paint outfitAccentPaint,
    Color Function(Color) applyTint,
    Paint outline,
  ) {
    _drawEars(canvas, pal, furPaint, earPaint, applyTint, outline);

    final headRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(27, 24, 66, 50),
      topLeft: const Radius.circular(30),
      topRight: const Radius.circular(30),
      bottomLeft: const Radius.circular(26),
      bottomRight: const Radius.circular(26),
    );
    canvas.drawRRect(headRect, furPaint);
    canvas.drawRRect(headRect, outline);

    final muzzleShift = pose == CapybaraPose.walk ? 4.0 : 0.0;

    if (pal.hasEyeMask) {
      final creamPatch = Paint()..color = applyTint(const Color(0xFFFFF4E0));
      final maskDark = Paint()..color = applyTint(const Color(0xFF4A3428));
      canvas.drawOval(
        Rect.fromLTWH(29 + muzzleShift * 0.4, 48, 17, 15),
        creamPatch,
      );
      canvas.drawOval(
        Rect.fromLTWH(74 + muzzleShift * 0.4, 48, 17, 15),
        creamPatch,
      );
      canvas.drawOval(
        Rect.fromLTWH(34 + muzzleShift * 0.6, 38, 13, 14),
        maskDark,
      );
      canvas.drawOval(
        Rect.fromLTWH(73 + muzzleShift * 0.6, 38, 13, 14),
        maskDark,
      );
      canvas.drawOval(
        Rect.fromLTWH(34 + muzzleShift * 0.6, 31, 12, 6),
        creamPatch,
      );
      canvas.drawOval(
        Rect.fromLTWH(74 + muzzleShift * 0.6, 31, 12, 6),
        creamPatch,
      );
    }

    final muzRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(43 + muzzleShift, 44, 34, 24),
      const Radius.circular(14),
    );
    canvas.drawRRect(muzRect, muzzlePaint);

    canvas.drawOval(Rect.fromLTWH(32 + muzzleShift * 0.5, 50, 12, 7), cheekPaint);
    canvas.drawOval(Rect.fromLTWH(76 + muzzleShift * 0.5, 50, 12, 7), cheekPaint);

    if (pal.hasFreckles) {
      final frecklePaint = Paint()..color = applyTint(const Color(0xFF8C5A3C));
      for (final pt in [
        Offset(35 + muzzleShift * 0.5, 57),
        Offset(39 + muzzleShift * 0.5, 59),
        Offset(42 + muzzleShift * 0.5, 56),
        Offset(78 + muzzleShift * 0.5, 56),
        Offset(81 + muzzleShift * 0.5, 59),
        Offset(85 + muzzleShift * 0.5, 57),
      ]) {
        canvas.drawCircle(pt, 1.1, frecklePaint);
      }
    }

    final eyeColor = pal.hasEyeMask
        ? applyTint(const Color(0xFFFFF8EC))
        : KapiColors.inkEspresso;
    final eyePaint = Paint()
      ..color = eyeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final blink = (t > 0.88 && t < 0.94) ||
        pose == CapybaraPose.sleepy ||
        pose == CapybaraPose.sip;
    if (pose == CapybaraPose.sheepish) {
      canvas.drawCircle(const Offset(40, 42), 3.4, eyePaint);
      canvas.drawCircle(const Offset(80, 42), 3.4, eyePaint);
    } else if (pose == CapybaraPose.drained) {
      canvas.drawArc(
        const Rect.fromLTWH(35, 38, 10, 7),
        0,
        math.pi,
        false,
        eyePaint,
      );
      canvas.drawArc(
        const Rect.fromLTWH(75, 38, 10, 7),
        0,
        math.pi,
        false,
        eyePaint,
      );
      final drop = Path()
        ..moveTo(35, 29)
        ..quadraticBezierTo(30, 38, 35, 42)
        ..quadraticBezierTo(40, 38, 35, 29);
      canvas.drawPath(drop, Paint()..color = const Color(0xFF7FD4FF));
      canvas.drawPath(drop, outline..strokeWidth = 2.0);
      outline.strokeWidth = 3.2;
    } else if (blink) {
      canvas.drawLine(
        Offset(36 + muzzleShift * 0.5, 43),
        Offset(44 + muzzleShift * 0.5, 43),
        eyePaint,
      );
      canvas.drawLine(
        Offset(76 + muzzleShift * 0.5, 43),
        Offset(84 + muzzleShift * 0.5, 43),
        eyePaint,
      );
    } else if (pose == CapybaraPose.celebrate ||
        pose == CapybaraPose.idle ||
        pose == CapybaraPose.stretch) {
      canvas.drawArc(
        const Rect.fromLTWH(35, 39, 10, 7),
        math.pi,
        math.pi,
        false,
        eyePaint,
      );
      canvas.drawArc(
        const Rect.fromLTWH(75, 39, 10, 7),
        math.pi,
        math.pi,
        false,
        eyePaint,
      );
    } else {
      canvas.drawCircle(
        Offset(40 + muzzleShift * 0.6, 42),
        2.8,
        Paint()..color = eyeColor,
      );
      canvas.drawCircle(
        Offset(80 + muzzleShift * 0.6, 42),
        2.8,
        Paint()..color = eyeColor,
      );
    }

    final mouthPaint = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    if (pal.hasBunnyNose) {
      final nose = Path()
        ..moveTo(56 + muzzleShift, 49)
        ..lineTo(64 + muzzleShift, 49)
        ..lineTo(60 + muzzleShift, 54)
        ..close();
      final thinMouthPaint = Paint()
        ..color = KapiColors.inkEspresso
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      canvas.drawPath(nose, Paint()..color = applyTint(const Color(0xFFF07B93)));
      canvas.drawPath(nose, thinMouthPaint);
      canvas.drawLine(
        Offset(60 + muzzleShift, 54),
        Offset(60 + muzzleShift, 59),
        mouthPaint,
      );
    } else {
      canvas.drawLine(
        Offset(55 + muzzleShift, 50),
        Offset(58 + muzzleShift, 52),
        mouthPaint,
      );
      canvas.drawLine(
        Offset(65 + muzzleShift, 50),
        Offset(62 + muzzleShift, 52),
        mouthPaint,
      );
      canvas.drawLine(
        Offset(60 + muzzleShift, 53),
        Offset(60 + muzzleShift, 59),
        mouthPaint,
      );
    }
    canvas.drawArc(
      Rect.fromLTWH(51 + muzzleShift, 56, 9, 6),
      0,
      math.pi,
      false,
      mouthPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(60 + muzzleShift, 56, 9, 6),
      0,
      math.pi,
      false,
      mouthPaint,
    );

    _drawHeadgear(
      canvas,
      pal,
      outfitMainPaint,
      outfitAccentPaint,
      applyTint,
      outline,
    );
  }

  void _drawEars(
    Canvas canvas,
    _SkinPalette pal,
    Paint furPaint,
    Paint earPaint,
    Color Function(Color) applyTint,
    Paint outline,
  ) {
    switch (pal.earStyle) {
      case _EarStyle.capyRound:
        canvas.drawOval(const Rect.fromLTWH(28, 22, 16, 17), furPaint);
        canvas.drawOval(const Rect.fromLTWH(28, 22, 16, 17), outline);
        canvas.drawOval(const Rect.fromLTWH(32, 26, 8, 9), earPaint);

        canvas.drawOval(const Rect.fromLTWH(76, 22, 16, 17), furPaint);
        canvas.drawOval(const Rect.fromLTWH(76, 22, 16, 17), outline);
        canvas.drawOval(const Rect.fromLTWH(80, 26, 8, 9), earPaint);
        return;
      case _EarStyle.pandaTufted:
        final earBack = Paint()..color = applyTint(const Color(0xFF4A3428));
        final earL = Path()
          ..moveTo(27, 36)
          ..lineTo(25, 13)
          ..lineTo(44, 26)
          ..close();
        final earR = Path()
          ..moveTo(93, 36)
          ..lineTo(95, 13)
          ..lineTo(76, 26)
          ..close();
        canvas.drawPath(earL, earBack);
        canvas.drawPath(earR, earBack);
        canvas.drawPath(
          Path()
            ..moveTo(29, 32)
            ..lineTo(28, 18)
            ..lineTo(39, 26)
            ..close(),
          earPaint,
        );
        canvas.drawPath(
          Path()
            ..moveTo(91, 32)
            ..lineTo(92, 18)
            ..lineTo(81, 26)
            ..close(),
          earPaint,
        );
        canvas.drawPath(earL, outline);
        canvas.drawPath(earR, outline);
        return;
      case _EarStyle.lopDrop:
        canvas.save();
        canvas.translate(29, 32);
        canvas.rotate(0.24);
        final lopL = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-12, -2, 17, 34),
          const Radius.circular(9),
        );
        canvas.drawRRect(lopL, furPaint);
        canvas.drawOval(const Rect.fromLTWH(-9, 10, 10, 18), earPaint);
        canvas.drawRRect(lopL, outline);
        canvas.restore();

        canvas.save();
        canvas.translate(91, 32);
        canvas.rotate(-0.24);
        final lopR = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-5, -2, 17, 34),
          const Radius.circular(9),
        );
        canvas.drawRRect(lopR, furPaint);
        canvas.drawOval(const Rect.fromLTWH(-1, 10, 10, 18), earPaint);
        canvas.drawRRect(lopR, outline);
        canvas.restore();
        return;
    }
  }

  void _drawHeadgear(
    Canvas canvas,
    _SkinPalette pal,
    Paint mainPaint,
    Paint accentPaint,
    Color Function(Color) applyTint,
    Paint outline,
  ) {
    final sway = math.sin(t * math.pi * 2) * 2.2;
    switch (pal.headgear) {
      case _HeadgearStyle.sprout:
        final stem = Path()
          ..moveTo(60, 24)
          ..quadraticBezierTo(61 + sway * 0.4, 15, 60 + sway, 12);
        canvas.drawPath(stem, outline);
        final leafL = Path()
          ..moveTo(60 + sway, 14)
          ..quadraticBezierTo(47 + sway, 7, 50 + sway, 16)
          ..quadraticBezierTo(56 + sway, 18, 60 + sway, 14);
        final leafR = Path()
          ..moveTo(60 + sway, 14)
          ..quadraticBezierTo(73 + sway, 7, 70 + sway, 16)
          ..quadraticBezierTo(64 + sway, 18, 60 + sway, 14);
        final leafPaint = Paint()..color = pal.sprout;
        canvas.drawPath(leafL, leafPaint);
        canvas.drawPath(leafL, outline);
        canvas.drawPath(leafR, leafPaint);
        canvas.drawPath(leafR, outline);
        return;
      case _HeadgearStyle.baristaBeret:
        canvas.save();
        canvas.translate(60, 22);
        canvas.rotate(-0.14);
        canvas.drawLine(const Offset(0, -10), const Offset(0, -15), outline);
        final beret = RRect.fromRectAndCorners(
          const Rect.fromLTWH(-22, -11, 44, 15),
          topLeft: const Radius.circular(14),
          topRight: const Radius.circular(14),
          bottomLeft: const Radius.circular(5),
          bottomRight: const Radius.circular(5),
        );
        canvas.drawRRect(beret, mainPaint);
        canvas.drawRRect(beret, outline);
        final brim = RRect.fromRectAndRadius(
          const Rect.fromLTWH(-18, 1, 36, 5),
          const Radius.circular(3),
        );
        canvas.drawRRect(brim, accentPaint);
        canvas.drawRRect(brim, outline);
        canvas.drawOval(const Rect.fromLTWH(5, -7, 8, 5), accentPaint);
        canvas.restore();
        return;
      case _HeadgearStyle.onsenTowelYuzu:
        final thinOutline = Paint()
          ..color = KapiColors.inkEspresso
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        final towel = RRect.fromRectAndRadius(
          const Rect.fromLTWH(44, 17, 32, 10),
          const Radius.circular(4),
        );
        canvas.drawRRect(towel, mainPaint);
        canvas.drawLine(const Offset(45, 22), const Offset(75, 22), thinOutline);
        canvas.drawRRect(towel, outline);
        const yuzuRect = Rect.fromLTWH(51, 4, 18, 15);
        canvas.drawOval(yuzuRect, Paint()..color = KapiColors.yuzuGold);
        canvas.drawOval(yuzuRect, outline);
        final leaf = Path()
          ..moveTo(60, 6)
          ..quadraticBezierTo(68, 0, 71, 6)
          ..quadraticBezierTo(64, 9, 60, 6);
        canvas.drawPath(leaf, Paint()..color = pal.sprout);
        canvas.drawPath(leaf, outline);
        return;
      case _HeadgearStyle.chefToque:
        final pleatPaint = Paint()
          ..color = KapiColors.inkEspresso
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        final crown = Path()
          ..moveTo(42, 18)
          ..quadraticBezierTo(34, 6, 48, 8)
          ..quadraticBezierTo(60, 0, 72, 8)
          ..quadraticBezierTo(86, 6, 78, 18)
          ..close();
        canvas.drawPath(crown, mainPaint);
        canvas.drawPath(crown, outline);
        final band = RRect.fromRectAndRadius(
          const Rect.fromLTWH(41, 16, 38, 10),
          const Radius.circular(3),
        );
        canvas.drawRRect(band, mainPaint);
        canvas.drawLine(const Offset(51, 17), const Offset(51, 25), pleatPaint);
        canvas.drawLine(const Offset(60, 17), const Offset(60, 25), pleatPaint);
        canvas.drawLine(const Offset(69, 17), const Offset(69, 25), pleatPaint);
        canvas.drawRRect(band, outline);
        return;
      case _HeadgearStyle.pandaCrest:
        final leaf = Path()
          ..moveTo(60 + sway * 0.5, 23)
          ..quadraticBezierTo(52 + sway, 10, 62 + sway, 11)
          ..quadraticBezierTo(67 + sway, 17, 60 + sway * 0.5, 23);
        canvas.drawPath(leaf, Paint()..color = pal.sprout);
        canvas.drawPath(leaf, outline);
        return;
      case _HeadgearStyle.sakuraBow:
        final wingL = Path()
          ..moveTo(60, 22)
          ..quadraticBezierTo(44, 11, 42, 22)
          ..quadraticBezierTo(46, 29, 60, 23)
          ..close();
        final wingR = Path()
          ..moveTo(60, 22)
          ..quadraticBezierTo(76, 11, 78, 22)
          ..quadraticBezierTo(74, 29, 60, 23)
          ..close();
        canvas.drawPath(wingL, mainPaint);
        canvas.drawPath(wingL, outline);
        canvas.drawPath(wingR, mainPaint);
        canvas.drawPath(wingR, outline);
        canvas.drawCircle(const Offset(60, 22), 4.5, mainPaint);
        canvas.drawCircle(const Offset(60, 22), 4.5, outline);
        return;
    }
  }

  void _drawArmsAndProps(
    Canvas canvas,
    _SkinPalette pal,
    Paint furPaint,
    Paint outline,
    double t,
  ) {
    if (pose == CapybaraPose.brew) {
      final tableRect = RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, 86, 88, 16),
        const Radius.circular(6),
      );
      canvas.drawRRect(tableRect, Paint()..color = const Color(0xFFC58A52));
      canvas.drawRRect(tableRect, outline);

      const bowlRect = Rect.fromLTWH(38, 72, 44, 18);
      canvas.drawOval(bowlRect, Paint()..color = const Color(0xFFF3EBD8));
      canvas.drawOval(bowlRect, outline);
      canvas.drawOval(
        const Rect.fromLTWH(43, 75, 34, 9),
        Paint()..color = const Color(0xFF91BC62),
      );

      final whiskX = 60 + math.sin(t * math.pi * 4) * 7;
      canvas.drawOval(const Rect.fromLTWH(28, 68, 16, 12), furPaint);
      canvas.drawOval(const Rect.fromLTWH(28, 68, 16, 12), outline);
      canvas.drawOval(Rect.fromLTWH(whiskX + 6, 65, 16, 12), furPaint);
      canvas.drawOval(Rect.fromLTWH(whiskX + 6, 65, 16, 12), outline);
      canvas.drawLine(
        Offset(whiskX + 4, 58),
        Offset(whiskX, 78),
        outline,
      );
    } else if (pose == CapybaraPose.sweep) {
      final swing = math.sin(t * math.pi * 2) * 8;
      canvas.drawLine(
        const Offset(46, 70),
        Offset(34 + swing, 108),
        outline,
      );
      final broom = Path()
        ..moveTo(27 + swing, 108)
        ..lineTo(42 + swing, 108)
        ..lineTo(46 + swing, 115)
        ..lineTo(23 + swing, 115)
        ..close();
      canvas.drawPath(broom, Paint()..color = KapiColors.yuzuGold);
      canvas.drawPath(broom, outline);

      final puffAlpha = (1.0 - (t * 2 % 1.0)) * 0.7;
      final puffR = 3.0 + (t * 2 % 1.0) * 4.0;
      canvas.drawCircle(
        Offset(22 + swing * 1.2, 111 - (t * 2 % 1.0) * 8),
        puffR,
        Paint()..color = Colors.white.withValues(alpha: puffAlpha),
      );

      canvas.drawOval(const Rect.fromLTWH(34, 72, 14, 11), furPaint);
      canvas.drawOval(const Rect.fromLTWH(34, 72, 14, 11), outline);
      canvas.drawOval(const Rect.fromLTWH(72, 74, 14, 11), furPaint);
      canvas.drawOval(const Rect.fromLTWH(72, 74, 14, 11), outline);
    } else if (pose == CapybaraPose.sip) {
      final lift = math.sin(t * math.pi * 2) * 3;
      final cupRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(49, 71 - lift, 22, 18),
        const Radius.circular(6),
      );
      canvas.drawRRect(cupRect, Paint()..color = const Color(0xFFB5DDA0));
      canvas.drawRRect(cupRect, outline);
      canvas.drawOval(
        Rect.fromLTWH(52, 69 - lift, 16, 6),
        Paint()..color = const Color(0xFF7FA858),
      );
      final steam = Path()
        ..moveTo(57, 66 - lift)
        ..quadraticBezierTo(54, 59 - lift, 59, 54 - lift);
      canvas.drawPath(
        steam,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.75)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawOval(Rect.fromLTWH(34, 73 - lift * 0.4, 15, 11), furPaint);
      canvas.drawOval(Rect.fromLTWH(34, 73 - lift * 0.4, 15, 11), outline);
      canvas.drawOval(Rect.fromLTWH(71, 73 - lift * 0.4, 15, 11), furPaint);
      canvas.drawOval(Rect.fromLTWH(71, 73 - lift * 0.4, 15, 11), outline);
    } else if (pose == CapybaraPose.sheepish) {
      canvas.drawOval(
        const Rect.fromLTWH(46, 72, 28, 22),
        Paint()..color = KapiColors.berryPurple,
      );
      canvas.drawOval(const Rect.fromLTWH(46, 72, 28, 22), outline);
      canvas.drawOval(const Rect.fromLTWH(34, 74, 15, 11), furPaint);
      canvas.drawOval(const Rect.fromLTWH(34, 74, 15, 11), outline);
      canvas.drawOval(const Rect.fromLTWH(71, 74, 15, 11), furPaint);
      canvas.drawOval(const Rect.fromLTWH(71, 74, 15, 11), outline);
    } else if (pose == CapybaraPose.celebrate || pose == CapybaraPose.stretch) {
      final raise = pose == CapybaraPose.stretch
          ? math.sin(t * math.pi * 2) * 0.25 - 0.85
          : -0.6;
      canvas.save();
      canvas.translate(30, 68);
      canvas.rotate(raise);
      canvas.drawOval(const Rect.fromLTWH(-7, -9, 14, 18), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-7, -9, 14, 18), outline);
      canvas.restore();
      canvas.save();
      canvas.translate(90, 68);
      canvas.rotate(-raise);
      canvas.drawOval(const Rect.fromLTWH(-7, -9, 14, 18), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-7, -9, 14, 18), outline);
      canvas.restore();
    } else if (pose == CapybaraPose.write) {
      final pad = RRect.fromRectAndRadius(
        const Rect.fromLTWH(45, 72, 30, 22),
        const Radius.circular(4),
      );
      canvas.drawRRect(pad, Paint()..color = KapiColors.creamPaper);
      canvas.drawRRect(pad, outline);
      canvas.drawOval(const Rect.fromLTWH(34, 74, 14, 10), furPaint);
      canvas.drawOval(const Rect.fromLTWH(34, 74, 14, 10), outline);
      canvas.drawOval(const Rect.fromLTWH(72, 74, 14, 10), furPaint);
      canvas.drawOval(const Rect.fromLTWH(72, 74, 14, 10), outline);
    } else if (pose == CapybaraPose.walk) {
      final armSwing = math.sin(t * math.pi * 2) * 0.45;
      canvas.save();
      canvas.translate(32, 76);
      canvas.rotate(armSwing + 0.15);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), outline);
      canvas.restore();

      canvas.save();
      canvas.translate(88, 76);
      canvas.rotate(-armSwing - 0.15);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), outline);
      canvas.restore();
    } else {
      final waveAngle = pose == CapybaraPose.wave
          ? math.sin(t * math.pi * 4) * 0.35 - 0.5
          : 0.15;
      canvas.save();
      canvas.translate(32, 76);
      canvas.rotate(0.2);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), outline);
      canvas.restore();

      canvas.save();
      canvas.translate(88, 76);
      canvas.rotate(waveAngle);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-6, -4, 12, 16), outline);
      canvas.restore();
    }
  }

  void _drawSparkles(Canvas canvas, double t) {
    final p = Paint()..color = KapiColors.yuzuGold;
    final scale = 0.75 + 0.25 * math.sin(t * math.pi * 2).abs();
    for (final pt in [
      const Offset(18, 30),
      const Offset(102, 26),
      const Offset(104, 72),
    ]) {
      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      canvas.scale(scale, scale);
      final path = Path()
        ..moveTo(0, -7)
        ..quadraticBezierTo(1, -1, 7, 0)
        ..quadraticBezierTo(1, 1, 0, 7)
        ..quadraticBezierTo(-1, 1, -7, 0)
        ..quadraticBezierTo(-1, -1, 0, -7);
      canvas.drawPath(path, p);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _CapybaraPainter old) {
    return old.t != t ||
        old.skinId != skinId ||
        old.pose != pose ||
        old.facingLeft != facingLeft ||
        old.nightTint != nightTint;
  }
}

class CurrencyLeafIcon extends StatelessWidget {
  final double size;
  const CurrencyLeafIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _LeafPainter());
  }
}

class _LeafPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final leaf = Path()
      ..moveTo(w * 0.16, h * 0.78)
      ..quadraticBezierTo(w * 0.14, h * 0.18, w * 0.86, h * 0.16)
      ..quadraticBezierTo(w * 0.84, h * 0.82, w * 0.16, h * 0.78)
      ..close();
    canvas.drawPath(leaf, Paint()..color = KapiColors.matchaLight);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.08).clamp(1.4, 2.5)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(leaf, outline);
    canvas.drawLine(
      Offset(w * 0.12, h * 0.84),
      Offset(w * 0.72, h * 0.28),
      outline,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CurrencyYuzuIcon extends StatelessWidget {
  final double size;
  const CurrencyYuzuIcon({super.key, this.size = 24});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _YuzuPainter());
  }
}

class _YuzuPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.08).clamp(1.4, 2.5)
      ..strokeCap = StrokeCap.round;

    final body = Rect.fromLTWH(w * 0.14, h * 0.26, w * 0.72, h * 0.62);
    canvas.drawOval(body, Paint()..color = KapiColors.yuzuGold);
    canvas.drawOval(body, outline);

    final leaf = Path()
      ..moveTo(w * 0.50, h * 0.28)
      ..quadraticBezierTo(w * 0.68, h * 0.06, w * 0.80, h * 0.20)
      ..quadraticBezierTo(w * 0.62, h * 0.34, w * 0.50, h * 0.28);
    canvas.drawPath(leaf, Paint()..color = KapiColors.matchaMain);
    canvas.drawPath(leaf, outline);

    canvas.drawCircle(
      Offset(w * 0.38, h * 0.46),
      w * 0.07,
      Paint()..color = const Color(0xAAFFF8DC),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class CraftItemArt extends StatelessWidget {
  final String tierId;
  final double size;

  const CraftItemArt({super.key, required this.tierId, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CraftPainter(tierId),
    );
  }
}

class _CraftPainter extends CustomPainter {
  final String tierId;
  const _CraftPainter(this.tierId);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (tierId) {
      case 'burnt_puff':
        canvas.drawOval(
          const Rect.fromLTWH(10, 18, 44, 34),
          Paint()..color = KapiColors.berryPurple,
        );
        canvas.drawOval(const Rect.fromLTWH(10, 18, 44, 34), outline);
        canvas.drawArc(
          const Rect.fromLTWH(24, 10, 14, 14),
          0.2,
          4.2,
          false,
          outline,
        );
        canvas.drawArc(
          const Rect.fromLTWH(34, 28, 10, 10),
          0,
          4.5,
          false,
          Paint()
            ..color = Colors.white70
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
        break;
      case 'iced_matcha':
        final cup = Path()
          ..moveTo(18, 22)
          ..lineTo(46, 22)
          ..lineTo(42, 54)
          ..lineTo(22, 54)
          ..close();
        canvas.drawPath(cup, Paint()..color = const Color(0xFFB3DA87));
        canvas.drawPath(cup, outline);
        canvas.drawRect(
          const Rect.fromLTWH(19, 22, 26, 9),
          Paint()..color = const Color(0xFFFDF8ED),
        );
        canvas.drawLine(const Offset(36, 8), const Offset(33, 24), outline);
        break;
      case 'matcha_puff':
        canvas.drawOval(
          const Rect.fromLTWH(10, 22, 44, 30),
          Paint()..color = const Color(0xFFA2CA73),
        );
        canvas.drawOval(const Rect.fromLTWH(10, 22, 44, 30), outline);
        canvas.drawOval(
          const Rect.fromLTWH(18, 16, 28, 15),
          Paint()..color = const Color(0xFFFBF5E7),
        );
        canvas.drawOval(const Rect.fromLTWH(18, 16, 28, 15), outline);
        break;
      case 'boba_latte':
        final glass = RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 18, 28, 36),
          const Radius.circular(8),
        );
        canvas.drawRRect(glass, Paint()..color = const Color(0xFFEBD2B0));
        canvas.drawRRect(glass, outline);
        for (final bx in [25.0, 32.0, 39.0]) {
          canvas.drawCircle(
            Offset(bx, 47),
            3.4,
            Paint()..color = KapiColors.inkEspresso,
          );
        }
        canvas.drawLine(const Offset(38, 6), const Offset(35, 18), outline);
        break;
      case 'yuzu_tart':
        final shell = Path()
          ..moveTo(12, 34)
          ..lineTo(52, 34)
          ..lineTo(46, 52)
          ..lineTo(18, 52)
          ..close();
        canvas.drawPath(shell, Paint()..color = const Color(0xFFD69A58));
        canvas.drawPath(shell, outline);
        canvas.drawOval(
          const Rect.fromLTWH(14, 22, 36, 16),
          Paint()..color = KapiColors.yuzuGold,
        );
        canvas.drawOval(const Rect.fromLTWH(14, 22, 36, 16), outline);
        break;
      default:
        canvas.drawOval(
          const Rect.fromLTWH(10, 22, 44, 30),
          Paint()..color = const Color(0xFFF6C66A),
        );
        canvas.drawOval(const Rect.fromLTWH(10, 22, 44, 30), outline);
        canvas.drawOval(
          const Rect.fromLTWH(16, 14, 32, 16),
          Paint()..color = const Color(0xFFA0C972),
        );
        canvas.drawOval(const Rect.fromLTWH(16, 14, 32, 16), outline);
        canvas.drawCircle(
          const Offset(32, 16),
          5,
          Paint()..color = KapiColors.coralMain,
        );
        canvas.drawCircle(const Offset(32, 16), 5, outline);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CraftPainter old) => old.tierId != tierId;
}

class AmbientTrackArt extends StatelessWidget {
  final String trackKey;
  final double size;

  const AmbientTrackArt({super.key, required this.trackKey, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _AmbientPainter(trackKey),
    );
  }
}

class _AmbientPainter extends CustomPainter {
  final String keyName;
  const _AmbientPainter(this.keyName);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (keyName) {
      case 'rain':
        canvas.drawOval(
          const Rect.fromLTWH(12, 16, 40, 22),
          Paint()..color = Colors.white,
        );
        canvas.drawOval(const Rect.fromLTWH(12, 16, 40, 22), outline);
        for (final x in [22.0, 32.0, 42.0]) {
          canvas.drawOval(
            Rect.fromLTWH(x - 2.5, 43, 5, 9),
            Paint()..color = const Color(0xFF83C5E5),
          );
        }
        break;
      case 'keyboard':
        final kb = RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 22, 48, 24),
          const Radius.circular(6),
        );
        canvas.drawRRect(kb, Paint()..color = const Color(0xFFE7DEC9));
        canvas.drawRRect(kb, outline);
        canvas.drawRect(
          const Rect.fromLTWH(14, 28, 36, 6),
          Paint()..color = Colors.white,
        );
        canvas.drawRect(
          const Rect.fromLTWH(20, 37, 24, 5),
          Paint()..color = KapiColors.coralMain,
        );
        break;
      case 'forest':
        for (final offset in [
          const Offset(20, 18),
          const Offset(34, 14),
          const Offset(45, 22),
        ]) {
          final tri = Path()
            ..moveTo(offset.dx, offset.dy)
            ..lineTo(offset.dx - 11, 48)
            ..lineTo(offset.dx + 11, 48)
            ..close();
          canvas.drawPath(tri, Paint()..color = KapiColors.matchaMain);
          canvas.drawPath(tri, outline);
        }
        break;
      case 'brown_noise':
        final box = RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 16, 48, 32),
          const Radius.circular(8),
        );
        canvas.drawRRect(box, Paint()..color = const Color(0xFFB18A72));
        canvas.drawRRect(box, outline);
        final wave = Path()
          ..moveTo(12, 32)
          ..quadraticBezierTo(22, 18, 32, 32)
          ..quadraticBezierTo(42, 46, 52, 32);
        canvas.drawPath(
          wave,
          Paint()
            ..color = Colors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.6,
        );
        break;
      default:
        canvas.drawOval(
          const Rect.fromLTWH(14, 28, 36, 20),
          Paint()..color = const Color(0xFF91BD63),
        );
        canvas.drawOval(const Rect.fromLTWH(14, 28, 36, 20), outline);
        canvas.drawLine(const Offset(32, 10), const Offset(32, 34), outline);
        canvas.drawOval(const Rect.fromLTWH(25, 22, 14, 14), outline);
        break;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AmbientPainter old) => old.keyName != keyName;
}
