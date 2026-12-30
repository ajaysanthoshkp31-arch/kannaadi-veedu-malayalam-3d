# res://tests/test_ui_layout.gd
# Adapted from .agents/skills/godot-ui-control/SKILL.md Pattern 4.
# Run: godot --headless --path . --script res://tests/test_ui_layout.gd
extends SceneTree

const SIZES: Array[Vector2i] = [
	Vector2i(1280, 720),   # 16:9 baseline landscape
	Vector2i(1600, 720),   # 20:9 modern Android phone
	Vector2i(1280, 960),   # 4:3 Android tablet
]

const SCENES: Array[String] = [
	"res://scenes/main/MainMenu.tscn",
	"res://scenes/main/CharacterCreator.tscn",
]

func _initialize() -> void:
	var failed: int = 0
	var checked: int = 0
	for scene_path in SCENES:
		for sz in SIZES:
			var vp := SubViewport.new()
			vp.size = sz
			root.add_child(vp)
			var inst: Node = load(scene_path).instantiate()
			vp.add_child(inst)
			await process_frame
			await process_frame
			var screen := Rect2(Vector2.ZERO, Vector2(sz)).grow(2.0)
			for node in inst.find_children("*", "Button", true, false):
				var b := node as Button
				if not b.is_visible_in_tree():
					continue
				if _is_inside_scroll(b):
					continue
				checked += 1
				var r := b.get_global_rect()
				if not screen.encloses(r):
					failed += 1
					push_error("OFF-SCREEN BUTTON in %s @ %s: '%s' rect=%s" % [scene_path, sz, b.text, r])
			vp.free()
	print("UI LAYOUT RESULTS: %d visible buttons checked across %d sizes, %d failed" % [checked, SIZES.size(), failed])
	quit(1 if failed > 0 else 0)

func _is_inside_scroll(n: Node) -> bool:
	var p := n.get_parent()
	while p != null:
		if p is ScrollContainer:
			return true
		p = p.get_parent()
	return false
