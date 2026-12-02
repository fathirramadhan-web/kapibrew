import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kapibrew/core/app_controller.dart';
import 'package:kapibrew/core/models.dart';
import 'package:kapibrew/core/native_bridge.dart';

class _TestAudioCache extends AudioCache {
  final String dirPath;
  _TestAudioCache(this.dirPath);

  @override
  Future<String> getTempDir() async => dirPath;
}

class _FakePlayerState {
  final String id;
  String? url;
  double volume = 1.0;
  String releaseMode = 'ReleaseMode.release';
  int audioFocus = 1; // Android default AUDIOFOCUS_GAIN
  bool stayAwake = false;
  bool playing = false;
  bool prepared = false;
  _FakePlayerState(this.id);
}

class _FakeAndroidAudioHarness {
  final Map<String, _FakePlayerState> players = {};
  final List<String> calls = [];
  int defaultAudioFocus = 1;

  void install() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (call) async {
        calls.add('global.${call.method}');
        if (call.method == 'init') {
          players.clear();
        } else if (call.method == 'setAudioContext') {
          final args = Map<String, dynamic>.from(call.arguments as Map);
          defaultAudioFocus = (args['audioFocus'] as num?)?.toInt() ?? 1;
        }
        return 1;
      },
    );

    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global/events'),
      (call) async => null,
    );

    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        final args = Map<String, dynamic>.from(call.arguments as Map);
        final id = args['playerId'] as String;
        calls.add('${call.method}:$id');

        if (call.method == 'create') {
          final ps = _FakePlayerState(id)..audioFocus = defaultAudioFocus;
          players[id] = ps;
          messenger.setMockMethodCallHandler(
            MethodChannel('xyz.luan/audioplayers/events/$id'),
            (evCall) async => null,
          );
          return 1;
        }

        final p = players[id]!;
        switch (call.method) {
          case 'setReleaseMode':
            p.releaseMode = args['releaseMode'] as String;
            break;
          case 'setVolume':
            p.volume = (args['volume'] as num).toDouble();
            break;
          case 'setAudioContext':
            p.audioFocus = (args['audioFocus'] as num?)?.toInt() ?? 1;
            p.stayAwake = args['stayAwake'] == true;
            break;
          case 'setSourceUrl':
            p.url = args['url'] as String;
            p.prepared = true;
            scheduleMicrotask(() {
              messenger.handlePlatformMessage(
                'xyz.luan/audioplayers/events/$id',
                const StandardMethodCodec().encodeSuccessEnvelope({
                  'event': 'audio.onPrepared',
                  'value': true,
                }),
                (_) {},
              );
            });
            break;
          case 'resume':
            // Simulate Android FocusManager: requesting AUDIOFOCUS_GAIN (non-zero)
            // steals focus and silently pauses all other playing players that
            // hold audio focus (without emitting a Dart event!).
            if (p.audioFocus != 0) {
              for (final other in players.values) {
                if (other.id != p.id && other.playing && other.audioFocus != 0) {
                  other.playing = false;
                }
              }
            }
            p.playing = true;
            break;
          case 'pause':
          case 'stop':
            p.playing = false;
            break;
          case 'release':
          case 'dispose':
            p.playing = false;
            break;
        }
        return 1;
      },
    );
  }

  void uninstall() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global/events'),
      null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      null,
    );
    for (final id in players.keys) {
      messenger.setMockMethodCallHandler(
        MethodChannel('xyz.luan/audioplayers/events/$id'),
        null,
      );
    }
  }

  _FakePlayerState? findByUrlPart(String part) {
    for (final p in players.values) {
      if (p.url != null && p.url!.contains(part)) {
        return p;
      }
    }
    return null;
  }
}

class _MockNativeBridge extends NativeBridge {
  int requestNotifCount = 0;
  int scheduleDailyCount = 0;

  @override
  Future<void> setKeepScreenOn(bool enabled) async {}

  @override
  Future<void> triggerHaptic({bool heavy = false}) async {}

  @override
  Future<void> requestNotificationPermission() async {
    requestNotifCount++;
  }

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
  }) async {
    scheduleDailyCount++;
  }

  @override
  Future<void> cancelDailyReminder() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('BGM stays playing across SFX taps, ambient focus, and inactive lifecycle', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final tmp = Directory.systemTemp.createTempSync('kapibrew_audio_e2e_');
    final origCache = AudioCache.instance;
    AudioCache.instance = _TestAudioCache(tmp.path);
    final harness = _FakeAndroidAudioHarness()..install();
    final native = _MockNativeBridge();

    final ctrl = AppController(nativeBridge: native);
    try {
      await ctrl.initialize(overrideDir: tmp.path);
      final bgm = harness.findByUrlPart('bgm_studio.wav');
      expect(bgm, isNotNull);
      expect(bgm!.playing, isTrue);

      // Tapping UI buttons must NOT stop background music via AudioFocus loss.
      ctrl.playTapFeedback();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bgm.playing, isTrue, reason: 'SFX tap must not stop BGM');

      // Transient inactive lifecycle (permission prompt / shade) must not pause BGM.
      ctrl.didChangeAppLifecycleState(AppLifecycleState.inactive);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bgm.playing, isTrue, reason: 'Inactive state must not pause BGM');

      // Starting focus + ambient must keep BGM playing alongside ambient.
      await ctrl.startFocus(mode: TimerMode.countDown, durationMinutes: 25);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bgm.playing, isTrue, reason: 'Ambient rain must not stop BGM');

      // Pausing app lifecycle pauses BGM when background playback is disabled,
      // and resuming brings it back cleanly.
      ctrl.didChangeAppLifecycleState(AppLifecycleState.paused);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bgm.playing, isFalse);
      ctrl.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      expect(bgm.playing, isTrue);

      // Simulate unexpected completion event in loop mode -> BGM auto-recovers.
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        'xyz.luan/audioplayers/events/${bgm.id}',
        const StandardMethodCodec().encodeSuccessEnvelope({
          'event': 'audio.onComplete',
        }),
        (_) {},
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(bgm.playing, isTrue, reason: 'BGM must recover from unexpected complete');

      // Unrelated settings change while reminders are enabled must not trigger
      // repeated permission requests.
      await ctrl.updateSettings(ctrl.state.settings.copyWith(reminderEnabled: true));
      final beforeCount = native.requestNotifCount;
      await ctrl.updateSettings(ctrl.state.settings.copyWith(hapticEnabled: false));
      expect(native.requestNotifCount, beforeCount);
    } finally {
      ctrl.dispose();
      harness.uninstall();
      AudioCache.instance = origCache;
      debugDefaultTargetPlatformOverride = null;
      tmp.deleteSync(recursive: true);
    }
  });
}
