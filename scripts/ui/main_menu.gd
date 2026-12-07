extends Control
## Main menu — bright candy theme.

var _fruits: Array[CandyView] = []

func _ready() -> void:
	SaveManager.refresh_lives()
	add_child(UIKit.bright_bg(0))
	UIKit.bokeh(self, 16)
	_build_top_bar()
	_build_hero()
	_build_buttons()

func _build_top_bar() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(20, 28)
	bar.size = Vector2(680, 56)
	add_child(bar)
	bar.add_child(UIKit.pill("● %d" % int(SaveManager.data.get("coins", 0)), 21, Color(1, 1, 1, 0.92), Color("b07d12")))
	bar.add_child(UIKit.pill("♥ %d/%d" % [int(SaveManager.data.get("lives", 0)), int(SaveManager.data.get("max_lives", 5))], 21))
	bar.add_child(UIKit.pill("★ %d" % SaveManager.total_stars(), 21, Color(1, 1, 1, 0.92), Color("b07d12")))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	bar.add_child(UIKit.pill("v1.0.0", 17, Color(1, 1, 1, 0.55), Palette.INK_SOFT))

func _build_hero() -> void:
	var title := UIKit.ink_label("JellyBurst", 92, Palette.INK)
	title.position = Vector2(0, 150)
	title.size = Vector2(720, 120)
	title.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.85))
	title.add_theme_constant_override("outline_size", 18)
	add_child(title)
	var sub := UIKit.ink_label("Match • Blast • Pop!", 27, Palette.INK_SOFT)
	sub.position = Vector2(0, 268)
	sub.size = Vector2(720, 40)
	add_child(sub)
	# A cheerful row of fruit jellies. They gently bob so the menu feels alive.
	var y := 386.0
	var start_x := 360.0 - 5.0 * 44.0
	for i in 7:
		var v := CandyView.new()
		v.radius = 30.0
		v.position = Vector2(start_x + float(i) * 88.0, y + (14.0 if i % 2 == 0 else 0.0))
		v.set_data(i % 6, 0, 0)
		add_child(v)
		_fruits.append(v)
		var t := create_tween()
		t.set_loops()
		t.tween_property(v, "position:y", v.position.y - 10.0, 1.1 + 0.12 * float(i % 3)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		t.tween_property(v, "position:y", v.position.y, 1.1 + 0.12 * float(i % 3)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _build_buttons() -> void:
	var v := UIKit.vbox(14)
	v.position = Vector2(80, 470)
	v.size = Vector2(560, 620)
	add_child(v)
	var play := UIKit.bright_button("PLAY", 36, Palette.ACCENT, Color.WHITE, _on_play)
	play.custom_minimum_size = Vector2(0, 84)
	v.add_child(play)
	# Invite the eye with a soft breathing pulse.
	play.pivot_offset = Vector2(280, 42)
	var pulse := create_tween()
	pulse.set_loops()
	pulse.tween_property(play, "scale", Vector2(1.035, 1.035), 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse.tween_property(play, "scale", Vector2.ONE, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var daily_text := "DAILY CHALLENGE"
	if SaveManager.can_claim_daily():
		daily_text = "DAILY REWARD READY!"
	v.add_child(UIKit.bright_button(daily_text, 26, Palette.GREEN, Color.WHITE, _on_daily))
	v.add_child(UIKit.bright_button("SHOP", 26, Color(1, 1, 1, 0.95), Palette.INK, _on_shop))
	v.add_child(UIKit.bright_button("ACHIEVEMENTS", 26, Color(1, 1, 1, 0.95), Palette.INK, _on_achievements))
	v.add_child(UIKit.bright_button("SETTINGS", 26, Color(1, 1, 1, 0.95), Palette.INK, _on_settings))
	v.add_child(UIKit.spacer(10))
	var foot := UIKit.ink_label("Made with jelly, sugar and love", 17, Palette.INK_SOFT)
	v.add_child(foot)

func _on_play() -> void:
	AudioManager.play_sfx("click")
	Router.goto("modes")

func _on_daily() -> void:
	AudioManager.play_sfx("click")
	Router.goto("daily")

func _on_shop() -> void:
	AudioManager.play_sfx("click")
	Router.goto("shop")

func _on_achievements() -> void:
	AudioManager.play_sfx("click")
	Router.goto("achievements")

func _on_settings() -> void:
	AudioManager.play_sfx("click")
	Router.goto("settings")
