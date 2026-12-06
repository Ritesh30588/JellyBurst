# JellyBurst — Special Powers

All specials are real, implemented gameplay (see `BoardLogic.effect_cells` and
`compute_combo`), not cosmetic.

## Base specials

| Special | Created by | Effect |
|---------|-----------|--------|
| **Striped H** | 4 in a row | Clears the entire row |
| **Striped V** | 4 in a column | Clears the entire column |
| **Wrapped** | L/T shape (5+) | 3x3 blast |
| **Colour Bomb** | 5 in a row | Clears every candy of one colour |
| **Rainbow** | Booster / advanced | Clears two colours |
| **Lightning** | Advanced match | Full row + column electric blast |
| **Fire** | Advanced match | 5x5 fire explosion |
| **Magic Star** | Advanced match | 3x3 magic clear + bonus score |

## Combination matrix

| Combo | Result |
|-------|--------|
| Striped + Striped | One full row **and** one full column |
| Striped + Wrapped | 3 rows + 3 columns cross blast |
| Wrapped + Wrapped | 5x5 double explosion |
| Colour Bomb + normal | Every candy of that colour |
| Colour Bomb + Striped | That colour becomes striped and fires rows/columns |
| Colour Bomb + Wrapped | That colour becomes wrapped and explodes 3x3 |
| Colour Bomb + Colour Bomb | Entire board clears |
| Rainbow + special | Multi-colour chain reaction |
| Lightning + Lightning | Board-wide electric chain |
| Fire + Fire | 7x7 expanding fire |

## Safety
- Every special activation is queued in `expand_specials()`.
- An `activated` set prevents a special from firing twice in one resolution.
- A hard safety cap (`width * height * 6`) prevents pathological loops.
- The AI/auto-play solvability test repeatedly resolves turns to prove termination.

## Visuals
- Striped: animated white bars.
- Wrapped: concentric rings.
- Colour Bomb: dark orb with six coloured dots.
- Rainbow: six-colour rings.
- Lightning: gold zig-zag.
- Fire: orange flame.
- Star: golden star.
Each also spawns CPU particle bursts and contributes to screen shake.
