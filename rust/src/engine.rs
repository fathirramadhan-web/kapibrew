use crate::catalog::{
    default_case_styles, default_companion_skins, default_craft_tiers, default_decor_items,
    default_settings, new_default_state, MAX_TRAY_ITEMS, SCHEMA_VERSION,
};
use crate::models::{
    AppSettings, AppState, CurrencyKind, FeedbackEntry, FocusSession, SessionOutcome, ShipResult,
    TimerMode, TrayItem,
};
use std::collections::{BTreeMap, BTreeSet, HashMap};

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
    let defaults = default_settings().ambient_volumes;
    for (k, v) in defaults {
        settings.ambient_volumes.entry(k).or_insert(v);
    }
    for val in settings.ambient_volumes.values_mut() {
        *val = if val.is_finite() {
            val.clamp(0.0, 1.0)
        } else {
            0.0
        };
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

    let clean_name: String = parsed.companion_name.trim().chars().take(20).collect();
    parsed.companion_name = if clean_name.is_empty() {
        "Kapi".into()
    } else {
        clean_name
    };

    let valid_skins: BTreeSet<String> = default_companion_skins().into_iter().map(|s| s.id).collect();
    let mut unlocked_skins: BTreeSet<String> = parsed
        .unlocked_skins
        .into_iter()
        .filter(|id| valid_skins.contains(id))
        .collect();
    unlocked_skins.insert("cocoa".into());
    parsed.unlocked_skins = unlocked_skins.into_iter().collect();
    if !parsed.unlocked_skins.contains(&parsed.active_skin) {
        parsed.active_skin = "cocoa".into();
    }

    let valid_cases: BTreeSet<String> = default_case_styles().into_iter().map(|c| c.id).collect();
    let mut unlocked_cases: BTreeSet<String> = parsed
        .unlocked_cases
        .into_iter()
        .filter(|id| valid_cases.contains(id))
        .collect();
    unlocked_cases.insert("natural_bamboo".into());
    parsed.unlocked_cases = unlocked_cases.into_iter().collect();
    if !parsed.unlocked_cases.contains(&parsed.active_case) {
        parsed.active_case = "natural_bamboo".into();
    }

    let decor_slots: HashMap<String, u8> =
        default_decor_items().into_iter().map(|d| (d.id, d.slot)).collect();
    let mut unlocked_decor: BTreeSet<String> = parsed
        .unlocked_decor
        .into_iter()
        .filter(|id| decor_slots.contains_key(id))
        .collect();
    unlocked_decor.insert("slot12_oat".into());
    unlocked_decor.insert("slot13_oat".into());

    let mut clean_equipped: BTreeMap<u8, String> = BTreeMap::new();
    for (slot, item_id) in parsed.equipped_decor {
        if decor_slots.get(&item_id).copied() == Some(slot) {
            unlocked_decor.insert(item_id.clone());
            clean_equipped.insert(slot, item_id);
        }
    }
    clean_equipped.entry(12).or_insert_with(|| "slot12_oat".into());
    clean_equipped.entry(13).or_insert_with(|| "slot13_oat".into());
    parsed.unlocked_decor = unlocked_decor.into_iter().collect();
    parsed.equipped_decor = clean_equipped;

    if parsed.tray.len() > MAX_TRAY_ITEMS {
        parsed.tray.truncate(MAX_TRAY_ITEMS);
    }

    let imported_settings = parsed.settings.clone();
    update_settings(&mut parsed, imported_settings);
    Ok(parsed)
}

pub fn reset_or_init_state(first_met_iso: &str) -> AppState {
    new_default_state(first_met_iso)
}
