import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapibrew/core/app_controller.dart';
import 'package:kapibrew/core/models.dart';
import 'package:kapibrew/core/native_bridge.dart';
import 'package:kapibrew/main.dart';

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
  Future<void> cancelTimerNotification(String kind) async {}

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
  testWidgets('Full Rust FFI flow renders onboarding, home, stats, and setup', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tmp = Directory.systemTemp.createTempSync('kapibrew_test_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    await tester.runAsync(() => ctrl.initialize(overrideDir: tmp.path));

    await tester.pumpWidget(KapibrewApp(controller: ctrl));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('A cozy studio opening'), findsOneWidget);

    ctrl.completeOnboarding('YuzuKapi');
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('YuzuKapi'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Decor'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);

    await tester.tap(find.text('Stats'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Fresh Notebook'), findsOneWidget);

    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Deep Focus Mode'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    ctrl.dispose();
    tmp.deleteSync(recursive: true);
  });

  test('Bakery box shipping and decor purchase work via Rust FFI', () {
    final tmp = Directory.systemTemp.createTempSync('kapibrew_econ_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    final state = ctrl.rust.init('${tmp.path}/state.json', '2026-10-27');
    expect(state.onboarded, false);
    ctrl.rust.completeOnboarding('Kapi', '2026-10-27');

    final outcome = ctrl.rust.recordSession(
      startedAtMs: 1000,
      endedAtMs: 1501000,
      dateKey: '2026-10-27',
      hour: 10,
      mode: TimerMode.countDown,
      targetSec: 1500,
      actualSec: 1500,
      completed: true,
    );
    expect(outcome.session.completed, true);
    expect(outcome.trayItem?.tierId, 'boba_latte');

    final shipped = ctrl.rust.shipTray();
    expect(shipped.leavesGained, 45);
    expect(shipped.yuzuGained, 8);

    final afterDecor = ctrl.rust.buyOrEquipDecor('slot1_oat');
    expect(afterDecor.equippedDecor[1], 'slot1_oat');
    expect(afterDecor.leaves, 10);

    ctrl.dispose();
    tmp.deleteSync(recursive: true);
  });
}
