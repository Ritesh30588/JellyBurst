class_name BoardView
extends Node2D
## Draws the board floor and all blockers with a chunky, glossy casual-game look.

var board: BoardLogic
var cell_size: float = 72.0

var _tile_a: StyleBoxFlat
var _tile_b: StyleBoxFlat
var _frame: StyleBoxFlat
var _crate: StyleBoxFlat
var _stone: StyleBoxFlat
var _choco: StyleBoxFlat
var _locked: StyleBoxFlat
var _jelly: StyleBoxFlat
var _ice: StyleBoxFlat
var _honey: StyleBoxFlat
var _time := 0.0
var _frame_count := 0
var _animate := false

func set_board(b: BoardLogic, cell: float) -> void:
	board = b
	cell_size = cell
	_build_styles()
	_animate = _has_animated_blockers()
	set_process(_animate)
	queue_redraw()

func _build_styles() -> void:
	var r := int(cell_size * 0.20)
	_tile_a = _box(Color("eef7ff"), r)
	_tile_b = _box(Color("dcecff"), r)
	_frame = _box(Color(1, 1, 1, 0.94), int(cell_size * 0.30))
	_frame.set_border_width_all(3)
	_frame.border_color = Color(1, 1, 1, 0.95)
	_frame.shadow_color = Color(0.16, 0.10, 0.30, 0.30)
	_frame.shadow_size = 14
	_frame.shadow_offset = Vector2(0, 8)
	_crate = _box(Color("8a5a2b"), r)
	_crate.set_border_width_all(3)
	_crate.border_color = Color("4b2c12")
	_stone = _box(Color("5d5a6e"), r)
	_stone.set_border_width_all(3)
	_stone.border_color = Color("34323f")
	_choco = _box(Color("4a2a17"), r)
	_choco.set_border_width_all(3)
	_choco.border_color = Color("2c170b")
	_locked = _box(Color(0.10, 0.08, 0.15, 0.72), r)
	_jelly = _box(Color(0.72, 0.40, 1.0, 0.16), int(cell_size * 0.23))
	_jelly.set_border_width_all(4)
	_ice = _box(Color(0.68, 0.88, 1.0, 0.26), int(cell_size * 0.20))
	_ice.set_border_width_all(2)
	_ice.border_color = Color(0.85, 0.97, 1.0, 0.65)
	_honey = _box(Color(1.0, 0.70, 0.10, 0.36), int(cell_size * 0.20))
	_honey.set_border_width_all(2)
	_honey.border_color = Color(1.0, 0.87, 0.32, 0.75)

func _box(c: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.0)
	return sb

func _has_animated_blockers() -> bool:
	if board == null:
		return false
	for y in board.height:
		for x in board.width:
			var c: BoardLogic.Cell = board.grid[y][x]
			if c.blocker == BoardLogic.Blocker.JELLY or c.blocker == BoardLogic.Blocker.BUBBLE:
				return true
	return false

func _process(delta: float) -> void:
	_time += delta
	_frame_count += 1
	if _frame_count % 3 == 0:
		queue_redraw()

func _draw() -> void:
	if board == null:
		return
	var board_size := Vector2(board.width, board.height) * cell_size
	draw_style_box(_frame, Rect2(Vector2(-12, -12), board_size + Vector2(24, 24)))
	for y in board.height:
		for x in board.width:
			var rect := Rect2(Vector2(x, y) * cell_size, Vector2(cell_size, cell_size))
			draw_style_box(_tile_a if (x + y) % 2 == 0 else _tile_b, rect.grow(-3))
			# inner top light + bottom shade for a soft inset feel
			draw_line(rect.position + Vector2(8, 4), Vector2(rect.end.x - 8, rect.position.y + 4), Color(1, 1, 1, 0.75), 2.0)
			draw_line(Vector2(rect.position.x + 8, rect.end.y - 4), Vector2(rect.end.x - 8, rect.end.y - 4), Color(0.60, 0.72, 0.88, 0.25), 2.0)
			var c: BoardLogic.Cell = board.grid[y][x]
			_draw_blocker(rect, c, x, y)

# ---------------------------------------------------------------------------
func _draw_blocker(rect: Rect2, c: BoardLogic.Cell, cx: int, cy: int) -> void:
	match c.blocker:
		BoardLogic.Blocker.JELLY:
			_draw_jelly(rect, c)
		BoardLogic.Blocker.ICE:
			_draw_ice(rect)
		BoardLogic.Blocker.CRATE:
			_draw_crate(rect, c)
		BoardLogic.Blocker.STONE:
			_draw_stone(rect)
		BoardLogic.Blocker.HONEY:
			_draw_honey(rect)
		BoardLogic.Blocker.BUBBLE:
			_draw_bubble(rect, cx, cy)
		BoardLogic.Blocker.LOCKED:
			_draw_locked(rect)
		BoardLogic.Blocker.CHOCOLATE:
			_draw_chocolate(rect)

func _draw_jelly(rect: Rect2, c: BoardLogic.Cell) -> void:
	var r := rect.grow(-4)
	var pulse := 0.5 + 0.5 * sin(_time * 2.0)
	_jelly.border_color = Color(0.80, 0.52, 1.0, 0.55 + 0.30 * pulse)
	draw_style_box(_jelly, r)
	# soft inner glow in the top-left corner
	var center := rect.get_center()
	var s := cell_size
	draw_circle(center + Vector2(-s * 0.24, -s * 0.26), s * 0.10, Color(1, 1, 1, 0.22))
	draw_circle(center + Vector2(-s * 0.30, -s * 0.32), s * 0.04, Color(1, 1, 1, 0.45))
	# sparkle dots on opposite corners
	draw_circle(Vector2(r.position.x + 9, r.end.y - 9), 2.5, Color(1, 1, 1, 0.45))
	draw_circle(Vector2(r.end.x - 9, r.position.y + 9), 2.0, Color(1, 1, 1, 0.35))
	if c.hp >= 2:
		draw_rect(r.grow(-10), Color(0.80, 0.52, 1.0, 0.65), false, 2.0)

func _draw_ice(rect: Rect2) -> void:
	draw_style_box(_ice, rect.grow(-3))
	var p := rect.position
	var e := rect.end
	draw_line(p + Vector2(8, 8), p + Vector2(30, 22), Color(1, 1, 1, 0.55), 2.5)
	draw_line(p + Vector2(24, 6), p + Vector2(38, 26), Color(1, 1, 1, 0.35), 2.0)
	draw_line(Vector2(e.x - 10, p.y + 10), Vector2(e.x - 34, p.y + 26), Color(1, 1, 1, 0.45), 2.0)

func _draw_crate(rect: Rect2, c: BoardLogic.Cell) -> void:
	var r := rect.grow(-4)
	draw_style_box(_crate, r)
	var wood_dark := Color("4b2c12")
	# planks
	draw_line(Vector2(r.position.x + 5, r.position.y + r.size.y * 0.36), Vector2(r.end.x - 5, r.position.y + r.size.y * 0.36), wood_dark, 3.0)
	draw_line(Vector2(r.position.x + 5, r.position.y + r.size.y * 0.68), Vector2(r.end.x - 5, r.position.y + r.size.y * 0.68), wood_dark, 3.0)
	# metal corner brackets
	for corner in [r.position + Vector2(6, 6), Vector2(r.end.x - 6, r.position.y + 6),
			Vector2(r.position.x + 6, r.end.y - 6), r.end - Vector2(6, 6)]:
		draw_circle(corner, cell_size * 0.055, Color("c9a26b"))
		draw_circle(corner, cell_size * 0.028, Color("6e4a1f"))
	# top highlight
	draw_line(Vector2(r.position.x + 6, r.position.y + 6), Vector2(r.end.x - 6, r.position.y + 6), Color(1, 1, 1, 0.18), 2.0)
	_draw_hp(r, c)

func _draw_stone(rect: Rect2) -> void:
	var center := rect.get_center()
	var s := cell_size
	var body := PackedVector2Array([
		center + Vector2(-0.40, -0.30) * s, center + Vector2(-0.12, -0.44) * s,
		center + Vector2(0.30, -0.36) * s, center + Vector2(0.44, 0.02) * s,
		center + Vector2(0.24, 0.40) * s, center + Vector2(-0.18, 0.44) * s,
		center + Vector2(-0.44, 0.10) * s
	])
	draw_colored_polygon(body, Color("6a677d"))
	var outline := body.duplicate()
	outline.append(body[0])
	draw_polyline(outline, Color("34323f"), 3.5, true)
	var facet := PackedVector2Array([
		center + Vector2(-0.28, -0.24) * s, center + Vector2(-0.04, -0.34) * s,
		center + Vector2(0.10, -0.06) * s, center + Vector2(-0.16, 0.10) * s
	])
	draw_colored_polygon(facet, Color("8b88a1"))
	draw_circle(center + Vector2(0.16, 0.20) * s, s * 0.05, Color("4a4758"))
	draw_circle(center + Vector2(-0.14, 0.24) * s, s * 0.035, Color("4a4758"))
	draw_circle(center + Vector2(-0.24, -0.02) * s, s * 0.03, Color("8b88a1"))

func _draw_honey(rect: Rect2) -> void:
	var r := rect.grow(-3)
	draw_style_box(_honey, r)
	var center := rect.get_center()
	var hr := cell_size * 0.13
	for i in 7:
		var pos := center
		if i > 0:
			var a := TAU * float(i - 1) / 6.0
			pos += Vector2(cos(a), sin(a)) * cell_size * 0.24
		draw_colored_polygon(_hex(pos, hr), Color(1.0, 0.80, 0.22, 0.55))
		var edge := _hex(pos, hr)
		edge.append(edge[0])
		draw_polyline(edge, Color(0.72, 0.46, 0.05, 0.65), 2.0, true)
	# drip
	draw_circle(Vector2(center.x, rect.end.y - 6), cell_size * 0.07, Color(1.0, 0.78, 0.2, 0.85))

func _hex(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 6:
		var a := -PI / 2.0 + TAU * float(i) / 6.0
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	return pts

func _draw_bubble(rect: Rect2, cx: int, cy: int) -> void:
	var center := rect.get_center()
	var r := cell_size * 0.40 + sin(_time * 1.8 + float(cx) + float(cy)) * 1.5
	draw_circle(center, r, Color(0.55, 0.85, 1.0, 0.10))
	draw_arc(center, r, 0, TAU, 36, Color(0.68, 0.94, 1.0, 0.85), 4.0, true)
	draw_arc(center + Vector2(-r * 0.18, -r * 0.22), r * 0.62, PI * 1.05, PI * 1.52, 14, Color(1, 1, 1, 0.85), 4.0, true)
	draw_circle(center + Vector2(r * 0.36, -r * 0.42), r * 0.10, Color(1, 1, 1, 0.75))
	draw_circle(center + Vector2(r * 0.46, r * 0.12), r * 0.055, Color(1, 1, 1, 0.6))

func _draw_locked(rect: Rect2) -> void:
	draw_style_box(_locked, rect.grow(-3))
	var center := rect.get_center()
	draw_arc(center + Vector2(0, -cell_size * 0.10), cell_size * 0.14, PI, TAU, 18, Palette.GOLD, 5.0, true)
	draw_rect(Rect2(center + Vector2(-cell_size * 0.19, -cell_size * 0.10), Vector2(cell_size * 0.38, cell_size * 0.30)), Palette.GOLD)
	draw_circle(center + Vector2(0, cell_size * 0.02), cell_size * 0.045, Color("3a2410"))

func _draw_chocolate(rect: Rect2) -> void:
	var r := rect.grow(-4)
	draw_style_box(_choco, r)
	var pad := 8.0
	var gap := 5.0
	var w := (r.size.x - pad * 2.0 - gap) * 0.5
	var h := (r.size.y - pad * 2.0 - gap) * 0.5
	for i in 2:
		for j in 2:
			var sq := Rect2(r.position + Vector2(pad + i * (w + gap), pad + j * (h + gap)), Vector2(w, h))
			draw_rect(sq, Color("5a3520"))
			draw_rect(Rect2(sq.position, Vector2(sq.size.x, 4)), Color("7a4a2c"))
			draw_rect(sq, Color("2c170b"), false, 2.0)
	draw_line(r.position + Vector2(6, 6), r.position + Vector2(22, 6), Color(1, 1, 1, 0.18), 2.0)

func _draw_hp(rect: Rect2, c: BoardLogic.Cell) -> void:
	if c.hp <= 0:
		return
	var pad := 7.0
	for i in mini(c.hp, 5):
		var p := rect.position + Vector2(pad + i * 9.0, pad)
		draw_circle(p, 4.0, Color("2b1608"))
		draw_circle(p, 2.6, Palette.GOLD)
