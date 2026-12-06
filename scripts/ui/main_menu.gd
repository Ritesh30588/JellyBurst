extends Control
## Main menu.

func _ready() -> void:
	SaveManager.refresh_lives()
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	_build_top_bar()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 150)
	margin.add_theme_constant_override("margin_bottom", 40)
	add_child(margin)
	var v := UIKit.vbox(16)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(v)
	v.add_child(UIKit.title("SugarSprout", 84))
	v.add_child(UIKit.label("Match Adventure", 30, Palette.MUTED))
	v.add_child(UIKit.spacer(26))
	v.add_child(UIKit.button("PLAY", 34, Palette.ACCENT, _on_play))
	var daily_text := "DAILY CHALLENGE"
	if SaveManager.can_claim_daily():
		daily_text = "DAILY REWARD READY!"
	v.add_child(UIKit.button(daily_text, 27, Palette.GREEN, _on_daily))
	v.add_child(UIKit.button("SHOP", 27, Palette.PANEL_LIGHT, _on_shop))
	v.add_child(UIKit.button("ACHIEVEMENTS", 27, Palette.PANEL_LIGHT, _on_achievements))
	v.add_child(UIKit.button("SETTINGS", 27, Palette.PANEL_LIGHT, _on_settings))
	v.add_child(UIKit.spacer(18))
	v.add_child(UIKit.label("v1.0.0  •  Original Match-3 Adventure", 18, Palette.MUTED))

func _build_top_bar() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(20, 26)
	bar.size = Vector2(680, 70)
	add_child(bar)
	var coins := UIKit.panel(Palette.PANEL)
	coins.add_child(UIKit.label("COINS  %d" % int(SaveManager.data.get("coins", 0)), 24, Palette.GOLD))
	bar.add_child(coins)
	var lives := UIKit.panel(Palette.PANEL)
	lives.add_child(UIKit.label("LIVES  %d/%d" % [int(SaveManager.data.get("lives", 0)), int(SaveManager.data.get("max_lives", 5))], 24, Palette.TEXT))
	bar.add_child(lives)
	var stars := UIKit.panel(Palette.PANEL)
	stars.add_child(UIKit.label("STARS  %d" % SaveManager.total_stars(), 24, Palette.GOLD))
	bar.add_child(stars)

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
