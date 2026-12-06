# JellyBurst — Development Status

_As of 2026-12-06._

## Project
- Name: **JellyBurst: Match Adventure**
- Tagline: **Match • Blast • Conquer!**
- Engine: **Godot 4.7.2** (GDScript, GL Compatibility)
- Package: `com.jellyburst.game`
- Version: 1.0.0
- Folder: `C:\Users\ASUS\JellyBurst`
- Snapshot backup before the rebrand:
  `C:\Users\ASUS\SugarSprout_backup_20261206_184150.zip`

## Status by system
| System | Status | Notes |
|--------|--------|-------|
| Match-3 engine | ✅ Done | 8x8, L/T, cascades, dead-board shuffle |
| Specials (8) | ✅ Done | Striped H/V, Wrapped, Bomb, Rainbow, Lightning, Fire, Star |
| Special combinations | ✅ Done | Full matrix, safe activation queue with cap |
| Boosters (9) | ✅ Done | Persistent inventory, coin shop |
| Blockers (8) | ✅ Done | Jelly, Ice, Crate, Stone, Honey, Bubble, Locked, Chocolate |
| Objectives | ✅ Done | Score, jelly, blocker (targets clamped to reality) |
| Modes (4) | ✅ Done | Classic, Time, Endless, Daily |
| Levels (100) | ✅ Done | `data/levels.json`, validated by tests |
| World map (5 regions) | ✅ Done | Sequential unlock, stars |
| UI screens (12) | ✅ Done | Splash, menu, modes, map, game, pause, result, shop, settings, daily, achievements |
| Save system | ✅ Done | `user://save.json`, merge-on-load |
| Economy | ✅ Done | Coins, lives regen, stars, daily streak |
| Audio | ✅ Done | 12 original synthesised SFX + looping music |
| VFX | ✅ Done | Particles, screen shake, tweened cascades |
| Ads | ⚠️ Prepared only | No plugin; fallback grants reward instantly |
| Android export config | ✅ Configured | `export_presets.cfg`, ARM64 + ARMv7 |
| CI APK build | ✅ Workflow ready | GitHub Actions `barichello/godot-ci:4.7.2` |
| **APK file** | ❌ Not built locally | Blocked on missing JDK/SDK/templates; use CI |

## Verification
- Logic tests: **48 checks, 0 failures**.
- UI smoke: **9 screens, 0 failures**.
- Gameplay autoplay: **8 real turns, 0 errors** (board stays filled, score rises).
- Boot: no runtime errors.
- Referenced screens all exist in `Router`; no dead buttons to missing screens.

## Known limitations (not hidden)
1. No APK exists on this machine yet — the cloud workflow must run once.
2. AdMob is not integrated; the "Remove Ads" purchase is cosmetic.
3. Art and audio are generated at runtime / synthesised; they are original but
   not final-production quality.
4. Daily Challenge reuses campaign levels by date, not bespoke daily puzzles.
5. No leaderboard/cloud save; progress is device-local.
6. Mascot is static art; animated character reactions are not implemented.

## Next steps
1. Push to GitHub and run the APK workflow; download and test the artifact.
2. Optionally deepen daily challenge generation.
3. Integrate AdMob with test IDs and a consent flow.
4. Replace code-drawn art with a sprite pass if desired.
