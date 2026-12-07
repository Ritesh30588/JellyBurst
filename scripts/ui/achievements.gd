extends Control
## Achievements overview — bright candy theme.

const LIST := [
	{"id": "first_blast", "title": "First Blast", "desc": "Complete your first level"},
	{"id": "ten_levels", "title": "Adventurer", "desc": "Unlock 10 levels"},
	{"id": "half_way", "title": "Halfway There", "desc": "Unlock 50 levels"},
	{"id": "century", "title": "Conqueror", "desc": "Unlock all 100 levels"},
	{"id": "star_30", "title": "Star Collector", "desc": "Earn 30 stars"},
	{"id": "star_100", "title": "Starlight", "desc": "Earn 100 stars"},
	{"id": "score_10k", "title": "Sugar Rush", "desc": "Reach a total score of 10,000"}
]

func _ready() -> void:
	add_child(UIKit.bright_bg(2))
	UIKit.bokeh(self, 12, Color("c9b8ff"))
	_build_top()
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 104)
	scroll.size = Vector2(688, 1146)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := UIKit.vbox(12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	for a in LIST:
		v.add_child(_row(a))

func _build_top() -> void:
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 26)
	bar.size = Vector2(688, 60)
	add_child(bar)
	bar.add_child(UIKit.bright_button("< BACK", 19, Color(1, 1, 1, 0.95), Palette.INK, _back))
	var title := UIKit.ink_label("ACHIEVEMENTS", 27, Palette.INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	bar.add_child(UIKit.pill("★ %d" % SaveManager.total_stars(), 19, Color(1, 1, 1, 0.92), Color("b07d12")))

func _unlocked(id: String) -> bool:
	var unlocked_level: int = int(SaveManager.data.get("unlocked_level", 1))
	match id:
		"first_blast":
			return unlocked_level >= 2
		"ten_levels":
			return unlocked_level >= 10
		"half_way":
			return unlocked_level >= 50
		"century":
			return unlocked_level >= 100
		"star_30":
			return SaveManager.total_stars() >= 30
		"star_100":
			return SaveManager.total_stars() >= 100
		"score_10k":
			return int(SaveManager.data.get("total_score", 0)) >= 10000
	return false

func _row(a: Dictionary) -> Control:
	var got := _unlocked(a["id"])
	var tint: Color = Color("3ec46d") if got else Color("c8d2e2")
	var p := UIKit.card_panel(Color(1, 1, 1, 0.96), 22, tint)
	p.custom_minimum_size = Vector2(0, 100)
	var h := UIKit.hbox(14)
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 20
	h.offset_right = -20
	h.add_child(UIKit.ink_label("★" if got else "☆", 40, Color("ffb02e") if got else Color("c3ccdb")))
	var v := UIKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	v.add_child(UIKit.ink_label(a["title"], 24, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT))
	v.add_child(UIKit.ink_label(a["desc"], 16, Palette.INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	var tag := UIKit.pill("DONE" if got else "LOCKED", 16, Color("e6fbee") if got else Color("eef2f8"), Color("2f9c58") if got else Color("94a1b5"))
	tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(tag)
	p.add_child(h)
	return p

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
