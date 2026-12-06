extends Node
## Headless test runner for JellyBurst core logic.
## Run: godot --headless --path . res://tests/Test.tscn

const BoardLogicScript := preload("res://scripts/core/board_logic.gd")

var failures := 0
var checks := 0

func check(cond: bool, msg: String) -> void:
	checks += 1
	if not cond:
		failures += 1
		print("  FAIL: ", msg)

func check_eq(a, b, msg: String) -> void:
	checks += 1
	if a != b:
		failures += 1
		print("  FAIL: ", msg, " (got ", a, ", expected ", b, ")")

func make_board(rows: Array) -> BoardLogic:
	var h: int = rows.size()
	var w: int = rows[0].size()
	var b := BoardLogic.new(w, h, 6, 1)
	b.grid.clear()
	for y in h:
		var row: Array = []
		for x in w:
			var c: BoardLogic.Cell = b.make_cell()
			c.color = rows[y][x]
			row.append(c)
		b.grid.append(row)
	return b

func _ready() -> void:
	print("=== JellyBurst tests ===")
	test_generation()
	test_horizontal_match()
	test_vertical_match()
	test_t_shape()
	test_special_creation()
	test_invalid_swap()
	test_valid_swap()
	test_gravity()
	test_refill()
	test_cascade_terminates()
	test_shuffle()
	test_combo_terminates()
	test_scoring()
	test_clear_and_blockers()
	test_clone()
	test_solvability_after_turn()
	test_level_database()
	print("TESTS_DONE failures=%d checks=%d" % [failures, checks])
	await get_tree().process_frame
	get_tree().quit(1 if failures > 0 else 0)

# ---------------------------------------------------------------------------
func test_generation() -> void:
	var b := BoardLogic.new(8, 8, 6, 42)
	b.generate()
	check_eq(b.grid.size(), 8, "grid height")
	check_eq(b.grid[0].size(), 8, "grid width")
	check(not b.has_matches(), "generated board has no instant matches")
	check(b.has_valid_move(), "generated board has a valid move")
	var all_colored := true
	for y in 8:
		for x in 8:
			if b.grid[y][x].color < 0:
				all_colored = false
	check(all_colored, "all cells filled after generate")

func test_horizontal_match() -> void:
	var rows := [
		[0, 0, 0, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
	]
	var b := make_board(rows)
	var groups := b.find_matches()
	check_eq(groups.size(), 1, "one horizontal group")
	if groups.size() > 0:
		check(groups[0]["has_h"], "group is horizontal")
		check_eq(groups[0]["max_len"], 3, "horizontal length 3")

func test_vertical_match() -> void:
	var rows := [
		[2, -1, -1, -1, -1],
		[2, -1, -1, -1, -1],
		[2, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
	]
	var b := make_board(rows)
	var groups := b.find_matches()
	check_eq(groups.size(), 1, "one vertical group")
	if groups.size() > 0:
		check(groups[0]["has_v"], "group is vertical")
		check_eq(groups[0]["max_len"], 3, "vertical length 3")

func test_t_shape() -> void:
	var rows := [
		[-1, 1, 1, 1, -1],
		[-1, -1, 1, -1, -1],
		[-1, -1, 1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
	]
	var b := make_board(rows)
	var groups := b.find_matches()
	check_eq(groups.size(), 1, "T shape is one merged group")
	if groups.size() > 0:
		check(groups[0]["has_h"] and groups[0]["has_v"], "T shape has both directions")
		check_eq(groups[0]["size"], 5, "T shape has 5 cells")

func test_special_creation() -> void:
	var four := make_board([
		[1, 1, 1, 1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
	])
	var g4: Dictionary = four.find_matches()[0]
	check_eq(four.special_for_group(g4), BoardLogic.Special.STRIPED_H, "4 in a row -> striped")

	var five := make_board([
		[2, 2, 2, 2, 2],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
	])
	var g5: Dictionary = five.find_matches()[0]
	check_eq(five.special_for_group(g5), BoardLogic.Special.COLOR_BOMB, "5 in a row -> color bomb")

	var t := make_board([
		[-1, 3, 3, 3, -1],
		[-1, -1, 3, -1, -1],
		[-1, -1, 3, -1, -1],
		[-1, -1, -1, -1, -1],
		[-1, -1, -1, -1, -1],
	])
	var gt: Dictionary = t.find_matches()[0]
	check_eq(t.special_for_group(gt), BoardLogic.Special.WRAPPED, "T shape -> wrapped")

func test_invalid_swap() -> void:
	var b := BoardLogic.new(6, 6, 6, 7)
	b.generate()
	# Find a pair that would not match
	var found := false
	for y in 6:
		for x in 5:
			var a := Vector2i(x, y)
			var c := Vector2i(x + 1, y)
			if not b.would_match(a, c):
				var before := b.get_cell(a).color
				var before2 := b.get_cell(c).color
				var res := b.try_swap(a, c)
				check(not res["ok"], "invalid swap rejected")
				check_eq(b.get_cell(a).color, before, "invalid swap reverted (a)")
				check_eq(b.get_cell(c).color, before2, "invalid swap reverted (b)")
				found = true
				break
		if found:
			break
	check(found, "found an invalid swap to test")

func test_valid_swap() -> void:
	var b := BoardLogic.new(8, 8, 6, 11)
	b.generate()
	var moves := b.valid_moves()
	check(not moves.is_empty(), "valid moves exist")
	if not moves.is_empty():
		var pair = moves[0]
		var res := b.try_swap(pair[0], pair[1])
		check(res["ok"], "valid swap accepted")
		check(b.has_matches(), "valid swap produced a match")

func test_gravity() -> void:
	var rows := [
		[3, -1, -1, -1],
		[-1, -1, -1, -1],
		[-1, -1, -1, -1],
		[-1, -1, -1, -1],
	]
	var b := make_board(rows)
	b.gravity()
	check_eq(b.get_cell(Vector2i(0, 3)).color, 3, "candy fell to the bottom")
	check_eq(b.get_cell(Vector2i(0, 0)).color, -1, "top cell now empty")

func test_refill() -> void:
	var b := BoardLogic.new(5, 5, 6, 3)
	b.grid.clear()
	for y in 5:
		var row: Array = []
		for x in 5:
			row.append(b.make_cell())
		b.grid.append(row)
	var spawned := b.refill()
	check_eq(spawned.size(), 25, "refill spawned every empty cell")
	var any_empty := false
	for y in 5:
		for x in 5:
			if b.grid[y][x].color < 0:
				any_empty = true
	check(not any_empty, "no empty cells remain after refill")

func test_cascade_terminates() -> void:
	var b := BoardLogic.new(8, 8, 6, 21)
	b.generate()
	var moves := b.valid_moves()
	if not moves.is_empty():
		b.try_swap(moves[0][0], moves[0][1])
	var steps := b.resolve_board(moves[0][1] if not moves.is_empty() else Vector2i(-1, -1))
	check(steps.size() > 0, "resolve produced animation steps")
	check(not b.has_matches(), "board settled with no matches after cascade")

func test_shuffle() -> void:
	var b := BoardLogic.new(8, 8, 6, 33)
	b.generate()
	b.shuffle()
	check(not b.has_matches(), "shuffle leaves no matches")
	check(b.has_valid_move(), "shuffle leaves a valid move")

func test_combo_terminates() -> void:
	var b := make_board([
		[0, 0, 0, 1, 2, 3],
		[1, 2, 3, 4, 5, 0],
		[2, 3, 4, 5, 0, 1],
		[3, 4, 5, 0, 1, 2],
		[4, 5, 0, 1, 2, 3],
		[5, 0, 1, 2, 3, 4],
	])
	# force a valid-ish board then place two color bombs adjacent
	b.get_cell(Vector2i(0, 0)).special = BoardLogic.Special.COLOR_BOMB
	b.get_cell(Vector2i(1, 0)).special = BoardLogic.Special.COLOR_BOMB
	var res := b.try_swap(Vector2i(0, 0), Vector2i(1, 0))
	check(res["ok"], "color bomb combo swap accepted")
	var steps := b.resolve_board()
	check(steps.size() > 0, "combo produced steps")
	check(steps[0]["combo"], "first step flagged as combo")

func test_scoring() -> void:
	var b := BoardLogic.new(8, 8, 6, 5)
	var g3 := {"size": 3, "max_len": 3, "has_h": true, "has_v": false}
	check_eq(b.score_for_groups([g3], 1), 60, "match-3 scores 60")
	var g4 := {"size": 4, "max_len": 4, "has_h": true, "has_v": false}
	check_eq(b.score_for_groups([g4], 1), 140, "match-4 scores 120 + 20")
	var g5 := {"size": 5, "max_len": 5, "has_h": true, "has_v": false}
	check_eq(b.score_for_groups([g5], 1), 240, "match-5 scores 200 + 40")
	var gt := {"size": 5, "max_len": 3, "has_h": true, "has_v": true}
	check_eq(b.score_for_groups([gt], 1), 190, "L/T scores 150 + 40")

func test_clear_and_blockers() -> void:
	var rows := [
		[1, 1, 1, -1],
		[-1, -1, -1, -1],
	]
	var b := make_board(rows)
	var c := b.get_cell(Vector2i(0, 0))
	c.blocker = BoardLogic.Blocker.JELLY
	c.hp = 1
	var cleared := b.apply_clear({Vector2i(0, 0): true})
	check_eq(cleared, 1, "cleared one candy")
	check_eq(b.get_cell(Vector2i(0, 0)).color, -1, "candy removed")
	check_eq(b.get_cell(Vector2i(0, 0)).blocker, BoardLogic.Blocker.NONE, "jelly cleared")

func test_clone() -> void:
	var b := BoardLogic.new(6, 6, 6, 9)
	b.generate()
	var c := b.clone()
	c.get_cell(Vector2i(0, 0)).color = 99
	check(b.get_cell(Vector2i(0, 0)).color != 99, "clone is independent")

func test_level_database() -> void:
	check_eq(LevelDB.count(), 100, "100 levels loaded")
	var report := LevelDB.validate()
	check(report["ok"], "level database validates: " + str(report["errors"]))
	check_eq(int(LevelDB.get_level(1).get("id", 0)), 1, "level 1 readable")
	check_eq(int(LevelDB.get_level(100).get("id", 0)), 100, "level 100 readable")

func test_solvability_after_turn() -> void:
	var b := BoardLogic.new(8, 8, 6, 77)
	b.generate()
	var guard := 0
	while b.has_valid_move() and guard < 20:
		guard += 1
		var moves := b.valid_moves()
		var pair = moves[b.rng.randi_range(0, moves.size() - 1)]
		if b.try_swap(pair[0], pair[1])["ok"]:
			b.resolve_board(pair[1])
	check(b.has_valid_move() or b.has_matches(), "board remains playable or resolving")
