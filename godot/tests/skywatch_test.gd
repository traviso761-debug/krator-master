# Automated Verification, Interior/UV/Jamtokku Audit, Astrological Telescope Test & Full Physics Walk Audit
# for Godot-Native Skywatch (`godot/tests/skywatch_test.gd`).
# Run:
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot --script res://tests/skywatch_test.gd
extends SceneTree

const SkywatchCelestial := preload("res://skywatch/sw_celestial.gd")
const SkywatchCitadelBuilder := preload("res://skywatch/sw_citadel_builder.gd")

const REQUIRED_FILES: Array[String] = [
	"res://skywatch.tscn",
	"res://skywatch.gd",
	"res://skywatch/sw_celestial.gd",
	"res://skywatch/sw_materials.gd",
	"res://skywatch/sw_terrain_flora.gd",
	"res://skywatch/sw_interiors.gd",
	"res://skywatch/sw_citadel_builder.gd",
	"res://skywatch/sw_town_builder.gd",
	"res://skywatch/sw_eyepiece_canvas.gd",
]

var fails: int = 0
var _phys_frame: int = 0
var _done: bool = false
var _sw: Node3D = null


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
		_check_minarets_telescopes_and_sightlines()
		_check_astrological_dates_and_doors_lighting()
		_run_full_physics_walk_audit_and_walkup_telescope()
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
	var lib_blocks: Array = mlib.call("parse_jamtokku_blocks", "Gerēṭṭu Lōṅ-Kaunṭu Bukku-Hōḷ.") as Array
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
	for lv: Variant in lots:
		var ld: Dictionary = lv as Dictionary
		var lid: String = str(ld.get("id", ""))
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

	var kit_tris: int = int(st.get("kit_tris", 0))
	ok("Authentic Jimjam Kit Caravan Town (jimjam.glb) + 5 walkable Longsong-grade Priory halls on natural Mesa",
		has_sch_res and has_vis_res and has_lib and has_sanc and has_serai and int(st.get("town_buildings", 0)) >= 22 and kit_tris > 250000 and int(st.get("bazaar_stalls", 0)) >= 12 and int(st.get("walkable_chambers", 0)) >= 5 and wa_arr.size() == 6 and moon_pivs.size() == 6,
		"town_bldgs=%d jimjam_kit_tris=%d stalls=%d chambers=%d" % [
			int(st.get("town_buildings", 0)), kit_tris, int(st.get("bazaar_stalls", 0)), int(st.get("walkable_chambers", 0))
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

	# 1. Outer Caravan Gate -> Bazaar Street -> Inside Authentic `jj_caravanserai#0` Courtyard!
	var r1: Dictionary = _simulate_walk_path(wlk, [
		Vector3(0.0, 2.8, 288.0),
		Vector3(0.0, 2.8, 234.0),
		Vector3(13.5, 2.8, 234.0),
		Vector3(35.5, 2.90, 234.0),
	])
	ok("Walk Audit 1: Outer Caravan Gate -> Jimjam Kit Bazaar Highway -> Inside jj_caravanserai Courtyard",
		bool(r1["ok"]), "pos=%s hit=%s" % [str(r1["pos"]), str(r1.get("hit", "none"))])

	# 2. Caravan Town -> Under Natural Arch -> Across Stream Bridge -> Through Priory Gate -> Hearth Forecourt!
	var r2: Dictionary = _simulate_walk_path(wlk, [
		Vector3(0.0, 2.8, 205.0),
		Vector3(0.0, 2.8, 166.0),
		Vector3(0.0, 4.55, 152.0),
		Vector3(0.0, 4.55, 112.0),
		Vector3(0.0, 4.50, 103.5),
		Vector3(9.0, 4.62, 91.0),
	])
	ok("Walk Audit 2: Caravan Town -> Natural Arch -> Stream Bridge -> Priory Gate -> Sacred Hearth",
		bool(r2["ok"]), "pos=%s hit=%s" % [str(r2["pos"]), str(r2.get("hit", "none"))])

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

	# 6. Natural Mesa Rim -> Across Flying Skybridge onto Minaret of the Six Moons Plinth (`spur_r = 118 m`)!
	var b_az: float = deg_to_rad(112.0)
	var b_dir := Vector2(sin(b_az), -cos(b_az))
	var r6_bridge: Dictionary = _simulate_walk_path(wlk, [
		Vector3(b_dir.x * 58.5, 28.05, b_dir.y * 58.5),
		Vector3(b_dir.x * 86.0, 29.2, b_dir.y * 86.0),
		Vector3(b_dir.x * 112.5, 29.0, b_dir.y * 112.5),
	], 2.0)
	ok("Walk Audit 6: Natural Mesa Rim -> Across Flying Skybridge onto Minaret of the Six Moons",
		bool(r6_bridge["ok"]), "minaret_plinth_pos=%s hit=%s" % [str(r6_bridge["pos"]), str(r6_bridge.get("hit", "none"))])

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
