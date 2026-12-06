import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/theme.dart';
import '../modals/bakery_box_modal.dart';
import '../modals/decor_modal.dart';
import '../modals/profile_and_settings_modals.dart';
import '../modals/stats_modal.dart';
import '../widgets/capybara_painter.dart';
import '../widgets/room_diorama.dart';
import 'focus_setup_screen.dart';

class HomeScreen extends StatefulWidget {
  final AppController controller;
  const HomeScreen({super.key, required this.controller});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _now;
  Timer? _clockTimer;
  String? _companionBubble;
  Timer? _bubbleTimer;

  static const List<String> _quotes = [
    'One sip of matcha, one steady step forward!',
    'Your cozy studio is looking brighter today!',
    'Need a focus boost? Tap Focus whenever ready!',
    'Remember to ship your bakery box when it fills up!',
  ];
  int _quoteIdx = 0;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _bubbleTimer?.cancel();
    super.dispose();
  }

  void _pokeCompanion() {
    widget.controller.playTapFeedback();
    _bubbleTimer?.cancel();
    setState(() {
      _companionBubble = _quotes[_quoteIdx % _quotes.length];
      _quoteIdx++;
    });
    _bubbleTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _companionBubble = null);
    });
  }

  void _openFocusSetup() {
    widget.controller.playTapFeedback();
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => FocusSetupScreen(controller: widget.controller),
      ),
    );
  }

  String _formatClock(DateTime dt) {
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final suffix = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$m $suffix';
  }

  String _formatShortDate(DateTime dt) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${days[dt.weekday - 1]} ${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final state = ctrl.state;
        final l10n = L10n(state.settings.language);
        final phase = phaseForHour(_now.hour);
        final isBreaking = ctrl.phase == ActivePhase.breaking;

        return Scaffold(
          body: SkyBackdrop(
            phase: phase,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  ctrl.playTapFeedback();
                                  showDialog(
                                    context: context,
                                    barrierColor: Colors.transparent,
                                    builder: (_) => ProfileModal(controller: ctrl),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: KapiColors.creamPaper,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: KapiColors.inkEspresso,
                                      width: 2,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          state.companionName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: KapiColors.inkEspresso,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 15,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.edit_rounded,
                                        size: 16,
                                        color: KapiColors.yuzuDeep,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xCC3C446B),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        phase == DayPhase.night
                                            ? Icons.nightlight_round
                                            : (phase == DayPhase.sunset
                                                ? Icons.wb_twilight_rounded
                                                : Icons.wb_sunny_rounded),
                                        size: 20,
                                        color: KapiColors.yuzuGold,
                                      ),
                                      const SizedBox(width: 6),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _formatClock(_now),
                                            style: const TextStyle(
                                              color: KapiColors.creamPaper,
                                              fontWeight: FontWeight.w800,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                          Text(
                                            _formatShortDate(_now),
                                            style: const TextStyle(
                                              color: Color(0xFFE0D8C8),
                                              fontWeight: FontWeight.w600,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Row(
                          children: [
                            _currencyPill(
                              icon: const CurrencyLeafIcon(size: 18),
                              value: state.leaves,
                              onTap: () {
                                ctrl.playTapFeedback();
                                ctrl.showToast(
                                  'Earn Bamboo Leaves by shipping crafted pastries in your Bakery Box!',
                                );
                              },
                            ),
                            const SizedBox(width: 6),
                            _currencyPill(
                              icon: const CurrencyYuzuIcon(size: 18),
                              value: state.yuzu,
                              onTap: () {
                                ctrl.playTapFeedback();
                                ctrl.showToast(
                                  'Earn Golden Yuzu from focus sessions (longer sessions give more!).',
                                );
                              },
                            ),
                            const SizedBox(width: 6),
                            GestureDetector(
                              onTap: () {
                                ctrl.playTapFeedback();
                                showDialog(
                                  context: context,
                                  barrierColor: Colors.transparent,
                                  builder: (_) => SettingsModal(controller: ctrl),
                                );
                              },
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: KapiColors.yuzuGold,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: KapiColors.inkEspresso,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.settings_rounded,
                                  color: KapiColors.inkEspresso,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 44,
                      child: _companionBubble == null
                          ? null
                          : Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: KapiColors.creamPaper,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: KapiColors.inkEspresso,
                                    width: 1.8,
                                  ),
                                ),
                                child: Text(
                                  _companionBubble!,
                                  style: const TextStyle(
                                    color: KapiColors.inkEspresso,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                    ),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: RoomDiorama(
                          phase: phase,
                          caseId: state.activeCase,
                          skinId: state.activeSkin,
                          equippedDecor: state.equippedDecor,
                          onTapCompanion: _pokeCompanion,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            ctrl.playTapFeedback();
                            showDialog(
                              context: context,
                              barrierColor: Colors.transparent,
                              builder: (_) => BakeryBoxModal(controller: ctrl),
                            );
                          },
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE7BD8A),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: KapiColors.inkEspresso,
                                    width: 2.2,
                                  ),
                                ),
                                child: const CraftItemArt(
                                  tierId: 'golden_souffle',
                                  size: 34,
                                ),
                              ),
                              if (state.tray.isNotEmpty)
                                Positioned(
                                  right: -6,
                                  top: -6,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: KapiColors.coralMain,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: KapiColors.inkEspresso,
                                        width: 1.6,
                                      ),
                                    ),
                                    child: Text(
                                      '${state.tray.length}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (isBreaking)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.creamPaper,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(18),
                              ),
                              border: Border.all(
                                color: KapiColors.inkEspresso,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.alarm_rounded,
                                  color: KapiColors.coralMain,
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${(ctrl.breakRemainingSec ~/ 60)}:'
                                  '${(ctrl.breakRemainingSec % 60).toString().padLeft(2, '0')}',
                                  style: const TextStyle(
                                    color: KapiColors.inkEspresso,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Spacer(),
                        const SizedBox(width: 54),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _sideTileButton(
                          icon: Icons.brush_rounded,
                          label: l10n.t('decor'),
                          iconColor: KapiColors.coralMain,
                          onTap: () {
                            ctrl.playTapFeedback();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                fullscreenDialog: true,
                                builder: (_) => DecorStudioModal(controller: ctrl),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: isBreaking
                              ? KapiPillowButton(
                                  height: 64,
                                  fontSize: 22,
                                  color: KapiColors.coralMain,
                                  shadowColor: KapiColors.coralDeep,
                                  textColor: Colors.white,
                                  label: l10n.t('end_break'),
                                  onTap: () => ctrl.endBreak(),
                                )
                              : KapiPillowButton(
                                  height: 64,
                                  fontSize: 24,
                                  label: l10n.t('focus'),
                                  leading: const Icon(
                                    Icons.eco_rounded,
                                    color: KapiColors.matchaDeep,
                                    size: 24,
                                  ),
                                  onTap: _openFocusSetup,
                                ),
                        ),
                        const SizedBox(width: 12),
                        _sideTileButton(
                          icon: Icons.assignment_rounded,
                          label: l10n.t('stats'),
                          iconColor: KapiColors.matchaDeep,
                          onTap: () {
                            ctrl.playTapFeedback();
                            showDialog(
                              context: context,
                              barrierColor: Colors.transparent,
                              builder: (_) => StatsModal(
                                controller: ctrl,
                                onStartFocus: _openFocusSetup,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _currencyPill({
    required Widget icon,
    required int value,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: KapiColors.creamPaper,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: KapiColors.inkEspresso, width: 2),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 5),
            Text(
              '$value',
              style: const TextStyle(
                color: KapiColors.inkEspresso,
                fontWeight: FontWeight.w900,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sideTileButton({
    required IconData icon,
    required String label,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 72,
        height: 68,
        decoration: BoxDecoration(
          color: KapiColors.creamPaper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x444A3428),
              offset: Offset(0, 4),
              blurRadius: 0,
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                color: KapiColors.inkEspresso,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
