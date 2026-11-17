import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme.dart';
import 'capybara_painter.dart';

class _ReelItemData {
  final Color stageBg;
  final Color headerBg;
  final String handle;
  final String caption;
  final String tags;
  final String likes;
  final String comments;
  final String shares;
  final int kind;

  const _ReelItemData({
    required this.stageBg,
    required this.headerBg,
    required this.handle,
    required this.caption,
    required this.tags,
    required this.likes,
    required this.comments,
    required this.shares,
    required this.kind,
  });
}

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
  static const List<_ReelItemData> _reels = [
    _ReelItemData(
      stageBg: Color(0xFFDFBEC4),
      headerBg: Color(0xFFCDE089),
      handle: '@KapiReel',
      caption: 'Hey guy ~',
      tags: '#doomscroll  #entertaint\n#endless_loop  #trending',
      likes: '2.2m',
      comments: '3009',
      shares: '2.6k',
      kind: 0,
    ),
    _ReelItemData(
      stageBg: Color(0xFFCFE4D0),
      headerBg: Color(0xFFF6D482),
      handle: '@NightBoba',
      caption: '3AM midnight shaker shake!',
      tags: '#late_night  #boba_time\n#matcha_rush  #viral',
      likes: '980k',
      comments: '1420',
      shares: '4.1k',
      kind: 1,
    ),
    _ReelItemData(
      stageBg: Color(0xFFD1D5EE),
      headerBg: Color(0xFFF3B5C1),
      handle: '@ScrollTrap',
      caption: 'Just one more clip... maybe ten!',
      tags: '#no_sleep  #autopilot\n#screen_glare  #fyp',
      likes: '4.5m',
      comments: '8921',
      shares: '19k',
      kind: 2,
    ),
  ];

  int _stage = 0;
  int _reelIndex = 0;
  int _panelCount = 0;
  int _dialogueLine = 0;
  int _likeBoost = 0;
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
      duration: const Duration(milliseconds: 5100),
    )
      ..addListener(() {
        if (!mounted || _stage != 0) return;
        final nextIdx = (_feedCtrl.value * _reels.length)
            .floor()
            .clamp(0, _reels.length - 1);
        if (nextIdx != _reelIndex) {
          setState(() => _reelIndex = nextIdx);
        }
      })
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted && _stage == 0) {
          _enterComicStage();
        }
      })
      ..forward();

    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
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
    _panelTimer = Timer.periodic(const Duration(milliseconds: 520), (t) {
      if (!mounted || _stage != 1) {
        t.cancel();
        return;
      }
      if (_panelCount < 5) {
        setState(() => _panelCount++);
      } else {
        t.cancel();
        _advanceTimer?.cancel();
        _advanceTimer = Timer(const Duration(milliseconds: 1100), () {
          if (mounted && _stage == 1) {
            setState(() => _stage = 2);
          }
        });
      }
    });
  }

  void _advanceReelOrComic() {
    if (_reelIndex < _reels.length - 1) {
      final next = _reelIndex + 1;
      setState(() => _reelIndex = next);
      _feedCtrl.forward(from: next / _reels.length);
    } else {
      _feedCtrl.stop();
      _enterComicStage();
    }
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
          _advanceReelOrComic();
        }
      },
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 440),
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
    final reel = _reels[_reelIndex];
    final topPad = MediaQuery.of(context).padding.top;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    return AnimatedContainer(
      key: const ValueKey('intro_feed'),
      duration: const Duration(milliseconds: 350),
      color: reel.stageBg,
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            padding: EdgeInsets.only(
              top: topPad + 10,
              left: 22,
              right: 22,
              bottom: 14,
            ),
            decoration: BoxDecoration(
              color: reel.headerBg,
              border: const Border(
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
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: KapiColors.creamPaper,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: KapiColors.inkEspresso,
                      width: 1.8,
                    ),
                  ),
                  child: Text(
                    'Clip ${_reelIndex + 1}/${_reels.length}',
                    style: const TextStyle(
                      color: KapiColors.inkEspresso,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: KapiColors.inkEspresso,
                      width: 2.2,
                    ),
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
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 360),
                    transitionBuilder: (child, anim) => SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.28),
                        end: Offset.zero,
                      ).animate(CurvedAnimation(
                        parent: anim,
                        curve: Curves.easeOutCubic,
                      )),
                      child: FadeTransition(opacity: anim, child: child),
                    ),
                    child: AnimatedBuilder(
                      key: ValueKey('reel_clip_${reel.kind}'),
                      animation: _ambientCtrl,
                      builder: (_, __) {
                        return CustomPaint(
                          size: Size.infinite,
                          painter: _ReelStagePainter(
                            t: _ambientCtrl.value,
                            reelKind: reel.kind,
                            heartBurst: _heartBurst,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  right: 16,
                  bottom: 108,
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () {
                          widget.onTapSound();
                          setState(() {
                            _heartBurst = !_heartBurst;
                            _likeBoost++;
                          });
                        },
                        child: Column(
                          children: [
                            AnimatedScale(
                              scale: _heartBurst ? 1.24 : 1.0,
                              duration: const Duration(milliseconds: 220),
                              child: const Stack(
                                alignment: Alignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite,
                                    color: KapiColors.inkEspresso,
                                    size: 44,
                                  ),
                                  Icon(
                                    Icons.favorite,
                                    color: Color(0xFFE95A4E),
                                    size: 36,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _likeBoost > 0 ? '${reel.likes}+' : reel.likes,
                              style: const TextStyle(
                                color: KapiColors.inkEspresso,
                                fontWeight: FontWeight.w900,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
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
                      Text(
                        reel.comments,
                        style: const TextStyle(
                          color: KapiColors.inkEspresso,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                      Text(
                        reel.shares,
                        style: const TextStyle(
                          color: KapiColors.inkEspresso,
                          fontWeight: FontWeight.w900,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 16),
                      AnimatedBuilder(
                        animation: _ambientCtrl,
                        builder: (_, child) => Transform.rotate(
                          angle: _ambientCtrl.value * math.pi * 2,
                          child: child,
                        ),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: KapiColors.inkEspresso,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: KapiColors.creamPaper,
                              width: 2.2,
                            ),
                          ),
                          child: const Icon(
                            Icons.music_note_rounded,
                            color: KapiColors.yuzuGold,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 84,
                  bottom: 66 + bottomPad,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    child: Column(
                      key: ValueKey('meta_${reel.kind}'),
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
                            Flexible(
                              child: Text(
                                reel.handle,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: KapiColors.inkEspresso,
                                  fontSize: 17.5,
                                  fontWeight: FontWeight.w900,
                                ),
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
                        Text(
                          reel.caption,
                          style: const TextStyle(
                            color: Color(0xFF5A484D),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          reel.tags,
                          style: const TextStyle(
                            color: Color(0xFF6B595D),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 24 + bottomPad,
                  child: AnimatedBuilder(
                    animation: _feedCtrl,
                    builder: (_, __) {
                      return Row(
                        children: List.generate(_reels.length, (i) {
                          final segStart = i / _reels.length;
                          final segEnd = (i + 1) / _reels.length;
                          final segProgress = ((_feedCtrl.value - segStart) /
                                  (segEnd - segStart))
                              .clamp(0.0, 1.0);
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                right: i < _reels.length - 1 ? 6 : 0,
                              ),
                              child: Container(
                                height: 14,
                                padding: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8C7A7F),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: KapiColors.inkEspresso,
                                    width: 2.2,
                                  ),
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: segProgress.clamp(0.04, 1.0),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: KapiColors.creamPaper,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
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
                opacity: isDialogue ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 450),
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(0, 0.15),
                      radius: 1.05,
                      colors: [
                        Color(0xA623264A),
                        Color(0xDF181B36),
                      ],
                    ),
                  ),
                ),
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
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeOutBack,
                    builder: (_, val, child) => Transform.translate(
                      offset: Offset(0, (1 - val) * 30),
                      child: Transform.scale(
                        scale: 0.94 + 0.06 * val.clamp(0.0, 1.0),
                        child: Opacity(
                          opacity: val.clamp(0.0, 1.0),
                          child: child,
                        ),
                      ),
                    ),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: 14,
                          top: -98,
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 260),
                            child: CapybaraCharacter(
                              key: ValueKey('char_dl_$_dialogueLine'),
                              skinId: 'cocoa',
                              pose: _dialogueLine == 0
                                  ? CapybaraPose.drained
                                  : CapybaraPose.wave,
                              size: 116,
                            ),
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.fromLTRB(22, 28, 22, 20),
                          decoration: BoxDecoration(
                            color: KapiColors.creamPaper,
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: KapiColors.inkEspresso,
                              width: 2.8,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x66101228),
                                offset: Offset(0, 10),
                                blurRadius: 22,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 260),
                                child: Text(
                                  _dialogueLine == 0
                                      ? 'AHHH!\nI\'m totally drained.\nI want my attention back!'
                                      : 'Oh? Look through that window...\nA cozy studio opening?',
                                  key: ValueKey('txt_dl_$_dialogueLine'),
                                  style: const TextStyle(
                                    color: KapiColors.inkEspresso,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    height: 1.4,
                                  ),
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
                                        3.2;
                                    return Transform.translate(
                                      offset: Offset(0, bounce),
                                      child: CustomPaint(
                                        size: const Size(18, 13),
                                        painter: _ArrowPromptPainter(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 16,
                          top: -17,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.matchaLight,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: KapiColors.inkEspresso,
                                width: 2.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x284A3428),
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Text(
                              'Mysterious Capybara',
                              style: TextStyle(
                                color: KapiColors.inkEspresso,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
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

class _ArrowPromptPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(2, 2)
      ..lineTo(size.width - 2, 2)
      ..lineTo(size.width / 2, size.height - 2)
      ..close();
    canvas.drawPath(path, Paint()..color = KapiColors.yuzuGold);
    canvas.drawPath(
      path,
      Paint()
        ..color = KapiColors.inkEspresso
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ReelStagePainter extends CustomPainter {
  final double t;
  final int reelKind;
  final bool heartBurst;

  const _ReelStagePainter({
    required this.t,
    required this.reelKind,
    required this.heartBurst,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 300.0;
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _paintFloatingHearts(canvas, size, outline);

    canvas.save();
    canvas.translate(size.width * 0.46, size.height * 0.44);
    canvas.scale(s, s);

    if (reelKind == 0) {
      _paintYuzuTossGag(canvas, outline);
    } else if (reelKind == 1) {
      _paintMidnightBobaShake(canvas, outline);
    } else {
      _paintHypnoScrollTrap(canvas, outline);
    }

    canvas.restore();
  }

  void _paintFloatingHearts(Canvas canvas, Size size, Paint outline) {
    final mult = heartBurst ? 2 : 1;
    for (var i = 0; i < 4 * mult; i++) {
      final phase = (t + i * 0.24) % 1.0;
      final x = size.width * 0.84 + math.sin(phase * math.pi * 3 + i) * 14;
      final y = size.height * 0.64 - phase * (size.height * 0.45);
      final alpha = (1.0 - phase) * 0.85;
      final sc = 0.65 + (i % 2) * 0.25;
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(sc, sc);
      final heartPaint = Paint()
        ..color = const Color(0xFFE95A4E).withValues(alpha: alpha);
      canvas.drawCircle(const Offset(-4, -2), 5, heartPaint);
      canvas.drawCircle(const Offset(4, -2), 5, heartPaint);
      canvas.drawPath(
        Path()
          ..moveTo(-9, -1)
          ..lineTo(0, 9)
          ..lineTo(9, -1)
          ..close(),
        heartPaint,
      );
      canvas.restore();
    }
  }

  void _paintYuzuTossGag(Canvas canvas, Paint outline) {
    final swing = math.sin(t * math.pi * 4);
    final bonk = (t * 2) % 1.0;
    final squish = bonk > 0.42 && bonk < 0.72 ? 5.0 : 0.0;

    canvas.drawOval(
      const Rect.fromLTWH(-64, 34, 48, 12),
      Paint()..color = const Color(0x284A3428),
    );
    canvas.drawOval(
      const Rect.fromLTWH(16, 34, 48, 12),
      Paint()..color = const Color(0x284A3428),
    );

    final leftBody = RRect.fromRectAndRadius(
      Rect.fromLTWH(-58, 6 + squish * 0.5, 36, 32 - squish * 0.5),
      const Radius.circular(14),
    );
    canvas.drawRRect(leftBody, Paint()..color = const Color(0xFFB37955));
    canvas.drawRRect(leftBody, outline);
    canvas.drawOval(
      Rect.fromLTWH(-50, 14 + squish * 0.5, 20, 16),
      Paint()..color = const Color(0xFFF5E0C9),
    );

    canvas.drawOval(
      Rect.fromLTWH(-59, -24 + squish, 11, 11),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(Rect.fromLTWH(-59, -24 + squish, 11, 11), outline);
    canvas.drawOval(
      Rect.fromLTWH(-30, -24 + squish, 11, 11),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(Rect.fromLTWH(-30, -24 + squish, 11, 11), outline);

    final leftHead = RRect.fromRectAndRadius(
      Rect.fromLTWH(-59, -20 + squish, 40, 32 - squish * 0.5),
      const Radius.circular(15),
    );
    canvas.drawRRect(leftHead, Paint()..color = const Color(0xFFB37955));
    canvas.drawRRect(leftHead, outline);
    canvas.drawOval(
      Rect.fromLTWH(-49, -6 + squish * 0.6, 20, 14),
      Paint()..color = const Color(0xFF805036),
    );
    canvas.drawLine(
      Offset(-51, -12 + squish),
      Offset(-44, -9 + squish),
      outline,
    );
    canvas.drawLine(
      Offset(-27, -12 + squish),
      Offset(-34, -9 + squish),
      outline,
    );

    canvas.save();
    canvas.translate(38, swing * -7);
    final rightBody = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-18, 2, 36, 32),
      const Radius.circular(14),
    );
    canvas.drawRRect(rightBody, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(rightBody, outline);
    canvas.drawOval(
      const Rect.fromLTWH(-20, -26, 40, 34),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawOval(const Rect.fromLTWH(-20, -26, 40, 34), outline);
    canvas.drawOval(
      const Rect.fromLTWH(-24, -18, 12, 22),
      Paint()..color = const Color(0xFFF3A4AE),
    );
    canvas.drawOval(const Rect.fromLTWH(-24, -18, 12, 22), outline);
    canvas.drawOval(
      const Rect.fromLTWH(12, -18, 12, 22),
      Paint()..color = const Color(0xFFF3A4AE),
    );
    canvas.drawOval(const Rect.fromLTWH(12, -18, 12, 22), outline);
    canvas.drawCircle(
      const Offset(-7, -11),
      2.3,
      Paint()..color = KapiColors.inkEspresso,
    );
    canvas.drawCircle(
      const Offset(8, -11),
      2.3,
      Paint()..color = KapiColors.inkEspresso,
    );

    canvas.rotate(-0.4 + swing * 0.55);
    const yuzu = Rect.fromLTWH(-48, -14, 24, 17);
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
    for (final pt in [const Offset(-66, -34), const Offset(-16, -40)]) {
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
  }

  void _paintMidnightBobaShake(Canvas canvas, Paint outline) {
    final shake = math.sin(t * math.pi * 8) * 6;
    final cupBob = math.sin(t * math.pi * 4) * 5;

    canvas.drawOval(
      const Rect.fromLTWH(-36, 40, 72, 14),
      Paint()..color = const Color(0x284A3428),
    );

    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-24, 4, 48, 38),
      const Radius.circular(18),
    );
    canvas.drawRRect(body, Paint()..color = const Color(0xFF9AC27B));
    canvas.drawRRect(body, outline);

    final head = RRect.fromRectAndRadius(
      Rect.fromLTWH(-26 + shake * 0.25, -34, 52, 42),
      const Radius.circular(20),
    );
    canvas.drawRRect(head, Paint()..color = const Color(0xFF9AC27B));
    canvas.drawRRect(head, outline);
    canvas.drawOval(
      Rect.fromLTWH(-12 + shake * 0.25, -18, 24, 16),
      Paint()..color = const Color(0xFF6B8E54),
    );
    canvas.drawArc(
      Rect.fromLTWH(-18 + shake * 0.25, -24, 8, 5),
      math.pi,
      math.pi,
      false,
      outline,
    );
    canvas.drawArc(
      Rect.fromLTWH(10 + shake * 0.25, -24, 8, 5),
      math.pi,
      math.pi,
      false,
      outline,
    );

    canvas.save();
    canvas.translate(28 + shake, -10 + cupBob);
    canvas.rotate(shake * 0.04);
    final shaker = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-13, -24, 26, 38),
      const Radius.circular(7),
    );
    canvas.drawRRect(shaker, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-11, -10, 22, 22),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFB57C50),
    );
    canvas.drawRRect(shaker, outline);
    for (final bobaPt in [
      const Offset(-5, 6),
      const Offset(2, 7),
      const Offset(6, 4),
    ]) {
      canvas.drawCircle(bobaPt, 2.5, Paint()..color = KapiColors.inkEspresso);
    }
    canvas.restore();

    for (final notePt in [
      Offset(-44, -26 - math.sin(t * math.pi * 4) * 6),
      Offset(48, -34 + math.cos(t * math.pi * 4) * 6),
    ]) {
      canvas.drawCircle(notePt, 4.5, Paint()..color = KapiColors.coralMain);
      canvas.drawLine(
        Offset(notePt.dx + 3.5, notePt.dy),
        Offset(notePt.dx + 3.5, notePt.dy - 14),
        outline,
      );
      canvas.drawLine(
        Offset(notePt.dx + 3.5, notePt.dy - 14),
        Offset(notePt.dx + 10, notePt.dy - 11),
        outline,
      );
    }
  }

  void _paintHypnoScrollTrap(Canvas canvas, Paint outline) {
    final rot = t * math.pi * 2;
    canvas.save();
    canvas.rotate(rot);
    final ringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    for (final r in [24.0, 44.0, 66.0]) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: r),
        0,
        math.pi * 1.4,
        false,
        ringPaint,
      );
    }
    canvas.restore();

    final bob = math.sin(t * math.pi * 4) * 4;
    final phone = RRect.fromRectAndRadius(
      Rect.fromLTWH(-22, -32 + bob * 0.3, 44, 66),
      const Radius.circular(10),
    );
    canvas.drawRRect(phone, Paint()..color = const Color(0xFFE58C4D));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-18, -26 + bob * 0.3, 36, 52),
        const Radius.circular(7),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(phone, outline);

    canvas.drawCircle(
      Offset(0, -4 + bob * 0.3),
      11,
      Paint()..color = const Color(0xFFF0A24B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(-3, -10 + bob * 0.3)
        ..lineTo(6, -4 + bob * 0.3)
        ..lineTo(-3, 2 + bob * 0.3)
        ..close(),
      Paint()..color = Colors.white,
    );

    final badge = RRect.fromRectAndRadius(
      Rect.fromLTWH(10, -44 - bob, 32, 20),
      const Radius.circular(10),
    );
    canvas.drawRRect(badge, Paint()..color = const Color(0xFFDF524A));
    canvas.drawRRect(badge, outline);
    final tp = TextPainter(
      text: const TextSpan(
        text: '99+',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(26 - tp.width / 2, -34 - bob - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ReelStagePainter old) =>
      old.t != t ||
      old.reelKind != reelKind ||
      old.heartBurst != heartBurst;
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
      Paint()..color = const Color(0xFF23274B),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.44)
        ..lineTo(w, h * 0.24)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF394074),
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.62)
        ..quadraticBezierTo(w * 0.4, h * 0.48, w, h * 0.7)
        ..lineTo(w, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = const Color(0xFF4C5591),
    );

    canvas.save();
    canvas.translate(w * 0.14, h * 0.62);
    canvas.rotate(-0.35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-18, -12, 36, 24),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF8391C6),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-18, -12, 36, 24),
        const Radius.circular(3),
      ),
      outline,
    );
    canvas.drawLine(const Offset(0, -12), const Offset(0, 12), outline);
    canvas.restore();

    final laptopBase = Path()
      ..moveTo(w * 0.34, h * 0.38)
      ..lineTo(w * 0.84, h * 0.38)
      ..lineTo(w * 0.9, h * 0.5)
      ..lineTo(w * 0.28, h * 0.5)
      ..close();
    canvas.drawPath(laptopBase, Paint()..color = const Color(0xFF424E8C));
    canvas.drawPath(laptopBase, outline);
    final laptopScreen = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.36, h * 0.06, w * 0.46, h * 0.33),
      const Radius.circular(6),
    );
    canvas.drawRRect(laptopScreen, Paint()..color = const Color(0xFF5665AF));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.4, h * 0.1, w * 0.38, h * 0.25),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFB5E3F8),
    );
    canvas.drawRRect(laptopScreen, outline);

    final glowAlpha = 0.26 + 0.14 * math.sin(t * math.pi * 2);
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.72),
      w * 0.28,
      Paint()..color = const Color(0xFFFFD8B2).withValues(alpha: glowAlpha),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.49, h * 0.92),
        width: w * 0.34,
        height: h * 0.3,
      ),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.49, h * 0.92),
        width: w * 0.34,
        height: h * 0.3,
      ),
      outline,
    );

    final phone = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.39, h * 0.54, w * 0.23, h * 0.34),
      const Radius.circular(7),
    );
    canvas.save();
    canvas.translate(w * 0.5, h * 0.71);
    canvas.rotate(-0.2);
    canvas.translate(-w * 0.5, -h * 0.71);
    canvas.drawRRect(phone, Paint()..color = const Color(0xFFE69156));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.41, h * 0.57, w * 0.19, h * 0.28),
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
    final feedOffset = (t * h * 0.32) % (h * 0.32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.22 - feedOffset, w * 0.46, h * 0.22),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFF3ECE1),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.38, h * 0.54 - feedOffset, w * 0.46, h * 0.22),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFEDE2EC),
    );
    canvas.drawRRect(screen, outline);
    canvas.restore();

    final slideY = math.sin(t * math.pi * 4) * 7;
    final thumb = RRect.fromRectAndRadius(
      Rect.fromLTWH(-8, h * 0.18 + slideY, w * 0.48, h * 0.36),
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
      w * 0.46,
      Paint()
        ..color = const Color(0xFFB394E2).withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );

    final bgCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.52, h * 0.08, w * 0.36, h * 0.42),
      const Radius.circular(8),
    );
    canvas.drawRRect(bgCard, Paint()..color = const Color(0xFF6B5D93));
    canvas.drawRRect(bgCard, outline);
    for (var row = 0; row < 2; row++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.57, h * (0.14 + row * 0.14), w * 0.24, 9),
          const Radius.circular(4),
        ),
        Paint()..color = const Color(0xFF8C7EC0),
      );
    }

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

    final bob1 = math.sin(t * math.pi * 4) * 3.5;
    final bob2 = math.cos(t * math.pi * 4) * 3.5;

    final bubble = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.12 + bob1, w * 0.22, h * 0.24),
      const Radius.circular(8),
    );
    canvas.drawRRect(bubble, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(bubble, outline);
    for (final dx in [-10.0, 0.0, 10.0]) {
      canvas.drawCircle(
        Offset(w * 0.19 + dx, h * 0.24 + bob1),
        2.5,
        Paint()..color = const Color(0xFF7D72C2),
      );
    }
    canvas.drawCircle(
      Offset(w * 0.29, h * 0.14 + bob1),
      7,
      Paint()..color = const Color(0xFFDF524A),
    );

    final heartCard = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.69, h * 0.62 + bob2, w * 0.17, h * 0.28),
      const Radius.circular(8),
    );
    canvas.drawRRect(heartCard, Paint()..color = KapiColors.creamPaper);
    canvas.drawRRect(heartCard, outline);
    final hx = w * 0.775;
    final hy = h * 0.76 + bob2;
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
      Offset(w * 0.85, h * 0.62 + bob2),
      7,
      Paint()..color = const Color(0xFFDF524A),
    );

    final pulse = 1.0 + math.sin(t * math.pi * 4) * 0.06;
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
        center: Offset(w * 0.42, h * 0.56),
        width: w * 0.82,
        height: h * 0.85,
      ),
      Paint()..color = const Color(0xFF3E4B8C),
    );
    final jitter = math.sin(t * math.pi * 10) * 1.4;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.56 + jitter, h * 0.48),
        width: w * 0.52,
        height: h * 0.44,
      ),
      Paint()..color = const Color(0xFF4B5AA1),
    );
    final glareBar = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.12, h * 0.08, w * 0.36, h * 0.16),
      const Radius.circular(6),
    );
    canvas.drawRRect(glareBar, Paint()..color = const Color(0xFF5A659B));
    for (final dx in [-10.0, 0.0, 10.0]) {
      canvas.drawCircle(
        Offset(w * 0.3 + dx, h * 0.16),
        2.2,
        Paint()..color = const Color(0xFF9EA9D8),
      );
    }

    final phone = Path()
      ..moveTo(w * 0.08, h * 0.56 + jitter)
      ..lineTo(w * 0.58, h * 0.77 + jitter)
      ..lineTo(w * 0.46, h * 0.9 + jitter)
      ..lineTo(w * 0.05, h * 0.66 + jitter)
      ..close();
    canvas.drawPath(phone, Paint()..color = Colors.white);
    canvas.drawPath(phone, outline);

    final zigPaint = Paint()
      ..color = const Color(0xFF8391CE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.72, h * 0.36)
        ..lineTo(w * 0.78, h * 0.42)
        ..lineTo(w * 0.71, h * 0.48)
        ..lineTo(w * 0.77, h * 0.54),
      zigPaint,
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
      ..moveTo(0, h * 0.52)
      ..quadraticBezierTo(w * 0.55, h * 0.42, w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(blanket, Paint()..color = const Color(0xFF5D67A0));

    final phone = Path()
      ..moveTo(0, h * 0.48)
      ..lineTo(w * 0.36, h * 0.54)
      ..lineTo(w * 0.25, h * 0.97)
      ..lineTo(0, h * 0.9)
      ..close();
    canvas.drawPath(phone, Paint()..color = Colors.white);
    canvas.drawPath(phone, outline);

    final kx = w * 0.69;
    final ky = h * 0.67;
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky + 15), width: 36, height: 26),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky + 15), width: 36, height: 26),
      outline,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky + 15), width: 20, height: 14),
      Paint()..color = const Color(0xFFF5E0C9),
    );
    canvas.drawCircle(
      Offset(kx - 14, ky - 14),
      5.5,
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawCircle(Offset(kx - 14, ky - 14), 5.5, outline);
    canvas.drawCircle(
      Offset(kx + 14, ky - 14),
      5.5,
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawCircle(Offset(kx + 14, ky - 14), 5.5, outline);

    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky - 4), width: 40, height: 30),
      Paint()..color = const Color(0xFFB37955),
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky - 4), width: 40, height: 30),
      outline,
    );
    canvas.drawOval(
      Rect.fromCenter(center: Offset(kx, ky + 1), width: 20, height: 13),
      Paint()..color = const Color(0xFF805036),
    );
    canvas.drawLine(Offset(kx - 10, ky - 7), Offset(kx - 4, ky - 4), outline);
    canvas.drawLine(Offset(kx + 4, ky - 4), Offset(kx + 10, ky - 7), outline);

    final dropY = (t * 2 % 1.0) * 6;
    canvas.drawCircle(
      Offset(kx + 18, ky - 12 + dropY),
      3.5,
      Paint()..color = const Color(0xFF7FD4FF),
    );

    final floatY = math.sin(t * math.pi * 2) * 3.5;
    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.42, h * 0.14 + floatY, w * 0.34, h * 0.22),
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
