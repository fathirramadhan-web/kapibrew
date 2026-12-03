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

  AudioPlayer? _bgmPlayer;
  AudioPlayer? _sfxPlayer;
  final Map<String, AudioPlayer> _ambientPlayers = {};
  final Map<String, StreamSubscription<PlayerState>> _ambientSubs = {};
  Future<void>? _initFuture;
  bool _disposed = false;
  bool _bgmPlaying = false;
  bool _ambientActive = false;

  bool _desiredBgmPlay = false;
  Future<void> _bgmChain = Future.value();
  StreamSubscription<PlayerState>? _bgmStateSub;

  bool _desiredAmbientActive = false;
  Map<String, double> _desiredAmbientVolumes = const {};
  Future<void> _ambientChain = Future.value();
  final Set<String> _ambientPlayingKeys = {};

  Future<void> init() {
    if (_disposed) return Future.value();
    return _initFuture ??= _performInit();
  }

  Future<void> _performInit() async {
    try {
      final mediaCtx = _mixAudioContext(stayAwake: true);
      final sfxCtx = _mixAudioContext(stayAwake: false);
      await AudioPlayer.global.setAudioContext(mediaCtx);

      final bgm = _bgmPlayer ??= AudioPlayer();
      await bgm.setAudioContext(mediaCtx);
      await bgm.setReleaseMode(ReleaseMode.loop);
      await bgm.setVolume(0.32);
      _bgmStateSub ??= bgm.onPlayerStateChanged.listen((state) {
        if (!_disposed &&
            _desiredBgmPlay &&
            (state == PlayerState.stopped || state == PlayerState.completed)) {
          _bgmPlaying = false;
          _bgmChain = _bgmChain.then((_) => _applyBgmSync());
        }
      });

      final sfx = _sfxPlayer ??= AudioPlayer();
      await sfx.setAudioContext(sfxCtx);
      await sfx.setReleaseMode(ReleaseMode.stop);

      for (final key in ambientKeys) {
        final p = AudioPlayer();
        await p.setAudioContext(mediaCtx);
        await p.setReleaseMode(ReleaseMode.loop);
        _ambientPlayers[key] = p;
        _ambientSubs[key] = p.onPlayerStateChanged.listen((state) {
          if (!_disposed &&
              _desiredAmbientActive &&
              (_desiredAmbientVolumes[key] ?? 0.0) > 0.02 &&
              (state == PlayerState.stopped || state == PlayerState.completed)) {
            _ambientPlayingKeys.remove(key);
            _ambientChain = _ambientChain.then((_) => _applyAmbientSync());
          }
        });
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
    final bgm = _bgmPlayer;
    if (bgm == null) return;
    final shouldPlay = _desiredBgmPlay;
    try {
      if (shouldPlay && (!_bgmPlaying || bgm.state != PlayerState.playing)) {
        if (bgm.state == PlayerState.paused && bgm.source != null) {
          await bgm.resume();
        } else {
          await bgm.play(AssetSource('audio/bgm_studio.wav'));
        }
        _bgmPlaying = true;
      } else if (!shouldPlay &&
          (_bgmPlaying || bgm.state == PlayerState.playing)) {
        await bgm.pause();
        _bgmPlaying = false;
      }
    } catch (_) {}
  }

  Future<void> syncAmbients({
    required bool active,
    required Map<String, double> volumes,
  }) {
    _desiredAmbientActive = active;
    _desiredAmbientVolumes = Map<String, double>.from(volumes);
    _ambientChain = _ambientChain.then((_) => _applyAmbientSync());
    return _ambientChain;
  }

  Future<void> _applyAmbientSync() async {
    if (_disposed) return;
    await init();
    if (_disposed) return;
    final active = _desiredAmbientActive;
    final volumes = _desiredAmbientVolumes;
    _ambientActive = active;
    for (final key in ambientKeys) {
      if (_disposed) return;
      final p = _ambientPlayers[key];
      if (p == null) continue;
      final vol = (volumes[key] ?? 0.0).clamp(0.0, 1.0);
      try {
        if (active && vol > 0.02) {
          await p.setVolume(vol);
          if (!_ambientPlayingKeys.contains(key) ||
              p.state != PlayerState.playing) {
            if (p.state == PlayerState.paused && p.source != null) {
              await p.resume();
            } else {
              await p.play(AssetSource('audio/$key.wav'));
            }
            _ambientPlayingKeys.add(key);
          }
        } else {
          if (_ambientPlayingKeys.contains(key) ||
              p.state == PlayerState.playing) {
            await p.pause();
          }
          _ambientPlayingKeys.remove(key);
        }
      } catch (_) {}
    }
  }

  bool get isAmbientActive => _ambientActive;

  Future<void> playSfx(String name, {required bool enabled}) async {
    if (!enabled || _disposed) return;
    await init();
    if (_disposed) return;
    final sfx = _sfxPlayer;
    if (sfx == null) return;
    try {
      await sfx.stop();
      await sfx.play(AssetSource('audio/$name.wav'));
    } catch (_) {}
  }

  Future<void> dispose() async {
    _disposed = true;
    try {
      await _bgmStateSub?.cancel();
      for (final sub in _ambientSubs.values) {
        await sub.cancel();
      }
      _ambientSubs.clear();
      await _bgmPlayer?.dispose();
      await _sfxPlayer?.dispose();
      for (final p in _ambientPlayers.values) {
        await p.dispose();
      }
      _ambientPlayers.clear();
    } catch (_) {}
  }
}
