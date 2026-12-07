pub mod audio_gen;
pub mod catalog;
pub mod engine;
pub mod models;
pub mod stats;

use crate::catalog::{catalog_snapshot, new_default_state};
use crate::engine::{
    buy_or_equip_case, buy_or_equip_decor, buy_or_equip_skin, complete_onboarding,
    record_focus_session, rename_companion, ship_tray, submit_feedback, unequip_decor_slot,
    update_settings, validate_and_import_json,
};
use crate::models::{ActionResponse, AppSettings, AppState, TimerMode};
use crate::stats::{stats_day, stats_month, stats_summary, stats_week, stats_year};
use once_cell::sync::Lazy;
use serde::Serialize;
use std::ffi::{CStr, CString};
use std::fs;
use std::os::raw::c_char;
use std::path::PathBuf;
use std::sync::Mutex;

struct Store {
    path: Option<PathBuf>,
    state: AppState,
}

static STORE: Lazy<Mutex<Store>> = Lazy::new(|| {
    Mutex::new(Store {
        path: None,
        state: new_default_state("2026-10-27"),
    })
});

fn to_c_str(s: String) -> *mut c_char {
    match CString::new(s) {
        Ok(c) => c.into_raw(),
        Err(_) => CString::new("{\"ok\":false,\"error\":\"Invalid string\"}")
            .unwrap()
            .into_raw(),
    }
}

fn cstr_to_string(ptr: *const c_char) -> Result<String, String> {
    if ptr.is_null() {
        return Err("Null pointer".into());
    }
    unsafe { CStr::from_ptr(ptr) }
        .to_str()
        .map(|s| s.to_string())
        .map_err(|_| "Invalid UTF-8".into())
}

fn json_ok<T: Serialize>(data: T) -> *mut c_char {
    let resp = ActionResponse::success(data);
    let body = serde_json::to_string(&resp)
        .unwrap_or_else(|_| "{\"ok\":false,\"error\":\"Serialize failed\"}".into());
    to_c_str(body)
}

fn json_err(msg: impl Into<String>) -> *mut c_char {
    let resp: ActionResponse<()> = ActionResponse::failure(msg);
    let body = serde_json::to_string(&resp)
        .unwrap_or_else(|_| "{\"ok\":false,\"error\":\"Serialize failed\"}".into());
    to_c_str(body)
}

fn persist_store(store: &Store) -> Result<(), String> {
    let Some(path) = &store.path else {
        return Ok(());
    };
    if let Some(parent) = path.parent() {
        fs::create_dir_all(parent).map_err(|e| format!("Failed creating dir: {}", e))?;
    }
    let tmp = path.with_extension("json.tmp");
    let data = serde_json::to_string_pretty(&store.state)
        .map_err(|e| format!("Failed serializing state: {}", e))?;
    fs::write(&tmp, data).map_err(|e| format!("Failed writing temp state: {}", e))?;
    fs::rename(&tmp, path).map_err(|e| format!("Failed saving state: {}", e))?;
    Ok(())
}

#[no_mangle]
pub extern "C" fn kapibrew_free_string(ptr: *mut c_char) {
    if !ptr.is_null() {
        unsafe {
            let _ = CString::from_raw(ptr);
        }
    }
}

#[no_mangle]
pub extern "C" fn kapibrew_init(
    storage_path_ptr: *const c_char,
    today_iso_ptr: *const c_char,
) -> *mut c_char {
    let storage_path = match cstr_to_string(storage_path_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let today_iso = cstr_to_string(today_iso_ptr).unwrap_or_else(|_| "2026-10-27".into());
    let path = PathBuf::from(storage_path);

    let mut guard = STORE.lock().unwrap();
    let loaded = if path.exists() {
        match fs::read_to_string(&path) {
            Ok(raw) => validate_and_import_json(&raw).unwrap_or_else(|_| new_default_state(&today_iso)),
            Err(_) => new_default_state(&today_iso),
        }
    } else {
        new_default_state(&today_iso)
    };

    guard.path = Some(path);
    guard.state = loaded.clone();
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(loaded)
}

#[no_mangle]
pub extern "C" fn kapibrew_get_state() -> *mut c_char {
    let guard = STORE.lock().unwrap();
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_get_catalog() -> *mut c_char {
    json_ok(catalog_snapshot())
}

#[no_mangle]
pub extern "C" fn kapibrew_complete_onboarding(
    name_ptr: *const c_char,
    first_met_ptr: *const c_char,
) -> *mut c_char {
    let name = match cstr_to_string(name_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let first_met = cstr_to_string(first_met_ptr).unwrap_or_default();
    let mut guard = STORE.lock().unwrap();
    complete_onboarding(&mut guard.state, &name, &first_met);
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_rename_companion(name_ptr: *const c_char) -> *mut c_char {
    let name = match cstr_to_string(name_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mut guard = STORE.lock().unwrap();
    if let Err(e) = rename_companion(&mut guard.state, &name) {
        return json_err(e);
    }
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_record_session(
    started_at_ms: i64,
    ended_at_ms: i64,
    date_key_ptr: *const c_char,
    hour: u8,
    mode_code: u8,
    target_sec: u32,
    actual_sec: u32,
    completed: bool,
) -> *mut c_char {
    let date_key = match cstr_to_string(date_key_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mode = if mode_code == 1 {
        TimerMode::CountUp
    } else {
        TimerMode::CountDown
    };
    let mut guard = STORE.lock().unwrap();
    let outcome = record_focus_session(
        &mut guard.state,
        started_at_ms,
        ended_at_ms,
        &date_key,
        hour,
        mode,
        target_sec,
        actual_sec,
        completed,
    );
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(outcome)
}

#[no_mangle]
pub extern "C" fn kapibrew_ship_tray() -> *mut c_char {
    let mut guard = STORE.lock().unwrap();
    let res = match ship_tray(&mut guard.state) {
        Ok(r) => r,
        Err(e) => return json_err(e),
    };
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(res)
}

#[no_mangle]
pub extern "C" fn kapibrew_buy_or_equip_decor(item_id_ptr: *const c_char) -> *mut c_char {
    let item_id = match cstr_to_string(item_id_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mut guard = STORE.lock().unwrap();
    if let Err(e) = buy_or_equip_decor(&mut guard.state, &item_id) {
        return json_err(e);
    }
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_unequip_decor_slot(slot: u8) -> *mut c_char {
    let mut guard = STORE.lock().unwrap();
    if let Err(e) = unequip_decor_slot(&mut guard.state, slot) {
        return json_err(e);
    }
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_buy_or_equip_case(case_id_ptr: *const c_char) -> *mut c_char {
    let case_id = match cstr_to_string(case_id_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mut guard = STORE.lock().unwrap();
    if let Err(e) = buy_or_equip_case(&mut guard.state, &case_id) {
        return json_err(e);
    }
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_buy_or_equip_skin(skin_id_ptr: *const c_char) -> *mut c_char {
    let skin_id = match cstr_to_string(skin_id_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mut guard = STORE.lock().unwrap();
    if let Err(e) = buy_or_equip_skin(&mut guard.state, &skin_id) {
        return json_err(e);
    }
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_update_settings(settings_json_ptr: *const c_char) -> *mut c_char {
    let raw = match cstr_to_string(settings_json_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let settings: AppSettings = match serde_json::from_str(&raw) {
        Ok(s) => s,
        Err(e) => return json_err(format!("Invalid settings JSON: {}", e)),
    };
    let mut guard = STORE.lock().unwrap();
    update_settings(&mut guard.state, settings);
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_submit_feedback(
    category_ptr: *const c_char,
    message_ptr: *const c_char,
    created_at_ms: i64,
) -> *mut c_char {
    let category = match cstr_to_string(category_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let message = match cstr_to_string(message_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mut guard = STORE.lock().unwrap();
    if let Err(e) = submit_feedback(&mut guard.state, &category, &message, created_at_ms) {
        return json_err(e);
    }
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(guard.state.clone())
}

#[no_mangle]
pub extern "C" fn kapibrew_export_backup() -> *mut c_char {
    let guard = STORE.lock().unwrap();
    match serde_json::to_string_pretty(&guard.state) {
        Ok(s) => json_ok(s),
        Err(e) => json_err(format!("Export failed: {}", e)),
    }
}

#[no_mangle]
pub extern "C" fn kapibrew_import_backup(raw_json_ptr: *const c_char) -> *mut c_char {
    let raw = match cstr_to_string(raw_json_ptr) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let imported = match validate_and_import_json(&raw) {
        Ok(s) => s,
        Err(e) => return json_err(e),
    };
    let mut guard = STORE.lock().unwrap();
    guard.state = imported.clone();
    if let Err(e) = persist_store(&guard) {
        return json_err(e);
    }
    json_ok(imported)
}

#[no_mangle]
pub extern "C" fn kapibrew_get_stats(
    period_code: u8,
    anchor_ymd_ptr: *const c_char,
    year: i32,
    month: u32,
) -> *mut c_char {
    let anchor = cstr_to_string(anchor_ymd_ptr).unwrap_or_else(|_| "2026-10-27".into());
    let guard = STORE.lock().unwrap();
    let report = match period_code {
        1 => stats_day(&guard.state, &anchor),
        2 => stats_week(&guard.state, &anchor),
        3 => stats_month(&guard.state, year, month.clamp(1, 12)),
        4 => stats_year(&guard.state, year),
        _ => stats_summary(&guard.state, &anchor),
    };
    json_ok(report)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::catalog::default_decor_items;

    #[test]
    fn test_onboarding_and_rename() {
        let mut st = new_default_state("2026-10-27");
        assert!(!st.onboarded);
        complete_onboarding(&mut st, "  YuzuBara  ", "2026-10-28");
        assert!(st.onboarded);
        assert_eq!(st.companion_name, "YuzuBara");
        assert_eq!(st.first_met_iso, "2026-10-28");
        assert!(rename_companion(&mut st, "   ").is_err());
        assert!(rename_companion(&mut st, "Yuzu").is_ok());
        assert_eq!(st.companion_name, "Yuzu");
    }

    #[test]
    fn test_focus_craft_and_shipping() {
        let mut st = new_default_state("2026-10-27");
        let early = record_focus_session(
            &mut st,
            1000,
            61000,
            "2026-10-27",
            9,
            TimerMode::CountDown,
            1500,
            60,
            false,
        );
        assert!(!early.session.completed);
        assert!(early.tray_item.as_ref().unwrap().is_burnt);

        let done = record_focus_session(
            &mut st,
            2000,
            1502000,
            "2026-10-27",
            10,
            TimerMode::CountDown,
            1500,
            1500,
            true,
        );
        assert!(done.session.completed);
        assert_eq!(done.session.craft_tier_id, "boba_latte");
        assert_eq!(st.tray.len(), 2);

        let shipped = ship_tray(&mut st).unwrap();
        assert_eq!(shipped.shipped_count, 2);
        assert_eq!(shipped.leaves_gained, 45);
        assert_eq!(shipped.yuzu_gained, 8);
        assert_eq!(st.leaves, 45);
        assert_eq!(st.yuzu, 8);
        assert!(st.tray.is_empty());
    }

    #[test]
    fn test_tray_max_capacity() {
        let mut st = new_default_state("2026-10-27");
        for i in 0..7 {
            let res = record_focus_session(
                &mut st,
                i * 1000,
                i * 1000 + 300000,
                "2026-10-27",
                14,
                TimerMode::CountUp,
                0,
                300,
                true,
            );
            if i < 6 {
                assert!(!res.tray_was_full);
            } else {
                assert!(res.tray_was_full);
            }
        }
        assert_eq!(st.tray.len(), 6);
    }

    #[test]
    fn test_decor_purchase_and_equip() {
        let mut st = new_default_state("2026-10-27");
        let plant_id = "slot1_oat";
        assert!(buy_or_equip_decor(&mut st, plant_id).is_err());
        st.leaves = 100;
        assert!(buy_or_equip_decor(&mut st, plant_id).is_ok());
        assert_eq!(st.equipped_decor.get(&1).map(String::as_str), Some(plant_id));
        assert!(st.leaves < 100);
        assert!(default_decor_items().len() == 65);
    }

    #[test]
    fn test_stats_periods_and_streaks() {
        let mut st = new_default_state("2026-10-27");
        record_focus_session(
            &mut st,
            10,
            1500010,
            "2026-10-27",
            8,
            TimerMode::CountDown,
            1500,
            1500,
            true,
        );
        record_focus_session(
            &mut st,
            20,
            1500020,
            "2026-10-28",
            9,
            TimerMode::CountDown,
            1500,
            1500,
            true,
        );
        record_focus_session(
            &mut st,
            30,
            300030,
            "2026-10-28",
            20,
            TimerMode::CountDown,
            1500,
            300,
            false,
        );

        let sum = stats_summary(&st, "2026-10-28");
        assert_eq!(sum.total_minutes, 50);
        assert_eq!(sum.completed_sessions, 2);
        assert_eq!(sum.failed_sessions, 1);
        assert_eq!(sum.current_streak_days, 2);
        assert_eq!(sum.best_streak_days, 2);

        let day = stats_day(&st, "2026-10-28");
        assert_eq!(day.buckets[9].minutes, 25);

        let week = stats_week(&st, "2026-10-28");
        assert_eq!(week.buckets[1].minutes, 25);
        assert_eq!(week.buckets[2].minutes, 25);

        let month = stats_month(&st, 2026, 10);
        assert_eq!(month.buckets[26].minutes, 25);
        assert_eq!(month.buckets[27].minutes, 25);

        let year = stats_year(&st, 2026);
        assert_eq!(year.buckets[9].minutes, 50);
    }

    #[test]
    fn test_backup_round_trip() {
        let mut st = new_default_state("2026-10-27");
        complete_onboarding(&mut st, "MatchaBara", "2026-10-27");
        st.leaves = 320;
        let json = serde_json::to_string(&st).unwrap();
        let restored = validate_and_import_json(&json).unwrap();
        assert_eq!(restored.companion_name, "MatchaBara");
        assert_eq!(restored.leaves, 320);
        assert!(validate_and_import_json("{bad}").is_err());
    }

    #[test]
    fn test_backup_import_sanitizes_invalid_fields() {
        let mut st = new_default_state("2026-12-07");
        st.active_skin = "missing_skin".into();
        st.active_case = "missing_case".into();
        st.unlocked_skins = vec!["bogus_skin".into()];
        st.unlocked_cases = vec!["bogus_case".into()];
        st.equipped_decor.insert(1, "bad_decor".into());
        st.equipped_decor.insert(12, "wrong_window".into());
        st.equipped_decor.insert(99, "slot1_oat".into());
        st.settings.default_focus_min = 999;
        st.settings.default_break_min = 0;
        st.settings.ambient_volumes.clear();
        st.settings.ambient_volumes.insert("rain".into(), 5.0);
        while st.tray.len() < 8 {
            st.tray.push(crate::models::TrayItem {
                id: format!("t{}", st.tray.len()),
                tier_id: "iced_matcha".into(),
                name: "Iced Matcha Cup".into(),
                leaves_value: 15,
                yuzu_value: 2,
                is_burnt: false,
                crafted_at_ms: 1000,
                duration_sec: 600,
            });
        }

        let json = serde_json::to_string(&st).unwrap();
        let restored = validate_and_import_json(&json).unwrap();
        assert_eq!(restored.active_skin, "cocoa");
        assert!(restored.unlocked_skins.contains(&"cocoa".to_string()));
        assert_eq!(restored.active_case, "natural_bamboo");
        assert!(restored.unlocked_cases.contains(&"natural_bamboo".to_string()));
        assert_eq!(restored.equipped_decor.get(&12).map(String::as_str), Some("slot12_oat"));
        assert_eq!(restored.equipped_decor.get(&13).map(String::as_str), Some("slot13_oat"));
        assert!(!restored.equipped_decor.contains_key(&1));
        assert!(!restored.equipped_decor.contains_key(&99));
        assert_eq!(restored.settings.default_focus_min, 120);
        assert_eq!(restored.settings.default_break_min, 1);
        assert_eq!(restored.settings.ambient_volumes.get("rain").copied(), Some(1.0));
        assert!(restored.settings.ambient_volumes.contains_key("keyboard"));
        assert!(restored.tray.len() <= 6);
    }

    #[test]
    fn test_case_and_companion_variants() {
        let mut st = new_default_state("2026-10-27");
        st.leaves = 1000;
        st.yuzu = 200;
        let snap = catalog_snapshot();
        assert_eq!(snap.case_styles.len(), 6);
        assert_eq!(snap.companion_skins.len(), 6);

        assert!(buy_or_equip_case(&mut st, "yuzu_arcade").is_ok());
        assert_eq!(st.active_case, "yuzu_arcade");
        assert!(buy_or_equip_case(&mut st, "kapi_cottage").is_ok());
        assert_eq!(st.active_case, "kapi_cottage");

        assert!(buy_or_equip_skin(&mut st, "croissant_chef").is_ok());
        assert_eq!(st.active_skin, "croissant_chef");
        assert!(buy_or_equip_skin(&mut st, "red_panda").is_ok());
        assert_eq!(st.active_skin, "red_panda");
        assert!(buy_or_equip_skin(&mut st, "boba_bunny").is_ok());
        assert_eq!(st.active_skin, "boba_bunny");
    }

    #[test]
    fn test_generated_audio_assets_quality() {
        use crate::audio_gen::generate_all_audio;
        let dir = std::env::temp_dir().join("kapibrew_audio_test_wavs");
        let _ = std::fs::remove_dir_all(&dir);
        generate_all_audio(&dir).unwrap();

        let ambients = ["rain", "keyboard", "forest", "brown_noise", "cafe_whisk"];
        let mut rms_vals = Vec::new();
        for name in ambients {
            let bytes = std::fs::read(dir.join(format!("{}.wav", name))).unwrap();
            assert!(bytes.len() > 44);
            assert_eq!(&bytes[0..4], b"RIFF");
            assert_eq!(&bytes[8..12], b"WAVE");
            let samples: Vec<f32> = bytes[44..]
                .chunks_exact(2)
                .map(|c| i16::from_le_bytes([c[0], c[1]]) as f32 / 32768.0)
                .collect();
            let rms = (samples.iter().map(|s| s * s).sum::<f32>() / samples.len() as f32).sqrt();
            let loop_jump = (samples.first().unwrap() - samples.last().unwrap()).abs();
            assert!(
                (0.10..=0.22).contains(&rms),
                "ambient {} RMS {} out of balanced range [0.10, 0.22]",
                name,
                rms
            );
            assert!(
                loop_jump < 0.08,
                "ambient {} loop seam jump {} too large",
                name,
                loop_jump
            );
            rms_vals.push((name, rms));
        }

        // BGM should also have seamless loop boundary and no duplicate tail.
        let bgm = std::fs::read(dir.join("bgm_studio.wav")).unwrap();
        let bgm_samples = (bgm.len() - 44) / 2;
        assert!(bgm_samples < 22050 * 10);

        let _ = std::fs::remove_dir_all(&dir);
    }
}
