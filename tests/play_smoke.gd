extends Node
## Gameplay smoke test: instantiate the real game screen and play real moves
## through it, proving cascades, gravity, scoring and turn handling run without
## runtime errors.

var screen: Control

func _ready() -> void:
	GameState.start_level(1, "classic")
	SaveManager.data["lives"] = 5
	screen = load("res://scripts/ui/game.gd").new()
	add_child(screen)
	await get_tree().process_frame
	await get_tree().process_frame

	var turns := 0
	var guard := 0
	var errors := 0
	while turns < 8 and guard < 4000:
		guard += 1
		if screen.game_over:
			break
		if screen.busy:
			await get_tree().process_frame
			continue
		var moves: Array = screen.board.valid_moves()
		if moves.is_empty():
			print("  no valid moves before turn cap")
			break
		var m: Array = moves[randi() % moves.size()]
		var a: Vector2i = m[0]
		var b: Vector2i = m[1]
		screen._do_swap(a, b)
		turns += 1
		# let the awaited cascade finish
		var wait := 0
		while screen.busy and wait < 1200:
			wait += 1
			await get_tree().process_frame
		print("  turn %d ok  score=%d  moves=%d" % [turns, screen.score, screen.moves_left])

	# Validate invariants after play
	var filled := true
	for y in screen.board.height:
		for x in screen.board.width:
			var c: BoardLogic.Cell = screen.board.grid[y][x]
			if c.color < 0 and c.blocker == BoardLogic.Blocker.NONE:
				filled = false
	if not filled:
		print("  ERROR: board has empty cells after play")
		errors += 1
	if screen.score <= 0 and turns > 0:
		print("  ERROR: score did not increase")
		errors += 1
	print("PLAY_SMOKE_DONE turns=%d errors=%d score=%d" % [turns, errors, screen.score])
	if is_instance_valid(screen):
		remove_child(screen)
		screen.free()
	await get_tree().process_frame
	get_tree().quit(1 if errors > 0 else 0)
