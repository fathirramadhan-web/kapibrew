import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapibrew/core/app_controller.dart';
import 'package:kapibrew/core/models.dart';
import 'package:kapibrew/core/native_bridge.dart';
import 'package:kapibrew/core/theme.dart';
import 'package:kapibrew/main.dart';
import 'package:kapibrew/modals/bakery_box_modal.dart';
import 'package:kapibrew/modals/decor_modal.dart';
import 'package:kapibrew/modals/profile_and_settings_modals.dart';
import 'package:kapibrew/modals/stats_modal.dart';
import 'package:kapibrew/screens/focus_active_screen.dart';
import 'package:kapibrew/screens/home_screen.dart';

class _SilentAudio extends KapibrewAudioEngine {
  bool? lastBgmEnabled;
  bool? lastAllowBackground;
  int syncBgmCount = 0;

  @override
  Future<void> init() async {}

  @override
  Future<void> syncBgm({
    required bool enabled,
    required bool appForeground,
    required bool allowBackground,
  }) async {
    syncBgmCount++;
    lastBgmEnabled = enabled;
    lastAllowBackground = allowBackground;
  }

  @override
  Future<void> syncAmbients({
    required bool active,
    required Map<String, double> volumes,
  }) async {}

  @override
  Future<void> playSfx(String name, {required bool enabled}) async {}

  @override
  Future<void> dispose() async {}
}

class _StubNative extends NativeBridge {
  final List<String> cancelledKinds = [];
  bool keepScreenOn = false;
  int scheduledReminderCount = 0;
  int cancelledReminderCount = 0;
  int? lastReminderHour;

  @override
  Future<PermissionStatus> getPermissionsStatus() async =>
      const PermissionStatus(
        usageAccess: true,
        overlay: true,
        notifications: true,
        exactAlarm: true,
      );

  @override
  Future<void> setKeepScreenOn(bool enabled) async {
    keepScreenOn = enabled;
  }

  @override
  Future<void> triggerHaptic({bool heavy = false}) async {}

  @override
  Future<void> requestNotificationPermission() async {}

  @override
  Future<void> scheduleTimerNotification({
    required String kind,
    required int triggerAtMs,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancelTimerNotification(String kind) async {
    cancelledKinds.add(kind);
  }

  @override
  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    scheduledReminderCount++;
    lastReminderHour = hour;
  }

  @override
  Future<void> cancelDailyReminder() async {
    cancelledReminderCount++;
  }
}

void main() {
  testWidgets('Stats Day chart includes odd-hour sessions and Month/Year tabs keep current streak without 360dp overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1560); // 360x780 logical
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tmp = Directory.systemTemp.createTempSync('kapibrew_stats_e2e_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    try {
      await tester.runAsync(() async {
        await ctrl.initialize(overrideDir: tmp.path);
        ctrl.completeOnboarding('Kapi');
        final today = ctrl.todayIso();
        // Record focus sessions on odd hours (09:00 = 25m, 15:00 = 15m).
        ctrl.rust.recordSession(
          startedAtMs: 1000,
          endedAtMs: 1501000,
          dateKey: today,
          hour: 9,
          mode: TimerMode.countDown,
          targetSec: 1500,
          actualSec: 1500,
          completed: true,
        );
        ctrl.rust.recordSession(
          startedAtMs: 2000000,
          endedAtMs: 2900000,
          dateKey: today,
          hour: 15,
          mode: TimerMode.countDown,
          targetSec: 900,
          actualSec: 900,
          completed: true,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          home: StatsModal(controller: ctrl, onStartFocus: () {}),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(StatsModal), findsOneWidget);

      // Switch to Day tab.
      await tester.tap(find.text('Day'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Odd-hour sessions (09:00 = 25m, 15:00 = 15m) MUST appear in the Day chart!
      expect(
        find.text('25'),
        findsOneWidget,
        reason: '09:00 session (25 min) must not be dropped in Day bar chart',
      );
      expect(
        find.text('15'),
        findsOneWidget,
        reason: '15:00 session (15 min) must not be dropped in Day bar chart',
      );

      // Switch to Month tab and verify Current Streak stays 1d (not 0d).
      await tester.tap(find.text('Month'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('1d'), findsWidgets);

      // Switch to Year tab and verify no overflow and streak stays 1d.
      await tester.tap(find.text('Year'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('1d'), findsWidgets);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    } finally {
      ctrl.dispose();
      tmp.deleteSync(recursive: true);
    }
  });

  testWidgets('Hold-to-stop does not reset at 500ms, stale focus dialogs auto-close on finish, break alarm cancels on new focus, and full tray shows accurate message', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tmp = Directory.systemTemp.createTempSync('kapibrew_focus_flow_');
    final native = _StubNative();
    var fakeNow = DateTime(2026, 12, 5, 10, 0, 0);
    final ctrl = AppController(
      nativeBridge: native,
      audioEngine: _SilentAudio(),
      clock: () => fakeNow,
    );
    try {
      await tester.runAsync(() async {
        await ctrl.initialize(overrideDir: tmp.path);
        ctrl.completeOnboarding('Kapi');
        // Fill all 6 tray slots to test trayWasFull message later.
        for (var i = 0; i < 6; i++) {
          ctrl.rust.recordSession(
            startedAtMs: i * 100000,
            endedAtMs: i * 100000 + 300000,
            dateKey: ctrl.todayIso(),
            hour: 10,
            mode: TimerMode.countUp,
            targetSec: 0,
            actualSec: 300,
            completed: true,
          );
        }
        // Start a break and then start a new focus -> break notification must be cancelled!
        await ctrl.startBreak(5);
        native.cancelledKinds.clear();
        await ctrl.startFocus(mode: TimerMode.countDown, durationMinutes: 5);
      });
      expect(native.cancelledKinds, contains('break'));

      await tester.pumpWidget(KapibrewApp(controller: ctrl, skipSplash: true));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(FocusActiveScreen), findsOneWidget);

      // Verify hold-to-stop advances continuously past 500ms without resetting to 0.
      final holdTarget = find.textContaining('Hold To');
      final gesture = await tester.startGesture(tester.getCenter(holdTarget));
      await tester.pump(const Duration(milliseconds: 650));
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(
        bar.value,
        greaterThan(0.45),
        reason: 'Hold progress must not reset when long-press threshold passes at 500ms',
      );
      await gesture.up();
      await tester.pump();

      // Open Ambient Mixer dialog and verify Done button fits cleanly without clipping, then complete focus.
      await tester.tap(find.text('Ambient'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Mix cozy sounds freely while focusing'), findsOneWidget);
      final doneRect = tester.getRect(find.widgetWithText(KapiPillowButton, 'Done'));
      final dialogRect = tester.getRect(find.byType(Dialog));
      expect(doneRect.bottom, lessThanOrEqualTo(dialogRect.bottom));
      expect(tester.takeException(), isNull);

      // Advance clock past 5 minutes and tick -> focus finishes while dialog was open.
      fakeNow = fakeNow.add(const Duration(minutes: 5, seconds: 1));
      await tester.runAsync(() async {
        ctrl.tickForTest();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(
        find.text('Mix cozy sounds freely while focusing'),
        findsNothing,
        reason: 'Dialog must auto-dismiss when focus finishes',
      );
      expect(find.byType(FocusResultScreen), findsOneWidget);
      expect(
        find.textContaining('Bakery Box is full (6/6)'),
        findsOneWidget,
        reason: 'Full tray result must not claim treat was added to box',
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    } finally {
      ctrl.dispose();
      tmp.deleteSync(recursive: true);
    }
  });

  testWidgets('Compact 360dp screens render HomeScreen, ProfileModal (EN/ID), and BakeryBoxModal without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1280); // 360x640 logical dp
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tmp = Directory.systemTemp.createTempSync('kapibrew_compact_ui_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    try {
      await tester.runAsync(() async {
        await ctrl.initialize(overrideDir: tmp.path);
        for (var i = 0; i < 6; i++) {
          ctrl.rust.recordSession(
            startedAtMs: i * 100000,
            endedAtMs: i * 100000 + 600000,
            dateKey: '2026-12-06',
            hour: 9,
            mode: TimerMode.countDown,
            targetSec: 600,
            actualSec: 600,
            completed: true,
          );
        }
        ctrl.completeOnboarding('MatchaCapybaraStudio');
      });

      await tester.pumpWidget(
        MaterialApp(home: HomeScreen(controller: ctrl)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('MatchaCapybaraStudio'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(home: ProfileModal(controller: ctrl)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      await tester.runAsync(() async {
        await ctrl.updateSettings(ctrl.state.settings.copyWith(language: 'id'));
      });
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        MaterialApp(home: BakeryBoxModal(controller: ctrl)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    } finally {
      ctrl.dispose();
      tmp.deleteSync(recursive: true);
    }
  });

  testWidgets('DecorStudioModal system back exits preview cleanly instead of leaving stale preview state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(720, 1560); // 360x780 logical dp
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tmp = Directory.systemTemp.createTempSync('kapibrew_decor_back_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    try {
      await tester.runAsync(() async {
        await ctrl.initialize(overrideDir: tmp.path);
        ctrl.completeOnboarding('Kapi');
      });

      await tester.pumpWidget(KapibrewApp(controller: ctrl, skipSplash: true));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Decor'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(DecorStudioModal), findsOneWidget);

      // Select Case tab and pick an unequipped case so Preview button appears.
      await tester.tap(find.text('Case'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.text('Sakura Cafe'));
      await tester.pump();

      await tester.tap(find.text('Preview'));
      await tester.pump();
      expect(ctrl.isInPreview, isTrue);
      expect(find.text('Close Preview'), findsOneWidget);

      // Simulate system Back press while Preview mode is active.
      final modalCtx = tester.element(find.byType(DecorStudioModal));
      Navigator.of(modalCtx).maybePop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));

      expect(
        ctrl.isInPreview,
        isFalse,
        reason: 'System back during preview must clear preview state',
      );
      expect(
        find.byType(DecorStudioModal),
        findsOneWidget,
        reason: 'System back during preview should return to Decor Studio before closing it',
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    } finally {
      ctrl.dispose();
      tmp.deleteSync(recursive: true);
    }
  });

  test('Backup restore sanitizes corrupted fields via Rust FFI and syncs BGM, screen-on, reminders, and preview state', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final tmp = Directory.systemTemp.createTempSync('kapibrew_backup_e2e_');
    final native = _StubNative();
    final audio = _SilentAudio();
    final ctrl = AppController(nativeBridge: native, audioEngine: audio);
    try {
      await ctrl.initialize(overrideDir: tmp.path);
      ctrl.completeOnboarding('BackupTest');
      ctrl.startDecorPreview(caseId: 'sakura_blush');
      expect(ctrl.isInPreview, isTrue);

      final exported = jsonDecode(ctrl.rust.exportBackup()) as Map<String, dynamic>;
      exported['active_skin'] = 'bogus_skin';
      final settings = Map<String, dynamic>.from(exported['settings'] as Map);
      settings['music_enabled'] = false;
      settings['play_music_in_background'] = true;
      settings['screen_always_on'] = true;
      settings['reminder_enabled'] = true;
      settings['reminder_hour'] = 21;
      settings['reminder_minute'] = 45;
      exported['settings'] = settings;

      final ok = await ctrl.importBackupFromJson(jsonEncode(exported));
      expect(ok, isTrue);
      expect(ctrl.isInPreview, isFalse);
      expect(ctrl.state.activeSkin, 'cocoa');
      expect(audio.lastBgmEnabled, isFalse);
      expect(audio.lastAllowBackground, isTrue);
      expect(native.keepScreenOn, isTrue);
      expect(native.scheduledReminderCount, 1);
      expect(native.lastReminderHour, 21);

      settings['music_enabled'] = true;
      settings['reminder_enabled'] = false;
      exported['settings'] = settings;
      final ok2 = await ctrl.importBackupFromJson(jsonEncode(exported));
      expect(ok2, isTrue);
      expect(audio.lastBgmEnabled, isTrue);
      expect(native.cancelledReminderCount, 1);
    } finally {
      ctrl.dispose();
      tmp.deleteSync(recursive: true);
    }
  });
}
