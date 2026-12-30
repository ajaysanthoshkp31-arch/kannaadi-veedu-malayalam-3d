class_name NPCController
extends CharacterBody3D
## v2.0 Autonomous AI contestant with emotion animations, 14 daily activities, anti-stuck recovery & LOD AI ticks.

var contestant_id: String = ""
var profile: Dictionary = {}
var visual_bundle: Dictionary = {}
var animator: HumanoidAnimator
var name_label: Label3D

var needs: Dictionary = {"hunger": 78.0, "energy": 84.0, "hygiene": 86.0, "social": 62.0, "comfort": 76.0, "stress": 22.0}
var current_room: String = "living_room"
var current_activity: String = "socialize"
var current_idle_anim: String = "talk"
var target_pos: Vector3 = Vector3.ZERO
var _decision_timer: float = 0.0
var _talking_to_player: bool = false
var _override_anim: String = ""
var _override_timer: float = 0.0
var _move_speed: float = 2.15
var _stuck_timer: float = 0.0
var _stuck_count: int = 0
var _emotion_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _col_shape: CollisionShape3D = null
var _bt: BeehaveTree = null
var _bb: Blackboard = null

func setup(cid: String, prof: Dictionary, spawn_pos: Vector3, idx: int) -> void:
	contestant_id = cid; profile = prof; name = "NPC_" + cid
	global_position = spawn_pos; _last_pos = spawn_pos; target_pos = spawn_pos
	_decision_timer = 1.5 + float(idx) * 0.65
	_emotion_timer = float(idx % 5) * 0.1

	_col_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new(); cap.radius = 0.31; cap.height = 1.62
	_col_shape.shape = cap; _col_shape.position = Vector3(0, 0.82, 0); add_child(_col_shape)

	visual_bundle = HumanoidBuilder.build(prof, false)
	add_child(visual_bundle["root"])
	animator = visual_bundle["animator"]

	name_label = Label3D.new()
	name_label.text = ContestantRegistry.get_nickname(cid)
	name_label.font = UITheme.get_font_bold(); name_label.font_size = 28; name_label.pixel_size = 0.0044
	name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_label.outline_size = 6; name_label.outline_modulate = Color(0.04, 0.05, 0.09)
	name_label.modulate = Color(0.96, 0.94, 0.88); name_label.position = Vector3(0, 2.08, 0)
	add_child(name_label)

	var bt_bundle: Dictionary = ContestantBehaviorTree.attach_to(self)
	_bt = bt_bundle["tree"]
	_bb = bt_bundle["blackboard"]

func set_eliminated() -> void:
	visible = false
	velocity = Vector3.ZERO
	if _col_shape:
		_col_shape.set_deferred("disabled", true)
	global_position = Vector3(0.0, -50.0, 0.0)
	set_physics_process(false)

func set_talking_to_player(active: bool, face_pos: Vector3 = Vector3.ZERO) -> void:
	_talking_to_player = active
	if active:
		velocity = Vector3.ZERO
		var vroot := visual_bundle.get("root") as Node3D
		if vroot:
			var d: Vector3 = face_pos - global_position
			vroot.rotation.y = atan2(-d.x, -d.z)
		if animator:
			animator.set_state("talk", 0.0)
			animator.set_look_target(face_pos + Vector3(0, 1.56, 0), true)
	else:
		_override_anim = ""
		if animator:
			animator.set_look_target(Vector3.ZERO, false)
			animator.set_speech_text("", false)

func trigger_reaction_anim(anim_name: String, dur: float = 2.6) -> void:
	_override_anim = anim_name
	_override_timer = dur

func _apply_activity_choice(act: String) -> void:
	current_activity = act
	var slot_hash: int = abs(contestant_id.hash() + SeasonManager.current_hour * 13 + SeasonManager.current_day * 31) % 24
	match act:
		"eat": current_room = "dining" if (slot_hash % 2 == 0) else "kitchen"; current_idle_anim = "eat"
		"sleep": current_room = "bedroom_a" if (slot_hash % 2 == 0) else "bedroom_b"; current_idle_anim = "sleep"
		"shower": current_room = "bathroom"; current_idle_anim = "idle"
		_: current_room = "living_room"; current_idle_anim = "talk"
	target_pos = HouseBuilder.get_room_waypoint(current_room, abs(contestant_id.hash() + SeasonManager.current_hour))
	var ang: float = float(abs(contestant_id.hash()) % 12) * (TAU / 12.0)
	target_pos += Vector3(cos(ang) * 0.95, 0.0, sin(ang) * 0.95)
	if act == "eat": needs["hunger"] = minf(100.0, float(needs["hunger"]) + 28.0)
	elif act == "sleep": needs["energy"] = minf(100.0, float(needs["energy"]) + 34.0)
	elif act == "shower": needs["hygiene"] = minf(100.0, float(needs["hygiene"]) + 32.0)

func _pick_next_goal() -> void:
	var choice: Dictionary = NPCBehaviorEngine.choose_activity(contestant_id, needs, SeasonManager.current_day, SeasonManager.current_hour, current_activity)
	current_activity = String(choice["activity"])
	current_room = String(choice["room"])
	current_idle_anim = String(choice["anim"])
	target_pos = HouseBuilder.get_room_waypoint(current_room, abs(contestant_id.hash() + SeasonManager.current_hour))
	var ang: float = float(abs(contestant_id.hash()) % 12) * (TAU / 12.0)
	target_pos += Vector3(cos(ang) * 0.95, 0.0, sin(ang) * 0.95)
	match current_activity:
		"eat", "cook": needs["hunger"] = minf(100.0, float(needs["hunger"]) + 28.0)
		"drink": needs["energy"] = minf(100.0, float(needs["energy"]) + 12.0)
		"sleep": needs["energy"] = minf(100.0, float(needs["energy"]) + 34.0)
		"shower", "clean": needs["hygiene"] = minf(100.0, float(needs["hygiene"]) + 32.0)
		"relax", "exercise": needs["stress"] = maxf(0.0, float(needs["stress"]) - 18.0)
		"socialize": needs["social"] = minf(100.0, float(needs["social"]) + 18.0)

func _physics_process(delta: float) -> void:
	if GameState.paused: return
	if not GameState.is_active(contestant_id):
		set_eliminated(); return

	needs["hunger"] = maxf(0.0, float(needs["hunger"]) - 0.14 * delta)
	needs["energy"] = maxf(0.0, float(needs["energy"]) - 0.10 * delta)
	needs["hygiene"] = maxf(0.0, float(needs["hygiene"]) - 0.08 * delta)
	needs["social"] = maxf(0.0, float(needs["social"]) - 0.10 * delta)

	_emotion_timer -= delta
	if _emotion_timer <= 0.0:
		_emotion_timer = 0.5
		if animator:
			animator.set_emotion(RelationshipSystem.get_emotion(contestant_id))

	if _override_timer > 0.0:
		_override_timer -= delta
		if _override_timer <= 0.0: _override_anim = ""

	if _talking_to_player:
		if animator:
			animator.set_state(_override_anim if _override_anim != "" else "talk", 0.0)
		return

	_decision_timer -= delta
	if _decision_timer <= 0.0:
		_decision_timer = 14.0 + float(abs(contestant_id.hash()) % 10)
		if _bt:
			_bt.tick()
		else:
			_pick_next_goal()

	var diff: Vector3 = target_pos - global_position; diff.y = 0.0
	if diff.length() > 0.55:
		var dir: Vector3 = diff.normalized()
		velocity.x = dir.x * _move_speed; velocity.z = dir.z * _move_speed
		velocity.y = 0.0 if is_on_floor() else -12.0 * delta
		move_and_slide()
		var vroot := visual_bundle.get("root") as Node3D
		if vroot:
			vroot.rotation.y = lerp_angle(vroot.rotation.y, atan2(-dir.x, -dir.z), 1.0 - exp(-6.0 * delta))
		if animator: animator.set_state("walk", 0.72)
		if global_position.distance_to(_last_pos) < 0.35 * delta:
			_stuck_timer += delta
			if _stuck_timer > 1.8:
				_stuck_timer = 0.0
				_stuck_count += 1
				if _stuck_count >= 3:
					_stuck_count = 0
					target_pos = HouseBuilder.get_room_waypoint(current_room, _decision_timer as int)
					global_position = target_pos + Vector3(0.0, 0.05, 0.0)
				else:
					var side: float = 1.0 if (_stuck_count % 2 == 1) else -1.0
					target_pos = global_position + Vector3(dir.z * 2.4 * side, 0.0, -dir.x * 2.4 * side)
		else:
			_stuck_timer = 0.0
			_stuck_count = 0
		_last_pos = global_position
	else:
		velocity = Vector3.ZERO
		if animator:
			animator.set_state(_override_anim if _override_anim != "" else current_idle_anim, 0.0)
