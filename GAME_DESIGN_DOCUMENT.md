# JellyBurst — Game Design Document

## Fantasy
A jelly kingdom split into five candy regions. The player is a Jelly Keeper who
restores each region by bursting jelly clusters and clearing the mess left by the
mischievous Gummy Grumps.

## Identity
- Name: **JellyBurst**
- Full title: **JellyBurst: Match Adventure**
- Tagline: **Match • Blast • Conquer!**
- Studio: **JellyBurst Studios**
- Personality: colourful, playful, magical, energetic, premium casual.

## Brand palette
Jelly Purple, Electric Pink, Sky Blue, Candy Orange, Lime Green, Golden Yellow.
Defined centrally in `scripts/ui/palette.gd`.

## Regions (5 x 20 levels)
1. **Candy Forest** — teal/green, score-focused tutorial levels.
2. **Chocolate Mountains** — warm brown, score + jelly objectives.
3. **Rainbow Valley** — violet, blocker + score objectives.
4. **Frozen Candy Kingdom** — icy blue, jelly + blocker objectives.
5. **Magical Dessert Castle** — magenta, three simultaneous objectives.

Each region tints the gameplay background and the level-select tiles.

## Mascot
The JellyBurst jelly blob (in `assets/images/icon.svg`) is the brand mascot:
glossy pink jelly with sparkles. It appears on the icon and splash. Animated
mascot reactions (win/lose) are planned for a content update; the current build
uses particle celebrations instead.

## Modes
- **Classic Adventure** — 100 levels, move-limited, full objective set.
- **Time Challenge** — same objectives against a countdown.
- **Endless Challenge** — no move limit, chase the highest score, finish manually.
- **Daily Challenge** — one rotating level per day.

## Progression
Levels unlock sequentially. Stars (0–3) are awarded from score thresholds stored
per level. Coins, boosters, lives and settings persist in `user://save.json`.

## UI screens
Splash, Main Menu, Mode Select, World Map, Gameplay, Pause, Result (win/lose),
Shop, Settings, Daily Reward, Achievements.

## Art direction
All visuals are drawn at runtime with `CanvasItem` primitives (candies, particles,
blockers) or generated SVG/PNG (icon). No third-party art assets are used.
