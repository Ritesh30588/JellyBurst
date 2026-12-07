extends Node
## Plays one real swap and captures a few frames so the juice (swap arc, pop
## particles, shockwaves, floating score, combo banner) can be reviewed.
## Run windowed:
##   godot --path . res://tools/ActionShot.tscn -- --level=21

var screen: Control

func _ready() -> void:
	get_window().size = Vector2i(720, 1280)
	var lvl := 21
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="):
			lvl = int(a.get_slice("=", 1))
	GameState.start_level(lvl, "classic")
	SaveManager.data["lives"] = 5
	screen = load("res://scripts/ui/game.gd").new()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().process_frame
	for i in 12:
		await get_tree().process_frame
	await get_tree().create_timer(0.4).timeout

	await _snap("action_0")

	var moves: Array = screen.board.valid_moves()
	if moves.is_empty():
		print("ACTION_SHOT no moves")
		get_tree().quit(1)
		return
	var m: Array = moves[0]
	screen._do_swap(m[0], m[1])

	await get_tree().create_timer(0.10).timeout
	await _snap("action_1")
	await get_tree().create_timer(0.16).timeout
	await _snap("action_2")
	await get_tree().create_timer(0.20).timeout
	await _snap("action_3")
	await get_tree().create_timer(0.45).timeout
	await _snap("action_4")
	# Force a combo banner so its styling can be reviewed too.
	if screen.has_method("_show_combo"):
		screen._show_combo(4)
		await get_tree().create_timer(0.12).timeout
		await _snap("combo_banner")
	print("ACTION_SHOT_DONE frames=6")
	get_tree().quit(0)

func _snap(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var err := img.save_png("res://build/%s.png" % name)
	print("  frame %s err=%d" % [name, err])
