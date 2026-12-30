class_name MiniMapRadar
extends Control
## v5.0 Lightweight procedural 2D house floor-plan radar (from target_gameplay_visual_generated.png).
## Draws all house zones, player position/heading, and active NPC dots with zero textures.

const WORLD_MIN := Vector2(-21.0, -18.0)
const WORLD_MAX := Vector2(21.0, 26.0)

var player_pos: Vector3 = Vector3.ZERO
var player_yaw_rad: float = 0.0
var npc_dots: Array = [] # Array of Vector2 (x, z)
var current_loc_ml: String = "സ്വീകരണ മുറി"

const ZONE_RECTS := [
	[Rect2(-20, -17, 12, 10), Color(0.28, 0.22, 0.36, 0.72)], # Bedroom A
	[Rect2(-8, -17, 12, 10), Color(0.22, 0.28, 0.36, 0.72)],  # Bedroom B
	[Rect2(4, -17, 8, 10), Color(0.18, 0.38, 0.42, 0.72)],    # Bathroom
	[Rect2(12, -17, 8, 10), Color(0.45, 0.16, 0.22, 0.78)],   # Confession
	[Rect2(-20, -7, 10, 12), Color(0.36, 0.28, 0.18, 0.74)],  # Kitchen
	[Rect2(-10, -7, 20, 13), Color(0.12, 0.40, 0.42, 0.80)],  # Living Room
	[Rect2(10, -7, 10, 13), Color(0.30, 0.22, 0.44, 0.74)],   # Activity Arena
	[Rect2(-20, 5, 10, 12), Color(0.32, 0.24, 0.16, 0.70)],   # Dining
	[Rect2(-10, 6, 18, 11), Color(0.14, 0.34, 0.20, 0.72)],   # Garden
	[Rect2(10, 6, 10, 11), Color(0.08, 0.46, 0.62, 0.82)],    # Pool
	[Rect2(-20, 17, 40, 8), Color(0.26, 0.20, 0.16, 0.68)],   # Stage / Nomination
]

func _init() -> void:
	custom_minimum_size = Vector2(126, 126)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update_radar(p_pos: Vector3, yaw_r: float, dots: Array, loc_ml: String) -> void:
	player_pos = p_pos
	player_yaw_rad = yaw_r
	npc_dots = dots
	current_loc_ml = loc_ml
	queue_redraw()

func _world_to_map(wx: float, wz: float, pad: float, inner: float) -> Vector2:
	var nx: float = clampf((wx - WORLD_MIN.x) / (WORLD_MAX.x - WORLD_MIN.x), 0.0, 1.0)
	var nz: float = clampf((wz - WORLD_MIN.y) / (WORLD_MAX.y - WORLD_MIN.y), 0.0, 1.0)
	return Vector2(pad + nx * inner, pad + nz * inner)

func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var c := Vector2(s * 0.5, s * 0.5)
	var r: float = s * 0.48
	# Dark translucent circular radar bezel
	draw_circle(c, r, Color(0.04, 0.06, 0.10, 0.88))
	var pad: float = s * 0.14
	var inner: float = s - pad * 2.0
	for z in ZONE_RECTS:
		var zr: Rect2 = z[0]
		var p1 := _world_to_map(zr.position.x, zr.position.y, pad, inner)
		var p2 := _world_to_map(zr.end.x, zr.end.y, pad, inner)
		draw_rect(Rect2(p1, p2 - p1), z[1], true)
		draw_rect(Rect2(p1, p2 - p1), Color(0.95, 0.85, 0.55, 0.18), false, 1.0)
	# Active NPC dots (warm coral/amber)
	for d in npc_dots:
		var dp: Vector2 = d
		var mp := _world_to_map(dp.x, dp.y, pad, inner)
		if mp.distance_to(c) <= r - 4.0:
			draw_circle(mp, 2.5, Color(1.0, 0.68, 0.28, 0.92))
	# Player marker (bright teal with heading tick)
	var pp := _world_to_map(player_pos.x, player_pos.z, pad, inner)
	if pp.distance_to(c) <= r - 4.0:
		var fwd := Vector2(-sin(player_yaw_rad), -cos(player_yaw_rad))
		draw_line(pp, pp + fwd * 8.0, Color(0.98, 0.95, 0.62, 1.0), 2.0)
		draw_circle(pp, 4.0, Color(0.22, 0.95, 0.88, 1.0))
		draw_arc(pp, 4.8, 0.0, TAU, 12, Color(1, 1, 1, 0.9), 1.2)
	# Crisp gold radar ring
	draw_arc(c, r, 0.0, TAU, 48, Color(0.96, 0.72, 0.26, 0.78), 2.0)
