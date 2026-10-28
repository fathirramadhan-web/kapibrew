use serde::{Deserialize, Serialize};
use std::collections::BTreeMap;

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
pub enum CurrencyKind {
    Leaves,
    Yuzu,
}

#[derive(Debug, Clone, Copy, Serialize, Deserialize, PartialEq, Eq)]
pub enum TimerMode {
    CountDown,
    CountUp,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct CraftTier {
    pub id: String,
    pub name: String,
    pub min_minutes: u32,
    pub leaves_reward: u32,
    pub yuzu_reward: u32,
    pub is_burnt: bool,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct DecorItem {
    pub id: String,
    pub slot: u8,
    pub name: String,
    pub theme_key: String,
    pub currency: CurrencyKind,
    pub price: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct CaseStyle {
    pub id: String,
    pub name: String,
    pub theme_key: String,
    pub currency: CurrencyKind,
    pub price: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct CompanionSkin {
    pub id: String,
    pub name: String,
    pub theme_key: String,
    pub currency: CurrencyKind,
    pub price: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CatalogSnapshot {
    pub decor_items: Vec<DecorItem>,
    pub case_styles: Vec<CaseStyle>,
    pub companion_skins: Vec<CompanionSkin>,
    pub craft_tiers: Vec<CraftTier>,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct TrayItem {
    pub id: String,
    pub tier_id: String,
    pub name: String,
    pub leaves_value: u32,
    pub yuzu_value: u32,
    pub is_burnt: bool,
    pub crafted_at_ms: i64,
    pub duration_sec: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct FocusSession {
    pub id: String,
    pub started_at_ms: i64,
    pub ended_at_ms: i64,
    pub date_key: String,
    pub hour: u8,
    pub mode: TimerMode,
    pub target_sec: u32,
    pub actual_sec: u32,
    pub completed: bool,
    pub craft_tier_id: String,
    pub leaves_earned: u32,
    pub yuzu_earned: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq)]
pub struct AppSettings {
    pub sfx_enabled: bool,
    pub music_enabled: bool,
    pub haptic_enabled: bool,
    pub play_music_in_background: bool,
    pub screen_always_on: bool,
    pub deep_focus_enabled: bool,
    pub allowed_packages: Vec<String>,
    pub reminder_enabled: bool,
    pub reminder_hour: u8,
    pub reminder_minute: u8,
    pub language: String,
    pub default_focus_min: u32,
    pub default_break_min: u32,
    pub ambient_volumes: BTreeMap<String, f32>,
}

#[derive(Debug, Clone, Serialize, Deserialize, PartialEq, Eq)]
pub struct FeedbackEntry {
    pub category: String,
    pub message: String,
    pub created_at_ms: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AppState {
    pub schema_version: u32,
    pub onboarded: bool,
    pub companion_name: String,
    pub first_met_iso: String,
    pub active_skin: String,
    pub unlocked_skins: Vec<String>,
    pub active_case: String,
    pub unlocked_cases: Vec<String>,
    pub equipped_decor: BTreeMap<u8, String>,
    pub unlocked_decor: Vec<String>,
    pub leaves: u32,
    pub yuzu: u32,
    pub tray: Vec<TrayItem>,
    pub sessions: Vec<FocusSession>,
    pub settings: AppSettings,
    pub feedbacks: Vec<FeedbackEntry>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ShipResult {
    pub shipped_count: usize,
    pub leaves_gained: u32,
    pub yuzu_gained: u32,
    pub state: AppState,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct SessionOutcome {
    pub tray_item: Option<TrayItem>,
    pub tray_was_full: bool,
    pub session: FocusSession,
    pub state: AppState,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StatsBucket {
    pub label: String,
    pub minutes: u32,
    pub sessions: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct CraftCount {
    pub tier_id: String,
    pub name: String,
    pub count: u32,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct StatsReport {
    pub total_minutes: u32,
    pub completed_sessions: u32,
    pub failed_sessions: u32,
    pub completion_rate_pct: u32,
    pub current_streak_days: u32,
    pub best_streak_days: u32,
    pub total_leaves_earned: u32,
    pub total_yuzu_earned: u32,
    pub buckets: Vec<StatsBucket>,
    pub craft_breakdown: Vec<CraftCount>,
    pub recent_sessions: Vec<FocusSession>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ActionResponse<T> {
    pub ok: bool,
    pub error: Option<String>,
    pub data: Option<T>,
}

impl<T> ActionResponse<T> {
    pub fn success(data: T) -> Self {
        Self {
            ok: true,
            error: None,
            data: Some(data),
        }
    }

    pub fn failure(msg: impl Into<String>) -> Self {
        Self {
            ok: false,
            error: Some(msg.into()),
            data: None,
        }
    }
}
