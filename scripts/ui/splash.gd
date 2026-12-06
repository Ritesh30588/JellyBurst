extends Control
## Animated splash screen.

func _ready() -> void:
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var v := UIKit.vbox(14)
	center.add_child(v)
	if ResourceLoader.exists("res://assets/images/icon.svg"):
		var icon := TextureRect.new()
		icon.texture = load("res://assets/images/icon.svg")
		icon.custom_minimum_size = Vector2(210, 210)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		v.add_child(icon)
	v.add_child(UIKit.title("JellyBurst", 84))
	v.add_child(UIKit.label("Match • Blast • Conquer!", 30, Palette.MUTED))
	v.add_child(UIKit.spacer(36))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(380, 16)
	bar.max_value = 1.0
	bar.value = 0.0
	bar.show_percentage = false
	v.add_child(bar)
	var t := create_tween()
	t.tween_property(bar, "value", 1.0, 1.1)
	await t.finished
	await get_tree().create_timer(0.15).timeout
	Router.goto("menu")
