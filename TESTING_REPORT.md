# JellyBurst — Testing Report

_Last run: 2026-12-06, Godot 4.7.2.stable, Windows 10/11, headless._

## Summary
| Suite | Command | Result |
|-------|---------|--------|
| Core logic | `godot --headless --path . res://tests/Test.tscn` | **PASS — 0 failures / 48 checks** |
| UI smoke | `godot --headless --path . res://tests/UiSmoke.tscn` | **PASS — 0 failures / 9 screens** |
| Gameplay autoplay | `godot --headless --path . res://tests/PlaySmoke.tscn` | **PASS — 8 real turns, 0 errors** |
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
score increases. Observed run: score 0 → 1260, moves 27 → 19, 0 errors.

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
| File | `build\JellyBurst-debug.apk` — 58,376,868 bytes (55.7 MB) |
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
- **All art is code-drawn** — cohesive but flat; no sprite sheets.
- **Automated tests cover logic and screen construction**, not pixel-level
  visual regression or full touch-gesture playback.

## How to reproduce
```powershell
$godot = "C:\Users\ASUS\Downloads\Godot_v4.7.2-stable_win64\Godot_v4.7.2-stable_win64_console.exe"
& $godot --headless --path C:\Users\ASUS\JellyBurst --import
& $godot --headless --path C:\Users\ASUS\JellyBurst res://tests/Test.tscn
& $godot --headless --path C:\Users\ASUS\JellyBurst res://tests/UiSmoke.tscn
```
