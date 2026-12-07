extends Control
## Settings: sound, music, reset progress — bright candy theme.

var confirm_reset := false
var reset_btn: Button

func _ready() -> void:
	add_child(UIKit.bright_bg(3))
	UIKit.bokeh(self, 12, Color("bfe9ff"))
	_build_top()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 44)
	margin.add_theme_constant_override("margin_right", 44)
	margin.add_theme_constant_override("margin_top", 140)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	var v := UIKit.vbox(16)
	margin.add_child(v)

	v.add_child(_toggle_row("Sound Effects", "sound", SaveManager.setting("sound", true)))
	v.add_child(_toggle_row("Music", "music", SaveManager.setting("music", true)))
	v.add_child(UIKit.spacer(20))
	reset_btn = UIKit.bright_button("RESET PROGRESS", 24, Palette.DANGER, Color.WHITE, _on_reset)
	v.add_child(reset_btn)
	v.add_child(UIKit.spacer(10))
	var card := UIKit.card_panel(Color(1, 1, 1, 0.9), 24)
	var cv := UIKit.vbox(4)
	cv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cv.offset_left = 18
	cv.offset_right = -18
	cv.offset_top = 14
	cv.offset_bottom = -14
	card.add_child(cv)
	cv.add_child(UIKit.ink_label("JellyBurst: Match Adventure", 22, Palette.INK))
	cv.add_child(UIKit.ink_label("Match • Blast • Conquer!", 17, Palette.INK_SOFT))
	cv.add_child(UIKit.ink_label("v1.0.0  •  JellyBurst Studios", 17, Palette.INK_SOFT))
	card.custom_minimum_size = Vector2(0, 110)
	v.add_child(card)

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 26)
	bar.size = Vector2(688, 60)
	add_child(bar)
	bar.add_child(UIKit.bright_button("< BACK", 19, Color(1, 1, 1, 0.95), Palette.INK, _back))
	var title := UIKit.ink_label("SETTINGS", 28, Palette.INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)

func _toggle_row(title: String, key: String, value: bool) -> Control:
	var p := UIKit.card_panel(Color(1, 1, 1, 0.96), 22)
	p.custom_minimum_size = Vector2(0, 92)
	var h := UIKit.hbox(10)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 22
	h.offset_right = -18
	h.add_child(UIKit.ink_label(title, 25, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(spacer)
	var cb := CheckButton.new()
	cb.button_pressed = value
	cb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cb.toggled.connect(_on_toggle.bind(key))
	h.add_child(cb)
	p.add_child(h)
	return p

func _on_toggle(pressed: bool, key: String) -> void:
	AudioManager.play_sfx("click")
	SaveManager.set_setting(key, pressed)
	if key == "music":
		AudioManager.refresh_music()

func _on_reset() -> void:
	AudioManager.play_sfx("click")
	if not confirm_reset:
		confirm_reset = true
		reset_btn.text = "TAP AGAIN TO CONFIRM"
		return
	SaveManager.reset_progress()
	confirm_reset = false
	reset_btn.text = "RESET PROGRESS"
	Router.goto("menu")

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
