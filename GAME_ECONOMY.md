# JellyBurst — Game Economy

All values live in `scripts/autoload/save_manager.gd` and are saved in
`user://save.json`.

## Starting state
| Resource | Start value |
|----------|-------------|
| Coins | 150 |
| Lives | 5 / 5 |
| Life regen | 1200 s (20 min) per life |
| Boosters | 1 of each of the 9 types |
| Unlocked level | 1 |

## Sources
| Source | Reward |
|--------|--------|
| Level completion | `20 + stars*15 + floor(score/200)` coins |
| Endless run | same formula, no unlock |
| Daily reward | `50 + streak*25` coins, streak resets after a missed day |
| Star bonuses | reflected in the completion formula |
| Ad reward (prepared) | placeholder reward grant via `Ads` autoload |

## Sinks
| Item | Price |
|------|-------|
| Magic Hammer | 100 |
| Magic Hand | 150 |
| Shuffle | 120 |
| Candy Blast | 150 |
| Extra Moves | 120 |
| Colour Cleaner | 180 |
| Row Blaster | 150 |
| Column Blaster | 150 |
| Rainbow Booster | 220 |
| Restore 1 Life | 200 |
| Remove Ads | 999 |

## Balance notes
- A clean 3-star clear pays roughly 65–90 coins in the early regions, so one
  booster every 1–2 levels keeps pressure without hard walls.
- Lives regenerate passively; the Shop life refill is a convenience, not a
  requirement.
- Booster inventory starts at 1 each so new players experience every power
  before deciding what to buy.
- Boosters are only deducted after a successful activation, so tapping the
  wrong cell never wastes inventory.
- No currency can currently be purchased with real money — the Shop is
  coin-only (see `MONETIZATION_GUIDE.md`).
