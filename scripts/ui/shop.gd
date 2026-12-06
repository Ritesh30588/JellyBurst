extends Control
## Shop: buy boosters, restore lives, remove ads.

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
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	_build_top()
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 110)
	scroll.size = Vector2(688, 1140)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := UIKit.vbox(12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	for b in BOOSTERS:
		v.add_child(_booster_row(b))
	v.add_child(UIKit.spacer(8))
	v.add_child(_special_row("Restore 1 Life", "Refill one heart", 200, "life"))
	v.add_child(_special_row("Remove Ads", "Ad-free forever (cosmetic)", 999, "noads"))

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 22)
	bar.size = Vector2(688, 72)
	add_child(bar)
	bar.add_child(UIKit.small_button("< BACK", 22, Palette.PANEL_LIGHT, _back))
	var title := UIKit.label("SHOP", 30, Palette.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	coins_label = UIKit.label("COINS %d" % int(SaveManager.data.get("coins", 0)), 22, Palette.GOLD)
	bar.add_child(coins_label)

func _booster_row(b: Dictionary) -> Control:
	var p := UIKit.panel(Palette.PANEL)
	var h := UIKit.hbox(12)
	p.add_child(h)
	var v := UIKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UIKit.label(b["title"], 24, Palette.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	var owned := SaveManager.booster_count(b["id"])
	v.add_child(UIKit.label("%s  •  Owned %d" % [b["desc"], owned], 18, Palette.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	var btn := UIKit.button("%d" % int(b["price"]), 22, Palette.GREEN, _buy.bind(b["id"], int(b["price"])))
	btn.custom_minimum_size = Vector2(110, 60)
	h.add_child(btn)
	return p

func _special_row(title: String, desc: String, price: int, kind: String) -> Control:
	var p := UIKit.panel(Palette.PANEL)
	var h := UIKit.hbox(12)
	p.add_child(h)
	var v := UIKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UIKit.label(title, 24, Palette.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	v.add_child(UIKit.label(desc, 18, Palette.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	var btn := UIKit.button("%d" % price, 22, Palette.GOLD, _buy_special.bind(kind, price))
	btn.custom_minimum_size = Vector2(110, 60)
	h.add_child(btn)
	return p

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
	var l := UIKit.label(msg, 24, Palette.DANGER)
	l.position = Vector2(0, 1180)
	l.size = Vector2(720, 50)
	add_child(l)
	var t := create_tween()
	t.tween_property(l, "modulate", Color(1, 1, 1, 0), 1.6).set_delay(0.8)

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
