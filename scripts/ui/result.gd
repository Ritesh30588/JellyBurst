extends Control
## Level result: victory or defeat. Bright candy-styled card with animated
## stars, a counting score and confetti on a win.

var result: Dictionary = {}
var _star_labels: Array[Label] = []
var _score_label: Label
var _shown := 0.0
var _target_score := 0.0

func _ready() -> void:
	result = GameState.last_result
	var won: bool = bool(result.get("won", false))
	var accent: Color = Color("ff8a3d")
	if won:
		accent = Color("3ec46d")
	_build_bg()
	_build_card(won, accent)
	if won:
		_celebrate()
		_pop_stars()
		_count_score()
	else:
		_shake_title()
	AudioManager.play_sfx("win" if won else "lose")

func _build_bg() -> void:
	var cols := Palette.bright_region_colors(0)
	add_child(UIKit.gradient_bg(cols[0], cols[1]))
	# Soft bokeh circles for depth.
	for i in 14:
		var d := Panel.new()
		var s := randf_range(40.0, 130.0)
		d.size = Vector2(s, s)
		d.position = Vector2(randf_range(-30, 720), randf_range(-30, 1280))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, randf_range(0.18, 0.42))
		sb.set_corner_radius_all(int(s * 0.5))
		d.add_theme_stylebox_override("panel", sb)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(d)

func _build_card(won: bool, accent: Color) -> void:
	var card := Panel.new()
	card.position = Vector2(40, 190)
	card.size = Vector2(640, 800)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.97)
	sb.set_corner_radius_all(40)
	sb.border_color = accent
	sb.border_width_left = 4
	sb.border_width_right = 4
	sb.border_width_top = 4
	sb.border_width_bottom = 4
	sb.shadow_color = Color(0.25, 0.15, 0.35, 0.22)
	sb.shadow_size = 18
	sb.shadow_offset = Vector2(0, 8)
	card.add_theme_stylebox_override("panel", sb)
	card.z_index = 2
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.86, 0.86)
	card.modulate = Color(1, 1, 1, 0)
	add_child(card)
	var t := create_tween()
	t.set_parallel(true)
	t.tween_property(card, "scale", Vector2.ONE, 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(card, "modulate:a", 1.0, 0.22)

	var v := UIKit.vbox(16)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 36
	v.offset_right = -36
	v.offset_top = 46
	v.offset_bottom = -40
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(v)

	var title := UIKit.label("LEVEL COMPLETE!" if won else "OUT OF MOVES", 42, Palette.INK)
	title.add_theme_color_override("font_outline_color", Color(1, 1, 1, 0.9))
	title.add_theme_constant_override("outline_size", 0)
	title.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	title.name = "Title"
	v.add_child(title)

	# Stars
	var stars := int(result.get("stars", 0))
	var star_row := UIKit.hbox(18)
	star_row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in 3:
		var s := UIKit.label("★", 72, Palette.GOLD if i < stars else Color("dfe6f2"))
		s.add_theme_color_override("font_outline_color", Color(0.42, 0.28, 0.1, 0.55))
		s.add_theme_constant_override("outline_size", 8)
		s.pivot_offset = Vector2(28, 40)
		s.scale = Vector2.ZERO if i < stars else Vector2.ONE
		star_row.add_child(s)
		_star_labels.append(s)
	v.add_child(star_row)

	_target_score = float(int(result.get("score", 0)))
	_score_label = UIKit.label("SCORE  0", 34, Palette.INK)
	_score_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	v.add_child(_score_label)

	if won:
		var coin_chip := Panel.new()
		coin_chip.custom_minimum_size = Vector2(0, 58)
		var cs := StyleBoxFlat.new()
		cs.bg_color = Color("fff4d6")
		cs.set_corner_radius_all(29)
		coin_chip.add_theme_stylebox_override("panel", cs)
		var cl := UIKit.label("●  COINS +%d" % int(result.get("coins", 0)), 26, Color("b07d12"))
		cl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		coin_chip.add_child(cl)
		v.add_child(coin_chip)

	v.add_child(UIKit.spacer(8))
	if won:
		v.add_child(_bright_button("NEXT LEVEL", 30, Color("3ec46d"), Color.WHITE, _next))
		v.add_child(_bright_button("RETRY LEVEL", 24, Color("eef3fb"), Palette.INK, _retry))
	else:
		v.add_child(_bright_button("RETRY", 30, Color("ff8a3d"), Color.WHITE, _retry))
	v.add_child(_bright_button("WORLD MAP", 24, Color("eef3fb"), Palette.INK, _map))

func _bright_button(text: String, size: int, bg: Color, fg: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 78)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	var normal := _btn_box(bg, 26)
	var hover := _btn_box(bg.lightened(0.10), 26)
	var pressed := _btn_box(bg.darkened(0.12), 26)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pivot_offset = Vector2(280, 39)
	b.pressed.connect(cb)
	b.button_down.connect(func() -> void:
		var t := create_tween()
		t.tween_property(b, "scale", Vector2(0.96, 0.96), 0.06)
	)
	b.button_up.connect(func() -> void:
		var t := create_tween()
		t.tween_property(b, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)
	return b

func _btn_box(bg: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.2, 0.12, 0.3, 0.22)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb

func _pop_stars() -> void:
	for i in _star_labels.size():
		var s := _star_labels[i]
		if s.scale == Vector2.ONE:
			continue
		await get_tree().create_timer(0.18 + float(i) * 0.22).timeout
		if not is_inside_tree():
			return
		var t := create_tween()
		t.tween_property(s, "scale", Vector2(1.45, 1.45), 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		AudioManager.play_sfx("star")
		_burst_at_star(i)

func _burst_at_star(i: int) -> void:
	var p := CPUParticles2D.new()
	p.texture = _confetti_texture()
	p.z_index = 3
	p.position = Vector2(360.0 - 110.0 + float(i) * 110.0, 430.0)
	p.amount = 18
	p.one_shot = true
	p.lifetime = 0.7
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2(0, 600)
	p.initial_velocity_min = 60.0
	p.initial_velocity_max = 220.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.6
	var g := Gradient.new()
	g.set_color(0, Color(1, 0.85, 0.35, 1))
	g.set_color(1, Color(1, 0.6, 0.2, 0))
	p.color_ramp = g
	p.emitting = true
	add_child(p)
	p.finished.connect(p.queue_free)

func _count_score() -> void:
	if _score_label == null:
		return
	var t := create_tween()
	t.tween_method(func(v: float) -> void:
		if _score_label != null:
			_score_label.text = "SCORE  %d" % int(round(v))
	, 0.0, _target_score, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _shake_title() -> void:
	var title := find_child("Title", true, false) as Label
	if title == null:
		return
	title.pivot_offset = Vector2(280, 30)
	var t := create_tween()
	for i in 3:
		t.tween_property(title, "rotation", 0.05 if i % 2 == 0 else -0.05, 0.08)
	t.tween_property(title, "rotation", 0.0, 0.12)

func _celebrate() -> void:
	# One wide burst of multicoloured confetti falling behind the result card.
	var p := CPUParticles2D.new()
	p.texture = _confetti_texture()
	p.z_index = 1
	p.position = Vector2(360, -40)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(340, 8)
	p.amount = 64
	p.lifetime = 3.2
	p.one_shot = true
	p.explosiveness = 0.55
	p.direction = Vector2(0, 1)
	p.spread = 30.0
	p.gravity = Vector2(0, 240)
	p.initial_velocity_min = 80.0
	p.initial_velocity_max = 170.0
	p.scale_amount_min = 0.9
	p.scale_amount_max = 1.9
	p.angular_velocity_min = -240.0
	p.angular_velocity_max = 240.0
	var g := Gradient.new()
	g.set_color(0, Color("ff5f9e"))
	g.add_point(0.33, Color("4d9bff"))
	g.add_point(0.66, Color("ffd24a"))
	g.set_color(g.get_point_count() - 1, Color("57d68a"))
	p.color_initial_ramp = g
	p.emitting = true
	add_child(p)
	p.finished.connect(p.queue_free)

func _confetti_texture() -> ImageTexture:
	var img := Image.create(10, 14, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 1))
	for y in 14:
		for x in 10:
			if (x == 0 or x == 9) and (y == 0 or y == 13):
				img.set_pixel(x, y, Color(1, 1, 1, 0))
	return ImageTexture.create_from_image(img)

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
