extends Node
## Root scene: builds a CanvasLayer holder and starts the router.

func _ready() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var holder := Control.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.size = Vector2(720, 1280)
	layer.add_child(holder)
	Router.set_holder(holder)
	AudioManager.play_music()
	Router.goto("splash")
