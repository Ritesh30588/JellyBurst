#!/usr/bin/env python3
"""Generate the 100 JellyBurst level definitions into data/levels.json."""
import json
import os
import random

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "levels.json")


def build_levels():
    levels = []
    for lid in range(1, 101):
        rng = random.Random(1000 + lid * 17)
        region = (lid - 1) // 20
        colors = 5 if lid <= 20 else 6
        moves = 28 - region * 2 - (lid % 5)
        if moves < 16:
            moves = 16
        objectives = []
        blockers = []
        difficulty = 1 + (lid - 1) // 10
        if region == 0:
            objectives = [{"type": "score", "target": 1500 + lid * 250}]
        elif region == 1:
            objectives = [
                {"type": "score", "target": 2000 + lid * 300},
                {"type": "jelly", "target": 4 + (lid - 20) // 3},
            ]
        elif region == 2:
            objectives = [
                {"type": "blocker", "target": 3 + (lid - 40) // 4},
                {"type": "score", "target": 2500 + lid * 350},
            ]
        elif region == 3:
            objectives = [
                {"type": "jelly", "target": 6 + (lid - 60) // 3},
                {"type": "blocker", "target": 4 + (lid - 60) // 5},
            ]
        else:
            objectives = [
                {"type": "score", "target": 4000 + lid * 500},
                {"type": "jelly", "target": 8 + (lid - 80) // 3},
                {"type": "blocker", "target": 5 + (lid - 80) // 4},
            ]

        jelly_count = 0
        for o in objectives:
            if o["type"] == "jelly":
                jelly_count = o["target"] + 2
        if jelly_count > 0:
            cells, used, guard = [], set(), 0
            while len(cells) < jelly_count and guard < 300:
                guard += 1
                p = (rng.randrange(8), rng.randrange(8))
                if p in used:
                    continue
                used.add(p)
                cells.append([p[0], p[1]])
            blockers.append({"type": "jelly", "cells": cells, "hp": 1})

        crate_count = 0
        for o in objectives:
            if o["type"] == "blocker":
                crate_count = o["target"]
        if crate_count > 0:
            cells, used, guard = [], set(), 0
            while len(cells) < crate_count and guard < 200:
                guard += 1
                p = (rng.randrange(8), rng.randrange(8))
                if p in used:
                    continue
                used.add(p)
                cells.append([p[0], p[1]])
            blockers.append({"type": "crate", "cells": cells, "hp": 2})

        base = 1200 + lid * 260
        levels.append({
            "id": lid,
            "region": region,
            "moves": moves,
            "time": 0,
            "colors": colors,
            "grid": [8, 8],
            "objectives": objectives,
            "blockers": blockers,
            "stars": [base, int(base * 1.8), int(base * 2.8)],
            "difficulty": difficulty,
            "hint": "hammer" if lid % 3 == 0 else "extra_moves",
        })
    return levels


def main():
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    levels = build_levels()
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(levels, f, indent=1)
    print("wrote %d levels -> %s" % (len(levels), OUT))


if __name__ == "__main__":
    main()
