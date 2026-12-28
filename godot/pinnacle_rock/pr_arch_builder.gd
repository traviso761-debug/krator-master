extends "res://girder/gi_arch_builder.gd"
## Builds Pinnacle Rock (`Tsé-Íí'áh`) on the station's own plan (`settlements/pinnacle-rock`, exported by its
## `tools/export_plan.py` to `res://data/pinnacle_rock/plan.json`, read by `pr_plan.gd`):
##   1. The rock as KSTACKS laid it: the mesa, the Garden's mesa and the Heart drawn to their plan rims (the caps as rings
##      out to the rim), the seven spurs, ten fins, sixteen Garden pinnacles and the shrine rock at their plan beds.
##   2. The Deep Root Sanctuary under the precinct the plan keeps clear (a Godot-native walkable hall, no plan id yet).
##   3. The roosts (PRR.plan): 31 decks between their own inner and outer edges on struts, 173 stalls, the climbs, the
##      keepers' shelters, 4 rope bridges, the 2 lifts (working `AnimatableBody3D` cages, booms to the capstans), the
##      Stair's treads down the south nose and the Garden's three ascents.
##   4. Every kit building the plan lays, from its own pack (824: the town's 522 lots, the Garden's houses and rock-cut
##      stores, 12 farmhouses, the palisade's gates and posts, the 18 bands' tents and pens), with the round Tajug hall
##      at the hall's lot; the 625 field cells on the drawn ground and the palisade's runs.

const PRPlan := preload("res://pinnacle_rock/pr_plan.gd")


func build_all(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	mesa_root: Node3D,
	town_root: Node3D,
	interiors_root: Node3D
) -> void:
	_rng_state = 750001
	canopy_door_rig = KratorKitDoors.create_rig(mesa_root, "PinnacleDoors")

	var lights_grp := Node3D.new()
	lights_grp.name = "PinnacleLights"
	mesa_root.add_child(lights_grp)

	_build_three_tier_mesa_fins_spires_and_cavern(layout, mat_lib, interiors, mesa_root, interiors_root, lights_grp)
	_build_roost_rings_bridges_stair_and_lifts(layout, mat_lib, interiors, mesa_root, interiors_root, lights_grp)
	_build_tajug_assembly_hall(layout, mat_lib, interiors, town_root, interiors_root, lights_grp)
	_build_mesa_dwellings_civic_and_floor_terraces(layout, mat_lib, interiors, town_root, interiors_root, lights_grp)
	_build_pinnacle_decals_and_rain_ripples(layout, mat_lib, town_root)

	KratorKitDoors.set_all_open(canopy_door_rig, 0.88, true)
	var c_doors: int = (canopy_door_rig.get("doors", []) as Array).size()
	var br_doors: int = 0
	if town_br_city != null and town_br_city.has_meta("door_rig"):
		br_doors = ((town_br_city.get_meta("door_rig") as Dictionary).get("doors", []) as Array).size()
	stats["doors_total"] = c_doors + br_doors


func step_architecture(dt: float, cam_pos: Vector3, sun_alt_rad: float, time_sec: float, lighting_off: bool = false) -> void:
	_step_working_lifts(dt)
	KratorKitDoors.tick(canopy_door_rig, dt)
	if town_br_city != null and cam_pos.y < 520.0:
		KratorMultikitCity.update_doors(town_br_city, dt)

	_light_tick_acc += dt
	if _light_tick_acc < 0.12:
		return
	_light_tick_acc = 0.0

	if town_br_city != null and cam_pos.y < 560.0:
		var br_mode: String = KratorKitLighting.MODE_OFF if lighting_off else KratorKitLighting.MODE_TRADITIONAL
		KratorMultikitCity.update_lighting(town_br_city, cam_pos, sun_alt_rad, br_mode, time_sec)

	var night_k: float = 0.0 if lighting_off else clampf((0.25 - sun_alt_rad) / 0.35, 0.0, 1.0)
	for ol: OmniLight3D in _indoor_lights:
		if not is_instance_valid(ol):
			continue
		var occ_k: float = float(ol.get_meta("occ_lit", 1.0))
		var day_indoor_k: float = maxf(0.32, night_k) if occ_k > 0.05 else 0.0
		var d: float = ol.global_position.distance_to(cam_pos)
		var vis: bool = (not lighting_off) and occ_k > 0.04 and d < 115.0
		ol.visible = vis
		if vis:
			var fade: float = 1.0 - clampf((d - 78.0) / 37.0, 0.0, 1.0)
			ol.light_energy = float(ol.get_meta("base_energy", 1.20)) * fade * occ_k * day_indoor_k

	for ll: OmniLight3D in _lantern_lights:
		if not is_instance_valid(ll):
			continue
		var d2: float = ll.global_position.distance_to(cam_pos)
		var vis2: bool = (night_k > 0.04) and d2 < 145.0
		ll.visible = vis2
		if vis2:
			var fade2: float = (1.0 - clampf((d2 - 96.0) / 49.0, 0.0, 1.0)) * night_k
			ll.light_energy = float(ll.get_meta("base_energy", 1.25)) * fade2


# ---------------------------------------------------------------------------
# 1. 3-Tier Cross-Bedded Red Sandstone Mesa (`+250 m`, `+305 m`, `+415 m`),
#    7 Buttress Spurs, 10 Rim Fins, 16 Spires & Subterranean Deep Root Cavern!
# ---------------------------------------------------------------------------
func _build_three_tier_mesa_fins_spires_and_cavern(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	mesa_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var grp := Node3D.new()
	grp.name = "PinnacleThreeTierMesa"
	mesa_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "MesaBedrockStaticBody"
	grp.add_child(col_sb)

	var cliff_st := SurfaceTool.new();   cliff_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cap_st := SurfaceTool.new();     cap_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cavern_st := SurfaceTool.new();  cavern_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mono_st := SurfaceTool.new();    mono_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var road_st := SurfaceTool.new();    road_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var root_st := SurfaceTool.new();    root_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var cav: Dictionary = layout.get("deep_root_cavern")
	var cav_c: Vector3 = cav["center"]
	var sky_r: float = float(cav["skylight_r"])
	# the main top is open where the Deep Root passes up through it: over the light well (a collar of slickrock round
	# it) and, hidden under the Garden's mesa, where the passage turns down round its newel through the top's level
	var well_c: Vector2 = cav["well_c"]
	var cap_holes: Array = [[well_c, 12.0], [cav["spiral_c"] as Vector2, float(cav["spiral_r"]) + 3.6]]
	var in_hole := func(x: float, z: float) -> bool:
		for h_v: Variant in cap_holes:
			if Vector2(x, z).distance_to((h_v as Array)[0] as Vector2) < float((h_v as Array)[1]):
				return true
		return false

	# A. Tier 1 — Main Mesa (`y = 20..250 m`, `rx = 330, rz = 465`, `144` segs):
	#    7 differentially weathered sandstone cliff & 40°-stepped rim-shoulder beds (`KSTACKS` `shoulder: {h: 28, back: 24}`),
	#    vertical Monument-Valley joint flutes, recessed shale partings (`COLOR.r` AO), and 45° beveled rim benches!
	var y_top: float = 250.0
	var mesa_beds: Array = [
		# [y0, y1, s_bot, s_top, notch_k, chamf_k, flute_amp, seed_f]
		[ 20.0,  68.0, 1.150, 1.105, 0.985, 0.010, 0.018, 1.1],
		[ 68.0, 116.0, 1.095, 1.068, 0.982, 0.010, 0.022, 2.3],
		[116.0, 162.0, 1.058, 1.042, 0.980, 0.010, 0.024, 3.7],
		[162.0, 206.0, 1.034, 1.024, 0.980, 0.010, 0.022, 5.1],
		[206.0, 224.0, 1.018, 1.014, 0.982, 0.012, 0.016, 6.4],
		[224.0, 238.0, 1.010, 1.006, 0.984, 0.012, 0.010, 7.9],
		[238.0, 250.0, 1.003, 1.000, 0.988, 0.008, 0.000, 9.2],
	]
	# the outline is the station's own (KSTACKS' rim, PRPlan): the tier is drawn at unit half-axes with the rim's radius as
	# its lobe, so the plateau's edge is the plan's to the centimetre and the town's rim band stands where the plan put it
	var mesa_b: Dictionary = PRPlan.body("mesa")
	var mesa_c: Vector2 = PRPlan.top_centre(mesa_b)
	_emit_sculpted_mesa_tier(
		cliff_st, cap_st, col_sb,
		mesa_c.x, mesa_c.y, 1.0, 1.0, mesa_beds, 240, 26,
		func(a: float) -> float: return PRPlan.rim_r(mesa_b, a),
		false, {}, null,
		# the lifts stand in the open: a slot is cut for each into the wall's foot, open above, where the wall lies back
		(layout.get("lifts") as Array).map(func(lf: Dictionary) -> Dictionary: return {
			"p": Vector3(float(lf["x"]), float(lf["y0"]), float(lf["z"])), "out": Vector3(float(lf["ox"]), 0.0, float(lf["oz"])).normalized(), "hw": 5.2, "back": 4.2})
	)

	# THE TOP'S CAP, out to the plan's rim exactly: the outline is a radius per angle from the top's centre (KSTACKS' rim), so
	# the cap is drawn as rings from the centre to the rim (no square cells stopping short of a curved edge), open over the
	# Deep Root's light-well; its floor is boxes filling the outline row by row
	cap_st.set_color(Color.WHITE)
	var n_ang: int = 240
	var n_ring: int = 40
	var cap_pts: Array = []
	for k_r: int in range(n_ring + 1):
		var f_r: float = float(k_r) / float(n_ring)
		var row_r: Array = []
		for i_a: int in range(n_ang):
			var a_c: float = float(i_a) / float(n_ang) * TAU
			var r_c: float = PRPlan.rim_r(mesa_b, a_c) * f_r
			row_r.append(Vector3(mesa_c.x + cos(a_c) * r_c, y_top, mesa_c.y + sin(a_c) * r_c))
		cap_pts.append(row_r)
	for k_r2: int in range(n_ring):
		for i_a2: int in range(n_ang):
			var j_a: int = (i_a2 + 1) % n_ang
			var q00: Vector3 = cap_pts[k_r2][i_a2]
			var q10: Vector3 = cap_pts[k_r2][j_a]
			var q11: Vector3 = cap_pts[k_r2 + 1][j_a]
			var q01: Vector3 = cap_pts[k_r2 + 1][i_a2]
			var qm: Vector3 = (q00 + q10 + q11 + q01) * 0.25
			if in_hole.call(qm.x, qm.z):
				continue
			# same turning as the cells it replaces (p00, p01, p11, p10: their first edges cross to +y)
			_emit_rock_quad_ao(cap_st, q00, Vector3.UP, Vector2(q00.x * 0.1, q00.z * 0.1), 1.0, q10, Vector3.UP, Vector2(q10.x * 0.1, q10.z * 0.1), 1.0, q11, Vector3.UP, Vector2(q11.x * 0.1, q11.z * 0.1), 1.0, q01, Vector3.UP, Vector2(q01.x * 0.1, q01.z * 0.1), 1.0)
	var cell_c: float = 4.0
	for iz_c: int in range(int(-620.0 / cell_c), int(620.0 / cell_c)):
		var zc: float = (float(iz_c) + 0.5) * cell_c
		var run0: float = NAN
		for ix_c: int in range(int(-440.0 / cell_c), int(440.0 / cell_c) + 1):
			var xc: float = (float(ix_c) + 0.5) * cell_c
			var inside: bool = ix_c < int(440.0 / cell_c) and float(layout.call("mesa_norm_r", xc, zc)) < 0.99 and not in_hole.call(xc, zc)
			if inside and is_nan(run0):
				run0 = xc - 0.5 * cell_c
			elif not inside and not is_nan(run0):
				var x_b: float = xc - 0.5 * cell_c
				MRTerrain._add_oriented_box_collider(col_sb, Vector3(0.5 * (run0 + x_b), y_top - 0.45, zc), Vector3.RIGHT, Vector3.BACK, x_b - run0, 0.90, cell_c + 0.05)
				run0 = NAN

	# the collar round the light well (sky_r .. 22 m: past every cap quad the well's opening skips) and its curb; the ring of twelve standing stones as the station set them
	var n_sky_seg: int = 24
	for si_s: int in range(n_sky_seg):
		var as0: float = float(si_s) / float(n_sky_seg) * TAU
		var as1: float = float(si_s + 1) / float(n_sky_seg) * TAU
		var r_in_s: float = sky_r
		var r_out_s: float = 22.0
		var s00 := Vector3(well_c.x + cos(as0) * r_in_s, y_top + 0.02, well_c.y + sin(as0) * r_in_s)
		var s10 := Vector3(well_c.x + cos(as1) * r_in_s, y_top + 0.02, well_c.y + sin(as1) * r_in_s)
		var s11 := Vector3(well_c.x + cos(as1) * r_out_s, y_top + 0.02, well_c.y + sin(as1) * r_out_s)
		var s01 := Vector3(well_c.x + cos(as0) * r_out_s, y_top + 0.02, well_c.y + sin(as0) * r_out_s)
		_emit_rock_quad_ao(cap_st, s00, Vector3.UP, Vector2(0, 0), 0.85, s10, Vector3.UP, Vector2(1, 0), 0.85, s11, Vector3.UP, Vector2(1, 1), 1.0, s01, Vector3.UP, Vector2(0, 1), 1.0)
		var srad_d := Vector3(cos(0.5 * (as0 + as1)), 0.0, sin(0.5 * (as0 + as1)))
		var stan_d := Vector3(-srad_d.z, 0.0, srad_d.x)
		var smid_s: Vector3 = (s00 + s10 + s11 + s01) * 0.25
		MRTerrain._add_oriented_box_collider(col_sb, smid_s - Vector3(0.0, 0.35, 0.0), srad_d, stan_d, r_out_s - r_in_s, 0.72, s01.distance_to(s11) + 0.4)
		MRTerrain._add_oriented_box_mesh(mono_st, (s00 + s10) * 0.5 + Vector3(0.0, 0.38, 0.0), stan_d, srad_d, s00.distance_to(s10) + 0.1, 0.76, 0.45)
		MRTerrain._add_oriented_box_collider(col_sb, (s00 + s10) * 0.5 + Vector3(0.0, 0.38, 0.0), stan_d, srad_d, s00.distance_to(s10) + 0.1, 0.76, 0.45)
	for stn_v: Variant in (cav["stones"] as Array):
		var stn: Dictionary = stn_v
		var ry_n: float = float(stn.get("ry", 0.0))
		var ax_n := Vector3(cos(ry_n), 0.0, -sin(ry_n))
		var st_p := Vector3(float(stn["x"]), y_top, float(stn["z"]))
		var h_n: float = float(stn.get("h", 4.0))
		MRTerrain._add_oriented_box_mesh(mono_st, st_p + Vector3(0.0, h_n * 0.5 - 0.3, 0.0), Vector3.UP, ax_n, h_n + 0.6, float(stn.get("w", 1.2)), float(stn.get("d", 0.7)))
		MRTerrain._add_oriented_box_collider(col_sb, st_p + Vector3(0.0, h_n * 0.5 - 0.3, 0.0), Vector3.UP, ax_n, h_n + 0.6, float(stn.get("w", 1.2)), float(stn.get("d", 0.7)))

	# 7 Stepped Sandstone Wall Buttress Spurs (`mesa_spurs` — fluted multi-bed cliff buttes, zero cones!)
	var spur_idx: int = 0
	for sp_v: Variant in layout.get("mesa_spurs"):
		var sp_d: Dictionary = sp_v
		var sp_y0: float = float(layout.call("raw_terrain_h", float(sp_d["x"]), float(sp_d["z"]), false)) - 6.0
		_emit_sculpted_sandstone_stack(
			cliff_st, cap_st, col_sb,
			float(sp_d["x"]), float(sp_d["z"]), sp_y0, float(sp_d["h"]) - sp_y0,
			float(sp_d["rx"]), float(sp_d["rz"]), float(sp_d["ry"]),
			2.1, "butte", 2500 + spur_idx, 36
		)
		spur_idx += 1

	# B. Tier 2 (`Garden's Mesa`, `+305 m`, `96` segs) & Tier 3 (`The Heart`, `+415 m`, `72` segs) —
	#    Multi-bed fluted & gullied Navajo sandstone mesas with stepped rim shoulders & dark parting notches!
	var garden_beds: Array = [
		[248.8, 261.0, 1.095, 1.068, 0.955, 0.022, 0.042, 11.2],
		[261.0, 275.0, 1.054, 1.038, 0.952, 0.024, 0.048, 13.7],
		[275.0, 288.0, 1.028, 1.018, 0.954, 0.024, 0.044, 15.9],
		[288.0, 297.5, 1.012, 1.006, 0.962, 0.022, 0.028, 18.4],
		[297.5, 305.0, 1.003, 1.000, 0.972, 0.016, 0.000, 21.1],
	]
	var gm_b: Dictionary = PRPlan.body("garden-mesa")
	var gm_c: Vector2 = PRPlan.top_centre(gm_b)
	var door_p: Vector3 = cav["portal_pos"]
	var door_n: Vector2 = cav["door_n"]
	_emit_sculpted_mesa_tier(
		cliff_st, cap_st, col_sb,
		gm_c.x, gm_c.y, 1.0, 1.0, garden_beds, 160, 18,
		func(a: float) -> float: return PRPlan.rim_r(gm_b, a),
		true,
		# the Deep Root's door is cut through this wall (the carved face stands round it)
		{"p": Vector2(door_p.x, door_p.z), "n": door_n, "hw": 6.8, "y1": door_p.y + 8.0},
		interiors.get("places")
	)

	var heart_beds: Array = [
		[303.8, 322.0, 1.135, 1.098, 0.942, 0.028, 0.068, 31.4],
		[322.0, 342.0, 1.080, 1.058, 0.938, 0.028, 0.075, 33.8],
		[342.0, 362.0, 1.044, 1.032, 0.940, 0.028, 0.072, 36.1],
		[362.0, 381.0, 1.022, 1.015, 0.944, 0.026, 0.062, 38.9],
		[381.0, 398.0, 1.010, 1.006, 0.952, 0.024, 0.042, 41.5],
		[398.0, 415.0, 1.003, 1.000, 0.965, 0.018, 0.000, 44.2],
	]
	var hm_b: Dictionary = PRPlan.body("heart-mesa")
	var hm_c: Vector2 = PRPlan.top_centre(hm_b)
	_emit_sculpted_mesa_tier(
		cliff_st, cap_st, col_sb,
		hm_c.x, hm_c.y, 1.0, 1.0, heart_beds, 96, 14,
		func(a: float) -> float: return PRPlan.rim_r(hm_b, a),
		true
	)

	# C. 10 Sculpted Sandstone Rim Fins (`PR.FINS` — rounded superellipse blades, 7 eroded beds, flutes & domed crests!),
	#    Balanced Hoodoo Shrine Rock, and 16 Sculpted Garden Pinnacles (`spire` + `balanced` + `fin`)!
	var stack_talus_xfs: Array[Transform3D] = []
	var fin_idx: int = 0
	for fn_v: Variant in layout.get("rim_fins"):
		var fn: Dictionary = fn_v
		var fx: float = float(fn["x"])
		var fz: float = float(fn["z"])
		var flen: float = float(fn["L"])
		var fw: float = float(fn["w"])
		var fh: float = float(fn["H"])
		var fin_yaw: float = float(fn["ry"])
		var rx_f: float = float(fn["rx"])
		var rz_f: float = maxf(5.5, float(fn["rz"]))
		_emit_sculpted_sandstone_stack(
			cliff_st, cap_st, col_sb,
			fx, fz, 248.8, fh + 1.2,
			rx_f, rz_f, fin_yaw,
			2.45, "fin", 2200 + fin_idx, 42
		)
		_append_stack_foot_talus(stack_talus_xfs, fx, 250.0, fz, rx_f, rz_f, fin_yaw, 2200 + fin_idx, 7)
		fin_idx += 1

	var srk: Dictionary = layout.get("shrine_rock")
	if not srk.is_empty():
		var srx: float = float(srk["x"]); var srz: float = float(srk["z"])
		_emit_sculpted_sandstone_stack(
			cliff_st, cap_st, col_sb,
			srx, srz, 248.8, float(srk["H"]) + 1.2,
			float(srk["rx"]), float(srk["rz"]), float(srk["ry"]),
			2.0, "balanced", 2400, 36
		)
		_append_stack_foot_talus(stack_talus_xfs, srx, 250.0, srz, 10.0, 9.5, 0.35, 2400, 6)

	var g_idx: int = 0
	for gsp_v: Variant in layout.get("garden_spires"):
		var gsp: Dictionary = gsp_v
		var gx_s: float = float(gsp["x"])
		var gz_s: float = float(gsp["z"])
		var gy0: float = float(gsp["y0"])
		var gh_s: float = float(gsp["H"])
		var gr_s: float = float(gsp["r"])
		var has_ring_s: bool = bool(gsp["has_roost_ring"])
		var skind: String = str(gsp["kind"])
		var rx_g: float = float(gsp["rx"])
		var rz_g: float = float(gsp["rz"])
		var sq_g: float = 2.35 if skind == "fin" else 2.05
		var gyaw: float = float(gsp["ry"])
		_emit_sculpted_sandstone_stack(
			cliff_st, cap_st, col_sb,
			gx_s, gz_s, gy0 - 1.2, gh_s + 1.2,
			rx_g, rz_g, gyaw,
			sq_g, skind, 2300 + g_idx, 38
		)
		_append_stack_foot_talus(stack_talus_xfs, gx_s, gy0, gz_s, rx_g, rz_g, gyaw, 2300 + g_idx, 8)
		g_idx += 1

	# D. THE DEEP ROOT as the station cuts it (PRD.plan): the passage leg by leg, then the hall
	_build_deep_root(cav, cavern_st, root_st, col_sb, grp, mat_lib, lights_grp)

	# E. The town's streets and the Garden's paths as the station laid them (PRT.plan, PRG.plan), and the Garden's ascents
	var P: Dictionary = PRPlan.plan()
	for wset: Array in [[((P.get("town", {}) as Dictionary).get("ways", []) as Array), 250.05], [((P.get("garden", {}) as Dictionary).get("ways", []) as Array), 305.05]]:
		for w_v: Variant in (wset[0] as Array):
			var W: Dictionary = w_v
			var ww: float = clampf(float(W.get("w", 3.0)), 1.6, 9.0)
			var wpts: Array = W.get("pts", [])
			for i_w: int in range(1, wpts.size()):
				var q0: Array = wpts[i_w - 1]
				var q1: Array = wpts[i_w]
				var p0_w := Vector3(float(q0[0]), float(wset[1]), float(q0[1]))
				var p1_w := Vector3(float(q1[0]), float(wset[1]), float(q1[1]))
				var dv_w: Vector3 = p1_w - p0_w
				if dv_w.length() < 0.2:
					continue
				MRTerrain._add_oriented_box_mesh(road_st, (p0_w + p1_w) * 0.5, dv_w.normalized(), Vector3(-dv_w.z, 0.0, dv_w.x).normalized(), dv_w.length() + 0.3, 0.10, ww)

	for gst_v: Variant in layout.get("garden_stairs"):
		var gst: Dictionary = gst_v
		_emit_tread_way(mono_st, col_sb, gst["pts"] as Array[Vector3], float(gst["w"]))

	# Strewn fallen beveled red-sandstone talus boulders round the mesa foot & stack bases (`mr = 1.05..1.28` + `stack_talus_xfs`)
	var talus_xfs: Array[Transform3D] = []
	talus_xfs.append_array(stack_talus_xfs)
	for ti_b: int in range(130):
		var ta_b: float = float(ti_b) / 130.0 * TAU + _rr(-0.02, 0.02)
		if absf(sin(ta_b)) > 0.94:
			continue # keep North Lift & South Stair approaches clear!
		var mr_b: float = _rr(1.06, 1.27)
		var rim_b: float = PRPlan.rim_r(PRPlan.body("mesa"), ta_b)
		var bx_t: float = cos(ta_b) * rim_b * mr_b
		var bz_t: float = sin(ta_b) * rim_b * mr_b
		var by_t: float = float(layout.call("terrain_h", bx_t, bz_t)) - 0.35
		var bsc: float = _rr(1.8, 5.4)
		talus_xfs.append(Transform3D(Basis(Vector3.UP, _rr(0.0, TAU)).scaled(Vector3(bsc, bsc * 0.68, bsc * 0.86)), Vector3(bx_t, by_t, bz_t)))
	if not talus_xfs.is_empty():
		var bm_t: ArrayMesh = MRMaterials.make_chamfered_box_mesh(Vector3(1.35, 1.05, 1.25), 0.24)
		var mm_t := MultiMesh.new()
		mm_t.transform_format = MultiMesh.TRANSFORM_3D
		mm_t.mesh = bm_t
		mm_t.instance_count = talus_xfs.size()
		for i_tb: int in range(talus_xfs.size()):
			mm_t.set_instance_transform(i_tb, talus_xfs[i_tb])
		var mmi_t := MultiMeshInstance3D.new()
		mmi_t.name = "MesaTalusBoulders"
		mmi_t.multimesh = mm_t
		mmi_t.material_override = mat_lib.get_mat("mesa_sandstone")
		grp.add_child(mmi_t)

	cliff_st.generate_tangents()
	cap_st.generate_tangents()
	MRArch._commit_st(grp, "MesaCrossBeddedCliffs", cliff_st, mat_lib.get_mat("mesa_sandstone"), 1)
	MRArch._commit_st(grp, "MesaSlickrockCaps", cap_st, mat_lib.get_mat("mesa_cap_slickrock"), 1)
	MRArch._commit_st(grp, "DeepRootCavernStone", cavern_st, mat_lib.get_mat("cavern_sandstone"), 3)
	MRArch._commit_st(grp, "StandingStonesAndStairs", mono_st, mat_lib.get_mat("mesa_cut_ashlar"), 1)
	MRArch._commit_st(grp, "MesaAvenuePaving", road_st, mat_lib.get_mat("road_laterite"), 1)
	MRArch._commit_st(grp, "DeepRootHangingRoots", root_st, mat_lib.get_mat("bark_deadwood"), 3)
	stats["towers_built"] = 3


# ---------------------------------------------------------------------------
# Smooth-Normal, Vertex-AO, Fluted & Multi-Bed Navajo Sandstone Builders (`KSTACKS` Parity)
# ---------------------------------------------------------------------------
static func _emit_rock_tri_ao(
	st: SurfaceTool,
	p0: Vector3, n0: Vector3, uv0: Vector2, ao0: float,
	p1: Vector3, n1: Vector3, uv1: Vector2, ao1: float,
	p2: Vector3, n2: Vector3, uv2: Vector2, ao2: float,
	out_hint: Vector3
) -> void:
	var cr: Vector3 = (p1 - p0).cross(p2 - p0)
	if cr.dot(out_hint) <= 0.0:
		st.set_color(Color(ao0, ao0, ao0, 1.0)); st.set_normal(n0); st.set_uv(uv0); st.set_uv2(Vector2.ZERO); st.add_vertex(p0)
		st.set_color(Color(ao1, ao1, ao1, 1.0)); st.set_normal(n1); st.set_uv(uv1); st.set_uv2(Vector2.ZERO); st.add_vertex(p1)
		st.set_color(Color(ao2, ao2, ao2, 1.0)); st.set_normal(n2); st.set_uv(uv2); st.set_uv2(Vector2.ZERO); st.add_vertex(p2)
	else:
		st.set_color(Color(ao0, ao0, ao0, 1.0)); st.set_normal(n0); st.set_uv(uv0); st.set_uv2(Vector2.ZERO); st.add_vertex(p0)
		st.set_color(Color(ao2, ao2, ao2, 1.0)); st.set_normal(n2); st.set_uv(uv2); st.set_uv2(Vector2.ZERO); st.add_vertex(p2)
		st.set_color(Color(ao1, ao1, ao1, 1.0)); st.set_normal(n1); st.set_uv(uv1); st.set_uv2(Vector2.ZERO); st.add_vertex(p1)


static func _emit_rock_quad_ao(
	st: SurfaceTool,
	p00: Vector3, n00: Vector3, uv00: Vector2, ao00: float,
	p10: Vector3, n10: Vector3, uv10: Vector2, ao10: float,
	p11: Vector3, n11: Vector3, uv11: Vector2, ao11: float,
	p01: Vector3, n01: Vector3, uv01: Vector2, ao01: float
) -> void:
	var hint: Vector3 = (n00 + n10 + n11 + n01).normalized()
	if hint.length_squared() < 1e-4:
		hint = Vector3.UP
	_emit_rock_tri_ao(st, p00, n00, uv00, ao00, p10, n10, uv10, ao10, p11, n11, uv11, ao11, hint)
	_emit_rock_tri_ao(st, p00, n00, uv00, ao00, p11, n11, uv11, ao11, p01, n01, uv01, ao01, hint)


static func _emit_ring_strip_smooth(
	st: SurfaceTool,
	ring_lo: PackedVector3Array,
	ring_hi: PackedVector3Array,
	cx: float,
	cz: float,
	ao_lo: float,
	ao_hi: float,
	up_tilt_lo: float,
	up_tilt_hi: float,
	v_lo: float,
	v_hi: float,
	skip: Callable = Callable(),
	slots: Array = []
) -> void:
	var n: int = ring_lo.size()
	var nrms_lo := PackedVector3Array(); nrms_lo.resize(n)
	var nrms_hi := PackedVector3Array(); nrms_hi.resize(n)
	for i: int in range(n):
		var ip: int = (i - 1 + n) % n
		var inx: int = (i + 1) % n
		var tan_lo: Vector3 = ring_lo[inx] - ring_lo[ip]
		var out_lo := Vector3(tan_lo.z, 0.0, -tan_lo.x)
		if out_lo.dot(Vector3(ring_lo[i].x - cx, 0.0, ring_lo[i].z - cz)) < 0.0:
			out_lo = -out_lo
		out_lo = out_lo.normalized()
		var slp_v: Vector3 = ring_hi[i] - ring_lo[i]
		var rad_drop: float = Vector2(ring_lo[i].x - cx, ring_lo[i].z - cz).length() - Vector2(ring_hi[i].x - cx, ring_hi[i].z - cz).length()
		var auto_up: float = clampf(rad_drop / maxf(0.35, absf(slp_v.y)), -0.55, 1.35)
		nrms_lo[i] = (out_lo + Vector3.UP * (auto_up * 0.45 + up_tilt_lo)).normalized()
		nrms_hi[i] = (out_lo + Vector3.UP * (auto_up * 0.45 + up_tilt_hi)).normalized()

	for i2: int in range(n):
		var j2: int = (i2 + 1) % n
		var u0: float = float(i2) / float(n) * 16.0
		var u1: float = float(i2 + 1) / float(n) * 16.0
		if skip.is_valid() and bool(skip.call((ring_lo[i2] + ring_lo[j2] + ring_hi[j2] + ring_hi[i2]) * 0.25)):
			continue
		var hit: Array = slots.filter(func(s: Dictionary) -> bool: return _slot_near(s, [ring_lo[i2], ring_lo[j2], ring_hi[j2], ring_hi[i2]]))
		if not hit.is_empty():
			var c00 := [ring_lo[i2], nrms_lo[i2], Vector2(u0, v_lo), ao_lo]
			var c11 := [ring_hi[j2], nrms_hi[j2], Vector2(u1, v_hi), ao_hi]
			_emit_round_slot(st, [c00, [ring_lo[j2], nrms_lo[j2], Vector2(u1, v_lo), ao_lo], c11], hit[0])
			_emit_round_slot(st, [c00, c11, [ring_hi[i2], nrms_hi[i2], Vector2(u0, v_hi), ao_hi]], hit[0])
			continue
		_emit_rock_quad_ao(
			st,
			ring_lo[i2], nrms_lo[i2], Vector2(u0, v_lo), ao_lo,
			ring_lo[j2], nrms_lo[j2], Vector2(u1, v_lo), ao_lo,
			ring_hi[j2], nrms_hi[j2], Vector2(u1, v_hi), ao_hi,
			ring_hi[i2], nrms_hi[i2], Vector2(u0, v_hi), ao_hi
		)


## a slot in a wall is {p: its middle at the ground, out: which way it opens, hw: half its breadth, back: how far behind p it goes}; from its sides and its
## back in, as planes (n, d) with n.x < d inside
static func _slot_planes(slot: Dictionary) -> Array[Plane]:
	var o: Vector3 = slot["out"]
	var n := Vector3(-o.z, 0.0, o.x)
	var p: Vector3 = slot["p"]
	return [Plane(n, n.dot(p) + float(slot["hw"])), Plane(-n, -n.dot(p) + float(slot["hw"])), Plane(-o, -o.dot(p) + float(slot["back"]))]


static func _slot_near(slot: Dictionary, quad: Array) -> bool:
	return _slot_planes(slot).all(func(pl: Plane) -> bool: return quad.any(func(q: Vector3) -> bool: return pl.distance_to(q) < 0.0))


## a triangle of the wall (its corners [point, normal, uv, ao]) but for what lies in the slot; from the cut edges the slot's own walls go in to its back and
## down to its floor. Their faces are kept in slot.faces, for the collider
static func _emit_round_slot(st: SurfaceTool, tri: Array, slot: Dictionary) -> void:
	var planes := _slot_planes(slot)
	var hint: Vector3 = tri[0][1] + tri[1][1] + tri[2][1]
	var inside: Array = tri
	for pl: Plane in planes:
		var keep := []
		var rest := []
		for i: int in inside.size():
			var a: Array = inside[i]
			var b: Array = inside[(i + 1) % inside.size()]
			var da: float = pl.distance_to(a[0])
			var db: float = pl.distance_to(b[0])
			(keep if da >= 0.0 else rest).append(a)
			if (da >= 0.0) != (db >= 0.0):
				var t: float = da / (da - db)
				var c := [a[0].lerp(b[0], t), a[1].lerp(b[1], t).normalized(), a[2].lerp(b[2], t), lerpf(a[3], b[3], t)]
				keep.append(c)
				rest.append(c)
		for k: int in range(1, keep.size() - 1):
			_emit_rock_tri_ao(st, keep[0][0], keep[0][1], keep[0][2], keep[0][3], keep[k][0], keep[k][1], keep[k][2], keep[k][3],
				keep[k + 1][0], keep[k + 1][1], keep[k + 1][2], keep[k + 1][3], hint)
		inside = rest
	var floor_y: float = slot["p"].y - 2.0
	var faces: PackedVector3Array = slot.get("faces", PackedVector3Array())
	for i2: int in inside.size():
		var p: Vector3 = inside[i2][0]
		var q: Vector3 = inside[(i2 + 1) % inside.size()][0]
		for w: int in 3:
			if absf(planes[w].distance_to(p)) > 0.002 or absf(planes[w].distance_to(q)) > 0.002 or p.distance_to(q) < 0.01 or maxf(p.y, q.y) < floor_y:
				continue
			var p2 := Vector3(p.x, floor_y, p.z) if w == 2 else planes[2].project(p)
			var q2 := Vector3(q.x, floor_y, q.z) if w == 2 else planes[2].project(q)
			var nrm: Vector3 = -planes[w].normal
			var along := Vector3(-nrm.z, 0.0, nrm.x)
			var uv := func(v: Vector3) -> Vector2: return Vector2(v.dot(along) * 0.0046, v.y * 0.16)          # (the beds go on round the corner)
			_emit_rock_quad_ao(st, p, nrm, uv.call(p), 0.9, q, nrm, uv.call(q), 0.9, q2, nrm, uv.call(q2), 0.62, p2, nrm, uv.call(p2), 0.62)
			faces.append_array([p, q, q2, p, q2, p2])
	slot["faces"] = faces


static func _emit_bed_step_ledge(
	st: SurfaceTool,
	ring_prev: PackedVector3Array,
	ring_next: PackedVector3Array,
	cx: float,
	cz: float,
	v_uv: float
) -> void:
	# Watertight horizontal/sloped parting step between consecutive sandstone beds:
	# faces +UP (`ao = 0.88 -> 0.46`) where the upper bed steps inward (ledge), and
	# faces -UP (`ao = 0.44 -> 0.36`) where the upper bed overhangs outward (hoodoo soffit),
	# eliminating all backface-culled sky slivers from both above and below!
	var n: int = ring_prev.size()
	for i: int in range(n):
		var j: int = (i + 1) % n
		var p0: Vector3 = ring_prev[i]
		var p1: Vector3 = ring_prev[j]
		var q1: Vector3 = ring_next[j]
		var q0: Vector3 = ring_next[i]
		var r_prev: float = 0.5 * (Vector2(p0.x - cx, p0.z - cz).length() + Vector2(p1.x - cx, p1.z - cz).length())
		var r_next: float = 0.5 * (Vector2(q0.x - cx, q0.z - cz).length() + Vector2(q1.x - cx, q1.z - cz).length())
		var out_rad: Vector3 = Vector3((p0.x + p1.x) * 0.5 - cx, 0.0, (p0.z + p1.z) * 0.5 - cz).normalized()
		var is_ledge: bool = r_prev >= r_next
		var nrm: Vector3 = (Vector3.UP + out_rad * 0.28).normalized() if is_ledge else (Vector3.DOWN + out_rad * 0.32).normalized()
		var ao_p: float = 0.90 if is_ledge else 0.44
		var ao_q: float = 0.46 if is_ledge else 0.38
		var u0: float = float(i) / float(n) * 16.0
		var u1: float = float(i + 1) / float(n) * 16.0
		_emit_rock_tri_ao(st, p0, nrm, Vector2(u0, v_uv), ao_p, p1, nrm, Vector2(u1, v_uv), ao_p, q1, nrm, Vector2(u1, v_uv + 0.25), ao_q, nrm)
		_emit_rock_tri_ao(st, p0, nrm, Vector2(u0, v_uv), ao_p, q1, nrm, Vector2(u1, v_uv + 0.25), ao_q, q0, nrm, Vector2(u0, v_uv + 0.25), ao_q, nrm)


static func _mesa_flute_factor(ang: float, n_flutes: int, flute_amp: float, bed_seed: float) -> float:
	if flute_amp <= 0.0001:
		return 1.0
	var wander: float = 0.28 * sin(2.0 * ang + 1.3) + 0.16 * cos(5.0 * ang - 0.7)
	var g: float = 0.5 - 0.5 * cos(float(n_flutes) * (ang + wander * TAU / float(n_flutes)) + 0.8)
	var flute: float = flute_amp * pow(g, 1.45)
	var bed_jagged: float = flute_amp * 0.45 * sin(7.0 * ang + bed_seed * 2.1) * cos(3.0 * ang - bed_seed)
	return 1.0 - flute + bed_jagged


static func _emit_sculpted_mesa_tier(
	cliff_st: SurfaceTool,
	cap_st: SurfaceTool,
	col_sb: StaticBody3D,
	cx: float,
	cz: float,
	rx: float,
	rz: float,
	beds: Array,
	n_seg: int,
	n_flutes: int,
	lobe_fn: Callable,
	emit_cap_disc: bool,
	cut: Dictionary = {},
	places: RefCounted = null,
	slots: Array = []
) -> void:
	# an opening cut through the wall (a door): the wall's quads and its colliders below cut.y1 within cut.hw of the door
	var cut_fn := Callable()
	if not cut.is_empty():
		var cp: Vector2 = cut["p"]
		var cn: Vector2 = cut["n"]
		var ct := Vector2(-cn.y, cn.x)
		var chw: float = float(cut["hw"])
		var cy1: float = float(cut["y1"])
		cut_fn = func(q: Vector3) -> bool:
			var d := Vector2(q.x, q.z) - cp
			return q.y < cy1 and absf(d.dot(ct)) < chw and absf(d.dot(cn)) < 9.0
	var prev_top_ring := PackedVector3Array()
	var y_min_all: float = float((beds[0] as Array)[0])
	var y_max_all: float = float((beds[beds.size() - 1] as Array)[1])

	for bi: int in range(beds.size()):
		var b: Array = beds[bi]
		var y0: float = float(b[0])
		var y1: float = float(b[1])
		var s_bot: float = float(b[2])
		var s_top: float = float(b[3])
		var notch_k: float = float(b[4])
		var chamf_k: float = float(b[5])
		var fl_amp: float = float(b[6])
		var b_seed: float = float(b[7])
		var bh: float = y1 - y0

		# 4 profile rings per bed: [0] recessed parting notch -> [1] proud lower lip -> [2] upper shoulder -> [3] 45° beveled rim!
		var prof: Array = [
			[y0,            s_bot * notch_k,              0.46, -0.18],
			[y0 + bh * 0.14, s_bot,                       0.92,  0.04],
			[y0 + bh * 0.82, lerpf(s_bot, s_top, 0.82),   1.00,  0.10],
			[y1,            s_top * (1.0 - chamf_k),      0.96,  0.58],
		]
		if bi == beds.size() - 1:
			# Final top rim matches exact `1.000` plateau radius so walkable plateau & avenues align seamlessly!
			(prof[3] as Array)[1] = s_top

		var rings: Array[PackedVector3Array] = []
		for pr_row: Array in prof:
			var py: float = float(pr_row[0])
			var ps: float = float(pr_row[1])
			var fl_here: float = fl_amp * (0.0 if (bi == beds.size() - 1 and py >= y1 - 0.05) else 1.0)
			var rg := PackedVector3Array(); rg.resize(n_seg)
			for si: int in range(n_seg):
				var a: float = float(si) / float(n_seg) * TAU
				var lb: float = float(lobe_fn.call(a)) * _mesa_flute_factor(a, n_flutes, fl_here, b_seed)
				rg[si] = Vector3(cx + cos(a) * rx * lb * ps, py, cz + sin(a) * rz * lb * ps)
			rings.append(rg)
		if bi == 0 and places != null:          # (nobody stands in the cliff: the physics panels, below, are halfway up its slope, metres farther in than its foot)
			for si_b: int in range(n_seg):
				var ft_a: Vector3 = rings[1][si_b]
				var ft_b: Vector3 = rings[1][(si_b + 1) % n_seg]
				var in_b := Vector3(ft_a.z - ft_b.z, 0.0, ft_b.x - ft_a.x).normalized()
				var deep: float = 0.12 * Vector2(ft_a.x - cx, ft_a.z - cz).length()
				places.call("block", (ft_a + ft_b) * 0.5 + in_b * deep * 0.5, atan2(in_b.x, in_b.z), Vector3(ft_a.distance_to(ft_b), y1 - y0, deep))

		# Connect exposed bench ledge or overhang soffit between consecutive beds seamlessly!
		if not prev_top_ring.is_empty():
			_emit_bed_step_ledge(cliff_st, prev_top_ring, rings[0], cx, cz, y0 * 0.16)

		for ri: int in range(rings.size() - 1):
			var r_a: Array = prof[ri]
			var r_b: Array = prof[ri + 1]
			_emit_ring_strip_smooth(
				cliff_st, rings[ri], rings[ri + 1], cx, cz,
				float(r_a[2]), float(r_b[2]), float(r_a[3]), float(r_b[3]),
				float(r_a[0]) * 0.16, float(r_b[0]) * 0.16, cut_fn, slots
			)
		prev_top_ring = rings[rings.size() - 1]

	# Emit smooth UV-mapped slickrock cap disc (`Garden's Mesa` & `The Heart`)
	if emit_cap_disc and not prev_top_ring.is_empty():
		var c_top := Vector3(cx, y_max_all, cz)
		var inner_ring := PackedVector3Array(); inner_ring.resize(n_seg)
		for si_c: int in range(n_seg):
			inner_ring[si_c] = c_top.lerp(prev_top_ring[si_c], 0.52)
		for si_c2: int in range(n_seg):
			var sj_c2: int = (si_c2 + 1) % n_seg
			var p_in0: Vector3 = inner_ring[si_c2]; var p_in1: Vector3 = inner_ring[sj_c2]
			var p_out0: Vector3 = prev_top_ring[si_c2]; var p_out1: Vector3 = prev_top_ring[sj_c2]
			_emit_rock_tri_ao(cap_st, c_top, Vector3.UP, Vector2(cx * 0.1, cz * 0.1), 1.0, p_in0, Vector3.UP, Vector2(p_in0.x * 0.1, p_in0.z * 0.1), 1.0, p_in1, Vector3.UP, Vector2(p_in1.x * 0.1, p_in1.z * 0.1), 1.0, Vector3.UP)
			_emit_rock_quad_ao(cap_st, p_in0, Vector3.UP, Vector2(p_in0.x * 0.1, p_in0.z * 0.1), 1.0, p_out0, Vector3.UP, Vector2(p_out0.x * 0.1, p_out0.z * 0.1), 0.96, p_out1, Vector3.UP, Vector2(p_out1.x * 0.1, p_out1.z * 0.1), 0.96, p_in1, Vector3.UP, Vector2(p_in1.x * 0.1, p_in1.z * 0.1), 1.0)
		# the top's floor: boxes filling the outline row by row (one box per run of 3 m cells inside the rim), so the
		# walkable top is the drawn top wherever the outline reaches, and never air beyond it
		var r_max: float = 0.0
		for q_r: Vector3 in prev_top_ring:
			r_max = maxf(r_max, Vector2(q_r.x - cx, q_r.z - cz).length())
		var cell: float = 3.0
		var n_c: int = int(ceil(r_max / cell))
		for iz_c: int in range(-n_c, n_c):
			var zc: float = cz + (float(iz_c) + 0.5) * cell
			var run0: int = -99999
			for ix_c: int in range(-n_c, n_c + 1):
				var inside := false
				if ix_c < n_c:
					var xc: float = cx + (float(ix_c) + 0.5) * cell
					var ang_c: float = atan2(zc - cz, xc - cx)
					var r_here: float = Vector2(xc - cx, zc - cz).length()
					inside = r_here < float(lobe_fn.call(ang_c)) * maxf(rx, rz) * 0.985
				if inside and run0 == -99999:
					run0 = ix_c
				elif not inside and run0 != -99999:
					var x_a: float = cx + float(run0) * cell
					var x_b: float = cx + float(ix_c) * cell
					MRTerrain._add_oriented_box_collider(col_sb, Vector3(0.5 * (x_a + x_b), y_max_all - 0.6, zc), Vector3.RIGHT, Vector3.BACK, x_b - x_a, 1.2, cell + 0.05)
					run0 = -99999

	# Coarse physics cliff wall ring (`48` or `72` collider panels — fast & rock-solid for walkers!)
	var n_col: int = mini(72, n_seg)
	var s_base_c: float = float((beds[0] as Array)[2])
	for ci: int in range(n_col):
		var a0: float = float(ci) / float(n_col) * TAU
		var a1: float = float(ci + 1) / float(n_col) * TAU
		var lb0: float = float(lobe_fn.call(a0))
		var lb1: float = float(lobe_fn.call(a1))
		var q00 := Vector3(cx + cos(a0) * rx * lb0 * s_base_c, y_min_all, cz + sin(a0) * rz * lb0 * s_base_c)
		var q10 := Vector3(cx + cos(a1) * rx * lb1 * s_base_c, y_min_all, cz + sin(a1) * rz * lb1 * s_base_c)
		var q11 := Vector3(cx + cos(a1) * rx * lb1, y_max_all, cz + sin(a1) * rz * lb1)
		var q01 := Vector3(cx + cos(a0) * rx * lb0, y_max_all, cz + sin(a0) * rz * lb0)
		var seg_mid: Vector3 = (q00 + q10 + q11 + q01) * 0.25
		var tan_m: Vector3 = (q10 - q00).normalized()
		var out_c := Vector3(cos(0.5 * (a0 + a1)), 0.0, sin(0.5 * (a0 + a1)))
		var slp_m: Vector3 = ((q01 + q11) * 0.5 - (q00 + q10) * 0.5)
		if cut_fn.is_valid() and bool(cut_fn.call(Vector3(seg_mid.x, float(cut["y1"]) - 1.0, seg_mid.z))):
			# over the door only: the panel from the opening's head up
			var yh: float = float(cut["y1"])
			var mid_h := Vector3(seg_mid.x, 0.5 * (yh + y_max_all), seg_mid.z)
			MRTerrain._add_oriented_box_collider(col_sb, mid_h - out_c * 1.4, tan_m, out_c, q00.distance_to(q10) + 0.8, y_max_all - yh + 1.0, 3.0)
			continue
		var mid_c: Vector3 = seg_mid - out_c * 1.4
		var spans: Array[Vector2] = [Vector2(-0.5, 0.5) * (q00.distance_to(q10) + 0.8)]          # (the panel's stretches along its middle, but for the slots)
		for slot: Dictionary in slots:
			var so: Vector3 = slot["out"]
			if out_c.dot(so) < 0.5:
				continue
			var sn := Vector3(-so.z, 0.0, so.x)
			var s_mid: float = (slot["p"] - mid_c).dot(sn) / tan_m.dot(sn)
			var s_half: float = absf(float(slot["hw"]) / tan_m.dot(sn))
			var left: Array[Vector2] = []
			for sp: Vector2 in spans:
				left.append_array([Vector2(sp.x, minf(sp.y, s_mid - s_half)), Vector2(maxf(sp.x, s_mid + s_half), sp.y)].filter(func(q: Vector2) -> bool: return q.y - q.x > 0.05))
			spans = left
		for sp2: Vector2 in spans:
			MRTerrain._add_oriented_box_collider(col_sb, mid_c + tan_m * (sp2.x + sp2.y) * 0.5, tan_m, out_c, sp2.y - sp2.x, slp_m.length() + 1.0, 3.0)
	for slot2: Dictionary in slots:
		var sp3: Vector3 = slot2["p"]
		var so3: Vector3 = slot2["out"]
		var walls := ConcavePolygonShape3D.new()
		walls.backface_collision = true
		walls.set_faces(slot2["faces"])
		var walls_cs := CollisionShape3D.new()
		walls_cs.shape = walls
		col_sb.add_child(walls_cs)
		# (behind the shaft, all the way up)
		MRTerrain._add_oriented_box_collider(col_sb, Vector3(sp3.x, 0.5 * (sp3.y + y_max_all), sp3.z) - so3 * (float(slot2["back"]) + 1.05), Vector3(-so3.z, 0.0, so3.x), so3,
			2.0 * float(slot2["hw"]) + 2.0, y_max_all - sp3.y + 2.0, 2.0)


static func _stack_outline_r(ang: float, rx: float, rz: float, sq: float, n_flutes: int, flute_d: float, seed_i: int, bed_k: int) -> float:
	var c: float = maxf(1e-4, absf(cos(ang)) / maxf(0.5, rx))
	var s: float = maxf(1e-4, absf(sin(ang)) / maxf(0.5, rz))
	var r_base: float = pow(pow(c, sq) + pow(s, sq), -1.0 / sq)
	var ph1: float = float(seed_i % 97) * 0.13
	var ph2: float = float(seed_i % 53) * 0.29
	var lobe: float = 1.0 + 0.11 * sin(2.0 * ang + ph1) + 0.075 * cos(3.0 * ang - ph2) + 0.038 * sin(5.0 * ang + ph1 * 1.7)
	var wander: float = 0.24 * sin(2.0 * ang + ph2)
	var g: float = 0.5 - 0.5 * cos(float(n_flutes) * (ang + wander) + ph1)
	var flute: float = 1.0 - flute_d * pow(g, 1.4)
	var bed_var: float = 1.0 + 0.032 * sin(4.0 * ang + float(bed_k) * 1.9 + ph2)
	return r_base * lobe * flute * bed_var


static func _emit_sculpted_sandstone_stack(
	cliff_st: SurfaceTool,
	_cap_st: SurfaceTool,
	col_sb: StaticBody3D,
	cx: float,
	cz: float,
	y0: float,
	h: float,
	rx: float,
	rz: float,
	yaw: float,
	sq: float,
	kind: String,
	seed_i: int,
	n_seg: int
) -> void:
	# Builds a KSTACKS-grade sculpted Navajo sandstone `spire`, `fin`, `balanced` hoodoo, or `butte` spur:
	#   - Flared weathered talus pedestal at base (`1.24× -> 1.02×`)
	#   - `6–8` differentially eroded sandstone beds with recessed dark shale partings, smooth fluted faces & 45° beveled shoulders
	#   - Natural subtle column lean (`tx, tz`) and 3-ring rounded weathered hoodoo dome crown (zero flat-sawed box/cone tops!)
	var n_beds: int = 7 if kind != "butte" else 5
	if h > 110.0:
		n_beds = 8
	var n_flutes: int = 9 if kind == "fin" else (11 if kind == "spire" else 8)
	var flute_d: float = 0.105 if kind == "spire" else (0.085 if kind == "fin" else 0.095)
	var lean_ang: float = float((seed_i * 37) % 100) / 100.0 * TAU
	var lean_mag: float = (0.018 * h) if kind == "spire" else ((0.010 * h) if kind == "fin" else 0.006 * h)
	var fwd := Vector2(cos(yaw), sin(yaw))
	var rgt := Vector2(-fwd.y, fwd.x)

	# Build cumulative irregular bed heights (`sum = h`)
	var weights: Array[float] = []
	var w_sum: float = 0.0
	for bi_w: int in range(n_beds):
		var w_b: float = 0.72 + 0.56 * absf(sin(float(seed_i) * 0.31 + float(bi_w) * 1.73))
		if bi_w == 0:
			w_b = 0.52 # basal talus pedestal bed
		weights.append(w_b)
		w_sum += w_b

	var prev_ring := PackedVector3Array()
	var prev_cx: float = cx
	var prev_cz: float = cz
	var cur_y: float = y0

	for bi: int in range(n_beds):
		var bh: float = h * (weights[bi] / w_sum)
		var u0: float = (cur_y - y0) / maxf(1.0, h)
		var u1: float = (cur_y + bh - y0) / maxf(1.0, h)

		var s0: float
		var s1: float
		var notch_k: float = 0.915
		var chamf_k: float = 0.065
		if kind == "balanced":
			# Flared foot -> narrow eroded waist (`u ~ 0.55`) -> overhanging wide beveled caprock (`u > 0.68`)!
			s0 = 1.18 - 0.82 * sin(minf(1.0, u0 * 1.35) * PI * 0.68)
			s1 = 1.18 - 0.82 * sin(minf(1.0, u1 * 1.35) * PI * 0.68)
			if u0 >= 0.62:
				s0 = lerpf(0.62, 1.16, smoothstep(0.60, 0.78, u0))
			if u1 >= 0.62:
				s1 = lerpf(0.62, 1.08, smoothstep(0.60, 0.86, u1))
				if bi == n_beds - 1:
					s1 = 0.88
			notch_k = 0.88
			chamf_k = 0.085
		elif kind == "fin":
			s0 = lerpf(1.22, 1.02, clampf(u0 / 0.12, 0.0, 1.0)) if bi == 0 else lerpf(1.02, 0.54, pow(u0, 0.88))
			s1 = lerpf(1.02, 0.54, pow(u1, 0.88))
			notch_k = 0.935
			chamf_k = 0.075
		elif kind == "butte":
			s0 = lerpf(1.18, 0.62, pow(u0, 0.92))
			s1 = lerpf(1.18, 0.54, pow(u1, 0.92))
			notch_k = 0.945
			chamf_k = 0.070
		else:
			# Towering Garden Spire: flared talus foot + irregular plate/bed relief + graceful Monument-Valley taper!
			var jitter0: float = 1.0 + 0.055 * sin(float(bi) * 2.4 + float(seed_i))
			var jitter1: float = 1.0 + 0.045 * cos(float(bi) * 1.9 - float(seed_i))
			s0 = (1.26 if bi == 0 else lerpf(1.04, 0.42, pow(u0, 0.84))) * jitter0
			s1 = (1.04 if bi == 0 else lerpf(1.04, 0.42, pow(u1, 0.84))) * jitter1
			notch_k = 0.920
			chamf_k = 0.068

		var prof_s: Array = [
			[0.00, s0 * (1.0 if bi == 0 else notch_k), 0.44 if bi > 0 else 0.56, -0.16],
			[0.16, s0,                                 0.92,                      0.04],
			[0.80, lerpf(s0, s1, 0.80),                1.00,                      0.12],
			[1.00, s1 * (1.0 - chamf_k),               0.95,                      0.55],
		]

		var bed_rings: Array[PackedVector3Array] = []
		var c_last_x: float = cx
		var c_last_z: float = cz
		for ps_row: Array in prof_s:
			var fu: float = float(ps_row[0])
			var py: float = cur_y + bh * fu
			var gu: float = (py - y0) / maxf(1.0, h)
			var sc: float = float(ps_row[1])
			var bx_c: float = cx + cos(lean_ang) * lean_mag * gu * gu
			var bz_c: float = cz + sin(lean_ang) * lean_mag * gu * gu
			c_last_x = bx_c; c_last_z = bz_c
			var rg := PackedVector3Array(); rg.resize(n_seg)
			for si: int in range(n_seg):
				var a_loc: float = float(si) / float(n_seg) * TAU
				var r_loc: float = _stack_outline_r(a_loc, rx, rz, sq, n_flutes, flute_d, seed_i, bi) * sc
				var lx_p: float = cos(a_loc) * r_loc
				var lz_p: float = sin(a_loc) * r_loc
				var wx_p: float = bx_c + fwd.x * lx_p + rgt.x * lz_p
				var wz_p: float = bz_c + fwd.y * lx_p + rgt.y * lz_p
				rg[si] = Vector3(wx_p, py, wz_p)
			bed_rings.append(rg)

		if not prev_ring.is_empty():
			_emit_bed_step_ledge(cliff_st, prev_ring, bed_rings[0], 0.5 * (prev_cx + c_last_x), 0.5 * (prev_cz + c_last_z), cur_y * 0.18)

		for ri: int in range(bed_rings.size() - 1):
			var ra: Array = prof_s[ri]
			var rb: Array = prof_s[ri + 1]
			_emit_ring_strip_smooth(
				cliff_st, bed_rings[ri], bed_rings[ri + 1], c_last_x, c_last_z,
				float(ra[2]), float(rb[2]), float(ra[3]), float(rb[3]),
				(cur_y + bh * float(ra[0])) * 0.18, (cur_y + bh * float(rb[0])) * 0.18
			)

		prev_ring = bed_rings[bed_rings.size() - 1]
		prev_cx = c_last_x
		prev_cz = c_last_z
		cur_y += bh

	# Crown every stack with a 3-ring rounded weathered hoodoo / slickrock dome (zero flat-sawed polygon tops!)
	if not prev_ring.is_empty():
		var dome_h: float = clampf(minf(rx, rz) * 0.28, 1.8, 4.8)
		var ring_mid := PackedVector3Array(); ring_mid.resize(n_seg)
		var ring_inner := PackedVector3Array(); ring_inner.resize(n_seg)
		var apex := Vector3(prev_cx, cur_y + dome_h, prev_cz)
		for si_d: int in range(n_seg):
			var p_rim: Vector3 = prev_ring[si_d]
			ring_mid[si_d] = Vector3(lerpf(prev_cx, p_rim.x, 0.72), cur_y + dome_h * 0.58, lerpf(prev_cz, p_rim.z, 0.72))
			ring_inner[si_d] = Vector3(lerpf(prev_cx, p_rim.x, 0.34), cur_y + dome_h * 0.90, lerpf(prev_cz, p_rim.z, 0.34))
		_emit_ring_strip_smooth(cliff_st, prev_ring, ring_mid, prev_cx, prev_cz, 0.96, 1.00, 0.55, 0.88, cur_y * 0.18, (cur_y + dome_h * 0.58) * 0.18)
		_emit_ring_strip_smooth(cliff_st, ring_mid, ring_inner, prev_cx, prev_cz, 1.00, 1.00, 0.88, 1.25, (cur_y + dome_h * 0.58) * 0.18, (cur_y + dome_h * 0.90) * 0.18)
		for si_t: int in range(n_seg):
			var sj_t: int = (si_t + 1) % n_seg
			var p0_t: Vector3 = ring_inner[si_t]
			var p1_t: Vector3 = ring_inner[sj_t]
			var n0_t: Vector3 = (Vector3(p0_t.x - prev_cx, 0.0, p0_t.z - prev_cz).normalized() * 0.25 + Vector3.UP).normalized()
			var n1_t: Vector3 = (Vector3(p1_t.x - prev_cx, 0.0, p1_t.z - prev_cz).normalized() * 0.25 + Vector3.UP).normalized()
			_emit_rock_tri_ao(cliff_st, apex, Vector3.UP, Vector2(0.5, 0.5), 1.0, p0_t, n0_t, Vector2(0.0, 1.0), 1.0, p1_t, n1_t, Vector2(1.0, 1.0), 1.0, Vector3.UP)

	# Physics collider matching the stack's footprint & orientation
	if kind == "fin":
		MRTerrain._add_oriented_box_collider(
			col_sb,
			Vector3(cx, y0 + h * 0.5, cz),
			Vector3(fwd.x, 0.0, fwd.y),
			Vector3(rgt.x, 0.0, rgt.y),
			rx * 1.65, h, rz * 1.65
		)
	else:
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 0.76 * 0.5 * (rx + rz)
		cyl.height = h
		cs.shape = cyl
		cs.position = Vector3(cx, y0 + h * 0.5, cz)
		col_sb.add_child(cs)


static func _append_stack_foot_talus(
	out_xfs: Array[Transform3D],
	cx: float,
	surface_y: float,
	cz: float,
	rx: float,
	rz: float,
	yaw: float,
	seed_i: int,
	count: int
) -> void:
	var fwd := Vector2(cos(yaw), sin(yaw))
	var rgt := Vector2(-fwd.y, fwd.x)
	for i: int in range(count):
		var a: float = float(i) / float(count) * TAU + float(seed_i % 31) * 0.19
		var r_mul: float = 1.04 + 0.16 * absf(sin(float(seed_i + i * 17)))
		var lx_b: float = cos(a) * rx * r_mul
		var lz_b: float = sin(a) * rz * r_mul
		var wx_b: float = cx + fwd.x * lx_b + rgt.x * lz_b
		var wz_b: float = cz + fwd.y * lz_b + rgt.y * lz_b
		wx_b = cx + fwd.x * lx_b + rgt.x * lz_b
		wz_b = cz + fwd.y * lx_b + rgt.y * lz_b
		var sc: float = 1.35 + 1.85 * absf(cos(float(seed_i * 3 + i * 11)))
		var rot_b := Basis(Vector3.UP, a * 1.7).rotated(Vector3(1.0, 0.0, 0.3).normalized(), 0.22 * sin(float(i * 5)))
		out_xfs.append(Transform3D(rot_b.scaled(Vector3(sc * 1.15, sc * 0.58, sc * 0.92)), Vector3(wx_b, surface_y - 0.18, wz_b)))


static func _emit_spire_roost_collar(cap_st: SurfaceTool, col_sb: StaticBody3D, cx: float, cz: float, dy: float, r_in: float, r_out: float) -> void:
	cap_st.set_color(Color.WHITE)
	var n_s: int = 20
	for i: int in range(n_s):
		var a0: float = float(i) / float(n_s) * TAU
		var a1: float = float(i + 1) / float(n_s) * TAU
		var am: float = 0.5 * (a0 + a1)
		var rad := Vector3(cos(am), 0.0, sin(am))
		var tan_v := Vector3(-rad.z, 0.0, rad.x)
		var seg_l: float = TAU * 0.5 * (r_in + r_out) / float(n_s) + 0.3
		var mid := Vector3(cx, dy - 0.22, cz) + rad * (0.5 * (r_in + r_out))
		MRTerrain._add_oriented_box_mesh(cap_st, mid, rad, tan_v, r_out - r_in, 0.44, seg_l)
		MRTerrain._add_oriented_box_collider(col_sb, mid, rad, tan_v, r_out - r_in, 0.48, seg_l)


# ---------------------------------------------------------------------------
# 2. Cantilevered Fin Roost Rings (`42` Flyer Stalls), 4 Catenary Bridges,
#    The Great South Stair & 4 Working Roofed + Counterweighted Capstan Lifts!
# ---------------------------------------------------------------------------
func _build_roost_rings_bridges_stair_and_lifts(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	mesa_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var grp := Node3D.new()
	grp.name = "FinRoostsStairAndWorkingLifts"
	mesa_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "RoostsStairAndBridgesBody"
	grp.add_child(col_sb)

	var plank_st := SurfaceTool.new();   plank_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var timber_st := SurfaceTool.new();  timber_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var shingle_st := SurfaceTool.new(); shingle_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var thatch_st := SurfaceTool.new();  thatch_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wall_st := SurfaceTool.new();    wall_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rope_st := SurfaceTool.new();    rope_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stone_st := SurfaceTool.new();   stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flag_st := SurfaceTool.new();    flag_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ashlar_dk_st := SurfaceTool.new(); ashlar_dk_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# A. THE ROOST DECKS as the station planned them (PRR.plan): each a ring round its stack between its own inner and outer
	# edges (the rock's girth at that height), on raking struts down to the stack's face; the climbs up each stack; the
	# keepers' shelters
	for pl_v: Variant in layout.get("plats"):
		var pl: Dictionary = pl_v
		var inner: Array = pl.get("inner_poly", [])
		var outer: Array = pl.get("outer_poly", [])
		var feet: Array = pl.get("feet", [])
		var dy: float = float(pl["y"])
		var n_p: int = mini(inner.size(), outer.size())
		for si: int in range(n_p):
			var i0: Array = inner[si]
			var i1: Array = inner[(si + 1) % n_p]
			var o0: Array = outer[si]
			var o1: Array = outer[(si + 1) % n_p]
			var pi0 := Vector3(float(i0[0]), dy, float(i0[1]))
			var pi1 := Vector3(float(i1[0]), dy, float(i1[1]))
			var po0 := Vector3(float(o0[0]), dy, float(o0[1]))
			var po1 := Vector3(float(o1[0]), dy, float(o1[1]))
			var mid: Vector3 = (pi0 + pi1 + po0 + po1) * 0.25 - Vector3(0.0, 0.25, 0.0)
			var rad: Vector3 = ((po0 + po1) - (pi0 + pi1)) * 0.5
			var depth: float = rad.length()
			if depth < 0.3:
				continue
			rad /= depth
			var tan_v := Vector3(-rad.z, 0.0, rad.x)
			var seg_w: float = 0.5 * (pi0.distance_to(pi1) + po0.distance_to(po1)) + 0.12
			MRTerrain._add_oriented_box_mesh(plank_st, mid, rad, tan_v, depth + 0.1, 0.50, seg_w)
			MRTerrain._add_oriented_box_collider(col_sb, mid, rad, tan_v, depth + 0.1, 0.54, seg_w)
			# an outer rail
			if si % 2 == 0:
				MRTerrain._add_oriented_box_mesh(timber_st, (po0 + po1) * 0.5 + Vector3(0.0, 0.55, 0.0) - rad * 0.15, tan_v, rad, seg_w, 0.12, 0.12)
		# struts: from each sampled foot on the stack's face up to the deck's outer edge
		for fi: int in range(0, mini(feet.size(), n_p), 8):
			var ft: Array = feet[fi]
			var o_e: Array = outer[fi]
			var sa := Vector3(float(ft[0]), float(ft[1]), float(ft[2]))
			var sb_p := Vector3(float(o_e[0]), dy - 0.45, float(o_e[1]))
			if sa.distance_to(sb_p) > 1.0:
				var tg := Vector3(-(sb_p - sa).z, 0.0, (sb_p - sa).x).normalized()
				MRTerrain._add_oriented_box_mesh(timber_st, (sa + sb_p) * 0.5, (sb_p - sa).normalized(), tg, sa.distance_to(sb_p), 0.55, 0.55)
		stats["roost_decks"] = int(stats["roost_decks"]) + 1
	for cl_v: Variant in layout.get("roost_climbs"):
		var cl: Dictionary = cl_v
		_emit_tread_way(plank_st, col_sb, cl["pts"] as Array[Vector3], float(cl["w"]))
	for sh_v: Variant in layout.get("roost_shelters"):
		var sh: Dictionary = sh_v
		var kc: Vector3 = sh["pos"]
		var syaw: float = float(sh["ry"])
		var sfw := Vector3(sin(syaw), 0.0, cos(syaw))
		var srt := Vector3(cos(syaw), 0.0, -sin(syaw))
		for px: float in [-0.5, 0.5]:
			for pz: float in [-0.5, 0.5]:
				MRTerrain._add_oriented_box_mesh(timber_st, kc + srt * (px * float(sh["w"])) + sfw * (pz * float(sh["d"])) + Vector3(0.0, 1.2, 0.0), Vector3.UP, srt, 2.4, 0.22, 0.22)
		_emit_pyramid_roof(thatch_st, plank_st, kc + Vector3(0.0, 2.4, 0.0), srt, sfw, maxf(float(sh["w"]), float(sh["d"])) + 0.6, 1.35)
		interiors.call("register_hold_anchor", "hold_" + str(sh["id"]), "roost", kc + Vector3(0.0, 0.05, 0.0), ["leather_tack", "cordage", "roasted_meat"], interiors_root, "town")

	# B. Flyer Roost Stalls (`layout.roosts`)
	for r_v: Variant in layout.get("roosts"):
		var r_st: Dictionary = r_v
		var rx: float = float(r_st["x"])
		var ry_s: float = float(r_st["y"])
		var rz: float = float(r_st["z"])
		var rfwd := Vector3(float(r_st["ox"]), 0.0, float(r_st["oz"])).normalized()
		var rright := Vector3(-rfwd.z, 0.0, rfwd.x)
		var rw: float = float(r_st["w"])
		var dep_r: float = 7.6
		var rmid := Vector3(rx, ry_s, rz) - rfwd * (dep_r * 0.5 - 1.2)
		for sg_rs: float in [-1.0, 1.0]:
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(rx, ry_s + 2.6, rz) + rright * (sg_rs * rw * 0.5), Vector3.UP, rright, 5.2, 0.34, 0.34)
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(rx, ry_s + 3.3, rz) + rright * (sg_rs * rw * 0.5) - rfwd * (dep_r - 1.2), Vector3.UP, rright, 6.6, 0.34, 0.34)
			MRTerrain._add_oriented_box_mesh(wall_st, rmid + rright * (sg_rs * rw * 0.5) + Vector3(0.0, 1.0, 0.0), rfwd, rright, dep_r - 0.8, 2.0, 0.18)
		var roof_dir: Vector3 = (rfwd * dep_r - Vector3(0.0, 1.4, 0.0)).normalized()
		MRTerrain._add_oriented_box_mesh(shingle_st, rmid + Vector3(0.0, 5.9, 0.0), roof_dir, rright, dep_r + 0.9, 0.20, rw + 0.4)
		MRTerrain._add_oriented_box_mesh(timber_st, Vector3(rx, ry_s + 0.24, rz) + rfwd * 0.9, rfwd, rright, 4.2, 0.42, 0.52)
		MRTerrain._add_oriented_box_mesh(flag_st, Vector3(rx, ry_s - 0.5, rz) + rfwd * 2.8 + rright * 0.25, Vector3.UP, rfwd, 1.25, 0.05, 0.50)
		stats["roost_stalls"] = int(stats["roost_stalls"]) + 1

	# C. 4 Catenary Fin-to-Fin Rope Bridges (`layout.bridges`)
	for br_v: Variant in layout.get("bridges"):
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
				MRTerrain._add_oriented_box_mesh(timber_st, end_p + side_b * (sg_p * (bw_b * 0.5 + 0.22)) + Vector3(0.0, 1.75, 0.0), Vector3.UP, side_b, 3.5, 0.28, 0.28)
			MRTerrain._add_oriented_box_mesh(timber_st, end_p + Vector3(0.0, 3.45, 0.0), side_b, fwd_b, bw_b + 1.0, 0.26, 0.26)
			_spawn_lantern_omni(lights_grp, end_p + Vector3(0.0, 2.8, 0.0), false, 1.25, 20.0)
		var segs_b: int = maxi(10, int(roundf(span_l / 3.8)))
		for si_b: int in range(segs_b):
			var t0: float = float(si_b) / float(segs_b)
			var t1: float = float(si_b + 1) / float(segs_b)
			var y0_b: float = float(layout.call("bridge_y", br, t0))
			var y1_b: float = float(layout.call("bridge_y", br, t1))
			var q0 := Vector3(lerpf(pa.x, pb.x, t0), y0_b, lerpf(pa.z, pb.z, t0))
			var q1 := Vector3(lerpf(pa.x, pb.x, t1), y1_b, lerpf(pa.z, pb.z, t1))
			var sv_b: Vector3 = q1 - q0
			var sl_b: float = sv_b.length()
			var sdir_b: Vector3 = sv_b / maxf(0.05, sl_b)
			var smid_b: Vector3 = (q0 + q1) * 0.5
			MRTerrain._add_oriented_box_mesh(plank_st, smid_b - Vector3(0.0, 0.10, 0.0), sdir_b, side_b, sl_b + 0.12, 0.20, bw_b)
			MRTerrain._add_oriented_box_collider(col_sb, smid_b - Vector3(0.0, 0.12, 0.0), sdir_b, side_b, sl_b + 0.16, 0.26, bw_b + 0.25)
			var cy0: float = lerpf(pa.y + 3.2, pb.y + 3.2, t0) - (float(br["sag"]) + 1.6) * 4.0 * t0 * (1.0 - t0)
			var cy1: float = lerpf(pa.y + 3.2, pb.y + 3.2, t1) - (float(br["sag"]) + 1.6) * 4.0 * t1 * (1.0 - t1)
			for sg_r: float in [-1.0, 1.0]:
				var lat_v: Vector3 = side_b * (sg_r * (bw_b * 0.5 + 0.10))
				var c0 := Vector3(q0.x, cy0, q0.z) + lat_v
				var c1 := Vector3(q1.x, cy1, q1.z) + lat_v
				MRTerrain._add_oriented_box_mesh(rope_st, (c0 + c1) * 0.5, (c1 - c0).normalized(), side_b, c0.distance_to(c1), 0.08, 0.08)
				MRTerrain._add_oriented_box_mesh(rope_st, smid_b + lat_v + Vector3(0.0, 1.05, 0.0), sdir_b, side_b, sl_b, 0.06, 0.06)
		stats["bridges_built"] = int(stats["bridges_built"]) + 1

	# D. THE STAIR as the station draws it (89-host-roosts.js): the head's steps cut down through the shoulder; then flight
	# by flight, the cut ones (k even) in red sandstone with masonry down to the rock 2.7 m under both edges and a parapet,
	# the returns (k odd) a timber gallery on brackets let into the rock with a rope rail; a stone landing at each turn on its
	# wedge; the path of steps down the debris slope; the head and foot gates
	var sst: Dictionary = layout.get("south_stair")
	if not sst.is_empty():
		_build_stair(sst, stone_st, ashlar_dk_st, plank_st, timber_st, rope_st, shingle_st, col_sb)
		var spts: Array[Vector3] = sst["pts"]
		for li_s: int in range(0, spts.size(), 45):
			_spawn_lantern_omni(lights_grp, spts[li_s] + Vector3(0.0, 2.6, 0.0), false, 1.25, 22.0)
		for g_v: Variant in (sst["gates"] as Array):
			var G: Dictionary = g_v
			var gp_s := Vector3(float(G["x"]), float(G["y"]), float(G["z"]))
			if "foot" in str(G.get("id", "")):
				gp_s.y = maxf(gp_s.y, float(layout.call("terrain_h", gp_s.x, gp_s.z)))
			var ry_g: float = float(G.get("ry", 0.0))
			var ax := Vector3(cos(ry_g), 0.0, -sin(ry_g))
			var bz := Vector3(sin(ry_g), 0.0, cos(ry_g))
			var hw_g: float = float(G.get("w", 3.6)) * 0.5
			for sg_gt: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, gp_s + ax * sg_gt * (hw_g + 0.3) + Vector3(0.0, 2.05, 0.0), Vector3.UP, ax, 5.1, 0.5, 0.5)
			MRTerrain._add_oriented_box_mesh(timber_st, gp_s + Vector3(0.0, 4.4, 0.0), ax, bz, hw_g * 2.0 + 1.8, 0.5, 0.5)
			MRTerrain._add_oriented_box_mesh(flag_st, gp_s + Vector3(0.0, 4.05, 0.0) + bz * 0.28, ax, bz, hw_g * 2.0 + 1.8, 0.3, 0.08)
			MRTerrain._add_oriented_box_mesh(shingle_st, gp_s + Vector3(0.0, 5.05, 0.0), ax, bz, hw_g * 2.0 + 2.4, 0.18, 1.8)
			_spawn_plaque(grp, mat_lib, gp_s + Vector3(0.0, 4.4, 0.0) + bz * 0.30, ax, bz, str(sst["tlaai"]), "wingclaw", Vector3(2.8, 0.55, 0.10))

	# E. 4 Working `AnimatableBody3D` Cliff & Garden Capstan Elevators (`[E]` Summon & Ride —
	#    with Shingled `CageRoofCanopy` Roofs, Braced 2-Rail Counterweight Guide Tracks, Top & Bottom
	#    Iron Guide Shoes Clasping the Rails, Pulley Sheaves, and Live Hoist & Counterweight Cables!)
	lifts_runtime.clear()
	var lifts_grp := Node3D.new()
	lifts_grp.name = "WorkingCliffCapstanLifts"
	grp.add_child(lifts_grp)

	for lf_v: Variant in layout.get("lifts"):
		var lf: Dictionary = lf_v
		var lid: int = int(lf["id"])
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var out_d := Vector3(float(lf["ox"]), 0.0, float(lf["oz"])).normalized()
		var tan_d := Vector3(-out_d.z, 0.0, out_d.x)
		var y0_l: float = float(lf["y0"])
		var y_mid: float = float(lf["y_mid"])
		var y_top_l: float = float(lf["y_top"])
		var stops: Array = lf["stops"]
		var half_cage: float = 2.45
		var y_sheave: float = y_top_l + 8.4
		var cw_lat: float = half_cage + 0.68
		var mast_h: float = (y_sheave + 0.4) - (y0_l - 0.5)
		var mast_mid_y: float = (y0_l - 0.5) + mast_h * 0.5

		# 4-Column Guide-Mast Lattice + Dedicated 2-Rail Counterweight Guide Track (`±out_d * 0.64` at `tan_d * cw_lat`)!
		for cx_m: float in [-1.0, 1.0]:
			for cz_m: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, mast_mid_y, lz) + out_d * (cx_m * half_cage) + tan_d * (cz_m * half_cage), Vector3.UP, tan_d, mast_h, 0.34, 0.34)
		for cw_gx: float in [-0.64, 0.64]:
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, mast_mid_y, lz) + out_d * cw_gx + tan_d * cw_lat, Vector3.UP, tan_d, mast_h, 0.20, 0.20)
		var n_br: int = maxi(5, int(roundf(mast_h / 12.0)))
		for bi_l: int in range(n_br + 1):
			var by_l: float = y0_l + float(bi_l) / float(n_br) * (y_sheave - 0.4 - y0_l)
			for cz_b: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + tan_d * (cz_b * half_cage), out_d, tan_d, half_cage * 2.0, 0.22, 0.22)
			for cx_b2: float in [-1.0, 1.0]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + out_d * (cx_b2 * half_cage), tan_d, out_d, half_cage * 2.0, 0.20, 0.20)
			for cw_gx2: float in [-0.64, 0.64]:
				MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + out_d * cw_gx2 + tan_d * (half_cage + 0.34), tan_d, out_d, 0.88, 0.18, 0.18)
			MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, by_l, lz) + tan_d * (cw_lat + 0.14), out_d, tan_d, 1.50, 0.16, 0.16)

		# Extended Top Sheave Headhouse + Weather Hood + 3 Grooved Pulley Wheels + Overhead Tie Cable
		var head_span_z: float = half_cage + cw_lat + 0.90
		var head_center_z: float = 0.5 * (cw_lat + 0.45 - (half_cage + 0.45))
		MRTerrain._add_oriented_box_mesh(timber_st, Vector3(lx, y_sheave, lz) + tan_d * head_center_z, tan_d, out_d, head_span_z, 0.48, 5.8)
		for sh_s: float in [-1.0, 1.0]:
			var sh_slp := (-Vector3.UP * 0.68 + out_d * sh_s * 2.9).normalized()
			MRTerrain._add_oriented_box_mesh(shingle_st, Vector3(lx, y_sheave + 0.85, lz) + tan_d * head_center_z + out_d * (sh_s * 1.48), sh_slp, tan_d, 3.15, 0.14, head_span_z + 0.5)
		var top_tie_len: float = cw_lat - (-0.82)
		MRTerrain._add_oriented_box_mesh(rope_st, Vector3(lx, y_sheave + 0.58, lz) + tan_d * ((-0.82 + cw_lat) * 0.5), tan_d, out_d, top_tie_len, 0.09, 0.09)

		var sheave_cyl := CylinderMesh.new()
		sheave_cyl.top_radius = 0.56; sheave_cyl.bottom_radius = 0.56; sheave_cyl.height = 0.22; sheave_cyl.radial_segments = 14
		var sheave_nodes: Array[Node3D] = []
		for sh_lat: float in [-0.82, 0.82, cw_lat]:
			var sh_mi := MeshInstance3D.new()
			sh_mi.mesh = sheave_cyl
			sh_mi.material_override = mat_lib.get_mat("rust_dark")
			sh_mi.global_transform = Transform3D(Basis(tan_d, out_d, Vector3.UP), Vector3(lx, y_sheave + 0.02, lz) + tan_d * sh_lat)
			lifts_grp.add_child(sh_mi)
			sheave_nodes.append(sh_mi)

		# Walkable Cantilevered Top Rim Boarding Boom (`y_top_l` — clear outside `±half_cage`!), Mid Cliff Gallery (`y_mid`) & Grounded Base Dock (`y0_l`)!
		var top_br_len: float = float(lf.get("boom", 40.0))
		var top_br_c := Vector3(lx, y_top_l - 0.16, lz) - out_d * (half_cage + 0.14 + top_br_len * 0.5)
		MRTerrain._add_oriented_box_mesh(plank_st, top_br_c, out_d, tan_d, top_br_len, 0.34, 4.6)
		MRTerrain._add_oriented_box_collider(col_sb, top_br_c, out_d, tan_d, top_br_len, 0.36, 4.6)
		for sg_rail_t: float in [-2.18, 2.18]:
			MRTerrain._add_oriented_box_mesh(timber_st, top_br_c + tan_d * sg_rail_t + Vector3(0.0, 1.10, 0.0), out_d, tan_d, top_br_len, 0.14, 0.14)
		var mid_br_len: float = 6.2
		var mid_br_c := Vector3(lx, y_mid - 0.16, lz) - out_d * (half_cage + 0.14 + mid_br_len * 0.5)
		MRTerrain._add_oriented_box_mesh(plank_st, mid_br_c, out_d, tan_d, mid_br_len, 0.32, 4.4)
		MRTerrain._add_oriented_box_collider(col_sb, mid_br_c, out_d, tan_d, mid_br_len, 0.34, 4.4)
		MRTerrain._add_oriented_box_mesh(stone_st, Vector3(lx, y0_l - 0.52, lz), out_d, tan_d, 6.2, 0.70, 6.2)
		var dock_len: float = 5.4
		var dock_c := Vector3(lx, y0_l - 0.14, lz) + out_d * (half_cage + 0.14 + dock_len * 0.5)
		MRTerrain._add_oriented_box_mesh(plank_st, dock_c, out_d, tan_d, dock_len, 0.32, 5.6)
		MRTerrain._add_oriented_box_collider(col_sb, dock_c, out_d, tan_d, dock_len, 0.34, 5.6)
		_spawn_plaque(lifts_grp, mat_lib, Vector3(lx, y0_l + 3.45, lz) + out_d * (half_cage + 0.20), tan_d, out_d, str(lf["tlaai"]), "wingclaw", Vector3(2.7, 0.56, 0.10))

		# Moving `AnimatableBody3D` Lift Cage (`sync_to_physics = true`) WITH Pitched Shingled `CageRoofCanopy`!
		var cage := AnimatableBody3D.new()
		cage.name = "PinnacleCapstanCage_%d" % lid
		cage.sync_to_physics = true
		cage.position = Vector3(lx, y0_l, lz)
		cage.rotation.y = atan2(out_d.x, out_d.z)
		lifts_grp.add_child(cage)

		var c_st := SurfaceTool.new(); c_st.begin(Mesh.PRIMITIVE_TRIANGLES)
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
		MRTerrain._add_oriented_box_mesh(c_st, Vector3(0.0, 3.88, 0.0), Vector3.RIGHT, Vector3.BACK, 4.6, 0.24, 0.38)
		for hx_e: float in [-0.82, 0.82]:
			MRTerrain._add_oriented_box_mesh(c_st, Vector3(hx_e, 4.08, 0.0), Vector3.UP, Vector3.RIGHT, 0.28, 0.22, 0.22)
		var cage_mi := MeshInstance3D.new()
		cage_mi.name = "CageFrameAndFloor"
		cage_mi.mesh = c_st.commit()
		cage_mi.material_override = mat_lib.get_mat("plank_warm")
		cage.add_child(cage_mi)

		var croof_st := SurfaceTool.new(); croof_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for rf_s: float in [-1.0, 1.0]:
			var r_slp := Vector3(0.0, -0.76, rf_s * 2.42).normalized()
			MRTerrain._add_oriented_box_mesh(croof_st, Vector3(0.0, 3.60, rf_s * 1.22), r_slp, Vector3.RIGHT, 2.58, 0.13, 4.88)
		MRTerrain._add_oriented_box_mesh(croof_st, Vector3(0.0, 4.00, 0.0), Vector3.RIGHT, Vector3.BACK, 4.92, 0.16, 0.24)
		for gx_g: float in [-2.32, 2.32]:
			MRTerrain._add_oriented_box_mesh(croof_st, Vector3(gx_g, 3.46, 0.0), Vector3.BACK, Vector3.RIGHT, 3.1, 0.34, 0.10)
		var cage_roof_mi := MeshInstance3D.new()
		cage_roof_mi.name = "CageRoofCanopy"
		cage_roof_mi.mesh = croof_st.commit()
		cage_roof_mi.material_override = mat_lib.get_mat("shingle_warm")
		cage.add_child(cage_roof_mi)

		var cage_cs := CollisionShape3D.new()
		var cage_box := BoxShape3D.new(); cage_box.size = Vector3(4.5, 0.34, 4.5)
		cage_cs.shape = cage_box; cage_cs.position = Vector3(0.0, -0.15, 0.0)
		cage.add_child(cage_cs)

		var cargo_slot := Node3D.new()
		cargo_slot.name = "CargoSlot"
		cargo_slot.position = Vector3(-1.0, 0.02, 0.0)
		cage.add_child(cargo_slot)

		# Counterweight Block w/ Top & Bottom Iron Guide Shoes Clasping the `±out_d * 0.64` Guide Rails!
		var cw_root := Node3D.new()
		cw_root.name = "PinnacleLiftCounterweight_%d" % lid
		lifts_grp.add_child(cw_root)
		var cw_ry: float = atan2(tan_d.x, tan_d.z)
		var cw_mi := MeshInstance3D.new()
		cw_mi.mesh = MRMaterials.make_chamfered_box_mesh(Vector3(1.10, 2.2, 0.44), 0.055)
		cw_mi.material_override = mat_lib.get_mat("mesa_cut_ashlar")
		cw_mi.rotation.y = cw_ry
		cw_root.add_child(cw_mi)
		for sh_y: float in [-0.94, 0.94]:
			var cw_shoe := MeshInstance3D.new()
			cw_shoe.mesh = MRMaterials.make_chamfered_box_mesh(Vector3(1.56, 0.26, 0.56), 0.03)
			cw_shoe.material_override = mat_lib.get_mat("rust_dark")
			cw_shoe.position = Vector3(0.0, sh_y, 0.0)
			cw_shoe.rotation.y = cw_ry
			cw_root.add_child(cw_shoe)

		var cable_unit := CylinderMesh.new()
		cable_unit.top_radius = 0.045; cable_unit.bottom_radius = 0.045; cable_unit.height = 1.0; cable_unit.radial_segments = 6
		var hoist_cables: Array[MeshInstance3D] = []
		for hc_s: float in [-0.82, 0.82]:
			var hc_mi := MeshInstance3D.new()
			hc_mi.name = ("PinnacleHoistCable_%d_%s" % [lid, "L" if hc_s < 0.0 else "R"]).validate_node_name()
			hc_mi.mesh = cable_unit
			hc_mi.material_override = mat_lib.get_mat("rope")
			hc_mi.position = Vector3(lx, y_sheave, lz) + tan_d * hc_s
			lifts_grp.add_child(hc_mi)
			hoist_cables.append(hc_mi)
		var cw_cable := MeshInstance3D.new()
		cw_cable.name = "PinnacleCounterweightCable_%d" % lid
		cw_cable.mesh = cable_unit
		cw_cable.material_override = mat_lib.get_mat("rope")
		cw_cable.position = Vector3(lx, y_sheave, lz) + tan_d * cw_lat
		lifts_grp.add_child(cw_cable)

		var init_idx: int = 0 if lid == 0 else (lid % stops.size())
		var init_y: float = float((stops[init_idx] as Dictionary)["y"])
		cage.position.y = init_y
		var init_u: float = clampf((init_y - y0_l) / maxf(1.0, y_top_l - y0_l), 0.0, 1.0)
		var init_cw_y: float = lerpf(y_top_l + 4.0, y0_l + 2.0, init_u)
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
			"y0": y0_l, "y_mid": y_mid, "y_top": y_top_l, "y_sheave": y_sheave,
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

	MRArch._commit_st(grp, "FinRoostPlanks", plank_st, mat_lib.get_mat("plank"), 1)
	MRArch._commit_st(grp, "FinRoostTimbers", timber_st, mat_lib.get_mat("roost_tar_timber"), 1)
	MRArch._commit_st(grp, "FinRoostShingles", shingle_st, mat_lib.get_mat("shingle_warm"), 1, true, true)
	MRArch._commit_st(grp, "FinRoostThatch", thatch_st, mat_lib.get_mat("thatch_warm"), 1, true, true)
	MRArch._commit_st(grp, "FinRoostPartitions", wall_st, mat_lib.get_mat("wall_dark"), 1)
	MRArch._commit_st(grp, "FinRoostRopes", rope_st, mat_lib.get_mat("rope"), 1, false)
	MRArch._commit_st(grp, "SouthStairAshlar", stone_st, mat_lib.get_mat("mesa_cut_ashlar"), 1)
	MRArch._commit_st(grp, "SouthStairMasonry", ashlar_dk_st, mat_lib.get_mat("mesa_sandstone"), 1)
	MRArch._commit_st(grp, "FinRoostPennants", flag_st, mat_lib.get_mat("banner_wingclaw"), 1, false)


# ---------------------------------------------------------------------------
# 3. Mesa Residential Streets (Warm `~2600 K` Occupancy Windows), `49` Mesa &
#    Garden `beast-riders.glb` Buildings, Rock-Cut Storerooms, Market Stalls &
#    6-Terrace Palisaded Floor Farm Ring (`12` Farmhouses + `4` Gatehouses)!
# ---------------------------------------------------------------------------
func _build_mesa_dwellings_civic_and_floor_terraces(
	layout: RefCounted,
	mat_lib: RefCounted,
	interiors: RefCounted,
	town_root: Node3D,
	interiors_root: Node3D,
	lights_grp: Node3D
) -> void:
	var grp := Node3D.new()
	grp.name = "PinnacleTownAndTerraceFarms"
	town_root.add_child(grp)

	var col_sb := StaticBody3D.new()
	col_sb.name = "PinnacleTownStaticBody"
	grp.add_child(col_sb)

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
	var stone_st := SurfaceTool.new();     stone_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crop_gold_st := SurfaceTool.new(); crop_gold_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crop_grn_st := SurfaceTool.new();  crop_grn_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stake_st := SurfaceTool.new();     stake_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# A. The town's houses are the plan's kit pieces (C): each is furnished inside for the sim (beds, hearth, workstation);
	# its lamp panes are set on the kit house's own front wall once the kit city is built (D)
	for sl_v: Variant in layout.get("mesa_slots"):
		var sl: Dictionary = sl_v
		interiors.call("furnish_mesa_slot", sl, interiors_root)
		var cpos := Vector3(float(sl["x"]), float(sl["y"]), float(sl["z"]))
		if int(stats["tower_dwellings"]) % 5 == 0:
			_spawn_indoor_omni(lights_grp, cpos + Vector3(0.0, 2.35, 0.0), false, 1.18, 15.0, str(sl["id"]), str(sl["kind"]))
		stats["tower_dwellings"] = int(stats["tower_dwellings"]) + 1

	# B. The markets' stalls are the plan's kit stalls (C): each keeps its hold for the sim's goods
	for st_d_v: Variant in layout.get("market_stall_defs"):
		var st_d: Dictionary = st_d_v
		var spos: Vector3 = st_d["pos"]
		var syaw: float = float(st_d["yaw"])
		var sfwd := Vector3(sin(syaw), 0.0, cos(syaw))
		var stall_node := Node3D.new()
		stall_node.name = "StallHold_" + str(st_d["id"])
		stall_node.position = spos - sfwd * 0.45 + Vector3(0.0, 0.05, 0.0)
		interiors_root.add_child(stall_node)
		interiors.get("market_stalls").append({
			"id": str(st_d["id"]),
			"pos": spos,
			"yaw": syaw,
			"good": str(st_d["good"]),
			"node": stall_node,
			"hold_node": stall_node,
		})
		stats["market_stalls"] = int(stats["market_stalls"]) + 1

	# C. EVERY KIT BUILDING THE PLAN LAYS (PRT, PRG, PRF, PRC): the town's 520-odd lots, the Garden's great-houses and its
	# rock-cut stores, the farmhouses, the palisade's gates and watch posts, the bands' tents and pens: each from its own
	# kit's pack (beast-riders, and the Girder and Mav's Refuge ports in their towns' packs), the floor's seated on this
	# world's ground
	var kit_lots: Array = []
	for kl_v: Variant in layout.get("town_kit_lots"):
		var kl: Dictionary = (kl_v as Dictionary).duplicate()
		if bool(kl.get("seat", false)):
			kl["y"] = float(layout.call("terrain_h", float(kl["x"]), float(kl["z"])))
		kit_lots.append(kl)
	stats["kit_buildings"] = kit_lots.size()
	for cv_v: Variant in layout.get("town_civic_lots"):
		interiors.call("register_civic_lot_sim_anchors", cv_v as Dictionary, interiors_root)
		stats["town_civic_lots"] = int(stats["town_civic_lots"]) + 1
	for rf_v: Variant in layout.get("rock_cut_facades"):
		var rf: Dictionary = rf_v
		var rfp: Vector3 = rf["pos"]
		interiors.call("register_hold_anchor", "hold_" + str(rf["id"]), "storehouse", rfp + Vector3(sin(float(rf["yaw"])) * 3.8, 0.06, cos(float(rf["yaw"])) * 3.8), ["grain", "roasted_meat", "leather_tack", "cured_hides"], interiors_root, "town")
	var fh_i: int = 0
	for kl2: Dictionary in kit_lots:
		if not str(kl2["key"]).ends_with("br_bldg_farmhouse"):
			continue
		var fhp := Vector3(float(kl2["x"]), float(kl2["y"]), float(kl2["z"]))
		var fry: float = float(kl2["ry"])
		var ff := Vector3(sin(fry), 0.0, cos(fry))
		var fr := Vector3(cos(fry), 0.0, -sin(fry))
		interiors.call("register_hold_anchor", "hold_" + str(kl2["id"]), "farm", fhp + ff * (0.5 * float(kl2["d"]) + 2.5) + Vector3(0.0, 0.06, 0.0), ["grain", "glow_fungus", "dried_fish"], interiors_root, "town")
		for kb: int in range(6):
			interiors.get("bed_slots").append({"pos": fhp + fr * (float(kb - 3) * 1.1 + 0.55) + Vector3(0.0, 0.2, 0.0), "yaw": fry, "zone": "town", "tribe": "threehorn", "indoor": true})
		fh_i += 1

	# D. THE FIELDS (PRF.plan's cells): each cell laid on the drawn ground, its crop's colour; pens fenced
	for fc_v: Variant in layout.get("farm_cells"):
		var fc: Dictionary = fc_v
		var kind: String = str(fc["kind"])
		var cn: Array[Vector2] = fc["corners"]
		if cn.size() != 4 or kind == "farmstead":
			continue
		var cst: SurfaceTool = crop_gold_st if kind == "crop" else crop_grn_st
		_emit_ground_quad(cst, layout, cn, 0.18 if kind != "paddy" else 0.08)
		if kind == "pen":
			for e_i: int in range(4):
				var ea: Vector2 = cn[e_i]
				var eb: Vector2 = cn[(e_i + 1) % 4]
				var n_po: int = maxi(2, int(ceil(ea.distance_to(eb) / 3.0)))
				for k_po: int in range(n_po):
					var qp2: Vector2 = ea.lerp(eb, float(k_po) / float(n_po))
					MRTerrain._add_oriented_box_mesh(stake_st, Vector3(qp2.x, float(layout.call("terrain_h", qp2.x, qp2.y)) + 0.7, qp2.y), Vector3.UP, Vector3.RIGHT, 1.4, 0.16, 0.16)
		if int(stats.get("farm_cells", 0)) % 9 == 0:
			interiors.get("workstation_slots").append({
				"id": "ws_" + str(fc["id"]),
				"trade": "orchard_farmer" if kind == "orchard" else "bough_farmer",
				"pos": Vector3(float(fc["x"]), float(layout.call("terrain_h", float(fc["x"]), float(fc["z"]))) + 0.05, float(fc["z"])),
				"zone": "town",
			})
		stats["farm_cells"] = int(stats.get("farm_cells", 0)) + 1

	# THE PALISADE (PRF.plan's runs): stakes along every run, on the drawn ground; the gates and posts are kit pieces (C)
	for run_v: Variant in layout.get("palisade_runs"):
		var run: Array = run_v
		for ri: int in range(1, run.size()):
			var pa2: Vector2 = run[ri - 1]
			var pb2: Vector2 = run[ri]
			var n_st: int = maxi(1, int(roundf(pa2.distance_to(pb2) / 0.9)))
			for si_p: int in range(n_st):
				var qp: Vector2 = pa2.lerp(pb2, (float(si_p) + 0.5) / float(n_st))
				var pyp: float = float(layout.call("terrain_h", qp.x, qp.y))
				MRTerrain._add_oriented_box_mesh(stake_st, Vector3(qp.x, pyp + 2.1, qp.y), Vector3.UP, Vector3.RIGHT, 4.8, 0.36, 0.36)
				interiors.get("places").block(Vector3(qp.x, pyp, qp.y), 0.0, Vector3(0.36, 4.5, 0.36))
	for gt_v: Variant in layout.get("floor_palisade_gates"):
		var gt: Dictionary = gt_v
		var gyp: float = float(layout.call("terrain_h", float(gt["x"]), float(gt["z"])))
		var ga_r: float = float(gt["a"])
		var gtan := Vector3(cos(ga_r), 0.0, -sin(ga_r))
		var gout := Vector3(sin(ga_r), 0.0, cos(ga_r))
		_spawn_plaque(grp, mat_lib, Vector3(float(gt["x"]), gyp + 9.0, float(gt["z"])) + gout * 4.3, gtan, gout, str(gt["tlaai"]), "threehorn", Vector3(3.0, 0.58, 0.10))

	if not kit_lots.is_empty():
		var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
		town_br_city = br_city.build_plan({"lots": kit_lots})
		town_br_city.name = "PinnacleKitCity"
		grp.add_child(town_br_city)
		MRArch._build_kit_lot_colliders(br_city, kit_lots, town_br_city, interiors.get("places"))
		KratorMultikitCity.update_lighting(town_br_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)
		# D. THE HOUSEHOLDS' LAMP PANES (the sim lights them while a household is up after dark,
		# apply_room_occupancy_lights): two on each kit house's front, each laid on the house's own drawn wall (a ray from
		# in front of the house at lamp height against the piece's mesh in its own frame), never on a box's nominal face
		var lot_by_id := {}
		for kl3: Dictionary in kit_lots:
			lot_by_id[str(kl3["id"])] = kl3
		var hit_cache := {}
		for sl_v2: Variant in layout.get("mesa_slots"):
			var sl2: Dictionary = sl_v2
			var L3: Variant = lot_by_id.get(str(sl2["lot"]))
			if not (L3 is Dictionary):
				continue
			var xf := KratorMultikitCity._lot_transform(L3 as Dictionary)
			for x_l: float in [-1.0, 1.0]:
				var hit: Variant = _kit_front_at(br_city, L3 as Dictionary, x_l, hit_cache)
				if hit == null:
					continue
				var hp: Array = hit
				var lp: Vector3 = hp[0]
				var ln: Vector3 = hp[1]
				var wn: Vector3 = (xf.basis * ln).normalized()
				var wp: Vector3 = xf * lp + wn * 0.05
				_record_occupancy_window(str(sl2["id"]), str(sl2["kind"]), wp, Vector3(-wn.z, 0.0, wn.x), wn, 0.8, 0.8)

	MRArch._commit_st(grp, "MesaDwellingCaneWalls", wall_cane_st, mat_lib.get_mat("wall_cane"), 3)
	MRArch._commit_st(grp, "MesaDwellingDarkWalls", wall_dark_st, mat_lib.get_mat("wall_dark"), 3)
	MRArch._commit_st(grp, "MesaDwellingTimbers", timber_st, mat_lib.get_mat("timber"), 3)
	MRArch._commit_st(grp, "MesaDwellingPlanks", plank_st, mat_lib.get_mat("plank"), 3)
	MRArch._commit_st(grp, "MesaDwellingThatch", thatch_st, mat_lib.get_mat("thatch_warm"), 1, true, true)
	MRArch._commit_st(grp, "MesaDwellingShingles", shingle_st, mat_lib.get_mat("shingle_mahogany"), 1, true, true)
	MRArch._commit_st(grp, "MesaDwellingCrimson", crimson_st, mat_lib.get_mat("lacquer_crimson"), 3)
	MRArch._commit_st(grp, "MesaDwellingGilt", gilt_st, mat_lib.get_mat("gilt_bronze"), 3)
	MRArch._commit_st(grp, "MarketAwningsWarm", aw_warm_st, mat_lib.get_mat("awning_striped_warm"), 1, false)
	MRArch._commit_st(grp, "MarketAwningsJade", aw_jade_st, mat_lib.get_mat("awning_striped_jade"), 1, false)
	MRArch._commit_st(grp, "MesaWindowsWarm", win_warm_st, mat_lib.get_mat("window_warm"), 1, false)
	_commit_occupancy_windows(grp, "PinnacleOccupancyWindows", mat_lib.get_mat("window_occupancy"))
	MRArch._commit_st(grp, "TerraceRetainingWalls", stone_st, mat_lib.get_mat("mesa_cut_ashlar"), 1)
	MRArch._commit_st(grp, "TerraceFonioCrops", crop_gold_st, mat_lib.get_mat("crop_fonio_gold"), 1)
	MRArch._commit_st(grp, "TerraceMilletCrops", crop_grn_st, mat_lib.get_mat("crop_millet_green"), 1)
	MRArch._commit_st(grp, "FloorPalisadeStakes", stake_st, mat_lib.get_mat("tarred_stake"), 1)


func _build_pinnacle_decals_and_rain_ripples(layout: RefCounted, mat_lib: RefCounted, town_root: Node3D) -> void:
	var dec_grp := Node3D.new()
	dec_grp.name = "PinnacleDecalsAndRainRipples"
	town_root.add_child(dec_grp)

	var ripple_quad := PlaneMesh.new()
	ripple_quad.size = Vector2(22.0, 22.0)
	for rp_pos: Vector3 in [
		Vector3(0.0, 250.03, -242.0),
		Vector3(58.0, 250.03, 368.0),
		Vector3(0.0, 305.03, 10.0),
		(layout.get("fair_ground") as Dictionary)["pos"] as Vector3 + Vector3(0.0, 0.04, 0.0),
	]:
		var rmi := MeshInstance3D.new()
		rmi.name = "RainRippleSheet"
		rmi.mesh = ripple_quad
		rmi.position = rp_pos
		rmi.material_override = mat_lib.get_mat("rain_ripple_surface")
		rmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		dec_grp.add_child(rmi)
		stats["rain_ripple_sheets"] = int(stats["rain_ripple_sheets"]) + 1
	var _unused_l := layout


## where a kit piece's own front wall is at lamp height, in the piece's frame: a ray from in front of the piece (+z, its
## front) back toward it 1.75 m (or 2.6 m) over the household's floor, at a lateral offset either side of the door (side -1 or 1); [point, outward
## normal] or null. Tried at 0.3, 0.2, 0.38 and 0.12 of the piece's width; cached by piece and side.
static func _kit_front_at(city: RefCounted, L: Dictionary, side: float, cache: Dictionary) -> Variant:
	var parsed: Dictionary = KratorKits.parse_key(str(L.get("key", "")), "beast-riders")
	var protos: Dictionary = city.get("protos")
	var pid: String = str(parsed["qkey"]) + "#" + str(int(L.get("v", 0)))
	if not protos.has(pid):
		pid = str(parsed["qkey"]) + "#0"
	if not protos.has(pid):
		return null
	var ck: String = pid + "|" + str(side)
	if cache.has(ck):
		return cache[ck]
	var P: Dictionary = protos[pid]
	var b: Array = ((P.get("meta", {}) as Dictionary).get("lighting", {}) as Dictionary).get("bounds", [])
	var x0: float = float(b[0]) if b.size() == 6 else -float(L.get("w", 8.0)) * 0.5
	var x1: float = float(b[3]) if b.size() == 6 else float(L.get("w", 8.0)) * 0.5
	var z1: float = float(b[5]) if b.size() == 6 else float(L.get("d", 8.0)) * 0.5
	var z0: float = float(b[2]) if b.size() == 6 else -float(L.get("d", 8.0)) * 0.5
	var res: Variant = null
	# the household's floor: a house on stilts lives a storey up (the pack's habY0)
	var hab: float = float(((P.get("meta", {}) as Dictionary).get("lighting", {}) as Dictionary).get("habY0", 0.0))
	for try_v: Variant in [[0.3, 1.75], [0.2, 1.75], [0.38, 1.75], [0.12, 1.75], [0.3, 2.6], [0.2, 2.6]]:
		var frac: float = float((try_v as Array)[0])
		var y_l: float = hab + float((try_v as Array)[1])
		var x: float = lerpf(0.5 * (x0 + x1), (x1 if side > 0.0 else x0), frac / 0.5)
		var a := Vector3(x, y_l, z1 + 2.0)
		var e := Vector3(x, y_l, z0 - 0.5)
		var best_z: float = -1e9
		var best_n := Vector3.ZERO
		for surf_v: Variant in (P.get("surfaces", []) as Array):
			var surf: Dictionary = surf_v
			if bool(surf.get("glass", false)) or bool(surf.get("non_structural", false)):
				continue
			var arr: Array = surf["arrays"]
			var vtx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var n_t: int = idx.size() / 3 if idx.size() > 0 else vtx.size() / 3
			for t: int in range(n_t):
				var p0: Vector3 = vtx[idx[3 * t]] if idx.size() > 0 else vtx[3 * t]
				var p1: Vector3 = vtx[idx[3 * t + 1]] if idx.size() > 0 else vtx[3 * t + 1]
				var p2: Vector3 = vtx[idx[3 * t + 2]] if idx.size() > 0 else vtx[3 * t + 2]
				var h: Variant = Geometry3D.segment_intersects_triangle(a, e, p0, p1, p2)
				if h != null and (h as Vector3).z > best_z:
					best_z = (h as Vector3).z
					var n: Vector3 = (p1 - p0).cross(p2 - p0).normalized()
					best_n = -n if n.z < 0.0 else n
		# the first thing the ray meets must be the front wall: upright, facing out, in the front 40% of the piece (a ray
		# through a door or window would meet the back wall's inside)
		if best_z > z0 + 0.6 * (z1 - z0) and best_n.z > 0.35 and absf(best_n.y) < 0.5:
			res = [Vector3(x, y_l, best_z), Vector3(best_n.x, 0.0, best_n.z).normalized()]
			break
	cache[ck] = res
	return res



## the Deep Root as PRD.plan lays it: every leg of the passage a hewn tunnel (floor, walls, roof) 5.4 m high, the hall a
## room of the plan's size on its axis with a vault's height, its roof open under the light well, the shaft up through
## the top; the stack fig over the well with its roots down it; the rock behind the door's carved face; a lamp lit in
## each niche
func _build_deep_root(cav: Dictionary, st: SurfaceTool, root_st: SurfaceTool, col_sb: StaticBody3D, grp: Node3D,
		mat_lib: RefCounted, lights_grp: Node3D) -> void:
	var c: Vector3 = cav["center"]
	var u2: Vector2 = cav["u"]
	var v2: Vector2 = cav["v"]
	var U := Vector3(u2.x, 0.0, u2.y)
	var V := Vector3(v2.x, 0.0, v2.y)
	var hl: float = float(cav["hall_l"]) * 0.5
	var hw: float = float(cav["hall_w"]) * 0.5
	var H: float = float(cav["hall_h"]) + float(cav["hall_rise"])
	var ph: float = float(cav["pass_h"])
	var path: Array[Vector3] = cav["path"]
	var pw: Array[float] = cav["path_w"]
	var local := func(p: Vector3) -> Vector2: return Vector2((p - c).dot(U), (p - c).dot(V))
	var in_hall := func(p: Vector3) -> bool:
		var l: Vector2 = local.call(p)
		return absf(l.x) < hl - 0.05 and absf(l.y) < hw - 0.05
	# THE PASSAGE: a leg from each point to the next
	var entry := Vector2.ZERO
	var entry_w: float = 5.0
	for i: int in range(1, path.size()):
		var a: Vector3 = path[i - 1]
		var b: Vector3 = path[i]
		var w: float = maxf(pw[i - 1], pw[i])
		if in_hall.call(b) and not in_hall.call(a):
			# the leg ends in the hall: its tunnel stops at the hall's wall
			var la: Vector2 = local.call(a)
			var lb: Vector2 = local.call(b)
			var t: float = 1.0
			if absf(lb.x - la.x) > 1e-3:
				t = clampf((signf(la.x) * hl - la.x) / (lb.x - la.x), 0.0, 1.0)
			entry = la.lerp(lb, t)
			entry_w = w
			_emit_tread_way(st, col_sb, [a, b] as Array[Vector3], w)
			b = a.lerp(b, t)
		else:
			_emit_tread_way(st, col_sb, [a, b] as Array[Vector3], w)
		var dv: Vector3 = b - a
		if dv.length() < 0.05:
			continue
		var dn: Vector3 = dv.normalized()
		var sd := Vector3(-dv.z, 0.0, dv.x).normalized()
		var mid: Vector3 = (a + b) * 0.5
		for sg: float in [-1.0, 1.0]:
			var wc: Vector3 = mid + sd * sg * (w * 0.5 + 0.4) + Vector3(0.0, ph * 0.5, 0.0)
			MRTerrain._add_oriented_box_mesh(st, wc, dn, sd, dv.length() + 0.9, ph + 1.0, 0.8)
			MRTerrain._add_oriented_box_collider(col_sb, wc, dn, sd, dv.length() + 0.9, ph + 1.0, 0.8)
		MRTerrain._add_oriented_box_mesh(st, mid + Vector3(0.0, ph + 0.3, 0.0), dn, sd, dv.length() + 0.9, 0.6, w + 1.6)
	# THE HALL: floor, walls (the passage's end open), the roof at the vault's crown, open under the light well
	MRTerrain._add_oriented_box_mesh(st, c - Vector3(0.0, 0.35, 0.0), U, V, hl * 2.0 + 1.6, 0.7, hw * 2.0 + 1.6)
	MRTerrain._add_oriented_box_collider(col_sb, c - Vector3(0.0, 0.35, 0.0), U, V, hl * 2.0 + 1.6, 0.7, hw * 2.0 + 1.6)
	var wall := func(c0: Vector2, c1: Vector2) -> void:
		var p0: Vector3 = c + U * c0.x + V * c0.y
		var p1: Vector3 = c + U * c1.x + V * c1.y
		var d: Vector3 = p1 - p0
		if d.length() < 0.1:
			return
		var s_n := Vector3(-d.z, 0.0, d.x).normalized()
		var m: Vector3 = (p0 + p1) * 0.5 + Vector3(0.0, H * 0.5, 0.0)
		MRTerrain._add_oriented_box_mesh(st, m, d.normalized(), s_n, d.length() + 1.6, H + 0.6, 0.8)
		MRTerrain._add_oriented_box_collider(col_sb, m, d.normalized(), s_n, d.length() + 1.6, H + 0.6, 0.8)
	wall.call(Vector2(-hl, -hw - 0.4), Vector2(hl, -hw - 0.4))
	wall.call(Vector2(-hl, hw + 0.4), Vector2(hl, hw + 0.4))
	for ex: float in [-1.0, 1.0]:
		var xe: float = ex * (hl + 0.4)
		if entry != Vector2.ZERO and signf(entry.x) == ex:
			var g0: float = entry.y - entry_w * 0.5 - 0.2
			var g1: float = entry.y + entry_w * 0.5 + 0.2
			wall.call(Vector2(xe, -hw), Vector2(xe, g0 - 0.8))
			wall.call(Vector2(xe, g1 + 0.8), Vector2(xe, hw))
			# over the opening, from the passage's roof to the hall's
			var mo: Vector3 = c + U * xe + V * entry.y + Vector3(0.0, (ph + H) * 0.5 + 0.3, 0.0)
			MRTerrain._add_oriented_box_mesh(st, mo, V, U, g1 - g0, H - ph, 0.8)
		else:
			wall.call(Vector2(xe, -hw), Vector2(xe, hw))
	var wl: Vector2 = local.call(Vector3((cav["well_c"] as Vector2).x, c.y, (cav["well_c"] as Vector2).y))
	var wr: float = float(cav["skylight_r"]) + 0.4
	var roof := func(a0: float, a1: float, b0: float, b1: float) -> void:
		if a1 - a0 < 0.1 or b1 - b0 < 0.1:
			return
		var m: Vector3 = c + U * (0.5 * (a0 + a1)) + V * (0.5 * (b0 + b1)) + Vector3(0.0, H + 0.4, 0.0)
		MRTerrain._add_oriented_box_mesh(st, m, U, V, a1 - a0 + 0.8, 0.8, b1 - b0 + 0.8)
	roof.call(-hl - 0.8, wl.x - wr, -hw - 0.8, hw + 0.8)
	roof.call(wl.x + wr, hl + 0.8, -hw - 0.8, hw + 0.8)
	roof.call(wl.x - wr, wl.x + wr, -hw - 0.8, wl.y - wr)
	roof.call(wl.x - wr, wl.x + wr, wl.y + wr, hw + 0.8)
	# THE LIGHT WELL: its shaft from the hall's roof up to the top
	var wc3 := Vector3((cav["well_c"] as Vector2).x, 0.0, (cav["well_c"] as Vector2).y)
	var y_r: float = c.y + H
	var y_t: float = 250.0
	for k: int in range(16):
		var a_k: float = (float(k) + 0.5) / 16.0 * TAU
		var o_k := Vector3(cos(a_k), 0.0, sin(a_k))
		var t_k := Vector3(-o_k.z, 0.0, o_k.x)
		MRTerrain._add_oriented_box_mesh(st, wc3 + o_k * (wr + 0.4) + Vector3(0.0, 0.5 * (y_r + y_t), 0.0), t_k, o_k, TAU * (wr + 0.4) / 16.0 + 0.3, y_t - y_r + 0.4, 0.8)
	var fig: Dictionary = cav.get("fig", {})
	# THE STACK FIG over the light well (89f-host-cavern.js): its trunk, five crowns, and roots from its foot over the lip
	# and down the well
	if not fig.is_empty():
		var fp := Vector3(float(fig["x"]), float(fig["y"]), float(fig["z"]))
		var fh2: float = float(fig.get("H", 16.0))
		var tr := MeshInstance3D.new()
		tr.name = "DeepRootStackFig"
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.55
		cyl.bottom_radius = 1.1
		cyl.height = fh2 * 0.55
		cyl.radial_segments = 10
		tr.mesh = cyl
		tr.material_override = mat_lib.get_mat("bark_deadwood")
		tr.position = fp + Vector3(0.0, fh2 * 0.275, 0.0)
		grp.add_child(tr)
		MRTerrain._add_oriented_box_collider(col_sb, tr.position, Vector3.UP, Vector3.RIGHT, fh2 * 0.55, 1.4, 1.4)
		for k_c: int in range(5):
			var a_c: float = float(k_c) * 1.26
			var r_c: float = 2.5 + 1.5 * float(k_c % 2)
			var cr := MeshInstance3D.new()
			var sph := SphereMesh.new()
			sph.radius = 3.4 + 0.6 * float(k_c % 3)
			sph.height = sph.radius * 2.0
			sph.radial_segments = 12
			sph.rings = 6
			cr.mesh = sph
			cr.material_override = mat_lib.get_mat("foliage_banyan")
			cr.scale = Vector3(1.2, 0.75, 1.2)
			cr.position = fp + Vector3(cos(a_c) * r_c, fh2 * 0.62 + float(k_c % 3) * 1.4, sin(a_c) * r_c)
			grp.add_child(cr)
		# the roots from the trunk's foot over the well's lip, then down
		var to_w := Vector3(wc3.x - fp.x, 0.0, wc3.z - fp.z)
		var dl: float = maxf(0.01, to_w.length())
		for k_r: int in range(14):
			var a_r: float = float(k_r) / 14.0 * TAU
			var s0 := Vector3(fp.x + cos(a_r) * 0.9, fp.y + 0.6, fp.z + sin(a_r) * 0.9)
			var lip := Vector3(wc3.x - to_w.x / dl * (wr - 1.0) + cos(a_r) * 0.8, fp.y - 1.5, wc3.z - to_w.z / dl * (wr - 1.0) + sin(a_r) * 0.8)
			var mid2 := Vector3((s0.x + lip.x) * 0.5, fp.y + 0.2, (s0.z + lip.z) * 0.5)
			var hsh2: float = fposmod(sin(float(k_r) * 78.233) * 43758.5453, 1.0)
			# the station's root length (fig.roots m, 0.8 to 1.2 of it), from the fig's foot
			var bot := Vector3(lip.x + cos(a_r) * 0.3, fp.y - float(fig.get("roots", 17.0)) * (0.8 + 0.4 * hsh2), lip.z + sin(a_r) * 0.3)
			var th2: float = 0.14 + 0.1 * float(k_r % 3)
			var prev2: Vector3 = s0
			# hanging, a root sways a little either way on its way down
			var side_r := Vector3(-sin(a_r), 0.0, cos(a_r))
			var dn1: Vector3 = lip.lerp(bot, 0.35) + side_r * (0.5 * (hsh2 - 0.5)) + Vector3(cos(a_r), 0.0, sin(a_r)) * 0.25
			var dn2: Vector3 = lip.lerp(bot, 0.7) - side_r * (0.6 * (hsh2 - 0.3))
			for q_r: Vector3 in [mid2, lip, dn1, dn2, bot]:
				var rv2: Vector3 = q_r - prev2
				MRTerrain._add_oriented_box_mesh(root_st, (prev2 + q_r) * 0.5, rv2.normalized(), Vector3(-sin(a_r), 0.0, cos(a_r)), rv2.length() + 0.1, th2, th2)
				prev2 = q_r
	# the rock behind the carved face: the face stands where the station's wall was; this world's wall is drawn a little
	# differently, so the cut is lined from the face's back into the wall (cheeks either side of the passage, a lintel over
	# it), the gap closed and the opening cut through the wall framed
	for d0_v: Variant in ((PRPlan.plan().get("cavern", {}) as Dictionary).get("dress", []) as Array):
		var F: Dictionary = d0_v
		if str(F.get("key", "")) != "br_bldg_rock_cavern_door":
			continue
		var ry_f: float = float(F.get("ry", 0.0))
		var fw := Vector3(sin(ry_f), 0.0, cos(ry_f))
		var lat := Vector3(cos(ry_f), 0.0, -sin(ry_f))
		var fc := Vector3(float(F["x"]), float(F["y"]), float(F["z"]))
		var half_w: float = float(F.get("w", 16.9)) * 0.5 - 0.2
		var fh: float = float(F.get("h", 14.8)) - 0.4
		var depth: float = 9.0
		var back: Vector3 = fc - fw * (float(F.get("d", 3.2)) * 0.5 + depth * 0.5 - 0.1)
		var pw2: float = float(pw[0]) * 0.5 + 0.8
		var cw: float = half_w - pw2
		for sg_f: float in [-1.0, 1.0]:
			var cc: Vector3 = back + lat * sg_f * (pw2 + cw * 0.5) + Vector3(0.0, fh * 0.5, 0.0)
			MRTerrain._add_oriented_box_mesh(st, cc, lat, fw, cw, fh, depth)
			MRTerrain._add_oriented_box_collider(col_sb, cc, lat, fw, cw, fh, depth)
		var lh: float = fh - (ph + 0.6)
		MRTerrain._add_oriented_box_mesh(st, back + Vector3(0.0, ph + 0.6 + lh * 0.5, 0.0), lat, fw, pw2 * 2.0 + 0.1, lh, depth)
	# the plaque over the door, and a lamp in each lamp niche (the station's five shrines)
	var dp: Vector3 = cav["portal_pos"]
	var dn2: Vector2 = cav["door_n"]
	var dN := Vector3(dn2.x, 0.0, dn2.y)
	_spawn_plaque(grp, mat_lib, dp + Vector3(0.0, 7.2, 0.0) + dN * 1.2, Vector3(dN.z, 0.0, -dN.x), dN, str(cav["tlaai"]), "quetzal", Vector3(2.8, 0.58, 0.10))
	for d_v: Variant in ((PRPlan.plan().get("cavern", {}) as Dictionary).get("dress", []) as Array):
		var D: Dictionary = d_v
		if str(D.get("key", "")) != "br_bldg_rock_lamp_niche" and str(D.get("key", "")) != "br_bldg_rock_tribe_niche":
			continue
		var ry_d: float = float(D.get("ry", 0.0))
		var fwd := Vector3(sin(ry_d), 0.0, cos(ry_d))
		var lp := Vector3(float(D["x"]), float(D["y"]) + 2.0, float(D["z"])) + fwd * 0.9
		var shrine: bool = str(D["key"]) == "br_bldg_rock_lamp_niche"
		_spawn_indoor_omni(lights_grp, lp, false, 1.35 if shrine else 0.8, 16.0 if shrine else 9.0, "deep_root_cavern", "shrine")



## the Stair as 89-host-roosts.js draws it, from the station's tread records [x, y, z, r, k, rf, w]
func _build_stair(sst: Dictionary, stone_st: SurfaceTool, dk_st: SurfaceTool, plank_st: SurfaceTool, timber_st: SurfaceTool,
		rope_st: SurfaceTool, shingle_st: SurfaceTool, col_sb: StaticBody3D) -> void:
	var raw: Array = sst["raw"]
	if raw.size() < 2:
		return
	var c: Vector2 = sst["c"]
	var w0: float = float(sst["w"])
	var P := func(p: Array) -> Vector3: return Vector3(float(p[0]), float(p[1]), float(p[2]))
	# a point moved dr out from the mesa's centre (and dy up)
	var ray := func(p: Vector3, dr: float, dy: float) -> Vector3:
		var a: float = atan2(p.z - c.y, p.x - c.x)
		return Vector3(p.x + cos(a) * dr, p.y + dy, p.z + sin(a) * dr)
	var sh: int = clampi(int(sst["shoulder"]), 1, raw.size() - 1)
	var head: Array[Vector3] = []
	for i: int in range(sh + 1):
		head.append(P.call(raw[i]))
	_emit_tread_way(stone_st, col_sb, head, float((raw[0] as Array)[6]) if (raw[0] as Array).size() > 6 else w0)
	# the run, flight by flight (k): each flight carries the last tread of the one before
	var segs: Array = []
	var seg: Array = []
	for i2: int in range(sh, raw.size()):
		var p: Array = raw[i2]
		if not seg.is_empty() and int((seg[seg.size() - 1] as Array)[4]) != int(p[4]):
			segs.append(seg)
			var last: Array = (seg[seg.size() - 1] as Array).duplicate()
			last[4] = p[4]
			seg = [last]
		seg.append(p)
	segs.append(seg)
	for sg_v: Variant in segs:
		var sg: Array = sg_v
		if sg.size() < 2:
			continue
		var odd: bool = int((sg[0] as Array)[4]) % 2 == 1
		var ww: float = float((sg[sg.size() - 1] as Array)[6]) if (sg[sg.size() - 1] as Array).size() > 6 else w0
		var pts: Array[Vector3] = []
		for q_v: Variant in sg:
			pts.append(P.call(q_v))
		_emit_tread_way(plank_st if odd else stone_st, col_sb, pts, ww)
		if odd:
			# the gallery: a rope rail on posts along its outer edge, brackets and ledgers into the rock 3.6 m under it
			for i3: int in range(0, sg.size(), 5):
				var q: Array = sg[i3]
				var pq: Vector3 = pts[i3]
				var o: Vector3 = ray.call(pq, ww * 0.5, 0.0)
				var inn: Vector3 = ray.call(pq, -ww * 0.5, 0.0)
				MRTerrain._add_oriented_box_mesh(timber_st, o + Vector3(0.0, 0.5, 0.0), Vector3.UP, (o - inn).normalized(), 1.1, 0.14, 0.14)
				var rf: float = float(q[5]) if q.size() > 5 and q[5] != null else 0.0
				if rf > 0.0:
					var ft: Vector3 = ray.call(pq, rf - 0.3 - float(q[3]), -3.6)
					for e: Vector3 in [o, inn]:
						var top_e: Vector3 = e - Vector3(0.0, 0.2, 0.0)
						var dv: Vector3 = top_e - ft
						MRTerrain._add_oriented_box_mesh(timber_st, (ft + top_e) * 0.5, dv.normalized(), Vector3(-dv.z, 0.0, dv.x).normalized(), dv.length(), 0.3, 0.3)
			for i4: int in range(1, pts.size()):
				var a: Vector3 = ray.call(pts[i4 - 1], ww * 0.5, 1.0)
				var b: Vector3 = ray.call(pts[i4], ww * 0.5, 1.0)
				if a.distance_to(b) > 0.05:
					MRTerrain._add_oriented_box_mesh(rope_st, (a + b) * 0.5, (b - a).normalized(), Vector3(-(b - a).z, 0.0, (b - a).x).normalized(), a.distance_to(b), 0.06, 0.06)
		else:
			# the masonry under the cut flight: from both edges down to the rock 2.7 m under it
			for i5: int in range(sg.size() - 1):
				var p0: Array = sg[i5]
				var p1: Array = sg[i5 + 1]
				var r0: float = float(p0[5]) if p0.size() > 5 and p0[5] != null and float(p0[5]) > 0.0 else float(p0[3])
				var r1: float = float(p1[5]) if p1.size() > 5 and p1[5] != null and float(p1[5]) > 0.0 else float(p1[3])
				var fp: Vector3 = ray.call(pts[i5], r0 - 0.2 - float(p0[3]), -2.7)
				var fq: Vector3 = ray.call(pts[i5 + 1], r1 - 0.2 - float(p1[3]), -2.7)
				for sd: float in [0.5, -0.5]:
					var e0: Vector3 = ray.call(pts[i5], ww * sd, 0.0)
					var e1: Vector3 = ray.call(pts[i5 + 1], ww * sd, 0.0)
					_quad_both(dk_st, e0, e1, fq, fp)
			# the parapet: a stone coping every second tread along the outer edge
			for i6: int in range(0, sg.size() - 2, 2):
				var a2: Vector3 = ray.call(pts[i6], ww * 0.5, 0.45)
				var b2: Vector3 = ray.call(pts[i6 + 2], ww * 0.5, 0.45)
				if a2.distance_to(b2) > 0.05:
					var d2: Vector3 = (b2 - a2).normalized()
					var s2 := Vector3(-d2.z, 0.0, d2.x).normalized()
					MRTerrain._add_oriented_box_mesh(stone_st, (a2 + b2) * 0.5, d2, s2, a2.distance_to(b2) + 0.1, 0.9, 0.5)
					MRTerrain._add_oriented_box_collider(col_sb, (a2 + b2) * 0.5, d2, s2, a2.distance_to(b2) + 0.1, 0.9, 0.5)
	# THE LANDINGS: a stone platform at each turn, from the cut flight's inner edge out past the gallery, on its wedge
	for L_v: Variant in (sst["slabs"] as Array):
		var L: Dictionary = L_v
		var y: float = float(L["y"])
		var E: Array = L["ends"]
		if E.size() < 2:
			continue
		var outer: float = float(L["outer"])
		var rf_l: float = (float(L["rf"]) if L.get("rf") != null and float(L["rf"]) > 0.0 else float((E[1] as Dictionary)["inner"]) + 1.5) - 0.2
		var A := func(a: float, r: float, h: float) -> Vector3: return Vector3(c.x + cos(a) * r, y + h, c.y + sin(a) * r)
		for i7: int in range(E.size() - 1):
			var e: Dictionary = E[i7]
			var f: Dictionary = E[i7 + 1]
			var ea: float = float(e["a"])
			var fa: float = float(f["a"])
			_quad_both(stone_st, A.call(ea, float(e["inner"]), 0.02), A.call(ea, outer, 0.02), A.call(fa, outer, 0.02), A.call(fa, float(f["inner"]), 0.02))
			_quad_both(dk_st, A.call(ea, outer, 0.0), A.call(fa, outer, 0.0), A.call(fa, rf_l, -3.0), A.call(ea, rf_l, -3.0))
			_quad_both(dk_st, A.call(ea, float(e["inner"]), 0.0), A.call(fa, float(f["inner"]), 0.0), A.call(fa, rf_l, -3.0), A.call(ea, rf_l, -3.0))
			var m: Vector3 = (A.call(ea, (float(e["inner"]) + outer) * 0.5, -0.15) + A.call(fa, (float(f["inner"]) + outer) * 0.5, -0.15)) * 0.5
			var dl: Vector3 = A.call(fa, outer, 0.0) - A.call(ea, outer, 0.0)
			var ln: float = maxf(dl.length(), 0.3)
			var sdl := Vector3(-dl.z, 0.0, dl.x).normalized()
			MRTerrain._add_oriented_box_collider(col_sb, m, dl.normalized() if dl.length() > 0.01 else Vector3.RIGHT, sdl if dl.length() > 0.01 else Vector3.BACK, ln + 0.2, 0.3, absf(outer - float(e["inner"])) + 0.4)
			var c0: Vector3 = A.call(ea, outer - 0.25, 0.45)
			var c1: Vector3 = A.call(fa, outer - 0.25, 0.45)
			if c0.distance_to(c1) > 0.05:
				MRTerrain._add_oriented_box_mesh(stone_st, (c0 + c1) * 0.5, (c1 - c0).normalized(), Vector3(-(c1 - c0).z, 0.0, (c1 - c0).x).normalized(), c0.distance_to(c1) + 0.1, 0.9, 0.5)
				MRTerrain._add_oriented_box_collider(col_sb, (c0 + c1) * 0.5, (c1 - c0).normalized(), Vector3(-(c1 - c0).z, 0.0, (c1 - c0).x).normalized(), c0.distance_to(c1) + 0.1, 0.9, 0.5)
	# the path of steps down the debris slope, 2.4 m wide, seated on this world's ground
	var gpts: Array[Vector3] = []
	for g_v: Variant in (sst["ground"] as Array):
		gpts.append((g_v as Vector3) + Vector3(0.0, 0.15, 0.0))
	if gpts.size() > 1:
		_emit_tread_way(stone_st, col_sb, gpts, 2.4)


## a quad drawn from both sides (the Stair's masonry is seen from below and above)
static func _quad_both(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var n: Vector3 = (b - a).cross(d - a)
	if n.length_squared() < 1e-8:
		n = (c - a).cross(d - b)
	if n.length_squared() < 1e-8:
		return
	n = n.normalized()
	for side: float in [1.0, -1.0]:
		var nn: Vector3 = n * side
		MRTerrain._emit_quad_outward(st, a, nn, Vector2(a.x + a.z, a.y) * 0.25, b, nn, Vector2(b.x + b.z, b.y) * 0.25,
			c, nn, Vector2(c.x + c.z, c.y) * 0.25, d, nn, Vector2(d.x + d.z, d.y) * 0.25)



## a way of the station's treads (a stair, a ramp, a climb): a slab from each point to the next, walkable, with colliders
static func _emit_tread_way(st: SurfaceTool, col_sb: StaticBody3D, pts: Array[Vector3], w: float) -> void:
	for i: int in range(1, pts.size()):
		var a: Vector3 = pts[i - 1]
		var b: Vector3 = pts[i]
		var dv: Vector3 = b - a
		var hl: float = Vector2(dv.x, dv.z).length()
		if hl < 0.05:
			continue
		var side := Vector3(-dv.z, 0.0, dv.x).normalized()
		# a sloped flight from each tread to the next (walkable: the station's stairs rise about 32 degrees)
		var mid: Vector3 = (a + b) * 0.5 - Vector3(0.0, 0.16, 0.0)
		MRTerrain._add_oriented_box_mesh(st, mid, dv.normalized(), side, dv.length() + 0.08, 0.32, w)
		MRTerrain._add_oriented_box_collider(col_sb, mid, dv.normalized(), side, dv.length() + 0.08, 0.34, w)


## a field cell laid on the drawn ground: its four corners split 4 x 4, each vertex at the ground's height plus lift
static func _emit_ground_quad(st: SurfaceTool, layout: RefCounted, cn: Array[Vector2], lift: float) -> void:
	var n: int = 4
	var g: Array = []
	for i: int in range(n + 1):
		var row: Array = []
		var u: float = float(i) / float(n)
		for j: int in range(n + 1):
			var v: float = float(j) / float(n)
			var p: Vector2 = cn[0].lerp(cn[1], u).lerp(cn[3].lerp(cn[2], u), v)
			row.append(Vector3(p.x, float(layout.call("terrain_h", p.x, p.y)) + lift, p.y))
		g.append(row)
	for i2: int in range(n):
		for j2: int in range(n):
			var a: Vector3 = g[i2][j2]
			var b: Vector3 = g[i2 + 1][j2]
			var c: Vector3 = g[i2 + 1][j2 + 1]
			var d: Vector3 = g[i2][j2 + 1]
			for tri: Array in [[a, b, c], [a, c, d]]:
				var t0: Vector3 = tri[0]
				var t1: Vector3 = tri[1]
				var t2: Vector3 = tri[2]
				# Godot's front faces wind clockwise seen from the normal's side: face the sky
				if (t1 - t0).cross(t2 - t0).y > 0.0:
					var tmp: Vector3 = t1
					t1 = t2
					t2 = tmp
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(t0.x, t0.z) * 0.25)
				st.add_vertex(t0)
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(t1.x, t1.z) * 0.25)
				st.add_vertex(t1)
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(t2.x, t2.z) * 0.25)
				st.add_vertex(t2)
