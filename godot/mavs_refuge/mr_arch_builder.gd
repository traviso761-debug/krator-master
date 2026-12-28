class_name MavsRefugeArchBuilder
extends RefCounted
## Builds all 79 Canopy Platforms, 82 Catenary Rope Bridges, 4 Helical Trunk Spirals,
## 3 Working Multi-Stop Longcrawler Baobab Trunk Lifts (`AnimatableBody3D`), Hero Landmarks
## (`Council Chamber`, `Mav's Crown` Rain Canopy, `The Silk Loft` Dye Works, `The Rookery`),
## Tribal-Trademarked Walkable Deck Buildings, 8 Ground Precincts, 4 Seasonal `KCAMP` Clan Grounds,
## and the Fenced Yuni Geomancer Licensed Oil Enclave (`yuni.oil.mavs`).

const KTownStanding := preload("res://krator/sim/town/ktown_standing.gd")

var canopy_door_rig: Dictionary = {}
var ground_br_city: Node3D = null
var clan_camp_tent_nodes: Array[Node3D] = []
var geomancer_oil_city: Node3D = null

var lifts_runtime: Array[Dictionary] = []
var _indoor_lights: Array[OmniLight3D] = []
var _lantern_lights: Array[OmniLight3D] = []
var _light_tick_acc: float = 99.0
var occ_window_mm: MultiMesh = null
var _occ_win_records: Array[Dictionary] = []
var room_lights: Dictionary = {}

var stats: Dictionary = {
	"platforms_built": 0,
	"bridges_built": 0,
	"spirals_built": 0,
	"working_lifts": 0,
	"deck_buildings": 0,
	"lower_rooms": 0,
	"interior_halls": 0,
	"occupancy_windows": 0,
	"ground_br_lots": 0,
	"geomancer_lots": 0,
	"doors_total": 0,
	"decals_placed": 0,
	"rain_ripple_sheets": 0,
}


func build_all(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	canopy_root: Node3D,
	outskirts_root: Node3D,
	interiors_root: Node3D
) -> void:
	canopy_door_rig = KratorKitDoors.create_rig(canopy_root, "CanopyDoors")

	_build_platforms_stairs_and_rooms(layout, mat_lib, interiors, canopy_root, interiors_root)
	_build_rope_bridges(layout, mat_lib, interiors, canopy_root)
	_build_spirals_and_working_lifts(layout, mat_lib, canopy_root)
	_build_hero_landmarks(layout, mat_lib, interiors, canopy_root)
	_build_ground_precincts_camps_and_oil_enclave(layout, mat_lib, interiors, outskirts_root, interiors_root)
	_build_decal_stains_and_rain_ripples(layout, mat_lib, canopy_root, outskirts_root)

	interiors.furnish_roost_bays_and_courtyards(layout)
	interiors.commit_batches(interiors_root)
	KratorKitDoors.set_all_open(canopy_door_rig, 0.88, true)

	var c_doors: int = (canopy_door_rig.get("doors", []) as Array).size()
	var br_doors: int = 0
	if ground_br_city != null and ground_br_city.has_meta("door_rig"):
		br_doors = ((ground_br_city.get_meta("door_rig") as Dictionary).get("doors", []) as Array).size()
	var oil_doors: int = 0
	if geomancer_oil_city != null and geomancer_oil_city.has_meta("door_rig"):
		oil_doors = ((geomancer_oil_city.get_meta("door_rig") as Dictionary).get("doors", []) as Array).size()
	stats["doors_total"] = c_doors + br_doors + oil_doors


func step_architecture(dt: float, cam_pos: Vector3, sun_alt_rad: float, time_sec: float, lighting_off: bool = false) -> void:
	_step_working_lifts(dt)
	KratorKitDoors.tick(canopy_door_rig, dt)
	if ground_br_city != null and cam_pos.y < 110.0:
		KratorMultikitCity.update_doors(ground_br_city, dt)
	if geomancer_oil_city != null and Vector2(cam_pos.x + 1060.0, cam_pos.z + 110.0).length() < 260.0:
		KratorMultikitCity.update_doors(geomancer_oil_city, dt)

	_light_tick_acc += dt
	if _light_tick_acc < 0.12:
		return
	_light_tick_acc = 0.0

	if ground_br_city != null and cam_pos.y < 160.0:
		var br_mode: String = KratorKitLighting.MODE_OFF if lighting_off else KratorKitLighting.MODE_TRADITIONAL
		KratorMultikitCity.update_lighting(ground_br_city, cam_pos, sun_alt_rad, br_mode, time_sec)
	if geomancer_oil_city != null and Vector2(cam_pos.x + 1060.0, cam_pos.z + 110.0).length() < 480.0:
		var oil_mode: String = KratorKitLighting.MODE_OFF if lighting_off else KratorKitLighting.MODE_ELECTRIFIED
		KratorMultikitCity.update_lighting(geomancer_oil_city, cam_pos, sun_alt_rad, oil_mode, time_sec)

	# Distance-culled canopy interior & dusk lantern lights (`< 16` active OmniLights at any pose for 60+ FPS!)
	var night_k: float = 0.0 if lighting_off else clampf((0.25 - sun_alt_rad) / 0.35, 0.0, 1.0)
	for ol: OmniLight3D in _indoor_lights:
		if not is_instance_valid(ol):
			continue
		var occ_k: float = float(ol.get_meta("occ_lit", 1.0))
		var day_indoor_k: float = maxf(0.28, night_k) if occ_k > 0.05 else 0.0
		var d: float = ol.global_position.distance_to(cam_pos)
		var vis: bool = (not lighting_off) and occ_k > 0.04 and d < 92.0
		ol.visible = vis
		if vis:
			var fade: float = 1.0 - clampf((d - 64.0) / 28.0, 0.0, 1.0)
			ol.light_energy = float(ol.get_meta("base_energy", 1.15)) * fade * occ_k * day_indoor_k

	for ll: OmniLight3D in _lantern_lights:
		if not is_instance_valid(ll):
			continue
		var d2: float = ll.global_position.distance_to(cam_pos)
		var vis2: bool = (night_k > 0.04) and d2 < 125.0
		ll.visible = vis2
		if vis2:
			var fade2: float = (1.0 - clampf((d2 - 85.0) / 40.0, 0.0, 1.0)) * night_k
			ll.light_energy = float(ll.get_meta("base_energy", 1.25)) * fade2


func _ensure_room_light_entry(room_id: String, kind_s: String) -> Dictionary:
	if not room_lights.has(room_id):
		var h_i: int = int(room_id.hash()) & 0x7fffffff
		room_lights[room_id] = {
			"id": room_id,
			"kind": kind_s,
			"win_indices": [],
			"omnis": [],
			"lit": -1.0,
			"warm": float(h_i % 997) / 997.0,
			"phase": float((h_i / 13) % 991) / 991.0,
		}
	return room_lights[room_id] as Dictionary


func _record_occupancy_window(room_id: String, kind_s: String, wpos: Vector3, right_v: Vector3, out_n: Vector3, ww: float, wh: float) -> void:
	var rec_d: Dictionary = _ensure_room_light_entry(room_id, kind_s)
	var idx: int = _occ_win_records.size()
	(rec_d["win_indices"] as Array).append(idx)
	var rx: Vector3 = right_v.normalized() * ww
	var ry: Vector3 = Vector3.UP * wh
	var rz: Vector3 = out_n.normalized() * 0.08
	_occ_win_records.append({
		"xf": Transform3D(Basis(rx, ry, rz), wpos),
		"room_id": room_id,
	})


func _commit_occupancy_windows(parent: Node3D, node_name: String, mat: Material) -> void:
	stats["occupancy_windows"] = _occ_win_records.size()
	if _occ_win_records.is_empty():
		return
	var bm := BoxMesh.new()
	bm.size = Vector3.ONE
	occ_window_mm = MultiMesh.new()
	occ_window_mm.transform_format = MultiMesh.TRANSFORM_3D
	occ_window_mm.use_custom_data = true
	occ_window_mm.mesh = bm
	occ_window_mm.instance_count = _occ_win_records.size()
	for i: int in range(_occ_win_records.size()):
		var wr: Dictionary = _occ_win_records[i]
		var rd: Dictionary = room_lights[str(wr["room_id"])]
		occ_window_mm.set_instance_transform(i, wr["xf"] as Transform3D)
		occ_window_mm.set_instance_custom_data(i, Color(0.0, float(rd["warm"]), float(rd["phase"]), 1.0))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = occ_window_mm
	mmi.material_override = mat
	mmi.layers = 3
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)


func apply_room_occupancy_lights(room_states: Dictionary, lighting_off: bool = false, snap: bool = false, dt: float = 0.25) -> Dictionary:
	var lit_rooms: int = 0
	var dark_rooms: int = 0
	var alpha: float = 1.0 if snap else clampf(dt * 4.2, 0.12, 1.0)
	for rid_v: Variant in room_lights.keys():
		var rid: String = str(rid_v)
		var rd: Dictionary = room_lights[rid]
		var target_lit: float = 0.0 if lighting_off else clampf(float(room_states.get(rid, 0.0)), 0.0, 1.0)
		var prev_lit: float = float(rd["lit"])
		var next_lit: float = target_lit if prev_lit < 0.0 else lerpf(prev_lit, target_lit, alpha)
		if next_lit >= 0.25:
			lit_rooms += 1
		else:
			dark_rooms += 1
		if absf(next_lit - prev_lit) > 0.008:
			rd["lit"] = next_lit
			if occ_window_mm != null:
				var warm_f: float = float(rd["warm"])
				var phase_f: float = float(rd["phase"])
				for wi_v: Variant in (rd["win_indices"] as Array):
					occ_window_mm.set_instance_custom_data(int(wi_v), Color(next_lit, warm_f, phase_f, 1.0))
			for ol_v: Variant in (rd["omnis"] as Array):
				if ol_v is OmniLight3D and is_instance_valid(ol_v):
					(ol_v as OmniLight3D).set_meta("occ_lit", next_lit)
	return {"lit_rooms": lit_rooms, "dark_rooms": dark_rooms}


func try_interact_lift_or_door(world_pos: Vector3) -> String:
	# 1. Check nearby working Baobab Trunk Lift stops (`[E]` summons lift or advances to next stop!)
	for lf_r: Dictionary in lifts_runtime:
		var lx: float = float(lf_r["x"])
		var lz: float = float(lf_r["z"])
		if Vector2(world_pos.x - lx, world_pos.z - lz).length() < 11.5:
			var stops: Array = lf_r["stops"]
			var best_si: int = 0
			var best_dy: float = 1e9
			for si: int in range(stops.size()):
				var sy: float = float((stops[si] as Dictionary)["y"])
				var dy: float = absf(world_pos.y - sy)
				if dy < best_dy:
					best_dy = dy
					best_si = si
			var cur_y: float = float(lf_r["cur_y"])
			var target_si: int = best_si
			if absf(cur_y - float((stops[best_si] as Dictionary)["y"])) < 1.2:
				target_si = (best_si + 1) % stops.size()
			lf_r["target_idx"] = target_si
			lf_r["state"] = "moving"
			var st_lbl: String = str((stops[target_si] as Dictionary)["label"])
			return "%s -> %s" % [str(lf_r["name"]), st_lbl]

	# 2. Check nearby swinging doors (`canopy_door_rig`, `ground_br_city`, `geomancer_oil_city`)
	var rigs: Array[Dictionary] = [canopy_door_rig]
	if ground_br_city != null and ground_br_city.has_meta("door_rig"):
		rigs.append(ground_br_city.get_meta("door_rig") as Dictionary)
	if geomancer_oil_city != null and geomancer_oil_city.has_meta("door_rig"):
		rigs.append(geomancer_oil_city.get_meta("door_rig") as Dictionary)
	for rg: Dictionary in rigs:
		var toggled: Dictionary = KratorKitDoors.toggle_nearest(rg, world_pos, 4.2)
		if not toggled.is_empty():
			return "Toggled door"
	return ""


# ---------------------------------------------------------------------------
# 1. All 79 Canopy Platforms, Radial Stairs, Lower Galleries/Rooms & Deck Lots
# ---------------------------------------------------------------------------
## A level's ring in parts, going round: its `n_seg` sectors, and in a large deck the sectors a stair goes down through cut again at the stair's own edges
## (`angA`, `angB`), so that the opening is as broad as the stair with its handrails, at whatever angle the stair stands. (In a small platform at the stair's
## middle: so no part has the opening all inside it.)
## A part has its borders `a0`, `a1` and those of the sector it is of, `s0`, `s1`.
static func _ring_parts(p: Dictionary, k: int, n_seg: int) -> Array[Dictionary]:
	var cuts: Array[float] = []
	if k < (p["levels"] as Array).size() - 1:
		for bv: Variant in p["bays"]:
			if not bool(p.get("main", false)):
				cuts.append(fposmod(float((bv as Dictionary)["ang"]), TAU))
				continue
			var st: Dictionary = MavsRefugeLayout.stair_of(p, float((bv as Dictionary)["ang"]), k)
			cuts.append(fposmod(float(st["angA"]), TAU))
			cuts.append(fposmod(float(st["angB"]), TAU))
	cuts.sort()
	var parts: Array[Dictionary] = []
	for s_i: int in range(n_seg):
		var s0: float = float(s_i) / float(n_seg) * TAU
		var s1: float = float(s_i + 1) / float(n_seg) * TAU
		var a0: float = s0
		for cut: float in cuts:
			if cut > a0 + 1e-4 and cut < s1 - 1e-4:
				parts.append({"a0": a0, "a1": cut, "s0": s0, "s1": s1})
				a0 = cut
		parts.append({"a0": a0, "a1": s1, "s0": s0, "s1": s1})
	return parts


## The point of a ring at radius `r` on the border `a` of one of its parts. A cut inside a sector lies on the straight edge between the sector's own borders,
## so it moves neither the rim with its ropes nor the bands beside it.
static func _ring_xz(p: Dictionary, pt: Dictionary, r: float, a: float) -> Vector2:
	var s0: float = pt["s0"]
	var s1: float = pt["s1"]
	if a == s0 or a == s1:
		return MavsRefugeLayout.plat_xz(p, r, a)
	return MavsRefugeLayout.plat_xz(p, r, s0).lerp(MavsRefugeLayout.plat_xz(p, r, s1), sin(a - s0) / (sin(a - s0) + sin(s1 - a)))


## Whether a part of a large deck's ring lies over a stair: it is cut at the stair's edges, so it does all or not at all.
## (A small platform has its opening from MavsRefugeLayout.small_opening)
static func _sector_in_stairwell(p: Dictionary, k: int, a_mid: float, r_in: float, r_out: float) -> bool:
	var levels: Array = p["levels"]
	if k >= levels.size() - 1 or not bool(p.get("main", false)):
		return false
	for bv: Variant in p["bays"]:
		var st: Dictionary = MavsRefugeLayout.stair_of(p, float((bv as Dictionary)["ang"]), k)
		var sc: float = 0.5 * (float(st["angA"]) + float(st["angB"]))
		var half_a: float = 0.5 * absf(float(st["angB"]) - float(st["angA"]))
		if MavsRefugeLayout.ang_dist(a_mid, sc) < half_a:
			if r_out > float(st["rBot"]) + 0.15 and r_in < float(st["rTop"]) - 0.15:
				return true
	return false


## The landing of the flight that comes down to level `k` of a large deck, over the part `pt` of the ring. All flights of a bay stand under one another, so the foot
## of one is in the opening over the next: planks level with the floor, from side to side of that opening. They go on to its inner end where that is near;
## over the long last stairs, which reach further in, they are 1.2 m deep and the opening goes on behind them.
static func _add_foot_landing(p: Dictionary, k: int, pt: Dictionary, deck_st: SurfaceTool, trim_st: SurfaceTool, col_deck_tris: SurfaceTool) -> void:
	var y: float = float(((p["levels"] as Array)[k] as Dictionary)["y"])
	var foot_r: float = float(MavsRefugeLayout.stair_of(p, 0.0, k - 1)["rBot"])
	var end_r: float = float(MavsRefugeLayout.stair_of(p, 0.0, k)["rBot"])
	var to_end: bool = foot_r - end_r < 3.2
	var q: Array[Vector3] = []
	for r: float in [end_r if to_end else foot_r - 1.2, foot_r + 0.3]:
		for a: float in [float(pt["a0"]), float(pt["a1"])]:
			var c2: Vector2 = _ring_xz(p, pt, r, a)
			q.append(Vector3(c2.x, y, c2.y))
	var out2: Vector2 = MavsRefugeLayout.plat_out_dir(p, 0.5 * (float(pt["s0"]) + float(pt["s1"])))
	_lay_landing(q, Vector3(out2.x, 0.0, out2.y), to_end, deck_st, trim_st, col_deck_tris)


## A landing's planks: `q` its inner edge from side to side, then its outer edge the same way; `out3` outwards. `to_end`: the inner edge is against the slab
static func _lay_landing(q: Array[Vector3], out3: Vector3, to_end: bool, deck_st: SurfaceTool, trim_st: SurfaceTool, col_deck_tris: SurfaceTool) -> void:
	var dn := Vector3(0.0, -0.2, 0.0)
	var uv: Array[Vector2] = [Vector2(0.0, 0.0), Vector2(1.0, 0.0), Vector2(1.0, 0.4), Vector2(0.0, 0.4)]          # (its timber is laid by the metre of the world)
	for st: SurfaceTool in [deck_st, col_deck_tris]:
		MavsRefugeTerrainTrees._emit_quad_outward(st, q[0], Vector3.UP, uv[0], q[2], Vector3.UP, uv[1], q[3], Vector3.UP, uv[2], q[1], Vector3.UP, uv[3])
	MavsRefugeTerrainTrees._emit_quad_outward(trim_st, q[0] + dn, Vector3.DOWN, uv[0], q[1] + dn, Vector3.DOWN, uv[1], q[3] + dn, Vector3.DOWN, uv[2], q[2] + dn, Vector3.DOWN, uv[3])
	MavsRefugeTerrainTrees._emit_quad_outward(trim_st, q[2] + dn, out3, uv[0], q[3] + dn, out3, uv[1], q[3], out3, uv[2], q[2], out3, uv[3])
	if not to_end:
		MavsRefugeTerrainTrees._emit_quad_outward(trim_st, q[0] + dn, -out3, uv[0], q[1] + dn, -out3, uv[1], q[1], -out3, uv[2], q[0], -out3, uv[3])


## What a small platform's `opening` leaves of a sector of its floor, `quad` (the inner rim's corner at its one border, the outer rim's, and back at the other):
## top and underside
static func _add_floor_beside_opening(quad: PackedVector2Array, opening: PackedVector2Array, y_top: float, y_bot: float, deck_st: SurfaceTool, trim_st: SurfaceTool, col_deck_tris: SurfaceTool) -> void:
	var out2: Vector2 = (quad[2] - quad[1]).orthogonal().normalized()
	var r_in: float = quad[0].dot(out2)
	var r_out: float = quad[1].dot(out2)
	for piece: PackedVector2Array in Geometry2D.clip_polygons(quad, opening):
		var corners: PackedInt32Array = Geometry2D.triangulate_polygon(piece)
		for i: int in range(0, corners.size(), 3):
			var q: Array[Vector2] = [piece[corners[i]], piece[corners[i + 1]], piece[corners[i + 2]]]
			var bevel: Array[Vector2] = []          # (as the whole sectors have it: worn at the two rims, -1 and 1)
			for v: Vector2 in q:
				bevel.append(Vector2(0.0, 2.0 * inverse_lerp(r_in, r_out, v.dot(out2)) - 1.0))
			for lay: Array in [[deck_st, y_top, Vector3.UP], [col_deck_tris, y_top, Vector3.UP], [trim_st, y_bot, Vector3.DOWN]]:
				var y: float = lay[1]
				var n: Vector3 = lay[2]
				MavsRefugeTerrainTrees._emit_tri_outward(lay[0], Vector3(q[0].x, y, q[0].y), n, q[0] * 0.25, Vector3(q[1].x, y, q[1].y), n, q[1] * 0.25, Vector3(q[2].x, y, q[2].y), n, q[2] * 0.25, n, bevel[0], bevel[1], bevel[2])


## The four cut edges of level `k` round a small platform's `opening`; and in it, where the flight from the level above comes down over the next one, its landing:
## planks from side to side, from the opening's inner end out to the flight's foot
static func _add_opening_edges(p: Dictionary, k: int, opening: PackedVector2Array, y_top: float, y_bot: float, deck_st: SurfaceTool, trim_st: SurfaceTool, col_deck_tris: SurfaceTool) -> void:
	var middle: Vector2 = (opening[0] + opening[2]) * 0.5
	for i: int in range(4):
		var a: Vector2 = opening[i]
		var b: Vector2 = opening[(i + 1) % 4]
		var in2: Vector2 = (middle - (a + b) * 0.5).normalized()
		var in3 := Vector3(in2.x, 0.0, in2.y)
		MavsRefugeTerrainTrees._emit_quad_outward(
			trim_st, Vector3(a.x, y_bot, a.y), in3, Vector2(0.0, 0.0), Vector3(b.x, y_bot, b.y), in3, Vector2(1.0, 0.0), Vector3(b.x, y_top, b.y), in3, Vector2(1.0, 0.4), Vector3(a.x, y_top, a.y), in3, Vector2(0.0, 0.4)
		)
	if k == 0:
		return
	var above: Dictionary = MavsRefugeLayout.stair_of(p, float((p["bays"][0] as Dictionary)["ang"]), k - 1)
	var way: Vector2 = above["in"]
	var deep: float = (opening[1] - (above["top"] as Vector2)).dot(way) - float(above["len"]) + 0.05
	if deep < 0.06:
		return          # (it comes down on the slab)
	var q: Array[Vector3] = []
	for c: Vector2 in [opening[1], opening[2], opening[1] - way * deep, opening[2] - way * deep]:
		q.append(Vector3(c.x, y_top, c.y))
	_lay_landing(q, Vector3(-way.x, 0.0, -way.y), true, deck_st, trim_st, col_deck_tris)


func _build_platforms_stairs_and_rooms(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	canopy_root: Node3D,
	interiors_root: Node3D
) -> void:
	var deck_st := SurfaceTool.new()
	deck_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trim_st := SurfaceTool.new()
	trim_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new()
	rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall_st := SurfaceTool.new()
	wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var web_st := SurfaceTool.new()
	web_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var warm_lan_st := SurfaceTool.new()
	warm_lan_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cool_lan_st := SurfaceTool.new()
	cool_lan_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win_warm_st := SurfaceTool.new()
	win_warm_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win_cool_st := SurfaceTool.new()
	win_cool_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var soffit_st := SurfaceTool.new()
	soffit_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var formline_gable_st := SurfaceTool.new()
	formline_gable_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var door_wood_st := SurfaceTool.new()
	door_wood_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mahogany_st := SurfaceTool.new()
	mahogany_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crimson_st := SurfaceTool.new()
	crimson_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var emerald_st := SurfaceTool.new()
	emerald_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var roof_sts: Dictionary = {}   # mat_key -> SurfaceTool
	var accent_sts: Dictionary = {} # mat_key -> SurfaceTool
	var banner_sts: Dictionary = {} # mat_key -> SurfaceTool

	var col_sb := StaticBody3D.new()
	col_sb.name = "CanopyPlatformsBody"
	canopy_root.add_child(col_sb)

	var col_deck_tris := SurfaceTool.new()
	col_deck_tris.begin(Mesh.PRIMITIVE_TRIANGLES)

	var lights_grp := Node3D.new()
	lights_grp.name = "CanopyLights"
	canopy_root.add_child(lights_grp)

	var plaques_grp := Node3D.new()
	plaques_grp.name = "CanopyTlaaiPlaques"
	canopy_root.add_child(plaques_grp)

	for p: Dictionary in layout.plats:
		var is_main: bool = bool(p.get("main", false))
		var is_council: bool = str(p["kind"]) == "council"
		var n_seg: int = 72 if is_main else (36 if is_council else 24)
		var levels: Array = p["levels"]
		var tribe_k: String = str(p.get("tribe", "quetzal"))
		var tm: Dictionary = MavsRefugeLayout.TRIBAL_TRADEMARKS.get(tribe_k, MavsRefugeLayout.TRIBAL_TRADEMARKS["quetzal"])
		var cool_lantern: bool = bool(tm.get("lantern_cool", false))
		var lan_st: SurfaceTool = cool_lan_st if cool_lantern else warm_lan_st

		for k: int in range(levels.size()):
			var lv: Dictionary = levels[k]
			var y_top: float = float(lv["y"])
			var y_bot: float = y_top - MavsRefugeLayout.SLAB
			var r_out: float = float(lv["Rout"])
			var r_in: float = float(p.get("holeR", lv["Rin"])) if (is_council and k == 0) else float(lv["Rin"])
			if is_main and p.has("tree_id"):
				var tr_collar: Dictionary = layout.trees[int(p["tree_id"])]
				r_in = minf(r_in, maxf(0.8, MavsRefugeLayout.trunk_r(tr_collar, y_top) - 0.70))
			elif not is_main and not is_council and levels.size() > 1 and k >= 1:
				# Multi-tier satellite platforms get full-span interior hall slabs (`r_in = 0.25`) instead of hollow donut voids!
				r_in = 0.25
			r_in = maxf(0.25, r_in)
			var prev_rin: float = r_in

			# Split radius into concentric bands `[r_in .. r_b0 .. r_t0 .. r_out]` so stairwells punch cleanly without ceiling gaps!
			var r_bands: Array[float] = [r_in, r_out]
			var opening: PackedVector2Array = MavsRefugeLayout.small_opening(p, k)
			if is_main and k < levels.size() - 1:
				var st_ref: Dictionary = MavsRefugeLayout.stair_of(p, float(((p["bays"] as Array)[0] as Dictionary)["ang"]), k)
				var sb_r: float = clampf(float(st_ref["rBot"]), r_in + 0.5, r_out - 1.0)
				var st_r: float = clampf(float(st_ref["rTop"]), sb_r + 0.5, r_out - 0.5)
				r_bands = [r_in, sb_r, st_r, r_out]
			elif str(p["kind"]) == "gate" and k == levels.size() - 1 and p.has("gatePassage"):
				var gp_r: float = clampf(float((p["gatePassage"] as Dictionary)["r0"]) + 5.8, r_in + 1.0, r_out - 1.0)
				r_bands = [r_in, gp_r, r_out]

			# The slab, part by part of its ring
			var parts: Array[Dictionary] = _ring_parts(p, k, n_seg)
			for pt_i: int in range(parts.size()):
				var pt: Dictionary = parts[pt_i]
				var pt_prev: Dictionary = parts[pt_i - 1]
				var pt_next: Dictionary = parts[(pt_i + 1) % parts.size()]
				var a0: float = pt["a0"]
				var a1: float = pt["a1"]
				var a_mid: float = 0.5 * (a0 + a1)
				var prev_a_mid: float = 0.5 * (float(pt_prev["a0"]) + float(pt_prev["a1"]))
				var next_a_mid: float = 0.5 * (float(pt_next["a0"]) + float(pt_next["a1"]))
				var out_sec2: Vector2 = MavsRefugeLayout.plat_out_dir(p, 0.5 * (float(pt["s0"]) + float(pt["s1"])))
				var out_sec3 := Vector3(out_sec2.x, 0.0, out_sec2.y)

				for bi_r: int in range(r_bands.size() - 1):
					var rb0: float = r_bands[bi_r]
					var rb1: float = r_bands[bi_r + 1]
					if rb1 - rb0 < 0.15:
						continue
					var in_gate_spiral_cut: bool = false
					if str(p["kind"]) == "gate" and k == levels.size() - 1 and bi_r == 0 and p.has("gatePassage"):
						if MavsRefugeLayout.ang_dist(a_mid, float((p["gatePassage"] as Dictionary)["ang"])) < 0.36:
							in_gate_spiral_cut = true
					if in_gate_spiral_cut:
						continue
					if _sector_in_stairwell(p, k, a_mid, rb0, rb1):
						if is_main and k >= 1:
							_add_foot_landing(p, k, pt, deck_st, trim_st, col_deck_tris)
						continue

					var p00_2: Vector2 = _ring_xz(p, pt, rb0, a0)
					var p10_2: Vector2 = _ring_xz(p, pt, rb1, a0)
					var p11_2: Vector2 = _ring_xz(p, pt, rb1, a1)
					var p01_2: Vector2 = _ring_xz(p, pt, rb0, a1)

					var t00 := Vector3(p00_2.x, y_top, p00_2.y)
					var t10 := Vector3(p10_2.x, y_top, p10_2.y)
					var t11 := Vector3(p11_2.x, y_top, p11_2.y)
					var t01 := Vector3(p01_2.x, y_top, p01_2.y)
					var b00 := Vector3(p00_2.x, y_bot, p00_2.y)
					var b10 := Vector3(p10_2.x, y_bot, p10_2.y)
					var b11 := Vector3(p11_2.x, y_bot, p11_2.y)
					var b01 := Vector3(p01_2.x, y_bot, p01_2.y)
					var quad := PackedVector2Array([p00_2, p10_2, p11_2, p01_2])
					if MavsRefugeLayout.overlap(quad, opening):
						_add_floor_beside_opening(quad, opening, y_top, y_bot, deck_st, trim_st, col_deck_tris)
					else:
						# Radial rim UV2 bevel (`0` circumferentially so sectors stay seamless, `±1` only at inner/outer slab rims!)
						var r_span: float = maxf(r_out - r_in, 0.5)
						var cv0: float = -1.0 + 2.0 * clampf((rb0 - r_in) / r_span, 0.0, 1.0)
						var cv1: float = -1.0 + 2.0 * clampf((rb1 - r_in) / r_span, 0.0, 1.0)
						MavsRefugeTerrainTrees._emit_quad_outward(
							deck_st,
							t00, Vector3.UP, p00_2 * 0.25,
							t10, Vector3.UP, p10_2 * 0.25,
							t11, Vector3.UP, p11_2 * 0.25,
							t01, Vector3.UP, p01_2 * 0.25,
							Vector2(0.0, cv0), Vector2(0.0, cv1), Vector2(0.0, cv1), Vector2(0.0, cv0)
						)
						MavsRefugeTerrainTrees._emit_quad_outward(col_deck_tris, t00, Vector3.UP, Vector2.ZERO, t10, Vector3.UP, Vector2.ZERO, t11, Vector3.UP, Vector2.ZERO, t01, Vector3.UP, Vector2.ZERO)
						MavsRefugeTerrainTrees._emit_quad_outward(
							trim_st,
							b00, Vector3.DOWN, p00_2 * 0.25,
							b01, Vector3.DOWN, p01_2 * 0.25,
							b11, Vector3.DOWN, p11_2 * 0.25,
							b10, Vector3.DOWN, p10_2 * 0.25,
							Vector2(0.0, cv0), Vector2(0.0, cv0), Vector2(0.0, cv1), Vector2(0.0, cv1)
						)

					# Seal vertical slab edge fascias at `r_in` and around stairwell cutouts so `cull_back` slabs never look paper-thin or transparent!
					if bi_r == 0 or _sector_in_stairwell(p, k, a_mid, r_bands[bi_r - 1], rb0):
						MavsRefugeTerrainTrees._emit_quad_outward(
							trim_st, b00, -out_sec3, Vector2(0.0, 0.0), b01, -out_sec3, Vector2(1.0, 0.0), t01, -out_sec3, Vector2(1.0, 0.4), t00, -out_sec3, Vector2(0.0, 0.4)
						)
					if bi_r < r_bands.size() - 2 and _sector_in_stairwell(p, k, a_mid, rb1, r_bands[bi_r + 2]):
						MavsRefugeTerrainTrees._emit_quad_outward(
							trim_st, b10, out_sec3, Vector2(0.0, 0.0), b11, out_sec3, Vector2(1.0, 0.0), t11, out_sec3, Vector2(1.0, 0.4), t10, out_sec3, Vector2(0.0, 0.4)
						)
					if _sector_in_stairwell(p, k, prev_a_mid, rb0, rb1):
						var n_a0 := Vector3(sin(a0), 0.0, -cos(a0))
						MavsRefugeTerrainTrees._emit_quad_outward(
							trim_st, b00, n_a0, Vector2(0.0, 0.0), b10, n_a0, Vector2(1.0, 0.0), t10, n_a0, Vector2(1.0, 0.4), t00, n_a0, Vector2(0.0, 0.4)
						)
					if _sector_in_stairwell(p, k, next_a_mid, rb0, rb1):
						var n_a1 := Vector3(-sin(a1), 0.0, cos(a1))
						MavsRefugeTerrainTrees._emit_quad_outward(
							trim_st, b01, n_a1, Vector2(0.0, 0.0), b11, n_a1, Vector2(1.0, 0.0), t11, n_a1, Vector2(1.0, 0.4), t01, n_a1, Vector2(0.0, 0.4)
						)

				# Outer rim fascia
				var rim_a: Vector2 = _ring_xz(p, pt, r_out, a0)
				var rim_b: Vector2 = _ring_xz(p, pt, r_out, a1)
				MavsRefugeTerrainTrees._emit_quad_outward(
					trim_st,
					Vector3(rim_a.x, y_bot, rim_a.y), out_sec3, Vector2(0.0, 0.0),
					Vector3(rim_b.x, y_bot, rim_b.y), out_sec3, Vector2(1.0, 0.0),
					Vector3(rim_b.x, y_top, rim_b.y), out_sec3, Vector2(1.0, 0.4),
					Vector3(rim_a.x, y_top, rim_a.y), out_sec3, Vector2(0.0, 0.4),
					Vector2(0.0, -1.0), Vector2(0.0, -1.0), Vector2(0.0, 1.0), Vector2(0.0, 1.0)
				)

			if not opening.is_empty():
				_add_opening_edges(p, k, opening, y_top, y_bot, deck_st, trim_st, col_deck_tris)

			# What stands on the ring, sector by sector
			for s_i: int in range(n_seg):
				var a0: float = float(s_i) / float(n_seg) * TAU
				var a1: float = float(s_i + 1) / float(n_seg) * TAU
				var a_mid: float = 0.5 * (a0 + a1)

				# Close stepped ceiling shelf `[r_in .. prev_rin]` at `y_top + lv["H"]` on `k >= 2` so stepped inner walls have zero sky/ceiling gap!
				if k >= 2 and prev_rin > r_in + 0.25 and str(lv["kind"]) not in ["roost", "hangar"]:
					var y_ceil: float = y_top + float(lv["H"]) - 0.02
					var cs00_2: Vector2 = MavsRefugeLayout.plat_xz(p, r_in, a0)
					var cs10_2: Vector2 = MavsRefugeLayout.plat_xz(p, prev_rin + 0.15, a0)
					var cs11_2: Vector2 = MavsRefugeLayout.plat_xz(p, prev_rin + 0.15, a1)
					var cs01_2: Vector2 = MavsRefugeLayout.plat_xz(p, r_in, a1)
					MavsRefugeTerrainTrees._emit_quad_outward(
						trim_st,
						Vector3(cs00_2.x, y_ceil, cs00_2.y), Vector3.DOWN, cs00_2 * 0.25,
						Vector3(cs01_2.x, y_ceil, cs01_2.y), Vector3.DOWN, cs01_2 * 0.25,
						Vector3(cs11_2.x, y_ceil, cs11_2.y), Vector3.DOWN, cs11_2 * 0.25,
						Vector3(cs10_2.x, y_ceil, cs10_2.y), Vector3.DOWN, cs10_2 * 0.25
					)
					MavsRefugeTerrainTrees._emit_quad_outward(
						deck_st,
						Vector3(cs00_2.x, y_ceil + 0.16, cs00_2.y), Vector3.UP, cs00_2 * 0.25,
						Vector3(cs10_2.x, y_ceil + 0.16, cs10_2.y), Vector3.UP, cs10_2 * 0.25,
						Vector3(cs11_2.x, y_ceil + 0.16, cs11_2.y), Vector3.UP, cs11_2 * 0.25,
						Vector3(cs01_2.x, y_ceil + 0.16, cs01_2.y), Vector3.UP, cs01_2 * 0.25
					)

				# Perimeter safety posts/ropes (skipping bridgeheads, lift landings & roost bays!)
				var rim0_2: Vector2 = MavsRefugeLayout.plat_xz(p, r_out, a0)
				var rim1_2: Vector2 = MavsRefugeLayout.plat_xz(p, r_out, a1)
				var out_n2: Vector2 = MavsRefugeLayout.plat_out_dir(p, a_mid)
				var out_n3 := Vector3(out_n2.x, 0.0, out_n2.y)
				# (nobody stands at the rim, in its ropes and posts and the columns behind them)
				interiors.places.block(Vector3(rim0_2.x + rim1_2.x, y_top * 2.0, rim0_2.y + rim1_2.y) * 0.5 - out_n3 * 0.2, -(rim1_2 - rim0_2).angle(), Vector3(rim0_2.distance_to(rim1_2), 1.8, 0.4))

				var is_roost_lvl: bool = str(lv["kind"]) in ["roost", "hangar"]
				var open_rim: bool = is_roost_lvl
				if k == 0:
					for hv: Variant in p["heads"]:
						var hd: Dictionary = hv
						if MavsRefugeLayout.ang_dist(a_mid, float(hd["ang"])) < (float(hd["w"]) * 0.5 + 1.2) / r_out:
							open_rim = true
							break
				if k == 0 or k == levels.size() - 1:
					for lf: Dictionary in layout.lifts:
						if int(lf["plat_id"]) == int(p["id"]) and MavsRefugeLayout.ang_dist(a_mid, float(lf["a"])) < 4.2 / r_out:
							open_rim = true
							break
				if not open_rim:
					var r_rail0: Vector2 = MavsRefugeLayout.plat_xz(p, r_out - 0.18, a0)
					var r_rail1: Vector2 = MavsRefugeLayout.plat_xz(p, r_out - 0.18, a1)
					var seg_v := Vector3(r_rail1.x - r_rail0.x, 0.0, r_rail1.y - r_rail0.y)
					var seg_l: float = seg_v.length()
					if seg_l > 0.1:
						var seg_d: Vector3 = seg_v / seg_l
						var mid_r := Vector3(0.5 * (r_rail0.x + r_rail1.x), y_top, 0.5 * (r_rail0.y + r_rail1.y))
						MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(r_rail0.x, y_top + 0.55, r_rail0.y), Vector3.UP, out_n3, 1.15, 0.14, 0.14)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, mid_r + Vector3(0.0, 1.02, 0.0), seg_d, out_n3, seg_l, 0.07, 0.07)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, mid_r + Vector3(0.0, 0.56, 0.0), seg_d, out_n3, seg_l, 0.05, 0.05)

						# Dusk perimeter lanterns every ~8th post on deck & lower galleries
						if s_i % (6 if is_main else 8) == 0:
							var lpos := Vector3(r_rail0.x, y_top + 1.32, r_rail0.y)
							MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, lpos + Vector3(0.0, 0.25, 0.0), Vector3.UP, out_n3, 0.55, 0.10, 0.10)
							MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, lpos + Vector3(0.0, 0.42, 0.0), Vector3.UP, out_n3, 0.32, 0.24, 0.24)
							if is_main and k == 0 and (s_i % 18 == 0):
								_spawn_lantern_omni(lights_grp, lpos + Vector3(0.0, 0.45, 0.0), cool_lantern, 1.35, 22.0)

				# Gallery vertical timber support columns between levels (`k >= 1`)
				if k >= 1 and (s_i % (2 if is_main else 3) == 0):
					var post_xz: Vector2 = MavsRefugeLayout.plat_xz(p, r_out - 0.35, a0)
					var h_lv: float = float(lv["H"])
					MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(post_xz.x, y_top + h_lv * 0.5, post_xz.y), Vector3.UP, out_n3, h_lv, 0.28, 0.28)

		# Diagonal under-platform timber struts bracing bottom slab into the hypertree trunk!
		if is_main or is_council:
			var tr: Dictionary = layout.trees[int(p["tree_id"])]
			var y_bot_all: float = float(p["yBottom"])
			var r_bot_out: float = float((levels[levels.size() - 1] as Dictionary)["Rout"]) * 0.88
			var n_struts: int = 16 if is_main else 10
			for st_i: int in range(n_struts):
				var sa: float = float(st_i) / float(n_struts) * TAU
				var y_foot: float = y_bot_all - (22.0 if is_main else 14.0)
				var r_tr: float = MavsRefugeLayout.trunk_r(tr, y_foot) - 0.3
				var pa_s := Vector3(float(tr["x"]) + cos(sa) * r_tr, y_foot, float(tr["z"]) + sin(sa) * r_tr)
				var pb_xz: Vector2 = MavsRefugeLayout.plat_xz(p, r_bot_out, sa)
				var pb_s := Vector3(pb_xz.x, y_bot_all + 0.1, pb_xz.y)
				var sv: Vector3 = pb_s - pa_s
				var slen: float = sv.length()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, (pa_s + pb_s) * 0.5, sv / maxf(0.1, slen), Vector3(-sin(sa), 0.0, cos(sa)), slen, 0.55, 0.55)
		elif p.has("sup_pts"):
			# Overhead bough suspension hawsers for hanging satellites
			for rope: PackedVector3Array in MavsRefugeLayout.hawsers(p):
				var bot_p: Vector3 = rope[0]
				var top_p: Vector3 = rope[1]
				var hv: Vector3 = top_p - bot_p
				var hlen: float = hv.length()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, (bot_p + top_p) * 0.5, hv / maxf(0.1, hlen), Vector3.RIGHT, hlen, 0.12, 0.12)
				interiors.places.block(bot_p + Vector3(hv.x, 0.0, hv.z) / hv.y, 0.0, Vector3(1.4, 2.0, 1.4))         # (it leans in over the deck)

		# Radial Stair Flights connecting every level `k -> k+1` (`BoxShape3D` smooth ramp collider + stepped visual!)
		for bv: Variant in p["bays"]:
			var b_ang: float = float((bv as Dictionary)["ang"])
			for k_s: int in range(levels.size() - 1):
				var st_d: Dictionary = MavsRefugeLayout.stair_of(p, b_ang, k_s)
				var w_st: float = MavsRefugeLayout.lane_w_of(p)
				var way: Vector2 = st_d["in"]
				var run: float = float(st_d["len"])
				var top_xz: Vector2 = st_d["top"]
				var bot_xz: Vector2 = top_xz + way * run
				var p_top := Vector3(top_xz.x, float(st_d["yTop"]), top_xz.y)
				var p_bot := Vector3(bot_xz.x, float(st_d["yBot"]), bot_xz.y)
				var sv_st: Vector3 = p_top - p_bot
				var slen_st: float = sv_st.length()
				var out_v := Vector3(-way.x, 0.0, -way.y)
				var tan_v := Vector3(way.y, 0.0, -way.x)          # (square to the way it goes, so that it is level from side to side)

				# (nobody stands in the stairwell: in a large deck a sector, taken as broad as it is at its outer end)
				var well_w: float = (float(st_d["angB"]) - float(st_d["angA"])) * float(st_d["rTop"]) if is_main else w_st + 0.3
				interiors.places.block(Vector3(p_bot.x + p_top.x, p_bot.y * 2.0, p_bot.z + p_top.z) * 0.5, atan2(out_v.x, out_v.z), Vector3(well_w, sv_st.y + 0.3, run))

				# Smooth kinematic ramp collider + stringers + 14 treads
				if is_main:
					MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, (p_bot + p_top) * 0.5 - Vector3(0.0, 0.14, 0.0), sv_st / maxf(0.1, slen_st), tan_v, slen_st + 0.4, 0.28, w_st)
				else:
					# (as thick as the treads, its top from the edge of the one floor to the edge of the other: the next flight goes down close beneath it)
					MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, (p_bot + p_top) * 0.5 + sv_st.cross(tan_v).normalized() * 0.075, sv_st / slen_st, tan_v, slen_st, 0.15, w_st)
				var n_treads: int = maxi(8, int(roundf(float(st_d["rise"]) / 0.28)))
				for ti: int in range(n_treads):
					var ut: float = (float(ti) + 0.5) / float(n_treads)
					var tp: Vector3 = p_bot.lerp(p_top, ut) - Vector3(0.0, 0.08, 0.0)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, tp, out_v, tan_v, run / float(n_treads) + 0.08, 0.14, w_st)
				for sg_s: float in [-1.0, 1.0]:
					var str_off: Vector3 = tan_v * (sg_s * (w_st * 0.5 + 0.08))
					MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, (p_bot + p_top) * 0.5 + str_off, sv_st / maxf(0.1, slen_st), tan_v, slen_st, 0.26, 0.12)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, (p_bot + p_top) * 0.5 + str_off + Vector3(0.0, 0.92, 0.0), sv_st / maxf(0.1, slen_st), tan_v, slen_st, 0.06, 0.06)

		# Deck Slot Walkable Tribal Buildings (`mp["slots"]`)
		var win_st_plat: SurfaceTool = win_cool_st if cool_lantern else win_warm_st
		for slot_v: Variant in p["slots"]:
			_build_deck_slot_building(
				p, slot_v as Dictionary, mat_lib, interiors,
				wall_st, trim_st, roof_sts, accent_sts, banner_sts, lan_st,
				win_st_plat, soffit_st, formline_gable_st, door_wood_st, mahogany_st, crimson_st, emerald_st,
				col_sb, lights_grp, plaques_grp, interiors_root
			)
			stats["deck_buildings"] = int(stats["deck_buildings"]) + 1

		# Lower-Level Rooms (`mp["rooms"]`: Apartments, Communal Kitchens, Storehouses, Workshops, Spider Webs, Roosts)
		for rm_v: Variant in p["rooms"]:
			_build_lower_room_enclosure(p, rm_v as Dictionary, mat_lib, interiors, wall_st, trim_st, web_st, win_st_plat, mahogany_st, crimson_st, door_wood_st, col_sb, lights_grp, interiors_root)
			stats["lower_rooms"] = int(stats["lower_rooms"]) + 1

		# Walkable Interior Concourse Ring-Halls, Radial Spoke Corridors & Vaulted Core Chambers (`k >= 1` — eliminates hollow platform drums!)
		if levels.size() > 1:
			_build_interior_concourse_halls(p, layout, mat_lib, interiors, wall_st, trim_st, mahogany_st, crimson_st, door_wood_st, warm_lan_st, col_sb, lights_grp, plaques_grp, interiors_root)

		# Satellite Huts & Raised Bough-Farms
		if not is_main and not is_council:
			_build_satellite_features(p, mat_lib, interiors, wall_st, trim_st, roof_sts, win_st_plat, door_wood_st, soffit_st, col_sb, lights_grp, interiors_root)

		stats["platforms_built"] = int(stats["platforms_built"]) + 1

	# Roost Landing Lips, Under-Lip Cantilever Struts, Perch T-Bars, A-Frame Hoists & Hangar Curtains (`56-levels.js:414-468`!)
	for rst_i: int in range(layout.roosts.size()):
		var rst: Dictionary = layout.roosts[rst_i]
		var lpos := Vector3(float(rst["x"]), float(rst["y"]) - 0.12, float(rst["z"]))
		var out_v := Vector3(float(rst["ox"]), 0.0, float(rst["oz"])).normalized()
		var side_r := Vector3(-out_v.z, 0.0, out_v.x)
		var lip_l: float = float(rst["lip_l"])
		var is_big_lip: bool = bool(rst["big"])
		var lip_w: float = 4.6 if is_big_lip else 3.0
		MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, lpos + out_v * (lip_l * 0.5), out_v, side_r, lip_l, 0.26, lip_w)
		# Twin under-lip cantilever stringers & diagonal knee-brace strut back into the gallery floor below (`56-levels.js:418-419`)
		for sg_b: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, lpos + out_v * (lip_l * 0.35) + side_r * (sg_b * lip_w * 0.36) - Vector3(0.0, 0.26, 0.0), out_v, side_r, lip_l + 1.4, 0.28, 0.28)
		var k_bot: Vector3 = lpos - out_v * 0.35 - Vector3(0.0, 2.55, 0.0)
		var k_top: Vector3 = lpos + out_v * (lip_l - 0.35) - Vector3(0.0, 0.28, 0.0)
		var kv: Vector3 = k_top - k_bot
		var kl: float = kv.length()
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, (k_bot + k_top) * 0.5, kv / maxf(0.1, kl), side_r, kl, 0.28, 0.28)
		# Elevated Perch Bar on twin posts at the outer lip (`br_h_perch_bar`, `56-levels.js:420`)
		var perch_c: Vector3 = lpos + out_v * (lip_l - 0.22)
		for sg_p: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, perch_c + side_r * (sg_p * lip_w * 0.42) + Vector3(0.0, 0.58, 0.0), Vector3.UP, side_r, 1.05, 0.18, 0.18)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, perch_c + Vector3(0.0, 1.08, 0.0), side_r, out_v, lip_w + 0.55, 0.24, 0.24)
		# Overhead hoist jib & tackle on big hangar bays + water/fodder trough inside bay (`56-levels.js:435, 453-455`)
		var in_bay: Vector3 = lpos - out_v * 4.2 + side_r * (2.6 if rst_i % 2 == 0 else -2.6)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, in_bay + Vector3(0.0, 0.45, 0.0), side_r, out_v, 2.2, 0.68, 0.85)
		var out_yaw: float = atan2(out_v.x, out_v.z)
		interiors.places.block(in_bay, out_yaw, Vector3(2.2, 0.8, 0.85))
		interiors.places.block(lpos + out_v * (lip_l * 0.5 - 1.5), out_yaw, Vector3(lip_w, 3.0, lip_l + 3.0))         # (the flyer's own: its lip, and where it sits behind it)
		if is_big_lip:
			var h_beam_y: float = float(rst["y"]) + float(rst.get("H", 6.5)) - 0.65
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lpos.x, h_beam_y, lpos.z) + out_v * (lip_l * 0.25), out_v, side_r, lip_l * 0.9 + 1.4, 0.36, 0.36)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, Vector3(lpos.x, h_beam_y - 1.5, lpos.z) + out_v * (lip_l * 0.55), Vector3.UP, side_r, 2.8, 0.05, 0.05)

	# Great Half-Furled Colorful Bay Curtains & Perch Rails along Roost / Hangar Galleries (`56-levels.js:459-468, 552-558`)
	var curtain_mats: Array[String] = ["banner_wingclaw", "banner_quetzal", "banner_dragonfly", "banner_raptor", "banner_staghorn"]
	for p_hc: Dictionary in layout.plats:
		var is_main_hc: bool = bool(p_hc.get("main", false))
		var lv_arr: Array = p_hc["levels"]
		for k_hc: int in range(1, lv_arr.size()):
			var lv_hc: Dictionary = lv_arr[k_hc]
			var lkind_hc: String = str(lv_hc["kind"])
			if lkind_hc not in ["roost", "hangar"]:
				continue
			var r_hc: float = float(lv_hc["Rout"]) - 0.10
			var y_hc: float = float(lv_hc["y"])
			var h_hc: float = float(lv_hc["H"])
			var n_posts_hc: int = 36 if is_main_hc else 16
			for pi_hc: int in range(n_posts_hc):
				var a0_h: float = (float(pi_hc) + 0.5) / float(n_posts_hc) * TAU
				var a1_h: float = (float(pi_hc) + 1.5) / float(n_posts_hc) * TAU
				var amid_h: float = 0.5 * (a0_h + a1_h)
				var near_lip: bool = false
				for ro_chk: Dictionary in layout.roosts:
					if int(ro_chk["plat_id"]) == int(p_hc["id"]) and int(ro_chk.get("lvl", -1)) == k_hc:
						if MavsRefugeLayout.ang_dist(float(ro_chk["ang"]), amid_h) * r_hc < 3.4:
							near_lip = true
							break
				var q0_h: Vector2 = MavsRefugeLayout.plat_xz(p_hc, r_hc, a0_h)
				var q1_h: Vector2 = MavsRefugeLayout.plat_xz(p_hc, r_hc, a1_h)
				var span_h := Vector3(q1_h.x - q0_h.x, 0.0, q1_h.y - q0_h.y)
				var w_h: float = span_h.length()
				if w_h < 0.8:
					continue
				var dir_h: Vector3 = span_h / w_h
				var out_h := Vector3(dir_h.z, 0.0, -dir_h.x)
				if not near_lip:
					# Timber perch rail between posts (`56-levels.js:558`)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(0.5 * (q0_h.x + q1_h.x), y_hc + 1.18, 0.5 * (q0_h.y + q1_h.y)), dir_h, out_h, w_h - 0.25, 0.14, 0.14)
					interiors.places.block(Vector3(0.5 * (q0_h.x + q1_h.x), y_hc, 0.5 * (q0_h.y + q1_h.y)), atan2(out_h.x, out_h.z), Vector3(w_h, 1.25, 0.14))
				if is_main_hc and (pi_hc % 3 != 1):
					var drop_h: float = 1.65 if near_lip else lerpf(2.35, minf(4.25, h_hc - 1.15), MavsRefugeLayout.hash2_i(int(p_hc["id"]) * 43 + pi_hc, 511))
					var cm_key: String = curtain_mats[(int(p_hc["id"]) + pi_hc) % curtain_mats.size()]
					if not banner_sts.has(cm_key):
						var bst_new := SurfaceTool.new(); bst_new.begin(Mesh.PRIMITIVE_TRIANGLES); banner_sts[cm_key] = bst_new
					var bst_c: SurfaceTool = banner_sts[cm_key]
					var mid_c := Vector3(0.5 * (q0_h.x + q1_h.x), y_hc + h_hc - 0.18 - drop_h * 0.5, 0.5 * (q0_h.y + q1_h.y))
					MavsRefugeTerrainTrees._add_oriented_box_mesh(bst_c, mid_c, dir_h, out_h, w_h - 0.35, drop_h, 0.06)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, mid_c - Vector3(0.0, drop_h * 0.5, 0.0), dir_h, out_h, w_h - 0.28, 0.15, 0.15)

	# Commit batched canopy structural meshes
	_commit_st(canopy_root, "CanopyPlankDecks", deck_st, mat_lib.get_mat("plank"), 1)
	_commit_st(canopy_root, "CanopyTimberFraming", trim_st, mat_lib.get_mat("timber_dark"), 3)
	_commit_st(canopy_root, "CanopyRopeRailings", rope_st, mat_lib.get_mat("rope"), 1)
	_commit_st(canopy_root, "CanopyCaneWalls", wall_st, mat_lib.get_mat("wall_cane"), 3)
	_commit_st(canopy_root, "SilkLoftWebCurtains", web_st, mat_lib.get_mat("spider_web"), 3, false)
	_commit_st(canopy_root, "CanopyWarmLanterns", warm_lan_st, mat_lib.get_mat("lantern_warm"), 3, false)
	_commit_st(canopy_root, "CanopyCoolGlowLanterns", cool_lan_st, mat_lib.get_mat("lantern_cool"), 3, false)
	_commit_st(canopy_root, "CanopyWarmWindows", win_warm_st, mat_lib.get_mat("window_warm"), 3, false)
	_commit_st(canopy_root, "CanopyCoolWindows", win_cool_st, mat_lib.get_mat("window_cool"), 3, false)
	_commit_occupancy_windows(canopy_root, "CanopyOccupancyWindows", mat_lib.get_mat("window_occupancy"))
	_commit_st(canopy_root, "CanopyEaveSoffits", soffit_st, mat_lib.get_mat("thatch_soffit"), 3, false)
	_commit_st(canopy_root, "CanopyFormlineGables", formline_gable_st, mat_lib.get_mat("formline_gable"), 3)
	_commit_st(canopy_root, "CanopyCarvedDoors", door_wood_st, mat_lib.get_mat("door_carved_uv"), 3)
	_commit_st(canopy_root, "CanopyMahoganyTrim", mahogany_st, mat_lib.get_mat("mahogany_rich"), 3)
	_commit_st(canopy_root, "CanopyCrimsonLacquerTrim", crimson_st, mat_lib.get_mat("lacquer_crimson"), 3)
	_commit_st(canopy_root, "CanopyEmeraldJadeTrim", emerald_st, mat_lib.get_mat("jade_emerald"), 3)

	for rk_v: Variant in roof_sts.keys():
		var rk: String = str(rk_v)
		_commit_st(canopy_root, "CanopyRoofs_" + rk, roof_sts[rk] as SurfaceTool, mat_lib.get_mat(rk), 1, true, true)
	for ak_v: Variant in accent_sts.keys():
		var ak: String = str(ak_v)
		_commit_st(canopy_root, "CanopyTribalTrim_" + ak, accent_sts[ak] as SurfaceTool, mat_lib.get_mat(ak), 3)
	for bk_v: Variant in banner_sts.keys():
		var bk: String = str(bk_v)
		_commit_st(canopy_root, "CanopyTribalBanners_" + bk, banner_sts[bk] as SurfaceTool, mat_lib.get_mat(bk), 1, false)

	# Commit unified platform deck trimesh collider (`backface_collision = true`)
	var deck_col_mesh: ArrayMesh = col_deck_tris.commit()
	if deck_col_mesh.get_surface_count() > 0:
		var d_cs := CollisionShape3D.new()
		var d_tri := deck_col_mesh.create_trimesh_shape()
		d_tri.backface_collision = true
		d_cs.shape = d_tri
		col_sb.add_child(d_cs)


static func _emit_gable_tympanum(
	st: SurfaceTool,
	base_center: Vector3,
	right_v: Vector3,
	fwd_n: Vector3,
	span_w: float,
	rise_h: float,
	thick: float
) -> void:
	var hw: float = span_w * 0.5
	var ht: float = thick * 0.5
	var f_bl: Vector3 = base_center + fwd_n * ht - right_v * hw
	var f_br: Vector3 = base_center + fwd_n * ht + right_v * hw
	var f_tp: Vector3 = base_center + fwd_n * ht + Vector3(0.0, rise_h, 0.0)
	var b_bl: Vector3 = base_center - fwd_n * ht - right_v * hw
	var b_br: Vector3 = base_center - fwd_n * ht + right_v * hw
	var b_tp: Vector3 = base_center - fwd_n * ht + Vector3(0.0, rise_h, 0.0)
	MavsRefugeTerrainTrees._emit_tri_outward(st, f_bl, fwd_n, Vector2(0.0, 1.0), f_br, fwd_n, Vector2(1.0, 1.0), f_tp, fwd_n, Vector2(0.5, 0.0), fwd_n)
	MavsRefugeTerrainTrees._emit_tri_outward(st, b_br, -fwd_n, Vector2(0.0, 1.0), b_bl, -fwd_n, Vector2(1.0, 1.0), b_tp, -fwd_n, Vector2(0.5, 0.0), -fwd_n)
	var n_l: Vector3 = (-right_v * rise_h + Vector3(0.0, hw, 0.0)).normalized()
	var n_r: Vector3 = (right_v * rise_h + Vector3(0.0, hw, 0.0)).normalized()
	MavsRefugeTerrainTrees._emit_quad_outward(st, b_bl, n_l, Vector2(0.0, 0.0), f_bl, n_l, Vector2(1.0, 0.0), f_tp, n_l, Vector2(1.0, 1.0), b_tp, n_l, Vector2(0.0, 1.0))
	MavsRefugeTerrainTrees._emit_quad_outward(st, f_br, n_r, Vector2(0.0, 0.0), b_br, n_r, Vector2(1.0, 0.0), b_tp, n_r, Vector2(1.0, 1.0), f_tp, n_r, Vector2(0.0, 1.0))


func _emit_mullioned_window(
	win_st: SurfaceTool,
	trim_st: SurfaceTool,
	accent_st: SurfaceTool,
	wpos: Vector3,
	right_v: Vector3,
	out_n: Vector3,
	ww: float,
	wh: float,
	room_id: String = "",
	room_kind: String = "apt"
) -> void:
	if room_id != "":
		_record_occupancy_window(room_id, room_kind, wpos, right_v, out_n, ww, wh)
	else:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(win_st, wpos, right_v, out_n, ww, wh, 0.08)
	# Sill, lintel hood, side jambs/shutters & central vertical mullion
	MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, wpos - Vector3(0.0, wh * 0.5 + 0.06, 0.0) + out_n * 0.06, right_v, out_n, ww + 0.28, 0.11, 0.22)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(accent_st, wpos + Vector3(0.0, wh * 0.5 + 0.08, 0.0) + out_n * 0.07, right_v, out_n, ww + 0.34, 0.14, 0.24)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, wpos + out_n * 0.03, Vector3.UP, right_v, wh, 0.07, 0.11)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, wpos + out_n * 0.03, right_v, out_n, ww, 0.06, 0.11)
	for sj: float in [-1.0, 1.0]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, wpos + right_v * (sj * (ww * 0.5 + 0.08)) + out_n * 0.04, Vector3.UP, right_v, wh + 0.10, 0.14, 0.14)


func _build_deck_slot_building(
	p: Dictionary,
	slot: Dictionary,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	wall_st: SurfaceTool,
	trim_st: SurfaceTool,
	roof_sts: Dictionary,
	accent_sts: Dictionary,
	banner_sts: Dictionary,
	lan_st: SurfaceTool,
	win_st: SurfaceTool,
	soffit_st: SurfaceTool,
	formline_gable_st: SurfaceTool,
	door_wood_st: SurfaceTool,
	mahogany_st: SurfaceTool,
	crimson_st: SurfaceTool,
	emerald_st: SurfaceTool,
	col_sb: StaticBody3D,
	lights_grp: Node3D,
	plaques_grp: Node3D,
	interiors_root: Node3D
) -> void:
	var a0: float = float(slot["a0"])
	var a1: float = float(slot["a1"])
	var am: float = 0.5 * (a0 + a1)
	var r0: float = float(slot["r0"])
	var r1: float = float(slot["r1"])
	var rm: float = 0.5 * (r0 + r1)
	var xz: Vector2 = MavsRefugeLayout.plat_xz(p, rm, am)
	var out_d: Vector2 = MavsRefugeLayout.plat_out_dir(p, am)
	var fwd := Vector3(out_d.x, 0.0, out_d.y)   # `+fwd` = outer promenade, `-fwd` = inner courtyard!
	var right_v := Vector3(out_d.y, 0.0, -out_d.x)
	var yaw: float = atan2(fwd.x, fwd.z)

	var w: float = clampf((a1 - a0) * rm * 0.88, 6.8, 15.5)
	var d: float = clampf((r1 - r0) * 0.88, 6.4, 14.5)
	var floors: int = int(slot.get("floors", 1))
	var h: float = 3.85 * float(floors)
	var y0: float = float(slot["y"])
	var cpos := Vector3(xz.x, y0, xz.y)

	var skind: String = str(slot["kind"])
	var shash: int = int(str(slot["id"]).hash()) & 0x7FFFFFFF
	var tribe_k: String = str(slot.get("tribe", "quetzal"))
	var tm: Dictionary = MavsRefugeLayout.TRIBAL_TRADEMARKS.get(tribe_k, MavsRefugeLayout.TRIBAL_TRADEMARKS["quetzal"])
	var rmat_k: String = "shingle_mahogany" if skind in ["shrine", "fancy"] else str(tm["roof_mat"])
	var amat_k: String = str(tm["accent_mat"])
	var bmat_k: String = str(tm["banner_mat"])
	var cool_l: bool = bool(tm["lantern_cool"])

	if not roof_sts.has(rmat_k):
		var rst := SurfaceTool.new(); rst.begin(Mesh.PRIMITIVE_TRIANGLES); roof_sts[rmat_k] = rst
	if not accent_sts.has(amat_k):
		var ast := SurfaceTool.new(); ast.begin(Mesh.PRIMITIVE_TRIANGLES); accent_sts[amat_k] = ast
	if not banner_sts.has(bmat_k):
		var bst := SurfaceTool.new(); bst.begin(Mesh.PRIMITIVE_TRIANGLES); banner_sts[bmat_k] = bst

	var rst_c: SurfaceTool = roof_sts[rmat_k]
	var ast_c: SurfaceTool = accent_sts[amat_k]
	var bst_c: SurfaceTool = banner_sts[bmat_k]

	var wt: float = 0.26
	var door_w: float = 1.68
	var door_h: float = 2.55
	var dado_h: float = 0.86
	var slot_rid: String = str(slot["id"])

	# 1. Double-Fronted Walls (`+fwd` outer promenade AND `-fwd` inner courtyard both get framed portals, dado wainscot, studs & casements!)
	var leaf_side_w: float = (w - door_w) * 0.5
	var lintel_h: float = h - door_h
	# Promenade Front (`+fwd`) — walk-through `KDoor` opening
	for sx2: float in [-1.0, 1.0]:
		var f_off: Vector3 = cpos + fwd * (d * 0.5) + right_v * (sx2 * (door_w * 0.5 + leaf_side_w * 0.5))
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, f_off + Vector3(0.0, h * 0.5, 0.0), right_v, fwd, leaf_side_w, h, wt)
		MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, f_off + Vector3(0.0, h * 0.5, 0.0), right_v, fwd, leaf_side_w, h, wt)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, f_off + fwd * 0.03 + Vector3(0.0, dado_h * 0.5, 0.0), right_v, fwd, leaf_side_w + 0.04, dado_h, wt + 0.06)
		if leaf_side_w >= 2.15:
			_emit_mullioned_window(win_st, trim_st, ast_c, f_off + fwd * (wt * 0.5 + 0.02) + Vector3(0.0, 1.82, 0.0), right_v, fwd, minf(1.45, leaf_side_w - 0.72), 1.22, slot_rid, skind)
			if floors >= 2:
				_emit_mullioned_window(win_st, trim_st, ast_c, f_off + fwd * (wt * 0.5 + 0.02) + Vector3(0.0, 5.45, 0.0), right_v, fwd, minf(1.45, leaf_side_w - 0.72), 1.18, slot_rid, skind)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, cpos + fwd * (d * 0.5) + Vector3(0.0, door_h + lintel_h * 0.5, 0.0), right_v, fwd, door_w, lintel_h, wt)
	for dj: float in [-1.0, 1.0]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cpos + fwd * (d * 0.5 + 0.04) + right_v * (dj * (door_w * 0.5 + 0.09)) + Vector3(0.0, door_h * 0.5, 0.0), Vector3.UP, right_v, door_h + 0.14, 0.18, wt + 0.10)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, cpos + fwd * (d * 0.5 + 0.06) + Vector3(0.0, door_h + 0.11, 0.0), right_v, fwd, door_w + 0.42, 0.22, wt + 0.12)

	# Courtyard Face (`-fwd` — directly visible across main platform courtyards like Ghostwood Hold!)
	var back_c: Vector3 = cpos - fwd * (d * 0.5)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, back_c + Vector3(0.0, h * 0.5, 0.0), right_v, -fwd, w, h, wt)
	MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, back_c + Vector3(0.0, h * 0.5, 0.0), right_v, -fwd, w, h, wt)
	# Courtyard timber dado wainscot, carved doorway with `door_carved_uv` leaf, flanking mullioned windows, planter boxes, lantern & banner!
	for b_sx: float in [-1.0, 1.0]:
		var b_off: Vector3 = back_c + right_v * (b_sx * (door_w * 0.5 + leaf_side_w * 0.5))
		MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, b_off - fwd * 0.04 + Vector3(0.0, dado_h * 0.5, 0.0), right_v, -fwd, leaf_side_w + 0.04, dado_h, wt + 0.06)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, b_off - fwd * (wt * 0.5 + 0.04) + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, right_v, h, 0.16, 0.12)
		if leaf_side_w >= 2.05:
			var bw_w: float = minf(1.52, leaf_side_w - 0.65)
			var bw_p: Vector3 = b_off - fwd * (wt * 0.5 + 0.03) + Vector3(0.0, 1.82, 0.0)
			_emit_mullioned_window(win_st, trim_st, ast_c, bw_p, -right_v, -fwd, bw_w, 1.24, slot_rid, skind)
			# Courtyard herb/flower planter box beneath window
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, bw_p - Vector3(0.0, 0.80, 0.0) - fwd * 0.16, right_v, -fwd, bw_w + 0.16, 0.24, 0.30)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(emerald_st, bw_p - Vector3(0.0, 0.64, 0.0) - fwd * 0.16, right_v, -fwd, bw_w, 0.16, 0.22)
			if floors >= 2:
				_emit_mullioned_window(win_st, trim_st, ast_c, b_off - fwd * (wt * 0.5 + 0.03) + Vector3(0.0, 5.45, 0.0), -right_v, -fwd, bw_w, 1.20, slot_rid, skind)
	# Courtyard framed carved timber door (`door_wood_st` recessed slightly in crimson/mahogany portal frame, keeping indoor back wall furniture intact!)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(door_wood_st, back_c - fwd * (wt * 0.5 + 0.03) + Vector3(0.0, door_h * 0.5, 0.0), -right_v, -fwd, door_w - 0.10, door_h - 0.06, 0.08)
	for bdj: float in [-1.0, 1.0]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, back_c - fwd * (wt * 0.5 + 0.06) + right_v * (bdj * (door_w * 0.5 + 0.08)) + Vector3(0.0, door_h * 0.5, 0.0), Vector3.UP, right_v, door_h + 0.14, 0.18, 0.16)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, back_c - fwd * (wt * 0.5 + 0.08) + Vector3(0.0, door_h + 0.12, 0.0), right_v, -fwd, door_w + 0.44, 0.22, 0.18)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, back_c - fwd * 0.36 + right_v * (door_w * 0.78) + Vector3(0.0, door_h - 0.12, 0.0), Vector3.UP, right_v, 0.34, 0.24, 0.24)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(bst_c, back_c - fwd * 0.34 - right_v * (door_w * 0.85) + Vector3(0.0, h * 0.58, 0.0), Vector3.UP, right_v, 2.15, 0.68, 0.04)

	# Side Walls (`±right_v`) with dado plinth, vertical studs & side casement windows
	for sx: float in [-1.0, 1.0]:
		var side_c: Vector3 = cpos + right_v * (sx * w * 0.5)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, side_c + Vector3(0.0, h * 0.5, 0.0), fwd, right_v * sx, d, h, wt)
		MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, side_c + Vector3(0.0, h * 0.5, 0.0), fwd, right_v * sx, d, h, wt)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, side_c + right_v * (sx * 0.03) + Vector3(0.0, dado_h * 0.5, 0.0), fwd, right_v * sx, d + 0.04, dado_h, wt + 0.06)
		for sz_w: float in [-0.26, 0.26]:
			_emit_mullioned_window(win_st, trim_st, ast_c, side_c + right_v * (sx * (wt * 0.5 + 0.03)) + fwd * (d * sz_w) + Vector3(0.0, 1.85, 0.0), fwd * sx, right_v * sx, 1.28, 1.16, slot_rid, skind)

	# Corner mahogany posts + upper wall-plate & carved tribal fascia beams on all 4 sides
	for cx_s: float in [-1.0, 1.0]:
		for cz_s: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cpos + right_v * (cx_s * w * 0.5) + fwd * (cz_s * d * 0.5) + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, right_v, h + 0.22, 0.34, 0.34)
	for fz_s: float in [-1.0, 1.0]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(ast_c, cpos + fwd * (fz_s * (d * 0.5 + 0.07)) + Vector3(0.0, h - 0.22, 0.0), right_v, fwd, w + 0.42, 0.30, 0.16)
	for fx_s: float in [-1.0, 1.0]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, cpos + right_v * (fx_s * (w * 0.5 + 0.06)) + Vector3(0.0, h - 0.22, 0.0), fwd, right_v, d + 0.36, 0.28, 0.14)
	if floors >= 2:
		for fz_m: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cpos + fwd * (fz_m * (d * 0.5 + 0.05)) + Vector3(0.0, 3.82, 0.0), right_v, fwd, w + 0.30, 0.20, 0.14)

	if floors >= 2:
		# Mezzanine floor slab (`y0 + 3.85 m`) + interior timber stair along side wall!
		var mez_d: float = d * 0.58
		var mez_c: Vector3 = cpos - fwd * (d * 0.5 - mez_d * 0.5) + Vector3(0.0, 3.80, 0.0)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, mez_c, right_v, fwd, w - 0.3, 0.20, mez_d)
		MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, mez_c, right_v, fwd, w - 0.3, 0.22, mez_d)
		var st_a: Vector3 = cpos + right_v * (w * 0.5 - 0.85) + fwd * (d * 0.35)
		var st_b: Vector3 = cpos + right_v * (w * 0.5 - 0.85) - fwd * (d * 0.08) + Vector3(0.0, 3.85, 0.0)
		var st_v: Vector3 = st_b - st_a
		var st_l: float = st_v.length()
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, (st_a + st_b) * 0.5, st_v / maxf(0.1, st_l), right_v, st_l, 0.22, 1.15)
		MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, (st_a + st_b) * 0.5, st_v / maxf(0.1, st_l), right_v, st_l, 0.24, 1.15)

	# 2. Architectural Role Features: Courtyard Verandas (`fancy`), Striped Awnings (`shop`), Balconies & Chimneys (`tavern`/`inn`)
	if skind == "fancy":
		var ver_d: float = 1.45
		for f_ver: float in [-1.0, 1.0]:
			var vc: Vector3 = cpos + fwd * (f_ver * (d * 0.5 + ver_d * 0.5))
			var v_roof_dir: Vector3 = (fwd * f_ver * ver_d - Vector3(0.0, 0.42, 0.0)).normalized()
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rst_c, vc + Vector3(0.0, 3.18, 0.0), v_roof_dir, right_v, Vector2(ver_d, 0.42).length() + 0.25, 0.12, w + 0.6)
			for vp_i: int in [-1, 0, 1]:
				if vp_i == 0:
					continue
				MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, vc + fwd * (f_ver * (ver_d * 0.42)) + right_v * (float(vp_i) * (w * 0.38)) + Vector3(0.0, 1.52, 0.0), Vector3.UP, right_v, 3.04, 0.20, 0.20)
	elif skind in ["shop", "toll_house"]:
		var awn_key: String = "awning_striped_warm" if (shash % 2 == 0) else "awning_striped_jade"
		if not banner_sts.has(awn_key):
			var aw_st := SurfaceTool.new(); aw_st.begin(Mesh.PRIMITIVE_TRIANGLES); banner_sts[awn_key] = aw_st
		var aw_c: SurfaceTool = banner_sts[awn_key]
		for f_aw: float in [-1.0, 1.0]:
			var aw_pos: Vector3 = cpos + fwd * (f_aw * (d * 0.5 + 0.92)) + Vector3(0.0, 2.86, 0.0)
			var aw_dir: Vector3 = (fwd * f_aw * 1.85 - Vector3(0.0, 0.48, 0.0)).normalized()
			MavsRefugeTerrainTrees._add_oriented_box_mesh(aw_c, aw_pos, aw_dir, right_v, 1.95, 0.07, w * 0.86)
			for as_x: float in [-1.0, 1.0]:
				var brk_v: Vector3 = (fwd * f_aw * 1.45 + Vector3(0.0, 0.85, 0.0)).normalized()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, cpos + fwd * (f_aw * (d * 0.5 + 0.65)) + right_v * (as_x * w * 0.36) + Vector3(0.0, 2.38, 0.0), brk_v, right_v, 1.65, 0.10, 0.10)
	elif skind in ["tavern", "inn", "mess"]:
		if floors >= 2:
			var bal_c: Vector3 = cpos - fwd * (d * 0.5 + 0.72) + Vector3(0.0, 3.82, 0.0)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, bal_c, right_v, fwd, w * 0.72, 0.16, 1.44)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, bal_c - fwd * 0.66 + Vector3(0.0, 0.96, 0.0), right_v, fwd, w * 0.72, 0.10, 0.10)
			for bp_i: int in range(-3, 4):
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, bal_c - fwd * 0.66 + right_v * (float(bp_i) / 3.0 * w * 0.34) + Vector3(0.0, 0.48, 0.0), Vector3.UP, right_v, 0.94, 0.09, 0.09)
		# Hearth smoke chimney rising cleanly above the roof!
		var chim_p: Vector3 = cpos - right_v * (w * 0.34) - fwd * (d * 0.22)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, chim_p + Vector3(0.0, (h + 3.4) * 0.5, 0.0), Vector3.UP, right_v, h + 3.4, 0.72, 0.72)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, chim_p + Vector3(0.0, h + 3.48, 0.0), right_v, fwd, 0.96, 0.18, 0.96)

	# 3. Varied Roof Silhouettes (`joglo`, `stave`, `hip`, `shrine`) with Solid Gable Tympanums, Soffits, Bargeboards & Ridge Finials!
	var roof_style: String = "joglo"
	if skind == "shrine":
		roof_style = "shrine"
	elif skind in ["tavern", "inn", "armoury", "silkhouse"]:
		roof_style = "stave"
	elif skind in ["barracks", "store", "dyeworks", "toll_house"] or (skind == "home" and shash % 4 == 3):
		roof_style = "hip"

	var use_formline_gable: bool = skind in ["fancy", "tavern", "inn", "shrine", "silkhouse", "armoury"] or (shash % 2 == 0)
	var gable_st: SurfaceTool = formline_gable_st if use_formline_gable else mahogany_st
	var barge_st: SurfaceTool = crimson_st if (shash % 2 == 0) else emerald_st

	if roof_style == "shrine":
		# Crimson perimeter colonnade + 3-tier `shingle_mahogany` & Formline pagoda shrine!
		for sp_i: int in [-1, 1]:
			for sp_j: int in [-1, 1]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, cpos + right_v * (float(sp_i) * (w * 0.5 + 0.55)) + fwd * (float(sp_j) * (d * 0.5 + 0.55)) + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, right_v, h, 0.26, 0.26)
		for ti_s: int in range(3):
			var sc_f: float = 1.0 - float(ti_s) * 0.24
			var ty_s: float = h + float(ti_s) * 1.48
			var tw_s: float = (w + 1.8) * sc_f
			var td_s: float = (d + 1.8) * sc_f
			var tr_h: float = 1.15
			var hs_s: float = tw_s * 0.5
			var sl_s: float = Vector2(hs_s, tr_h).length()
			if ti_s > 0:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(formline_gable_st, cpos + Vector3(0.0, ty_s - 0.24, 0.0), right_v, fwd, tw_s * 0.84, 0.52, td_s * 0.84)
			for f_g: float in [-1.0, 1.0]:
				_emit_gable_tympanum(formline_gable_st, cpos + fwd * (f_g * (td_s * 0.44)) + Vector3(0.0, ty_s, 0.0), right_v * f_g, fwd * f_g, tw_s * 0.88, tr_h, 0.24)
			for sg_s2: float in [-1.0, 1.0]:
				var sdir2: Vector3 = (right_v * (sg_s2 * hs_s) - Vector3(0.0, tr_h, 0.0)).normalized()
				var rmid2: Vector3 = cpos + Vector3(0.0, ty_s + tr_h * 0.5, 0.0) + right_v * (sg_s2 * hs_s * 0.5)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rst_c, rmid2, sdir2, fwd, sl_s, 0.16, td_s)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(soffit_st, rmid2 - Vector3(0.0, 0.09, 0.0), sdir2, fwd, sl_s - 0.06, 0.06, td_s - 0.12)
				for fg_b: float in [-1.0, 1.0]:
					MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st if ti_s % 2 == 0 else emerald_st, rmid2 + fwd * (fg_b * td_s * 0.5), sdir2, fwd, sl_s + 0.18, 0.22, 0.18)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, cpos + Vector3(0.0, h + 4.55, 0.0), Vector3.UP, right_v, 1.35, 0.28, 0.28)
	elif roof_style == "stave":
		# 2-Tier Stave Roof: lower eave apron + clerestory window drum + steep upper peak with solid Formline gables & crossed finials!
		var low_rise: float = 1.25
		var low_hs: float = w * 0.5 + 0.92
		var low_sl: float = Vector2(low_hs, low_rise).length()
		for sg_l: float in [-1.0, 1.0]:
			var ldir: Vector3 = (right_v * (sg_l * low_hs) - Vector3(0.0, low_rise, 0.0)).normalized()
			var lmid: Vector3 = cpos + Vector3(0.0, h + low_rise * 0.5, 0.0) + right_v * (sg_l * low_hs * 0.5)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rst_c, lmid, ldir, fwd, low_sl, 0.16, d + 1.65)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(soffit_st, lmid - Vector3(0.0, 0.09, 0.0), ldir, fwd, low_sl - 0.06, 0.06, d + 1.50)
		for fg_l: float in [-1.0, 1.0]:
			_emit_gable_tympanum(gable_st, cpos + fwd * (fg_l * (d * 0.5 + 0.02)) + Vector3(0.0, h - 0.04, 0.0), right_v * fg_l, fwd * fg_l, w + 0.16, low_rise + 0.08, 0.26)
		var drum_w: float = w * 0.68
		var drum_d: float = d * 0.76
		var drum_h_st: float = 0.92
		var drum_y0: float = h + low_rise * 0.78
		MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cpos + Vector3(0.0, drum_y0 + drum_h_st * 0.5, 0.0), right_v, fwd, drum_w, drum_h_st, drum_d)
		for df_s: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(win_st, cpos + fwd * (df_s * (drum_d * 0.5 + 0.02)) + Vector3(0.0, drum_y0 + drum_h_st * 0.52, 0.0), right_v, fwd, drum_w * 0.74, drum_h_st * 0.56, 0.08)
		var top_y0: float = drum_y0 + drum_h_st - 0.05
		var top_rise: float = 1.95
		var top_hs: float = drum_w * 0.5 + 0.68
		var top_sl: float = Vector2(top_hs, top_rise).length()
		for fg_t: float in [-1.0, 1.0]:
			_emit_gable_tympanum(formline_gable_st, cpos + fwd * (fg_t * (drum_d * 0.5 + 0.02)) + Vector3(0.0, top_y0, 0.0), right_v * fg_t, fwd * fg_t, drum_w + 0.12, top_rise, 0.24)
		for sg_t: float in [-1.0, 1.0]:
			var tdir: Vector3 = (right_v * (sg_t * top_hs) - Vector3(0.0, top_rise, 0.0)).normalized()
			var tmid: Vector3 = cpos + Vector3(0.0, top_y0 + top_rise * 0.5, 0.0) + right_v * (sg_t * top_hs * 0.5)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rst_c, tmid, tdir, fwd, top_sl, 0.17, drum_d + 1.35)
			for fg_tb: float in [-1.0, 1.0]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(barge_st, tmid + fwd * (fg_tb * (drum_d * 0.5 + 0.66)), tdir, fwd, top_sl + 0.22, 0.24, 0.16)
		var peak_y: float = top_y0 + top_rise + 0.12
		MavsRefugeTerrainTrees._add_oriented_box_mesh(ast_c, cpos + Vector3(0.0, peak_y, 0.0), fwd, right_v, drum_d + 1.95, 0.26, 0.26)
		for fn_s: float in [-1.0, 1.0]:
			var f_peak: Vector3 = cpos + fwd * (fn_s * (drum_d * 0.5 + 0.88)) + Vector3(0.0, peak_y + 0.36, 0.0)
			for cr_s: float in [-1.0, 1.0]:
				var horn_d: Vector3 = (Vector3(0.0, 0.85, 0.0) + right_v * (cr_s * 0.55)).normalized()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, f_peak, horn_d, fwd, 1.05, 0.13, 0.13)
	elif roof_style == "hip":
		# 4-Sloped Overhanging Hipped Pavilion Roof (solid enclosed slopes on all 4 sides!)
		var hip_rise: float = 2.25
		var hw_r: float = w * 0.5 + 0.85
		var hd_r: float = d * 0.5 + 0.85
		var ridge_half: float = maxf(0.8, hd_r - hw_r * 0.72)
		var p_r0: Vector3 = cpos + Vector3(0.0, h + hip_rise, 0.0) - fwd * ridge_half
		var p_r1: Vector3 = cpos + Vector3(0.0, h + hip_rise, 0.0) + fwd * ridge_half
		var c_fl: Vector3 = cpos + Vector3(0.0, h - 0.12, 0.0) + fwd * hd_r - right_v * hw_r
		var c_fr: Vector3 = cpos + Vector3(0.0, h - 0.12, 0.0) + fwd * hd_r + right_v * hw_r
		var c_bl: Vector3 = cpos + Vector3(0.0, h - 0.12, 0.0) - fwd * hd_r - right_v * hw_r
		var c_br: Vector3 = cpos + Vector3(0.0, h - 0.12, 0.0) - fwd * hd_r + right_v * hw_r
		var n_l_hip: Vector3 = (-right_v * hip_rise + Vector3(0.0, hw_r, 0.0)).normalized()
		var n_r_hip: Vector3 = (right_v * hip_rise + Vector3(0.0, hw_r, 0.0)).normalized()
		var n_f_hip: Vector3 = (fwd * hip_rise + Vector3(0.0, maxf(0.5, hd_r - ridge_half), 0.0)).normalized()
		var n_b_hip: Vector3 = (-fwd * hip_rise + Vector3(0.0, maxf(0.5, hd_r - ridge_half), 0.0)).normalized()
		MavsRefugeTerrainTrees._emit_quad_outward(rst_c, c_bl, n_l_hip, Vector2(0, 1), c_fl, n_l_hip, Vector2(1, 1), p_r1, n_l_hip, Vector2(0.8, 0), p_r0, n_l_hip, Vector2(0.2, 0))
		MavsRefugeTerrainTrees._emit_quad_outward(rst_c, c_fr, n_r_hip, Vector2(0, 1), c_br, n_r_hip, Vector2(1, 1), p_r0, n_r_hip, Vector2(0.8, 0), p_r1, n_r_hip, Vector2(0.2, 0))
		MavsRefugeTerrainTrees._emit_tri_outward(rst_c, c_fl, n_f_hip, Vector2(0, 1), c_fr, n_f_hip, Vector2(1, 1), p_r1, n_f_hip, Vector2(0.5, 0), n_f_hip)
		MavsRefugeTerrainTrees._emit_tri_outward(rst_c, c_br, n_b_hip, Vector2(0, 1), c_bl, n_b_hip, Vector2(1, 1), p_r0, n_b_hip, Vector2(0.5, 0), n_b_hip)
		# Flat eave soffit closure so looking up under the hipped overhang is 100% solid!
		MavsRefugeTerrainTrees._add_oriented_box_mesh(soffit_st, cpos + Vector3(0.0, h - 0.06, 0.0), right_v, fwd, hw_r * 2.0 - 0.12, 0.08, hd_r * 2.0 - 0.12)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(ast_c, cpos + Vector3(0.0, h + hip_rise + 0.08, 0.0), fwd, right_v, ridge_half * 2.0 + 0.55, 0.24, 0.24)
		for hf_s: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(barge_st, cpos + fwd * (hf_s * ridge_half) + Vector3(0.0, h + hip_rise + 0.44, 0.0), Vector3.UP, right_v, 0.72, 0.20, 0.20)
	else:
		# `joglo` / Classical Carved-Gable Roof: Solid Formline/Timber Gable Tympanums, Deep Soffits, Carved Bargeboards & Terraced Crown!
		var roof_rise: float = 2.45
		var half_span: float = w * 0.5 + 0.92
		var slope_l: float = Vector2(half_span, roof_rise).length()
		var wall_gable_rise: float = roof_rise * (w * 0.5 / half_span) + 0.08
		for fg_j: float in [-1.0, 1.0]:
			var gb_c: Vector3 = cpos + fwd * (fg_j * (d * 0.5 + 0.02)) + Vector3(0.0, h - 0.05, 0.0)
			_emit_gable_tympanum(gable_st, gb_c, right_v * fg_j, fwd * fg_j, w + 0.22, wall_gable_rise, 0.28)
			# Carved timber collar-tie beam + louvered smoke-vent diamond inside the gable peak!
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, gb_c + fwd * (fg_j * 0.15) + Vector3(0.0, wall_gable_rise * 0.42, 0.0), right_v, fwd, (w + 0.1) * 0.58, 0.16, 0.12)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, gb_c + fwd * (fg_j * 0.16) + Vector3(0.0, wall_gable_rise * 0.68, 0.0), Vector3.UP, right_v, 0.48, 0.36, 0.10)
		for sg_r: float in [-1.0, 1.0]:
			var slope_dir: Vector3 = (right_v * (sg_r * half_span) - Vector3(0.0, roof_rise, 0.0)).normalized()
			var r_mid: Vector3 = cpos + Vector3(0.0, h + roof_rise * 0.5, 0.0) + right_v * (sg_r * half_span * 0.5)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rst_c, r_mid, slope_dir, fwd, slope_l, 0.18, d + 1.70)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(soffit_st, r_mid - Vector3(0.0, 0.10, 0.0), slope_dir, fwd, slope_l - 0.06, 0.06, d + 1.56)
			# Exposed eave rafter tails & carved front/back bargeboard rakes!
			for fg_rk: float in [-1.0, 1.0]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(barge_st, r_mid + fwd * (fg_rk * (d * 0.5 + 0.84)), slope_dir, fwd, slope_l + 0.24, 0.26, 0.16)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, r_mid + fwd * (fg_rk * (d * 0.5 + 0.72)) - Vector3(0.0, 0.12, 0.0), slope_dir, fwd, slope_l, 0.14, 0.12)
		# Projecting ridge crest beam + twin carved Quetzal/Beast ridge finials + king-post!
		MavsRefugeTerrainTrees._add_oriented_box_mesh(ast_c, cpos + Vector3(0.0, h + roof_rise + 0.12, 0.0), fwd, right_v, d + 2.25, 0.26, 0.26)
		for fn_j: float in [-1.0, 1.0]:
			var fin_p: Vector3 = cpos + fwd * (fn_j * (d * 0.5 + 0.92)) + Vector3(0.0, h + roof_rise + 0.46, 0.0)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(barge_st, fin_p, Vector3.UP, right_v, 0.76, 0.18, 0.22)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, fin_p - Vector3(0.0, 0.62, 0.0) - fwd * (fn_j * 0.08), Vector3.UP, right_v, 0.85, 0.16, 0.16)

	# Hanging tribal banner + front promenade doorway lantern
	MavsRefugeTerrainTrees._add_oriented_box_mesh(bst_c, cpos + fwd * (d * 0.5 + 0.35) + right_v * (door_w * 0.85) + Vector3(0.0, h * 0.58, 0.0), Vector3.UP, right_v, 2.25, 0.72, 0.04)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, cpos + fwd * (d * 0.5 + 0.38) - right_v * (door_w * 0.75) + Vector3(0.0, door_h - 0.15, 0.0), Vector3.UP, right_v, 0.34, 0.24, 0.24)

	# Swinging `KDoor` front door (`open = 0.82` by default so interiors & sim residents walk smoothly!)
	var lot_xf := Transform3D(Basis(Vector3.UP, yaw), cpos)
	KratorKitDoors.add_building_doors(canopy_door_rig, {
		"id": str(slot["id"]),
		"kit_id": "longsong",
		"piece_key": skind,
		"building_name": skind,
		"transform": lot_xf,
		"lighting": {
			"portals": [{
				"id": str(slot["id"]) + ".fd0",
				"pos": [0.0, 0.0, d * 0.5],
				"yaw": 0.0,
				"w": door_w,
				"h": door_h,
				"t": 0.07,
				"doorKind": "swing",
				"pair": door_w >= 1.6,
				"kind": "door",
			}],
		},
	}, true)
	var doors_arr: Array = canopy_door_rig.get("doors", [])
	if not doors_arr.is_empty():
		var last_d: Dictionary = doors_arr[doors_arr.size() - 1]
		for lf_mi_v: Variant in last_d.get("leaves", []):
			if lf_mi_v is MeshInstance3D:
				(lf_mi_v as MeshInstance3D).material_override = mat_lib.get_mat("door_carved_uv")

	# Canonical `Tł'aai` carved lintel plaque on BOTH promenade & courtyard faces of civic/trade buildings
	if skind in ["tavern", "inn", "shrine", "shop", "silkhouse", "dyeworks", "armoury", "toll_house", "mess"]:
		for plq_s: float in [-1.0, 1.0]:
			var plq_mi := MeshInstance3D.new()
			plq_mi.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(1.85, 0.44, 0.08), 0.022)
			plq_mi.global_transform = Transform3D(Basis(right_v * plq_s, Vector3.UP, fwd * plq_s), cpos + fwd * (plq_s * (d * 0.5 + 0.16)) + Vector3(0.0, door_h + 0.36, 0.0))
			plq_mi.material_override = mat_lib.get_tlaai_plaque_mat(str(tm["motto"]), tribe_k)
			plaques_grp.add_child(plq_mi)

	# Warm occupancy-linked indoor OmniLight (`layers = 3`, distance-culled, turns OFF when room sleeps!)
	_spawn_indoor_omni(lights_grp, cpos + Vector3(0.0, 2.75, 0.0), cool_l, 1.15, maxf(w, d) * 1.15, slot_rid, skind)
	interiors.furnish_deck_slot(p, slot, interiors_root)


func _build_lower_room_enclosure(
	p: Dictionary,
	rm_d: Dictionary,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	wall_st: SurfaceTool,
	trim_st: SurfaceTool,
	web_st: SurfaceTool,
	win_st: SurfaceTool,
	mahogany_st: SurfaceTool,
	crimson_st: SurfaceTool,
	door_wood_st: SurfaceTool,
	col_sb: StaticBody3D,
	lights_grp: Node3D,
	interiors_root: Node3D
) -> void:
	var a0: float = float(rm_d["a0"])
	var a1: float = float(rm_d["a1"])
	var am: float = 0.5 * (a0 + a1)
	var r0: float = float(rm_d["r0"])
	var r1: float = float(rm_d["r1"])
	var y0: float = float(rm_d["y"])
	var h: float = float(rm_d["H"]) + 0.04 # Overlap slightly into slab soffit so zero hairline gap at ceiling!
	var kind_s: String = str(rm_d["kind"])
	var use_s: String = str(rm_d["use"])
	var rm_id: String = str(rm_d["id"])
	_ensure_room_light_entry(rm_id, use_s)

	# 1. Both Radial Partition Walls (`a0` AND `a1`) — seals stairwell flanks so you NEVER see inside rooms through stairwell side gaps!
	for part_a: float in [a0, a1]:
		var p_in_r: Vector2 = MavsRefugeLayout.plat_xz(p, r0, part_a)
		var p_out_r: Vector2 = MavsRefugeLayout.plat_xz(p, r1, part_a)
		var v_rad := Vector3(p_out_r.x - p_in_r.x, 0.0, p_out_r.y - p_in_r.y)
		var l_rad: float = v_rad.length()
		if l_rad > 0.5:
			var mid_r := Vector3(0.5 * (p_in_r.x + p_out_r.x), y0 + h * 0.5, 0.5 * (p_in_r.y + p_out_r.y))
			var tan_r := Vector3(-v_rad.z, 0.0, v_rad.x).normalized()
			if kind_s == "web":
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(mid_r.x, y0 + 0.55, mid_r.z), v_rad / l_rad, tan_r, l_rad, 1.10, 0.22)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(p_out_r.x, y0 + h * 0.5, p_out_r.y), Vector3.UP, tan_r, h, 0.26, 0.26)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(web_st, mid_r, v_rad / l_rad, tan_r, l_rad, h * 0.92, 0.06)
				interiors.places.block(Vector3(mid_r.x, y0, mid_r.z), atan2(v_rad.x, v_rad.z), Vector3(0.26, h, l_rad + 0.26))
			elif kind_s not in ["roost", "hangar"]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, mid_r, v_rad / l_rad, tan_r, l_rad, h, 0.24)
				MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, mid_r, v_rad / l_rad, tan_r, l_rad, h, 0.24)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(mid_r.x, y0 + 0.42, mid_r.z), v_rad / l_rad, tan_r, l_rad + 0.04, 0.84, 0.28)

	# 2. Inner Concourse Wall at `r0` with Walkable Framed Doorways into Interior Concourse Hall & Wide Hangar-Bay Portals!
	var skip_core_gate: bool = false
	if str(p.get("kind", "")) == "gate" and p.has("gatePassage"):
		var gp_d: Dictionary = p["gatePassage"]
		if int(rm_d.get("lvl", -1)) == int(gp_d.get("lvl", -2)) and MavsRefugeLayout.ang_dist(am, float(gp_d["ang"])) < 0.34:
			skip_core_gate = true
	if not skip_core_gate:
		var c0_2: Vector2 = MavsRefugeLayout.plat_xz(p, r0, a0)
		var c1_2: Vector2 = MavsRefugeLayout.plat_xz(p, r0, a1)
		var cv := Vector3(c1_2.x - c0_2.x, 0.0, c1_2.y - c0_2.y)
		var clen: float = cv.length()
		if clen > 0.6:
			var cdir: Vector3 = cv / clen
			var cin := Vector3(-cdir.z, 0.0, cdir.x) # faces inward onto the Interior Concourse Ring-Hall!
			var cmid_flr := Vector3(0.5 * (c0_2.x + c1_2.x), y0, 0.5 * (c0_2.y + c1_2.y))
			if kind_s in ["roost", "hangar"]:
				# Wide arched Timber Hangar-Bay Portal connecting the Interior Concourse Ring-Hall directly to each Flyer Hangar Bay!
				var portal_w: float = minf(clen - 1.10, 4.20 if kind_s == "hangar" else 3.20)
				if clen > portal_w + 1.10:
					var h_side_w: float = (clen - portal_w) * 0.5
					for sg_hb: float in [-1.0, 1.0]:
						var hc_p: Vector3 = cmid_flr + cdir * (sg_hb * (portal_w * 0.5 + h_side_w * 0.5))
						MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, hc_p + Vector3(0.0, h * 0.5, 0.0), cdir, cin, h_side_w + 0.06, h, 0.28)
						MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, hc_p + Vector3(0.0, h * 0.5, 0.0), cdir, cin, h_side_w + 0.06, h, 0.28)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, hc_p + Vector3(0.0, 0.45, 0.0), cdir, cin, h_side_w + 0.12, 0.90, 0.36)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cmid_flr + cdir * (sg_hb * (portal_w * 0.5 + 0.14)) + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, cdir, h, 0.32, 0.42)
					var lint_hb: float = maxf(0.55, h - 3.65)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cmid_flr + Vector3(0.0, h - lint_hb * 0.5, 0.0), cdir, cin, portal_w + 0.36, lint_hb, 0.34)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, cmid_flr + Vector3(0.0, h - lint_hb - 0.10, 0.0), cdir, cin, portal_w + 0.52, 0.20, 0.40)
				else:
					MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, Vector3(c0_2.x, y0 + h * 0.5, c0_2.y), Vector3.UP, cdir, h, 0.30, 0.30)
					interiors.places.block(Vector3(c0_2.x, y0, c0_2.y), 0.0, Vector3(0.3, h, 0.3))
					MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, cmid_flr + Vector3(0.0, h - 0.24, 0.0), cdir, cin, clen, 0.44, 0.30)
			elif clen > 3.10:
				# Framed Walk-Through Concourse Doorway (`w = 1.62 m`) + Ajar Carved Timber Door + Flanking Occupancy-Lit Windows!
				var c_door_w: float = 1.62
				var c_door_h: float = minf(2.42, h - 0.65)
				var c_side_w: float = (clen - c_door_w) * 0.5
				for sg_c: float in [-1.0, 1.0]:
					var sc_c: Vector3 = cmid_flr + cdir * (sg_c * (c_door_w * 0.5 + c_side_w * 0.5))
					MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st if kind_s != "web" else trim_st, sc_c + Vector3(0.0, h * 0.5, 0.0), cdir, cin, c_side_w + 0.08, h, 0.28)
					MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, sc_c + Vector3(0.0, h * 0.5, 0.0), cdir, cin, c_side_w + 0.08, h, 0.28)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, sc_c + Vector3(0.0, 0.42, 0.0), cdir, cin, c_side_w + 0.12, 0.84, 0.36)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, cmid_flr + cdir * (sg_c * (c_door_w * 0.5 + 0.09)) + Vector3(0.0, c_door_h * 0.5, 0.0), Vector3.UP, cdir, c_door_h + 0.10, 0.18, 0.36)
					if c_side_w >= 1.75:
						_emit_mullioned_window(win_st, trim_st, mahogany_st, sc_c + cin * 0.15 + Vector3(0.0, 1.82, 0.0), cdir, cin, minf(1.26, c_side_w - 0.52), 1.08, rm_id, use_s)
				var c_lint_h: float = h - c_door_h
				MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st if kind_s != "web" else trim_st, cmid_flr + Vector3(0.0, c_door_h + c_lint_h * 0.5, 0.0), cdir, cin, c_door_w + 0.16, c_lint_h, 0.28)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, cmid_flr + Vector3(0.0, c_door_h + 0.10, 0.0), cdir, cin, c_door_w + 0.40, 0.20, 0.36)
				# Ajar carved door leaf swung inward into room corner so walker & NPCs pass freely!
				var open_dir: Vector3 = (-cin * 0.88 + cdir * 0.47).normalized()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(door_wood_st, cmid_flr - cdir * (c_door_w * 0.42) - cin * 0.48 + Vector3(0.0, c_door_h * 0.49, 0.0), open_dir, Vector3(-open_dir.z, 0.0, open_dir.x), 1.05, c_door_h - 0.06, 0.07)
				interiors.places.block(cmid_flr, atan2(cin.x, cin.z), Vector3(c_door_w, c_door_h, 2.0))         # (nor in the doorway, where the leaf is)
			else:
				var cmid := Vector3(cmid_flr.x, y0 + h * 0.5, cmid_flr.z)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st if kind_s != "web" else trim_st, cmid, cdir, cin, clen + 0.16, h, 0.28)
				MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, cmid, cdir, cin, clen + 0.16, h, 0.28)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(cmid.x, y0 + 0.42, cmid.z), cdir, cin, clen + 0.20, 0.84, 0.36)

	# 3. Outer Gallery Wall at `r1` with Framed Portal (`w = 2.10 m`), Dado Trim & Flanking Mullioned Casement Windows!
	if kind_s in ["apt", "store", "work"]:
		var f0_2: Vector2 = MavsRefugeLayout.plat_xz(p, r1, a0)
		var f1_2: Vector2 = MavsRefugeLayout.plat_xz(p, r1, a1)
		var fv := Vector3(f1_2.x - f0_2.x, 0.0, f1_2.y - f0_2.y)
		var flen: float = fv.length()
		if flen > 3.2:
			var fdir: Vector3 = fv / flen
			var fout := Vector3(fdir.z, 0.0, -fdir.x)
			var fmid := Vector3(0.5 * (f0_2.x + f1_2.x), y0, 0.5 * (f0_2.y + f1_2.y))
			var open_w: float = 2.10
			var side_w: float = (flen - open_w) * 0.5
			for sg_f: float in [-1.0, 1.0]:
				var sc_p: Vector3 = fmid + fdir * (sg_f * (open_w * 0.5 + side_w * 0.5))
				MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, sc_p + Vector3(0.0, h * 0.5, 0.0), fdir, fout, side_w + 0.06, h, 0.28)
				MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, sc_p + Vector3(0.0, h * 0.5, 0.0), fdir, fout, side_w + 0.06, h, 0.28)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, sc_p + Vector3(0.0, 0.42, 0.0), fdir, fout, side_w + 0.10, 0.84, 0.34)
				if side_w >= 1.85:
					_emit_mullioned_window(win_st, trim_st, trim_st, sc_p + fout * 0.15 + Vector3(0.0, 1.82, 0.0), fdir, fout, minf(1.32, side_w - 0.55), 1.12, rm_id, use_s)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, fmid + fdir * (sg_f * (open_w * 0.5 + 0.08)) + Vector3(0.0, (h - 0.95) * 0.5, 0.0), Vector3.UP, fdir, h - 0.95, 0.18, 0.34)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, fmid + Vector3(0.0, h - 0.52, 0.0), fdir, fout, open_w + 0.2, 1.04, 0.28)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, fmid + Vector3(0.0, h - 1.02, 0.0), fdir, fout, open_w + 0.44, 0.20, 0.34)
		elif flen > 0.6:
			var fdir_s: Vector3 = fv / flen
			var fout_s := Vector3(fdir_s.z, 0.0, -fdir_s.x)
			var fmid_s := Vector3(0.5 * (f0_2.x + f1_2.x), y0 + h * 0.5, 0.5 * (f0_2.y + f1_2.y))
			MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, fmid_s, fdir_s, fout_s, flen + 0.08, h, 0.28)
			MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, fmid_s, fdir_s, fout_s, flen + 0.08, h, 0.28)
	elif kind_s == "web":
		# Translucent spider-silk web archways framed by dark-ironwood gallery posts & lintels!
		var w0_2: Vector2 = MavsRefugeLayout.plat_xz(p, r1, a0)
		var w1_2: Vector2 = MavsRefugeLayout.plat_xz(p, r1, a1)
		var wv := Vector3(w1_2.x - w0_2.x, 0.0, w1_2.y - w0_2.y)
		var wlen: float = wv.length()
		if wlen > 2.0:
			var wdir: Vector3 = wv / wlen
			var wout := Vector3(wdir.z, 0.0, -wdir.x)
			var wmid := Vector3(0.5 * (w0_2.x + w1_2.x), y0 + h * 0.72, 0.5 * (w0_2.y + w1_2.y))
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(wmid.x, y0 + h - 0.18, wmid.z), wdir, wout, wlen + 0.1, 0.32, 0.28)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(web_st, wmid, wdir, wout, wlen * 0.88, h * 0.52, 0.05)

	if use_s in ["communal_kitchen", "work", "web_reel", "web_nursery"] or (kind_s == "apt" and int(rm_id.hash() & 3) == 0):
		var cm_xz: Vector2 = MavsRefugeLayout.plat_xz(p, 0.5 * (r0 + r1), am)
		_spawn_indoor_omni(lights_grp, Vector3(cm_xz.x, y0 + h * 0.72, cm_xz.y), false, 1.05, 13.5, rm_id, use_s)

	interiors.furnish_lower_room(p, rm_d, interiors_root)
	var _unused := mat_lib


func _build_interior_concourse_halls(
	p: Dictionary,
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	wall_st: SurfaceTool,
	trim_st: SurfaceTool,
	mahogany_st: SurfaceTool,
	crimson_st: SurfaceTool,
	door_wood_st: SurfaceTool,
	lan_st: SurfaceTool,
	col_sb: StaticBody3D,
	lights_grp: Node3D,
	plaques_grp: Node3D,
	interiors_root: Node3D
) -> void:
	## Fills the interior drum `[r_trunk .. lv["Rin"]]` of every multi-tier platform with walkable
	## 360° Interior Concourse Ring-Halls, Trunk-Collar Galleries, Radial Spoke Corridors aligned with
	## stair bays, and structural Vaulted Core Chambers — connecting all interior rooms and hangar bays!
	var is_main: bool = bool(p.get("main", false))
	var levels: Array = p["levels"]
	var pid: int = int(p["id"])
	var tribe_k: String = str(p.get("tribe", "quetzal"))
	var tm: Dictionary = MavsRefugeLayout.TRIBAL_TRADEMARKS.get(tribe_k, MavsRefugeLayout.TRIBAL_TRADEMARKS["quetzal"])

	if not is_main:
		# Multi-level satellite platform: central octagonal timber King-Post, cross-tie beams & warm hall lantern!
		for sk: int in range(1, levels.size()):
			var slv: Dictionary = levels[sk]
			var sy: float = float(slv["y"])
			var sh: float = float(slv["H"]) + 0.04
			var s_rin: float = float(slv["Rin"])
			var c_sat := Vector3(float(p["x"]), sy, float(p["z"]))
			var hall_id_s: String = "%s_sat_hall_L%d" % [str(p["name"]).to_snake_case(), sk]
			MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, c_sat + Vector3(0.0, sh * 0.5, 0.0), Vector3.UP, Vector3.RIGHT, sh, 0.52, 0.52)
			MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, c_sat + Vector3(0.0, sh * 0.5, 0.0), Vector3.UP, Vector3.RIGHT, sh, 0.52, 0.52)
			for bm_a: int in range(4):
				var ba: float = float(bm_a) * PI * 0.5 + float(p.get("ry", 0.0))
				var bdir := Vector3(cos(ba), 0.0, sin(ba))
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, c_sat + bdir * (s_rin * 0.5) + Vector3(0.0, sh - 0.18, 0.0), bdir, Vector3(-bdir.z, 0.0, bdir.x), maxf(1.5, s_rin), 0.28, 0.24)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, c_sat + Vector3(0.85, sh - 0.52, 0.0), Vector3.UP, Vector3.RIGHT, 0.34, 0.24, 0.24)
			_spawn_indoor_omni(lights_grp, c_sat + Vector3(0.0, sh * 0.68, 0.0), false, 0.95, maxf(10.0, s_rin * 1.4), hall_id_s, "conc_hall")
			stats["interior_halls"] = int(stats["interior_halls"]) + 1
		return

	if not p.has("tree_id"):
		return
	var tr: Dictionary = layout.trees[int(p["tree_id"])]

	# Gather radial spoke angles aligned with all stair bays (`p["bays"]`) + supplemental cross-spokes so >= 4 spokes!
	var spoke_angs: Array[float] = []
	for bv: Variant in p["bays"]:
		spoke_angs.append(MavsRefugeLayout.wrap_pi(float((bv as Dictionary)["ang"])))
	if p.has("gatePassage"):
		spoke_angs.append(MavsRefugeLayout.wrap_pi(float((p["gatePassage"] as Dictionary)["ang"])))
	for extra_i: int in range(6):
		if spoke_angs.size() >= 6:
			break
		var cand_a: float = MavsRefugeLayout.wrap_pi(float(extra_i) / 6.0 * TAU + 0.38)
		var ok_sp: bool = true
		for ex_a: float in spoke_angs:
			if MavsRefugeLayout.ang_dist(cand_a, ex_a) < 0.68:
				ok_sp = false
				break
		if ok_sp:
			spoke_angs.append(cand_a)
	spoke_angs.sort()

	for k: int in range(1, levels.size()):
		var lv: Dictionary = levels[k]
		var y0: float = float(lv["y"])
		var h: float = float(lv["H"]) + 0.04
		var r_room_in: float = float(lv["Rin"])
		var r_trunk: float = MavsRefugeLayout.trunk_r(tr, y0 + h * 0.5)
		var avail_span: float = r_room_in - r_trunk
		if avail_span < 8.5:
			continue

		var conc_hall_id: String = "%s_concourse_L%d" % [str(p["name"]).to_snake_case(), k]
		_ensure_room_light_entry(conc_hall_id, "conc_hall")

		var outer_hall_w: float = clampf(avail_span * 0.22, 4.8, 6.8)
		var trunk_hall_w: float = clampf(avail_span * 0.18, 4.2, 5.8)
		var r_conc_in: float = r_room_in - outer_hall_w
		var r_trunk_out: float = r_trunk + trunk_hall_w
		var spoke_w: float = 5.0

		# A. Trunk-Collar Ring Gallery (`r_trunk` -> `r_trunk_out`): mahogany dado ring around trunk bark + colonnade at `r_trunk_out`!
		var n_tr_seg: int = 24
		for ts_i: int in range(n_tr_seg):
			var ta0: float = float(ts_i) / float(n_tr_seg) * TAU
			var ta1: float = float(ts_i + 1) / float(n_tr_seg) * TAU
			var tam: float = 0.5 * (ta0 + ta1)
			var tk0: Vector2 = MavsRefugeLayout.plat_xz(p, r_trunk + 0.35, ta0)
			var tk1: Vector2 = MavsRefugeLayout.plat_xz(p, r_trunk + 0.35, ta1)
			var tk_v := Vector3(tk1.x - tk0.x, 0.0, tk1.y - tk0.y)
			var tk_l: float = tk_v.length()
			if tk_l > 0.3:
				var tk_dir: Vector3 = tk_v / tk_l
				var tk_out := Vector3(tk_dir.z, 0.0, -tk_dir.x)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, Vector3(0.5 * (tk0.x + tk1.x), y0 + 0.52, 0.5 * (tk0.y + tk1.y)), tk_dir, tk_out, tk_l + 0.08, 1.04, 0.32)
			if ts_i % 2 == 0:
				var col_tr: Vector2 = MavsRefugeLayout.plat_xz(p, r_trunk_out, ta0)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, Vector3(col_tr.x, y0 + h * 0.5, col_tr.y), Vector3.UP, Vector3(-sin(ta0), 0.0, cos(ta0)), h, 0.36, 0.36)
				if ts_i % 6 == 0:
					MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, Vector3(col_tr.x, y0 + 2.65, col_tr.y) + Vector3(cos(ta0), 0.0, sin(ta0)) * 0.28, Vector3.UP, Vector3.RIGHT, 0.34, 0.24, 0.24)
					if ts_i == 0:
						_spawn_indoor_omni(lights_grp, Vector3(col_tr.x, y0 + h * 0.70, col_tr.y), false, 1.20, 22.0, conc_hall_id, "conc_hall")
			var _unused_tam: float = tam

		# B. If `r_conc_in > r_trunk_out + 4.0`, build Radial Spoke Corridors + Enclosed Vaulted Core Chambers between spokes!
		if r_conc_in > r_trunk_out + 4.5 and spoke_angs.size() >= 3:
			for si_sp: int in range(spoke_angs.size()):
				var sa_0: float = spoke_angs[si_sp]
				var sa_1: float = spoke_angs[(si_sp + 1) % spoke_angs.size()]
				if si_sp == spoke_angs.size() - 1:
					sa_1 += TAU

				# Radial Spoke Hall side walls, overhead coffered tie-beams, warm lanterns & `Tł'aai` wayfinding plaque!
				var sp_dir2 := Vector2(cos(sa_0), sin(sa_0))
				var sp_dir3 := Vector3(sp_dir2.x, 0.0, sp_dir2.y)
				var sp_tan3 := Vector3(-sp_dir2.y, 0.0, sp_dir2.x)
				var sp_len: float = r_conc_in - r_trunk_out
				var sp_mid_r: float = 0.5 * (r_trunk_out + r_conc_in)
				var sp_mid_xz: Vector2 = MavsRefugeLayout.plat_xz(p, sp_mid_r, sa_0)
				var sp_mid3 := Vector3(sp_mid_xz.x, y0, sp_mid_xz.y)

				var n_bays_sp: int = maxi(2, int(roundf(sp_len / 7.5)))
				for bi_sp: int in range(n_bays_sp + 1):
					var rb_p: float = lerpf(r_trunk_out, r_conc_in, float(bi_sp) / float(n_bays_sp))
					var b_xz: Vector2 = MavsRefugeLayout.plat_xz(p, rb_p, sa_0)
					var b_c := Vector3(b_xz.x, y0, b_xz.y)
					MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, b_c + Vector3(0.0, h - 0.20, 0.0), sp_tan3, sp_dir3, spoke_w + 0.65, 0.34, 0.30)
					for sg_w2: float in [-1.0, 1.0]:
						MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, b_c + sp_tan3 * (sg_w2 * (spoke_w * 0.5 + 0.16)) + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, sp_dir3, h, 0.32, 0.32)
					if bi_sp == n_bays_sp / 2:
						MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, b_c + sp_tan3 * (spoke_w * 0.5 - 0.18) + Vector3(0.0, 2.68, 0.0), Vector3.UP, sp_dir3, 0.34, 0.24, 0.24)
						_spawn_indoor_omni(lights_grp, b_c + Vector3(0.0, h * 0.72, 0.0), false, 1.15, 19.0, conc_hall_id, "conc_hall")

				for sg_sw: float in [-1.0, 1.0]:
					var wall_c: Vector3 = sp_mid3 + sp_tan3 * (sg_sw * (spoke_w * 0.5 + 0.14))
					# Leave a framed `1.8 m` doorway in the middle of the +1 side wall into the adjacent Vaulted Core Chamber!
					if sg_sw > 0.0 and sp_len > 9.0:
						var vw_door: float = 1.85
						var vw_side: float = (sp_len - vw_door) * 0.5
						for v_half: float in [-1.0, 1.0]:
							var vp_h: Vector3 = wall_c + sp_dir3 * (v_half * (vw_door * 0.5 + vw_side * 0.5))
							MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, vp_h + Vector3(0.0, h * 0.5, 0.0), sp_dir3, sp_tan3 * sg_sw, vw_side, h, 0.26)
							MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, vp_h + Vector3(0.0, h * 0.5, 0.0), sp_dir3, sp_tan3 * sg_sw, vw_side, h, 0.26)
							MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, vp_h + Vector3(0.0, 0.44, 0.0), sp_dir3, sp_tan3 * sg_sw, vw_side + 0.06, 0.88, 0.32)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, wall_c + Vector3(0.0, h - 0.52, 0.0), sp_dir3, sp_tan3 * sg_sw, vw_door + 0.16, 1.04, 0.26)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(crimson_st, wall_c + Vector3(0.0, h - 1.04, 0.0), sp_dir3, sp_tan3 * sg_sw, vw_door + 0.42, 0.20, 0.34)
					else:
						MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, wall_c + Vector3(0.0, h * 0.5, 0.0), sp_dir3, sp_tan3 * sg_sw, sp_len, h, 0.26)
						MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, wall_c + Vector3(0.0, h * 0.5, 0.0), sp_dir3, sp_tan3 * sg_sw, sp_len, h, 0.26)
						MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, wall_c + Vector3(0.0, 0.44, 0.0), sp_dir3, sp_tan3 * sg_sw, sp_len + 0.06, 0.88, 0.32)

				# Enclose the arc of the Vaulted Core Chamber along `r_conc_in` and `r_trunk_out` between `sa_0` and `sa_1`!
				var da_sp0: float = (spoke_w * 0.5 + 0.28) / maxf(4.0, r_conc_in)
				var da_tr0: float = (spoke_w * 0.5 + 0.28) / maxf(4.0, r_trunk_out)
				var arc_a0: float = sa_0 + da_sp0
				var arc_a1: float = sa_1 - da_sp0
				if arc_a1 > arc_a0 + 0.08:
					var n_arc: int = maxi(2, int(ceilf((arc_a1 - arc_a0) * r_conc_in / 6.5)))
					for ai_c: int in range(n_arc):
						var ca0: float = lerpf(arc_a0, arc_a1, float(ai_c) / float(n_arc))
						var ca1: float = lerpf(arc_a0, arc_a1, float(ai_c + 1) / float(n_arc))
						var q0_c: Vector2 = MavsRefugeLayout.plat_xz(p, r_conc_in, ca0)
						var q1_c: Vector2 = MavsRefugeLayout.plat_xz(p, r_conc_in, ca1)
						var qv := Vector3(q1_c.x - q0_c.x, 0.0, q1_c.y - q0_c.y)
						var ql: float = qv.length()
						if ql > 0.4:
							var qdir: Vector3 = qv / ql
							var qout := Vector3(qdir.z, 0.0, -qdir.x)
							var qmid := Vector3(0.5 * (q0_c.x + q1_c.x), y0, 0.5 * (q0_c.y + q1_c.y))
							MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, qmid + Vector3(0.0, h * 0.5, 0.0), qdir, qout, ql + 0.12, h, 0.28)
							MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, qmid + Vector3(0.0, h * 0.5, 0.0), qdir, qout, ql + 0.12, h, 0.28)
							MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, qmid + Vector3(0.0, 0.44, 0.0), qdir, qout, ql + 0.16, 0.88, 0.36)
							MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, Vector3(q0_c.x, y0 + h * 0.5, q0_c.y), Vector3.UP, qdir, h, 0.30, 0.36)
							if ai_c % 2 == 1 and ql > 2.4:
								var v_room_id: String = "%s_vault_L%d_S%d" % [str(p["name"]).to_snake_case(), k, si_sp]
								_emit_mullioned_window(wall_st, trim_st, mahogany_st, qmid + qout * 0.16 + Vector3(0.0, 1.88, 0.0), qdir, qout, minf(1.38, ql * 0.45), 1.08, v_room_id, "work")
							if ai_c % 3 == 0:
								MavsRefugeTerrainTrees._add_oriented_box_mesh(lan_st, qmid + qout * 0.28 + Vector3(0.0, 2.68, 0.0), Vector3.UP, qdir, 0.34, 0.24, 0.24)

				var t_arc0: float = sa_0 + da_tr0
				var t_arc1: float = sa_1 - da_tr0
				if t_arc1 > t_arc0 + 0.08:
					var nt_arc: int = maxi(1, int(ceilf((t_arc1 - t_arc0) * r_trunk_out / 6.0)))
					for ti_c: int in range(nt_arc):
						var tca0: float = lerpf(t_arc0, t_arc1, float(ti_c) / float(nt_arc))
						var tca1: float = lerpf(t_arc0, t_arc1, float(ti_c + 1) / float(nt_arc))
						var tq0: Vector2 = MavsRefugeLayout.plat_xz(p, r_trunk_out, tca0)
						var tq1: Vector2 = MavsRefugeLayout.plat_xz(p, r_trunk_out, tca1)
						var tqv := Vector3(tq1.x - tq0.x, 0.0, tq1.y - tq0.y)
						var tql: float = tqv.length()
						if tql > 0.4:
							var tqdir: Vector3 = tqv / tql
							var tqin := Vector3(-tqdir.z, 0.0, tqdir.x)
							var tqmid := Vector3(0.5 * (tq0.x + tq1.x), y0, 0.5 * (tq0.y + tq1.y))
							MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, tqmid + Vector3(0.0, h * 0.5, 0.0), tqdir, tqin, tql + 0.12, h, 0.26)
							MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, tqmid + Vector3(0.0, h * 0.5, 0.0), tqdir, tqin, tql + 0.12, h, 0.26)
							MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, tqmid + Vector3(0.0, 0.44, 0.0), tqdir, tqin, tql + 0.16, 0.88, 0.34)

				# Furnish each Vaulted Core Chamber with structural timber columns, supply crates/racks & wayfinding plaque at spoke mouth!
				var ch_am: float = 0.5 * (sa_0 + sa_1)
				var ch_xz: Vector2 = MavsRefugeLayout.plat_xz(p, sp_mid_r, ch_am)
				var ch_pos := Vector3(ch_xz.x, y0, ch_xz.y)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(mahogany_st, ch_pos + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, Vector3.RIGHT, h, 0.44, 0.44)
				MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, ch_pos + Vector3(0.0, h * 0.5, 0.0), Vector3.UP, Vector3.RIGHT, h, 0.44, 0.44)
				interiors.place_prop("br_common_rack#0", ch_pos + Vector3(2.1, 0.02, 0.0), ch_am, 1.0, true, conc_hall_id)
				interiors.place_prop("br_common_bench#0", Vector3(sp_mid_xz.x, y0 + 0.02, sp_mid_xz.y) - sp_tan3 * (spoke_w * 0.5 - 0.55), sa_0, 1.0, true, conc_hall_id)

				if si_sp == 0:
					var mouth_xz: Vector2 = MavsRefugeLayout.plat_xz(p, r_conc_in + 0.25, sa_0)
					var plq_h := MeshInstance3D.new()
					plq_h.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(2.1, 0.44, 0.08), 0.022)
					plq_h.global_transform = Transform3D(Basis(sp_tan3, Vector3.UP, sp_dir3), Vector3(mouth_xz.x, y0 + h - 0.62, mouth_xz.y))
					plq_h.material_override = mat_lib.get_tlaai_plaque_mat(str(tm["motto"]), tribe_k)
					plaques_grp.add_child(plq_h)

		# C. Overhead Coffered Concourse Ceiling Tie-Beams across `[r_conc_in .. r_room_in]` every ~15°!
		for cb_i: int in range(24):
			var cba: float = float(cb_i) / 24.0 * TAU
			var cb_in: Vector2 = MavsRefugeLayout.plat_xz(p, r_conc_in, cba)
			var cb_out: Vector2 = MavsRefugeLayout.plat_xz(p, r_room_in, cba)
			var cb_v := Vector3(cb_out.x - cb_in.x, 0.0, cb_out.y - cb_in.y)
			var cb_l: float = cb_v.length()
			if cb_l > 0.5:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(0.5 * (cb_in.x + cb_out.x), y0 + h - 0.18, 0.5 * (cb_in.y + cb_out.y)), cb_v / cb_l, Vector3(-cb_v.z, 0.0, cb_v.x).normalized(), cb_l + 0.2, 0.28, 0.24)
			if cb_i % 6 == 2:
				var cl_xz: Vector2 = MavsRefugeLayout.plat_xz(p, 0.5 * (r_conc_in + r_room_in), cba)
				_spawn_indoor_omni(lights_grp, Vector3(cl_xz.x, y0 + h * 0.72, cl_xz.y), false, 1.15, 20.0, conc_hall_id, "conc_hall")

		stats["interior_halls"] = int(stats["interior_halls"]) + 1
	var _unused_pid: int = pid
	var _unused_iroots := interiors_root


func _build_satellite_features(
	p: Dictionary,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	wall_st: SurfaceTool,
	trim_st: SurfaceTool,
	roof_sts: Dictionary,
	win_st: SurfaceTool,
	door_wood_st: SurfaceTool,
	soffit_st: SurfaceTool,
	col_sb: StaticBody3D,
	lights_grp: Node3D,
	interiors_root: Node3D
) -> void:
	var pid: int = int(p["id"])
	var tribe_k: String = str(p.get("tribe", "quetzal"))
	var tm: Dictionary = MavsRefugeLayout.TRIBAL_TRADEMARKS.get(tribe_k, MavsRefugeLayout.TRIBAL_TRADEMARKS["quetzal"])
	var rmat_k: String = str(tm["roof_mat"])
	if not roof_sts.has(rmat_k):
		var rst := SurfaceTool.new(); rst.begin(Mesh.PRIMITIVE_TRIANGLES); roof_sts[rmat_k] = rst
	var rst_c: SurfaceTool = roof_sts[rmat_k]

	# Satellite bough-huts (`p["subs"]`) — enclosed 4-wall cottages with framed door, casement windows & pitched 4-hipped roof!
	var sub_idx: int = 0
	for sub_v: Variant in p["subs"]:
		var sub: Dictionary = sub_v
		var sub_rid: String = "sat_hut_%d_%d" % [pid, sub_idx]
		sub_idx += 1
		var sa: float = float(sub["ang"])
		var sr: float = float(sub["r"])
		var sz: float = float(sub["size"])
		var hxz: Vector2 = MavsRefugeLayout.plat_xz(p, sr, sa)
		var cpos := Vector3(hxz.x, float(p["y"]), hxz.y)
		var out_d := Vector3(-cos(sa), 0.0, -sin(sa)) # faces inward toward satellite center
		var right_v := Vector3(-out_d.z, 0.0, out_d.x)
		var hh: float = 3.25
		var dw_s: float = 1.42
		var side_f: float = maxf(0.6, (sz - dw_s) * 0.5)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, cpos - out_d * (sz * 0.45) + Vector3(0.0, hh * 0.5, 0.0), right_v, -out_d, sz, hh, 0.22)
		MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, cpos - out_d * (sz * 0.45) + Vector3(0.0, hh * 0.5, 0.0), right_v, -out_d, sz, hh, 0.22)
		_emit_mullioned_window(win_st, trim_st, trim_st, cpos - out_d * (sz * 0.45 + 0.13) + Vector3(0.0, 1.75, 0.0), -right_v, -out_d, 1.15, 0.96, sub_rid, "hut")
		for sf_h: float in [-1.0, 1.0]:
			var fp_h: Vector3 = cpos + out_d * (sz * 0.45) + right_v * (sf_h * (dw_s * 0.5 + side_f * 0.5))
			MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, fp_h + Vector3(0.0, hh * 0.5, 0.0), right_v, out_d, side_f, hh, 0.22)
			MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, fp_h + Vector3(0.0, hh * 0.5, 0.0), right_v, out_d, side_f, hh, 0.22)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, cpos + out_d * (sz * 0.45) + Vector3(0.0, hh - 0.42, 0.0), right_v, out_d, dw_s + 0.1, 0.84, 0.22)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(door_wood_st, cpos + out_d * (sz * 0.45) - right_v * (dw_s * 0.35) + out_d * 0.35 + Vector3(0.0, 1.20, 0.0), out_d, right_v, dw_s * 0.85, 2.38, 0.07)
		for sx: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(wall_st, cpos + right_v * (sx * sz * 0.45) + Vector3(0.0, hh * 0.5, 0.0), out_d, right_v * sx, sz * 0.9, hh, 0.22)
			MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, cpos + right_v * (sx * sz * 0.45) + Vector3(0.0, hh * 0.5, 0.0), out_d, right_v * sx, sz * 0.9, hh, 0.22)
			_emit_mullioned_window(win_st, trim_st, trim_st, cpos + right_v * (sx * (sz * 0.45 + 0.13)) + Vector3(0.0, 1.75, 0.0), out_d * sx, right_v * sx, 1.08, 0.94, sub_rid, "hut")
		_spawn_indoor_omni(lights_grp, cpos + Vector3(0.0, 2.2, 0.0), false, 0.85, sz * 1.4, sub_rid, "hut")
		# Pitched 4-facet conical/pyramidal thatched cottage roof + eave soffit + finial!
		var hr_s: float = sz * 0.5 + 0.72
		var rise_s: float = 1.85
		var apex_s: Vector3 = cpos + Vector3(0.0, hh + rise_s, 0.0)
		var q_fl: Vector3 = cpos + Vector3(0.0, hh - 0.08, 0.0) + out_d * hr_s - right_v * hr_s
		var q_fr: Vector3 = cpos + Vector3(0.0, hh - 0.08, 0.0) + out_d * hr_s + right_v * hr_s
		var q_bl: Vector3 = cpos + Vector3(0.0, hh - 0.08, 0.0) - out_d * hr_s - right_v * hr_s
		var q_br: Vector3 = cpos + Vector3(0.0, hh - 0.08, 0.0) - out_d * hr_s + right_v * hr_s
		MavsRefugeTerrainTrees._emit_tri_outward(rst_c, q_fl, (out_d * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(0, 1), q_fr, (out_d * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(1, 1), apex_s, Vector3.UP, Vector2(0.5, 0), out_d + Vector3.UP)
		MavsRefugeTerrainTrees._emit_tri_outward(rst_c, q_br, (-out_d * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(0, 1), q_bl, (-out_d * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(1, 1), apex_s, Vector3.UP, Vector2(0.5, 0), -out_d + Vector3.UP)
		MavsRefugeTerrainTrees._emit_tri_outward(rst_c, q_bl, (-right_v * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(0, 1), q_fl, (-right_v * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(1, 1), apex_s, Vector3.UP, Vector2(0.5, 0), -right_v + Vector3.UP)
		MavsRefugeTerrainTrees._emit_tri_outward(rst_c, q_fr, (right_v * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(0, 1), q_br, (right_v * rise_s + Vector3(0, hr_s, 0)).normalized(), Vector2(1, 1), apex_s, Vector3.UP, Vector2(0.5, 0), right_v + Vector3.UP)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(soffit_st, cpos + Vector3(0.0, hh - 0.05, 0.0), right_v, out_d, hr_s * 2.0 - 0.12, 0.06, hr_s * 2.0 - 0.12)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, apex_s + Vector3(0.0, 0.25, 0.0), Vector3.UP, right_v, 0.65, 0.18, 0.18)
		interiors.register_bed(cpos - out_d * (sz * 0.22), atan2(out_d.x, out_d.z), pid, tribe_k, "hammock", true)
		interiors.places.block(cpos, atan2(out_d.x, out_d.z), Vector3(sz * 0.9 + 0.22, hh, sz * 0.9 + 0.22))

	# Concentric raised bough-farm planter rings with lush green crops on agricultural satellites (`55-arch.js:885-895`!)
	var suse: String = str(p.get("use", ""))
	if suse in ["farm", "mixed"]:
		var cx: float = float(p["x"])
		var cz: float = float(p["z"])
		var fy: float = float(p["y"])
		if not roof_sts.has("crop_leaf"):
			var crp_st := SurfaceTool.new(); crp_st.begin(Mesh.PRIMITIVE_TRIANGLES); roof_sts["crop_leaf"] = crp_st
		var crp_c: SurfaceTool = roof_sts["crop_leaf"]
		for bed: Dictionary in MavsRefugeLayout.farm_beds(p):
			var bxz: Vector2 = bed["at"]
			var bed_l: float = bed["len"]
			var rad_b := Vector3(cos(float(bed["ang"])), 0.0, sin(float(bed["ang"])))
			var tan_b := Vector3(-rad_b.z, 0.0, rad_b.x)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(bxz.x, fy + 0.22, bxz.y), tan_b, rad_b, bed_l, 0.44, 1.45)
			var crop_h: float = 0.85 if bool(bed["tall"]) else 0.48
			MavsRefugeTerrainTrees._add_oriented_box_mesh(crp_c, Vector3(bxz.x, fy + 0.38 + crop_h * 0.5, bxz.y), tan_b, rad_b, bed_l - 0.28, crop_h, 1.18)
			interiors.places.block(Vector3(bxz.x, fy, bxz.y), atan2(rad_b.x, rad_b.z), Vector3(bed_l, 0.38 + crop_h, 1.45))
		interiors.register_workstation("sat_farm_%d" % pid, "bough_farmer", Vector3(cx, fy, cz), 0.0, pid)
		interiors.register_hold_anchor(interiors_root, "sat_farm_hold_%d" % pid, "farm", Vector3(cx, fy + 0.05, cz + 3.6), 0.0, pid, ["grain", "glow_fungus"])
	var _unused_m := mat_lib


# ---------------------------------------------------------------------------
# 2. All 82 Catenary Rope Bridges (`layout.bridges`)
# ---------------------------------------------------------------------------
func _build_rope_bridges(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	canopy_root: Node3D
) -> void:
	var deck_st := SurfaceTool.new()
	deck_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new()
	rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tower_st := SurfaceTool.new()
	tower_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var br_sb := StaticBody3D.new()
	br_sb.name = "CanopyRopeBridgesBody"
	canopy_root.add_child(br_sb)

	for br: Dictionary in layout.bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		var pa := Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"]))
		var pb := Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"]))
		var span_l: float = float(br["L"])
		var bw: float = float(br["w"])
		var horiz := Vector3(pb.x - pa.x, 0.0, pb.z - pa.z)
		var h_len: float = maxf(0.1, horiz.length())
		var fwd: Vector3 = horiz / h_len
		var side: Vector3 = Vector3.UP.cross(fwd).normalized()

		# Bridgehead timber A-frame cable portals at both ends
		for end_p: Vector3 in [pa, pb]:
			for sg: float in [-1.0, 1.0]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(tower_st, end_p + side * (sg * (bw * 0.5 + 0.22)) + Vector3(0.0, 1.85, 0.0), Vector3.UP, side, 3.7, 0.28, 0.28)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(tower_st, end_p + Vector3(0.0, 3.65, 0.0), side, fwd, bw + 1.1, 0.28, 0.28)

		var segs: int = maxi(8, int(roundf(span_l / 4.2)))
		for si: int in range(segs):
			var t0: float = float(si) / float(segs)
			var t1: float = float(si + 1) / float(segs)
			var y0: float = MavsRefugeLayout.bridge_y(br, t0)
			var y1: float = MavsRefugeLayout.bridge_y(br, t1)
			var q0 := Vector3(lerpf(pa.x, pb.x, t0), y0, lerpf(pa.z, pb.z, t0))
			var q1 := Vector3(lerpf(pa.x, pb.x, t1), y1, lerpf(pa.z, pb.z, t1))
			var sv: Vector3 = q1 - q0
			var sl: float = sv.length()
			var sdir: Vector3 = sv / maxf(0.05, sl)
			var smid: Vector3 = (q0 + q1) * 0.5

			# Catenary plank deck + kinematic BoxShape3D deck & low curb colliders
			MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, smid - Vector3(0.0, 0.10, 0.0), sdir, side, sl + 0.12, 0.20, bw)
			MavsRefugeTerrainTrees._add_oriented_box_collider(br_sb, smid - Vector3(0.0, 0.12, 0.0), sdir, side, sl + 0.16, 0.24, bw + 0.2)
			interiors.places.block(smid, atan2(fwd.x, fwd.z), Vector3(bw + 0.8, 2.0, sl))         # (nobody stands on a bridge, where the others cross)

			# Main overhead catenary suspension cables + handrails + vertical hangers
			var cy0: float = lerpf(pa.y + 3.4, pb.y + 3.4, t0) - (float(br["sag"]) + 1.8) * 4.0 * t0 * (1.0 - t0)
			var cy1: float = lerpf(pa.y + 3.4, pb.y + 3.4, t1) - (float(br["sag"]) + 1.8) * 4.0 * t1 * (1.0 - t1)
			for sg2: float in [-1.0, 1.0]:
				var lat_v: Vector3 = side * (sg2 * (bw * 0.5 + 0.10))
				var c0: Vector3 = Vector3(q0.x, cy0, q0.z) + lat_v
				var c1: Vector3 = Vector3(q1.x, cy1, q1.z) + lat_v
				var cv: Vector3 = c1 - c0
				var cl: float = cv.length()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, (c0 + c1) * 0.5, cv / maxf(0.05, cl), side, cl, 0.09, 0.09)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, smid + lat_v + Vector3(0.0, 1.05, 0.0), sdir, side, sl, 0.06, 0.06)
				var h_drop: float = maxf(0.3, cy0 - y0)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, Vector3(q0.x, y0 + h_drop * 0.5, q0.z) + lat_v, Vector3.UP, side, h_drop, 0.04, 0.04)

		stats["bridges_built"] = int(stats["bridges_built"]) + 1

	_commit_st(canopy_root, "CanopyBridgeDecks", deck_st, mat_lib.get_mat("plank"), 1)
	_commit_st(canopy_root, "CanopyBridgeCables", rope_st, mat_lib.get_mat("rope"), 1, false)
	_commit_st(canopy_root, "CanopyBridgePortals", tower_st, mat_lib.get_mat("timber_dark"), 1)


# ---------------------------------------------------------------------------
# 3. Helical Trunk Spirals (`4`) & Working Multi-Stop Baobab Lifts (`3`)
# ---------------------------------------------------------------------------
func _build_spirals_and_working_lifts(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	canopy_root: Node3D
) -> void:
	var deck_st := SurfaceTool.new()
	deck_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trim_st := SurfaceTool.new()
	trim_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new()
	rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var sp_sb := StaticBody3D.new()
	sp_sb.name = "CanopySpiralsAndLiftsBody"
	canopy_root.add_child(sp_sb)

	# 1. Four Helical Trunk Spirals (3 Gate Baobab Freight Ramps + 1 Central Ironbark Council Stair)
	for sp: Dictionary in layout.spirals:
		var tr: Dictionary = layout.trees[int(sp["tree_id"])]
		var sw: float = float(sp["w"])
		var n_seg: int = maxi(28, int(roundf(float(sp["turns"]) * 44.0)))
		for i: int in range(n_seg):
			var t0: float = float(i) / float(n_seg)
			var t1: float = float(i + 1) / float(n_seg)
			var h0: Dictionary = layout.helix_point(sp, t0)
			var h1: Dictionary = layout.helix_point(sp, t1)
			var p0 := Vector3(float(h0["x"]), float(h0["y"]), float(h0["z"]))
			var p1 := Vector3(float(h1["x"]), float(h1["y"]), float(h1["z"]))
			var sv: Vector3 = p1 - p0
			var sl: float = sv.length()
			var sdir: Vector3 = sv / maxf(0.05, sl)
			var out0 := Vector3(cos(float(h0["a"])), 0.0, sin(float(h0["a"])))
			var smid: Vector3 = (p0 + p1) * 0.5

			MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, smid - Vector3(0.0, 0.14, 0.0), sdir, out0, sl + 0.18, 0.28, sw)
			MavsRefugeTerrainTrees._add_oriented_box_collider(sp_sb, smid - Vector3(0.0, 0.15, 0.0), sdir, out0, sl + 0.22, 0.30, sw + 0.2)

			# Outer handrail & periodic angled timber knee-brace into the trunk bark
			var rail_off: Vector3 = out0 * (sw * 0.5 - 0.12)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, smid + rail_off + Vector3(0.0, 1.02, 0.0), sdir, out0, sl, 0.07, 0.07)
			if i % 3 == 0:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, p0 + rail_off + Vector3(0.0, 0.55, 0.0), Vector3.UP, out0, 1.15, 0.14, 0.14)
				var bark_r: float = MavsRefugeLayout.trunk_r(tr, p0.y - 3.2) - 0.4
				var brace_a := Vector3(float(tr["x"]) + out0.x * bark_r, p0.y - 3.2, float(tr["z"]) + out0.z * bark_r)
				var brace_b: Vector3 = p0 + out0 * (sw * 0.35) - Vector3(0.0, 0.2, 0.0)
				var bv: Vector3 = brace_b - brace_a
				var bl: float = bv.length()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, (brace_a + brace_b) * 0.5, bv / maxf(0.1, bl), Vector3(-out0.z, 0.0, out0.x), bl, 0.32, 0.32)

		# Spiral-bottom Jetty Landing Deck (`sp["landing"]`) bridging out toward the Baobab Trunk Lift!
		if sp.has("landing"):
			var ld: Dictionary = sp["landing"]
			var lp := Vector3(float(ld["x"]), float(ld["y"]), float(ld["z"]))
			var lr: float = float(ld["r"])
			var la: float = float(ld["a"])
			var out_l := Vector3(cos(la), 0.0, sin(la))
			var tan_l := Vector3(-sin(la), 0.0, cos(la))
			MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, lp - Vector3(0.0, 0.18, 0.0), out_l, tan_l, lr * 2.1, 0.36, 6.4)
			MavsRefugeTerrainTrees._add_oriented_box_collider(sp_sb, lp - Vector3(0.0, 0.18, 0.0), out_l, tan_l, lr * 2.1, 0.38, 6.4)

		stats["spirals_built"] = int(stats["spirals_built"]) + 1

	# Emergency rope-and-rung ladders beside the Baobab lifts (`layout.ladders`)
	for lad: Dictionary in layout.ladders:
		var lx: float = float(lad["x"])
		var lz: float = float(lad["z"])
		var ly0: float = float(lad["y0"])
		var ly1: float = float(lad["y1"])
		var lh: float = ly1 - ly0
		for sg_l: float in [-0.38, 0.38]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, Vector3(lx + sg_l, (ly0 + ly1) * 0.5, lz), Vector3.UP, Vector3.RIGHT, lh, 0.07, 0.07)

	# 2. Three Working Multi-Stop Longcrawler Baobab Trunk Lifts (`AnimatableBody3D`, `sync_to_physics = true`)
	lifts_runtime.clear()
	var lifts_grp := Node3D.new()
	lifts_grp.name = "WorkingBaobabTrunkLifts"
	canopy_root.add_child(lifts_grp)
	var lift_stone_st := SurfaceTool.new()
	lift_stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	for lf: Dictionary in layout.lifts:
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var la: float = float(lf["a"])
		var y0: float = float(lf["y0"])
		var y_mid: float = float(lf["y_mid"])
		var y_top: float = float(lf["y_top"])
		var out_d := Vector3(cos(la), 0.0, sin(la))
		var tan_d := Vector3(-sin(la), 0.0, cos(la))
		var gp: Dictionary = layout.plats[int(lf["plat_id"])]

		# Full-height 4-column timber guide-mast lattice (`y0 .. y_top + 8.5 m`) + Counterweight Guide-Rails + Top Sheave Headhouse
		var y_sheave: float = y_top + 8.5
		var half_cage: float = 2.65
		var cw_lat: float = half_cage + 0.68
		var tower_h: float = (y_sheave + 0.4) - (y0 - 0.5)
		var tower_mid_y: float = (y0 - 0.5) + tower_h * 0.5
		for cx_s: float in [-1.0, 1.0]:
			for cz_s: float in [-1.0, 1.0]:
				var post_p: Vector3 = Vector3(lx, tower_mid_y, lz) + out_d * (cx_s * half_cage) + tan_d * (cz_s * half_cage)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, post_p, Vector3.UP, tan_d, tower_h, 0.34, 0.34)
		# Dedicated 2-rail Counterweight Guide Frame flanking `tan_d * cw_lat` (`±out_d * 0.64`)
		for cw_gx: float in [-0.64, 0.64]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lx, tower_mid_y, lz) + out_d * cw_gx + tan_d * cw_lat, Vector3.UP, tan_d, tower_h, 0.20, 0.20)
		var n_braces: int = maxi(8, int(roundf(tower_h / 12.0)))
		for bi: int in range(n_braces + 1):
			var by: float = y0 + float(bi) / float(n_braces) * (y_sheave - 0.4 - y0)
			for cz_b: float in [-1.0, 1.0]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lx, by, lz) + tan_d * (cz_b * half_cage), out_d, tan_d, half_cage * 2.0, 0.22, 0.22)
			for cx_b2: float in [-1.0, 1.0]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lx, by, lz) + out_d * (cx_b2 * half_cage), tan_d, out_d, half_cage * 2.0, 0.20, 0.20)
			for cw_gx2: float in [-0.64, 0.64]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lx, by, lz) + out_d * cw_gx2 + tan_d * (half_cage + 0.34), tan_d, out_d, 0.88, 0.18, 0.18)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lx, by, lz) + tan_d * (cw_lat + 0.14), out_d, tan_d, 1.50, 0.16, 0.16)

		# Extended Top Headframe Beam + Pulley Sheave Wheels + Horizontal Tie Cable
		var head_span_z: float = half_cage + cw_lat + 0.90
		var head_center_z: float = 0.5 * (cw_lat + 0.45 - (half_cage + 0.45))
		MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, Vector3(lx, y_sheave, lz) + tan_d * head_center_z, tan_d, out_d, head_span_z, 0.48, 6.2)
		for sh_s: float in [-1.0, 1.0]:
			var sh_slp := (-Vector3.UP * 0.68 + out_d * sh_s * 3.0).normalized()
			MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, Vector3(lx, y_sheave + 0.86, lz) + tan_d * head_center_z + out_d * (sh_s * 1.52), sh_slp, tan_d, 3.25, 0.14, head_span_z + 0.5)
		var top_tie_len: float = cw_lat - (-0.85)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, Vector3(lx, y_sheave + 0.58, lz) + tan_d * ((-0.85 + cw_lat) * 0.5), tan_d, out_d, top_tie_len, 0.09, 0.09)

		var sheave_cyl := CylinderMesh.new()
		sheave_cyl.top_radius = 0.56
		sheave_cyl.bottom_radius = 0.56
		sheave_cyl.height = 0.22
		sheave_cyl.radial_segments = 14
		var sheave_nodes: Array[Node3D] = []
		for sh_lat: float in [-0.85, 0.85, cw_lat]:
			var sh_mi := MeshInstance3D.new()
			sh_mi.mesh = sheave_cyl
			sh_mi.material_override = mat_lib.get_mat("timber_dark")
			sh_mi.global_transform = Transform3D(Basis(tan_d, out_d, Vector3.UP), Vector3(lx, y_sheave + 0.02, lz) + tan_d * sh_lat)
			lifts_grp.add_child(sh_mi)
			sheave_nodes.append(sh_mi)

		# Boarding bridges connecting Top Stop (`y_top`) -> Platform Rim, optional Mid Stop (`y_mid`) -> Lower Gallery, and Ground Dock (`y0`)
		var rim_xz: Vector2 = MavsRefugeLayout.plat_xz(gp, float(gp["R"]) - 0.3, la)
		var rim_p := Vector3(rim_xz.x, y_top, rim_xz.y)
		var top_stop_p := Vector3(lx, y_top, lz) - out_d * (half_cage - 0.1)
		var jb_v: Vector3 = top_stop_p - rim_p
		var jb_l: float = jb_v.length()
		if jb_l > 0.4:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, (rim_p + top_stop_p) * 0.5 - Vector3(0.0, 0.16, 0.0), jb_v / jb_l, tan_d, jb_l + 0.5, 0.32, 4.4)
			MavsRefugeTerrainTrees._add_oriented_box_collider(sp_sb, (rim_p + top_stop_p) * 0.5 - Vector3(0.0, 0.16, 0.0), jb_v / jb_l, tan_d, jb_l + 0.5, 0.34, 4.4)
			for sg_jb: float in [-1.0, 1.0]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rope_st, (rim_p + top_stop_p) * 0.5 + tan_d * (sg_jb * 2.15) + Vector3(0.0, 0.92, 0.0), jb_v / jb_l, tan_d, jb_l + 0.4, 0.06, 0.06)
		if bool(lf.get("connect_mid_plat", false)):
			var gp_lvls: Array = gp["levels"]
			var low_lv_d: Dictionary = gp_lvls[gp_lvls.size() - 1]
			var mid_rim_xz: Vector2 = MavsRefugeLayout.plat_xz(gp, float(low_lv_d["Rout"]) - 0.3, la)
			var mid_rim_p := Vector3(mid_rim_xz.x, y_mid, mid_rim_xz.y)
			var mid_stop_p := Vector3(lx, y_mid, lz) - out_d * (half_cage - 0.1)
			var mb_v: Vector3 = mid_stop_p - mid_rim_p
			var mb_l: float = mb_v.length()
			if mb_l > 0.4:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, (mid_rim_p + mid_stop_p) * 0.5 - Vector3(0.0, 0.16, 0.0), mb_v / mb_l, tan_d, mb_l + 0.5, 0.32, 4.2)
				MavsRefugeTerrainTrees._add_oriented_box_collider(sp_sb, (mid_rim_p + mid_stop_p) * 0.5 - Vector3(0.0, 0.16, 0.0), mb_v / mb_l, tan_d, mb_l + 0.5, 0.34, 4.2)
		if bool(lf.get("is_nomad_lift", false)):
			for l_sign_y: float in [y0 + 3.45, y_top + 3.65]:
				var l_plq := MeshInstance3D.new()
				l_plq.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(2.8, 0.58, 0.10), 0.024)
				l_plq.global_transform = Transform3D(Basis(tan_d, Vector3.UP, out_d), Vector3(lx, l_sign_y, lz) + out_d * (half_cage + 0.22))
				l_plq.material_override = mat_lib.get_tlaai_plaque_mat("Maab-Nda Khaan-Lift", "staghorn")
				lifts_grp.add_child(l_plq)

		# Grounded Longcrawler Timber-Sleeper & Stone-Plinth Lift Dock Foundation (`y0`)
		var dock_c: Vector3 = Vector3(lx, y0 - 0.18, lz) + out_d * 5.2
		MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, dock_c, out_d, tan_d, 5.6, 0.36, 6.2)
		MavsRefugeTerrainTrees._add_oriented_box_collider(sp_sb, dock_c, out_d, tan_d, 5.6, 0.38, 6.2)
		# Stone corner plinth footings & pit curb embedded `-0.65 m` into the soil so nothing floats on raw dirt!
		MavsRefugeTerrainTrees._add_oriented_box_mesh(lift_stone_st, Vector3(lx, y0 - 0.52, lz), out_d, tan_d, 6.1, 0.68, 6.1)
		for px_s: float in [-2.6, 0.0, 2.6]:
			for pz_s: float in [-2.9, 2.9]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(lift_stone_st, dock_c + out_d * px_s + tan_d * pz_s - Vector3(0.0, 0.36, 0.0), out_d, tan_d, 1.05, 0.72, 1.05)
		# Heavy ironwood sleeper sills & side wheel-curb beams + cleated earth-to-dock approach ramp
		for sl_i: int in range(5):
			var sl_off: float = -2.4 + float(sl_i) * 1.2
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, dock_c + out_d * sl_off - Vector3(0.0, 0.26, 0.0), tan_d, out_d, 6.6, 0.28, 0.34)
		for cb_s: float in [-3.02, 3.02]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, dock_c + tan_d * cb_s + Vector3(0.0, 0.28, 0.0), out_d, tan_d, 5.6, 0.24, 0.24)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(trim_st, dock_c + out_d * 2.55 + tan_d * cb_s + Vector3(0.0, 0.85, 0.0), Vector3.UP, tan_d, 1.85, 0.28, 0.28)
		var rmp_top: Vector3 = Vector3(lx, y0 - 0.08, lz) + out_d * 7.9
		var rmp_gx: float = lx + out_d.x * 11.4
		var rmp_gz: float = lz + out_d.z * 11.4
		var rmp_bot := Vector3(rmp_gx, layout.terrain_h(rmp_gx, rmp_gz) - 0.16, rmp_gz)
		var rmp_v: Vector3 = rmp_top - rmp_bot
		var rmp_l: float = rmp_v.length()
		if rmp_l > 0.3:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, (rmp_bot + rmp_top) * 0.5 - Vector3(0.0, 0.12, 0.0), rmp_v / rmp_l, tan_d, rmp_l + 0.4, 0.28, 5.2)
			MavsRefugeTerrainTrees._add_oriented_box_collider(sp_sb, (rmp_bot + rmp_top) * 0.5 - Vector3(0.0, 0.12, 0.0), rmp_v / rmp_l, tan_d, rmp_l + 0.4, 0.30, 5.2)

		# Moving `AnimatableBody3D` Freight & Passenger Lift Cage (`sync_to_physics = true`) WITH Overhead Shingled Roof Canopy!
		var cage := AnimatableBody3D.new()
		cage.name = "BaobabLiftCage_%d" % int(lf["id"])
		cage.sync_to_physics = true
		cage.position = Vector3(lx, y0, lz)
		cage.rotation.y = atan2(out_d.x, out_d.z)
		lifts_grp.add_child(cage)

		var c_st := SurfaceTool.new()
		c_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(0.0, -0.14, 0.0), Vector3.BACK, Vector3.RIGHT, 4.8, 0.28, 4.8)
		for cx2: float in [-2.25, 2.25]:
			for cz2: float in [-2.25, 2.25]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(cx2, 1.65, cz2), Vector3.UP, Vector3.RIGHT, 3.3, 0.18, 0.18)
		# Side safety rails + perimeter cornice beams (`y = 3.24`), keeping Front/Back (`±Z`) open for boarding!
		for sx_r: float in [-2.25, 2.25]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(sx_r, 1.05, 0.0), Vector3.BACK, Vector3.RIGHT, 4.6, 0.12, 0.12)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(sx_r, 0.55, 0.0), Vector3.BACK, Vector3.RIGHT, 4.6, 0.10, 0.10)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(sx_r, 3.24, 0.0), Vector3.BACK, Vector3.RIGHT, 4.8, 0.18, 0.18)
		for sz_r: float in [-2.25, 2.25]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(0.0, 3.24, sz_r), Vector3.RIGHT, Vector3.BACK, 4.8, 0.18, 0.18)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(0.0, 3.90, 0.0), Vector3.RIGHT, Vector3.BACK, 4.9, 0.24, 0.38)
		for hx_e: float in [-0.85, 0.85]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(c_st, Vector3(hx_e, 4.10, 0.0), Vector3.UP, Vector3.RIGHT, 0.28, 0.22, 0.22)

		var cage_mi := MeshInstance3D.new()
		cage_mi.name = "CageFrameAndFloor"
		cage_mi.mesh = c_st.commit()
		cage_mi.material_override = mat_lib.get_mat("plank_warm")
		cage.add_child(cage_mi)

		# Pitched Shingled Overhead Cage Roof Canopy (`CageRoofCanopy`, `5.12 × 5.12 m`, central ridge `y = 4.02 m` sloping down to eaves `y = 3.20 m`)
		var croof_st := SurfaceTool.new()
		croof_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for rf_s: float in [-1.0, 1.0]:
			var r_slp := Vector3(0.0, -0.78, rf_s * 2.56).normalized()
			MavsRefugeTerrainTrees._add_oriented_box_mesh(croof_st, Vector3(0.0, 3.60, rf_s * 1.28), r_slp, Vector3.RIGHT, 2.70, 0.13, 5.16)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(croof_st, Vector3(0.0, 4.02, 0.0), Vector3.RIGHT, Vector3.BACK, 5.20, 0.16, 0.24)
		for gx_g: float in [-2.46, 2.46]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(croof_st, Vector3(gx_g, 3.46, 0.0), Vector3.BACK, Vector3.RIGHT, 3.2, 0.34, 0.10)
		var cage_roof_mi := MeshInstance3D.new()
		cage_roof_mi.name = "CageRoofCanopy"
		cage_roof_mi.mesh = croof_st.commit()
		cage_roof_mi.material_override = mat_lib.get_mat("shingle_warm")
		cage.add_child(cage_roof_mi)

		var cage_cs := CollisionShape3D.new()
		var cage_box := BoxShape3D.new()
		cage_box.size = Vector3(4.8, 0.34, 4.8)
		cage_cs.shape = cage_box
		cage_cs.position = Vector3(0.0, -0.15, 0.0)
		cage.add_child(cage_cs)

		var cargo_slot := Node3D.new()
		cargo_slot.name = "CargoSlot"
		cargo_slot.position = Vector3(-1.1, 0.02, 0.0)
		cage.add_child(cargo_slot)

		# Moving Counterweight Block w/ Top & Bottom Guide Shoes clasping the `±out_d * 0.64` Counterweight Guide Rails!
		var cw_root := Node3D.new()
		cw_root.name = "BaobabLiftCounterweight_%d" % int(lf["id"])
		lifts_grp.add_child(cw_root)
		var cw_ry: float = atan2(tan_d.x, tan_d.z)
		var cw_mi := MeshInstance3D.new()
		cw_mi.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(1.10, 2.2, 0.44), 0.055)
		cw_mi.material_override = mat_lib.get_mat("rock_gorge")
		cw_mi.rotation.y = cw_ry
		cw_root.add_child(cw_mi)
		for sh_y: float in [-0.94, 0.94]:
			var cw_shoe := MeshInstance3D.new()
			cw_shoe.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(1.56, 0.26, 0.56), 0.03)
			cw_shoe.material_override = mat_lib.get_mat("timber_dark")
			cw_shoe.position = Vector3(0.0, sh_y, 0.0)
			cw_shoe.rotation.y = cw_ry
			cw_root.add_child(cw_shoe)

		# Live Dynamic Hoist & Counterweight Cables
		var cable_unit := CylinderMesh.new()
		cable_unit.top_radius = 0.045
		cable_unit.bottom_radius = 0.045
		cable_unit.height = 1.0
		cable_unit.radial_segments = 6
		var hoist_cables: Array[MeshInstance3D] = []
		for hc_s: float in [-0.85, 0.85]:
			var hc_mi := MeshInstance3D.new()
			hc_mi.name = ("BaobabHoistCable_%d_%s" % [int(lf["id"]), "L" if hc_s < 0.0 else "R"]).validate_node_name()
			hc_mi.mesh = cable_unit
			hc_mi.material_override = mat_lib.get_mat("rope")
			hc_mi.position = Vector3(lx, y_sheave, lz) + tan_d * hc_s
			lifts_grp.add_child(hc_mi)
			hoist_cables.append(hc_mi)
		var cw_cable := MeshInstance3D.new()
		cw_cable.name = "BaobabCounterweightCable_%d" % int(lf["id"])
		cw_cable.mesh = cable_unit
		cw_cable.material_override = mat_lib.get_mat("rope")
		cw_cable.position = Vector3(lx, y_sheave, lz) + tan_d * cw_lat
		lifts_grp.add_child(cw_cable)

		# Stagger starting stop across lifts (`Nomad Moot Envoy Lift` starts right at the Nomad Moot ground dock `y0`!)
		var lid: int = int(lf["id"])
		var start_stops: Array[float] = [y0, y_mid, y_top]
		var init_idx: int = 0 if bool(lf.get("is_nomad_lift", false)) else (lid % 3)
		var init_y: float = start_stops[init_idx]
		cage.position.y = init_y
		var init_u: float = clampf((init_y - y0) / maxf(1.0, y_top - y0), 0.0, 1.0)
		var init_cw_y: float = lerpf(y_top + 4.0, y0 + 2.0, init_u)
		cw_root.position = Vector3(lx, init_cw_y, lz) + tan_d * cw_lat
		var init_hlen: float = maxf(0.25, (y_sheave + 0.35) - (init_y + 4.08))
		for hc_init: MeshInstance3D in hoist_cables:
			hc_init.position.y = (init_y + 4.08) + init_hlen * 0.5
			hc_init.scale.y = init_hlen
		var init_cwlen: float = maxf(0.25, (y_sheave + 0.35) - (init_cw_y + 1.10))
		cw_cable.position.y = (init_cw_y + 1.10) + init_cwlen * 0.5
		cw_cable.scale.y = init_cwlen

		lifts_runtime.append({
			"id": lid,
			"name": str(lf["name"]),
			"is_nomad_lift": bool(lf.get("is_nomad_lift", false)),
			"plat_id": int(lf["plat_id"]),
			"x": lx, "z": lz, "a": la,
			"tan_d": tan_d, "half_cage": half_cage,
			"y0": y0, "y_mid": y_mid, "y_top": y_top, "y_sheave": y_sheave,
			"stops": lf["stops"],
			"cage": cage,
			"cage_roof": cage_roof_mi,
			"counterweight": cw_root,
			"hoist_cables": hoist_cables,
			"cw_cable": cw_cable,
			"sheaves": sheave_nodes,
			"cargo_slot": cargo_slot,
			"cur_y": init_y,
			"stop_idx": init_idx,
			"target_idx": (init_idx + 1) % 3,
			"state": "dwell",
			"dwell_t": 8.0 if bool(lf.get("is_nomad_lift", false)) else (2.5 + float(lid) * 1.4),
			"dir_step": 1,
			"player_dispatch": false,
		})
		stats["working_lifts"] = lifts_runtime.size()

	_commit_st(canopy_root, "SpiralAndLiftDecks", deck_st, mat_lib.get_mat("plank"), 1)
	_commit_st(canopy_root, "SpiralAndLiftTowers", trim_st, mat_lib.get_mat("timber_dark"), 1)
	_commit_st(canopy_root, "SpiralAndLiftStonePlinths", lift_stone_st, mat_lib.get_mat("rock_gorge"), 1)
	_commit_st(canopy_root, "SpiralAndLiftCables", rope_st, mat_lib.get_mat("rope"), 1, false)


func _step_working_lifts(dt: float) -> void:
	var max_speed: float = 12.5 # m/s (~12 s Ground -> Canopy Gate Promenade)
	for lf_r: Dictionary in lifts_runtime:
		var cage: AnimatableBody3D = lf_r["cage"]
		if cage == null or not is_instance_valid(cage):
			continue
		var stops: Array = lf_r["stops"]
		var state_s: String = str(lf_r["state"])
		var cur_y: float = float(lf_r["cur_y"])

		if state_s == "dwell":
			var rem: float = float(lf_r["dwell_t"]) - dt
			if rem <= 0.0:
				var cur_i: int = int(lf_r["stop_idx"])
				var step_d: int = int(lf_r["dir_step"])
				if cur_i + step_d >= stops.size():
					step_d = -1
				elif cur_i + step_d < 0:
					step_d = 1
				lf_r["dir_step"] = step_d
				lf_r["target_idx"] = cur_i + step_d
				lf_r["state"] = "moving"
			else:
				lf_r["dwell_t"] = rem
		else:
			var t_idx: int = int(lf_r["target_idx"])
			var target_y: float = float((stops[t_idx] as Dictionary)["y"])
			var dy: float = target_y - cur_y
			var dist: float = absf(dy)
			var p_disp: bool = bool(lf_r.get("player_dispatch", false))
			var eff_max_spd: float = 18.5 if p_disp else max_speed
			if dist <= 0.08:
				cur_y = target_y
				lf_r["cur_y"] = cur_y
				lf_r["stop_idx"] = t_idx
				lf_r["state"] = "dwell"
				lf_r["dwell_t"] = 14.0 if p_disp else (4.5 if (t_idx == 0 or t_idx == stops.size() - 1) else 2.5)
				lf_r["player_dispatch"] = false
			else:
				# Smooth ease-out near stop so passenger physics rides without jolt
				var spd: float = minf(eff_max_spd, maxf(1.8, dist * 1.6))
				cur_y += signf(dy) * minf(dist, spd * dt)
				lf_r["cur_y"] = cur_y

		cage.position.y = cur_y
		var y0: float = float(lf_r["y0"])
		var y_top: float = float(lf_r["y_top"])
		var y_sh: float = float(lf_r.get("y_sheave", y_top + 8.5))
		var u_c: float = clampf((cur_y - y0) / maxf(1.0, y_top - y0), 0.0, 1.0)
		var cw_y: float = lerpf(y_top + 4.0, y0 + 2.0, u_c)
		var cw: Node3D = lf_r["counterweight"] as Node3D
		if cw != null and is_instance_valid(cw):
			cw.position.y = cw_y
		var h_len: float = maxf(0.25, (y_sh + 0.35) - (cur_y + 4.08))
		for hc_v: Variant in (lf_r.get("hoist_cables", []) as Array):
			var hc_m := hc_v as MeshInstance3D
			if hc_m != null and is_instance_valid(hc_m):
				hc_m.position.y = (cur_y + 4.08) + h_len * 0.5
				hc_m.scale.y = h_len
		var cw_c: MeshInstance3D = lf_r.get("cw_cable") as MeshInstance3D
		if cw_c != null and is_instance_valid(cw_c):
			var c_len: float = maxf(0.25, (y_sh + 0.35) - (cw_y + 1.10))
			cw_c.position.y = (cw_y + 1.10) + c_len * 0.5
			cw_c.scale.y = c_len


# ---------------------------------------------------------------------------
# 4. Hero Canopy Landmarks (`Council Chamber`, `Mav's Crown`, `Silk Loft`, `Rookery`)
# ---------------------------------------------------------------------------
func _build_hero_landmarks(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	canopy_root: Node3D
) -> void:
	var hero_grp := Node3D.new()
	hero_grp.name = "HeroCanopyLandmarks"
	canopy_root.add_child(hero_grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "HeroLandmarksBody"
	hero_grp.add_child(col_sb)

	# -----------------------------------------------------------------------
	# A. Queen Mav's Spire — Royal Residence & Diplomatic Quarters (`y = 269 m`, Mahogany + Crimson & Emerald Highlights + Formline!)
	# -----------------------------------------------------------------------
	var cc: Dictionary = layout.council_plat
	var cc_x: float = float(cc["x"])
	var cc_z: float = float(cc["z"])
	var cc_y: float = float(cc["y"])
	var hall: Dictionary = cc["hall"]
	var hr0: float = float(hall["r0"])
	var hr1: float = float(hall["r1"])
	var doors: Array = hall["doors"]

	var cc_wall_st := SurfaceTool.new();     cc_wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_roof_st := SurfaceTool.new();     cc_roof_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_crimson_st := SurfaceTool.new();  cc_crimson_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_emerald_st := SurfaceTool.new();  cc_emerald_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_gilt_st := SurfaceTool.new();     cc_gilt_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_formline_st := SurfaceTool.new(); cc_formline_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_gable_st := SurfaceTool.new();    cc_gable_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cc_win_st := SurfaceTool.new();      cc_win_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var n_drum: int = 32
	var drum_h: float = 8.4
	for di: int in range(n_drum):
		var a0: float = float(di) / float(n_drum) * TAU
		var a1: float = float(di + 1) / float(n_drum) * TAU
		var amid: float = 0.5 * (a0 + a1)
		var out_d := Vector3(cos(amid), 0.0, sin(amid))
		var tan_d := Vector3(-sin(amid), 0.0, cos(amid))

		# Outer colonnade & drum wall (`hr1`) with 4 grand cardinal Gabled Portal Hoods (`doors`)
		var p0 := Vector2(cc_x + cos(a0) * hr1, cc_z + sin(a0) * hr1)
		var p1 := Vector2(cc_x + cos(a1) * hr1, cc_z + sin(a1) * hr1)
		var seg_w: float = p0.distance_to(p1)
		var mid_w := Vector3(0.5 * (p0.x + p1.x), cc_y, 0.5 * (p0.y + p1.y))

		# Alternating Crimson-Lacquer, Rich-Mahogany & Emerald-Jade outer columns with Gilt-Bronze plinths & capitals!
		var col_st: SurfaceTool = cc_crimson_st if (di % 3 == 0) else (cc_emerald_st if (di % 3 == 2) else cc_wall_st)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(col_st, Vector3(p0.x, cc_y + drum_h * 0.5, p0.y), Vector3.UP, tan_d, drum_h, 0.54, 0.54)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, Vector3(p0.x, cc_y + 0.24, p0.y), Vector3.UP, tan_d, 0.48, 0.68, 0.68)
		interiors.places.block(Vector3(p0.x, cc_y, p0.y), 0.0, Vector3(0.9, drum_h, 0.9))
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, Vector3(p0.x, cc_y + drum_h - 0.22, p0.y), Vector3.UP, tan_d, 0.44, 0.68, 0.68)

		var is_portal: bool = false
		for da_v: Variant in doors:
			if MavsRefugeLayout.ang_dist(amid, float(da_v)) < 0.11:
				is_portal = true
				break
		if is_portal:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_wall_st, mid_w + Vector3(0.0, 6.2, 0.0), tan_d, out_d, seg_w, drum_h - 4.0, 0.36)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_formline_st, mid_w + out_d * 0.20 + Vector3(0.0, 7.35, 0.0), tan_d, out_d, seg_w + 0.08, 1.35, 0.16)
			# Projecting Gabled Royal Portal Porch (`55-arch.js` Spire Portal Hood with Formline Tympanum!)
			var hood_out: Vector3 = mid_w + out_d * 2.15
			for hp_s: float in [-1.0, 1.0]:
				var hcol_p: Vector3 = mid_w + out_d * 3.45 + tan_d * (hp_s * (seg_w * 0.46))
				MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_crimson_st, hcol_p + Vector3(0.0, 2.35, 0.0), Vector3.UP, tan_d, 4.70, 0.42, 0.42)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, hcol_p + Vector3(0.0, 0.20, 0.0), Vector3.UP, tan_d, 0.40, 0.56, 0.56)
				interiors.places.block(hcol_p, 0.0, Vector3(0.6, 4.7, 0.6))
			var hood_w: float = seg_w + 1.65
			var hood_rise: float = 1.95
			_emit_gable_tympanum(cc_gable_st, mid_w + out_d * 3.45 + Vector3(0.0, 4.65, 0.0), tan_d, out_d, hood_w - 0.30, hood_rise, 0.26)
			var hsl: float = Vector2(hood_w * 0.5, hood_rise).length()
			for hs_s: float in [-1.0, 1.0]:
				var hs_dir: Vector3 = (tan_d * (hs_s * hood_w * 0.5) - Vector3(0.0, hood_rise, 0.0)).normalized()
				var hs_mid: Vector3 = hood_out + Vector3(0.0, 4.65 + hood_rise * 0.5, 0.0) + tan_d * (hs_s * hood_w * 0.25)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_roof_st, hs_mid, hs_dir, out_d, hsl, 0.18, 3.85)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_crimson_st, hs_mid + out_d * 1.88, hs_dir, out_d, hsl + 0.24, 0.24, 0.18)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, mid_w + out_d * 3.55 + Vector3(0.0, 4.65 + hood_rise + 0.45, 0.0), Vector3.UP, tan_d, 0.95, 0.24, 0.24)

			var plq := MeshInstance3D.new()
			plq.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(3.4, 0.72, 0.12), 0.028)
			plq.global_transform = Transform3D(Basis(tan_d, Vector3.UP, out_d), mid_w + out_d * 0.28 + Vector3(0.0, 4.62, 0.0))
			plq.material_override = mat_lib.get_tlaai_plaque_mat("Maabin Kįį-Spaya", "quetzal")
			hero_grp.add_child(plq)

			KratorKitDoors.add_building_doors(canopy_door_rig, {
				"id": "council_portal_%d" % di,
				"kit_id": "longsong",
				"piece_key": "queens_spire",
				"building_name": "Queen Mav's Spire — Royal & Diplomatic Quarters",
				"transform": Transform3D(Basis(tan_d, Vector3.UP, out_d), mid_w),
				"lighting": {"portals": [{"id": "cp_%d" % di, "pos": [0.0, 0.0, 0.0], "yaw": 0.0, "w": 3.4, "h": 4.1, "t": 0.09, "doorKind": "swing", "pair": true, "kind": "door"}]},
			}, true)
		else:
			# Rich Mahogany drum wall (`y = 0 .. 4.2 m`) + Crimson dado + Emerald window sill + Warm Clerestory + Carved Formline Entablature!
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_wall_st, mid_w + Vector3(0.0, 2.1, 0.0), tan_d, out_d, seg_w + 0.06, 4.2, 0.34)
			MavsRefugeTerrainTrees._add_oriented_box_collider(col_sb, mid_w + Vector3(0.0, 2.1, 0.0), tan_d, out_d, seg_w + 0.06, 4.2, 0.36)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_crimson_st, mid_w + out_d * 0.04 + Vector3(0.0, 0.55, 0.0), tan_d, out_d, seg_w + 0.08, 1.10, 0.40)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_emerald_st, mid_w + out_d * 0.06 + Vector3(0.0, 4.18, 0.0), tan_d, out_d, seg_w + 0.08, 0.24, 0.44)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_win_st, mid_w + Vector3(0.0, 5.45, 0.0), tan_d, out_d, seg_w * 0.86, 2.30, 0.10)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_wall_st, mid_w + Vector3(0.0, 7.55, 0.0), tan_d, out_d, seg_w + 0.06, 1.70, 0.34)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_formline_st, mid_w + out_d * 0.18 + Vector3(0.0, 7.45, 0.0), tan_d, out_d, seg_w + 0.08, 1.42, 0.14)

		# Inner trunk ambulatory colonnade (`hr0`) — Crimson & Emerald columns + Formline inner arch frieze framing the Ironbark trunk!
		var q0 := Vector2(cc_x + cos(a0) * hr0, cc_z + sin(a0) * hr0)
		var q1 := Vector2(cc_x + cos(a1) * hr0, cc_z + sin(a1) * hr0)
		var in_col_st: SurfaceTool = cc_crimson_st if (di % 2 == 0) else cc_emerald_st
		MavsRefugeTerrainTrees._add_oriented_box_mesh(in_col_st, Vector3(q0.x, cc_y + drum_h * 0.5, q0.y), Vector3.UP, tan_d, drum_h, 0.44, 0.44)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_wall_st, Vector3(0.5 * (q0.x + q1.x), cc_y + 7.2, 0.5 * (q0.y + q1.y)), tan_d, out_d, q0.distance_to(q1) + 0.05, 2.4, 0.30)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_formline_st, Vector3(0.5 * (q0.x + q1.x), cc_y + 7.1, 0.5 * (q0.y + q1.y)) + out_d * 0.16, tan_d, out_d, q0.distance_to(q1) + 0.05, 1.15, 0.10)

	# 3-Tier Mahogany-Shingled Pagoda Roofs with Stepped Formline & Clerestory Drums + Alternating Crimson & Emerald Radial Ribs!
	var cc_tree: Dictionary = layout.trees[int(cc["tree_id"])]
	var tr_r0: float = MavsRefugeLayout.trunk_r(cc_tree, cc_y + 15.6)
	var tr_r1: float = MavsRefugeLayout.trunk_r(cc_tree, cc_y + 23.0)
	var tr_r2: float = MavsRefugeLayout.trunk_r(cc_tree, cc_y + 29.8)
	var tiers: Array = [
		[cc_y + 8.0,  tr_r0 + 7.6, hr1 + 4.8, 7.6],
		[cc_y + 16.4, tr_r1 + 3.4, hr1 - 1.2, 6.8],
		[cc_y + 24.0, tr_r2 - 0.35, hr1 - 6.8, 6.2],
	]
	# Stepped Clerestory Drums between Tier 0->1 and Tier 1->2 (`window_warm` + `formline_frieze`!)
	var clerestory_drums: Array = [
		[hr1 - 2.6, cc_y + 13.8, 2.85],
		[hr1 - 8.0, cc_y + 21.6, 2.65],
	]
	for cd_cfg_v: Variant in clerestory_drums:
		var cd_cfg: Array = cd_cfg_v
		var cd_r: float = float(cd_cfg[0])
		var cd_y0: float = float(cd_cfg[1])
		var cd_h: float = float(cd_cfg[2])
		for di_cd: int in range(n_drum):
			var ca0: float = float(di_cd) / float(n_drum) * TAU
			var ca1: float = float(di_cd + 1) / float(n_drum) * TAU
			var camid: float = 0.5 * (ca0 + ca1)
			var cout := Vector3(cos(camid), 0.0, sin(camid))
			var ctan := Vector3(-sin(camid), 0.0, cos(camid))
			var cp0 := Vector2(cc_x + cos(ca0) * cd_r, cc_z + sin(ca0) * cd_r)
			var cp1 := Vector2(cc_x + cos(ca1) * cd_r, cc_z + sin(ca1) * cd_r)
			var csw: float = cp0.distance_to(cp1)
			var cmw := Vector3(0.5 * (cp0.x + cp1.x), cd_y0, 0.5 * (cp0.y + cp1.y))
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_wall_st, cmw + Vector3(0.0, cd_h * 0.5, 0.0), ctan, cout, csw + 0.08, cd_h, 0.32)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_formline_st, cmw + cout * 0.18 + Vector3(0.0, cd_h * 0.28, 0.0), ctan, cout, csw + 0.10, cd_h * 0.52, 0.12)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_win_st, cmw + cout * 0.16 + Vector3(0.0, cd_h * 0.74, 0.0), ctan, cout, csw * 0.82, cd_h * 0.38, 0.10)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_crimson_st if di_cd % 2 == 0 else cc_emerald_st, Vector3(cp0.x, cd_y0 + cd_h * 0.5, cp0.y) + cout * 0.14, Vector3.UP, ctan, cd_h, 0.28, 0.28)

	for ti: int in range(tiers.size()):
		var tr_cfg: Array = tiers[ti]
		var ty: float = float(tr_cfg[0])
		var tri_in: float = float(tr_cfg[1])
		var tri_out: float = float(tr_cfg[2])
		var tr_rise: float = float(tr_cfg[3])
		for di2: int in range(n_drum):
			var a0_r: float = float(di2) / float(n_drum) * TAU
			var a1_r: float = float(di2 + 1) / float(n_drum) * TAU
			var out0 := Vector3(cos(a0_r) * tri_out + cc_x, ty, sin(a0_r) * tri_out + cc_z)
			var out1 := Vector3(cos(a1_r) * tri_out + cc_x, ty, sin(a1_r) * tri_out + cc_z)
			var in0 := Vector3(cos(a0_r) * tri_in + cc_x, ty + tr_rise, sin(a0_r) * tri_in + cc_z)
			var in1 := Vector3(cos(a1_r) * tri_in + cc_x, ty + tr_rise, sin(a1_r) * tri_in + cc_z)
			var nm_r: Vector3 = ((out1 - out0).cross(in0 - out0)).normalized()
			if nm_r.y < 0.0:
				nm_r = -nm_r
			MavsRefugeTerrainTrees._emit_quad_outward(
				cc_roof_st, out0, nm_r, Vector2(0, 1), out1, nm_r, Vector2(1, 1), in1, nm_r, Vector2(1, 0), in0, nm_r, Vector2(0, 0),
				Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)
			)
			# Vaulted rich-mahogany interior ceiling soffit (offset 0.14 m inward so zero Z-fighting and zero open sky!)
			var u_off := -nm_r * 0.14
			MavsRefugeTerrainTrees._emit_quad_outward(
				cc_wall_st, out0 + u_off, -nm_r, Vector2(0, 1), in0 + u_off, -nm_r, Vector2(0, 0), in1 + u_off, -nm_r, Vector2(1, 0), out1 + u_off, -nm_r, Vector2(1, 1),
				Vector2(-1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, -1.0)
			)
			# Crimson & Emerald eave fascia ring + 16 radial hip ribs with upturned Gilt-Bronze eave spurs!
			var eave_st: SurfaceTool = cc_crimson_st if (ti % 2 == 0) else cc_emerald_st
			MavsRefugeTerrainTrees._add_oriented_box_mesh(eave_st, (out0 + out1) * 0.5, (out1 - out0).normalized(), Vector3.UP, out0.distance_to(out1) + 0.06, 0.28, 0.30)
			if di2 % 2 == 0:
				var rib_v: Vector3 = in0 - out0
				var rib_l: float = rib_v.length()
				var rib_tan := Vector3(-sin(a0_r), 0.0, cos(a0_r))
				var rib_st: SurfaceTool = cc_crimson_st if ((di2 / 2) % 2 == 0) else cc_emerald_st
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rib_st, (out0 + in0) * 0.5 + nm_r * 0.11, rib_v / rib_l, rib_tan, rib_l, 0.22, 0.24)
				var spur_dir := Vector3(cos(a0_r) * 0.82, 0.58, sin(a0_r) * 0.82).normalized()
				MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, out0 + spur_dir * 0.55, spur_dir, rib_tan, 1.15, 0.18, 0.18)
			if ti == tiers.size() - 1:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, (in0 + in1) * 0.5, (in1 - in0).normalized(), Vector3.UP, in0.distance_to(in1) + 0.08, 0.34, 0.40)

	# 8 Mahogany, Crimson & Emerald Perimeter Spirelets crowning Queen Mav's Royal Promenade
	for spi: int in range(8):
		var sa_p: float = float(spi) / 8.0 * TAU + PI / 8.0
		var sp_x: float = cc_x + cos(sa_p) * (float(cc["R"]) - 2.4)
		var sp_z: float = cc_z + sin(sa_p) * (float(cc["R"]) - 2.4)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_crimson_st if spi % 2 == 0 else cc_emerald_st, Vector3(sp_x, cc_y + 3.2, sp_z), Vector3.UP, Vector3.RIGHT, 6.4, 0.38, 0.38)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, Vector3(sp_x, cc_y + 5.95, sp_z), Vector3.UP, Vector3.RIGHT, 0.42, 0.72, 0.72)
		var cone := CylinderMesh.new()
		cone.top_radius = 0.06
		cone.bottom_radius = 1.68
		cone.height = 4.9
		cone.radial_segments = 8
		var c_mi := MeshInstance3D.new()
		c_mi.mesh = cone
		c_mi.position = Vector3(sp_x, cc_y + 8.3, sp_z)
		c_mi.material_override = mat_lib.get_mat("shingle_mahogany")
		hero_grp.add_child(c_mi)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(cc_gilt_st, Vector3(sp_x, cc_y + 11.1, sp_z), Vector3.UP, Vector3.RIGHT, 0.95, 0.18, 0.18)

	for li_c: int in range(4):
		var la_c: float = float(li_c) / 4.0 * TAU + 0.4
		var lr_c: float = 0.5 * (hr0 + hr1)
		_spawn_indoor_omni(hero_grp, Vector3(cc_x + cos(la_c) * lr_c, cc_y + 5.6, cc_z + sin(la_c) * lr_c), false, 1.55, 24.0)

	_commit_st(hero_grp, "QueensSpireMahoganyWalls", cc_wall_st, mat_lib.get_mat("mahogany_rich"), 3)
	_commit_st(hero_grp, "QueensSpireMahoganyRoofs", cc_roof_st, mat_lib.get_mat("shingle_mahogany"), 1, true, true)
	_commit_st(hero_grp, "QueensSpireCrimsonHighlights", cc_crimson_st, mat_lib.get_mat("lacquer_crimson"), 3)
	_commit_st(hero_grp, "QueensSpireEmeraldHighlights", cc_emerald_st, mat_lib.get_mat("jade_emerald"), 3)
	_commit_st(hero_grp, "QueensSpireGiltTrim", cc_gilt_st, mat_lib.get_mat("gilt_bronze"), 3)
	_commit_st(hero_grp, "QueensSpireFormlineFriezes", cc_formline_st, mat_lib.get_mat("formline_frieze"), 3)
	_commit_st(hero_grp, "QueensSpireFormlineGables", cc_gable_st, mat_lib.get_mat("formline_gable"), 3)
	_commit_st(hero_grp, "QueensSpireWindows", cc_win_st, mat_lib.get_mat("window_warm"), 1, false)
	interiors.furnish_council_chamber(layout, mat_lib, hero_grp)

	# -----------------------------------------------------------------------
	# B. Mav's Crown (`y = 205 m`) 3-Tier Leaf-Thatch Rain Canopy, Radial Spars, Skylight Clerestories & 109 Market Stalls (`55-arch.js:634-674`!)
	# -----------------------------------------------------------------------
	var cr: Dictionary = layout.crown_plat
	var cr_x: float = float(cr["x"])
	var cr_z: float = float(cr["z"])
	var cr_y: float = float(cr["y"])
	var cr_tree: Dictionary = layout.trees[0]
	var rc_thatch_w := SurfaceTool.new(); rc_thatch_w.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc_thatch_p := SurfaceTool.new(); rc_thatch_p.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc_soffit_st := SurfaceTool.new(); rc_soffit_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc_rib_st := SurfaceTool.new();    rc_rib_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc_rope_st := SurfaceTool.new();   rc_rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rc_lan_st := SurfaceTool.new();    rc_lan_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rc_y_in: float = cr_y + 26.5
	var rc_y_out: float = cr_y + 13.5
	var rc_in: float = MavsRefugeLayout.trunk_r(cr_tree, rc_y_in) + 4.2
	var rc_out: float = 104.0
	var rc_bands: Array = [
		[rc_in, lerpf(rc_in, rc_out, 0.36)],
		[lerpf(rc_in, rc_out, 0.36), lerpf(rc_in, rc_out, 0.70)],
		[lerpf(rc_in, rc_out, 0.70), rc_out],
	]
	var c_sp: Dictionary = layout.spirals[int(cc["spiral_id"])]
	var n_rc: int = 30
	var off_rc: float = 0.11 - TAU / 20.0
	for ri: int in range(n_rc):
		var a0_c: float = off_rc + float(ri) / float(n_rc) * TAU
		var a1_c: float = off_rc + float(ri + 1) / float(n_rc) * TAU
		var amid_c: float = 0.5 * (a0_c + a1_c)
		# Leave framed sky/stairwell collar above the Council Spiral (`council_plat["spiral_id"]`)!
		if MavsRefugeLayout.ang_dist(amid_c, float(c_sp["a0"]) + 0.35) < 0.24:
			continue
		var sky_gap: bool = (ri % 5 == 2) # Sunlit clerestory slots casting warm sunbeams onto market aisles (`55-arch.js:647`)!

		for bi_r: int in range(rc_bands.size()):
			if sky_gap and bi_r > 0:
				continue
			var b_pair: Array = rc_bands[bi_r]
			var r0_b: float = float(b_pair[0]) - (0.95 if bi_r > 0 else 0.0)
			var r1_b: float = float(b_pair[1])
			var y0_b: float = lerpf(rc_y_in, rc_y_out, (r0_b - rc_in) / (rc_out - rc_in)) + (0.52 if bi_r > 0 else 0.0)
			var y1_b: float = lerpf(rc_y_in, rc_y_out, (r1_b - rc_in) / (rc_out - rc_in))
			# Check if a major tree limb pierces this canopy panel (`55-arch.js:638-643`)
			var limb_hit: bool = false
			for br_chk: Dictionary in layout.branches:
				if int(br_chk["tree_id"]) != 0:
					continue
				for pt_v: Vector4 in br_chk["pts"]:
					var lr_p: float = Vector2(pt_v.x - cr_x, pt_v.z - cr_z).length()
					if lr_p < r0_b - 2.5 or lr_p > r1_b + 2.5:
						continue
					var la_p: float = atan2(pt_v.z - cr_z, pt_v.x - cr_x)
					if MavsRefugeLayout.ang_dist(la_p, amid_c) < (a1_c - a0_c) * 0.5 + (pt_v.w + 1.4) / maxf(lr_p, 1.0):
						var cy_p: float = lerpf(y0_b, y1_b, clampf((lr_p - r0_b) / maxf(1.0, r1_b - r0_b), 0.0, 1.0))
						if absf(pt_v.y - cy_p) < pt_v.w + 2.0:
							limb_hit = true
							break
				if limb_hit:
					break
			if limb_hit:
				continue

			var gap_a: float = 0.010
			var b_a0: float = a0_c + gap_a
			var b_a1: float = a1_c - gap_a
			var p_in0 := Vector3(cr_x + cos(b_a0) * r0_b, y0_b + 0.24, cr_z + sin(b_a0) * r0_b)
			var p_in1 := Vector3(cr_x + cos(b_a1) * r0_b, y0_b + 0.24, cr_z + sin(b_a1) * r0_b)
			var p_out0 := Vector3(cr_x + cos(b_a0) * r1_b, y1_b + 0.24, cr_z + sin(b_a0) * r1_b)
			var p_out1 := Vector3(cr_x + cos(b_a1) * r1_b, y1_b + 0.24, cr_z + sin(b_a1) * r1_b)
			var n_up: Vector3 = ((p_out1 - p_out0).cross(p_in0 - p_out0)).normalized()
			if n_up.y < 0.0:
				n_up = -n_up
			var top_st: SurfaceTool = rc_thatch_w if ((ri + bi_r) % 2 == 0) else rc_thatch_p
			MavsRefugeTerrainTrees._emit_quad_outward(
				top_st, p_out0, n_up, Vector2(0, 1), p_out1, n_up, Vector2(1, 1), p_in1, n_up, Vector2(1, 0), p_in0, n_up, Vector2(0, 0),
				Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)
			)
			var soff_off := -n_up * 0.08
			MavsRefugeTerrainTrees._emit_quad_outward(
				rc_soffit_st, p_out0 + soff_off, -n_up, Vector2(0, 1), p_in0 + soff_off, -n_up, Vector2(0, 0), p_in1 + soff_off, -n_up, Vector2(1, 0), p_out1 + soff_off, -n_up, Vector2(1, 1),
				Vector2(-1.0, -1.0), Vector2(-1.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, -1.0)
			)

		# Radial dark-ironwood spar under every seam + purlin ring segments + guy-stays & Perimeter posts!
		var sp_in := Vector3(cr_x + cos(a0_c) * (rc_in - 1.4), rc_y_in - 0.1, cr_z + sin(a0_c) * (rc_in - 1.4))
		var sp_out := Vector3(cr_x + cos(a0_c) * (rc_out + 1.0), rc_y_out - 0.1, cr_z + sin(a0_c) * (rc_out + 1.0))
		var rv_c: Vector3 = sp_out - sp_in
		var rl_c: float = rv_c.length()
		var tan_rc := Vector3(-sin(a0_c), 0.0, cos(a0_c))
		MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rib_st, (sp_in + sp_out) * 0.5, rv_c / rl_c, tan_rc, rl_c, 0.46, 0.32)

		for ring_r: float in [float((rc_bands[0] as Array)[1]), float((rc_bands[1] as Array)[1]), rc_out + 0.4]:
			var ry_p: float = lerpf(rc_y_in, rc_y_out, (ring_r - rc_in) / (rc_out - rc_in)) - 0.22
			var rq0 := Vector3(cr_x + cos(a0_c) * ring_r, ry_p, cr_z + sin(a0_c) * ring_r)
			var rq1 := Vector3(cr_x + cos(a1_c) * ring_r, ry_p, cr_z + sin(a1_c) * ring_r)
			var rseg: Vector3 = rq1 - rq0
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rib_st, (rq0 + rq1) * 0.5, rseg.normalized(), Vector3.UP, rseg.length(), 0.28, 0.28)

		if ri % 3 == 0:
			var col_r: float = 92.0
			var col_h: float = lerpf(rc_y_in, rc_y_out, (col_r - rc_in) / (rc_out - rc_in)) - cr_y
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rib_st, Vector3(cr_x + cos(a0_c) * col_r, cr_y + col_h * 0.5, cr_z + sin(a0_c) * col_r), Vector3.UP, tan_rc, col_h, 0.44, 0.44)
			# High trunk guy-stay + angled knee bracket from trunk (`55-arch.js:660, 667-668`)
			var y_stay: float = cr_y + 48.0
			var r_stay: float = MavsRefugeLayout.trunk_r(cr_tree, y_stay) - 0.3
			var st_a := Vector3(cr_x + cos(a0_c) * r_stay, y_stay, cr_z + sin(a0_c) * r_stay)
			var st_b := Vector3(cr_x + cos(a0_c) * 68.0, lerpf(rc_y_in, rc_y_out, (68.0 - rc_in) / (rc_out - rc_in)) + 0.35, cr_z + sin(a0_c) * 68.0)
			var st_v: Vector3 = st_b - st_a
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rope_st, (st_a + st_b) * 0.5, st_v.normalized(), tan_rc, st_v.length(), 0.08, 0.08)
			var kb_a := Vector3(cr_x + cos(a0_c) * (MavsRefugeLayout.trunk_r(cr_tree, rc_y_in - 5.5) - 0.3), rc_y_in - 5.5, cr_z + sin(a0_c) * (MavsRefugeLayout.trunk_r(cr_tree, rc_y_in - 5.5) - 0.3))
			var kb_v: Vector3 = sp_in - kb_a
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rib_st, (kb_a + sp_in) * 0.5, kb_v.normalized(), tan_rc, kb_v.length(), 0.48, 0.48)
		elif ri % 3 == 1:
			# Great hanging woven market lantern suspended from the Rain Canopy (`55-arch.js:670-672`)!
			var lr_m: float = 58.0 if ((ri / 3) % 2 == 0) else 84.0
			var ly_top: float = lerpf(rc_y_in, rc_y_out, (lr_m - rc_in) / (rc_out - rc_in)) - 0.3
			var drop_l: float = 6.2
			var lp_top := Vector3(cr_x + cos(amid_c) * lr_m, ly_top, cr_z + sin(amid_c) * lr_m)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rope_st, lp_top - Vector3(0.0, drop_l * 0.5, 0.0), Vector3.UP, Vector3.RIGHT, drop_l, 0.04, 0.04)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_rib_st, lp_top - Vector3(0.0, drop_l - 0.1, 0.0), Vector3.UP, Vector3.RIGHT, 0.18, 0.92, 0.92)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rc_lan_st, lp_top - Vector3(0.0, drop_l + 0.48, 0.0), Vector3.UP, Vector3.RIGHT, 0.96, 0.68, 0.68)

	_commit_st(hero_grp, "CrownRainCanopyWarmThatch", rc_thatch_w, mat_lib.get_mat("thatch_warm"), 1, true, true)
	_commit_st(hero_grp, "CrownRainCanopyPalmThatch", rc_thatch_p, mat_lib.get_mat("thatch_palm"), 1, true, true)
	_commit_st(hero_grp, "CrownRainCanopySoffit", rc_soffit_st, mat_lib.get_mat("thatch_soffit"), 1, false)
	_commit_st(hero_grp, "CrownRainCanopyRibs", rc_rib_st, mat_lib.get_mat("timber_dark"), 1)
	_commit_st(hero_grp, "CrownRainCanopyStays", rc_rope_st, mat_lib.get_mat("rope"), 1, false)
	_commit_st(hero_grp, "CrownRainCanopyLanterns", rc_lan_st, mat_lib.get_mat("lantern_warm"), 1, false)
	interiors.build_crown_market_and_plaza(layout, mat_lib, hero_grp)

	# -----------------------------------------------------------------------
	# C. The Silk Loft (`y = 178 m`) Giant Spider Orb-Webs, Gallery Rim Drapes, Cocoons & Dye Works (`56-levels.js:480-533`)!
	# -----------------------------------------------------------------------
	var sl: Dictionary = layout.plat_by_name["The Silk Loft"]
	var sl_x: float = float(sl["x"])
	var sl_z: float = float(sl["z"])
	var sl_y: float = float(sl["y"])
	var sl_rt: float = float(sl["rt"])
	var sl_tree: Dictionary = layout.trees[int(sl["tree_id"])]

	var vat_st := SurfaceTool.new(); vat_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl_web_st := SurfaceTool.new(); sl_web_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl_cocoon_st := SurfaceTool.new(); sl_cocoon_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl_guy_st := SurfaceTool.new(); sl_guy_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sl_spar_st := SurfaceTool.new(); sl_spar_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var dye_mats: Array[String] = ["dye_indigo", "dye_annatto", "dye_bloodwood"]
	for di_v: int in range(6):
		var va: float = float(di_v) * 0.24 + 0.4
		var vr: float = sl_rt + 9.5
		var vp := Vector3(sl_x + cos(va) * vr, sl_y, sl_z + sin(va) * vr)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(vat_st, vp + Vector3(0.0, 0.48, 0.0), Vector3.RIGHT, Vector3.BACK, 2.6, 0.96, 2.6)
		interiors.places.block(vp, 0.0, Vector3(2.6, 0.96, 2.6))
		var liq := CylinderMesh.new()
		liq.top_radius = 1.05
		liq.bottom_radius = 1.05
		liq.height = 0.08
		var l_mi := MeshInstance3D.new()
		l_mi.mesh = liq
		l_mi.position = vp + Vector3(0.0, 0.92, 0.0)
		l_mi.material_override = mat_lib.get_mat(dye_mats[di_v % dye_mats.size()])
		hero_grp.add_child(l_mi)
		var banner_m := PlaneMesh.new()
		banner_m.size = Vector2(2.4, 3.2)
		var b_mi := MeshInstance3D.new()
		b_mi.mesh = banner_m
		b_mi.position = vp + Vector3(0.0, 3.1, 0.0)
		b_mi.rotation = Vector3(PI * 0.5, va, 0.0)
		b_mi.material_override = mat_lib.get_mat(dye_mats[di_v % dye_mats.size()])
		hero_grp.add_child(b_mi)

	# 1. Giant Glistening Top-Deck Spider Orb-Webs & Silk-Weaver Spars around the Prism Gum Trunk!
	# Stretched from the trunk (`y = sl_y + 1.2 .. sl_y + 18.5 m`) out to 10 tall ironwood web-spars (`r = sl_rt + 15.5 m`)
	var n_orb: int = 10
	for oi: int in range(n_orb):
		var oa0: float = float(oi) / float(n_orb) * TAU + 0.12
		var oa1: float = float(oi + 1) / float(n_orb) * TAU + 0.12
		var oamid: float = 0.5 * (oa0 + oa1)
		# Leave stair bay clear
		var near_bay_s: bool = false
		for bv_s: Variant in sl["bays"]:
			if MavsRefugeLayout.ang_dist(oamid, float((bv_s as Dictionary)["ang"])) < 0.24:
				near_bay_s = true
		if near_bay_s:
			continue
		var r_spar: float = sl_rt + 15.2
		var spar_xz := Vector2(sl_x + cos(oa0) * r_spar, sl_z + sin(oa0) * r_spar)
		var spar_h: float = 8.8 + float(oi % 2) * 2.2
		MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_spar_st, Vector3(spar_xz.x, sl_y + spar_h * 0.5, spar_xz.y), Vector3.UP, Vector3.RIGHT, spar_h, 0.26, 0.26)

		var tr_top_y: float = sl_y + 15.5 + float(oi % 3) * 2.8
		var tr_bot_y: float = sl_y + 1.8
		var rt_hi: float = MavsRefugeLayout.trunk_r(sl_tree, tr_top_y) - 0.15
		var rt_lo: float = MavsRefugeLayout.trunk_r(sl_tree, tr_bot_y) - 0.15
		var p_tr_hi := Vector3(sl_x + cos(oa0) * rt_hi, tr_top_y, sl_z + sin(oa0) * rt_hi)
		var p_tr_lo := Vector3(sl_x + cos(oa0) * rt_lo, tr_bot_y, sl_z + sin(oa0) * rt_lo)
		var p_sp_hi := Vector3(spar_xz.x, sl_y + spar_h - 0.3, spar_xz.y)
		var p_sp_lo := Vector3(spar_xz.x, sl_y + 2.4, spar_xz.y)

		# Radial Vertical Orb-Web Sheet (`UV 0..1` renders radial spokes + spiral capture threads!)
		var n_web := Vector3(-sin(oa0), 0.15, cos(oa0)).normalized()
		MavsRefugeTerrainTrees._emit_quad_outward(sl_web_st, p_tr_lo, n_web, Vector2(0, 1), p_sp_lo, n_web, Vector2(1, 1), p_sp_hi, n_web, Vector2(1, 0), p_tr_hi, n_web, Vector2(0, 0))
		# Overhead Canopy Web Sail spanning between adjacent spars & trunk!
		var next_xz := Vector2(sl_x + cos(oa1) * r_spar, sl_z + sin(oa1) * r_spar)
		var p_nx_hi := Vector3(next_xz.x, sl_y + 8.8 + float((oi + 1) % 2) * 2.2 - 0.3, next_xz.y)
		var p_tr_nx := Vector3(sl_x + cos(oa1) * rt_hi, tr_top_y, sl_z + sin(oa1) * rt_hi)
		MavsRefugeTerrainTrees._emit_quad_outward(sl_web_st, p_tr_hi, Vector3.UP, Vector2(0, 0), p_sp_hi, Vector3.UP, Vector2(1, 0), p_nx_hi, Vector3.UP, Vector2(1, 1), p_tr_nx, Vector3.UP, Vector2(0, 1))

		# Anchor silk guy-cables, 3D radial orb-web spokes/spirals & hanging white silk cocoons / egg-sacs!
		var gv: Vector3 = p_sp_hi - p_tr_hi
		MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_guy_st, (p_tr_hi + p_sp_hi) * 0.5, gv.normalized(), Vector3.UP, gv.length(), 0.06, 0.06)
		var gv_lo: Vector3 = p_sp_lo - p_tr_lo
		MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_guy_st, (p_tr_lo + p_sp_lo) * 0.5, gv_lo.normalized(), Vector3.UP, gv_lo.length(), 0.045, 0.045)
		var hub_p: Vector3 = (p_tr_hi + p_tr_lo + p_sp_hi + p_sp_lo) * 0.25
		var rim_anchors: Array[Vector3] = [
			p_tr_hi, p_tr_hi.lerp(p_sp_hi, 0.5), p_sp_hi, p_sp_hi.lerp(p_sp_lo, 0.5),
			p_sp_lo, p_sp_lo.lerp(p_tr_lo, 0.5), p_tr_lo, p_tr_lo.lerp(p_tr_hi, 0.5),
		]
		for ra_i: int in range(rim_anchors.size()):
			var spk_v: Vector3 = rim_anchors[ra_i] - hub_p
			MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_guy_st, (hub_p + rim_anchors[ra_i]) * 0.5, spk_v.normalized(), Vector3.UP, spk_v.length(), 0.032, 0.032)
			for ring_f: float in [0.28, 0.55, 0.82]:
				var rp_a: Vector3 = hub_p.lerp(rim_anchors[ra_i], ring_f)
				var rp_b: Vector3 = hub_p.lerp(rim_anchors[(ra_i + 1) % rim_anchors.size()], ring_f)
				var rv_s: Vector3 = rp_b - rp_a
				MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_guy_st, (rp_a + rp_b) * 0.5, rv_s.normalized(), Vector3.UP, rv_s.length(), 0.024, 0.024)
		for ci_s: int in range(3):
			var u_coc: float = 0.28 + float(ci_s) * 0.24
			var c_top: Vector3 = p_tr_hi.lerp(p_sp_hi, u_coc)
			var drop_c: float = 1.4 + float((oi + ci_s) % 3) * 0.9
			MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_guy_st, c_top - Vector3(0.0, drop_c * 0.5, 0.0), Vector3.UP, Vector3.RIGHT, drop_c, 0.03, 0.03)
			var c_sz: float = 0.34 + float(ci_s % 2) * 0.14
			var c_y0: float = c_top.y - drop_c
			var c_len: float = c_sz * 2.8
			MavsRefugeTerrainTrees._emit_tapered_tube(sl_cocoon_st, [
				Vector4(c_top.x, c_y0, c_top.z, 0.04),
				Vector4(c_top.x, c_y0 - c_len * 0.28, c_top.z, c_sz * 0.82),
				Vector4(c_top.x, c_y0 - c_len * 0.62, c_top.z, c_sz),
				Vector4(c_top.x, c_y0 - c_len * 0.88, c_top.z, c_sz * 0.62),
				Vector4(c_top.x, c_y0 - c_len, c_top.z, 0.05),
			], 7)

	# 2. Lower Silk Loft Gallery Web Sheets, Rim Web Drapes & `34 m` Under-Platform Guy-Webs (`56-levels.js:509-533`)!
	var sl_levels: Array = sl["levels"]
	for lk_s: int in range(1, sl_levels.size()):
		var lv_s: Dictionary = sl_levels[lk_s]
		var r_out_s: float = float(lv_s["Rout"])
		var y_lv_s: float = float(lv_s["y"])
		var h_lv_s: float = float(lv_s["H"])
		var is_last_s: bool = lk_s == sl_levels.size() - 1
		var np_s: int = 36
		for pi_s2: int in range(np_s):
			var a0_w: float = (float(pi_s2) + 0.5) / float(np_s) * TAU
			var a1_w: float = (float(pi_s2) + 1.5) / float(np_s) * TAU
			var q0_w: Vector2 = MavsRefugeLayout.plat_xz(sl, r_out_s - 0.3, a0_w)
			var q1_w: Vector2 = MavsRefugeLayout.plat_xz(sl, r_out_s - 0.3, a1_w)
			var nw_out := Vector3(cos(0.5 * (a0_w + a1_w)), 0.0, sin(0.5 * (a0_w + a1_w)))
			if pi_s2 % 2 == 0:
				var drop_w: float = 2.4 if (pi_s2 % 4 == 0) else h_lv_s - 1.1
				MavsRefugeTerrainTrees._emit_quad_outward(
					sl_web_st,
					Vector3(q0_w.x, y_lv_s + h_lv_s, q0_w.y), nw_out, Vector2(0, 0),
					Vector3(q1_w.x, y_lv_s + h_lv_s, q1_w.y), nw_out, Vector2(1, 0),
					Vector3(q1_w.x, y_lv_s + h_lv_s - drop_w, q1_w.y), nw_out, Vector2(1, 1),
					Vector3(q0_w.x, y_lv_s + h_lv_s - drop_w, q0_w.y), nw_out, Vector2(0, 1)
				)
			if pi_s2 % 3 == 0:
				# Jagged triangular web drape spilling down off the outer rim (`56-levels.js:519-520`)
				var am_w: float = 0.5 * (a0_w + a1_w)
				var qm_w: Vector2 = MavsRefugeLayout.plat_xz(sl, r_out_s + 0.35, am_w)
				var spill_d: float = 8.5 if is_last_s else 4.8
				MavsRefugeTerrainTrees._emit_tri_outward(
					sl_web_st,
					Vector3(q0_w.x, y_lv_s - 0.3, q0_w.y), nw_out, Vector2(0, 0),
					Vector3(q1_w.x, y_lv_s - 0.3, q1_w.y), nw_out, Vector2(1, 0),
					Vector3(qm_w.x, y_lv_s - 0.3 - spill_d, qm_w.y), nw_out, Vector2(0.5, 1),
					nw_out
				)
		if is_last_s:
			# Under-platform radial spider-webs & guy-lines down to the Prism Gum trunk (`56-levels.js:522-532`)
			var yb_s: float = y_lv_s - MavsRefugeLayout.SLAB
			var drop_u: float = 34.0
			var ns_u: int = 16
			for su_i: int in range(ns_u):
				var sa_u0: float = float(su_i) / float(ns_u) * TAU
				var sa_u1: float = float(su_i + 1) / float(ns_u) * TAU
				var rt_u: float = MavsRefugeLayout.trunk_r(sl_tree, yb_s - drop_u) - 0.3
				var rim_u0: Vector2 = MavsRefugeLayout.plat_xz(sl, r_out_s - 2.0, sa_u0)
				var rim_u1: Vector2 = MavsRefugeLayout.plat_xz(sl, r_out_s - 2.0, sa_u1)
				var tr_u0 := Vector3(sl_x + cos(sa_u0) * rt_u, yb_s - drop_u, sl_z + sin(sa_u0) * rt_u)
				var tr_u1 := Vector3(sl_x + cos(sa_u1) * rt_u, yb_s - drop_u, sl_z + sin(sa_u1) * rt_u)
				var r_p0 := Vector3(rim_u0.x, yb_s - 0.3, rim_u0.y)
				var r_p1 := Vector3(rim_u1.x, yb_s - 0.3, rim_u1.y)
				var guy_v: Vector3 = r_p0 - tr_u0
				MavsRefugeTerrainTrees._add_oriented_box_mesh(sl_guy_st, (tr_u0 + r_p0) * 0.5, guy_v.normalized(), Vector3.UP, guy_v.length(), 0.05, 0.05)
				if su_i % 2 == 0:
					MavsRefugeTerrainTrees._emit_quad_outward(
						sl_web_st,
						tr_u0.lerp(r_p0, 0.35), Vector3.UP, Vector2(0, 1),
						r_p0, Vector3.UP, Vector2(0, 0),
						r_p1, Vector3.UP, Vector2(1, 0),
						tr_u1.lerp(r_p1, 0.45), Vector3.UP, Vector2(1, 1)
					)

	_commit_st(hero_grp, "SilkLoftDyeStoneVats", vat_st, mat_lib.get_mat("sandstone_hearth"), 1)
	_commit_st(hero_grp, "SilkLoftWebSpars", sl_spar_st, mat_lib.get_mat("timber_dark"), 1)
	_commit_st(hero_grp, "SilkLoftGiantOrbWebs", sl_web_st, mat_lib.get_mat("spider_web"), 1, false)
	_commit_st(hero_grp, "SilkLoftCocoonsAndSacs", sl_cocoon_st, mat_lib.get_mat("silk_cocoon"), 1, false)
	_commit_st(hero_grp, "SilkLoftGuyThreads", sl_guy_st, mat_lib.get_mat("silk_cocoon"), 1, false)

	# -----------------------------------------------------------------------
	# D. The Rookery (`y = 212 m`) Proving Ground Ring & 12.5 m Flyer Launch Scaffold (`55-arch.js:440-474`)!
	# -----------------------------------------------------------------------
	if layout.plat_by_name.has("The Rookery"):
		var rk: Dictionary = layout.plat_by_name["The Rookery"]
		var rk_x: float = float(rk["x"])
		var rk_z: float = float(rk["z"])
		var rk_y: float = float(rk["y"])
		var rk_rt: float = float(rk["rt"])
		var rk_trim := SurfaceTool.new(); rk_trim.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rk_plank := SurfaceTool.new(); rk_plank.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rk_rope := SurfaceTool.new(); rk_rope.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rk_sand := SurfaceTool.new(); rk_sand.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rk_flag := SurfaceTool.new(); rk_flag.begin(Mesh.PRIMITIVE_TRIANGLES)

		# 1. Sand-Filled Proving Ground Ring (`Rg = 9.2 m`) with timber curb, rope fence & 6 padded training pells!
		var pg_ang: float = -0.75
		var pg_r_c: float = rk_rt + 15.5
		var pg_xz: Vector2 = MavsRefugeLayout.plat_xz(rk, pg_r_c, pg_ang)
		var pg_rg: float = 8.4
		var n_pg: int = 24
		for pi_pg: int in range(n_pg):
			var a0_p: float = float(pi_pg) / float(n_pg) * TAU
			var a1_p: float = float(pi_pg + 1) / float(n_pg) * TAU
			var p_c := Vector3(pg_xz.x, rk_y + 0.08, pg_xz.y)
			var p_0 := Vector3(pg_xz.x + cos(a0_p) * pg_rg, rk_y + 0.08, pg_xz.y + sin(a0_p) * pg_rg)
			var p_1 := Vector3(pg_xz.x + cos(a1_p) * pg_rg, rk_y + 0.08, pg_xz.y + sin(a1_p) * pg_rg)
			MavsRefugeTerrainTrees._emit_tri_outward(rk_sand, p_c, Vector3.UP, Vector2(0.5, 0.5), p_0, Vector3.UP, Vector2(0, 1), p_1, Vector3.UP, Vector2(1, 1), Vector3.UP)
			var seg_p: Vector3 = p_1 - p_0
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, (p_0 + p_1) * 0.5, seg_p.normalized(), Vector3.UP, seg_p.length(), 0.22, 0.26)
			if pi_pg % 6 != 0:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, p_0 + Vector3(0.0, 0.58, 0.0), Vector3.UP, Vector3.RIGHT, 1.15, 0.16, 0.16)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_rope, (p_0 + p_1) * 0.5 + Vector3(0.0, 0.98, 0.0), seg_p.normalized(), Vector3.UP, seg_p.length(), 0.05, 0.05)
		for ti_pg: int in range(6):
			var ta_pg: float = float(ti_pg) / 6.0 * TAU + 0.35
			var tr_pg: float = pg_rg * (0.42 if ti_pg % 2 == 0 else 0.68)
			var pell_p := Vector3(pg_xz.x + cos(ta_pg) * tr_pg, rk_y, pg_xz.y + sin(ta_pg) * tr_pg)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, pell_p + Vector3(0.0, 1.05, 0.0), Vector3.UP, Vector3.RIGHT, 2.1, 0.24, 0.24)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_sand, pell_p + Vector3(0.0, 1.28, 0.0), Vector3.UP, Vector3.RIGHT, 0.88, 0.42, 0.42)
			if ti_pg % 2 == 1:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, pell_p + Vector3(0.0, 1.65, 0.0), Vector3(cos(ta_pg), 0.0, sin(ta_pg)), Vector3.UP, 1.75, 0.14, 0.14)
			var fl_p := Vector3(pg_xz.x + cos(ta_pg) * (pg_rg + 1.4), rk_y, pg_xz.y + sin(ta_pg) * (pg_rg + 1.4))
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, fl_p + Vector3(0.0, 2.8, 0.0), Vector3.UP, Vector3.RIGHT, 5.6, 0.14, 0.14)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_flag, fl_p + Vector3(0.0, 4.1, 0.0), Vector3.UP, Vector3(cos(ta_pg), 0.0, sin(ta_pg)), 2.4, 0.06, 0.92)

		# 2. 12.5 m Flyer Mounting & Launch Scaffold Tower (`55-arch.js:462-473`)!
		var sc_ang: float = 0.72
		var sc_xz: Vector2 = MavsRefugeLayout.plat_xz(rk, rk_rt + 16.0, sc_ang)
		var sc_out := Vector3(cos(sc_ang), 0.0, sin(sc_ang))
		var sc_tan := Vector3(-sc_out.z, 0.0, sc_out.x)
		var sc_h: float = 12.5
		var sc_c := Vector3(sc_xz.x, rk_y, sc_xz.y)
		for sx_sc: float in [-2.2, 2.2]:
			for sz_sc: float in [-2.2, 2.2]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, sc_c + sc_tan * sx_sc + sc_out * sz_sc + Vector3(0.0, sc_h * 0.5, 0.0), Vector3.UP, sc_tan, sc_h, 0.28, 0.28)
		for br_h_y: float in [4.2, 8.4, sc_h]:
			for sg_sc: float in [-2.2, 2.2]:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, sc_c + sc_tan * sg_sc + Vector3(0.0, br_h_y, 0.0), sc_out, sc_tan, 4.6, 0.20, 0.20)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, sc_c + sc_out * sg_sc + Vector3(0.0, br_h_y, 0.0), sc_tan, sc_out, 4.6, 0.20, 0.20)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_plank, sc_c + Vector3(0.0, sc_h + 0.12, 0.0), sc_out, sc_tan, 4.8, 0.24, 4.8)
		# Outward-jutting flyer takeoff ramp!
		var rmp_v_sc: Vector3 = (sc_out * 3.8 + Vector3(0.0, 0.95, 0.0)).normalized()
		MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_plank, sc_c + sc_out * 3.6 + Vector3(0.0, sc_h + 0.58, 0.0), rmp_v_sc, sc_tan, 4.0, 0.18, 1.85)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_trim, sc_c + sc_tan * 2.2 + sc_out * 2.2 + Vector3(0.0, sc_h + 2.2, 0.0), Vector3.UP, sc_tan, 4.4, 0.14, 0.14)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(rk_flag, sc_c + sc_tan * 2.2 + sc_out * 2.2 + Vector3(0.0, sc_h + 3.1, 0.0), Vector3.UP, sc_out, 2.2, 0.06, 0.95)

		_commit_st(hero_grp, "RookeryProvingTimber", rk_trim, mat_lib.get_mat("timber_dark"), 1)
		_commit_st(hero_grp, "RookeryLaunchDeck", rk_plank, mat_lib.get_mat("plank"), 1)
		_commit_st(hero_grp, "RookeryProvingSand", rk_sand, mat_lib.get_mat("thatch_warm"), 1)
		_commit_st(hero_grp, "RookeryProvingRopes", rk_rope, mat_lib.get_mat("rope"), 1, false)
		_commit_st(hero_grp, "RookeryWingclawFlags", rk_flag, mat_lib.get_mat("banner_wingclaw"), 1, false)


# ---------------------------------------------------------------------------
# 5. Forest-Floor Precincts (`8`), Clan Camps (`4`) & Yuni Oil Enclave (`yuni.oil.mavs`)
# ---------------------------------------------------------------------------
func _build_ground_precincts_camps_and_oil_enclave(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	outskirts_root: Node3D,
	interiors_root: Node3D
) -> void:
	# 1. Beast-Riders Ground Precincts & Seasonal `KCAMP` Clan Grounds (`"traditional"` flame lighting — ZERO electricity!)
	var br_lots: Array = []
	var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")

	for pr: Dictionary in layout.ground_precincts:
		var base_p: Vector3 = pr["pos"]
		var pid_s: String = str(pr["id"])
		var b_list: Array = pr["buildings"]
		for bi: int in range(b_list.size()):
			var bd: Dictionary = b_list[bi]
			var off: Vector3 = bd["offset"]
			var wx: float = base_p.x + off.x
			var wz: float = base_p.z + off.z
			var wy: float = layout.terrain_h(wx, wz)
			var p_raw: String = str(bd["proto"]).split("#")[0]
			var yaw: float = float(bd["yaw"])
			br_lots.append({
				"id": "%s_%d" % [pid_s, bi],
				"key": "beast-riders:" + p_raw,
				"v": 0,
				"x": wx, "y": wy, "z": wz,
				"ry": yaw,
			})
			# Register physical cargo hold & workstation outside/inside each forest-floor work building!
			var front_p := Vector3(wx + sin(yaw) * 7.5, wy + 0.05, wz + cos(yaw) * 7.5)
			interiors.register_workstation("%s_ws_%d" % [pid_s, bi], p_raw, front_p, yaw, -1)
			interiors.register_hold_anchor(interiors_root, "%s_hold_%d" % [pid_s, bi], "ground_work", front_p + Vector3(cos(yaw) * 3.2, 0.0, -sin(yaw) * 3.2), yaw, -1, _goods_for_ground_proto(p_raw))

		# Carved `Tł'aai` territory post at each ground precinct
		_spawn_tlaai_totem_post(outskirts_root, mat_lib, base_p + Vector3(0.0, 0.0, 10.0), str(pr["tlaai"]), "longcrawler")

	# 4 Seasonal `KCAMP` Clan Grounds (`Lǫtł'oolar`, `Łiikhon`, `Araptar/Taagar`, `Mamuł`) — each built into its own strikeable `ClanCampTents_<i>` node!
	clan_camp_tent_nodes.clear()
	var clan_lot_count: int = 0
	for c_idx: int in range(layout.clan_camps.size()):
		var camp: Dictionary = layout.clan_camps[c_idx]
		var cp: Vector3 = camp["pos"]
		var cid: String = str(camp["id"])
		var ctribe: String = str(camp["tribe"])
		var tents: Array = camp["tents"]
		# Permanent clan moot campfire, standard & supply hold
		interiors.place_prop("br_common_fire#0", Vector3(cp.x, layout.terrain_h(cp.x, cp.z), cp.z), 0.0, 1.35, false)
		_spawn_tlaai_totem_post(outskirts_root, mat_lib, Vector3(cp.x + 4.5, layout.terrain_h(cp.x + 4.5, cp.z), cp.z), str(camp["tlaai"]), ctribe)
		interiors.register_hold_anchor(interiors_root, cid + "_camp_supply", "camp", Vector3(cp.x - 5.5, layout.terrain_h(cp.x - 5.5, cp.z), cp.z), 0.0, -1, ["grain", "leather_tack", "dried_fish"])

		var camp_lots: Array = []
		for ti: int in range(tents.size()):
			var ta: float = float(ti) / float(tents.size()) * TAU + 0.3
			var trad: float = 21.0 + float(ti % 2) * 6.5
			var tx: float = cp.x + cos(ta) * trad
			var tz: float = cp.z + sin(ta) * trad
			var ty: float = layout.terrain_h(tx, tz)
			var tyaw: float = atan2(cp.x - tx, cp.z - tz)
			var t_raw: String = str(tents[ti]).split("#")[0]
			camp_lots.append({
				"id": "%s_t%d" % [cid, ti],
				"key": "beast-riders:" + t_raw,
				"v": 0,
				"x": tx, "y": ty, "z": tz,
				"ry": tyaw,
			})
			interiors.register_bed(Vector3(tx, ty + 0.1, tz), tyaw, -1, ctribe, "tent_internal", true)
			interiors.register_bed(Vector3(tx + cos(tyaw) * 1.4, ty + 0.1, tz - sin(tyaw) * 1.4), tyaw, -1, ctribe, "tent_internal", true)

		var c_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
		var c_node: Node3D = c_city.build_plan({"lots": camp_lots})
		c_node.name = "ClanCampTents_%d" % c_idx
		outskirts_root.add_child(c_node)
		if c_node.has_meta("door_rig"):
			var cdr: Dictionary = c_node.get_meta("door_rig") as Dictionary
			if cdr.get("root") != null:
				(cdr["root"] as Node3D).visible = false
			KratorKitDoors.clear_rig(cdr)
		_build_kit_lot_colliders(c_city, camp_lots, c_node, interiors.places)
		KratorMultikitCity.update_lighting(c_node, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
		clan_camp_tent_nodes.append(c_node)
		clan_lot_count += camp_lots.size()

	ground_br_city = br_city.build_plan({"lots": br_lots})
	ground_br_city.name = "GroundBeastRidersPrecincts"
	outskirts_root.add_child(ground_br_city)
	# Clear unattached doors from open-sided Beast Rider timber pavilions, hauling yards, sheds & tents!
	if ground_br_city.has_meta("door_rig"):
		var br_dr: Dictionary = ground_br_city.get_meta("door_rig") as Dictionary
		var dr_root: Node3D = br_dr.get("root") as Node3D
		if dr_root != null:
			dr_root.visible = false
		KratorKitDoors.clear_rig(br_dr)
	_build_kit_lot_colliders(br_city, br_lots, ground_br_city, interiors.places)
	KratorMultikitCity.update_lighting(ground_br_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
	stats["ground_br_lots"] = br_lots.size() + clan_lot_count

	# 2. Fenced Yuni Geomancer Licensed Oil Enclave (`yuni.oil.mavs`, `"electrified"` Locus industrial lighting!)
	var ge: Dictionary = layout.geomancer_enclave
	var gp_e: Vector3 = ge["pos"]
	var he: Vector2 = ge["half_extents"]
	var oil_city := KratorMultikitCity.new("res://data/kits", "locus")
	var oil_lots: Array = [
		{"id": "oil_refinery",  "key": "locus:ind_refinery",      "v": 0, "x": gp_e.x - 16.0, "y": layout.terrain_h(gp_e.x - 16.0, gp_e.z - 8.0), "z": gp_e.z - 8.0,  "ry": 0.0},
		{"id": "oil_tank_1",    "key": "locus:ind_oil_tank",      "v": 0, "x": gp_e.x + 32.0, "y": layout.terrain_h(gp_e.x + 32.0, gp_e.z - 16.0),"z": gp_e.z - 16.0, "ry": -PI * 0.5},
		{"id": "oil_warehouse", "key": "locus:locus_warehouse",   "v": 0, "x": gp_e.x + 24.0, "y": layout.terrain_h(gp_e.x + 24.0, gp_e.z + 20.0),"z": gp_e.z + 20.0, "ry": PI},
		{"id": "oil_pump_1",    "key": "locus:ind_pumpjack",      "v": 0, "x": gp_e.x - 42.0, "y": layout.terrain_h(gp_e.x - 42.0, gp_e.z + 22.0),"z": gp_e.z + 22.0, "ry": 0.4},
		{"id": "oil_pipe_1",    "key": "locus:prop_pipe_rack",    "v": 0, "x": gp_e.x + 8.0,  "y": layout.terrain_h(gp_e.x + 8.0, gp_e.z - 14.0), "z": gp_e.z - 14.0, "ry": 0.0},
		{"id": "oil_pipe_2",    "key": "locus:prop_pipe_rack",    "v": 0, "x": gp_e.x - 20.0, "y": layout.terrain_h(gp_e.x - 20.0, gp_e.z + 22.0),"z": gp_e.z + 22.0, "ry": 0.0},
		{"id": "oil_drums_1",   "key": "locus:prop_drum_stack",   "v": 0, "x": gp_e.x + 42.0, "y": layout.terrain_h(gp_e.x + 42.0, gp_e.z + 6.0), "z": gp_e.z + 6.0,  "ry": 0.2},
		{"id": "oil_drums_2",   "key": "locus:prop_drum_stack",   "v": 0, "x": gp_e.x + 42.0, "y": layout.terrain_h(gp_e.x + 42.0, gp_e.z + 12.0),"z": gp_e.z + 12.0, "ry": -0.3},
	]
	geomancer_oil_city = oil_city.build_plan({"lots": oil_lots})
	geomancer_oil_city.name = "YuniGeomancerOilEnclave"
	outskirts_root.add_child(geomancer_oil_city)
	_build_kit_lot_colliders(oil_city, oil_lots, geomancer_oil_city, interiors.places)
	KratorMultikitCity.update_lighting(geomancer_oil_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_ELECTRIFIED, 0.0)
	stats["geomancer_lots"] = oil_lots.size()

	# Perimeter Corrugated-Steel & Post Security Fence around `yuni.oil.mavs` (`PROPOSAL-BEAST-RIDERS.md §4`)
	_build_geomancer_perimeter_fence(layout, mat_lib, outskirts_root, gp_e, he, str(ge["yuni_sign"]))

	# The lease's bunkhouse (its refiners' berths, drawn) & refined lamp-oil loading dock anchor (`10%` royalty + `20%` discount to Mav's Refuge!)
	_build_enclave_bunkhouse(layout, mat_lib, interiors, outskirts_root, Vector3(gp_e.x + 18.0, 0.0, gp_e.z + 37.0))
	interiors.register_hold_anchor(interiors_root, "yuni_oil_export_dock", "enclave", Vector3(gp_e.x + he.x - 6.0, gp_e.y + 0.05, gp_e.z + 2.0), PI * 0.5, -1, ["lamp_oil", "crude_oil", "iron_scrap"])


static func _goods_for_ground_proto(p_raw: String) -> Array[String]:
	if p_raw.contains("river") or p_raw.contains("canoe") or p_raw.contains("butcher"):
		return ["dried_fish", "roasted_meat", "cured_hides"]
	if p_raw.contains("fungus"):
		return ["glow_fungus", "fungus_ale"]
	if p_raw.contains("tannery"):
		return ["cured_hides", "leather_tack"]
	if p_raw.contains("bake") or p_raw.contains("mill") or p_raw.contains("granary"):
		return ["grain", "roasted_meat"]
	if p_raw.contains("toll") or p_raw.contains("hauling") or p_raw.contains("beast_stage"):
		return ["grain", "lamp_oil", "iron_scrap", "leather_tack"]
	return ["grain", "glow_fungus", "cordage"]


## Lease IV's bunkhouse: a corrugated-steel crew hall on a concrete plinth in the strip between the warehouse and
## the north fence, its long axis east-west, its door in the east gable (2.3 m clear). Inside, BUNKHOUSE_BUNKS_SIDE
## two-tier timber bunks along each long wall (two berths each), an aisle down the middle and a table by the door.
## Every berth is a bed record on its mattress (`tent_internal`: drawn here, no prop), so the lease's refiners sleep
## at the lease (the sim's `geo` pool takes the beds nearest the enclave: these).
const BUNKHOUSE_L := 26.0
const BUNKHOUSE_D := 8.0
const BUNKHOUSE_WALL_H := 3.2
const BUNKHOUSE_BUNKS_SIDE := 14
const BUNKHOUSE_BUNK_STEP := 1.6
const BUNKHOUSE_BERTH_Y := [0.40, 1.65]


func _build_enclave_bunkhouse(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	interiors: MavsRefugeInteriors,
	parent: Node3D,
	c_xz: Vector3
) -> void:
	var grp := Node3D.new()
	grp.name = "EnclaveBunkhouse"
	parent.add_child(grp)
	var hl: float = BUNKHOUSE_L * 0.5
	var hd: float = BUNKHOUSE_D * 0.5
	var cx: float = c_xz.x
	var cz: float = c_xz.z
	# the floor above the highest ground under the plinth, the plinth down past the lowest
	var y_hi: float = -INF
	var y_lo: float = INF
	for sx: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		for sz: float in [-1.0, 0.0, 1.0]:
			var th: float = layout.terrain_h(cx + sx * (hl + 0.6), cz + sz * (hd + 0.6))
			y_hi = maxf(y_hi, th)
			y_lo = minf(y_lo, th)
	var fy: float = y_hi + 0.35
	var X := Vector3.RIGHT
	var Z := Vector3.BACK
	var conc_st := SurfaceTool.new(); conc_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corr_st := SurfaceTool.new(); corr_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steel_st := SurfaceTool.new(); steel_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plank_st := SurfaceTool.new(); plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var frame_st := SurfaceTool.new(); frame_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var deck_st := SurfaceTool.new(); deck_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pelt_st := SurfaceTool.new(); pelt_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lamp_st := SurfaceTool.new(); lamp_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sb := StaticBody3D.new()
	sb.name = "BunkhouseBody"
	grp.add_child(sb)
	# plinth and floor (two steps up to the door at the east gable)
	var pl_h: float = fy - y_lo + 0.4
	MavsRefugeTerrainTrees._add_oriented_box_mesh(conc_st, Vector3(cx, fy - pl_h * 0.5, cz), X, Z, BUNKHOUSE_L + 0.6, pl_h, BUNKHOUSE_D + 0.6)
	MavsRefugeTerrainTrees._add_oriented_box_collider(sb, Vector3(cx, fy - pl_h * 0.5, cz), X, Z, BUNKHOUSE_L + 0.6, pl_h, BUNKHOUSE_D + 0.6)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(plank_st, Vector3(cx, fy + 0.03, cz), X, Z, BUNKHOUSE_L - 0.1, 0.06, BUNKHOUSE_D - 0.1)
	# steps down from the door sill to the ground east of the gable, 0.18 m a riser, 0.3 m a tread
	var g_door: float = layout.terrain_h(cx + hl + 1.0, cz)
	var n_step: int = maxi(1, int(ceil((fy - g_door) / 0.18)))
	var riser: float = (fy - g_door) / float(n_step)
	for si: int in range(n_step - 1):
		var st_top: float = fy - float(si + 1) * riser
		var st_x: float = cx + hl + 0.3 + 0.15 + float(si) * 0.3
		var st_h: float = st_top - (g_door - 0.3)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(conc_st, Vector3(st_x, st_top - st_h * 0.5, cz), X, Z, 0.3, st_h, 2.0)
		MavsRefugeTerrainTrees._add_oriented_box_collider(sb, Vector3(st_x, st_top - st_h * 0.5, cz), X, Z, 0.3, st_h, 2.0)
	var wh: float = BUNKHOUSE_WALL_H
	var wt: float = 0.12
	# the long walls: a bay of 2.6 m, a window 1.2 m wide between sill 1.1 and head 2.0 in each but the end bays
	var n_bay: int = int(roundf(BUNKHOUSE_L / 2.6))
	var bay: float = BUNKHOUSE_L / float(n_bay)
	for side: float in [-1.0, 1.0]:
		var wz: float = cz + side * (hd - wt * 0.5)
		for bi: int in range(n_bay):
			var bx: float = cx - hl + (float(bi) + 0.5) * bay
			var windowed: bool = bi > 0 and bi < n_bay - 1
			if windowed:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(bx, fy + 0.55, wz), X, Z, bay, 1.1, wt)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(bx, fy + 2.6, wz), X, Z, bay, 1.2, wt)
				for pf: float in [-1.0, 1.0]:
					MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(bx + pf * (bay * 0.5 - 0.35), fy + 1.55, wz), X, Z, 0.7, 0.9, wt)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(bx, fy + 1.12, wz + side * 0.06), X, Z, 1.3, 0.05, 0.22)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(bx, fy + 1.55, wz), Vector3.UP, X, 0.9, 0.04, 0.04)
			else:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(bx, fy + wh * 0.5, wz), X, Z, bay, wh, wt)
		MavsRefugeTerrainTrees._add_oriented_box_collider(sb, Vector3(cx, fy + wh * 0.5, cz + side * (hd - 0.15)), X, Z, BUNKHOUSE_L, wh, 0.3)
	# the gables: the west one shut, the east one with its door (1.4 m wide, 2.3 m clear)
	var rise: float = 1.6
	for gs: float in [-1.0, 1.0]:
		var gx: float = cx + gs * (hl - wt * 0.5)
		if gs < 0.0:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(gx, fy + wh * 0.5, cz), Z, X, BUNKHOUSE_D - 2.0 * wt, wh, wt)
			MavsRefugeTerrainTrees._add_oriented_box_collider(sb, Vector3(cx - hl + 0.15, fy + wh * 0.5, cz), Z, X, BUNKHOUSE_D, wh, 0.3)
		else:
			var jamb_w: float = (BUNKHOUSE_D - 2.0 * wt - 1.4) * 0.5
			for js: float in [-1.0, 1.0]:
				var jz: float = cz + js * (0.7 + jamb_w * 0.5)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(gx, fy + wh * 0.5, jz), Z, X, jamb_w, wh, wt)
				MavsRefugeTerrainTrees._add_oriented_box_collider(sb, Vector3(cx + hl - 0.15, fy + wh * 0.5, jz), Z, X, jamb_w, wh, 0.3)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(gx, fy + 1.15, cz + js * 0.74), Vector3.UP, X, 2.3, 0.08, 0.08)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, Vector3(gx, fy + 2.3 + (wh - 2.3) * 0.5, cz), Z, X, 1.4, wh - 2.3, wt)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(gx, fy + 2.33, cz), Z, X, 1.56, 0.08, 0.16)
		_emit_gable_tympanum(corr_st, Vector3(gx, fy + wh, cz), Z * gs, X * gs, BUNKHOUSE_D, rise, wt)
	# the frame: steel posts at the corners and between every two bays, a tie beam across at each
	for pi: int in range(0, n_bay + 1, 2):
		var px: float = clampf(cx - hl + float(pi) * bay, cx - hl + 0.1, cx + hl - 0.1)
		for side2: float in [-1.0, 1.0]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(px, fy + wh * 0.5, cz + side2 * (hd - 0.2)), Vector3.UP, X, wh, 0.16, 0.16)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(px, fy + wh - 0.1, cz), Z, X, BUNKHOUSE_D - 0.3, 0.14, 0.12)
	# the roof: two corrugated slopes with an overhang, a ridge cap
	var run: float = hd + 0.45
	var slope_l: float = Vector2(run, rise * run / hd).length()
	for rs: float in [-1.0, 1.0]:
		var sdir := Vector3(0.0, -rise / hd, rs).normalized()
		var rmid := Vector3(cx, fy + wh + rise, cz) + sdir * (slope_l * 0.5) + Vector3(0.0, 0.06, 0.0)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(corr_st, rmid, sdir, X, slope_l, 0.08, BUNKHOUSE_L + 0.8)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, Vector3(cx, fy + wh + rise + 0.08, cz), X, Z, BUNKHOUSE_L + 0.8, 0.14, 0.4)
	# the bunks: two berths each, a timber frame, plank decks, a felt-and-pelt mattress, a rail on the upper berth
	var bunk_w: float = 0.9
	var bunk_l: float = 2.0
	var n_berth: int = 0
	for side3: float in [-1.0, 1.0]:
		var bz: float = cz + side3 * (hd - 0.35 - (bunk_l * 0.5 - 0.04))
		var byaw: float = atan2(0.0, -side3)
		for k: int in range(BUNKHOUSE_BUNKS_SIDE):
			var bx2: float = cx - hl + 1.8 + float(k) * BUNKHOUSE_BUNK_STEP
			for ppx: float in [-1.0, 1.0]:
				for ppz: float in [-1.0, 1.0]:
					MavsRefugeTerrainTrees._add_oriented_box_mesh(frame_st, Vector3(bx2 + ppx * (bunk_w * 0.5 - 0.04), fy + 1.075, bz + ppz * (bunk_l * 0.5 - 0.04)), Vector3.UP, X, 2.15, 0.08, 0.08)
			for by: float in BUNKHOUSE_BERTH_Y:
				MavsRefugeTerrainTrees._add_oriented_box_mesh(deck_st, Vector3(bx2, fy + by, bz), X, Z, bunk_w, 0.06, bunk_l)
				MavsRefugeTerrainTrees._add_oriented_box_mesh(pelt_st, Vector3(bx2, fy + by + 0.09, bz), X, Z, bunk_w - 0.1, 0.12, bunk_l - 0.12)
				interiors.register_bed(Vector3(bx2, fy + by + 0.15, bz), byaw, -1, "geomancers", "tent_internal", true)
				n_berth += 1
			var top_y: float = float(BUNKHOUSE_BERTH_Y[1])
			MavsRefugeTerrainTrees._add_oriented_box_mesh(frame_st, Vector3(bx2, fy + top_y + 0.32, bz - side3 * (bunk_l * 0.5 - 0.04)), X, Z, bunk_w, 0.06, 0.06)
			# rungs on the aisle end of each bunk, up to the upper berth
			for ri: int in range(3):
				MavsRefugeTerrainTrees._add_oriented_box_mesh(frame_st, Vector3(bx2, fy + 0.8 + float(ri) * 0.38, bz - side3 * (bunk_l * 0.5 - 0.04)), X, Z, bunk_w - 0.1, 0.04, 0.05)
	# a table and two benches in the free corner by the door (south of the aisle), two electric lamps hung from tie beams
	var tpos := Vector3(cx + hl - 1.5, fy, cz - 2.5)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(plank_st, tpos + Vector3(0.0, 0.76, 0.0), X, Z, 1.6, 0.06, 0.7)
	for lgx: float in [-0.65, 0.65]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(frame_st, tpos + Vector3(lgx, 0.37, 0.0), Vector3.UP, X, 0.73, 0.07, 0.07)
	for bsz: float in [-0.6, 0.6]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(plank_st, tpos + Vector3(0.0, 0.45, bsz), X, Z, 1.4, 0.05, 0.3)
		for blx: float in [-0.55, 0.55]:
			MavsRefugeTerrainTrees._add_oriented_box_mesh(frame_st, tpos + Vector3(blx, 0.21, bsz), Vector3.UP, X, 0.42, 0.05, 0.05)
	for lpi: int in [2, 6]:
		var beam_y: float = fy + wh - 0.17
		var lp := Vector3(cx - hl + float(lpi) * bay, beam_y - 0.38, cz)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(steel_st, lp + Vector3(0.0, 0.2, 0.0), Vector3.UP, X, 0.3, 0.02, 0.02)
		MavsRefugeTerrainTrees._add_oriented_box_mesh(lamp_st, lp, X, Z, 0.22, 0.16, 0.22)
		_spawn_indoor_omni(grp, lp - Vector3(0.0, 0.15, 0.0), true, 0.55, 9.0)
	_commit_st(grp, "BunkhouseConcrete", conc_st, mat_lib.get_mat("locus_concrete"), 1)
	_commit_st(grp, "BunkhouseCorrugate", corr_st, mat_lib.get_mat("locus_corrugate"), 1, true, true)
	_commit_st(grp, "BunkhouseSteel", steel_st, mat_lib.get_mat("locus_steel"), 1)
	_commit_st(grp, "BunkhouseFloor", plank_st, mat_lib.get_mat("plank"), 3)
	_commit_st(grp, "BunkhouseBunkFrames", frame_st, mat_lib.get_mat("timber_dark"), 3)
	_commit_st(grp, "BunkhouseBunkDecks", deck_st, mat_lib.get_mat("plank_warm"), 3)
	_commit_st(grp, "BunkhouseMattresses", pelt_st, mat_lib.get_mat("pelt_throw"), 3)
	_commit_st(grp, "BunkhouseLamps", lamp_st, mat_lib.get_mat("lantern_electric"), 3)
	stats["bunkhouse_berths"] = n_berth


func _build_geomancer_perimeter_fence(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	parent: Node3D,
	center: Vector3,
	he: Vector2,
	yuni_sign_text: String
) -> void:
	var grp := Node3D.new()
	grp.name = "GeomancerEnclavePerimeter"
	parent.add_child(grp)

	var fence_st := SurfaceTool.new(); fence_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var post_st := SurfaceTool.new();  post_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f_sb := StaticBody3D.new()
	f_sb.name = "EnclaveFenceBody"
	grp.add_child(f_sb)

	var corners: Array[Vector2] = [
		Vector2(center.x - he.x, center.z - he.y),
		Vector2(center.x + he.x, center.z - he.y),
		Vector2(center.x + he.x, center.z + he.y),
		Vector2(center.x - he.x, center.z + he.y),
	]
	for ci: int in range(4):
		var a2: Vector2 = corners[ci]
		var b2: Vector2 = corners[(ci + 1) % 4]
		var seg_l: float = a2.distance_to(b2)
		var n_p: int = maxi(4, int(roundf(seg_l / 6.0)))
		for pi: int in range(n_p):
			# East side (`ci == 1`, facing North Forest Road) leaves an `8.5 m` wide checkpoint vehicle gate!
			var u0: float = float(pi) / float(n_p)
			var u1: float = float(pi + 1) / float(n_p)
			if ci == 1 and absf(0.5 * (u0 + u1) - 0.5) < 0.11:
				continue
			var q0_2: Vector2 = a2.lerp(b2, u0)
			var q1_2: Vector2 = a2.lerp(b2, u1)
			var p0 := Vector3(q0_2.x, layout.terrain_h(q0_2.x, q0_2.y), q0_2.y)
			var p1 := Vector3(q1_2.x, layout.terrain_h(q1_2.x, q1_2.y), q1_2.y)
			var fv: Vector3 = p1 - p0
			var fl: float = fv.length()
			var fdir: Vector3 = fv / maxf(0.1, fl)
			var fside := Vector3(-fdir.z, 0.0, fdir.x)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(post_st, p0 + Vector3(0.0, 1.65, 0.0), Vector3.UP, fside, 3.3, 0.22, 0.22)
			MavsRefugeTerrainTrees._add_oriented_box_mesh(fence_st, (p0 + p1) * 0.5 + Vector3(0.0, 1.45, 0.0), fdir, fside, fl, 2.6, 0.10)
			MavsRefugeTerrainTrees._add_oriented_box_collider(f_sb, (p0 + p1) * 0.5 + Vector3(0.0, 1.45, 0.0), fdir, fside, fl, 2.8, 0.24)

	# East Checkpoint Arch & Yuni Gate-Capital Concession Plaque (`LEASE IV - BEESH BAATAR`)
	var gx: float = center.x + he.x
	var gz: float = center.z
	var gy: float = layout.terrain_h(gx, gz)
	for sg_g: float in [-4.8, 4.8]:
		MavsRefugeTerrainTrees._add_oriented_box_mesh(post_st, Vector3(gx, gy + 2.8, gz + sg_g), Vector3.UP, Vector3.RIGHT, 5.6, 0.38, 0.38)
	MavsRefugeTerrainTrees._add_oriented_box_mesh(post_st, Vector3(gx, gy + 5.4, gz), Vector3.BACK, Vector3.RIGHT, 10.4, 0.48, 0.48)

	var sign_mi := MeshInstance3D.new()
	sign_mi.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(4.8, 0.78, 0.12), 0.028)
	sign_mi.position = Vector3(gx + 0.28, gy + 5.4, gz)
	sign_mi.rotation.y = PI * 0.5
	sign_mi.material_override = mat_lib.get_tlaai_plaque_mat(yuni_sign_text, "yuni_gate")
	grp.add_child(sign_mi)

	_commit_st(grp, "EnclaveCorrugatePanels", fence_st, mat_lib.get_mat("locus_corrugate"), 1)
	_commit_st(grp, "EnclaveSteelPosts", post_st, mat_lib.get_mat("locus_steel"), 1)


static func _spawn_tlaai_totem_post(
	parent: Node3D,
	mat_lib: MavsRefugeMaterials,
	pos: Vector3,
	tlaai_s: String,
	tribe_s: String,
	places: KTownStanding = null
) -> void:
	if places != null:
		places.block(pos, 0.0, Vector3(0.44, 3.2, 0.44))
	var post_m := CylinderMesh.new()
	post_m.top_radius = 0.16
	post_m.bottom_radius = 0.22
	post_m.height = 3.2
	var post_mi := MeshInstance3D.new()
	post_mi.mesh = post_m
	post_mi.position = pos + Vector3(0.0, 1.6, 0.0)
	post_mi.material_override = mat_lib.get_mat("timber_dark")
	parent.add_child(post_mi)

	var plq_mi := MeshInstance3D.new()
	plq_mi.mesh = MavsRefugeMaterials.make_chamfered_box_mesh(Vector3(1.9, 0.52, 0.10), 0.024)
	plq_mi.position = pos + Vector3(0.0, 2.55, 0.18)
	plq_mi.material_override = mat_lib.get_tlaai_plaque_mat(tlaai_s, tribe_s)
	parent.add_child(plq_mi)


## `places`: where nobody is to stand in these houses either
static func _build_kit_lot_colliders(city_builder: KratorMultikitCity, lots: Array, parent: Node3D, places: KTownStanding = null) -> void:
	var sb := StaticBody3D.new()
	sb.name = "KitBuildingsStaticBody"
	parent.add_child(sb)

	var shape_cache: Dictionary = {} # pid -> ConcavePolygonShape3D
	var bounds: Dictionary = {} # pid -> AABB
	for lot_v: Variant in lots:
		var lot: Dictionary = lot_v
		var parsed: Dictionary = KratorKits.parse_key(str(lot.get("key", "")), city_builder.default_kit)
		var pid: String = str(parsed["qkey"]) + "#" + str(int(lot.get("v", 0)))
		if not city_builder.protos.has(pid):
			pid = str(parsed["qkey"]) + "#0"          # (what `build_plan` draws when the pack has not got that variant)
		if not city_builder.protos.has(pid):
			continue
		if not shape_cache.has(pid):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var p_entry: Dictionary = city_builder.protos[pid]
			var has_v: bool = false
			for sf_v: Variant in p_entry["surfaces"]:
				var sf: Dictionary = sf_v
				if bool(sf.get("non_structural", false)) or bool(sf.get("glass", false)):
					continue
				var arr: Array = sf["arrays"]
				var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				if idx.size() >= 3:
					for ii: int in range(idx.size()):
						st.add_vertex(verts[idx[ii]])
					has_v = true
				elif verts.size() >= 3:
					for vi: int in range(verts.size()):
						st.add_vertex(verts[vi])
					has_v = true
			if has_v:
				var cm: ArrayMesh = st.commit()
				var tri := cm.create_trimesh_shape()
				tri.backface_collision = true
				shape_cache[pid] = tri
				bounds[pid] = cm.get_aabb()
			else:
				shape_cache[pid] = null

		var sh: ConcavePolygonShape3D = shape_cache[pid]
		if sh != null:
			var cs := CollisionShape3D.new()
			cs.shape = sh
			cs.transform = KratorMultikitCity._lot_transform(lot)
			sb.add_child(cs)
			if places != null:
				var box: AABB = bounds[pid]
				places.block(cs.transform * (box.position + Vector3(box.size.x, 0.0, box.size.z) * 0.5), float(lot.get("ry", 0.0)), box.size)


func _spawn_indoor_omni(parent: Node3D, pos: Vector3, is_cool: bool, energy: float, rng: float, room_id: String = "", room_kind: String = "apt") -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
	# Warm tallow/hearth oil-lamp light inside rooms (zero cold cyan residential window/interior light!)
	ol.light_color = Color(1.0, 0.75, 0.38) if is_cool else Color(1.0, 0.68, 0.28)
	ol.light_energy = energy
	ol.set_meta("base_energy", energy)
	ol.set_meta("occ_lit", 0.85 if room_id == "" else 0.0)
	ol.omni_range = rng
	ol.omni_attenuation = 1.35
	ol.light_cull_mask = 3
	ol.shadow_enabled = false
	parent.add_child(ol)
	_indoor_lights.append(ol)
	if room_id != "":
		var rd: Dictionary = _ensure_room_light_entry(room_id, room_kind)
		(rd["omnis"] as Array).append(ol)


func _spawn_lantern_omni(parent: Node3D, pos: Vector3, is_cool: bool, energy: float, rng: float) -> void:
	var ll := OmniLight3D.new()
	ll.position = pos
	ll.light_color = Color(0.26, 0.92, 0.80) if is_cool else Color(1.0, 0.68, 0.28)
	ll.light_energy = energy
	ll.set_meta("base_energy", energy)
	ll.omni_range = rng
	ll.omni_attenuation = 1.4
	ll.light_cull_mask = 3
	ll.shadow_enabled = false
	ll.visible = false
	parent.add_child(ll)
	_lantern_lights.append(ll)


static func _commit_st(
	parent: Node3D,
	node_name: String,
	st: SurfaceTool,
	mat: Material,
	layer_mask: int = 1,
	cast_shad: bool = true,
	double_sided_shad: bool = false
) -> MeshInstance3D:
	var am: ArrayMesh = st.commit()
	if am.get_surface_count() == 0:
		return null
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = am
	mi.layers = layer_mask
	mi.material_override = mat
	if not cast_shad:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif double_sided_shad:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	parent.add_child(mi)
	return mi


func _spawn_decal(parent: Node3D, mat_lib: MavsRefugeMaterials, kind: String, pos: Vector3, size_v: Vector3, yaw_r: float = 0.0, energy: float = 0.88) -> void:
	if not mat_lib.decal_tex.has(kind):
		return
	var dt: Dictionary = mat_lib.decal_tex[kind]
	var dec := Decal.new()
	dec.size = size_v
	dec.position = pos
	dec.rotation.y = yaw_r
	dec.texture_albedo = dt["albedo"]
	dec.texture_orm = dt["orm"]
	dec.albedo_mix = energy
	dec.cull_mask = 1
	dec.upper_fade = 0.25
	dec.lower_fade = 0.25
	dec.distance_fade_enabled = true
	dec.distance_fade_begin = 130.0
	dec.distance_fade_length = 45.0
	parent.add_child(dec)
	stats["decals_placed"] = int(stats.get("decals_placed", 0)) + 1


func _spawn_rain_ripple_disc(parent: Node3D, mat_lib: MavsRefugeMaterials, pos: Vector3, radius: float) -> void:
	var qm := QuadMesh.new()
	qm.size = Vector2(radius * 2.0, radius * 2.0)
	qm.orientation = PlaneMesh.FACE_Y
	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.position = pos + Vector3(0.0, 0.032, 0.0)
	mi.material_override = mat_lib.get_mat("rain_ripple_surface")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 155.0
	mi.visibility_range_end_margin = 20.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mi)
	stats["rain_ripple_sheets"] = int(stats.get("rain_ripple_sheets", 0)) + 1


func _build_decal_stains_and_rain_ripples(
	layout: MavsRefugeLayout,
	mat_lib: MavsRefugeMaterials,
	canopy_root: Node3D,
	outskirts_root: Node3D
) -> void:
	var dec_grp := Node3D.new()
	dec_grp.name = "SurfaceDecalsAndRainRipples"
	outskirts_root.add_child(dec_grp)

	var can_dec_grp := Node3D.new()
	can_dec_grp.name = "CanopyDecalsAndRainRipples"
	canopy_root.add_child(can_dec_grp)

	# 1. All 3 Baobab Gate Lift Yards: Beast convoy muddy claw/wheel ruts + damp bark moss + rain ripple pads + particle colliders
	for lf: Dictionary in layout.lifts:
		var la: float = float(lf["a"])
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var ly: float = layout.terrain_h(lx, lz)
		var out_v := Vector3(cos(la), 0.0, sin(la))
		var apron_p: Vector3 = Vector3(lx, ly, lz) + out_v * 8.5
		_spawn_decal(dec_grp, mat_lib, "mud_ruts", apron_p + out_v * 6.5, Vector3(5.6, 3.0, 14.0), atan2(out_v.x, out_v.z), 0.86)
		_spawn_decal(dec_grp, mat_lib, "mud_ruts", apron_p + out_v * 18.0, Vector3(6.2, 3.5, 16.0), atan2(out_v.x, out_v.z) + 0.08, 0.80)
		_spawn_decal(dec_grp, mat_lib, "wet_moss", apron_p - out_v * 2.5, Vector3(7.5, 3.0, 7.5), la, 0.72)
		_spawn_rain_ripple_disc(dec_grp, mat_lib, Vector3(apron_p.x, layout.terrain_h(apron_p.x, apron_p.z), apron_p.z), 9.5)

		var pc := GPUParticlesCollisionBox3D.new()
		pc.size = Vector3(18.0, 1.2, 18.0)
		pc.position = apron_p - Vector3(0.0, 0.5, 0.0)
		dec_grp.add_child(pc)

	# 2. Yuni Geomancer Licensed Oil Enclave (`yuni.oil.mavs`): glossy black crude-oil seep & drum-ring stains
	var ge: Dictionary = layout.geomancer_enclave
	if not ge.is_empty():
		var gp: Vector3 = ge["pos"]
		for off_o: Vector3 in [
			Vector3(-42.0, 0.0, 22.0), Vector3(-16.0, 0.0, -8.0),
			Vector3(32.0, 0.0, -16.0), Vector3(42.0, 0.0, 9.0), Vector3(50.0, 0.0, 2.0),
		]:
			var ox: float = gp.x + off_o.x
			var oz: float = gp.z + off_o.z
			_spawn_decal(dec_grp, mat_lib, "crude_oil", Vector3(ox, layout.terrain_h(ox, oz), oz), Vector3(8.5, 3.2, 8.5), off_o.x * 0.1, 0.92)
		_spawn_rain_ripple_disc(dec_grp, mat_lib, Vector3(gp.x + 12.0, layout.terrain_h(gp.x + 12.0, gp.z), gp.z), 16.0)

	# 3. South-Root Mount Yard & Nomadic Clan-Moot Campground: mud tracks + central Moot Hearth char/ash decal + rain ripples
	var my_y: float = layout.terrain_h(65.0, 445.0)
	_spawn_decal(dec_grp, mat_lib, "mud_ruts", Vector3(68.0, my_y, 446.0), Vector3(7.0, 3.0, 18.0), 0.35, 0.84)
	_spawn_rain_ripple_disc(dec_grp, mat_lib, Vector3(68.0, my_y, 446.0), 12.0)

	var nc: Dictionary = layout.nomad_campground
	if not nc.is_empty():
		var ncp: Vector3 = nc["pos"]
		_spawn_decal(dec_grp, mat_lib, "char_ash", ncp, Vector3(9.2, 2.8, 9.2), 0.0, 0.94)
		_spawn_decal(dec_grp, mat_lib, "mud_ruts", ncp + Vector3(22.0, 0.0, -16.0), Vector3(6.4, 3.0, 18.0), -0.62, 0.80)
		_spawn_rain_ripple_disc(dec_grp, mat_lib, ncp + Vector3(8.0, 0.0, 8.0), 18.0)

	# 4. Canopy Platforms: Silk Loft prism-dye vat spills, Mav's Crown market wear, damp bridgehead moss & deck rain ripples
	var cr: Dictionary = layout.crown_plat
	if not cr.is_empty():
		var cr_c := Vector3(float(cr["x"]), float(cr["y"]), float(cr["z"]))
		var cr_r: float = float(cr["R"])
		var cr_rt: float = float(cr["rt"])
		for k_cr: int in range(8):
			var a_cr: float = float(k_cr) / 8.0 * TAU + 0.2
			var rm_cr: float = lerpf(cr_rt + 6.0, cr_r - 5.0, 0.55)
			_spawn_decal(can_dec_grp, mat_lib, "wet_moss" if k_cr % 2 == 0 else "dye_spill",
				cr_c + Vector3(cos(a_cr) * rm_cr, 0.0, sin(a_cr) * rm_cr), Vector3(6.2, 2.2, 6.2), a_cr, 0.62)
		# Rain shelter box collider under Crown's 3-tier leaf-thatch canopy + rain ripples on outer uncovered terrace!
		var cr_col := GPUParticlesCollisionBox3D.new()
		cr_col.size = Vector3(cr_r * 1.65, 2.5, cr_r * 1.65)
		cr_col.position = cr_c + Vector3(0.0, 12.5, 0.0)
		can_dec_grp.add_child(cr_col)
		_spawn_rain_ripple_disc(can_dec_grp, mat_lib, cr_c + Vector3(cr_r - 6.0, 0.0, 0.0), 8.5)

	if layout.plat_by_name.has("The Silk Loft"):
		var sl: Dictionary = layout.plat_by_name["The Silk Loft"]
		var sl_c := Vector3(float(sl["x"]), float(sl["y"]), float(sl["z"]))
		var sl_rt: float = float(sl["rt"])
		for d_i: int in range(6):
			var da: float = float(d_i) / 6.0 * TAU + 0.4
			_spawn_decal(can_dec_grp, mat_lib, "dye_spill", sl_c + Vector3(cos(da) * (sl_rt + 9.5), 0.0, sin(da) * (sl_rt + 9.5)), Vector3(5.8, 2.0, 5.8), da, 0.82)
		_spawn_rain_ripple_disc(can_dec_grp, mat_lib, sl_c + Vector3(sl_rt + 11.0, 0.0, 6.0), 9.5)

	if layout.plat_by_name.has("The Rookery"):
		var rk: Dictionary = layout.plat_by_name["The Rookery"]
		var rk_c := Vector3(float(rk["x"]), float(rk["y"]), float(rk["z"]))
		var rk_r: float = float(rk["R"])
		_spawn_rain_ripple_disc(can_dec_grp, mat_lib, rk_c + Vector3(rk_r * 0.55, 0.0, 0.0), 11.5)
		var rk_col := GPUParticlesCollisionBox3D.new()
		rk_col.size = Vector3(rk_r * 1.9, 1.4, rk_r * 1.9)
		rk_col.position = rk_c - Vector3(0.0, 0.6, 0.0)
		can_dec_grp.add_child(rk_col)

	# Damp moss drip decals on the first 18 major rope-bridge heads
	var n_bh: int = mini(18, layout.bridges.size())
	for bi_d: int in range(n_bh):
		var br_d: Dictionary = layout.bridges[bi_d]
		var ha_d: Dictionary = br_d["a"]
		_spawn_decal(can_dec_grp, mat_lib, "wet_moss", Vector3(float(ha_d["x"]), float(ha_d["y"]), float(ha_d["z"])), Vector3(4.4, 2.0, 4.4), float(ha_d["ang"]), 0.68)
