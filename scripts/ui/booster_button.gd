class_name BoosterButton
extends Button
## Booster tile with a vector icon and count badge drawn on top of the button.

var kind := "hammer"
var count := 0

func setup(k: String, c: int) -> void:
	kind = k
	set_count(c)

func set_count(c: int) -> void:
	count = c
	disabled = c <= 0
	queue_redraw()

func _draw() -> void:
	var ink := Palette.INK if count > 0 else Color(0.62, 0.60, 0.68, 0.55)
	var accent := Color("ff8a3d") if count > 0 else Color(0.62, 0.60, 0.68, 0.45)
	var cx := size.x * 0.5
	var cy := 40.0
	var rot := -0.38 if kind == "hammer" else 0.0
	draw_set_transform(Vector2(cx, cy), rot, Vector2.ONE)
	match kind:
		"hammer":
			draw_rect(Rect2(-12, -15, 24, 10), accent)
			draw_rect(Rect2(-12, -15, 24, 4), Color(1, 1, 1, 0.35))
			draw_rect(Rect2(-3.5, -5, 7, 22), ink)
			draw_rect(Rect2(-8, 17, 16, 5), ink)
		"hand":
			draw_circle(Vector2(0, 4), 11.0, ink)
			draw_rect(Rect2(-12, -12, 5, 16), ink)
			draw_rect(Rect2(-5, -17, 5, 20), ink)
			draw_rect(Rect2(2, -15, 5, 19), ink)
			draw_rect(Rect2(8, -10, 5, 15), ink)
			draw_rect(Rect2(-1, 12, 13, 5), accent)
		"shuffle":
			draw_line(Vector2(-14, -8), Vector2(9, 8), ink, 4.0)
			draw_line(Vector2(-14, 8), Vector2(9, -8), ink, 4.0)
			draw_colored_polygon(PackedVector2Array([Vector2(15, 11), Vector2(6, 8), Vector2(10, 2)]), accent)
			draw_colored_polygon(PackedVector2Array([Vector2(15, -11), Vector2(6, -8), Vector2(10, -2)]), accent)
		"blast":
			var star := PackedVector2Array()
			for i in 12:
				var a := -PI / 2.0 + TAU * float(i) / 12.0
				var rr := 18.0 if i % 2 == 0 else 8.0
				star.append(Vector2(cos(a), sin(a)) * rr)
			draw_colored_polygon(star, accent)
			draw_circle(Vector2.ZERO, 5.0, Color("ff7a2f"))
		"extra_moves":
			draw_rect(Rect2(-4, -16, 8, 30), accent)
			draw_rect(Rect2(-15, -5, 30, 8), accent)
			draw_circle(Vector2(11, 11), 9.0, Color(1, 1, 1, 0.16))
		"color_cleaner":
			draw_circle(Vector2.ZERO, 15.0, ink)
			draw_circle(Vector2(-6, -5), 4.0, Palette.candy(0))
			draw_circle(Vector2(5, -7), 4.0, Palette.candy(2))
			draw_circle(Vector2(2, 5), 4.0, Palette.candy(4))
			draw_circle(Vector2(0, 0), 2.2, Color("2a1738"))
		"row":
			_arrow(Vector2(-16, 0), Vector2(16, 0), ink, accent)
		"col":
			_arrow(Vector2(0, -16), Vector2(0, 16), ink, accent)
		"rainbow":
			for i in 3:
				draw_arc(Vector2(0, 6), 16.0 - i * 4.5, PI, TAU, 22, Palette.candy(i * 2), 4.0, true)
			draw_circle(Vector2(-16, 6), 4.0, Color(1, 1, 1, 0.85))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var font := ThemeDB.fallback_font
	var col := Color("4a3d66") if count > 0 else Color(0.62, 0.60, 0.68, 0.45)
	draw_string(font, Vector2(0, size.y - 10), "x%d" % count, HORIZONTAL_ALIGNMENT_CENTER, size.x, 17, col)

func _arrow(from: Vector2, to: Vector2, ink: Color, accent: Color) -> void:
	draw_line(from, to, ink, 4.0)
	var dir := (to - from).normalized()
	var n := Vector2(-dir.y, dir.x)
	draw_colored_polygon(PackedVector2Array([to, to - dir * 9 + n * 6, to - dir * 9 - n * 6]), accent)
	draw_colored_polygon(PackedVector2Array([from, from + dir * 9 + n * 6, from + dir * 9 - n * 6]), accent)
