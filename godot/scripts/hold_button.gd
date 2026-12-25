class_name HoldButton
extends Control
## Nút tròn giữ được, nhận cảm ứng đa điểm (bấm cùng lúc với cần điều khiển) và chuột.

var held := false
var text := ""
var _idx := -2  # -2 rảnh, -1 chuột, >=0 ngón tay


func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and _idx == -2:
			_grab(e.index)
		elif not e.pressed and e.index == _idx:
			_grab(-2)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and _idx == -2:
			_grab(-1)
		elif not e.pressed and _idx == -1:
			_grab(-2)


func _grab(i: int) -> void:
	_idx = i
	held = i != -2
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	var r := minf(size.x, size.y) / 2.0 - 4.0
	draw_circle(c, r, UiTheme.BRASS.darkened(0.25) if held else UiTheme.BRASS)
	draw_arc(c, r, 0.0, TAU, 48, UiTheme.BRASS_DARK, 4.0)
	var font := ThemeDB.fallback_font
	draw_string(font, Vector2(0.0, c.y + 8.0), text, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, UiTheme.INK)
