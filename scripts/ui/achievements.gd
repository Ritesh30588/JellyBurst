extends Control
## Achievements overview.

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
	add_child(UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM))
	var bar := UIKit.hbox(10)
	bar.position = Vector2(16, 22)
	bar.size = Vector2(688, 72)
	add_child(bar)
	bar.add_child(UIKit.small_button("< BACK", 22, Palette.PANEL_LIGHT, _back))
	var title := UIKit.label("ACHIEVEMENTS", 28, Palette.GOLD)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2(16, 110)
	scroll.size = Vector2(688, 1140)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var v := UIKit.vbox(12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(v)
	for a in LIST:
		v.add_child(_row(a))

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
	var p := UIKit.panel(Palette.PANEL)
	p.add_theme_stylebox_override("panel", UIKit.style_box(Palette.PANEL, 22, Palette.GREEN if got else Palette.PANEL_LIGHT, 2))
	var h := UIKit.hbox(14)
	p.add_child(h)
	h.add_child(UIKit.label("*" if got else "o", 40, Palette.GOLD if got else Palette.MUTED))
	var v := UIKit.vbox(0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UIKit.label(a["title"], 26, Palette.TEXT, HORIZONTAL_ALIGNMENT_LEFT))
	v.add_child(UIKit.label(a["desc"], 18, Palette.MUTED, HORIZONTAL_ALIGNMENT_LEFT))
	h.add_child(v)
	h.add_child(UIKit.label("DONE" if got else "LOCKED", 20, Palette.GREEN if got else Palette.MUTED))
	return p

func _back() -> void:
	AudioManager.play_sfx("click")
	Router.goto("menu")
