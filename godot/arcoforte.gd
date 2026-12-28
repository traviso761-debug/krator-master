extends "res://xanadu/xa_scene_base.gd"
## Arcoforte — 300 m Coastal Sea-Cliff Soleri Arcology (`res://arcoforte.tscn`).
## Mounts `kits/arcoforte/` (`arcoforte.glb` with `bevel_m = 0.085` + `arcoforte_interiors.glb` across all 12 furnished zones,
## `packFormat: 2` `oct8` + `mipVariance` `tex/`):
##   - Seated into the sculpted coastal basalt sea cliff (`ARCOFORTE.groundAt`) over a live ocean plane (`water_still.gdshader`),
##   - Boat-lift harbour basin & NW marina with moored vessels, Central Park waterways & cliff sluice waterfall,
##   - Sky-Crown heliport (`y = 274..300 m`), Domed Rotunda, Neocliff Bastions & Linear City spine,
##   - ALL 12 furnished interior zones accessible with `[X]` cutaway / zone-focus camera & visibility toggle (`[Z]`/`[C]` cycle),
##   - Volumetric walkable deck colliders (`0` trimesh!) & zero-night-glow sky (`[T]`/`[`/`]`/`[N]`).

const KBuild := preload("res://krator/kbuild.gd")
const HeroCommon := preload("res://krator/hero_arcology_common.gd")

const AF_GLB := "res://data/arcologies/arcoforte/arcoforte.glb"
const AF_INT_GLB := "res://data/arcologies/arcoforte/arcoforte_interiors.glb"
const AF_JSON := "res://data/arcologies/arcoforte/arcoforte_site.json"
const BEVEL_M := 0.085
const SEA_LEVEL := 0.0

var site_meta: Dictionary = {}
var exterior_holder: Node3D = null
var interior_holder: Node3D = null
var heliport_beacon_root: Node3D = null

var zones_meta: Array = []
var zone_meshes: Dictionary = {}          # zone_id -> Array[GeometryInstance3D]
var exterior_cuttable: Array[GeometryInstance3D] = []
var cutaway_active := false
var active_zone_idx := 0
var show_all_zones := false

var pois: Array = []
var _night_targets: Array = []
var _last_glow_hour := -99.0

var _src_gn := 0
var _src_cell := 8.0
var _src_half := 640.0
var _src_h := PackedFloat32Array()


func _sample_exported_ground(x: float, z: float) -> float:
	if _src_gn < 2 or _src_h.size() != _src_gn * _src_gn:
		return -8.0 if z < -180.0 else 84.0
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


func _af_ground_h(x: float, z: float) -> float:
	# Carve Boat-Lift Harbour Basin (`[-76..76, -338..-246]`) & NW Marina (`[-296..-204, -258..-162]`) cleanly below sea level
	if x >= -76.0 and x <= 76.0 and z >= -342.0 and z <= -244.0:
		return -4.8
	if x >= -298.0 and x <= -202.0 and z >= -260.0 and z <= -162.0:
		return -3.8
	if z < -340.0:
		var t_sea := clampf((-340.0 - z) / 220.0, 0.0, 1.0)
		return lerpf(minf(_sample_exported_ground(x, -340.0), -3.5), -14.0, smoothstep(0.0, 1.0, t_sea))
	var h := _sample_exported_ground(x, z)
	# Ensure open northern headland waters (`z < -265` outside rock headlands) sit below sea level
	if z < -275.0 and absf(x) < 360.0:
		h = minf(h, -3.2)
	return h


func _ready() -> void:
	_parse_base_cli()
	var doc: Variant = KData.read_json(AF_JSON)
	if doc is Dictionary:
		site_meta = doc as Dictionary
		zones_meta = site_meta.get("zones", []) as Array
		if site_meta.get("groundGrid") is Dictionary:
			var gg: Dictionary = site_meta["groundGrid"]
			_src_gn = int(gg.get("n", 0))
			_src_cell = float(gg.get("cell", 8.0))
			_src_half = float(gg.get("half", 640.0))
			var arr_h: Array = gg.get("h", []) as Array
			_src_h.resize(arr_h.size())
			for i in range(arr_h.size()):
				_src_h[i] = float(arr_h[i])

	_setup_sky_and_roots(Vector2(540.0, 820.0), 1.02, 10.25, 1300.0)
	HeroCommon.enforce_zero_night_glow(sky)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 22000.0

	build_heightfield_terrain(193, 8.0, Callable(self, "_af_ground_h"), "riftrim", SEA_LEVEL, {
		"verdure": 0.44,
		"desert_variety": 0.18,
		"slope_soft": 2.4,
		"ground_tint": Vector3(0.54, 0.56, 0.52),
	})

	_mount_arcoforte()
	_build_ocean_and_park_waters()
	_build_heliport_and_harbour_beacons()
	_build_volumetric_colliders()

	_night_targets = HeroCommon.collect_night_glow_targets(world_root, Color(1.0, 0.78, 0.44))
	_sync_time_of_day()

	pois = [
		{"label": "1 · 300 m Sea-Cliff Soleri Megastructure", "eye": Vector3(-285.0, 175.0, -565.0), "target": Vector3(0.0, 128.0, -145.0)},
		{"label": "2 · Walk Boat-Lift Harbour Quay & Vessels", "walk": true, "walk_pos": Vector3(0.0, 5.95, -234.0), "yaw_deg": 180.0},
		{"label": "3 · Walk Sky-Crown Heliport & Observatory", "walk": true, "walk_pos": Vector3(161.35, 274.45, -186.32), "yaw_deg": 115.0},
		{"label": "4 · Central Park Amphitheatre & Domed Rotunda", "eye": Vector3(92.0, 136.0, 148.0), "target": Vector3(-16.0, 96.0, -88.0)},
		{"label": "5 · Walk Linear City Plateau Spine", "walk": true, "walk_pos": Vector3(-16.0, 84.45, 285.0), "yaw_deg": 0.0},
		{"label": "6 · Promenade Belvedere & Bastion Terraces", "eye": Vector3(310.0, 198.0, 215.0), "target": Vector3(40.0, 118.0, 10.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, -234.0), 180.0)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(0.0, -234.0, 5.95)
		# opened from the menus: its first view, the whole cliff (the walker's place faces a blank wall under it). F walks
		if _cli_yaw == INF and _batch_jobs.is_empty():
			walk_mode = false
			_look_from(pois[0]["eye"], pois[0]["target"])


func _mount_arcoforte() -> void:
	exterior_holder = Node3D.new()
	exterior_holder.name = "ArcoforteExterior"
	var ext_model := KratorGltf.build(AF_GLB, BEVEL_M)
	ext_model.name = "ExteriorModel"
	exterior_holder.add_child(ext_model)
	town_root.add_child(exterior_holder)

	# Index exterior shell/roof meshes above y = 55 m so cutaway mode can optionally hide upper roofs over focused interior zones
	var st_ext: Array[Node] = [ext_model]
	while not st_ext.is_empty():
		var n: Node = st_ext.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			var p_nm: String = str(mi.get_parent().name) if mi.get_parent() != null else ""
			var nm_low: String = (str(mi.name) + " " + p_nm).to_lower()
			if nm_low.contains("roof") or nm_low.contains("dome") or nm_low.contains("crown") or nm_low.contains("belv"):
				exterior_cuttable.append(mi)
		for c in n.get_children():
			st_ext.append(c)

	interior_holder = Node3D.new()
	interior_holder.name = "ArcoforteInteriors"
	if FileAccess.file_exists(AF_INT_GLB):
		var int_model := KratorGltf.build(AF_INT_GLB, 0.0)
		int_model.name = "InteriorsModel"
		interior_holder.add_child(int_model)
		_index_interior_zones(int_model)
	interiors_root.add_child(interior_holder)
	_apply_cutaway_visibility()


func _index_interior_zones(root: Node) -> void:
	zone_meshes.clear()
	for zm_v: Variant in zones_meta:
		var zm: Dictionary = zm_v
		zone_meshes[str(zm.get("id", ""))] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is GeometryInstance3D:
			var zid := _find_af_zone_tag(n)
			if zid != "":
				if not zone_meshes.has(zid):
					zone_meshes[zid] = []
				(zone_meshes[zid] as Array).append(n)
		for c in n.get_children():
			stack.append(c)


func _find_af_zone_tag(n: Node) -> String:
	var cur: Node = n
	while cur != null:
		if cur.has_meta("extras") and cur.get_meta("extras") is Dictionary:
			var ex: Dictionary = cur.get_meta("extras")
			if ex.has("af_zone"):
				return str(ex["af_zone"])
		var nm: String = str(cur.name)
		if nm.begins_with("af:unit:") or nm.begins_with("af_unit_"):
			return nm.substr(8)
		for zm_v: Variant in zones_meta:
			var zid := str((zm_v as Dictionary).get("id", ""))
			if zid != "" and nm.contains(zid):
				return zid
		cur = cur.get_parent()
	return ""


func toggle_cutaway() -> void:
	cutaway_active = not cutaway_active
	_apply_cutaway_visibility()
	if cutaway_active:
		_focus_active_zone_camera()


func set_cutaway_zone(idx: int, focus_cam := true) -> void:
	if zones_meta.is_empty():
		return
	active_zone_idx = posmod(idx, zones_meta.size())
	cutaway_active = true
	show_all_zones = false
	_apply_cutaway_visibility()
	if focus_cam:
		_focus_active_zone_camera()


func _apply_cutaway_visibility() -> void:
	if interior_holder == null:
		return
	interior_holder.visible = cutaway_active
	var active_id := ""
	if not zones_meta.is_empty() and active_zone_idx >= 0 and active_zone_idx < zones_meta.size():
		active_id = str((zones_meta[active_zone_idx] as Dictionary).get("id", ""))
	for zid: Variant in zone_meshes.keys():
		var zstr := str(zid)
		var vis := cutaway_active and (show_all_zones or zstr == active_id)
		for gi_v: Variant in (zone_meshes[zstr] as Array):
			var gi := gi_v as GeometryInstance3D
			if gi != null:
				gi.visible = vis
	for ext_gi: GeometryInstance3D in exterior_cuttable:
		if ext_gi != null:
			ext_gi.visible = not cutaway_active


func _focus_active_zone_camera() -> void:
	if zones_meta.is_empty() or active_zone_idx < 0 or active_zone_idx >= zones_meta.size():
		return
	var zd: Dictionary = zones_meta[active_zone_idx]
	var zx := float(zd.get("x", 0.0))
	var zz := float(zd.get("z", 0.0))
	var zw := float(zd.get("w", 48.0))
	var zd_len := float(zd.get("d", 48.0))
	var zy := 84.4
	var st_arr: Array = zd.get("storeys", []) as Array
	if not st_arr.is_empty():
		zy = float((st_arr[0] as Dictionary).get("y", 84.4))
	var span := clampf(maxf(zw, zd_len) * 0.55, 22.0, 68.0)
	walk_mode = false
	_look_from(Vector3(zx + span * 0.55, zy + span * 0.78, zz + span * 0.65), Vector3(zx, zy + 1.5, zz))


func _build_ocean_and_park_waters() -> void:
	# 1. Live Northern Ocean, Boat-Lift Harbour Basin & NW Marina Plane (`z = -920..-152`, `y = 0.0 m`)
	add_water_plane("NorthernSeaAndHarbourWater", Vector3(0.0, SEA_LEVEL, -536.0), Vector2(1680.0, 768.0), Vector3(0.014, 0.058, 0.088), 0.048)

	# 2. Central Park Reflection Pool (`y = 76.2 m`), Throat Basin (`y = 70.2 m`) & Linear City Canal (`z = 204..464, y = 80.6 m`)
	add_water_plane("LinearCitySpineCanal", Vector3(0.0, 80.4, 334.0), Vector2(10.0, 260.0), Vector3(0.020, 0.074, 0.092), 0.045)
	add_water_plane("UpperParkReflectionPool", Vector3(1.5, 76.2, 62.0), Vector2(34.0, 56.0), Vector3(0.018, 0.070, 0.088), 0.042)
	add_water_plane("NorthThroatCascadeBasin", Vector3(-2.0, 70.2, -62.0), Vector2(28.0, 38.0), Vector3(0.018, 0.068, 0.086), 0.045)

	# 3. Sea-Cliff Park Sluice Waterfall plunging down the northern cliff throat into the harbour basin + radial mist spray!
	HeroCommon.build_waterfall_curtain(
		water_root, "SeaCliffSluiceWaterfall",
		Vector3(33.5, 67.6, -150.0), Vector3(42.5, 67.6, -150.0),
		Vector2(0.18, -1.0), 62.0, 3.0, 1.4
	)
	HeroCommon.make_soft_mist_particles(water_root, "HarbourSluiceMist", Vector3(38.0, 7.5, -172.0), Vector3(8.5, 3.5, 8.5), 36)


func _build_heliport_and_harbour_beacons() -> void:
	# Beveled Sky-Crown Heliport deck rim & Harbour Quay bollard lanterns (`KBuild`, `bevel_m = 0.085`)
	var raw_pal := XaPbrMaterials.get_palette()
	var mats := {}
	for k: Variant in raw_pal.keys():
		if raw_pal[k] is Material:
			mats[str(k)] = KratorKmat.beveled(raw_pal[k] as Material, BEVEL_M)

	var B := KBuild.new()
	var hp_x := 161.35
	var hp_z := -186.32
	var hp_y := 274.0
	var hp_r := 22.0
	if site_meta.get("skyCrown") is Dictionary and (site_meta["skyCrown"] as Dictionary).get("heliport") is Dictionary:
		var hpd: Dictionary = (site_meta["skyCrown"] as Dictionary)["heliport"]
		hp_x = float(hpd.get("x", hp_x))
		hp_z = float(hpd.get("z", hp_z))
		hp_y = float(hpd.get("y", hp_y))
		hp_r = float(hpd.get("r", hp_r))

	# Beveled Sky-Crown Heliport Landing Ring & Perimeter Beacon Lights
	B.shell("ancient_white", hp_x, hp_z, hp_y - 0.85, hp_y + 0.08, hp_r + 1.2, hp_r + 1.0, 0.0, 0.0, 24, 0.0, 0.0, true, false)
	B.shell("gold_trim", hp_x, hp_z, hp_y + 0.08, hp_y + 0.42, hp_r + 1.0, hp_r + 1.0, hp_r - 0.45, hp_r - 0.45, 24, 0.0, 0.0, false, true)
	# Heliport 'H' landing emblem in beveled bronze/moonglass inlay
	for sx: float in [-1.0, 1.0]:
		B.box_bevel("gold_trim", Vector3(hp_x + sx * 4.2, hp_y + 0.12, hp_z), Vector3(1.3, 0.10, 11.0), 0.04, 0.0, false)
	B.box_bevel("gold_trim", Vector3(hp_x, hp_y + 0.12, hp_z), Vector3(8.4, 0.10, 1.3), 0.04, 0.0, false)
	for bi in range(12):
		var a := TAU * float(bi) / 12.0
		var bx := hp_x + cos(a) * (hp_r + 0.3)
		var bz := hp_z + sin(a) * (hp_r + 0.3)
		B.box_bevel("bronze_trim", Vector3(bx, hp_y + 0.62, bz), Vector3(0.65, 0.42, 0.65), 0.05, -a, false)
		B.box_bevel("moonglass", Vector3(bx, hp_y + 1.02, bz), Vector3(0.42, 0.38, 0.42), 0.04, -a, false)

	# Harbour Boat-Lift Quay Promenade Curb & Mooring Bollards (`z = -234 m, y = 5.5 m`)
	B.box_bevel("ashlar_plinth", Vector3(0.0, 2.75, -230.0), Vector3(172.0, 5.5, 28.0), 0.10, 0.0, true)
	for qi in range(9):
		var qx := -72.0 + float(qi) * 18.0
		B.box_bevel("bronze_trim", Vector3(qx, 5.95, -242.6), Vector3(0.85, 0.9, 0.85), 0.06, 0.0, true)
		B.box_bevel("moonglass", Vector3(qx, 6.55, -242.6), Vector3(0.48, 0.34, 0.48), 0.04, 0.0, false)

	heliport_beacon_root = B.commit(town_root, mats, "ArcoforteHeliportAndQuay", true, BEVEL_M)


func _build_volumetric_colliders() -> void:
	# 1. Boat-Lift Harbour Quay (`y = 5.5 m`), East/West Breakwater Jetties & NW Marina Quay (`y = 4.5 m`)
	add_box_collider(Vector3(0.0, 2.75, -228.0), Vector3(176.0, 5.5, 32.0))
	add_box_collider(Vector3(-82.0, 2.5, -290.0), Vector3(14.0, 5.0, 96.0))
	add_box_collider(Vector3(82.0, 2.5, -290.0), Vector3(14.0, 5.0, 96.0))
	add_box_collider(Vector3(-250.0, 2.25, -154.0), Vector3(98.0, 4.5, 18.0))

	# 2. Linear City Plateau Spine (`y = 84.0 m`, West & East Boulevards + Cross Bridges over the Canal)
	add_box_collider(Vector3(-36.0, 82.0, 336.0), Vector3(52.0, 4.0, 268.0))
	add_box_collider(Vector3(36.0, 82.0, 336.0), Vector3(52.0, 4.0, 268.0))
	for bz: float in [220.0, 285.0, 350.0, 420.0]:
		add_box_collider(Vector3(0.0, 83.4, bz), Vector3(24.0, 1.2, 14.0))

	# 3. Domed Rotunda Concourse Floor (`x = -18, z = -108, r = 44 m, y = 70.0 m`)
	var rot_cs := CollisionShape3D.new()
	var rot_cyl := CylinderShape3D.new()
	rot_cyl.radius = 44.0
	rot_cyl.height = 3.0
	rot_cs.shape = rot_cyl
	rot_cs.position = Vector3(-18.0, 68.9, -108.0)
	static_body.add_child(rot_cs)
	stats["box_colliders"] += 1

	# 4. Promenade Belvedere Ring (`cx = 0, cz = 10, r = 146..212 m, y = 144.0 m`, 16 convex ring sectors leaving Central Park open!)
	var ring_segs := 16
	for i in range(ring_segs):
		var a0 := TAU * float(i) / float(ring_segs)
		var a1 := TAU * float(i + 1) / float(ring_segs)
		var sector: Array = [
			[cos(a0) * 146.0, 10.0 + sin(a0) * 146.0],
			[cos(a1) * 146.0, 10.0 + sin(a1) * 146.0],
			[cos(a1) * 212.0, 10.0 + sin(a1) * 212.0],
			[cos(a0) * 212.0, 10.0 + sin(a0) * 212.0],
		]
		if HeroCommon.add_convex_prism_collider(static_body, sector, 142.0, 144.0):
			stats["box_colliders"] += 1

	# 5. Sky-Crown Heliport Pad (`y = 274.0 m`, `CylinderShape3D`) & 300 m Sky-Crown Observatory Deck (`y = 258.4 m`, `y = 274.4 m`)
	var hp_x := 161.35
	var hp_z := -186.32
	var hp_y := 274.0
	var hp_r := 22.0
	if site_meta.get("skyCrown") is Dictionary and (site_meta["skyCrown"] as Dictionary).get("heliport") is Dictionary:
		var hpd2: Dictionary = (site_meta["skyCrown"] as Dictionary)["heliport"]
		hp_x = float(hpd2.get("x", hp_x))
		hp_z = float(hpd2.get("z", hp_z))
		hp_y = float(hpd2.get("y", hp_y))
		hp_r = float(hpd2.get("r", hp_r))
	var hp_cs := CollisionShape3D.new()
	var hp_cyl := CylinderShape3D.new()
	hp_cyl.radius = hp_r + 1.2
	hp_cyl.height = 2.0
	hp_cs.shape = hp_cyl
	hp_cs.position = Vector3(hp_x, hp_y - 0.9, hp_z)
	static_body.add_child(hp_cs)
	stats["box_colliders"] += 1

	# 6. Volumetric Walkable Floor Deck Colliders for ALL 12 Furnished Interior Zones (`zones_meta`)
	for zm_v: Variant in zones_meta:
		var zm: Dictionary = zm_v
		var zx := float(zm.get("x", 0.0))
		var zz := float(zm.get("z", 0.0))
		var zw := float(zm.get("w", 40.0))
		var zd_len := float(zm.get("d", 40.0))
		var st_arr: Array = zm.get("storeys", []) as Array
		if st_arr.is_empty():
			continue
		var sy := float((st_arr[0] as Dictionary).get("y", 84.4))
		if zm.get("r") != null:
			var zcs := CollisionShape3D.new()
			var zcyl := CylinderShape3D.new()
			zcyl.radius = float(zm["r"])
			zcyl.height = 0.8
			zcs.shape = zcyl
			zcs.position = Vector3(zx, sy - 0.4, zz)
			static_body.add_child(zcs)
			stats["box_colliders"] += 1
		else:
			add_box_collider(Vector3(zx, sy - 0.4, zz), Vector3(zw, 0.8, zd_len))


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
			if kev.keycode == KEY_X:
				toggle_cutaway()
				return
			if kev.keycode == KEY_C and not zones_meta.is_empty():
				set_cutaway_zone(active_zone_idx + 1, true)
				return
			if kev.keycode == KEY_Z and not zones_meta.is_empty():
				set_cutaway_zone(active_zone_idx - 1, true)
				return
			if kev.keycode == KEY_0 and not zones_meta.is_empty():
				cutaway_active = true
				show_all_zones = not show_all_zones
				_apply_cutaway_visibility()
				return
	if HeroCommon.handle_hero_keys(self, ev, pois):
		_sync_time_of_day()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_sync_time_of_day()
	var cut_line := "[X] Cutaway OFF (12 Furnished Zones Ready · [X] Open · [Z]/[C] Cycle Zones)"
	if cutaway_active and not zones_meta.is_empty():
		if show_all_zones:
			cut_line = "[X] Cutaway ON · ALL 12 FURNISHED ZONES ([0] Single Zone · [Z]/[C] Cycle)"
		else:
			var zd: Dictionary = zones_meta[active_zone_idx]
			cut_line = "[X] Cutaway Zone %d/%d: %s ([Z]/[C] Cycle · [0] All 12)" % [
				active_zone_idx + 1, zones_meta.size(), str(zd.get("name", zd.get("id", "")))
			]
	var extra := "Arcoforte (300 m Sea-Cliff Soleri Arcology · Harbour Boat-Lift · Sky-Crown Heliport · bevel 8.5 cm)\n%s · [1..6] Views · [T]/[ / ] Time" % cut_line
	_tick_shots_and_cam(dt, "ARCOFORTE · 300 m Coastal Sea-Cliff Arcology", extra)
