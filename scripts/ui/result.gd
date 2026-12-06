extends Control
## Level result: victory or defeat.

var result: Dictionary = {}

func _ready() -> void:
	result = GameState.last_result
	var won: bool = bool(result.get("won", false))
	var top := Palette.GREEN if won else Palette.DANGER
	var bg := UIKit.gradient_bg(Palette.BG_TOP, Palette.BG_BOTTOM)
	add_child(bg)
	var panel := UIKit.panel(Palette.PANEL)
	panel.position = Vector2(50, 220)
	panel.size = Vector2(620, 760)
	panel.add_theme_stylebox_override("panel", UIKit.style_box(Palette.PANEL, 30, top, 3))
	add_child(panel)
	var v := UIKit.vbox(18)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30
	v.offset_right = -30
	v.offset_top = 40
	v.offset_bottom = -40
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(v)
	v.add_child(UIKit.title("LEVEL COMPLETE!" if won else "TRY AGAIN", 46))
	var stars := int(result.get("stars", 0))
	var star_row := UIKit.hbox(10)
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		star_row.add_child(UIKit.label("★" if i < stars else "☆", 64, Palette.GOLD if i < stars else Palette.MUTED))
	v.add_child(star_row)
	v.add_child(UIKit.label("SCORE  %d" % int(result.get("score", 0)), 34, Palette.TEXT))
	if won:
		v.add_child(UIKit.label("COINS +%d" % int(result.get("coins", 0)), 30, Palette.GOLD))
	v.add_child(UIKit.spacer(20))
	if won:
		v.add_child(UIKit.button("NEXT LEVEL", 30, Palette.GREEN, _next))
	else:
		v.add_child(UIKit.button("RETRY", 30, Palette.ACCENT, _retry))
	v.add_child(UIKit.button("RETRY" if won else "RETRY", 26, Palette.PANEL_LIGHT, _retry))
	v.add_child(UIKit.button("WORLD MAP", 26, Palette.PANEL_LIGHT, _map))

func _next() -> void:
	AudioManager.play_sfx("click")
	var id: int = int(result.get("level_id", 1)) + 1
	if id > LevelDB.count() or not SaveManager.is_level_unlocked(id):
		Router.goto("map")
		return
	if int(SaveManager.data.get("lives", 0)) <= 0:
		Router.goto("shop")
		return
	SaveManager.spend_life()
	GameState.start_level(id, GameState.mode)
	Router.goto("game")

func _retry() -> void:
	AudioManager.play_sfx("click")
	if int(SaveManager.data.get("lives", 0)) <= 0:
		Router.goto("shop")
		return
	SaveManager.spend_life()
	GameState.start_level(int(result.get("level_id", 1)), GameState.mode)
	Router.goto("game")

func _map() -> void:
	AudioManager.play_sfx("click")
	Router.goto("map")
