extends SceneTree
## Headless Physics, Architecture, KTIDE, Diving-Bell, 260 Hz Tsunami Haul-Out & 91-Day Ledger Gate
## for Godot-Native Deep-Ward (`res://deep_ward.tscn`, `px [148, 492]`):
##   & "C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot -s res://tests/deep_ward_test.gd

const KratorLore := preload("res://krator/lore.gd")

var scene: Node3D = null
var frame_idx: int = 0
var passes: int = 0
var fails: int = 0

var _walk_phase: int = 0
var _walk_steps: int = 0
var _walk_min_y: float = INF
var _walk_waypoints: Array[Vector2] = [
	Vector2(-72.0, 0.0), # S1 Quay threshold onto hinged sawn-nephrite gangway
	Vector2(-50.0, 0.0), # Landing on D1 Ward #0 (`89g` `arkChainedWard`) port deck
	Vector2(-38.0, 0.0), # Crossing D1 Ward #0 central foredeck boulevard beside Moon-Pool
	Vector2(-26.0, 0.0), # Crossing D1 Ward #0 starboard deck onto Ward-to-Moot gangway
	Vector2(10.0, -7.0), # Arriving on Central Syzygy Lithophone & Chain-Moot Raft!
]
var _wp_i: int = 0


func ok(label: String, cond: bool, detail: String = "") -> void:
	if cond:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var packed: PackedScene = load("res://deep_ward.tscn") as PackedScene
	ok("(a1) res://deep_ward.tscn loads cleanly", packed != null)
	if packed == null:
		quit(1)
		return
	scene = packed.instantiate() as Node3D
	root.add_child(scene)


func _physics_process(dt: float) -> bool:
	frame_idx += 1
	if frame_idx == 4:
		_run_static_and_sim_checks()
		_start_kinematic_walk_test()
		return false

	if frame_idx > 4 and _walk_phase == 1:
		_step_kinematic_walk(dt)
		return false

	if _walk_phase == 2:
		_run_diving_bell_and_tsunami_drill_checks()
		print("deep_ward_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true

	if frame_idx > 2400:
		ok("kinematic walk finished before timeout", false, "timed out at wp %d, pos=%s" % [_wp_i, str((scene.get("walker") as CharacterBody3D).global_position)])
		print("deep_ward_test: %d passed, %d failed" % [passes, fails])
		quit(1)
		return true

	return false


func _audit_untextured_and_labels(node: Node, untextured_out: Array[String], label3d_out: Array[String]) -> void:
	if not (node is Node3D) or not (node as Node3D).visible:
		if not (node is WorldEnvironment or node is CanvasLayer or node == scene):
			return
	if node is Label3D:
		label3d_out.append(str(node.get_path()))
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if mi.name != "UnderwaterFx" and mi.mesh != null:
			var n_surf: int = mi.mesh.get_surface_count()
			for si: int in range(n_surf):
				var mat: Material = mi.material_override
				if mat == null:
					mat = mi.get_surface_override_material(si)
				if mat == null:
					mat = mi.mesh.surface_get_material(si)
				if mat == null:
					untextured_out.append("%s[surf %d]: null material" % [str(mi.get_path()), si])
				elif mat is StandardMaterial3D:
					var sm: StandardMaterial3D = mat as StandardMaterial3D
					if sm.albedo_texture == null:
						untextured_out.append("%s[surf %d]: StandardMaterial3D missing albedo_texture" % [str(mi.get_path()), si])
				elif mat is ShaderMaterial:
					var sh_m: ShaderMaterial = mat as ShaderMaterial
					if sh_m.shader == null:
						untextured_out.append("%s[surf %d]: ShaderMaterial null shader" % [str(mi.get_path()), si])
					else:
						var has_alb_v: Variant = sh_m.get_shader_parameter("has_albedo")
						if has_alb_v is bool and not bool(has_alb_v):
							untextured_out.append("%s[surf %d]: ShaderMaterial has_albedo=false" % [str(mi.get_path()), si])
	for ch: Node in node.get_children():
		_audit_untextured_and_labels(ch, untextured_out, label3d_out)


func _run_static_and_sim_checks() -> void:
	var st: Dictionary = scene.get("stats") as Dictionary
	var sim_ref: RefCounted = scene.get("sim") as RefCounted
	var zones_ref: RefCounted = scene.get("zones") as RefCounted
	var life_ref: RefCounted = scene.get("life") as RefCounted

	# (a) Clean instantiation, 0 untextured meshes, 0 English Label3Ds, KCharFigure & Clickporpoise pods, Gallery/Home/Lore
	var untextured: Array[String] = []
	var labels3d: Array[String] = []
	_audit_untextured_and_labels(scene, untextured, labels3d)
	ok("(a2) 0 untextured visible MeshInstance3D surfaces in scene", untextured.is_empty(), ", ".join(untextured.slice(0, 5)))
	ok("(a3) 0 in-world English Label3D signs (uses canonical token/tally plaques)", labels3d.is_empty(), ", ".join(labels3d))

	var box_vis: int = int(st.get("box_npcs_vis", 99))
	var kchar_cnt: int = int(st.get("kchar_citizens", 0))
	var porp_cnt: int = int(st.get("clickporpoises", 0))
	ok("(a4) embodied KCharFigure citizens & sacred clickporpoise pods spawned (0 box NPCs)",
		box_vis == 0 and kchar_cnt >= 10 and porp_cnt >= 6,
		"kchar=%d, porpoises=%d, box_npcs=%d" % [kchar_cnt, porp_cnt, box_vis])

	var all_passive: bool = true
	for p_rec: Dictionary in (life_ref.get("porpoises") as Array):
		if int(p_rec.get("aggression", 1)) != 0:
			all_passive = false
	ok("(a5) all sacred clickporpoise pods have aggression == 0", all_passive)

	# Topography & Bathymetry checks (`+125.4 m` Western Shield, `-4.6 m` Lee Roadstead, `-85 m` SE Trench, Brucite & Frost-Coral)
	var h_crown: float = float(scene.call("height_at", -285.0, -35.0))
	var h_lee: float = float(scene.call("height_at", 12.0, -8.0))
	var h_trench: float = float(scene.call("height_at", 190.0, 20.0))
	ok("(a6) fault-contact bathymetry & +125.4 m skerry crown match canonical spec",
		absf(h_crown - 125.4) < 1.5 and h_lee <= -3.5 and h_lee >= -5.5 and h_trench <= -80.0,
		"crown=%.2fm, lee=%.2fm, trench=%.2fm" % [h_crown, h_lee, h_trench])
	ok("(a7) Lost-City pH 11.4 brucitestack chimneys & glowing frost-coral ledges built in trench",
		int(st.get("brucite_chimneys", 0)) >= 12 and int(st.get("frost_coral_ledges", 0)) >= 16,
		"chimneys=%d, frost_coral=%d" % [int(st.get("brucite_chimneys", 0)), int(st.get("frost_coral_ledges", 0))])
	ok("(a8) all 7 pelagic/shore zones populated (6x 89g wards, 2x 89o cisterns, 5x 89d smelters, 6x 89e tenders, 3x 89m bell-scows, 4x 89n hydro-skiffs)",
		int(st.get("d1_wards", 0)) == 6 and int(st.get("d1_cisterns", 0)) == 2
		and int(st.get("d2_smelters", 0)) == 5 and int(st.get("d3_tenders", 0)) == 6
		and int(st.get("d3_bell_scows", 0)) == 3 and int(st.get("d3_hydro_skiffs", 0)) == 4)

	# Gallery, Home & Lore checks
	var nav_e: Dictionary = KratorGalleryNav.find_entry("native:deep-ward")
	var lore_tip: String = KratorLore.tip_for_name("Deep-Ward (qDīp-cWād) — Pelagic Ark-Ward Anchorage")
	ok("(a9) registered in gallery_nav.gd, home.json & lore.gd",
		not nav_e.is_empty() and bool(nav_e.get("ready", false)) and lore_tip != "",
		str(nav_e.get("scene", "")))

	# (b) Zero Land Cottages Law
	var cottages: int = int(scene.call("habitable_shore_cottages"))
	ok("(b) habitable_shore_cottages == 0 (strict pelagic habitation law)", cottages == 0, "cottages=%d" % cottages)

	# (c) Zero Deep Careenings across 91-Day Cycle (`can_careen_deep == false`)
	var deep_car: int = int(sim_ref.get("deep_careenings_at_deep_ward"))
	var arco_car: int = int(sim_ref.get("arco_deep_careenings"))
	var shallow_scr: int = int(sim_ref.get("shallow_scrapes_at_deep_ward"))
	ok("(c) deep_careenings == 0 at Deep-Ward across 91 days (deep hulls careen at Arcoforte=%d; S1 shallow scrapes=%d)" % [arco_car, shallow_scr],
		deep_car == 0 and bool(sim_ref.get("CAN_CAREEN_DEEP")) == false and arco_car > 0)

	# (d) KTIDE Diurnal Range at `[148, 492]` is `~1.88 m` (`1.75..2.05 m`)
	var ktide_range: float = float(sim_ref.call("mean_diurnal_range_m"))
	var tide_site: Variant = sim_ref.get("tide_site")
	ok("(d) KTIDE diurnal range at [148, 492] is ~1.881 m within [1.75, 2.05] m",
		tide_site != null and ktide_range >= 1.75 and ktide_range <= 2.05,
		"mean_range=%.4f m" % ktide_range)

	# (h) 91-Day Coupled Double-Entry Ledger Residual `< 1e-5`
	var residual: float = float(sim_ref.get("ledger_residual"))
	var pak_prod: float = float((sim_ref.get("total_produced") as Dictionary).get("paktong", 0.0))
	var fw_prod: float = float((sim_ref.get("total_produced") as Dictionary).get("freshwater", 0.0))
	ok("(h) 91-day coupled 5-fleet & paktong/freshwater sim ledger closes with abs(ledger_residual) < 1e-5",
		absf(residual) < 1e-5 and pak_prod > 50.0 and fw_prod > 1000.0,
		"residual=%.8f, paktong=%.1ft, freshwater=%.1ft" % [residual, pak_prod, fw_prod])

	# Verify Zonesref non-null
	ok("zones controller active", zones_ref != null)


func _start_kinematic_walk_test() -> void:
	# Freeze clock at mean tide (`hour = 10.2, day = 8.0`) during kinematic walk across S1 -> Gangway -> D1!
	scene.set("clock_rate", 0.0)
	scene.set("walk_mode", true)
	scene.call("place_walker_on_surface", -82.0, 0.0, 3.30)
	_walk_min_y = INF
	_wp_i = 0
	_walk_steps = 0
	_walk_phase = 1


func _step_kinematic_walk(dt: float) -> void:
	_walk_steps += 1
	var w: CharacterBody3D = scene.get("walker") as CharacterBody3D
	# Let walker settle on S1 Cyclopean Quay floor for first 6 physics frames
	if _walk_steps <= 6:
		w.velocity = Vector3(0.0, -3.0, 0.0)
		w.move_and_slide()
		return

	var pos: Vector3 = w.global_position
	if pos.y < _walk_min_y:
		_walk_min_y = pos.y

	var tide_y: float = float(scene.get("current_tide_y"))
	if pos.y < tide_y + 0.60:
		ok("(e) real CharacterBody3D walks S1 quay -> nephrite gangway -> D1 89g Ward-Ring deck without falling into water",
			false, "fell to y=%.2f (tide=%.2f) at (%.1f, %.1f)" % [pos.y, tide_y, pos.x, pos.z])
		_walk_phase = 2
		return

	var target_xz: Vector2 = _walk_waypoints[_wp_i]
	var to_t: Vector2 = target_xz - Vector2(pos.x, pos.z)
	if to_t.length() < 0.85:
		_wp_i += 1
		if _wp_i >= _walk_waypoints.size():
			ok("(e) real CharacterBody3D (move_and_slide) walked S1 quay -> nephrite gangway -> D1 89g Ward #0 -> Chain-Moot Raft cleanly",
				_walk_min_y > tide_y + 1.10 and w.is_on_floor(),
				"end=(%.1f, %.2f, %.1f), min_y=%.2fm, tide=%.2fm" % [pos.x, pos.y, pos.z, _walk_min_y, tide_y])
			_walk_phase = 2
			return
		target_xz = _walk_waypoints[_wp_i]
		to_t = target_xz - Vector2(pos.x, pos.z)

	var dir2: Vector2 = to_t.normalized()
	# Drive walker directly via `scene`'s `yaw` + simulated forward velocity (`move_and_slide()`)!
	var spd: float = 6.2
	var vy: float = -0.6 if w.is_on_floor() else maxf(w.velocity.y - 7.4 * dt, -20.0)
	var step_h: Vector3 = Vector3(dir2.x * spd * dt, 0.0, dir2.y * spd * dt)
	if w.is_on_floor():
		var kc: KinematicCollision3D = w.move_and_collide(step_h, true)
		if kc != null and kc.get_normal().y < 0.58:
			var up_xf: Transform3D = w.global_transform.translated(Vector3(0.0, 0.60, 0.0))
			if not w.test_move(up_xf, step_h):
				w.global_position.y += 0.38
	w.velocity = Vector3(dir2.x * spd, vy, dir2.y * spd)
	w.move_and_slide()


func _run_diving_bell_and_tsunami_drill_checks() -> void:
	# (f) Diving Bell descends cleanly from D3 `arkBellScow #0` deck down to `-52.0 m` beside Lost-City brucite vents!
	var zones_ref: RefCounted = scene.get("zones") as RefCounted
	zones_ref.set("bell_descending", true)
	for _step_b: int in range(70):
		zones_ref.call("update_tide_and_haul", float(scene.get("current_tide_y")), 0.0, 0.10)
	var bell_pos: Vector3 = zones_ref.call("get_diving_bell_world_pos") as Vector3
	var walker_bell_pos: Vector3 = scene.call("descend_diving_bell_to", -52.0) as Vector3
	var vents: Array = (scene.get("terrain") as RefCounted).get("vent_positions") as Array
	var nearest_vent_d: float = INF
	for vp_v: Variant in vents:
		var vp: Vector3 = vp_v as Vector3
		var d_v: float = Vector2(vp.x - bell_pos.x, vp.z - bell_pos.z).length()
		if d_v < nearest_vent_d:
			nearest_vent_d = d_v
	ok("(f) open-bottom paktong & rock-crystal diving bell descends cleanly to -52.0 m beside brucite vents",
		absf(bell_pos.y - (-52.0)) < 0.25 and absf(walker_bell_pos.y - (-52.0)) < 0.25 and nearest_vent_d < 16.0,
		"bell_y=%.2fm, nearest_vent_xz=%.1fm" % [bell_pos.y, nearest_vent_d])

	# (g) Interactive 260 Hz Ghost-Tsunami Trench Haul-Out Drill:
	#     1) Early at `t = 35 s`, sacred `clickporpoise` pods have already dived into the `-85 m` trench (`y <= -45 m`)!
	#     2) Within `< 240 s` (`t = 195 s`), coupled `D1` `89g` fleet warps over `depth <= -50.0 m`!
	scene.call("reset_tsunami_drill")
	scene.call("trigger_tsunami_drill")
	var early_res: Dictionary = scene.call("advance_tsunami_drill", 35.0) as Dictionary
	var early_porp_y: float = float(early_res["min_porpoise_y"])
	var early_haul_u: float = float(early_res["haul_u"])

	var final_res: Dictionary = scene.call("advance_tsunami_drill", 160.0) as Dictionary # Total = 195.0 s (< 240 s!)
	var final_sim_s: float = float(final_res["sim_seconds"])
	var final_depth: float = float(final_res["seafloor_depth_m"])
	var final_center: Vector3 = final_res["fleet_center"] as Vector3

	ok("(g1) on 260 Hz tsunami alarm, clickporpoise pods dive into -85 m trench first (at 35 s, before fleet finishes warping)",
		early_porp_y <= -45.0 and early_haul_u < 0.30,
		"porpoise_min_y=%.1fm, haul_u=%.2f at 35s" % [early_porp_y, early_haul_u])
	ok("(g2) tsunami haul-out drill warps coupled 89g fleet over depth <= -50 m in < 240 s simulated",
		final_sim_s < 240.0 and final_depth <= -50.0,
		"sim_t=%.1fs, fleet_xz=(%.1f, %.1f), seafloor=%.1fm" % [final_sim_s, final_center.x, final_center.z, final_depth])
