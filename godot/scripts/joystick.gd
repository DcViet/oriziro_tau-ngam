class_name Joystick
extends Control
## Cần điều khiển ảo cố định. Cảm ứng hoặc chuột kéo trong vùng này; `value` có độ dài tối đa 1.

const R := 90.0

var value := Vector2.ZERO
var _idx := -2  # -2 rảnh, -1 chuột, >=0 chỉ số ngón tay
var _knob := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP


func _gui_input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed and _idx == -2:
			_idx = e.index
			_aim(e.position)
		elif not e.pressed and e.index == _idx:
			_release()
	elif e is InputEventScreenDrag:
		if e.index == _idx:
			_aim(e.position)
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed and _idx == -2:
			_idx = -1
			_aim(e.position)
		elif not e.pressed and _idx == -1:
			_release()
	elif e is InputEventMouseMotion and _idx == -1:
		_aim(e.position)


func _aim(p: Vector2) -> void:
	_knob = (p - size / 2.0).limit_length(R)
	value = _knob / R
	queue_redraw()


func _release() -> void:
	_idx = -2
	_knob = Vector2.ZERO
	value = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	var c := size / 2.0
	draw_circle(c, R + 12.0, Color(1, 1, 1, 0.16))
	draw_arc(c, R + 12.0, 0.0, TAU, 48, Color(1, 1, 1, 0.35), 2.0)
	draw_circle(c + _knob, 34.0, Color(0.16, 0.38, 0.9, 0.85))
