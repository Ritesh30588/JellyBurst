extends Control
## Daily reward screen.

var info_label: Label
var claim_btn: Button

func _ready() -> void:
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 22)
	bar.size = Vector2(688, 72)
	add_child(bar)
	bar.add_child(UIKit.small_button("< BACK", 22, Palette.PANEL_LIGHT, _back))
	var title := UIKit.label("DAILY REWARD", 30, Palette.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)

	var panel := UIKit.panel(Palette.PANEL)
	panel.position = Vector2(60, 300)
	panel.size = Vector2(600, 560)
	panel.add_theme_stylebox_override("panel", UIKit.style_box(Palette.PANEL, 30, Palette.GOLD, 3))
	add_child(panel)
	var v := UIKit.vbox(16)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30
	v.offset_right = -30
	v.offset_top = 40
	v.offset_bottom = -40
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)
	v.add_child(UIKit.label("WELCOME BACK!", 40, Palette.GOLD))
	v.add_child(UIKit.label("DAY %d STREAK" % maxi(1, int(SaveManager.data.get("daily", {}).get("streak", 0))), 28, Palette.TEXT))
	info_label = UIKit.label("", 24, Palette.MUTED)
	v.add_child(info_label)
	claim_btn = UIKit.button("CLAIM REWARD", 30, Palette.GREEN, _claim)
	v.add_child(claim_btn)
	_refresh()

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
	_refresh()

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
