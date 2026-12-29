extends "res://xanadu/xa_scene_base.gd"
## Cascade Arcology — Iron Republic Hydropowered Gorge Arcology (`res://cascade_arcology.tscn`).
## Mounts `kits/cascade/` (`bevel_m = 0.085`, `packFormat: 2` `oct8` + `mipVariance` `tex/`):
##   - Carved Cascade River basalt gorge with Upper Headrace Reservoir (`y = 32.3 m`), Elevated Headrace Aqueduct,
##   - Roaring 32.6 m Multi-Drop Waterfall Cataracts (`water_fall.gdshader` + soft radial mist particles) & Tailrace Canals (`water_still.gdshader`),
##   - Live spinning 3D overshot waterwheels (`_process` angular velocity) driving reciprocating foundry trip-hammers, cams, bevel gears & line-shafts,
##   - Moored river cargo barges, sluice locks & `[V]` / `[7/8/9]` live state switcher (`republican`, `intact`, `ruined`),
##   - Volumetric walkable bridge, quay, aqueduct, terrace & L1/L2 foundry gallery colliders (`0` trimesh!).

const KBuild := preload("res://krator/kbuild.gd")
const HeroCommon := preload("res://krator/hero_arcology_common.gd")

const AV_DIR := "res://data/arcologies/cascade/"
const AV_SITE_GLB := AV_DIR + "cascade_site.glb"
const AV_REP_GLB := AV_DIR + "cascade_republican.glb"
const AV_INT_GLB := AV_DIR + "cascade_intact.glb"
const AV_RUI_GLB := AV_DIR + "cascade_ruined.glb"
const AV_KIN_GLB := AV_DIR + "cascade_kinetic.glb"
const AV_JSON := AV_DIR + "cascade_site.json"
const BEVEL_M := 0.085
const TAILRACE_Y := -0.80
const HEADRACE_Y := 32.15

var site_meta: Dictionary = {}
var site_holder: Node3D = null
var state_holders: Dictionary = {}   # "republican" | "intact" | "ruined" -> Node3D
var kinetic_root: Node3D = null
var cataract_root: Node3D = null
var gorge_dam_root: Node3D = null

var current_state := "republican"
var waterwheels: Array[Node3D] = []
var wheel_rates: Array[float] = []
var line_shafts: Array = []          # [{"node": Node3D, "axis": String, "rate": float}]
var trip_hammers: Array = []         # [{"node": Node3D, "rate": float, "phase": float, "sgn": float}]
var _kin_time := 0.0

var pois: Array = []
var _night_targets: Array = []
var _last_glow_hour := -99.0

var _src_gn := 0
var _src_cell := 8.0
var _src_half := 640.0
var _src_h := PackedFloat32Array()


func _sample_exported_ground(x: float, z: float) -> float:
	if _src_gn < 2 or _src_h.size() != _src_gn * _src_gn:
		return 0.0
	var fx := (x + _src_half) / _src_cell
	var fz := (z + _src_half) / _src_cell
	var i := clampi(int(floor(fx)), 0, _src_gn - 2)
	var j := clampi(int(floor(fz)), 0, _src_gn - 2)
	var tx := clampf(fx - float(i), 0.0, 1.0)
	var tz := clampf(fz - float(j), 0.0, 1.0)
	var a0 := _src_h[j * _src_gn + i]
	var b0 := _src_h[j * _src_gn + i + 1]
	var c0 := _src_h[(j + 1) * _src_gn + i]
	var d0 := _src_h[(j + 1) * _src_gn + i + 1]
	return (a0 + (b0 - a0) * tx) * (1.0 - tz) + (c0 + (d0 - c0) * tx) * tz


func _av_ground_h(x: float, z: float) -> float:
	# 1. Upper Southern Basalt Gorge & Headrace Reservoir (`z > 472 m`: water at 32.3 m flanked by 68 m basalt gorge cliffs!)
	if z > 466.0:
		var t_up := smoothstep(466.0, 492.0, z)
		var res_bed := 25.5
		var gorge_wall := 25.5 + smoothstep(82.0, 185.0, absf(x)) * (44.0 + 10.0 * sin(x * 0.014 + z * 0.011))
		var base_s := _sample_exported_ground(x, minf(z, 632.0))
		return lerpf(base_s, maxf(res_bed, gorge_wall), t_up)

	# 2. Central Turbine Plunge Basin (`|x| <= 19, z in [-28..20]`)
	if absf(x) <= 19.0 and z >= -28.0 and z <= 20.0:
		return -4.6
	# 3. South Tailrace River Gorge (`|x| <= 11, z in [18..466]`)
	if absf(x) <= 11.5 and z >= 18.0 and z <= 466.0:
		return -3.8
	# 4. East & West Tailrace Canals (`|z| <= 10.5, |x| in [18..150]`)
	if absf(z) <= 10.5 and absf(x) >= 18.0 and absf(x) <= 150.0:
		return -3.6
	# 5. Twin Circular Garden Ring Canals (`cx = ±265, cz = 0, r in [107..127]`)
	for sx: float in [-1.0, 1.0]:
		var dr := Vector2(x - sx * 265.0, z).length()
		if dr >= 107.0 and dr <= 127.0:
			return -3.5

	var h := _sample_exported_ground(x, z)
	# Frame the outer valley (`|x| > 430` or `z < -310`) with carved Cascade basalt gorge rims
	var rim_x := smoothstep(435.0, 660.0, absf(x))
	var rim_n := smoothstep(-305.0, -560.0, z)
	var gorge_rim := maxf(rim_x, rim_n) * (38.0 + 12.0 * sin(x * 0.012) * cos(z * 0.013))
	return h + gorge_rim


func _ready() -> void:
	_parse_base_cli()
	var doc: Variant = KData.read_json(AV_JSON)
	if doc is Dictionary:
		site_meta = doc as Dictionary
		if site_meta.get("groundGrid") is Dictionary:
			var gg: Dictionary = site_meta["groundGrid"]
			_src_gn = int(gg.get("n", 0))
			_src_cell = float(gg.get("cell", 8.0))
			_src_half = float(gg.get("half", 640.0))
			var arr_h: Array = gg.get("h", []) as Array
			_src_h.resize(arr_h.size())
			for i in range(arr_h.size()):
				_src_h[i] = float(arr_h[i])

	_setup_sky_and_roots(Vector2(490.0, 910.0), 1.06, 10.35, 1300.0)
	HeroCommon.enforce_zero_night_glow(sky)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 22000.0

	build_heightfield_terrain(193, 8.0, Callable(self, "_av_ground_h"), "riftrim", TAILRACE_Y, {
		"verdure": 0.48,
		"desert_variety": 0.16,
		"slope_soft": 2.6,
		"ground_tint": Vector3(0.46, 0.50, 0.44),
	})

	_mount_cascade_states_and_kinetics()
	_build_gorge_dam_and_foundry_bridge()
	_build_reservoir_cataracts_and_tailraces()
	_build_volumetric_colliders()
	_plant_garden_trees()

	set_arcology_state("republican")
	_night_targets = HeroCommon.collect_night_glow_targets(world_root, Color(1.0, 0.72, 0.34))
	_sync_time_of_day()

	pois = [
		{"label": "1 · Iron Republic Hydropowered Gorge Arcology", "eye": Vector3(235.0, 118.0, 345.0), "target": Vector3(0.0, 56.0, 10.0)},
		{"label": "2 · Walk Central Cataract & Overshot Waterwheels", "walk": true, "walk_pos": Vector3(0.0, 6.45, -14.0), "yaw_deg": 180.0},
		{"label": "3 · Walk Trip-Hammer Foundry & Line-Shafts", "walk": true, "walk_pos": Vector3(-8.0, 6.45, -26.0), "yaw_deg": 65.0},
		{"label": "4 · Headrace Reservoir Dam & Elevated Aqueduct", "eye": Vector3(92.0, 68.0, 535.0), "target": Vector3(0.0, 32.0, 290.0)},
		{"label": "5 · Walk Tailrace Barge Quay & Sluice Lock", "walk": true, "walk_pos": Vector3(116.0, 0.55, 16.5), "yaw_deg": 0.0},
		{"label": "6 · Pyramidal Crown & East Garden Ring Canal", "eye": Vector3(365.0, 168.0, 165.0), "target": Vector3(45.0, 96.0, 0.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, -14.0), 180.0)   # (degrees: PI faced it into the wall)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(0.0, -14.0, 6.45)


func _mount_cascade_states_and_kinetics() -> void:
	site_holder = Node3D.new()
	site_holder.name = "CascadeSiteWorks"
	var site_m := KratorGltf.build(AV_SITE_GLB, BEVEL_M)
	site_m.name = "SiteModel"
	site_holder.add_child(site_m)
	town_root.add_child(site_holder)

	var state_files := {
		"republican": AV_REP_GLB,
		"intact": AV_INT_GLB,
		"ruined": AV_RUI_GLB,
	}
	for st_name: String in ["republican", "intact", "ruined"]:
		var gp: String = state_files[st_name]
		var holder := Node3D.new()
		holder.name = "CascadeState_" + st_name
		if FileAccess.file_exists(gp):
			var built := KratorGltf.build(gp, BEVEL_M)
			built.name = "Model"
			holder.add_child(built)
		town_root.add_child(holder)
		state_holders[st_name] = holder

	# Mount and rig all 23 kinetic machinery assemblies onto true axle pivot Node3Ds!
	kinetic_root = Node3D.new()
	kinetic_root.name = "CascadeKineticMachinery"
	town_root.add_child(kinetic_root)

	if not FileAccess.file_exists(AV_KIN_GLB):
		return
	var kin_loaded := KratorGltf.build(AV_KIN_GLB, BEVEL_M)
	kin_loaded.name = "_KineticRaw"

	var specs_by_id := {}
	var pivots_by_id := {}
	for ks_v: Variant in (site_meta.get("kinetic", []) as Array):
		var ks: Dictionary = ks_v
		var kid := str(ks.get("id", ""))
		if kid == "":
			continue
		specs_by_id[kid] = ks
		var pv_arr: Array = ks.get("pivot", [0.0, 0.0, 0.0])
		var yaw_node := Node3D.new()
		yaw_node.name = "Yaw_" + kid.replace(".", "_")
		yaw_node.position = Vector3(float(pv_arr[0]), float(pv_arr[1]), float(pv_arr[2]))
		yaw_node.rotation.y = float(ks.get("yaw", 0.0))
		kinetic_root.add_child(yaw_node)

		var spin_pivot := Node3D.new()
		spin_pivot.name = "Pivot_" + kid.replace(".", "_")
		yaw_node.add_child(spin_pivot)
		pivots_by_id[kid] = spin_pivot

		var kind := str(ks.get("kind", "spin_x"))
		var rate := float(ks.get("rate", 1.2))
		if kind == "waterwheel" or kid.contains("wheel"):
			waterwheels.append(spin_pivot)
			wheel_rates.append(rate if absf(rate) > 0.05 else -1.1)
		elif kind == "trip_hammer" or kid.ends_with(".helve"):
			trip_hammers.append({
				"node": spin_pivot,
				"rate": absf(rate) if absf(rate) > 0.1 else 1.9,
				"phase": float(ks.get("phase", 0.0)),
				"sgn": float(ks.get("sgn", 1.0)),
			})
		else:
			var ax := str(ks.get("axis", "x"))
			if kid.contains(".gears"):
				ax = "y"
			elif kid.contains("line.w") or kid.contains("line.e") or kid.ends_with(".cam"):
				ax = "z"
			line_shafts.append({
				"node": spin_pivot,
				"axis": ax,
				"rate": rate,
			})

	# Move every mesh from `kin_loaded` onto its matching `spin_pivot`
	var meshes_to_move: Array = []
	var st: Array[Node] = [kin_loaded]
	while not st.is_empty():
		var n: Node = st.pop_back()
		if n is MeshInstance3D or n is MultiMeshInstance3D:
			var kid_found := _find_kinetic_tag(n, specs_by_id)
			if kid_found != "" and pivots_by_id.has(kid_found):
				meshes_to_move.append([n, pivots_by_id[kid_found]])
		for c in n.get_children():
			st.append(c)

	for pair_v: Variant in meshes_to_move:
		var pair: Array = pair_v
		var mn: Node3D = pair[0]
		var target_pivot: Node3D = pair[1]
		var xf_local := mn.transform
		mn.owner = null
		if mn.get_parent() != null:
			mn.get_parent().remove_child(mn)
		mn.transform = xf_local
		target_pivot.add_child(mn)

	kin_loaded.free()


func _find_kinetic_tag(n: Node, specs_by_id: Dictionary) -> String:
	var cur: Node = n
	while cur != null:
		if cur.has_meta("extras") and cur.get_meta("extras") is Dictionary:
			var ex: Dictionary = cur.get_meta("extras")
			if ex.has("av_kinetic"):
				return str(ex["av_kinetic"])
		for kid_v: Variant in specs_by_id.keys():
			var kid := str(kid_v)
			if cur.name == kid or cur.name.contains(kid):
				return kid
		cur = cur.get_parent()
	return ""


func set_arcology_state(st_name: String) -> void:
	if not state_holders.has(st_name):
		return
	current_state = st_name
	for k: Variant in state_holders.keys():
		var ks := str(k)
		var h: Node3D = state_holders[ks]
		if h != null:
			h.visible = (ks == st_name)
	var is_rep := (st_name == "republican")
	if kinetic_root != null:
		kinetic_root.visible = is_rep
	if site_holder != null:
		site_holder.visible = (st_name != "ruined")
	if cataract_root != null:
		cataract_root.visible = is_rep


func cycle_arcology_state() -> void:
	var order: Array[String] = ["republican", "intact", "ruined"]
	var idx := order.find(current_state)
	set_arcology_state(order[(idx + 1) % order.size()])


func _build_gorge_dam_and_foundry_bridge() -> void:
	# Beveled Upper Headrace Reservoir Dam (`z = 476 m, y = 0..33.4 m`) & L1 Foundry Viewing Footbridge (`z = -14 m, y = 6.0 m`)
	var raw_pal := XaPbrMaterials.get_palette()
	var mats := {}
	for k: Variant in raw_pal.keys():
		if raw_pal[k] is Material:
			mats[str(k)] = KratorKmat.beveled(raw_pal[k] as Material, BEVEL_M)

	var B := KBuild.new()
	# 1. Upper Headrace Gorge Retaining Dam feeding the Elevated Aqueduct at z = 476 m
	B.box_bevel("ashlar_plinth", Vector3(-56.0, 16.8, 476.0), Vector3(92.0, 33.6, 12.0), 0.14, 0.0, true)
	B.box_bevel("ashlar_plinth", Vector3(56.0, 16.8, 476.0), Vector3(92.0, 33.6, 12.0), 0.14, 0.0, true)
	B.box_bevel("ashlar_plinth", Vector3(0.0, 13.8, 476.0), Vector3(22.0, 27.6, 12.0), 0.14, 0.0, true)
	for bi in range(6):
		var bx := -85.0 + float(bi) * 34.0
		if absf(bx) < 14.0:
			continue
		B.box_bevel("slate_wall", Vector3(bx, 15.5, 469.0), Vector3(4.2, 31.0, 5.5), 0.12, 0.0, true)

	# 2. L1 Foundry Cataract Viewing Gallery Bridge (`z = -14 m, y = 6.0 m`) overlooking the 4 overshot wheels & plunge pool!
	B.box_bevel("slate_wall", Vector3(0.0, 5.82, -14.0), Vector3(42.0, 0.42, 8.5), 0.08, 0.0, true)
	B.box_bevel("bronze_trim", Vector3(0.0, 6.58, -9.85), Vector3(38.0, 1.05, 0.28), 0.05, 0.0, false)
	B.box_bevel("bronze_trim", Vector3(0.0, 6.58, -18.15), Vector3(38.0, 1.05, 0.28), 0.05, 0.0, false)

	gorge_dam_root = B.commit(town_root, mats, "CascadeDamAndFoundryBridge", true, BEVEL_M)


func _build_reservoir_cataracts_and_tailraces() -> void:
	# 1. Upper Southern Headrace Reservoir (`z = 476..760, y = 32.3 m`) + Elevated Aqueduct Channel (`z = 18..476, y = 32.15 m`) + Central Surge Basin (`y = 31.8 m`)
	add_water_plane("UpperHeadraceReservoir", Vector3(0.0, 32.3, 618.0), Vector2(180.0, 284.0), Vector3(0.016, 0.062, 0.078), 0.048)
	add_water_plane("HeadraceAqueductChannel", Vector3(0.0, HEADRACE_Y, 247.0), Vector2(7.6, 458.0), Vector3(0.018, 0.068, 0.086), 0.042)
	add_water_plane("HeadraceSurgeBasin", Vector3(0.0, 31.8, 22.0), Vector2(34.0, 13.0), Vector3(0.020, 0.072, 0.090), 0.042)

	# 2. Central Turbine Plunge Pool & Tailrace River Canals (`y = -0.80 m`, `water_still.gdshader`)
	add_water_plane("CentralCataractPlungePool", Vector3(0.0, TAILRACE_Y, -3.5), Vector2(36.0, 44.0), Vector3(0.016, 0.058, 0.076), 0.052)
	add_water_plane("SouthTailraceCanal", Vector3(0.0, TAILRACE_Y, 242.0), Vector2(18.0, 448.0), Vector3(0.015, 0.055, 0.072), 0.05)
	add_water_plane("EastTailraceCanal", Vector3(84.0, TAILRACE_Y, 0.0), Vector2(132.0, 17.0), Vector3(0.015, 0.055, 0.072), 0.05)
	add_water_plane("WestTailraceCanal", Vector3(-84.0, TAILRACE_Y, 0.0), Vector2(132.0, 17.0), Vector3(0.015, 0.055, 0.072), 0.05)

	# Twin Circular Garden Ring Canals (`cx = ±265, cz = 0, r_in = 109, r_out = 125, y = -0.80 m`)
	for side_i in range(2):
		var cx := 265.0 if side_i == 0 else -265.0
		var nm := "EastGardenRingCanal" if side_i == 0 else "WestGardenRingCanal"
		var out_ring: Array = []
		var in_ring: Array = []
		for k in range(48):
			var a := TAU * float(k) / 48.0
			out_ring.append([cx + cos(a) * 125.0, sin(a) * 125.0])
			in_ring.append([cx + cos(a) * 109.0, sin(a) * 109.0])
		HeroCommon.build_moat_ring_water(water_root, nm, out_ring, in_ring, TAILRACE_Y, Vector3(0.016, 0.058, 0.074), 0.05)

	# 3. Roaring 32.6 m Multi-Drop Waterfall Cataracts (`water_fall.gdshader`) + Overshot Wheel Secondary Drops + Soft Mist Particles!
	cataract_root = Node3D.new()
	cataract_root.name = "CascadeCataractCurtains"
	water_root.add_child(cataract_root)

	var cats: Array = site_meta.get("cataracts", []) as Array
	if cats.is_empty():
		cats = [
			{"id": "av.hydro.fall.main", "lip": [[-4.8, 16.2, 31.8], [4.8, 16.2, 31.8]], "dir": [0.0, -1.0], "drop": 32.6, "speed": 2.6},
			{"id": "av.hydro.fall.west", "lip": [[-15.0, 15.6, 31.7], [-11.8, 15.6, 31.7]], "dir": [0.0, -1.0], "drop": 32.5, "speed": 2.1},
			{"id": "av.hydro.fall.east", "lip": [[11.8, 15.6, 31.7], [15.0, 15.6, 31.7]], "dir": [0.0, -1.0], "drop": 32.5, "speed": 2.1},
		]
	for ci in range(cats.size()):
		var cd: Dictionary = cats[ci]
		var lip: Array = cd["lip"]
		var la: Array = lip[0]
		var lb: Array = lip[1]
		var d_arr: Array = cd.get("dir", [0.0, -1.0])
		# Note: `lip` in `cascade` records is `[x, z, y]`!
		var p_a := Vector3(float(la[0]), float(la[2]), float(la[1]))
		var p_b := Vector3(float(lb[0]), float(lb[2]), float(lb[1]))
		HeroCommon.build_waterfall_curtain(
			cataract_root,
			"Cataract_" + str(cd.get("id", ci)).replace(".", "_"),
			p_a, p_b,
			Vector2(float(d_arr[0]), float(d_arr[1])),
			float(cd.get("drop", 32.6)),
			float(cd.get("speed", 2.4)),
			1.45
		)

	# Multi-drop lower wheel spill sheets (`y = 15.2 -> -0.8 m` off the upper overshot wheels onto the lower overshot wheels!)
	for sx: float in [-1.0, 1.0]:
		HeroCommon.build_waterfall_curtain(
			cataract_root,
			"WheelSecondDrop_" + ("W" if sx < 0.0 else "E"),
			Vector3(sx * 15.0, 15.2, 8.2), Vector3(sx * 11.8, 15.2, 8.2),
			Vector2(0.0, -1.0), 16.0, 1.85, 1.35
		)

	HeroCommon.make_soft_mist_particles(cataract_root, "MainPlungeMist", Vector3(0.0, 1.2, 4.0), Vector3(14.0, 3.2, 8.0), 54)
	HeroCommon.make_soft_mist_particles(cataract_root, "UpperWheelSprayMist", Vector3(0.0, 16.5, 9.5), Vector3(16.0, 4.0, 4.5), 36)


func _build_volumetric_colliders() -> void:
	# 1. Tailrace Barge Quays (`y = 0.25 m`) & Canal Footbridges
	add_box_collider(Vector3(105.0, -0.35, 15.5), Vector3(96.0, 1.2, 12.0))
	add_box_collider(Vector3(-105.0, -0.35, -15.5), Vector3(96.0, 1.2, 12.0))
	add_box_collider(Vector3(16.0, -0.35, 250.0), Vector3(12.0, 1.2, 160.0))
	add_box_collider(Vector3(0.0, 0.2, 96.0), Vector3(28.0, 0.9, 10.0))
	add_box_collider(Vector3(82.0, 0.2, 0.0), Vector3(10.0, 0.9, 26.0))
	add_box_collider(Vector3(-82.0, 0.2, 0.0), Vector3(10.0, 0.9, 26.0))

	# 2. L1 Central Industrial Foundry Floor (`y = 6.0 m`, U-shaped around plunge pit `[-19..19, -9..20]` + Viewing Footbridge `z = -14 m`!)
	add_box_collider(Vector3(0.0, 5.6, -28.0), Vector3(92.0, 0.8, 36.0))
	add_box_collider(Vector3(-34.0, 5.6, 8.0), Vector3(28.0, 0.8, 42.0))
	add_box_collider(Vector3(34.0, 5.6, 8.0), Vector3(28.0, 0.8, 42.0))
	add_box_collider(Vector3(0.0, 5.6, -14.0), Vector3(42.0, 0.8, 8.5))
	# Walkable ramp from North Quay (`y = 0.0, z = -74`) up into L1 Foundry Hall (`y = 6.0, z = -46`)
	if HeroCommon.add_ramp_collider(static_body, Vector3(0.0, 0.0, -74.0), Vector3(0.0, 6.0, -46.0), 16.0, -0.5):
		stats["box_colliders"] += 1

	# 3. L2 Line-Shaft Machine Galleries (`y = 16.2 m`) + Twin Foundry Stairs (`y = 6.0 -> 16.2 m`)
	add_box_collider(Vector3(-32.0, 15.8, -10.0), Vector3(22.0, 0.8, 56.0))
	add_box_collider(Vector3(32.0, 15.8, -10.0), Vector3(22.0, 0.8, 56.0))
	add_box_collider(Vector3(0.0, 15.8, -32.0), Vector3(64.0, 0.8, 16.0))
	for sx: float in [-1.0, 1.0]:
		if HeroCommon.add_ramp_collider(static_body, Vector3(sx * 28.0, 6.0, -34.0), Vector3(sx * 28.0, 16.2, -14.0), 5.0, 5.2):
			stats["box_colliders"] += 1

	# 4. Elevated Headrace Aqueduct Towpaths (`y = 32.4 m`) & Dam Crest Walk (`z = 476 m, y = 33.6 m`)
	add_box_collider(Vector3(-6.4, 32.0, 248.0), Vector3(4.4, 0.8, 456.0))
	add_box_collider(Vector3(6.4, 32.0, 248.0), Vector3(4.4, 0.8, 456.0))
	add_box_collider(Vector3(0.0, 33.2, 476.0), Vector3(204.0, 0.8, 12.0))

	# 5. Upper Terraces (`L4 y = 52.2 m`, `L11 Roof Court y = 172.8 m`)
	add_box_collider(Vector3(0.0, 51.8, -58.0), Vector3(84.0, 0.8, 24.0))
	add_box_collider(Vector3(0.0, 172.4, 0.0), Vector3(54.0, 0.8, 54.0))


func _plant_garden_trees() -> void:
	var t_pts: Array = []
	var src: Array = site_meta.get("trees", []) as Array
	for i in range(src.size()):
		var tr: Dictionary = src[i]
		t_pts.append({
			"pos": Vector3(float(tr["x"]), float(tr["y"]), float(tr["z"])),
			"scale": clampf(float(tr.get("scale", 0.85)) * 1.25, 0.75, 1.55),
			"ry": float(i) * 1.93,
		})
	build_simple_trees(t_pts)


func _step_kinetics(dt: float) -> void:
	if current_state != "republican":
		return
	_kin_time += dt
	for wi in range(waterwheels.size()):
		var wh := waterwheels[wi]
		if wh != null:
			wh.rotation.x += wheel_rates[wi] * dt
	for ls_v: Variant in line_shafts:
		var ls: Dictionary = ls_v
		var nd := ls["node"] as Node3D
		if nd == null:
			continue
		var ax := str(ls["axis"])
		var r := float(ls["rate"])
		if ax == "y":
			nd.rotation.y += r * dt
		elif ax == "z":
			nd.rotation.z += r * dt
		else:
			nd.rotation.x += r * dt
	for th_v: Variant in trip_hammers:
		var th: Dictionary = th_v
		var hn := th["node"] as Node3D
		if hn == null:
			continue
		# Cam-lifted forge helve: steady 78% cam lift to 0.34 rad, sharp 22% gravity hammer strike to 0.0 rad!
		var cyc := fposmod(_kin_time * float(th["rate"]) * 0.45 + float(th["phase"]) / TAU, 1.0)
		var lift := smoothstep(0.0, 0.78, cyc) if cyc < 0.78 else (1.0 - smoothstep(0.78, 0.94, cyc))
		hn.rotation.z = float(th["sgn"]) * (0.34 * lift)


func _sync_time_of_day() -> void:
	if sky == null:
		return
	var h := float(sky.hour)
	if absf(h - _last_glow_hour) > 0.01:
		_last_glow_hour = h
		HeroCommon.update_night_glow(_night_targets, h, sky)


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey:
		var kev := ev as InputEventKey
		if kev.pressed and not kev.echo:
			if kev.keycode == KEY_V:
				cycle_arcology_state()
				return
			if kev.keycode == KEY_7:
				set_arcology_state("republican")
				return
			if kev.keycode == KEY_8:
				set_arcology_state("intact")
				return
			if kev.keycode == KEY_9:
				set_arcology_state("ruined")
				return
	if HeroCommon.handle_hero_keys(self, ev, pois):
		_sync_time_of_day()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_step_kinetics(dt)
	_sync_time_of_day()
	var st_label := current_state.to_upper()
	var extra := "Cascade Gorge Arcology (State: %s · [V] or [7/8/9] Switch State · bevel 8.5 cm)\n32.6 m Cataracts · %d Overshot Waterwheels · Trip-Hammers & Line-Shafts · [1..6] Views · [T]/[ / ] Time" % [
		st_label, waterwheels.size()
	]
	_tick_shots_and_cam(dt, "CASCADE ARCOLOGY · Hydropowered Gorge Megastructure", extra)
