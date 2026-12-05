import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapibrew/core/app_controller.dart';
import 'package:kapibrew/core/models.dart';
import 'package:kapibrew/core/native_bridge.dart';
import 'package:kapibrew/main.dart';
import 'package:kapibrew/modals/stats_modal.dart';
import 'package:kapibrew/screens/focus_active_screen.dart';

class _SilentAudio extends KapibrewAudioEngine {
  @override
  Future<void> init() async {}

  @override
  Future<void> syncBgm({
    required bool enabled,
    required bool appForeground,
    required bool allowBackground,
  }) async {}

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

  @override
  Future<PermissionStatus> getPermissionsStatus() async =>
      const PermissionStatus(
        usageAccess: true,
        overlay: true,
        notifications: true,
        exactAlarm: true,
      );

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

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
  }) async {}

  @override
  Future<void> cancelDailyReminder() async {}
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

      // Open Ambient Mixer dialog and complete focus -> stale dialog must close automatically!
      await tester.tap(find.text('Ambient'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Mix cozy sounds freely while focusing'), findsOneWidget);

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
}
