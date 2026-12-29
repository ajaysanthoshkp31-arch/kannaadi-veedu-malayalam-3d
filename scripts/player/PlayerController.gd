class_name PlayerController
extends CharacterBody3D
## Third-person player character supporting virtual joystick, keyboard input, and contextual interactions.

@export var move_speed: float = 5.4
@export var turn_speed: float = 10.0

var visual_bundle: Dictionary = {}
var animator: HumanoidAnimator
var camera_rig: ThirdPersonCamera
var virtual_move: Vector2 = Vector2.ZERO
var _footstep_timer: float = 0.0
var _forced_anim: String = ""

func setup(profile: Dictionary, cam: ThirdPersonCamera) -> void:
	camera_rig = cam
	name = "Player"
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.65
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	add_child(cs)

	visual_bundle = HumanoidBuilder.build(profile, true)
	var vroot: Node3D = visual_bundle["root"]
	animator = visual_bundle["animator"]
	add_child(vroot)

func set_talk_anim(active: bool) -> void:
	_forced_anim = "talk" if active else ""

func _physics_process(delta: float) -> void:
	if GameState.paused or GameState.active_dialog_open:
		velocity.x = 0.0
		velocity.z = 0.0
		if animator:
			animator.set_state(_forced_anim if _forced_anim != "" else "idle", 0.0)
		return

	var input_vec: Vector2 = virtual_move
	if input_vec.length_squared() < 0.01:
		var kx: float = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		var ky: float = Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
		input_vec = Vector2(kx, ky)
	if input_vec.length() > 1.0:
		input_vec = input_vec.normalized()

	var cam_yaw: float = camera_rig.get_yaw_rad() if camera_rig else 0.0
	var move_dir := Vector3.ZERO
	if input_vec.length() > 0.05:
		var forward := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
		var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
		move_dir = (forward * -input_vec.y + right * input_vec.x).normalized()
		var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
		var vroot: Node3D = visual_bundle.get("root") as Node3D
		if vroot:
			vroot.rotation.y = lerp_angle(vroot.rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))

	velocity.x = move_dir.x * move_speed * input_vec.length()
	velocity.z = move_dir.z * move_speed * input_vec.length()
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	# Keep inside compound bounds
	global_position.x = clampf(global_position.x, -19.2, 19.2)
	global_position.z = clampf(global_position.z, -16.2, 24.0)

	# Update room location label
	var loc_id: String = HouseBuilder.get_location_at(global_position)
	GameState.set_location(loc_id)

	var spd: float = Vector2(velocity.x, velocity.z).length()
	if animator:
		if _forced_anim != "":
			animator.set_state(_forced_anim, 0.0)
		elif spd > 0.25:
			animator.set_state("walk", spd / move_speed)
			_footstep_timer -= delta
			if _footstep_timer <= 0.0:
				_footstep_timer = 0.42
				AudioManager.play_sfx("footstep", 0.92 + fmod(absf(global_position.x), 0.16))
		else:
			animator.set_state("idle", 0.0)
