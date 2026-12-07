extends Control
## World map: 5 regions x 20 levels — bright candy theme.

func _ready() -> void:
	SaveManager.refresh_lives()
	add_child(UIKit.bright_bg(0))
	UIKit.bokeh(self, 14, Color("ffffff"))
	_build_top()
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 108)
	scroll.size = Vector2(688, 1150)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var content := UIKit.vbox(18)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var unlocked := int(SaveManager.data.get("unlocked_level", 1))
	for region in 5:
		var cols: Array = Palette.region_colors(region)
		var head := UIKit.card_panel(Color(1, 1, 1, 0.94), 18, cols[0])
		head.custom_minimum_size = Vector2(0, 58)
		var h := UIKit.ink_label("  %d. %s" % [region + 1, LevelDB.region_name(region)], 25, cols[0].darkened(0.25), HORIZONTAL_ALIGNMENT_LEFT)
		h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		h.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		head.add_child(h)
		content.add_child(head)
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 12)
		grid.add_theme_constant_override("v_separation", 12)
		content.add_child(grid)
		for i in 20:
			var id := region * 20 + i + 1
			grid.add_child(_level_cell(id, unlocked, cols))

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 26)
	bar.size = Vector2(688, 60)
	add_child(bar)
	bar.add_child(UIKit.bright_button("< BACK", 19, Color(1, 1, 1, 0.95), Palette.INK, _back))
	var title := UIKit.ink_label("ADVENTURE", 28, Palette.INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	bar.add_child(UIKit.pill("● %d" % int(SaveManager.data.get("coins", 0)), 19, Color(1, 1, 1, 0.92), Color("b07d12")))
	bar.add_child(UIKit.pill("♥ %d" % int(SaveManager.data.get("lives", 0)), 19))

func _level_cell(id: int, unlocked: int, cols: Array) -> Control:
	var v := UIKit.vbox(2)
	v.custom_minimum_size = Vector2(150, 106)
	var info: Dictionary = SaveManager.level_info(id)
	var stars := int(info.get("stars", 0))
	var is_unlocked := id <= unlocked
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 74)
	b.add_theme_font_size_override("font_size", 30)
	var bg: Color = cols[0]
	if not is_unlocked:
		bg = Color("e7edf6")
	b.add_theme_color_override("font_color", Color.WHITE if is_unlocked else Color("a9b3c6"))
	b.add_theme_color_override("font_hover_color", Color.WHITE if is_unlocked else Color("a9b3c6"))
	b.add_theme_color_override("font_pressed_color", Color.WHITE if is_unlocked else Color("a9b3c6"))
	b.add_theme_color_override("font_disabled_color", Color("a9b3c6"))
	b.add_theme_stylebox_override("normal", _cell_style(bg, is_unlocked))
	b.add_theme_stylebox_override("hover", _cell_style(bg.lightened(0.08), is_unlocked))
	b.add_theme_stylebox_override("pressed", _cell_style(bg.darkened(0.12), is_unlocked))
	b.add_theme_stylebox_override("disabled", _cell_style(bg, false))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if is_unlocked:
		b.text = str(id)
		b.pressed.connect(_on_level.bind(id))
	else:
		b.text = "?"
		b.disabled = true
	v.add_child(b)
	var star_text := ""
	for i in 3:
		star_text += "★" if i < stars else "☆"
	var sl := UIKit.ink_label(star_text, 19, Color("e0a51b") if stars > 0 else Color("b9c3d4"))
	v.add_child(sl)
	return v

func _cell_style(bg: Color, lit: bool) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(20)
	sb.shadow_color = Color(0.25, 0.15, 0.35, 0.18 if lit else 0.08)
	sb.shadow_size = 7 if lit else 3
	sb.shadow_offset = Vector2(0, 4)
	if lit:
		sb.border_color = bg.lightened(0.35)
		sb.border_width_top = 3
		sb.border_width_left = 3
		sb.border_width_right = 3
		sb.border_width_bottom = 3
	return sb

func _on_level(id: int) -> void:
	AudioManager.play_sfx("click")
	if int(SaveManager.data.get("lives", 0)) <= 0:
		_show_toast("No lives left — visit the Shop")
		return
	SaveManager.spend_life()
	GameState.start_level(id, GameState.mode if GameState.mode != "daily" else "classic")
	Router.goto("game")

func _show_toast(msg: String) -> void:
	var chip := UIKit.bright_panel(Color("fff0f2"), 20, Palette.DANGER)
	chip.add_child(UIKit.ink_label(msg, 22, Palette.DANGER))
	chip.position = Vector2(60, 1090)
	chip.size = Vector2(600, 58)
	add_child(chip)
	var t := create_tween()
	t.tween_property(chip, "modulate", Color(1, 1, 1, 0), 1.2).set_delay(1.0)

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("modes")
