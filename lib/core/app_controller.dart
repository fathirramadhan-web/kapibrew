import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'models.dart';
import 'native_bridge.dart';
import 'rust_bridge.dart';

enum ActivePhase { idle, focus, focusResult, breakSetup, breaking }

class AppController extends ChangeNotifier with WidgetsBindingObserver {
  final RustBridge rust;
  final NativeBridge native;
  final KapibrewAudioEngine audio;
  final DateTime Function() _now;

  late AppState _state;
  late CatalogSnapshot _catalog;
  bool _ready = false;
  String? _toastMessage;
  Timer? _toastTimer;
  Timer? _ticker;

  ActivePhase _phase = ActivePhase.idle;
  TimerMode _activeMode = TimerMode.countDown;
  int _targetSec = 25 * 60;
  int _startedAtMs = 0;
  int _elapsedSec = 0;
  int _focusEpoch = 0;
  bool _deepFocusRunning = false;
  SessionOutcome? _lastOutcome;

  int _breakTargetSec = 5 * 60;
  int _breakStartedAtMs = 0;
  int _breakRemainingSec = 0;

  bool _appForeground = true;
  int? _previewSlot;
  String? _previewItemId;
  String? _previewCaseId;
  String? _previewSkinId;

  AppController({
    RustBridge? rustBridge,
    NativeBridge? nativeBridge,
    KapibrewAudioEngine? audioEngine,
    DateTime Function()? clock,
  })  : rust = rustBridge ?? RustBridge(),
        native = nativeBridge ?? NativeBridge(),
        audio = audioEngine ?? KapibrewAudioEngine(),
        _now = clock ?? DateTime.now;

  bool get ready => _ready;
  AppState get state => _state;
  CatalogSnapshot get catalog => _catalog;
  String? get toastMessage => _toastMessage;
  ActivePhase get phase => _phase;
  TimerMode get activeMode => _activeMode;
  int get targetSec => _targetSec;
  int get elapsedSec => _elapsedSec;
  bool get deepFocusRunning => _deepFocusRunning;
  SessionOutcome? get lastOutcome => _lastOutcome;
  int get breakRemainingSec => _breakRemainingSec;
  int get breakTargetSec => _breakTargetSec;

  bool get isInPreview =>
      _previewItemId != null || _previewCaseId != null || _previewSkinId != null;
  int? get previewSlot => _previewSlot;
  String? get previewItemId => _previewItemId;
  String? get previewCaseId => _previewCaseId;
  String? get previewSkinId => _previewSkinId;

  int get focusDisplaySec {
    if (_activeMode == TimerMode.countUp) {
      return _elapsedSec.clamp(0, 120 * 60);
    }
    return (_targetSec - _elapsedSec).clamp(0, _targetSec);
  }

  bool get inGracePeriod => _phase == ActivePhase.focus && _elapsedSec < 10;
  int get graceSecondsLeft => (10 - _elapsedSec).clamp(0, 10);

  String todayIso([DateTime? dt]) {
    final d = dt ?? _now();
    return '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> initialize({String? overrideDir}) async {
    WidgetsBinding.instance.addObserver(this);
    final dirPath =
        overrideDir ?? (await getApplicationDocumentsDirectory()).path;
    final statePath = '$dirPath/kapibrew_state.json';
    _state = rust.init(statePath, todayIso());
    _catalog = rust.getCatalog();
    _ready = true;
    await native.setKeepScreenOn(_state.settings.screenAlwaysOn);
    await audio.syncBgm(
      enabled: _state.settings.musicEnabled,
      appForeground: _appForeground,
      allowBackground: _state.settings.playMusicInBackground,
    );
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    notifyListeners();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appForeground = true;
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _appForeground = false;
    }
    if (_ready) {
      audio.syncBgm(
        enabled: _state.settings.musicEnabled,
        appForeground: _appForeground,
        allowBackground: _state.settings.playMusicInBackground,
      );
      _onTick();
    }
  }

  @visibleForTesting
  void tickForTest() => _onTick();

  void _onTick() {
    final now = _now().millisecondsSinceEpoch;
    if (_phase == ActivePhase.focus) {
      final elapsed = ((now - _startedAtMs) / 1000).floor().clamp(0, 120 * 60);
      _elapsedSec = elapsed;
      if (_activeMode == TimerMode.countDown && _elapsedSec >= _targetSec) {
        _finishFocus(completed: true);
        return;
      }
      if (_activeMode == TimerMode.countUp && _elapsedSec >= 120 * 60) {
        _finishFocus(completed: true);
        return;
      }
      notifyListeners();
    } else if (_phase == ActivePhase.breaking) {
      final elapsed = ((now - _breakStartedAtMs) / 1000).floor();
      _breakRemainingSec = (_breakTargetSec - elapsed).clamp(0, _breakTargetSec);
      if (_breakRemainingSec <= 0) {
        endBreak(completed: true);
        return;
      }
      notifyListeners();
    }
  }

  void showToast(String msg) {
    _toastTimer?.cancel();
    _toastMessage = msg;
    notifyListeners();
    _toastTimer = Timer(const Duration(seconds: 3), () {
      _toastMessage = null;
      notifyListeners();
    });
  }

  void playTapFeedback() {
    audio.playSfx('sfx_tap', enabled: _state.settings.sfxEnabled);
    if (_state.settings.hapticEnabled) {
      native.triggerHaptic();
    }
  }

  void completeOnboarding(String name) {
    playTapFeedback();
    _state = rust.completeOnboarding(name, todayIso());
    notifyListeners();
  }

  void renameCompanion(String name) {
    playTapFeedback();
    try {
      _state = rust.renameCompanion(name);
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> startFocus({
    required TimerMode mode,
    required int durationMinutes,
  }) async {
    playTapFeedback();
    final token = ++_focusEpoch;
    final wasBreaking = _phase == ActivePhase.breaking || _breakRemainingSec > 0;
    final nowDt = _now();
    _activeMode = mode;
    _targetSec = (durationMinutes.clamp(5, 120)) * 60;
    _startedAtMs = nowDt.millisecondsSinceEpoch;
    _elapsedSec = 0;
    _breakRemainingSec = 0;
    _lastOutcome = null;
    _phase = ActivePhase.focus;

    final updated = _state.settings.copyWith(defaultFocusMin: durationMinutes);
    _state = rust.updateSettings(updated);
    notifyListeners();

    if (wasBreaking) {
      await native.cancelTimerNotification('break');
      if (_focusEpoch != token || _phase != ActivePhase.focus) return;
    }

    await native.requestNotificationPermission();
    if (_focusEpoch != token || _phase != ActivePhase.focus) return;

    final notifyTargetMs = _startedAtMs +
        (mode == TimerMode.countDown ? _targetSec : 120 * 60) * 1000;

    await native.scheduleTimerNotification(
      kind: 'focus',
      triggerAtMs: notifyTargetMs,
      title: '${_state.companionName} finished brewing!',
      body: 'Your focus session is complete. Check your bakery tray!',
    );
    if (_focusEpoch != token || _phase != ActivePhase.focus) {
      await native.cancelTimerNotification('focus');
      return;
    }

    if (_state.settings.deepFocusEnabled) {
      final running = await native.startDeepFocus(
        allowedPackages: _state.settings.allowedPackages,
        endEpochMs: notifyTargetMs,
      );
      if (_focusEpoch != token || _phase != ActivePhase.focus) {
        if (running) await native.stopDeepFocus();
        return;
      }
      _deepFocusRunning = running;
    } else {
      _deepFocusRunning = false;
    }

    await audio.syncAmbients(
      active: true,
      volumes: _state.settings.ambientVolumes,
    );
    if (_focusEpoch != token || _phase != ActivePhase.focus) {
      await audio.syncAmbients(
        active: false,
        volumes: _state.settings.ambientVolumes,
      );
      return;
    }
    notifyListeners();
  }

  Future<void> cancelDuringGracePeriod() async {
    if (!inGracePeriod) return;
    _focusEpoch++;
    playTapFeedback();
    _phase = ActivePhase.idle;
    _elapsedSec = 0;
    notifyListeners();
    await _cleanupFocusServices();
  }

  Future<void> stopFocusEarly() async {
    if (_phase != ActivePhase.focus) return;
    if (inGracePeriod) {
      await cancelDuringGracePeriod();
      return;
    }
    await _finishFocus(completed: false);
  }

  Future<void> completeCountUpSession() async {
    if (_phase != ActivePhase.focus || _activeMode != TimerMode.countUp) return;
    final completed = _elapsedSec >= 5 * 60;
    await _finishFocus(completed: completed);
  }

  Future<void> _finishFocus({required bool completed}) async {
    await _cleanupFocusServices();
    final nowDt = _now();
    final actual = _activeMode == TimerMode.countDown && completed
        ? _targetSec
        : _elapsedSec;

    _lastOutcome = rust.recordSession(
      startedAtMs: _startedAtMs,
      endedAtMs: nowDt.millisecondsSinceEpoch,
      dateKey: todayIso(nowDt),
      hour: nowDt.hour,
      mode: _activeMode,
      targetSec: _activeMode == TimerMode.countDown ? _targetSec : 0,
      actualSec: actual,
      completed: completed,
    );
    _state = _lastOutcome!.state;
    _phase = ActivePhase.focusResult;

    if (_lastOutcome!.session.completed) {
      await audio.playSfx('sfx_brew_done', enabled: _state.settings.sfxEnabled);
      if (_state.settings.hapticEnabled) {
        await native.triggerHaptic(heavy: true);
      }
    } else {
      await audio.playSfx('sfx_fail', enabled: _state.settings.sfxEnabled);
    }
    notifyListeners();
  }

  Future<void> _cleanupFocusServices() async {
    await native.cancelTimerNotification('focus');
    if (_deepFocusRunning) {
      await native.stopDeepFocus();
      _deepFocusRunning = false;
    }
    await audio.syncAmbients(active: false, volumes: _state.settings.ambientVolumes);
  }

  void proceedToBreakSetup() {
    playTapFeedback();
    _phase = ActivePhase.breakSetup;
    notifyListeners();
  }

  Future<void> startBreak(int minutes) async {
    playTapFeedback();
    final mins = minutes.clamp(1, 30);
    _breakTargetSec = mins * 60;
    _breakStartedAtMs = _now().millisecondsSinceEpoch;
    _breakRemainingSec = _breakTargetSec;
    _phase = ActivePhase.breaking;
    _state = rust.updateSettings(_state.settings.copyWith(defaultBreakMin: mins));

    await native.scheduleTimerNotification(
      kind: 'break',
      triggerAtMs: _breakStartedAtMs + _breakTargetSec * 1000,
      title: 'Break time is over!',
      body: '${_state.companionName} is ready for your next focus session.',
    );
    notifyListeners();
  }

  Future<void> endBreak({bool completed = false}) async {
    await native.cancelTimerNotification('break');
    _phase = ActivePhase.idle;
    _breakRemainingSec = 0;
    if (completed) {
      await audio.playSfx('sfx_brew_done', enabled: _state.settings.sfxEnabled);
      showToast('Break complete! Ready to brew again.');
    }
    notifyListeners();
  }

  void returnHomeFromResultOrBreakSetup() {
    playTapFeedback();
    _phase = ActivePhase.idle;
    notifyListeners();
  }

  void shipTray() {
    try {
      final res = rust.shipTray();
      _state = res.state;
      audio.playSfx('sfx_ship', enabled: _state.settings.sfxEnabled);
      if (_state.settings.hapticEnabled) {
        native.triggerHaptic(heavy: true);
      }
      if (res.leavesGained > 0 || res.yuzuGained > 0) {
        showToast(
          'Order shipped! +${res.leavesGained} Leaves, +${res.yuzuGained} Golden Yuzu',
        );
      } else {
        showToast('Tray cleared and ready for a fresh batch!');
      }
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void buyOrEquipDecor(String itemId) {
    playTapFeedback();
    try {
      _state = rust.buyOrEquipDecor(itemId);
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void unequipDecorSlot(int slot) {
    playTapFeedback();
    try {
      _state = rust.unequipDecorSlot(slot);
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void buyOrEquipCase(String caseId) {
    playTapFeedback();
    try {
      _state = rust.buyOrEquipCase(caseId);
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void buyOrEquipSkin(String skinId) {
    playTapFeedback();
    try {
      _state = rust.buyOrEquipSkin(skinId);
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void startDecorPreview({int? slot, String? itemId, String? caseId, String? skinId}) {
    playTapFeedback();
    _previewSlot = slot;
    _previewItemId = itemId;
    _previewCaseId = caseId;
    _previewSkinId = skinId;
    notifyListeners();
  }

  void closeDecorPreview() {
    playTapFeedback();
    _previewSlot = null;
    _previewItemId = null;
    _previewCaseId = null;
    _previewSkinId = null;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    final prev = _state.settings;
    _state = rust.updateSettings(next);
    final applied = _state.settings;
    notifyListeners();
    await _syncSideEffectsForSettings(prev, applied, forceAll: false);
  }

  Future<void> _syncSideEffectsForSettings(
    AppSettings prev,
    AppSettings applied, {
    required bool forceAll,
  }) async {
    if (forceAll || applied.screenAlwaysOn != prev.screenAlwaysOn) {
      await native.setKeepScreenOn(applied.screenAlwaysOn);
    }
    if (forceAll ||
        applied.musicEnabled != prev.musicEnabled ||
        applied.playMusicInBackground != prev.playMusicInBackground) {
      await audio.syncBgm(
        enabled: applied.musicEnabled,
        appForeground: _appForeground,
        allowBackground: applied.playMusicInBackground,
      );
    }
    if (_phase == ActivePhase.focus &&
        (forceAll ||
            !_ambientMapsEqual(applied.ambientVolumes, prev.ambientVolumes))) {
      await audio.syncAmbients(active: true, volumes: applied.ambientVolumes);
    }
    final reminderChanged = forceAll ||
        applied.reminderEnabled != prev.reminderEnabled ||
        applied.reminderHour != prev.reminderHour ||
        applied.reminderMinute != prev.reminderMinute;
    if (reminderChanged) {
      if (applied.reminderEnabled) {
        await native.requestNotificationPermission();
        await native.scheduleDailyReminder(
          hour: applied.reminderHour,
          minute: applied.reminderMinute,
          title: '${_state.companionName} awaits in your studio!',
          body: 'Start a cozy focus session and craft fresh matcha treats.',
        );
      } else {
        await native.cancelDailyReminder();
      }
    }
  }

  bool _ambientMapsEqual(Map<String, double> a, Map<String, double> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if ((b[entry.key] ?? -1.0) != entry.value) return false;
    }
    return true;
  }

  void submitFeedback(String category, String message) {
    playTapFeedback();
    try {
      _state = rust.submitFeedback(
        category,
        message,
        _now().millisecondsSinceEpoch,
      );
      showToast('Thank you! Feedback saved locally.');
      notifyListeners();
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> exportBackup() async {
    playTapFeedback();
    final jsonText = rust.exportBackup();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/kapibrew_backup_${todayIso()}.json');
    await file.writeAsString(jsonText, encoding: utf8);
    await Share.shareXFiles([XFile(file.path)], text: 'Kapibrew Backup');
  }

  Future<bool> importBackup() async {
    playTapFeedback();
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (res == null || res.files.isEmpty || res.files.single.path == null) {
      return false;
    }
    final raw = await File(res.files.single.path!).readAsString();
    return importBackupFromJson(raw);
  }

  @visibleForTesting
  Future<bool> importBackupFromJson(String raw) async {
    final prevSettings = _state.settings;
    try {
      _state = rust.importBackup(raw);
      _previewSlot = null;
      _previewItemId = null;
      _previewCaseId = null;
      _previewSkinId = null;
      showToast('Backup restored successfully!');
      notifyListeners();
      await _syncSideEffectsForSettings(
        prevSettings,
        _state.settings,
        forceAll: true,
      );
      return true;
    } catch (e) {
      showToast(e.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  StatsReport getStats({
    required int periodCode,
    required String anchorYmd,
    required int year,
    required int month,
  }) {
    return rust.getStats(
      periodCode: periodCode,
      anchorYmd: anchorYmd,
      year: year,
      month: month,
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _toastTimer?.cancel();
    audio.dispose();
    super.dispose();
  }
}
