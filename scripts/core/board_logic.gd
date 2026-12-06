class_name BoardLogic
extends RefCounted
## Pure match-3 board logic. No nodes, no rendering — fully unit-testable.

enum Special {
	NONE = 0,
	STRIPED_H = 1,   # clears a row
	STRIPED_V = 2,   # clears a column
	WRAPPED = 3,     # 3x3 blast (twice)
	COLOR_BOMB = 4,  # clears every candy of one color
	RAINBOW = 5,     # clears two colors
	LIGHTNING = 6,   # plus-shaped electric blast
	FIRE = 7,        # 5x5 fire blast
	STAR = 8         # 3x3 magic clear + bonus
}

enum Blocker {
	NONE = 0,
	JELLY = 1,
	ICE = 2,
	CRATE = 3,
	STONE = 4,
	HONEY = 5,
	BUBBLE = 6,
	LOCKED = 7,
	CHOCOLATE = 8
}

class Cell:
	var color: int = -1          # -1 = empty / no candy
	var special: int = 0
	var blocker: int = 0
	var hp: int = 0
	var is_ingredient: bool = false

	func duplicate_cell() -> Cell:
		var c := Cell.new()
		c.color = color
		c.special = special
		c.blocker = blocker
		c.hp = hp
		c.is_ingredient = is_ingredient
		return c

var width: int = 8
var height: int = 8
var color_count: int = 6
var grid: Array = []          # grid[y][x] -> Cell
var rng := RandomNumberGenerator.new()

# Bookkeeping produced by the last resolve step (consumed by the renderer / tests)
var pending_combo: Dictionary = {}
var chain_count: int = 0
var last_score: int = 0
var total_cleared: int = 0

func _init(w: int = 8, h: int = 8, colors: int = 6, seed_value: int = 0) -> void:
	width = w
	height = h
	color_count = colors
	rng.seed = seed_value

func make_cell() -> Cell:
	return Cell.new()

func in_bounds(p: Vector2i) -> bool:
	return p.x >= 0 and p.x < width and p.y >= 0 and p.y < height

func get_cell(p: Vector2i) -> Cell:
	return grid[p.y][p.x]

func is_blocking_move(c: Cell) -> bool:
	return c.blocker == Blocker.STONE or c.blocker == Blocker.CRATE

func random_color(exclude: Array = []) -> int:
	var tries := 0
	while tries < 40:
		var v := rng.randi_range(0, color_count - 1)
		if not exclude.has(v):
			return v
		tries += 1
	return rng.randi_range(0, color_count - 1)

# ---------------------------------------------------------------------------
# Board generation
# ---------------------------------------------------------------------------
func generate() -> void:
	grid.clear()
	for y in height:
		var row: Array = []
		for x in width:
			var c := make_cell()
			c.color = random_color()
			row.append(c)
		grid.append(row)
	# Remove any pre-existing matches, then guarantee at least one move.
	var guard := 0
	while has_matches() and guard < 500:
		for y in height:
			for x in width:
				if grid[y][x].color >= 0:
					grid[y][x].color = random_color()
		guard += 1
	guard = 0
	while not has_valid_move() and guard < 100:
		shuffle()
		guard += 1

# ---------------------------------------------------------------------------
# Match detection
# ---------------------------------------------------------------------------
func _same_color(a: Cell, b: Cell) -> bool:
	return a.color >= 0 and b.color >= 0 and a.color == b.color

func find_matches() -> Array:
	var runs: Array = []
	# Horizontal runs
	for y in height:
		var x := 0
		while x < width:
			var c: Cell = grid[y][x]
			if c.color < 0 or is_blocking_move(c):
				x += 1
				continue
			var x2 := x + 1
			while x2 < width and _same_color(c, grid[y][x2]) and not is_blocking_move(grid[y][x2]):
				x2 += 1
			if x2 - x >= 3:
				var cells: Array = []
				for i in range(x, x2):
					cells.append(Vector2i(i, y))
				runs.append({"cells": cells, "orient": "H", "color": c.color, "len": cells.size()})
			x = x2
	# Vertical runs
	for x in width:
		var y := 0
		while y < height:
			var c: Cell = grid[y][x]
			if c.color < 0 or is_blocking_move(c):
				y += 1
				continue
			var y2 := y + 1
			while y2 < height and _same_color(c, grid[y2][x]) and not is_blocking_move(grid[y2][x]):
				y2 += 1
			if y2 - y >= 3:
				var cells: Array = []
				for i in range(y, y2):
					cells.append(Vector2i(x, i))
				runs.append({"cells": cells, "orient": "V", "color": c.color, "len": cells.size()})
			y = y2
	# Merge runs that share cells (L / T shapes)
	var used: Array = []
	used.resize(runs.size())
	used.fill(false)
	var groups: Array = []
	for i in runs.size():
		if used[i]:
			continue
		var cell_set: Dictionary = {}
		var stack: Array = [i]
		used[i] = true
		var has_h := false
		var has_v := false
		var color: int = runs[i]["color"]
		var max_len := 0
		while not stack.is_empty():
			var ri: int = stack.pop_back()
			var r: Dictionary = runs[ri]
			if r["orient"] == "H":
				has_h = true
			else:
				has_v = true
			max_len = maxi(max_len, int(r["len"]))
			for cell in r["cells"]:
				cell_set[cell] = true
			for j in runs.size():
				if used[j] or int(runs[j]["color"]) != color:
					continue
				if _runs_share(r["cells"], runs[j]["cells"]):
					used[j] = true
					stack.append(j)
		groups.append({
			"cells": cell_set.keys(),
			"has_h": has_h,
			"has_v": has_v,
			"color": color,
			"max_len": max_len,
			"size": cell_set.size()
		})
	return groups

func _runs_share(a: Array, b: Array) -> bool:
	for p in a:
		if b.has(p):
			return true
	return false

func has_matches() -> bool:
	return not find_matches().is_empty()

func special_for_group(g: Dictionary) -> int:
	var has_h: bool = g["has_h"]
	var has_v: bool = g["has_v"]
	var max_len: int = g["max_len"]
	var size: int = g["size"]
	if has_h and has_v and size >= 5:
		return Special.WRAPPED
	if max_len >= 5:
		return Special.COLOR_BOMB
	if max_len == 4:
		return Special.STRIPED_H if has_h else Special.STRIPED_V
	return Special.NONE

# ---------------------------------------------------------------------------
# Swapping
# ---------------------------------------------------------------------------
func are_adjacent(a: Vector2i, b: Vector2i) -> bool:
	return absi(a.x - b.x) + absi(a.y - b.y) == 1

func swap_cells(a: Vector2i, b: Vector2i) -> void:
	var tmp = grid[a.y][a.x]
	grid[a.y][a.x] = grid[b.y][b.x]
	grid[b.y][b.x] = tmp

func can_swap(a: Vector2i, b: Vector2i) -> bool:
	if not in_bounds(a) or not in_bounds(b) or not are_adjacent(a, b):
		return false
	var ca := get_cell(a)
	var cb := get_cell(b)
	if ca.blocker == Blocker.LOCKED or cb.blocker == Blocker.LOCKED:
		return false
	if is_blocking_move(ca) or is_blocking_move(cb):
		return false
	return true

## Attempts a swap. On success the board is mutated and pending_combo may be set.
func try_swap(a: Vector2i, b: Vector2i) -> Dictionary:
	pending_combo = {}
	if not can_swap(a, b):
		return {"ok": false}
	var ca := get_cell(a)
	var cb := get_cell(b)
	var sa := ca.special
	var sb := cb.special
	var col_b := cb.color
	var col_a := ca.color
	swap_cells(a, b)
	# After swap: cell at a is old b (special sb), cell at b is old a (special sa)
	var now_a := get_cell(a)
	var now_b := get_cell(b)
	var spa := now_a.special
	var spb := now_b.special
	var bomb_like: Array = [Special.COLOR_BOMB, Special.RAINBOW]
	if (spa != Special.NONE and spb != Special.NONE) \
			or bomb_like.has(spa) or bomb_like.has(spb):
		pending_combo = {
			"a": a,
			"b": b,
			"s_a": spa,
			"s_b": spb,
			"color_a": now_a.color,
			"color_b": now_b.color,
			"clear": compute_combo(a, b, spa, spb, now_a.color, now_b.color)
		}
		return {"ok": true, "combo": true}
	if find_matches().is_empty():
		swap_cells(a, b)
		return {"ok": false}
	return {"ok": true, "combo": false}

func would_match(a: Vector2i, b: Vector2i) -> bool:
	if not can_swap(a, b):
		return false
	var ca := get_cell(a)
	var cb := get_cell(b)
	if ca.special != Special.NONE and cb.special != Special.NONE:
		return true
	if ca.special in [Special.COLOR_BOMB, Special.RAINBOW] or cb.special in [Special.COLOR_BOMB, Special.RAINBOW]:
		return true
	swap_cells(a, b)
	var m := has_matches()
	swap_cells(a, b)
	return m

func valid_moves() -> Array:
	var moves: Array = []
	for y in height:
		for x in width:
			var p := Vector2i(x, y)
			for d in [Vector2i(1, 0), Vector2i(0, 1)]:
				var q: Vector2i = p + d
				if in_bounds(q) and would_match(p, q):
					moves.append([p, q])
	return moves

func has_valid_move() -> bool:
	return not valid_moves().is_empty()

# ---------------------------------------------------------------------------
# Special effects
# ---------------------------------------------------------------------------
func _add_row(cells: Dictionary, y: int) -> void:
	for x in width:
		cells[Vector2i(x, y)] = true

func _add_col(cells: Dictionary, x: int) -> void:
	for y in height:
		cells[Vector2i(x, y)] = true

func _add_box(cells: Dictionary, center: Vector2i, radius: int) -> void:
	for y in range(center.y - radius, center.y + radius + 1):
		for x in range(center.x - radius, center.x + radius + 1):
			var p := Vector2i(x, y)
			if in_bounds(p):
				cells[p] = true

func _all_of_color(cells: Dictionary, color: int) -> void:
	for y in height:
		for x in width:
			var c: Cell = grid[y][x]
			if c.color == color and not is_blocking_move(c):
				cells[Vector2i(x, y)] = true

func effect_cells(pos: Vector2i, special: int) -> Dictionary:
	var cells: Dictionary = {}
	match special:
		Special.STRIPED_H:
			_add_row(cells, pos.y)
		Special.STRIPED_V:
			_add_col(cells, pos.x)
		Special.WRAPPED:
			_add_box(cells, pos, 1)
		Special.COLOR_BOMB:
			var col: int = get_cell(pos).color if in_bounds(pos) else -1
			if col < 0:
				col = _most_common_color()
			_all_of_color(cells, col)
		Special.RAINBOW:
			_all_of_color(cells, rng.randi_range(0, color_count - 1))
			_all_of_color(cells, rng.randi_range(0, color_count - 1))
		Special.LIGHTNING:
			_add_row(cells, pos.y)
			_add_col(cells, pos.x)
		Special.FIRE:
			_add_box(cells, pos, 2)
		Special.STAR:
			_add_box(cells, pos, 1)
		_:
			cells[pos] = true
	return cells

func _most_common_color() -> int:
	var counts := {}
	for y in height:
		for x in width:
			var c: Cell = grid[y][x]
			if c.color >= 0 and not is_blocking_move(c):
				counts[c.color] = int(counts.get(c.color, 0)) + 1
	var best := 0
	var best_n := -1
	for k in counts.keys():
		if counts[k] > best_n:
			best_n = counts[k]
			best = k
	return best

func compute_combo(a: Vector2i, b: Vector2i, sa: int, sb: int, col_a: int, col_b: int) -> Dictionary:
	var cells: Dictionary = {}
	cells[a] = true
	cells[b] = true
	var two_dirs: Array = [Special.STRIPED_H, Special.STRIPED_V]
	# Color bomb combinations
	if sa == Special.COLOR_BOMB and sb == Special.COLOR_BOMB:
		for y in height:
			for x in width:
				cells[Vector2i(x, y)] = true
		return cells
	if sa == Special.COLOR_BOMB or sb == Special.COLOR_BOMB:
		var is_a_bomb := sa == Special.COLOR_BOMB
		var other_special := sb if is_a_bomb else sa
		var other_color := col_b if is_a_bomb else col_a
		if other_special == Special.NONE:
			_all_of_color(cells, other_color)
		elif two_dirs.has(other_special):
			# every candy of that color becomes striped and fires
			var color_cells := {}
			_all_of_color(color_cells, other_color)
			for p in color_cells.keys():
				cells[p] = true
				_add_row(cells, p.y)
				_add_col(cells, p.x)
		elif other_special == Special.WRAPPED:
			var color_cells2 := {}
			_all_of_color(color_cells2, other_color)
			for p in color_cells2.keys():
				cells[p] = true
				_add_box(cells, p, 1)
		else:
			_all_of_color(cells, other_color)
		return cells
	# Rainbow combinations
	if sa == Special.RAINBOW or sb == Special.RAINBOW:
		_all_of_color(cells, col_a)
		_all_of_color(cells, col_b)
		_all_of_color(cells, rng.randi_range(0, color_count - 1))
		return cells
	# Striped + Striped
	if two_dirs.has(sa) and two_dirs.has(sb):
		_add_row(cells, a.y)
		_add_col(cells, a.x)
		return cells
	# Striped + Wrapped
	if (two_dirs.has(sa) and sb == Special.WRAPPED) or (two_dirs.has(sb) and sa == Special.WRAPPED):
		for dy in range(-1, 2):
			_add_row(cells, clamp(a.y + dy, 0, height - 1))
			_add_col(cells, clamp(a.x + dy, 0, width - 1))
		return cells
	# Wrapped + Wrapped
	if sa == Special.WRAPPED and sb == Special.WRAPPED:
		_add_box(cells, b, 2)
		return cells
	# Lightning + Lightning
	if sa == Special.LIGHTNING and sb == Special.LIGHTNING:
		_all_of_color(cells, rng.randi_range(0, color_count - 1))
		_all_of_color(cells, rng.randi_range(0, color_count - 1))
		_add_row(cells, b.y)
		_add_col(cells, b.x)
		return cells
	# Fire + Fire
	if sa == Special.FIRE and sb == Special.FIRE:
		_add_box(cells, b, 3)
		return cells
	# Fallback: union of both effects
	for k in effect_cells(a, sa).keys():
		cells[k] = true
	for k in effect_cells(b, sb).keys():
		cells[k] = true
	return cells

## Prepares one cascade iteration WITHOUT mutating the board.
## The renderer applies it step by step so animations stay in sync.
func prepare_step(preferred_origin: Vector2i = Vector2i(-1, -1)) -> Dictionary:
	if not pending_combo.is_empty():
		var combo = pending_combo
		pending_combo = {}
		var pre: Dictionary = {combo["a"]: true, combo["b"]: true}
		get_cell(combo["a"]).special = Special.NONE
		get_cell(combo["b"]).special = Special.NONE
		var cleared_set := expand_specials(combo["clear"], pre)
		return {
			"matched": true,
			"combo": true,
			"cleared": cleared_set.keys(),
			"spawns": [],
			"score": 300 + cleared_set.size() * 20,
			"cascade": chain_count
		}
	var groups := find_matches()
	if groups.is_empty():
		return {"matched": false}
	var clear_set: Dictionary = {}
	var spawns: Array = []
	for g in groups:
		for cell in g["cells"]:
			clear_set[cell] = true
		var sp := special_for_group(g)
		if sp != Special.NONE:
			var origin := choose_origin(g, preferred_origin)
			spawns.append({"cell": origin, "special": sp})
	for s in spawns:
		clear_set.erase(s["cell"])
	var expanded := expand_specials(clear_set)
	return {
		"matched": true,
		"combo": false,
		"cleared": expanded.keys(),
		"spawns": spawns,
		"score": score_for_groups(groups, chain_count),
		"cascade": chain_count
	}

## Expands a seed clear set through any special candies caught in the blast.
## Uses a visited set so chained specials can never loop forever.
func expand_specials(seed: Dictionary, pre_activated: Dictionary = {}) -> Dictionary:
	var result: Dictionary = {}
	var queue: Array = seed.keys()
	var activated: Dictionary = pre_activated.duplicate()
	var safety := 0
	while not queue.is_empty() and safety < width * height * 6:
		safety += 1
		var p: Vector2i = queue.pop_back()
		if not in_bounds(p):
			continue
		result[p] = true
		var c := get_cell(p)
		if c.special != Special.NONE and not activated.has(p):
			activated[p] = true
			var extra := effect_cells(p, c.special)
			for e in extra.keys():
				if not result.has(e):
					queue.append(e)
	return result

# ---------------------------------------------------------------------------
# Resolving a turn (cascades)
# ---------------------------------------------------------------------------
func choose_origin(g: Dictionary, preferred: Vector2i) -> Vector2i:
	if g["cells"].has(preferred):
		return preferred
	return g["cells"][0]

func _damage_blocker(p: Vector2i, amount: int, force: bool = false) -> int:
	var c := get_cell(p)
	if c.blocker == Blocker.NONE:
		return 0
	if c.blocker == Blocker.STONE and not force:
		return 0
	c.hp -= amount
	if c.hp <= 0:
		c.blocker = Blocker.NONE
		c.hp = 0
	return 1

func apply_clear(cells: Dictionary, force: bool = false) -> int:
	var cleared := 0
	for p in cells.keys():
		if not in_bounds(p):
			continue
		var c := get_cell(p)
		# Damage blockers on the cleared cell
		if c.blocker != Blocker.NONE:
			_damage_blocker(p, 1, force)
		if c.blocker == Blocker.STONE or c.blocker == Blocker.CRATE:
			continue
		if c.color >= 0:
			c.color = -1
			c.special = Special.NONE
			c.is_ingredient = false
			cleared += 1
		# Jelly splashes to orthogonal neighbours
		for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var np: Vector2i = p + d
			if in_bounds(np):
				var nc := get_cell(np)
				if nc.blocker == Blocker.JELLY:
					_damage_blocker(np, 1)
	return cleared

func score_for_groups(groups: Array, cascade: int) -> int:
	var score := 0
	for g in groups:
		var size: int = g["size"]
		var max_len: int = g["max_len"]
		var has_h: bool = g["has_h"]
		var has_v: bool = g["has_v"]
		if has_h and has_v and size >= 5:
			score += 150
		elif max_len >= 5:
			score += 200
		elif max_len == 4:
			score += 120
		else:
			score += 60
		score += (size - 3) * 20
	score = int(score * (1.0 + 0.5 * max(0, cascade - 1)))
	return score

func gravity() -> Array:
	var moves: Array = []
	for x in width:
		var write_y := height - 1
		for y in range(height - 1, -1, -1):
			var c: Cell = grid[y][x]
			if c.blocker == Blocker.STONE or c.blocker == Blocker.CRATE:
				# wall: stop compaction for this segment
				write_y = y - 1
				continue
			if c.color >= 0:
				if write_y != y:
					grid[write_y][x] = c
					grid[y][x] = make_cell()
					moves.append({"from": Vector2i(x, y), "to": Vector2i(x, write_y)})
				write_y -= 1
	return moves

func refill() -> Array:
	var spawned: Array = []
	for x in width:
		for y in range(height - 1, -1, -1):
			var c: Cell = grid[y][x]
			if c.blocker == Blocker.STONE or c.blocker == Blocker.CRATE:
				continue
			if c.color < 0 and c.blocker != Blocker.STONE:
				c.color = random_color()
				spawned.append(Vector2i(x, y))
	return spawned

## Full cascade resolution. Returns an array of step dictionaries for animation.
func resolve_board(preferred_origin: Vector2i = Vector2i(-1, -1)) -> Array:
	var steps: Array = []
	chain_count = 0
	var safety := 0
	# Handle a pending special combo first
	if not pending_combo.is_empty():
		var combo = pending_combo
		pending_combo = {}
		var pre: Dictionary = {}
		pre[combo["a"]] = true
		pre[combo["b"]] = true
		# consume the two specials so they do not re-trigger
		get_cell(combo["a"]).special = Special.NONE
		get_cell(combo["b"]).special = Special.NONE
		var cleared_set := expand_specials(combo["clear"], pre)
		var cleared_n := apply_clear(cleared_set, true)
		total_cleared += cleared_n
		var s := 300 + cleared_n * 20
		last_score = s
		steps.append({
			"cleared": cleared_set.keys(),
			"spawns": [],
			"score": s,
			"cascade": 1,
			"combo": true
		})
		gravity()
		refill()
		chain_count = 1
	while safety < 60:
		safety += 1
		var groups := find_matches()
		if groups.is_empty():
			break
		chain_count += 1
		var clear_set: Dictionary = {}
		var spawns: Array = []
		for g in groups:
			for cell in g["cells"]:
				clear_set[cell] = true
			var sp := special_for_group(g)
			if sp != Special.NONE:
				var origin := choose_origin(g, preferred_origin)
				if preferred_origin != Vector2i(-1, -1) and g["cells"].has(preferred_origin):
					origin = preferred_origin
				spawns.append({"cell": origin, "special": sp})
		# The spawn origin keeps its candy and is not cleared
		for sp in spawns:
			clear_set.erase(sp["cell"])
		var expanded := expand_specials(clear_set)
		var cleared_n := apply_clear(expanded)
		total_cleared += cleared_n
		# Turn spawn origins into special candies
		for sp in spawns:
			var c := get_cell(sp["cell"])
			if c.color < 0:
				c.color = random_color()
			c.special = sp["special"]
		var score := score_for_groups(groups, chain_count)
		last_score = score
		steps.append({
			"cleared": expanded.keys(),
			"spawns": spawns,
			"score": score,
			"cascade": chain_count,
			"combo": false
		})
		gravity()
		refill()
	return steps

# ---------------------------------------------------------------------------
# Shuffle / boosters
# ---------------------------------------------------------------------------
func shuffle() -> void:
	for y in height:
		for x in width:
			var c: Cell = grid[y][x]
			if c.blocker == Blocker.STONE or c.blocker == Blocker.CRATE:
				continue
			c.color = random_color()
	var guard := 0
	while has_matches() and guard < 300:
		for y in height:
			for x in width:
				var c2: Cell = grid[y][x]
				if c2.blocker == Blocker.STONE or c2.blocker == Blocker.CRATE:
					continue
				c2.color = random_color()
		guard += 1
	guard = 0
	while not has_valid_move() and guard < 100:
		for y in height:
			for x in width:
				var c3: Cell = grid[y][x]
				if c3.blocker == Blocker.STONE or c3.blocker == Blocker.CRATE:
					continue
				c3.color = random_color()
		guard += 1

func hammer_cells(p: Vector2i) -> Dictionary:
	return {p: true}

func blast_cells(p: Vector2i) -> Dictionary:
	var cells: Dictionary = {}
	_add_box(cells, p, 1)
	return cells

func clear_color_cells(color: int) -> Dictionary:
	var cells: Dictionary = {}
	_all_of_color(cells, color)
	return cells

func row_cells(y: int) -> Dictionary:
	var cells: Dictionary = {}
	_add_row(cells, y)
	return cells

func col_cells(x: int) -> Dictionary:
	var cells: Dictionary = {}
	_add_col(cells, x)
	return cells

func make_rainbow_at(p: Vector2i) -> void:
	if in_bounds(p) and not is_blocking_move(get_cell(p)):
		get_cell(p).special = Special.RAINBOW

func clone() -> BoardLogic:
	var b := BoardLogic.new(width, height, color_count, rng.seed)
	b.grid.clear()
	for y in height:
		var row: Array = []
		for x in width:
			row.append(grid[y][x].duplicate_cell())
		b.grid.append(row)
	return b
