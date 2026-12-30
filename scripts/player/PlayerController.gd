class_name PlayerController
extends CharacterBody3D
## v2.0 Third-person player character supporting Walk, Run, Sit/Stand, Talk, Hug, Eat, Drink, Clean & Exercise animations.

@export var walk_speed: float = 5.2
@export var run_speed: float = 8.4
@export var turn_speed: float = 10.5

var visual_bundle: Dictionary = {}
var animator: HumanoidAnimator
var camera_rig: ThirdPersonCamera
var virtual_move: Vector2 = Vector2.ZERO
var is_running: bool = false
var is_sitting: bool = false
var _footstep_timer: float = 0.0
var _forced_anim: String = ""
var _action_timer: float = 0.0
var _last_loc_id: String = ""

func setup(profile: Dictionary, cam: ThirdPersonCamera) -> void:
	camera_rig = cam
	name = "Player"
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.radius = 0.34; cap.height = 1.65
	cs.shape = cap; cs.position = Vector3(0, 0.85, 0)
	add_child(cs)
	visual_bundle = HumanoidBuilder.build(profile, true)
	animator = visual_bundle["animator"]
	add_child(visual_bundle["root"])

func set_talk_anim(active: bool) -> void:
	if active:
		is_sitting = false
	_forced_anim = "talk" if active else ""

func play_action_anim(anim_name: String, duration: float = 2.0) -> void:
	is_sitting = false
	_forced_anim = anim_name
	_action_timer = duration

func toggle_sit() -> bool:
	is_sitting = not is_sitting
	if is_sitting:
		AudioManager.play_sfx("sit")
	return is_sitting

func set_run(active: bool) -> void:
	is_running = active
	if active:
		is_sitting = false

func _physics_process(delta: float) -> void:
	if _action_timer > 0.0:
		_action_timer -= delta
		if _action_timer <= 0.0:
			_forced_anim = ""

	if GameState.paused or GameState.active_dialog_open:
		velocity.x = 0.0; velocity.z = 0.0
		if camera_rig: camera_rig.set_running_feel(false)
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

	var run_now: bool = is_running or Input.is_key_pressed(KEY_SHIFT)
	if input_vec.length() > 0.12 and is_sitting:
		is_sitting = false

	var cam_yaw: float = camera_rig.get_yaw_rad() if camera_rig else 0.0
	var move_dir := Vector3.ZERO
	if input_vec.length() > 0.05:
		var forward := Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw))
		var right := Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
		move_dir = (forward * -input_vec.y + right * input_vec.x).normalized()
		var target_yaw: float = atan2(-move_dir.x, -move_dir.z)
		var vroot := visual_bundle.get("root") as Node3D
		if vroot:
			vroot.rotation.y = lerp_angle(vroot.rotation.y, target_yaw, 1.0 - exp(-turn_speed * delta))

	var spd_max: float = run_speed if run_now else walk_speed
	velocity.x = move_dir.x * spd_max * input_vec.length()
	velocity.z = move_dir.z * spd_max * input_vec.length()
	velocity.y = 0.0 if is_on_floor() else velocity.y - 18.0 * delta
	move_and_slide()

	global_position.x = clampf(global_position.x, -19.2, 19.2)
	global_position.z = clampf(global_position.z, -16.2, 24.0)
	var new_loc: String = HouseBuilder.get_location_at(global_position)
	if new_loc != _last_loc_id:
		_last_loc_id = new_loc
		GameState.set_location(new_loc)

	var spd: float = Vector2(velocity.x, velocity.z).length()
	var actually_running: bool = run_now and spd > 5.0
	if camera_rig:
		camera_rig.set_running_feel(actually_running)
	if actually_running:
		GameState.adjust_player_need("energy", -0.35 * delta)

	if animator:
		if _forced_anim != "":
			animator.set_state(_forced_anim, 0.0)
		elif is_sitting:
			animator.set_state("sit", 0.0)
		elif actually_running:
			animator.set_state("run", spd / run_speed)
			_footstep_timer -= delta
			if _footstep_timer <= 0.0:
				_footstep_timer = 0.27
				AudioManager.play_sfx("footstep", 1.05)
		elif spd > 0.25:
			animator.set_state("walk", spd / walk_speed)
			_footstep_timer -= delta
			if _footstep_timer <= 0.0:
				_footstep_timer = 0.42
				AudioManager.play_sfx("footstep", 0.92 + fmod(absf(global_position.x), 0.16))
		else:
			animator.set_state("idle", 0.0)
