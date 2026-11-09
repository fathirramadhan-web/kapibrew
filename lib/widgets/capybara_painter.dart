import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';

enum CapybaraPose {
  idle,
  wave,
  brew,
  celebrate,
  sheepish,
  sweep,
  sleepy,
  write,
}

class _SkinPalette {
  final Color fur;
  final Color belly;
  final Color muzzle;
  final Color earInner;
  final Color sprout;
  final bool hasYuzuCrown;

  const _SkinPalette({
    required this.fur,
    required this.belly,
    required this.muzzle,
    required this.earInner,
    required this.sprout,
    this.hasYuzuCrown = false,
  });
}

_SkinPalette _paletteForSkin(String skinId) {
  switch (skinId) {
    case 'matcha':
      return const _SkinPalette(
        fur: Color(0xFFA0C585),
        belly: Color(0xFFF6F0DF),
        muzzle: Color(0xFF6B8E54),
        earInner: Color(0xFFF2AEAC),
        sprout: Color(0xFF6FA843),
      );
    case 'yuzu_latte':
      return const _SkinPalette(
        fur: Color(0xFFE5AB57),
        belly: Color(0xFFFFF4DC),
        muzzle: Color(0xFFAD712C),
        earInner: Color(0xFFF5B29A),
        sprout: Color(0xFF83BC4C),
        hasYuzuCrown: true,
      );
    default:
      return const _SkinPalette(
        fur: Color(0xFFB37955),
        belly: Color(0xFFF5E0C9),
        muzzle: Color(0xFF805036),
        earInner: Color(0xFFF2A49C),
        sprout: Color(0xFF88C351),
      );
  }
}

class CapybaraCharacter extends StatefulWidget {
  final String skinId;
  final CapybaraPose pose;
  final double size;
  final bool animate;
  final Color? nightTint;

  const CapybaraCharacter({
    super.key,
    required this.skinId,
    this.pose = CapybaraPose.idle,
    this.size = 120,
    this.animate = true,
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
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.animate) {
      _ctrl.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant CapybaraCharacter oldWidget) {
    super.didUpdateWidget(oldWidget);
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
  final Color? nightTint;

  const _CapybaraPainter({
    required this.skinId,
    required this.pose,
    required this.t,
    this.nightTint,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 120.0;
    canvas.save();
    canvas.scale(s, s);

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
    final cheekPaint = Paint()..color = applyTint(const Color(0xFFF39395));

    final bob = math.sin(t * math.pi * 2) * (pose == CapybaraPose.brew ? 2.5 : 1.6);
    final tilt = pose == CapybaraPose.sweep ? math.sin(t * math.pi * 2) * 0.06 : 0.0;

    canvas.save();
    canvas.translate(60, 74 + bob);
    canvas.rotate(tilt);
    canvas.translate(-60, -74);

    if (pose == CapybaraPose.celebrate) {
      _drawSparkles(canvas, t);
    }

    final shadowPaint = Paint()..color = const Color(0x284A3428);
    canvas.drawOval(const Rect.fromLTWH(28, 104, 64, 10), shadowPaint);

    final bodyRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(31, 60, 58, 46),
      const Radius.circular(25),
    );
    canvas.drawRRect(bodyRect, furPaint);
    canvas.drawRRect(bodyRect, outline);

    canvas.drawOval(const Rect.fromLTWH(42, 68, 36, 30), bellyPaint);

    canvas.drawOval(const Rect.fromLTWH(35, 98, 16, 10), furPaint);
    canvas.drawOval(const Rect.fromLTWH(35, 98, 16, 10), outline);
    canvas.drawOval(const Rect.fromLTWH(69, 98, 16, 10), furPaint);
    canvas.drawOval(const Rect.fromLTWH(69, 98, 16, 10), outline);

    if (pose == CapybaraPose.brew) {
      _drawApron(canvas, outline);
    }

    _drawHead(canvas, pal, furPaint, muzzlePaint, earPaint, cheekPaint, outline);

    _drawArmsAndProps(canvas, pal, furPaint, outline, t);

    canvas.restore();
    canvas.restore();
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
    Paint outline,
  ) {
    canvas.drawOval(const Rect.fromLTWH(28, 22, 16, 17), furPaint);
    canvas.drawOval(const Rect.fromLTWH(28, 22, 16, 17), outline);
    canvas.drawOval(const Rect.fromLTWH(32, 26, 8, 9), earPaint);

    canvas.drawOval(const Rect.fromLTWH(76, 22, 16, 17), furPaint);
    canvas.drawOval(const Rect.fromLTWH(76, 22, 16, 17), outline);
    canvas.drawOval(const Rect.fromLTWH(80, 26, 8, 9), earPaint);

    final headRect = RRect.fromRectAndCorners(
      const Rect.fromLTWH(27, 24, 66, 50),
      topLeft: const Radius.circular(30),
      topRight: const Radius.circular(30),
      bottomLeft: const Radius.circular(26),
      bottomRight: const Radius.circular(26),
    );
    canvas.drawRRect(headRect, furPaint);
    canvas.drawRRect(headRect, outline);

    final muzRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(43, 44, 34, 24),
      const Radius.circular(14),
    );
    canvas.drawRRect(muzRect, muzzlePaint);

    canvas.drawOval(const Rect.fromLTWH(32, 50, 12, 7), cheekPaint);
    canvas.drawOval(const Rect.fromLTWH(76, 50, 12, 7), cheekPaint);

    final eyePaint = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final blink = (t > 0.88 && t < 0.94) || pose == CapybaraPose.sleepy;
    if (pose == CapybaraPose.sheepish) {
      canvas.drawCircle(const Offset(40, 42), 3.4, eyePaint);
      canvas.drawCircle(const Offset(80, 42), 3.4, eyePaint);
    } else if (blink) {
      canvas.drawLine(const Offset(36, 43), const Offset(44, 43), eyePaint);
      canvas.drawLine(const Offset(76, 43), const Offset(84, 43), eyePaint);
    } else if (pose == CapybaraPose.celebrate || pose == CapybaraPose.idle) {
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
      canvas.drawCircle(const Offset(40, 42), 2.8, Paint()..color = KapiColors.inkEspresso);
      canvas.drawCircle(const Offset(80, 42), 2.8, Paint()..color = KapiColors.inkEspresso);
    }

    canvas.drawLine(const Offset(55, 50), const Offset(58, 52), eyePaint);
    canvas.drawLine(const Offset(65, 50), const Offset(62, 52), eyePaint);
    canvas.drawLine(const Offset(60, 53), const Offset(60, 59), eyePaint);
    canvas.drawArc(
      const Rect.fromLTWH(51, 56, 9, 6),
      0,
      math.pi,
      false,
      eyePaint,
    );
    canvas.drawArc(
      const Rect.fromLTWH(60, 56, 9, 6),
      0,
      math.pi,
      false,
      eyePaint,
    );

    final sway = math.sin(t * math.pi * 2) * 2.2;
    if (pal.hasYuzuCrown) {
      final yuzuRect = const Rect.fromLTWH(51, 10, 18, 15);
      canvas.drawOval(yuzuRect, Paint()..color = KapiColors.yuzuGold);
      canvas.drawOval(yuzuRect, outline);
      final leaf = Path()
        ..moveTo(60, 11)
        ..quadraticBezierTo(68, 4, 71, 10)
        ..quadraticBezierTo(64, 14, 60, 11);
      canvas.drawPath(leaf, Paint()..color = pal.sprout);
      canvas.drawPath(leaf, outline);
    } else {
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

      final bowlRect = const Rect.fromLTWH(38, 72, 44, 18);
      canvas.drawOval(bowlRect, Paint()..color = const Color(0xFFF3EBD8));
      canvas.drawOval(bowlRect, outline);
      canvas.drawOval(
        const Rect.fromLTWH(43, 75, 34, 9),
        Paint()..color = const Color(0xFF91BC62),
      );

      final whiskX = 60 + math.sin(t * math.pi * 4) * 7;
      canvas.drawOval(Rect.fromLTWH(28, 68, 16, 12), furPaint);
      canvas.drawOval(Rect.fromLTWH(28, 68, 16, 12), outline);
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
        Offset(46, 70),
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
    } else if (pose == CapybaraPose.sheepish) {
      canvas.drawOval(const Rect.fromLTWH(46, 72, 28, 22), Paint()..color = KapiColors.berryPurple);
      canvas.drawOval(const Rect.fromLTWH(46, 72, 28, 22), outline);
      canvas.drawOval(const Rect.fromLTWH(34, 74, 15, 11), furPaint);
      canvas.drawOval(const Rect.fromLTWH(34, 74, 15, 11), outline);
      canvas.drawOval(const Rect.fromLTWH(71, 74, 15, 11), furPaint);
      canvas.drawOval(const Rect.fromLTWH(71, 74, 15, 11), outline);
    } else if (pose == CapybaraPose.celebrate) {
      canvas.save();
      canvas.translate(30, 68);
      canvas.rotate(-0.6);
      canvas.drawOval(const Rect.fromLTWH(-7, -9, 14, 18), furPaint);
      canvas.drawOval(const Rect.fromLTWH(-7, -9, 14, 18), outline);
      canvas.restore();
      canvas.save();
      canvas.translate(90, 68);
      canvas.rotate(0.6);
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
    for (final pt in [const Offset(18, 30), const Offset(102, 26), const Offset(104, 72)]) {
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
          canvas.drawCircle(Offset(bx, 47), 3.4, Paint()..color = KapiColors.inkEspresso);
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
