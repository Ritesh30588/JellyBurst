extends Control
## Game mode selection — bright candy theme.

func _ready() -> void:
	add_child(UIKit.bright_bg(2))
	UIKit.bokeh(self, 12, Color("c9b8ff"))
	_build_top()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 46)
	margin.add_theme_constant_override("margin_right", 46)
	margin.add_theme_constant_override("margin_top", 116)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	var v := UIKit.vbox(16)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(v)
	v.add_child(_mode_card("CLASSIC ADVENTURE", "100 handcrafted levels, moves based", 0, "classic", Color("ff5f9e")))
	v.add_child(_mode_card("TIME CHALLENGE", "Beat the clock to finish objectives", 1, "time", Color("ff9d3d")))
	v.add_child(_mode_card("ENDLESS CHALLENGE", "Score as high as you can, no move limit", 2, "endless", Color("4d9bff")))
	v.add_child(_mode_card("DAILY CHALLENGE", "A fresh special puzzle every day", 3, "daily", Color("3ec46d")))

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(20, 30)
	bar.size = Vector2(680, 60)
	add_child(bar)
	bar.add_child(UIKit.bright_button("< BACK", 20, Color(1, 1, 1, 0.95), Palette.INK, _back))
	var t := UIKit.ink_label("CHOOSE MODE", 30, Palette.INK)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(t)
	bar.add_child(UIKit.pill("● %d" % int(SaveManager.data.get("coins", 0)), 20, Color(1, 1, 1, 0.92), Color("b07d12")))

func _mode_card(title: String, sub: String, region: int, mode: String, col: Color) -> Control:
	var p := UIKit.card_panel(Color(1, 1, 1, 0.96), 26, col)
	p.custom_minimum_size = Vector2(0, 128)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 18)
	m.add_theme_constant_override("margin_top", 14)
	m.add_theme_constant_override("margin_bottom", 14)
	p.add_child(m)
	var h := UIKit.hbox(14)
	m.add_child(h)
	var v := UIKit.vbox(2)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(UIKit.ink_label(title, 26, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT))
	v.add_child(UIKit.ink_label(sub, 17, Palette.INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	# Mini fruit badge so each mode has a face.
	var badge := Panel.new()
	badge.custom_minimum_size = Vector2(56, 56)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r, col.g, col.b, 0.16)
	sb.set_corner_radius_all(28)
	badge.add_theme_stylebox_override("panel", sb)
	h.add_child(badge)
	var fruit := CandyView.new()
	fruit.radius = 18.0
	fruit.position = Vector2(28, 28)
	fruit.set_data(region % 6, 0, 0)
	badge.add_child(fruit)
	var b := UIKit.bright_button("PLAY", 21, col, Color.WHITE, _on_mode.bind(mode))
	b.custom_minimum_size = Vector2(110, 58)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(b)
	return p

func _on_mode(mode: String) -> void:
	AudioManager.play_sfx("click")
	if mode == "endless":
		_start_endless()
		return
	if mode == "daily":
		var day := int(Time.get_unix_time_from_system() / 86400)
		var id := (day % LevelDB.count()) + 1
		GameState.start_level(id, "daily")
		_launch()
		return
	GameState.mode = mode
	Router.goto("map")

func _start_endless() -> void:
	GameState.start_level(1, "endless")
	_launch()

func _launch() -> void:
	if int(SaveManager.data.get("lives", 0)) <= 0:
		Toast.show(self, "No lives left — visit the Shop")
		return
	SaveManager.spend_life()
	Router.goto("game")

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")

class Toast:
	static func show(parent: Node, msg: String) -> void:
		var chip := UIKit.bright_panel(Color("fff0f2"), 20, Palette.DANGER)
		var l := UIKit.ink_label(msg, 22, Palette.DANGER)
		chip.add_child(l)
		chip.position = Vector2(60, 1090)
		chip.size = Vector2(600, 58)
		parent.add_child(chip)
		var t := parent.create_tween()
		t.tween_property(chip, "modulate", Color(1, 1, 1, 0), 1.2).set_delay(1.0)
