extends Node
## Input smoke test: sends real InputEventScreenTouch press/release pairs into
## the viewport and asserts the gameplay screen reacts (swap + move counter).

var screen: Control

func _ready() -> void:
	GameState.start_level(1, "classic")
	screen = load("res://scripts/ui/game.gd").new()
	add_child(screen)
	await get_tree().process_frame
	await get_tree().process_frame

	var errors := 0
	var tests := 0

	# 1) Tap-based swap: press on a, release on b (adjacent valid move).
	var moves: Array = screen.board.valid_moves()
	if moves.is_empty():
		print("  no valid moves")
		get_tree().quit(1)
		return
	var m: Array = moves[0]
	var a: Vector2i = m[0]
	var b: Vector2i = m[1]
	var before_moves: int = screen.moves_left
	_send_touch(_to_screen(a), true)
	await get_tree().process_frame
	_send_touch(_to_screen(b), false)
	tests += 1
	var ok := await _wait_idle(900)
	if ok and screen.moves_left == before_moves:
		print("  ERROR: tap-release on adjacent cells did not consume a move")
		errors += 1
	else:
		print("  tap swap ok (moves %d -> %d)" % [before_moves, screen.moves_left])

	# 2) Tap select then tap adjacent (two taps).
	if not screen.game_over:
		moves = screen.board.valid_moves()
		if not moves.is_empty():
			m = moves[0]
			a = m[0]
			b = m[1]
			before_moves = screen.moves_left
			_send_touch(_to_screen(a), true)
			_send_touch(_to_screen(a), false)
			await get_tree().process_frame
			_send_touch(_to_screen(b), true)
			_send_touch(_to_screen(b), false)
			tests += 1
			ok = await _wait_idle(900)
			if ok and screen.moves_left == before_moves:
				print("  ERROR: two-tap selection did not consume a move")
				errors += 1
			else:
				print("  two-tap swap ok (moves %d -> %d)" % [before_moves, screen.moves_left])

	print("INPUT_SMOKE_DONE tests=%d errors=%d" % [tests, errors])
	if is_instance_valid(screen):
		remove_child(screen)
		screen.free()
	await get_tree().process_frame
	get_tree().quit(1 if errors > 0 else 0)

func _send_touch(pos: Vector2, pressed: bool) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = 0
	ev.position = pos
	ev.pressed = pressed
	get_viewport().push_input(ev, true)

func _to_screen(p: Vector2i) -> Vector2:
	return screen.board_origin + screen._cell_pos(p)

func _wait_idle(max_frames: int) -> bool:
	var n := 0
	while screen.busy and n < max_frames:
		n += 1
		await get_tree().process_frame
	return not screen.busy
