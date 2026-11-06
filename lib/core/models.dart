enum CurrencyKind { leaves, yuzu }

enum TimerMode { countDown, countUp }

CurrencyKind currencyFromJson(dynamic raw) {
  return raw?.toString() == 'Yuzu' ? CurrencyKind.yuzu : CurrencyKind.leaves;
}

class CraftTier {
  final String id;
  final String name;
  final int minMinutes;
  final int leavesReward;
  final int yuzuReward;
  final bool isBurnt;

  const CraftTier({
    required this.id,
    required this.name,
    required this.minMinutes,
    required this.leavesReward,
    required this.yuzuReward,
    required this.isBurnt,
  });

  factory CraftTier.fromJson(Map<String, dynamic> j) => CraftTier(
        id: j['id'] as String,
        name: j['name'] as String,
        minMinutes: (j['min_minutes'] as num).toInt(),
        leavesReward: (j['leaves_reward'] as num).toInt(),
        yuzuReward: (j['yuzu_reward'] as num).toInt(),
        isBurnt: j['is_burnt'] as bool,
      );
}

class DecorItem {
  final String id;
  final int slot;
  final String name;
  final String themeKey;
  final CurrencyKind currency;
  final int price;

  const DecorItem({
    required this.id,
    required this.slot,
    required this.name,
    required this.themeKey,
    required this.currency,
    required this.price,
  });

  factory DecorItem.fromJson(Map<String, dynamic> j) => DecorItem(
        id: j['id'] as String,
        slot: (j['slot'] as num).toInt(),
        name: j['name'] as String,
        themeKey: j['theme_key'] as String,
        currency: currencyFromJson(j['currency']),
        price: (j['price'] as num).toInt(),
      );
}

class CaseStyle {
  final String id;
  final String name;
  final String themeKey;
  final CurrencyKind currency;
  final int price;

  const CaseStyle({
    required this.id,
    required this.name,
    required this.themeKey,
    required this.currency,
    required this.price,
  });

  factory CaseStyle.fromJson(Map<String, dynamic> j) => CaseStyle(
        id: j['id'] as String,
        name: j['name'] as String,
        themeKey: j['theme_key'] as String,
        currency: currencyFromJson(j['currency']),
        price: (j['price'] as num).toInt(),
      );
}

class CompanionSkin {
  final String id;
  final String name;
  final String themeKey;
  final CurrencyKind currency;
  final int price;

  const CompanionSkin({
    required this.id,
    required this.name,
    required this.themeKey,
    required this.currency,
    required this.price,
  });

  factory CompanionSkin.fromJson(Map<String, dynamic> j) => CompanionSkin(
        id: j['id'] as String,
        name: j['name'] as String,
        themeKey: j['theme_key'] as String,
        currency: currencyFromJson(j['currency']),
        price: (j['price'] as num).toInt(),
      );
}

class CatalogSnapshot {
  final List<DecorItem> decorItems;
  final List<CaseStyle> caseStyles;
  final List<CompanionSkin> companionSkins;
  final List<CraftTier> craftTiers;

  const CatalogSnapshot({
    required this.decorItems,
    required this.caseStyles,
    required this.companionSkins,
    required this.craftTiers,
  });

  factory CatalogSnapshot.fromJson(Map<String, dynamic> j) => CatalogSnapshot(
        decorItems: (j['decor_items'] as List)
            .map((e) => DecorItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        caseStyles: (j['case_styles'] as List)
            .map((e) => CaseStyle.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        companionSkins: (j['companion_skins'] as List)
            .map((e) => CompanionSkin.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        craftTiers: (j['craft_tiers'] as List)
            .map((e) => CraftTier.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class TrayItem {
  final String id;
  final String tierId;
  final String name;
  final int leavesValue;
  final int yuzuValue;
  final bool isBurnt;
  final int craftedAtMs;
  final int durationSec;

  const TrayItem({
    required this.id,
    required this.tierId,
    required this.name,
    required this.leavesValue,
    required this.yuzuValue,
    required this.isBurnt,
    required this.craftedAtMs,
    required this.durationSec,
  });

  factory TrayItem.fromJson(Map<String, dynamic> j) => TrayItem(
        id: j['id'] as String,
        tierId: j['tier_id'] as String,
        name: j['name'] as String,
        leavesValue: (j['leaves_value'] as num).toInt(),
        yuzuValue: (j['yuzu_value'] as num).toInt(),
        isBurnt: j['is_burnt'] as bool,
        craftedAtMs: (j['crafted_at_ms'] as num).toInt(),
        durationSec: (j['duration_sec'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tier_id': tierId,
        'name': name,
        'leaves_value': leavesValue,
        'yuzu_value': yuzuValue,
        'is_burnt': isBurnt,
        'crafted_at_ms': craftedAtMs,
        'duration_sec': durationSec,
      };
}

class FocusSession {
  final String id;
  final int startedAtMs;
  final int endedAtMs;
  final String dateKey;
  final int hour;
  final TimerMode mode;
  final int targetSec;
  final int actualSec;
  final bool completed;
  final String craftTierId;
  final int leavesEarned;
  final int yuzuEarned;

  const FocusSession({
    required this.id,
    required this.startedAtMs,
    required this.endedAtMs,
    required this.dateKey,
    required this.hour,
    required this.mode,
    required this.targetSec,
    required this.actualSec,
    required this.completed,
    required this.craftTierId,
    required this.leavesEarned,
    required this.yuzuEarned,
  });

  factory FocusSession.fromJson(Map<String, dynamic> j) => FocusSession(
        id: j['id'] as String,
        startedAtMs: (j['started_at_ms'] as num).toInt(),
        endedAtMs: (j['ended_at_ms'] as num).toInt(),
        dateKey: j['date_key'] as String,
        hour: (j['hour'] as num).toInt(),
        mode: j['mode'] == 'CountUp' ? TimerMode.countUp : TimerMode.countDown,
        targetSec: (j['target_sec'] as num).toInt(),
        actualSec: (j['actual_sec'] as num).toInt(),
        completed: j['completed'] as bool,
        craftTierId: j['craft_tier_id'] as String,
        leavesEarned: (j['leaves_earned'] as num).toInt(),
        yuzuEarned: (j['yuzu_earned'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'started_at_ms': startedAtMs,
        'ended_at_ms': endedAtMs,
        'date_key': dateKey,
        'hour': hour,
        'mode': mode == TimerMode.countUp ? 'CountUp' : 'CountDown',
        'target_sec': targetSec,
        'actual_sec': actualSec,
        'completed': completed,
        'craft_tier_id': craftTierId,
        'leaves_earned': leavesEarned,
        'yuzu_earned': yuzuEarned,
      };
}

class AppSettings {
  final bool sfxEnabled;
  final bool musicEnabled;
  final bool hapticEnabled;
  final bool playMusicInBackground;
  final bool screenAlwaysOn;
  final bool deepFocusEnabled;
  final List<String> allowedPackages;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String language;
  final int defaultFocusMin;
  final int defaultBreakMin;
  final Map<String, double> ambientVolumes;

  const AppSettings({
    required this.sfxEnabled,
    required this.musicEnabled,
    required this.hapticEnabled,
    required this.playMusicInBackground,
    required this.screenAlwaysOn,
    required this.deepFocusEnabled,
    required this.allowedPackages,
    required this.reminderEnabled,
    required this.reminderHour,
    required this.reminderMinute,
    required this.language,
    required this.defaultFocusMin,
    required this.defaultBreakMin,
    required this.ambientVolumes,
  });

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        sfxEnabled: j['sfx_enabled'] as bool,
        musicEnabled: j['music_enabled'] as bool,
        hapticEnabled: j['haptic_enabled'] as bool,
        playMusicInBackground: j['play_music_in_background'] as bool,
        screenAlwaysOn: j['screen_always_on'] as bool,
        deepFocusEnabled: j['deep_focus_enabled'] as bool,
        allowedPackages: List<String>.from(j['allowed_packages'] as List),
        reminderEnabled: j['reminder_enabled'] as bool,
        reminderHour: (j['reminder_hour'] as num).toInt(),
        reminderMinute: (j['reminder_minute'] as num).toInt(),
        language: j['language'] as String,
        defaultFocusMin: (j['default_focus_min'] as num).toInt(),
        defaultBreakMin: (j['default_break_min'] as num).toInt(),
        ambientVolumes: (j['ambient_volumes'] as Map).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        ),
      );

  Map<String, dynamic> toJson() => {
        'sfx_enabled': sfxEnabled,
        'music_enabled': musicEnabled,
        'haptic_enabled': hapticEnabled,
        'play_music_in_background': playMusicInBackground,
        'screen_always_on': screenAlwaysOn,
        'deep_focus_enabled': deepFocusEnabled,
        'allowed_packages': allowedPackages,
        'reminder_enabled': reminderEnabled,
        'reminder_hour': reminderHour,
        'reminder_minute': reminderMinute,
        'language': language,
        'default_focus_min': defaultFocusMin,
        'default_break_min': defaultBreakMin,
        'ambient_volumes': ambientVolumes,
      };

  AppSettings copyWith({
    bool? sfxEnabled,
    bool? musicEnabled,
    bool? hapticEnabled,
    bool? playMusicInBackground,
    bool? screenAlwaysOn,
    bool? deepFocusEnabled,
    List<String>? allowedPackages,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? language,
    int? defaultFocusMin,
    int? defaultBreakMin,
    Map<String, double>? ambientVolumes,
  }) =>
      AppSettings(
        sfxEnabled: sfxEnabled ?? this.sfxEnabled,
        musicEnabled: musicEnabled ?? this.musicEnabled,
        hapticEnabled: hapticEnabled ?? this.hapticEnabled,
        playMusicInBackground:
            playMusicInBackground ?? this.playMusicInBackground,
        screenAlwaysOn: screenAlwaysOn ?? this.screenAlwaysOn,
        deepFocusEnabled: deepFocusEnabled ?? this.deepFocusEnabled,
        allowedPackages: allowedPackages ?? this.allowedPackages,
        reminderEnabled: reminderEnabled ?? this.reminderEnabled,
        reminderHour: reminderHour ?? this.reminderHour,
        reminderMinute: reminderMinute ?? this.reminderMinute,
        language: language ?? this.language,
        defaultFocusMin: defaultFocusMin ?? this.defaultFocusMin,
        defaultBreakMin: defaultBreakMin ?? this.defaultBreakMin,
        ambientVolumes: ambientVolumes ?? this.ambientVolumes,
      );
}

class FeedbackEntry {
  final String category;
  final String message;
  final int createdAtMs;

  const FeedbackEntry({
    required this.category,
    required this.message,
    required this.createdAtMs,
  });

  factory FeedbackEntry.fromJson(Map<String, dynamic> j) => FeedbackEntry(
        category: j['category'] as String,
        message: j['message'] as String,
        createdAtMs: (j['created_at_ms'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'category': category,
        'message': message,
        'created_at_ms': createdAtMs,
      };
}

class AppState {
  final int schemaVersion;
  final bool onboarded;
  final String companionName;
  final String firstMetIso;
  final String activeSkin;
  final List<String> unlockedSkins;
  final String activeCase;
  final List<String> unlockedCases;
  final Map<int, String> equippedDecor;
  final List<String> unlockedDecor;
  final int leaves;
  final int yuzu;
  final List<TrayItem> tray;
  final List<FocusSession> sessions;
  final AppSettings settings;
  final List<FeedbackEntry> feedbacks;

  const AppState({
    required this.schemaVersion,
    required this.onboarded,
    required this.companionName,
    required this.firstMetIso,
    required this.activeSkin,
    required this.unlockedSkins,
    required this.activeCase,
    required this.unlockedCases,
    required this.equippedDecor,
    required this.unlockedDecor,
    required this.leaves,
    required this.yuzu,
    required this.tray,
    required this.sessions,
    required this.settings,
    required this.feedbacks,
  });

  factory AppState.fromJson(Map<String, dynamic> j) {
    final eqRaw = Map<String, dynamic>.from(j['equipped_decor'] as Map);
    final eq = <int, String>{};
    for (final entry in eqRaw.entries) {
      final k = int.tryParse(entry.key);
      if (k != null) {
        eq[k] = entry.value as String;
      }
    }
    return AppState(
      schemaVersion: (j['schema_version'] as num).toInt(),
      onboarded: j['onboarded'] as bool,
      companionName: j['companion_name'] as String,
      firstMetIso: j['first_met_iso'] as String,
      activeSkin: j['active_skin'] as String,
      unlockedSkins: List<String>.from(j['unlocked_skins'] as List),
      activeCase: j['active_case'] as String,
      unlockedCases: List<String>.from(j['unlocked_cases'] as List),
      equippedDecor: eq,
      unlockedDecor: List<String>.from(j['unlocked_decor'] as List),
      leaves: (j['leaves'] as num).toInt(),
      yuzu: (j['yuzu'] as num).toInt(),
      tray: (j['tray'] as List)
          .map((e) => TrayItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      sessions: (j['sessions'] as List)
          .map((e) => FocusSession.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      settings: AppSettings.fromJson(
        Map<String, dynamic>.from(j['settings'] as Map),
      ),
      feedbacks: (j['feedbacks'] as List)
          .map((e) => FeedbackEntry.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'schema_version': schemaVersion,
        'onboarded': onboarded,
        'companion_name': companionName,
        'first_met_iso': firstMetIso,
        'active_skin': activeSkin,
        'unlocked_skins': unlockedSkins,
        'active_case': activeCase,
        'unlocked_cases': unlockedCases,
        'equipped_decor': equippedDecor.map((k, v) => MapEntry(k.toString(), v)),
        'unlocked_decor': unlockedDecor,
        'leaves': leaves,
        'yuzu': yuzu,
        'tray': tray.map((e) => e.toJson()).toList(),
        'sessions': sessions.map((e) => e.toJson()).toList(),
        'settings': settings.toJson(),
        'feedbacks': feedbacks.map((e) => e.toJson()).toList(),
      };

  int get totalFocusMinutes {
    var sec = 0;
    for (final s in sessions) {
      if (s.completed) sec += s.actualSec;
    }
    return sec ~/ 60;
  }

  int get completedSessionCount => sessions.where((s) => s.completed).length;
}

class SessionOutcome {
  final TrayItem? trayItem;
  final bool trayWasFull;
  final FocusSession session;
  final AppState state;

  const SessionOutcome({
    required this.trayItem,
    required this.trayWasFull,
    required this.session,
    required this.state,
  });

  factory SessionOutcome.fromJson(Map<String, dynamic> j) => SessionOutcome(
        trayItem: j['tray_item'] == null
            ? null
            : TrayItem.fromJson(Map<String, dynamic>.from(j['tray_item'] as Map)),
        trayWasFull: j['tray_was_full'] as bool,
        session: FocusSession.fromJson(
          Map<String, dynamic>.from(j['session'] as Map),
        ),
        state: AppState.fromJson(Map<String, dynamic>.from(j['state'] as Map)),
      );
}

class ShipResult {
  final int shippedCount;
  final int leavesGained;
  final int yuzuGained;
  final AppState state;

  const ShipResult({
    required this.shippedCount,
    required this.leavesGained,
    required this.yuzuGained,
    required this.state,
  });

  factory ShipResult.fromJson(Map<String, dynamic> j) => ShipResult(
        shippedCount: (j['shipped_count'] as num).toInt(),
        leavesGained: (j['leaves_gained'] as num).toInt(),
        yuzuGained: (j['yuzu_gained'] as num).toInt(),
        state: AppState.fromJson(Map<String, dynamic>.from(j['state'] as Map)),
      );
}

class StatsBucket {
  final String label;
  final int minutes;
  final int sessions;

  const StatsBucket({
    required this.label,
    required this.minutes,
    required this.sessions,
  });

  factory StatsBucket.fromJson(Map<String, dynamic> j) => StatsBucket(
        label: j['label'] as String,
        minutes: (j['minutes'] as num).toInt(),
        sessions: (j['sessions'] as num).toInt(),
      );
}

class CraftCount {
  final String tierId;
  final String name;
  final int count;

  const CraftCount({
    required this.tierId,
    required this.name,
    required this.count,
  });

  factory CraftCount.fromJson(Map<String, dynamic> j) => CraftCount(
        tierId: j['tier_id'] as String,
        name: j['name'] as String,
        count: (j['count'] as num).toInt(),
      );
}

class StatsReport {
  final int totalMinutes;
  final int completedSessions;
  final int failedSessions;
  final int completionRatePct;
  final int currentStreakDays;
  final int bestStreakDays;
  final int totalLeavesEarned;
  final int totalYuzuEarned;
  final List<StatsBucket> buckets;
  final List<CraftCount> craftBreakdown;
  final List<FocusSession> recentSessions;

  const StatsReport({
    required this.totalMinutes,
    required this.completedSessions,
    required this.failedSessions,
    required this.completionRatePct,
    required this.currentStreakDays,
    required this.bestStreakDays,
    required this.totalLeavesEarned,
    required this.totalYuzuEarned,
    required this.buckets,
    required this.craftBreakdown,
    required this.recentSessions,
  });

  factory StatsReport.fromJson(Map<String, dynamic> j) => StatsReport(
        totalMinutes: (j['total_minutes'] as num).toInt(),
        completedSessions: (j['completed_sessions'] as num).toInt(),
        failedSessions: (j['failed_sessions'] as num).toInt(),
        completionRatePct: (j['completion_rate_pct'] as num).toInt(),
        currentStreakDays: (j['current_streak_days'] as num).toInt(),
        bestStreakDays: (j['best_streak_days'] as num).toInt(),
        totalLeavesEarned: (j['total_leaves_earned'] as num).toInt(),
        totalYuzuEarned: (j['total_yuzu_earned'] as num).toInt(),
        buckets: (j['buckets'] as List)
            .map((e) => StatsBucket.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        craftBreakdown: (j['craft_breakdown'] as List)
            .map((e) => CraftCount.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        recentSessions: (j['recent_sessions'] as List)
            .map((e) => FocusSession.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class PermissionStatus {
  final bool usageAccess;
  final bool overlay;
  final bool notifications;
  final bool exactAlarm;

  const PermissionStatus({
    required this.usageAccess,
    required this.overlay,
    required this.notifications,
    required this.exactAlarm,
  });

  bool get deepFocusReady => usageAccess && overlay;
}

class InstalledAppInfo {
  final String packageName;
  final String label;
  final String iconBase64;

  const InstalledAppInfo({
    required this.packageName,
    required this.label,
    required this.iconBase64,
  });
}
