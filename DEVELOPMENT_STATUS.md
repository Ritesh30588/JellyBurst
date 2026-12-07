# JellyBurst — Development Status

_As of 2026-12-07._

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
| VFX | ✅ Done | Particles, shockwave rings, floating score, combo glow, screen shake, haptics |
| Ads | ⚠️ Prepared only | No plugin; fallback grants reward instantly |
| Android export config | ✅ Configured | `export_presets.cfg`, ARM64 + ARMv7 |
| CI APK build | ✅ Verified | GitHub Actions run **success**; artifact downloaded |
| **APK file** | ✅ Built | `build\JellyBurst-debug.apk` (55.7 MB), signed, package `com.jellyburst.game` |
| GitHub repo | ✅ Live | https://github.com/Ritesh30588/JellyBurst |
| Release | ✅ Published | https://github.com/Ritesh30588/JellyBurst/releases/tag/v1.0.0 |

## Verification
- Logic tests: **48 checks, 0 failures**.
- UI smoke: **9 screens, 0 failures**.
- Gameplay autoplay: **8 real turns, 0 errors** (board stays filled, score rises).
- Touch input: **2 viewport touch swaps, 0 errors**.
- Boot: no runtime errors.
- Visual captures at 720×1280 reviewed for gameplay (`build\game_shot.png`).
- Referenced screens all exist in `Router`; no dead buttons to missing screens.

## Visual pass (2026-12-07)
- Gameplay rebuilt for a bright casual look: pastel gradient + bokeh background,
  white rounded HUD and booster cards, large board, readable objective chips.
- Candies are now **fruit-shaped jellies** drawn from primitives — strawberry,
  orange, lemon, green apple, blueberry and grape — with leaves, gloss and seeds.
- Jelly blockers render as translucent purple jelly tiles; all eight blocker
  types keep dedicated art.
- Booster buttons are 5 + 4 centred cards with vector icons and live counts.
- Screenshot harness: `tools/ScreenshotGame.tscn` (`--screen=`, `--level=`).

## Game-feel + full theme pass (2026-12-07)
- Swap animation is now a **bouncing arc** with squash/stretch and rotation.
- Candy clears pop with a scale punch, white flash, rotation jitter, colour-ramped
  particles and budgeted shockwave rings; falling candies land with a bounce.
- Added floating `+score`, animated score roll-up, screen shake, combo banner with
  a full-screen additive "sugar rush" glow and a board punch.
- Added an idle diagonal light sweep over the board and confetti on the win screen.
- Mobile haptics for swaps, pops, specials, boosters and wins.
- Performance: idle candies no longer redraw every frame (only selected/special
  ones animate), so vector art stays cheap on phones.
- **All screens** converted to the bright candy theme: splash, main menu, mode
  select, world map, result, shop, settings, daily reward, achievements.
- Router now fades each screen in instead of hard-cutting.
- New capture tool: `tools/ActionShot.tscn` (six effect frames per run).

## Known limitations (not hidden)
1. The APK is **debug-signed** (not Play Store ready) and ~56 MB.
2. AdMob is not integrated; the "Remove Ads" purchase is cosmetic.
3. Art and audio are generated at runtime / synthesised. All screens now share
   the bright candy theme, but the art is vector/procedural rather than painted.
4. Daily Challenge reuses campaign levels by date, not bespoke daily puzzles.
5. No leaderboard/cloud save; progress is device-local.
6. Mascot is static art; animated character reactions are not implemented.
7. Local export still needs JDK/Android SDK/export templates; CI is the build path.

## Next steps
1. Install `build\JellyBurst-debug.apk` on a device and play-test.
2. Deepen daily challenge generation.
3. Integrate AdMob with test IDs and a consent flow.
4. Replace code-drawn art with a sprite pass if desired.
5. Add animated mascot reactions and a level-intro fly-in.
