import 'dart:math' as math;
import 'package:flutter/material.dart';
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
  late final AnimationController _roamCtrl;
  int _poseTick = 0;

  @override
  void initState() {
    super.initState();
    _roamCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _roamCtrl.dispose();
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
    1: Offset(0.16, 0.84),
    2: Offset(0.20, 0.64),
    3: Offset(0.38, 0.59),
    4: Offset(0.41, 0.45),
    5: Offset(0.51, 0.52),
    6: Offset(0.75, 0.58),
    7: Offset(0.76, 0.83),
    8: Offset(0.68, 0.72),
    9: Offset(0.27, 0.30),
    10: Offset(0.83, 0.36),
    11: Offset(0.16, 0.46),
    12: Offset(0.55, 0.31),
    13: Offset(0.14, 0.19),
  };

  @override
  Widget build(BuildContext context) {
    final nightTint = widget.phase == DayPhase.night
        ? const Color(0xFF3E457B)
        : (widget.phase == DayPhase.sunset ? const Color(0xFFE7958E) : null);

    return LayoutBuilder(
      builder: (context, constraints) {
        final boxSize = math.min(constraints.maxWidth, constraints.maxHeight);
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
                  AnimatedBuilder(
                    animation: _roamCtrl,
                    builder: (_, __) {
                      final xBias = widget.zoomOnCompanion
                          ? 0.0
                          : math.sin(_roamCtrl.value * math.pi) * 0.24 - 0.08;
                      final pose = _poseTick % 5 == 4
                          ? CapybaraPose.sweep
                          : (_poseTick % 3 == 2
                              ? CapybaraPose.wave
                              : CapybaraPose.idle);
                      return Align(
                        alignment: Alignment(xBias, 0.42),
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _poseTick++);
                            widget.onTapCompanion?.call();
                          },
                          child: CapybaraCharacter(
                            skinId: widget.skinId,
                            pose: pose,
                            size: boxSize * 0.29,
                            nightTint: nightTint,
                          ),
                        ),
                      );
                    },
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
    'matcha' => const _ThemePalette(Color(0xFF9AC272), Color(0xFFD5E6B3), Color(0xFF648C42)),
    'blueberry' => const _ThemePalette(Color(0xFF7B9CD6), Color(0xFFCADBF4), Color(0xFF4D6DA8)),
    'yuzu' => const _ThemePalette(Color(0xFFF0B856), Color(0xFFFBE3AE), Color(0xFFC98626)),
    'espresso' => const _ThemePalette(Color(0xFF735346), Color(0xFFA98879), Color(0xFF4B342B)),
    _ => const _ThemePalette(Color(0xFFE7C79E), Color(0xFFF7ECD6), Color(0xFFBC8D5C)),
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
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final casePal = switch (caseId) {
      'sakura_blush' => _themeColors('oat', phase),
      'matcha_moss' => _themeColors('matcha', phase),
      'espresso_walnut' => _themeColors('espresso', phase),
      _ => _themeColors('oat', phase),
    };
    final outerWood = caseId == 'sakura_blush'
        ? Color.lerp(const Color(0xFFE7B6BA), Colors.black, phase == DayPhase.night ? 0.35 : 0)!
        : casePal.primary;
    final outerRoof = Color.lerp(outerWood, Colors.white, 0.2)!;

    for (final fx in [34.0, 238.0]) {
      final foot = RRect.fromRectAndRadius(
        Rect.fromLTWH(fx, 282, 28, 12),
        const Radius.circular(5),
      );
      canvas.drawRRect(foot, Paint()..color = casePal.accent);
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

    final roomTheme = _themeColors(themes[13] ?? 'oat', phase);
    final wallBack = roomTheme.secondary;
    final wallSide = Color.lerp(wallBack, Colors.black, 0.12)!;
    final floorColor = roomTheme.primary;

    final leftWall = Path()
      ..moveTo(32, 50)
      ..lineTo(66, 76)
      ..lineTo(66, 232)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(leftWall, Paint()..color = wallSide);
    canvas.drawPath(leftWall, outline);

    final rightWall = Path()
      ..moveTo(268, 50)
      ..lineTo(234, 76)
      ..lineTo(234, 232)
      ..lineTo(268, 274)
      ..close();
    canvas.drawPath(rightWall, Paint()..color = wallSide);
    canvas.drawPath(rightWall, outline);

    final backWall = const Rect.fromLTWH(66, 76, 168, 156);
    canvas.drawRect(backWall, Paint()..color = wallBack);
    canvas.drawRect(backWall, outline);

    final floorPoly = Path()
      ..moveTo(66, 232)
      ..lineTo(234, 232)
      ..lineTo(268, 274)
      ..lineTo(32, 274)
      ..close();
    canvas.drawPath(floorPoly, Paint()..color = floorColor);
    canvas.drawPath(floorPoly, outline);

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
    if ((themes[1] ?? '').isNotEmpty) {
      _drawPlant(canvas, outline, themes[1]!);
    }
    if ((themes[7] ?? '').isNotEmpty) {
      _drawTeaTable(canvas, outline, themes[7]!);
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
    const winRect = Rect.fromLTWH(102, 86, 98, 68);
    canvas.drawRect(winRect, Paint()..color = skyColor);
    canvas.drawOval(
      const Rect.fromLTWH(112, 128, 78, 24),
      Paint()..color = phase == DayPhase.night ? const Color(0xFF3E4A84) : const Color(0xFFCDE6F7),
    );
    canvas.drawRect(winRect, outline);
    canvas.drawLine(const Offset(151, 86), const Offset(151, 154), outline);

    final curL = Path()
      ..moveTo(102, 86)
      ..lineTo(132, 86)
      ..quadraticBezierTo(122, 120, 130, 154)
      ..lineTo(102, 154)
      ..close();
    final curR = Path()
      ..moveTo(200, 86)
      ..lineTo(170, 86)
      ..quadraticBezierTo(180, 120, 172, 154)
      ..lineTo(200, 154)
      ..close();
    final cp = Paint()..color = tp.secondary;
    canvas.drawPath(curL, cp);
    canvas.drawPath(curL, outline);
    canvas.drawPath(curR, cp);
    canvas.drawPath(curR, outline);
  }

  void _drawWallArt(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    const r = Rect.fromLTWH(72, 92, 24, 28);
    canvas.drawRect(r, Paint()..color = tp.secondary);
    canvas.drawRect(r, outline);
    canvas.drawCircle(const Offset(84, 106), 6, Paint()..color = tp.primary);
  }

  void _drawCalendar(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    const r = Rect.fromLTWH(208, 100, 22, 28);
    canvas.drawRect(r, Paint()..color = KapiColors.creamPaper);
    canvas.drawRect(const Rect.fromLTWH(208, 100, 22, 9), Paint()..color = tp.primary);
    canvas.drawRect(r, outline);
  }

  void _drawPinboard(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final board = Path()
      ..moveTo(39, 106)
      ..lineTo(60, 120)
      ..lineTo(60, 166)
      ..lineTo(39, 152)
      ..close();
    canvas.drawPath(board, Paint()..color = tp.primary);
    canvas.drawPath(board, outline);
    canvas.drawRect(
      const Rect.fromLTWH(45, 126, 10, 12),
      Paint()..color = KapiColors.yuzuGold,
    );
  }

  void _drawRug(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final rug = Path()
      ..moveTo(156, 206)
      ..lineTo(234, 206)
      ..lineTo(250, 232)
      ..lineTo(148, 232)
      ..close();
    canvas.drawPath(rug, Paint()..color = tp.secondary);
    canvas.drawPath(rug, outline);
  }

  void _drawDesk(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final deskTop = const Rect.fromLTWH(86, 174, 86, 16);
    canvas.drawRect(deskTop, Paint()..color = tp.primary);
    canvas.drawRect(deskTop, outline);
    canvas.drawRect(const Rect.fromLTWH(92, 190, 8, 32), Paint()..color = tp.accent);
    canvas.drawRect(const Rect.fromLTWH(92, 190, 8, 32), outline);
    canvas.drawRect(const Rect.fromLTWH(158, 190, 8, 32), Paint()..color = tp.accent);
    canvas.drawRect(const Rect.fromLTWH(158, 190, 8, 32), outline);
  }

  void _drawDeskGear(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final monitor = RRect.fromRectAndRadius(
      const Rect.fromLTWH(106, 140, 44, 28),
      const Radius.circular(4),
    );
    canvas.drawRRect(monitor, Paint()..color = tp.accent);
    canvas.drawRRect(monitor, outline);
    canvas.drawRect(
      const Rect.fromLTWH(110, 144, 36, 20),
      Paint()..color = tp.secondary,
    );
    canvas.drawLine(const Offset(128, 168), const Offset(128, 174), outline);
    canvas.drawRect(
      const Rect.fromLTWH(112, 176, 32, 7),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawRect(const Rect.fromLTWH(112, 176, 32, 7), outline);
    canvas.drawCircle(const Offset(94, 164), 7, Paint()..color = tp.primary);
    canvas.drawCircle(const Offset(94, 164), 7, outline);
  }

  void _drawChair(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final back = RRect.fromRectAndRadius(
      const Rect.fromLTWH(102, 182, 26, 24),
      const Radius.circular(8),
    );
    canvas.drawRRect(back, Paint()..color = tp.primary);
    canvas.drawRRect(back, outline);
    canvas.drawLine(const Offset(115, 206), const Offset(115, 222), outline);
    canvas.drawLine(const Offset(104, 222), const Offset(126, 222), outline);
  }

  void _drawSideShelf(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final cab = Path()
      ..moveTo(42, 196)
      ..lineTo(74, 178)
      ..lineTo(74, 218)
      ..lineTo(42, 238)
      ..close();
    canvas.drawPath(cab, Paint()..color = tp.primary);
    canvas.drawPath(cab, outline);
    canvas.drawRect(const Rect.fromLTWH(48, 180, 10, 16), Paint()..color = tp.secondary);
    canvas.drawRect(const Rect.fromLTWH(48, 180, 10, 16), outline);
  }

  void _drawSofa(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final back = RRect.fromRectAndRadius(
      const Rect.fromLTWH(174, 164, 62, 34),
      const Radius.circular(14),
    );
    canvas.drawRRect(back, Paint()..color = tp.primary);
    canvas.drawRRect(back, outline);
    final seat = RRect.fromRectAndRadius(
      const Rect.fromLTWH(170, 184, 70, 26),
      const Radius.circular(10),
    );
    canvas.drawRRect(seat, Paint()..color = tp.secondary);
    canvas.drawRRect(seat, outline);
    canvas.drawCircle(
      const Offset(214, 182),
      8,
      Paint()..color = KapiColors.yuzuGold,
    );
    canvas.drawCircle(const Offset(214, 182), 8, outline);
  }

  void _drawPlant(Canvas canvas, Paint outline, String theme) {
    final tp = _themeColors(theme, phase);
    final pot = RRect.fromRectAndRadius(
      const Rect.fromLTWH(44, 240, 24, 22),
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
      const Offset(48, 232),
      const Offset(56, 224),
      const Offset(64, 232),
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
    final top = RRect.fromRectAndRadius(
      const Rect.fromLTWH(182, 242, 68, 14),
      const Radius.circular(4),
    );
    canvas.drawRRect(top, Paint()..color = tp.primary);
    canvas.drawRRect(top, outline);
    canvas.drawRect(const Rect.fromLTWH(190, 256, 6, 12), Paint()..color = tp.accent);
    canvas.drawRect(const Rect.fromLTWH(238, 256, 6, 12), Paint()..color = tp.accent);
    canvas.drawCircle(
      const Offset(234, 234),
      9,
      Paint()..color = KapiColors.coralMain,
    );
    canvas.drawCircle(const Offset(234, 234), 9, outline);
    canvas.drawRect(
      const Rect.fromLTWH(198, 234, 10, 10),
      Paint()..color = KapiColors.creamPaper,
    );
    canvas.drawRect(const Rect.fromLTWH(198, 234, 10, 10), outline);
  }

  @override
  bool shouldRepaint(covariant _RoomPainter old) {
    return old.phase != phase || old.caseId != caseId || old.themes != themes;
  }
}
