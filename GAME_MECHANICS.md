# JellyBurst — Game Mechanics

## Board
- Default 8x8 grid, configurable in `BoardLogic` (`scripts/core/board_logic.gd`).
- 5 or 6 candy colours depending on level.
- Generation guarantees no instant matches and at least one valid move.
- Dead boards are auto-shuffled after a turn if no move remains.

## Matching
`find_matches()` scans horizontal and vertical runs of 3+, then merges runs that
share cells so L/T shapes become a single group.

| Shape | Cells | Result |
|-------|-------|--------|
| 3 in a line | 3 | Score, clear |
| 4 in a line | 4 | **Striped** special |
| 5 in a line | 5 | **Colour Bomb** |
| L / T shape | 5+ | **Wrapped** |

## Swap rules
- Only adjacent candies and only if the swap creates a match or involves a
  special-combination.
- Invalid swaps animate back and do not cost a move.
- Input is locked while a cascade is animating (`busy` flag) so no double moves.

## Resolution pipeline
1. `try_swap` mutates the board (or reverts).
2. `prepare_step` returns the next cascade (cleared cells, spawned specials, score).
3. The renderer animates clears, applies them, then animates gravity + refill.
4. Repeat until no matches remain.

`expand_specials()` uses a visited set and a hard safety cap so chain reactions
can never loop forever.

## Scoring
Configurable in `score_for_groups()`:
- Match 3 = 60
- Match 4 = 120
- Match 5 = 200
- L/T = 150
- +20 per extra cell
- Cascade multiplier: `score * (1 + 0.5 * (cascade - 1))`
- Special combination bonus = 300 + 20 per cleared cell

## Blockers
Jelly, Ice, Crate, Stone, Honey, Bubble, Locked, Chocolate. Each has damage
states where relevant (`hp`) and a destruction visual. Stone and Crates block
falling candies; Jelly splashes to adjacent cells when a neighbour is cleared.

## Objectives
- `score` — reach a target score.
- `jelly` — clear N jelly cells.
- `blocker` — destroy N crates/stones/chocolate.
Obstacle targets are clamped to what actually exists after the board settles.

## Win / lose
Win when every objective is complete. Lose when moves reach zero (Classic) or
the timer expires (Time). Endless never auto-loses.

## Boosters (persistent inventory)
Hammer, Hand, Shuffle, Blast, +5 Moves, Colour Cleaner, Row Blaster, Column
Blaster, Rainbow. Inventory is deducted only after successful activation.
