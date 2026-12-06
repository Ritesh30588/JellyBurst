extends Node
## Level database. Loads data/levels.json when available, otherwise builds
## a deterministic 100-level campaign in code so the game always works.

const LEVELS_PATH := "res://data/levels.json"

var levels: Array = []

func _ready() -> void:
	load_levels()

func load_levels() -> void:
	levels.clear()
	if FileAccess.file_exists(LEVELS_PATH):
		var f := FileAccess.open(LEVELS_PATH, FileAccess.READ)
		if f != null:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_ARRAY and parsed.size() >= 1:
				levels = parsed
	if levels.is_empty():
		levels = build_default_levels()

func count() -> int:
	return levels.size()

func get_level(id: int) -> Dictionary:
	var idx := id - 1
	if idx < 0 or idx >= levels.size():
		return {}
	return levels[idx]

func region_name(region: int) -> String:
	var names := [
		"Candy Forest", "Chocolate Mountains", "Rainbow Valley",
		"Frozen Candy Kingdom", "Magical Dessert Castle"
	]
	return names[clampi(region, 0, names.size() - 1)]

func validate() -> Dictionary:
	var errors: Array = []
	if levels.size() < 100:
		errors.append("only %d levels (need 100)" % levels.size())
	for i in levels.size():
		var l: Dictionary = levels[i]
		if int(l.get("id", -1)) != i + 1:
			errors.append("level %d id mismatch" % (i + 1))
		if not l.has("objectives") or l["objectives"].is_empty():
			errors.append("level %d has no objectives" % (i + 1))
		if int(l.get("moves", 0)) <= 0 and int(l.get("time", 0)) <= 0:
			errors.append("level %d has no moves/time" % (i + 1))
	return {"ok": errors.is_empty(), "errors": errors}

func build_default_levels() -> Array:
	var out: Array = []
	var rng := RandomNumberGenerator.new()
	for id in range(1, 101):
		rng.seed = 1000 + id * 17
		var region: int = (id - 1) / 20
		var colors: int = 5 if id <= 20 else 6
		var moves: int = 28 - region * 2 - (id % 5)
		if moves < 16:
			moves = 16
		var time_limit: int = 0
		var objectives: Array = []
		var blockers: Array = []
		var difficulty: int = 1 + (id - 1) / 10
		match region:
			0:
				objectives.append({"type": "score", "target": 1500 + id * 250})
			1:
				objectives.append({"type": "score", "target": 2000 + id * 300})
				objectives.append({"type": "jelly", "target": 4 + (id - 20) / 3})
			2:
				objectives.append({"type": "blocker", "target": 3 + (id - 40) / 4})
				objectives.append({"type": "score", "target": 2500 + id * 350})
			3:
				objectives.append({"type": "jelly", "target": 6 + (id - 60) / 3})
				objectives.append({"type": "blocker", "target": 4 + (id - 60) / 5})
			4:
				objectives.append({"type": "score", "target": 4000 + id * 500})
				objectives.append({"type": "jelly", "target": 8 + (id - 80) / 3})
				objectives.append({"type": "blocker", "target": 5 + (id - 80) / 4})
		# Blockers
		var jelly_count := 0
		for o in objectives:
			if o["type"] == "jelly":
				jelly_count = int(o["target"]) + 2
		if jelly_count > 0:
			var cells: Array = []
			var used := {}
			var guard := 0
			while cells.size() < jelly_count and guard < 300:
				guard += 1
				var p := Vector2i(rng.randi_range(0, 7), rng.randi_range(0, 7))
				if used.has(p):
					continue
				used[p] = true
				cells.append([p.x, p.y])
			blockers.append({"type": "jelly", "cells": cells, "hp": 1})
		var crate_count := 0
		for o in objectives:
			if o["type"] == "blocker":
				crate_count = int(o["target"])
		if crate_count > 0:
			var cells2: Array = []
			var used2 := {}
			var guard2 := 0
			while cells2.size() < crate_count and guard2 < 200:
				guard2 += 1
				var p2 := Vector2i(rng.randi_range(0, 7), rng.randi_range(0, 7))
				if used2.has(p2):
					continue
				used2[p2] = true
				cells2.append([p2.x, p2.y])
			blockers.append({"type": "crate", "cells": cells2, "hp": 2})
		var base := 1200 + id * 260
		out.append({
			"id": id,
			"region": region,
			"moves": moves,
			"time": time_limit,
			"colors": colors,
			"grid": [8, 8],
			"objectives": objectives,
			"blockers": blockers,
			"stars": [base, int(base * 1.8), int(base * 2.8)],
			"difficulty": difficulty,
			"hint": "hammer" if id % 3 == 0 else "extra_moves"
		})
	return out
