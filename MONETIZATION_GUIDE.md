# JellyBurst — Monetization Guide

## Current state (honest)
The shipped build is **fully playable offline with no real-money purchases and
no live ads**. There is no in-app billing integration and no ad SDK compiled in.

- `scripts/autoload/ads.gd` is a *preparation layer*: it exposes
  `is_available()`, `show_rewarded()`, `show_interstitial()` and falls back to
  granting the reward immediately when no ad plugin is present.
- The Shop charges **coins only**.
- "Remove Ads" is a coin sink and only flips a save flag; since no ads are
  shown, it is explicitly cosmetic in this build.

## Why no AdMob yet
A Godot 4.7.2-compatible AdMob plugin was not bundled. Adding one requires:
1. An Android plugin (.aar) built for the exact Godot version, or the
   `poing-studios/godot-admob-android` plugin matching 4.x.
2. An AdMob account, app ID and ad-unit IDs.
3. Enabling the plugin in `export_presets.cfg` and adding the Android
   permissions/`APPLICATION_ID` meta-data.

None of that can be validated without a local Android toolchain, so it was left
as a documented integration point rather than a fake "watch ad" button.

## Integration plan
1. Add the AdMob plugin binary and enable it in the export preset.
2. In `ads.gd`, replace the fallback branch with real calls:
   - `Ads.show_rewarded(callback)` → grant coins/booster on `on_rewarded`.
   - `Ads.show_interstitial()` after a level result.
3. Use Google's **test ad unit IDs** during development; never ship test IDs.
4. Add a consent flow (UMP/GDPR) before requesting ads in the EEA.
5. Keep the offline fallback: if the plugin fails to initialise, grant the
   reward instead of blocking the player.

## Suggested reward economy (when live)
| Placement | Suggested value |
|-----------|-----------------|
| Rewarded "double coins" after a win | +100% level coins |
| Rewarded "free booster" | 1 random booster |
| Rewarded "+1 life" | 1 life, max 5 |
| Interstitial after every 3rd loss | — |

## Store listing notes
- Package ID: `com.jellyburst.game`
- Do not claim the trademark "JellyBurst" is legally cleared; a trademark search
  is the developer's responsibility before publishing.
- All art and audio in this project are original/generated.
