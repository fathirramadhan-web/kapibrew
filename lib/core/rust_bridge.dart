import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'models.dart';

typedef _FreeStrNative = Void Function(Pointer<Utf8>);
typedef _FreeStrDart = void Function(Pointer<Utf8>);

typedef _InitNative = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _InitDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);

typedef _ZeroArgNative = Pointer<Utf8> Function();
typedef _ZeroArgDart = Pointer<Utf8> Function();

typedef _OneStrNative = Pointer<Utf8> Function(Pointer<Utf8>);
typedef _OneStrDart = Pointer<Utf8> Function(Pointer<Utf8>);

typedef _TwoStrNative = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);
typedef _TwoStrDart = Pointer<Utf8> Function(Pointer<Utf8>, Pointer<Utf8>);

typedef _OneU8Native = Pointer<Utf8> Function(Uint8);
typedef _OneU8Dart = Pointer<Utf8> Function(int);

typedef _RecordSessionNative = Pointer<Utf8> Function(
  Int64,
  Int64,
  Pointer<Utf8>,
  Uint8,
  Uint8,
  Uint32,
  Uint32,
  Bool,
);
typedef _RecordSessionDart = Pointer<Utf8> Function(
  int,
  int,
  Pointer<Utf8>,
  int,
  int,
  int,
  int,
  bool,
);

typedef _SubmitFeedbackNative = Pointer<Utf8> Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  Int64,
);
typedef _SubmitFeedbackDart = Pointer<Utf8> Function(
  Pointer<Utf8>,
  Pointer<Utf8>,
  int,
);

typedef _GetStatsNative = Pointer<Utf8> Function(
  Uint8,
  Pointer<Utf8>,
  Int32,
  Uint32,
);
typedef _GetStatsDart = Pointer<Utf8> Function(
  int,
  Pointer<Utf8>,
  int,
  int,
);

class RustBridge {
  late final DynamicLibrary _lib;
  late final _FreeStrDart _freeStr;
  late final _InitDart _init;
  late final _ZeroArgDart _getState;
  late final _ZeroArgDart _getCatalog;
  late final _TwoStrDart _completeOnboarding;
  late final _OneStrDart _renameCompanion;
  late final _RecordSessionDart _recordSession;
  late final _ZeroArgDart _shipTray;
  late final _OneStrDart _buyOrEquipDecor;
  late final _OneU8Dart _unequipDecorSlot;
  late final _OneStrDart _buyOrEquipCase;
  late final _OneStrDart _buyOrEquipSkin;
  late final _OneStrDart _updateSettings;
  late final _SubmitFeedbackDart _submitFeedback;
  late final _ZeroArgDart _exportBackup;
  late final _OneStrDart _importBackup;
  late final _GetStatsDart _getStats;

  RustBridge() {
    _lib = _openLibrary();
    _freeStr = _lib.lookupFunction<_FreeStrNative, _FreeStrDart>(
      'kapibrew_free_string',
    );
    _init = _lib.lookupFunction<_InitNative, _InitDart>('kapibrew_init');
    _getState = _lib.lookupFunction<_ZeroArgNative, _ZeroArgDart>(
      'kapibrew_get_state',
    );
    _getCatalog = _lib.lookupFunction<_ZeroArgNative, _ZeroArgDart>(
      'kapibrew_get_catalog',
    );
    _completeOnboarding = _lib.lookupFunction<_TwoStrNative, _TwoStrDart>(
      'kapibrew_complete_onboarding',
    );
    _renameCompanion = _lib.lookupFunction<_OneStrNative, _OneStrDart>(
      'kapibrew_rename_companion',
    );
    _recordSession = _lib.lookupFunction<_RecordSessionNative, _RecordSessionDart>(
      'kapibrew_record_session',
    );
    _shipTray = _lib.lookupFunction<_ZeroArgNative, _ZeroArgDart>(
      'kapibrew_ship_tray',
    );
    _buyOrEquipDecor = _lib.lookupFunction<_OneStrNative, _OneStrDart>(
      'kapibrew_buy_or_equip_decor',
    );
    _unequipDecorSlot = _lib.lookupFunction<_OneU8Native, _OneU8Dart>(
      'kapibrew_unequip_decor_slot',
    );
    _buyOrEquipCase = _lib.lookupFunction<_OneStrNative, _OneStrDart>(
      'kapibrew_buy_or_equip_case',
    );
    _buyOrEquipSkin = _lib.lookupFunction<_OneStrNative, _OneStrDart>(
      'kapibrew_buy_or_equip_skin',
    );
    _updateSettings = _lib.lookupFunction<_OneStrNative, _OneStrDart>(
      'kapibrew_update_settings',
    );
    _submitFeedback = _lib.lookupFunction<_SubmitFeedbackNative, _SubmitFeedbackDart>(
      'kapibrew_submit_feedback',
    );
    _exportBackup = _lib.lookupFunction<_ZeroArgNative, _ZeroArgDart>(
      'kapibrew_export_backup',
    );
    _importBackup = _lib.lookupFunction<_OneStrNative, _OneStrDart>(
      'kapibrew_import_backup',
    );
    _getStats = _lib.lookupFunction<_GetStatsNative, _GetStatsDart>(
      'kapibrew_get_stats',
    );
  }

  static DynamicLibrary _openLibrary() {
    if (Platform.isAndroid) {
      return DynamicLibrary.open('libkapibrew_core.so');
    }
    if (Platform.isWindows) {
      final candidates = [
        'rust/target/release/kapibrew_core.dll',
        'rust/target/debug/kapibrew_core.dll',
        'kapibrew_core.dll',
      ];
      for (final path in candidates) {
        if (File(path).existsSync()) {
          return DynamicLibrary.open(path);
        }
      }
    }
    return DynamicLibrary.open('libkapibrew_core.so');
  }

  dynamic _consume(Pointer<Utf8> ptr) {
    try {
      final raw = ptr.toDartString();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      if (decoded['ok'] != true) {
        throw Exception(decoded['error'] ?? 'Unknown Rust core error');
      }
      return decoded['data'];
    } finally {
      _freeStr(ptr);
    }
  }

  AppState init(String storagePath, String todayIso) {
    final p1 = storagePath.toNativeUtf8();
    final p2 = todayIso.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(_consume(_init(p1, p2)) as Map);
      return AppState.fromJson(data);
    } finally {
      calloc.free(p1);
      calloc.free(p2);
    }
  }

  AppState getState() {
    final data = Map<String, dynamic>.from(_consume(_getState()) as Map);
    return AppState.fromJson(data);
  }

  CatalogSnapshot getCatalog() {
    final data = Map<String, dynamic>.from(_consume(_getCatalog()) as Map);
    return CatalogSnapshot.fromJson(data);
  }

  AppState completeOnboarding(String name, String firstMetIso) {
    final p1 = name.toNativeUtf8();
    final p2 = firstMetIso.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_completeOnboarding(p1, p2)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p1);
      calloc.free(p2);
    }
  }

  AppState renameCompanion(String newName) {
    final p = newName.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_renameCompanion(p)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  SessionOutcome recordSession({
    required int startedAtMs,
    required int endedAtMs,
    required String dateKey,
    required int hour,
    required TimerMode mode,
    required int targetSec,
    required int actualSec,
    required bool completed,
  }) {
    final p = dateKey.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(
          _recordSession(
            startedAtMs,
            endedAtMs,
            p,
            hour,
            mode == TimerMode.countUp ? 1 : 0,
            targetSec,
            actualSec,
            completed,
          ),
        ) as Map,
      );
      return SessionOutcome.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  ShipResult shipTray() {
    final data = Map<String, dynamic>.from(_consume(_shipTray()) as Map);
    return ShipResult.fromJson(data);
  }

  AppState buyOrEquipDecor(String itemId) {
    final p = itemId.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_buyOrEquipDecor(p)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  AppState unequipDecorSlot(int slot) {
    final data = Map<String, dynamic>.from(
      _consume(_unequipDecorSlot(slot)) as Map,
    );
    return AppState.fromJson(data);
  }

  AppState buyOrEquipCase(String caseId) {
    final p = caseId.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_buyOrEquipCase(p)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  AppState buyOrEquipSkin(String skinId) {
    final p = skinId.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_buyOrEquipSkin(p)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  AppState updateSettings(AppSettings settings) {
    final p = jsonEncode(settings.toJson()).toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_updateSettings(p)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  AppState submitFeedback(String category, String message, int createdAtMs) {
    final p1 = category.toNativeUtf8();
    final p2 = message.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_submitFeedback(p1, p2, createdAtMs)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p1);
      calloc.free(p2);
    }
  }

  String exportBackup() {
    return _consume(_exportBackup()) as String;
  }

  AppState importBackup(String rawJson) {
    final p = rawJson.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_importBackup(p)) as Map,
      );
      return AppState.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }

  StatsReport getStats({
    required int periodCode,
    required String anchorYmd,
    required int year,
    required int month,
  }) {
    final p = anchorYmd.toNativeUtf8();
    try {
      final data = Map<String, dynamic>.from(
        _consume(_getStats(periodCode, p, year, month)) as Map,
      );
      return StatsReport.fromJson(data);
    } finally {
      calloc.free(p);
    }
  }
}
