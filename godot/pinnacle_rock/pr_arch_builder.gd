extends "res://girder/gi_arch_builder.gd"
## Builds the 3-Tier Red-Sandstone Mesa Architecture & Cliff Infrastructure of Godot-Native
## Pinnacle Rock (`Tsé-Íí'áh` — `3,000` town residents):
##   1. Monumental 3-Tier Cross-Bedded Red Sandstone Mesa (`+250 m` Main Mesa w/ 7 Buttress Spurs &
##      stepped shoulder, `+305 m` Garden's Mesa w/ 16 Garden Pinnacles, `+415 m` Heart Mesa w/ 3 central
##      spires to `+545 m`), 10 Rim Fins, Balanced Shrine Rock, and strewn sandstone talus boulders.
##   2. Subterranean **Deep Root Sanctuary Cavern** (`y = 232 m`) beneath a `r = 5.2 m` skylight &
##      ring of 12 standing stones, with walkable spiral descent, 12 tribe niches & hanging fig roots.
##   3. Cantilevered Wing Fin & Garden Spire Roost Rings (`42+` flyer stalls + keeper shelters),
##      `4` Catenary Fin-to-Fin Rope Bridges, the **Great South Stair**, and **`4` Working `AnimatableBody3D`
##      Cliff/Garden Capstan Elevators (`[E]`)** with shingled `CageRoofCanopy` roofs, braced 2-rail
##      counterweight guide tracks, top & bottom iron guide shoes clasping the rails, pulley sheaves & live cables!
##   4. Crown Round Tajug Assembly Hall, `34` Striped Market Stalls, `49` `beast-riders.glb` Mesa & Garden
##      Civic/Wing/Great-House buildings, `10` Rock-Cut Storerooms, `50` Double-Fronted Mesa Dwellings w/
##      warm (`~2600 K`) occupancy windows, and the 6-Terrace Palisaded Floor Farm Ring (`4` Gatehouses + `12` Farmhouses).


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

	# A. Tier 1 — Main Mesa (`y = 250 m`, `rx = 330, rz = 465`) with Broad Stepped Base Skirt & Skylight Cutout!
	var n_mesa: int = 72
	var y_base: float = 20.0
	var y_mid_step: float = 115.0
	var y_shld: float = 222.0
	var y_top: float = 250.0
	for i: int in range(n_mesa):
		var a0: float = float(i) / float(n_mesa) * TAU
		var a1: float = float(i + 1) / float(n_mesa) * TAU
		var lb0: float = 1.0 + 0.065 * cos(3.0 * a0 - 0.5) + 0.045 * sin(5.0 * a0 + 1.1)
		var lb1: float = 1.0 + 0.065 * cos(3.0 * a1 - 0.5) + 0.045 * sin(5.0 * a1 + 1.1)
		var rx0: float = 330.0 * lb0; var rz0: float = 465.0 * lb0
		var rx1: float = 330.0 * lb1; var rz1: float = 465.0 * lb1
		var out_n := Vector3(cos(0.5 * (a0 + a1)), 0.12, sin(0.5 * (a0 + a1))).normalized()

		# Broad flared bedrock foot (`1.16 -> 1.05 -> 1.02 -> 1.00` inward taper: ZERO overhang!)
		var tiers_m: Array = [
			[y_base,     1.16, y_mid_step, 1.05],
			[y_mid_step, 1.05, y_shld,     1.025],
			[y_shld,     1.025, y_top,     1.00],
		]
		for tc: Array in tiers_m:
			var ya: float = float(tc[0]); var sa: float = float(tc[1])
			var yb: float = float(tc[2]); var sb_f: float = float(tc[3])
			var q00 := Vector3(cos(a0) * rx0 * sa, ya, sin(a0) * rz0 * sa)
			var q10 := Vector3(cos(a1) * rx1 * sa, ya, sin(a1) * rz1 * sa)
			var q11 := Vector3(cos(a1) * rx1 * sb_f, yb, sin(a1) * rz1 * sb_f)
			var q01 := Vector3(cos(a0) * rx0 * sb_f, yb, sin(a0) * rz0 * sb_f)
			MRTerrain._emit_quad_outward(cliff_st, q00, out_n, Vector2(0, 1), q10, out_n, Vector2(1, 1), q11, out_n, Vector2(1, 0), q01, out_n, Vector2(0, 0))
			var seg_mid: Vector3 = (q00 + q10 + q11 + q01) * 0.25
			var tan_m: Vector3 = (q10 - q00).normalized()
			var slp_m: Vector3 = ((q01 + q11) * 0.5 - (q00 + q10) * 0.5)
			MRTerrain._add_oriented_box_collider(col_sb, seg_mid - Vector3(out_n.x, 0.0, out_n.z) * 1.4, tan_m, Vector3(out_n.x, 0.0, out_n.z), q00.distance_to(q10) + 0.8, slp_m.length() + 1.0, 3.2)

	# Main Mesa Top Cap Grid (`24 × 32` cells with clean cutout over the Deep Root Cavern Skylight at `cav_c.x, cav_c.z`!)
	var gx_n: int = 28
	var gz_n: int = 36
	for ix: int in range(gx_n):
		var x0: float = lerpf(-375.0, 375.0, float(ix) / float(gx_n))
		var x1: float = lerpf(-375.0, 375.0, float(ix + 1) / float(gx_n))
		for iz: int in range(gz_n):
			var z0: float = lerpf(-525.0, 525.0, float(iz) / float(gz_n))
			var z1: float = lerpf(-525.0, 525.0, float(iz + 1) / float(gz_n))
			var xm: float = 0.5 * (x0 + x1)
			var zm: float = 0.5 * (z0 + z1)
			if float(layout.call("mesa_norm_r", xm, zm)) > 1.005:
				continue
			# Leave open skylight aperture above Deep Root Cavern (`cav_c.x, cav_c.z`) — sealed cleanly by `r_out_s = 34 m` collar!
			if Vector2(xm - cav_c.x, zm - cav_c.z).length() < 18.0:
				continue
			var p00 := Vector3(x0, y_top, z0)
			var p10 := Vector3(x1, y_top, z0)
			var p11 := Vector3(x1, y_top, z1)
			var p01 := Vector3(x0, y_top, z1)
			MRTerrain._emit_quad_outward(cap_st, p00, Vector3.UP, Vector2(0, 0), p01, Vector3.UP, Vector2(0, 1), p11, Vector3.UP, Vector2(1, 1), p10, Vector3.UP, Vector2(1, 0))
			MRTerrain._add_oriented_box_collider(col_sb, Vector3(xm, y_top - 0.45, zm), Vector3.RIGHT, Vector3.BACK, (x1 - x0) + 0.15, 0.90, (z1 - z0) + 0.15)

	# Collar ring around the Deep Root Skylight (`r = sky_r .. 34.0 m`) so zero grid seams show around the 12 Standing Stones!
	var n_sky_seg: int = 24
	for si_s: int in range(n_sky_seg):
		var as0: float = float(si_s) / float(n_sky_seg) * TAU
		var as1: float = float(si_s + 1) / float(n_sky_seg) * TAU
		var r_in_s: float = sky_r
		var r_out_s: float = 34.0
		var s00 := Vector3(cav_c.x + cos(as0) * r_in_s, y_top + 0.02, cav_c.z + sin(as0) * r_in_s)
		var s10 := Vector3(cav_c.x + cos(as1) * r_in_s, y_top + 0.02, cav_c.z + sin(as1) * r_in_s)
		var s11 := Vector3(cav_c.x + cos(as1) * r_out_s, y_top + 0.02, cav_c.z + sin(as1) * r_out_s)
		var s01 := Vector3(cav_c.x + cos(as0) * r_out_s, y_top + 0.02, cav_c.z + sin(as0) * r_out_s)
		MRTerrain._emit_quad_outward(cap_st, s00, Vector3.UP, Vector2(0, 0), s10, Vector3.UP, Vector2(1, 0), s11, Vector3.UP, Vector2(1, 1), s01, Vector3.UP, Vector2(0, 1))
		var smid_s: Vector3 = (s00 + s10 + s11 + s01) * 0.25
		var srad_d := Vector3(cos(0.5 * (as0 + as1)), 0.0, sin(0.5 * (as0 + as1)))
		var stan_d := Vector3(-srad_d.z, 0.0, srad_d.x)
		MRTerrain._add_oriented_box_collider(col_sb, smid_s - Vector3(0.0, 0.35, 0.0), srad_d, stan_d, r_out_s - r_in_s, 0.72, s01.distance_to(s11) + 0.4)
		# Low safety curb & 12 Standing Stones (`si_s % 2 == 0`) around the Deep Root Light-Well!
		MRTerrain._add_oriented_box_mesh(mono_st, (s00 + s10) * 0.5 + Vector3(0.0, 0.38, 0.0), stan_d, srad_d, s00.distance_to(s10) + 0.1, 0.76, 0.45)
		if si_s % 2 == 0:
			var st_p := Vector3(cav_c.x + cos(as0) * 14.5, y_top, cav_c.z + sin(as0) * 14.5)
			MRTerrain._add_oriented_box_mesh(mono_st, st_p + Vector3(0.0, 2.35, 0.0), Vector3.UP, stan_d, 4.7, 1.15, 0.75)
			MRTerrain._add_oriented_box_collider(col_sb, st_p + Vector3(0.0, 2.35, 0.0), Vector3.UP, stan_d, 4.7, 1.15, 0.75)

	# 7 Wall Buttress Spurs (`mesa_spurs`)
	for sp_v: Variant in layout.get("mesa_spurs"):
		var sp_d: Dictionary = sp_v
		_emit_tapered_rock_pillar(cliff_st, col_sb, float(sp_d["x"]), float(sp_d["z"]), 22.0, float(sp_d["h"]), float(sp_d["r"]), float(sp_d["r"]) * 0.48, 14)

	# B. Tier 2 (`Garden's Mesa`, `+305 m`) & Tier 3 (`The Heart`, `+415 m`)!
	_emit_mesa_plateau(cliff_st, cap_st, col_sb, 0.0, 10.0, 156.0, 174.0, 249.5, 305.0, 48, 0.05)
	_emit_mesa_plateau(cliff_st, cap_st, col_sb, -4.0, 10.0, 62.0, 68.0, 304.5, 415.0, 36, 0.07)

	# C. 10 Rim Fins (`PR.FINS`), Balanced Shrine Rock & 16 Towering Garden Pinnacles (`+305..+545 m`)!
	for fn_v: Variant in layout.get("rim_fins"):
		var fn: Dictionary = fn_v
		var fx: float = float(fn["x"])
		var fz: float = float(fn["z"])
		var flen: float = float(fn["L"])
		var fw: float = float(fn["w"])
		var fh: float = float(fn["H"])
		var fout: Vector2 = fn["out"]
		var fwd_f := Vector3(fout.x, 0.0, fout.y).normalized()
		var rgt_f := Vector3(-fwd_f.z, 0.0, fwd_f.x)
		# Stepped sandstone fin blade (`3` vertical tapers)
		for ti_f: int in range(3):
			var u0_f: float = float(ti_f) / 3.0
			var u1_f: float = float(ti_f + 1) / 3.0
			var seg_h: float = fh / 3.0
			var tap: float = lerpf(1.0, 0.62, u0_f)
			var fmid := Vector3(fx, 250.0 + (u0_f + 0.5 / 3.0) * fh, fz)
			MRTerrain._add_oriented_box_mesh(cliff_st, fmid, fwd_f, rgt_f, flen * tap, seg_h + 0.4, fw * tap)
			MRTerrain._add_oriented_box_collider(col_sb, fmid, fwd_f, rgt_f, flen * tap, seg_h + 0.4, fw * tap)

	var srk: Dictionary = layout.get("shrine_rock")
	if not srk.is_empty():
		_emit_tapered_rock_pillar(cliff_st, col_sb, float(srk["x"]), float(srk["z"]), 249.5, 14.0, 7.2, 5.2, 12)
		_emit_tapered_rock_pillar(cliff_st, col_sb, float(srk["x"]), float(srk["z"]), 263.0, 17.5, 9.8, 7.6, 14)

	for gsp_v: Variant in layout.get("garden_spires"):
		var gsp: Dictionary = gsp_v
		var gy0: float = float(gsp["y0"]) - 0.6
		var gh_s: float = float(gsp["H"])
		var gr_s: float = float(gsp["r"])
		_emit_tapered_rock_pillar(cliff_st, col_sb, float(gsp["x"]), float(gsp["z"]), gy0, gh_s, gr_s * 1.12, gr_s * 0.42, 14)
		if bool(gsp["has_roost_ring"]):
			# Cantilevered upper Garden Spire roost ring!
			_emit_spire_roost_collar(cap_st, col_sb, float(gsp["x"]), float(gsp["z"]), float(gsp["ring_y"]), gr_s * 0.72, gr_s * 0.72 + 7.5)

	# D. Walkable Subterranean Deep Root Sanctuary Cavern (`y = 232 m`, vaulted hall + ramp from `(-156, 250, -168)` + Stack Fig & Hanging Roots!)
	var chx: float = float(cav["hall_rx"])
	var chz: float = float(cav["hall_rz"])
	var chh: float = float(cav["hall_h"])
	MRTerrain._add_oriented_box_mesh(cavern_st, cav_c - Vector3(0.0, 0.35, 0.0), Vector3.RIGHT, Vector3.BACK, chx * 2.1, 0.70, chz * 2.1)
	MRTerrain._add_oriented_box_collider(col_sb, cav_c - Vector3(0.0, 0.35, 0.0), Vector3.RIGHT, Vector3.BACK, chx * 2.1, 0.70, chz * 2.1)
	for side_c: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0]]:
		var scx: float = float(side_c[0]); var scz: float = float(side_c[1])
		var wp_c := cav_c + Vector3(scx * chx, chh * 0.5, scz * chz)
		var tang_c := Vector3(1.0, 0.0, 0.0) if absf(scz) > 0.5 else Vector3(0.0, 0.0, 1.0)
		var span_c: float = (chx * 2.1) if absf(scz) > 0.5 else (chz * 2.1)
		MRTerrain._add_oriented_box_mesh(cavern_st, wp_c, tang_c, Vector3(scx, 0.0, scz), span_c, chh + 3.8, 1.2)
		MRTerrain._add_oriented_box_collider(col_sb, wp_c, tang_c, Vector3(scx, 0.0, scz), span_c, chh + 3.8, 1.2)
	# Walkable rock-cut ramp tunnel from East Portal down into Cavern Hall!
	var rp_top := Vector3(cav_c.x + 36.0, 250.0, cav_c.z)
	var rp_bot := Vector3(cav_c.x + chx - 4.0, 232.0, cav_c.z)
	var rp_v: Vector3 = rp_bot - rp_top
	MRTerrain._add_oriented_box_mesh(cavern_st, (rp_top + rp_bot) * 0.5 - Vector3(0.0, 0.25, 0.0), rp_v.normalized(), Vector3.BACK, rp_v.length() + 1.2, 0.50, 4.6)
	MRTerrain._add_oriented_box_collider(col_sb, (rp_top + rp_bot) * 0.5 - Vector3(0.0, 0.25, 0.0), rp_v.normalized(), Vector3.BACK, rp_v.length() + 1.2, 0.54, 4.6)
	# Portal lintel & Tł'aai Sanctuary Plaque + Hanging Stack-Fig Roots into the Rain Pool + 5 Glow-Cresset Lights!
	_spawn_plaque(grp, mat_lib, rp_top + Vector3(1.5, 3.65, 0.0), Vector3.BACK, Vector3.RIGHT, str(cav["tlaai"]), "quetzal", Vector3(2.8, 0.58, 0.10))
	for rt_i: int in range(6):
		var ra_t: float = float(rt_i) / 6.0 * TAU + 0.4
		var r_top := Vector3(cav_c.x + cos(ra_t) * (sky_r - 0.6), 250.2, cav_c.z + sin(ra_t) * (sky_r - 0.6))
		var r_end := Vector3(cav_c.x + cos(ra_t + 0.3) * 2.4, 232.5, cav_c.z + sin(ra_t + 0.3) * 2.4)
		var rv_t: Vector3 = r_end - r_top
		MRTerrain._add_oriented_box_mesh(root_st, (r_top + r_end) * 0.5, rv_t.normalized(), Vector3.RIGHT, rv_t.length(), 0.24, 0.24)
	for sh_i: int in range(5):
		var sha: float = PI * 0.35 + float(sh_i) * 0.56
		var shp := cav_c + Vector3(cos(sha) * (chx - 2.4), 0.05, sin(sha) * (chz - 2.2))
		interiors.call("place_prop", "br_common_glow_fungus_cresset#0", shp, atan2(-cos(sha), -sin(sha)), 1.25, true, "deep_root_cavern")
		_spawn_indoor_omni(lights_grp, shp + Vector3(0.0, 2.2, 0.0), false, 1.35, 18.0, "deep_root_cavern", "shrine")

	# E. Paved Mesa Ring Avenue & Garden/Heart Stairs
	for i_av: int in range(28):
		var a0_av: float = float(i_av) / 28.0 * TAU
		var a1_av: float = float(i_av + 1) / 28.0 * TAU
		var p0_av := Vector3(cos(a0_av) * 212.0, 250.06, sin(a0_av) * 315.0)
		var p1_av := Vector3(cos(a1_av) * 212.0, 250.06, sin(a1_av) * 315.0)
		var dv_av: Vector3 = p1_av - p0_av
		MRTerrain._add_oriented_box_mesh(road_st, (p0_av + p1_av) * 0.5, dv_av.normalized(), Vector3(-dv_av.z, 0.0, dv_av.x).normalized(), dv_av.length() + 0.6, 0.14, 6.2)

	for gst_v: Variant in layout.get("garden_stairs"):
		var gst: Dictionary = gst_v
		var w_gs: float = float(gst["w"])
		for seg_pair: Array in [[gst["bot"], gst["mid"]], [gst["mid"], gst["top"]]]:
			var pa_g: Vector3 = seg_pair[0]
			var pb_g: Vector3 = seg_pair[1]
			var sv_g: Vector3 = pb_g - pa_g
			var side_g := Vector3(-sv_g.z, 0.0, sv_g.x).normalized()
			if side_g.length_squared() < 0.01:
				side_g = Vector3.RIGHT
			MRTerrain._add_oriented_box_mesh(mono_st, (pa_g + pb_g) * 0.5 - Vector3(0.0, 0.22, 0.0), sv_g.normalized(), side_g, sv_g.length() + 0.6, 0.48, w_gs)
			MRTerrain._add_oriented_box_collider(col_sb, (pa_g + pb_g) * 0.5 - Vector3(0.0, 0.22, 0.0), sv_g.normalized(), side_g, sv_g.length() + 0.6, 0.52, w_gs)

	# Strewn fallen red-sandstone talus boulders round the mesa foot (`mr = 1.05..1.28`)
	var talus_xfs: Array[Transform3D] = []
	for ti_b: int in range(110):
		var ta_b: float = float(ti_b) / 110.0 * TAU + _rr(-0.02, 0.02)
		if absf(sin(ta_b)) > 0.94:
			continue # keep North Lift & South Stair approaches clear!
		var mr_b: float = _rr(1.06, 1.27)
		var bx_t: float = cos(ta_b) * 330.0 * mr_b
		var bz_t: float = sin(ta_b) * 465.0 * mr_b
		var by_t: float = float(layout.call("terrain_h", bx_t, bz_t)) - 0.35
		var bsc: float = _rr(1.8, 5.4)
		talus_xfs.append(Transform3D(Basis(Vector3.UP, _rr(0.0, TAU)).scaled(Vector3(bsc, bsc * 0.68, bsc * 0.86)), Vector3(bx_t, by_t, bz_t)))
	if not talus_xfs.is_empty():
		var bm_t := BoxMesh.new()
		bm_t.size = Vector3(1.3, 1.1, 1.2)
		var mm_t := MultiMesh.new()
		mm_t.transform_format = MultiMesh.TRANSFORM_3D
		mm_t.mesh = bm_t
		mm_t.instance_count = talus_xfs.size()
		for i_tb: int in range(talus_xfs.size()):
			mm_t.set_instance_transform(i_tb, talus_xfs[i_tb])
		var mmi_t := MultiMeshInstance3D.new()
		mmi_t.name = "MesaTalusBoulders"
		mmi_t.multimesh = mm_t
		mmi_t.material_override = mat_lib.get_mat("mesa_talus_red")
		grp.add_child(mmi_t)

	MRArch._commit_st(grp, "MesaCrossBeddedCliffs", cliff_st, mat_lib.get_mat("mesa_sandstone"), 1)
	MRArch._commit_st(grp, "MesaSlickrockCaps", cap_st, mat_lib.get_mat("mesa_cap_slickrock"), 1)
	MRArch._commit_st(grp, "DeepRootCavernStone", cavern_st, mat_lib.get_mat("cavern_sandstone"), 3)
	MRArch._commit_st(grp, "StandingStonesAndStairs", mono_st, mat_lib.get_mat("mesa_cut_ashlar"), 1)
	MRArch._commit_st(grp, "MesaAvenuePaving", road_st, mat_lib.get_mat("road_laterite"), 1)
	MRArch._commit_st(grp, "DeepRootHangingRoots", root_st, mat_lib.get_mat("bark_banyan"), 3)
	stats["towers_built"] = 3


static func _emit_mesa_plateau(cliff_st: SurfaceTool, cap_st: SurfaceTool, col_sb: StaticBody3D, cx: float, cz: float, rx: float, rz: float, y0: float, y1: float, n_seg: int, lobe_a: float) -> void:
	var c_top := Vector3(cx, y1, cz)
	for i: int in range(n_seg):
		var a0: float = float(i) / float(n_seg) * TAU
		var a1: float = float(i + 1) / float(n_seg) * TAU
		var lb0: float = 1.0 + lobe_a * cos(4.0 * a0 + 0.4)
		var lb1: float = 1.0 + lobe_a * cos(4.0 * a1 + 0.4)
		var b0 := Vector3(cx + cos(a0) * rx * lb0 * 1.08, y0, cz + sin(a0) * rz * lb0 * 1.08)
		var b1 := Vector3(cx + cos(a1) * rx * lb1 * 1.08, y0, cz + sin(a1) * rz * lb1 * 1.08)
		var t0 := Vector3(cx + cos(a0) * rx * lb0, y1, cz + sin(a0) * rz * lb0)
		var t1 := Vector3(cx + cos(a1) * rx * lb1, y1, cz + sin(a1) * rz * lb1)
		var out_n := Vector3(cos(0.5 * (a0 + a1)), 0.08, sin(0.5 * (a0 + a1))).normalized()
		MRTerrain._emit_quad_outward(cliff_st, b0, out_n, Vector2(0, 1), b1, out_n, Vector2(1, 1), t1, out_n, Vector2(1, 0), t0, out_n, Vector2(0, 0))
		MRTerrain._emit_tri_outward(cap_st, c_top, Vector3.UP, Vector2(0.5, 0.5), t0, Vector3.UP, Vector2(0, 1), t1, Vector3.UP, Vector2(1, 1), Vector3.UP)
		var wmid: Vector3 = (b0 + b1 + t0 + t1) * 0.25
		var wtan: Vector3 = (b1 - b0).normalized()
		MRTerrain._add_oriented_box_collider(col_sb, wmid, wtan, Vector3(out_n.x, 0.0, out_n.z), b0.distance_to(b1) + 0.6, (y1 - y0) + 0.8, 2.4)
	var cap_cs := CollisionShape3D.new()
	var cap_cyl := CylinderShape3D.new()
	cap_cyl.radius = maxf(rx, rz) * 0.99
	cap_cyl.height = 1.2
	cap_cs.shape = cap_cyl
	cap_cs.position = Vector3(cx, y1 - 0.6, cz)
	col_sb.add_child(cap_cs)


static func _emit_tapered_rock_pillar(cliff_st: SurfaceTool, col_sb: StaticBody3D, cx: float, cz: float, y0: float, h: float, r_bot: float, r_top: float, n_seg: int) -> void:
	var y1: float = y0 + h
	var top_c := Vector3(cx, y1, cz)
	for i: int in range(n_seg):
		var a0: float = float(i) / float(n_seg) * TAU
		var a1: float = float(i + 1) / float(n_seg) * TAU
		var fl0: float = 1.0 + 0.08 * sin(3.0 * a0 + cx * 0.05)
		var fl1: float = 1.0 + 0.08 * sin(3.0 * a1 + cx * 0.05)
		var b0 := Vector3(cx + cos(a0) * r_bot * fl0, y0, cz + sin(a0) * r_bot * fl0)
		var b1 := Vector3(cx + cos(a1) * r_bot * fl1, y0, cz + sin(a1) * r_bot * fl1)
		var t0 := Vector3(cx + cos(a0) * r_top * fl0, y1, cz + sin(a0) * r_top * fl0)
		var t1 := Vector3(cx + cos(a1) * r_top * fl1, y1, cz + sin(a1) * r_top * fl1)
		var out_n := Vector3(cos(0.5 * (a0 + a1)), 0.10, sin(0.5 * (a0 + a1))).normalized()
		MRTerrain._emit_quad_outward(cliff_st, b0, out_n, Vector2(0, 1), b1, out_n, Vector2(1, 1), t1, out_n, Vector2(1, 0), t0, out_n, Vector2(0, 0))
		MRTerrain._emit_tri_outward(cliff_st, top_c, Vector3.UP, Vector2(0.5, 0.5), t0, Vector3.UP, Vector2(0, 1), t1, Vector3.UP, Vector2(1, 1), Vector3.UP)
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.5 * (r_bot + r_top)
	cyl.height = h
	cs.shape = cyl
	cs.position = Vector3(cx, y0 + h * 0.5, cz)
	col_sb.add_child(cs)


static func _emit_spire_roost_collar(cap_st: SurfaceTool, col_sb: StaticBody3D, cx: float, cz: float, dy: float, r_in: float, r_out: float) -> void:
	var n_s: int = 16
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

	# A. Cantilevered Fin Roost Decks, Raking Struts, Climb Stairs & Keeper Shelters
	for fn_v: Variant in layout.get("rim_fins"):
		var fn: Dictionary = fn_v
		if int(fn["plat_id"]) < 0:
			continue
		var fx: float = float(fn["x"])
		var fz: float = float(fn["z"])
		var dy: float = float(fn["deck_y"])
		var r_in: float = 7.2
		var r_out: float = 21.5
		for si: int in range(16):
			var a0: float = float(si) / 16.0 * TAU
			var a1: float = float(si + 1) / 16.0 * TAU
			var am: float = 0.5 * (a0 + a1)
			var rad := Vector3(cos(am), 0.0, sin(am))
			var tan_v := Vector3(-rad.z, 0.0, rad.x)
			var seg_w: float = TAU * 0.5 * (r_in + r_out) / 16.0 + 0.35
			var mid := Vector3(fx, dy - 0.25, fz) + rad * (0.5 * (r_in + r_out))
			MRTerrain._add_oriented_box_mesh(plank_st, mid, rad, tan_v, r_out - r_in, 0.50, seg_w)
			MRTerrain._add_oriented_box_collider(col_sb, mid, rad, tan_v, r_out - r_in, 0.54, seg_w)
			if si % 2 == 0:
				var sa := Vector3(fx, dy - 9.5, fz) + rad * (r_in - 0.5)
				var sb_p := Vector3(fx, dy - 0.45, fz) + rad * (r_out - 1.2)
				MRTerrain._add_oriented_box_mesh(timber_st, (sa + sb_p) * 0.5, (sb_p - sa).normalized(), tan_v, sa.distance_to(sb_p), 0.55, 0.55)
		# Bracketed timber stair from Main Mesa (`250 m`) up to Fin Roost Ring (`dy`)!
		var st_bot := Vector3(fx * 0.88, 250.0, fz * 0.88)
		var st_top := Vector3(fx, dy, fz) - Vector3(fx, 0.0, fz).normalized() * 14.5
		var sv_f: Vector3 = st_top - st_bot
		var side_f := Vector3(-sv_f.z, 0.0, sv_f.x).normalized()
		MRTerrain._add_oriented_box_mesh(plank_st, (st_bot + st_top) * 0.5 - Vector3(0.0, 0.16, 0.0), sv_f.normalized(), side_f, sv_f.length() + 0.5, 0.32, 2.4)
		MRTerrain._add_oriented_box_collider(col_sb, (st_bot + st_top) * 0.5 - Vector3(0.0, 0.16, 0.0), sv_f.normalized(), side_f, sv_f.length() + 0.5, 0.36, 2.4)
		# Keeper's Feed & Tack Shelter on each Fin Roost Ring
		var kc := Vector3(fx, dy, fz) - Vector3(fx, 0.0, fz).normalized() * 11.5
		_emit_pyramid_roof(thatch_st, plank_st, kc + Vector3(0.0, 2.2, 0.0), Vector3.RIGHT, Vector3.BACK, 4.6, 1.35)
		interiors.call("register_hold_anchor", "hold_fin_roost_%s" % str(fn["id"]), "roost", kc + Vector3(2.2, 0.05, 0.0), ["leather_tack", "cordage", "roasted_meat"], interiors_root, "town")
		stats["roost_decks"] = int(stats["roost_decks"]) + 1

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

	# D. The Great South Stair (`south_stair`: alternating rock-cut sandstone flights & cantilevered timber galleries +Head/Foot Shingled Gates!)
	var sst: Dictionary = layout.get("south_stair")
	if not sst.is_empty():
		var wps: Array = sst["waypoints"]
		var sw: float = float(sst["w"])
		for wi: int in range(wps.size() - 1):
			var pa_s: Vector3 = wps[wi]
			var pb_s: Vector3 = wps[wi + 1]
			var sv_s: Vector3 = pb_s - pa_s
			var sl_s: float = sv_s.length()
			var side_s := Vector3(-sv_s.z, 0.0, sv_s.x).normalized()
			var use_st: SurfaceTool = plank_st if (wi % 2 == 1) else stone_st
			MRTerrain._add_oriented_box_mesh(use_st, (pa_s + pb_s) * 0.5 - Vector3(0.0, 0.24, 0.0), sv_s / sl_s, side_s, sl_s + 0.8, 0.52, sw)
			MRTerrain._add_oriented_box_collider(col_sb, (pa_s + pb_s) * 0.5 - Vector3(0.0, 0.24, 0.0), sv_s / sl_s, side_s, sl_s + 0.8, 0.56, sw + 0.2)
			# Stone turn landing slab + outer parapet/handrail!
			MRTerrain._add_oriented_box_mesh(stone_st, pb_s - Vector3(0.0, 0.26, 0.0), Vector3.RIGHT, Vector3.BACK, 5.4, 0.54, 5.4)
			MRTerrain._add_oriented_box_collider(col_sb, pb_s - Vector3(0.0, 0.26, 0.0), Vector3.RIGHT, Vector3.BACK, 5.4, 0.58, 5.4)
			MRTerrain._add_oriented_box_mesh(rope_st, (pa_s + pb_s) * 0.5 + side_s * (sw * 0.48) + Vector3(0.0, 1.02, 0.0), sv_s / sl_s, side_s, sl_s, 0.07, 0.07)
			_spawn_lantern_omni(lights_grp, pb_s + Vector3(0.0, 2.6, 0.0), false, 1.25, 22.0)
		for g_k: String in ["gate_head", "gate_foot"]:
			var gp_s: Vector3 = sst[g_k]
			for sg_gt: float in [-2.6, 2.6]:
				MRTerrain._add_oriented_box_mesh(timber_st, gp_s + Vector3(sg_gt, 2.4, 0.0), Vector3.UP, Vector3.RIGHT, 4.8, 0.44, 0.44)
			MRTerrain._add_oriented_box_mesh(timber_st, gp_s + Vector3(0.0, 4.5, 0.0), Vector3.RIGHT, Vector3.BACK, 6.4, 0.46, 0.46)
			MRTerrain._add_oriented_box_mesh(shingle_st, gp_s + Vector3(0.0, 5.1, 0.0), Vector3.RIGHT, Vector3.BACK, 7.2, 0.22, 2.2)
			_spawn_plaque(grp, mat_lib, gp_s + Vector3(0.0, 4.5, 0.30), Vector3.RIGHT, Vector3.BACK, str(sst["tlaai"]), "wingclaw", Vector3(2.8, 0.55, 0.10))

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
		var top_br_len: float = 40.0
		if lid == 0:
			top_br_len = 100.0
		elif lid == 1:
			top_br_len = 120.0
		elif lid == 2:
			top_br_len = 82.0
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

	# A. Procedural Double-Fronted Mesa Dwellings & Workshops (`mesa_slots` -> warm occupancy windows + PBR interiors!)
	var slots_arr: Array = layout.get("mesa_slots")
	for idx_s: int in range(slots_arr.size()):
		var sl: Dictionary = slots_arr[idx_s]
		var sx: float = float(sl["x"])
		var sy: float = float(sl["y"])
		var sz: float = float(sl["z"])
		var bw: float = float(sl["w"])
		var bd: float = float(sl["d"])
		var hh: float = float(sl["h"])
		var fwd := Vector3(float(sl["ox"]), 0.0, float(sl["oz"])).normalized()
		var right := Vector3(-fwd.z, 0.0, fwd.x)
		var skind: String = str(sl["kind"])
		var cpos := Vector3(sx, sy, sz)
		var wst: SurfaceTool = wall_cane_st if (idx_s % 2 == 0) else wall_dark_st
		var door_w: float = 1.60
		var door_h: float = 2.45
		var side_w: float = (bw - door_w) * 0.5

		# Back & Side Walls + Front Wall w/ Swinging Door + Occupancy Windows (`~2600 K` warm amber!)
		MRTerrain._add_oriented_box_mesh(wst, cpos - fwd * (bd * 0.5 - 0.12) + Vector3(0.0, hh * 0.5, 0.0), right, -fwd, bw, hh, 0.24)
		MRTerrain._add_oriented_box_collider(col_sb, cpos - fwd * (bd * 0.5 - 0.12) + Vector3(0.0, hh * 0.5, 0.0), right, -fwd, bw, hh, 0.24)
		_emit_framed_window(win_warm_st, crimson_st, cpos - fwd * (bd * 0.5 + 0.02) + Vector3(0.0, 1.72, 0.0), -right, -fwd, 1.15, 0.96, str(sl["id"]), skind)
		for sg_s: float in [-1.0, 1.0]:
			MRTerrain._add_oriented_box_mesh(wst, cpos + right * (sg_s * (bw * 0.5 - 0.12)) + Vector3(0.0, hh * 0.5, 0.0), fwd, right * sg_s, bd, hh, 0.24)
			MRTerrain._add_oriented_box_collider(col_sb, cpos + right * (sg_s * (bw * 0.5 - 0.12)) + Vector3(0.0, hh * 0.5, 0.0), fwd, right * sg_s, bd, hh, 0.24)
			_emit_framed_window(win_warm_st, timber_st, cpos + right * (sg_s * (bw * 0.5 + 0.02)) + Vector3(0.0, 1.72, 0.0), fwd * sg_s, right * sg_s, 1.10, 0.94, str(sl["id"]), skind)
			var f_off: Vector3 = cpos + fwd * (bd * 0.5 - 0.12) + right * (sg_s * (door_w * 0.5 + side_w * 0.5))
			MRTerrain._add_oriented_box_mesh(wst, f_off + Vector3(0.0, hh * 0.5, 0.0), right, fwd, side_w, hh, 0.24)
			MRTerrain._add_oriented_box_collider(col_sb, f_off + Vector3(0.0, hh * 0.5, 0.0), right, fwd, side_w, hh, 0.24)
			_emit_framed_window(win_warm_st, crimson_st, f_off + fwd * 0.14 + Vector3(0.0, 1.72, 0.0), right, fwd, 1.05, 0.96, str(sl["id"]), skind)
		MRTerrain._add_oriented_box_mesh(wst, cpos + fwd * (bd * 0.5 - 0.12) + Vector3(0.0, door_h + (hh - door_h) * 0.5, 0.0), right, fwd, door_w, hh - door_h, 0.24)
		_emit_pyramid_roof(thatch_st if idx_s % 2 == 0 else shingle_st, plank_st, cpos + Vector3(0.0, hh, 0.0), right, fwd, maxf(bw, bd) + 1.2, 1.55)
		_emit_pyramid_roof(thatch_st if idx_s % 2 == 0 else shingle_st, plank_st, cpos + Vector3(0.0, hh + 1.25, 0.0), right, fwd, maxf(bw, bd) * 0.62, 2.25)
		if idx_s % 5 == 0:
			_spawn_indoor_omni(lights_grp, cpos + Vector3(0.0, 2.35, 0.0), false, 1.18, 15.0, str(sl["id"]), skind)
		interiors.call("furnish_mesa_slot", sl, interiors_root)
		stats["tower_dwellings"] = int(stats["tower_dwellings"]) + 1

	# B. Crown & South Caravan Market Stalls (`market_stall_defs`)
	for st_d_v: Variant in layout.get("market_stall_defs"):
		var st_d: Dictionary = st_d_v
		var spos: Vector3 = st_d["pos"]
		var syaw: float = float(st_d["yaw"])
		var sfwd := Vector3(sin(syaw), 0.0, cos(syaw))
		var sright := Vector3(cos(syaw), 0.0, -sin(syaw))
		for px_m: float in [-1.5, 1.5]:
			for pz_m: float in [-1.1, 1.1]:
				MRTerrain._add_oriented_box_mesh(timber_st, spos + sright * px_m + sfwd * pz_m + Vector3(0.0, 1.35, 0.0), Vector3.UP, sright, 2.7, 0.14, 0.14)
		var aw_m: SurfaceTool = aw_warm_st if bool(st_d["warm"]) else aw_jade_st
		var aw_dir: Vector3 = (sfwd * 2.5 - Vector3(0.0, 0.45, 0.0)).normalized()
		MRTerrain._add_oriented_box_mesh(aw_m, spos + Vector3(0.0, 2.78, 0.0), aw_dir, sright, 2.7, 0.08, 3.4)
		interiors.call("place_prop", "br_common_counter#0", spos + sfwd * 0.55 + Vector3(0.0, 0.02, 0.0), syaw, 1.0, false, str(st_d["id"]))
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

	# C. `beast-riders.glb` Mesa Civic/Wing/Craft Lots, Garden Great-Houses, Rock-Cut Storerooms & 12 Floor Farmhouses!
	var br_lots: Array = []
	for cv_v: Variant in layout.get("town_civic_lots"):
		var cv: Dictionary = cv_v
		var cpos2: Vector3 = cv["pos"]
		br_lots.append({
			"id": str(cv["id"]),
			"key": "beast-riders:" + str(cv["proto"]),
			"v": 0,
			"x": cpos2.x, "y": cpos2.y, "z": cpos2.z,
			"ry": float(cv["yaw"]),
		})
		interiors.call("register_civic_lot_sim_anchors", cv, interiors_root)
		stats["town_civic_lots"] = int(stats["town_civic_lots"]) + 1

	for rf_v: Variant in layout.get("rock_cut_facades"):
		var rf: Dictionary = rf_v
		var rfp: Vector3 = rf["pos"]
		br_lots.append({
			"id": str(rf["id"]),
			"key": "beast-riders:" + str(rf["proto"]),
			"v": 0,
			"x": rfp.x, "y": rfp.y, "z": rfp.z,
			"ry": float(rf["yaw"]),
		})
		interiors.call("register_hold_anchor", "hold_" + str(rf["id"]), "storehouse", rfp + Vector3(sin(float(rf["yaw"])) * 3.8, 0.06, cos(float(rf["yaw"])) * 3.8), ["grain", "roasted_meat", "leather_tack", "scrap_iron"], interiors_root, "town")

	# D. 6-Terrace Palisaded Floor Farm Ring (`floor_terraces`, `12` Sedentary Farmhouses, Retaining Walls, Crops & Palisade!)
	var terraces_arr: Array = layout.get("floor_terraces")
	for ti: int in range(terraces_arr.size()):
		var tr_f: Dictionary = terraces_arr[ti]
		var tz0: float = float(tr_f["z0"])
		var tz1: float = float(tr_f["z1"])
		var tx0: float = float(tr_f["x0"])
		var tx1: float = float(tr_f["x1"])
		var ty_f: float = float(tr_f["y"])
		var z_mid: float = 0.5 * (tz0 + tz1)
		# Dry-stone terrace retaining wall along `tz1` (split around central `x = ±10 m` road!)
		for sx_seg: Array in [[tx0, -10.0], [10.0, tx1]]:
			var xa_t: float = float(sx_seg[0]); var xb_t: float = float(sx_seg[1])
			MRTerrain._add_oriented_box_mesh(stone_st, Vector3(0.5 * (xa_t + xb_t), ty_f - 0.65, tz1), Vector3.RIGHT, Vector3.BACK, xb_t - xa_t, 1.45, 0.85)
			# Cultivated fonio / millet / pigeon-pea / paddy crop beds + farm workstations!
			var n_plots: int = 8
			for pi_p: int in range(n_plots):
				var px_c: float = lerpf(xa_t + 18.0, xb_t - 18.0, (float(pi_p) + 0.5) / float(n_plots))
				var crp_st: SurfaceTool = crop_gold_st if ((ti + pi_p) % 2 == 0) else crop_grn_st
				for r_row: int in range(3):
					var z_row: float = z_mid - 11.0 + float(r_row) * 10.5
					if float(layout.call("river_dist", px_c, z_row)) < 26.0:
						continue
					MRTerrain._add_oriented_box_mesh(crp_st, Vector3(px_c, ty_f + 0.38, z_row), Vector3.RIGHT, Vector3.BACK, 26.0, 0.72, 3.8)
				if pi_p % 3 == 1:
					interiors.get("workstation_slots").append({
						"id": "ws_terrace_%d_%s_%d" % [ti, "w" if xa_t < 0.0 else "e", pi_p],
						"trade": "bough_farmer" if ti % 2 == 0 else "orchard_farmer",
						"pos": Vector3(px_c, ty_f + 0.05, z_mid),
						"zone": "town",
					})
		# 2 Sedentary Farmhouses (`br_bldg_farmhouse`) per terrace = 12 Floor Farmhouses!
		for sgn_f: float in [-1.0, 1.0]:
			var fhx: float = sgn_f * (245.0 - float(ti) * 12.0)
			var fhz: float = z_mid - 6.0
			var fhy: float = float(layout.call("terrain_h", fhx, fhz))
			var fhid: String = "pr_floor_farm_%d_%s" % [ti, "w" if sgn_f < 0.0 else "e"]
			br_lots.append({"id": fhid, "key": "beast-riders:br_bldg_farmhouse", "v": 0, "x": fhx, "y": fhy, "z": fhz, "ry": 0.0})
			interiors.call("register_hold_anchor", "hold_" + fhid, "farm", Vector3(fhx + 5.5, fhy + 0.06, fhz + 4.5), ["grain", "glow_fungus", "dried_fish"], interiors_root, "town")
			for kb: int in range(6):
				interiors.get("bed_slots").append({"pos": Vector3(fhx + float(kb - 3) * 1.1, fhy + 0.2, fhz), "yaw": 0.0, "zone": "town", "tribe": "threehorn", "indoor": true})

	# Perimeter Stake Palisade & 4 Gatehouses enclosing the 6 Floor Terraces (`x = ±395, z = 585..925`)
	var pal_segs: Array = [
		[Vector2(-395.0, 585.0), Vector2(-395.0, 735.0)],
		[Vector2(-395.0, 755.0), Vector2(-395.0, 925.0)],
		[Vector2(-395.0, 925.0), Vector2(-12.0,  925.0)],
		[Vector2(  12.0, 925.0), Vector2( 395.0, 925.0)],
		[Vector2( 395.0, 925.0), Vector2( 395.0, 755.0)],
		[Vector2( 395.0, 735.0), Vector2( 395.0, 585.0)],
	]
	for pseg: Array in pal_segs:
		var pa2: Vector2 = pseg[0]; var pb2: Vector2 = pseg[1]
		var n_st: int = maxi(4, int(roundf(pa2.distance_to(pb2) / 2.2)))
		for si_p: int in range(n_st):
			var qp: Vector2 = pa2.lerp(pb2, (float(si_p) + 0.5) / float(n_st))
			var pyp: float = float(layout.call("terrain_h", qp.x, qp.y))
			MRTerrain._add_oriented_box_mesh(stake_st, Vector3(qp.x, pyp + 2.1, qp.y), Vector3.UP, Vector3.RIGHT, 4.8, 0.36, 0.36)
	for gt_v: Variant in layout.get("floor_palisade_gates"):
		var gt: Dictionary = gt_v
		var gxp: float = float(gt["x"]); var gzp: float = float(gt["z"])
		var gyp: float = float(layout.call("terrain_h", gxp, gzp))
		var ga_r: float = float(gt["a"])
		var gtan := Vector3(-sin(ga_r), 0.0, cos(ga_r))
		var gout := Vector3(cos(ga_r), 0.0, sin(ga_r))
		for sg_tw: float in [-4.8, 4.8]:
			MRTerrain._add_oriented_box_mesh(stake_st, Vector3(gxp, gyp + 3.2, gzp) + gtan * sg_tw, Vector3.UP, gtan, 6.4, 2.2, 2.2)
		MRTerrain._add_oriented_box_mesh(timber_st, Vector3(gxp, gyp + 5.8, gzp), gtan, gout, 12.2, 0.55, 2.4)
		_spawn_plaque(grp, mat_lib, Vector3(gxp, gyp + 5.8, gzp) + gout * 1.32, gtan, gout, str(gt["tlaai"]), "threehorn", Vector3(3.0, 0.58, 0.10))

	if not br_lots.is_empty():
		var br_city := KratorMultikitCity.new("res://data/kits", "beast-riders")
		town_br_city = br_city.build_plan({"lots": br_lots})
		town_br_city.name = "PinnacleBeastRiderCity"
		grp.add_child(town_br_city)
		MRArch._build_kit_lot_colliders(br_city, br_lots, town_br_city)
		KratorMultikitCity.update_lighting(town_br_city, Vector3.ZERO, 0.4, KratorKitLighting.MODE_TRADITIONAL, 0.0)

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
		Vector3(0.0, 28.44, 622.0),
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
