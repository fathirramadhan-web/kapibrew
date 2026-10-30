use crate::catalog::{
    default_case_styles, default_companion_skins, default_craft_tiers, default_decor_items,
    new_default_state, MAX_TRAY_ITEMS, SCHEMA_VERSION,
};
use crate::models::{
    AppSettings, AppState, CurrencyKind, FeedbackEntry, FocusSession, SessionOutcome, ShipResult,
    TimerMode, TrayItem,
};

pub fn resolve_craft_tier(actual_sec: u32, completed: bool) -> crate::models::CraftTier {
    let tiers = default_craft_tiers();
    if !completed || actual_sec < 5 * 60 {
        return tiers[0].clone();
    }
    let minutes = actual_sec / 60;
    let mut chosen = tiers[1].clone();
    for tier in tiers.into_iter().skip(1) {
        if minutes >= tier.min_minutes {
            chosen = tier;
        }
    }
    chosen
}

pub fn complete_onboarding(state: &mut AppState, companion_name: &str, first_met_iso: &str) {
    let clean = companion_name.trim();
    if !clean.is_empty() {
        state.companion_name = clean.chars().take(20).collect();
    }
    if !first_met_iso.trim().is_empty() {
        state.first_met_iso = first_met_iso.trim().to_string();
    }
    state.onboarded = true;
}

pub fn rename_companion(state: &mut AppState, new_name: &str) -> Result<(), String> {
    let clean = new_name.trim();
    if clean.is_empty() {
        return Err("Companion name cannot be empty".into());
    }
    state.companion_name = clean.chars().take(20).collect();
    Ok(())
}

pub fn record_focus_session(
    state: &mut AppState,
    started_at_ms: i64,
    ended_at_ms: i64,
    date_key: &str,
    hour: u8,
    mode: TimerMode,
    target_sec: u32,
    actual_sec: u32,
    completed: bool,
) -> SessionOutcome {
    let effective_completed = match mode {
        TimerMode::CountDown => completed && actual_sec >= target_sec.min(5 * 60),
        TimerMode::CountUp => completed && actual_sec >= 5 * 60,
    };

    let tier = resolve_craft_tier(actual_sec, effective_completed);
    let session_id = format!("sess_{}_{}", ended_at_ms, state.sessions.len() + 1);

    let session = FocusSession {
        id: session_id.clone(),
        started_at_ms,
        ended_at_ms,
        date_key: date_key.into(),
        hour: hour.min(23),
        mode,
        target_sec,
        actual_sec,
        completed: effective_completed,
        craft_tier_id: tier.id.clone(),
        leaves_earned: tier.leaves_reward,
        yuzu_earned: tier.yuzu_reward,
    };

    state.sessions.push(session.clone());

    let mut tray_was_full = false;
    let mut tray_item = None;

    if state.tray.len() < MAX_TRAY_ITEMS {
        let item = TrayItem {
            id: format!("tray_{}_{}", ended_at_ms, state.tray.len() + 1),
            tier_id: tier.id,
            name: tier.name,
            leaves_value: tier.leaves_reward,
            yuzu_value: tier.yuzu_reward,
            is_burnt: tier.is_burnt,
            crafted_at_ms: ended_at_ms,
            duration_sec: actual_sec,
        };
        state.tray.push(item.clone());
        tray_item = Some(item);
    } else {
        tray_was_full = true;
    }

    SessionOutcome {
        tray_item,
        tray_was_full,
        session,
        state: state.clone(),
    }
}

pub fn ship_tray(state: &mut AppState) -> Result<ShipResult, String> {
    if state.tray.is_empty() {
        return Err("Bakery tray is empty".into());
    }
    let mut leaves_gained = 0u32;
    let mut yuzu_gained = 0u32;
    for item in &state.tray {
        leaves_gained += item.leaves_value;
        yuzu_gained += item.yuzu_value;
    }
    let shipped_count = state.tray.len();
    state.leaves += leaves_gained;
    state.yuzu += yuzu_gained;
    state.tray.clear();

    Ok(ShipResult {
        shipped_count,
        leaves_gained,
        yuzu_gained,
        state: state.clone(),
    })
}

pub fn buy_or_equip_decor(state: &mut AppState, item_id: &str) -> Result<(), String> {
    let items = default_decor_items();
    let item = items
        .into_iter()
        .find(|i| i.id == item_id)
        .ok_or_else(|| format!("Unknown decor item: {}", item_id))?;

    if !state.unlocked_decor.iter().any(|id| id == &item.id) {
        match item.currency {
            CurrencyKind::Leaves => {
                if state.leaves < item.price {
                    return Err("Not enough Bamboo Leaves".into());
                }
                state.leaves -= item.price;
            }
            CurrencyKind::Yuzu => {
                if state.yuzu < item.price {
                    return Err("Not enough Golden Yuzu".into());
                }
                state.yuzu -= item.price;
            }
        }
        state.unlocked_decor.push(item.id.clone());
    }

    state.equipped_decor.insert(item.slot, item.id);
    Ok(())
}

pub fn unequip_decor_slot(state: &mut AppState, slot: u8) -> Result<(), String> {
    if slot == 12 || slot == 13 {
        return Err("Room base layers cannot be unequipped".into());
    }
    state.equipped_decor.remove(&slot);
    Ok(())
}

pub fn buy_or_equip_case(state: &mut AppState, case_id: &str) -> Result<(), String> {
    let cases = default_case_styles();
    let style = cases
        .into_iter()
        .find(|c| c.id == case_id)
        .ok_or_else(|| format!("Unknown case style: {}", case_id))?;

    if !state.unlocked_cases.iter().any(|id| id == &style.id) {
        match style.currency {
            CurrencyKind::Leaves => {
                if state.leaves < style.price {
                    return Err("Not enough Bamboo Leaves".into());
                }
                state.leaves -= style.price;
            }
            CurrencyKind::Yuzu => {
                if state.yuzu < style.price {
                    return Err("Not enough Golden Yuzu".into());
                }
                state.yuzu -= style.price;
            }
        }
        state.unlocked_cases.push(style.id.clone());
    }

    state.active_case = style.id;
    Ok(())
}

pub fn buy_or_equip_skin(state: &mut AppState, skin_id: &str) -> Result<(), String> {
    let skins = default_companion_skins();
    let skin = skins
        .into_iter()
        .find(|s| s.id == skin_id)
        .ok_or_else(|| format!("Unknown companion skin: {}", skin_id))?;

    if !state.unlocked_skins.iter().any(|id| id == &skin.id) {
        match skin.currency {
            CurrencyKind::Leaves => {
                if state.leaves < skin.price {
                    return Err("Not enough Bamboo Leaves".into());
                }
                state.leaves -= skin.price;
            }
            CurrencyKind::Yuzu => {
                if state.yuzu < skin.price {
                    return Err("Not enough Golden Yuzu".into());
                }
                state.yuzu -= skin.price;
            }
        }
        state.unlocked_skins.push(skin.id.clone());
    }

    state.active_skin = skin.id;
    Ok(())
}

pub fn update_settings(state: &mut AppState, mut settings: AppSettings) {
    settings.default_focus_min = settings.default_focus_min.clamp(5, 120);
    settings.default_break_min = settings.default_break_min.clamp(1, 30);
    settings.reminder_hour = settings.reminder_hour.min(23);
    settings.reminder_minute = settings.reminder_minute.min(59);
    for val in settings.ambient_volumes.values_mut() {
        *val = val.clamp(0.0, 1.0);
    }
    if settings.language != "id" {
        settings.language = "en".into();
    }
    state.settings = settings;
}

pub fn submit_feedback(
    state: &mut AppState,
    category: &str,
    message: &str,
    created_at_ms: i64,
) -> Result<(), String> {
    let clean_msg = message.trim();
    if clean_msg.is_empty() {
        return Err("Feedback message cannot be empty".into());
    }
    state.feedbacks.push(FeedbackEntry {
        category: category.trim().to_string(),
        message: clean_msg.to_string(),
        created_at_ms,
    });
    Ok(())
}

pub fn validate_and_import_json(raw_json: &str) -> Result<AppState, String> {
    let mut parsed: AppState =
        serde_json::from_str(raw_json).map_err(|e| format!("Invalid backup format: {}", e))?;
    if parsed.schema_version == 0 || parsed.schema_version > SCHEMA_VERSION {
        return Err("Unsupported backup schema version".into());
    }
    if parsed.companion_name.trim().is_empty() {
        parsed.companion_name = "Kapi".into();
    }
    if parsed.unlocked_skins.is_empty() {
        parsed.unlocked_skins.push("cocoa".into());
    }
    if parsed.unlocked_cases.is_empty() {
        parsed.unlocked_cases.push("natural_bamboo".into());
    }
    if !parsed.equipped_decor.contains_key(&12) {
        parsed.equipped_decor.insert(12, "slot12_oat".into());
    }
    if !parsed.equipped_decor.contains_key(&13) {
        parsed.equipped_decor.insert(13, "slot13_oat".into());
    }
    Ok(parsed)
}

pub fn reset_or_init_state(first_met_iso: &str) -> AppState {
    new_default_state(first_met_iso)
}
