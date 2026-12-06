extends Node
## UI smoke test: instantiate every screen and run one frame to catch runtime errors.

const SCREENS := [
	"main_menu", "world_map", "mode_select", "game",
	"result", "shop", "settings", "daily", "achievements"
]

func _ready() -> void:
	var failures := 0
	GameState.last_result = {"won": true, "level_id": 1, "mode": "classic", "score": 2500, "stars": 2, "coins": 60, "endless": false}
	for name in SCREENS:
		var path := "res://scripts/ui/%s.gd" % name
		if not ResourceLoader.exists(path):
			print("  MISSING: ", name)
			failures += 1
			continue
		var script = load(path)
		var scr: Control = script.new()
		add_child(scr)
		await get_tree().process_frame
		await get_tree().process_frame
		print("  ok: ", name)
		scr.queue_free()
		await get_tree().process_frame
	print("UI_SMOKE_DONE failures=%d screens=%d" % [failures, SCREENS.size()])
	get_tree().quit(1 if failures > 0 else 0)
