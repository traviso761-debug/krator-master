# Regression suite for Oidong-Highrift, Longsong Monastery, Wayside Shrine, Bridges,
# Aqueduct Underwater Discretion, Podium Grass Keep-Out & Crowd Obstacle/Stair Safety.
# Run:
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/oidong_longsong_test.gd
extends SceneTree

const KInteriorsLight := preload("res://krator/kinteriors_light.gd")

var fails: int = 0
var _frame: int = 0
var _W: KratorWorldWalk = null


func ok(name_s: String, pass_b: bool, detail_s: String = "") -> void:
	if not pass_b:
		fails += 1
	print(("PASS  " if pass_b else "FAIL  ") + name_s + ("  (" + detail_s + ")" if detail_s != "" else ""))


func _initialize() -> void:
	_W = KratorWorldWalk.make("res://data/world-oidong-highrift/index.json", true, false)
	KratorLook.apply_stream(KratorLook.tier("high"), _W.stream)
	root.add_child(_W)
	_W.start_at(-154000.2, -26337.9)


func _physics_process(_dt: float) -> bool:
	_frame += 1
	if _frame < 4:
		return false
	if _frame == 4:
		_run_checks()
		if _W != null:
			_W.free()
			_W = null
		print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _run_checks() -> void:
	var S: KratorWorldStream = _W.stream
	var pw: Node3D = S.places_open.get("sq80bzd7ep", null) as Node3D
	ok("Oidong Longsong place 'sq80bzd7ep' streams open cleanly at spawn", pw != null)

	# 1. Wayside Shrine + Prayer Wheel Axles + Interactive Blessing Sparks
	var shrine: Node3D = pw.get_node_or_null("OidongWaysideShrine") as Node3D if pw != null else null
	var wheels_ok: int = 0
	if shrine != null:
		for wi: int in range(3):
			var wn := shrine.find_child("PrayerWheel_%d" % wi, true, false)
			if wn != null:
				wheels_ok += 1
	var hitbox := shrine.find_child("PrayerWheelHitbox", true, false) if shrine != null else null
	var sparks := shrine.find_child("BlessingSparks", true, false) as GPUParticles3D if shrine != null else null
	var near_ws: Dictionary = S.find_wayside_shrine_near(Vector3(-153994.8, 2075.0, -26319.5), 6.0)
	var spun_ok: bool = false
	if not near_ws.is_empty():
		S.spin_wayside_shrine(near_ws)
		spun_ok = sparks != null and sparks.emitting
	ok("Oidong Wayside Shrine has 3 PrayerWheel nodes, axle spindles, hitbox, and interactive BlessingSparks",
		shrine != null and wheels_ok == 3 and hitbox != null and sparks != null and spun_ok,
		"wheels=%d hitbox=%s sparks_emitting=%s" % [wheels_ok, str(hitbox != null), str(spun_ok)])

	# 2. Mitered PBR BridgeDeck & BridgeMasonry + Deck Elevation Support
	var bdeck: MeshInstance3D = pw.get_node_or_null("Buckets/BridgeDeck") as MeshInstance3D if pw != null else null
	var bmason: MeshInstance3D = pw.get_node_or_null("Buckets/BridgeMasonry") as MeshInstance3D if pw != null else null
	ok("Mitered PBR BridgeDeck & BridgeMasonry built cleanly in sq80bzd7ep",
		bdeck != null and bdeck.mesh != null and bmason != null and bmason.mesh != null)

	# 3. Overhead Aqueduct Underwater Discretion (No false underwater at Longsong South Gate!)
	var wy_gate_road: float = S.water_height_at(-154122.3, -25752.8, 2062.7)
	var wy_gate_flume: float = S.water_height_at(-154122.3, -25752.8, 2067.6)
	var pool_reg: Vector3 = KratorSimCrowd._ls_reg(-11.0, -7.26, -176.0)
	var wy_pool: float = S.water_height_at(pool_reg.x, pool_reg.z, pool_reg.y - 0.3)
	var wy_vault_under_pool: float = S.water_height_at(pool_reg.x, pool_reg.z, 2015.0)
	ok("Elevated aqueduct leat & perched pools do NOT trigger underwater FX on dry roads or vaults below",
		is_nan(wy_gate_road) and is_finite(wy_gate_flume) and is_finite(wy_pool) and is_nan(wy_vault_under_pool),
		"gate_road_wy=%s flume_wy=%.2f pool_wy=%.2f vault_wy=%s" % [str(wy_gate_road), wy_gate_flume, wy_pool, str(wy_vault_under_pool)])

	# 4. OBB Building Podium Grass Keep-Out (6-float OBB hash entry + sq80bzd7ep buildings)
	var test_bhash := {}
	var obb_cx := 500.0
	var obb_cz := 500.0
	var obb_ry := 0.55
	var gx_t := int(floor(obb_cx / 64.0))
	var gz_t := int(floor(obb_cz / 64.0))
	test_bhash[gx_t * 100003 + gz_t] = PackedFloat32Array([obb_cx, obb_cz, cos(obb_ry), sin(obb_ry), 9.0, 6.0])
	var inside_obb_clear: bool = KratorWorldStream.is_clear_in_caches(obb_cx + 3.0, obb_cz + 2.0, 0.0, [], test_bhash, {})
	var outside_obb_clear: bool = KratorWorldStream.is_clear_in_caches(obb_cx + 18.0, obb_cz + 18.0, 0.0, [], test_bhash, {})
	ok("Rotated OBB building podium keep-out blocks grass inside podium and allows meadow outside",
		(not inside_obb_clear) and outside_obb_clear,
		"inside_clear=%s outside_clear=%s" % [str(inside_obb_clear), str(outside_obb_clear)])

	# 5. Longsong Chapterhouse Reflecting Pools & Curved Glyph Wall NPC Route Audit
	var oid_specs: Array[Dictionary] = KratorSimCrowd._build_oidong_specs()
	var pool_intrusions: int = 0
	var checked_segs: int = 0
	for sp_d: Dictionary in oid_specs:
		var scheds: Dictionary = sp_d.get("schedules", {})
		for sk in scheds:
			var wps: Array = scheds[sk]
			if wps.is_empty():
				continue
			var closed := not bool(sp_d.get("one_way", false))
			var n_wp := wps.size()
			var max_e := n_wp if (closed and n_wp >= 2) else maxi(0, n_wp - 1)
			for i in range(max_e):
				var p0: Vector3 = (wps[i] as Dictionary)["pos"]
				var p1: Vector3 = (wps[(i + 1) % n_wp] as Dictionary)["pos"]
				var dist := Vector2(p1.x - p0.x, p1.z - p0.z).length()
				var steps := maxi(1, int(ceil(dist / 0.5)))
				for s_i in range(steps + 1):
					var t := float(s_i) / float(steps)
					var raw_xz := Vector2(lerpf(p0.x, p1.x, t), lerpf(p0.z, p1.z, t))
					var safe_xz := KratorSimCrowd.deflect_longsong_obstacles(raw_xz.x, raw_xz.y)
					var lp := KratorSimCrowd._ls_local_xz(safe_xz.x, safe_xz.y)
					for pool_x: float in [-11.0, 11.0]:
						if Vector2(lp.x - pool_x, lp.y - (-176.0)).length() < 7.45:
							pool_intrusions += 1
				checked_segs += 1
	ok("Zero Longsong NPC route segments intrude into Chapterhouse reflecting pools ((±11, -176), r < 7.45 m)",
		checked_segs >= 40 and pool_intrusions == 0,
		"checked_segments=%d pool_intrusions=%d" % [checked_segs, pool_intrusions])

	# 6. Skywatch Grand Stair Mid-Air Diagonal Jump Audit
	var sw_specs: Array[Dictionary] = KratorSimCrowd._build_skywatch_specs()
	var stair_off_axis: PackedStringArray = PackedStringArray()
	for sw_d: Dictionary in sw_specs:
		var scheds2: Dictionary = sw_d.get("schedules", {})
		for sk2 in scheds2:
			var wps2: Array = scheds2[sk2]
			var n2 := wps2.size()
			if n2 < 2:
				continue
			for i2 in range(n2):
				var a2: Vector3 = (wps2[i2] as Dictionary)["pos"]
				var b2: Vector3 = (wps2[(i2 + 1) % n2] as Dictionary)["pos"]
				var mid_stair_a := (a2.z > 52.5 and a2.z < 81.5 and a2.y > 6.5 and a2.y < 26.5)
				var mid_stair_b := (b2.z > 52.5 and b2.z < 81.5 and b2.y > 6.5 and b2.y < 26.5)
				if mid_stair_a and absf(b2.x) > 6.5:
					stair_off_axis.append("%s:%s:%d" % [str(sw_d.get("id", "")), str(sk2), i2])
				elif mid_stair_b and absf(a2.x) > 6.5:
					stair_off_axis.append("%s:%s:%d" % [str(sw_d.get("id", "")), str(sk2), i2])
	ok("Zero Skywatch NPC routes cut diagonally off mid-stair into mid-air",
		stair_off_axis.is_empty(),
		"off_axis=%s" % str(stair_off_axis))

	# 7. walk.gd Script Load & Modular Crowd / Smart [E] API Check
	var walk_scr := load("res://walk.gd") as GDScript
	var walk_inst: Node = walk_scr.new() if (walk_scr != null and walk_scr.can_instantiate()) else null
	var walk_api_ok: bool = walk_inst != null and walk_inst.has_method("_pick_best_e_interaction") and walk_inst.has_method("_set_drag_mouse_capture") and ("enable_placeholder_crowd" in walk_inst)
	if walk_inst != null:
		walk_inst.free()
	ok("walk.gd compiles cleanly and exposes smart [E] discretion, mouse capture, and enable_placeholder_crowd",
		walk_api_ok)

	# 8. Ground Layer S4 Texture Array + Monastery Main Thoroughfare Paving Zone
	var s4_ok: bool = KratorGroundLayers.ensure_s4()
	var mon: Node3D = pw.get_node_or_null("Monastery") as Node3D if pw != null else null
	var mg_node: Node = mon.get_meta("ground") as Node if (mon != null and mon.has_meta("ground")) else null
	var mon_ter: MeshInstance3D = mg_node as MeshInstance3D if mg_node is MeshInstance3D else (mg_node.get_node_or_null("Terrain") as MeshInstance3D if mg_node != null else null)
	var mon_ter_mat: ShaderMaterial = mon_ter.material_override as ShaderMaterial if mon_ter != null else null
	if mon_ter_mat == null and mon_ter != null and mon_ter.mesh != null and mon_ter.mesh.get_surface_count() > 0:
		mon_ter_mat = mon_ter.mesh.surface_get_material(0) as ShaderMaterial
	var pave_zone_ok: bool = mon_ter_mat != null and bool(mon_ter_mat.get_shader_parameter("has_pave_zone"))
	ok("Ground layers S4 texture array loaded and Monastery/Terrain has_pave_zone active",
		s4_ok and pave_zone_ok,
		"s4=%s pave_zone=%s" % [str(s4_ok), str(pave_zone_ok)])

	# 9. Hall of Pillars (`base.k-1.pillars`) Subterranean Doorway Unobstructed Raycast
	var pillars_door_clear: bool = false
	var pillars_hit_name: String = "none"
	if mon != null:
		var dss: PhysicsDirectSpaceState3D = _W.get_world_3d().direct_space_state
		var p_out: Vector3 = mon.to_global(Vector3(0.0, 36.6, 8.5))
		var p_in: Vector3 = mon.to_global(Vector3(0.0, 36.6, 14.8))
		var q_pil := PhysicsRayQueryParameters3D.create(p_out, p_in)
		var hit_pil: Dictionary = dss.intersect_ray(q_pil)
		pillars_door_clear = hit_pil.is_empty()
		if not hit_pil.is_empty() and hit_pil.get("collider") != null:
			pillars_hit_name = str((hit_pil["collider"] as Object).get("name"))
	ok("Hall of Pillars (`base.k-1.pillars`) doorway at LS z=11.4 is 100% open & unobstructed by terrain",
		pillars_door_clear,
		"hit=%s" % pillars_hit_name)

	# 10. Zero Multi-Terrace Schedule Elevation Flights Across Oidong/Longsong Crowd
	var sched_y_jumps := PackedStringArray()
	for sp_m: Dictionary in oid_specs:
		var sc_m: Dictionary = sp_m.get("schedules", {})
		var keys_m: Array = sc_m.keys()
		for ki: int in range(keys_m.size()):
			var w_a: Array = sc_m[keys_m[ki]]
			var w_b: Array = sc_m[keys_m[(ki + 1) % keys_m.size()]]
			if not w_a.is_empty() and not w_b.is_empty():
				var ya: float = ((w_a[0] as Dictionary)["pos"] as Vector3).y
				var yb: float = ((w_b[0] as Dictionary)["pos"] as Vector3).y
				var snap_a: bool = bool((w_a[0] as Dictionary).get("snap_ground", false))
				var lim_y: float = 8.0 if snap_a else 3.5
				if absf(ya - yb) > lim_y:
					sched_y_jumps.append("%s:%s->%s(dy=%.1f)" % [str(sp_m.get("id", "")), str(keys_m[ki]), str(keys_m[(ki + 1) % keys_m.size()]), absf(ya - yb)])
	ok("Zero Oidong/Longsong NPC schedules jump across terraces at hour transitions",
		sched_y_jumps.is_empty(),
		"jumps=%s" % str(sched_y_jumps))

	# 11. Braided Lattice Tree Textured Foliage (`padcard` + `leaf.small`) & Trunk-Branch Graft
	var saucer_tex_ok: bool = false
	var umbrella_tex_ok: bool = false
	if mon != null:
		for ch_m: Node in mon.find_children("*", "MultiMeshInstance3D", true, false):
			var mmi_f := ch_m as MultiMeshInstance3D
			var km_f: Dictionary = mmi_f.get_meta("krator", {}) if mmi_f.has_meta("krator") else {}
			var fid_s: String = str(km_f.get("id", ""))
			var mat_f: ShaderMaterial = mmi_f.material_override as ShaderMaterial
			if mat_f == null and mmi_f.multimesh != null and mmi_f.multimesh.mesh != null and mmi_f.multimesh.mesh.get_surface_count() > 0:
				mat_f = mmi_f.multimesh.mesh.surface_get_material(0) as ShaderMaterial
			if mat_f != null:
				if fid_s == "oidong/saucer" and bool(mat_f.get_shader_parameter("has_tex")):
					saucer_tex_ok = true
				elif fid_s == "oidong/umbrella" and bool(mat_f.get_shader_parameter("has_tex")):
					umbrella_tex_ok = true
	ok("Braided lattice trees bind veined padcard & leaf.small botanical textures on saucer & umbrella foliage",
		saucer_tex_ok and umbrella_tex_ok,
		"saucer_tex=%s umbrella_tex=%s" % [str(saucer_tex_ok), str(umbrella_tex_ok)])

	# 12. KInteriorsLight: Candle Flame-Tip Height, Bath Pool Adjacent Specular Mask, Tea Stove Visibility & Window Valances
	var candle_tip_y: float = -999.0
	var bath_spec_ok: bool = true
	var tea_stove_vis_ok: bool = false
	var arrival_pennant_y: float = -999.0
	if mon != null and mon.has_meta("interiors_meta") and mon.has_meta("monastery"):
		var mo_a: Array = mon.get_meta("origin", [0.0, 0.0, 0.0]) as Array
		var org_m := Vector3(float(mo_a[0]), float(mo_a[1]), float(mo_a[2]))
		for ch_furn: Node in mon.find_children("*", "MultiMeshInstance3D", true, false):
			var mmi_tc := ch_furn as MultiMeshInstance3D
			var km_tc: Dictionary = mmi_tc.get_meta("krator", {}) if mmi_tc.has_meta("krator") else {}
			var kid_s: String = str(km_tc.get("id", ""))
			if kid_s.contains("xanadu_common_tea_copper") and mmi_tc.visibility_range_end == 0.0:
				tea_stove_vis_ok = true
			if kid_s.contains("xanadu_common_pennants") and mmi_tc.multimesh != null:
				var pm_b := mmi_tc.multimesh
				var p_stride := 12 + (4 if pm_b.use_colors else 0) + (4 if pm_b.use_custom_data else 0)
				var p_buf := pm_b.buffer
				for pi_i: int in pm_b.instance_count:
					var po := pi_i * p_stride
					if po + 11 < p_buf.size():
						var px_w := Vector3(p_buf[po + 3], p_buf[po + 7], p_buf[po + 11]) + org_m
						# the Hall of Arrival (wp.k0.arrival, x -10.6..10.6, z 21.8..29.2, floor 40): wherever the placer
						# hangs its pennants, they hang high (the furniture has left the old spot (-7.2, 28.5))
						if absf(px_w.x) < 10.6 and px_w.z > 21.5 and px_w.z < 29.5 and px_w.y > 40.0 and px_w.y < 45.0:
							arrival_pennant_y = maxf(arrival_pennant_y, px_w.y)
		var imeta: Dictionary = mon.get_meta("interiors_meta") as Dictionary
		var M_mon: Dictionary = mon.get_meta("monastery") as Dictionary
		var ldict_t: Dictionary = imeta.get("lights", {}) as Dictionary
		# the infirmary's low-table candles (amp <= 0.35, under the wall lamps at 41.5): every one's glow at its flame's tip,
		# not on the table top (40.44); the lowest is the test, wherever the placer stood the tables
		var low_tip := INF
		for lv_i: Variant in (ldict_t.get("lamps", []) as Array):
			var l_arr: Array = lv_i as Array
			if l_arr.size() >= 6 and str(l_arr[5]) == "wp.k0.oe.infirmary" and float(l_arr[3]) <= 0.35 and float(l_arr[1]) < 41.2:
				low_tip = minf(low_tip, float(l_arr[1]))
		if low_tip != INF:
			candle_tip_y = low_tip
		var bath_pool_lights: Array = KInteriorsLight.pick_pool(imeta, M_mon, Vector3(88.43, 41.69, 54.72), "wp.k0.oe.bath", 0.0, 64, 2)
		var checked_adj_spec: int = 0
		for bl_v: Variant in bath_pool_lights:
			var bl_d: Dictionary = bl_v as Dictionary
			if bl_d.has("specular") and float(bl_d["specular"]) <= 0.001:
				checked_adj_spec += 1
			if not bool(bl_d.get("in_eye_room", true)) and float(bl_d.get("specular", 1.0)) > 0.001:
				bath_spec_ok = false
		if checked_adj_spec == 0:
			bath_spec_ok = false
	ok("Longsong interiors: low-table candle glow at the flame tip (40.76..41.0 m vs 40.44 m table), bath pool adjacent lights specular=0, tea stove unculled, window pennants >=42.95 m",
		candle_tip_y >= 40.76 and candle_tip_y <= 41.0 and bath_spec_ok and tea_stove_vis_ok and arrival_pennant_y >= 42.95,
		"candle_tip_y=%.3f bath_spec=%s tea_stove=%s arrival_pennant_y=%.2f" % [candle_tip_y, str(bath_spec_ok), str(tea_stove_vis_ok), arrival_pennant_y])

	# 10. Verify Phil in Longsong (`ls_phil_gate`) uses `idle_11` in schedule & embedded `phil.glb`
	var ls_phil_clip: String = ""
	for sp_p: Dictionary in oid_specs:
		if str(sp_p.get("id", "")) == "ls_phil_gate":
			var d_wps: Array = (sp_p.get("schedules", {}) as Dictionary).get("day", []) as Array
			if not d_wps.is_empty():
				ls_phil_clip = str((d_wps[0] as Dictionary).get("clip", ""))
	var phil_fig := KratorSimCrowd.HeroGlbFigure.make_from_glb("res://data/characters/heroes/phil.glb")
	var phil_resolved: String = KratorSimCrowd._resolve_anim(phil_fig, ls_phil_clip)
	var phil_has_anim: bool = phil_fig.player != null and phil_fig.player.has_animation("idle_11")
	phil_fig.free()
	ok("Longsong Phil (`ls_phil_gate`) specifies and resolves embedded `idle_11` clip on `phil.glb`",
		ls_phil_clip == "idle_11" and phil_resolved == "idle_11" and phil_has_anim,
		"wp_clip='%s' resolved='%s' has_idle_11=%s" % [ls_phil_clip, phil_resolved, str(phil_has_anim)])
