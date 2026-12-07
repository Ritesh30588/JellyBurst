extends Control
## Shop: buy boosters, restore lives, remove ads — bright candy theme.

const BOOSTERS := [
	{"id": "hammer", "title": "Magic Hammer", "price": 100, "desc": "Smash one candy or blocker"},
	{"id": "hand", "title": "Magic Hand", "price": 150, "desc": "Free-swap two candies"},
	{"id": "shuffle", "title": "Shuffle", "price": 120, "desc": "Reorganise the whole board"},
	{"id": "blast", "title": "Candy Blast", "price": 150, "desc": "Explode a 3x3 area"},
	{"id": "extra_moves", "title": "Extra Moves", "price": 120, "desc": "Add 5 moves to a level"},
	{"id": "color_cleaner", "title": "Colour Cleaner", "price": 180, "desc": "Remove every candy of one colour"},
	{"id": "row", "title": "Row Blaster", "price": 150, "desc": "Clear a full row"},
	{"id": "col", "title": "Column Blaster", "price": 150, "desc": "Clear a full column"},
	{"id": "rainbow", "title": "Rainbow Booster", "price": 220, "desc": "Create a rainbow power-up"}
]

var coins_label: Label

func _ready() -> void:
	add_child(UIKit.bright_bg(3))
	UIKit.bokeh(self, 12, Color("bfe9ff"))
	_build_top()
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(14, 106)
	scroll.size = Vector2(692, 1150)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := UIKit.vbox(12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	for i in BOOSTERS.size():
		v.add_child(_booster_row(BOOSTERS[i], i))
	v.add_child(UIKit.spacer(8))
	v.add_child(_special_row("Restore 1 Life", "Refill one heart", 200, "life", 0))
	v.add_child(_special_row("Remove Ads", "Ad-free forever (cosmetic)", 999, "noads", 3))

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 26)
	bar.size = Vector2(688, 60)
	add_child(bar)
	bar.add_child(UIKit.bright_button("< BACK", 19, Color(1, 1, 1, 0.95), Palette.INK, _back))
	var title := UIKit.ink_label("SHOP", 28, Palette.INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	coins_label = UIKit.pill("● %d" % int(SaveManager.data.get("coins", 0)), 20, Color(1, 1, 1, 0.92), Color("b07d12"))
	bar.add_child(coins_label)

func _row_shell(col: Color) -> Dictionary:
	var p := UIKit.card_panel(Color(1, 1, 1, 0.96), 22, Color(col.r, col.g, col.b, 0.55))
	p.custom_minimum_size = Vector2(0, 92)
	var m := MarginContainer.new()
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	m.add_theme_constant_override("margin_left", 14)
	m.add_theme_constant_override("margin_right", 14)
	m.add_theme_constant_override("margin_top", 10)
	m.add_theme_constant_override("margin_bottom", 10)
	p.add_child(m)
	var h := UIKit.hbox(12)
	m.add_child(h)
	return {"panel": p, "box": h}

func _fruit_badge(col: Color, fruit: int) -> Control:
	var badge := Panel.new()
	badge.custom_minimum_size = Vector2(62, 62)
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r, col.g, col.b, 0.16)
	sb.set_corner_radius_all(31)
	badge.add_theme_stylebox_override("panel", sb)
	var cv := CandyView.new()
	cv.radius = 20.0
	cv.position = Vector2(31, 31)
	cv.set_data(fruit % 6, 0, 0)
	badge.add_child(cv)
	return badge

func _booster_row(b: Dictionary, index: int) -> Control:
	var col: Color = Palette.candy(index % 6)
	var shell := _row_shell(col)
	var h: HBoxContainer = shell["box"]
	h.add_child(_fruit_badge(col, index))
	var v := UIKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(UIKit.ink_label(b["title"], 22, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT))
	var owned := SaveManager.booster_count(b["id"])
	v.add_child(UIKit.ink_label("%s  •  Owned %d" % [b["desc"], owned], 16, Palette.INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	var btn := UIKit.bright_button("● %d" % int(b["price"]), 19, Color("ffb02e"), Color(0.24, 0.14, 0.03), _buy.bind(b["id"], int(b["price"])))
	btn.custom_minimum_size = Vector2(104, 56)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(btn)
	return shell["panel"]

func _special_row(title: String, desc: String, price: int, kind: String, fruit: int) -> Control:
	var col: Color = Color("9d7bff") if kind == "noads" else Color("ff5f9e")
	var shell := _row_shell(col)
	var h: HBoxContainer = shell["box"]
	h.add_child(_fruit_badge(col, fruit))
	var v := UIKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(UIKit.ink_label(title, 22, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT))
	v.add_child(UIKit.ink_label(desc, 16, Palette.INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	var btn := UIKit.bright_button("● %d" % price, 19, Color("ffb02e"), Color(0.24, 0.14, 0.03), _buy_special.bind(kind, price))
	btn.custom_minimum_size = Vector2(104, 56)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(btn)
	return shell["panel"]

func _buy(id: String, price: int) -> void:
	AudioManager.play_sfx("click")
	if not SaveManager.spend_coins(price):
		_toast("Not enough coins")
		return
	SaveManager.add_booster(id, 1)
	AudioManager.play_sfx("star")
	Router.goto("shop")

func _buy_special(kind: String, price: int) -> void:
	AudioManager.play_sfx("click")
	if kind == "noads" and bool(SaveManager.data.get("ads_removed", false)):
		_toast("Ads already removed")
		return
	if not SaveManager.spend_coins(price):
		_toast("Not enough coins")
		return
	if kind == "life":
		SaveManager.add_lives(1)
	elif kind == "noads":
		SaveManager.data["ads_removed"] = true
		SaveManager.save_game()
	Router.goto("shop")

func _toast(msg: String) -> void:
	var chip := UIKit.bright_panel(Color("fff0f2"), 20, Palette.DANGER)
	chip.add_child(UIKit.ink_label(msg, 22, Palette.DANGER))
	chip.position = Vector2(60, 1090)
	chip.size = Vector2(600, 58)
	add_child(chip)
	var t := create_tween()
	t.tween_property(chip, "modulate", Color(1, 1, 1, 0), 1.2).set_delay(1.0)

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
