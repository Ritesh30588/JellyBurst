extends Control
## Game mode selection.

func _ready() -> void:
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	var top := UIKit.hbox(10)
	top.position = Vector2(20, 24)
	top.size = Vector2(680, 66)
	add_child(top)
	top.add_child(UIKit.small_button("< BACK", 24, Palette.PANEL_LIGHT, _back))
	var t := UIKit.label("CHOOSE MODE", 30, Palette.GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	top.add_child(UIKit.coin_label(int(SaveManager.data.get("coins", 0))))

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 50)
	margin.add_theme_constant_override("margin_right", 50)
	margin.add_theme_constant_override("margin_top", 130)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	var v := UIKit.vbox(18)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(v)
	v.add_child(_mode_button("CLASSIC ADVENTURE", "100 handcrafted levels, moves based", 0, "classic"))
	v.add_child(_mode_button("TIME CHALLENGE", "Beat the clock to finish objectives", 1, "time"))
	v.add_child(_mode_button("ENDLESS CHALLENGE", "Score as high as you can, no move limit", 2, "endless"))
	v.add_child(_mode_button("DAILY CHALLENGE", "A fresh special puzzle every day", 3, "daily"))

func _mode_button(title: String, sub: String, region: int, mode: String) -> Control:
	var p := UIKit.panel(Palette.PANEL)
	var col: Color = Palette.region_colors(region)[0]
	p.add_theme_stylebox_override("panel", UIKit.style_box(Palette.PANEL, 24, col, 2))
	var v := UIKit.vbox(4)
	p.add_child(v)
	v.add_child(UIKit.label(title, 28, Palette.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	v.add_child(UIKit.label(sub, 19, Palette.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	var b := UIKit.button("SELECT", 22, col, _on_mode.bind(mode))
	b.custom_minimum_size = Vector2(0, 46)
	v.add_child(b)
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
		var l := UIKit.label(msg, 24, Palette.DANGER)
		l.position = Vector2(0, 1100)
		l.size = Vector2(720, 50)
		parent.add_child(l)
		var t := parent.create_tween()
		t.tween_property(l, "modulate", Color(1, 1, 1, 0), 1.6).set_delay(0.8)
