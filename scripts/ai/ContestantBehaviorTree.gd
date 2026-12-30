class_name ContestantBehaviorTree
extends RefCounted
## v5.0 Beehave (v2.9.3, MIT) reactive behavior tree builder for Kannaadi Veedu contestants.
## Uses MANUAL process_thread so NPCController ticks on a staggered mobile-friendly cadence.

class IsTalkingToPlayer extends ConditionLeaf:
	func tick(actor: Node, _bb: Blackboard) -> int:
		return SUCCESS if bool(actor.get("_talking_to_player")) else FAILURE

class HoldConversation extends ActionLeaf:
	func tick(_actor: Node, bb: Blackboard) -> int:
		bb.set_value("bt_state", "talk_player")
		return SUCCESS

class HasOverrideReaction extends ConditionLeaf:
	func tick(actor: Node, _bb: Blackboard) -> int:
		return SUCCESS if float(actor.get("_override_timer")) > 0.0 else FAILURE

class PlayOverrideReaction extends ActionLeaf:
	func tick(_actor: Node, bb: Blackboard) -> int:
		bb.set_value("bt_state", "override_reaction")
		return SUCCESS

class HasEmergencyNeed extends ConditionLeaf:
	func tick(actor: Node, bb: Blackboard) -> int:
		var needs: Dictionary = actor.get("needs")
		if float(needs.get("hunger", 100.0)) < 25.0:
			bb.set_value("urgent_activity", "eat")
			return SUCCESS
		if float(needs.get("energy", 100.0)) < 22.0:
			bb.set_value("urgent_activity", "sleep")
			return SUCCESS
		if float(needs.get("hygiene", 100.0)) < 20.0:
			bb.set_value("urgent_activity", "shower")
			return SUCCESS
		return FAILURE

class PickUrgentGoal extends ActionLeaf:
	func tick(actor: Node, bb: Blackboard) -> int:
		var act: String = String(bb.get_value("urgent_activity", "eat"))
		bb.set_value("bt_state", "urgent_" + act)
		actor.call("_apply_activity_choice", act)
		return SUCCESS

class PickUtilityActivity extends ActionLeaf:
	func tick(actor: Node, bb: Blackboard) -> int:
		bb.set_value("bt_state", "utility_ai")
		actor.call("_pick_next_goal")
		return SUCCESS

static func attach_to(npc: Node) -> Dictionary:
	var bb := Blackboard.new()
	bb.name = "BeehaveBlackboard"
	npc.add_child(bb)

	var tree := BeehaveTree.new()
	tree.name = "ContestantBT"
	tree.process_thread = BeehaveTree.ProcessThread.MANUAL
	tree.actor = npc
	tree.blackboard = bb

	var root := SelectorReactiveComposite.new()
	root.name = "RootPriority"

	var seq_talk := SequenceComposite.new(); seq_talk.name = "TalkBranch"
	seq_talk.add_child(IsTalkingToPlayer.new())
	seq_talk.add_child(HoldConversation.new())
	root.add_child(seq_talk)

	var seq_react := SequenceComposite.new(); seq_react.name = "ReactionBranch"
	seq_react.add_child(HasOverrideReaction.new())
	seq_react.add_child(PlayOverrideReaction.new())
	root.add_child(seq_react)

	var seq_urgent := SequenceComposite.new(); seq_urgent.name = "EmergencyNeedBranch"
	seq_urgent.add_child(HasEmergencyNeed.new())
	seq_urgent.add_child(PickUrgentGoal.new())
	root.add_child(seq_urgent)

	root.add_child(PickUtilityActivity.new())

	tree.add_child(root)
	npc.add_child(tree)
	return {"tree": tree, "blackboard": bb}
