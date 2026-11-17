import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../core/theme.dart';
import 'capybara_painter.dart';

class SkyBackdrop extends StatefulWidget {
  final DayPhase phase;
  final Widget child;

  const SkyBackdrop({super.key, required this.phase, required this.child});

  @override
  State<SkyBackdrop> createState() => _SkyBackdropState();
}

class _SkyBackdropState extends State<SkyBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = switch (widget.phase) {
      DayPhase.day => [KapiColors.skyDayTop, KapiColors.skyDayBottom],
      DayPhase.sunset => [
          KapiColors.skySunsetTop,
          KapiColors.skySunsetMid,
          KapiColors.skySunsetBottom,
        ],
      DayPhase.night => [KapiColors.skyNightTop, KapiColors.skyNightBottom],
    };

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _ctrl,
              builder: (_, __) {
                return CustomPaint(
                  painter: _SkyElementsPainter(
                    phase: widget.phase,
                    t: _ctrl.value,
                  ),
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _SkyElementsPainter extends CustomPainter {
  final DayPhase phase;
  final double t;

  const _SkyElementsPainter({required this.phase, required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final cloudColor = switch (phase) {
      DayPhase.day => const Color(0xFFFDF8EA),
      DayPhase.sunset => const Color(0xFFFFD8CC),
      DayPhase.night => const Color(0xFF333D6E),
    };
    final cloudShadow = switch (phase) {
      DayPhase.day => const Color(0xFFD5E9EA),
      DayPhase.sunset => const Color(0xFFD997AC),
      DayPhase.night => const Color(0xFF28305A),
    };

    _drawCloud(canvas, size, (t * 1.1) % 1.3 - 0.15, 0.16, 1.0, cloudColor, cloudShadow);
    _drawCloud(canvas, size, ((t + 0.55) * 0.8) % 1.3 - 0.15, 0.34, 0.78, cloudColor, cloudShadow);
    _drawCloud(canvas, size, ((t + 0.25) * 0.9) % 1.3 - 0.15, 0.78, 0.92, cloudColor, cloudShadow);

    if (phase == DayPhase.night) {
      final starSpots = [
        const Offset(0.14, 0.22),
        const Offset(0.76, 0.18),
        const Offset(0.88, 0.32),
        const Offset(0.22, 0.45),
        const Offset(0.82, 0.62),
        const Offset(0.12, 0.86),
      ];
      for (var i = 0; i < starSpots.length; i++) {
        final s = starSpots[i];
        final pulse = 0.55 + 0.45 * math.sin((t * math.pi * 6) + i * 1.3).abs();
        final center = Offset(size.width * s.dx, size.height * s.dy);
        final starColor = i.isEven
            ? Color.lerp(const Color(0xFFFFF4B8), Colors.white, pulse)!
            : Color.lerp(const Color(0xFF9CE7D5), Colors.white, pulse)!;
        final r = 7.0 + (i % 3) * 3.0 * pulse;
        final path = Path()
          ..moveTo(center.dx, center.dy - r)
          ..quadraticBezierTo(center.dx + 1.5, center.dy - 1.5, center.dx + r, center.dy)
          ..quadraticBezierTo(center.dx + 1.5, center.dy + 1.5, center.dx, center.dy + r)
          ..quadraticBezierTo(center.dx - 1.5, center.dy + 1.5, center.dx - r, center.dy)
          ..quadraticBezierTo(center.dx - 1.5, center.dy - 1.5, center.dx, center.dy - r);
        canvas.drawPath(path, Paint()..color = starColor);
      }
    } else {
      final petalColor = phase == DayPhase.day
          ? const Color(0xFFF6D6E2)
          : const Color(0xFFFFE5B8);
      for (var i = 0; i < 6; i++) {
        final py = ((t * 1.4 + i * 0.19) % 1.0) * size.height;
        final px = ((i * 0.17 + 0.08) * size.width) +
            math.sin(t * math.pi * 4 + i) * 18;
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(t * math.pi * 3 + i);
        canvas.drawOval(
          const Rect.fromLTWH(-6, -3, 12, 6),
          Paint()..color = petalColor,
        );
        canvas.restore();
      }
    }
  }

  void _drawCloud(
    Canvas canvas,
    Size size,
    double xFrac,
    double yFrac,
    double scale,
    Color fill,
    Color shadow,
  ) {
    final cx = size.width * xFrac;
    final cy = size.height * yFrac;
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(scale, scale);

    final sp = Paint()..color = shadow;
    final fp = Paint()..color = fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-65, 6, 130, 26), const Radius.circular(14)),
      sp,
    );
    canvas.drawCircle(const Offset(-28, 2), 22, fp);
    canvas.drawCircle(const Offset(4, -6), 28, fp);
    canvas.drawCircle(const Offset(36, 4), 20, fp);
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(-60, 0, 120, 26), const Radius.circular(14)),
      fp,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SkyElementsPainter old) =>
      old.t != t || old.phase != phase;
}

class RoomDiorama extends StatefulWidget {
  final DayPhase phase;
  final String caseId;
  final String skinId;
  final Map<int, String> equippedDecor;
  final bool showPins;
  final int? selectedSlot;
  final ValueChanged<int>? onSelectSlot;
  final VoidCallback? onTapCompanion;
  final bool zoomOnCompanion;

  const RoomDiorama({
    super.key,
    required this.phase,
    required this.caseId,
    required this.skinId,
    required this.equippedDecor,
    this.showPins = false,
    this.selectedSlot,
    this.onSelectSlot,
    this.onTapCompanion,
    this.zoomOnCompanion = false,
  });

  @override
  State<RoomDiorama> createState() => _RoomDioramaState();
}

class _RoomDioramaState extends State<RoomDiorama>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final math.Random _rng = math.Random();
  Duration _lastElapsed = Duration.zero;

  double _posX = 148.0;
  double _posY = 232.0;
  double _targetX = 148.0;
  double _targetY = 232.0;
  bool _isWalking = false;
  bool _facingLeft = false;
  double _pauseRemaining = 1.6;
  double _celebrateRemaining = 0.0;
  CapybaraPose _idlePose = CapybaraPose.idle;

  static const List<CapybaraPose> _idlePool = [
    CapybaraPose.idle,
    CapybaraPose.sweep,
    CapybaraPose.sip,
    CapybaraPose.stretch,
    CapybaraPose.wave,
  ];

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  void _onTick(Duration elapsed) {
    final dt = ((elapsed - _lastElapsed).inMicroseconds / 1000000.0).clamp(
      0.0,
      0.08,
    );
    _lastElapsed = elapsed;
    if (dt <= 0) return;

    if (widget.zoomOnCompanion) {
      if ((_posX - 150).abs() > 0.5 || (_posY - 232).abs() > 0.5) {
        setState(() {
          _posX += (150 - _posX) * (dt * 4).clamp(0.0, 1.0);
          _posY += (232 - _posY) * (dt * 4).clamp(0.0, 1.0);
          _isWalking = false;
        });
      }
      return;
    }

    if (_celebrateRemaining > 0) {
      setState(() {
        _celebrateRemaining = (_celebrateRemaining - dt).clamp(0.0, 5.0);
      });
      return;
    }

    if (_isWalking) {
      final dx = _targetX - _posX;
      final dy = _targetY - _posY;
      final dist = math.sqrt(dx * dx + dy * dy);
      const speed = 38.0;
      if (dist <= speed * dt + 1.0) {
        setState(() {
          _posX = _targetX;
          _posY = _targetY;
          _isWalking = false;
          _pauseRemaining = 2.4 + _rng.nextDouble() * 2.2;
          _idlePose = _idlePool[_rng.nextInt(_idlePool.length)];
        });
      } else {
        setState(() {
          _posX += (dx / dist) * speed * dt;
          _posY += (dy / dist) * speed * dt;
          if (dx.abs() > 1.5) {
            _facingLeft = dx < 0;
          }
        });
      }
    } else {
      _pauseRemaining -= dt;
      if (_pauseRemaining <= 0) {
        final nextY = 205.0 + _rng.nextDouble() * 56.0;
        final tDepth = (nextY - 196.0) / 78.0;
        final minX = 88.0 - tDepth * 14.0;
        final maxX = 208.0 + tDepth * 14.0;
        final nextX = minX + _rng.nextDouble() * (maxX - minX);
        setState(() {
          _targetX = nextX;
          _targetY = nextY;
          _isWalking = true;
          _facingLeft = _targetX < _posX;
        });
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  String _themeFor(int slot) {
    final id = widget.equippedDecor[slot];
    if (id == null) return '';
    final idx = id.indexOf('_');
    if (idx < 0) return 'oat';
    return id.substring(idx + 1);
  }

  static const Map<int, Offset> pinFractions = {
    1: Offset(0.19, 0.80),
    2: Offset(0.19, 0.62),
    3: Offset(0.37, 0.56),
    4: Offset(0.41, 0.44),
    5: Offset(0.50, 0.51),
    6: Offset(0.71, 0.56),
    7: Offset(0.73, 0.78),
    8: Offset(0.65, 0.69),
    9: Offset(0.28, 0.30),
    10: Offset(0.73, 0.30),
    11: Offset(0.17, 0.41),
    12: Offset(0.50, 0.32),
    13: Offset(0.16, 0.21),
  };

  @override
  Widget build(BuildContext context) {
    final nightTint = widget.phase == DayPhase.night
        ? const Color(0xFF3E457B)
        : (widget.phase == DayPhase.sunset ? const Color(0xFFE7958E) : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = math.min(constraints.maxWidth, constraints.maxHeight);
        final scale = boxSize / 300.0;
        final depthScale = 0.88 + ((_posY - 196.0) / 78.0) * 0.18;
        final charSize = boxSize * 0.25 * depthScale;
        final activePose = _celebrateRemaining > 0
            ? CapybaraPose.celebrate
            : (_isWalking ? CapybaraPose.walk : _idlePose);

        return Center(
          child: AnimatedScale(
            scale: widget.zoomOnCompanion ? 1.48 : 1.0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            alignment: const Alignment(0, 0.28),
            child: SizedBox(
              width: boxSize,
              height: boxSize * 1.04,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _RoomPainter(
                        phase: widget.phase,
                        caseId: widget.caseId,
                        themes: {
                          for (var s = 1; s <= 13; s++) s: _themeFor(s),
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    left: _posX * scale - charSize * 0.5,
                    top: _posY * scale - charSize * 0.91,
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _celebrateRemaining = 1.6;
                          _isWalking = false;
                        });
                        widget.onTapCompanion?.call();
                      },
                      child: CapybaraCharacter(
                        skinId: widget.skinId,
                        pose: activePose,
                        facingLeft: _facingLeft,
                        size: charSize,
                        nightTint: nightTint,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _FrontFurnitureOverlayPainter(
                          phase: widget.phase,
                          themes: {
                            1: _themeFor(1),
                            7: _themeFor(7),
                          },
                          companionY: _posY,
                        ),
                      ),
                    ),
                  ),
                  if (widget.showPins)
                    for (final entry in pinFractions.entries)
                      Positioned(
                        left: boxSize * entry.value.dx - 16,
                        top: boxSize * 1.04 * entry.value.dy - 16,
                        child: GestureDetector(
                          onTap: () => widget.onSelectSlot?.call(entry.key),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: widget.selectedSlot == entry.key
                                  ? KapiColors.matchaLight
                                  : KapiColors.creamPaper,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: KapiColors.inkEspresso,
                                width: 2.2,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x334A3428),
                                  offset: Offset(0, 2),
                                  blurRadius: 2,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${entry.key}',
                              style: const TextStyle(
                                color: KapiColors.inkEspresso,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ThemePalette {
  final Color primary;
  final Color secondary;
  final Color accent;
  const _ThemePalette(this.primary, this.secondary, this.accent);
}

_ThemePalette _themeColors(String key, DayPhase phase) {
  final base = switch (key) {
    'matcha' => const _ThemePalette(
        Color(0xFF9AC272),
        Color(0xFFD5E6B3),
        Color(0xFF648C42),
      ),
    'blueberry' => const _ThemePalette(
        Color(0xFF7B9CD6),
        Color(0xFFCADBF4),
        Color(0xFF4D6DA8),
      ),
    'yuzu' => const _ThemePalette(
        Color(0xFFF0B856),
        Color(0xFFFBE3AE),
        Color(0xFFC98626),
      ),
    'espresso' => const _ThemePalette(
        Color(0xFF735346),
        Color(0xFFA98879),
        Color(0xFF4B342B),
      ),
    _ => const _ThemePalette(
        Color(0xFFE7C79E),
        Color(0xFFF7ECD6),
        Color(0xFFBC8D5C),
      ),
  };
  if (phase == DayPhase.night) {
    return _ThemePalette(
      Color.lerp(base.primary, const Color(0xFF39406E), 0.42)!,
      Color.lerp(base.secondary, const Color(0xFF474E80), 0.45)!,
      Color.lerp(base.accent, const Color(0xFF2C3258), 0.42)!,
    );
  }
  if (phase == DayPhase.sunset) {
    return _ThemePalette(
      Color.lerp(base.primary, const Color(0xFFE69888), 0.2)!,
      Color.lerp(base.secondary, const Color(0xFFF8D0B2), 0.25)!,
      Color.lerp(base.accent, const Color(0xFFB56B5E), 0.2)!,
    );
  }
  return base;
}

class _RoomPainter extends CustomPainter {
  final DayPhase phase;
  final String caseId;
  final Map<int, String> themes;

  const _RoomPainter({
    required this.phase,
    required this.caseId,
    required this.themes,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 300.0;
    canvas.save();
    canvas.scale(s, s);

    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawCaseShell(
      canvas: canvas,
      caseId: caseId,
      phase: phase,
      outline: outline,
      thumbnail: false,
    );

    final roomTheme = _themeColors(themes[13] ?? 'oat', phase);
    final wallBack = roomTheme.secondary;
    final wallSide = Color.lerp(wallBack, Colors.black, 0.1)!;
    final floorColor = roomTheme.primary;
    final baseboardColor = roomTheme.accent;

    final leftWall = Path()
      ..moveTo(32, 50)
      ..lineTo(68, 62)
      ..lineTo(68, 196)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = wallSide);
    canvas.drawPath(leftWall, outline);

    final rightWall = Path()
      ..moveTo(268, 50)
      ..lineTo(232, 62)
      ..lineTo(232, 196)
      ..lineTo(268, 274)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = wallSide);
    canvas.drawPath(rightWall, outline);

    const backWall = Rect.fromLTWH(68, 62, 164, 134);
    canvas.drawRect(backWall, Paint()..color = wallBack);
    canvas.drawRect(backWall, outline);

    final floorPoly = Path()
      ..moveTo(68, 196)
      ..lineTo(232, 196)
      ..lineTo(268, 274)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(floorPoly, Paint()..color = floorColor);
    canvas.drawPath(floorPoly, outline);

    final plankPaint = Paint()
      ..color = Color.lerp(floorColor, baseboardColor, 0.35)!
      ..strokeWidth = 1.2;
    for (final yOff in [212.0, 232.0, 253.0]) {
      final frac = (yOff - 196.0) / 78.0;
      canvas.drawLine(
        Offset(68 - frac * 36, yOff),
        Offset(232 + frac * 36, yOff),
        plankPaint,
      );
    }

    canvas.drawRect(
      const Rect.fromLTWH(68, 189, 164, 7),
      Paint()..color = baseboardColor,
    );
    canvas.drawRect(const Rect.fromLTWH(68, 189, 164, 7), outline);

    final leftBase = Path()
      ..moveTo(32, 265)
      ..lineTo(68, 189)
      ..lineTo(68, 196)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(leftBase, Paint()..color = baseboardColor);
    canvas.drawPath(leftBase, outline);

    final rightBase = Path()
      ..moveTo(232, 189)
      ..lineTo(268, 265)
      ..lineTo(268, 274)
      ..lineTo(232, 196)
      ..close();
    canvas.drawPath(rightBase, Paint()..color = baseboardColor);
    canvas.drawPath(rightBase, outline);

    _drawWindow(canvas, outline, themes[12] ?? 'oat');

    if ((themes[9] ?? '').isNotEmpty) {
      _drawWallArt(canvas, outline, themes[9]!);
    }
    if ((themes[10] ?? '').isNotEmpty) {
      _drawCalendar(canvas, outline, themes[10]!);
    }
    if ((themes[11] ?? '').isNotEmpty) {
      _drawPinboard(canvas, outline, themes[11]!);
    }
    if ((themes[8] ?? '').isNotEmpty) {
      _drawRug(canvas, outline, themes[8]!);
    }
    if ((themes[5] ?? '').isNotEmpty) {
      _drawDesk(canvas, outline, themes[5]!);
    }
    if ((themes[4] ?? '').isNotEmpty) {
      _drawDeskGear(canvas, outline, themes[4]!);
    }
    if ((themes[3] ?? '').isNotEmpty) {
      _drawChair(canvas, outline, themes[3]!);
    }
    if ((themes[2] ?? '').isNotEmpty) {
      _drawSideShelf(canvas, outline, themes[2]!);
    }
    if ((themes[6] ?? '').isNotEmpty) {
      _drawSofa(canvas, outline, themes[6]!);
    }

    canvas.restore();
  }

  void _drawWindow(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final skyColor = switch (phase) {
      DayPhase.day => const Color(0xFF9ACCF1),
      DayPhase.sunset => const Color(0xFFEEA49B),
      DayPhase.night => const Color(0xFF2B356A),
    };
    const winRect = Rect.fromLTWH(102, 74, 96, 62);
    canvas.drawRect(winRect, Paint()..color = skyColor);
    canvas.drawOval(
      const Rect.fromLTWH(112, 110, 76, 22),
      Paint()
        ..color = phase == DayPhase.night
            ? const Color(0xFF3E4A84)
            : const Color(0xFFCDE6F7),
    );
    canvas.drawRect(winRect, outline);
    canvas.drawLine(const Offset(150, 74), const Offset(150, 136), outline);

    final curL = Path()
      ..moveTo(102, 74)
      ..lineTo(130, 74)
      ..quadraticBezierTo(120, 105, 128, 136)
      ..lineTo(102, 136)
      ..close();
    final curR = Path()
      ..moveTo(198, 74)
      ..lineTo(170, 74)
      ..quadraticBezierTo(180, 105, 172, 136)
      ..lineTo(198, 136)
      ..close();
    final cp = Paint()..color = tp.secondary;
    canvas.drawPath(curL, cp);
    canvas.drawPath(curL, outline);
    canvas.drawPath(curR, cp);
    canvas.drawPath(curR, outline);

    final sill = RRect.fromRectAndRadius(
      const Rect.fromLTWH(98, 135, 104, 6),
      const Radius.circular(2),
    );
    canvas.drawRRect(sill, Paint()..color = tp.primary);
    canvas.drawRRect(sill, outline);
  }

  void _drawWallArt(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    const r = Rect.fromLTWH(74, 80, 22, 28);
    canvas.drawRect(r, Paint()..color = tp.secondary);
    canvas.drawRect(r, outline);
    canvas.drawCircle(const Offset(85, 94), 6, Paint()..color = tp.primary);
    canvas.drawCircle(const Offset(85, 94), 6, outline);
    canvas.drawRect(
      const Rect.fromLTWH(82, 77, 6, 5),
      Paint()..color = KapiColors.coralMain,
    );
  }

  void _drawCalendar(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    const r = Rect.fromLTWH(205, 82, 22, 28);
    canvas.drawRect(r, Paint()..color = KapiColors.creamPaper);
    canvas.drawRect(
      const Rect.fromLTWH(205, 82, 22, 9),
      Paint()..color = tp.primary,
    );
    canvas.drawRect(r, outline);
    for (final dotX in [210.0, 216.0, 222.0]) {
      canvas.drawCircle(
        Offset(dotX, 98),
        1.5,
        Paint()..color = KapiColors.inkCocoa,
      );
      canvas.drawCircle(
        Offset(dotX, 104),
        1.5,
        Paint()..color = KapiColors.inkCocoa,
      );
    }
  }

  void _drawPinboard(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final board = Path()
      ..moveTo(41, 96)
      ..lineTo(62, 106)
      ..lineTo(62, 152)
      ..lineTo(41, 144)
      ..close();
    canvas.drawPath(board, Paint()..color = tp.primary);
    canvas.drawPath(board, outline);
    final note = Path()
      ..moveTo(46, 112)
      ..lineTo(57, 117)
      ..lineTo(57, 132)
      ..lineTo(46, 127)
      ..close();
    canvas.drawPath(note, Paint()..color = KapiColors.yuzuGold);
    canvas.drawPath(note, outline);
  }

  void _drawRug(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final rug = Path()
      ..moveTo(154, 203)
      ..lineTo(234, 203)
      ..lineTo(250, 238)
      ..lineTo(144, 238)
      ..close();
    canvas.drawPath(rug, Paint()..color = tp.secondary);
    canvas.drawPath(rug, outline);
    final inner = Path()
      ..moveTo(162, 208)
      ..lineTo(228, 208)
      ..lineTo(240, 233)
      ..lineTo(154, 233)
      ..close();
    canvas.drawPath(
      inner,
      Paint()
        ..color = tp.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  void _drawDesk(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawOval(
      const Rect.fromLTWH(76, 196, 86, 10),
      Paint()..color = const Color(0x284A3428),
    );
    canvas.drawRect(
      const Rect.fromLTWH(80, 172, 8, 28),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(80, 172, 8, 28), outline);
    canvas.drawRect(
      const Rect.fromLTWH(150, 172, 8, 28),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(150, 172, 8, 28), outline);
    final deskTop = RRect.fromRectAndRadius(
      const Rect.fromLTWH(74, 158, 92, 15),
      const Radius.circular(3),
    );
    canvas.drawRRect(deskTop, Paint()..color = tp.primary);
    canvas.drawRRect(deskTop, outline);
  }

  void _drawDeskGear(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawRect(
      const Rect.fromLTWH(116, 153, 14, 5),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(116, 153, 14, 5), outline);

    final monitor = RRect.fromRectAndRadius(
      const Rect.fromLTWH(101, 126, 44, 28),
      const Radius.circular(4),
    );
    canvas.drawRRect(monitor, Paint()..color = tp.accent);
    canvas.drawRRect(monitor, outline);
    canvas.drawRect(
      const Rect.fromLTWH(105, 130, 36, 20),
      Paint()..color = tp.secondary,
    );

    canvas.drawRect(
      const Rect.fromLTWH(108, 161, 30, 6),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawRect(const Rect.fromLTWH(108, 161, 30, 6), outline);

    canvas.drawRect(
      const Rect.fromLTWH(83, 154, 12, 4),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(83, 154, 12, 4), outline);
    canvas.drawLine(const Offset(89, 154), const Offset(87, 144), outline);
    canvas.drawCircle(
      const Offset(90, 142),
      7,
      Paint()..color = tp.primary,
    );
    canvas.drawCircle(const Offset(90, 142), 7, outline);
  }

  void _drawChair(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawOval(
      const Rect.fromLTWH(102, 209, 26, 8),
      Paint()..color = const Color(0x284A3428),
    );
    canvas.drawLine(const Offset(115, 198), const Offset(115, 212), outline);
    canvas.drawLine(const Offset(104, 212), const Offset(126, 212), outline);
    final seat = RRect.fromRectAndRadius(
      const Rect.fromLTWH(101, 192, 28, 7),
      const Radius.circular(3),
    );
    canvas.drawRRect(seat, Paint()..color = tp.accent);
    canvas.drawRRect(seat, outline);
    final back = RRect.fromRectAndRadius(
      const Rect.fromLTWH(103, 170, 24, 22),
      const Radius.circular(7),
    );
    canvas.drawRRect(back, Paint()..color = tp.primary);
    canvas.drawRRect(back, outline);
  }

  void _drawSideShelf(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawOval(
      const Rect.fromLTWH(40, 228, 36, 11),
      Paint()..color = const Color(0x284A3428),
    );
    final cab = Path()
      ..moveTo(41, 186)
      ..lineTo(72, 168)
      ..lineTo(72, 216)
      ..lineTo(41, 236)
      ..close();
    canvas.drawPath(cab, Paint()..color = tp.primary);
    canvas.drawPath(cab, outline);
    final topFace = Path()
      ..moveTo(41, 186)
      ..lineTo(54, 174)
      ..lineTo(72, 168)
      ..lineTo(59, 180)
      ..close();
    canvas.drawPath(topFace, Paint()..color = tp.secondary);
    canvas.drawPath(topFace, outline);

    canvas.drawRect(
      const Rect.fromLTWH(49, 165, 9, 15),
      Paint()..color = tp.secondary,
    );
    canvas.drawRect(const Rect.fromLTWH(49, 165, 9, 15), outline);
    canvas.drawRect(
      const Rect.fromLTWH(58, 162, 8, 16),
      Paint()..color = KapiColors.matchaLight,
    );
    canvas.drawRect(const Rect.fromLTWH(58, 162, 8, 16), outline);
  }

  void _drawSofa(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawOval(
      const Rect.fromLTWH(170, 210, 72, 12),
      Paint()..color = const Color(0x284A3428),
    );
    final back = RRect.fromRectAndRadius(
      const Rect.fromLTWH(176, 156, 60, 34),
      const Radius.circular(14),
    );
    canvas.drawRRect(back, Paint()..color = tp.primary);
    canvas.drawRRect(back, outline);
    final seat = RRect.fromRectAndRadius(
      const Rect.fromLTWH(172, 178, 68, 28),
      const Radius.circular(10),
    );
    canvas.drawRRect(seat, Paint()..color = tp.secondary);
    canvas.drawRRect(seat, outline);
    canvas.drawRect(
      const Rect.fromLTWH(180, 206, 7, 8),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(180, 206, 7, 8), outline);
    canvas.drawRect(
      const Rect.fromLTWH(225, 206, 7, 8),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(225, 206, 7, 8), outline);
    canvas.drawCircle(
      const Offset(214, 178),
      8,
      Paint()..color = KapiColors.yuzuGold,
    );
    canvas.drawCircle(const Offset(214, 178), 8, outline);
  }

  @override
  bool shouldRepaint(covariant _RoomPainter old) {
    return old.phase != phase || old.caseId != caseId || old.themes != themes;
  }
}

class _FrontFurnitureOverlayPainter extends CustomPainter {
  final DayPhase phase;
  final Map<int, String> themes;
  final double companionY;

  const _FrontFurnitureOverlayPainter({
    required this.phase,
    required this.themes,
    required this.companionY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 300.0;
    canvas.save();
    canvas.scale(s, s);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if ((themes[1] ?? '').isNotEmpty) {
      _drawPlant(canvas, outline, themes[1]!);
    }
    if ((themes[7] ?? '').isNotEmpty) {
      _drawTeaTable(canvas, outline, themes[7]!);
    }
    canvas.restore();
  }

  void _drawPlant(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawOval(
      const Rect.fromLTWH(42, 260, 30, 9),
      Paint()..color = const Color(0x304A3428),
    );
    final pot = RRect.fromRectAndRadius(
      const Rect.fromLTWH(45, 240, 24, 24),
      const Radius.circular(8),
    );
    canvas.drawRRect(pot, Paint()..color = tp.secondary);
    canvas.drawRRect(pot, outline);
    final leafColor = Color.lerp(
      const Color(0xFF7FA858),
      tp.accent,
      0.22,
    )!;
    for (final leafPt in [
      const Offset(49, 232),
      const Offset(57, 224),
      const Offset(65, 232),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: leafPt, width: 14, height: 18),
        Paint()..color = leafColor,
      );
      canvas.drawOval(
        Rect.fromCenter(center: leafPt, width: 14, height: 18),
        outline,
      );
    }
  }

  void _drawTeaTable(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    canvas.drawOval(
      const Rect.fromLTWH(180, 260, 72, 10),
      Paint()..color = const Color(0x304A3428),
    );
    canvas.drawRect(
      const Rect.fromLTWH(190, 248, 6, 16),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(190, 248, 6, 16), outline);
    canvas.drawRect(
      const Rect.fromLTWH(236, 248, 6, 16),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(236, 248, 6, 16), outline);
    final top = RRect.fromRectAndRadius(
      const Rect.fromLTWH(182, 236, 68, 13),
      const Radius.circular(4),
    );
    canvas.drawRRect(top, Paint()..color = tp.primary);
    canvas.drawRRect(top, outline);
    canvas.drawRect(
      const Rect.fromLTWH(198, 226, 10, 10),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawRect(const Rect.fromLTWH(198, 226, 10, 10), outline);
    canvas.drawRect(
      const Rect.fromLTWH(228, 230, 8, 6),
      Paint()..color = tp.accent,
    );
    canvas.drawRect(const Rect.fromLTWH(228, 230, 8, 6), outline);
    canvas.drawOval(
      const Rect.fromLTWH(222, 217, 20, 14),
      Paint()..color = KapiColors.coralMain,
    );
    canvas.drawOval(const Rect.fromLTWH(222, 217, 20, 14), outline);
  }

  @override
  bool shouldRepaint(covariant _FrontFurnitureOverlayPainter old) {
    return old.phase != phase ||
        old.themes != themes ||
        old.companionY != companionY;
  }
}

class DecorItemThumbnail extends StatelessWidget {
  final int slot;
  final String themeKey;
  final double size;

  const DecorItemThumbnail({
    super.key,
    required this.slot,
    required this.themeKey,
    this.size = 58,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _DecorThumbPainter(slot: slot, themeKey: themeKey),
    );
  }
}

class _DecorThumbPainter extends CustomPainter {
  final int slot;
  final String themeKey;

  const _DecorThumbPainter({required this.slot, required this.themeKey});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64.0;
    canvas.save();
    canvas.scale(s, s);
    final tp = _themeColors(themeKey, DayPhase.day);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (slot) {
      case 1:
        final pot = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 34, 24, 22),
          const Radius.circular(8),
        );
        canvas.drawRRect(pot, Paint()..color = tp.secondary);
        canvas.drawRRect(pot, outline);
        final leafC = Color.lerp(const Color(0xFF7FA858), tp.accent, 0.2)!;
        for (final pt in [
          const Offset(24, 26),
          const Offset(32, 18),
          const Offset(40, 26),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: pt, width: 14, height: 18),
            Paint()..color = leafC,
          );
          canvas.drawOval(
            Rect.fromCenter(center: pt, width: 14, height: 18),
            outline,
          );
        }
        break;
      case 2:
        final cab = RRect.fromRectAndRadius(
          const Rect.fromLTWH(12, 24, 40, 30),
          const Radius.circular(5),
        );
        canvas.drawRRect(cab, Paint()..color = tp.primary);
        canvas.drawRRect(cab, outline);
        canvas.drawRect(
          const Rect.fromLTWH(18, 12, 10, 12),
          Paint()..color = tp.secondary,
        );
        canvas.drawRect(const Rect.fromLTWH(18, 12, 10, 12), outline);
        canvas.drawRect(
          const Rect.fromLTWH(28, 10, 9, 14),
          Paint()..color = KapiColors.matchaLight,
        );
        canvas.drawRect(const Rect.fromLTWH(28, 10, 9, 14), outline);
        break;
      case 3:
        canvas.drawLine(const Offset(32, 40), const Offset(32, 54), outline);
        canvas.drawLine(const Offset(20, 54), const Offset(44, 54), outline);
        final seat = RRect.fromRectAndRadius(
          const Rect.fromLTWH(18, 36, 28, 7),
          const Radius.circular(3),
        );
        canvas.drawRRect(seat, Paint()..color = tp.accent);
        canvas.drawRRect(seat, outline);
        final back = RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 14, 24, 22),
          const Radius.circular(7),
        );
        canvas.drawRRect(back, Paint()..color = tp.primary);
        canvas.drawRRect(back, outline);
        break;
      case 4:
        final mon = RRect.fromRectAndRadius(
          const Rect.fromLTWH(14, 14, 36, 24),
          const Radius.circular(4),
        );
        canvas.drawRRect(mon, Paint()..color = tp.accent);
        canvas.drawRRect(mon, outline);
        canvas.drawRect(
          const Rect.fromLTWH(18, 18, 28, 16),
          Paint()..color = tp.secondary,
        );
        canvas.drawLine(const Offset(32, 38), const Offset(32, 44), outline);
        canvas.drawRect(
          const Rect.fromLTWH(16, 46, 32, 7),
          Paint()..color = KapiColors.creamPaper,
        );
        canvas.drawRect(const Rect.fromLTWH(16, 46, 32, 7), outline);
        break;
      case 5:
        canvas.drawRect(
          const Rect.fromLTWH(14, 30, 8, 22),
          Paint()..color = tp.accent,
        );
        canvas.drawRect(const Rect.fromLTWH(14, 30, 8, 22), outline);
        canvas.drawRect(
          const Rect.fromLTWH(42, 30, 8, 22),
          Paint()..color = tp.accent,
        );
        canvas.drawRect(const Rect.fromLTWH(42, 30, 8, 22), outline);
        final top = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 20, 44, 12),
          const Radius.circular(4),
        );
        canvas.drawRRect(top, Paint()..color = tp.primary);
        canvas.drawRRect(top, outline);
        break;
      case 6:
        final sofaBack = RRect.fromRectAndRadius(
          const Rect.fromLTWH(12, 16, 40, 22),
          const Radius.circular(10),
        );
        canvas.drawRRect(sofaBack, Paint()..color = tp.primary);
        canvas.drawRRect(sofaBack, outline);
        final sofaSeat = RRect.fromRectAndRadius(
          const Rect.fromLTWH(8, 30, 48, 18),
          const Radius.circular(8),
        );
        canvas.drawRRect(sofaSeat, Paint()..color = tp.secondary);
        canvas.drawRRect(sofaSeat, outline);
        canvas.drawCircle(
          const Offset(38, 30),
          6,
          Paint()..color = KapiColors.yuzuGold,
        );
        canvas.drawCircle(const Offset(38, 30), 6, outline);
        break;
      case 7:
        canvas.drawRect(
          const Rect.fromLTWH(16, 38, 6, 16),
          Paint()..color = tp.accent,
        );
        canvas.drawRect(const Rect.fromLTWH(16, 38, 6, 16), outline);
        canvas.drawRect(
          const Rect.fromLTWH(42, 38, 6, 16),
          Paint()..color = tp.accent,
        );
        canvas.drawRect(const Rect.fromLTWH(42, 38, 6, 16), outline);
        final tt = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 30, 44, 10),
          const Radius.circular(4),
        );
        canvas.drawRRect(tt, Paint()..color = tp.primary);
        canvas.drawRRect(tt, outline);
        canvas.drawOval(
          const Rect.fromLTWH(34, 16, 16, 12),
          Paint()..color = KapiColors.coralMain,
        );
        canvas.drawOval(const Rect.fromLTWH(34, 16, 16, 12), outline);
        canvas.drawRect(
          const Rect.fromLTWH(16, 22, 9, 8),
          Paint()..color = KapiColors.creamPaper,
        );
        canvas.drawRect(const Rect.fromLTWH(16, 22, 9, 8), outline);
        break;
      case 8:
        final rug = Path()
          ..moveTo(14, 22)
          ..lineTo(50, 22)
          ..lineTo(56, 46)
          ..lineTo(8, 46)
          ..close();
        canvas.drawPath(rug, Paint()..color = tp.secondary);
        canvas.drawPath(rug, outline);
        final ring = Path()
          ..moveTo(20, 27)
          ..lineTo(44, 27)
          ..lineTo(48, 41)
          ..lineTo(16, 41)
          ..close();
        canvas.drawPath(
          ring,
          Paint()
            ..color = tp.primary
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4,
        );
        break;
      case 9:
        const art = Rect.fromLTWH(16, 12, 32, 40);
        canvas.drawRect(art, Paint()..color = tp.secondary);
        canvas.drawRect(art, outline);
        canvas.drawCircle(
          const Offset(32, 32),
          9,
          Paint()..color = tp.primary,
        );
        canvas.drawCircle(const Offset(32, 32), 9, outline);
        break;
      case 10:
        const cal = Rect.fromLTWH(16, 12, 32, 40);
        canvas.drawRect(cal, Paint()..color = KapiColors.creamPaper);
        canvas.drawRect(
          const Rect.fromLTWH(16, 12, 32, 12),
          Paint()..color = tp.primary,
        );
        canvas.drawRect(cal, outline);
        for (final gx in [24.0, 32.0, 40.0]) {
          canvas.drawCircle(Offset(gx, 32), 2, Paint()..color = KapiColors.inkCocoa);
          canvas.drawCircle(Offset(gx, 42), 2, Paint()..color = KapiColors.inkCocoa);
        }
        break;
      case 11:
        final pin = RRect.fromRectAndRadius(
          const Rect.fromLTWH(10, 14, 44, 36),
          const Radius.circular(5),
        );
        canvas.drawRRect(pin, Paint()..color = tp.primary);
        canvas.drawRRect(pin, outline);
        canvas.drawRect(
          const Rect.fromLTWH(17, 22, 13, 15),
          Paint()..color = KapiColors.yuzuGold,
        );
        canvas.drawRect(const Rect.fromLTWH(17, 22, 13, 15), outline);
        canvas.drawRect(
          const Rect.fromLTWH(34, 24, 12, 12),
          Paint()..color = tp.secondary,
        );
        canvas.drawRect(const Rect.fromLTWH(34, 24, 12, 12), outline);
        break;
      case 12:
        const w = Rect.fromLTWH(10, 14, 44, 36);
        canvas.drawRect(w, Paint()..color = const Color(0xFF9ACCF1));
        canvas.drawRect(w, outline);
        canvas.drawLine(const Offset(32, 14), const Offset(32, 50), outline);
        final cl = Path()
          ..moveTo(10, 14)
          ..lineTo(24, 14)
          ..quadraticBezierTo(18, 32, 22, 50)
          ..lineTo(10, 50)
          ..close();
        final cr = Path()
          ..moveTo(54, 14)
          ..lineTo(40, 14)
          ..quadraticBezierTo(46, 32, 42, 50)
          ..lineTo(54, 50)
          ..close();
        canvas.drawPath(cl, Paint()..color = tp.secondary);
        canvas.drawPath(cl, outline);
        canvas.drawPath(cr, Paint()..color = tp.secondary);
        canvas.drawPath(cr, outline);
        break;
      default:
        const back = Rect.fromLTWH(16, 12, 32, 24);
        canvas.drawRect(back, Paint()..color = tp.secondary);
        canvas.drawRect(back, outline);
        final fl = Path()
          ..moveTo(16, 36)
          ..lineTo(48, 36)
          ..lineTo(56, 54)
          ..lineTo(8, 54)
          ..close();
        canvas.drawPath(fl, Paint()..color = tp.primary);
        canvas.drawPath(fl, outline);
        canvas.drawRect(
          const Rect.fromLTWH(24, 17, 16, 12),
          Paint()..color = Colors.white,
        );
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DecorThumbPainter old) =>
      old.slot != slot || old.themeKey != themeKey;
}

class CaseStyleThumbnail extends StatelessWidget {
  final String caseId;
  final double size;

  const CaseStyleThumbnail({
    super.key,
    required this.caseId,
    this.size = 58,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _CaseThumbPainter(caseId: caseId),
    );
  }
}

class _CaseThumbPainter extends CustomPainter {
  final String caseId;

  const _CaseThumbPainter({required this.caseId});

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 316.0;
    canvas.save();
    canvas.scale(s, s);
    canvas.translate(8, 2);
    final outline = Paint()
      ..color = KapiColors.inkEspresso
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawCaseShell(
      canvas: canvas,
      caseId: caseId,
      phase: DayPhase.day,
      outline: outline,
      thumbnail: true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CaseThumbPainter old) => old.caseId != caseId;
}

void _drawCaseShell({
  required Canvas canvas,
  required String caseId,
  required DayPhase phase,
  required Paint outline,
  required bool thumbnail,
}) {
  Color tintNight(Color c) {
    if (phase == DayPhase.night) {
      return Color.lerp(c, const Color(0xFF2C3258), 0.36)!;
    }
    if (phase == DayPhase.sunset) {
      return Color.lerp(c, const Color(0xFFE69888), 0.16)!;
    }
    return c;
  }

  final casePal = switch (caseId) {
    'matcha_moss' => _themeColors('matcha', phase),
    'espresso_walnut' => _themeColors('espresso', phase),
    'yuzu_arcade' => _themeColors('yuzu', phase),
    _ => _themeColors('oat', phase),
  };

  final outerWood = switch (caseId) {
    'sakura_blush' => tintNight(const Color(0xFFE7B6BA)),
    'kapi_cottage' => tintNight(const Color(0xFFDDAE7A)),
    _ => casePal.primary,
  };
  final outerRoof = Color.lerp(outerWood, Colors.white, 0.2)!;
  final trimAccent = caseId == 'sakura_blush'
      ? tintNight(const Color(0xFFD57B88))
      : casePal.accent;

  if (caseId == 'matcha_moss') {
    for (final fx in [32.0, 240.0]) {
      final leg = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, 282, 28, 16),
        const Radius.circular(4),
      );
      canvas.drawRRect(leg, Paint()..color = trimAccent);
      canvas.drawRRect(leg, outline);
    }
    canvas.drawRect(
      const Rect.fromLTWH(60, 288, 180, 6),
      Paint()..color = trimAccent,
    );
    canvas.drawRect(const Rect.fromLTWH(60, 288, 180, 6), outline);

    final gableGlass = Path()
      ..moveTo(22, 42)
      ..lineTo(150, 4)
      ..lineTo(278, 42)
      ..close();
    canvas.drawPath(gableGlass, Paint()..color = tintNight(const Color(0xFFD4EDF4)));
    canvas.drawPath(gableGlass, outline);
    canvas.drawLine(const Offset(150, 4), const Offset(150, 42), outline);
    canvas.drawLine(const Offset(86, 23), const Offset(86, 42), outline);
    canvas.drawLine(const Offset(214, 23), const Offset(214, 42), outline);

    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 40, 260, 246),
      const Radius.circular(6),
    );
    canvas.drawRRect(frame, Paint()..color = outerWood);
    canvas.drawRRect(frame, outline);

    final leafColor = tintNight(const Color(0xFF6B9C47));
    for (final pos in [
      const Offset(42, 42),
      const Offset(58, 36),
      const Offset(75, 42),
      const Offset(28, 56),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: 15, height: 11),
        Paint()..color = leafColor,
      );
      canvas.drawOval(
        Rect.fromCenter(center: pos, width: 15, height: 11),
        outline,
      );
    }
  } else if (caseId == 'sakura_blush') {
    for (final fx in [34.0, 238.0]) {
      final bun = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, 282, 28, 14),
        const Radius.circular(9),
      );
      canvas.drawRRect(bun, Paint()..color = trimAccent);
      canvas.drawRRect(bun, outline);
    }

    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 40, 260, 246),
      const Radius.circular(8),
    );
    canvas.drawRRect(frame, Paint()..color = outerWood);
    canvas.drawRRect(frame, outline);

    final stripeCream = tintNight(const Color(0xFFFFF8EE));
    final stripePink = tintNight(const Color(0xFFEE8998));
    for (var i = 0; i < 6; i++) {
      final x0 = 20.0 + i * (260.0 / 6.0);
      final x1 = x0 + (260.0 / 6.0);
      final topX0 = 38.0 + i * (224.0 / 6.0);
      final topX1 = topX0 + (224.0 / 6.0);
      final stripeColor = i.isEven ? stripePink : stripeCream;
      final panel = Path()
        ..moveTo(topX0, 14)
        ..lineTo(topX1, 14)
        ..lineTo(x1, 41)
        ..lineTo(x0, 41)
        ..close();
      canvas.drawPath(panel, Paint()..color = stripeColor);
      canvas.drawPath(panel, outline);

      final scallop = Rect.fromLTWH(x0, 35, 260.0 / 6.0, 14);
      canvas.drawArc(scallop, 0, math.pi, true, Paint()..color = stripeColor);
      canvas.drawArc(scallop, 0, math.pi, false, outline);
    }
    canvas.drawCircle(const Offset(150, 24), 7, Paint()..color = stripeCream);
    canvas.drawCircle(const Offset(150, 24), 7, outline);
    canvas.drawCircle(const Offset(150, 24), 3, Paint()..color = KapiColors.yuzuGold);
  } else if (caseId == 'espresso_walnut') {
    final leftLeg = Path()
      ..moveTo(46, 294)
      ..lineTo(60, 294)
      ..lineTo(50, 310)
      ..lineTo(38, 310)
      ..close();
    final rightLeg = Path()
      ..moveTo(240, 294)
      ..lineTo(254, 294)
      ..lineTo(262, 310)
      ..lineTo(250, 310)
      ..close();
    canvas.drawPath(leftLeg, Paint()..color = trimAccent);
    canvas.drawPath(leftLeg, outline);
    canvas.drawPath(rightLeg, Paint()..color = trimAccent);
    canvas.drawPath(rightLeg, outline);

    final marquee = RRect.fromRectAndCorners(
      const Rect.fromLTWH(88, 12, 124, 30),
      topLeft: const Radius.circular(18),
      topRight: const Radius.circular(18),
    );
    canvas.drawRRect(marquee, Paint()..color = outerWood);
    canvas.drawRRect(marquee, outline);
    final dialWin = RRect.fromRectAndRadius(
      const Rect.fromLTWH(102, 20, 96, 15),
      const Radius.circular(6),
    );
    canvas.drawRRect(dialWin, Paint()..color = tintNight(const Color(0xFFFFF2D6)));
    canvas.drawRRect(dialWin, outline);
    canvas.drawLine(
      const Offset(138, 22),
      const Offset(138, 33),
      Paint()
        ..color = KapiColors.coralMain
        ..strokeWidth = thumbnail ? 7.0 : 2.2,
    );

    final cabinet = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 40, 260, 256),
      const Radius.circular(16),
    );
    canvas.drawRRect(cabinet, Paint()..color = outerWood);
    canvas.drawRRect(cabinet, outline);

    for (var s = 0; s < 5; s++) {
      final sx = 44.0 + s * 14.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(sx, 279, 6, 11),
          const Radius.circular(3),
        ),
        Paint()..color = tintNight(const Color(0xFF3E2921)),
      );
    }
    for (final kx in [222.0, 252.0]) {
      canvas.drawCircle(Offset(kx, 285), 6.5, Paint()..color = KapiColors.yuzuGold);
      canvas.drawCircle(Offset(kx, 285), 6.5, outline);
    }
  } else if (caseId == 'yuzu_arcade') {
    for (final fx in [36.0, 236.0]) {
      final pad = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, 294, 28, 12),
        const Radius.circular(5),
      );
      canvas.drawRRect(pad, Paint()..color = const Color(0xFF4A3428));
      canvas.drawRRect(pad, outline);
    }

    canvas.drawLine(const Offset(144, 24), const Offset(112, 6), outline);
    canvas.drawLine(const Offset(156, 24), const Offset(188, 6), outline);
    canvas.drawCircle(const Offset(112, 6), 5, Paint()..color = KapiColors.coralMain);
    canvas.drawCircle(const Offset(112, 6), 5, outline);
    canvas.drawCircle(const Offset(188, 6), 5, Paint()..color = KapiColors.coralMain);
    canvas.drawCircle(const Offset(188, 6), 5, outline);

    final bump = RRect.fromRectAndCorners(
      const Rect.fromLTWH(96, 20, 108, 22),
      topLeft: const Radius.circular(12),
      topRight: const Radius.circular(12),
    );
    canvas.drawRRect(bump, Paint()..color = trimAccent);
    canvas.drawRRect(bump, outline);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(120, 26, 60, 8),
        const Radius.circular(4),
      ),
      Paint()..color = tintNight(const Color(0xFFFFF4DC)),
    );

    final console = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 40, 260, 256),
      const Radius.circular(18),
    );
    canvas.drawRRect(console, Paint()..color = outerWood);
    canvas.drawRRect(console, outline);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(44, 282, 22, 7),
        const Radius.circular(2),
      ),
      Paint()..color = KapiColors.inkEspresso,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(51.5, 275, 7, 21),
        const Radius.circular(2),
      ),
      Paint()..color = KapiColors.inkEspresso,
    );
    canvas.drawCircle(const Offset(224, 287), 6.5, Paint()..color = KapiColors.coralMain);
    canvas.drawCircle(const Offset(224, 287), 6.5, outline);
    canvas.drawCircle(const Offset(246, 282), 6.5, Paint()..color = KapiColors.matchaMain);
    canvas.drawCircle(const Offset(246, 282), 6.5, outline);
  } else if (caseId == 'kapi_cottage') {
    for (final fx in [36.0, 232.0]) {
      final paw = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, 282, 32, 15),
        const Radius.circular(8),
      );
      canvas.drawRRect(paw, Paint()..color = trimAccent);
      canvas.drawRRect(paw, outline);
    }

    for (final ex in [52.0, 248.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ex, 28), width: 34, height: 34),
        Paint()..color = outerWood,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ex, 28), width: 34, height: 34),
        outline,
      );
      canvas.drawOval(
        Rect.fromCenter(center: Offset(ex, 29), width: 17, height: 17),
        Paint()..color = tintNight(const Color(0xFFF2A49C)),
      );
    }

    canvas.drawLine(const Offset(150, 28), const Offset(150, 12), outline);
    final leafL = Path()
      ..moveTo(150, 15)
      ..quadraticBezierTo(132, 4, 134, 18)
      ..quadraticBezierTo(143, 21, 150, 15);
    final leafR = Path()
      ..moveTo(150, 15)
      ..quadraticBezierTo(168, 4, 166, 18)
      ..quadraticBezierTo(157, 21, 150, 15);
    canvas.drawPath(leafL, Paint()..color = KapiColors.matchaMain);
    canvas.drawPath(leafL, outline);
    canvas.drawPath(leafR, Paint()..color = KapiColors.matchaMain);
    canvas.drawPath(leafR, outline);

    final dome = RRect.fromRectAndCorners(
      const Rect.fromLTWH(20, 26, 260, 260),
      topLeft: const Radius.circular(36),
      topRight: const Radius.circular(36),
      bottomLeft: const Radius.circular(14),
      bottomRight: const Radius.circular(14),
    );
    canvas.drawRRect(dome, Paint()..color = outerWood);
    canvas.drawRRect(dome, outline);
  } else {
    for (final fx in [34.0, 238.0]) {
      final foot = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, 282, 28, 12),
        const Radius.circular(5),
      );
      canvas.drawRRect(foot, Paint()..color = trimAccent);
      canvas.drawRRect(foot, outline);
    }

    final roof = Path()
      ..moveTo(46, 16)
      ..lineTo(254, 16)
      ..lineTo(280, 42)
      ..lineTo(20, 42)
      ..close();
    canvas.drawPath(roof, Paint()..color = outerRoof);
    canvas.drawPath(roof, outline);

    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 40, 260, 246),
      const Radius.circular(6),
    );
    canvas.drawRRect(frame, Paint()..color = outerWood);
    canvas.drawRRect(frame, outline);
  }

  if (thumbnail) {
    final leftWall = Path()
      ..moveTo(32, 50)
      ..lineTo(68, 62)
      ..lineTo(68, 196)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = const Color(0xFFE7DFCF));
    canvas.drawPath(leftWall, outline);

    final rightWall = Path()
      ..moveTo(268, 50)
      ..lineTo(232, 62)
      ..lineTo(232, 196)
      ..lineTo(268, 274)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = const Color(0xFFE7DFCF));
    canvas.drawPath(rightWall, outline);

    const backWall = Rect.fromLTWH(68, 62, 164, 134);
    canvas.drawRect(backWall, Paint()..color = KapiColors.creamPaper);
    canvas.drawRect(backWall, outline);

    const miniWin = Rect.fromLTWH(106, 82, 88, 56);
    canvas.drawRect(miniWin, Paint()..color = const Color(0xFF9ACCF1));
    canvas.drawRect(miniWin, outline);

    final floorPoly = Path()
      ..moveTo(68, 196)
      ..lineTo(232, 196)
      ..lineTo(268, 274)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(floorPoly, Paint()..color = const Color(0xFFE9CFA7));
    canvas.drawPath(floorPoly, outline);
  }
}
