extends "res://xanadu/xa_scene_base.gd"
## Metropolis — Walkable 24-Tower Ancient Metropolis District (`res://metropolis.tscn`).
## Mounts `kits/metropolis/` (`res://data/arcologies/metropolis/metropolis.glb`, `bevel_m = 0.095`,
## `packFormat: 2` `oct8` + `mipVariance` `tex/`):
##   - 24 Ancient towers across a gridded canyon avenue district: ALL 16 Ancient tower archetypes (`spindle`, `ledger` + 14 designs),
##     4 wild-overgrown / Ancients ruin towers, and 4 `KSHELL` range-tier outer skyline towers,
##   - 4 audited open furnished interior storeys (`Spindle` L0 Grand Lobby & L8 Apartments, `Ledger` L6 Counting Office & L11 Council),
##   - `KBuild` (`0.095 m` bevel) Canyon Street Plazas, Boulevard Beacons, Night-Lit Tower Collar Bands & 4 Walkable Elevated Skybridges,
##   - Volumetric street, plaza, skybridge, ramp & open-storey interior floor colliders (`0` trimesh!) & zero-night-glow sky (`[T]`/`[`/`]`).

const KBuild := preload("res://krator/kbuild.gd")
const HeroCommon := preload("res://krator/hero_arcology_common.gd")

const MP_GLB := "res://data/arcologies/metropolis/metropolis.glb"
const MP_JSON := "res://data/arcologies/metropolis/metropolis_site.json"
const BEVEL_M := 0.095

var site_meta: Dictionary = {}
var district_holder: Node3D = null
var canyon_street_root: Node3D = null
var pois: Array = []
var _night_targets: Array = []
var _street_lights: Array[OmniLight3D] = []
var _last_glow_hour := -99.0


func _mp_ground_h(x: float, z: float) -> float:
	var d_box := maxf(absf(x), absf(z))
	if d_box <= 555.0:
		return 0.0
	var t := clampf((d_box - 555.0) / 220.0, 0.0, 1.0)
	return smoothstep(0.0, 1.0, t) * (24.0 + 9.0 * sin(x * 0.008) * cos(z * 0.008))


func _ready() -> void:
	_parse_base_cli()
	var doc: Variant = KData.read_json(MP_JSON)
	if doc is Dictionary:
		site_meta = doc as Dictionary

	_setup_sky_and_roots(Vector2(575.0, 1060.0), 1.12, 10.5, 1400.0)
	HeroCommon.enforce_zero_night_glow(sky)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 22000.0

	build_heightfield_terrain(193, 8.0, Callable(self, "_mp_ground_h"), "rift-floor", -99999.0, {
		"verdure": 0.18,
		"desert_variety": 0.24,
		"ground_tint": Vector3(0.40, 0.41, 0.43),
	})

	_mount_metropolis_district()
	_build_canyon_plazas_and_skybridges()
	_build_volumetric_colliders()
	_plant_boulevard_trees()

	_night_targets = HeroCommon.collect_night_glow_targets(world_root, Color(0.56, 0.90, 1.0))
	_sync_time_of_day()

	var l6_y := 22.0
	for os_v: Variant in (site_meta.get("openStoreys", []) as Array):
		var os_d: Dictionary = os_v
		if str(os_d.get("fam", "")) == "ledger" and int(os_d.get("storey", -1)) == 6:
			l6_y = float(os_d.get("y", 22.0))

	pois = [
		{"label": "1 · 24-Tower Ancient Metropolis Skyline", "eye": Vector3(315.0, 168.0, 385.0), "target": Vector3(0.0, 78.0, -40.0)},
		{"label": "2 · Walk Grand Canyon Street Plaza", "walk": true, "walk_pos": Vector3(0.0, 0.75, 12.0), "yaw_deg": 0.0},
		{"label": "3 · Walk Elevated Canyon Skybridge (18 m)", "walk": true, "walk_pos": Vector3(2.5, 18.45, -95.0), "yaw_deg": 90.0},
		{"label": "4 · Walk Spindle Audited Ground Lobby (L0)", "walk": true, "walk_pos": Vector3(-86.0, 0.85, -95.0), "yaw_deg": 90.0},
		{"label": "5 · Walk Ledger Audited Counting Floor (L6)", "walk": true, "walk_pos": Vector3(96.0, l6_y + 0.65, -95.0), "yaw_deg": -90.0},
		{"label": "6 · Outer KSHELL Range-Tier & Wild Ruins", "eye": Vector3(-525.0, 145.0, -395.0), "target": Vector3(-265.0, 82.0, -140.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, 12.0), 0.0)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(0.0, 12.0, 0.75)


func _mount_metropolis_district() -> void:
	district_holder = Node3D.new()
	district_holder.name = "MetropolisTowerDistrict"
	var built := KratorGltf.build(MP_GLB, BEVEL_M)
	built.name = "Model"
	district_holder.add_child(built)
	town_root.add_child(district_holder)


func _build_canyon_plazas_and_skybridges() -> void:
	var raw_pal := XaPbrMaterials.get_palette()
	var mats := {}
	for k: Variant in raw_pal.keys():
		if raw_pal[k] is Material:
			mats[str(k)] = KratorKmat.beveled(raw_pal[k] as Material, BEVEL_M)
	var night_band := StandardMaterial3D.new()
	night_band.resource_name = "mp_tower_night_band_lit"
	night_band.albedo_color = Color(0.58, 0.92, 1.0)
	night_band.roughness = 0.22
	night_band.emission_enabled = true
	night_band.emission = Color(0.32, 0.86, 1.0)
	night_band.emission_energy_multiplier = 0.65
	mats["tower_band_lit"] = night_band

	var B := KBuild.new()

	# 1. Paved Canyon Boulevard Grid (`x = 0, ±185, ±350` and `z = 0, ±185`) & Raised Sidewalk Plazas
	for ax: float in [-350.0, -185.0, 0.0, 185.0, 350.0]:
		B.box_bevel("slate_wall", Vector3(ax, 0.04, 0.0), Vector3(26.0, 0.08, 760.0), 0.03, 0.0, false)
		for sx: float in [-1.0, 1.0]:
			B.box_bevel("ashlar_plinth", Vector3(ax + sx * 15.2, 0.14, 0.0), Vector3(4.4, 0.28, 760.0), 0.06, 0.0, false)
	for az: float in [-185.0, 0.0, 185.0]:
		B.box_bevel("slate_wall", Vector3(0.0, 0.05, az), Vector3(920.0, 0.10, 28.0), 0.03, 0.0, false)

	# 2. Central Grand Canyon Plaza (`[-54..54, -50..50], y = 0.28 m`) + Beveled Compass Plinth & Ancient Obelisk
	B.box_bevel("ashlar_plinth", Vector3(0.0, 0.14, 0.0), Vector3(108.0, 0.28, 100.0), 0.08, 0.0, true)
	B.box_bevel("marble_floor", Vector3(0.0, 0.30, 0.0), Vector3(84.0, 0.06, 76.0), 0.03, 0.0, false)
	var oct_pts: Array = []
	for i in range(8):
		var a := TAU * float(i) / 8.0
		oct_pts.append(Vector2(cos(a) * 11.5, sin(a) * 11.5))
	B.prism("marble_black", oct_pts, 0.28, 0.95, true, "gold_trim")
	B.frustum("ancient_white", 0.0, 0.0, 0.95, 19.5, 2.4, 2.4, 0.95, 0.95)
	B.box_bevel("tower_band_lit", Vector3(0.0, 20.6, 0.0), Vector3(1.5, 2.2, 1.5), 0.08, 0.0, false)
	B.cone("gold_trim", 0.0, 0.0, 21.7, 25.4, 1.15, 0.08, 8, true, false, false)

	# 3. Four Elevated Beveled Skybridges across the Inner Canyon Towers (`y = 18.0 m` & `y = 38.0 m`)
	# 3a. North Canyon Skybridge (`z = -95 m, x = -72..76, y = 18.0 m`) linking The Spindle & The Ledger + Belvedere & Twin Grand Ramps!
	_add_beveled_skybridge(B, Vector3(-72.0, 18.0, -95.0), Vector3(76.0, 18.0, -95.0), 9.2)
	B.box_bevel("ancient_white", Vector3(2.5, 17.55, -90.0), Vector3(22.0, 0.95, 14.0), 0.10, 0.0, true)
	B.box_bevel("marble_floor", Vector3(2.5, 18.05, -90.0), Vector3(20.4, 0.08, 12.4), 0.04, 0.0, false)
	for sx: float in [-1.0, 1.0]:
		B.ramp_solid("ancient_white", Vector3(2.5 + sx * 14.0, 0.28, -32.0), Vector3(2.5 + sx * 7.5, 18.0, -83.5), 4.6, 0.0, 0.95, "gold_trim", true)

	# 3b. High Upper North Skybridge (`z = -95 m, x = -74..78, y = 38.0 m`)
	_add_beveled_skybridge(B, Vector3(-74.0, 38.0, -95.0), Vector3(78.0, 38.0, -95.0), 7.4)
	# 3c. South Canyon Skybridge (`z = 105 m, x = -72..76, y = 18.0 m`) linking Organ & Cupola
	_add_beveled_skybridge(B, Vector3(-72.0, 18.0, 105.0), Vector3(76.0, 18.0, 105.0), 8.4)
	# 3d. West Canyon Skybridge (`x = -105 m, z = -62..72, y = 18.0 m`) linking Spindle & Organ
	_add_beveled_skybridge(B, Vector3(-105.0, 18.0, -62.0), Vector3(-105.0, 18.0, 72.0), 8.0)

	# 4. Night-Lit Boulevard Beacon Pylons & Architectural Tower Light Collar Bands
	for bx: float in [-215.0, -145.0, -44.0, 44.0, 145.0, 215.0]:
		for bz: float in [-145.0, -44.0, 44.0, 145.0]:
			B.box_bevel("ashlar_plinth", Vector3(bx, 0.55, bz), Vector3(1.4, 1.1, 1.4), 0.07, 0.0, true)
			B.box_bevel("ancient_white", Vector3(bx, 3.6, bz), Vector3(0.55, 5.2, 0.55), 0.05, 0.0, false)
			B.box_bevel("tower_band_lit", Vector3(bx, 6.65, bz), Vector3(0.85, 0.95, 0.85), 0.05, 0.0, false)
			B.box_bevel("gold_trim", Vector3(bx, 7.25, bz), Vector3(1.15, 0.22, 1.15), 0.04, 0.0, false)

	# Architectural Night-Lit Collar Bands wrapping the 16 hero towers at mid & upper setbacks
	var towers_arr: Array = site_meta.get("towers", []) as Array
	for ti in range(mini(16, towers_arr.size())):
		var td: Dictionary = towers_arr[ti]
		var tx := float(td.get("x", 0.0))
		var tz := float(td.get("z", 0.0))
		var tw := float(td.get("w", 56.0))
		var td_len := float(td.get("d", 56.0))
		var th := float(td.get("h", 150.0))
		var tyaw := float(td.get("yaw", 0.0))
		for frac: float in [0.28, 0.58]:
			var by := clampf(th * frac, 24.0, th - 16.0)
			if bool(td.get("round", false)):
				var rad := tw * 0.5 + 0.45
				B.shell("tower_band_lit", tx, tz, by, by + 0.85, rad, rad, maxf(1.0, rad - 0.65), maxf(1.0, rad - 0.65), 20, 0.0, 0.0, false, true)
			else:
				B.box_bevel("tower_band_lit", Vector3(tx, by + 0.4, tz), Vector3(tw + 0.7, 0.75, td_len + 0.7), 0.06, tyaw, false)

	canyon_street_root = B.commit(town_root, mats, "MetropolisCanyonPlazasAndSkybridges", true, BEVEL_M)

	for lp: Vector3 in [
		Vector3(0.0, 12.0, 0.0),
		Vector3(2.5, 22.0, -95.0),
		Vector3(-85.0, 8.0, -95.0),
		Vector3(92.0, 8.0, -95.0),
	]:
		var ol := OmniLight3D.new()
		ol.position = lp
		ol.light_color = Color(0.62, 0.88, 1.0)
		ol.omni_range = 46.0
		ol.light_energy = 0.0
		ol.shadow_enabled = false
		interiors_root.add_child(ol)
		_street_lights.append(ol)


func _add_beveled_skybridge(B: RefCounted, a: Vector3, b: Vector3, width_m: float) -> void:
	var mid := (a + b) * 0.5
	var d := b - a
	var span := Vector2(d.x, d.z).length()
	var yaw := atan2(-d.z, d.x)
	B.box_bevel("ancient_white", mid + Vector3(0.0, -0.55, 0.0), Vector3(span, 1.1, width_m), 0.10, yaw, true)
	B.box_bevel("marble_floor", mid + Vector3(0.0, 0.03, 0.0), Vector3(span - 0.4, 0.08, width_m - 1.1), 0.04, yaw, false)
	B.box_bevel("tower_band_lit", mid + Vector3(0.0, -1.16, 0.0), Vector3(span - 2.0, 0.18, 1.25), 0.04, yaw, false)
	var perp := Vector3(-sin(yaw), 0.0, -cos(yaw)) * (width_m * 0.5 - 0.32)
	for sgn: float in [-1.0, 1.0]:
		B.box_bevel("bronze_trim", mid + perp * sgn + Vector3(0.0, 0.55, 0.0), Vector3(span, 1.05, 0.42), 0.06, yaw, false)
		B.box_bevel("gold_trim", mid + perp * sgn + Vector3(0.0, 1.14, 0.0), Vector3(span + 0.2, 0.18, 0.56), 0.04, yaw, false)
	# Twin battered bridge support pylons down to street level
	for f: float in [0.28, 0.72]:
		var p := a.lerp(b, f)
		B.box_bevel("ashlar_plinth", Vector3(p.x, (p.y - 1.1) * 0.5, p.z), Vector3(2.4, p.y - 1.1, width_m * 0.58), 0.10, yaw, true)


func _build_volumetric_colliders() -> void:
	# 1. Central Grand Canyon Plaza Slab (`y = 0..0.28 m`) & Obelisk Plinth
	add_box_collider(Vector3(0.0, 0.14, 0.0), Vector3(108.0, 0.28, 100.0))
	var ob_cs := CollisionShape3D.new()
	var ob_cyl := CylinderShape3D.new()
	ob_cyl.radius = 2.6
	ob_cyl.height = 24.0
	ob_cs.shape = ob_cyl
	ob_cs.position = Vector3(0.0, 12.0, 0.0)
	static_body.add_child(ob_cs)
	stats["box_colliders"] += 1

	# 2. All 4 Elevated Skybridge Walkable Decks, Guardrails & Twin Grand Plaza Ramps (`y = 0.28 -> 18.0 m`)
	add_box_collider(Vector3(2.0, 17.55, -95.0), Vector3(148.0, 0.9, 9.2))
	add_box_collider(Vector3(2.5, 17.55, -90.0), Vector3(22.0, 0.9, 14.0))
	add_box_collider(Vector3(2.0, 37.55, -95.0), Vector3(152.0, 0.9, 7.4))
	add_box_collider(Vector3(2.0, 17.55, 105.0), Vector3(148.0, 0.9, 8.4))
	add_box_collider(Vector3(-105.0, 17.55, 5.0), Vector3(8.0, 0.9, 134.0))
	for sx: float in [-1.0, 1.0]:
		if HeroCommon.add_ramp_collider(
			static_body,
			Vector3(2.5 + sx * 14.0, 0.28, -32.0),
			Vector3(2.5 + sx * 7.5, 18.0, -83.5),
			4.6, 0.0
		):
			stats["box_colliders"] += 1

	# 3. Audited Open Furnished Interior Storeys (`spindle` L0 & L8 at `(-105, -95)`, `ledger` L6 & L11 at `(110, -95)`)
	for os_v: Variant in (site_meta.get("openStoreys", []) as Array):
		var os_d: Dictionary = os_v
		var ox := float(os_d.get("x", -105.0))
		var oz := float(os_d.get("z", -95.0))
		var oy := float(os_d.get("y", 0.0))
		var ow := float(os_d.get("w", 64.0))
		var od := float(os_d.get("d", 64.0))
		if bool(os_d.get("round", false)):
			var fcs := CollisionShape3D.new()
			var fcyl := CylinderShape3D.new()
			fcyl.radius = ow * 0.5
			fcyl.height = 0.8
			fcs.shape = fcyl
			fcs.position = Vector3(ox, oy - 0.35, oz)
			static_body.add_child(fcs)
			stats["box_colliders"] += 1
		else:
			add_box_collider(Vector3(ox, oy - 0.35, oz), Vector3(ow, 0.8, od), float(os_d.get("yaw", 0.0)))

	# 4. All 24 Towers: `idx 0` (Spindle) & `idx 1` (Ledger) keep open walkable ground lobbies & audited open storeys
	#    (blocking only their inner elevator core shafts), while towers `2..23` get clean full-height volumetric colliders!
	for tw_v: Variant in (site_meta.get("towers", []) as Array):
		var tw: Dictionary = tw_v
		var tidx := int(tw.get("idx", 99))
		var tx := float(tw.get("x", 0.0))
		var tz := float(tw.get("z", 0.0))
		var ww := float(tw.get("w", 60.0))
		var dd := float(tw.get("d", 60.0))
		var hh := float(tw.get("h", 160.0))
		var tyaw := float(tw.get("yaw", 0.0))
		if tidx == 0:
			# Spindle (`round`, `(-105, -95)`): inner elevator core cylinder (`r = 9.2 m`) so L0 Lobby & L8 Flat are walkable!
			var c_cs := CollisionShape3D.new()
			var c_cyl := CylinderShape3D.new()
			c_cyl.radius = 9.2
			c_cyl.height = hh
			c_cs.shape = c_cyl
			c_cs.position = Vector3(tx, hh * 0.5, tz)
			static_body.add_child(c_cs)
			stats["box_colliders"] += 1
		elif tidx == 1:
			# Ledger (`(110, -95)`): ground floor slab + inner elevator core box (`16 x hh x 16`) so L0 arcade, L6 & L11 are walkable!
			add_box_collider(Vector3(tx, -0.35, tz), Vector3(ww, 0.8, dd), tyaw)
			add_box_collider(Vector3(tx, hh * 0.5, tz), Vector3(16.0, hh, 16.0), tyaw)
		elif bool(tw.get("round", false)):
			var t_cs := CollisionShape3D.new()
			var t_cyl := CylinderShape3D.new()
			t_cyl.radius = ww * 0.48
			t_cyl.height = hh
			t_cs.shape = t_cyl
			t_cs.position = Vector3(tx, hh * 0.5, tz)
			static_body.add_child(t_cs)
			stats["box_colliders"] += 1
		else:
			add_box_collider(Vector3(tx, hh * 0.5, tz), Vector3(ww * 0.96, hh, dd * 0.96), tyaw)


func _plant_boulevard_trees() -> void:
	var pts: Array = []
	var idx := 0
	for bx: float in [-310.0, -225.0, -145.0, -64.0, 64.0, 145.0, 225.0, 310.0]:
		for bz: float in [-202.0, -168.0, -17.0, 17.0, 168.0, 202.0]:
			pts.append({
				"pos": Vector3(bx, 0.25, bz),
				"scale": 0.85 + float(idx % 4) * 0.14,
				"ry": float(idx) * 1.67,
			})
			idx += 1
	build_simple_trees(pts)


func _sync_time_of_day() -> void:
	if sky == null:
		return
	var h := float(sky.hour)
	if absf(h - _last_glow_hour) > 0.01:
		_last_glow_hour = h
		var nk := HeroCommon.update_night_glow(_night_targets, h, sky)
		for ol: OmniLight3D in _street_lights:
			if ol != null:
				ol.light_energy = lerpf(0.0, 1.55, nk)


func _unhandled_input(ev: InputEvent) -> void:
	if HeroCommon.handle_hero_keys(self, ev, pois):
		_sync_time_of_day()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_sync_time_of_day()
	var n_tow := int(site_meta.get("towerCount", 24))
	var extra := "Ancient Metropolis (%d Towers · All 16 Archetypes + Open Spindle/Ledger Storeys + KSHELL Tiers · bevel 9.5 cm)\n4 Walkable Skybridges · Canyon Street Plazas · Night-Lit Tower Bands · [1..6] Views · [T]/[ / ] Time" % n_tow
	_tick_shots_and_cam(dt, "METROPOLIS · 24-Tower Ancient District", extra)
