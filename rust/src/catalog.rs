use crate::models::{
    AppSettings, AppState, CaseStyle, CatalogSnapshot, CompanionSkin, CraftTier, CurrencyKind,
    DecorItem,
};
use std::collections::BTreeMap;

pub const MAX_TRAY_ITEMS: usize = 6;
pub const SCHEMA_VERSION: u32 = 1;

pub fn default_craft_tiers() -> Vec<CraftTier> {
    vec![
        CraftTier {
            id: "burnt_puff".into(),
            name: "Burnt Matcha Puff".into(),
            min_minutes: 0,
            leaves_reward: 0,
            yuzu_reward: 0,
            is_burnt: true,
        },
        CraftTier {
            id: "iced_matcha".into(),
            name: "Iced Matcha Cup".into(),
            min_minutes: 5,
            leaves_reward: 15,
            yuzu_reward: 2,
            is_burnt: false,
        },
        CraftTier {
            id: "matcha_puff".into(),
            name: "Matcha Cream Puff".into(),
            min_minutes: 15,
            leaves_reward: 28,
            yuzu_reward: 4,
            is_burnt: false,
        },
        CraftTier {
            id: "boba_latte".into(),
            name: "Boba Brown Sugar Latte".into(),
            min_minutes: 25,
            leaves_reward: 45,
            yuzu_reward: 8,
            is_burnt: false,
        },
        CraftTier {
            id: "yuzu_tart".into(),
            name: "Yuzu Cream Tartlet".into(),
            min_minutes: 45,
            leaves_reward: 75,
            yuzu_reward: 14,
            is_burnt: false,
        },
        CraftTier {
            id: "golden_souffle".into(),
            name: "Golden Matcha Souffle".into(),
            min_minutes: 75,
            leaves_reward: 120,
            yuzu_reward: 24,
            is_burnt: false,
        },
    ]
}

pub fn default_case_styles() -> Vec<CaseStyle> {
    vec![
        CaseStyle {
            id: "natural_bamboo".into(),
            name: "Natural Bamboo".into(),
            theme_key: "oat".into(),
            currency: CurrencyKind::Leaves,
            price: 0,
        },
        CaseStyle {
            id: "sakura_blush".into(),
            name: "Sakura Cafe".into(),
            theme_key: "sakura".into(),
            currency: CurrencyKind::Leaves,
            price: 160,
        },
        CaseStyle {
            id: "matcha_moss".into(),
            name: "Matcha Greenhouse".into(),
            theme_key: "matcha".into(),
            currency: CurrencyKind::Leaves,
            price: 180,
        },
        CaseStyle {
            id: "espresso_walnut".into(),
            name: "Retro Studio".into(),
            theme_key: "espresso".into(),
            currency: CurrencyKind::Yuzu,
            price: 25,
        },
        CaseStyle {
            id: "yuzu_arcade".into(),
            name: "Yuzu Game Cube".into(),
            theme_key: "yuzu".into(),
            currency: CurrencyKind::Leaves,
            price: 210,
        },
        CaseStyle {
            id: "kapi_cottage".into(),
            name: "Capybara Hut".into(),
            theme_key: "oat".into(),
            currency: CurrencyKind::Yuzu,
            price: 32,
        },
    ]
}

pub fn default_companion_skins() -> Vec<CompanionSkin> {
    vec![
        CompanionSkin {
            id: "cocoa".into(),
            name: "Cocoa Kapi".into(),
            theme_key: "cocoa".into(),
            currency: CurrencyKind::Leaves,
            price: 0,
        },
        CompanionSkin {
            id: "matcha".into(),
            name: "Barista Matcha".into(),
            theme_key: "matcha".into(),
            currency: CurrencyKind::Leaves,
            price: 200,
        },
        CompanionSkin {
            id: "yuzu_latte".into(),
            name: "Onsen Yuzu".into(),
            theme_key: "yuzu".into(),
            currency: CurrencyKind::Yuzu,
            price: 24,
        },
        CompanionSkin {
            id: "croissant_chef".into(),
            name: "Chef Croissant".into(),
            theme_key: "croissant_chef".into(),
            currency: CurrencyKind::Leaves,
            price: 240,
        },
        CompanionSkin {
            id: "red_panda".into(),
            name: "Aka Panda".into(),
            theme_key: "red_panda".into(),
            currency: CurrencyKind::Yuzu,
            price: 28,
        },
        CompanionSkin {
            id: "boba_bunny".into(),
            name: "Sakura Bunny".into(),
            theme_key: "boba_bunny".into(),
            currency: CurrencyKind::Leaves,
            price: 260,
        },
    ]
}

pub fn default_decor_items() -> Vec<DecorItem> {
    let slot_names: [(u8, &str, u32, u32); 13] = [
        (1, "Plant", 35, 6),
        (2, "Shelf", 55, 9),
        (3, "Chair", 60, 10),
        (4, "Desk Gear", 85, 14),
        (5, "Desk", 95, 16),
        (6, "Sofa", 110, 18),
        (7, "Tea Table", 65, 11),
        (8, "Rug", 50, 8),
        (9, "Poster", 40, 7),
        (10, "Calendar", 40, 7),
        (11, "Pinboard", 50, 8),
        (12, "Window", 90, 15),
        (13, "Room", 140, 22),
    ];

    let themes: [(&str, &str, CurrencyKind, f32); 5] = [
        ("oat", "Oat Cream", CurrencyKind::Leaves, 1.0),
        ("matcha", "Matcha Grove", CurrencyKind::Leaves, 1.1),
        ("blueberry", "Blueberry Mist", CurrencyKind::Leaves, 1.2),
        ("yuzu", "Yuzu Creamery", CurrencyKind::Yuzu, 1.0),
        ("espresso", "Midnight Roast", CurrencyKind::Yuzu, 1.25),
    ];

    let mut out = Vec::new();
    for (slot, part_label, base_leaves, base_yuzu) in slot_names {
        for (theme_key, theme_label, currency, mult) in themes {
            let is_starter = (slot == 12 || slot == 13) && theme_key == "oat";
            let price = if is_starter {
                0
            } else {
                match currency {
                    CurrencyKind::Leaves => (((base_leaves as f32) * mult) / 5.0).round() as u32 * 5,
                    CurrencyKind::Yuzu => ((base_yuzu as f32) * mult).round() as u32,
                }
            };
            out.push(DecorItem {
                id: format!("slot{}_{}", slot, theme_key),
                slot,
                name: format!("{} {}", theme_label, part_label),
                theme_key: theme_key.into(),
                currency,
                price,
            });
        }
    }
    out
}

pub fn catalog_snapshot() -> CatalogSnapshot {
    CatalogSnapshot {
        decor_items: default_decor_items(),
        case_styles: default_case_styles(),
        companion_skins: default_companion_skins(),
        craft_tiers: default_craft_tiers(),
    }
}

pub fn default_settings() -> AppSettings {
    let mut ambient_volumes = BTreeMap::new();
    ambient_volumes.insert("rain".into(), 0.7);
    ambient_volumes.insert("keyboard".into(), 0.0);
    ambient_volumes.insert("forest".into(), 0.0);
    ambient_volumes.insert("brown_noise".into(), 0.0);
    ambient_volumes.insert("cafe_whisk".into(), 0.0);

    AppSettings {
        sfx_enabled: true,
        music_enabled: true,
        haptic_enabled: true,
        play_music_in_background: false,
        screen_always_on: false,
        deep_focus_enabled: false,
        allowed_packages: Vec::new(),
        reminder_enabled: false,
        reminder_hour: 8,
        reminder_minute: 30,
        language: "en".into(),
        default_focus_min: 25,
        default_break_min: 5,
        ambient_volumes,
    }
}

pub fn new_default_state(first_met_iso: &str) -> AppState {
    let mut equipped_decor = BTreeMap::new();
    equipped_decor.insert(12, "slot12_oat".into());
    equipped_decor.insert(13, "slot13_oat".into());

    AppState {
        schema_version: SCHEMA_VERSION,
        onboarded: false,
        companion_name: "Kapi".into(),
        first_met_iso: first_met_iso.into(),
        active_skin: "cocoa".into(),
        unlocked_skins: vec!["cocoa".into()],
        active_case: "natural_bamboo".into(),
        unlocked_cases: vec!["natural_bamboo".into()],
        equipped_decor,
        unlocked_decor: vec!["slot12_oat".into(), "slot13_oat".into()],
        leaves: 0,
        yuzu: 0,
        tray: Vec::new(),
        sessions: Vec::new(),
        settings: default_settings(),
        feedbacks: Vec::new(),
    }
}
