import 'dart:convert';
import 'package:flutter/material.dart';
import '../core/app_controller.dart';
import '../core/models.dart';
import '../core/theme.dart';
import '../widgets/capybara_painter.dart';

class ProfileModal extends StatelessWidget {
  final AppController controller;
  const ProfileModal({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.state;
        final l10n = L10n(s.settings.language);
        final report = controller.getStats(
          periodCode: 0,
          anchorYmd: controller.todayIso(),
          year: DateTime.now().year,
          month: DateTime.now().month,
        );

        return Material(
          color: Colors.black54,
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 28, 18, 20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(20, 34, 20, 22),
                    decoration: BoxDecoration(
                      color: KapiColors.creamPaper,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: KapiColors.inkEspresso,
                        width: 2.4,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: KapiColors.inkEspresso,
                                  width: 2,
                                ),
                              ),
                              child: Container(
                                width: 92,
                                height: 92,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD5EAB6),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: CapybaraCharacter(
                                  skinId: s.activeSkin,
                                  pose: CapybaraPose.idle,
                                  size: 90,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEDF2D3),
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l10n.t('name'),
                                                style: const TextStyle(
                                                  color: KapiColors.inkCocoa,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              Text(
                                                s.companionName,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: KapiColors.inkEspresso,
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.w900,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: () => _showRenameDialog(context),
                                          child: Container(
                                            padding: const EdgeInsets.all(6),
                                            decoration: BoxDecoration(
                                              color: KapiColors.creamPaper,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: KapiColors.inkEspresso,
                                                width: 1.5,
                                              ),
                                            ),
                                            child: const Icon(
                                              Icons.edit_rounded,
                                              size: 16,
                                              color: KapiColors.coralMain,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  _statLine(
                                    '${l10n.t('total_focus_time')}:',
                                    '${s.totalFocusMinutes} min',
                                  ),
                                  _statLine(
                                    '${l10n.t('completed_sessions')}:',
                                    '${s.completedSessionCount}',
                                  ),
                                  _statLine(
                                    '${l10n.t('current_streak')}:',
                                    '${report.currentStreakDays}d',
                                  ),
                                  _statLine(
                                    '${l10n.t('first_met')}:',
                                    s.firstMetIso,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: -18,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 26,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: KapiColors.matchaLight,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2.2,
                          ),
                        ),
                        child: Text(
                          l10n.t('profile'),
                          style: const TextStyle(
                            color: KapiColors.inkEspresso,
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -6,
                    top: -10,
                    child: KapiCloseButton(
                      onTap: () {
                        controller.playTapFeedback();
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ),
        );
      },
    );
  }

  Widget _statLine(String k, String v) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: KapiColors.inkCocoa,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            v,
            style: const TextStyle(
              color: KapiColors.inkEspresso,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showRenameDialog(BuildContext context) async {
    controller.playTapFeedback();
    final tc = TextEditingController(text: controller.state.companionName);
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KapiColors.creamPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Rename Companion'),
        content: TextField(
          controller: tc,
          maxLength: 20,
          decoration: const InputDecoration(
            hintText: 'Kapi',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              controller.renameCompanion(tc.text);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class SettingsModal extends StatelessWidget {
  final AppController controller;
  const SettingsModal({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final s = controller.state.settings;
        final l10n = L10n(s.language);

        return Material(
          color: Colors.black54,
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 34),
              constraints: const BoxConstraints(maxWidth: 440, maxHeight: 740),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
                    decoration: BoxDecoration(
                      color: KapiColors.creamPaper,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: KapiColors.inkEspresso,
                        width: 2.4,
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _topToggleCard(
                                  title: l10n.t('sfx'),
                                  icon: Icons.volume_up_rounded,
                                  enabled: s.sfxEnabled,
                                  onTap: () => controller.updateSettings(
                                    s.copyWith(sfxEnabled: !s.sfxEnabled),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _topToggleCard(
                                  title: l10n.t('music'),
                                  icon: Icons.music_note_rounded,
                                  enabled: s.musicEnabled,
                                  onTap: () => controller.updateSettings(
                                    s.copyWith(musicEnabled: !s.musicEnabled),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _topToggleCard(
                                  title: l10n.t('haptic'),
                                  icon: Icons.vibration_rounded,
                                  enabled: s.hapticEnabled,
                                  onTap: () => controller.updateSettings(
                                    s.copyWith(hapticEnabled: !s.hapticEnabled),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _switchRow(
                            icon: Icons.headphones_rounded,
                            title: l10n.t('play_bg_music'),
                            value: s.playMusicInBackground,
                            onChanged: (v) => controller.updateSettings(
                              s.copyWith(playMusicInBackground: v),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _switchRow(
                            icon: Icons.phonelink_lock_rounded,
                            title: l10n.t('screen_always_on'),
                            value: s.screenAlwaysOn,
                            onChanged: (v) => controller.updateSettings(
                              s.copyWith(screenAlwaysOn: v),
                            ),
                          ),
                          const SizedBox(height: 10),
                          _switchRow(
                            icon: Icons.shield_rounded,
                            title: l10n.t('deep_focus_mode'),
                            value: s.deepFocusEnabled,
                            onChanged: (v) => _toggleDeepFocus(context, s, v),
                          ),
                          const SizedBox(height: 8),
                          _navRow(
                            icon: Icons.apps_rounded,
                            title: l10n.t('manage_allowed_apps'),
                            subtitle:
                                '${s.allowedPackages.length} allowed apps during Deep Focus',
                            onTap: () => showAllowedAppsPicker(context, controller),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: KapiColors.oatSurface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.alarm_rounded,
                                      color: KapiColors.inkEspresso,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        l10n.t('daily_reminder'),
                                        style: const TextStyle(
                                          color: KapiColors.inkEspresso,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    _pillSwitch(
                                      value: s.reminderEnabled,
                                      onChanged: (v) => controller.updateSettings(
                                        s.copyWith(reminderEnabled: v),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                GestureDetector(
                                  onTap: () async {
                                    final picked = await showTimePicker(
                                      context: context,
                                      initialTime: TimeOfDay(
                                        hour: s.reminderHour,
                                        minute: s.reminderMinute,
                                      ),
                                    );
                                    if (picked != null) {
                                      await controller.updateSettings(
                                        s.copyWith(
                                          reminderHour: picked.hour,
                                          reminderMinute: picked.minute,
                                        ),
                                      );
                                    }
                                  },
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: KapiColors.creamPaper,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        '${s.reminderHour.toString().padLeft(2, '0')}:'
                                        '${s.reminderMinute.toString().padLeft(2, '0')}  ▸',
                                        style: const TextStyle(
                                          color: KapiColors.inkEspresso,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          _navRow(
                            icon: Icons.language_rounded,
                            title: l10n.t('language'),
                            subtitle:
                                s.language == 'id' ? 'Bahasa Indonesia' : 'English',
                            onTap: () => _showLanguageDialog(context, s),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: KapiColors.oatSurface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.cloud_upload_rounded,
                                      color: KapiColors.inkEspresso,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      l10n.t('backup_restore'),
                                      style: const TextStyle(
                                        color: KapiColors.inkEspresso,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: KapiPillowButton(
                                        height: 44,
                                        fontSize: 14,
                                        label: l10n.t('import_file'),
                                        onTap: controller.importBackup,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: KapiPillowButton(
                                        height: 44,
                                        fontSize: 14,
                                        color: KapiColors.yuzuGold,
                                        shadowColor: KapiColors.yuzuDeep,
                                        label: l10n.t('export_file'),
                                        onTap: controller.exportBackup,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                          _navRow(
                            icon: Icons.mail_outline_rounded,
                            title: l10n.t('send_feedback'),
                            onTap: () => _showFeedbackModal(context),
                          ),
                          const SizedBox(height: 10),
                          _navRow(
                            icon: Icons.description_outlined,
                            title: l10n.t('privacy_policy'),
                            onTap: () => _showInfoSheet(
                              context,
                              l10n.t('privacy_policy'),
                              'Kapibrew works 100% offline. Focus sessions, bakery tray progress, '
                              'decorations, and feedback stay stored locally on your device. '
                              'Deep Focus permissions (Usage Access & Overlay) are used strictly '
                              'to detect and pause distracting apps during active sessions.',
                            ),
                          ),
                          const SizedBox(height: 10),
                          _navRow(
                            icon: Icons.card_giftcard_rounded,
                            title: l10n.t('about_us'),
                            onTap: () => _showInfoSheet(
                              context,
                              l10n.t('about_us'),
                              'Kapibrew is a cozy Rust + Flutter Pomodoro studio with Kapi the Capybara. '
                              'Every sound, chart, decor slot, and companion skin is earned freely through '
                              'your real focus sessions—with zero subscriptions or paywalls.',
                            ),
                          ),
                          const SizedBox(height: 10),
                          _navRow(
                            icon: Icons.help_outline_rounded,
                            title: l10n.t('faq'),
                            onTap: () => _showInfoSheet(
                              context,
                              l10n.t('faq'),
                              '• Focus >= 5 min to craft an artisan matcha drink or pastry.\n'
                              '• Longer sessions craft higher-tier rewards with more Bamboo Leaves & Golden Yuzu.\n'
                              '• Open the Bakery Box to Ship Orders and collect your earned currencies.\n'
                              '• Customize all 13 room slots, outer room cases, and Capybara companions in Decor.',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: -18,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: KapiColors.matchaLight,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: KapiColors.inkEspresso,
                            width: 2.2,
                          ),
                        ),
                        child: Text(
                          l10n.t('settings'),
                          style: const TextStyle(
                            color: KapiColors.inkEspresso,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -6,
                    top: -10,
                    child: KapiCloseButton(
                      onTap: () {
                        controller.playTapFeedback();
                        Navigator.of(context).pop();
                      },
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

  Widget _topToggleCard({
    required String title,
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        controller.playTapFeedback();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: enabled ? const Color(0xFFDDEAA6) : KapiColors.oatSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: enabled ? KapiColors.matchaDeep : KapiColors.warmSand,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: KapiColors.inkEspresso,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            Icon(icon, color: KapiColors.yuzuDeep, size: 32),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: enabled ? KapiColors.matchaMain : KapiColors.warmSand,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                enabled ? 'ON' : 'OFF',
                style: TextStyle(
                  color: enabled ? Colors.white : KapiColors.inkCocoa,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _switchRow({
    required IconData icon,
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: KapiColors.oatSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: KapiColors.inkEspresso),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: KapiColors.inkEspresso,
                fontWeight: FontWeight.w800,
                fontSize: 14.5,
              ),
            ),
          ),
          _pillSwitch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }

  Widget _pillSwitch({
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return GestureDetector(
      onTap: () {
        controller.playTapFeedback();
        onChanged(!value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 68,
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: value ? KapiColors.matchaMain : KapiColors.warmSand,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment:
              value ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (value)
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
            if (!value)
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
    );
  }

  Widget _navRow({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: () {
        controller.playTapFeedback();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: KapiColors.oatSurface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Icon(icon, color: KapiColors.inkEspresso),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: KapiColors.inkEspresso,
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: KapiColors.inkCocoa,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.play_arrow_rounded, color: KapiColors.yuzuDeep),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleDeepFocus(
    BuildContext context,
    AppSettings s,
    bool enable,
  ) async {
    if (!enable) {
      await controller.updateSettings(s.copyWith(deepFocusEnabled: false));
      return;
    }
    final status = await controller.native.getPermissionsStatus();
    if (status.deepFocusReady) {
      await controller.updateSettings(s.copyWith(deepFocusEnabled: true));
      return;
    }
    if (!context.mounted) return;
    await showDeepFocusPermissionDialog(context, controller);
  }

  Future<void> _showLanguageDialog(BuildContext context, AppSettings s) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KapiColors.creamPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('English'),
              trailing: s.language == 'en'
                  ? const Icon(Icons.check_circle, color: KapiColors.matchaDeep)
                  : null,
              onTap: () {
                controller.updateSettings(s.copyWith(language: 'en'));
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Bahasa Indonesia'),
              trailing: s.language == 'id'
                  ? const Icon(Icons.check_circle, color: KapiColors.matchaDeep)
                  : null,
              onTap: () {
                controller.updateSettings(s.copyWith(language: 'id'));
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFeedbackModal(BuildContext context) async {
    final tc = TextEditingController();
    var category = 'Suggest a feature';
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Dialog(
          backgroundColor: Colors.transparent,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 44, 20, 20),
                decoration: BoxDecoration(
                  color: KapiColors.creamPaper,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: KapiColors.inkEspresso, width: 2.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Feedback',
                      style: TextStyle(
                        color: KapiColors.inkEspresso,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Share ideas to make Kapibrew even cozier',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: KapiColors.inkCocoa,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      value: category,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: KapiColors.oatSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Suggest a feature',
                          child: Text('Suggest a feature'),
                        ),
                        DropdownMenuItem(
                          value: 'Report a bug',
                          child: Text('Report a bug'),
                        ),
                        DropdownMenuItem(
                          value: 'Decor idea',
                          child: Text('Decor idea'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setLocal(() => category = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: tc,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'What would make your focus studio better?',
                        filled: true,
                        fillColor: KapiColors.oatSurface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    KapiPillowButton(
                      width: 170,
                      label: 'Send',
                      onTap: () {
                        controller.submitFeedback(category, tc.text);
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
              ),
              Positioned(
                top: -54,
                left: 0,
                right: 0,
                child: Center(
                  child: CapybaraCharacter(
                    skinId: controller.state.activeSkin,
                    pose: CapybaraPose.write,
                    size: 92,
                  ),
                ),
              ),
              Positioned(
                right: -4,
                top: -6,
                child: KapiCloseButton(onTap: () => Navigator.pop(ctx)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showInfoSheet(
    BuildContext context,
    String title,
    String body,
  ) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KapiColors.creamPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(body, style: const TextStyle(height: 1.45)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

Future<void> showDeepFocusPermissionDialog(
  BuildContext context,
  AppController controller,
) async {
  await showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enable Deep Focus blocking?',
              style: TextStyle(
                color: KapiColors.inkEspresso,
                fontSize: 21,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F7EA),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Usage access',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const Text(
                    'Detect which app you open during Deep Focus.',
                    style: TextStyle(color: KapiColors.inkCocoa, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: controller.native.openUsageAccessSettings,
                    child: const Text('Grant Usage Access'),
                  ),
                  const Divider(height: 20),
                  const Text(
                    'Display over other apps',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const Text(
                    'Show the focus guard overlay over distracting apps.',
                    style: TextStyle(color: KapiColors.inkCocoa, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: controller.native.openOverlaySettings,
                    child: const Text('Grant Display Over Apps'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'App usage is checked only during your focus session and stays on this device. '
              'Essential system apps and your Allowed Apps list remain accessible.',
              style: TextStyle(color: KapiColors.inkCocoa, fontSize: 12.5),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: KapiColors.matchaDeep,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                onPressed: () async {
                  final st = await controller.native.getPermissionsStatus();
                  if (st.deepFocusReady) {
                    await controller.updateSettings(
                      controller.state.settings.copyWith(deepFocusEnabled: true),
                    );
                  } else {
                    controller.showToast(
                      'Grant both permissions to activate Deep Focus blocking.',
                    );
                  }
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Verify & Enable'),
              ),
            ),
            Center(
              child: TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<void> showAllowedAppsPicker(
  BuildContext context,
  AppController controller,
) async {
  final apps = await controller.native.getInstalledApps();
  if (!context.mounted) return;
  final selected = Set<String>.from(controller.state.settings.allowedPackages);
  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        backgroundColor: KapiColors.creamPaper,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Allowed Apps During Deep Focus',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17),
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 360,
          child: apps.isEmpty
              ? const Center(
                  child: Text(
                    'Installed launcher apps will appear here on Android devices.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: apps.length,
                  itemBuilder: (_, idx) {
                    final app = apps[idx];
                    final checked = selected.contains(app.packageName);
                    return CheckboxListTile(
                      value: checked,
                      secondary: app.iconBase64.isEmpty
                          ? const Icon(Icons.android)
                          : Image.memory(
                              base64Decode(app.iconBase64),
                              width: 30,
                              height: 30,
                            ),
                      title: Text(app.label),
                      subtitle: Text(
                        app.packageName,
                        style: const TextStyle(fontSize: 11),
                      ),
                      onChanged: (v) {
                        setLocal(() {
                          if (v == true) {
                            selected.add(app.packageName);
                          } else {
                            selected.remove(app.packageName);
                          }
                        });
                      },
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              controller.updateSettings(
                controller.state.settings.copyWith(
                  allowedPackages: selected.toList()..sort(),
                ),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    ),
  );
}
