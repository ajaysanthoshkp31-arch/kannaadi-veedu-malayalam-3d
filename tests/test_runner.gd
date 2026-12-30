# res://tests/test_runner.gd
# Run: godot --headless --path . res://tests/TestRunner.tscn
extends Node

var passed: int = 0
var failed: int = 0

func _ready() -> void:
	await get_tree().process_frame
	print("=== KANNAADI VEEDU AUTOMATED TEST SUITE ===")
	var tests: Array[String] = [
		"test_20_contestants_uniqueness",
		"test_player_customization",
		"test_memory_persistence_across_days",
		"test_relationships_and_alliances",
		"test_malayalam_dialogue_and_callbacks",
		"test_npc_utility_ai_and_13_rooms",
		"test_tasks_skill_scoring",
		"test_voting_rules_determinism_and_tiebreak",
		"test_player_can_be_eliminated",
		"test_full_10_day_season_simulation",
		"test_save_load_and_bak_recovery",
		"test_scenes_fonts_and_3d_builders",
		"test_v2_emotions_ally_defense_and_reasons",
		"test_v2_dialogue_14_interactions_and_quiz",
		"test_v2_audio_and_animation_states",
		"test_v2_save_migration_v1_to_v2",
		"test_v3_realistic_human_avatars",
		"test_v4_skills_audit_and_live_signals",
		"test_v41_utility_ai_hysteresis_and_safe_area",
		"test_v5_upgrade_pack_beehave_director_and_radar",
		"test_v51_deep_qa_fixes"
	]
	for t in tests:
		var ok = call(t)
		if ok != true:
			failed += 1
			push_error("FAIL %s: did not finish cleanly (runtime error?)" % t)
		else:
			print("[OK] " + t)
	print("RESULTS: %d passed, %d failed" % [passed, failed])
	get_tree().quit(1 if failed > 0 else 0)

func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("FAIL assertion: " + label)

func test_20_contestants_uniqueness() -> bool:
	var all := ContestantRegistry.get_all_contestants()
	check(all.size() == 20, "exactly 20 contestants loaded")
	var names := {}
	var ids := {}
	var archs := {}
	for p in all:
		var cid: String = String(p["id"])
		var nm: String = String(p["name_ml"])
		var ar: String = String(p["archetype_id"])
		check(not ids.has(cid), "unique id: " + cid)
		check(not names.has(nm), "unique name: " + nm)
		check(not archs.has(ar), "unique archetype: " + ar)
		ids[cid] = true; names[nm] = true; archs[ar] = true
		check(p["traits"].size() == 14, cid + " has 14 traits")
		check(p["skills"].size() == 9, cid + " has 9 skills")
	return true

func test_player_customization() -> bool:
	GameState.player_customization["name_ml"] = "ആദിത്യൻ"
	GameState.player_customization["gender"] = "male"
	GameState.player_customization["skin_tone"] = "#B2754C"
	GameState.reset_new_season()
	check(ContestantRegistry.get_all_ids().size() == 20, "still 20 contestants after custom player")
	check(ContestantRegistry.get_display_name(GameState.PLAYER_ID) == "ആദിത്യൻ", "custom Malayalam name applied")
	check(String(ContestantRegistry.get_appearance(GameState.PLAYER_ID)["skin_tone"]) == "#B2754C", "custom skin applied")
	return true

func test_memory_persistence_across_days() -> bool:
	GameState.reset_new_season()
	MemorySystem.add_memory("c02", "short_term", 1, "c01", "chat", "ചെറിയ സംസാരം", 0.2, 0.3)
	MemorySystem.add_memory("c02", "emotional", 1, "c01", "insulted_me", "വഴക്ക് നടന്നു", -0.9, 0.95)
	MemorySystem.add_memory("c02", "long_term", 1, "c03", "helped_me", "സഹായിച്ചു", 0.85, 0.9)
	MemorySystem.prune_short_term_for_new_day(5)
	check(MemorySystem.get_memories("c02", "short_term").size() == 0, "old short-term pruned on day 5")
	check(MemorySystem.has_event_about("c02", "c01", "insulted_me"), "emotional insult memory survives day 5")
	check(MemorySystem.has_event_about("c02", "c03", "helped_me"), "long-term help memory survives day 5")
	check(MemorySystem.compute_memory_bias("c02", "c01") < 0.0, "negative memory bias after insult")
	check(MemorySystem.compute_memory_bias("c02", "c03") > 0.0, "positive memory bias after help")
	return true

func test_relationships_and_alliances() -> bool:
	GameState.reset_new_season()
	var before: Dictionary = RelationshipSystem.get_rel("c03", "c01").duplicate()
	RelationshipSystem.apply_event("c01", "c03", "insult", 2, true)
	var after: Dictionary = RelationshipSystem.get_rel("c03", "c01")
	check(float(after["anger"]) > float(before["anger"]), "insult increases anger")
	check(float(after["friendship"]) < float(before["friendship"]), "insult lowers friendship")
	var host_enemy: float = RelationshipSystem.compute_nomination_hostility("c03", "c01")

	# High-trust alliance shields against nomination hostility
	RelationshipSystem.apply_event("c01", "c10", "help", 2, true)
	RelationshipSystem.apply_event("c01", "c10", "compliment", 2, true)
	var allied: bool = RelationshipSystem.form_alliance("c01", "c10", 2)
	check(allied, "alliance formed with caring housemate after help")
	check(RelationshipSystem.are_allied("c01", "c10"), "alliance symmetry verified")
	var host_ally: float = RelationshipSystem.compute_nomination_hostility("c10", "c01")
	check(host_ally < host_enemy, "ally has lower nomination hostility than insulted rival")

	# Broken promise triggers betrayal
	RelationshipSystem.make_promise("c01", "c02", 3)
	var broke: bool = RelationshipSystem.check_and_break_promise("c01", "c02", 4)
	check(broke, "breaking promise detected")
	check(MemorySystem.has_event_about("c02", "c01", "betrayed_me"), "betrayal memory recorded")
	return true

func test_malayalam_dialogue_and_callbacks() -> bool:
	GameState.reset_new_season()
	RelationshipSystem.apply_event("c01", "c04", "insult", 2, true)
	var g: Dictionary = DialogueEngine.get_greeting("c04", "c01")
	check(String(g["text_ml"]).length() > 10, "non-empty Malayalam greeting")
	check(String(g["text_ml"]).contains("മറന്നിട്ടില്ല"), "insult memory callback appears in Malayalam greeting")
	var r: Dictionary = DialogueEngine.perform_interaction("c01", "c02", "compliment", 2)
	check(String(r["text_ml"]).length() > 5, "non-empty Malayalam compliment reply")
	check(DialogueEngine.get_observation_quiz().size() == 10, "10 observation quiz questions loaded")
	return true

func test_npc_utility_ai_and_13_rooms() -> bool:
	var hungry_act := NPCBehaviorEngine.choose_activity("c02", {"hunger": 5, "energy": 90, "hygiene": 90, "social": 80, "stress": 10}, 2, 13)
	check(String(hungry_act["activity"]) == "eat", "hungry NPC chooses eat")
	var tired_act := NPCBehaviorEngine.choose_activity("c02", {"hunger": 90, "energy": 5, "hygiene": 90, "social": 80, "stress": 10}, 2, 22)
	check(String(tired_act["activity"]) == "sleep", "tired NPC chooses sleep")
	check(HouseBuilder.ROOM_RECTS.size() == 13, "all 13 required house locations defined")
	for rid in HouseBuilder.ROOM_RECTS.keys():
		var rect: Rect2 = HouseBuilder.ROOM_RECTS[rid]
		var center := Vector3(rect.position.x + rect.size.x * 0.5, 0, rect.position.y + rect.size.y * 0.5)
		check(HouseBuilder.get_location_at(center) == String(rid), "location lookup matches " + String(rid))
	return true

func test_tasks_skill_scoring() -> bool:
	GameState.reset_new_season()
	# Meera (c04, memory 94, int 96) must outperform Roshan (c03, memory 58, int 62) on memory_grid
	var sc_meera: float = TaskEngine.compute_npc_task_score("c04", "memory_grid", 3)
	var sc_roshan: float = TaskEngine.compute_npc_task_score("c03", "memory_grid", 3)
	check(sc_meera > sc_roshan, "high-memory contestant beats low-memory in memory_grid")
	var sc_r_bal: float = TaskEngine.compute_npc_task_score("c03", "balance_endurance", 6)
	var sc_n_bal: float = TaskEngine.compute_npc_task_score("c06", "balance_endurance", 6)
	check(sc_r_bal > sc_n_bal, "athletic contestant beats low-stamina in balance_endurance")
	var res: Dictionary = TaskEngine.finalize_task("memory_grid", 82.0, 3)
	check(String(res["winner_id"]) != "", "task produces a valid winner")
	check(GameState.get_task_wins(String(res["winner_id"])) >= 1, "task win recorded")
	return true

func test_voting_rules_determinism_and_tiebreak() -> bool:
	GameState.reset_new_season()
	var eligible: Array[String] = GameState.get_active_ids()
	var nom1: Dictionary = VotingEngine.compute_all_nominations("c03", eligible, 3)
	var nom2: Dictionary = VotingEngine.compute_all_nominations("c03", eligible, 3)
	check(nom1["nominees"] == nom2["nominees"], "nomination tally is 100% deterministic")
	check(nom1["ballots"] == nom2["ballots"], "nomination ballots are 100% deterministic")
	for vid in nom1["ballots"].keys():
		check(String(vid) != String(nom1["ballots"][vid]), "no self-nomination for " + String(vid))

	# Synthetic tie-break test with 4 voters and 2 nominees
	var tie_voters: Array[String] = ["c02", "c03", "c04", "c05"]
	var tie_noms: Array[String] = ["c02", "c03"]
	# Equalize hostility between c02 and c03 from c04 & c05 so round 1 ties 1-1 -> triggers tie-break!
	RelationshipSystem.modify_rel("c04", "c02", {"anger": 80, "rivalry": 80, "friendship": -80, "trust": -80})
	RelationshipSystem.modify_rel("c05", "c03", {"anger": 80, "rivalry": 80, "friendship": -80, "trust": -80})
	var ev := VotingEngine.resolve_eviction_round(4, "", tie_voters, tie_noms, {}, false)
	check(ev["evicted_id"] != "", "tie-break always resolves to an evicted id")
	for vid in ev["eviction_ballots"].keys():
		check(String(vid) != String(ev["eviction_ballots"][vid]), "no self-vote in eviction")
	return true

func test_player_can_be_eliminated() -> bool:
	GameState.reset_new_season()
	# Everyone angry at the player (c01) — player MUST be evicted with ZERO secret protection!
	var active: Array[String] = GameState.get_active_ids()
	for cid in active:
		if cid != GameState.PLAYER_ID:
			RelationshipSystem.apply_event(GameState.PLAYER_ID, cid, "insult", 1, true)
			RelationshipSystem.apply_event(GameState.PLAYER_ID, cid, "insult", 2, true)
			RelationshipSystem.apply_event(GameState.PLAYER_ID, cid, "insult", 3, true)
	var nom: Dictionary = VotingEngine.compute_all_nominations("c02", active, 3)
	check(nom["nominees"].has(GameState.PLAYER_ID), "insulted house nominates player")
	var nominees: Array[String] = []
	for n in nom["nominees"]: nominees.append(String(n))
	var ev := VotingEngine.resolve_eviction_round(4, "c02", active, nominees, nom, true)
	check(String(ev["evicted_id"]) == GameState.PLAYER_ID, "player can be eliminated by house votes")
	check(GameState.player_evicted, "GameState.player_evicted flag set")
	check(not GameState.is_active(GameState.PLAYER_ID), "eliminated player is inactive")
	# Eliminated player CANNOT vote in next round!
	var next_active: Array[String] = GameState.get_active_ids()
	check(not next_active.has(GameState.PLAYER_ID), "eliminated player excluded from next eligible list")
	return true

func test_full_10_day_season_simulation() -> bool:
	GameState.reset_new_season()
	for d in [4, 7, 9]:
		SeasonManager.current_day = d
		var active: Array[String] = GameState.get_active_ids()
		var nom: Dictionary = VotingEngine.compute_all_nominations("c02" if active.has("c02") else active[1], active, 3)
		var nominees: Array[String] = []
		for n in nom["nominees"]: nominees.append(String(n))
		VotingEngine.resolve_eviction_round(d, "", active, nominees, nom, true)
		check(GameState.get_active_ids().size() == active.size() - 1, "day %d evicted exactly 1" % d)
	check(GameState.get_active_ids().size() == 17, "17 contestants remain after 3 evictions")
	var finalists: Array[String] = [GameState.get_active_ids()[0], GameState.get_active_ids()[1], GameState.get_active_ids()[2]]
	var fin := VotingEngine.resolve_finale_winner("", finalists, ContestantRegistry.get_all_ids())
	check(finalists.has(String(fin["winner_id"])), "finale jury picks a valid finalist winner")
	return true

func test_save_load_and_bak_recovery() -> bool:
	GameState.reset_new_season()
	SeasonManager.current_day = 5
	RelationshipSystem.apply_event("c01", "c08", "insult", 3, true)
	var save_err := SaveManager.save_game("test_slot")
	check(save_err == OK, "save_game succeeds")
	# Save again so .bak exists
	SeasonManager.current_day = 6
	SaveManager.save_game("test_slot")
	# Mutate live state
	GameState.reset_new_season()
	check(SeasonManager.current_day == 1, "reset moved day back to 1")
	var loaded := SaveManager.load_game("test_slot")
	check(loaded, "load_game succeeds")
	check(SeasonManager.current_day == 6, "loaded day 6 preserved")
	check(MemorySystem.has_event_about("c08", "c01", "insulted_me"), "insult memory survived save/load")
	# Corrupt primary save and verify .bak fallback recovery!
	var primary_path := "user://saves/save_test_slot.json"
	var f := FileAccess.open(primary_path, FileAccess.WRITE)
	f.store_string("{corrupt json!!!")
	f.close()
	GameState.reset_new_season()
	var recovered := SaveManager.load_game("test_slot")
	check(recovered, "corrupted save recovers cleanly from .bak backup")
	check(SeasonManager.current_day == 5, "recovered .bak has day 5")
	SaveManager.delete_save("test_slot")
	return true

func test_scenes_fonts_and_3d_builders() -> bool:
	check(UITheme.get_font_regular() != null, "Malayalam regular font loads")
	check(UITheme.get_font_bold() != null, "Malayalam bold font loads")
	for sc_path in [
		"res://scenes/main/MainMenu.tscn",
		"res://scenes/main/CharacterCreator.tscn",
		"res://scenes/main/GameWorld.tscn",
		"res://scenes/main/Finale.tscn"
	]:
		var res = load(sc_path)
		check(res != null, "scene loads: " + sc_path)
	# Build all 20 unique 3D humanoids and confirm zero errors
	var all := ContestantRegistry.get_all_contestants()
	for p in all:
		var b := HumanoidBuilder.build(p, false)
		check(b["root"] != null and b["animator"] != null, "3D humanoid built: " + String(p["id"]))
		(b["root"] as Node3D).free()
	var h := HouseBuilder.new()
	h.build_house()
	check(h.interactive_stations.size() >= 10, "house v2.1 has >= 10 interactive stations")
	check(h.loaded_cc0_models >= 20, "house v2.1 instantiated >= 20 real CC0 glTF models")
	check(ResourceLoader.exists("res://assets/hdri/bambanani_sunset_1k.hdr"), "CC0 HDRI sky loaded")
	h.free()
	return true

func test_v2_emotions_ally_defense_and_reasons() -> bool:
	GameState.reset_new_season()
	# Form alliance between c02 and c10 (high loyalty caring)
	RelationshipSystem.apply_event("c02", "c10", "help", 1, true)
	RelationshipSystem.apply_event("c02", "c10", "help", 1, true)
	var allied := RelationshipSystem.form_alliance("c02", "c10", 1)
	check(allied, "c02-c10 alliance created")
	# Player insults c02 -> c02 feels angry/hurt AND ally c10 records attacked_ally memory!
	RelationshipSystem.apply_event("c01", "c02", "insult", 2, true)
	check(RelationshipSystem.get_emotion("c02") in ["angry", "hurt"], "emotion updated after insult")
	check(MemorySystem.has_event_about("c10", "c01", "attacked_ally"), "loyal ally remembers attack on friend")
	var reason := RelationshipSystem.explain_nomination_reason_ml("c02", "c01")
	check(reason.length() > 5, "transparent Malayalam nomination reason generated")
	# Voting records include eviction_reasons
	var active := GameState.get_active_ids()
	var nom := VotingEngine.compute_all_nominations("c03", active, 3)
	check(nom["reasons"].size() == active.size(), "every nomination ballot has a reason")
	var noms: Array[String] = []
	for n in nom["nominees"]: noms.append(String(n))
	var ev := VotingEngine.resolve_eviction_round(4, "c03", active, noms, nom, false)
	check(ev["eviction_reasons"].size() == ev["eviction_ballots"].size(), "every eviction ballot has a reason")
	return true

func test_v2_dialogue_14_interactions_and_quiz() -> bool:
	GameState.reset_new_season()
	check(DialogueEngine.get_interactions().size() == 14, "14 dialogue interactions loaded")
	var g1 := String(DialogueEngine.get_greeting("c05", "c01")["text_ml"])
	var g2 := String(DialogueEngine.get_greeting("c05", "c01")["text_ml"])
	check(g1 != g2, "anti-repetition avoids identical back-to-back greeting")
	var r_sup := DialogueEngine.perform_interaction("c01", "c02", "support", 2)
	check(String(r_sup["text_ml"]).length() > 5, "support interaction works")
	var r_sec := DialogueEngine.perform_interaction("c01", "c04", "secret", 2)
	check(String(r_sec["text_ml"]).length() > 5, "secret interaction works")
	var r_con := DialogueEngine.perform_interaction("c01", "c03", "confront", 2)
	check(String(r_con["npc_anim"]) == "argue", "confront triggers argue anim")
	return true

func test_v2_audio_and_animation_states() -> bool:
	var voice_files := ["host_day9", "host_tiebreak", "react_laugh_m", "react_laugh_f", "react_cry_m", "react_cry_f", "react_hug_m", "react_hug_f", "react_secret_m", "react_secret_f", "react_confront_m", "react_confront_f", "react_support_m", "react_support_f"]
	for v in voice_files:
		check(ResourceLoader.exists("res://assets/audio/voice/%s.ogg" % v), "v2 voice exists: " + v)
	var sfx_files := ["drink", "clean", "exercise", "sit", "laugh", "sigh", "hug", "gasp"]
	for s in sfx_files:
		check(ResourceLoader.exists("res://assets/audio/sfx/%s.wav" % s), "v2 sfx exists: " + s)
	var b := HumanoidBuilder.build(ContestantRegistry.get_contestant("c01"), true)
	var anim: HumanoidAnimator = b["animator"]
	for st in ["idle", "walk", "run", "sit", "sleep", "eat", "drink", "talk", "laugh", "cry", "argue", "hug", "wave", "celebrate", "sad", "exercise", "clean"]:
		anim.set_state(st, 1.0)
		check(anim.get_state() == st, "anim state accepted: " + st)
	(b["root"] as Node3D).free()
	return true

func test_v2_save_migration_v1_to_v2() -> bool:
	GameState.reset_new_season()
	var v1_payload := {
		"version": 1,
		"game_state": GameState.to_dict(),
		"contestants": ContestantRegistry.to_dict(),
		"memory": MemorySystem.to_dict(),
		"relationships": {"matrix": RelationshipSystem.to_dict()["matrix"], "alliances": [], "promises": []},
		"season": {"current_day": 3, "current_hour": 14, "current_minute": 0, "event_done_for_day": {}, "bg_tick_counter": 2},
		"voting": VotingEngine.to_dict(),
		"tasks": TaskEngine.to_dict()
	}
	var p := "user://saves/save_mig_test.json"
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(JSON.stringify(v1_payload)); f.close()
	GameState.reset_new_season()
	var ok := SaveManager.load_game("mig_test")
	check(ok, "v1 save migrates cleanly to v2")
	check(SeasonManager.current_day == 3, "migrated save preserves day 3")
	SaveManager.delete_save("mig_test")
	return true

func test_v3_realistic_human_avatars() -> bool:
	var seen_avatars: Dictionary = {}
	var all := ContestantRegistry.get_all_contestants()
	check(all.size() == 20, "v3 has 20 contestants")
	for p in all:
		var aid: String = String(p.get("appearance", {}).get("avatar_id", ""))
		check(aid != "" and not seen_avatars.has(aid), "unique realistic avatar_id: " + aid)
		seen_avatars[aid] = true
		var b := HumanoidBuilder.build(p, false)
		var joints: Dictionary = b["joints"]
		var skel: Skeleton3D = joints.get("skeleton")
		var ap: AnimationPlayer = joints.get("anim_player")
		var mod: RealisticSkeletonModifier = joints.get("modifier")
		check(skel != null and skel.get_bone_count() >= 75, "80-bone rig for " + aid)
		check(ap != null and ap.get_animation_list().size() >= 13, "13 mocap clips attached for " + aid)
		check(mod != null, "SkeletonModifier3D attached for " + aid)
		var mms: Array = joints.get("morph_meshes", [])
		var max_bs: int = 0
		for mi in mms:
			max_bs = maxi(max_bs, (mi as MeshInstance3D).get_blend_shape_count())
		check(max_bs >= 52, "52 ARKit blendshapes for " + aid)
		(b["root"] as Node3D).free()
	var pb := HumanoidBuilder.build(ContestantRegistry.get_contestant("c02"), false)
	var pa: HumanoidAnimator = pb["animator"]
	for st in ["idle", "walk_slow", "walk", "walk_fast", "run", "sit", "sleep", "lie", "eat", "drink", "cook", "wash", "clean", "phone", "read", "exercise", "talk", "listen", "laugh", "argue", "cheer", "clap", "wave", "think", "shrug", "confident", "hug", "sad", "cry"]:
		pa.set_state(st, 1.0)
		check(pa.get_state() == st, "v3 anim state accepted: " + st)
	pa.set_expression("angry")
	pa.set_speech_text("നമസ്കാരം സുഹൃത്തേ, ഇന്ന് നല്ലൊരു ദിവസമാണ്!", true)
	(pb["root"] as Node3D).free()
	for om in ["formal", "original", "shirt", "tee"]:
		var prof: Dictionary = ContestantRegistry.get_contestant("c01").duplicate(true)
		prof["appearance"]["clothing_style"] = om
		var ob := HumanoidBuilder.build(prof, false)
		check(String(ob["joints"]["outfit_mode"]) == om, "outfit swap works: " + om)
		(ob["root"] as Node3D).free()
	return true

func test_v4_skills_audit_and_live_signals() -> bool:
	var dlg := DialogueOverlay.new()
	check(dlg.has_signal("speech_started"), "DialogueOverlay declares speech_started signal")
	check(dlg.has_signal("npc_reacted"), "DialogueOverlay declares npc_reacted signal")
	check(dlg.has_signal("closed"), "DialogueOverlay declares closed signal")
	dlg.free()

	var cam := ThirdPersonCamera.new()
	cam.add_trauma(0.5)
	check(cam._trauma >= 0.49 and cam._trauma <= 1.0, "ThirdPersonCamera trauma clamps [0..1]")
	cam.add_trauma(2.0)
	check(is_equal_approx(cam._trauma, 1.0), "ThirdPersonCamera trauma capped at 1.0")
	cam.free()

	# Verify SaveManager refuses future save schema cleanly
	var fp := "user://saves/save_future_test.json"
	var ff := FileAccess.open(fp, FileAccess.WRITE)
	ff.store_string(JSON.stringify({"version": 99, "game_state": {}, "contestants": {}, "memory": {}}))
	ff.close()
	check(not SaveManager.load_game("future_test"), "SaveManager refuses future schema v99")
	SaveManager.delete_save("future_test")

	check(FileAccess.file_exists("res://.agents/skills/router/SKILL.md"), "GameDev router skill installed")
	check(String(ProjectSettings.get_setting("application/config/version", "")) == "5.1.0", "project version set to 5.1.0")
	return true

func test_v41_utility_ai_hysteresis_and_safe_area() -> bool:
	GameState.reset_new_season()
	# 1. Normalized 0..1 scores across all 14 activities
	var base_needs := {"hunger": 55, "energy": 55, "hygiene": 65, "social": 55, "stress": 45}
	var scores := NPCBehaviorEngine.score_activities("c02", base_needs, 2, 14, "")
	check(scores.size() == 14, "utility AI scores all 14 activities")
	for k in scores.keys():
		var v: float = float(scores[k])
		check(v >= 0.0 and v <= 1.0, "normalized [0..1] utility score for " + String(k))

	# 2. Positive-only inertia hysteresis boosts an active valid activity
	var sc_with_inertia := NPCBehaviorEngine.score_activities("c02", base_needs, 2, 14, "eat")
	check(float(sc_with_inertia["eat"]) > float(scores["eat"]), "inertia bonus boosts active positive activity")

	# 3. Inertia NEVER revives a vetoed (0.0) activity (cry/argue when calm)
	RelationshipSystem.set_emotion("c01", "neutral")
	var sc_calm := NPCBehaviorEngine.score_activities("c01", base_needs, 2, 14, "cry")
	check(is_equal_approx(float(sc_calm["cry"]), 0.0), "inertia never revives vetoed cry action when calm")

	# 4. Cook animation mapping fixed ("cook", not "clean")
	var cook_needs := {"hunger": 95, "energy": 95, "hygiene": 95, "social": 95, "stress": 0}
	var sc_cook := NPCBehaviorEngine.score_activities("c02", cook_needs, 2, 12, "cook")
	check(float(sc_cook["cook"]) > 0.0, "cook activity has positive score at lunch")

	# 5. Safe-area inset math handles punch-hole cutout & ignores empty rotation rect
	var insets := UITheme.compute_safe_area_insets(Rect2(60, 0, 2280, 1080), Rect2(0, 0, 2400, 1080), Vector2(1280, 720))
	check(insets.x == 32 and insets.z == 32 and insets.y == 0 and insets.w == 0, "safe-area inset scales cutout accurately")
	check(UITheme.compute_safe_area_insets(Rect2(0, 0, 0, 0), Rect2(0, 0, 2400, 1080), Vector2(1280, 720)) == Vector4i.ZERO, "safe-area ignores empty rect")

	# 6. Dialogue data validator (dialogue-systems skill): zero empty Malayalam lines
	var dlg_raw := FileAccess.get_file_as_string("res://data/dialogue/dialogue_ml.json")
	var dlg_data = JSON.parse_string(dlg_raw)
	check(dlg_data is Dictionary, "dialogue_ml.json parses cleanly")
	var empty_lines: int = 0
	var greetings_val = dlg_data.get("greetings", {})
	if greetings_val is Dictionary:
		for style_k in (greetings_val as Dictionary).keys():
			var gv = greetings_val[style_k]
			if gv is Array:
				for ln in gv:
					if String(ln).strip_edges() == "": empty_lines += 1
			elif String(gv).strip_edges() == "":
				empty_lines += 1
	for act in (dlg_data.get("responses", {}) as Dictionary).keys():
		var rv = dlg_data["responses"][act]
		if rv is Array:
			for ln in rv:
				if String(ln).strip_edges() == "": empty_lines += 1
		elif rv is Dictionary:
			for subk in (rv as Dictionary).keys():
				if rv[subk] is Array:
					for ln in rv[subk]:
						if String(ln).strip_edges() == "": empty_lines += 1
				elif String(rv[subk]).strip_edges() == "":
					empty_lines += 1
	for q in (dlg_data.get("observation_quiz", []) as Array):
		var qd := q as Dictionary
		if String(qd.get("q_ml", "")).strip_edges() == "": empty_lines += 1
		if (qd.get("options_ml", []) as Array).size() < 2: empty_lines += 1
	check(empty_lines == 0, "dialogue_ml.json has zero empty Malayalam lines")

	# 7. Cross-agent instruction files installed for Antigravity, Claude Code & Gemini CLI
	check(FileAccess.file_exists("res://AGENTS.md"), "AGENTS.md exists")
	check(FileAccess.file_exists("res://CLAUDE.md"), "CLAUDE.md exists")
	check(FileAccess.file_exists("res://GEMINI.md"), "GEMINI.md exists")
	return true

func test_v5_upgrade_pack_beehave_director_and_radar() -> bool:
	# 1. Beehave v2.9.3 plugin files & MIT license installed
	check(FileAccess.file_exists("res://addons/beehave/plugin.cfg"), "Beehave plugin.cfg installed")
	check(FileAccess.file_exists("res://assets/licenses/third_party/BEEHAVE_MIT.txt"), "Beehave MIT license stored")
	check(FileAccess.file_exists("res://UPGRADE_PACK_AUDIT_V5.md"), "UPGRADE_PACK_AUDIT_V5.md exists")

	# 2. Live BeehaveTree ticks emergency need branch & utility branch cleanly on an NPC
	GameState.reset_new_season()
	var npc := NPCController.new()
	add_child(npc)
	npc.setup("c02", ContestantRegistry.get_contestant("c02"), Vector3(0, 0, 0), 0)
	check(npc._bt != null and npc._bb != null, "BeehaveTree attached to NPCController")
	npc.needs["hunger"] = 10.0
	npc._bt.tick()
	check(String(npc._bb.get_value("bt_state", "")) == "urgent_eat", "Beehave emergency hunger triggers urgent_eat")
	check(npc.current_activity == "eat", "Beehave urgent_eat updates NPC current_activity")
	npc.needs["hunger"] = 90.0; npc.needs["energy"] = 90.0; npc.needs["hygiene"] = 90.0
	npc._bt.tick()
	check(String(npc._bb.get_value("bt_state", "")) == "utility_ai", "Beehave calm NPC delegates to normalized utility_ai")
	npc.queue_free()

	# 3. Reality-TV Director Camera cycles through all 5 modes cleanly
	var cam := ThirdPersonCamera.new()
	var seen_modes: Dictionary = {}
	for _i in range(5):
		var m: int = cam.cycle_director_mode()
		seen_modes[m] = cam.get_director_label_ml()
		check(String(seen_modes[m]).length() > 3, "Director cam label valid for mode " + str(m))
	check(seen_modes.size() == 5, "Director cam cycles through all 5 TV modes")
	cam.free()

	# 4. MiniMapRadar widget instantiates and updates safely
	var radar := MiniMapRadar.new()
	radar.update_radar(Vector3(1.0, 0.0, 2.0), 0.5, [Vector2(-1, -1), Vector2(3, 2)], "സ്വീകരണ മുറി")
	check(radar.npc_dots.size() == 2, "MiniMapRadar tracks active NPC dots")
	radar.free()
	return true

func test_v51_deep_qa_fixes() -> bool:
	# 1. PoolWaterBoundary solid collision exists (prevents walking through pool water)
	var h := HouseBuilder.new()
	h.build_house()
	var pool_col := h.get_node_or_null("PoolWaterBoundary") as StaticBody3D
	check(pool_col != null, "PoolWaterBoundary StaticBody3D exists")
	# 2. _make_mat() caches and reuses identical StandardMaterial3D objects
	var m1 := h._make_mat(Color(0.2, 0.4, 0.6), 0.5, 0.1)
	var m2 := h._make_mat(Color(0.2, 0.4, 0.6), 0.5, 0.1)
	check(m1 == m2, "HouseBuilder._make_mat caches identical materials")
	check(h._mat_cache.size() < 40, "HouseBuilder material cache stays compact for mobile GPU")
	h.free()

	# 3. Eliminated NPC disables physics & collision capsule (zero ghost collisions)
	var npc := NPCController.new()
	add_child(npc)
	npc.setup("c03", ContestantRegistry.get_contestant("c03"), Vector3(1, 0, 1), 0)
	npc.set_eliminated()
	check(not npc.visible, "Eliminated NPC hidden")
	check(not npc.is_physics_processing(), "Eliminated NPC stops physics processing")
	check(npc.global_position.y < -20.0, "Eliminated NPC moved clear of play area")
	npc.queue_free()

	# 4. Beehave global debugger capture guard prevents unregister errors
	var gd_txt := FileAccess.get_file_as_string("res://addons/beehave/debug/global_debugger.gd")
	check(gd_txt.find("EngineDebugger.is_active()") >= 0, "Beehave global_debugger guarded by EngineDebugger.is_active()")
	return true


