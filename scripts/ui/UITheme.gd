class_name UITheme
extends RefCounted
## Dark luxury reality-broadcast UI theme configured with Noto Sans Malayalam fonts.

const COL_BG_DARK := Color(0.055, 0.068, 0.105, 0.94)
const COL_CARD := Color(0.09, 0.11, 0.165, 0.92)
const COL_CARD_LIGHT := Color(0.135, 0.165, 0.24, 0.94)
const COL_GOLD := Color(0.96, 0.72, 0.26, 1.0)
const COL_TEAL := Color(0.17, 0.77, 0.75, 1.0)
const COL_RED := Color(0.89, 0.30, 0.33, 1.0)
const COL_GREEN := Color(0.28, 0.80, 0.48, 1.0)
const COL_TEXT := Color(0.95, 0.96, 0.98, 1.0)
const COL_MUTED := Color(0.68, 0.73, 0.82, 1.0)

static var _cached_theme: Theme = null
static var _font_regular: FontVariation = null
static var _font_bold: FontVariation = null

static func get_font_regular() -> Font:
	if _font_regular == null:
		var fv := FontVariation.new()
		var ml := load("res://assets/fonts/NotoSansMalayalam-Regular.ttf") as FontFile
		var latin := load("res://assets/fonts/NotoSans.ttf") as FontFile
		if ml:
			fv.base_font = ml
			if latin:
				fv.fallbacks = [latin]
		elif latin:
			fv.base_font = latin
		_font_regular = fv
	return _font_regular

static func get_font_bold() -> Font:
	if _font_bold == null:
		var fv := FontVariation.new()
		var ml := load("res://assets/fonts/NotoSansMalayalam-Bold.ttf") as FontFile
		var latin := load("res://assets/fonts/NotoSans.ttf") as FontFile
		if ml:
			fv.base_font = ml
			if latin:
				fv.fallbacks = [latin]
		elif latin:
			fv.base_font = latin
		_font_bold = fv
	return _font_bold

static func make_stylebox(bg: Color, border: Color = Color(0, 0, 0, 0), radius: int = 12, border_w: int = 1, pad: int = 12) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w if border.a > 0.0 else 0)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(pad)
	return sb

static func get_theme() -> Theme:
	if _cached_theme != null:
		return _cached_theme
	var t := Theme.new()
	t.default_font = get_font_regular()
	t.default_font_size = 18

	# Labels
	t.set_color("font_color", "Label", COL_TEXT)
	t.set_font("font", "Label", get_font_regular())

	# Buttons (touch-friendly Android sizing)
	var btn_norm := make_stylebox(COL_CARD_LIGHT, Color(0.96, 0.72, 0.26, 0.35), 10, 1, 10)
	var btn_hover := make_stylebox(Color(0.20, 0.24, 0.34, 0.98), COL_GOLD, 10, 2, 10)
	var btn_press := make_stylebox(Color(0.14, 0.42, 0.44, 0.98), COL_TEAL, 10, 2, 10)
	var btn_dis := make_stylebox(Color(0.08, 0.09, 0.12, 0.75), Color(0.3, 0.3, 0.35, 0.3), 10, 1, 10)
	t.set_stylebox("normal", "Button", btn_norm)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_press)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("disabled", "Button", btn_dis)
	t.set_color("font_color", "Button", COL_TEXT)
	t.set_color("font_hover_color", "Button", Color(1, 0.93, 0.75))
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.52, 0.58))
	t.set_font("font", "Button", get_font_bold())
	t.set_font_size("font_size", "Button", 17)

	# PanelContainer
	t.set_stylebox("panel", "PanelContainer", make_stylebox(COL_CARD, Color(0.17, 0.77, 0.75, 0.30), 14, 1, 14))

	# LineEdit
	t.set_stylebox("normal", "LineEdit", make_stylebox(Color(0.07, 0.09, 0.14, 0.95), Color(0.96, 0.72, 0.26, 0.4), 8, 1, 8))
	t.set_color("font_color", "LineEdit", COL_TEXT)

	# ProgressBar
	t.set_stylebox("background", "ProgressBar", make_stylebox(Color(0.12, 0.14, 0.20, 0.9), Color(0, 0, 0, 0), 6, 0, 0))
	t.set_stylebox("fill", "ProgressBar", make_stylebox(COL_TEAL, Color(0, 0, 0, 0), 6, 0, 0))

	_cached_theme = t
	return t

static func style_primary_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_stylebox(Color(0.84, 0.58, 0.14, 0.98), Color(1.0, 0.85, 0.45, 0.8), 12, 2, 12))
	btn.add_theme_stylebox_override("hover", make_stylebox(Color(0.96, 0.70, 0.22, 1.0), Color(1.0, 0.92, 0.65, 1.0), 12, 2, 12))
	btn.add_theme_stylebox_override("pressed", make_stylebox(Color(0.70, 0.46, 0.10, 1.0), COL_GOLD, 12, 2, 12))
	btn.add_theme_color_override("font_color", Color(0.08, 0.09, 0.13, 1.0))
	btn.add_theme_color_override("font_hover_color", Color(0.05, 0.06, 0.10, 1.0))

static func style_danger_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_stylebox(Color(0.68, 0.18, 0.22, 0.96), Color(0.96, 0.45, 0.45, 0.7), 10, 1, 10))
	btn.add_theme_stylebox_override("hover", make_stylebox(Color(0.85, 0.24, 0.28, 1.0), Color(1.0, 0.6, 0.6, 0.9), 10, 2, 10))
	btn.add_theme_color_override("font_color", COL_TEXT)

static func style_teal_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_stylebox(Color(0.11, 0.48, 0.49, 0.96), COL_TEAL, 10, 1, 10))
	btn.add_theme_stylebox_override("hover", make_stylebox(Color(0.16, 0.62, 0.62, 1.0), Color(0.55, 0.95, 0.92, 1.0), 10, 2, 10))
	btn.add_theme_color_override("font_color", COL_TEXT)

## Pure safe-area inset calculator (left, top, right, bottom in UI pixels) from game-ui-ux skill.
static func compute_safe_area_insets(safe: Rect2, win: Rect2, ui_size: Vector2) -> Vector4i:
	if not win.has_area() or ui_size.x <= 0.0 or ui_size.y <= 0.0:
		return Vector4i.ZERO
	var inner: Rect2 = safe.intersection(win)
	if not inner.has_area():
		return Vector4i.ZERO
	var units: Vector2 = ui_size / win.size
	var first: Vector2 = (inner.position - win.position) * units
	var last: Vector2 = (win.end - inner.end) * units
	return Vector4i(
		maxi(0, ceili(first.x)),
		maxi(0, ceili(first.y)),
		maxi(0, ceili(last.x)),
		maxi(0, ceili(last.y))
	)

## Wraps a full-rect UI root inside a MarginContainer that respects mobile display cutouts.
static func wrap_with_safe_area(cl: CanvasLayer, ui_root: Control) -> MarginContainer:
	var mc := MarginContainer.new()
	mc.name = "SafeAreaMargin"
	mc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side in ["margin_left", "margin_top", "margin_right", "margin_bottom"]:
		mc.add_theme_constant_override(side, 0)
	cl.add_child(mc)
	mc.add_child(ui_root)
	if OS.has_feature("mobile"):
		var apply_cb := func():
			if not is_instance_valid(mc):
				return
			var win := Rect2(DisplayServer.window_get_position(), DisplayServer.window_get_size())
			var safe := Rect2(DisplayServer.get_display_safe_area())
			var insets := compute_safe_area_insets(safe, win, mc.get_viewport_rect().size)
			if insets != Vector4i.ZERO:
				mc.add_theme_constant_override("margin_left", insets.x)
				mc.add_theme_constant_override("margin_top", insets.y)
				mc.add_theme_constant_override("margin_right", insets.z)
				mc.add_theme_constant_override("margin_bottom", insets.w)
		mc.get_viewport().size_changed.connect(apply_cb)
		apply_cb.call_deferred()
	return mc
