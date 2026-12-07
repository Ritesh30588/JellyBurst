# JellyBurst — Testing Report

_Last run: 2026-12-07, Godot 4.7.2.stable, Windows 10/11._

## Summary
| Suite | Command | Result |
|-------|---------|--------|
| Core logic | `godot --headless --path . res://tests/Test.tscn` | **PASS — 0 failures / 48 checks** |
| UI smoke | `godot --headless --path . res://tests/UiSmoke.tscn` | **PASS — 0 failures / 9 screens** |
| Gameplay autoplay | `godot --headless --path . res://tests/PlaySmoke.tscn` | **PASS — 8 real turns, 0 errors** |
| Touch input | `godot --headless --path . res://tests/InputSmoke.tscn` | **PASS — 2 touch swaps, 0 errors** |
| Boot | `godot --headless --path . --quit-after 300 res://scenes/Main.tscn` | **PASS — no errors** |
| Import | `godot --headless --path . --import` | **PASS — exit 0** |

## Core logic tests (`tests/test_runner.gd`)
Coverage includes:
- Board generation has no pre-existing matches and at least one valid move.
- Horizontal, vertical and L/T match detection.
- Valid swap accepted / invalid swap reverted.
- Special creation for 4-in-a-row, 5-in-a-row and L/T.
- Special activation and combination resolution (striped/wrapped/bomb/rainbow/
  lightning/fire/star pairs).
- `expand_specials` terminates (visited set + safety cap).
- Gravity + refill keeps the board full and consistent.
- Dead-board shuffle restores a playable board.
- Full turn resolution terminates after cascades.
- `clone()` independence.
- Level database: exactly **100** levels, `validate()` clean, level 1 and 100
  readable.

## UI smoke test (`tests/ui_smoke.gd`)
Instantiates and renders one frame of: main menu, world map, mode select,
gameplay, result, shop, settings, daily reward, achievements. A script error or
missing resource fails the run. All 9 screens pass.

## Gameplay autoplay test (`tests/play_smoke.gd`)
Boots the real gameplay screen, queries the live board for valid moves and
executes **8 actual swaps** through the same input path as the player, waiting
for every cascade animation. It asserts the board stays fully populated and the
score increases. Observed run: score 0 → 1700, moves 27 → 19, 0 errors.

## Touch input test (`tests/input_smoke.gd`)
Pushes real `InputEventScreenTouch` / `InputEventScreenDrag` events through the
viewport (the same path a phone uses) and verifies a one-tap swap plus a
two-tap swap both move candies and consume a move. Guards against the earlier
bug where taps never reached the board. Result: `INPUT_SMOKE_DONE tests=2 errors=0`.

## Visual capture (`tools/ScreenshotGame.tscn`)
Renders any UI screen at 720×1280 to `build/<screen>_shot.png` for review:

```powershell
& $godot --path C:\Users\ASUS\JellyBurst res://tools/ScreenshotGame.tscn -- --screen=game --level=21
& $godot --path C:\Users\ASUS\JellyBurst res://tools/ScreenshotGame.tscn -- --screen=main_menu
```

The gameplay screen was rebuilt around this capture: bright pastel backgrounds,
white rounded HUD/booster cards, fruit-shaped jelly candies (strawberry, orange,
lemon, apple, blueberry, grape) and readable blocker overlays.

## Game-feel / effects capture (`tools/ActionShot.tscn`)
Plays one real swap and records six frames (`build/action_0..4.png`,
`build/combo_banner.png`) so swap arcs, candy pops, particles, shockwave rings,
floating score and the combo banner can be inspected. Verified on level 21:

```powershell
& $godot --path C:\Users\ASUS\JellyBurst res://tools/ActionShot.tscn -- --level=21
```

Effects implemented and reviewed in these frames:
- Bouncing arc swap with squash/stretch and slight rotation.
- Per-candy pop: scale punch, bright flash, rotation jitter, colour-ramped
  particles and an expanding ring (budgeted so big clears stay smooth).
- Floating `+score`, animated score roll-up, screen shake.
- Combo banner (`NICE!` → `SUGAR RUSH` → `LEGENDARY!`) with a full-screen
  additive sugar-rush glow and board punch.
- Idle diagonal light sweep over the board; celebration bursts on win.
- Haptic pulses on mobile for swaps, pops, specials and wins (no-op on desktop).

## Manual verification performed
- Splash → menu → mode select → world map → level → gameplay boots.
- Board renders candies and blockers, swipe/tap input resolves matches.
- Boosters deduct inventory only on successful use.
- Result screen receives win/lose payload and renders stars/coins.
- Pause overlay resume/restart/quit work.

## APK verification (cloud build)
| Check | Result |
|-------|--------|
| GitHub Actions run | **success** (`Build Android APK`) |
| Artifact | `JellyBurst-debug-apk` downloaded |
| File | `build\JellyBurst-debug.apk` — 58,406,457 bytes (55.7 MB) |
| Build source | commit `dbe1e03` — Actions run `47745850982` |
| Archive integrity | 201 zip entries; `AndroidManifest.xml`, `resources.arsc`, `classes.dex` present |
| Native libs | `lib/arm64-v8a/libgodot_android.so` + `lib/armeabi-v7a/libgodot_android.so` |
| Signature | `META-INF/ANDROIDD.RSA`, `ANDROIDD.SF`, `MANIFEST.MF` |
| Package / version | `com.jellyburst.game` / `1.0.0` (read from binary manifest) |
| Launcher label | `JellyBurst` string present in `resources.arsc` |
| Release | https://github.com/Ritesh30588/JellyBurst/releases/tag/v1.0.0 |

Not yet verified: installation and gameplay on a physical Android device
(no device/emulator attached to this machine).

## Known limitations
- **APK not built locally** — no Android export templates/JDK/SDK on this machine;
  the CI workflow is the delivery path (see `ANDROID_BUILD_GUIDE.md`).
- **Ads are a stub** — no AdMob plugin, reward is granted immediately (by design).
- **Audio is synthesised** — original but simple; not studio-quality.
- **All art is code-drawn** — the gameplay screen uses glossy fruit-shaped jelly
  candies, but the menu screens still use the original dark theme; no sprite
  sheets or external art.
- **Automated tests cover logic and screen construction**, not pixel-level
  visual regression or full touch-gesture playback.

## How to reproduce
```powershell
$godot = "C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe"
& $godot --headless --path C:\Users\ASUS\JellyBurst --import
& $godot --headless --path C:\Users\ASUS\JellyBurst res://tests/Test.tscn
& $godot --headless --path C:\Users\ASUS\JellyBurst res://tests/UiSmoke.tscn
& $godot --headless --path C:\Users\ASUS\JellyBurst res://tests/PlaySmoke.tscn
& $godot --headless --path C:\Users\ASUS\JellyBurst res://tests/InputSmoke.tscn
```
