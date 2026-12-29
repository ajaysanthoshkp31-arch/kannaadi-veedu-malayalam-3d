class_name TouchJoystick
extends Control
## Responsive Android touchscreen virtual thumbstick (supports multitouch & mouse testing).

signal moved(vec: Vector2)

var output: Vector2 = Vector2.ZERO
var _touch_idx: int = -1
var _origin: Vector2 = Vector2.ZERO
var _knob_pos: Vector2 = Vector2.ZERO
var _radius: float = 64.0
var _active: bool = false

func _ready() -> void:
	custom_minimum_size = Vector2(180, 180)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_origin = custom_minimum_size * 0.5
	_knob_pos = _origin

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed and _touch_idx == -1:
			_touch_idx = te.index
			_active = true
			_origin = size * 0.5
			_update_knob(te.position)
		elif not te.pressed and te.index == _touch_idx:
			_reset()
	elif event is InputEventScreenDrag:
		var td := event as InputEventScreenDrag
		if td.index == _touch_idx:
			_update_knob(td.position)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_active = true
				_origin = size * 0.5
				_update_knob(mb.position)
			else:
				_reset()
	elif event is InputEventMouseMotion and _active and _touch_idx == -1:
		_update_knob((event as InputEventMouseMotion).position)

func _update_knob(pos: Vector2) -> void:
	var delta: Vector2 = pos - _origin
	var len_d: float = delta.length()
	if len_d > _radius:
		delta = delta.normalized() * _radius
	_knob_pos = _origin + delta
	output = delta / _radius
	emit_signal("moved", output)
	queue_redraw()

func _reset() -> void:
	_touch_idx = -1
	_active = false
	_knob_pos = size * 0.5
	output = Vector2.ZERO
	emit_signal("moved", output)
	queue_redraw()

func _draw() -> void:
	var c: Vector2 = size * 0.5
	draw_circle(c, _radius + 8.0, Color(0.06, 0.08, 0.13, 0.45))
	draw_arc(c, _radius + 8.0, 0.0, TAU, 36, Color(0.96, 0.72, 0.26, 0.65), 2.5)
	draw_arc(c, _radius * 0.5, 0.0, TAU, 24, Color(0.17, 0.77, 0.75, 0.25), 1.5)
	draw_circle(_knob_pos, 26.0, Color(0.17, 0.77, 0.75, 0.85 if _active else 0.58))
	draw_arc(_knob_pos, 26.0, 0.0, TAU, 24, Color(0.98, 0.88, 0.62, 0.95), 2.0)
