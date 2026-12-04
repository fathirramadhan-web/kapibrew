import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapibrew/core/app_controller.dart';
import 'package:kapibrew/core/models.dart';
import 'package:kapibrew/core/native_bridge.dart';
import 'package:kapibrew/modals/stats_modal.dart';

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
}
