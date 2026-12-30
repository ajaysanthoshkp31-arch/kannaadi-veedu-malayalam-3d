class_name ThirdPersonCamera
extends Node3D
## v2.0 Strictly third-person SpringArm3D orbit camera with smooth FOV run boost & collision safety.

@export var target_path: NodePath
@export var follow_height: float = 1.58
@export var distance: float = 4.4
@export var min_pitch_deg: float = -42.0
@export var max_pitch_deg: float = 12.0
@export var smooth_rate: float = 11.0

var yaw_deg: float = 0.0
var pitch_deg: float = -16.0
var _target_fov: float = 62.0
var _spring_arm: SpringArm3D
var _camera: Camera3D
var _target: Node3D
var _orbit_touch_id: int = -1
var _trauma: float = 0.0
var _shake_t: float = 0.0
var _last_usec: int = 0

func add_trauma(amount: float) -> void:
	_trauma = clampf(_trauma + amount, 0.0, 1.0)

func _ready() -> void:
	_last_usec = Time.get_ticks_usec()
	_spring_arm = SpringArm3D.new()
	_spring_arm.name = "SpringArm3D"
	_spring_arm.spring_length = distance
	_spring_arm.margin = 0.25
	add_child(_spring_arm)

	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.fov = 62.0
	_camera.near = 0.15
	_camera.far = 140.0
	_camera.current = true
	_spring_arm.add_child(_camera)

	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D

func set_target(node: Node3D) -> void:
	_target = node
	if _target:
		global_position = _target.global_position + Vector3(0, follow_height, 0)

func set_running_feel(is_running: bool) -> void:
	_target_fov = 68.0 if is_running else 62.0

func rotate_camera(dx: float, dy: float) -> void:
	var sens: float = float(GameState.settings.get("camera_sensitivity", 1.0)) * 0.26
	yaw_deg -= dx * sens
	pitch_deg = clampf(pitch_deg - dy * sens, min_pitch_deg, max_pitch_deg)

func get_yaw_rad() -> float:
	return deg_to_rad(yaw_deg)

func _unhandled_input(event: InputEvent) -> void:
	if GameState.active_dialog_open or GameState.paused:
		return
	var vp_w: float = get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch:
		var te := event as InputEventScreenTouch
		if te.pressed and te.position.x > vp_w * 0.42 and _orbit_touch_id == -1:
			_orbit_touch_id = te.index
		elif not te.pressed and te.index == _orbit_touch_id:
			_orbit_touch_id = -1
	elif event is InputEventScreenDrag:
		var td := event as InputEventScreenDrag
		if td.index == _orbit_touch_id:
			rotate_camera(td.relative.x, td.relative.y)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotate_camera((event as InputEventMouseMotion).relative.x, (event as InputEventMouseMotion).relative.y)

func _physics_process(delta: float) -> void:
	var now_u: int = Time.get_ticks_usec()
	var real_dt: float = clampf(float(now_u - _last_usec) / 1000000.0, 0.0, 0.1)
	_last_usec = now_u
	if _target == null:
		return
	var goal: Vector3 = _target.global_position + Vector3(0, follow_height, 0)
	var k: float = 1.0 - exp(-smooth_rate * delta)
	global_position = global_position.lerp(goal, k)
	rotation_degrees = Vector3(pitch_deg, yaw_deg, 0.0)
	_spring_arm.spring_length = lerpf(_spring_arm.spring_length, distance, k)
	_camera.fov = lerpf(_camera.fov, _target_fov, k)
	if _trauma > 0.001:
		_trauma = maxf(0.0, _trauma - 1.6 * real_dt)
		_shake_t += real_dt * 34.0
		var str_mult: float = float(GameState.settings.get("camera_shake", 0.65))
		var amt: float = _trauma * _trauma * 0.14 * str_mult
		_camera.h_offset = sin(_shake_t * 1.3) * amt
		_camera.v_offset = cos(_shake_t * 1.7) * amt * 0.7
	else:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0
