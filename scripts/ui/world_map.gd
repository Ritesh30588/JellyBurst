extends Control
## World map: 5 regions x 20 levels.

func _ready() -> void:
	SaveManager.refresh_lives()
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	_build_top()
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 110)
	scroll.size = Vector2(688, 1150)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var content := UIKit.vbox(20)
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(content)
	var unlocked := int(SaveManager.data.get("unlocked_level", 1))
	for region in 5:
		var cols: Array = Palette.region_colors(region)
		var head := UIKit.panel(Palette.PANEL)
		head.add_theme_stylebox_override("panel", UIKit.style_box(cols[0].darkened(0.2), 18, cols[1], 2))
		var h := UIKit.label("%d. %s" % [region + 1, LevelDB.region_name(region)], 26, Palette.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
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
	bar.position = Vector2(16, 22)
	bar.size = Vector2(688, 72)
	add_child(bar)
	bar.add_child(UIKit.small_button("< BACK", 22, Palette.PANEL_LIGHT, _back))
	var title := UIKit.label("ADVENTURE", 28, Palette.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var coins := UIKit.panel(Palette.PANEL)
	coins.add_child(UIKit.label("COINS %d" % int(SaveManager.data.get("coins", 0)), 20, Palette.GOLD))
	bar.add_child(coins)
	var lives := UIKit.panel(Palette.PANEL)
	lives.add_child(UIKit.label("LIVES %d" % int(SaveManager.data.get("lives", 0)), 20, Palette.TEXT))
	bar.add_child(lives)

func _level_cell(id: int, unlocked: int, cols: Array) -> Control:
	var v := UIKit.vbox(2)
	v.custom_minimum_size = Vector2(150, 108)
	var info: Dictionary = SaveManager.level_info(id)
	var stars := int(info.get("stars", 0))
	var is_unlocked := id <= unlocked
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 76)
	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_color_override("font_color", Palette.TEXT)
	b.add_theme_color_override("font_disabled_color", Palette.MUTED)
	var bg: Color = cols[0]
	if not is_unlocked:
		bg = Palette.PANEL
	b.add_theme_stylebox_override("normal", UIKit.style_box(bg, 18, bg.lightened(0.2), 2))
	b.add_theme_stylebox_override("hover", UIKit.style_box(bg.lightened(0.12), 18, Palette.GOLD, 2))
	b.add_theme_stylebox_override("pressed", UIKit.style_box(bg.darkened(0.15), 18, bg.darkened(0.2), 2))
	b.add_theme_stylebox_override("disabled", UIKit.style_box(bg, 18, bg.darkened(0.2), 2))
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
	var sl := UIKit.label(star_text, 20, Palette.GOLD)
	v.add_child(sl)
	return v

func _on_level(id: int) -> void:
	AudioManager.play_sfx("click")
	if int(SaveManager.data.get("lives", 0)) <= 0:
		_show_toast("No lives left — visit the Shop")
		return
	SaveManager.spend_life()
	GameState.start_level(id, GameState.mode if GameState.mode != "daily" else "classic")
	Router.goto("game")

func _show_toast(msg: String) -> void:
	var l := UIKit.label(msg, 24, Palette.DANGER)
	l.position = Vector2(0, 1180)
	l.size = Vector2(720, 50)
	add_child(l)
	var t := create_tween()
	t.tween_property(l, "modulate", Color(1, 1, 1, 0), 1.6).set_delay(0.8)

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("modes")
