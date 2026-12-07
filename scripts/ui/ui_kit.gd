class_name UIKit
extends RefCounted
## Small helpers that build the whole UI from code (no .tscn churn).

static func gradient_bg(top: Color, bottom: Color) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, top)
	g.set_color(1, bottom)
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	tex.width = 8
	tex.height = 256
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr

static func label(text: String, size: int = 28, color: Color = Palette.TEXT, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

static func title(text: String, size: int = 64) -> Label:
	var l := label(text, size, Palette.GOLD)
	l.add_theme_color_override("font_outline_color", Color(0.15, 0.05, 0.2, 0.9))
	l.add_theme_constant_override("outline_size", 10)
	return l

static func style_box(bg: Color, radius: int = 22, border: Color = Color.TRANSPARENT, border_w: int = 0) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.corner_radius_top_left = radius
	sb.corner_radius_top_right = radius
	sb.corner_radius_bottom_left = radius
	sb.corner_radius_bottom_right = radius
	if border_w > 0:
		sb.border_color = border
		sb.border_width_left = border_w
		sb.border_width_right = border_w
		sb.border_width_top = border_w
		sb.border_width_bottom = border_w
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	sb.shadow_color = Color(0, 0, 0, 0.25)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	return sb

static func button(text: String, size: int = 30, bg: Color = Palette.ACCENT, cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 74)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Palette.TEXT)
	b.add_theme_color_override("font_hover_color", Palette.TEXT)
	b.add_theme_color_override("font_pressed_color", Palette.TEXT)
	b.add_theme_stylebox_override("normal", style_box(bg, 22, bg.lightened(0.25), 2))
	b.add_theme_stylebox_override("hover", style_box(bg.lightened(0.12), 22, Palette.GOLD, 2))
	b.add_theme_stylebox_override("pressed", style_box(bg.darkened(0.18), 22, bg.darkened(0.2), 2))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

static func small_button(text: String, size: int = 22, bg: Color = Palette.PANEL_LIGHT, cb: Callable = Callable()) -> Button:
	var b := button(text, size, bg, cb)
	b.custom_minimum_size = Vector2(0, 54)
	return b

static func panel(bg: Color = Palette.PANEL, radius: int = 26) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := style_box(bg, radius, Color(1, 1, 1, 0.06), 2)
	p.add_theme_stylebox_override("panel", sb)
	return p

static func vbox(sep: int = 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v

static func hbox(sep: int = 12) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h

static func spacer(h: float = 12.0) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0, h)
	return c

static func expand_spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c

static func coin_label(amount: int) -> Label:
	return label("🪙 " + str(amount), 26, Palette.GOLD)

static func wrap_in_margins(content: Control, margin: int = 32) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", margin)
	m.add_theme_constant_override("margin_right", margin)
	m.add_theme_constant_override("margin_top", margin)
	m.add_theme_constant_override("margin_bottom", margin)
	m.add_child(content)
	return m

static func full_margins(content: Control, margin: int = 24) -> MarginContainer:
	var m := wrap_in_margins(content, margin)
	m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return m

# ---------------------------------------------------------------------------
# Bright candy theme helpers (used by menu / map / shop / results screens)
# ---------------------------------------------------------------------------
static func bright_bg(region: int = 0) -> TextureRect:
	var cols: Array = Palette.bright_region_colors(region)
	return gradient_bg(cols[0], cols[1])

static func bokeh(parent: Control, count: int = 16, tint: Color = Color.WHITE) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 90210
	for i in count:
		var d := Panel.new()
		var s := rng.randf_range(40.0, 140.0)
		d.size = Vector2(s, s)
		d.position = Vector2(rng.randf_range(-40, 720), rng.randf_range(-40, 1280))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(tint.r, tint.g, tint.b, rng.randf_range(0.14, 0.38))
		sb.set_corner_radius_all(int(s * 0.5))
		d.add_theme_stylebox_override("panel", sb)
		d.mouse_filter = Control.MOUSE_FILTER_IGNORE
		parent.add_child(d)
		parent.move_child(d, 1)

static func ink_label(text: String, size: int = 28, color: Color = Palette.INK, align: int = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := label(text, size, color, align)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	return l

static func card_panel(bg: Color = Color(1, 1, 1, 0.96), radius: int = 28, border: Color = Color.TRANSPARENT) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border.a > 0.0:
		sb.border_color = border
		sb.border_width_left = 3
		sb.border_width_right = 3
		sb.border_width_top = 3
		sb.border_width_bottom = 3
	sb.shadow_color = Color(0.28, 0.18, 0.38, 0.18)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	p.add_theme_stylebox_override("panel", sb)
	return p

static func bright_panel(bg: Color = Color(1, 1, 1, 0.96), radius: int = 24, border: Color = Color.TRANSPARENT) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	if border.a > 0.0:
		sb.border_color = border
		sb.border_width_left = 3
		sb.border_width_right = 3
		sb.border_width_top = 3
		sb.border_width_bottom = 3
	else:
		sb.border_color = Color(1, 1, 1, 0.85)
		sb.border_width_left = 2
		sb.border_width_right = 2
		sb.border_width_top = 2
		sb.border_width_bottom = 2
	sb.shadow_color = Color(0.28, 0.18, 0.38, 0.18)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0, 5)
	sb.content_margin_left = 18
	sb.content_margin_right = 18
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)
	return p

static func pill(text: String, size: int = 22, bg: Color = Color(1, 1, 1, 0.92), fg: Color = Palette.INK) -> Label:
	var l := ink_label(text, size, fg)
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(int(size * 0.95))
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	sb.shadow_color = Color(0.28, 0.18, 0.38, 0.16)
	sb.shadow_size = 5
	sb.shadow_offset = Vector2(0, 3)
	l.add_theme_stylebox_override("normal", sb)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return l

static func bright_button(text: String, size: int = 28, bg: Color = Palette.ACCENT, fg: Color = Color.WHITE, cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 72)
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", fg)
	b.add_theme_color_override("font_hover_color", fg)
	b.add_theme_color_override("font_pressed_color", fg)
	b.add_theme_color_override("font_disabled_color", Color(fg.r, fg.g, fg.b, 0.5))
	b.add_theme_stylebox_override("normal", _btn_style(bg, 22))
	b.add_theme_stylebox_override("hover", _btn_style(bg.lightened(0.10), 22))
	b.add_theme_stylebox_override("pressed", _btn_style(bg.darkened(0.12), 22))
	b.add_theme_stylebox_override("disabled", _btn_style(bg.darkened(0.20), 22))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if cb.is_valid():
		b.pressed.connect(cb)
	return b

static func _btn_style(bg: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.25, 0.15, 0.32, 0.22)
	sb.shadow_size = 6
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	return sb
