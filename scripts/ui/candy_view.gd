class_name CandyView
extends Node2D
## Fruit-shaped jelly candies. Each colour is a different glossy fruit drawn
## entirely with CanvasItem primitives (no textures, no third-party art).

var color_index: int = 0
var special: int = 0
var blocker: int = 0
var radius: float = 26.0
var selected := false
var flash := 0.0
var glow := 0.0
var _tick := 0.0

func _ready() -> void:
	# Only candies that animate (selected, special, flashing) need to redraw.
	# Keeping idle candies static saves a lot of mobile GPU/CPU for vector art.
	set_process(selected or special != 0 or flash > 0.0)

func _process(delta: float) -> void:
	_tick += delta
	queue_redraw()

func set_selected(on: bool) -> void:
	if selected == on:
		return
	selected = on
	set_process(selected or special != 0)
	_tick = 0.0
	queue_redraw()

func set_data(c: int, sp: int, blk: int = 0) -> void:
	if c == color_index and sp == special and blk == blocker:
		queue_redraw()
		return
	color_index = c
	special = sp
	blocker = blk
	set_process(selected or special != 0)
	queue_redraw()

# ---------------------------------------------------------------------------
# helpers
# ---------------------------------------------------------------------------
func _pts(points: Array, s: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for p in points:
		out.append(Vector2(p[0], p[1]) * s)
	return out

func _fill(pts: PackedVector2Array, color: Color) -> void:
	draw_colored_polygon(pts, color)

func _outline(pts: PackedVector2Array, color: Color, w: float = 3.0) -> void:
	var closed := pts.duplicate()
	if closed.size() > 0:
		closed.append(closed[0])
	draw_polyline(closed, color, w, true)

func _ellipse(center: Vector2, radii: Vector2, color: Color, seg: int = 26) -> void:
	var pts := PackedVector2Array()
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(center + Vector2(cos(a) * radii.x, sin(a) * radii.y))
	draw_colored_polygon(pts, color)

func _leaf(at: Vector2, size: float, angle: float) -> void:
	var pts := PackedVector2Array()
	for i in 12:
		var t := TAU * float(i) / 12.0
		var rad := size * (0.55 + 0.45 * cos(t))
		pts.append(at + Vector2(cos(t) * rad, sin(t) * rad * 0.55).rotated(angle))
	draw_colored_polygon(pts, Color("59c46b"))
	var edge := pts.duplicate()
	edge.append(pts[0])
	draw_polyline(edge, Color("2f8b46"), 2.0, true)
	draw_line(at - Vector2(cos(angle), sin(angle)) * size * 0.5,
			at + Vector2(cos(angle), sin(angle)) * size * 0.5, Color(1, 1, 1, 0.30), 1.5)

# ---------------------------------------------------------------------------
func _draw() -> void:
	var r := radius
	_ellipse(Vector2(0, r * 0.80), Vector2(r * 0.82, r * 0.20), Color(0, 0, 0, 0.20))
	if glow > 0.0:
		draw_circle(Vector2.ZERO, r * 1.22, Color(1, 1, 1, 0.16 * glow))
		draw_arc(Vector2.ZERO, r * 1.16, 0, TAU, 40, Color(1, 1, 1, 0.75 * glow), 3.0, true)
	match color_index % 6:
		0:
			_strawberry(r)
		1:
			_orange(r)
		2:
			_lemon(r)
		3:
			_apple(r)
		4:
			_blueberry(r)
		5:
			_grape(r)
	_draw_special(r)
	if special != 0:
		for i in 3:
			var a := _tick * 1.6 + TAU * float(i) / 3.0
			var tw := 0.5 + 0.5 * sin(_tick * 5.0 + float(i) * 2.0)
			draw_circle(Vector2(cos(a), sin(a)) * r * 1.18, 1.8 + tw * 2.0, Color(1, 1, 1, 0.35 + 0.45 * tw))
	_draw_blocker_overlay(r)
	if selected:
		var pulse := 0.5 + 0.5 * sin(_tick * 7.0)
		draw_arc(Vector2.ZERO, r * (1.16 + 0.05 * pulse), 0, TAU, 44, Color(1, 1, 1, 0.95), 4.0, true)
		draw_arc(Vector2.ZERO, r * (1.04 + 0.09 * pulse), 0, TAU, 44, Color(1.0, 0.84, 0.32, 0.95), 3.0, true)
		for i in 4:
			var a := TAU * float(i) / 4.0 + _tick * 1.6
			draw_circle(Vector2(cos(a), sin(a)) * r * 1.22, 3.0, Palette.GOLD)
	if flash > 0.0:
		draw_circle(Vector2.ZERO, r * 0.98, Color(1, 1, 1, 0.85 * flash))

# 0 - strawberry -------------------------------------------------------------
func _strawberry(r: float) -> void:
	var col := Palette.candy(0)
	var dark := Palette.candy_dark(0)
	var body := _pts([
		[-0.86, -0.30], [-0.74, -0.56], [-0.34, -0.64], [0.0, -0.54],
		[0.34, -0.64], [0.74, -0.56], [0.86, -0.30], [0.72, 0.12],
		[0.44, 0.52], [0.0, 0.88], [-0.44, 0.52], [-0.72, 0.12]
	], r)
	_fill(body, col)
	_outline(body, dark, 3.0)
	# warm belly
	_ellipse(Vector2(0, r * 0.22), Vector2(r * 0.50, r * 0.44), Color(1, 0.55, 0.58, 0.35))
	# seeds
	var seeds := [
		[-0.38, -0.22], [-0.05, -0.30], [0.34, -0.18], [-0.52, 0.10],
		[-0.14, 0.04], [0.26, 0.08], [-0.30, 0.38], [0.12, 0.46]
	]
	for s in seeds:
		_ellipse(Vector2(s[0], s[1]) * r, Vector2(r * 0.045, r * 0.075), Color("ffe98a"))
	# leafy crown
	var crown := Color("4fbf62")
	for i in 6:
		var a := -PI * 0.5 + (float(i) - 2.5) * 0.42
		var leaf := _pts([
			[0.0, 0.0], [0.26, 0.10], [0.62, 0.0], [0.26, -0.14]
		], r)
		var rotated := PackedVector2Array()
		for p in leaf:
			rotated.append(Vector2(0, -r * 0.50) + p.rotated(a))
		_fill(rotated, crown)
		_outline(rotated, Color("2f8b46"), 2.0)
	draw_line(Vector2(0, -r * 0.50), Vector2(0, -r * 0.74), Color("2f8b46"), 5.0)
	# shine
	_ellipse(Vector2(-r * 0.34, -r * 0.24), Vector2(r * 0.20, r * 0.12), Color(1, 1, 1, 0.55))
	draw_circle(Vector2(-r * 0.18, -r * 0.36), r * 0.05, Color(1, 1, 1, 0.7))

# 1 - orange -----------------------------------------------------------------
func _orange(r: float) -> void:
	var col := Palette.candy(1)
	var dark := Palette.candy_dark(1)
	draw_circle(Vector2.ZERO, r * 0.92, dark)
	draw_circle(Vector2.ZERO, r * 0.86, col)
	# segment wedges
	for i in 8:
		var a := TAU * float(i) / 8.0
		var b := a + TAU / 16.0
		var wedge := PackedVector2Array([
			Vector2.ZERO, Vector2(cos(a), sin(a)) * r * 0.62, Vector2(cos(b), sin(b)) * r * 0.62
		])
		draw_colored_polygon(wedge, Color(1, 1, 1, 0.16))
	draw_circle(Vector2.ZERO, r * 0.14, Color(1, 0.85, 0.55, 0.9))
	# rind dots
	for i in 7:
		var a2 := TAU * float(i) / 7.0 + 0.4
		draw_circle(Vector2(cos(a2), sin(a2)) * r * 0.77, r * 0.035, Color(1, 0.9, 0.6, 0.7))
	_leaf(Vector2(r * 0.30, -r * 0.86), r * 0.30, -0.5)
	_ellipse(Vector2(-r * 0.34, -r * 0.34), Vector2(r * 0.22, r * 0.13), Color(1, 1, 1, 0.50))
	draw_circle(Vector2(-r * 0.16, -r * 0.48), r * 0.055, Color(1, 1, 1, 0.75))

# 2 - lemon ------------------------------------------------------------------
func _lemon(r: float) -> void:
	var col := Palette.candy(2)
	var dark := Palette.candy_dark(2)
	var body := _pts([
		[-0.98, 0.0], [-0.62, -0.52], [-0.12, -0.68], [0.40, -0.60],
		[0.98, 0.0], [0.40, 0.60], [-0.12, 0.68], [-0.62, 0.52]
	], r)
	_fill(body, col)
	_outline(body, dark, 3.0)
	var inner := _pts([
		[-0.72, 0.0], [-0.42, -0.36], [-0.06, -0.46], [0.32, -0.40],
		[0.72, 0.0], [0.32, 0.40], [-0.06, 0.46], [-0.42, 0.36]
	], r)
	_fill(inner, col.lightened(0.14))
	# rind texture
	for i in 4:
		draw_arc(Vector2.ZERO, r * (0.55 + i * 0.08), -0.9, 0.9, 16, Color(1, 1, 1, 0.16), 2.0, true)
	_leaf(Vector2(r * 0.34, -r * 0.72), r * 0.28, -0.6)
	_ellipse(Vector2(-r * 0.36, -r * 0.22), Vector2(r * 0.24, r * 0.12), Color(1, 1, 1, 0.55))
	draw_circle(Vector2(-r * 0.18, -r * 0.32), r * 0.05, Color(1, 1, 1, 0.75))

# 3 - green apple ------------------------------------------------------------
func _apple(r: float) -> void:
	var col := Palette.candy(3)
	var dark := Palette.candy_dark(3)
	var body := _pts([
		[0.0, -0.52], [-0.38, -0.68], [-0.76, -0.48], [-0.90, -0.05],
		[-0.76, 0.42], [-0.42, 0.72], [0.0, 0.80], [0.42, 0.72],
		[0.76, 0.42], [0.90, -0.05], [0.76, -0.48], [0.38, -0.68]
	], r)
	_fill(body, col)
	_outline(body, dark, 3.0)
	# top dimple + stem
	_ellipse(Vector2(0, -r * 0.52), Vector2(r * 0.20, r * 0.10), Color(0.25, 0.55, 0.30, 0.55))
	draw_line(Vector2(0, -r * 0.56), Vector2(r * 0.05, -r * 0.88), Color("7a4a25"), 5.0)
	_leaf(Vector2(r * 0.26, -r * 0.78), r * 0.28, -0.55)
	_ellipse(Vector2(-r * 0.34, -r * 0.18), Vector2(r * 0.22, r * 0.14), Color(1, 1, 1, 0.50))
	_ellipse(Vector2(r * 0.28, r * 0.22), Vector2(r * 0.30, r * 0.18), Color(0, 0, 0, 0.10))
	draw_circle(Vector2(-r * 0.14, -r * 0.30), r * 0.05, Color(1, 1, 1, 0.75))

# 4 - blueberry --------------------------------------------------------------
func _blueberry(r: float) -> void:
	var col := Palette.candy(4)
	var dark := Palette.candy_dark(4)
	draw_circle(Vector2.ZERO, r * 0.90, dark)
	draw_circle(Vector2(0, r * 0.02), r * 0.84, col)
	_ellipse(Vector2(0, r * 0.30), Vector2(r * 0.62, r * 0.42), Color(0.20, 0.35, 0.85, 0.35))
	# calyx crown
	var crown_center := Vector2(0, -r * 0.44)
	draw_arc(crown_center, r * 0.19, 0, TAU, 18, Color(0.16, 0.22, 0.58), 4.0, true)
	draw_circle(crown_center, r * 0.07, Color(0.10, 0.14, 0.42))
	_ellipse(Vector2(-r * 0.34, -r * 0.22), Vector2(r * 0.22, r * 0.13), Color(1, 1, 1, 0.50))
	draw_circle(Vector2(-r * 0.16, -r * 0.34), r * 0.05, Color(1, 1, 1, 0.72))

# 5 - grape ------------------------------------------------------------------
func _grape(r: float) -> void:
	var col := Palette.candy(5)
	var dark := Palette.candy_dark(5)
	var grapes := [
		Vector2(-0.34, -0.36), Vector2(0.06, -0.50), Vector2(0.44, -0.28),
		Vector2(-0.18, -0.02), Vector2(0.28, 0.06), Vector2(0.02, 0.44)
	]
	for i in grapes.size():
		var p: Vector2 = grapes[i] * r
		draw_circle(p, r * 0.34, dark)
		draw_circle(p, r * 0.30, col if i != 1 else col.lightened(0.10))
		if i == 0 or i == 2 or i == 4:
			_ellipse(p + Vector2(-r * 0.09, -r * 0.10), Vector2(r * 0.10, r * 0.06), Color(1, 1, 1, 0.55))
	draw_line(Vector2(0, -r * 0.70), Vector2(0.10, -r * 0.98), Color("6e4a1f"), 4.0)
	_leaf(Vector2(r * 0.30, -r * 0.86), r * 0.26, -0.45)

# ---------------------------------------------------------------------------
# specials
# ---------------------------------------------------------------------------
func _ngon(n: int, rad: float, rot: float = -PI / 2.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := rot + TAU * float(i) / float(n)
		pts.append(Vector2(cos(a), sin(a)) * rad)
	return pts

func _star(rad: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * float(i) / 10.0
		var rr := rad if i % 2 == 0 else rad * 0.46
		pts.append(Vector2(cos(a), sin(a)) * rr)
	return pts

func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	if out.size() > 0:
		out.append(out[0])
	return out

func _draw_special(r: float) -> void:
	match special:
		BoardLogic.Special.STRIPED_H:
			for i in range(-1, 2):
				draw_rect(Rect2(-r * 0.92, i * r * 0.40 - 3, r * 1.84, 6), Color(1, 1, 1, 0.80))
		BoardLogic.Special.STRIPED_V:
			for i in range(-1, 2):
				draw_rect(Rect2(i * r * 0.40 - 3, -r * 0.92, 6, r * 1.84), Color(1, 1, 1, 0.80))
		BoardLogic.Special.WRAPPED:
			draw_arc(Vector2.ZERO, r * 0.78, 0, TAU, 32, Color(1, 1, 1, 0.88), 4.0, true)
			draw_arc(Vector2.ZERO, r * 0.52, 0, TAU, 32, Color(1, 1, 1, 0.55), 3.0, true)
		BoardLogic.Special.COLOR_BOMB:
			draw_circle(Vector2.ZERO, r * 0.86, Color("1a1026"))
			draw_arc(Vector2.ZERO, r * 0.86, 0, TAU, 36, Color(1, 1, 1, 0.5), 2.0, true)
			for i in 6:
				var a := TAU * float(i) / 6.0
				draw_circle(Vector2(cos(a), sin(a)) * r * 0.52, r * 0.17, Palette.candy(i))
		BoardLogic.Special.RAINBOW:
			for i in 6:
				draw_arc(Vector2.ZERO, r * (0.88 - i * 0.09), 0, TAU, 32, Palette.candy(i), 4.0, true)
		BoardLogic.Special.LIGHTNING:
			var zig := PackedVector2Array([
				Vector2(-r * 0.42, -r * 0.66), Vector2(r * 0.10, -r * 0.10),
				Vector2(-r * 0.10, r * 0.02), Vector2(r * 0.46, r * 0.70)
			])
			draw_polyline(zig, Color(0, 0, 0, 0.35), 9.0, true)
			draw_polyline(zig, Palette.GOLD, 5.0, true)
		BoardLogic.Special.FIRE:
			var flame := _ngon(3, r * 0.66, PI / 2.0)
			draw_colored_polygon(flame, Color("ff7a2f"))
			draw_circle(Vector2(0, r * 0.26), r * 0.30, Color("ffd24a"))
		BoardLogic.Special.STAR:
			var st := _star(r * 0.72)
			draw_colored_polygon(st, Palette.GOLD)
			draw_polyline(_closed(st), Color("c98a12"), 2.0, true)

# ---------------------------------------------------------------------------
# blocker overlays (front)
# ---------------------------------------------------------------------------
func _draw_blocker_overlay(r: float) -> void:
	match blocker:
		BoardLogic.Blocker.ICE:
			var frost := StyleBoxFlat.new()
			frost.bg_color = Color(0.72, 0.92, 1.0, 0.32)
			frost.set_corner_radius_all(int(r * 0.46))
			frost.set_border_width_all(2)
			frost.border_color = Color(0.85, 0.97, 1.0, 0.8)
			draw_style_box(frost, Rect2(-r, -r, r * 2.0, r * 2.0))
			draw_line(Vector2(-r * 0.55, -r * 0.10), Vector2(r * 0.10, r * 0.50), Color(1, 1, 1, 0.55), 2.0)
			draw_line(Vector2(-r * 0.15, r * 0.58), Vector2(r * 0.45, -r * 0.02), Color(1, 1, 1, 0.40), 2.0)
		BoardLogic.Blocker.HONEY:
			var honey := StyleBoxFlat.new()
			honey.bg_color = Color(1.0, 0.72, 0.12, 0.42)
			honey.set_corner_radius_all(int(r * 0.46))
			honey.set_border_width_all(2)
			honey.border_color = Color(1.0, 0.88, 0.35, 0.85)
			draw_style_box(honey, Rect2(-r, -r, r * 2.0, r * 2.0))
			draw_circle(Vector2(0, r * 0.94), r * 0.16, Color(1.0, 0.78, 0.2, 0.9))
		BoardLogic.Blocker.BUBBLE:
			draw_arc(Vector2.ZERO, r * 0.98, 0, TAU, 36, Color(0.72, 0.96, 1.0, 0.85), 4.0, true)
			draw_arc(Vector2(-r * 0.1, -r * 0.12), r * 0.7, PI * 1.05, PI * 1.55, 12, Color(1, 1, 1, 0.9), 4.0, true)
			draw_circle(Vector2(r * 0.42, -r * 0.46), r * 0.10, Color(1, 1, 1, 0.7))
		BoardLogic.Blocker.LOCKED:
			draw_circle(Vector2.ZERO, r * 0.98, Color(0.08, 0.06, 0.12, 0.35))
			draw_arc(Vector2(0, -r * 0.18), r * 0.34, PI, TAU, 18, Palette.GOLD, 5.0, true)
			draw_rect(Rect2(-r * 0.48, -r * 0.12, r * 0.96, r * 0.62), Palette.GOLD)
			draw_circle(Vector2(0, r * 0.14), r * 0.09, Color("3a2410"))
