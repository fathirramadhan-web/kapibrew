<p align="center">
  <img src="assets/icon/kapibrew_icon.png" alt="Kapibrew App Icon" width="88" />
</p>

<h1 align="center">Kapibrew</h1>

<p align="center">
  <strong>Offline-first cozy Pomodoro focus timer, matcha bakery companion, and interactive 2.5D studio built with Flutter, Rust FFI, and Android Kotlin.</strong>
</p>

<p align="center">
  100% free progression · Zero subscriptions or paywalls · Procedural offline WAV audio · Local JSON backup
</p>

---

## Overview

**Kapibrew** turns every focus session into warm progress inside a customizable 2.5D miniature studio. Instead of punishing streak anxiety or gating productivity tools behind subscriptions, focus sessions brew matcha treats alongside **Kapi** and unlock companions, architectural studio cases, room furniture, analytics, Deep Focus app blocking, and ambient soundscapes purely through focused time.

Every domain rule—session grading, pastry rewards, catalog unlocks, streak calculations, multi-period analytics, and persistent JSON state—lives in an offline **Rust FFI** library (`kapibrew_core`), paired with a custom vector-rendered **Flutter** interface and a native **Android Kotlin** layer for exact timer alarms and Deep Focus app monitoring.

---

## Screenshots

### 1. Opening Animation, Onboarding & Studio Home

| Animated Reel Opening | 5-Panel Story Comic | Interactive Room Presets | Cozy Studio Home |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/intro_reel.png" alt="Animated Reel Opening" width="190" /> | <img src="docs/images/intro_comic.png" alt="5-Panel Story Comic" width="190" /> | <img src="docs/images/room_themes.png" alt="Room Themes Showcase" width="190" /> | <img src="docs/images/home_studio.png" alt="Home Studio Diorama" width="190" /> |

### 2. Focus Timer, Bakery Box & Analytics

| Focus Setup | Active Matcha Whisking | 6-Slot Bakery Box | Multi-Period Stats |
| :---: | :---: | :---: | :---: |
| <img src="docs/images/focus_setup.png" alt="Focus Setup Screen" width="190" /> | <img src="docs/images/focus_active.png" alt="Active Focus Session" width="190" /> | <img src="docs/images/bakery_box.png" alt="Bakery Box Modal" width="190" /> | <img src="docs/images/stats_analytics.png" alt="Analytics Modal" width="190" /> |

### 3. Architectural Cases & Costumed Companions

| Distinct Architectural Cases | Unique Companion Designs |
| :---: | :---: |
| <img src="docs/images/decor_cases.png" alt="Case Variants" width="210" /> | <img src="docs/images/decor_companions.png" alt="Companion Variants" width="210" /> |

---

## User Flow & Gameplay Loop

### End-to-End Application Flow

```mermaid
flowchart TD
    Launch([App Launch]) --> Splash["Loading Splash (Whisking Kapi + Progress Bar)"]
    Splash --> CheckOnboard{Onboarded?}

    CheckOnboard -- No --> Reel["Stage 1: 3-Clip Animated Reel Feed (LoopClip)"]
    Reel --> Comic["Stage 2: 5-Panel Illustrated Story Comic"]
    Comic --> Drained["Stage 3: Drained Companion Reveal Dialogue"]
    Drained --> Pact["Chapter Naming + 3s Focus Pact Demo + Theme Preview"]
    CheckOnboard -- Yes --> Home["Home Studio (2D Roaming Companion + Live Sky/Time)"]
    Pact --> Home

    Home --> Setup["Focus Setup (Count Down / Count Up + Deep Focus Guard)"]
    Home --> Box["6-Slot Bakery Box (Ship Pastries -> Bamboo Leaves + Golden Yuzu)"]
    Home --> Decor["Decor Studio (13 Room Slots, 6 Cases, 6 Companions + Preview)"]
    Home --> Stats["Analytics (Summary, Day, Week, Month Heatmap, Year)"]
    Home --> Settings["Profile & Settings (BGM/SFX/Haptics, Reminders, EN/ID, Backup)"]

    Setup --> Active["Active Focus (Whisking Animation + 5-Channel Ambient Mixer)"]
    Active -- "Cancel < 10s (Grace)" --> Home
    Active -- "Abandon >= 10s" --> Burnt["Burnt Matcha Puff -> Added to Bakery Box"]
    Active -- "Complete >= 5 min" --> Craft["Fresh Matcha Treat -> Added to Bakery Box"]
    Craft --> BreakSetup["Optional Break Timer (1-30 min)"]
    Burnt --> Home
    BreakSetup --> Home
```

### Detailed Screen Flow

1. **Startup & First-Time Story Opening (`main.dart`, `intro_sequence.dart`, `onboarding_screen.dart`)**
   - Every launch begins with `_KapibrewLoadingSplash` displaying Kapi whisking matcha and an animated progress bar until the Rust store finishes initializing.
   - New users experience a **3-stage animated opening**:
     - **LoopClip Feed**: Three looping vertical short-video clips (`@KapiReel`, `@NightBoba`, `@ScrollTrap`) with bouncy animations, floating hearts, rotating music badge, swipe-up gestures, and a segmented progress bar.
     - **5-Panel Comic Page**: Sequential asymmetric story panels illustrating late-night screen fatigue (`HOT` notification burst, thumb scrolling, harsh glare, and `"Phew"` exhale).
     - **Studio Discovery**: A darkened vignette overlay introduces Kapi in the `drained` pose (`"AHHH! I'm totally drained. I want my attention back!"`) before transitioning to naming your companion, running an interactive 3-second Focus Pact demo, and previewing decorated room presets.
2. **Living Studio Home (`home_screen.dart`, `room_diorama.dart`, `capybara_painter.dart`)**
   - `SkyBackdrop` adapts sky gradients, clouds, drifting sakura/yuzu petals, stars, and moonlight across **Day**, **Sunset**, and **Night** hours.
   - Inside `RoomDiorama`, your active companion roams freely in 2D across the floor (`x` and depth-scaled `y`, flipping left/right) and cycles autonomously through `walk`, `idle`, `sweep`, `sip`, `stretch`, and `wave` poses (tapping celebrates with speech quotes).
3. **Focus Session & Break Cycle (`focus_setup_screen.dart`, `focus_active_screen.dart`)**
   - Choose **Count Down** (`5–120 min`) or **Count Up** (`up to 120 min`), optionally toggle **Deep Focus Mode** (`UsageStatsManager` + overlay whitelist guard), and adjust offline ambient audio levels.
   - Canceling within the first **10 seconds** safely aborts with zero penalty; leaving after 10 seconds bakes a **Burnt Matcha Puff**; finishing yields a tiered treat based on elapsed minutes and optionally transitions into a customizable **Break** (`1–30 min`).
4. **Bakery Box Economy & Studio Customization (`bakery_box_modal.dart`, `decor_modal.dart`)**
   - Completed treats fill a **6-slot Bakery Box**. Shipping the box converts treats into **Bamboo Leaves** and **Golden Yuzu**.
   - Spend earned currencies in `DecorStudioModal`—complete with live **Preview** mode—across:
     - **65 Room Decorations** (`13` interactive numbered pin slots × `5` cozy colorways) with custom slot-accurate item artwork thumbnails (`DecorItemThumbnail`) and perspective-grounded placement.
     - **6 Architectural Case Shells** (`CaseStyleThumbnail` + full diorama frame geometry, roofs, awnings, consoles, and feet).
     - **6 Distinct Companions** with custom silhouettes, ears, tails, headgear, facial markings, and outfits.

---

## Focus Rewards & Economy

Every feature, decoration slot, outer case, companion skin, sound track, and analytics view is **100% free** and unlocked exclusively through focus sessions:

| Session Length | Crafted Pastry (`rust/src/catalog.rs`) | Leaves Reward | Golden Yuzu Reward |
| :--- | :--- | :---: | :---: |
| `< 5 min` (Abandoned after 10s) | `Burnt Matcha Puff` | 0 | 0 |
| `5 – 14 min` | `Iced Matcha Cup` | 15 | 2 |
| `15 – 24 min` | `Matcha Cream Puff` | 28 | 4 |
| `25 – 44 min` | `Boba Brown Sugar Latte` | 45 | 8 |
| `45 – 74 min` | `Yuzu Cream Tartlet` | 75 | 14 |
| `75+ min` | `Golden Matcha Souffle` | 120 | 24 |

### Studio Customization Inventory

- **13 Grounded Room Slots**: Corner Plant (`1`), Side Shelf (`2`), Chair (`3`), Desk Gear (`4`), Desk (`5`), Sofa (`6`), Tea Table (`7`), Rug (`8`), Poster (`9`), Calendar (`10`), Pinboard (`11`), Window (`12`), and Room Walls & Floor (`13`) across `oat`, `matcha`, `blueberry`, `yuzu`, and `espresso` palettes.
- **6 Architectural Cases**: `Natural Bamboo`, `Sakura Cafe` (striped scalloped pastry awning), `Matcha Greenhouse` (pitched glass gable conservatory with botanical vine), `Retro Studio` (walnut radio cabinet with tuning marquee, speaker slits, rotary dials & angled legs), `Yuzu Game Cube` (dual-antenna handheld TV console with D-pad & A/B buttons), and `Capybara Hut` (domed wooden capybara ears & sprout crest).
- **6 Costumed Companions**: `Cocoa Kapi` (twin-leaf sprout), `Barista Matcha` (cream beret & barista scarf), `Onsen Yuzu` (spa towel, yuzu crown & striped haramaki band), `Chef Croissant` (fluted baker toque & red kerchief apron), `Aka Panda` (tufted ears, cream eye mask, espresso paws, knit scarf & ringed wagging tail), and `Sakura Bunny` (floppy lop ears, sakura ribbon bow, cotton tail & pastel collar).

---

## Architecture

Kapibrew separates UI rendering, domain logic/persistence, and Android OS integrations across three clean layers:

```mermaid
flowchart LR
    subgraph Flutter["Flutter UI Layer (lib/)"]
        Screens["Screens & Modals\n(Home, Onboarding, Focus, Decor, Stats, Bakery Box)"]
        Painters["Custom Canvas Painters\n(RoomDiorama, CapybaraCharacter, OpeningIntroSequence)"]
        Ctrl["AppController (ChangeNotifier)\n+ KapibrewAudioEngine (audioplayers)"]
        FFIBridge["RustBridge (dart:ffi)"]
        PlatformBridge["NativeBridge (MethodChannel)"]
    end

    subgraph Rust["Rust Core Engine (rust/src/)"]
        CAPI["C ABI Exports (lib.rs)\nJSON Request / Response"]
        Engine["Economy, Timer & Backup Engine (engine.rs)"]
        Catalog["65 Decor, 6 Cases, 6 Skins, 6 Tiers (catalog.rs)"]
        StatsEngine["Streaks & Period Aggregations (stats.rs)"]
        AudioSynth["Procedural WAV Synth (audio_gen.rs)"]
    end

    subgraph Android["Android Kotlin Layer (android/)"]
        MethodHost["MainActivity.kt\n(Permissions, Haptics, App List, Wake Lock)"]
        DeepFocus["DeepFocusService.kt\n(UsageStatsManager + Overlay Shield)"]
        Alarms["TimerAlarmReceiver.kt & NotificationHelper.kt\n(Exact Focus/Break & Daily Reminders)"]
    end

    Screens --> Ctrl
    Painters --> Ctrl
    Ctrl --> FFIBridge
    Ctrl --> PlatformBridge
    FFIBridge <--> CAPI
    CAPI --> Engine
    Engine --> Catalog
    Engine --> StatsEngine
    PlatformBridge <--> MethodHost
    MethodHost --> DeepFocus
    MethodHost --> Alarms
```

### Audio Synthesis & Mixers

All 10 `.wav` files bundled in `assets/audio/` (`bgm_studio.wav`, `rain.wav`, `keyboard.wav`, `forest.wav`, `brown_noise.wav`, `cafe_whisk.wav`, `sfx_tap.wav`, `sfx_brew_done.wav`, `sfx_ship.wav`, `sfx_fail.wav`) are deterministically generated offline by `rust/src/audio_gen.rs` via `cargo run --bin gen_audio`—ensuring zero external audio licensing dependencies.

---

## Project Structure

```text
kapibrew/
├── assets/
│   ├── audio/                        # 10 procedural offline WAV tracks & SFX
│   └── icon/
│       └── kapibrew_icon.png         # Original Kapibrew launcher artwork
├── docs/
│   └── images/                       # App screenshots embedded in README
├── lib/
│   ├── main.dart                     # App entrypoint, splash screen & phase router
│   ├── core/
│   │   ├── app_controller.dart       # State notifier, focus/break timer & audio mixer
│   │   ├── models.dart               # Immutable Dart models & EN/ID L10n strings
│   │   ├── native_bridge.dart        # Android MethodChannel wrapper
│   │   ├── rust_bridge.dart          # dart:ffi bindings to kapibrew_core
│   │   └── theme.dart                # Cozy matcha/cream palette & pillow buttons
│   ├── modals/
│   │   ├── bakery_box_modal.dart     # 6-slot tray inspection & currency shipping
│   │   ├── decor_modal.dart          # 13-slot Decor, Case & Companions shop + Preview
│   │   ├── profile_and_settings_modals.dart  # Profile card, settings, allow-list & backup
│   │   └── stats_modal.dart          # Summary, Day, Week, Month heatmap & Year charts
│   ├── screens/
│   │   ├── onboarding_screen.dart    # Multi-step intro, nickname & Focus Pact demo
│   │   ├── home_screen.dart          # Living studio home, clock, box badge & actions
│   │   ├── focus_setup_screen.dart   # Timer config, Deep Focus toggle & Break setup
│   │   └── focus_active_screen.dart  # Active countdown, ambient mixer & session result
│   └── widgets/
│       ├── capybara_painter.dart     # 6 companions, 12 poses, icons & treat painters
│       ├── intro_sequence.dart       # 3-clip Reel feed, 5-panel comic & dialogue overlay
│       └── room_diorama.dart         # 2.5D room diorama, 2D roaming & item/case thumbs
├── rust/
│   ├── Cargo.toml
│   └── src/
│       ├── lib.rs                    # C FFI entrypoints & core unit tests
│       ├── models.rs                 # Serializable state & catalog structs
│       ├── catalog.rs                # 65 decor items, 6 cases, 6 skins & craft tiers
│       ├── engine.rs                 # Purchase, equip, shipping, streaks & JSON backup
│       ├── stats.rs                  # Day/Week/Month/Year focus analytics
│       ├── audio_gen.rs              # Procedural WAV synthesis library
│       └── bin/gen_audio.rs          # CLI tool generating assets/audio/*.wav
├── android/
│   └── app/src/main/
│       ├── jniLibs/                  # Prebuilt libkapibrew_core.so (arm64-v8a, armeabi-v7a, x86_64)
│       └── kotlin/com/fathirramadhan/kapibrew/
│           ├── MainActivity.kt       # Platform channels & installed app queries
│           ├── DeepFocusService.kt   # Foreground monitor & overlay distraction blocker
│           ├── NotificationHelper.kt # Timer & reminder notification channels
│           └── TimerAlarmReceiver.kt # Exact AlarmManager broadcast receiver
└── test/
    └── widget_test.dart              # Flutter UI & Rust FFI integration test suite
```

---

## Build & Verification

### Prerequisites

- **Flutter SDK** (`Dart ^3.7.0`)
- **Rust Toolchain** (`cargo`) with Android NDK (`ndkVersion = "27.0.12077973"`) targets (`aarch64-linux-android`, `armv7-linux-androideabi`, `x86_64-linux-android`) and host desktop target if modifying Rust logic
- **JDK 21** for Android Gradle builds

### Run Tests & Static Analysis

```bash
cd rust
cargo test --offline

cd ..
flutter analyze
flutter test
```

### Rebuild Native Rust Libraries

```bash
cd rust
cargo build --release --offline
cargo build --release --offline --target aarch64-linux-android
cargo build --release --offline --target armv7-linux-androideabi
cargo build --release --offline --target x86_64-linux-android
```

### Build Android Release APK

```bash
flutter build apk --release
```
