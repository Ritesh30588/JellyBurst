extends Control
## Settings: sound, music, reset progress.

var confirm_reset := false
var reset_btn: Button

func _ready() -> void:
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 22)
	bar.size = Vector2(688, 72)
	add_child(bar)
	bar.add_child(UIKit.small_button("< BACK", 22, Palette.PANEL_LIGHT, _back))
	var title := UIKit.label("SETTINGS", 30, Palette.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 50)
	margin.add_theme_constant_override("margin_right", 50)
	margin.add_theme_constant_override("margin_top", 150)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	var v := UIKit.vbox(16)
	margin.add_child(v)

	v.add_child(_toggle_row("Sound Effects", "sound", SaveManager.setting("sound", true)))
	v.add_child(_toggle_row("Music", "music", SaveManager.setting("music", true)))
	v.add_child(UIKit.spacer(20))
	reset_btn = UIKit.button("RESET PROGRESS", 26, Palette.DANGER, _on_reset)
	v.add_child(reset_btn)
	v.add_child(UIKit.spacer(10))
	v.add_child(UIKit.label("JellyBurst: Match Adventure", 22, Palette.MUTED))
	v.add_child(UIKit.label("Match • Blast • Conquer!", 18, Palette.MUTED))
	v.add_child(UIKit.label("v1.0.0  •  JellyBurst Studios", 18, Palette.MUTED))

func _toggle_row(title: String, key: String, value: bool) -> Control:
	var p := UIKit.panel(Palette.PANEL)
	var h := UIKit.hbox(10)
	p.add_child(h)
	var l := UIKit.label(title, 26, Palette.TEXT, HORIZONTAL_ALIGNMENT_LEFT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var cb := CheckButton.new()
	cb.button_pressed = value
	cb.toggled.connect(_on_toggle.bind(key))
	h.add_child(cb)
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
