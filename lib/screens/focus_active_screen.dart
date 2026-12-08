import 'dart:async';
import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/models.dart';
import '../core/native_bridge.dart';
import '../core/theme.dart';
import '../widgets/capybara_painter.dart';

class FocusActiveScreen extends StatefulWidget {
  final AppController controller;
  const FocusActiveScreen({super.key, required this.controller});

  @override
  State<FocusActiveScreen> createState() => _FocusActiveScreenState();
}

class _FocusActiveScreenState extends State<FocusActiveScreen> {
  double _holdProgress = 0.0;
  Timer? _holdTimer;
  BuildContext? _activeDialogContext;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  void _onControllerChanged() {
    if (!mounted) return;
    if (widget.controller.phase != ActivePhase.focus) {
      _holdTimer?.cancel();
      _dismissActiveDialog();
    }
  }

  void _dismissActiveDialog() {
    final dialogCtx = _activeDialogContext;
    if (dialogCtx != null && dialogCtx.mounted) {
      _activeDialogContext = null;
      Navigator.of(dialogCtx).pop();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _holdTimer?.cancel();
    _activeDialogContext = null;
    super.dispose();
  }

  void _startHold() {
    if (_holdTimer?.isActive == true) return;
    _holdTimer = Timer.periodic(const Duration(milliseconds: 50), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _holdProgress = (_holdProgress + 0.04).clamp(0.0, 1.0));
      if (_holdProgress >= 1.0) {
        t.cancel();
        _holdProgress = 0.0;
        if (widget.controller.inGracePeriod) {
          widget.controller.cancelDuringGracePeriod();
        } else {
          _showStopConfirmation();
        }
      }
    });
  }

  void _cancelHold() {
    _holdTimer?.cancel();
    if (_holdProgress != 0.0 && mounted) {
      setState(() => _holdProgress = 0.0);
    }
  }

  Future<void> _showStopConfirmation() async {
    final ctrl = widget.controller;
    final l10n = L10n(ctrl.state.settings.language);
    await showDialog(
      context: context,
      builder: (ctx) {
        _activeDialogContext = ctx;
        return Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: -8,
              child: CapybaraCharacter(
                skinId: ctrl.state.activeSkin,
                pose: CapybaraPose.sheepish,
                size: 94,
              ),
            ),
            Container(
              margin: const EdgeInsets.only(top: 66),
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
              decoration: BoxDecoration(
                color: KapiColors.creamPaper,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.t('stop_confirm_title'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: KapiColors.inkEspresso,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${ctrl.state.companionName} ${l10n.t('stop_confirm_body')}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: KapiColors.inkCocoa,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: KapiPillowButton(
                          height: 48,
                          fontSize: 14,
                          label: l10n.t('stop_focus'),
                          color: KapiColors.coralMain,
                          shadowColor: KapiColors.coralDeep,
                          textColor: Colors.white,
                          onTap: () {
                            Navigator.pop(ctx);
                            ctrl.stopFocusEarly();
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: KapiPillowButton(
                          height: 48,
                          fontSize: 14,
                          label: l10n.t('keep_focus'),
                          onTap: () => Navigator.pop(ctx),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
      },
    );
    _activeDialogContext = null;
  }

  Future<void> _showAmbientMixer() async {
    widget.controller.playTapFeedback();
    await showDialog(
      context: context,
      builder: (ctx) {
        _activeDialogContext = ctx;
        return AnimatedBuilder(
        animation: widget.controller,
        builder: (_, __) {
          final ctrl = widget.controller;
          final s = ctrl.state.settings;
          final l10n = L10n(s.language);
          final vols = Map<String, double>.from(s.ambientVolumes);

          return Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 24,
            ),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: KapiColors.creamPaper,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: KapiColors.inkEspresso, width: 2.4),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.t('ambient'),
                            style: const TextStyle(
                              color: KapiColors.inkEspresso,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Mix cozy sounds freely while focusing',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: KapiColors.inkCocoa,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: KapibrewAudioEngine.ambientKeys.length,
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 10,
                              crossAxisSpacing: 10,
                              childAspectRatio: 1.04,
                            ),
                      itemBuilder: (_, idx) {
                        final key = KapibrewAudioEngine.ambientKeys[idx];
                        final vol = (vols[key] ?? 0.0).clamp(0.0, 1.0);
                        final active = vol > 0.02;
                        return GestureDetector(
                          onTap: () {
                            ctrl.playTapFeedback();
                            final nextVols = Map<String, double>.from(
                              ctrl.state.settings.ambientVolumes,
                            );
                            nextVols[key] = active ? 0.0 : 0.7;
                            ctrl.updateSettings(
                              ctrl.state.settings.copyWith(
                                ambientVolumes: nextVols,
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: active
                                  ? const Color(0xFFDDEBA6)
                                  : KapiColors.oatSurface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: active
                                    ? KapiColors.matchaDeep
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        l10n.t(key),
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: KapiColors.inkEspresso,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                    if (active)
                                      const Icon(
                                        Icons.check_box_rounded,
                                        color: KapiColors.matchaDeep,
                                        size: 18,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                AmbientTrackArt(
                                  trackKey: key,
                                  size: active ? 40 : 48,
                                ),
                                if (active) ...[
                                  const SizedBox(height: 4),
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () {},
                                    child: SizedBox(
                                      height: 24,
                                      child: SliderTheme(
                                        data: SliderTheme.of(context).copyWith(
                                          trackHeight: 4,
                                          thumbShape:
                                              const RoundSliderThumbShape(
                                            enabledThumbRadius: 7,
                                          ),
                                          overlayShape:
                                              SliderComponentShape.noOverlay,
                                          activeTrackColor:
                                              KapiColors.matchaDeep,
                                          inactiveTrackColor:
                                              KapiColors.warmSand,
                                          thumbColor: KapiColors.matchaMain,
                                        ),
                                        child: Slider(
                                          value: vol.clamp(0.05, 1.0),
                                          min: 0.05,
                                          max: 1.0,
                                          onChanged: (nv) {
                                            final nextVols =
                                                Map<String, double>.from(
                                              ctrl.state.settings.ambientVolumes,
                                            );
                                            nextVols[key] = nv;
                                            ctrl.updateSettings(
                                              ctrl.state.settings.copyWith(
                                                ambientVolumes: nextVols,
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  KapiPillowButton(
                    width: 150,
                    height: 48,
                    color: KapiColors.yuzuGold,
                    shadowColor: KapiColors.yuzuDeep,
                    label: l10n.t('done'),
                    onTap: () {
                      ctrl.playTapFeedback();
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
      },
    );
    _activeDialogContext = null;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final s = ctrl.state.settings;
        final l10n = L10n(s.language);
        final sec = ctrl.focusDisplaySec;
        final mm = (sec ~/ 60).toString().padLeft(2, '0');
        final ss = (sec % 60).toString().padLeft(2, '0');

        return Scaffold(
          backgroundColor: KapiColors.sageFocusBg,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (ctrl.deepFocusRunning)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: KapiColors.creamPaper,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: KapiColors.inkEspresso,
                              width: 1.8,
                            ),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shield_rounded,
                                size: 16,
                                color: KapiColors.matchaDeep,
                              ),
                              SizedBox(width: 5),
                              Text(
                                'Deep Focus Shield',
                                style: TextStyle(
                                  color: KapiColors.inkEspresso,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        const SizedBox.shrink(),
                      GestureDetector(
                        onTap: () {
                          ctrl.playTapFeedback();
                          ctrl.updateSettings(
                            s.copyWith(musicEnabled: !s.musicEnabled),
                          );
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
                    ],
                  ),
                  const Spacer(flex: 2),
                  CapybaraCharacter(
                    skinId: ctrl.state.activeSkin,
                    pose: CapybaraPose.brew,
                    size: 195,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '$mm:$ss',
                    style: const TextStyle(
                      color: KapiColors.inkEspresso,
                      fontSize: 64,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  KapiPillowButton(
                    width: 185,
                    height: 48,
                    fontSize: 16,
                    color: KapiColors.yuzuGold,
                    shadowColor: KapiColors.yuzuDeep,
                    leading: const Icon(
                      Icons.graphic_eq_rounded,
                      color: KapiColors.inkEspresso,
                      size: 20,
                    ),
                    label: l10n.t('ambient'),
                    onTap: _showAmbientMixer,
                  ),
                  if (ctrl.activeMode == TimerMode.countUp &&
                      ctrl.elapsedSec >= 5 * 60) ...[
                    const SizedBox(height: 14),
                    KapiPillowButton(
                      width: 200,
                      height: 48,
                      fontSize: 16,
                      label: 'Finish & Collect',
                      onTap: ctrl.completeCountUpSession,
                    ),
                  ],
                  const Spacer(flex: 3),
                  Listener(
                    behavior: HitTestBehavior.opaque,
                    onPointerDown: (_) => _startHold(),
                    onPointerUp: (_) => _cancelHold(),
                    onPointerCancel: (_) => _cancelHold(),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          if (_holdProgress > 0)
                            SizedBox(
                              width: 190,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: _holdProgress,
                                  minHeight: 8,
                                  backgroundColor: KapiColors.warmSand,
                                  color: KapiColors.coralMain,
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                          Text(
                            ctrl.inGracePeriod
                                ? '${l10n.t('hold_cancel')} ${ctrl.graceSecondsLeft}'
                                : l10n.t('hold_stop'),
                            style: const TextStyle(
                              color: KapiColors.inkCocoa,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class FocusResultScreen extends StatelessWidget {
  final AppController controller;
  const FocusResultScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final outcome = controller.lastOutcome;
    final l10n = L10n(controller.state.settings.language);
    final success = outcome?.session.completed == true;
    final trayWasFull = outcome?.trayWasFull == true;
    final tray = controller.state.tray;

    return Scaffold(
      backgroundColor: KapiColors.sageFocusBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                minWidth: constraints.maxWidth,
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: KapiColors.creamPaper,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2,
                          ),
                        ),
                        child: Text(
                          success
                              ? (trayWasFull
                                  ? 'Focus complete! Your Bakery Box is full (6/6) — ship your box to make room for new treats!'
                                  : 'We baked ${outcome?.trayItem?.name ?? 'a treat'}! '
                                      'Ship your box to collect +${outcome?.session.leavesEarned ?? 0} Leaves & +${outcome?.session.yuzuEarned ?? 0} Yuzu!')
                              : 'It is okay, we... we tried...',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: KapiColors.inkEspresso,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
              const SizedBox(height: 10),
              CapybaraCharacter(
                skinId: controller.state.activeSkin,
                pose: success ? CapybaraPose.celebrate : CapybaraPose.sheepish,
                size: 165,
              ),
              const SizedBox(height: 16),
              Container(
                width: 280,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7BD8A),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: KapiColors.inkEspresso, width: 2.6),
                ),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemBuilder: (_, idx) {
                    final item = idx < tray.length ? tray[idx] : null;
                    final isNewest =
                        item != null && item.id == outcome?.trayItem?.id;
                    return Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5A572),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (item != null)
                            CraftItemArt(tierId: item.tierId, size: 50),
                          if (isNewest)
                            Positioned(
                              bottom: 2,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: KapiColors.creamPaper,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'New',
                                  style: TextStyle(
                                    color: KapiColors.inkEspresso,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              if (success) ...[
                KapiPillowButton(
                  width: 210,
                  label: 'Take a Break',
                  onTap: controller.proceedToBreakSetup,
                ),
                const SizedBox(height: 12),
                KapiPillowButton(
                  width: 150,
                  height: 44,
                  fontSize: 15,
                  color: KapiColors.oatSurface,
                  shadowColor: KapiColors.inkCocoa,
                  label: l10n.t('home'),
                  onTap: controller.returnHomeFromResultOrBreakSetup,
                ),
              ] else
                KapiPillowButton(
                  width: 185,
                  color: KapiColors.oatSurface,
                  shadowColor: KapiColors.inkCocoa,
                  label: l10n.t('home'),
                  onTap: controller.returnHomeFromResultOrBreakSetup,
                ),
            ],
          ),
        ),
      ),
    ),
    ),
    ),
    );
  }
}
