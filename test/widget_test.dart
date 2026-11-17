import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapibrew/core/app_controller.dart';
import 'package:kapibrew/core/models.dart';
import 'package:kapibrew/core/native_bridge.dart';
import 'package:kapibrew/main.dart';
import 'package:kapibrew/modals/decor_modal.dart';
import 'package:kapibrew/widgets/capybara_painter.dart';
import 'package:kapibrew/widgets/room_diorama.dart';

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

    await tester.pumpWidget(KapibrewApp(controller: ctrl, skipSplash: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('LoopClip'), findsOneWidget);
    expect(find.text('Clip 1/3'), findsOneWidget);
    expect(find.text('@KapiReel'), findsOneWidget);
    expect(find.textContaining('I want my attention back'), findsNothing);

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Clip 2/3'), findsOneWidget);
    expect(find.text('@NightBoba'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Clip 3/3'), findsOneWidget);
    expect(find.text('@ScrollTrap'), findsOneWidget);

    await tester.tap(find.text('LoopClip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 460));
    expect(find.text('LoopClip'), findsNothing);

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('Mysterious Capybara'), findsOneWidget);
    expect(find.textContaining('I want my attention back'), findsOneWidget);

    await tester.tapAt(const Offset(200, 300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.textContaining('A cozy studio opening'), findsOneWidget);

    ctrl.completeOnboarding('YuzuKapi');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.text('YuzuKapi'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Decor'), findsOneWidget);
    expect(find.text('Stats'), findsOneWidget);

    await tester.tap(find.text('Decor'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));
    expect(find.byType(DecorStudioModal), findsOneWidget);
    expect(find.byType(DecorItemThumbnail), findsWidgets);
    expect(find.byIcon(Icons.chair_rounded), findsNothing);
    await tester.tap(find.text('Case'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(CaseStyleThumbnail), findsWidgets);
    await tester.tap(find.text('Companions'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(CapybaraCharacter), findsWidgets);
    Navigator.of(tester.element(find.byType(DecorStudioModal))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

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

  testWidgets('Loading splash transitions to onboarding and all 13 decor thumbnails render', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1600);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final tmp = Directory.systemTemp.createTempSync('kapibrew_splash_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    await tester.runAsync(() => ctrl.initialize(overrideDir: tmp.path));

    await tester.pumpWidget(KapibrewApp(controller: ctrl));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('KAPIBREW'), findsOneWidget);
    expect(find.text('Brewing your cozy studio...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1900));
    expect(find.text('Brewing your cozy studio...'), findsNothing);
    expect(find.text('LoopClip'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Wrap(
              children: [
                for (int slot = 1; slot <= 13; slot++)
                  DecorItemThumbnail(slot: slot, themeKey: 'oat'),
                for (final cid in const [
                  'natural_bamboo',
                  'sakura_blush',
                  'matcha_moss',
                  'espresso_walnut',
                  'yuzu_arcade',
                  'kapi_cottage',
                ])
                  CaseStyleThumbnail(caseId: cid),
                for (final sid in const [
                  'cocoa',
                  'matcha',
                  'yuzu_latte',
                  'croissant_chef',
                  'red_panda',
                  'boba_bunny',
                ])
                  CapybaraCharacter(
                    skinId: sid,
                    pose: CapybaraPose.idle,
                    size: 62,
                    animate: false,
                  ),
                for (final pose in CapybaraPose.values)
                  CapybaraCharacter(
                    skinId: 'red_panda',
                    pose: pose,
                    size: 64,
                    facingLeft: pose == CapybaraPose.walk,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(DecorItemThumbnail), findsNWidgets(13));
    expect(find.byType(CaseStyleThumbnail), findsNWidgets(6));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    ctrl.dispose();
    tmp.deleteSync(recursive: true);
  });

  test('Catalog exposes 6 cases and 6 companions purchasable via Rust FFI', () {
    final tmp = Directory.systemTemp.createTempSync('kapibrew_variants_');
    final ctrl = AppController(
      nativeBridge: _StubNative(),
      audioEngine: _SilentAudio(),
    );
    ctrl.rust.init('${tmp.path}/state.json', '2026-10-27');
    final snap = ctrl.rust.getCatalog();
    expect(snap.caseStyles.length, 6);
    expect(snap.companionSkins.length, 6);
    expect(
      snap.caseStyles.map((c) => c.id),
      containsAll(['yuzu_arcade', 'kapi_cottage']),
    );
    expect(
      snap.companionSkins.map((s) => s.id),
      containsAll(['croissant_chef', 'red_panda', 'boba_bunny']),
    );

    for (var i = 0; i < 6; i++) {
      ctrl.rust.recordSession(
        startedAtMs: i * 10000000,
        endedAtMs: i * 10000000 + 4500000,
        dateKey: '2026-10-27',
        hour: 10,
        mode: TimerMode.countDown,
        targetSec: 4500,
        actualSec: 4500,
        completed: true,
      );
      ctrl.rust.shipTray();
    }
    var st = ctrl.rust.buyOrEquipCase('yuzu_arcade');
    expect(st.activeCase, 'yuzu_arcade');
    st = ctrl.rust.buyOrEquipSkin('croissant_chef');
    expect(st.activeSkin, 'croissant_chef');
    st = ctrl.rust.buyOrEquipSkin('red_panda');
    expect(st.activeSkin, 'red_panda');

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
