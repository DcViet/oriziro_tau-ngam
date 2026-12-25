class_name UiTheme
## Giao diện tạm kiểu nội thất Nautilus: sắt tối, viền đồng thau, chữ màu giấy cũ.
## Khi họa sĩ giao khung giao diện, thay các StyleBoxFlat bằng StyleBoxTexture ở đây.

const BRASS := Color("c8913a")
const BRASS_DARK := Color("6b4a1c")
const IRON := Color("16222e")
const PAPER := Color("f3e6c4")
const INK := Color("2a1a08")

static var _theme: Theme


static func box(bg: Color, border: Color, radius: int, border_w: int, margin: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_corner_radius_all(radius)
	sb.set_border_width_all(border_w)
	sb.set_content_margin_all(margin)
	return sb


static func make() -> Theme:
	if _theme:
		return _theme
	var t := Theme.new()
	t.set_color("font_color", "Label", PAPER)
	t.set_color("font_outline_color", "Label", Color("0b141d"))
	t.set_constant("outline_size", "Label", 5)

	var panel := box(Color(IRON, 0.93), BRASS, 16, 3, 12)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)

	t.set_stylebox("normal", "Button", box(BRASS, BRASS_DARK, 14, 3, 8))
	t.set_stylebox("hover", "Button", box(BRASS.lightened(0.15), BRASS_DARK, 14, 3, 8))
	t.set_stylebox("pressed", "Button", box(BRASS.darkened(0.2), BRASS_DARK, 14, 3, 8))
	t.set_stylebox("disabled", "Button", box(Color("4a4f55"), Color("2b2f33"), 14, 3, 8))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(c, "Button", INK)
	t.set_color("font_disabled_color", "Button", Color("9aa0a6"))

	t.set_stylebox("background", "ProgressBar", box(Color("0b141d"), BRASS, 8, 2, 0))
	_theme = t
	return t
