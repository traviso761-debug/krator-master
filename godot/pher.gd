extends "res://xanadu/xa_scene_base.gd"
## Phēr (`res://pher.tscn`, `spher0north1`, seat of Province P7 Nōrth-Shor, pop. ~6,000).
## Standalone Godot-native host running `XaPherTown` (`res://xanadu/xa_pher_town.gd`) on Phēr's
## drawn open-world terrain cutout (`res://data/pher/town-ground.{json,bin}`), complete with:
##   - Lower Main Square (North-Shore Fair Ground, Daily Bazaar, Cacao Houses, Oil-Licence Dynamo,
##     Three Harbour Quays, Ghat, Dugout Beach, Strand Bridge, Tithe Granaries & Caravanserai);
##   - Upper Main Square (Provincial Citadel of the Governor of North-Shor, Ceremonial Palace Gate,
##     Temple of the Decree, Walled Rill Garden, Guard Barracks, & Thalaba Road Bridge);
##   - Lamp-Lit Climbing Avenue (`117` Oil-Licence electric streetlamps), `795` painted Atitlán &
##     slope-sunk/terraced Xanadu houses, Swīṭ Siṭrīm stream ribbon, harbour fleet, `XsLakeFlora`,
##     and `KratorSimCrowd` walkers.

const XaPherTown := preload("res://xanadu/xa_pher_town.gd")
const XsLakeFlora := preload("res://xsphere/xs_lake_flora.gd")

const LAKE_LVL := -520.0

var pher_town: RefCounted = null
var flora: Node3D = null


func _ready() -> void:
	_parse_base_cli()
	_setup_sky_and_roots(Vector2(843.0, 1489.0), 1.68, 10.2, 340.0)
	_setup_player_and_camera()

	pher_town = XaPherTown.new()
	if not pher_town.load_data():
		push_error("pher: failed to load res://data/pher/town-{laid.json,ground.json,ground.bin}")
		return

	# Exact 4 m heightfield matching town-ground.bin (-1200..+1200 m)
	build_heightfield_terrain(601, 4.0, Callable(pher_town, "height_at"), "xanadu", LAKE_LVL, {
		"verdure": 0.78,
		"desert_variety": 0.10,
		"slope_soft": 3.6,
		"ground_tint": Vector3(0.84, 0.94, 0.78),
		"wet_color": Vector3(0.08, 0.22, 0.06),
		"wet_mix": 0.65,
	})

	add_water_plane("LakeErehwon", Vector3(0.0, LAKE_LVL, 7400.0), Vector2(18000.0, 16000.0))
	_build_swit_sitrim_stream()

	XaPherTown.warm_materials()
	var st: Dictionary = pher_town.build(town_root, null, Callable(self, "height_at"))
	XaPherTown.add_lamp_lights(town_root, pher_town.laid, Callable(self, "height_at"), 32)
	for k: String in st.keys():
		stats[k] = st[k]

	_build_watercraft()
	_build_flora()
	_build_crowd()

	var pois := [
		{"label": "Lower Main Square — North-Shore Fair (walk)", "walk": true, "walk_pos": Vector3(-8.0, height_at(-8.0, -120.0) + 0.5, -120.0), "yaw_deg": 0.0},
		{"label": "Upper Main Square — Citadel & Temple (walk)", "walk": true, "walk_pos": Vector3(-436.0, height_at(-436.0, -448.0) + 0.5, -448.0), "yaw_deg": 0.0},
		{"label": "Harbour Quays & Launches (walk)", "walk": true, "walk_pos": Vector3(12.0, height_at(12.0, -24.0) + 0.5, -24.0), "yaw_deg": 180.0},
		{"label": "Strand Bridge over Swit Sitrim (walk)", "walk": true, "walk_pos": Vector3(-232.0, height_at(-232.0, -82.0) + 0.5, -82.0), "yaw_deg": 90.0},
		{"label": "Caravanserai & Tithe Granaries (walk)", "walk": true, "walk_pos": Vector3(-10.0, height_at(-10.0, -342.0) + 0.5, -342.0), "yaw_deg": 0.0},
		{"label": "Harbour Aerial Overview", "eye": Vector3(135.0, -285.0, 390.0), "target": Vector3(-165.0, -455.0, -295.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(-8.0, -118.0), 0.0)


func _build_swit_sitrim_stream() -> void:
	var rpts: Array = pher_town.laid.get("river_pts", [])
	if rpts.size() < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v_acc := 0.0
	for i in range(1, rpts.size()):
		var a2: Array = rpts[i - 1]
		var b2: Array = rpts[i]
		var pa := Vector2(float(a2[0]), float(a2[1]))
		var pb := Vector2(float(b2[0]), float(b2[1]))
		var dir := pb - pa
		var seg_l := dir.length()
		if seg_l < 0.2:
			continue
		var nrm := Vector2(-dir.y, dir.x) / seg_l
		var sub := maxi(1, int(ceil(seg_l / 6.0)))
		for k in range(sub):
			var t0 := float(k) / float(sub)
			var t1 := float(k + 1) / float(sub)
			var q0 := pa.lerp(pb, t0)
			var q1 := pa.lerp(pb, t1)
			var g0 := height_at(q0.x, q0.y)
			var g1 := height_at(q1.x, q1.y)
			if g0 <= LAKE_LVL + 0.02 and g1 <= LAKE_LVL + 0.02:
				continue
			var hw0 := lerpf(3.6, 7.2, clampf((q0.y + 1100.0) / 1100.0, 0.0, 1.0))
			var hw1 := lerpf(3.6, 7.2, clampf((q1.y + 1100.0) / 1100.0, 0.0, 1.0))
			var y0 := g0 + 0.18 if g0 > LAKE_LVL else LAKE_LVL - 0.15
			var y1 := g1 + 0.18 if g1 > LAKE_LVL else LAKE_LVL - 0.15
			var l0 := Vector3(q0.x - nrm.x * hw0, y0, q0.y - nrm.y * hw0)
			var r0 := Vector3(q0.x + nrm.x * hw0, y0, q0.y + nrm.y * hw0)
			var l1 := Vector3(q1.x - nrm.x * hw1, y1, q1.y - nrm.y * hw1)
			var r1 := Vector3(q1.x + nrm.x * hw1, y1, q1.y + nrm.y * hw1)
			var dv := (seg_l / float(sub)) / 8.0
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, v_acc)); st.add_vertex(l0)
			st.set_uv(Vector2(1.0, v_acc)); st.add_vertex(r0)
			st.set_uv(Vector2(1.0, v_acc + dv)); st.add_vertex(r1)
			st.set_uv(Vector2(0.0, v_acc)); st.add_vertex(l0)
			st.set_uv(Vector2(1.0, v_acc + dv)); st.add_vertex(r1)
			st.set_uv(Vector2(0.0, v_acc + dv)); st.add_vertex(l1)
			v_acc += dv
	st.generate_tangents()
	var fmat := ShaderMaterial.new()
	fmat.shader = FLOW_SHADER
	fmat.set_shader_parameter("colour", Vector3(0.045, 0.125, 0.165))
	fmat.set_shader_parameter("foam_colour", Vector3(0.76, 0.84, 0.88))
	fmat.set_shader_parameter("flow_speed", 1.35)
	var mi := MeshInstance3D.new()
	mi.name = "SwitSitrimStream"
	mi.mesh = st.commit()
	mi.material_override = fmat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	water_root.add_child(mi)


func _build_watercraft() -> void:
	var bdict: Dictionary = pher_town.laid.get("boats", {})
	var routes: Array = bdict.get("routes", [])
	var total := 0
	for r_v: Variant in routes:
		var r: Dictionary = r_v
		var wps: Array = []
		for p_v: Variant in (r.get("waypoints", []) as Array):
			var p: Array = p_v
			wps.append(Vector3(float(p[0]), LAKE_LVL, float(p[1])))
		if wps.size() < 2:
			continue
		var sp := KratorWatercraftSplineScript.new()
		sp.name = str(r.get("id", "HarbourVessels"))
		water_root.add_child(sp)
		var vessels: Array = r.get("vessels", [])
		sp.setup({
			"closed": bool(r.get("closed", true)),
			"water_y": LAKE_LVL,
			"waypoints": wps,
			"vessels": vessels,
		})
		total += vessels.size()
	stats["watercraft_count"] = total


func _build_flora() -> void:
	if OS.get_cmdline_user_args().has("--no-flora"):
		return
	flora = XsLakeFlora.new()
	flora.name = "PherFlora"
	world_root.add_child(flora)
	var g: RefCounted = XsLakeFlora.LakeGround.new()
	g.set("host", self)
	g.set("level", LAKE_LVL)
	if bool(flora.call("setup", self, g, cam)):
		flora.call("settle")
		flora.call("set_town", pher_town.laid)
		flora.call("settle")


func _build_crowd() -> void:
	var clip_chk := "res://data/characters/mpfb_female/clip-packs/bowl.glb"
	if not FileAccess.file_exists(clip_chk) or FileAccess.get_file_as_bytes(clip_chk).size() < 256:
		return
	var ways: Array = pher_town.laid.get("ways", [])
	if ways.is_empty():
		return
	var items: Array = []
	for i in range(18):
		var wy: Dictionary = ways[(i * 5) % ways.size()]
		var pts: Array = wy.get("pts", [])
		if pts.size() < 2:
			continue
		var i0 := (i * 3) % maxi(1, pts.size() - 1)
		var i1 := mini(pts.size() - 1, i0 + 6)
		var p0: Array = pts[i0]
		var p1: Array = pts[i1]
		var x0 := float(p0[0]); var z0 := float(p0[1])
		var x1 := float(p1[0]); var z1 := float(p1[1])
		items.append({
			"tier": ["town", "lake_boatman", "guild", "rich"][i % 4],
			"home": Vector3(x0, height_at(x0, z0), z0),
			"work": Vector3(x1, height_at(x1, z1), z1),
		})
	spawn_xanadu_crowd(items, "PH")


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)
	step_crowd_safe(dt)


func _process(dt: float) -> void:
	if flora != null and _batch_wait > 0 and _batch_wait < 40:
		if int(flora.get("_task")) != -1 or not bool(flora.get("ready_once")):
			_batch_wait = 40
	var cen: Dictionary = pher_town.laid.get("census", {}) if pher_town != null else {}
	var extra := "Pher · Seat of Province P7 North-Shor (-520..+140 m)\nHouses: %d (%d citizens) · Civic/Work: %d · Lamps: %d" % [
		int(cen.get("houses", 0)), int(cen.get("people", 0)),
		int(cen.get("civic_landmarks", 0)) + int(cen.get("works", 0)),
		int(cen.get("lamps", 0)),
	]
	_tick_shots_and_cam(dt, "PHER · North-Shore Fair & Citadel", extra)
