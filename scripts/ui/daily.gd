extends Control
## Daily reward screen — bright candy theme.

var info_label: Label
var claim_btn: Button
var _gift: CandyView

func _ready() -> void:
	add_child(UIKit.bright_bg(4))
	UIKit.bokeh(self, 14, Color("ffc2e8"))
	_build_top()

	var panel := UIKit.card_panel(Color(1, 1, 1, 0.96), 34, Color("ffb02e"))
	panel.position = Vector2(56, 300)
	panel.size = Vector2(608, 560)
	add_child(panel)
	var v := UIKit.vbox(16)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30
	v.offset_right = -30
	v.offset_top = 36
	v.offset_bottom = -36
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)
	v.add_child(UIKit.ink_label("WELCOME BACK!", 38, Palette.INK))
	v.add_child(UIKit.ink_label("DAY %d STREAK" % maxi(1, int(SaveManager.data.get("daily", {}).get("streak", 0))), 25, Palette.INK_SOFT))

	var gift_holder := Control.new()
	gift_holder.custom_minimum_size = Vector2(0, 150)
	v.add_child(gift_holder)
	_gift = CandyView.new()
	_gift.radius = 52.0
	_gift.set_data(0, 0, 0)
	_gift.position = Vector2(274, 78)
	gift_holder.add_child(_gift)
	var bob := create_tween()
	bob.set_loops()
	bob.tween_property(_gift, "position:y", 64.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	bob.tween_property(_gift, "position:y", 78.0, 0.9).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	info_label = UIKit.ink_label("", 23, Palette.INK_SOFT)
	v.add_child(info_label)
	v.add_child(UIKit.spacer(6))
	claim_btn = UIKit.bright_button("CLAIM REWARD", 28, Palette.GREEN, Color.WHITE, _claim)
	v.add_child(claim_btn)
	_refresh()

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 26)
	bar.size = Vector2(688, 60)
	add_child(bar)
	bar.add_child(UIKit.bright_button("< BACK", 19, Color(1, 1, 1, 0.95), Palette.INK, _back))
	var title := UIKit.ink_label("DAILY REWARD", 28, Palette.INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)

func _refresh() -> void:
	if SaveManager.can_claim_daily():
		info_label.text = "Your daily reward is ready!"
		claim_btn.disabled = false
		claim_btn.text = "CLAIM REWARD"
	else:
		var secs := 86400
		var last: int = int(SaveManager.data.get("daily", {}).get("last_claim", 0))
		var now := int(Time.get_unix_time_from_system())
		secs = maxi(0, 86400 - (now - last))
		var hrs := secs / 3600
		info_label.text = "Come back in %d h %d m" % [hrs, (secs % 3600) / 60]
		claim_btn.disabled = true
		claim_btn.text = "CLAIMED TODAY"

func _claim() -> void:
	AudioManager.play_sfx("star")
	var r := SaveManager.claim_daily()
	info_label.text = "Reward: %d coins!" % int(r["coins"])
	claim_btn.disabled = true
	if _gift != null:
		var t := create_tween()
		t.tween_property(_gift, "scale", Vector2(1.3, 1.3), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(_gift, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_refresh()

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
