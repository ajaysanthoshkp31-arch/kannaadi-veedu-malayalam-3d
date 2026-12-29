class_name NPCController
extends CharacterBody3D
## Autonomous AI contestant with persistent needs, smooth navigation, name tag, and off-screen LOD AI ticks.

var contestant_id: String = ""
var profile: Dictionary = {}
var visual_bundle: Dictionary = {}
var animator: HumanoidAnimator
var name_label: Label3D

var needs: Dictionary = {
	"hunger": 78.0, "energy": 84.0, "hygiene": 86.0,
	"social": 62.0, "comfort": 76.0, "stress": 22.0
}
var current_room: String = "living_room"
var current_activity: String = "socialize"
var target_pos: Vector3 = Vector3.ZERO
var _decision_timer: float = 0.0
var _talking_to_player: bool = false
var _move_speed: float = 2.15
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO

func setup(cid: String, prof: Dictionary, spawn_pos: Vector3, idx: int) -> void:
	contestant_id = cid
	profile = prof
	name = "NPC_" + cid
	global_position = spawn_pos
	_last_pos = spawn_pos
	target_pos = spawn_pos
	_decision_timer = 1.5 + float(idx) * 0.65

	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.31
	cap.height = 1.62
	cs.shape = cap
	cs.position = Vector3(0, 0.82, 0)
	add_child(cs)

	visual_bundle = HumanoidBuilder.build(prof, false)
	add_child(visual_bundle["root"])
	animator = visual_bundle["animator"]

	name_label = Label3D.new()
	name_label.text = ContestantRegistry.get_nickname(cid)
	name_label.font = UITheme.get_font_bold()
	name_label.font_size = 30
	name_label.pixel_size = 0.0046
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_label.no_depth_test = false
	name_label.outline_size = 6
	name_label.outline_modulate = Color(0.04, 0.05, 0.09)
	name_label.modulate = Color(0.96, 0.94, 0.88)
	name_label.position = Vector3(0, 2.08, 0)
	add_child(name_label)

func set_talking_to_player(active: bool, face_pos: Vector3 = Vector3.ZERO) -> void:
	_talking_to_player = active
	if active:
		velocity = Vector3.ZERO
		if animator:
			animator.set_state("talk", 0.0)
		var vroot := visual_bundle.get("root") as Node3D
		if vroot:
			var d: Vector3 = face_pos - global_position
			vroot.rotation.y = atan2(-d.x, -d.z)

func _pick_next_goal() -> void:
	var choice: Dictionary = NPCBehaviorEngine.choose_activity(
		contestant_id, needs, SeasonManager.current_day, SeasonManager.current_hour
	)
	current_activity = String(choice["activity"])
	current_room = String(choice["room"])
	target_pos = HouseBuilder.get_room_waypoint(current_room, abs(contestant_id.hash() + SeasonManager.current_hour))
	# Apply small offset so NPCs don't stack on identical coordinates
	var ang: float = float(abs(contestant_id.hash()) % 12) * (TAU / 12.0)
	target_pos += Vector3(cos(ang) * 0.9, 0.0, sin(ang) * 0.9)
	match current_activity:
		"eat": needs["hunger"] = minf(100.0, float(needs["hunger"]) + 28.0)
		"sleep": needs["energy"] = minf(100.0, float(needs["energy"]) + 32.0)
		"shower": needs["hygiene"] = minf(100.0, float(needs["hygiene"]) + 35.0)
		"relax": needs["stress"] = maxf(0.0, float(needs["stress"]) - 18.0)
		"socialize": needs["social"] = minf(100.0, float(needs["social"]) + 18.0)

func _physics_process(delta: float) -> void:
	if GameState.paused:
		return
	if not GameState.is_active(contestant_id):
		visible = false
		return

	# Gentle needs drift
	needs["hunger"] = maxf(0.0, float(needs["hunger"]) - 0.14 * delta)
	needs["energy"] = maxf(0.0, float(needs["energy"]) - 0.10 * delta)
	needs["hygiene"] = maxf(0.0, float(needs["hygiene"]) - 0.08 * delta)
	needs["social"] = maxf(0.0, float(needs["social"]) - 0.10 * delta)

	if _talking_to_player:
		if animator:
			animator.set_state("talk", 0.0)
		return

	_decision_timer -= delta
	if _decision_timer <= 0.0:
		_decision_timer = 14.0 + float(abs(contestant_id.hash()) % 10)
		_pick_next_goal()

	var diff: Vector3 = target_pos - global_position
	diff.y = 0.0
	var dist: float = diff.length()
	if dist > 0.55:
		var dir: Vector3 = diff.normalized()
		velocity.x = dir.x * _move_speed
		velocity.z = dir.z * _move_speed
		velocity.y = 0.0 if is_on_floor() else -12.0 * delta
		move_and_slide()
		var vroot := visual_bundle.get("root") as Node3D
		if vroot:
			vroot.rotation.y = lerp_angle(vroot.rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-6.0 * delta))
		if animator:
			animator.set_state("walk", 0.72)

		# Simple anti-stuck slide check (prevents permanently stuck NPCs!)
		if global_position.distance_to(_last_pos) < 0.06 * delta:
			_stuck_timer += delta
			if _stuck_timer > 2.2:
				_stuck_timer = 0.0
				target_pos = global_position + Vector3(dir.z * 2.5, 0.0, -dir.x * 2.5)
		else:
			_stuck_timer = 0.0
		_last_pos = global_position
	else:
		velocity = Vector3.ZERO
		if animator:
			var ang_state: String = "talk" if current_activity == "socialize" else "idle"
			animator.set_state(ang_state, 0.0)
