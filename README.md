# JellyBurst: Match Adventure

**Match • Blast • Conquer!**

An original, offline, portrait Match-3 puzzle adventure for Android, built with
**Godot 4.7.2 / GDScript**. All art, audio and level data are generated/original —
no Candy Crush assets, characters, sounds or level layouts are used.

- **Package ID:** `com.jellyburst.game`
- **Version:** 1.0.0 (version code 1)
- **Studio:** JellyBurst Studios
- **Orientation:** Portrait, reference resolution 720x1280, GL Compatibility
- **Project folder:** `C:\Users\ASUS\JellyBurst`

## Features implemented

- 8x8 match-3 board with horizontal, vertical and L/T detection, cascades and chain reactions.
- Special candies: Striped (H/V), Wrapped, Colour Bomb, Rainbow, Lightning, Fire, Magic Star.
- Special-combination engine with a safe activation queue (no infinite loops).
- 9 in-game boosters + persistent inventory (Hammer, Hand, Shuffle, Blast, +5 Moves,
  Colour Cleaner, Row Blaster, Column Blaster, Rainbow).
- Blockers: Jelly, Ice, Crate (multi-hit), Stone, Honey, Bubble, Locked, Chocolate.
- Objectives: score target, jelly clearing, blocker clearing.
- Modes: Classic Adventure, Time Challenge, Endless Challenge, Daily Challenge.
- 100 level configurations (`data/levels.json`) with a validation test.
- Scoring: 60 / 120 / 200 / 150 for 3/4/5/L-T, cascade multipliers, special bonuses.
- Lives (time regeneration), coins, stars, shop, daily rewards, achievements.
- Save system (`user://save.json`) for progress, economy and settings.
- Original synthesised SFX + looping music, independent sound/music toggles.
- Code-drawn fruit-shaped jelly candies, glossy HUD cards, particles, screen shake and animated UI.
- Game-feel pass: bouncing arc swaps, candy pops with colour-ramped particles and
  shockwave rings, floating score, combo banners, sugar-rush glow, board light
  sweep, score roll-up and haptic feedback on supported phones.
- Consistent bright candy theme on every screen (splash, menu, modes, map, game,
  result, shop, settings, daily, achievements).
- Android export preset (ARM64 + ARMv7) and a GitHub Actions debug-APK workflow.

## Project structure

```
project.godot          project config (720x1280, portrait, GL Compatibility)
export_presets.cfg     Android export (com.jellyburst.game)
data/levels.json       100 level definitions
scenes/Main.tscn       boot scene
scripts/main.gd        root: CanvasLayer + screen router
scripts/autoload/      SaveManager, GameState, AudioManager, LevelDB, Router, Ads
scripts/core/          BoardLogic (pure, unit-tested match-3 engine)
scripts/ui/            all screens + CandyView / BoardView / UIKit / Palette
assets/images/         icon.svg + generated PNG launcher icons
assets/audio/          generated WAV effects + music
tools/                 gen_levels.py, make_sfx.py, make_icons.gd
tests/                 headless logic tests + UI smoke test
.github/workflows/     build-apk.yml (cloud debug APK)
```

## Run locally

```
"C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64.exe" --path C:\Users\ASUS\JellyBurst
or open the project in the Godot 4.7.2 editor and press F5.
```

## Tests

```
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\JellyBurst res://tests/Test.tscn
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\JellyBurst res://tests/UiSmoke.tscn
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\JellyBurst res://tests/PlaySmoke.tscn
Godot_v4.7.2-stable_win64_console.exe --headless --path C:\Users\ASUS\JellyBurst res://tests/InputSmoke.tscn
```

Expected: `TESTS_DONE failures=0`, `UI_SMOKE_DONE failures=0`,
`PLAY_SMOKE_DONE ... errors=0`, `INPUT_SMOKE_DONE ... errors=0`.

To review a screen visually at 720×1280 (writes `build\<screen>_shot.png`):

```
Godot_v4.7.2-stable_win64_console.exe --path C:\Users\ASUS\JellyBurst res://tools/ScreenshotGame.tscn -- --screen=game --level=21
Godot_v4.7.2-stable_win64_console.exe --path C:\Users\ASUS\JellyBurst res://tools/ScreenshotGame.tscn -- --screen=result --level=12
```

To review the moment-to-moment effects (swap, pop, particles, combo banner),
`tools/ActionShot.tscn` plays one real swap and writes six frames:

```
Godot_v4.7.2-stable_win64_console.exe --path C:\Users\ASUS\JellyBurst res://tools/ActionShot.tscn -- --level=21
```

## Android APK

The APK is built in the cloud by `.github/workflows/build-apk.yml` using
`barichello/godot-ci:4.7.2` (Godot + JDK + Android SDK preinstalled).

- GitHub repo: **https://github.com/Ritesh30588/JellyBurst**
- Workflow: **Actions → Build Android APK**
- Artifact: `JellyBurst-debug-apk`
- Verified build: package `com.jellyburst.game`, version 1.0.0, ARM64 + ARMv7,
  signed debug APK (~56 MB).

See `ANDROID_BUILD_GUIDE.md` for exact steps and the local-SDK limitation.

## Documentation

`GAME_DESIGN_DOCUMENT.md`, `GAME_MECHANICS.md`, `SPECIAL_POWERS.md`,
`LEVEL_DESIGN.md`, `GAME_ECONOMY.md`, `MONETIZATION_GUIDE.md`,
`ANDROID_BUILD_GUIDE.md`, `TESTING_REPORT.md`, `DEVELOPMENT_STATUS.md`.
