extends Node
## v2.0 100% deterministic, transparent participant-vote nomination, eviction & finale engine.
## Zero randomness. Zero hidden player protection. Records exact Malayalam reasons per vote!

var voting_history: Array[Dictionary] = []

func reset_history() -> void:
	voting_history.clear()

func compute_ai_nomination(voter_id: String, eligible_ids: Array[String]) -> String:
	var best_target: String = ""
	var best_score: float = -999999.0
	for tid in eligible_ids:
		if tid == voter_id: continue
		var score: float = RelationshipSystem.compute_nomination_hostility(voter_id, tid)
		if score > best_score or (is_equal_approx(score, best_score) and (best_target == "" or tid < best_target)):
			best_score = score; best_target = tid
	return best_target

func compute_all_nominations(player_nomination_id: String, eligible_ids: Array[String], nominees_count: int = 3) -> Dictionary:
	var ballots: Dictionary = {}
	var reasons: Dictionary = {}
	var totals: Dictionary = {}
	for cid in eligible_ids: totals[cid] = 0

	for voter_id in eligible_ids:
		var pick: String = ""
		if voter_id == GameState.PLAYER_ID and player_nomination_id != "" and player_nomination_id != GameState.PLAYER_ID and eligible_ids.has(player_nomination_id):
			pick = player_nomination_id
			reasons[voter_id] = "നിങ്ങളുടെ നേരിട്ടുള്ള നാമനിർദ്ദേശം"
		else:
			pick = compute_ai_nomination(voter_id, eligible_ids)
			reasons[voter_id] = RelationshipSystem.explain_nomination_reason_ml(voter_id, pick)
		if pick != "" and pick != voter_id and eligible_ids.has(pick):
			ballots[voter_id] = pick
			totals[pick] = int(totals[pick]) + 1

	var ranked: Array[String] = eligible_ids.duplicate()
	ranked.sort_custom(func(a: String, b: String) -> bool:
		var va: int = int(totals[a]); var vb: int = int(totals[b])
		if va != vb: return va > vb
		var sa: float = RelationshipSystem.get_average_peer_standing(a, eligible_ids)
		var sb: float = RelationshipSystem.get_average_peer_standing(b, eligible_ids)
		if not is_equal_approx(sa, sb): return sa < sb
		return a < b
	)
	var count: int = mini(nominees_count, maxi(2, ranked.size() - 1))
	var nominees: Array[String] = []
	for i in range(mini(count, ranked.size())): nominees.append(ranked[i])
	return {"ballots": ballots, "reasons": reasons, "totals": totals, "nominees": nominees}

func compute_ai_eviction_vote(voter_id: String, nominee_ids: Array[String]) -> String:
	var best_target: String = ""
	var best_score: float = -999999.0
	for nid in nominee_ids:
		if nid == voter_id: continue
		var score: float = RelationshipSystem.compute_nomination_hostility(voter_id, nid)
		if score > best_score or (is_equal_approx(score, best_score) and (best_target == "" or nid < best_target)):
			best_score = score; best_target = nid
	return best_target

func resolve_eviction_round(
	day: int, player_vote_id: String, eligible_voters: Array[String],
	nominee_ids: Array[String], nomination_result: Dictionary = {}, apply_state_changes: bool = true
) -> Dictionary:
	var ballots: Dictionary = {}
	var reasons: Dictionary = {}
	var totals: Dictionary = {}
	for nid in nominee_ids: totals[nid] = 0

	for voter_id in eligible_voters:
		if not GameState.is_active(voter_id) and apply_state_changes: continue
		var pick: String = ""
		if voter_id == GameState.PLAYER_ID and player_vote_id != "" and player_vote_id != GameState.PLAYER_ID and nominee_ids.has(player_vote_id):
			pick = player_vote_id
			reasons[voter_id] = "നിങ്ങളുടെ എവിക്ഷൻ വോട്ട്"
		else:
			pick = compute_ai_eviction_vote(voter_id, nominee_ids)
			reasons[voter_id] = RelationshipSystem.explain_nomination_reason_ml(voter_id, pick)
		if pick != "" and pick != voter_id and nominee_ids.has(pick):
			ballots[voter_id] = pick
			totals[pick] = int(totals[pick]) + 1

	var max_votes: int = -1
	var tied: Array[String] = []
	for nid in nominee_ids:
		var v: int = int(totals[nid])
		if v > max_votes: max_votes = v; tied = [nid]
		elif v == max_votes: tied.append(nid)

	var evicted_id: String = ""
	var tie_break_used: bool = false
	var tie_break_ballots: Dictionary = {}
	var tie_break_totals: Dictionary = {}
	var tie_break_reason_ml: String = ""

	if tied.size() == 1:
		evicted_id = tied[0]
	else:
		tie_break_used = true
		AudioManager.play_voice("host_tiebreak", 1.0)
		for tid in tied: tie_break_totals[tid] = 0
		for voter_id in eligible_voters:
			if tied.has(voter_id): continue
			var pick2: String = compute_ai_eviction_vote(voter_id, tied)
			if pick2 != "" and pick2 != voter_id:
				tie_break_ballots[voter_id] = pick2
				tie_break_totals[pick2] = int(tie_break_totals[pick2]) + 1
		var max_tb: int = -1; var tied2: Array[String] = []
		for tid in tied:
			var tv: int = int(tie_break_totals[tid])
			if tv > max_tb: max_tb = tv; tied2 = [tid]
			elif tv == max_tb: tied2.append(tid)
		if tied2.size() == 1:
			evicted_id = tied2[0]
			tie_break_reason_ml = "സമനില പരിഹരിക്കാൻ മറ്റ് വീട്ടുകാരുടെ പ്രത്യേക ടൈ-ബ്രേക്ക് വോട്ടെടുപ്പ് നടത്തി."
		else:
			var worst_standing: float = 999999.0; tied2.sort()
			for tid in tied2:
				var st: float = RelationshipSystem.get_average_peer_standing(tid, eligible_voters)
				if st < worst_standing: worst_standing = st; evicted_id = tid
			tie_break_reason_ml = "ടൈ-ബ്രേക്ക് വോട്ടും സമനിലയായതിനാൽ ഏറ്റവും കുറഞ്ഞ സൗഹൃദ-ബഹുമാന നിലയുള്ള മത്സരാർത്ഥി പുറത്തായി."

	var record: Dictionary = {
		"day": day,
		"nomination_ballots": nomination_result.get("ballots", {}).duplicate(true),
		"nomination_reasons": nomination_result.get("reasons", {}).duplicate(true),
		"nomination_totals": nomination_result.get("totals", {}).duplicate(true),
		"nominees": nominee_ids.duplicate(),
		"eviction_ballots": ballots,
		"eviction_reasons": reasons,
		"eviction_totals": totals,
		"tie_break_used": tie_break_used,
		"tie_break_ballots": tie_break_ballots,
		"tie_break_totals": tie_break_totals,
		"tie_break_reason_ml": tie_break_reason_ml,
		"evicted_id": evicted_id,
		"evicted_name_ml": ContestantRegistry.get_display_name(evicted_id),
		"remaining_count": eligible_voters.size() - 1
	}

	if apply_state_changes and evicted_id != "":
		var nom_b: Dictionary = nomination_result.get("ballots", {})
		for vid in nom_b.keys():
			RelationshipSystem.apply_event(String(vid), String(nom_b[vid]), "nominated_me", day, true)
			RelationshipSystem.check_and_break_promise(String(vid), String(nom_b[vid]), day)
		for vid in ballots.keys():
			RelationshipSystem.apply_event(String(vid), String(ballots[vid]), "voted_against_me", day, true)
			RelationshipSystem.check_and_break_promise(String(vid), String(ballots[vid]), day)
		var reason: String = "ഏറ്റവും കൂടുതൽ എവിക്ഷൻ വോട്ട് (%d വോട്ട്)" % int(totals.get(evicted_id, 0))
		if tie_break_used: reason += " [ടൈ-ബ്രേക്ക്]"
		GameState.eliminate_contestant(evicted_id, day, reason)
		SeasonManager.log_house_event("ദിവസം %d പുറത്താക്കൽ: %s (%s)" % [day, ContestantRegistry.get_nickname(evicted_id), reason])
		voting_history.append(record)
	return record

func resolve_finale_winner(player_vote_id: String, finalist_ids: Array[String], all_voter_ids: Array[String]) -> Dictionary:
	var ballots: Dictionary = {}; var totals: Dictionary = {}
	for fid in finalist_ids: totals[fid] = 0
	for voter_id in all_voter_ids:
		var pick: String = ""
		if voter_id == GameState.PLAYER_ID and player_vote_id != "" and player_vote_id != GameState.PLAYER_ID and finalist_ids.has(player_vote_id):
			pick = player_vote_id
		else:
			var best_score: float = -999999.0
			for fid in finalist_ids:
				if fid == voter_id: continue
				var sc: float = RelationshipSystem.compute_jury_score(voter_id, fid)
				if sc > best_score or (is_equal_approx(sc, best_score) and (pick == "" or fid < pick)):
					best_score = sc; pick = fid
		if pick != "" and pick != voter_id:
			ballots[voter_id] = pick; totals[pick] = int(totals[pick]) + 1

	var best_votes: int = -1; var winner_id: String = ""
	var sorted_f: Array[String] = finalist_ids.duplicate(); sorted_f.sort()
	for fid in sorted_f:
		var v: int = int(totals[fid])
		if v > best_votes: best_votes = v; winner_id = fid
		elif v == best_votes and RelationshipSystem.get_average_peer_standing(fid, all_voter_ids) > RelationshipSystem.get_average_peer_standing(winner_id, all_voter_ids):
			winner_id = fid

	GameState.season_winner_id = winner_id
	var record: Dictionary = {
		"day": 10, "type": "finale", "finalists": finalist_ids.duplicate(),
		"ballots": ballots, "totals": totals,
		"winner_id": winner_id, "winner_name_ml": ContestantRegistry.get_display_name(winner_id)
	}
	voting_history.append(record)
	return record

func to_dict() -> Dictionary:
	return {"voting_history": voting_history.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	voting_history.clear()
	for item in data.get("voting_history", []):
		if typeof(item) == TYPE_DICTIONARY: voting_history.append(item)
