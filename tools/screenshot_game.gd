extends Node
## Renders one UI screen to build/board_shot.png so visuals can be reviewed.
## Run windowed (not headless):
##   godot --path . res://tools/ScreenshotGame.tscn -- --screen=game --level=21
##   godot --path . res://tools/ScreenshotGame.tscn -- --screen=main_menu

func _ready() -> void:
	get_window().size = Vector2i(720, 1280)
	var lvl := 1
	var screen_name := "game"
	var game_mode := "classic"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="):
			lvl = int(a.get_slice("=", 1))
		elif a.begins_with("--screen="):
			screen_name = a.get_slice("=", 1)
		elif a.begins_with("--mode="):
			game_mode = a.get_slice("=", 1)
	if screen_name == "game":
		GameState.start_level(lvl, game_mode)
	elif screen_name == "result":
		GameState.last_result = {
			"won": true, "level_id": lvl, "mode": game_mode,
			"score": 6840, "stars": 3, "coins": 75, "endless": false
		}
	var path := "res://scripts/ui/%s.gd" % screen_name
	var screen: Control = load(path).new()
	add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	await get_tree().process_frame
	for i in 12:
		await get_tree().process_frame
	await get_tree().create_timer(1.6 if screen_name == "result" else 0.4).timeout
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://build"))
	var out := "res://build/%s_shot.png" % screen_name
	var err: int = img.save_png(out)
	print("SHOT screen=", screen_name, " level=", lvl, " ", img.get_width(), "x", img.get_height(), " err=", err, " -> ", out)
	get_tree().quit(0 if err == OK else 1)
