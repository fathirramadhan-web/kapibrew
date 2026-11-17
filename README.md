# Kapibrew

Kapibrew is an offline-first cozy Pomodoro focus timer, matcha bakery companion, and room-decorating studio built with **Rust FFI** and **Flutter**.

## Features

- **Focus & Break Timers**: Count Down (`5–120 min`) and Count Up (`up to 120 min`) modes with a 10-second cancellation grace period, hold-to-stop confirmation, and customizable Break timers (`1–30 min`).
- **Original Capybara Companion & Matcha Bakery**: Focus beside **Kapi** the Capybara as it whisks matcha and bakes artisan treats (`Iced Matcha Cup`, `Matcha Cream Puff`, `Boba Brown Sugar Latte`, `Yuzu Cream Tartlet`, `Golden Matcha Souffle`) into a 6-slot Bakery Box.
- **100% Free Progression**: Ship Bakery Box orders to earn **Bamboo Leaves** and **Golden Yuzu**. Unlock all 13 room decoration slots, 4 outer studio cases, and 3 Capybara companion skins purely through focus sessions—with zero subscriptions or paywalls.
- **Dynamic Day, Sunset & Night Studio**: Sky backdrop, drifting clouds/petals/stars, and room window lighting adapt automatically to the time of day.
- **Deep Focus App Guard (Android)**: Native Kotlin foreground monitor using Android `UsageStatsManager` and `SYSTEM_ALERT_WINDOW` with a customizable Allowed Apps list.
- **Procedural Ambient Sound Mixer**: Five loopable ambient tracks (`Rain`, `Keyboard`, `Forest`, `Brown Noise`, `Matcha Whisk`) synthesized offline in Rust with independent volume sliders, plus cozy studio BGM and sound effects.
- **Full Analytics & JSON Backup**: Summary, Day, Week, Month heatmap, and Year charts powered by the Rust stats engine, alongside local JSON backup import/export and EN/ID localization.

## Architecture

- `rust/`: Core Rust FFI library (`kapibrew_core`) handling persistent state, economy/catalog rules, statistics aggregation, and procedural WAV audio synthesis.
- `lib/`: Flutter UI, custom canvas character and 2.5D room diorama painters, FFI bridge, and Android platform channel bindings.
- `android/`: Native Kotlin layer for Deep Focus foreground app monitoring, exact alarm notifications, installed-app allow-list loading, haptics, and wake-lock control.

## Testing

```bash
cd rust && cargo test --offline
flutter analyze
flutter test
```
