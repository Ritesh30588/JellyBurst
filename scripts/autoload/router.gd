extends Node
## Screen router. Screens are Control scripts built programmatically.

const SCREENS := {
	"splash": "res://scripts/ui/splash.gd",
	"menu": "res://scripts/ui/main_menu.gd",
	"map": "res://scripts/ui/world_map.gd",
	"modes": "res://scripts/ui/mode_select.gd",
	"game": "res://scripts/ui/game.gd",
	"result": "res://scripts/ui/result.gd",
	"shop": "res://scripts/ui/shop.gd",
	"settings": "res://scripts/ui/settings.gd",
	"daily": "res://scripts/ui/daily.gd",
	"achievements": "res://scripts/ui/achievements.gd"
}

var holder: Control
var current: Control
var params: Dictionary = {}

func set_holder(h: Control) -> void:
	holder = h

func goto(screen: String, p: Dictionary = {}) -> void:
	params = p
	if current != null and is_instance_valid(current):
		current.queue_free()
	current = null
	if holder == null:
		push_error("Router holder not set")
		return
	var path: String = SCREENS.get(screen, "")
	if path == "":
		push_error("Unknown screen: " + screen)
		return
	if not ResourceLoader.exists(path):
		push_error("Missing screen script: " + path)
		return
	var script = load(path)
	var scr: Control = script.new()
	scr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.add_child(scr)
	current = scr
	# Soft fade-in so screens never hard-cut.
	scr.modulate.a = 0.0
	var tw := scr.create_tween()
	tw.tween_property(scr, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func back() -> void:
	if current != null and current.has_method("on_back"):
		current.on_back()
	else:
		goto("menu")
