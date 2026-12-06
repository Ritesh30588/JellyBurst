class_name BoardView
extends Node2D
## Draws the checkerboard, cell backgrounds and blockers. Candies are separate nodes.

var board: BoardLogic
var cell_size: float = 72.0

func set_board(b: BoardLogic, cell: float) -> void:
	board = b
	cell_size = cell
	queue_redraw()

func _draw() -> void:
	if board == null:
		return
	for y in board.height:
		for x in board.width:
			var rect := Rect2(Vector2(x, y) * cell_size, Vector2(cell_size, cell_size))
			var base := Color("211633") if (x + y) % 2 == 0 else Color("2b1c42")
			draw_rect(rect.grow(-2), base)
			draw_rect(rect.grow(-2), Color(1, 1, 1, 0.03), false, 1.0)
			var c: BoardLogic.Cell = board.grid[y][x]
			_draw_blocker(rect, c)

func _draw_blocker(rect: Rect2, c: BoardLogic.Cell) -> void:
	match c.blocker:
		BoardLogic.Blocker.JELLY:
			draw_rect(rect.grow(-4), Color(1.0, 0.45, 0.7, 0.30))
			draw_rect(rect.grow(-4), Color(1.0, 0.6, 0.8, 0.5), false, 2.0)
		BoardLogic.Blocker.ICE:
			draw_rect(rect.grow(-3), Color(0.55, 0.8, 1.0, 0.28))
			draw_rect(rect.grow(-3), Color(0.8, 0.95, 1.0, 0.6), false, 2.0)
		BoardLogic.Blocker.CRATE:
			draw_rect(rect.grow(-5), Color("8a5a2b"))
			draw_rect(rect.grow(-5), Color("5e3a17"), false, 3.0)
			draw_line(rect.position + Vector2(6, 6), rect.end - Vector2(6, 6), Color("5e3a17"), 3.0)
			draw_line(Vector2(rect.end.x - 6, rect.position.y + 6), Vector2(rect.position.x + 6, rect.end.y - 6), Color("5e3a17"), 3.0)
			_draw_hp(rect, c)
		BoardLogic.Blocker.STONE:
			draw_rect(rect.grow(-3), Color("5d5a6e"))
			draw_rect(rect.grow(-3), Color("3a3847"), false, 3.0)
			draw_circle(rect.get_center(), cell_size * 0.18, Color("46445a"))
		BoardLogic.Blocker.HONEY:
			draw_rect(rect.grow(-3), Color(1.0, 0.75, 0.2, 0.45))
			draw_rect(rect.grow(-3), Color(1.0, 0.85, 0.3, 0.8), false, 2.0)
		BoardLogic.Blocker.BUBBLE:
			draw_arc(rect.get_center(), cell_size * 0.4, 0, TAU, 28, Color(0.6, 0.9, 1.0, 0.85), 4.0, true)
			draw_circle(rect.get_center(), cell_size * 0.34, Color(0.6, 0.9, 1.0, 0.10))
		BoardLogic.Blocker.LOCKED:
			draw_rect(rect.grow(-3), Color(0.2, 0.2, 0.28, 0.5))
			draw_arc(rect.get_center() + Vector2(0, -6), 10, 0, TAU, 20, Palette.GOLD, 3.0, true)
		BoardLogic.Blocker.CHOCOLATE:
			draw_rect(rect.grow(-3), Color("4a2a17"))
			draw_rect(rect.grow(-3), Color("2c170b"), false, 2.0)
			for i in 2:
				for j in 2:
					draw_circle(rect.position + Vector2(18 + i * 30, 18 + j * 30), 5, Color("6a3d22"))

func _draw_hp(rect: Rect2, c: BoardLogic.Cell) -> void:
	if c.hp <= 0:
		return
	var dots := c.hp
	for i in dots:
		draw_circle(rect.position + Vector2(12 + i * 14, 12), 4, Palette.GOLD)
