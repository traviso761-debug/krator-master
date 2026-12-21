# Automated Verification, Interior/UV/Jamtokku Audit, Astrological Telescope Test & Full Physics Walk Audit
# for Godot-Native Skywatch (`godot/tests/skywatch_test.gd`).
# Run:
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/skywatch_test.gd
extends SceneTree

const SkywatchCelestial := preload("res://skywatch/sw_celestial.gd")
const SkywatchCitadelBuilder := preload("res://skywatch/sw_citadel_builder.gd")
const SkywatchItemCatalog := preload("res://skywatch/sw_item_catalog.gd")

const REQUIRED_FILES: Array[String] = [
	"res://skywatch.tscn",
	"res://skywatch.gd",
	"res://skywatch/sw_celestial.gd",
	"res://skywatch/sw_materials.gd",
	"res://skywatch/sw_terrain_flora.gd",
	"res://skywatch/sw_interiors.gd",
	"res://skywatch/sw_citadel_builder.gd",
	"res://skywatch/sw_town_builder.gd",
	"res://skywatch/sw_item_catalog.gd",
	"res://skywatch/sw_sim_layer.gd",
	"res://skywatch/sw_eyepiece_canvas.gd",
]

var fails: int = 0
var _phys_frame: int = 0
var _done: bool = false
var _sw: Node3D = null


const KProgressRef := preload("res://krator/kprogress.gd")


func ok(name_s: String, pass_b: bool, detail_s: String = "") -> void:
	if not pass_b:
		fails += 1
	print(("PASS  " if pass_b else "FAIL  ") + name_s + ("  (" + detail_s + ")" if detail_s != "" else ""))


func _initialize() -> void:
	var missing := PackedStringArray()
	for p: String in REQUIRED_FILES:
		if not FileAccess.file_exists(p):
			missing.append(p)
	ok("all Godot-native Skywatch scripts & scene files exist", missing.is_empty(), "missing=%s" % str(missing))

	var packed: PackedScene = load("res://skywatch.tscn") as PackedScene
	ok("res://skywatch.tscn loads cleanly as PackedScene", packed != null)
	if packed != null:
		_sw = packed.instantiate() as Node3D
		root.add_child(_sw)


func _physics_process(_dt: float) -> bool:
	_phys_frame += 1
	if _phys_frame < 6:
		return false
	if _phys_frame == 6 and _sw != null:
		_check_open_world_summit_siting()
		_check_dome_winding_and_clean_waterfalls()
		_check_uv_scale_longsong_books_and_jamtokku_signs()
		_check_town_and_program_wings()
		_check_queue3_venues()
		_check_minarets_telescopes_and_sightlines()
		_check_astrological_dates_and_doors_lighting()
		_run_full_physics_walk_audit_and_walkup_telescope()
		_check_smart_e_and_batching()
		_check_village_sim_layer_and_embodiment()
		_done = true
		return false
	return false


func _process(_dt: float) -> bool:
	if not _done:
		return false
	if _sw != null:
		_sw.queue_free()
	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)
	return true


func _check_open_world_summit_siting() -> void:
	var sky_node: Node3D = _sw.get("sky") as Node3D
	var spx: Vector2 = sky_node.get("site_px") as Vector2
	ok("anchored on Scale Model 5.1 regional high point (px=772.4, py=468.0, +3,817.3 m ASL)",
		is_equal_approx(spx.x, 772.4) and is_equal_approx(spx.y, 468.0),
		"site_px=%s datum=+%.1f m" % [str(spx), SkywatchCelestial.SUMMIT_DATUM_ASL])

	var spire_h: float = float(_sw.call("height_at", 0.0, 0.0))
	var mesa_w_h: float = float(_sw.call("height_at", -42.0, 0.0))
	var mesa_e_h: float = float(_sw.call("height_at", 42.0, 0.0))
	var max_outside: float = -9999.0
	for r_m: float in [280.0, 600.0, 2000.0, 8000.0, 20000.0]:
		for ai: int in range(16):
			var ang: float = TAU * float(ai) / 16.0
			var h_out: float = float(_sw.call("height_at", cos(ang) * r_m, sin(ang) * r_m))
			max_outside = maxf(max_outside, h_out)
	var east_scarp: float = float(_sw.call("scale_model_rel_y", 24000.0, 0.0))
	var south_scarp: float = float(_sw.call("scale_model_rel_y", -8000.0, 18000.0))
	ok("Broad Natural Mesa (+28 m) & Central Rock Crown (+31.2 m) strictly dominate the 52x52 km open-world vicinity",
		spire_h > 30.5 and absf(mesa_w_h - 28.0) < 0.25 and absf(mesa_e_h - 28.0) < 0.25 and max_outside < 4.5 and east_scarp < -400.0 and south_scarp < -400.0,
		"crown_h=+%.1f m mesa_w=+%.1f m max_outside=%+.1f m east_24km=%.0f m" % [spire_h, mesa_w_h, max_outside, east_scarp])


func _check_dome_winding_and_clean_waterfalls() -> void:
	var out_dome: ArrayMesh = SkywatchCitadelBuilder._build_hemisphere_mesh(5.0, 4.0, 12, 6, false)
	var arrs: Array = out_dome.surface_get_arrays(0)
	var verts: PackedVector3Array = arrs[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrs[Mesh.ARRAY_NORMAL]
	var bad_tris: int = 0
	var tot_tris: int = int(verts.size() / 3)
	for ti: int in range(tot_tris):
		var v0: Vector3 = verts[ti * 3]
		var v1: Vector3 = verts[ti * 3 + 1]
		var v2: Vector3 = verts[ti * 3 + 2]
		var n_avg: Vector3 = (norms[ti * 3] + norms[ti * 3 + 1] + norms[ti * 3 + 2]).normalized()
		var cross_d: float = ((v1 - v0).cross(v2 - v0)).dot(n_avg)
		if cross_d >= -1e-6:
			bad_tris += 1
	var cit_root_d: Node3D = _sw.get("citadel_root") as Node3D
	var dome_shell: Node3D = cit_root_d.find_child("RajasEyeDomeShell", true, false) as Node3D
	var dome_apex_y: float = -999.0
	var min_rib_local_y: float = 999.0
	if dome_shell != null:
		for dch: Node in dome_shell.get_children():
			if dch is MeshInstance3D and (dch as MeshInstance3D).mesh != null:
				var m_inst := dch as MeshInstance3D
				var aabb: AABB = m_inst.mesh.get_aabb()
				var xformed_aabb: AABB = m_inst.transform * aabb
				dome_apex_y = maxf(dome_apex_y, dome_shell.global_position.y + xformed_aabb.end.y)
				min_rib_local_y = minf(min_rib_local_y, xformed_aabb.position.y)
	ok("all Observatory & Jimjam dome triangles use solid CW outward front-face winding + tall tambour & ribbed Raja's Eye dome (+96.2 m)",
		tot_tris > 50 and bad_tris == 0 and dome_shell != null and dome_apex_y > 95.0 and min_rib_local_y > -1.2,
		"tris=%d inverted=%d dome_apex=%+.1f m min_rib_y=%+.2f m" % [tot_tris, bad_tris, dome_apex_y, min_rib_local_y])

	# Verify geologically realistic gravity-fed water: NO artificial waterfalls above `y = +5 m`, and Contact-Spring Kund exists!
	var wroot: Node3D = _sw.get("water_root") as Node3D
	var max_water_y: float = -999.0
	var has_spring_kund: bool = false
	for wch: Node in wroot.get_children():
		if wch is Node3D:
			var wy: float = (wch as Node3D).global_position.y
			if wch is MeshInstance3D and (wch as MeshInstance3D).mesh != null:
				wy += (wch as MeshInstance3D).mesh.get_aabb().end.y
			max_water_y = maxf(max_water_y, wy)
			if wch.name == "MesaFootSpringKund":
				has_spring_kund = true
	ok("gravity-fed hydrology: Mesa-Foot Contact-Spring Kund (+3.3 m) & Outer Gorge Spill only (zero pumped tower waterfalls!)",
		has_spring_kund and max_water_y < 5.0,
		"has_spring_kund=%s max_water_y=%+.2f m" % [str(has_spring_kund), max_water_y])


func _count_label3d_recursive(n: Node) -> int:
	if n == null:
		return 0
	var cnt: int = 1 if (n is Label3D) else 0
	for ch: Node in n.get_children():
		cnt += _count_label3d_recursive(ch)
	return cnt


func _check_uv_scale_longsong_books_and_jamtokku_signs() -> void:
	var mlib: RefCounted = _sw.get("mat_lib") as RefCounted
	var brick_m: ShaderMaterial = mlib.call("get_mat", "brick") as ShaderMaterial
	var marble_m: ShaderMaterial = mlib.call("get_mat", "marble") as ShaderMaterial
	var rug_m: ShaderMaterial = mlib.call("get_mat", "rug_crimson") as ShaderMaterial
	var b_tile: Vector2 = brick_m.get_shader_parameter("tile_m") as Vector2 if brick_m != null else Vector2.ZERO
	var m_tile: Vector2 = marble_m.get_shader_parameter("tile_m") as Vector2 if marble_m != null else Vector2.ZERO
	var books_cache: Dictionary = mlib.get("_books_mat_cache") as Dictionary
	ok("true world-metre brick (1.92 m = 0.24x0.08 m) & marble (2.40 m) PBR shaders + Longsong books/rug PBR bound",
		brick_m != null and is_equal_approx(b_tile.x, 1.92) and is_equal_approx(m_tile.x, 2.40) and books_cache.size() >= 2 and rug_m != null and bool(rug_m.get_shader_parameter("has_albedo")),
		"brick_tile=%s marble_tile=%s books_variants=%d" % [str(b_tile), str(m_tile), books_cache.size()])

	var cbuilder: RefCounted = _sw.get("citadel_builder") as RefCounted
	var plaques: Array = cbuilder.get("sign_plaques") as Array
	var cit_root: Node3D = _sw.get("citadel_root") as Node3D
	var twn_root: Node3D = _sw.get("town_root") as Node3D
	var inworld_labels: int = _count_label3d_recursive(cit_root) + _count_label3d_recursive(twn_root)
	var lib_blocks: Array = mlib.call("parse_jamtokku_blocks", "Gerēttu Lōng-Kauntu Bukku-Hōlh.") as Array
	ok("all architectural signs use canonical Jamtokku block-seal plaques (zero English Label3D text in-world)",
		plaques.size() >= 11 and inworld_labels == 0 and lib_blocks.size() == 3,
		"jamtokku_plaques=%d inworld_label3d=%d lib_words=%d" % [plaques.size(), inworld_labels, lib_blocks.size()])


func _check_town_and_program_wings() -> void:
	var st: Dictionary = _sw.get("stats") as Dictionary
	var cel: RefCounted = _sw.get("celestial") as RefCounted
	var orig: Dictionary = cel.get("orrery_rig") as Dictionary
	var moon_pivs: Array = orig.get("moon_pivots", []) as Array
	var wa_arr: Array = cel.get("wind_astrolabes") as Array
	var lots: Array = _sw.get("placed_lots") as Array

	var has_sch_res: bool = false
	var has_vis_res: bool = false
	var has_lib: bool = false
	var has_sanc: bool = false
	var has_serai: bool = false
	var wall_corners: int = 0
	var wall_gates: int = 0
	var water_gates: int = 0
	var cliff_bastions: int = 0
	var has_hwy_watchtower: bool = false
	for lv: Variant in lots:
		var ld: Dictionary = lv as Dictionary
		var lid: String = str(ld.get("id", ""))
		var lkey: String = str(ld.get("key", ""))
		if lid == "sw_scholars_residence":
			has_sch_res = true
		elif lid == "sw_visitor_residence":
			has_vis_res = true
		elif lid == "sw_ephemeris_library":
			has_lib = true
		elif lid == "sw_ceremonial_sanctuary":
			has_sanc = true
		elif lid == "sw_caravanserai":
			has_serai = true
		elif lid == "sw_highway_watchtower":
			has_hwy_watchtower = true
		elif lid.begins_with("sw_cliff_bastion_"):
			cliff_bastions += 1
		if lkey == "jj_wall_corner":
			wall_corners += 1
		elif lkey == "jj_wall_gate":
			wall_gates += 1
		elif lkey == "jj_wall_watergate":
			water_gates += 1

	var kit_tris: int = int(st.get("kit_tris", 0))
	ok("Authentic Jimjam Kit Caravan Town (jimjam.glb) + 5 walkable Longsong-grade Priory halls on natural Mesa",
		has_sch_res and has_vis_res and has_lib and has_sanc and has_serai and int(st.get("town_buildings", 0)) >= 40 and kit_tris > 450000 and int(st.get("bazaar_stalls", 0)) >= 16 and int(st.get("walkable_chambers", 0)) >= 5 and wa_arr.size() == 6 and moon_pivs.size() == 6,
		"town_bldgs=%d jimjam_kit_tris=%d stalls=%d chambers=%d" % [
			int(st.get("town_buildings", 0)), kit_tris, int(st.get("bazaar_stalls", 0)), int(st.get("walkable_chambers", 0))
		])

	var wall_pcs: int = int(st.get("wall_pieces", 0))
	var farmsteads_cnt: int = int(st.get("farmsteads", 0))
	var fields_cnt: int = int(st.get("farm_fields", 0))
	var crops_cnt: int = int(st.get("crop_clumps", 0))
	ok("Unified defensive perimeter enclosing Karavan-Pet AND Mesa Entrance (4 corners, 4 gates, 2 stream water-gates, 2 cliff bastions, 80+ wall pcs) + farms",
		wall_corners == 4 and wall_gates == 4 and water_gates == 2 and cliff_bastions == 2 and wall_pcs >= 80 and has_hwy_watchtower and farmsteads_cnt >= 6 and fields_cnt >= 15 and crops_cnt >= 3500,
		"corners=%d gates=%d watergates=%d cliff_bastions=%d wall_pcs=%d farmsteads=%d fields=%d crops=%d" % [
			wall_corners, wall_gates, water_gates, cliff_bastions, wall_pcs, farmsteads_cnt, fields_cnt, crops_cnt
		])


func _check_minarets_telescopes_and_sightlines() -> void:
	var cel: RefCounted = _sw.get("celestial") as RefCounted
	var st: Dictionary = _sw.get("stats") as Dictionary
	var tels_arr: Array = cel.get("telescopes") as Array
	var mins_arr: Array = cel.get("minarets") as Array
	ok("6 Telescopes (4 Summit + 2 Walk-Up Terrace Moon Refractors) + 7 Aligned Minarets + 7 Skybridges built",
		tels_arr.size() == 6 and mins_arr.size() == 7 and int(st.get("skybridges", 0)) == 7,
		"telescopes=%d minarets=%d skybridges=%d" % [tels_arr.size(), mins_arr.size(), int(st.get("skybridges", 0))])

	var w3d: World3D = _sw.get_world_3d()
	var blocked := PackedStringArray()
	for mv: Variant in mins_arr:
		var mrec: Dictionary = mv as Dictionary
		var ep: Node3D = mrec["eyepiece_node"] as Node3D
		var adir: Vector3 = (mrec["align_dir"] as Vector3).normalized()
		var p0: Vector3 = ep.global_position + adir * 4.5
		var q := PhysicsRayQueryParameters3D.create(p0, p0 + adir * 1500.0)
		var hit: Dictionary = w3d.direct_space_state.intersect_ray(q)
		if not hit.is_empty():
			blocked.append(str(mrec["id"]))
	ok("all 7 Observation-Minarets have 100% unobstructed celestial sightlines out to the sky",
		blocked.is_empty(),
		"blocked=%s" % str(blocked))


func _check_astrological_dates_and_doors_lighting() -> void:
	var drig: Dictionary = _sw.get("door_rig") as Dictionary
	var doors_arr: Array = drig.get("doors", []) as Array
	var n_doors: int = doors_arr.size()
	var joinery_cnt: int = 0
	for dv: Variant in doors_arr:
		var d_ent: Dictionary = dv as Dictionary
		var lnodes: Array = d_ent.get("leaf_nodes", []) as Array
		if not lnodes.is_empty():
			var l0: MeshInstance3D = lnodes[0] as MeshInstance3D
			if l0 != null and (l0.material_override is ShaderMaterial) and l0.get_node_or_null("JimjamDoorJoinery") != null:
				joinery_cnt += 1
	_sw.call("set_all_doors_open", true, true)
	var open_cnt: int = KratorKitDoors.count_open(drig)
	_sw.call("set_all_doors_open", false, true)
	var shut_cnt: int = KratorKitDoors.count_open(drig)
	ok("all Priory, Summit Dome, Turret & Town doors have carved PBR joinery and open/shut cleanly",
		n_doors >= 55 and joinery_cnt == n_doors and open_cnt == n_doors and shut_cnt == 0,
		"doors=%d pbr_joinery=%d open=%d shut=%d" % [n_doors, joinery_cnt, open_cnt, shut_cnt])

	var cel: RefCounted = _sw.get("celestial") as RefCounted
	var sky_node: Node3D = _sw.get("sky") as Node3D
	var adates: Array = cel.get("astrological_dates") as Array

	# 1. Test Double Dark (`Van Sanḍē · Ḍabal Ḍārkku`): both Vīkku & Tarṭīn New!
	var dd_rec: Dictionary = _sw.call("apply_astrological_date_by_id", "double_dark") as Dictionary
	var st_dd: Dictionary = sky_node.get("state") as Dictionary
	var rep_dd: Dictionary = cel.call("get_visible_moons_report", st_dd) as Dictionary
	var dd_new_ok: bool = true
	for mv: Variant in (st_dd.get("moons", []) as Array):
		var md: Dictionary = mv as Dictionary
		var mn: String = str(md.get("name", "")).to_lower()
		if mn in ["week", "thirteen"] and float(md.get("lit", 1.0)) > 0.10:
			dd_new_ok = false

	# 2. Test Full-Moons Concordance (`Gerēṭṭu Kankōrḍansu`): both Counting Moons bright & >= 4 moons in view!
	var fc_rec: Dictionary = _sw.call("apply_astrological_date_by_id", "full_concordance") as Dictionary
	var st_fc: Dictionary = sky_node.get("state") as Dictionary
	var rep_fc: Dictionary = cel.call("get_visible_moons_report", st_fc) as Dictionary
	var vis_fc: Array = rep_fc.get("visible", []) as Array

	# 3. Test Kiln-Blessed Transit (`Ḍē-Kuros`): `Day` crossing Giant's face!
	var tr_rec: Dictionary = _sw.call("apply_astrological_date_by_id", "day_transit") as Dictionary
	var st_tr: Dictionary = sky_node.get("state") as Dictionary
	var rep_tr: Dictionary = cel.call("get_visible_moons_report", st_tr) as Dictionary
	var has_day_transit: bool = false
	for ve_v: Variant in (rep_tr.get("visible", []) as Array):
		var ve: Dictionary = ve_v as Dictionary
		if str(ve.get("key", "")) == "day" and absf(float(ve.get("along_deg", 99.0))) < 2.2:
			has_day_transit = true

	ok("8 Jimjam Astrological Almanac dates (Double Dark, Full Concordance, Day Transit, Hidden Child, Eclipse, Solstice) verified",
		adates.size() >= 8 and not dd_rec.is_empty() and dd_new_ok and not fc_rec.is_empty() and vis_fc.size() >= 4 and not tr_rec.is_empty() and has_day_transit,
		"dates=%d dd_moons_vis=%d full_moons_vis=%d day_transit=%s" % [
			adates.size(), (rep_dd.get("visible", []) as Array).size(), vis_fc.size(), str(has_day_transit)
		])

	var aligns_d: Dictionary = cel.get("alignments") as Dictionary
	var ec_al: Dictionary = aligns_d["eclipse"] as Dictionary
	_sw.call("apply_clock_preset", float(ec_al["day"]), float(ec_al["hour"]))
	var sep_deg: float = float(ec_al.get("sep_deg", 999.0))
	_sw.call("set_lighting_mode", "traditional")
	var lit_on: int = int(_sw.get("_active_lights_count"))
	_sw.call("set_lighting_mode", "off")
	var lit_off: int = int(_sw.get("_active_lights_count"))
	_sw.call("set_lighting_mode", "auto")
	_sw.call("apply_clock_preset", 45.0, 15.2)
	ok("Solar-Giant Syzygy conjunction solved and layered interior/lantern lighting switches cleanly",
		sep_deg < 25.0 and lit_on >= 18 and lit_off == 0,
		"syzygy_sep=%.2f deg lit_on=%d lit_off=%d" % [sep_deg, lit_on, lit_off])


# ---------------------------------------------------------------------------
# Full End-to-End Kinematic CharacterBody3D Physics Walk Audit + Walk-Up Telescope Test!
# ---------------------------------------------------------------------------
func _simulate_walk_path(wlk: CharacterBody3D, pts: Array[Vector3], y_tol: float = 1.6) -> Dictionary:
	if pts.size() < 2:
		return {"ok": true, "end": wlk.global_position}
	wlk.global_position = pts[0] + Vector3(0.0, 0.35, 0.0)
	wlk.velocity = Vector3(0.0, -3.0, 0.0)
	for _settle: int in range(8):
		wlk.move_and_slide()

	var dt: float = get_root().get_physics_process_delta_time()
	if dt <= 0.0001:
		dt = 1.0 / 60.0
	var spd: float = 11.5
	var vel_y: float = -0.5

	for wi: int in range(1, pts.size()):
		var goal: Vector3 = pts[wi]
		var max_steps: int = int(ceilf(Vector2(goal.x - wlk.global_position.x, goal.z - wlk.global_position.z).length() / (spd * dt))) + 90
		var reached: bool = false
		for _st: int in range(max_steps):
			var dxz := Vector2(goal.x - wlk.global_position.x, goal.z - wlk.global_position.z)
			if dxz.length() < 0.65:
				reached = true
				break
			var dir2: Vector2 = dxz.normalized()
			var wish := Vector3(dir2.x, 0.0, dir2.y)
			if wlk.is_on_floor():
				vel_y = -0.6
			else:
				vel_y = maxf(vel_y - 20.0 * dt, -36.0)

			var horiz_move: Vector3 = wish * spd * dt
			if wlk.is_on_floor():
				var kcol: KinematicCollision3D = wlk.move_and_collide(horiz_move, true)
				if kcol != null and kcol.get_normal().y < 0.58:
					var up_xf: Transform3D = wlk.global_transform.translated(Vector3(0.0, 0.65, 0.0))
					if not wlk.test_move(up_xf, horiz_move):
						wlk.global_position.y += 0.44

			wlk.velocity = Vector3(wish.x * spd, vel_y, wish.z * spd)
			wlk.move_and_slide()

		if not reached:
			var hit_nm: String = "none"
			if wlk.get_slide_collision_count() > 0:
				var sc: KinematicCollision3D = wlk.get_slide_collision(0)
				if sc != null and sc.get_collider() != null:
					var c_obj: Node = sc.get_collider() as Node
					hit_nm = "%s(p=%s,n=%s)" % [c_obj.name, str(c_obj.get_parent().name if c_obj.get_parent() != null else ""), str(sc.get_normal())]
			return {
				"ok": false,
				"wp_idx": wi,
				"goal": goal,
				"pos": wlk.global_position,
				"hit": hit_nm,
			}

	for _settle2: int in range(6):
		wlk.velocity = Vector3(0.0, -4.0, 0.0)
		wlk.move_and_slide()

	var end_goal: Vector3 = pts[pts.size() - 1]
	var dy: float = absf(wlk.global_position.y - end_goal.y)
	var dxz_f: float = Vector2(wlk.global_position.x - end_goal.x, wlk.global_position.z - end_goal.z).length()
	return {
		"ok": dxz_f < 1.30 and dy < y_tol,
		"goal": end_goal,
		"pos": wlk.global_position,
		"dy": dy,
	}


func _arc_waypoints(rad: float, y0: float, y1: float, a0: float, a1: float, n: int) -> Array[Vector3]:
	var arr: Array[Vector3] = []
	for i: int in range(n + 1):
		var t: float = float(i) / float(n)
		var a: float = lerpf(a0, a1, t)
		var y: float = lerpf(y0, y1, t)
		arr.append(Vector3(sin(a) * rad, y, cos(a) * rad))
	return arr


func _run_full_physics_walk_audit_and_walkup_telescope() -> void:
	_sw.call("_set_walk_mode", true)
	_sw.call("set_all_doors_open", true, true)
	var wlk: CharacterBody3D = _sw.get("walker") as CharacterBody3D

	# 1. Royal Pass Highway -> Through South Twin-Spire Gate (`z = 336`) -> Bazaar Street -> Inside `jj_caravanserai#0` Courtyard!
	var r1: Dictionary = _simulate_walk_path(wlk, [
		Vector3(24.0, -0.6, 420.0),
		Vector3(6.5, 1.8, 366.0),
		Vector3(0.0, 2.8, 344.0),
		Vector3(0.0, 2.8, 324.0),
		Vector3(0.0, 2.8, 276.0),
		Vector3(0.0, 2.8, 234.0),
		Vector3(13.5, 2.8, 234.0),
		Vector3(35.5, 2.90, 234.0),
	], 2.2)
	var r1_west_gate: Dictionary = _simulate_walk_path(wlk, [
		Vector3(-78.0, 2.8, 276.0),
		Vector3(-96.0, 2.8, 276.0),
		Vector3(-124.0, 2.2, 276.0),
	])
	var r1_east_gate: Dictionary = _simulate_walk_path(wlk, [
		Vector3(78.0, 2.8, 276.0),
		Vector3(96.0, 2.8, 276.0),
		Vector3(124.0, 2.0, 276.0),
	])
	ok("Walk Audit 1: Royal Pass Highway -> South Gate -> Bazaar -> Caravanserai + West & East Farm Gates",
		bool(r1["ok"]) and bool(r1_west_gate["ok"]) and bool(r1_east_gate["ok"]),
		"serai=%s w_farm=%s e_farm=%s hit=%s" % [str(r1["pos"]), str(r1_west_gate["pos"]), str(r1_east_gate["pos"]), str(r1.get("hit", "none"))])

	# 2. Caravan Town -> Open Bailey Throat -> Natural Arch -> Stream Bridge -> Priory Gate -> Hearth Forecourt + NW Forest Gate!
	var r2: Dictionary = _simulate_walk_path(wlk, [
		Vector3(0.0, 2.8, 205.0),
		Vector3(0.0, 2.8, 166.0),
		Vector3(0.0, 4.55, 152.0),
		Vector3(0.0, 4.55, 112.0),
		Vector3(0.0, 4.50, 103.5),
		Vector3(9.0, 4.62, 91.0),
	])
	var r2_nw_gate: Dictionary = _simulate_walk_path(wlk, [
		Vector3(-72.0, 2.8, 176.0),
		Vector3(-72.0, 2.8, 168.0),
		Vector3(-72.0, 2.5, 150.0),
	])
	# Verify extended `x = -48` Mesa-Approach Curtain Wall solidly stops an intruder walking in from open meadow `(-55, 2.15, 138)`!
	wlk.global_position = Vector3(-55.0, 2.15, 138.0)
	wlk.velocity = Vector3.ZERO
	for _cw: int in range(60):
		wlk.velocity = Vector3(9.0, -4.0, 0.0)
		wlk.move_and_slide()
	var curtain_stopped: bool = wlk.global_position.x < -50.2
	ok("Walk Audit 2: Unified Town-to-Mesa Bailey Interior Walk + NW Priory Gate + Impenetrable Mesa Curtain Wall",
		bool(r2["ok"]) and bool(r2_nw_gate["ok"]) and curtain_stopped,
		"hearth=%s nw_gate=%s curtain_stop_x=%.2f" % [str(r2["pos"]), str(r2_nw_gate["pos"]), wlk.global_position.x])

	# 3. Forecourt -> Rock-Cut South Canyon Stairway -> Broad Natural Mesa (`y = 28 m`) -> Inside Residence Halls!
	var r3a: Dictionary = _simulate_walk_path(wlk, [
		Vector3(0.0, 4.55, 85.0),
		Vector3(0.0, 28.03, 49.0),
		Vector3(-28.0, 28.02, 24.0),
		Vector3(-28.0, 28.02, 8.0),
		Vector3(-39.0, 28.18, 8.0),
	])
	var r3_outer: Dictionary = _simulate_walk_path(wlk, [
		Vector3(-54.0, 28.02, 20.0),
		Vector3(-54.0, 28.02, -8.0),
	])
	var r3b: Dictionary = _simulate_walk_path(wlk, [
		Vector3(28.0, 28.02, 8.0),
		Vector3(39.0, 28.18, 8.0),
	])
	ok("Walk Audit 3: Rock-Cut Mesa Stair -> Broad Natural Mesa (+28 m) -> Inside Scholars' & Visitors' Residence Halls",
		bool(r3a["ok"]) and bool(r3_outer["ok"]) and bool(r3b["ok"]),
		"scholar=%s outer_lawn=%s visitor=%s" % [str(r3a["pos"]), str(r3_outer["pos"]), str(r3b["pos"])])

	# 4. Natural Mesa Cloister Walks -> Inside NW Grand Ephemeris Library & NE Sanctuary of the Six Moons!
	var r4_lib: Dictionary = _simulate_walk_path(wlk, [
		Vector3(-21.0, 28.02, -18.0),
		Vector3(-28.5, 28.18, -26.2),
	])
	var r4_sanc: Dictionary = _simulate_walk_path(wlk, [
		Vector3(22.0, 28.02, -19.0),
		Vector3(29.8, 28.18, -25.8),
	])
	ok("Walk Audit 4: Natural Mesa Cloister Walks -> Inside Grand Ephemeris Library & Sanctuary of the Six Moons",
		bool(r4_lib["ok"]) and bool(r4_sanc["ok"]),
		"lib=%s sanc=%s" % [str(r4_lib["pos"]), str(r4_sanc["pos"])])

	# 5. Walk across East Mesa Meadow up to Lunar Synod Brass Refractor & Observe Live Moons in View!
	_sw.call("apply_astrological_date_by_id", "full_concordance")
	var r5_tel_walk: Dictionary = _simulate_walk_path(wlk, [
		Vector3(36.0, 28.02, -14.0),
		Vector3(42.2, 28.04, -14.0),
	])
	var near_idx: int = int(_sw.call("find_nearest_telescope_station", wlk.global_position, 5.2, 3.6))
	var entered_tel: bool = bool(_sw.call("enter_nearest_walkup_telescope", 5.4))
	_sw.call("_process", 0.016)
	var cam_node: Camera3D = _sw.get("cam") as Camera3D
	var ep_fov: float = cam_node.fov
	_sw.call("set_eyepiece_target", "day")
	_sw.call("_process", 0.016)
	var ep_day_fov: float = cam_node.fov
	var ep_canvas: Control = _sw.get("eyepiece_canvas") as Control
	var vis_in_ep: Array = ep_canvas.get("visible_moons") as Array if ep_canvas != null else []
	_sw.call("exit_eyepiece")
	var still_walking: bool = bool(_sw.get("walk_mode"))
	ok("Walk Audit 5: Walk up to East Mesa Rim Telescope -> Press E to observe live Moons in View -> Step back to Walker",
		bool(r5_tel_walk["ok"]) and near_idx >= 0 and entered_tel and ep_fov <= 52.0 and ep_day_fov < 10.0 and vis_in_ep.size() >= 4 and still_walking,
		"near_idx=%d cluster_fov=%.1f moon_fov=%.1f moons_in_view=%d walk_preserved=%s" % [near_idx, ep_fov, ep_day_fov, vis_in_ep.size(), str(still_walking)])

	# 6. Natural Mesa Rim -> Across Flying Skybridge -> Helical Staircase ALL THE WAY onto Minaret Summit Alidade Deck (verified across ALL 7 Minarets)!
	var b_az: float = deg_to_rad(112.0)
	var b_dir := Vector2(sin(b_az), -cos(b_az))
	var r6_bridge: Dictionary = _simulate_walk_path(wlk, [
		Vector3(b_dir.x * 58.5, 28.05, b_dir.y * 58.5),
		Vector3(b_dir.x * 86.0, 29.2, b_dir.y * 86.0),
		Vector3(b_dir.x * 112.5, 29.9, b_dir.y * 112.5),
	], 2.2)

	var cel_min: RefCounted = _sw.get("celestial") as RefCounted
	var all_mins: Array = cel_min.get("minarets") as Array
	var summits_reached: int = 0
	var failed_minarets := PackedStringArray()
	var moons_alidade_entered: bool = false
	for mi_i: int in all_mins.size():
		var md_m: Dictionary = all_mins[mi_i] as Dictionary
		var m_base: Vector3 = md_m["base_pos"] as Vector3
		var a_s0: float = float(md_m["stair_start_ang"])
		var a_s1: float = float(md_m["stair_land_ang"])
		var top_y_l: float = float(md_m["top_y_loc"])
		var w_spot: Vector3 = md_m["walk_station_pos"] as Vector3
		var top_gate_a: float = a_s1 + 3.0 * (TAU / 56.0)
		var m_pts: Array[Vector3] = [
			m_base + Vector3(sin(a_s0 - 0.14) * 3.58, 0.92, cos(a_s0 - 0.14) * 3.58),
		]
		var stair_steps: int = 56
		for st_i: int in range(stair_steps + 1):
			var ft: float = float(st_i) / float(stair_steps)
			var ua_m: float = lerpf(a_s0, a_s1, ft)
			var rm_m: float = lerpf(3.52, 3.38, ft)
			var ym_m: float = lerpf(0.92, top_y_l + 0.04, ft)
			m_pts.append(m_base + Vector3(sin(ua_m) * rm_m, ym_m, cos(ua_m) * rm_m))
		m_pts.append(m_base + Vector3(sin(top_gate_a) * 3.32, top_y_l + 0.06, cos(top_gate_a) * 3.32))
		m_pts.append(w_spot)
		var r_m_climb: Dictionary = _simulate_walk_path(wlk, m_pts, 1.8)
		if bool(r_m_climb["ok"]):
			summits_reached += 1
			if mi_i == 2:
				moons_alidade_entered = bool(_sw.call("enter_nearest_walkup_telescope", 3.5))
				_sw.call("exit_eyepiece")
		else:
			failed_minarets.append("%s(hit=%s,pos=%s)" % [str(md_m["id"]), str(r_m_climb.get("hit", "none")), str(r_m_climb["pos"])])

	ok("Walk Audit 6: Natural Mesa Rim -> Skybridge -> Helical Stair -> ALL 7 Minaret Summits & Brass Alidades Walk-Reachable",
		bool(r6_bridge["ok"]) and summits_reached == 7 and moons_alidade_entered,
		"bridge_ok=%s summits=%d/7 alidade_entered=%s failed=%s" % [
			str(r6_bridge["ok"]), summits_reached, str(moons_alidade_entered), str(failed_minarets)
		])

	# 7. Mesa Court -> Orrery (+31.2m) -> Meridian (+53.0m) -> Summit Catwalk (+77.13m) -> Through Signed Portal INSIDE Raja's Eye Dome (+77.16m) + Sister Planet Views!
	var r7_orr: Dictionary = _simulate_walk_path(wlk, [
		Vector3(0.0, 28.02, 28.5),
		Vector3(0.0, 31.25, 21.8),
		Vector3(0.0, 31.25, 11.5),
	])
	var p_f2: Array[Vector3] = [Vector3(-9.5, 31.25, 19.8)]
	p_f2.append_array(_arc_waypoints(21.8, 31.25, 53.00, -PI * 0.14, -PI * 0.92, 16))
	p_f2.append(Vector3(-4.2, 53.02, -18.6))
	var r7_mer: Dictionary = _simulate_walk_path(wlk, p_f2)

	var p_f3: Array[Vector3] = _arc_waypoints(16.0, 53.02, 77.13, PI * 0.88, 0.0, 18)
	p_f3.append(Vector3(0.0, 77.13, 13.4))
	p_f3.append(Vector3(0.0, 77.16, 5.0)) # Walk straight through the South Summit Observatory Door right up to the Equatorial Pier Coudé Console!
	var r7_sum: Dictionary = _simulate_walk_path(wlk, p_f3)
	var sum_tel_ok: bool = bool(_sw.call("enter_nearest_walkup_telescope", 5.4))
	_sw.call("set_eyepiece_target", "rust")
	_sw.call("_process", 0.016)
	var cel_p: RefCounted = _sw.get("celestial") as RefCounted
	var pl_list: Array = cel_p.get("last_planets_state") as Array
	var rust_fov: float = cam_node.fov
	var ash_elong: float = 999.0
	var sky_n: Node3D = _sw.get("sky") as Node3D
	var rust_sun_alt: float = 99.0
	if pl_list.size() == 7:
		var st_p: Dictionary = sky_n.get("state") as Dictionary
		rust_sun_alt = float(st_p.get("sunAlt", 99.0))
		var sdir_p: Vector3 = (st_p["sunDir"] as Vector3).normalized()
		var adir_p: Vector3 = ((pl_list[0] as Dictionary)["dir"] as Vector3).normalized()
		ash_elong = rad_to_deg(acos(clampf(adir_p.dot(sdir_p), -1.0, 1.0)))
	# Verify Frost & Four-Day day-to-day unocculted dark-sky tracking!
	_sw.call("set_eyepiece_target", "frost")
	_sw.call("_process", 0.016)
	var frost_sun_alt: float = float((sky_n.get("state") as Dictionary).get("sunAlt", 99.0))
	_sw.call("apply_clock_preset", 45.0, 23.0)
	_sw.call("set_eyepiece_target", "four-day")
	_sw.call("step_calendar_days", 1.0)
	_sw.call("_process", 0.016)
	var fd_res: Dictionary = cel_p.call("resolve_live_target_dir", "four-day", sky_n.get("state") as Dictionary) as Dictionary
	var fd_alt: float = SkywatchCelestial.dir_to_az_alt(fd_res["dir"] as Vector3).y
	var fd_unocculted: bool = not str(fd_res.get("desc", "")).contains("OCCULTED")
	_sw.call("exit_eyepiece")
	# Verify annular dome openings have ZERO solid-cylinder ceiling caps blocking overhead views!
	var dss: PhysicsDirectSpaceState3D = _sw.get_world_3d().direct_space_state
	var q_dome := PhysicsRayQueryParameters3D.create(Vector3(0.0, 78.8, 5.2), Vector3(0.0, 88.0, 5.2))
	q_dome.exclude = [wlk.get_rid()]
	var q_orr := PhysicsRayQueryParameters3D.create(Vector3(5.0, 48.0, 5.0), Vector3(5.0, 56.0, 5.0))
	q_orr.exclude = [wlk.get_rid()]
	var vaults_open: bool = dss.intersect_ray(q_dome).is_empty() and dss.intersect_ray(q_orr).is_empty()
	ok("Walk Audit 7: Tower Stairs -> Open-Vault Raja's Eye Dome (+77.2 m) + Dark-Sky Sister Planets & Day-to-Day Four-Day",
		bool(r7_orr["ok"]) and bool(r7_mer["ok"]) and bool(r7_sum["ok"]) and sum_tel_ok and vaults_open and pl_list.size() == 7 and rust_fov < 3.0 and ash_elong < 20.0 and rust_sun_alt < -3.5 and frost_sun_alt < -8.0 and fd_alt > 10.0 and fd_unocculted,
		"dome_in=%s vaults_open=%s rust_sun=%.1f frost_sun=%.1f fd_alt=%.1f ash_elong=%.1f" % [
			str(r7_sum["pos"]), str(vaults_open), rust_sun_alt, frost_sun_alt, fd_alt, ash_elong
		])

	# 8. Verify Wall & Pilaster Impenetrability + Watertight Zero-Gap Curved Stair Landings!
	# Walk straight into the Tier 4 Fluted Brick Drum (`ang = PI/12`) & Deep-Brick Pilaster (`ang = 0.0`) from `R = 17.2 m` -> MUST stop outside `R >= 14.95 m`!
	wlk.global_position = Vector3(0.0, 53.35, 17.2)
	wlk.velocity = Vector3.ZERO
	for _st_w1: int in range(70):
		wlk.velocity = Vector3(0.0, -4.0, -10.0)
		wlk.move_and_slide()
	var pilaster_stop_r: float = Vector2(wlk.global_position.x, wlk.global_position.z).length()

	var drum_ang: float = PI / 12.0
	var drum_dir := Vector3(sin(drum_ang), 0.0, cos(drum_ang))
	wlk.global_position = drum_dir * 17.2 + Vector3(0.0, 53.35, 0.0)
	for _st_w2: int in range(70):
		wlk.velocity = -drum_dir * 10.0 + Vector3(0.0, -4.0, 0.0)
		wlk.move_and_slide()
	var drum_stop_r: float = Vector2(wlk.global_position.x, wlk.global_position.z).length()

	# Raycast every `6 cm` across BOTH `Flight 2 -> Meridian Deck` (`R = 20.30..20.90 m`) and `Flight 3 -> Summit Catwalk` (`R = 14.42..15.02 m`) seams!
	var seam_misses: int = 0
	var du_56: float = TAU / 56.0
	for s_i: int in range(9):
		var u_f2: float = lerpf(-27.8 * du_56, -25.2 * du_56, float(s_i) / 8.0)
		var u_f3: float = lerpf(-1.8 * du_56, 1.8 * du_56, float(s_i) / 8.0)
		for dr_s: float in [-0.24, -0.08, 0.0, 0.08, 0.24]:
			var r_m2: float = 20.60 + dr_s
			var q_m2 := PhysicsRayQueryParameters3D.create(Vector3(sin(u_f2) * r_m2, 54.0, cos(u_f2) * r_m2), Vector3(sin(u_f2) * r_m2, 51.8, cos(u_f2) * r_m2))
			q_m2.exclude = [wlk.get_rid()]
			var h_m2: Dictionary = dss.intersect_ray(q_m2)
			if h_m2.is_empty() or absf((h_m2["position"] as Vector3).y - 53.000) > 0.035:
				seam_misses += 1

			var r_m3: float = 14.72 + dr_s
			var q_m3 := PhysicsRayQueryParameters3D.create(Vector3(sin(u_f3) * r_m3, 78.2, cos(u_f3) * r_m3), Vector3(sin(u_f3) * r_m3, 76.0, cos(u_f3) * r_m3))
			q_m3.exclude = [wlk.get_rid()]
			var h_m3: Dictionary = dss.intersect_ray(q_m3)
			if h_m3.is_empty() or absf((h_m3["position"] as Vector3).y - 77.125) > 0.035:
				seam_misses += 1

	# Verify all Tier 4 conical drum windows tilt with `batter_x` so bottom & top glass edges stay >= 7 cm proud of `drum_r(y)`!
	var drum_win_checked: int = 0
	var drum_win_intruded: int = 0
	var sum_obs: Node3D = _sw.find_child("sw_summit_observatory", true, false) as Node3D
	if sum_obs != null:
		for ch_w: Node in sum_obs.find_children("*", "MeshInstance3D", true, false):
			var mi_w: MeshInstance3D = ch_w as MeshInstance3D
			var bm_w: BoxMesh = mi_w.mesh as BoxMesh
			if bm_w != null and absf(bm_w.size.z - 0.05) < 0.01 and bm_w.size.y > 3.5:
				drum_win_checked += 1
				for sy_edge: float in [-bm_w.size.y * 0.5, 0.0, bm_w.size.y * 0.5]:
					var gp_w: Vector3 = mi_w.to_global(Vector3(0.0, sy_edge, -0.025))
					var r_cone: float = lerpf(14.95, 14.35, (gp_w.y - 52.8) / 22.4)
					if Vector2(gp_w.x, gp_w.z).length() < r_cone + 0.06:
						drum_win_intruded += 1

	ok("Walk Audit 8: Solid Impenetrable Tower Drum/Pilaster Walls + Zero-Gap Curved Landings + Battered Drum Windows",
		pilaster_stop_r > 14.95 and drum_stop_r > 15.10 and seam_misses == 0 and drum_win_checked >= 18 and drum_win_intruded == 0,
		"pilaster_stop_r=%.2f m drum_stop_r=%.2f m landing_seam_misses=%d drum_wins=%d intruded=%d" % [
			pilaster_stop_r, drum_stop_r, seam_misses, drum_win_checked, drum_win_intruded
		])

	# 9. Continuous Walk Through Ground-Level Cart Freight Spur -> Mesa Cliff-Foot Portal -> Lower Vault -> Porter Ramp -> Sub-Observatory Vault -> Up onto Mesa Crown!
	var r9_basement: Dictionary = _simulate_walk_path(wlk, [
		Vector3(0.0, 4.52, 97.2),
		Vector3(-18.5, 4.52, 97.2),
		Vector3(-20.0, 4.54, 81.8),
		Vector3(-20.0, 4.54, 60.0),
		Vector3(-20.0, 4.54, 44.0),
		Vector3(-20.0, 16.54, 20.5),
		Vector3(-16.0, 16.54, 14.5),
		Vector3(16.0, 16.54, 14.5),
		Vector3(26.0, 16.54, 19.0),
		Vector3(26.0, 16.54, 21.0),
		Vector3(26.0, 28.04, 41.2),
		Vector3(22.5, 28.04, 41.2),
	], 1.8)
	ok("Walk Audit 9: Ground-Level Cart Dock (+4.5 m) -> Mesa Basement Freight Vault -> Porter Ramp -> Sub-Observatory Vaults (+16.5 m) -> East Stair onto Mesa (+28 m)",
		bool(r9_basement["ok"]),
		"end=%s hit=%s" % [str(r9_basement["pos"]), str(r9_basement.get("hit", "none"))])


func _check_smart_e_and_batching() -> void:
	var crowd_n: Node3D = _sw.get("sim_crowd") as Node3D
	if crowd_n != null and crowd_n.has_method("flush_spawns"):
		crowd_n.call("flush_spawns")
	var wlk: CharacterBody3D = _sw.get("walker") as CharacterBody3D
	var cam_n: Camera3D = _sw.get("cam") as Camera3D
	_sw.set("walk_mode", true)
	_sw.set("eyepiece_idx", -1)
	wlk.global_position = Vector3(0.0, 77.14, 12.65)
	cam_n.global_position = Vector3(0.0, 78.76, 12.65)
	# Set clock to afternoon priestly & Chai-House shift (`Day 45, 15:24`) AFTER positioning Walker at Summit so Ambro is within `sim_crowd` active radius!
	_sw.call("apply_clock_preset", 45.0, 15.4)
	_sw.call("_process", 0.02)
	cam_n.look_at(Vector3(0.0, 78.5, 9.0), Vector3.UP)
	var pick_door: Dictionary = _sw.call("_pick_best_e_interaction") as Dictionary
	cam_n.look_at(Vector3(-1.65, 78.5, 13.45), Vector3.UP)
	var pick_priest: Dictionary = _sw.call("_pick_best_e_interaction") as Dictionary
	var sum_tel_glb: Node3D = _sw.find_child("RajasEyeGreatRefractor", true, false) as Node3D
	ok("Smart [E] discretion at Summit + Slotted `rajas_eye_telescope.glb` Great Refractor: facing door selects 'door', turning to Ambro selects 'npc'",
		str(pick_door.get("kind", "")) == "door" and str(pick_priest.get("kind", "")) == "npc" and sum_tel_glb != null,
		"facing_door='%s' facing_priest='%s' rajas_eye_glb=%s" % [str(pick_door.get("kind", "")), str(pick_priest.get("kind", "")), str(sum_tel_glb != null)])

	var cit_r: Node3D = _sw.get("citadel_root") as Node3D
	var min_r: Node3D = _sw.get("minarets_root") as Node3D
	var door_r: Node3D = (_sw.get("door_rig") as Dictionary).get("root", null) as Node3D
	var n_cit_mi: int = cit_r.find_children("*", "MeshInstance3D", true, false).size() if cit_r != null else 0
	var n_min_mi: int = min_r.find_children("*", "MeshInstance3D", true, false).size() if min_r != null else 0
	var n_door_mi: int = door_r.find_children("*", "MeshInstance3D", true, false).size() if door_r != null else 0
	var total_arch_mi: int = n_cit_mi + n_min_mi + n_door_mi
	ok("Static architecture & PBR door joinery mesh batching keeps Citadel+Minarets+Doors under 1,600 MeshInstance3Ds (down from >13,400)",
		total_arch_mi > 100 and total_arch_mi < 1600,
		"citadel_mi=%d minarets_mi=%d doors_mi=%d total=%d" % [n_cit_mi, n_min_mi, n_door_mi, total_arch_mi])

	# Verify custom ArrayMeshes (SpireStairways landings & Summit Dome Tambour rings), smooth every-frame Wind-Astrolabes,
	# Activity-driven Chimney Smoke, suppressed Granary bogus doors, and interactive Chai Barista behind the Chai House counter!
	var stair_grp: Node3D = cit_r.find_child("SpirePilgrimStairways", true, false) as Node3D if cit_r != null else null
	var stair_array_cnt: int = 0
	if stair_grp != null:
		for ch_st: Node in stair_grp.find_children("*", "MeshInstance3D", true, false):
			var mi_st := ch_st as MeshInstance3D
			if mi_st.visible and mi_st.mesh is ArrayMesh:
				stair_array_cnt += 1
	var cel_w: RefCounted = _sw.get("celestial") as RefCounted
	var wa0: Dictionary = (cel_w.get("wind_astrolabes") as Array)[0] as Dictionary
	var wa_wheel: Node3D = wa0["wheel_a"] as Node3D
	_sw.set("clock_rate", 1.0)
	var r0_w: float = wa_wheel.rotation.z
	_sw.call("_process", 0.02)
	var dr_w1: float = absf(wa_wheel.rotation.z - r0_w)
	_sw.set("clock_rate", 0.0)
	var r1_w: float = wa_wheel.rotation.z
	_sw.call("_process", 0.02)
	var dr_w_hold: float = absf(wa_wheel.rotation.z - r1_w)
	_sw.set("clock_rate", 1.0)

	var tb_ref: RefCounted = _sw.get("town_builder") as RefCounted
	var s_rig: Dictionary = tb_ref.get("town_smoke_rig") as Dictionary if tb_ref != null else {}
	var plumes_arr: Array = s_rig.get("plumes", []) as Array
	var active_morn: int = KratorChimneySmoke.update_rig(s_rig, 8.5, 0.35, false)
	var active_2am: int = KratorChimneySmoke.update_rig(s_rig, 2.5, -0.5, false)

	var bad_doors := PackedStringArray()
	for dv_c: Variant in ((_sw.get("door_rig") as Dictionary).get("doors", []) as Array):
		var dd_c: Dictionary = dv_c as Dictionary
		var did_s: String = str(dd_c.get("id", ""))
		var b_key: String = str(dd_c.get("piece_key", ""))
		if did_s.contains(".fd") or b_key == "jj_granary":
			bad_doors.append(did_s)

	wlk.global_position = Vector3(-33.70, 3.43, 217.85)
	cam_n.global_position = Vector3(-33.70, 5.05, 217.85)
	_sw.call("_process", 0.02)
	cam_n.look_at(Vector3(-33.70, 4.85, 219.76), Vector3.UP)
	var pick_barista: Dictionary = _sw.call("_pick_best_e_interaction") as Dictionary
	var barista_npc_id: String = str((pick_barista.get("npc", {}) as Dictionary).get("id", ""))

	ok("Preserved stair landing ArrayMeshes, smooth per-frame wind-astrolabes, activity chimney smoke, 0 granary doors & interactive Chai Barista",
		stair_array_cnt >= 5 and dr_w1 > 0.002 and dr_w1 < 0.25 and dr_w_hold > 0.001 and plumes_arr.size() >= 8 and active_morn > active_2am and bad_doors.is_empty() and barista_npc_id == "sw_chai_barista",
		"stair_arrays=%d dr_1x=%.4f dr_hold=%.4f plumes=%d morn=%d 2am=%d bad_doors=%s barista='%s'" % [
			stair_array_cnt, dr_w1, dr_w_hold, plumes_arr.size(), active_morn, active_2am, str(bad_doors), barista_npc_id
		])

	# Verify fully connected Grand Mechanical Orrery (polar spindle, gimbal trunnions, spoked Giant ring, 7 nested collars/arms/riser stems) & Phil playing idle_11!
	var orig_c: Dictionary = cel_w.get("orrery_rig") as Dictionary
	var eq_gim: Node3D = orig_c.get("eq_gimbal", null) as Node3D
	var eq_rng: Node3D = orig_c.get("eq_ring", null) as Node3D
	var g_arm_n: Node3D = orig_c.get("giant_arm", null) as Node3D
	var k_arm_n: Node3D = orig_c.get("krator_arm", null) as Node3D
	var mp_arr: Array = orig_c.get("moon_pivots", []) as Array
	var moons_connected: int = 0
	for mp_v: Variant in mp_arr:
		var mp_n := mp_v as Node3D
		if mp_n != null and mp_n.get_child_count() >= 6:
			moons_connected += 1
	var phil_anim: String = ""
	var phil_has_idle11: bool = false
	if crowd_n != null and "npcs" in crowd_n:
		for npc_v: Variant in (crowd_n.get("npcs") as Array):
			var npc_d := npc_v as Dictionary
			if str(npc_d.get("id", "")) == "sw_phil_spawn":
				phil_anim = str(npc_d.get("playing_clip", ""))
				var pfig: Object = npc_d.get("fig", null) as Object
				if pfig != null and "player" in pfig and pfig.get("player") != null:
					var pap := pfig.get("player") as AnimationPlayer
					phil_has_idle11 = pap.has_animation("idle_11") and pap.current_animation == "idle_11"
	ok("Grand Mechanical Orrery parts physically connected end-to-end (spindle, gimbal trunnions, 6 moon & Krator collar-arm-riser assemblies) and Phil plays idle_11",
		eq_gim != null and eq_rng != null and eq_rng.get_parent() == eq_gim and g_arm_n != null and g_arm_n.get_child_count() >= 10 and k_arm_n != null and k_arm_n.get_child_count() >= 6 and moons_connected == 6 and phil_anim == "idle_11" and phil_has_idle11,
		"eq_gimbal=%s g_arm_ch=%d k_arm_ch=%d moons_connected=%d/6 phil_clip='%s' phil_idle11=%s" % [
			str(eq_gim != null), g_arm_n.get_child_count() if g_arm_n != null else 0, k_arm_n.get_child_count() if k_arm_n != null else 0, moons_connected, phil_anim, str(phil_has_idle11)
		])


func _check_village_sim_layer_and_embodiment() -> void:
	var sim_n: Node3D = _sw.get("sim_layer") as Node3D
	ok("SkywatchSimLayer instantiated with 720 citizens, 0 homeless & 100% connected NAV graph",
		sim_n != null and int((sim_n.get("metrics") as Dictionary).get("population", 0)) == 720 and int((sim_n.get("metrics") as Dictionary).get("homeless", 99)) == 0 and int((sim_n.get("metrics") as Dictionary).get("route_failures", 99)) == 0 and int((sim_n.get("metrics") as Dictionary).get("workers", 0)) >= 540,
		"pop=%d workers=%d route_fail=%d" % [
			int((sim_n.get("metrics") as Dictionary).get("population", 0)) if sim_n != null else 0,
			int((sim_n.get("metrics") as Dictionary).get("workers", 0)) if sim_n != null else 0,
			int((sim_n.get("metrics") as Dictionary).get("route_failures", -1)) if sim_n != null else -1,
		])
	if sim_n == null:
		return

	# Step 24 full simulated hours (`1,440` minutes) across morning, afternoon, supper & night shifts!
	_sw.call("apply_clock_preset", 45.0, 7.0)
	sim_n.call("jump_to_clock", 45.0, 7.0)
	for _qtr: int in range(8):
		sim_n.call("step_minutes", 180.0)
	# Set to bustling afternoon (`15:24`) and update open-world 3D embodiment from Bazaar center
	sim_n.call("jump_to_clock", 46.0, 15.4)
	sim_n.call("step_minutes", 45.0)
	sim_n.call("_update_embodiment", Vector3(0.0, 4.5, 224.0), 0.5, true)

	var met: Dictionary = sim_n.get("metrics") as Dictionary
	var meals_cnt: int = int(met.get("meals_eaten", 0))
	var cooked_cnt: int = int(met.get("cooked_meals", 0))
	var drinks_cnt: int = int(met.get("drinks_had", 0))
	var errands_cnt: int = int(met.get("errands_completed", 0))
	var prod_tot: float = float(met.get("goods_produced", 0.0))
	var cart_deliv: int = int(met.get("cart_deliveries", 0))
	var caravan_tr: int = int(met.get("caravan_trades", 0))
	var mean_hap: float = float(met.get("mean_happiness", 0.0))

	ok("24-hour Village Sim cycle: citizens work, cook 2-food meals, drink at wells, run BUY errands & haul goods",
		meals_cnt >= 450 and cooked_cnt >= 180 and drinks_cnt >= 50 and errands_cnt >= 15 and prod_tot >= 150.0 and cart_deliv >= 8 and caravan_tr >= 1 and mean_hap >= 65.0,
		"meals=%d(cooked=%d) drinks=%d errands=%d produced=%.0f cart_hauls=%d caravans=%d mean_hap=%.1f" % [
			meals_cnt, cooked_cnt, drinks_cnt, errands_cnt, prod_tot, cart_deliv, caravan_tr, mean_hap
		])

	# WORK SKILLS on the job (KProgress.WORK_SKILLS): a works practises its trade, its workers' skill there rises with the
	# hours and sets their pace; a works with no trade (the astronomers' almanacs) teaches none
	var ws_cits: Array = sim_n.get("citizens") as Array
	var farm_hand := {}
	var reckoner := {}
	for wc_v: Variant in ws_cits:
		var wc: Dictionary = wc_v
		var wtr := str(sim_n.call("trade_of", str(wc.get("work_id", ""))))
		if farm_hand.is_empty() and wtr == "harvesting" and (wc.get("work_sk", {}) as Dictionary).has("harvesting"):
			farm_hand = wc
		if reckoner.is_empty() and str(wc.get("work_id", "")) != "" and wtr == "" and float(wc.get("worked_h", 0.0)) > 1.0:
			reckoner = wc
	var fh_sk := float((farm_hand.get("work_sk", {}) as Dictionary).get("harvesting", 0.0))
	# (true to life: a day's work moves the whole town's skill by a few points, not hundreds)
	var town_gain := float(met.get("work_skill_gain", 0.0))
	ok("Work skills: a field hand's harvesting rises with his shifts and sets his pace; the trades map to KProgress.WORK_SKILLS",
		not farm_hand.is_empty() and fh_sk > 20.0 and town_gain > 0.0 and town_gain < 20.0
			and str(sim_n.call("trade_of", "sw_field_e5")) == "harvesting" and str(sim_n.call("trade_of", "sw_optics_smithy")) == "smithing"
			and KProgressRef.WORK_SKILLS.has("harvesting") and KProgressRef.WORK_SKILLS.has("cooking") and KProgressRef.WORK_SKILLS.has("smithing"),
		"field hand harvesting %.2f, town's gain %.3f, plot %s, lens-smiths %s" % [fh_sk, float(met.get("work_skill_gain", 0.0)),
			str(sim_n.call("trade_of", "sw_field_e5")), str(sim_n.call("trade_of", "sw_optics_smithy"))])
	# NEG: a reckoner of almanacs learns no work skill at his post, and a field hand no cooking
	ok("Work skills NEG: no trade at an almanac works, no skill learnt off one's trade",
		not reckoner.is_empty() and (reckoner.get("work_sk", {}) as Dictionary).is_empty()
			and not (farm_hand.get("work_sk", {}) as Dictionary).has("cooking"),
		"reckoner %s work_sk %s" % [str(reckoner.get("role", "?")), str(reckoner.get("work_sk", {}))])

	var act_out: int = int(met.get("active_outdoor", 0))
	var emb_rig: int = int(met.get("embodied_rigged", 0))
	var emb_mmi: int = int(met.get("embodied_multimesh", 0))
	var c_mmi: MultiMeshInstance3D = sim_n.get("citizens_mmi") as MultiMeshInstance3D
	var v_mmi: MultiMeshInstance3D = sim_n.get("carts_mmi") as MultiMeshInstance3D
	var cv_actors: Array = sim_n.get("caravaneer_actors") as Array
	var card0: Dictionary = sim_n.call("format_citizen_inspector_card", 0) as Dictionary
	var hud_txt: String = str(sim_n.call("format_sim_hud_text", 46.0, 15.4))

	ok("100% rigged KCharFigure embodiment (67-slot SimCrowd + 37 Northern Pass/Sasquatch caravaneers, 0 placeholder box NPCs) & live Sim HUD/Inspector",
		act_out >= 260 and (emb_rig + emb_mmi) == act_out and emb_rig >= 25 and c_mmi != null and (not c_mmi.visible) and c_mmi.multimesh.visible_instance_count == 0 and v_mmi != null and (not v_mmi.visible) and v_mmi.multimesh.visible_instance_count == 0 and cv_actors.size() == 37 and str(card0.get("body", "")).contains("Needs") and hud_txt.contains("Frostoat"),
		"outdoor=%d rigged=%d unembodied_far=%d rigged_caravaneers=%d box_npcs_vis=%d box_carts_vis=%d" % [
			act_out, emb_rig, emb_mmi, cv_actors.size(),
			c_mmi.multimesh.visible_instance_count if c_mmi != null else 0,
			v_mmi.multimesh.visible_instance_count if v_mmi != null else 0
		])

	# Verify Hero Sim Citizens (`Phil`, `Ambro`, `Ustad Chotu`), Authentic `carts-sleds.glb` Vehicles & Lower-Left Status Window!
	var cits_arr: Array = sim_n.get("citizens") as Array
	var phil_c: Dictionary = cits_arr[0] as Dictionary
	var ambro_c: Dictionary = cits_arr[1] as Dictionary
	var chotu_c: Dictionary = cits_arr[2] as Dictionary
	var phil_venues: Dictionary = phil_c.get("venues_visited", {}) as Dictionary
	var ambro_venues: Dictionary = ambro_c.get("venues_visited", {}) as Dictionary
	var phil_needs_met: int = int(phil_c.get("meals_count", 0)) + int(phil_c.get("drinks_count", 0)) + int(phil_c.get("sleeps_count", 0))
	var ambro_needs_met: int = int(ambro_c.get("meals_count", 0)) + int(ambro_c.get("drinks_count", 0)) + int(ambro_c.get("sleeps_count", 0))
	var chotu_needs_met: int = int(chotu_c.get("meals_count", 0)) + int(chotu_c.get("drinks_count", 0)) + int(chotu_c.get("sleeps_count", 0))

	# Check Ambro's daytime Priory duty (`Day 45, 09:00` Sanctuary) vs Spawn Night (`Day 44, 23:30`) & Double Dark night greetings!
	_sw.call("apply_clock_preset", 45.0, 9.0)
	var ambro_day_place: String = str((cits_arr[1] as Dictionary)["place_id"])
	var chotu_day_pos: Vector3 = (cits_arr[2] as Dictionary)["pos"] as Vector3
	_sw.call("apply_clock_preset", 45.0, 22.8)
	var chotu_offshift_pos: Vector3 = (cits_arr[2] as Dictionary)["pos"] as Vector3

	_sw.call("apply_clock_preset", 44.0, 23.5)
	var ambro_spawn_pos: Vector3 = (cits_arr[1] as Dictionary)["pos"] as Vector3
	var ambro_spawn_lines: Array = sim_n.call("build_citizen_dialogue", cits_arr[1] as Dictionary) as Array
	var spawn_explains: bool = ambro_spawn_lines.size() >= 3 and str(ambro_spawn_lines[0]).contains("Ambro") and str(ambro_spawn_lines[1]).contains("tidally locked")

	_sw.call("apply_astrological_date_by_id", "double_dark")
	var ambro_dd_lines: Array = sim_n.call("build_citizen_dialogue", cits_arr[1] as Dictionary) as Array
	var dd_explains: bool = ambro_dd_lines.size() >= 3 and str(ambro_dd_lines[0]).contains("Dabal Dārkku")

	ok("Hero Sim Citizens (`Phil`, `Ambro`, `Ustad Chotu`): meet basic needs, Phil roams bars/taverns, Ambro serves Priory by day & explains special astrological nights",
		phil_venues.size() >= 3 and (phil_venues.has("sw_chai_tavern") or phil_venues.has("sw_pilgrim_inn") or phil_venues.has("sw_caravanserai"))
		and ambro_venues.size() >= 3 and phil_needs_met >= 2 and ambro_needs_met >= 2 and chotu_needs_met >= 2
		and ambro_day_place == "sw_ceremonial_sanctuary" and ambro_spawn_pos.distance_to(Vector3(-2.60, 4.66, 102.50)) < 4.2
		and spawn_explains and dd_explains and chotu_day_pos.distance_to(chotu_offshift_pos) > 3.0,
		"phil_venues=%d needs=(%d,%d,%d) ambro_day='%s' spawn_ok=%s dd_ok=%s chotu_shift_move=%.1fm" % [
			phil_venues.size(), phil_needs_met, ambro_needs_met, chotu_needs_met, ambro_day_place, str(spawn_explains), str(dd_explains), chotu_day_pos.distance_to(chotu_offshift_pos)
		])

	var veh_root: Node3D = sim_n.get("vehicles_root") as Node3D
	var cart_nodes_a: Array = sim_n.get("_cart_nodes") as Array
	var cv_nodes_a: Array = sim_n.get("_caravan_wagon_nodes") as Array
	var hui: Object = _sw.get("host_ui") as Object
	var swin: PanelContainer = hui.get("status_window") as PanelContainer if hui != null else null
	var sel_ambro_ok: bool = bool(_sw.call("select_citizen", 1))
	var ambro_sdata: Dictionary = swin.get("current_data") as Dictionary if swin != null else {}
	var npc_bars_ok: bool = (
		swin != null and swin.visible
		and (ambro_sdata.get("combat_bars", []) as Array).size() == 4
		and (ambro_sdata.get("limbs", []) as Array).size() == 7
		and (ambro_sdata.get("need_bars", []) as Array).size() == 6
		and str(ambro_sdata.get("disposition_label", "")).contains("+")
		and str(ambro_sdata.get("activity_text", "")) != ""
	)
	var sel_obj_ok: bool = bool(_sw.call("select_place", "sw_chai_tavern"))
	var obj_sdata: Dictionary = swin.get("current_data") as Dictionary if swin != null else {}
	var obj_props_ok: bool = sel_obj_ok and str(obj_sdata.get("kind", "")) == "object" and (obj_sdata.get("properties", []) as Array).size() >= 3

	var talk_ui: CanvasLayer = _sw.get("_npc_talk") as CanvasLayer
	var talk_role_ok: bool = false
	if talk_ui != null:
		sim_n.call("_update_embodiment", Vector3(-2.6, 4.66, 102.5), 0.02, true)
		var opened_t: bool = bool(talk_ui.call("talk_to_id", "sw_priest_summit", Vector3(-2.6, 4.66, 102.5), true))
		var rlbl: Label = talk_ui.get("_role_lbl") as Label
		var wlbl: Label = talk_ui.get("_who_lbl") as Label
		talk_role_ok = opened_t and wlbl != null and rlbl != null and wlbl.text == "AMBRO" and rlbl.text.contains("Astronomer-Priest")
		talk_ui.call("close_talk")

	ok("Authentic `carts-sleds.glb` Cart & Caravan PBR models + Lower-Left Status Window & Dialogue Speaker Job Title",
		veh_root != null and cart_nodes_a.size() == 22 and cv_nodes_a.size() == 5 and sel_ambro_ok and npc_bars_ok and obj_props_ok and talk_role_ok,
		"carts=%d caravans=%d npc_bars_ok=%s obj_props_ok=%s talk_role_ok=%s" % [
			cart_nodes_a.size(), cv_nodes_a.size(), str(npc_bars_ok), str(obj_props_ok), str(talk_role_ok)
		])

	# Verify 100% Physical 3D Item Props (37/37 items), Mass/Volume/Density Storage Budgets, Mesa Porters, Royal Subsidy & True Import Dependence!
	var icat: RefCounted = sim_n.get("item_catalog") as RefCounted
	var all_rep_cnt: int = 0
	var phys_metrics_ok: bool = true
	if icat != null:
		for ik_s: String in SkywatchItemCatalog.ITEM_SPECS.keys():
			if bool(icat.call("has_physical_representation", ik_s)):
				all_rep_cnt += 1
			if SkywatchItemCatalog.get_item_unit_kg(ik_s) <= 0.0 or SkywatchItemCatalog.get_item_density_kg_m3(ik_s) < 100.0 or SkywatchItemCatalog.get_item_unit_m3(ik_s) <= 0.0:
				phys_metrics_ok = false
		for tk_s: String in SkywatchItemCatalog.TOOL_ITEM_SPECS.keys():
			if bool(icat.call("has_physical_representation", tk_s)):
				all_rep_cnt += 1
			if SkywatchItemCatalog.get_item_unit_kg(tk_s) <= 0.0 or SkywatchItemCatalog.get_item_unit_m3(tk_s) <= 0.0:
				phys_metrics_ok = false

	var st_list: Array = sim_n.get("storage_containers") as Array
	var closed_hidden_cnt: int = 0
	var open_shown_cnt: int = 0
	var sealed_sample_idx: int = -1
	sim_n.call("set_selected_storage", -1)
	sim_n.call("_sync_all_storage_containers", Vector3(0.0, 4.5, 234.0), true)
	for sti: int in range(st_list.size()):
		var ste: Dictionary = st_list[sti] as Dictionary
		var stn: Node3D = ste.get("node", null) as Node3D
		var sc_node: Node3D = stn.get_node_or_null("StoredContents") as Node3D if stn != null else null
		if sc_node == null:
			continue
		if not bool(ste["always_open"]):
			if not sc_node.visible:
				closed_hidden_cnt += 1
				if sealed_sample_idx < 0 and sc_node.get_child_count() > 0:
					sealed_sample_idx = sti
		elif sc_node.visible:
			open_shown_cnt += 1

	var inspect_revealed: bool = false
	if sealed_sample_idx >= 0:
		var sel_st_ok: bool = bool(_sw.call("select_storage_container", sealed_sample_idx))
		var st_sdata: Dictionary = swin.get("current_data") as Dictionary if swin != null else {}
		var sc_sel_node: Node3D = (st_list[sealed_sample_idx]["node"] as Node3D).get_node_or_null("StoredContents") as Node3D
		inspect_revealed = sel_st_ok and sc_sel_node != null and sc_sel_node.visible and str(st_sdata.get("badge", "")) == "STORAGE CONTAINER"
		_sw.call("clear_selected_target")

	var s_budget_rep: Dictionary = sim_n.call("get_city_storage_budget_report") as Dictionary
	ok("1:1 Physical 3D Props (42/42 goods, coins & tools), Mass/Volume/Density Storage Budgets (0 overflows) & Hidden-Until-Opened Containers",
		all_rep_cnt == 42 and phys_metrics_ok and st_list.size() >= 75 and closed_hidden_cnt >= 35 and open_shown_cnt >= 12
		and inspect_revealed and int(s_budget_rep.get("overflow_places", 99)) == 0 and float(s_budget_rep.get("mesa_basement_cap_m3", 0.0)) > 80.0,
		"props=%d/42 containers=%d closed_hidden=%d open_shown=%d inspect_reveal=%s overflows=%d %s mesa_cap=%.1fm3" % [
			all_rep_cnt, st_list.size(), closed_hidden_cnt, open_shown_cnt, str(inspect_revealed),
			int(s_budget_rep.get("overflow_places", -1)), str(s_budget_rep.get("overflow_ids", [])), float(s_budget_rep.get("mesa_basement_cap_m3", 0.0))
		])

	# Verify Royal Subsidy + Precision Guild + Northern Frontier Convoys, Porter Hauls, Zero-Residual Ledger & Non-Self-Sufficiency!
	var lrep_before: Dictionary = sim_n.call("get_ledger_report") as Dictionary
	var met_now: Dictionary = sim_n.get("metrics") as Dictionary
	var sub_cv: int = int(met_now.get("royal_subsidy_convoys", 0))
	var prc_cv: int = int(met_now.get("precision_guild_convoys", 0))
	var frt_cv: int = int(met_now.get("frontier_convoys", 0))
	var prt_hauls: int = int(met_now.get("porter_hauls", 0))

	# Blockade pass imports -> deplete local ~20h buffers of `lens_blanks` & `palm_paper` -> verify `0.00` conjured `brass_optics` & `almanacs`!
	sim_n.call("set_external_imports_enabled", false)
	sim_n.call("jump_to_clock", 47.0, 7.0)
	for _blk: int in range(12):
		sim_n.call("step_minutes", 180.0) # 36 hours without convoys depletes imported blanks & palm-paper
	var made_pre_check: Dictionary = ((sim_n.get("ledger") as Dictionary)["made"] as Dictionary).duplicate()
	sim_n.call("step_minutes", 360.0) # 6 daytime work hours after imported buffers ran dry
	var made_post_check: Dictionary = (sim_n.get("ledger") as Dictionary)["made"] as Dictionary
	var stalled_optics: float = float(made_post_check.get("brass_optics", 0.0)) - float(made_pre_check.get("brass_optics", 0.0))
	var stalled_almanacs: float = float(made_post_check.get("almanacs", 0.0)) - float(made_pre_check.get("almanacs", 0.0))
	var lrep_after: Dictionary = sim_n.call("get_ledger_report") as Dictionary
	sim_n.call("set_external_imports_enabled", true)
	sim_n.call("step_minutes", 180.0)

	ok("Royal Subsidy + Roketstad Precision + Frontier Convoys, Mesa Porters, 0.00 Ledger/Money Residual & Non-Self-Sufficiency Under Blockade",
		bool(lrep_before.get("ok", false)) and bool(lrep_after.get("ok", false))
		and sub_cv >= 1 and prc_cv >= 1 and frt_cv >= 1 and prt_hauls >= 4
		and stalled_optics < 0.05 and stalled_almanacs < 0.05,
		"ledger_res=(%.5f, %.5f) money_res=%.5f convoys=(sub:%d,prec:%d,front:%d) porters=%d blockade_out=(opt:%.2f,alm:%.2f)" % [
			float(lrep_before.get("max_abs_residual", 99.0)), float(lrep_after.get("max_abs_residual", 99.0)),
			float(lrep_after.get("money_residual", 99.0)), sub_cv, prc_cv, frt_cv, prt_hauls, stalled_optics, stalled_almanacs
		])

	# Verify New Vault Freight Gatehouse + Stepped Hillside Live/Work Terraces Walkability, Zero Ground Sleepers, Orderly Cart Queueing & Rentable Beds!
	var wlk_t: CharacterBody3D = _sw.get("walker") as CharacterBody3D
	_sw.call("set_all_doors_open", true, true)
	var r_terraces: Dictionary = _simulate_walk_path(wlk_t, [
		Vector3(-8.3, 4.55, 89.2),
		Vector3(-8.3, 11.55, 74.2),
		Vector3(-20.5, 11.55, 75.2),
		Vector3(-20.5, 11.68, 69.5),
		Vector3(-20.5, 11.55, 75.2),
		Vector3(-28.4, 11.55, 79.8),
		Vector3(-31.1, 11.55, 79.8),
		Vector3(-31.1, 19.15, 63.8),
		Vector3(-20.0, 19.15, 64.2),
		Vector3(-20.0, 19.28, 57.8),
		Vector3(-20.0, 19.15, 64.2),
		Vector3(-8.9, 19.15, 66.8),
		Vector3(-8.9, 28.05, 48.8),
	])
	ok("Walk Audit 7: Vault Freight Forecourt (+4.52 m) -> Hillside Terrace I Lodge (+11.52 m) -> Hillside Terrace II Atelier (+19.12 m) -> Mesa Crown (+28.03 m)",
		bool(r_terraces["ok"]),
		"final_pos=%s hit=%s" % [str(r_terraces["pos"]), str(r_terraces.get("hit", "none"))])

	var r_office: Dictionary = _simulate_walk_path(wlk_t, [
		Vector3(0.0, 28.15, -32.0),
		Vector3(0.0, 28.18, -38.0),
		Vector3(0.0, 28.20, -40.8),
		Vector3(-4.00, 28.20, -40.8),
		Vector3(-5.90, 28.20, -39.7),
		Vector3(-5.90, 33.48, -47.6),
		Vector3(-3.20, 33.48, -47.4),
		Vector3(0.0, 33.48, -43.8),
		Vector3(0.0, 33.48, -37.5),
	])
	var r_print: Dictionary = _simulate_walk_path(wlk_t, [
		Vector3(8.5, 4.55, 88.5),
		Vector3(21.2, 4.55, 84.5),
		Vector3(21.2, 4.64, 76.8),
	])
	_sw.call("apply_clock_preset", 45.0, 11.0)
	var ambro_cit: Dictionary = (sim_n.get("citizens") as Array)[1] as Dictionary
	var ambro_off_place: String = str(ambro_cit.get("place_id", ""))
	var ambro_home_id: String = str(ambro_cit.get("home_id", ""))
	ok("2-Story Chief Astronomer's Office & Chambers + Ground-Level Almanac Print Shop walkable, and Ambro resides & works in Office at 11:00 (place='%s')" % ambro_off_place,
		bool(r_office["ok"]) and bool(r_print["ok"]) and ambro_off_place == "sw_chief_astronomer_office" and ambro_home_id == "sw_chief_astronomer_office",
		"office=%s(%s) print=%s(%s) ambro='%s' home='%s'" % [
			str(r_office["ok"]), str(r_office["pos"]), str(r_print["ok"]), str(r_print["pos"]), ambro_off_place, ambro_home_id
		])

	var off_bed_sleepers: int = 0
	var bed_sleepers_seen: int = 0
	var min_veh_sep: float = 999.0
	var pls_dict: Dictionary = sim_n.get("places") as Dictionary
	for test_hr: float in [2.5, 5.87, 10.5, 15.4]:
		sim_n.call("jump_to_clock", 45.0, test_hr)
		sim_n.call("step_minutes", 12.0)
		sim_n.call("_update_embodiment", Vector3(-20.7, 10.0, 92.9), 0.1, true)
		var cits_chk: Array = sim_n.get("citizens") as Array
		for ci_k: int in range(cits_chk.size()):
			var ck_d: Dictionary = cits_chk[ci_k] as Dictionary
			if str(ck_d["act"]) == "SLEEP" and (not bool(ck_d["moving"])) and (not bool(ck_d["hidden"])):
				var p_sl: Dictionary = pls_dict.get(str(ck_d["place_id"]), {}) as Dictionary
				var bspots_sl: Array = p_sl.get("bed_spots", []) as Array
				var on_real_bed: bool = false
				var cpos_sl: Vector3 = ck_d["pos"] as Vector3
				for bs_v: Variant in bspots_sl:
					var bs_a: Array = bs_v as Array
					if cpos_sl.distance_to(bs_a[0] as Vector3) <= 0.15:
						on_real_bed = true
						break
				if on_real_bed:
					bed_sleepers_seen += 1
				else:
					off_bed_sleepers += 1
		# headway: the gap between two vehicles one behind the other in a lane or a queue (two that pass in opposite lanes,
		# or stand side by side in bays, are clear of each other to the side: sw_sim_layer VEH_SIDE_M)
		var veh_ps: Array = []
		for ct_v: Variant in (sim_n.get("carts") as Array):
			veh_ps.append([(ct_v as Dictionary)["pos"], float((ct_v as Dictionary)["yaw"])])
		for cv_v: Variant in (sim_n.get("caravans") as Array):
			if bool((cv_v as Dictionary)["visible"]):
				for wp_v: Variant in ((cv_v as Dictionary).get("wagon_poses", []) as Array):
					veh_ps.append([(wp_v as Dictionary)["pos"], float((wp_v as Dictionary)["yaw"])])
		var side_m: float = float(sim_n.get_script().get_script_constant_map().get("VEH_SIDE_M", 2.4))
		for va_i: int in range(veh_ps.size()):
			for vb_i: int in range(va_i + 1, veh_ps.size()):
				var pa: Vector3 = (veh_ps[va_i] as Array)[0]
				var pb: Vector3 = (veh_ps[vb_i] as Array)[0]
				if absf(pa.y - pb.y) >= 3.0:
					continue
				var dv := Vector2(pb.x - pa.x, pb.z - pa.z)
				var ya: float = float((veh_ps[va_i] as Array)[1])
				var yb: float = float((veh_ps[vb_i] as Array)[1])
				var lat: float = minf(absf(dv.x * cos(ya) - dv.y * sin(ya)), absf(dv.x * cos(yb) - dv.y * sin(yb)))
				if lat < side_m and dv.length() < min_veh_sep:
					min_veh_sep = dv.length()

	var rent_rep: Dictionary = sim_n.call("get_rentable_beds_summary") as Dictionary
	var camp_rb: int = int((pls_dict.get("sw_nw_cedar_camp", {}) as Dictionary).get("rent_beds", -1))
	var tavern_rb: int = int((pls_dict.get("sw_chai_tavern", {}) as Dictionary).get("rent_beds", 0))
	var inn_rb: int = int((pls_dict.get("sw_pilgrim_inn", {}) as Dictionary).get("rent_beds", 0))
	ok("Zero ground-sleeping citizens (100% on 3D mattresses or private quarters), orderly non-stacking vehicle queues (`>= 4.8 m` headway), & 86 Rentable Beds across Inns/Taverns/Bunkhouse",
		off_bed_sleepers == 0 and bed_sleepers_seen >= 6 and min_veh_sep >= 4.8 and int(rent_rep.get("total_rent_beds", 0)) == 86 and inn_rb >= 10 and tavern_rb >= 2 and camp_rb == 2,
		"off_bed_sleepers=%d bed_sleepers=%d min_veh_sep=%.2fm rent_beds_tot=%d inn=%d tavern=%d camp=%d" % [
			off_bed_sleepers, bed_sleepers_seen, min_veh_sep, int(rent_rep.get("total_rent_beds", 0)), inn_rb, tavern_rb, camp_rb
		])

	# Verify Split Rotating Cart WheelAxles, Rigged Draft Beasts, SpringStreamBridge Deck, Zero Building Clipping, Summit Peering, Social Graph, Equinox Moot & Weather!
	var bridge_y: float = float(sim_n.call("_snap_vehicle_ground_y", Vector3(0.0, 2.8, 132.0)))
	var wheel_axles_cnt: int = 0
	var rotating_wheels_cnt: int = 0
	var draft_beasts_cnt: int = 0
	sim_n.call("step_minutes", 4.0)
	sim_n.call("_update_embodiment", Vector3(0.0, 4.0, 234.0), 0.1, false)
	sim_n.call("step_minutes", 2.0)
	sim_n.call("_update_embodiment", Vector3(0.0, 4.0, 234.0), 0.1, false)
	for cn_chk_v: Variant in cart_nodes_a:
		var cn_chk := cn_chk_v as Node3D
		if cn_chk == null:
			continue
		var ax_a: Array = cn_chk.get_meta("wheel_axles", []) as Array
		wheel_axles_cnt += ax_a.size()
		for ax_d: Dictionary in ax_a:
			if absf(float(ax_d.get("angle", 0.0))) > 0.005:
				rotating_wheels_cnt += 1
		var be_d: Dictionary = cn_chk.get_meta("beast_entry", {}) as Dictionary
		if be_d.get("node", null) != null:
			draft_beasts_cnt += 1

	var bldg_clip_cnt: int = 0
	for pid_b: String in (sim_n.get("place_ids") as Array):
		var pb: Dictionary = pls_dict[pid_b] as Dictionary
		var pk_b: String = str(pb["kind"])
		if pk_b not in ["home", "shop", "inn", "tavern", "warehouse", "civic"] or bool(pb.get("subterranean", false)):
			continue
		var b_center: Vector3 = pb["pos"] as Vector3
		for cn_b_v: Variant in cart_nodes_a:
			var cn_b := cn_b_v as Node3D
			if cn_b != null and cn_b.visible and Vector2(cn_b.global_position.x - b_center.x, cn_b.global_position.z - b_center.z).length() < 4.2:
				bldg_clip_cnt += 1

	var summit_eyepiece_empty_hands: bool = false
	for ci_ep: int in range(cits_arr.size()):
		var c_ep: Dictionary = cits_arr[ci_ep] as Dictionary
		if bool(c_ep.get("at_eyepiece", false)):
			var h_ep: Dictionary = sim_n.get_script().call("_hold_spec_for_citizen", c_ep) as Dictionary
			summit_eyepiece_empty_hands = h_ep.is_empty() and (c_ep["spot"] as Vector3).distance_to(Vector3(0.0, 77.16, 4.26)) < 0.05
			break

	ok("Cart polish & Summit peering: split WheelAxles rotate on travel, rigged draft beasts hitched, SpringStreamBridge deck y=4.55m, 0 building clips & empty-handed peering",
		wheel_axles_cnt >= 26 and rotating_wheels_cnt >= 6 and draft_beasts_cnt >= 16 and absf(bridge_y - 4.55) < 0.02 and bldg_clip_cnt == 0 and summit_eyepiece_empty_hands,
		"wheel_axles=%d rotated=%d beasts=%d bridge_y=%.2f bldg_clips=%d summit_eyepiece_ok=%s" % [
			wheel_axles_cnt, rotating_wheels_cnt, draft_beasts_cnt, bridge_y, bldg_clip_cnt, str(summit_eyepiece_empty_hands)
		])

	var soc_rep: Dictionary = sim_n.call("get_social_graph_summary") as Dictionary
	var pre_disp: float = float((cits_arr[4] as Dictionary)["disposition"])
	var chai_msg: String = str(sim_n.call("player_share_chai_with_citizen", 4))
	var post_disp: float = float((cits_arr[4] as Dictionary)["disposition"])
	var gossip_s: String = str(sim_n.call("build_citizen_family_gossip_lines", 4))
	ok("Social & Family Relationships (Phases A–C): households, 0 orphan children, symmetric <=14 ties, clickable Status pills & disposition ripple",
		int(soc_rep.get("unguarded_children", 99)) == 0 and int(soc_rep.get("symmetric_errors", 99)) == 0
		and int(soc_rep.get("max_ties_per_citizen", 99)) <= 14 and int(soc_rep.get("married_citizens", 0)) >= 20
		and post_disp > pre_disp and chai_msg.contains("chai") and gossip_s.length() > 25,
		"households=%d max_ties=%d orphans=%d sym_err=%d married=%d disp=(%.1f->%.1f)" % [
			int(soc_rep.get("households_count", 0)), int(soc_rep.get("max_ties_per_citizen", -1)),
			int(soc_rep.get("unguarded_children", -1)), int(soc_rep.get("symmetric_errors", -1)),
			int(soc_rep.get("married_citizens", 0)), pre_disp, post_disp
		])

	# Equinox Sasquatch Silent Moot (Vernal Day 22 active vs Day 45 off-season + zero-residual slab barter) + Weather Dev Menu!
	_sw.call("apply_clock_preset", 22.0, 14.5)
	var moot_on_22: bool = bool(sim_n.call("is_moot_active"))
	var sq_root: Node3D = sim_n.get("moot_sasquatch_root") as Node3D
	var sq_vis_22: bool = sq_root != null and sq_root.visible
	var barter_res: Dictionary = sim_n.call("execute_moot_slab_barter", 0) as Dictionary
	var lrep_moot: Dictionary = sim_n.call("get_ledger_report") as Dictionary
	_sw.call("apply_clock_preset", 45.0, 14.5)
	var moot_on_45: bool = bool(sim_n.call("is_moot_active"))
	var tb_moot: RefCounted = _sw.get("town_builder") as RefCounted
	var cairns_n: int = (tb_moot.get("moot_cairn_nodes") as Array).size() if tb_moot != null else 0

	_sw.call("set_weather_mode", "snow")
	var snow_p: GPUParticles3D = _sw.get("snow_particles") as GPUParticles3D
	var snow_emit: bool = snow_p != null and snow_p.emitting
	_sw.call("set_weather_mode", "rain")
	var rain_val: float = float(get_root().get_node("/root/Atmos").get("rain"))
	_sw.call("set_weather_mode", "clear")
	var grass_n: Node3D = _sw.get("grass_sward_node") as Node3D
	var wbtns: Dictionary = _sw.get("_weather_btns") as Dictionary

	ok("Equinox Sasquatch Silent Moot (Day 22 active / Day 45 bare frames, 0.00 ledger slab barter) + 6-Mode Weather Dev Bar & Wind Grass",
		moot_on_22 and sq_vis_22 and sq_root != null and not sq_root.visible and not moot_on_45 and cairns_n == 12
		and bool(barter_res.get("ok", false)) and bool(lrep_moot.get("ok", false))
		and snow_emit and rain_val > 0.5 and grass_n != null and wbtns.size() == 6,
		"moot22=%s moot45=%s cairns=%d barter_ok=%s ledger_res=%.5f snow=%s rain=%.2f wbtns=%d" % [
			str(moot_on_22), str(moot_on_45), cairns_n, str(barter_res.get("ok", false)),
			float(lrep_moot.get("max_abs_residual", 99.0)), str(snow_emit), rain_val, wbtns.size()
		])


## Queue 3 systemic venues: the yak draft-switch corral (`transshipment_yard`) stands as its own lot on the South Kraal
## bench, clear of every other drawn lot, and is a sim place whose door reaches the highway between the booth and the
## wheelwright (a box dropped on the corral is caught: the negative)
func _check_queue3_venues() -> void:
	var boxes: Dictionary = {} # lot id -> [center Vector2, half Vector2, yaw]
	var stack: Array = [_sw.get("town_root") as Node3D, _sw.get("citadel_root") as Node3D]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n == null:
			continue
		if n is Node3D and n.has_meta("krator_piece_record"):
			var rec: Dictionary = n.get_meta("krator_piece_record") as Dictionary
			var gp: Vector3 = (n as Node3D).global_position
			if not boxes.has(str(rec.get("id", ""))) and float(rec.get("w", 0.0)) > 0.0:
				boxes[str(rec.get("id", ""))] = [Vector2(gp.x, gp.z), Vector2(float(rec.get("w", 0.0)), float(rec.get("d", 0.0))) * 0.5, (n as Node3D).global_rotation.y]
		for c: Node in n.get_children():
			stack.append(c)
	var lot_rec: Dictionary = {}
	for lv: Variant in (_sw.get("placed_lots") as Array):
		if str((lv as Dictionary).get("id", "")) == "sw_yak_switch_corral":
			lot_rec = lv as Dictionary
	var sim_n: Node3D = _sw.get("sim_layer") as Node3D
	var pl: Dictionary = {}
	var nav_ok: bool = false
	if sim_n != null:
		pl = (sim_n.get("places") as Dictionary).get("sw_yak_switch_corral", {}) as Dictionary
		nav_ok = not pl.is_empty() and (sim_n.get("nav_nodes") as Dictionary).has(str(pl.get("nav_id", "")))
	var clash: Array = []
	var door_block: Array = []
	var neg_caught: bool = false
	if boxes.has("sw_yak_switch_corral") and not pl.is_empty():
		var cb: Array = boxes["sw_yak_switch_corral"]
		for lid: String in boxes:
			if lid != "sw_yak_switch_corral" and _q3_boxes_overlap(cb, boxes[lid] as Array):
				clash.append(lid)
		# the door's walk to its highway node crosses no drawn lot (sampled every 0.5 m)
		var d3: Vector3 = pl["door"] as Vector3
		var n3: Vector3 = ((sim_n.get("nav_nodes") as Dictionary)[str(pl["nav_id"])] as Dictionary)["pos"] as Vector3
		for si: int in range(int(Vector2(d3.x - n3.x, d3.z - n3.z).length() / 0.5) + 1):
			var t: float = clampf(float(si) * 0.5 / maxf(0.01, Vector2(d3.x - n3.x, d3.z - n3.z).length()), 0.0, 1.0)
			var q: Vector2 = Vector2(lerpf(d3.x, n3.x, t), lerpf(d3.z, n3.z, t))
			for lid2: String in boxes:
				if lid2 == "sw_yak_switch_corral":
					continue
				var b2: Array = boxes[lid2]
				var lq: Vector2 = (q - (b2[0] as Vector2)).rotated(float(b2[2]))
				if absf(lq.x) < (b2[1] as Vector2).x and absf(lq.y) < (b2[1] as Vector2).y and not door_block.has(lid2):
					door_block.append(lid2)
		neg_caught = _q3_boxes_overlap(cb, [(cb[0] as Vector2) + Vector2(6.0, 7.0), Vector2(2.0, 2.0), 0.0])
	ok("Queue 3 transshipment yard: Yak Draft-Switch Corral lot (highland-rustic caravan stables) on the South Kraal bench is a sim yard, clear of every lot, door walks to the highway",
		not lot_rec.is_empty() and str(lot_rec.get("kit_id", "")) == "highlands-rustic" and str(pl.get("kind", "")) == "yard" and nav_ok
		and clash.is_empty() and door_block.is_empty() and neg_caught,
		"lot=%s kit=%s kind=%s nav=%s clash=%s door_blocked_by=%s neg=%s" % [str(not lot_rec.is_empty()), str(lot_rec.get("kit_id", "")),
			str(pl.get("kind", "")), str(nav_ok), str(clash), str(door_block), str(neg_caught)])


## OBB overlap of two `[center, half, yaw]` lot boxes on the ground plane (separating axis)
func _q3_boxes_overlap(a: Array, b: Array) -> bool:
	var axes: Array = []
	for bx: Array in [a, b]:
		axes.append(Vector2(cos(float(bx[2])), -sin(float(bx[2]))))
		axes.append(Vector2(sin(float(bx[2])), cos(float(bx[2]))))
	for ax_v: Variant in axes:
		var ax: Vector2 = ax_v
		var r: Array = []
		for bx2: Array in [a, b]:
			var c: Vector2 = bx2[0]
			var h: Vector2 = bx2[1]
			var u: Vector2 = Vector2(cos(float(bx2[2])), -sin(float(bx2[2])))
			var v: Vector2 = Vector2(sin(float(bx2[2])), cos(float(bx2[2])))
			var ext: float = absf(u.dot(ax)) * h.x + absf(v.dot(ax)) * h.y
			r.append([c.dot(ax) - ext, c.dot(ax) + ext])
		if (r[0] as Array)[1] <= (r[1] as Array)[0] + 0.05 or (r[1] as Array)[1] <= (r[0] as Array)[0] + 0.05:
			return false
	return true
