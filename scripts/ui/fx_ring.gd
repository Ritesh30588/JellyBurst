class_name FxRing
extends Node2D
## Expanding shockwave ring used for pops, specials and celebrations.

var radius: float = 20.0:
	set(value):
		radius = value
		queue_redraw()

var width: float = 4.0:
	set(value):
		width = value
		queue_redraw()

var color: Color = Color(1, 1, 1, 0.9)

func _draw() -> void:
	if radius <= 0.0:
		return
	var r := maxf(radius, 0.5)
	draw_arc(Vector2.ZERO, r, 0, TAU, 48, color, maxf(width, 0.5), true)
	draw_arc(Vector2.ZERO, r * 0.72, 0, TAU, 40, Color(color.r, color.g, color.b, color.a * 0.45), maxf(width * 0.6, 0.5), true)
