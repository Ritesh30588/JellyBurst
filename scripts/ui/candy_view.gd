class_name CandyView
extends Node2D
## Draws a single candy with its special-candy decoration. Code-drawn, no textures.

var color_index: int = 0
var special: int = 0
var radius: float = 26.0
var blocked: bool = false

func _ngon(n: int, r: float, rot: float = -PI / 2.0) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n:
		var a := rot + TAU * float(i) / float(n)
		pts.append(Vector2(cos(a), sin(a)) * r)
	return pts

func _star(r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2.0 + TAU * float(i) / 10.0
		var rr := r if i % 2 == 0 else r * 0.5
		pts.append(Vector2(cos(a), sin(a)) * rr)
	return pts

func set_data(c: int, sp: int, blk: bool = false) -> void:
	color_index = c
	special = sp
	blocked = blk
	queue_redraw()

func _draw() -> void:
	var r := radius
	var col := Palette.candy(color_index)
	var dark := Palette.candy_dark(color_index)
	# soft shadow
	draw_circle(Vector2(0, r * 0.16), r * 0.96, Color(0, 0, 0, 0.20))
	if blocked:
		col = col.lerp(Color(0.75, 0.85, 1.0), 0.45)
		dark = dark.lerp(Color(0.6, 0.75, 1.0), 0.45)
	# body by colour index -> distinct silhouette (colour-blind friendly)
	match color_index % 6:
		0:
			draw_circle(Vector2.ZERO, r, col)
			draw_arc(Vector2.ZERO, r, 0, TAU, 40, dark, 3.0, true)
		1:
			draw_rect(Rect2(-r * 0.9, -r * 0.9, r * 1.8, r * 1.8), col)
			draw_rect(Rect2(-r * 0.9, -r * 0.9, r * 1.8, r * 1.8), dark, false, 3.0)
		2:
			var tri := _ngon(3, r * 1.05)
			draw_colored_polygon(tri, col)
			draw_polyline(_closed(tri), dark, 3.0, true)
		3:
			var dia := _ngon(4, r * 1.05, -PI / 2.0)
			draw_colored_polygon(dia, col)
			draw_polyline(_closed(dia), dark, 3.0, true)
		4:
			var hex := _ngon(6, r)
			draw_colored_polygon(hex, col)
			draw_polyline(_closed(hex), dark, 3.0, true)
		5:
			var st := _star(r * 1.15)
			draw_colored_polygon(st, col)
			draw_polyline(_closed(st), dark, 3.0, true)
	# glossy highlight
	draw_circle(Vector2(-r * 0.32, -r * 0.34), r * 0.24, Color(1, 1, 1, 0.6))
	draw_circle(Vector2(-r * 0.18, -r * 0.2), r * 0.10, Color(1, 1, 1, 0.85))
	_draw_special(r)

func _closed(pts: PackedVector2Array) -> PackedVector2Array:
	var out := pts.duplicate()
	if out.size() > 0:
		out.append(out[0])
	return out

func _draw_special(r: float) -> void:
	match special:
		BoardLogic.Special.STRIPED_H:
			for i in range(-1, 2):
				draw_rect(Rect2(-r * 0.95, i * r * 0.42 - 3, r * 1.9, 6), Color(1, 1, 1, 0.72))
		BoardLogic.Special.STRIPED_V:
			for i in range(-1, 2):
				draw_rect(Rect2(i * r * 0.42 - 3, -r * 0.95, 6, r * 1.9), Color(1, 1, 1, 0.72))
		BoardLogic.Special.WRAPPED:
			draw_arc(Vector2.ZERO, r * 0.86, 0, TAU, 32, Color(1, 1, 1, 0.85), 4.0, true)
			draw_arc(Vector2.ZERO, r * 0.6, 0, TAU, 32, Color(1, 1, 1, 0.6), 3.0, true)
		BoardLogic.Special.COLOR_BOMB:
			draw_circle(Vector2.ZERO, r * 0.92, Color("1a1026"))
			draw_arc(Vector2.ZERO, r * 0.92, 0, TAU, 36, Color(1, 1, 1, 0.5), 2.0, true)
			for i in 6:
				var a := TAU * float(i) / 6.0
				draw_circle(Vector2(cos(a), sin(a)) * r * 0.58, r * 0.18, Palette.candy(i))
		BoardLogic.Special.RAINBOW:
			for i in 6:
				draw_arc(Vector2.ZERO, r * (0.95 - i * 0.1), 0, TAU, 32, Palette.candy(i), 4.0, true)
		BoardLogic.Special.LIGHTNING:
			var zig := PackedVector2Array([
				Vector2(-r * 0.45, -r * 0.7), Vector2(r * 0.12, -r * 0.12),
				Vector2(-r * 0.12, r * 0.02), Vector2(r * 0.5, r * 0.75)
			])
			draw_polyline(zig, Palette.GOLD, 6.0, true)
		BoardLogic.Special.FIRE:
			var flame := _ngon(3, r * 0.7, PI / 2.0)
			draw_colored_polygon(flame, Color("ff7a2f"))
			draw_circle(Vector2(0, r * 0.28), r * 0.34, Color("ffd24a"))
		BoardLogic.Special.STAR:
			var st := _star(r * 0.72)
			draw_colored_polygon(st, Palette.GOLD)
			draw_polyline(_closed(st), Color("c98a12"), 2.0, true)
