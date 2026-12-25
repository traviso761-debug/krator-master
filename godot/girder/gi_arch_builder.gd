class_name GirderArchBuilder
extends RefCounted
## Builds the Central Fortified Refuge & Market Town of Godot-Native Girder (`Gördar` — `600` town
## residents, `150` households inside the `R = 210 m` palisade):
##   1. 4 Cyclopean 30-Storey Ancient Rusted Steel-Frame & Concrete Ruin Towers (`48 × 48 m`, `150 m` + jagged rebar crowns),
##      continuous walkable 30-storey switchback stairs, bimodal cross-section infill dwellings (`F1..6` & `F26..30`),
##      and lush 19-storey hyperjungle vine/fern overgrowth (`F7..25`).
##   2. 4 Cantilevered Sky-Roost Decks (`78 × 78 m` at `y = 180.2 m`, `56+` flyer stalls + `4` Keeper's Shelters),
##      `4 × 42 m` Catenary Rope Bridges, and `4` Working `AnimatableBody3D` Beast-Drawn Capstan Lifts (`[E]` summon & ride).
##   3. Round Javanese/Beast-Rider Tajug Assembly Hall (`R = 15.5 m`, `39.2 m` tall) at `(0, 0)`.
##   4. `R = 210 m` Tarred-Stake Palisade, continuous walkable Wall-Walk (`+3.6 m`) with `8` climbable stair-ramps,
##      `8` Watch Posts, `4` Twin-Towered Gatehouses, `44` Striped-Awning Regional Market Stalls,
##      `18` `beast-riders.glb` Town Civic/Craft/Refuge Buildings, `16` Terrace Plots, `Decal3D` Stains & `RainRippleSheet`s.

const MRTerrain := preload("res://mavs_refuge/mr_terrain_trees.gd")
const MRMaterials := preload("res://mavs_refuge/mr_materials.gd")
const MRArch := preload("res://mavs_refuge/mr_arch_builder.gd")

const COL_LINES: Array[float] = [-22.4, -8.0, 8.0, 22.4]
const PLATE_LIP: float = 0.06
const TOWER_SLAB: float = 1.0
const TOWER_FH: float = 5.0
const TOWER_N: int = 30
const STAIR_N: int = 12

var canopy_door_rig: Dictionary = {}
var town_br_city: Node3D = null

var lifts_runtime: Array[Dictionary] = []
var _indoor_lights: Array[OmniLight3D] = []
var _lantern_lights: Array[OmniLight3D] = []
var _light_tick_acc: float = 99.0
var occ_window_mm: MultiMesh = null
var _occ_win_records: Array[Dictionary] = []
var room_lights: Dictionary = {}

var _rng_state: int = 500001

var stats: Dictionary = {
	"towers_built": 0,
	"tower_plates": 0,
	"tower_dwellings": 0,
	"roost_decks": 0,
	"roost_stalls": 0,
	"bridges_built": 0,
	"working_lifts": 0,
	"market_stalls": 0,
	"town_civic_lots": 0,
	"wall_walk_stairs": 0,
	"doors_total": 0,
	"decals_placed": 0,
	"rain_ripple_sheets": 0,
}


func _rnd() -> float:
	_rng_state = int((_rng_state * 1664525 + 1013904223) & 0x7fffffff)
	return float(_rng_state) / 2147483648.0


func _rr(lo: float, hi: float) -> float:
	return lo + (hi - lo) * _rnd()


func _chance(p: float) -> bool:
	return _rnd() < p


func build_all(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	towers_root: Node3D,
	town_root: Node3D,
	interiors_root: Node3D
) -> void:
	_rng_state = 500001
	canopy_door_rig = KratorKitDoors.create_rig(towers_root, "GirderDoors")

	var lights_grp := Node3D.new()
	lights_grp.name = "GirderLights"
	towers_root.add_child(lights_grp)

	_build_cyclopean_ruin_towers(layout, mat_lib, interiors, towers_root)
	_build_tower_overgrowth(layout, mat_lib, towers_root)
	_build_tower_infill_dwellings(layout, mat_lib, interiors, towers_root, interiors_root, lights_grp)
	_build_sky_roost_decks_bridges_and_lifts(layout, mat_lib, interiors, towers_root, interiors_root, lights_grp)
	_build_tajug_assembly_hall(layout, mat_lib, interiors, town_root, interiors_root, lights_grp)
	_build_palisade_market_and_town_civic(layout, mat_lib, interiors, town_root, interiors_root, lights_grp)
	_build_decal_stains_and_rain_ripples(layout, mat_lib, towers_root, town_root)

	KratorKitDoors.set_all_open(canopy_door_rig, 0.88, true)
	var c_doors: int = (canopy_door_rig.get("doors", []) as Array).size()
	var br_doors: int = 0
	if town_br_city != null and town_br_city.has_meta("door_rig"):
		br_doors = ((town_br_city.get_meta("door_rig") as Dictionary).get("doors", []) as Array).size()
	stats["doors_total"] = c_doors + br_doors


func step_architecture(dt: float, cam_pos: Vector3, sun_alt_rad: float, time_sec: float, lighting_off: bool = false) -> void:
	_step_working_lifts(dt)
	KratorKitDoors.tick(canopy_door_rig, dt)
	if town_br_city != null and cam_pos.y < 135.0:
		KratorMultikitCity.update_doors(town_br_city, dt)

	_light_tick_acc += dt
	if _light_tick_acc < 0.12:
		return
	_light_tick_acc = 0.0

	if town_br_city != null and cam_pos.y < 185.0:
		var br_mode: String = KratorKitLighting.MODE_OFF if lighting_off else KratorKitLighting.MODE_TRADITIONAL
		KratorMultikitCity.update_lighting(town_br_city, cam_pos, sun_alt_rad, br_mode, time_sec)

	var night_k: float = 0.0 if lighting_off else clampf((0.25 - sun_alt_rad) / 0.35, 0.0, 1.0)
	for ol: OmniLight3D in _indoor_lights:
		if not is_instance_valid(ol):
			continue
		var occ_k: float = float(ol.get_meta("occ_lit", 1.0))
		var day_indoor_k: float = maxf(0.28, night_k) if occ_k > 0.05 else 0.0
		var d: float = ol.global_position.distance_to(cam_pos)
		var vis: bool = (not lighting_off) and occ_k > 0.04 and d < 96.0
		ol.visible = vis
		if vis:
			var fade: float = 1.0 - clampf((d - 68.0) / 28.0, 0.0, 1.0)
			ol.light_energy = float(ol.get_meta("base_energy", 1.15)) * fade * occ_k * day_indoor_k

	for ll: OmniLight3D in _lantern_lights:
		if not is_instance_valid(ll):
			continue
		var d2: float = ll.global_position.distance_to(cam_pos)
		var vis2: bool = (night_k > 0.04) and d2 < 130.0
		ll.visible = vis2
		if vis2:
			var fade2: float = (1.0 - clampf((d2 - 88.0) / 42.0, 0.0, 1.0)) * night_k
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
	var rz: Vector3 = out_n.normalized() * 0.06
	_occ_win_records.append({"xf": Transform3D(Basis(rx, ry, rz), wpos), "room_id": room_id})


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
	for lf_r: Dictionary in lifts_runtime:
		var lx: float = float(lf_r["x"])
		var lz: float = float(lf_r["z"])
		if Vector2(world_pos.x - lx, world_pos.z - lz).length() < 12.0:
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
			if absf(cur_y - float((stops[best_si] as Dictionary)["y"])) < 1.35:
				target_si = (best_si + 1) % stops.size()
			lf_r["target_idx"] = target_si
			lf_r["state"] = "moving"
			lf_r["player_dispatch"] = true
			var st_lbl: String = str((stops[target_si] as Dictionary)["label"])
			return "%s -> %s" % [str(lf_r["name"]), st_lbl]

	var rigs: Array[Dictionary] = [canopy_door_rig]
	if town_br_city != null and town_br_city.has_meta("door_rig"):
		rigs.append(town_br_city.get_meta("door_rig") as Dictionary)
	for rg: Dictionary in rigs:
		var toggled: Dictionary = KratorKitDoors.toggle_nearest(rg, world_pos, 4.4)
		if not toggled.is_empty():
			return "Toggled door"
	return ""


func nearest_lift_for_pos(world_pos: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d: float = 1e18
	for lf_r: Dictionary in lifts_runtime:
		var d: float = Vector2(world_pos.x - float(lf_r["x"]), world_pos.z - float(lf_r["z"])).length()
		if d < best_d:
			best_d = d
			best = lf_r
	return best


func dispatch_lift_for_passenger(lift_id: int, target_stop_idx: int) -> void:
	if lift_id < 0 or lift_id >= lifts_runtime.size():
		return
	var lf_r: Dictionary = lifts_runtime[lift_id]
	var stops: Array = lf_r["stops"]
	var clamped_i: int = clampi(target_stop_idx, 0, stops.size() - 1)
	lf_r["target_idx"] = clamped_i
	lf_r["state"] = "moving"
	lf_r["player_dispatch"] = true


# ---------------------------------------------------------------------------
# 1. Four Cyclopean 30-Storey Ancient Rusted Steel-Frame & Concrete Ruin Towers
# ---------------------------------------------------------------------------
static func _bay_lo(b: int, half: float) -> float:
	return -(half + PLATE_LIP) if b < 0 else (8.0 if b > 0 else -8.0)


static func _bay_hi(b: int, half: float) -> float:
	return -8.0 if b < 0 else ((half + PLATE_LIP) if b > 0 else 8.0)


func _build_cyclopean_ruin_towers(layout: RefCounted, mat_lib: RefCounted, interiors: RefCounted, towers_root: Node3D) -> void:
	var grp := Node3D.new()
	grp.name = "CyclopeanRuinTowers"
	towers_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "RuinTowersStaticBody"
	grp.add_child(col_sb)

	var rust_a_st := SurfaceTool.new(); rust_a_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rust_d_st := SurfaceTool.new(); rust_d_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rust_w_st := SurfaceTool.new(); rust_w_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rebar_st := SurfaceTool.new();  rebar_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var slab_st := SurfaceTool.new();   slab_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var core_st := SurfaceTool.new();   core_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plinth_st := SurfaceTool.new(); plinth_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rust_sts: Array[SurfaceTool] = [rust_a_st, rust_d_st, rust_w_st]
	var towers_arr: Array = layout.get("towers")

	for tw_v: Variant in towers_arr:
		var tw: Dictionary = tw_v
		var tid: int = int(tw["id"])
		var tx: float = float(tw["x"])
		var tz: float = float(tw["z"])
		var thalf: float = float(tw["half"])
		var y0: float = float(tw["y0"]) - 3.0
		var y_ground: float = float(tw["y0"])
		var top_y: float = float(tw["top"])
		var floors_a: Array = tw["floors"]

		# A. 16 `3.2 x 3.2 m` Cyclopean Weathering-Steel Columns + Jagged Rooftop Stubs & Exposed Rebar!
		for ci: int in range(COL_LINES.size()):
			for cj: int in range(COL_LINES.size()):
				var cx: float = COL_LINES[ci]
				var cz: float = COL_LINES[cj]
				var over: float = _rr(2.4, 12.8) if _chance(0.58) else 0.45
				var col_h: float = (top_y - y0) + over
				var col_mid := Vector3(tx + cx, y0 + col_h * 0.5, tz + cz)
				var cst: SurfaceTool = rust_sts[(ci + cj + tid) % 3]
				MRTerrain._add_oriented_box_mesh(cst, col_mid, Vector3.UP, Vector3.RIGHT, col_h, 3.2, 3.2)
				MRTerrain._add_oriented_box_collider(col_sb, col_mid, Vector3.UP, Vector3.RIGHT, col_h, 3.2, 3.2)
				if over > 2.0:
					for rb: int in range(4):
						var ra := Vector3(tx + cx + _rr(-1.15, 1.15), top_y + over - 0.25, tz + cz + _rr(-1.15, 1.15))
						var rb_p := Vector3(tx + cx + _rr(-1.75, 1.75), top_y + over + _rr(1.4, 3.5), tz + cz + _rr(-1.75, 1.75))
						var rv: Vector3 = rb_p - ra
						var rl: float = rv.length()
						MRTerrain._add_oriented_box_mesh(rebar_st, (ra + rb_p) * 0.5, rv / maxf(0.1, rl), Vector3.RIGHT, rl, 0.13, 0.13)

		# B. 31 Board-Formed Concrete Floor Plates (`PLATE_LIP = 0.06 m`), Spandrel Girders, Core Walls & 30-Storey Switchback Stairs!
		for fl_v: Variant in floors_a:
			var fl: Dictionary = fl_v
			var fk: int = int(fl["k"])
			var fy: float = float(fl["y"])
			var fh: float = float(fl["H"])
			var yb_mid: float = fy - TOWER_SLAB * 0.5
			var miss_arr: Array = fl["missing"]

			for bi: int in [-1, 0, 1]:
				for bj: int in [-1, 0, 1]:
					if miss_arr.has("%d,%d" % [bi, bj]):
						continue
					if bi != 0 or bj != 0:
						var x_lo: float = _bay_lo(bi, thalf)
						var x_hi: float = _bay_hi(bi, thalf)
						var z_lo: float = _bay_lo(bj, thalf)
						var z_hi: float = _bay_hi(bj, thalf)
						var bw: float = x_hi - x_lo
						var bd: float = z_hi - z_lo
						var bmid := Vector3(tx + 0.5 * (x_lo + x_hi), yb_mid, tz + 0.5 * (z_lo + z_hi))
						MRTerrain._add_oriented_box_mesh(slab_st, bmid, Vector3.RIGHT, Vector3.BACK, bw, TOWER_SLAB, bd)
						MRTerrain._add_oriented_box_collider(col_sb, bmid, Vector3.RIGHT, Vector3.BACK, bw, TOWER_SLAB, bd)
						stats["tower_plates"] = int(stats["tower_plates"]) + 1
					elif fk < TOWER_N:
						# Core bay split around stairwell: west landing (`3.6 x 16`) + north & south strips (`12.4 x 3.8`)
						var wl_p := Vector3(tx - 6.2, yb_mid, tz)
						MRTerrain._add_oriented_box_mesh(slab_st, wl_p, Vector3.RIGHT, Vector3.BACK, 3.6, TOWER_SLAB, 16.0)
						MRTerrain._add_oriented_box_collider(col_sb, wl_p, Vector3.RIGHT, Vector3.BACK, 3.6, TOWER_SLAB, 16.0)
						for sg_ns: float in [-6.1, 6.1]:
							var ns_p := Vector3(tx + 1.8, yb_mid, tz + sg_ns)
							MRTerrain._add_oriented_box_mesh(slab_st, ns_p, Vector3.RIGHT, Vector3.BACK, 12.4, TOWER_SLAB, 3.8)
							MRTerrain._add_oriented_box_collider(col_sb, ns_p, Vector3.RIGHT, Vector3.BACK, 12.4, TOWER_SLAB, 3.8)
					else:
						# Roof (`k = 30`) west landing so the top stair flight lands cleanly onto the roof plate!
						var rw_p := Vector3(tx - 6.2, yb_mid, tz)
						MRTerrain._add_oriented_box_mesh(slab_st, rw_p, Vector3.RIGHT, Vector3.BACK, 3.6, TOWER_SLAB, 16.0)
						MRTerrain._add_oriented_box_collider(col_sb, rw_p, Vector3.RIGHT, Vector3.BACK, 3.6, TOWER_SLAB, 16.0)

			# Perimeter spandrel girders (`0.45 m` inside `T.half`) & interior `±8.0 m` girder lines
			var gst: SurfaceTool = rust_sts[tid % 3]
			for f_sp: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0], [1.0, 0.0]]:
				var fx_s: float = float(f_sp[0])
				var fz_s: float = float(f_sp[1])
				var sp_c := Vector3(tx + fx_s * (thalf - 0.45), fy - TOWER_SLAB - 0.15, tz + fz_s * (thalf - 0.45))
				var along := Vector3(1.0, 0.0, 0.0) if absf(fz_s) > 0.5 else Vector3(0.0, 0.0, 1.0)
				var norm := Vector3(fx_s, 0.0, fz_s)
				MRTerrain._add_oriented_box_mesh(gst, sp_c, along, norm, 47.8, 1.45, 0.70)
			for c_in: float in [-8.0, 8.0]:
				MRTerrain._add_oriented_box_mesh(rust_d_st, Vector3(tx + c_in, fy - TOWER_SLAB - 0.40, tz), Vector3.BACK, Vector3.RIGHT, 47.0, 0.80, 0.88)
				MRTerrain._add_oriented_box_mesh(rust_d_st, Vector3(tx, fy - TOWER_SLAB - 0.40, tz + c_in), Vector3.RIGHT, Vector3.BACK, 47.0, 0.80, 0.88)

			if fk < TOWER_N:
				# 3-sided concrete core shear walls (`N`, `S`, `E` — keeping `-X` west gallery corridor open!)
				var cw_y: float = fy + fh * 0.5
				for sg_cw: float in [-7.6, 7.6]:
					MRTerrain._add_oriented_box_mesh(core_st, Vector3(tx, cw_y, tz + sg_cw), Vector3.RIGHT, Vector3.BACK, 16.0, fh, 0.80)
					MRTerrain._add_oriented_box_collider(col_sb, Vector3(tx, cw_y, tz + sg_cw), Vector3.RIGHT, Vector3.BACK, 16.0, fh, 0.80)
				MRTerrain._add_oriented_box_mesh(core_st, Vector3(tx + 7.6, cw_y, tz), Vector3.BACK, Vector3.RIGHT, 14.4, fh, 0.80)
				MRTerrain._add_oriented_box_collider(col_sb, Vector3(tx + 7.6, cw_y, tz), Vector3.BACK, Vector3.RIGHT, 14.4, fh, 0.80)

				# Continuous 30-Storey Switchback Concrete Stairs (`2` flights of `12` treads + half-landing + smooth ramp colliders!)
				var rise: float = TOWER_FH * 0.5
				var run_l: float = 8.8
				var hyp_l: float = Vector2(run_l, rise).length()
				var rh: float = rise / float(STAIR_N)
				var tr_w: float = run_l / float(STAIR_N)
				for fl_cfg: Array in [[-2.6, 1.0, fy], [2.6, -1.0, fy + rise]]:
					var z_fl: float = tz + float(fl_cfg[0])
					var dir_x: float = float(fl_cfg[1])
					var y_a: float = float(fl_cfg[2])
					var x0_s: float = tx - dir_x * (run_l * 0.5)
					var p_bot := Vector3(x0_s, y_a, z_fl)
					var p_top := Vector3(x0_s + dir_x * run_l, y_a + rise, z_fl)
					var s_dir: Vector3 = (p_top - p_bot).normalized()
					# Sloped soffit slab + smooth kinematic ramp collider
					MRTerrain._add_oriented_box_mesh(core_st, (p_bot + p_top) * 0.5 - Vector3(0.0, 0.24, 0.0), s_dir, Vector3.BACK, hyp_l + 0.15, 0.36, 3.0)
					MRTerrain._add_oriented_box_collider(col_sb, (p_bot + p_top) * 0.5 - Vector3(0.0, 0.12, 0.0), s_dir, Vector3.BACK, hyp_l + 0.25, 0.26, 3.0)
					for st_i: int in range(STAIR_N):
						var sx_t: float = x0_s + dir_x * (float(st_i) + 0.5) * tr_w
						var sy_t: float = y_a + (float(st_i) + 0.5) * rh
						MRTerrain._add_oriented_box_mesh(slab_st, Vector3(sx_t, sy_t, z_fl), Vector3.RIGHT, Vector3.BACK, tr_w + 0.03, rh + 0.05, 3.0)
					# Rusted pipe handrail along inner stairwell edge
					var z_rail: float = z_fl + (1.42 if dir_x > 0.0 else -1.42)
					var r_a := Vector3(x0_s, y_a + 1.02, z_rail)
					var r_b := Vector3(x0_s + dir_x * run_l, y_a + rise + 1.02, z_rail)
					MRTerrain._add_oriented_box_mesh(rebar_st, (r_a + r_b) * 0.5, (r_b - r_a).normalized(), Vector3.BACK, hyp_l, 0.08, 0.08)
					MRTerrain._add_oriented_box_mesh(rebar_st, Vector3(x0_s + dir_x * 0.3, y_a + 0.52, z_rail), Vector3.UP, Vector3.RIGHT, 1.04, 0.07, 0.07)
					MRTerrain._add_oriented_box_mesh(rebar_st, Vector3(x0_s + dir_x * (run_l - 0.3), y_a + rise + 0.52, z_rail), Vector3.UP, Vector3.RIGHT, 1.04, 0.07, 0.07)

				# East switchback half-landing (`T.x + 6.0`, `F.y + rise`)
				var hl_p := Vector3(tx + 6.0, fy + rise - 0.25, tz)
				MRTerrain._add_oriented_box_mesh(slab_st, hl_p, Vector3.RIGHT, Vector3.BACK, 3.2, 0.50, 8.2)
				MRTerrain._add_oriented_box_collider(col_sb, hl_p, Vector3.RIGHT, Vector3.BACK, 3.2, 0.50, 8.2)
				MRTerrain._add_oriented_box_mesh(rebar_st, Vector3(tx + 4.45, fy + rise + 0.98, tz), Vector3.BACK, Vector3.RIGHT, 2.35, 0.08, 0.08)

		interiors.get("places").block(Vector3(tx + 1.8, y_ground, tz), 0.0, Vector3(12.4, top_y - y_ground, 8.4))          # (the stairs, all the way up)

		# C. 2-Storey Built-Up I-Beam X-Bracing across the middle bay of every face (with fallen gaps!)
		for f_br: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0], [1.0, 0.0]]:
			var bfx: float = float(f_br[0])
			var bfz: float = float(f_br[1])
			var f_norm := Vector3(bfx, 0.0, bfz)
			for k_br: int in range(0, TOWER_N, 2):
				if _chance(0.22):
					continue
				var ya_b: float = float((floors_a[k_br] as Dictionary)["y"])
				var yb_b: float = float((floors_a[mini(TOWER_N, k_br + 2)] as Dictionary)["y"]) - TOWER_SLAB
				var px_b: float = tx + bfx * (thalf - 0.42)
				var pz_b: float = tz + bfz * (thalf - 0.42)
				var ax_o: float = 0.0 if absf(bfx) > 0.5 else -8.0
				var az_o: float = 0.0 if absf(bfz) > 0.5 else -8.0
				_emit_ibeam_brace(rust_a_st, rust_w_st, Vector3(px_b + ax_o, ya_b, pz_b + az_o), Vector3(px_b - ax_o, yb_b, pz_b - az_o), f_norm, interiors.get("places"))
				if not _chance(0.24):
					_emit_ibeam_brace(rust_d_st, rust_a_st, Vector3(px_b - ax_o, ya_b, pz_b - az_o), Vector3(px_b + ax_o, yb_b, pz_b + az_o), f_norm, interiors.get("places"))

		# D. Unfinished 2-Storey Bare Steel Crown Frame & Fallen Rooftop Girders
		for lv_c: int in [1, 2]:
			var yy_c: float = top_y + float(lv_c) * TOWER_FH - 0.8
			for c_ln: float in COL_LINES:
				if _chance(0.72 if lv_c == 1 else 0.42):
					var gl1: float = 47.0 if _chance(0.5) else _rr(18.0, 34.0)
					MRTerrain._add_oriented_box_mesh(rust_a_st, Vector3(tx + c_ln, yy_c, tz), Vector3.BACK, Vector3.RIGHT, gl1, 0.82, 0.82)
					if _chance(0.6):
						var gl2: float = 47.0 if _chance(0.5) else _rr(18.0, 34.0)
						MRTerrain._add_oriented_box_mesh(rust_d_st, Vector3(tx, yy_c, tz + c_ln), Vector3.RIGHT, Vector3.BACK, gl2, 0.82, 0.82)
		for fg_i: int in range(3):
			var fg_a := Vector3(tx + _rr(-16.0, 16.0), top_y + 0.35, tz + _rr(-16.0, 16.0))
			var fg_b := fg_a + Vector3(_rr(-13.0, 13.0), _rr(2.2, 6.8), _rr(-13.0, 13.0))
			var fg_v: Vector3 = fg_b - fg_a
			var fg_l: float = fg_v.length()
			MRTerrain._add_oriented_box_mesh(rust_w_st if fg_i % 2 == 0 else rust_d_st, (fg_a + fg_b) * 0.5, fg_v / maxf(0.1, fg_l), Vector3.UP, fg_l, 0.72, 0.72)

		# E. 4-Face Ground Plinth Steps (`SETTLE_Y` -> `F0 = SETTLE_Y + 0.6 m`) + Walkable Ramp Colliders!
		for f_pl: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0], [1.0, 0.0]]:
			var pfx: float = float(f_pl[0])
			var pfz: float = float(f_pl[1])
			var f_out := Vector3(pfx, 0.0, pfz)
			var f_tan := Vector3(-pfz, 0.0, pfx)
			for st_p: int in range(3):
				var step_h: float = 0.60 - float(st_p) * 0.18
				var step_pos := Vector3(tx, y_ground - 0.1 + step_h * 0.5, tz) + f_out * (thalf + 0.95 + float(st_p) * 0.92)
				MRTerrain._add_oriented_box_mesh(plinth_st, step_pos, f_tan, f_out, 14.2, step_h + 0.2, 1.0)
			var pr_a := Vector3(tx, y_ground + 0.6, tz) + f_out * (thalf + 0.3)
			var pr_b := Vector3(tx, y_ground - 0.05, tz) + f_out * (thalf + 3.4)
			var pr_v: Vector3 = pr_b - pr_a
			MRTerrain._add_oriented_box_collider(col_sb, (pr_a + pr_b) * 0.5 - Vector3(0.0, 0.12, 0.0), pr_v.normalized(), f_tan, pr_v.length() + 0.4, 0.28, 14.2)

		stats["towers_built"] = int(stats["towers_built"]) + 1

	MRArch._commit_st(grp, "TowerRustSteel", rust_a_st, mat_lib.get_mat("rust_steel"), 1)
	MRArch._commit_st(grp, "TowerRustDark", rust_d_st, mat_lib.get_mat("rust_dark"), 1)
	MRArch._commit_st(grp, "TowerRustWarm", rust_w_st, mat_lib.get_mat("rust_warm"), 1)
	MRArch._commit_st(grp, "TowerExposedRebar", rebar_st, mat_lib.get_mat("rust_rebar"), 1, false)
	MRArch._commit_st(grp, "TowerConcreteSlabs", slab_st, mat_lib.get_mat("concrete_slab"), 3)
	MRArch._commit_st(grp, "TowerConcreteCores", core_st, mat_lib.get_mat("concrete_core"), 3)
	MRArch._commit_st(grp, "TowerGroundPlinths", plinth_st, mat_lib.get_mat("concrete_plinth"), 1)


static func _emit_ibeam_brace(web_st: SurfaceTool, flange_st: SurfaceTool, a: Vector3, b: Vector3, face_norm: Vector3, places: RefCounted) -> void:
	var dv: Vector3 = b - a
	var dl: float = dv.length()
	if dl < 0.2:
		return
	var dir: Vector3 = dv / dl
	var mid: Vector3 = (a + b) * 0.5
	MRTerrain._add_oriented_box_mesh(web_st, mid, dir, face_norm, dl, 0.34, 0.92)
	for off_f: float in [-0.42, 0.42]:
		MRTerrain._add_oriented_box_mesh(flange_st, mid + face_norm * off_f, dir, face_norm, dl, 1.02, 0.14)
	places.call("block", a + Vector3(dir.x, 0.0, dir.z).normalized() * 2.2, atan2(dir.x, dir.z), Vector3(1.0, 2.5, 4.4))          # (its foot: from there on it is over their heads)


# ---------------------------------------------------------------------------
# 2. Middle 19-Storey (`k = 6..24`) Hyperjungle Overgrowth (`58-overgrowth.js`)
# ---------------------------------------------------------------------------
static func _overgrowth_dens(k: int) -> float:
	if k >= 8 and k <= 22:
		return 1.0
	if k == 7 or k == 23:
		return 0.85
	if k == 6 or k == 24:
		return 0.65
	if k == 5:
		return 0.30
	if k == 25:
		return 0.26
	if k == 26:
		return 0.12
	return 0.0


func _build_tower_overgrowth(layout: RefCounted, mat_lib: RefCounted, towers_root: Node3D) -> void:
	var grp := Node3D.new()
	grp.name = "TowerHyperjungleOvergrowth"
	towers_root.add_child(grp)

	var liana_a_st := SurfaceTool.new(); liana_a_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var liana_b_st := SurfaceTool.new(); liana_b_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var moss_st := SurfaceTool.new();    moss_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fern_st := SurfaceTool.new();    fern_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sapling_st := SurfaceTool.new(); sapling_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var towers_arr: Array = layout.get("towers")
	var lifts_arr: Array = layout.get("lifts")

	for tw_v: Variant in towers_arr:
		var tw: Dictionary = tw_v
		var tx: float = float(tw["x"])
		var tz: float = float(tw["z"])
		var thalf: float = float(tw["half"])
		var lf_d: Dictionary = lifts_arr[int(tw["lift_id"])]
		var lf_ox: float = float(lf_d["ox"])
		var lf_z: float = float(lf_d["z"])
		var floors_a: Array = tw["floors"]

		for fl_v: Variant in floors_a:
			var fl: Dictionary = fl_v
			var fk: int = int(fl["k"])
			var dens: float = 0.38 if fk == TOWER_N else _overgrowth_dens(fk)
			if dens <= 0.01:
				continue
			var fy: float = float(fl["y"])

			# A. Hanging Liana Curtains & Mossy Slab Lips on wild middle storeys (`fk = 7..24` — strictly clear of inhabited dwellings & lift shafts!)
			if fk >= 7 and fk <= 24:
				var y_floor6: float = float((floors_a[6] as Dictionary)["y"])
				var max_drop: float = maxf(2.2, fy - y_floor6 - 0.85)
				for fc: Array in [[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]]:
					var fcx: float = float(fc[0])
					var fcz: float = float(fc[1])
					var f_out := Vector3(fcx, 0.0, fcz)
					var f_tan := Vector3(-fcz, 0.0, fcx)
					var edge_c := Vector3(tx + fcx * thalf, fy, tz + fcz * thalf)

					var n_lips: int = int(roundf(dens * _rr(5.0, 9.0)))
					for m_i: int in range(n_lips):
						var t_off: float = _rr(-22.5, 22.5)
						var p_lip: Vector3 = edge_c + f_tan * t_off
						if absf(fcx - lf_ox) < 0.1 and absf(fcz) < 0.1 and absf(p_lip.z - lf_z) < 5.8:
							continue
						var lw: float = _rr(2.2, 5.6)
						var ld: float = _rr(0.9, 1.6)
						MRTerrain._add_oriented_box_mesh(moss_st, p_lip + f_out * 0.18 + Vector3(0.0, 0.06, 0.0), f_tan, f_out, lw, 0.12, ld)

					var n_curt: int = int(roundf(dens * _rr(5.0, 8.0)))
					for q_i: int in range(n_curt):
						var t_c: float = _rr(-21.8, 21.8)
						var p_c: Vector3 = edge_c + f_tan * t_c
						if absf(fcx - lf_ox) < 0.1 and absf(fcz) < 0.1 and absf(p_c.z - lf_z) < 5.8:
							continue
						var drop_l: float = minf(max_drop, _rr(3.8, 13.5) * (0.55 + 0.45 * dens))
						var cw: float = _rr(1.2, 2.8)
						var lst: SurfaceTool = liana_a_st if ((q_i + fk) % 2 == 0) else liana_b_st
						_emit_liana_curtain(lst, p_c + f_out * (0.52 + _rr(0.0, 0.16)), f_tan, f_out, cw, drop_l)

			# B. Wild Plate Ferns, Shrubs & Leaning Rim Saplings (`k = 6..24` & `k = 30`, keeping core/stairs clear!)
			if str(fl["kind"]) != "inhabited":
				var n_pl: int = int(roundf(dens * _rr(18.0, 28.0)))
				for pi_f: int in range(n_pl):
					var lx: float = _rr(-22.2, 22.2)
					var lz: float = _rr(-22.2, 22.2)
					if absf(lx) < 10.5 and absf(lz) < 10.5:
						continue
					if lx < -7.0 and absf(lz) < 3.4:
						continue
					if fk == TOWER_N and (fl["missing"] as Array).has("%d,%d" % [int(roundf(lx / 16.0)), int(roundf(lz / 16.0))]):
						continue
					var p_fl := Vector3(tx + lx, fy, tz + lz)
					var fr: float = _rr(0.9, 2.1)
					for fr_i: int in range(5):
						var fa: float = float(fr_i) / 5.0 * TAU + _rr(-0.25, 0.25)
						var fdir := Vector3(cos(fa), 0.42, sin(fa)).normalized()
						var ftan := Vector3(-sin(fa), 0.0, cos(fa))
						var p0_f: Vector3 = p_fl + Vector3(0.0, 0.12, 0.0) - ftan * (fr * 0.28)
						var p1_f: Vector3 = p_fl + Vector3(0.0, 0.12, 0.0) + ftan * (fr * 0.28)
						var p2_f: Vector3 = p_fl + fdir * (fr * 1.45) + ftan * (fr * 0.18)
						var p3_f: Vector3 = p_fl + fdir * (fr * 1.45) - ftan * (fr * 0.18)
						MRTerrain._emit_quad_outward(fern_st, p0_f, Vector3.UP, Vector2(0, 1), p1_f, Vector3.UP, Vector2(1, 1), p2_f, Vector3.UP, Vector2(1, 0), p3_f, Vector3.UP, Vector2(0, 0))
						MRTerrain._emit_quad_outward(fern_st, p0_f, Vector3.DOWN, Vector2(0, 1), p3_f, Vector3.DOWN, Vector2(0, 0), p2_f, Vector3.DOWN, Vector2(1, 0), p1_f, Vector3.DOWN, Vector2(1, 1))
					if pi_f % 6 == 0 and fk < TOWER_N:
						var sh: float = _rr(1.8, 2.9)
						var lean := Vector3(_rr(-0.5, 0.5), sh, _rr(-0.5, 0.5))
						MRTerrain._add_oriented_box_mesh(sapling_st, p_fl + lean * 0.5, lean.normalized(), Vector3.RIGHT, lean.length(), 0.22, 0.22)
						MRTerrain._add_oriented_box_mesh(moss_st, p_fl + lean + Vector3(0.0, 0.35, 0.0), Vector3.RIGHT, Vector3.BACK, 2.1, 0.95, 2.1)

		# C. Climbing Column Creepers outside slab edge (`thalf + 0.58 m`) along wild storeys (`F7..F23`, clearing lift faces!)
		for ci_c: int in [0, 3]:
			var out_cx := Vector3(-1.0 if ci_c == 0 else 1.0, 0.0, 0.0)
			if absf(out_cx.x - lf_ox) < 0.1:
				continue
			for cj_c: int in range(4):
				var cz_c: float = COL_LINES[cj_c]
				var ya_c: float = float((floors_a[7] as Dictionary)["y"])
				var yb_c: float = float((floors_a[23] as Dictionary)["y"])
				_emit_liana_curtain(liana_a_st, Vector3(tx, yb_c, tz + cz_c) + out_cx * (thalf + 0.58), Vector3.BACK, out_cx, 1.35, yb_c - ya_c)

	MRArch._commit_st(grp, "OvergrowthLianasA", liana_a_st, mat_lib.get_mat("tower_liana"), 1, false)
	MRArch._commit_st(grp, "OvergrowthLianasB", liana_b_st, mat_lib.get_mat("tower_liana_alt"), 1, false)
	MRArch._commit_st(grp, "OvergrowthMossCushions", moss_st, mat_lib.get_mat("moss_cushion"), 1)
	MRArch._commit_st(grp, "OvergrowthWildFerns", fern_st, mat_lib.get_mat("foliage_understory"), 1, false)
	MRArch._commit_st(grp, "OvergrowthSaplingStems", sapling_st, mat_lib.get_mat("bark_mahogany"), 1)


static func _emit_liana_curtain(st: SurfaceTool, top_mid: Vector3, tan_v: Vector3, out_v: Vector3, w: float, drop_len: float) -> void:
	var n_seg: int = 3
	var prev_y: float = top_mid.y
	var prev_out: float = 0.0
	var prev_hw: float = w * 0.5
	var out_uv2 := Vector2(out_v.x, out_v.z)
	for i: int in range(1, n_seg + 1):
		var t: float = float(i) / float(n_seg)
		var ny: float = top_mid.y - drop_len * t
		var nout: float = (0.14 + 0.20 * sin(t * PI * 0.82)) * minf(1.0, drop_len / 8.0)
		var nhw: float = w * 0.5 * lerpf(1.0, 0.42, t)
		var a0: Vector3 = Vector3(top_mid.x, prev_y, top_mid.z) - tan_v * prev_hw + out_v * prev_out
		var a1: Vector3 = Vector3(top_mid.x, prev_y, top_mid.z) + tan_v * prev_hw + out_v * prev_out
		var b1: Vector3 = Vector3(top_mid.x, ny, top_mid.z) + tan_v * nhw + out_v * nout
		var b0: Vector3 = Vector3(top_mid.x, ny, top_mid.z) - tan_v * nhw + out_v * nout
		var v0: float = float(i - 1) / float(n_seg)
		var v1: float = t
		MRTerrain._emit_quad_outward(st, a0, out_v, Vector2(0.0, v0), a1, out_v, Vector2(1.0, v0), b1, out_v, Vector2(1.0, v1), b0, out_v, Vector2(0.0, v1), out_uv2, out_uv2, out_uv2, out_uv2)
		MRTerrain._emit_quad_outward(st, a0, -out_v, Vector2(0.0, v0), b0, -out_v, Vector2(0.0, v1), b1, -out_v, Vector2(1.0, v1), a1, -out_v, Vector2(1.0, v0), out_uv2, out_uv2, out_uv2, out_uv2)
		prev_y = ny
		prev_out = nout
		prev_hw = nhw


# ---------------------------------------------------------------------------
# 3. In-Tower Timber Infill Dwellings, Forges, Stores & Gallery Dressing
# ---------------------------------------------------------------------------
func _build_tower_infill_dwellings(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	towers_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var grp := Node3D.new()
	grp.name = "TowerInfillDwellings"
	towers_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "TowerDwellingsBody"
	grp.add_child(col_sb)

	var plaques_grp := Node3D.new()
	plaques_grp.name = "TowerTlaaiPlaques"
	grp.add_child(plaques_grp)

	var wall_cane_st := SurfaceTool.new(); wall_cane_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall_dark_st := SurfaceTool.new(); wall_dark_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var timber_st := SurfaceTool.new();    timber_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plank_st := SurfaceTool.new();     plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thatch_st := SurfaceTool.new();    thatch_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shingle_st := SurfaceTool.new();   shingle_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crimson_st := SurfaceTool.new();   crimson_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gilt_st := SurfaceTool.new();      gilt_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var aw_warm_st := SurfaceTool.new();   aw_warm_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var aw_jade_st := SurfaceTool.new();   aw_jade_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win_warm_st := SurfaceTool.new();  win_warm_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win_cool_st := SurfaceTool.new();  win_cool_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lan_warm_st := SurfaceTool.new();  lan_warm_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lan_cool_st := SurfaceTool.new();  lan_cool_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var banner_sts: Dictionary = {}

	# A. Dwellings, Storehouses, Scrap Workshops, Common Pavilions & Shrines on `floors 0..5` & `25..29`
	var slots_arr: Array = layout.get("tower_slots")
	for idx_s: int in range(slots_arr.size()):
		var sl: Dictionary = slots_arr[idx_s]
		var sx: float = float(sl["x"])
		var sy: float = float(sl["y"])
		var sz: float = float(sl["z"])
		var ox: float = float(sl["ox"])
		var oz: float = float(sl["oz"])
		var fwd := Vector3(ox, 0.0, oz).normalized()
		var right := Vector3(-fwd.z, 0.0, fwd.x)
		var dep: float = float(sl["w"]) if absf(ox) > 0.5 else float(sl["d"])
		var wid: float = float(sl["d"]) if absf(ox) > 0.5 else float(sl["w"])
		var bw: float = maxf(3.8, wid - 0.6)
		var bd: float = clampf(dep - 1.2, 4.4, 8.2)
		var open_sky: bool = bool(sl["open_above"])
		var hh: float = 3.35 if open_sky else float(sl["H"])
		var skind: String = str(sl["kind"])
		var tribe_s: String = str(sl["tribe"])
		var wst: SurfaceTool = wall_dark_st if (skind == "store" or idx_s % 4 == 1) else wall_cane_st
		var cpos := Vector3(sx, sy, sz)

		if skind in ["home", "store"]:
			var dw: float = 1.95 if skind == "store" else 1.15
			var dh: float = 2.35
			var side_w: float = maxf(0.45, (bw - dw) * 0.5)
			# Enclosed solid box walls (`0.22 m` thick -> double-sided with zero wall transparency!)
			# Back wall + 2 Side walls + Split Front wall + Lintel + Ceiling soffit
			var back_c: Vector3 = cpos - fwd * (bd * 0.5 - 0.11) + Vector3(0.0, hh * 0.5, 0.0)
			MRTerrain._add_oriented_box_mesh(wst, back_c, right, -fwd, bw, hh, 0.22)
			MRTerrain._add_oriented_box_collider(col_sb, back_c, right, -fwd, bw, hh, 0.22)
			for sg_lr: float in [-1.0, 1.0]:
				var side_c: Vector3 = cpos + right * (sg_lr * (bw * 0.5 - 0.11)) + Vector3(0.0, hh * 0.5, 0.0)
				MRTerrain._add_oriented_box_mesh(wst, side_c, fwd, right * sg_lr, bd, hh, 0.22)
				MRTerrain._add_oriented_box_collider(col_sb, side_c, fwd, right * sg_lr, bd, hh, 0.22)
				if skind == "home":
					_emit_framed_window(win_warm_st, timber_st, cpos + right * (sg_lr * (bw * 0.5 + 0.02)) + Vector3(0.0, 1.78, 0.0), fwd * sg_lr, right * sg_lr, 0.92, 0.88, str(sl["id"]), skind)
			for sg_f: float in [-1.0, 1.0]:
				var fr_c: Vector3 = cpos + fwd * (bd * 0.5 - 0.11) + right * (sg_f * (dw * 0.5 + side_w * 0.5)) + Vector3(0.0, hh * 0.5, 0.0)
				MRTerrain._add_oriented_box_mesh(wst, fr_c, right, fwd, side_w, hh, 0.22)
				MRTerrain._add_oriented_box_collider(col_sb, fr_c, right, fwd, side_w, hh, 0.22)
				if side_w > 1.35:
					_emit_framed_window(win_warm_st, timber_st, cpos + fwd * (bd * 0.5 + 0.02) + right * (sg_f * (dw * 0.5 + side_w * 0.52)) + Vector3(0.0, 1.82, 0.0), right, fwd, 0.86, 0.86, str(sl["id"]), skind)
			MRTerrain._add_oriented_box_mesh(wst, cpos + fwd * (bd * 0.5 - 0.11) + Vector3(0.0, dh + (hh - dh) * 0.5, 0.0), right, fwd, dw + 0.08, hh - dh, 0.22)
			# Corner timber posts & top plate
			for cx_p: float in [-1.0, 1.0]:
				for cz_p: float in [-1.0, 1.0]:
					MRTerrain._add_oriented_box_mesh(timber_st, cpos + right * (cx_p * (bw * 0.5 - 0.06)) + fwd * (cz_p * (bd * 0.5 - 0.06)) + Vector3(0.0, hh * 0.5, 0.0), Vector3.UP, right, hh, 0.24, 0.24)
			MRTerrain._add_oriented_box_mesh(plank_st, cpos + Vector3(0.0, hh - 0.08, 0.0), right, fwd, bw, 0.14, bd)
			# Swinging door (`KratorKitDoors`)
			var door_xf := Transform3D(Basis(right, Vector3.UP, fwd), cpos + fwd * (bd * 0.5 - 0.08))
			interiors.get("places").block(door_xf.origin, atan2(fwd.x, fwd.z), Vector3(dw, dh, 2.4))         # (its leaves swing here)
			KratorKitDoors.add_building_doors(canopy_door_rig, {
				"id": str(sl["id"]),
				"kit_id": "beast-riders",
				"piece_key": "tower_" + skind,
				"building_name": "Girder Tower " + skind.capitalize(),
				"transform": door_xf,
				"lighting": {"portals": [{"id": "d_" + str(sl["id"]), "pos": [0.0, 0.0, 0.0], "yaw": 0.0, "w": dw, "h": dh, "t": 0.08, "doorKind": "swing", "pair": skind == "store", "kind": "door"}]},
			}, true)
			# Pent thatch eave or `Tł'aai` storehouse plaque
			if not open_sky:
				var eave_dir: Vector3 = (fwd * 1.05 - Vector3(0.0, 0.52, 0.0)).normalized()
				MRTerrain._add_oriented_box_mesh(thatch_st, cpos + fwd * (bd * 0.5 + 0.52) + Vector3(0.0, 3.02, 0.0), eave_dir, right, 1.22, 0.12, bw + 0.25)
			if skind == "store" or idx_s % 5 == 0:
				_spawn_plaque(plaques_grp, mat_lib, cpos + fwd * (bd * 0.5 + 0.08) + Vector3(0.0, 2.68, 0.0), right, fwd, "Gördar " + str(int(sl["k"]) + 1), tribe_s, Vector3(1.45, 0.42, 0.08))

		elif skind == "workshop":
			# Open-front Scrap-Smithy / Weaver Workshop with Striped Cloth Awning!
			MRTerrain._add_oriented_box_mesh(wst, cpos - fwd * (bd * 0.5 - 0.11) + Vector3(0.0, hh * 0.5, 0.0), right, -fwd, bw, hh, 0.22)
			MRTerrain._add_oriented_box_collider(col_sb, cpos - fwd * (bd * 0.5 - 0.11) + Vector3(0.0, hh * 0.5, 0.0), right, -fwd, bw, hh, 0.22)
			for sg_w: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(wst, cpos + right * (sg_w * (bw * 0.5 - 0.11)) + Vector3(0.0, hh * 0.5, 0.0), fwd, right * sg_w, bd, hh, 0.22)
				MRTerrain._add_oriented_box_collider(col_sb, cpos + right * (sg_w * (bw * 0.5 - 0.11)) + Vector3(0.0, hh * 0.5, 0.0), fwd, right * sg_w, bd, hh, 0.22)
				MRTerrain._add_oriented_box_mesh(timber_st, cpos + fwd * (bd * 0.5 - 0.10) + right * (sg_w * (bw * 0.5 - 0.12)) + Vector3(0.0, hh * 0.5, 0.0), Vector3.UP, right, hh, 0.24, 0.24)
			MRTerrain._add_oriented_box_mesh(timber_st, cpos + fwd * (bd * 0.5 - 0.10) + Vector3(0.0, hh - 0.14, 0.0), right, fwd, bw, 0.24, 0.24)
			var aw_st: SurfaceTool = aw_warm_st if idx_s % 2 == 0 else aw_jade_st
			var aw_dir: Vector3 = (fwd * 1.25 - Vector3(0.0, 0.58, 0.0)).normalized()
			MRTerrain._add_oriented_box_mesh(aw_st, cpos + fwd * (bd * 0.5 + 0.56) + Vector3(0.0, 3.05, 0.0), aw_dir, right, 1.40, 0.08, bw - 0.15)

		elif skind == "common":
			# Carved-Post Common Hearth Pavilion
			for px_c: float in [-1.0, 1.0]:
				for pz_c: float in [-1.0, 0.0, 1.0]:
					var pp: Vector3 = cpos + right * (px_c * (bw * 0.5 - 0.16)) + fwd * (pz_c * (bd * 0.5 - 0.16))
					MRTerrain._add_oriented_box_mesh(crimson_st, pp + Vector3(0.0, hh * 0.5, 0.0), Vector3.UP, right, hh, 0.28, 0.28)
					MRTerrain._add_oriented_box_mesh(gilt_st, pp + Vector3(0.0, hh - 0.16, 0.0), Vector3.UP, right, 0.22, 0.42, 0.42)
			var rail_yaw: float = atan2(fwd.x, fwd.z)
			MRTerrain._add_oriented_box_mesh(wst, cpos - fwd * (bd * 0.5 - 0.10) + Vector3(0.0, 0.52, 0.0), right, fwd, bw, 1.04, 0.16)
			interiors.get("places").block(cpos - fwd * (bd * 0.5 - 0.10), rail_yaw, Vector3(bw, 1.04, 0.3))
			for sg_rl: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(wst, cpos + right * (sg_rl * (bw * 0.5 - 0.10)) + Vector3(0.0, 0.52, 0.0), fwd, right, bd - 0.3, 1.04, 0.16)
				interiors.get("places").block(cpos + right * (sg_rl * (bw * 0.5 - 0.10)), rail_yaw, Vector3(0.3, 1.04, bd))         # (the posts too)

		else: # shrine — miniature two-tier Tajug sanctuary with cool glow-fungus light!
			var sw_s: float = minf(bw, 4.8)
			MRTerrain._add_oriented_box_mesh(plank_st, cpos + Vector3(0.0, 0.15, 0.0), right, fwd, sw_s, 0.30, sw_s)
			interiors.get("places").block(cpos, atan2(fwd.x, fwd.z), Vector3(sw_s, 2.4, sw_s))
			for cx_s: float in [-1.0, 1.0]:
				for cz_s: float in [-1.0, 1.0]:
					MRTerrain._add_oriented_box_mesh(crimson_st, cpos + right * (cx_s * (sw_s * 0.5 - 0.3)) + fwd * (cz_s * (sw_s * 0.5 - 0.3)) + Vector3(0.0, 1.35, 0.0), Vector3.UP, right, 2.1, 0.24, 0.24)
			MRTerrain._add_oriented_box_mesh(wall_dark_st, cpos - fwd * 0.25 + Vector3(0.0, 1.25, 0.0), right, fwd, 2.0, 1.9, 2.0)
			_emit_framed_window(win_cool_st, gilt_st, cpos + fwd * 0.78 + Vector3(0.0, 1.45, 0.0), right, fwd, 0.78, 0.92, str(sl["id"]), skind)
			_emit_pyramid_roof(shingle_st, plank_st, cpos + Vector3(0.0, 2.35, 0.0), right, fwd, sw_s + 0.8, 0.85)
			_emit_pyramid_roof(shingle_st, plank_st, cpos + Vector3(0.0, 3.05, 0.0), right, fwd, sw_s * 0.62, 1.35 if open_sky else 0.78)
			MRTerrain._add_oriented_box_mesh(lan_cool_st, cpos + fwd * (sw_s * 0.5 - 0.2) + right * 1.2 + Vector3(0.0, 1.45, 0.0), Vector3.UP, right, 0.34, 0.24, 0.24)

		# Two-tier Javanese *joglo* thatch roof + beast-head finials where the concrete roof bay above is missing (`open_above`)!
		if open_sky and skind != "shrine":
			_emit_pyramid_roof(thatch_st, plank_st, cpos + Vector3(0.0, hh, 0.0), right, fwd, maxf(bw, bd) + 1.1, 1.35)
			_emit_pyramid_roof(thatch_st, plank_st, cpos + Vector3(0.0, hh + 1.15, 0.0), right, fwd, maxf(bw, bd) * 0.62, 2.45)
			MRTerrain._add_oriented_box_mesh(gilt_st, cpos + Vector3(0.0, hh + 3.85, 0.0), Vector3.UP, right, 0.75, 0.20, 0.20)

		if idx_s % 3 == 0:
			var lpos: Vector3 = cpos + fwd * (bd * 0.5 + 0.22) + right * 1.05 + Vector3(0.0, 2.35, 0.0)
			MRTerrain._add_oriented_box_mesh(lan_warm_st if skind != "shrine" else lan_cool_st, lpos, Vector3.UP, right, 0.30, 0.22, 0.22)
			if idx_s % 6 == 0:
				_spawn_indoor_omni(lights_grp, cpos + Vector3(0.0, 2.35, 0.0), false, 1.18, 15.0, str(sl["id"]), skind)

		interiors.call("furnish_tower_slot", sl, interiors_root)
		stats["tower_dwellings"] = int(stats["tower_dwellings"]) + 1

	# B. Perimeter Gallery Handrails + Rail Colliders + Hanging Clan Banners on Inhabited Storeys (`k = 1..5` & `25..28`)
	var towers_arr: Array = layout.get("towers")
	var lifts_arr: Array = layout.get("lifts")
	for tw_v: Variant in towers_arr:
		var tw: Dictionary = tw_v
		var tx: float = float(tw["x"])
		var tz: float = float(tw["z"])
		var thalf: float = float(tw["half"])
		var tribe_t: String = str(tw["tribe"])
		var bkey: String = "banner_" + tribe_t
		if not banner_sts.has(bkey):
			var bst := SurfaceTool.new(); bst.begin(Mesh.PRIMITIVE_TRIANGLES)
			banner_sts[bkey] = bst
		var b_st: SurfaceTool = banner_sts[bkey]
		var lf_t: Dictionary = lifts_arr[int(tw["lift_id"])]

		for fl_v: Variant in tw["floors"]:
			var fl: Dictionary = fl_v
			var fk: int = int(fl["k"])
			if str(fl["kind"]) != "inhabited" or fk == 0 or fk == 29:
				continue
			var fy: float = float(fl["y"])
			for fc: Array in [[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]]:
				var fcx: float = float(fc[0])
				var fcz: float = float(fc[1])
				var f_out := Vector3(fcx, 0.0, fcz)
				var f_tan := Vector3(-fcz, 0.0, fcx)
				var edge_c := Vector3(tx + fcx * (thalf - 0.85), fy, tz + fcz * (thalf - 0.85))
				for span_ab: Array in [[-20.8, -9.6], [-6.4, 6.4], [9.6, 20.8]]:
					var sa: float = float(span_ab[0])
					var sb_v: float = float(span_ab[1])
					var p_mid: Vector3 = edge_c + f_tan * (0.5 * (sa + sb_v))
					if absf(fcx - float(lf_t["ox"])) < 0.1 and absf(fcz) < 0.1 and absf(p_mid.z - float(lf_t["z"])) < 7.2:
						continue
					var slen: float = sb_v - sa
					MRTerrain._add_oriented_box_mesh(timber_st, p_mid + Vector3(0.0, 1.02, 0.0), f_tan, f_out, slen, 0.10, 0.12)
					MRTerrain._add_oriented_box_mesh(timber_st, p_mid + Vector3(0.0, 0.54, 0.0), f_tan, f_out, slen, 0.08, 0.08)
					MRTerrain._add_oriented_box_collider(col_sb, p_mid + Vector3(0.0, 0.55, 0.0), f_tan, f_out, slen, 1.10, 0.18)
					var n_p: int = maxi(2, int(roundf(slen / 2.6)))
					for pi_r: int in range(n_p + 1):
						var u_r: float = float(pi_r) / float(n_p)
						MRTerrain._add_oriented_box_mesh(timber_st, edge_c + f_tan * lerpf(sa, sb_v, u_r) + Vector3(0.0, 0.55, 0.0), Vector3.UP, f_out, 1.12, 0.14, 0.14)
					if (fk >= 25 and _chance(0.45)) or _chance(0.18):
						var bh_l: float = _rr(2.2, 3.4)
						var bp_c: Vector3 = p_mid + f_out * 0.96 - Vector3(0.0, bh_l * 0.5 + 0.1, 0.0)
						MRTerrain._add_oriented_box_mesh(b_st, bp_c, Vector3.UP, f_out, bh_l, 0.05, 1.35)

	MRArch._commit_st(grp, "DwellingCaneWalls", wall_cane_st, mat_lib.get_mat("wall_cane"), 3)
	MRArch._commit_st(grp, "DwellingDarkWalls", wall_dark_st, mat_lib.get_mat("wall_dark"), 3)
	MRArch._commit_st(grp, "DwellingTimbers", timber_st, mat_lib.get_mat("timber"), 3)
	MRArch._commit_st(grp, "DwellingPlanks", plank_st, mat_lib.get_mat("plank"), 3)
	MRArch._commit_st(grp, "DwellingThatchRoofs", thatch_st, mat_lib.get_mat("thatch_warm"), 1, true, true)
	MRArch._commit_st(grp, "DwellingShingleRoofs", shingle_st, mat_lib.get_mat("shingle_mahogany"), 1, true, true)
	MRArch._commit_st(grp, "DwellingCrimsonPosts", crimson_st, mat_lib.get_mat("lacquer_crimson"), 3)
	MRArch._commit_st(grp, "DwellingGiltTrim", gilt_st, mat_lib.get_mat("gilt_bronze"), 3)
	MRArch._commit_st(grp, "DwellingAwningsWarm", aw_warm_st, mat_lib.get_mat("awning_striped_warm"), 1, false)
	MRArch._commit_st(grp, "DwellingAwningsJade", aw_jade_st, mat_lib.get_mat("awning_striped_jade"), 1, false)
	MRArch._commit_st(grp, "DwellingWindowsWarm", win_warm_st, mat_lib.get_mat("window_warm"), 1, false)
	MRArch._commit_st(grp, "DwellingWindowsCool", win_cool_st, mat_lib.get_mat("window_cool"), 1, false)
	_commit_occupancy_windows(grp, "GirderOccupancyWindows", mat_lib.get_mat("window_occupancy"))
	MRArch._commit_st(grp, "DwellingLanternsWarm", lan_warm_st, mat_lib.get_mat("lantern_warm"), 1, false)
	MRArch._commit_st(grp, "DwellingLanternsCool", lan_cool_st, mat_lib.get_mat("lantern_cool"), 1, false)
	for bk_v: Variant in banner_sts.keys():
		var bk: String = str(bk_v)
		MRArch._commit_st(grp, "TowerBanners_" + bk, banner_sts[bk] as SurfaceTool, mat_lib.get_mat(bk), 1, false)


func _emit_framed_window(win_st: SurfaceTool, frame_st: SurfaceTool, pos: Vector3, right_v: Vector3, out_v: Vector3, w: float, h: float, room_id: String = "", room_kind: String = "home") -> void:
	if room_id != "":
		_record_occupancy_window(room_id, room_kind, pos, right_v, out_v, w, h)
	else:
		MRTerrain._add_oriented_box_mesh(win_st, pos, right_v, out_v, w, h, 0.06)
	for sg_j: float in [-1.0, 1.0]:
		MRTerrain._add_oriented_box_mesh(frame_st, pos + right_v * (sg_j * (w * 0.5 + 0.05)), Vector3.UP, out_v, h + 0.14, 0.10, 0.12)
	MRTerrain._add_oriented_box_mesh(frame_st, pos + Vector3(0.0, h * 0.5 + 0.05, 0.0), right_v, out_v, w + 0.22, 0.10, 0.14)
	MRTerrain._add_oriented_box_mesh(frame_st, pos - Vector3(0.0, h * 0.5 + 0.05, 0.0) + out_v * 0.03, right_v, out_v, w + 0.28, 0.10, 0.18)
	MRTerrain._add_oriented_box_mesh(frame_st, pos + out_v * 0.02, Vector3.UP, out_v, h, 0.05, 0.08)


static func _emit_pyramid_roof(roof_st: SurfaceTool, soffit_st: SurfaceTool, base_c: Vector3, right_v: Vector3, fwd_v: Vector3, span: float, rise: float) -> void:
	var hs: float = span * 0.5
	var apex: Vector3 = base_c + Vector3(0.0, rise, 0.0)
	var q_fl: Vector3 = base_c + fwd_v * hs - right_v * hs
	var q_fr: Vector3 = base_c + fwd_v * hs + right_v * hs
	var q_bl: Vector3 = base_c - fwd_v * hs - right_v * hs
	var q_br: Vector3 = base_c - fwd_v * hs + right_v * hs
	MRTerrain._emit_tri_outward(roof_st, q_fl, (fwd_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(0, 1), q_fr, (fwd_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(1, 1), apex, Vector3.UP, Vector2(0.5, 0), fwd_v + Vector3.UP)
	MRTerrain._emit_tri_outward(roof_st, q_br, (-fwd_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(0, 1), q_bl, (-fwd_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(1, 1), apex, Vector3.UP, Vector2(0.5, 0), -fwd_v + Vector3.UP)
	MRTerrain._emit_tri_outward(roof_st, q_bl, (-right_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(0, 1), q_fl, (-right_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(1, 1), apex, Vector3.UP, Vector2(0.5, 0), -right_v + Vector3.UP)
	MRTerrain._emit_tri_outward(roof_st, q_fr, (right_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(0, 1), q_br, (right_v * rise + Vector3(0, hs, 0)).normalized(), Vector2(1, 1), apex, Vector3.UP, Vector2(0.5, 0), right_v + Vector3.UP)
	MRTerrain._add_oriented_box_mesh(soffit_st, base_c + Vector3(0.0, 0.04, 0.0), right_v, fwd_v, span - 0.16, 0.06, span - 0.16)


static func _spawn_plaque(parent: Node3D, mat_lib: RefCounted, pos: Vector3, right_v: Vector3, out_v: Vector3, tlaai_s: String, tribe_s: String, sz: Vector3) -> void:
	var plq := MeshInstance3D.new()
	plq.mesh = MRMaterials.make_chamfered_box_mesh(sz, 0.022)
	plq.transform = Transform3D(Basis(right_v, Vector3.UP, out_v), pos)
	plq.material_override = mat_lib.call("get_tlaai_plaque_mat", tlaai_s, tribe_s)
	parent.add_child(plq)


# ---------------------------------------------------------------------------
# 4. Cantilevered Sky-Roost Decks (`4`), Rope Bridges (`4`) & Working Capstan Lifts (`4`)
# ---------------------------------------------------------------------------
func _build_sky_roost_decks_bridges_and_lifts(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	towers_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var grp := Node3D.new()
	grp.name = "SkyRoostDecksBridgesAndLifts"
	towers_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "SkyRoostAndBridgesBody"
	grp.add_child(col_sb)

	var plank_st := SurfaceTool.new();   plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var timber_st := SurfaceTool.new();  timber_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shingle_st := SurfaceTool.new(); shingle_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thatch_st := SurfaceTool.new();  thatch_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall_st := SurfaceTool.new();    wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new();    rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone_st := SurfaceTool.new();   stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flag_st := SurfaceTool.new();    flag_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var towers_arr: Array = layout.get("towers")
	var plats_arr: Array = layout.get("plats")
	var lifts_arr: Array = layout.get("lifts")
	var roosts_arr: Array = layout.get("roosts")
	var bridges_arr: Array = layout.get("bridges")

	# A. 4 Cantilevered Sky-Roost Decks (`78 x 78 m` at `y = 180.2 m`) + Raking Struts + Keeper's Shelters
	for tw_v: Variant in towers_arr:
		var tw: Dictionary = tw_v
		var dp: Dictionary = plats_arr[int(tw["deck_plat_id"])]
		var lf_d: Dictionary = lifts_arr[int(tw["lift_id"])]
		var tx: float = float(tw["x"])
		var tz: float = float(tw["z"])
		var dy: float = float(dp["y"])
		var r_half: float = float(dp["half"])         # 39.0 m
		var i_half: float = float(dp["inner"]) + 0.15 # 24.15 m
		var th: float = 0.60

		# North & South full-width deck strips
		_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, -r_half, r_half, -r_half, -i_half)
		_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, -r_half, r_half, i_half, r_half)
		# West & East strips, splitting around the `5.4 x 5.4 m` Capstan Lift shaft notch!
		var lx_rel: float = float(lf_d["x"]) - tx
		var lz_rel: float = float(lf_d["z"]) - tz
		for xr: Array in [[-r_half, -i_half], [i_half, r_half]]:
			var xa: float = float(xr[0])
			var xb: float = float(xr[1])
			if lx_rel > xa and lx_rel < xb:
				_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, xa, xb, -i_half, lz_rel - 2.75)
				_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, xa, xb, lz_rel + 2.75, i_half)
				_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, xa, lx_rel - 2.75, lz_rel - 2.75, lz_rel + 2.75)
				_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, lx_rel + 2.75, xb, lz_rel - 2.75, lz_rel + 2.75)
			else:
				_emit_deck_strip(plank_st, col_sb, tx, tz, dy, th, xa, xb, -i_half, i_half)

		# Perimeter rim fascia beams & heavy raking timber struts down to `dy - 15.0 m` (`F26`)!
		var th_t: float = float(tw["half"])
		for fc_d: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0], [1.0, 0.0]]:
			var fx_d: float = float(fc_d[0])
			var fz_d: float = float(fc_d[1])
			var f_out := Vector3(fx_d, 0.0, fz_d)
			var f_tan := Vector3(-fz_d, 0.0, fx_d)
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(tx, dy - th - 0.35, tz) + f_out * r_half, f_tan, f_out, r_half * 2.0, 0.85, 0.50)
			var t_st: float = -r_half + 4.5
			while t_st <= r_half - 4.5:
				var ex: float = fx_d * (r_half - 1.5) if absf(fx_d) > 0.5 else t_st
				var ez: float = fz_d * (r_half - 1.5) if absf(fz_d) > 0.5 else t_st
				var sx_b: float = fx_d * th_t if absf(fx_d) > 0.5 else clampf(t_st, -th_t, th_t)
				var sz_b: float = fz_d * th_t if absf(fz_d) > 0.5 else clampf(t_st, -th_t, th_t)
				var sa := Vector3(tx + sx_b, dy - 15.0, tz + sz_b)
				var sb_p := Vector3(tx + ex, dy - th, tz + ez)
				var sv: Vector3 = sb_p - sa
				MRTerrain._add_oriented_box_mesh(timber_st, (sa + sb_p) * 0.5, sv.normalized(), f_tan, sv.length(), 0.95, 0.95)
				t_st += 8.6

		# Corner safety rails & Keeper's Shelter (`55-arch.js:378`)
		var kc := Vector3(tx + float(tw["sx"]) * 33.0, dy, tz + float(tw["sz"]) * 33.0)
		var kfwd := Vector3(-float(tw["sx"]), 0.0, 0.0)
		var kright := Vector3(0.0, 0.0, float(tw["sx"]))
		MRTerrain._add_oriented_box_mesh(wall_st, kc - kfwd * 2.0 + Vector3(0.0, 1.15, 0.0), kright, -kfwd, 4.2, 2.3, 0.22)
		for sg_k: float in [-1.0, 1.0]:
			MRTerrain._add_oriented_box_mesh(wall_st, kc + kright * (sg_k * 2.0) + Vector3(0.0, 1.15, 0.0), kfwd, kright * sg_k, 4.2, 2.3, 0.22)
			MRTerrain._add_oriented_box_mesh(wall_st, kc + kfwd * 2.0 + kright * (sg_k * 1.45) + Vector3(0.0, 1.15, 0.0), kright, kfwd, 1.3, 2.3, 0.22)
		_emit_pyramid_roof(thatch_st, plank_st, kc + Vector3(0.0, 2.3, 0.0), kright, kfwd, 5.1, 1.45)
		interiors.call("register_hold_anchor", "hold_roost_keeper_%d" % int(tw["id"]), "roost", kc + kfwd * 3.2 + Vector3(0.0, 0.05, 0.0), ["leather_tack", "cordage", "roasted_meat"], interiors_root, "town")
		stats["roost_decks"] = int(stats["roost_decks"]) + 1

	# B. Sky-Roost Flyer Stalls (`layout.roosts`)
	for r_v: Variant in roosts_arr:
		var r_st: Dictionary = r_v
		var rx: float = float(r_st["x"])
		var ry_s: float = float(r_st["y"])
		var rz: float = float(r_st["z"])
		var rox: float = float(r_st["ox"])
		var roz: float = float(r_st["oz"])
		var rw: float = float(r_st["w"])
		var rfwd := Vector3(rox, 0.0, roz)
		var rright := Vector3(-roz, 0.0, rox)
		var dep_r: float = 9.0
		var rmid := Vector3(rx, ry_s, rz) - rfwd * (dep_r * 0.5 - 1.4)
		for sg_rs: float in [-1.0, 1.0]:
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(rx, ry_s + 2.9, rz) + rright * (sg_rs * rw * 0.5) - rfwd * 0.2, Vector3.UP, rright, 5.8, 0.38, 0.38)
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(rx, ry_s + 3.7, rz) + rright * (sg_rs * rw * 0.5) - rfwd * (dep_r - 1.4), Vector3.UP, rright, 7.4, 0.38, 0.38)
			MRTerrain._add_oriented_box_mesh(wall_st, rmid + rright * (sg_rs * rw * 0.5) + Vector3(0.0, 1.1, 0.0), rfwd, rright, dep_r - 1.0, 2.2, 0.20)
		var roof_dir: Vector3 = (rfwd * dep_r - Vector3(0.0, 1.65, 0.0)).normalized()
		MRTerrain._add_oriented_box_mesh(shingle_st, rmid + Vector3(0.0, 6.55, 0.0), roof_dir, rright, dep_r + 1.1, 0.22, rw + 0.45)
		# Projecting flyer launch / perch beam + rider pennant!
		MRTerrain._add_oriented_box_mesh(timber_st, Vector3(rx, ry_s + 0.26, rz) + rfwd * 0.95, rfwd, rright, 4.9, 0.46, 0.56)
		MRTerrain._add_oriented_box_mesh(flag_st, Vector3(rx, ry_s - 0.55, rz) + rfwd * 3.15 + rright * 0.28, Vector3.UP, rfwd, 1.35, 0.05, 0.55)
		stats["roost_stalls"] = int(stats["roost_stalls"]) + 1

	# C. 4 Catenary Suspension Rope Bridges (`42 m` spans linking the 4 Sky-Roost Decks)
	for br_v: Variant in bridges_arr:
		var br: Dictionary = br_v
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		var pa := Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"]))
		var pb := Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"]))
		var span_l: float = float(br["L"])
		var bw_b: float = float(br["w"])
		var fwd_b: Vector3 = Vector3(pb.x - pa.x, 0.0, pb.z - pa.z).normalized()
		var side_b: Vector3 = Vector3.UP.cross(fwd_b).normalized()

		for end_p: Vector3 in [pa, pb]:
			for sg_p: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, end_p + side_b * (sg_p * (bw_b * 0.5 + 0.22)) + Vector3(0.0, 1.8, 0.0), Vector3.UP, side_b, 3.6, 0.30, 0.30)
			MRTerrain._add_oriented_box_mesh(timber_st, end_p + Vector3(0.0, 3.55, 0.0), side_b, fwd_b, bw_b + 1.1, 0.28, 0.28)
			_spawn_lantern_omni(lights_grp, end_p + Vector3(0.0, 2.85, 0.0), false, 1.35, 22.0)

		var segs_b: int = maxi(10, int(roundf(span_l / 3.5)))
		for si_b: int in range(segs_b):
			var t0: float = float(si_b) / float(segs_b)
			var t1: float = float(si_b + 1) / float(segs_b)
			var y0_b: float = layout.call("bridge_y", br, t0)
			var y1_b: float = layout.call("bridge_y", br, t1)
			var q0 := Vector3(lerpf(pa.x, pb.x, t0), y0_b, lerpf(pa.z, pb.z, t0))
			var q1 := Vector3(lerpf(pa.x, pb.x, t1), y1_b, lerpf(pa.z, pb.z, t1))
			var sv_b: Vector3 = q1 - q0
			var sl_b: float = sv_b.length()
			var sdir_b: Vector3 = sv_b / maxf(0.05, sl_b)
			var smid_b: Vector3 = (q0 + q1) * 0.5
			MRTerrain._add_oriented_box_mesh(plank_st, smid_b - Vector3(0.0, 0.10, 0.0), sdir_b, side_b, sl_b + 0.12, 0.20, bw_b)
			MRTerrain._add_oriented_box_collider(col_sb, smid_b - Vector3(0.0, 0.12, 0.0), sdir_b, side_b, sl_b + 0.16, 0.26, bw_b + 0.25)

			var cy0: float = lerpf(pa.y + 3.3, pb.y + 3.3, t0) - (float(br["sag"]) + 1.7) * 4.0 * t0 * (1.0 - t0)
			var cy1: float = lerpf(pa.y + 3.3, pb.y + 3.3, t1) - (float(br["sag"]) + 1.7) * 4.0 * t1 * (1.0 - t1)
			for sg_r: float in [-1.0, 1.0]:
				var lat_v: Vector3 = side_b * (sg_r * (bw_b * 0.5 + 0.10))
				var c0 := Vector3(q0.x, cy0, q0.z) + lat_v
				var c1 := Vector3(q1.x, cy1, q1.z) + lat_v
				var cv_b: Vector3 = c1 - c0
				MRTerrain._add_oriented_box_mesh(rope_st, (c0 + c1) * 0.5, cv_b.normalized(), side_b, cv_b.length(), 0.09, 0.09)
				MRTerrain._add_oriented_box_mesh(rope_st, smid_b + lat_v + Vector3(0.0, 1.08, 0.0), sdir_b, side_b, sl_b, 0.06, 0.06)
				var h_drop: float = maxf(0.3, cy0 - y0_b)
				MRTerrain._add_oriented_box_mesh(rope_st, Vector3(q0.x, y0_b + h_drop * 0.5, q0.z) + lat_v, Vector3.UP, side_b, h_drop, 0.04, 0.04)
		stats["bridges_built"] = int(stats["bridges_built"]) + 1

	# D. 4 Working `AnimatableBody3D` Beast-Drawn Vertical Capstan Lifts (`34.75 m <-> 160.2 m <-> 180.2 m`)!
	lifts_runtime.clear()
	var lifts_grp := Node3D.new()
	lifts_grp.name = "WorkingCapstanLifts"
	grp.add_child(lifts_grp)

	for lf_v: Variant in lifts_arr:
		var lf: Dictionary = lf_v
		var lid: int = int(lf["id"])
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var ox_l: float = float(lf["ox"])
		var y0_l: float = float(lf["y0"])
		var y_top: float = float(lf["y_top"])
		var stops: Array = lf["stops"]
		var y_mid: float = float((stops[1] as Dictionary)["y"])
		var out_d := Vector3(ox_l, 0.0, 0.0)
		var tan_d := Vector3(0.0, 0.0, ox_l)
		var half_cage: float = 2.45

		# Full-height 4-column timber guide-mast lattice (`y0_l .. y_top + 8.2 m`) + Counterweight Guide-Rails + Top Sheave Headhouse
		var y_sheave: float = y_top + 8.2
		var cw_lat: float = half_cage + 0.68
		var mast_h: float = (y_sheave + 0.4) - (y0_l - 0.4)
		var mast_mid_y: float = (y0_l - 0.4) + mast_h * 0.5
		for cx_m: float in [-1.0, 1.0]:
			for cz_m: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, mast_mid_y, lz) + out_d * (cx_m * half_cage) + tan_d * (cz_m * half_cage), Vector3.UP, tan_d, mast_h, 0.34, 0.34)
		# Dedicated 2-rail Counterweight Guide Track flanking `tan_d * cw_lat` (`±out_d * 0.64`) so counterweight rides securely on rails!
		for cw_gx: float in [-0.64, 0.64]:
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, mast_mid_y, lz) + out_d * cw_gx + tan_d * cw_lat, Vector3.UP, tan_d, mast_h, 0.20, 0.20)
		var n_br: int = int(roundf(mast_h / 12.0))
		for bi_l: int in range(n_br + 1):
			var by_l: float = y0_l + float(bi_l) / float(n_br) * (y_sheave - 0.4 - y0_l)
			for cz_b: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + tan_d * (cz_b * half_cage), out_d, tan_d, half_cage * 2.0, 0.22, 0.22)
			for cx_b2: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + out_d * (cx_b2 * half_cage), tan_d, out_d, half_cage * 2.0, 0.20, 0.20)
			# Rigid steel/timber tie brackets anchoring the counterweight guide rails directly into the `+tan_d` mast face!
			for cw_gx2: float in [-0.64, 0.64]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + out_d * cw_gx2 + tan_d * (half_cage + 0.34), tan_d, out_d, 0.88, 0.18, 0.18)
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + tan_d * (cw_lat + 0.14), out_d, tan_d, 1.50, 0.16, 0.16)

		# Extended Top Sheave Headhouse Beam + Weather Hood + Grooved Pulley Wheels + Overhead Tie Cable
		var head_span_z: float = half_cage + cw_lat + 0.90
		var head_center_z: float = 0.5 * (cw_lat + 0.45 - (half_cage + 0.45))
		MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, y_sheave, lz) + tan_d * head_center_z, tan_d, out_d, head_span_z, 0.48, 5.8)
		for sh_s: float in [-1.0, 1.0]:
			var sh_slp := (-Vector3.UP * 0.68 + out_d * sh_s * 2.9).normalized()
			MRTerrain._add_oriented_box_mesh(shingle_st, Vector3(lx, y_sheave + 0.85, lz) + tan_d * head_center_z + out_d * (sh_s * 1.48), sh_slp, tan_d, 3.15, 0.14, head_span_z + 0.5)
		# Overhead horizontal tie cable bridging the cage sheaves (`-0.82`, `+0.82`) over to the counterweight sheave (`cw_lat`)
		var top_tie_len: float = cw_lat - (-0.82)
		MRTerrain._add_oriented_box_mesh(rope_st, Vector3(lx, y_sheave + 0.58, lz) + tan_d * ((-0.82 + cw_lat) * 0.5), tan_d, out_d, top_tie_len, 0.09, 0.09)

		var sheave_cyl := CylinderMesh.new()
		sheave_cyl.top_radius = 0.56
		sheave_cyl.bottom_radius = 0.56
		sheave_cyl.height = 0.22
		sheave_cyl.radial_segments = 14
		var sheave_nodes: Array[Node3D] = []
		for sh_lat: float in [-0.82, 0.82, cw_lat]:
			var sh_mi := MeshInstance3D.new()
			sh_mi.mesh = sheave_cyl
			sh_mi.material_override = mat_lib.get_mat("rust_dark")
			sh_mi.global_transform = Transform3D(Basis(tan_d, out_d, Vector3.UP), Vector3(lx, y_sheave + 0.02, lz) + tan_d * sh_lat)
			lifts_grp.add_child(sh_mi)
			sheave_nodes.append(sh_mi)

		# F26 Boarding Bridge (`y_mid`) connecting lift cage directly to Tower Floor 26 Gallery!
		var f26_bridge_c := Vector3(lx, y_mid - 0.16, lz) - out_d * 2.15
		MRTerrain._add_oriented_box_mesh(plank_st, f26_bridge_c, out_d, tan_d, 2.2, 0.32, 4.4)
		MRTerrain._add_oriented_box_collider(col_sb, f26_bridge_c, out_d, tan_d, 2.2, 0.34, 4.4)

		# Grounded Terrace Court Stone-and-Sleeper Lift Dock (`y0_l`) + Tł'aai Lift Plaque
		MRTerrain._add_oriented_box_mesh(stone_st, Vector3(lx, y0_l - 0.42, lz), out_d, tan_d, 5.8, 0.65, 5.8)
		var dock_c := Vector3(lx, y0_l - 0.12, lz) + out_d * 4.8
		MRTerrain._add_oriented_box_mesh(plank_st, dock_c, out_d, tan_d, 4.8, 0.28, 5.4)
		MRTerrain._add_oriented_box_collider(col_sb, dock_c, out_d, tan_d, 4.8, 0.30, 5.4)
		_spawn_plaque(lifts_grp, mat_lib, Vector3(lx, y0_l + 3.45, lz) + out_d * (half_cage + 0.18), tan_d, out_d, str(lf["tlaai"]), "longcrawler", Vector3(2.5, 0.54, 0.10))

		# Moving `AnimatableBody3D` Freight & Passenger Lift Cage (`sync_to_physics = true`) WITH Overhead Shingled Roof Canopy!
		var cage := AnimatableBody3D.new()
		cage.name = "GirderCapstanCage_%d" % lid
		cage.sync_to_physics = true
		cage.position = Vector3(lx, y0_l, lz)
		cage.rotation.y = atan2(out_d.x, out_d.z)
		lifts_grp.add_child(cage)

		var c_st := SurfaceTool.new()
		c_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		MRTerrain._add_oriented_box_mesh(c_st, Vector3(0.0, -0.14, 0.0), Vector3.BACK, Vector3.RIGHT, 4.5, 0.28, 4.5)
		for cx2: float in [-2.1, 2.1]:
			for cz2: float in [-2.1, 2.1]:
				MRTerrain._add_oriented_box_mesh(c_st, Vector3(cx2, 1.65, cz2), Vector3.UP, Vector3.RIGHT, 3.3, 0.18, 0.18)
		for sx_r: float in [-2.1, 2.1]:
			MRTerrain._add_oriented_box_mesh(c_st, Vector3(sx_r, 1.05, 0.0), Vector3.BACK, Vector3.RIGHT, 4.3, 0.12, 0.12)
			MRTerrain._add_oriented_box_mesh(c_st, Vector3(sx_r, 0.55, 0.0), Vector3.BACK, Vector3.RIGHT, 4.3, 0.10, 0.10)
			MRTerrain._add_oriented_box_mesh(c_st, Vector3(sx_r, 3.24, 0.0), Vector3.BACK, Vector3.RIGHT, 4.5, 0.18, 0.18)
		for sz_r: float in [-2.1, 2.1]:
			MRTerrain._add_oriented_box_mesh(c_st, Vector3(0.0, 3.24, sz_r), Vector3.RIGHT, Vector3.BACK, 4.5, 0.18, 0.18)
		# Heavy overhead crosshead beam + twin hoist eyes above the cage roof ridge (`y = 3.92`)
		MRTerrain._add_oriented_box_mesh(c_st, Vector3(0.0, 3.88, 0.0), Vector3.RIGHT, Vector3.BACK, 4.6, 0.24, 0.38)
		for hx_e: float in [-0.82, 0.82]:
			MRTerrain._add_oriented_box_mesh(c_st, Vector3(hx_e, 4.08, 0.0), Vector3.UP, Vector3.RIGHT, 0.28, 0.22, 0.22)

		var cage_mi := MeshInstance3D.new()
		cage_mi.name = "CageFrameAndFloor"
		cage_mi.mesh = c_st.commit()
		cage_mi.material_override = mat_lib.get_mat("plank_warm")
		cage.add_child(cage_mi)

		# Pitched Shingled Overhead Cage Roof Canopy (`CageRoofCanopy`, `4.88 × 4.88 m`, central ridge `y = 4.00 m` sloping down to eaves `y = 3.22 m`)
		var croof_st := SurfaceTool.new()
		croof_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for rf_s: float in [-1.0, 1.0]:
			var r_slp := Vector3(0.0, -0.76, rf_s * 2.42).normalized()
			MRTerrain._add_oriented_box_mesh(croof_st, Vector3(0.0, 3.60, rf_s * 1.22), r_slp, Vector3.RIGHT, 2.58, 0.13, 4.88)
		MRTerrain._add_oriented_box_mesh(croof_st, Vector3(0.0, 4.00, 0.0), Vector3.RIGHT, Vector3.BACK, 4.92, 0.16, 0.24)
		# Gable barge-boards closing East/West roof ends
		for gx_g: float in [-2.32, 2.32]:
			MRTerrain._add_oriented_box_mesh(croof_st, Vector3(gx_g, 3.46, 0.0), Vector3.BACK, Vector3.RIGHT, 3.1, 0.34, 0.10)
		var cage_roof_mi := MeshInstance3D.new()
		cage_roof_mi.name = "CageRoofCanopy"
		cage_roof_mi.mesh = croof_st.commit()
		cage_roof_mi.material_override = mat_lib.get_mat("shingle_warm")
		cage.add_child(cage_roof_mi)

		var cage_cs := CollisionShape3D.new()
		var cage_box := BoxShape3D.new()
		cage_box.size = Vector3(4.5, 0.34, 4.5)
		cage_cs.shape = cage_box
		cage_cs.position = Vector3(0.0, -0.15, 0.0)
		cage.add_child(cage_cs)

		var cargo_slot := Node3D.new()
		cargo_slot.name = "CargoSlot"
		cargo_slot.position = Vector3(-1.0, 0.02, 0.0)
		cage.add_child(cargo_slot)

		# Counterweight Block w/ Top & Bottom Iron Guide Shoes clasping the `±out_d * 0.64` Counterweight Guide Rails!
		var cw_root := Node3D.new()
		cw_root.name = "GirderLiftCounterweight_%d" % lid
		lifts_grp.add_child(cw_root)
		var cw_ry: float = atan2(tan_d.x, tan_d.z)
		var cw_mi := MeshInstance3D.new()
		cw_mi.mesh = MRMaterials.make_chamfered_box_mesh(Vector3(1.10, 2.2, 0.44), 0.055)
		cw_mi.material_override = mat_lib.get_mat("concrete_plinth")
		cw_mi.rotation.y = cw_ry
		cw_root.add_child(cw_mi)
		for sh_y: float in [-0.94, 0.94]:
			var cw_shoe := MeshInstance3D.new()
			cw_shoe.mesh = MRMaterials.make_chamfered_box_mesh(Vector3(1.56, 0.26, 0.56), 0.03)
			cw_shoe.material_override = mat_lib.get_mat("rust_dark")
			cw_shoe.position = Vector3(0.0, sh_y, 0.0)
			cw_shoe.rotation.y = cw_ry
			cw_root.add_child(cw_shoe)

		# Live Dynamic Hoist Cables (`2` to Cage Roof Crosshead + `1` to Counterweight Top Eye)
		var cable_unit := CylinderMesh.new()
		cable_unit.top_radius = 0.045
		cable_unit.bottom_radius = 0.045
		cable_unit.height = 1.0
		cable_unit.radial_segments = 6
		var hoist_cables: Array[MeshInstance3D] = []
		for hc_s: float in [-0.82, 0.82]:
			var hc_mi := MeshInstance3D.new()
			hc_mi.name = ("GirderHoistCable_%d_%s" % [lid, "L" if hc_s < 0.0 else "R"]).validate_node_name()
			hc_mi.mesh = cable_unit
			hc_mi.material_override = mat_lib.get_mat("rope")
			hc_mi.position = Vector3(lx, y_sheave, lz) + tan_d * hc_s
			lifts_grp.add_child(hc_mi)
			hoist_cables.append(hc_mi)
		var cw_cable := MeshInstance3D.new()
		cw_cable.name = "GirderCounterweightCable_%d" % lid
		cw_cable.mesh = cable_unit
		cw_cable.material_override = mat_lib.get_mat("rope")
		cw_cable.position = Vector3(lx, y_sheave, lz) + tan_d * cw_lat
		lifts_grp.add_child(cw_cable)

		var init_idx: int = 0 if lid == 0 else (lid % stops.size())
		var init_y: float = float((stops[init_idx] as Dictionary)["y"])
		cage.position.y = init_y
		var init_u: float = clampf((init_y - y0_l) / maxf(1.0, y_top - y0_l), 0.0, 1.0)
		var init_cw_y: float = lerpf(y_top + 4.0, y0_l + 2.0, init_u)
		cw_root.position = Vector3(lx, init_cw_y, lz) + tan_d * cw_lat
		var init_hlen: float = maxf(0.25, (y_sheave + 0.35) - (init_y + 4.05))
		for hc_init: MeshInstance3D in hoist_cables:
			hc_init.position.y = (init_y + 4.05) + init_hlen * 0.5
			hc_init.scale.y = init_hlen
		var init_cwlen: float = maxf(0.25, (y_sheave + 0.35) - (init_cw_y + 1.10))
		cw_cable.position.y = (init_cw_y + 1.10) + init_cwlen * 0.5
		cw_cable.scale.y = init_cwlen

		lifts_runtime.append({
			"id": lid,
			"name": str(lf["name"]),
			"plat_id": int(lf["plat_id"]),
			"x": lx, "z": lz,
			"y0": y0_l, "y_mid": y_mid, "y_top": y_top, "y_sheave": y_sheave,
			"stops": stops,
			"cage": cage,
			"cage_roof": cage_roof_mi,
			"counterweight": cw_root,
			"hoist_cables": hoist_cables,
			"cw_cable": cw_cable,
			"sheaves": sheave_nodes,
			"cargo_slot": cargo_slot,
			"cur_y": init_y,
			"stop_idx": init_idx,
			"target_idx": (init_idx + 1) % stops.size(),
			"state": "dwell",
			"dwell_t": 7.0 if lid == 0 else (2.5 + float(lid) * 1.6),
			"dir_step": 1,
			"player_dispatch": false,
		})
		stats["working_lifts"] = lifts_runtime.size()

	MRArch._commit_st(grp, "SkyRoostPlanks", plank_st, mat_lib.get_mat("plank"), 1)
	MRArch._commit_st(grp, "SkyRoostTimbers", timber_st, mat_lib.get_mat("timber_dark"), 1)
	MRArch._commit_st(grp, "SkyRoostShingles", shingle_st, mat_lib.get_mat("shingle_warm"), 1, true, true)
	MRArch._commit_st(grp, "SkyRoostKeeperThatch", thatch_st, mat_lib.get_mat("thatch_warm"), 1, true, true)
	MRArch._commit_st(grp, "SkyRoostPartitions", wall_st, mat_lib.get_mat("wall_dark"), 1)
	MRArch._commit_st(grp, "SkyRoostRopes", rope_st, mat_lib.get_mat("rope"), 1, false)
	MRArch._commit_st(grp, "LiftDockPlinths", stone_st, mat_lib.get_mat("concrete_plinth"), 1)
	MRArch._commit_st(grp, "SkyRoostPennants", flag_st, mat_lib.get_mat("banner_wingclaw"), 1, false)


static func _emit_deck_strip(plank_st: SurfaceTool, col_sb: StaticBody3D, tx: float, tz: float, dy: float, th: float, x0: float, x1: float, z0: float, z1: float) -> void:
	if x1 - x0 < 0.2 or z1 - z0 < 0.2:
		return
	var mid := Vector3(tx + 0.5 * (x0 + x1), dy - th * 0.5, tz + 0.5 * (z0 + z1))
	MRTerrain._add_oriented_box_mesh(plank_st, mid, Vector3.RIGHT, Vector3.BACK, x1 - x0, th, z1 - z0)
	MRTerrain._add_oriented_box_collider(col_sb, mid, Vector3.RIGHT, Vector3.BACK, x1 - x0, th, z1 - z0)


func _step_working_lifts(dt: float) -> void:
	var max_speed: float = 13.5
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
			var eff_spd: float = 19.0 if p_disp else max_speed
			if dist <= 0.08:
				cur_y = target_y
				lf_r["cur_y"] = cur_y
				lf_r["stop_idx"] = t_idx
				lf_r["state"] = "dwell"
				lf_r["dwell_t"] = 14.0 if p_disp else (4.5 if (t_idx == 0 or t_idx == stops.size() - 1) else 2.5)
				lf_r["player_dispatch"] = false
			else:
				var spd: float = minf(eff_spd, maxf(2.0, dist * 1.65))
				cur_y += signf(dy) * minf(dist, spd * dt)
				lf_r["cur_y"] = cur_y

		cage.position.y = cur_y
		var y0_c: float = float(lf_r["y0"])
		var y_top_c: float = float(lf_r["y_top"])
		var y_sh: float = float(lf_r.get("y_sheave", y_top_c + 8.2))
		var u_c: float = clampf((cur_y - y0_c) / maxf(1.0, y_top_c - y0_c), 0.0, 1.0)
		var cw_y: float = lerpf(y_top_c + 4.0, y0_c + 2.0, u_c)
		var cw: Node3D = lf_r["counterweight"] as Node3D
		if cw != null and is_instance_valid(cw):
			cw.position.y = cw_y
		var h_len: float = maxf(0.25, (y_sh + 0.35) - (cur_y + 4.05))
		for hc_v: Variant in (lf_r.get("hoist_cables", []) as Array):
			var hc_m := hc_v as MeshInstance3D
			if hc_m != null and is_instance_valid(hc_m):
				hc_m.position.y = (cur_y + 4.05) + h_len * 0.5
				hc_m.scale.y = h_len
		var cw_c: MeshInstance3D = lf_r.get("cw_cable") as MeshInstance3D
		if cw_c != null and is_instance_valid(cw_c):
			var c_len: float = maxf(0.25, (y_sh + 0.35) - (cw_y + 1.10))
			cw_c.position.y = (cw_y + 1.10) + c_len * 0.5
			cw_c.scale.y = c_len


# ---------------------------------------------------------------------------
# 5. Round Tajug Assembly Hall (`(0, 0)`, `R = 15.5 m`, `39.2 m` tall — `55-arch.js:574`)
# ---------------------------------------------------------------------------
func _build_tajug_assembly_hall(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	town_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var hall: Dictionary = layout.get("assembly_hall")
	if hall.is_empty():
		return
	var grp := Node3D.new()
	grp.name = "TajugAssemblyHall"
	town_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "TajugHallBody"
	grp.add_child(col_sb)

	var hx: float = float(hall["x"])
	var hy: float = float(hall["y"])
	var hz: float = float(hall["z"])
	var fy: float = hy + 0.56
	var hr: float = float(hall["R"])    # 15.5 m
	var rw: float = float(hall["rw"])   # 12.4 m
	var doors: Array = hall["doors"]

	# 2-Step Stone Plinth + Warm Plank Floor + CylinderShape3D Colliders
	var p1_cyl := CylinderMesh.new(); p1_cyl.top_radius = hr + 1.2; p1_cyl.bottom_radius = hr + 1.4; p1_cyl.height = 0.30; p1_cyl.radial_segments = 36
	var p1_mi := MeshInstance3D.new(); p1_mi.mesh = p1_cyl; p1_mi.position = Vector3(hx, hy + 0.13, hz); p1_mi.material_override = mat_lib.get_mat("concrete_plinth"); grp.add_child(p1_mi)
	var p2_cyl := CylinderMesh.new(); p2_cyl.top_radius = hr; p2_cyl.bottom_radius = hr + 0.2; p2_cyl.height = 0.30; p2_cyl.radial_segments = 36
	var p2_mi := MeshInstance3D.new(); p2_mi.mesh = p2_cyl; p2_mi.position = Vector3(hx, hy + 0.41, hz); p2_mi.material_override = mat_lib.get_mat("plank_warm"); grp.add_child(p2_mi)

	var fl_cs := CollisionShape3D.new()
	var fl_sh := CylinderShape3D.new(); fl_sh.radius = hr + 1.2; fl_sh.height = 0.72
	fl_cs.shape = fl_sh; fl_cs.position = Vector3(hx, hy + 0.20, hz)
	col_sb.add_child(fl_cs)

	var wall_st := SurfaceTool.new();    wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var roof_st := SurfaceTool.new();    roof_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var totem_st := SurfaceTool.new();   totem_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bone_st := SurfaceTool.new();    bone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var frieze_st := SurfaceTool.new();  frieze_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crimson_st := SurfaceTool.new(); crimson_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var emerald_st := SurfaceTool.new(); emerald_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gilt_st := SurfaceTool.new();    gilt_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var win_st := SurfaceTool.new();     win_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# Circular Drum Wall (`rw = 12.4 m`, `wh = 4.1 m`) with 4 Cardinal Portals, Bone-Inlay Sill, Formline Frieze & 20 Windows
	var n_seg: int = 32
	var wh: float = 4.15
	for si: int in range(n_seg):
		var a0: float = float(si) / float(n_seg) * TAU
		var a1: float = float(si + 1) / float(n_seg) * TAU
		var amid: float = 0.5 * (a0 + a1)
		var out_d := Vector3(cos(amid), 0.0, sin(amid))
		var tan_d := Vector3(-sin(amid), 0.0, cos(amid))
		var p0 := Vector2(hx + cos(a0) * rw, hz + sin(a0) * rw)
		var p1 := Vector2(hx + cos(a1) * rw, hz + sin(a1) * rw)
		var seg_w: float = p0.distance_to(p1)
		var mid_w := Vector3(0.5 * (p0.x + p1.x), fy, 0.5 * (p0.y + p1.y))

		var is_door: bool = false
		for da_v: Variant in doors:
			if absf(wrapf(amid - float(da_v), -PI, PI)) < 0.13:
				is_door = true
				break
		if is_door:
			MRTerrain._add_oriented_box_mesh(wall_st, mid_w + Vector3(0.0, 3.60, 0.0), tan_d, out_d, seg_w + 0.08, wh - 3.05, 0.34)
			MRTerrain._add_oriented_box_mesh(frieze_st, mid_w + out_d * 0.18 + Vector3(0.0, 3.55, 0.0), tan_d, out_d, seg_w + 0.12, 0.65, 0.12)
			for sd_p: float in [-1.0, 1.0]:
				var dp_pos: Vector3 = mid_w + tan_d * (sd_p * seg_w * 0.48)
				MRTerrain._add_oriented_box_mesh(crimson_st, dp_pos + Vector3(0.0, 1.8, 0.0), Vector3.UP, tan_d, 3.6, 0.36, 0.36)
				MRTerrain._add_oriented_box_mesh(gilt_st, dp_pos + Vector3(0.0, 3.45, 0.0), Vector3.UP, tan_d, 0.28, 0.52, 0.52)
			_spawn_plaque(grp, mat_lib, mid_w + out_d * 0.26 + Vector3(0.0, 3.58, 0.0), tan_d, out_d, "Gördar Khaan-Tajug", "quetzal", Vector3(2.8, 0.58, 0.10))
			KratorKitDoors.add_building_doors(canopy_door_rig, {
				"id": "tajug_door_%d" % si,
				"kit_id": "beast-riders",
				"piece_key": "tajug_hall",
				"building_name": "Gördar Round Tajug Assembly Hall",
				"transform": Transform3D(Basis(tan_d, Vector3.UP, out_d), mid_w),
				"lighting": {"portals": [{"id": "td_%d" % si, "pos": [0.0, 0.0, 0.0], "yaw": 0.0, "w": seg_w * 0.88, "h": 3.05, "t": 0.09, "doorKind": "swing", "pair": true, "kind": "door"}]},
			}, true)
			interiors.get("places").block(mid_w, atan2(out_d.x, out_d.z), Vector3(seg_w, 3.05, 2.6))         # (its leaves swing here)
		else:
			MRTerrain._add_oriented_box_mesh(wall_st, mid_w + Vector3(0.0, wh * 0.5, 0.0), tan_d, out_d, seg_w + 0.06, wh, 0.32)
			MRTerrain._add_oriented_box_collider(col_sb, mid_w + Vector3(0.0, wh * 0.5, 0.0), tan_d, out_d, seg_w + 0.06, wh, 0.34)
			MRTerrain._add_oriented_box_mesh(bone_st, mid_w + out_d * 0.04 + Vector3(0.0, 0.30, 0.0), tan_d, out_d, seg_w + 0.08, 0.60, 0.40)
			MRTerrain._add_oriented_box_mesh(frieze_st, mid_w + out_d * 0.16 + Vector3(0.0, 3.55, 0.0), tan_d, out_d, seg_w + 0.08, 0.68, 0.12)
			if si % 3 != 0:
				_emit_framed_window(win_st, crimson_st, mid_w + out_d * 0.16 + Vector3(0.0, 2.05, 0.0), tan_d, out_d, 0.88, 1.55)

	# 28 Carved Totem Colonnade Posts (`rc = hr - 0.6 = 14.9 m`) + Ring Beam
	var rc_col: float = hr - 0.6
	for pi_c: int in range(28):
		var ac: float = (float(pi_c) + 0.5) / 28.0 * TAU
		var near_d: bool = false
		for da_c: Variant in doors:
			if absf(wrapf(ac - float(da_c), -PI, PI)) < 2.2 / rc_col:
				near_d = true
				break
		var out_c := Vector3(cos(ac), 0.0, sin(ac))
		var tan_c := Vector3(-sin(ac), 0.0, cos(ac))
		var pc_pos := Vector3(hx + out_c.x * rc_col, fy, hz + out_c.z * rc_col)
		if not near_d:
			MRTerrain._add_oriented_box_mesh(totem_st, pc_pos + Vector3(0.0, 2.25, 0.0), Vector3.UP, tan_c, 4.5, 0.36, 0.36)
			MRTerrain._add_oriented_box_mesh(gilt_st, pc_pos + Vector3(0.0, 4.35, 0.0), Vector3.UP, tan_c, 0.26, 0.56, 0.56)
		var ac_next: float = (float(pi_c) + 1.5) / 28.0 * TAU
		var pn_pos := Vector3(hx + cos(ac_next) * rc_col, fy, hz + sin(ac_next) * rc_col)
		MRTerrain._add_oriented_box_mesh(crimson_st, (pc_pos + pn_pos) * 0.5 + Vector3(0.0, 4.58, 0.0), (pn_pos - pc_pos).normalized(), Vector3.UP, pc_pos.distance_to(pn_pos) + 0.08, 0.36, 0.42)

	# Soaring 3-Tier Javanese *Tajug* Mahogany-Shingled Roof (`39.2 m` total height!) + 2 Lit Clerestory Drums + Gilt Finial Spire
	var yy: float = fy + 4.70
	var tajug_tiers: Array = [
		[hr + 1.7, 8.8, 7.2, 16, true],
		[11.1,     4.9, 7.0, 16, true],
		[6.9,      0.38, 10.5, 8, false],
	]
	var tajug_drums: Array = [
		[8.6, 2.2],
		[4.7, 2.0],
	]
	for ti_t: int in range(tajug_tiers.size()):
		var tcfg: Array = tajug_tiers[ti_t]
		var rb_t: float = float(tcfg[0])
		var rt_t: float = float(tcfg[1])
		var rh_t: float = float(tcfg[2])
		var n_ribs: int = int(tcfg[3])
		for di_t: int in range(n_seg):
			var a0_t: float = float(di_t) / float(n_seg) * TAU
			var a1_t: float = float(di_t + 1) / float(n_seg) * TAU
			var out0 := Vector3(hx + cos(a0_t) * rb_t, yy, hz + sin(a0_t) * rb_t)
			var out1 := Vector3(hx + cos(a1_t) * rb_t, yy, hz + sin(a1_t) * rb_t)
			var in0 := Vector3(hx + cos(a0_t) * rt_t, yy + rh_t, hz + sin(a0_t) * rt_t)
			var in1 := Vector3(hx + cos(a1_t) * rt_t, yy + rh_t, hz + sin(a1_t) * rt_t)
			var nm_t: Vector3 = ((out1 - out0).cross(in0 - out0)).normalized()
			if nm_t.y < 0.0:
				nm_t = -nm_t
			MRTerrain._emit_quad_outward(roof_st, out0, nm_t, Vector2(0, 1), out1, nm_t, Vector2(1, 1), in1, nm_t, Vector2(1, 0), in0, nm_t, Vector2(0, 0), Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1))
			var soff_off := -nm_t * 0.14
			MRTerrain._emit_quad_outward(wall_st, out0 + soff_off, -nm_t, Vector2(0, 1), in0 + soff_off, -nm_t, Vector2(0, 0), in1 + soff_off, -nm_t, Vector2(1, 0), out1 + soff_off, -nm_t, Vector2(1, 1))
			MRTerrain._add_oriented_box_mesh(crimson_st if ti_t < 2 else gilt_st, (out0 + out1) * 0.5, (out1 - out0).normalized(), Vector3.UP, out0.distance_to(out1) + 0.06, 0.30, 0.34)
		for ri_t: int in range(n_ribs):
			var ar: float = float(ri_t) / float(n_ribs) * TAU
			var r_b0 := Vector3(hx + cos(ar) * (rb_t + 0.1), yy + 0.12, hz + sin(ar) * (rb_t + 0.1))
			var r_b1 := Vector3(hx + cos(ar) * rt_t, yy + rh_t + 0.14, hz + sin(ar) * rt_t)
			var rv_t: Vector3 = r_b1 - r_b0
			var rtan := Vector3(-sin(ar), 0.0, cos(ar))
			MRTerrain._add_oriented_box_mesh(emerald_st if ti_t < 2 else gilt_st, (r_b0 + r_b1) * 0.5, rv_t.normalized(), rtan, rv_t.length(), 0.24, 0.26)
			var spur_d := Vector3(cos(ar) * 0.80, 0.60, sin(ar) * 0.80).normalized()
			MRTerrain._add_oriented_box_mesh(gilt_st, r_b0 + spur_d * 0.65, spur_d, rtan, 1.35, 0.20, 0.20)
		yy += rh_t

		if ti_t < tajug_drums.size():
			var dcfg: Array = tajug_drums[ti_t]
			var dr_r: float = float(dcfg[0])
			var dr_h: float = float(dcfg[1])
			for di_d: int in range(20):
				var ad0: float = float(di_d) / 20.0 * TAU
				var ad1: float = float(di_d + 1) / 20.0 * TAU
				var admid: float = 0.5 * (ad0 + ad1)
				var dout := Vector3(cos(admid), 0.0, sin(admid))
				var dtan := Vector3(-sin(admid), 0.0, cos(admid))
				var dp0 := Vector2(hx + cos(ad0) * dr_r, hz + sin(ad0) * dr_r)
				var dp1 := Vector2(hx + cos(ad1) * dr_r, hz + sin(ad1) * dr_r)
				var dmw := Vector3(0.5 * (dp0.x + dp1.x), yy, 0.5 * (dp0.y + dp1.y))
				MRTerrain._add_oriented_box_mesh(wall_st, dmw + Vector3(0.0, dr_h * 0.5, 0.0), dtan, dout, dp0.distance_to(dp1) + 0.08, dr_h, 0.30)
				MRTerrain._add_oriented_box_mesh(win_st, dmw + dout * 0.16 + Vector3(0.0, dr_h * 0.52, 0.0), dtan, dout, dp0.distance_to(dp1) * 0.78, dr_h * 0.56, 0.08)
			yy += dr_h - 0.1

	# Crowning Gilt Finial Spire (`yy .. yy + 3.8 m`)
	MRTerrain._add_oriented_box_mesh(gilt_st, Vector3(hx, yy + 0.4, hz), Vector3.UP, Vector3.RIGHT, 0.95, 0.68, 0.68)
	MRTerrain._add_oriented_box_mesh(gilt_st, Vector3(hx, yy + 2.1, hz), Vector3.UP, Vector3.RIGHT, 3.4, 0.18, 0.18)
	MRTerrain._add_oriented_box_mesh(gilt_st, Vector3(hx, yy + 2.5, hz), Vector3.RIGHT, Vector3.BACK, 1.45, 0.14, 0.14)
	MRTerrain._add_oriented_box_mesh(gilt_st, Vector3(hx, yy + 2.5, hz), Vector3.BACK, Vector3.RIGHT, 1.45, 0.14, 0.14)

	_spawn_indoor_omni(lights_grp, Vector3(hx, fy + 4.2, hz), false, 1.65, 24.0)
	interiors.call("furnish_assembly_hall", hall, interiors_root)

	MRArch._commit_st(grp, "TajugMahoganyWalls", wall_st, mat_lib.get_mat("mahogany_rich"), 3)
	MRArch._commit_st(grp, "TajugShingleRoofs", roof_st, mat_lib.get_mat("shingle_mahogany"), 1, true, true)
	MRArch._commit_st(grp, "TajugTotemColonnade", totem_st, mat_lib.get_mat("totem_carved"), 3)
	MRArch._commit_st(grp, "TajugBoneInlaySill", bone_st, mat_lib.get_mat("bone_inlay"), 3)
	MRArch._commit_st(grp, "TajugFormlineFriezes", frieze_st, mat_lib.get_mat("formline_frieze"), 3)
	MRArch._commit_st(grp, "TajugCrimsonLacquer", crimson_st, mat_lib.get_mat("lacquer_crimson"), 3)
	MRArch._commit_st(grp, "TajugEmeraldRibs", emerald_st, mat_lib.get_mat("jade_emerald"), 3)
	MRArch._commit_st(grp, "TajugGiltSpire", gilt_st, mat_lib.get_mat("gilt_bronze"), 3)
	MRArch._commit_st(grp, "TajugLitWindows", win_st, mat_lib.get_mat("window_warm"), 1, false)


# ---------------------------------------------------------------------------
# 6. Fortified Palisade (`R = 210 m`), Walkable Wall-Walk (`+3.6 m` + `8` Stairs),
#    `8` Watch Posts, `4` Gatehouses, `44` Market Stalls, `18` Civic Lots & `16` Plots
# ---------------------------------------------------------------------------
func _build_palisade_market_and_town_civic(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	town_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var grp := Node3D.new()
	grp.name = "FortifiedPalisadeAndMarket"
	town_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "PalisadeAndMarketBody"
	grp.add_child(col_sb)

	var stake_st := SurfaceTool.new();   stake_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var plank_st := SurfaceTool.new();   plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var timber_st := SurfaceTool.new();  timber_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall_st := SurfaceTool.new();    wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thatch_st := SurfaceTool.new();  thatch_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shingle_st := SurfaceTool.new(); shingle_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var road_st := SurfaceTool.new();    road_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crop_st := SurfaceTool.new();    crop_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var paddy_st := SurfaceTool.new();   paddy_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var aw_warm_st := SurfaceTool.new(); aw_warm_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var aw_jade_st := SurfaceTool.new(); aw_jade_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lan_st := SurfaceTool.new();     lan_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var pal_r: float = 210.0
	var settle_y: float = 34.6
	var ww_y: float = settle_y + 3.6
	var gates_arr: Array = layout.get("palisade_gates")
	var watch_arr: Array = layout.get("watch_posts")
	var stairs_arr: Array = layout.get("wall_walk_stairs")

	# A. Tarred-Stake Palisade Ring (`R = 210 m`) + Continuous Walkable Wall-Walk (`+3.6 m`)!
	var n_pal: int = 128
	for pi: int in range(n_pal):
		var a0: float = float(pi) / float(n_pal) * TAU
		var a1: float = float(pi + 1) / float(n_pal) * TAU
		var amid: float = 0.5 * (a0 + a1)
		var mx: float = cos(amid) * pal_r
		var mz: float = sin(amid) * pal_r
		var in_gate: bool = false
		for g_v: Variant in gates_arr:
			var g_d: Dictionary = g_v
			if Vector2(mx - float(g_d["x"]), mz - float(g_d["z"])).length() < 5.6:
				in_gate = true
				break
		if in_gate:
			continue
		var out_p := Vector3(cos(amid), 0.0, sin(amid))
		var tan_p := Vector3(-sin(amid), 0.0, cos(amid))
		var seg_l: float = Vector2(cos(a1) - cos(a0), sin(a1) - sin(a0)).length() * pal_r
		# 5 individual pointed tarred logs per segment + continuous StaticBody3D wall collider
		for li: int in range(5):
			var al: float = lerpf(a0, a1, (float(li) + 0.5) / 5.0)
			var lx_s: float = cos(al) * pal_r
			var lz_s: float = sin(al) * pal_r
			var gy_s: float = float(layout.call("terrain_h", lx_s, lz_s)) - 0.6
			var sh_s: float = 6.2 + _rr(-0.35, 0.75)
			MRTerrain._add_oriented_box_mesh(stake_st, Vector3(lx_s, gy_s + sh_s * 0.5, lz_s), Vector3.UP, tan_p, sh_s, 0.48, 0.48)
		MRTerrain._add_oriented_box_collider(col_sb, Vector3(mx, settle_y + 2.8, mz), tan_p, out_p, seg_l + 0.2, 6.4, 0.75)

		# Walkable Wall-Walk Plank Ledge (`r = 207.4..209.5`, `y = ww_y`) + Support Posts + Inner Handrail!
		var ww_mid := Vector3(cos(amid) * (pal_r - 1.55), ww_y - 0.14, sin(amid) * (pal_r - 1.55))
		var ww_len: float = seg_l * ((pal_r - 1.55) / pal_r) + 0.18
		MRTerrain._add_oriented_box_mesh(plank_st, ww_mid, tan_p, out_p, ww_len, 0.28, 2.30)
		MRTerrain._add_oriented_box_collider(col_sb, ww_mid, tan_p, out_p, ww_len, 0.30, 2.30)
		MRTerrain._add_oriented_box_mesh(timber_st, Vector3(cos(a0) * (pal_r - 2.45), settle_y + 1.75, sin(a0) * (pal_r - 2.45)), Vector3.UP, out_p, 3.8, 0.26, 0.26)
		# Leave guardrail gap where the 8 climbable wall-walk stairs arrive!
		var at_stair_top: bool = false
		for ws_v: Variant in stairs_arr:
			var ws_top: Vector3 = (ws_v as Dictionary)["top"]
			if Vector2(ww_mid.x - ws_top.x, ww_mid.z - ws_top.z).length() < 3.2:
				at_stair_top = true
				break
		if not at_stair_top:
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(cos(amid) * (pal_r - 2.55), ww_y + 0.98, sin(amid) * (pal_r - 2.55)), tan_p, out_p, ww_len, 0.10, 0.10)

	# B. 8 Climbable Timber Stair-Ramps (`layout.wall_walk_stairs` — fixes `KNOWN_ISSUES.md:98`!)
	for ws_v2: Variant in stairs_arr:
		var ws: Dictionary = ws_v2
		var p_bot: Vector3 = ws["bot"]
		var p_top: Vector3 = ws["top"]
		var sv_w: Vector3 = p_top - p_bot
		var sl_w: float = sv_w.length()
		var sdir_w: Vector3 = sv_w / maxf(0.1, sl_w)
		var out_w := Vector3(cos(float(ws["a"])), 0.0, sin(float(ws["a"])))
		var side_w: Vector3 = Vector3.UP.cross(sdir_w).normalized()
		if side_w.length_squared() < 0.01:
			side_w = out_w
		MRTerrain._add_oriented_box_mesh(timber_st, (p_bot + p_top) * 0.5 - Vector3(0.0, 0.16, 0.0), sdir_w, side_w, sl_w + 0.3, 0.28, 2.1)
		MRTerrain._add_oriented_box_collider(col_sb, (p_bot + p_top) * 0.5 - Vector3(0.0, 0.12, 0.0), sdir_w, side_w, sl_w + 0.4, 0.28, 2.2)
		for ti_w: int in range(14):
			var u_tw: float = (float(ti_w) + 0.5) / 14.0
			MRTerrain._add_oriented_box_mesh(plank_st, p_bot.lerp(p_top, u_tw) + Vector3(0.0, 0.04, 0.0), side_w, Vector3(sdir_w.x, 0.0, sdir_w.z).normalized(), 2.0, 0.12, 0.42)
		for sg_rw: float in [-0.98, 0.98]:
			MRTerrain._add_oriented_box_mesh(timber_st, (p_bot + p_top) * 0.5 + side_w * sg_rw + Vector3(0.0, 0.95, 0.0), sdir_w, side_w, sl_w, 0.09, 0.09)
		stats["wall_walk_stairs"] = int(stats["wall_walk_stairs"]) + 1

	# C. 8 Palisade Watch Posts (`10.4 m` tall, thatched pyramid roofs)
	for wp_v: Variant in watch_arr:
		var wp: Dictionary = wp_v
		var wx: float = float(wp["x"])
		var wy: float = float(wp["y"])
		var wz: float = float(wp["z"])
		for cx_w: float in [-1.7, 1.7]:
			for cz_w: float in [-1.7, 1.7]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(wx + cx_w, wy + 5.0, wz + cz_w), Vector3.UP, Vector3.RIGHT, 10.4, 0.36, 0.36)
		MRTerrain._add_oriented_box_mesh(plank_st, Vector3(wx, wy + 7.6, wz), Vector3.RIGHT, Vector3.BACK, 4.6, 0.30, 4.6)
		for fc_w: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0], [1.0, 0.0]]:
			MRTerrain._add_oriented_box_mesh(wall_st, Vector3(wx + float(fc_w[0]) * 2.2, wy + 8.3, wz + float(fc_w[1]) * 2.2), Vector3(-float(fc_w[1]), 0.0, float(fc_w[0])), Vector3(float(fc_w[0]), 0.0, float(fc_w[1])), 4.6, 1.0, 0.14)
		_emit_pyramid_roof(thatch_st, plank_st, Vector3(wx, wy + 10.0, wz), Vector3.RIGHT, Vector3.BACK, 6.0, 2.6)

	# D. 4 Twin-Towered Shingle Palisade Gatehouses (`N`, `S`, `W`, `E`) with Open Gate Leaves & Tł'aai Plaques!
	for gt_v: Variant in gates_arr:
		var gt: Dictionary = gt_v
		var gx: float = float(gt["x"])
		var gz: float = float(gt["z"])
		var out_g := Vector3(float(gt["nx"]), 0.0, float(gt["nz"]))
		var tan_g := Vector3(-out_g.z, 0.0, out_g.x)
		var gpos := Vector3(gx, settle_y, gz)
		for sg_g: float in [-1.0, 1.0]:
			var tw_g: Vector3 = gpos + tan_g * (sg_g * 6.8)
			MRTerrain._add_oriented_box_mesh(timber_st, tw_g + Vector3(0.0, 5.5, 0.0), tan_g, out_g, 4.2, 11.4, 4.2)
			MRTerrain._add_oriented_box_collider(col_sb, tw_g + Vector3(0.0, 5.5, 0.0), tan_g, out_g, 4.2, 11.4, 4.2)
			MRTerrain._add_oriented_box_mesh(plank_st, tw_g + Vector3(0.0, 11.2, 0.0), tan_g, out_g, 5.2, 0.30, 5.2)
			for cx_gt: float in [-2.2, 2.2]:
				for cz_gt: float in [-2.2, 2.2]:
					MRTerrain._add_oriented_box_mesh(timber_st, tw_g + tan_g * cx_gt + out_g * cz_gt + Vector3(0.0, 12.3, 0.0), Vector3.UP, tan_g, 2.2, 0.28, 0.28)
			_emit_pyramid_roof(shingle_st, plank_st, tw_g + Vector3(0.0, 13.4, 0.0), tan_g, out_g, 6.6, 3.0)
			# Heavy gate leaf swung open inward along the avenue!
			MRTerrain._add_oriented_box_mesh(wall_st, gpos + tan_g * (sg_g * 4.5) - out_g * 2.2 + Vector3(0.0, 2.8, 0.0), out_g, tan_g, 4.4, 5.6, 0.30)
			var l_gt: Vector3 = gpos + tan_g * (sg_g * 4.3) + out_g * 1.4 + Vector3(0.0, 5.2, 0.0)
			MRTerrain._add_oriented_box_mesh(lan_st, l_gt, Vector3.UP, tan_g, 0.36, 0.28, 0.28)
			_spawn_lantern_omni(lights_grp, l_gt, false, 1.45, 24.0)
		# Overhead lintel bridge (`y + 6.4..7.4 m` — plenty of clearance for Mammoth & Threehorn riders!)
		MRTerrain._add_oriented_box_mesh(timber_st, gpos + Vector3(0.0, 6.6, 0.0), tan_g, out_g, 9.6, 0.90, 1.2)
		MRTerrain._add_oriented_box_mesh(plank_st, gpos + Vector3(0.0, 7.25, 0.0), tan_g, out_g, 9.6, 0.26, 3.2)
		_spawn_plaque(grp, mat_lib, gpos + out_g * 0.72 + Vector3(0.0, 6.62, 0.0), tan_g, out_g, str(gt["tlaai"]), "quetzal", Vector3(3.8, 0.68, 0.12))

	# E. Compacted Laterite Town Avenues (`N/S`, `E/W` & Square Court Ring)
	MRTerrain._add_oriented_box_mesh(road_st, Vector3(0.0, settle_y - 0.08, -116.0), Vector3.BACK, Vector3.RIGHT, 178.0, 0.22, 8.2)
	MRTerrain._add_oriented_box_mesh(road_st, Vector3(0.0, settle_y - 0.08, 116.0), Vector3.BACK, Vector3.RIGHT, 178.0, 0.22, 8.2)
	MRTerrain._add_oriented_box_mesh(road_st, Vector3(-116.0, settle_y - 0.08, 0.0), Vector3.RIGHT, Vector3.BACK, 178.0, 0.22, 8.2)
	MRTerrain._add_oriented_box_mesh(road_st, Vector3(116.0, settle_y - 0.08, 0.0), Vector3.RIGHT, Vector3.BACK, 178.0, 0.22, 8.2)
	for sq_c: float in [-92.0, 92.0]:
		MRTerrain._add_oriented_box_mesh(road_st, Vector3(0.0, settle_y - 0.09, sq_c), Vector3.RIGHT, Vector3.BACK, 192.0, 0.20, 6.4)
		MRTerrain._add_oriented_box_mesh(road_st, Vector3(sq_c, settle_y - 0.09, 0.0), Vector3.BACK, Vector3.RIGHT, 192.0, 0.20, 6.4)

	# F. Regional Market Stalls (`layout.market_stall_defs`) around the Round Tajug Assembly Hall!
	var stall_defs: Array = layout.get("market_stall_defs")
	var base_prices := {
		"scrap_iron": 9.5, "roasted_meat": 5.5, "grain": 3.5, "cured_hides": 6.5,
		"leather_tack": 11.0, "silk_cloth": 14.0, "cordage": 5.0, "fungus_ale": 6.0,
		"dried_fish": 4.5, "glow_fungus": 4.0, "bone_spears": 10.5, "lamp_oil": 8.5,
	}
	var market_list: Array[Dictionary] = []
	for si_m: int in range(stall_defs.size()):
		var sd: Dictionary = stall_defs[si_m]
		var sp: Vector3 = sd["pos"]
		var syaw: float = float(sd["yaw"])
		var sfwd := Vector3(sin(syaw), 0.0, cos(syaw))
		var sright := Vector3(cos(syaw), 0.0, -sin(syaw))
		for pc_m: Array in [[-1.6, -1.1, 2.9], [1.6, -1.1, 2.9], [-1.6, 1.1, 2.35], [1.6, 1.1, 2.35]]:
			var post_h: float = float(pc_m[2])
			MRTerrain._add_oriented_box_mesh(timber_st, sp + sright * float(pc_m[0]) + sfwd * float(pc_m[1]) + Vector3(0.0, post_h * 0.5, 0.0), Vector3.UP, sright, post_h, 0.14, 0.14)
		var aw_m: SurfaceTool = aw_warm_st if si_m % 2 == 0 else aw_jade_st
		var aw_dir_m: Vector3 = (sfwd * 2.85 - Vector3(0.0, 0.60, 0.0)).normalized()
		MRTerrain._add_oriented_box_mesh(aw_m, sp + sfwd * 0.15 + Vector3(0.0, 2.66, 0.0), aw_dir_m, sright, 2.92, 0.07, 3.85)
		interiors.get("places").block(sp, syaw, Vector3(3.4, 2.9, 2.4))
		interiors.call("place_prop", "br_common_counter#0", sp + sfwd * 0.72, syaw, 1.0, false, str(sd["id"]))
		if si_m % 2 == 0:
			interiors.call("place_prop", "br_common_wall_shelves#0", sp - sfwd * 0.95, syaw, 0.95, false, str(sd["id"]))

		var sgood: String = str(sd["good"])
		var hold_n := Node3D.new()
		hold_n.name = "MarketHold_" + str(sd["id"])
		hold_n.position = sp - sfwd * 0.35 + Vector3(0.0, 0.05, 0.0)
		interiors_root.add_child(hold_n)
		market_list.append({
			"id": str(sd["id"]),
			"pos": sp,
			"yaw": syaw,
			"good": sgood,
			"tribe": str(sd["tribe"]),
			"stock": 14.0 + float(si_m % 5) * 3.0,
			"price": float(base_prices.get(sgood, 6.0)),
			"base_price": float(base_prices.get(sgood, 6.0)),
			"hold_node": hold_n,
		})
		stats["market_stalls"] = int(stats["market_stalls"]) + 1
	interiors.set("market_stalls", market_list)

	# G. 18 `beast-riders.glb` Town Civic, Craft & Emergency Refuge Buildings!
	var civic_defs: Array = layout.get("town_civic_lots")
	var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
	var br_lots: Array = []
	for cv_v: Variant in civic_defs:
		var cv: Dictionary = cv_v
		var cpos: Vector3 = cv["pos"]
		var cyaw: float = float(cv["yaw"])
		var p_raw: String = str(cv["proto"]).split("#")[0]
		br_lots.append({
			"id": str(cv["id"]),
			"key": str(cv.get("kit", "beast-riders")) + ":" + p_raw,
			"v": 0,
			"x": cpos.x, "y": cpos.y, "z": cpos.z,
			"ry": cyaw,
		})
		interiors.call("register_civic_lot_sim_anchors", cv, interiors_root)
		var t_off: float = float(cv.get("totem_off", 6.8)) # the big venue pieces set theirs past their front wall
		MRArch._spawn_tlaai_totem_post(grp, mat_lib, cpos + Vector3(sin(cyaw) * t_off + cos(cyaw) * 4.2, 0.0, cos(cyaw) * t_off - sin(cyaw) * 4.2), str(cv["label"]), "quetzal", interiors.get("places"))
	town_br_city = br_city.build_plan({"lots": br_lots})
	town_br_city.name = "TownBeastRidersCivicPrecinct"
	town_root.add_child(town_br_city)
	MRArch._build_kit_lot_colliders(br_city, br_lots, town_br_city, interiors.get("places"))
	KratorMultikitCity.update_lighting(town_br_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
	stats["town_civic_lots"] = br_lots.size()

	# H. 16 Terrace Crop, Paddy, Orchard & Millipede-Pen Plots (`layout.town_plots`)
	var plots_arr: Array = layout.get("town_plots")
	for pl_v: Variant in plots_arr:
		var pl: Dictionary = pl_v
		var px_p: float = float(pl["x"])
		var py_p: float = float(pl["y"])
		var pz_p: float = float(pl["z"])
		var pw: float = float(pl["w"])
		var pd: float = float(pl["d"])
		var pry: float = float(pl["ry"])
		var pfwd := Vector3(sin(pry), 0.0, cos(pry))
		var pright := Vector3(cos(pry), 0.0, -sin(pry))
		var pmid := Vector3(px_p, py_p, pz_p)
		var pkind: String = str(pl["kind"])
		# Post-and-rail plot border leaving front open
		for sg_px: float in [-1.0, 1.0]:
			MRTerrain._add_oriented_box_mesh(timber_st, pmid + pright * (sg_px * pw * 0.5) + Vector3(0.0, 0.55, 0.0), pfwd, pright, pd, 0.09, 0.09)
		MRTerrain._add_oriented_box_mesh(timber_st, pmid - pfwd * (pd * 0.5) + Vector3(0.0, 0.55, 0.0), pright, pfwd, pw, 0.09, 0.09)
		if pkind == "paddy":
			MRTerrain._add_oriented_box_mesh(paddy_st, pmid + Vector3(0.0, 0.04, 0.0), pright, pfwd, pw - 1.2, 0.12, pd - 1.2)
		for r_row: int in range(4):
			var z_off: float = -pd * 0.36 + float(r_row) * (pd * 0.24)
			MRTerrain._add_oriented_box_mesh(crop_st, pmid + pfwd * z_off + Vector3(0.0, 0.42, 0.0), pright, pfwd, pw - 2.2, 0.72, 1.25)

	MRArch._commit_st(grp, "PalisadeTarredStakes", stake_st, mat_lib.get_mat("tarred_stake"), 1)
	MRArch._commit_st(grp, "PalisadeWallWalkPlanks", plank_st, mat_lib.get_mat("plank"), 1)
	MRArch._commit_st(grp, "PalisadeAndMarketTimbers", timber_st, mat_lib.get_mat("timber_dark"), 1)
	MRArch._commit_st(grp, "GateAndWatchWalls", wall_st, mat_lib.get_mat("wall_dark"), 1)
	MRArch._commit_st(grp, "WatchPostThatch", thatch_st, mat_lib.get_mat("thatch_warm"), 1, true, true)
	MRArch._commit_st(grp, "GatehouseShingles", shingle_st, mat_lib.get_mat("shingle_mahogany"), 1, true, true)
	MRArch._commit_st(grp, "TownLateriteRoads", road_st, mat_lib.get_mat("road_laterite"), 1)
	MRArch._commit_st(grp, "TerracePlotCrops", crop_st, mat_lib.get_mat("crop_leaf"), 1)
	MRArch._commit_st(grp, "TerracePlotPaddyMud", paddy_st, mat_lib.get_mat("paddy_mud"), 1)
	MRArch._commit_st(grp, "MarketAwningsWarm", aw_warm_st, mat_lib.get_mat("awning_striped_warm"), 1, false)
	MRArch._commit_st(grp, "MarketAwningsJade", aw_jade_st, mat_lib.get_mat("awning_striped_jade"), 1, false)
	MRArch._commit_st(grp, "GateBraziers", lan_st, mat_lib.get_mat("lantern_warm"), 1, false)


# ---------------------------------------------------------------------------
# 7. `Decal3D` Weathering Stains & `RainRippleSheet`s
# ---------------------------------------------------------------------------
func _build_decal_stains_and_rain_ripples(
	layout: RefCounted,
	mat_lib: RefCounted,
	towers_root: Node3D,
	town_root: Node3D
) -> void:
	var dec_grp := Node3D.new()
	dec_grp.name = "GirderDecalsAndRainRipples"
	town_root.add_child(dec_grp)

	var sky_dec_grp := Node3D.new()
	sky_dec_grp.name = "SkyRoostDecalsAndRainRipples"
	towers_root.add_child(sky_dec_grp)

	# 4 Capstan Lift Yards + 4 Palisade Gates: muddy beast/cart ruts, damp moss & rain-ripple sheets
	for lf_v: Variant in layout.get("lifts"):
		var lf: Dictionary = lf_v
		var p_lf := Vector3(float(lf["x"]) + float(lf["ox"]) * 7.5, 34.6, float(lf["z"]))
		_spawn_decal(dec_grp, mat_lib, "mud_ruts", p_lf, Vector3(6.5, 2.8, 12.0), 0.0, 0.85)
		_spawn_decal(dec_grp, mat_lib, "wet_moss", Vector3(float(lf["x"]), 34.6, float(lf["z"])), Vector3(7.0, 2.5, 7.0), 0.4, 0.72)
		_spawn_rain_ripple_disc(dec_grp, mat_lib, p_lf, 9.0)

	for gt_v: Variant in layout.get("palisade_gates"):
		var gt: Dictionary = gt_v
		var gp := Vector3(float(gt["x"]), 34.6, float(gt["z"]))
		_spawn_decal(dec_grp, mat_lib, "mud_ruts", gp, Vector3(7.2, 3.0, 16.0), float(gt["a"]), 0.86)
		_spawn_rain_ripple_disc(dec_grp, mat_lib, gp - Vector3(float(gt["nx"]), 0.0, float(gt["nz"])) * 10.0, 10.5)

	# Scrap-Iron Forge char/ash & oil stain + Market Plaza rain ripples
	_spawn_decal(dec_grp, mat_lib, "char_ash", Vector3(-120.0, 34.6, -32.0), Vector3(9.0, 2.8, 9.0), 0.2, 0.90)
	_spawn_rain_ripple_disc(dec_grp, mat_lib, Vector3(24.0, 34.6, 24.0), 14.0)
	_spawn_rain_ripple_disc(dec_grp, mat_lib, Vector3(-24.0, 34.6, -24.0), 14.0)

	# Sky-Roost Decks (`+180.2 m`) & Lower Tower Floors: damp moss, rust/oil stains & rain ripples
	for dp_v: Variant in layout.get("plats"):
		var dp: Dictionary = dp_v
		var dc := Vector3(float(dp["x"]), float(dp["y"]), float(dp["z"]))
		_spawn_decal(sky_dec_grp, mat_lib, "wet_moss", dc + Vector3(28.0, 0.0, 0.0), Vector3(6.8, 2.0, 6.8), 0.3, 0.68)
		_spawn_decal(sky_dec_grp, mat_lib, "wet_moss", dc + Vector3(-18.0, 0.0, 22.0), Vector3(6.2, 2.0, 6.2), 1.1, 0.65)
		_spawn_decal(sky_dec_grp, mat_lib, "char_ash", dc + Vector3(0.0, 0.0, -24.0), Vector3(5.5, 2.0, 5.5), 0.7, 0.60)
		_spawn_rain_ripple_disc(sky_dec_grp, mat_lib, dc + Vector3(-28.0, 0.0, 0.0), 10.0)

	for cv_d_i: int in range(mini(14, (layout.get("town_civic_lots") as Array).size())):
		var cv_d: Dictionary = (layout.get("town_civic_lots") as Array)[cv_d_i]
		var cp_d: Vector3 = cv_d["pos"]
		_spawn_decal(dec_grp, mat_lib, "wet_moss" if cv_d_i % 2 == 0 else "mud_ruts", cp_d + Vector3(3.5, 0.0, 3.5), Vector3(6.0, 2.4, 6.0), float(cv_d_i) * 0.5, 0.74)


func _spawn_decal(parent: Node3D, mat_lib: RefCounted, kind: String, pos: Vector3, size_v: Vector3, yaw_r: float = 0.0, energy: float = 0.88) -> void:
	var decal_tex: Dictionary = mat_lib.get("decal_tex")
	if not decal_tex.has(kind):
		return
	var dt: Dictionary = decal_tex[kind]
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
	dec.distance_fade_begin = 135.0
	dec.distance_fade_length = 45.0
	parent.add_child(dec)
	stats["decals_placed"] = int(stats.get("decals_placed", 0)) + 1


func _spawn_rain_ripple_disc(parent: Node3D, mat_lib: RefCounted, pos: Vector3, radius: float) -> void:
	var qm := QuadMesh.new()
	qm.size = Vector2(radius * 2.0, radius * 2.0)
	qm.orientation = PlaneMesh.FACE_Y
	var mi := MeshInstance3D.new()
	mi.mesh = qm
	mi.position = pos + Vector3(0.0, 0.032, 0.0)
	mi.material_override = mat_lib.call("get_mat", "rain_ripple_surface")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 155.0
	mi.visibility_range_end_margin = 20.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mi)
	stats["rain_ripple_sheets"] = int(stats.get("rain_ripple_sheets", 0)) + 1


func _spawn_indoor_omni(parent: Node3D, pos: Vector3, is_cool: bool, energy: float, rng: float, room_id: String = "", room_kind: String = "home") -> void:
	var ol := OmniLight3D.new()
	ol.position = pos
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
