import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'models.dart';

class NativeBridge {
  static const MethodChannel _ch = MethodChannel(
    'com.fathirramadhan.kapibrew/native',
  );

  bool get _isAndroid => Platform.isAndroid;

  Future<PermissionStatus> getPermissionsStatus() async {
    if (!_isAndroid) {
      return const PermissionStatus(
        usageAccess: false,
        overlay: false,
        notifications: true,
        exactAlarm: true,
      );
    }
    try {
      final raw = await _ch.invokeMethod<Map>('getPermissionsStatus');
      final m = Map<String, dynamic>.from(raw ?? {});
      return PermissionStatus(
        usageAccess: m['usageAccess'] == true,
        overlay: m['overlay'] == true,
        notifications: m['notifications'] == true,
        exactAlarm: m['exactAlarm'] == true,
      );
    } catch (_) {
      return const PermissionStatus(
        usageAccess: false,
        overlay: false,
        notifications: false,
        exactAlarm: false,
      );
    }
  }

  Future<void> openUsageAccessSettings() async {
    if (!_isAndroid) return;
    await _ch.invokeMethod('openUsageAccessSettings');
  }

  Future<void> openOverlaySettings() async {
    if (!_isAndroid) return;
    await _ch.invokeMethod('openOverlaySettings');
  }

  Future<void> openAlarmSettings() async {
    if (!_isAndroid) return;
    await _ch.invokeMethod('openAlarmSettings');
  }

  Future<void> requestNotificationPermission() async {
    if (!_isAndroid) return;
    await _ch.invokeMethod('requestNotificationPermission');
  }

  Future<List<InstalledAppInfo>> getInstalledApps() async {
    if (!_isAndroid) return const [];
    try {
      final raw = await _ch.invokeMethod<List>('getInstalledApps');
      if (raw == null) return const [];
      return raw.map((e) {
        final m = Map<String, dynamic>.from(e as Map);
        return InstalledAppInfo(
          packageName: m['packageName'] as String? ?? '',
          label: m['label'] as String? ?? '',
          iconBase64: m['iconBase64'] as String? ?? '',
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> setKeepScreenOn(bool enabled) async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('setKeepScreenOn', {'enabled': enabled});
    } catch (_) {}
  }

  Future<void> triggerHaptic({bool heavy = false}) async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('triggerHaptic', {
        'kind': heavy ? 'heavy' : 'light',
      });
    } catch (_) {}
  }

  Future<bool> startDeepFocus({
    required List<String> allowedPackages,
    required int endEpochMs,
  }) async {
    if (!_isAndroid) return false;
    try {
      final res = await _ch.invokeMethod<bool>('startDeepFocus', {
        'allowedPackages': allowedPackages,
        'endEpochMs': endEpochMs,
      });
      return res == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopDeepFocus() async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('stopDeepFocus');
    } catch (_) {}
  }

  Future<void> scheduleTimerNotification({
    required String kind,
    required int triggerAtMs,
    required String title,
    required String body,
  }) async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('scheduleTimerNotification', {
        'kind': kind,
        'triggerAtMs': triggerAtMs,
        'title': title,
        'body': body,
      });
    } catch (_) {}
  }

  Future<void> cancelTimerNotification(String kind) async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('cancelTimerNotification', {'kind': kind});
    } catch (_) {}
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('scheduleDailyReminder', {
        'hour': hour,
        'minute': minute,
        'title': title,
        'body': body,
      });
    } catch (_) {}
  }

  Future<void> cancelDailyReminder() async {
    if (!_isAndroid) return;
    try {
      await _ch.invokeMethod('cancelDailyReminder');
    } catch (_) {}
  }
}

class KapibrewAudioEngine {
  static const List<String> ambientKeys = [
    'rain',
    'keyboard',
    'forest',
    'brown_noise',
    'cafe_whisk',
  ];

  static AudioContext _mixAudioContext({required bool stayAwake}) {
    return AudioContextConfig(
      focus: AudioContextConfigFocus.mixWithOthers,
      stayAwake: stayAwake,
    ).build();
  }

  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _sfxPlayer = AudioPlayer();
  final Map<String, AudioPlayer> _ambientPlayers = {};
  Future<void>? _initFuture;
  bool _disposed = false;
  bool _bgmPlaying = false;
  bool _ambientActive = false;

  bool _desiredBgmPlay = false;
  Future<void> _bgmChain = Future.value();
  StreamSubscription<PlayerState>? _bgmStateSub;

  Future<void> init() {
    if (_disposed) return Future.value();
    return _initFuture ??= _performInit();
  }

  Future<void> _performInit() async {
    try {
      final mediaCtx = _mixAudioContext(stayAwake: true);
      final sfxCtx = _mixAudioContext(stayAwake: false);
      await AudioPlayer.global.setAudioContext(mediaCtx);

      await _bgmPlayer.setAudioContext(mediaCtx);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.32);
      _bgmStateSub ??= _bgmPlayer.onPlayerStateChanged.listen((state) {
        if (!_disposed &&
            _desiredBgmPlay &&
            (state == PlayerState.stopped || state == PlayerState.completed)) {
          _bgmPlaying = false;
          _bgmChain = _bgmChain.then((_) => _applyBgmSync());
        }
      });

      await _sfxPlayer.setAudioContext(sfxCtx);
      await _sfxPlayer.setReleaseMode(ReleaseMode.stop);

      for (final key in ambientKeys) {
        final p = AudioPlayer();
        await p.setAudioContext(mediaCtx);
        await p.setReleaseMode(ReleaseMode.loop);
        _ambientPlayers[key] = p;
      }
    } catch (_) {
      _initFuture = null;
    }
  }

  Future<void> syncBgm({
    required bool enabled,
    required bool appForeground,
    required bool allowBackground,
  }) {
    _desiredBgmPlay = enabled && (appForeground || allowBackground);
    _bgmChain = _bgmChain.then((_) => _applyBgmSync());
    return _bgmChain;
  }

  Future<void> _applyBgmSync() async {
    if (_disposed) return;
    await init();
    if (_disposed) return;
    final shouldPlay = _desiredBgmPlay;
    try {
      if (shouldPlay && (!_bgmPlaying || _bgmPlayer.state != PlayerState.playing)) {
        if (_bgmPlayer.state == PlayerState.paused && _bgmPlayer.source != null) {
          await _bgmPlayer.resume();
        } else {
          await _bgmPlayer.play(AssetSource('audio/bgm_studio.wav'));
        }
        _bgmPlaying = true;
      } else if (!shouldPlay &&
          (_bgmPlaying || _bgmPlayer.state == PlayerState.playing)) {
        await _bgmPlayer.pause();
        _bgmPlaying = false;
      }
    } catch (_) {}
  }

  Future<void> syncAmbients({
    required bool active,
    required Map<String, double> volumes,
  }) async {
    await init();
    _ambientActive = active;
    for (final key in ambientKeys) {
      final p = _ambientPlayers[key];
      if (p == null) continue;
      final vol = (volumes[key] ?? 0.0).clamp(0.0, 1.0);
      try {
        if (active && vol > 0.02) {
          await p.setVolume(vol);
          if (p.state != PlayerState.playing) {
            await p.play(AssetSource('audio/$key.wav'));
          }
        } else {
          if (p.state == PlayerState.playing) {
            await p.pause();
          }
        }
      } catch (_) {}
    }
  }

  bool get isAmbientActive => _ambientActive;

  Future<void> playSfx(String name, {required bool enabled}) async {
    if (!enabled || _disposed) return;
    await init();
    if (_disposed) return;
    try {
      await _sfxPlayer.stop();
      await _sfxPlayer.play(AssetSource('audio/$name.wav'));
    } catch (_) {}
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _bgmStateSub?.cancel();
      await _bgmPlayer.dispose();
      await _sfxPlayer.dispose();
      for (final p in _ambientPlayers.values) {
        await p.dispose();
      }
    } catch (_) {}
  }
}
