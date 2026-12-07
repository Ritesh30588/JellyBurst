extends Control
## Interactive match-3 gameplay screen: rendering, animation, boosters, objectives.

const MARGIN := 16.0

var level: Dictionary = {}
var level_id: int = 1
var mode: String = "classic"

var board: BoardLogic
var board_view: BoardView
var candy_layer: Node2D
var fx_layer: Node2D
var world: Node2D
var dot_texture: ImageTexture

var views: Array = []
var cell_size := 78.0
var board_origin := Vector2.ZERO

var moves_left := 0
var score := 0
var chain := 0
var target_score := 0
var objectives: Array = []
var objective_labels: Array[Label] = []
var jelly_total := 0
var blocker_total := 0

var busy := false
var game_over := false
var paused := false
var selected := Vector2i(-1, -1)
var press_cell := Vector2i(-1, -1)
var active_booster := ""
var active_button: Button = null
var hand_first := Vector2i(-1, -1)
var shake_amount := 0.0
var time_left := 0.0
var endless := false
var _last_touch_ms := -10000

var score_label: Label
var moves_label: Label
var time_label: Label
var coins_label: Label
var level_label: Label
var combo_label: Label
var toast_label: Label
var obj_row: HBoxContainer
var booster_buttons: Dictionary = {}
var pause_overlay: Control
var end_button: Button
var score_bar: ProgressBar
var target_label: Label
var hud_panel: Panel
var flash_rect: ColorRect
var rush_rect: TextureRect
var shine_rect: TextureRect
var shown_score := 0
var _score_tween: Tween

func _ready() -> void:
	level_id = GameState.current_level_id
	mode = GameState.mode
	level = LevelDB.get_level(level_id)
	if level.is_empty():
		level = LevelDB.get_level(1)
		level_id = 1
	endless = mode == "endless"
	cell_size = 82.0
	var board_size := cell_size * 8.0
	board_origin = Vector2((720.0 - board_size) * 0.5, 264.0)
	dot_texture = _make_dot_texture()
	_build_background()
	_build_hud()
	_build_board()
	_build_boosters()
	_build_pause_overlay()
	# Draw the board below the HUD/booster cards so candies never spill over
	# them while falling in from above the board.
	move_child(world, hud_panel.get_index())
	# Sugar-rush glow sits above the board but below the HUD text.
	if rush_rect != null:
		move_child(rush_rect, hud_panel.get_index())
	_setup_level()
	_rebuild_views()
	_update_hud()
	AudioManager.play_music()
	_start_shine()

func _start_shine() -> void:
	if shine_rect == null:
		return
	var start := Vector2(-320, -cell_size * 2.0)
	var finish := Vector2(cell_size * 8.0 + 120.0, -cell_size * 2.0)
	var t := create_tween()
	t.set_loops()
	t.tween_interval(2.4)
	t.tween_property(shine_rect, "position", finish, 1.5).from(start).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

func _build_background() -> void:
	var region: int = int(level.get("region", 0))
	var cols := Palette.bright_region_colors(region)
	var bg := UIKit.gradient_bg(cols[0], cols[1])
	add_child(bg)
	# Soft floating bokeh for depth behind the cards.
	for i in 7:
		var dot := Panel.new()
		var s := 90.0 + float((i * 53) % 3) * 80.0
		dot.size = Vector2(s, s)
		dot.position = Vector2(float((i * 173) % 680) - s * 0.5, float((i * 271) % 1150))
		var sb := _bar_style(Color(1, 1, 1, 0.16), int(s * 0.5))
		dot.add_theme_stylebox_override("panel", sb)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dot)
	# Slow drifting sparkles for a living background.
	var amb := CPUParticles2D.new()
	amb.texture = dot_texture
	amb.amount = 18
	amb.lifetime = 7.0
	amb.preprocess = 4.0
	amb.position = Vector2(360, 700)
	amb.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	amb.emission_rect_extents = Vector2(350, 620)
	amb.direction = Vector2(0, -1)
	amb.spread = 40.0
	amb.gravity = Vector2(0, -6)
	amb.initial_velocity_min = 3.0
	amb.initial_velocity_max = 14.0
	amb.scale_amount_min = 0.5
	amb.scale_amount_max = 1.6
	amb.color = Color(1, 1, 1, 0.38)
	amb.emitting = true
	add_child(amb)

func _label(text: String, size: int, color: Color, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := UIKit.label(text, size, color, align)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	l.add_theme_constant_override("shadow_offset_x", 0)
	l.add_theme_constant_override("shadow_offset_y", 0)
	return l

func _pill(text: String, size: int, bg: Color, fg: Color) -> Label:
	var l := _label(text, size, fg, HORIZONTAL_ALIGNMENT_LEFT)
	var sb := _bar_style(bg, 10)
	sb.content_margin_left = 10
	sb.content_margin_right = 10
	sb.content_margin_top = 2
	sb.content_margin_bottom = 2
	l.add_theme_stylebox_override("normal", sb)
	return l

# ---------------------------------------------------------------------------
func _build_hud() -> void:
	var hud := Panel.new()
	hud_panel = hud
	hud.position = Vector2(MARGIN, 10)
	hud.size = Vector2(720 - MARGIN * 2, 238)
	var card := UIKit.style_box(Palette.CARD, 26, Color(1, 1, 1, 0.9), 3)
	card.shadow_color = Color(0.16, 0.10, 0.30, 0.30)
	card.shadow_size = 14
	card.shadow_offset = Vector2(0, 6)
	hud.add_theme_stylebox_override("panel", card)
	add_child(hud)
	var v := UIKit.vbox(6)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 16
	v.offset_right = -16
	v.offset_top = 10
	v.offset_bottom = -10
	hud.add_child(v)
	# Row 1 - pause, level, coins
	var r1 := UIKit.hbox(10)
	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.custom_minimum_size = Vector2(54, 42)
	pause_btn.add_theme_font_size_override("font_size", 20)
	pause_btn.add_theme_color_override("font_color", Palette.INK)
	pause_btn.add_theme_color_override("font_hover_color", Palette.INK)
	pause_btn.add_theme_color_override("font_pressed_color", Palette.INK)
	pause_btn.add_theme_stylebox_override("normal", UIKit.style_box(Color("e9f1ff"), 14, Color("d3e3fb"), 2))
	pause_btn.add_theme_stylebox_override("hover", UIKit.style_box(Color("dcebff"), 14, Palette.GOLD, 2))
	pause_btn.add_theme_stylebox_override("pressed", UIKit.style_box(Color("cadffb"), 14, Color("b8cff0"), 2))
	pause_btn.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	pause_btn.pressed.connect(_on_pause)
	r1.add_child(pause_btn)
	level_label = _label("LEVEL 1", 22, Palette.INK_SOFT, HORIZONTAL_ALIGNMENT_LEFT)
	level_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r1.add_child(level_label)
	coins_label = _label("● 150", 22, Color("b07d12"), HORIZONTAL_ALIGNMENT_RIGHT)
	coins_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	r1.add_child(coins_label)
	v.add_child(r1)
	# Score row
	var sr := UIKit.hbox(8)
	score_label = _label("0", 44, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	score_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	score_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sr.add_child(score_label)
	target_label = _label("", 19, Palette.INK_SOFT, HORIZONTAL_ALIGNMENT_RIGHT)
	target_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sr.add_child(target_label)
	v.add_child(sr)
	# Score progress towards the primary target
	score_bar = ProgressBar.new()
	score_bar.custom_minimum_size = Vector2(0, 14)
	score_bar.max_value = 1.0
	score_bar.value = 0.0
	score_bar.show_percentage = false
	score_bar.add_theme_stylebox_override("background", _bar_style(Color("e3ecf9"), 7))
	score_bar.add_theme_stylebox_override("fill", _bar_style(Color("ffb02e"), 7))
	v.add_child(score_bar)
	# Row 2 - moves and time
	var r2 := UIKit.hbox(10)
	moves_label = _pill("MOVES 20", 19, Color("eef4ff"), Palette.INK)
	moves_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r2.add_child(moves_label)
	time_label = _pill("", 19, Color("fff4dd"), Color("a06e0c"))
	time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	time_label.visible = false
	r2.add_child(time_label)
	v.add_child(r2)
	# Objectives
	obj_row = UIKit.hbox(8)
	obj_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(obj_row)
	# Combo popup
	combo_label = UIKit.label("", 52, Palette.GOLD)
	combo_label.add_theme_color_override("font_outline_color", Color(0.16, 0.09, 0.28, 0.95))
	combo_label.add_theme_constant_override("outline_size", 12)
	combo_label.position = Vector2(0, 366)
	combo_label.size = Vector2(720, 76)
	combo_label.modulate = Color(1, 1, 1, 0)
	add_child(combo_label)
	# Full-screen sugar-rush glow for big combos.
	rush_rect = TextureRect.new()
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.86, 0.35, 1))
	grad.set_color(1, Color(1, 0.5, 0.2, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = grad
	gt.width = 128
	gt.height = 128
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	rush_rect.texture = gt
	rush_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rush_rect.stretch_mode = TextureRect.STRETCH_SCALE
	rush_rect.position = Vector2.ZERO
	rush_rect.size = Vector2(720, 1280)
	rush_rect.modulate = Color(1, 1, 1, 0)
	rush_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rmat := CanvasItemMaterial.new()
	rmat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	rush_rect.material = rmat
	add_child(rush_rect)
	# Toast
	toast_label = UIKit.label("", 24, Palette.INK)
	toast_label.position = Vector2(0, 1210)
	toast_label.size = Vector2(720, 40)
	toast_label.modulate = Color(1, 1, 1, 0)
	add_child(toast_label)

func _bar_style(c: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(radius)
	return sb

func _objective_chip(kind: String) -> Label:
	var chip := PanelContainer.new()
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var sb := _bar_style(Color("f2f6ff"), 11)
	sb.set_border_width_all(2)
	sb.border_color = Color("dde7f7")
	sb.content_margin_left = 9
	sb.content_margin_right = 9
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	chip.add_theme_stylebox_override("panel", sb)
	var h := UIKit.hbox(6)
	var dot := Panel.new()
	dot.custom_minimum_size = Vector2(13, 13)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var col := Color("f0a31c")
	if kind == "jelly":
		col = Color("ff5f9e")
	elif kind == "blocker":
		col = Color("d97a2b")
	dot.add_theme_stylebox_override("panel", _bar_style(col, 7))
	h.add_child(dot)
	var lbl := _label("", 17, Palette.INK, HORIZONTAL_ALIGNMENT_LEFT)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(lbl)
	chip.add_child(h)
	obj_row.add_child(chip)
	return lbl

func _build_board() -> void:
	world = Node2D.new()
	world.position = board_origin
	add_child(world)
	board_view = BoardView.new()
	world.add_child(board_view)
	candy_layer = Node2D.new()
	world.add_child(candy_layer)
	# Diagonal light sweep that keeps the board feeling alive between moves.
	shine_rect = TextureRect.new()
	var sg := Gradient.new()
	sg.set_color(0, Color(1, 1, 1, 0.0))
	sg.set_color(1, Color(1, 1, 1, 0.0))
	sg.add_point(0.5, Color(1, 1, 1, 0.42))
	var sgt := GradientTexture2D.new()
	sgt.gradient = sg
	sgt.width = 128
	sgt.height = 4
	shine_rect.texture = sgt
	shine_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shine_rect.stretch_mode = TextureRect.STRETCH_SCALE
	shine_rect.size = Vector2(170, cell_size * 11.0)
	shine_rect.position = Vector2(-320, -cell_size * 2.0)
	shine_rect.rotation = 0.34
	shine_rect.pivot_offset = shine_rect.size * 0.5
	shine_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var smat := CanvasItemMaterial.new()
	smat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	shine_rect.material = smat
	world.add_child(shine_rect)
	fx_layer = Node2D.new()
	world.add_child(fx_layer)
	# Board-local flash overlay (specials / celebrations).
	flash_rect = ColorRect.new()
	flash_rect.size = Vector2(cell_size * 8.0, cell_size * 8.0)
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	world.add_child(flash_rect)

func _build_boosters() -> void:
	var bar := Panel.new()
	bar.position = Vector2(MARGIN, 934)
	bar.size = Vector2(720 - MARGIN * 2, 268)
	var card := UIKit.style_box(Palette.CARD, 26, Color(1, 1, 1, 0.9), 3)
	card.shadow_color = Color(0.16, 0.10, 0.30, 0.30)
	card.shadow_size = 14
	card.shadow_offset = Vector2(0, 6)
	bar.add_theme_stylebox_override("panel", card)
	add_child(bar)
	var rows := UIKit.vbox(8)
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rows.offset_left = 12
	rows.offset_right = -12
	rows.offset_top = 10
	rows.offset_bottom = -10
	bar.add_child(rows)
	var defs := [
		"hammer", "hand", "shuffle", "blast", "extra_moves",
		"color_cleaner", "row", "col", "rainbow"
	]
	var row1 := UIKit.hbox(8)
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	var row2 := UIKit.hbox(8)
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	rows.add_child(row1)
	rows.add_child(row2)
	for i in defs.size():
		var id: String = defs[i]
		var b := BoosterButton.new()
		b.kind = id
		b.custom_minimum_size = Vector2(124, 116)
		b.add_theme_stylebox_override("normal", UIKit.style_box(Color("f4f8ff"), 18, Color("dde7f7"), 2))
		b.add_theme_stylebox_override("hover", UIKit.style_box(Color("e8f2ff"), 18, Palette.GOLD, 3))
		b.add_theme_stylebox_override("pressed", UIKit.style_box(Color("d8e8ff"), 18, Color("b9cee8"), 2))
		b.add_theme_stylebox_override("disabled", UIKit.style_box(Color("f0f1f5"), 18, Color("e4e6ee"), 2))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		b.pressed.connect(_on_booster_pressed.bind(id))
		(row1 if i < 5 else row2).add_child(b)
		booster_buttons[id] = b
		_update_booster_button(id)
	# End button (endless only) sits beside the second booster row.
	end_button = UIKit.button("FINISH", 18, Palette.GREEN, _on_finish_endless)
	end_button.custom_minimum_size = Vector2(124, 116)
	end_button.visible = false
	row2.add_child(end_button)

func _build_pause_overlay() -> void:
	pause_overlay = Control.new()
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.visible = false
	pause_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(pause_overlay)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(dim)
	var panel := UIKit.panel(Palette.PANEL)
	panel.position = Vector2(90, 420)
	panel.size = Vector2(540, 420)
	pause_overlay.add_child(panel)
	var v := UIKit.vbox(16)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 30
	v.offset_right = -30
	v.offset_top = 30
	v.offset_bottom = -30
	panel.add_child(v)
	v.add_child(UIKit.label("Paused", 44, Palette.GOLD))
	v.add_child(UIKit.button("Resume", 28, Palette.GREEN, _on_resume))
	v.add_child(UIKit.button("Restart", 28, Palette.ACCENT, _on_restart))
	v.add_child(UIKit.button("Quit to Map", 28, Palette.PANEL_LIGHT, _on_quit))

# ---------------------------------------------------------------------------
func _setup_level() -> void:
	var colors: int = int(level.get("colors", 6))
	var seed_value := level_id * 97 + 7
	board = BoardLogic.new(8, 8, colors, seed_value)
	board.generate()
	_apply_blockers()
	board.gravity()
	board.refill()
	board.resolve_board()
	var guard := 0
	while not board.has_valid_move() and guard < 40:
		board.shuffle()
		guard += 1
	objectives = level.get("objectives", [{"type": "score", "target": 2000}]).duplicate(true)
	for o in objectives:
		if o["type"] == "score":
			target_score = int(o["target"])
	moves_left = int(level.get("moves", 20))
	if endless:
		moves_left = 9999
		target_score = 0
		objectives = [{"type": "score", "target": 999999999}]
	if mode == "time":
		time_left = float(level.get("time", 0))
		if time_left <= 0.0:
			time_left = 120.0
	jelly_total = _count_blockers([BoardLogic.Blocker.JELLY])
	blocker_total = _count_blockers([BoardLogic.Blocker.CRATE, BoardLogic.Blocker.STONE, BoardLogic.Blocker.CHOCOLATE])
	# Clamp obstacle objectives to what actually exists after the board settles.
	for o in objectives:
		if o["type"] == "jelly":
			o["target"] = mini(int(o["target"]), jelly_total)
		elif o["type"] == "blocker":
			o["target"] = mini(int(o["target"]), blocker_total)
	score = 0
	chain = 0
	selected = Vector2i(-1, -1)
	# Objective chips
	for child in obj_row.get_children():
		child.queue_free()
	objective_labels.clear()
	for o in objectives:
		objective_labels.append(_objective_chip(str(o["type"])))
	level_label.text = "LEVEL %d" % level_id
	if endless:
		level_label.text = "ENDLESS"
		end_button.visible = true

func _apply_blockers() -> void:
	for b in level.get("blockers", []):
		var t: String = b.get("type", "")
		var hp: int = int(b.get("hp", 1))
		for cell in b.get("cells", []):
			var p := Vector2i(int(cell[0]), int(cell[1]))
			if not board.in_bounds(p):
				continue
			var c := board.get_cell(p)
			match t:
				"jelly":
					c.blocker = BoardLogic.Blocker.JELLY
					c.hp = hp
				"ice":
					c.blocker = BoardLogic.Blocker.ICE
					c.hp = hp
				"crate":
					c.blocker = BoardLogic.Blocker.CRATE
					c.hp = maxi(2, hp)
					c.color = -1
				"stone":
					c.blocker = BoardLogic.Blocker.STONE
					c.hp = hp
					c.color = -1
				"honey":
					c.blocker = BoardLogic.Blocker.HONEY
					c.hp = hp
				"bubble":
					c.blocker = BoardLogic.Blocker.BUBBLE
					c.hp = hp
				"chocolate":
					c.blocker = BoardLogic.Blocker.CHOCOLATE
					c.hp = hp
					c.color = -1

func _count_blockers(types: Array) -> int:
	var n := 0
	for y in board.height:
		for x in board.width:
			if types.has(board.grid[y][x].blocker):
				n += 1
	return n

func _rebuild_views() -> void:
	for y in board.height:
		for x in board.width:
			if views.size() > y and views[y].size() > x and views[y][x] != null:
				views[y][x].queue_free()
	views.clear()
	for y in board.height:
		var row: Array = []
		for x in board.width:
			row.append(null)
		views.append(row)
	candy_layer.position = Vector2.ZERO
	for y in board.height:
		for x in board.width:
			var c: BoardLogic.Cell = board.grid[y][x]
			if c.color >= 0:
				views[y][x] = _make_candy_view(c, Vector2(x + 0.5, y + 0.5) * cell_size)
	board_view.set_board(board, cell_size)
	board_view.queue_redraw()

func _make_candy_view(c: BoardLogic.Cell, at: Vector2) -> CandyView:
	var v := CandyView.new()
	v.radius = cell_size * 0.43
	v.position = at
	v.set_data(c.color, c.special, c.blocker)
	candy_layer.add_child(v)
	return v

func _cell_pos(p: Vector2i) -> Vector2:
	return Vector2(p.x + 0.5, p.y + 0.5) * cell_size

# ---------------------------------------------------------------------------
func _process(delta: float) -> void:
	if game_over:
		return
	if not paused and mode == "time":
		time_left -= delta
		if time_left < 0.0:
			time_left = 0.0
		if time_label != null:
			time_label.text = "TIME %d" % int(ceil(time_left))
		if time_left <= 0.0:
			_finish(false)
			return
	if shake_amount > 0.0:
		shake_amount = maxf(0.0, shake_amount - delta * 45.0)
		world.position = board_origin + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * shake_amount
	else:
		world.position = board_origin

# ---------------------------------------------------------------------------
# Input
# ---------------------------------------------------------------------------
func _input(event: InputEvent) -> void:
	if game_over or paused or (pause_overlay != null and pause_overlay.visible):
		press_cell = Vector2i(-1, -1)
		return
	if busy:
		return
	var pressed := false
	var pos := Vector2.ZERO
	if event is InputEventScreenTouch:
		_last_touch_ms = Time.get_ticks_msec()
		pressed = event.pressed
		pos = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		# Android also emits an emulated mouse event for every touch; ignore those.
		if Time.get_ticks_msec() - _last_touch_ms < 500:
			return
		pressed = event.pressed
		pos = event.position
	else:
		return
	if not _board_rect().has_point(pos):
		if pressed:
			press_cell = Vector2i(-1, -1)
		elif press_cell.x >= 0:
			press_cell = Vector2i(-1, -1)
		return
	var cell := _pos_to_cell(pos)
	if pressed:
		press_cell = cell
		get_viewport().set_input_as_handled()
		return
	# release
	if press_cell.x < 0:
		return
	if cell.x < 0:
		press_cell = Vector2i(-1, -1)
		return
	get_viewport().set_input_as_handled()
	var start := press_cell
	press_cell = Vector2i(-1, -1)
	if active_booster != "":
		_on_board_tap(start)
		return
	if start == cell:
		_on_board_tap(start)
	elif board.are_adjacent(start, cell):
		_do_swap(start, cell)
	else:
		_on_board_tap(cell)

func _board_rect() -> Rect2:
	return Rect2(board_origin, Vector2(cell_size, cell_size) * Vector2(board.width, board.height))

func _pos_to_cell(pos: Vector2) -> Vector2i:
	var local := pos - board_origin
	if local.x < 0 or local.y < 0:
		return Vector2i(-1, -1)
	var x := int(local.x / cell_size)
	var y := int(local.y / cell_size)
	if x < 0 or x >= board.width or y < 0 or y >= board.height:
		return Vector2i(-1, -1)
	return Vector2i(x, y)

func _on_board_tap(cell: Vector2i) -> void:
	if cell.x < 0:
		return
	if active_booster == "hand":
		if hand_first == Vector2i(-1, -1):
			hand_first = cell
			_highlight_cell(cell, true)
			_toast("Tap an adjacent candy")
		else:
			_highlight_cell(hand_first, false)
			if board.are_adjacent(hand_first, cell):
				var a := hand_first
				hand_first = Vector2i(-1, -1)
				_do_force_swap(a, cell)
			else:
				hand_first = cell
				_highlight_cell(cell, true)
		return
	if active_booster != "":
		_apply_booster_at(cell)
		return
	# Normal tap-to-select
	if selected.x >= 0:
		_highlight_cell(selected, false)
	if selected == cell:
		selected = Vector2i(-1, -1)
		return
	if selected.x >= 0 and board.are_adjacent(selected, cell):
		var a := selected
		selected = Vector2i(-1, -1)
		_do_swap(a, cell)
		return
	selected = cell
	_highlight_cell(cell, true)

# ---------------------------------------------------------------------------
# Swapping & cascades
# ---------------------------------------------------------------------------
func _do_swap(a: Vector2i, b: Vector2i) -> void:
	if busy or game_over:
		return
	if not board.can_swap(a, b):
		_toast("That candy can't move")
		return
	busy = true
	_clear_selection()
	await _animate_swap(a, b, 0.14)
	var res := board.try_swap(a, b)
	if not res["ok"]:
		await _animate_swap(a, b, 0.12)
		busy = false
		return
	AudioManager.play_sfx("swap")
	_haptic(10)
	moves_left -= 1
	_update_hud()
	await _resolve_all(b)
	_after_turn()
	busy = false

func _do_force_swap(a: Vector2i, b: Vector2i) -> void:
	if busy or game_over:
		return
	if not board.can_swap(a, b):
		return
	if not SaveManager.use_booster("hand"):
		_toast("No hand boosters")
		_clear_active_booster()
		return
	busy = true
	_clear_active_booster()
	await _animate_swap(a, b, 0.14)
	board.swap_cells(a, b)
	await _resolve_all(a)
	_after_turn()
	busy = false

func _animate_swap(a: Vector2i, b: Vector2i, dur: float) -> void:
	var va: CandyView = views[a.y][a.x]
	var vb: CandyView = views[b.y][b.x]
	views[a.y][a.x] = vb
	views[b.y][b.x] = va
	var pa := _cell_pos(a)
	var pb := _cell_pos(b)
	var t := create_tween()
	t.set_parallel(true)
	if va != null:
		_arc_move(t, va, pa, pb, -cell_size * 0.22, dur)
		_pulse_scale(va, dur)
		t.tween_property(va, "rotation", 0.12, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if vb != null:
		_arc_move(t, vb, pb, pa, cell_size * 0.18, dur)
		_pulse_scale(vb, dur)
		t.tween_property(vb, "rotation", -0.12, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t.finished
	if va != null and is_instance_valid(va):
		va.rotation = 0.0
	if vb != null and is_instance_valid(vb):
		vb.rotation = 0.0

func _arc_move(t: Tween, node: Node2D, from: Vector2, to: Vector2, lift: float, dur: float) -> void:
	var mid := (from + to) * 0.5 + Vector2(0, lift)
	var move := func(u: float) -> void:
		if is_instance_valid(node):
			node.position = from.lerp(mid, u).lerp(mid.lerp(to, u), u)
	t.tween_method(move, 0.0, 1.0, dur)

func _pulse_scale(node: Node2D, dur: float) -> void:
	var ts := create_tween()
	ts.tween_property(node, "scale", Vector2(1.14, 1.14), dur * 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	ts.tween_property(node, "scale", Vector2.ONE, dur * 0.55).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _resolve_all(origin: Vector2i) -> void:
	chain = 0
	var guard := 0
	while guard < 80:
		guard += 1
		chain += 1
		board.chain_count = chain
		var step := board.prepare_step(origin)
		if not step["matched"]:
			break
		var gained := int(step["score"])
		score += gained
		_update_hud()
		var cleared: Array = step["cleared"]
		var special_hit := false
		for p in cleared:
			var cc: BoardLogic.Cell = board.grid[p.y][p.x]
			if cc.special != 0:
				special_hit = true
				break
		if chain >= 2:
			_show_combo(chain)
			AudioManager.play_sfx("combo")
		if special_hit:
			AudioManager.play_sfx("explosion")
			_screen_flash(Palette.GOLD, 0.22)
			_sugar_rush(Palette.GOLD)
			shake_amount = minf(18.0, shake_amount + 7.0)
			_haptic(45)
		await _animate_clear(cleared, gained)
		var dict: Dictionary = {}
		for p in cleared:
			dict[p] = true
		board.apply_clear(dict)
		for sp in step["spawns"]:
			var c := board.get_cell(sp["cell"])
			c.special = int(sp["special"])
			var vv = views[sp["cell"].y][sp["cell"].x]
			if vv != null:
				vv.set_data(c.color, c.special, c.blocker)
				_special_spawn_fx(vv)
		var fall := board.gravity()
		var new_cells := board.refill()
		await _animate_fall(fall, new_cells)
		board_view.queue_redraw()
		origin = Vector2i(-1, -1)
	board.chain_count = 0

func _animate_clear(cells: Array, gained: int = 0) -> void:
	if cells.is_empty():
		return
	var center := Vector2.ZERO
	var count := 0
	var dominant: Color = Palette.GOLD
	var ring_budget := 10
	for p in cells:
		var v = views[p.y][p.x]
		var c: BoardLogic.Cell = board.grid[p.y][p.x]
		var col: Color = Palette.candy(c.color) if c.color >= 0 else Palette.GOLD
		center += _cell_pos(p)
		count += 1
		if count == 1:
			dominant = col
		if v == null:
			continue
		var delay := float((p.x + p.y) % 4) * 0.012
		var tw := create_tween()
		tw.tween_interval(delay)
		tw.tween_property(v, "scale", Vector2(1.30, 1.30), 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(v, "modulate", Color(2.0, 2.0, 2.0, 1.0), 0.07)
		tw.parallel().tween_property(v, "rotation", randf_range(-0.4, 0.4), 0.07)
		tw.tween_property(v, "scale", Vector2(0.0, 0.0), 0.13).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(v, "modulate", Color(2.0, 2.0, 2.0, 0.0), 0.13)
		_spawn_burst(_cell_pos(p), col, 14 if cells.size() <= 8 else 7)
		if ring_budget > 0:
			_spawn_ring(_cell_pos(p), col, cell_size * 0.55, 0.30)
			ring_budget -= 1
	if count > 0:
		center /= float(count)
		if gained > 0:
			_float_text(center, "+%d" % gained, Palette.GOLD, 32 + (10 if cells.size() >= 5 else 0))
		if cells.size() >= 4:
			_spawn_ring(center, dominant, cell_size * 1.15, 0.42)
		if cells.size() >= 5:
			_spawn_burst(center, dominant, 24)
			shake_amount = minf(20.0, shake_amount + 6.0)
			_haptic(22)
	AudioManager.play_sfx("match")
	shake_amount = minf(14.0, shake_amount + clampf(float(cells.size()) * 0.7, 1.5, 5.0))
	if cells.size() < 5:
		_haptic(8)
	await get_tree().create_timer(0.17).timeout
	for p in cells:
		var ref = views[p.y][p.x]
		if ref != null and is_instance_valid(ref):
			ref.queue_free()
		views[p.y][p.x] = null

func _animate_fall(fall: Array, new_cells: Array) -> void:
	# Build a cell -> view reference map from current positions
	var refs: Dictionary = {}
	for y in board.height:
		for x in board.width:
			if views[y][x] != null:
				refs[Vector2i(x, y)] = views[y][x]
	for y in board.height:
		for x in board.width:
			views[y][x] = null
	for m in fall:
		var frm: Vector2i = m["from"]
		var to: Vector2i = m["to"]
		if refs.has(frm):
			refs[to] = refs[frm]
			refs.erase(frm)
	var t := create_tween()
	t.set_parallel(true)
	var any := false
	for cell in refs.keys():
		var v = refs[cell]
		views[cell.y][cell.x] = v
		t.tween_property(v, "position", _cell_pos(cell), 0.26).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		any = true
	var idx := 0
	for p in new_cells:
		var c: BoardLogic.Cell = board.grid[p.y][p.x]
		if c.color < 0:
			continue
		var v2 := _make_candy_view(c, _cell_pos(p) - Vector2(randf_range(-6, 6), cell_size * (3.2 + float(idx % 3))))
		v2.scale = Vector2(0.86, 1.14)
		views[p.y][p.x] = v2
		t.tween_property(v2, "position", _cell_pos(p), 0.34).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT).set_delay(float(idx % 4) * 0.02)
		t.tween_property(v2, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		any = true
		idx += 1
	if any:
		await t.finished

# ---------------------------------------------------------------------------
# Boosters
# ---------------------------------------------------------------------------
func _on_booster_pressed(id: String) -> void:
	if busy or game_over:
		return
	if SaveManager.booster_count(id) <= 0:
		_toast("No %s left — buy more in Shop" % id.replace("_", " "))
		return
	if id == "extra_moves":
		if SaveManager.use_booster("extra_moves"):
			moves_left += 5
			AudioManager.play_sfx("star")
			_update_hud()
			_update_booster_button(id)
			_toast("+5 moves!")
		return
	if id == "shuffle":
		if SaveManager.use_booster("shuffle"):
			AudioManager.play_sfx("click")
			_do_shuffle(id)
		return
	if id == "hand":
		_set_active_booster(id)
		return
	_set_active_booster(id)

func _set_active_booster(id: String) -> void:
	_clear_active_booster()
	active_booster = id
	active_button = booster_buttons.get(id, null)
	if active_button != null:
		active_button.modulate = Color(1.2, 1.15, 0.5, 1.0)
	hand_first = Vector2i(-1, -1)
	_toast("Tap a candy to use %s" % id.replace("_", " "))

func _clear_active_booster() -> void:
	if active_button != null:
		active_button.modulate = Color.WHITE
	active_booster = ""
	active_button = null
	hand_first = Vector2i(-1, -1)

func _apply_booster_at(cell: Vector2i) -> void:
	var id := active_booster
	var dict: Dictionary = {}
	match id:
		"hammer":
			dict = board.hammer_cells(cell)
		"blast":
			dict = board.blast_cells(cell)
		"row":
			dict = board.row_cells(cell.y)
		"col":
			dict = board.col_cells(cell.x)
		"color_cleaner":
			var c := board.get_cell(cell)
			if c.color < 0:
				_toast("Pick a candy")
				return
			dict = board.clear_color_cells(c.color)
		"rainbow":
			if board.get_cell(cell).color < 0:
				_toast("Pick a candy")
				return
			if not SaveManager.use_booster("rainbow"):
				return
			board.make_rainbow_at(cell)
			var v = views[cell.y][cell.x]
			if v != null:
				v.set_data(board.get_cell(cell).color, BoardLogic.Special.RAINBOW)
			AudioManager.play_sfx("star")
			_clear_active_booster()
			_update_booster_button("rainbow")
			_toast("Rainbow created — match it!")
			return
		_:
			return
	if dict.is_empty():
		return
	if not SaveManager.use_booster(id):
		return
	_clear_active_booster()
	_update_booster_button(id)
	_clear_selection()
	_use_clear_booster(dict)

func _use_clear_booster(dict: Dictionary) -> void:
	busy = true
	AudioManager.play_sfx("explosion")
	shake_amount = 12.0
	_haptic(40)
	_screen_flash(Palette.GOLD, 0.18)
	_sugar_rush(Palette.GOLD)
	await _animate_clear(dict.keys())
	board.apply_clear(dict)
	var fall := board.gravity()
	var new_cells := board.refill()
	await _animate_fall(fall, new_cells)
	board_view.queue_redraw()
	await _resolve_all(Vector2i(-1, -1))
	_after_turn()
	busy = false

func _do_shuffle(from_booster: String) -> void:
	busy = true
	board.shuffle()
	var t := create_tween()
	t.set_parallel(true)
	for y in board.height:
		for x in board.width:
			if views[y][x] != null:
				t.tween_property(views[y][x], "scale", Vector2.ZERO, 0.15)
	await t.finished
	_rebuild_views()
	var t2 := create_tween()
	t2.set_parallel(true)
	for y in board.height:
		for x in board.width:
			if views[y][x] != null:
				views[y][x].scale = Vector2.ZERO
				t2.tween_property(views[y][x], "scale", Vector2.ONE, 0.2)
	await t2.finished
	_update_booster_button(from_booster)
	_spawn_ring(Vector2(4, 4) * cell_size, Color("9d7bff"), cell_size * 4.2, 0.5)
	_sugar_rush(Color("9d7bff"))
	_haptic(25)
	_toast("Board shuffled")
	busy = false

# ---------------------------------------------------------------------------
# HUD / objectives
# ---------------------------------------------------------------------------
func _update_hud() -> void:
	if score_label == null:
		return
	if score != shown_score:
		_animate_score()
	else:
		score_label.text = str(score)
	coins_label.text = "● %d" % int(SaveManager.data.get("coins", 0))
	if score_bar != null:
		var has_target := target_score > 0 and not endless
		score_bar.visible = has_target
		if has_target:
			score_bar.value = clampf(float(score) / float(target_score), 0.0, 1.0)
	if target_label != null:
		if target_score > 0 and not endless:
			target_label.text = "/ %d" % target_score
		elif endless:
			target_label.text = "ENDLESS"
		else:
			target_label.text = ""
	if endless:
		moves_label.text = "SCORE AS HIGH AS YOU CAN!"
	elif mode == "time":
		moves_label.text = "BEAT THE CLOCK"
	else:
		moves_label.text = "MOVES %d" % moves_left
	if mode != "time":
		time_label.text = ""
	time_label.visible = mode == "time"
	time_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL if mode == "time" else Control.SIZE_FILL
	_update_objectives()

func _update_objectives() -> void:
	for i in objectives.size():
		if i >= objective_labels.size():
			break
		var o: Dictionary = objectives[i]
		var t: String = o["type"]
		var target := int(o["target"])
		var prog := 0
		var txt := ""
		if t == "score":
			prog = score
			txt = "TARGET %d / %d" % [min(prog, target), target]
		elif t == "jelly":
			prog = jelly_total - _count_blockers([BoardLogic.Blocker.JELLY])
			txt = "JELLY %d / %d" % [min(prog, target), target]
		elif t == "blocker":
			prog = blocker_total - _count_blockers([BoardLogic.Blocker.CRATE, BoardLogic.Blocker.STONE, BoardLogic.Blocker.CHOCOLATE])
			txt = "BLOCKS %d / %d" % [min(prog, target), target]
		elif t == "color":
			txt = "COLLECT %d" % target
		objective_labels[i].text = txt
		objective_labels[i].add_theme_color_override("font_color", Color("1f9d52") if prog >= target else Palette.INK)

func _update_booster_button(id: String) -> void:
	var b = booster_buttons.get(id, null)
	if b == null:
		return
	b.set_count(SaveManager.booster_count(id))

func _show_combo(n: int) -> void:
	var texts := ["", "", "NICE!", "SWEET x3!", "SUGAR RUSH x4!", "INSANE x5!", "LEGENDARY!"]
	var cols := [
		Palette.GOLD, Palette.GOLD, Color("ffd24a"), Color("ff9a3d"),
		Color("ff5f9e"), Color("b57bff"), Color("4d9bff")
	]
	var i := clampi(n, 0, texts.size() - 1)
	combo_label.text = texts[i]
	combo_label.add_theme_color_override("font_color", cols[i])
	combo_label.modulate = Color(1, 1, 1, 1)
	combo_label.scale = Vector2(0.2, 0.2)
	combo_label.rotation = -0.09
	combo_label.pivot_offset = Vector2(360, 38)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(combo_label, "scale", Vector2(1.3, 1.3), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(combo_label, "rotation", 0.04, 0.16)
	t.tween_property(combo_label, "rotation", 0.0, 0.35).set_delay(0.20)
	t.tween_property(combo_label, "modulate", Color(1, 1, 1, 0), 0.26).set_delay(0.80)
	_spawn_ring(Vector2(4, 4) * cell_size, cols[i], cell_size * 2.6, 0.55)
	if n >= 3:
		_sugar_rush(cols[i])
		_haptic(30)

func _sugar_rush(color: Color) -> void:
	if rush_rect != null:
		rush_rect.modulate = Color(color.r, color.g, color.b, 0.55)
		var t := create_tween()
		t.tween_property(rush_rect, "modulate:a", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# Punch the whole board outward a touch so big clears land physically.
	var w := create_tween()
	w.tween_property(world, "scale", Vector2(1.025, 1.025), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	w.tween_property(world, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _toast(msg: String) -> void:
	toast_label.text = msg
	toast_label.modulate = Color(1, 1, 1, 1)
	var t := create_tween()
	t.tween_property(toast_label, "modulate", Color(1, 1, 1, 0), 1.4).set_delay(0.6)

func _highlight_cell(cell: Vector2i, on: bool) -> void:
	var v = views[cell.y][cell.x]
	if v != null and is_instance_valid(v):
		v.set_selected(on)
		var t := create_tween()
		t.tween_property(v, "scale", Vector2(1.10, 1.10) if on else Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _clear_selection() -> void:
	if selected.x >= 0:
		_highlight_cell(selected, false)
	selected = Vector2i(-1, -1)

# ---------------------------------------------------------------------------
# Turn end / win / lose
# ---------------------------------------------------------------------------
func _after_turn() -> void:
	if game_over:
		return
	if not board.has_valid_move():
		board.shuffle()
		_rebuild_views()
		_toast("No moves — board shuffled")
	if _objectives_complete():
		_finish(true)
		return
	if not endless and mode != "time" and moves_left <= 0:
		_finish(false)

func _objectives_complete() -> bool:
	if endless:
		return false
	for o in objectives:
		var t: String = o["type"]
		var target := int(o["target"])
		var prog := 0
		if t == "score":
			prog = score
		elif t == "jelly":
			prog = jelly_total - _count_blockers([BoardLogic.Blocker.JELLY])
		elif t == "blocker":
			prog = blocker_total - _count_blockers([BoardLogic.Blocker.CRATE, BoardLogic.Blocker.STONE, BoardLogic.Blocker.CHOCOLATE])
		else:
			continue
		if prog < target:
			return false
	return true

func _compute_stars() -> int:
	var th: Array = level.get("stars", [1200, 2000, 3000])
	if score >= int(th[2]):
		return 3
	if score >= int(th[1]):
		return 2
	if score >= int(th[0]):
		return 1
	return 0

func _finish(won: bool) -> void:
	if game_over:
		return
	game_over = true
	_clear_active_booster()
	var stars := _compute_stars() if won else 0
	var coins := 0
	if won:
		coins = 20 + stars * 15 + score / 200
		AudioManager.play_sfx("win")
		if not endless:
			SaveManager.complete_level(level_id, stars, score, coins)
		else:
			SaveManager.add_coins(coins)
	else:
		AudioManager.play_sfx("lose")
	GameState.finish({
		"won": won,
		"level_id": level_id,
		"mode": mode,
		"score": score,
		"stars": stars,
		"coins": coins,
		"endless": endless
	})
	await get_tree().create_timer(0.35).timeout
	if won:
		_celebration()
		await get_tree().create_timer(0.95).timeout
	else:
		await get_tree().create_timer(0.35).timeout
	Router.goto("result")

func _on_finish_endless() -> void:
	_finish(true)

# ---------------------------------------------------------------------------
# Pause
# ---------------------------------------------------------------------------
func _on_pause() -> void:
	AudioManager.play_sfx("click")
	paused = true
	pause_overlay.visible = true

func _on_resume() -> void:
	AudioManager.play_sfx("click")
	paused = false
	pause_overlay.visible = false

func _on_restart() -> void:
	AudioManager.play_sfx("click")
	paused = false
	pause_overlay.visible = false
	game_over = false
	_reset_score()
	_setup_level()
	_rebuild_views()
	_update_hud()
	for id in booster_buttons.keys():
		_update_booster_button(id)

func _reset_score() -> void:
	score = 0
	chain = 0
	busy = false
	shown_score = 0
	if _score_tween != null and _score_tween.is_valid():
		_score_tween.kill()
	if score_label != null:
		score_label.text = "0"

func _on_quit() -> void:
	AudioManager.play_sfx("click")
	paused = false
	Router.goto("map")

# ---------------------------------------------------------------------------
# VFX
# ---------------------------------------------------------------------------
func _make_dot_texture() -> ImageTexture:
	var size := 12
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := (size - 1) * 0.5
	for y in size:
		for x in size:
			var d := Vector2(x - c, y - c).length()
			if d <= c:
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d / c, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

func _haptic(ms: int) -> void:
	# Short haptic pulse on real devices; harmless no-op on desktop.
	if OS.get_name() == "Android" or OS.get_name() == "iOS":
		Input.vibrate_handheld(ms)

func _spawn_ring(pos: Vector2, color: Color, max_radius: float, dur: float) -> void:
	var ring := FxRing.new()
	ring.position = pos
	ring.radius = cell_size * 0.16
	ring.width = 5.0
	ring.color = Color(color.r, color.g, color.b, 0.85)
	ring.z_index = 3
	fx_layer.add_child(ring)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(ring, "radius", max_radius, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(ring, "width", 0.6, dur)
	t.tween_property(ring, "modulate:a", 0.0, dur)
	t.finished.connect(ring.queue_free)

func _float_text(pos: Vector2, text: String, color: Color, font_size: int = 32) -> void:
	var lbl := Label.new()
	lbl.text = text
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.32, 0.18, 0.05, 0.95))
	lbl.add_theme_constant_override("outline_size", 8)
	lbl.size = Vector2(200, 56)
	lbl.position = pos - Vector2(100, 52)
	lbl.z_index = 25
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fx_layer.add_child(lbl)
	lbl.pivot_offset = Vector2(100, 28)
	lbl.scale = Vector2(0.4, 0.4)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(lbl, "position:y", lbl.position.y - 48.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(lbl, "scale", Vector2(1.1, 1.1), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(lbl, "modulate:a", 0.0, 0.3).set_delay(0.42)
	t.finished.connect(lbl.queue_free)

func _screen_flash(color: Color, alpha: float) -> void:
	if flash_rect == null:
		return
	flash_rect.color = Color(color.r, color.g, color.b, alpha)
	var t := create_tween()
	t.tween_property(flash_rect, "color:a", 0.0, 0.32)

func _special_spawn_fx(v: CandyView) -> void:
	_spawn_ring(v.position, Palette.GOLD, cell_size * 0.95, 0.35)
	v.glow = 1.0
	var t := create_tween()
	t.tween_property(v, "glow", 0.0, 0.5)
	var ts := create_tween()
	ts.tween_property(v, "scale", Vector2(1.25, 1.25), 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	ts.tween_property(v, "scale", Vector2.ONE, 0.18)

func _celebration() -> void:
	_haptic(120)
	_screen_flash(Palette.GOLD, 0.28)
	_spawn_ring(Vector2(4, 4) * cell_size, Palette.GOLD, cell_size * 4.0, 0.7)
	for i in 10:
		var pos := Vector2(randf_range(40.0, cell_size * 8.0 - 40.0), randf_range(60.0, cell_size * 8.0 - 120.0))
		_spawn_burst(pos, Palette.candy(i % 6), 18)

func _animate_score() -> void:
	if _score_tween != null and _score_tween.is_valid():
		_score_tween.kill()
	var from := float(shown_score)
	var to := float(score)
	shown_score = score
	_score_tween = create_tween()
	_score_tween.tween_method(func(v: float) -> void:
		if score_label != null:
			score_label.text = str(int(round(v)))
	, from, to, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if score_label != null:
		score_label.pivot_offset = Vector2(0, score_label.size.y * 0.5)
		var ts := create_tween()
		ts.tween_property(score_label, "scale", Vector2(1.16, 1.16), 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		ts.tween_property(score_label, "scale", Vector2.ONE, 0.16)

func _spawn_burst(pos: Vector2, color: Color, amount: int = 12) -> void:
	var p := CPUParticles2D.new()
	p.position = pos
	p.texture = dot_texture
	p.amount = clampi(amount, 4, 24)
	p.lifetime = 0.6
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector2(0, -1)
	p.spread = 180.0
	p.gravity = Vector2(0, 1000)
	p.initial_velocity_min = 110.0
	p.initial_velocity_max = 320.0
	p.scale_amount_min = 1.2
	p.scale_amount_max = 3.4
	p.color = Color.WHITE
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 1))
	ramp.set_color(1, Color(color.r, color.g, color.b, 0.0))
	p.color_ramp = ramp
	p.z_index = 4
	p.emitting = true
	fx_layer.add_child(p)
	p.finished.connect(p.queue_free)
