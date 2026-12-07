extends Control
## Animated splash screen.

func _ready() -> void:
	add_child(UIKit.bright_bg(0))
	UIKit.bokeh(self, 14)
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
	var title := UIKit.ink_label("JellyBurst", 84, Palette.INK)
	title.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.85))
	title.add_theme_constant_override("outline_size", 16)
	v.add_child(title)
	v.add_child(UIKit.ink_label("Match • Blast • Pop!", 28, Palette.INK_SOFT))
	v.add_child(UIKit.spacer(36))
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(380, 16)
	bar.max_value = 1.0
	bar.value = 0.0
	bar.show_percentage = false
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 1, 1, 0.55)
	bg.set_corner_radius_all(8)
	var fg := StyleBoxFlat.new()
	fg.bg_color = Palette.ACCENT
	fg.set_corner_radius_all(8)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	v.add_child(bar)
	var t := create_tween()
	t.tween_property(bar, "value", 1.0, 1.1)
	await t.finished
	await get_tree().create_timer(0.15).timeout
	Router.goto("menu")
