import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'capybara_painter.dart';

class OpeningIntroSequence extends StatefulWidget {
  final VoidCallback onTapSound;
  final VoidCallback onFinished;

  const OpeningIntroSequence({
    super.key,
    required this.onTapSound,
    required this.onFinished,
  });

  @override
  State<OpeningIntroSequence> createState() => _OpeningIntroSequenceState();
}

class _OpeningIntroSequenceState extends State<OpeningIntroSequence>
    with TickerProviderStateMixin {
  int _stage = 0;
  int _panelCount = 0;
  int _dialogueLine = 0;
  bool _heartBurst = false;

  late final AnimationController _feedCtrl;
  late final AnimationController _ambientCtrl;
  Timer? _panelTimer;
  Timer? _advanceTimer;

  @override
  void initState() {
    super.initState();
    _feedCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted && _stage == 0) {
          _enterComicStage();
        }
      })
      ..forward();

    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _panelTimer?.cancel();
    _advanceTimer?.cancel();
    _feedCtrl.dispose();
    _ambientCtrl.dispose();
    super.dispose();
  }

  void _enterComicStage() {
    _panelTimer?.cancel();
    _advanceTimer?.cancel();
    setState(() {
      _stage = 1;
      _panelCount = 1;
    });
    _panelTimer = Timer.periodic(const Duration(milliseconds: 560), (t) {
      if (!mounted || _stage != 1) {
        t.cancel();
        return;
      }
      if (_panelCount < 5) {
        setState(() => _panelCount++);
      } else {
        t.cancel();
        _advanceTimer?.cancel();
        _advanceTimer = Timer(const Duration(milliseconds: 950), () {
          if (mounted && _stage == 1) {
            setState(() => _stage = 2);
          }
        });
      }
    });
  }

  void _handleTap() {
    widget.onTapSound();
    if (_stage == 0) {
      _feedCtrl.stop();
      _enterComicStage();
      return;
    }
    if (_stage == 1) {
      _panelTimer?.cancel();
      _advanceTimer?.cancel();
      if (_panelCount < 5) {
        setState(() => _panelCount = 5);
      } else {
        setState(() => _stage = 2);
      }
      return;
    }
    if (_dialogueLine == 0) {
      setState(() => _dialogueLine = 1);
    } else {
      widget.onFinished();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      onVerticalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) < -180 && _stage == 0) {
          widget.onTapSound();
          _feedCtrl.stop();
          _enterComicStage();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, anim) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.14),
            end: Offset.zero,
          ).animate(anim),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: _stage == 0
            ? _buildFakeFeedStage()
            : _buildComicAndDialogueStage(),
      ),
    );
  }

  Widget _buildFakeFeedStage() {
    return Container(
      key: const ValueKey('intro_feed'),
      color: const Color(0xFFDFBEC4),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 10,
              left: 22,
              right: 22,
              bottom: 16,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFFCDE089),
              border: Border(
                bottom: BorderSide(color: KapiColors.inkEspresso, width: 2.6),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'LoopClip',
                  style: TextStyle(
                    color: KapiColors.inkEspresso,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.4,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: KapiColors.inkEspresso,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _ambientCtrl,
                    builder: (_, __) {
                      return CustomPaint(
                        painter: _ReelGagPainter(t: _ambientCtrl.value),
                      );
                    },
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 112,
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          widget.onTapSound();
                          setState(() => _heartBurst = !_heartBurst);
                        },
                        child: Column(
                          children: [
                            AnimatedScale(
                              scale: _heartBurst ? 1.24 : 1.0,
                              duration: const Duration(milliseconds: 220),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: KapiColors.inkEspresso,
                                    size: 44,
                                  ),
                                  Icon(
                                    Icons.favorite,
                                    color: const Color(0xFFE95A4E),
                                    size: 36,
                                  ),
                                ],
                              ),
                            ),
                            const Text(
                              '2.2m',
                              style: TextStyle(
                                color: KapiColors.inkEspresso,
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 42,
                        height: 36,
                        decoration: BoxDecoration(
                          color: KapiColors.creamPaper,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2.4,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '•••',
                          style: TextStyle(
                            color: KapiColors.inkCocoa,
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '3009',
                        style: TextStyle(
                          color: KapiColors.inkEspresso,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Transform.rotate(
                        angle: -0.25,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: KapiColors.creamPaper,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: KapiColors.inkEspresso,
                              width: 2.4,
                            ),
                          ),
                          child: const Icon(
                            Icons.send_rounded,
                            color: KapiColors.inkCocoa,
                            size: 24,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '2.6k',
                        style: TextStyle(
                          color: KapiColors.inkEspresso,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 84,
                  bottom: 66,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: KapiColors.creamPaper,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: KapiColors.inkEspresso,
                                width: 2.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Color(0xFF7CA7D6),
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Text(
                            '@KapiReel',
                            style: TextStyle(
                              color: KapiColors.inkEspresso,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.creamPaper,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: KapiColors.inkEspresso,
                                width: 2.2,
                              ),
                            ),
                            child: const Text(
                              'follow',
                              style: TextStyle(
                                color: KapiColors.inkCocoa,
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Hey guy ~',
                        style: TextStyle(
                          color: Color(0xFF6B595D),
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        '#doomscroll  #entertaint\n#endless_loop  #trending',
                        style: TextStyle(
                          color: Color(0xFF6E5C60),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 24 + MediaQuery.of(context).padding.bottom,
                  child: AnimatedBuilder(
                    animation: _feedCtrl,
                    builder: (_, __) {
                      return Container(
                        height: 16,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF937F82),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2.4,
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: FractionallySizedBox(
                            widthFactor: _feedCtrl.value.clamp(0.06, 1.0),
                            child: Container(
                              decoration: BoxDecoration(
                                color: KapiColors.creamPaper,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComicAndDialogueStage() {
    final isDialogue = _stage == 2;
    return Container(
      key: const ValueKey('intro_comic_page'),
      color: const Color(0xFF6E65A3),
      child: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: AnimatedBuilder(
                animation: _ambientCtrl,
                builder: (_, __) {
                  return Column(
                    children: [
                      Expanded(
                        flex: 31,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 58,
                              child: _comicSlot(
                                visible: _panelCount >= 1,
                                child: CustomPaint(
                                  painter: _ComicPanelPainter(
                                    panelIndex: 1,
                                    t: _ambientCtrl.value,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 42,
                              child: _comicSlot(
                                visible: _panelCount >= 2,
                                child: CustomPaint(
                                  painter: _ComicPanelPainter(
                                    panelIndex: 2,
                                    t: _ambientCtrl.value,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        flex: 35,
                        child: _comicSlot(
                          visible: _panelCount >= 3,
                          child: CustomPaint(
                            painter: _ComicPanelPainter(
                              panelIndex: 3,
                              t: _ambientCtrl.value,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        flex: 31,
                        child: Row(
                          children: [
                            Expanded(
                              flex: 42,
                              child: _comicSlot(
                                visible: _panelCount >= 4,
                                child: CustomPaint(
                                  painter: _ComicPanelPainter(
                                    panelIndex: 4,
                                    t: _ambientCtrl.value,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 58,
                              child: _comicSlot(
                                visible: _panelCount >= 5,
                                child: CustomPaint(
                                  painter: _ComicPanelPainter(
                                    panelIndex: 5,
                                    t: _ambientCtrl.value,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: isDialogue ? 0.68 : 0.0,
                duration: const Duration(milliseconds: 420),
                child: Container(color: const Color(0xFF1F223D)),
              ),
            ),
          ),
          if (isDialogue)
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: const Alignment(0, 0.25),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 380),
                    curve: Curves.easeOutBack,
                    builder: (_, val, child) => Transform.translate(
                      offset: Offset(0, (1 - val) * 28),
                      child: Opacity(
                        opacity: val.clamp(0.0, 1.0),
                        child: child,
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 16,
                          top: -92,
                          child: CapybaraCharacter(
                            skinId: 'cocoa',
                            pose: _dialogueLine == 0
                                ? CapybaraPose.drained
                                : CapybaraPose.wave,
                            size: 110,
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(22, 26, 22, 18),
                          decoration: BoxDecoration(
                            color: KapiColors.creamPaper,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: KapiColors.inkEspresso,
                              width: 2.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x44101020),
                                offset: Offset(0, 8),
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _dialogueLine == 0
                                    ? 'AHHH!\nI\'m totally drained.\nI want my attention back!'
                                    : 'Oh? What is that?\nA cozy studio opening?',
                                style: const TextStyle(
                                  color: KapiColors.inkEspresso,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  height: 1.38,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Align(
                                alignment: Alignment.centerRight,
                                child: AnimatedBuilder(
                                  animation: _ambientCtrl,
                                  builder: (_, __) {
                                    final bounce = math.sin(
                                          _ambientCtrl.value * math.pi * 2,
                                        ) *
                                        3.0;
                                    return Transform.translate(
                                      offset: Offset(0, bounce),
                                      child: const Icon(
                                        Icons.arrow_drop_down_rounded,
                                        color: KapiColors.yuzuDeep,
                                        size: 32,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 14,
                          top: -16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.matchaLight,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: KapiColors.inkEspresso,
                                width: 2,
                              ),
                            ),
                            child: const Text(
                              'Mysterious Capybara',
                              style: TextStyle(
                                color: KapiColors.inkEspresso,
                                fontWeight: FontWeight.w900,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _comicSlot({required bool visible, required Widget child}) {
    return AnimatedScale(
      scale: visible ? 1.0 : 0.84,
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: visible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 260),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF282B4C),
            border: Border.all(color: KapiColors.inkEspresso, width: 3.0),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox.expand(child: child),
        ),
      ),
    );
  }
}

class _ReelGagPainter extends CustomPainter {
  final double t;

  const _ReelGagPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 300.0;
    final cy = size.height * 0.45;
    canvas.save();
    canvas.translate(size.width * 0.48, cy);
    canvas.scale(s, s);

    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final swing = math.sin(t * math.pi * 4);
    final bonk = (t * 2) % 1.0;

    canvas.drawOval(
      const Rect.fromLTWH(-52, 22, 42, 12),
      Paint()..color = const Color(0x284A3428),
    );
    canvas.drawOval(
      const Rect.fromLTWH(8, 22, 42, 12),
      Paint()..color = const Color(0x284A3428),
    );

    final squish = bonk > 0.45 && bonk < 0.75 ? 4.0 : 0.0;
    canvas.drawOval(
      Rect.fromLTWH(-49, -18 + squish, 10, 10),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(Rect.fromLTWH(-49, -18 + squish, 10, 10), outline);
    canvas.drawOval(
      Rect.fromLTWH(-23, -18 + squish, 10, 10),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(Rect.fromLTWH(-23, -18 + squish, 10, 10), outline);
    final leftCap = RRect.fromRectAndRadius(
      Rect.fromLTWH(-48, -14 + squish, 34, 38 - squish),
      const Radius.circular(14),
    );
    canvas.drawRRect(leftCap, Paint()..color = const Color(0xFFB37955));
    canvas.drawRRect(leftCap, outline);
    canvas.drawOval(
      Rect.fromLTWH(-40, 2 + squish * 0.5, 18, 13),
      Paint()..color = const Color(0xFF805036),
    );
    canvas.drawLine(
      Offset(-41, -5 + squish),
      Offset(-35, -3 + squish),
      outline,
    );
    canvas.drawLine(
      Offset(-21, -5 + squish),
      Offset(-27, -3 + squish),
      outline,
    );

    canvas.save();
    canvas.translate(28, swing * -6);
    final rightCap = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, -26, 36, 40),
      const Radius.circular(16),
    );
    canvas.drawRRect(rightCap, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(rightCap, outline);
    canvas.drawOval(
      const Rect.fromLTWH(-20, -28, 12, 12),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawOval(const Rect.fromLTWH(-20, -28, 12, 12), outline);
    canvas.drawOval(
      const Rect.fromLTWH(8, -28, 12, 12),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawOval(const Rect.fromLTWH(8, -28, 12, 12), outline);
    canvas.drawCircle(
      const Offset(-6, -12),
      2.2,
      Paint()..color = KapiColors.inkEspresso,
    );
    canvas.drawCircle(
      const Offset(8, -12),
      2.2,
      Paint()..color = KapiColors.inkEspresso,
    );

    canvas.rotate(-0.35 + swing * 0.45);
    const yuzu = Rect.fromLTWH(-42, -16, 22, 16);
    canvas.drawOval(yuzu, Paint()..color = KapiColors.yuzuGold);
    canvas.drawOval(yuzu, outline);
    canvas.restore();

    final starScale = 0.8 + 0.35 * math.sin(t * math.pi * 6).abs();
    final starOutline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final pt in [const Offset(-54, -28), const Offset(-14, -34)]) {
      canvas.save();
      canvas.translate(pt.dx, pt.dy);
      canvas.scale(starScale, starScale);
      final star = Path()
        ..moveTo(0, -8)
        ..quadraticBezierTo(1.5, -1.5, 8, 0)
        ..quadraticBezierTo(1.5, 1.5, 0, 8)
        ..quadraticBezierTo(-1.5, 1.5, -8, 0)
        ..quadraticBezierTo(-1.5, -1.5, 0, -8);
      canvas.drawPath(star, Paint()..color = KapiColors.yuzuGold);
      canvas.drawPath(star, starOutline);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ReelGagPainter old) => old.t != t;
}

class _ComicPanelPainter extends CustomPainter {
  final int panelIndex;
  final double t;

  const _ComicPanelPainter({required this.panelIndex, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (panelIndex) {
      case 1:
        _paintBedroomScroll(canvas, size, outline);
        break;
      case 2:
        _paintPhoneThumb(canvas, size, outline);
        break;
      case 3:
        _paintNotificationOverload(canvas, size, outline);
        break;
      case 4:
        _paintScreenGlare(canvas, size, outline);
        break;
      default:
        _paintExhaustedSigh(canvas, size, outline);
        break;
    }
  }

  void _paintBedroomScroll(Canvas canvas, Size size, Paint outline) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF282D54),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.4)
        ..lineTo(w, h * 0.25)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF3E457B),
    );
    final laptopScreen = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.08, w * 0.48, h * 0.34),
      const Radius.circular(6),
    );
    canvas.drawRRect(laptopScreen, Paint()..color = const Color(0xFF4F60A6));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.12, w * 0.4, h * 0.26),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFB5E3F8),
    );
    canvas.drawRRect(laptopScreen, outline);

    final glowAlpha = 0.22 + 0.12 * math.sin(t * math.pi * 2);
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.68),
      w * 0.28,
      Paint()..color = const Color(0xFFFFD8B2).withValues(alpha: glowAlpha),
    );
    final phone = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.38, h * 0.5, w * 0.24, h * 0.34),
      const Radius.circular(7),
    );
    canvas.save();
    canvas.translate(w * 0.5, h * 0.67);
    canvas.rotate(-0.22);
    canvas.translate(-w * 0.5, -h * 0.67);
    canvas.drawRRect(phone, Paint()..color = const Color(0xFFE69156));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.53, w * 0.2, h * 0.28),
        const Radius.circular(5),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(phone, outline);
    canvas.restore();
  }

  void _paintPhoneThumb(Canvas canvas, Size size, Paint outline) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF7B574C),
    );
    final screen = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.25, h * 0.06, w * 0.72, h * 0.9),
      const Radius.circular(14),
    );
    canvas.save();
    canvas.translate(w * 0.6, h * 0.5);
    canvas.rotate(0.14);
    canvas.translate(-w * 0.6, -h * 0.5);
    canvas.drawRRect(screen, Paint()..color = const Color(0xFFE58C4D));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.31, h * 0.12, w * 0.62, h * 0.8),
        const Radius.circular(10),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(screen, outline);
    canvas.restore();

    final slideY = math.sin(t * math.pi * 4) * 6;
    final thumb = RRect.fromRectAndRadius(
      Rect.fromLTWH(-8, h * 0.16 + slideY, w * 0.48, h * 0.36),
      const Radius.circular(24),
    );
    canvas.drawRRect(thumb, Paint()..color = const Color(0xFFD99A6C));
    canvas.drawRRect(thumb, outline);
  }

  void _paintNotificationOverload(Canvas canvas, Size size, Paint outline) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF3E355C),
    );
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.52),
      w * 0.45,
      Paint()
        ..color = const Color(0xFFB394E2).withValues(alpha: 0.25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    final player = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.28, h * 0.28, w * 0.42, h * 0.52),
      const Radius.circular(10),
    );
    canvas.drawRRect(player, Paint()..color = const Color(0xFF7D72C2));
    canvas.drawRRect(player, outline);
    canvas.drawCircle(
      Offset(w * 0.49, h * 0.52),
      18,
      Paint()..color = Colors.white.withValues(alpha: 0.9),
    );
    final playTri = Path()
      ..moveTo(w * 0.49 - 5, h * 0.52 - 8)
      ..lineTo(w * 0.49 + 9, h * 0.52)
      ..lineTo(w * 0.49 - 5, h * 0.52 + 8)
      ..close();
    canvas.drawPath(playTri, Paint()..color = const Color(0xFF6A5FB0));

    final bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.09, h * 0.12, w * 0.22, h * 0.24),
      const Radius.circular(8),
    );
    canvas.drawRRect(bubble, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(bubble, outline);
    for (final dx in [-10.0, 0.0, 10.0]) {
      canvas.drawCircle(
        Offset(w * 0.2 + dx, h * 0.24),
        2.5,
        Paint()..color = const Color(0xFF7D72C2),
      );
    }
    canvas.drawCircle(
      Offset(w * 0.3, h * 0.14),
      7,
      Paint()..color = const Color(0xFFDF524A),
    );

    final heartCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.68, h * 0.64, w * 0.17, h * 0.28),
      const Radius.circular(8),
    );
    canvas.drawRRect(heartCard, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(heartCard, outline);
    final hx = w * 0.765;
    final hy = h * 0.78;
    canvas.drawCircle(
      Offset(hx - 4, hy - 2),
      4.5,
      Paint()..color = const Color(0xFFE95A4E),
    );
    canvas.drawCircle(
      Offset(hx + 4, hy - 2),
      4.5,
      Paint()..color = const Color(0xFFE95A4E),
    );
    canvas.drawPath(
      Path()
        ..moveTo(hx - 8.5, hy - 1)
        ..lineTo(hx, hy + 8)
        ..lineTo(hx + 8.5, hy - 1)
        ..close(),
      Paint()..color = const Color(0xFFE95A4E),
    );
    canvas.drawCircle(
      Offset(w * 0.84, h * 0.64),
      7,
      Paint()..color = const Color(0xFFDF524A),
    );

    final pulse = 1.0 + math.sin(t * math.pi * 4) * 0.05;
    canvas.save();
    canvas.translate(w * 0.29, h * 0.58);
    canvas.scale(pulse, pulse);
    final burst = Path();
    const spikes = 10;
    for (var i = 0; i < spikes * 2; i++) {
      final rad = i.isEven ? 46.0 : 28.0;
      final a = (i * math.pi) / spikes;
      final px = math.cos(a) * rad * 1.15;
      final py = math.sin(a) * rad * 0.72;
      if (i == 0) {
        burst.moveTo(px, py);
      } else {
        burst.lineTo(px, py);
      }
    }
    burst.close();
    canvas.drawPath(burst, Paint()..color = const Color(0xFFF0A24B));
    canvas.drawPath(burst, outline);
    final tp = TextPainter(
      text: const TextSpan(
        text: 'HOT',
        style: TextStyle(
          color: KapiColors.creamPaper,
          fontSize: 20,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.0,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
    canvas.restore();
  }

  void _paintScreenGlare(Canvas canvas, Size size, Paint outline) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF282E58),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.35, h * 0.56),
        width: w * 0.8,
        height: h * 0.85,
      ),
      Paint()..color = const Color(0xFF3E4B8C),
    );
    final phone = Path()
      ..moveTo(w * 0.08, h * 0.56)
      ..lineTo(w * 0.55, h * 0.76)
      ..lineTo(w * 0.45, h * 0.88)
      ..lineTo(w * 0.05, h * 0.66)
      ..close();
    canvas.drawPath(phone, Paint()..color = Colors.white);
    canvas.drawPath(phone, outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.08, w * 0.36, h * 0.16),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF5A659B),
    );
  }

  void _paintExhaustedSigh(Canvas canvas, Size size, Paint outline) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFF3F477A),
    );
    final blanket = Path()
      ..moveTo(0, h * 0.55)
      ..quadraticBezierTo(w * 0.55, h * 0.45, w, h * 0.6)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(blanket, Paint()..color = const Color(0xFF5D67A0));

    final phone = Path()
      ..moveTo(0, h * 0.5)
      ..lineTo(w * 0.34, h * 0.56)
      ..lineTo(w * 0.24, h * 0.96)
      ..lineTo(0, h * 0.9)
      ..close();
    canvas.drawPath(phone, Paint()..color = Colors.white);
    canvas.drawPath(phone, outline);

    final kx = w * 0.68;
    final ky = h * 0.66;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky + 14), width: 32, height: 24),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky + 14), width: 32, height: 24),
      outline,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky - 4), width: 36, height: 28),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky - 4), width: 36, height: 28),
      outline,
    );
    canvas.drawLine(Offset(kx - 9, ky - 6), Offset(kx - 3, ky - 4), outline);
    canvas.drawLine(Offset(kx + 3, ky - 4), Offset(kx + 9, ky - 6), outline);

    final floatY = math.sin(t * math.pi * 2) * 3;
    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.4, h * 0.14 + floatY, w * 0.34, h * 0.22),
      const Radius.circular(14),
    );
    canvas.drawRRect(pill, Paint()..color = const Color(0xFF7B85BB));
    final tp = TextPainter(
      text: const TextSpan(
        text: 'Phew',
        style: TextStyle(
          color: Color(0xFFE7ECFF),
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(
        pill.left + (pill.width - tp.width) / 2,
        pill.top + (pill.height - tp.height) / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _ComicPanelPainter old) =>
      old.panelIndex != panelIndex || old.t != t;
}
