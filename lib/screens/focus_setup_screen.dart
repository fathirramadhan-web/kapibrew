import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../modals/profile_and_settings_modals.dart';
import '../widgets/capybara_painter.dart';

class FocusSetupScreen extends StatefulWidget {
  final AppController controller;
  const FocusSetupScreen({super.key, required this.controller});

  @override
  State<FocusSetupScreen> createState() => _FocusSetupScreenState();
}

class _FocusSetupScreenState extends State<FocusSetupScreen> {
  TimerMode _mode = TimerMode.countDown;
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.controller.state.settings.defaultFocusMin.clamp(5, 120);
  }

  String get _formattedTime {
    if (_mode == TimerMode.countUp) return '00:00';
    return '${_minutes.toString().padLeft(2, '0')}:00';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final s = ctrl.state.settings;
        final l10n = L10n(s.language);

        return Scaffold(
          backgroundColor: KapiColors.sageFocusBg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () {
                        ctrl.playTapFeedback();
                        ctrl.updateSettings(s.copyWith(musicEnabled: !s.musicEnabled));
                      },
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: KapiColors.creamPaper,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          s.musicEnabled
                              ? Icons.music_note_rounded
                              : Icons.music_off_rounded,
                          color: s.musicEnabled
                              ? KapiColors.yuzuDeep
                              : KapiColors.coralMain,
                          size: 26,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: KapiColors.creamPaper,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: KapiColors.inkEspresso,
                        width: 2,
                      ),
                    ),
                    child: const Text(
                      'Do your best focusing and let us brew the finest matcha treats!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: KapiColors.inkEspresso,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: -8,
                        child: CapybaraCharacter(
                          skinId: ctrl.state.activeSkin,
                          pose: CapybaraPose.idle,
                          size: 104,
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(top: 76),
                        padding: const EdgeInsets.fromLTRB(20, 22, 20, 48),
                        decoration: BoxDecoration(
                          color: KapiColors.creamPaper,
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2.4,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: KapiColors.oatSurface,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Row(
                                children: [
                                  _modeTab(
                                    TimerMode.countUp,
                                    '${l10n.t('count_up')} ▲',
                                  ),
                                  _modeTab(
                                    TimerMode.countDown,
                                    '${l10n.t('count_down')} ▾',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            if (_mode == TimerMode.countDown) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _stepCircle(
                                    icon: Icons.remove_rounded,
                                    bg: KapiColors.yuzuGold,
                                    onTap: () {
                                      ctrl.playTapFeedback();
                                      setState(() {
                                        _minutes = (_minutes - 5).clamp(5, 120);
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 18),
                                  Text(
                                    _formattedTime,
                                    style: const TextStyle(
                                      color: KapiColors.inkEspresso,
                                      fontSize: 48,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  _stepCircle(
                                    icon: Icons.add_rounded,
                                    bg: KapiColors.matchaLight,
                                    onTap: () {
                                      ctrl.playTapFeedback();
                                      setState(() {
                                        _minutes = (_minutes + 5).clamp(5, 120);
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SliderTheme(
                                data: SliderTheme.of(context).copyWith(
                                  activeTrackColor: KapiColors.matchaMain,
                                  inactiveTrackColor: KapiColors.warmSand,
                                  thumbColor: KapiColors.matchaDeep,
                                ),
                                child: Slider(
                                  min: 5,
                                  max: 120,
                                  divisions: 23,
                                  value: _minutes.toDouble(),
                                  onChanged: (v) {
                                    setState(() => _minutes = v.round());
                                  },
                                ),
                              ),
                            ] else ...[
                              Text(
                                _formattedTime,
                                style: const TextStyle(
                                  color: KapiColors.inkEspresso,
                                  fontSize: 48,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Maximum 120 min (min 5 min to earn treats)',
                                style: TextStyle(
                                  color: KapiColors.inkCocoa,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],
                            const Divider(color: Color(0x44C0563B), height: 22),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.shield_rounded,
                                      size: 20,
                                      color: KapiColors.inkEspresso,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.t('deep_focus_mode'),
                                      style: const TextStyle(
                                        color: KapiColors.inkEspresso,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                                GestureDetector(
                                  onTap: () async {
                                    ctrl.playTapFeedback();
                                    if (!s.deepFocusEnabled) {
                                      final perms = await ctrl.native
                                          .getPermissionsStatus();
                                      if (!perms.deepFocusReady) {
                                        if (context.mounted) {
                                          await showDeepFocusPermissionDialog(
                                            context,
                                            ctrl,
                                          );
                                        }
                                        return;
                                      }
                                    }
                                    await ctrl.updateSettings(
                                      s.copyWith(
                                        deepFocusEnabled: !s.deepFocusEnabled,
                                      ),
                                    );
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 160),
                                    width: 72,
                                    height: 32,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: s.deepFocusEnabled
                                          ? KapiColors.matchaMain
                                          : KapiColors.warmSand,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: s.deepFocusEnabled
                                          ? MainAxisAlignment.end
                                          : MainAxisAlignment.start,
                                      children: [
                                        if (s.deepFocusEnabled)
                                          const Padding(
                                            padding: EdgeInsets.only(right: 6),
                                            child: Text(
                                              'ON',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        Container(
                                          width: 24,
                                          height: 24,
                                          decoration: const BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        if (!s.deepFocusEnabled)
                                          const Padding(
                                            padding: EdgeInsets.only(left: 5),
                                            child: Text(
                                              'OFF',
                                              style: TextStyle(
                                                color: KapiColors.inkCocoa,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (s.deepFocusEnabled) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () =>
                                      showAllowedAppsPicker(context, ctrl),
                                  icon: const Icon(Icons.apps_rounded, size: 17),
                                  label: Text(
                                    '${l10n.t('manage_allowed_apps')} (${s.allowedPackages.length})',
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: -24,
                        child: KapiPillowButton(
                          width: 210,
                          height: 58,
                          label: l10n.t('start'),
                          onTap: () async {
                            Navigator.of(context).pop();
                            await ctrl.startFocus(
                              mode: _mode,
                              durationMinutes: _minutes,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  KapiPillowButton(
                    width: 120,
                    height: 42,
                    fontSize: 14,
                    label: l10n.t('back'),
                    color: KapiColors.oatSurface,
                    shadowColor: KapiColors.inkCocoa,
                    onTap: () {
                      ctrl.playTapFeedback();
                      Navigator.of(context).pop();
                    },
                  ),
                  const Spacer(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _modeTab(TimerMode mode, String label) {
    final active = _mode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          widget.controller.playTapFeedback();
          setState(() => _mode = mode);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? KapiColors.matchaLight : Colors.transparent,
            borderRadius: BorderRadius.circular(18),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: active ? KapiColors.inkEspresso : KapiColors.inkCocoa,
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _stepCircle({
    required IconData icon,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          border: Border.all(color: KapiColors.inkEspresso, width: 2),
        ),
        child: Icon(icon, color: KapiColors.inkEspresso, size: 22),
      ),
    );
  }
}

class BreakSetupView extends StatefulWidget {
  final AppController controller;
  const BreakSetupView({super.key, required this.controller});

  @override
  State<BreakSetupView> createState() => _BreakSetupViewState();
}

class _BreakSetupViewState extends State<BreakSetupView> {
  late int _minutes;

  @override
  void initState() {
    super.initState();
    _minutes = widget.controller.state.settings.defaultBreakMin.clamp(1, 30);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final l10n = L10n(ctrl.state.settings.language);
    return Scaffold(
      backgroundColor: KapiColors.sageFocusBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  Positioned(
                    top: -8,
                    child: CapybaraCharacter(
                      skinId: ctrl.state.activeSkin,
                      pose: CapybaraPose.sleepy,
                      size: 104,
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 76),
                    padding: const EdgeInsets.fromLTRB(20, 26, 20, 48),
                    decoration: BoxDecoration(
                      color: KapiColors.creamPaper,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: KapiColors.inkEspresso,
                        width: 2.4,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.t('start_break_q'),
                          style: const TextStyle(
                            color: KapiColors.inkEspresso,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () {
                                ctrl.playTapFeedback();
                                setState(() {
                                  _minutes = (_minutes - 1).clamp(1, 30);
                                });
                              },
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: KapiColors.yuzuGold,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: KapiColors.inkEspresso,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(Icons.remove_rounded),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Text(
                              '${_minutes.toString().padLeft(2, '0')}:00',
                              style: const TextStyle(
                                color: KapiColors.inkEspresso,
                                fontSize: 48,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 20),
                            GestureDetector(
                              onTap: () {
                                ctrl.playTapFeedback();
                                setState(() {
                                  _minutes = (_minutes + 1).clamp(1, 30);
                                });
                              },
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: KapiColors.matchaLight,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: KapiColors.inkEspresso,
                                    width: 2,
                                  ),
                                ),
                                child: const Icon(Icons.add_rounded),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: KapiColors.matchaMain,
                            inactiveTrackColor: KapiColors.warmSand,
                            thumbColor: KapiColors.matchaDeep,
                          ),
                          child: Slider(
                            min: 1,
                            max: 30,
                            divisions: 29,
                            value: _minutes.toDouble(),
                            onChanged: (v) => setState(() => _minutes = v.round()),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: -24,
                    child: KapiPillowButton(
                      width: 200,
                      height: 58,
                      label: l10n.t('start'),
                      onTap: () => ctrl.startBreak(_minutes),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              KapiPillowButton(
                width: 130,
                height: 44,
                fontSize: 15,
                label: l10n.t('back'),
                color: KapiColors.oatSurface,
                shadowColor: KapiColors.inkCocoa,
                onTap: ctrl.returnHomeFromResultOrBreakSetup,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
