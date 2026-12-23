extends "res://xanadu/xa_scene_base.gd"
## Forbidden City — Imperial Hexagram Arcology & Central Sanctum (`res://forbidden_city.tscn`).
## Mounts `kits/forbidden-city/` (`res://data/arcologies/forbidden_city/forbidden_city.glb`, `bevel_m = 0.090`,
## `packFormat: 2` `oct8` + `mipVariance` `tex/`):
##   - Central 501 m Imperial Sanctum surrounded by the hexagonal Mirror Moat (`y = 2.6 m`, `water_still.gdshader`) & 6 Ritual Islands,
##   - 6 Great Hexagonal Courts (`Petitions`, `Household`, `Brush`, `Wardens`, `Ancestors`, `Call`), Outer Hexagram Moat (`y = 1.2 m`),
##   - 18 Tiered Walkable Gatehouses, 51 Star Halls, 54 Ministry/Court Ranges, Bridges, Terraces & Clock-Coupled Palace Lanterns,
##   - Volumetric `BoxShape3D` / `CylinderShape3D` / `ConvexPolygonShape3D` colliders (`0` trimesh!) & zero-night-glow sky (`[T]`/`[`/`]`).

const KBuild := preload("res://krator/kbuild.gd")
const HeroCommon := preload("res://krator/hero_arcology_common.gd")

const FC_GLB := "res://data/arcologies/forbidden_city/forbidden_city.glb"
const FC_JSON := "res://data/arcologies/forbidden_city/forbidden_city_site.json"
const BEVEL_M := 0.090

var site_meta: Dictionary = {}
var arcology_holder: Node3D = null
var lantern_root: Node3D = null
var pois: Array = []
var _night_targets: Array = []
var _palace_lights: Array[OmniLight3D] = []
var _last_glow_hour := -99.0


func _hex_apothem_dist(x: float, z: float) -> float:
	# Pointy-top / flat-side hexagon radial apothem metric matching Forbidden City's 6 axes (S=90°, SE=30°, NE=-30°...)
	var ax := absf(x)
	var az := absf(z)
	return maxf(ax * 0.8660254 + az * 0.5, az)


func _fc_ground_h(x: float, z: float) -> float:
	var hd := _hex_apothem_dist(x, z)
	# Mirror Moat trench (`apothem 358..422 m`, water at 2.6 m, bed at 0.8 m)
	if hd >= 356.0 and hd <= 424.0:
		var u := clampf((hd - 356.0) / 68.0, 0.0, 1.0)
		return lerpf(0.0, 0.8, sin(u * PI))
	var r := Vector2(x, z).length()
	if r < 865.0:
		return -0.15
	# Outer hexagram moat ring (`r ~ 875..960`, water at 1.2 m, bed at -0.9 m), preserving South Spirit Way approach (`|x| < 18, z > 895`)
	var south_way := 0.0
	if z > 885.0 and z < 1040.0 and absf(x) < 22.0:
		south_way = 1.0 - smoothstep(14.0, 22.0, absf(x))
	if r >= 865.0 and r <= 968.0:
		var uo := clampf((r - 865.0) / 103.0, 0.0, 1.0)
		var moat_y := lerpf(0.0, -0.95, sin(uo * PI))
		return lerpf(moat_y, 0.0, south_way)
	if r > 1020.0:
		var t := clampf((r - 1020.0) / 380.0, 0.0, 1.0)
		return smoothstep(0.0, 1.0, t) * (14.0 + 8.0 * sin(x * 0.0036) * cos(z * 0.0034))
	return 0.0


func _ready() -> void:
	_parse_base_cli()
	var doc: Variant = KData.read_json(FC_JSON)
	if doc is Dictionary:
		site_meta = doc as Dictionary

	_setup_sky_and_roots(Vector2(680.0, 1210.0), 1.15, 10.6, 1600.0)
	HeroCommon.enforce_zero_night_glow(sky)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 26000.0

	build_heightfield_terrain(241, 10.0, Callable(self, "_fc_ground_h"), "rift-floor", 1.2, {
		"verdure": 0.28,
		"desert_variety": 0.26,
		"ground_tint": Vector3(0.38, 0.37, 0.35),
	})

	_mount_forbidden_city()
	_build_moat_waters()
	_build_spirit_way_lanterns()
	_build_volumetric_colliders()
	_plant_court_trees()

	_night_targets = HeroCommon.collect_night_glow_targets(world_root, Color(1.0, 0.70, 0.30))
	_sync_time_of_day()

	pois = [
		{"label": "1 · Imperial Hexagram & 501 m Sanctum", "eye": Vector3(440.0, 235.0, 1220.0), "target": Vector3(0.0, 130.0, 40.0)},
		{"label": "2 · Walk Gate & Court of Petitions", "walk": true, "walk_pos": Vector3(0.0, 4.45, 790.0), "yaw_deg": 0.0},
		{"label": "3 · Walk Mirror Moat Bridge of Petitions", "walk": true, "walk_pos": Vector3(0.0, 4.45, 392.0), "yaw_deg": 0.0},
		{"label": "4 · Mirror Moat & Ritual Island Pavilions", "eye": Vector3(315.0, 34.0, 475.0), "target": Vector3(145.0, 24.0, 265.0)},
		{"label": "5 · Walk Inner Ring Avenue & Sanctum Steps", "walk": true, "walk_pos": Vector3(0.0, 4.45, 348.0), "yaw_deg": 0.0},
		{"label": "6 · Court of the Call & Clock Gate", "eye": Vector3(690.0, 72.0, -410.0), "target": Vector3(485.0, 22.0, -280.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, 790.0), 0.0)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(0.0, 790.0, 4.45)


func _mount_forbidden_city() -> void:
	arcology_holder = Node3D.new()
	arcology_holder.name = "ForbiddenCityMegastructure"
	var built := KratorGltf.build(FC_GLB, BEVEL_M)
	built.name = "Model"
	arcology_holder.add_child(built)
	town_root.add_child(arcology_holder)


func _build_moat_waters() -> void:
	var waters_arr: Array = site_meta.get("waters", []) as Array
	for wi in range(waters_arr.size()):
		var wd: Dictionary = waters_arr[wi]
		var wid := str(wd.get("id", "moat_%d" % wi))
		var lvl := float(wd.get("level", 2.6 if wi == 0 else 1.2))
		var outer_pts: Array = wd.get("outer", []) as Array
		var hole_pts: Array = wd.get("hole", []) as Array
		var col := Vector3(0.015, 0.056, 0.068) if wid.contains("inner") else Vector3(0.018, 0.048, 0.062)
		HeroCommon.build_moat_ring_water(water_root, wid.replace(".", "_"), outer_pts, hole_pts, lvl, col, 0.05)


func _build_spirit_way_lanterns() -> void:
	# Beveled Imperial Spirit-Way Lantern Pylons (`bevel_m = 0.090`) along the South Petition Axis & Mirror Moat Bridge,
	# paired with clock-coupled warm palace OmniLight3D pools that ignite at dusk/night!
	var raw_pal := XaPbrMaterials.get_palette()
	var mats := {}
	for k: Variant in raw_pal.keys():
		if raw_pal[k] is Material:
			mats[str(k)] = KratorKmat.beveled(raw_pal[k] as Material, BEVEL_M)
	var lantern_glass := StandardMaterial3D.new()
	lantern_glass.resource_name = "fc_palace_lantern_glass"
	lantern_glass.albedo_color = Color(1.0, 0.78, 0.42)
	lantern_glass.roughness = 0.24
	lantern_glass.emission_enabled = true
	lantern_glass.emission = Color(1.0, 0.68, 0.26)
	lantern_glass.emission_energy_multiplier = 0.55
	mats["palace_lantern"] = lantern_glass

	var B := KBuild.new()
	var z_stations: Array[float] = [832.0, 792.0, 766.0, 668.0, 532.0, 434.0, 405.0, 375.0, 350.0]
	for zi in range(z_stations.size()):
		var lz := z_stations[zi]
		var span_x := 14.5 if (lz > 360.0 and lz < 420.0) else 16.5
		for sx: float in [-1.0, 1.0]:
			var lx := sx * span_x
			B.box_bevel("ashlar_plinth", Vector3(lx, 4.45, lz), Vector3(1.45, 0.9, 1.45), 0.08, 0.0, true)
			B.box_bevel("red_lacquer", Vector3(lx, 6.45, lz), Vector3(0.56, 3.2, 0.56), 0.06, 0.0, false)
			B.box_bevel("gold_trim", Vector3(lx, 8.15, lz), Vector3(1.18, 0.24, 1.18), 0.05, 0.0, false)
			B.box_bevel("palace_lantern", Vector3(lx, 8.72, lz), Vector3(0.76, 0.92, 0.76), 0.05, 0.0, false)
			B.cone("gold_trim", lx, lz, 9.18, 9.85, 1.12, 0.10, 6, true, false, false)

	lantern_root = B.commit(interiors_root, mats, "ImperialPalaceLanterns", true, BEVEL_M)

	var light_z: Array[float] = [820.0, 750.0, 600.0, 430.0, 390.0, 350.0]
	for lz2: float in light_z:
		var ol := OmniLight3D.new()
		ol.name = "PalaceLanternLight_%d" % int(lz2)
		ol.position = Vector3(0.0, 9.4, lz2)
		ol.light_color = Color(1.0, 0.72, 0.34)
		ol.omni_range = 38.0
		ol.omni_attenuation = 1.35
		ol.light_energy = 0.0
		ol.shadow_enabled = false
		interiors_root.add_child(ol)
		_palace_lights.append(ol)


func _regular_hex_pts(cx: float, cz: float, R: float, pointy_rot: float = 0.0) -> Array:
	var pts: Array = []
	for i in range(6):
		var a := pointy_rot + TAU * float(i) / 6.0
		pts.append([cx + cos(a) * R, cz + sin(a) * R])
	return pts


func _build_volumetric_colliders() -> void:
	# 1. Central Sanctum Hexagonal Island Deck (`R = 362 / cos(30°) = 418 m, y = 0..4.0 m`)
	#    + Sanctum Raised Podium (`RP = 345 m, y = 4.0..30.0 m`) + Central 501 m Stalk/Tower Core
	var inner_island_pts := _regular_hex_pts(0.0, 0.0, 418.0, 0.0)
	if HeroCommon.add_convex_prism_collider(static_body, inner_island_pts, -0.5, 4.0):
		stats["box_colliders"] += 1
	var sanctum_d: Dictionary = site_meta.get("sanctum", {}) as Dictionary
	var rp := float(sanctum_d.get("apothem", 346.4)) * 0.96
	if HeroCommon.add_convex_prism_collider(static_body, _regular_hex_pts(0.0, 0.0, rp, 0.0), 4.0, float(sanctum_d.get("YP", 30.0))):
		stats["box_colliders"] += 1
	if HeroCommon.add_convex_prism_collider(static_body, _regular_hex_pts(0.0, 0.0, 148.0, 0.0), 30.0, float(sanctum_d.get("top", 501.0))):
		stats["box_colliders"] += 1

	# 2. Ring Avenue Platform outside the Mirror Moat (`r_in = 418 m` out to `APO = 450.33 / cos(30°) = 520 m`, built as 6 hex-ring trapezoids so the Mirror Moat stays open water!)
	for i in range(6):
		var a0 := TAU * float(i) / 6.0
		var a1 := TAU * float(i + 1) / 6.0
		var trap: Array = [
			[cos(a0) * 483.0, sin(a0) * 483.0],
			[cos(a1) * 483.0, sin(a1) * 483.0],
			[cos(a1) * 525.0, sin(a1) * 525.0],
			[cos(a0) * 525.0, sin(a0) * 525.0],
		]
		if HeroCommon.add_convex_prism_collider(static_body, trap, -0.5, 4.0):
			stats["box_colliders"] += 1

	# 3. Six Great Hexagonal Courts (`y = 0..4.0 m`) + Barbican Platform Decks (`R ~ 750..858 m, y = 0..4.0 m`)
	for ct_v: Variant in (site_meta.get("courts", []) as Array):
		var ct: Dictionary = ct_v
		if HeroCommon.add_convex_prism_collider(static_body, ct.get("pts", []) as Array, -0.5, 4.0):
			stats["box_colliders"] += 1
		var cx := float(ct.get("cx", 0.0))
		var cz := float(ct.get("cz", 600.0))
		var dir := Vector2(cx, cz).normalized()
		if dir.length_squared() > 0.2:
			var nrm := Vector2(-dir.y, dir.x)
			var p_in := dir * 735.0
			var p_out := dir * 858.0
			var barb: Array = [
				[p_in.x - nrm.x * 86.0, p_in.y - nrm.y * 86.0],
				[p_in.x + nrm.x * 86.0, p_in.y + nrm.y * 86.0],
				[p_out.x + nrm.x * 34.0, p_out.y + nrm.y * 34.0],
				[p_out.x - nrm.x * 34.0, p_out.y - nrm.y * 34.0],
			]
			if HeroCommon.add_convex_prism_collider(static_body, barb, -0.5, 4.0):
				stats["box_colliders"] += 1

	# 4. Six Mirror Moat Ritual Islands (`y = 1.0..4.6 m`)
	for isl_v: Variant in (site_meta.get("islands", []) as Array):
		var isl: Dictionary = isl_v
		var ipts: Array = isl.get("pts", []) as Array
		if ipts.size() < 3:
			ipts = _regular_hex_pts(float(isl.get("cx", 0.0)), float(isl.get("cz", 0.0)), float(isl.get("R", 25.0)))
		if HeroCommon.add_convex_prism_collider(static_body, ipts, 0.8, float(isl.get("y", 4.6))):
			stats["box_colliders"] += 1

	# 5. All Mirror Moat Bridges, Outer Causeways & Approach Ramps
	for br_v: Variant in (site_meta.get("bridges", []) as Array):
		var br: Dictionary = br_v
		var bid := str(br.get("id", ""))
		var ba: Array = br["a"]
		var bb: Array = br["b"]
		var bw := float(br.get("w", 14.0))
		var by0 := float(br.get("y0", 4.0))
		if bid.ends_with(".ramp"):
			if HeroCommon.add_ramp_collider(
				static_body,
				Vector3(float(ba[0]), 4.0, float(ba[1])),
				Vector3(float(bb[0]), 0.0, float(bb[1])),
				bw, -0.5
			):
				stats["box_colliders"] += 1
		else:
			if HeroCommon.add_segment_box_collider(
				static_body,
				Vector2(float(ba[0]), float(ba[1])),
				Vector2(float(bb[0]), float(bb[1])),
				by0 - 1.2, by0, bw
			):
				stats["box_colliders"] += 1

	# 6. Terraces & Stairs (`add_ramp_collider`)
	for tr_v: Variant in (site_meta.get("terraces", []) as Array):
		var tr: Dictionary = tr_v
		var tpts := _regular_hex_pts(float(tr.get("cx", 0.0)), float(tr.get("cz", 0.0)), float(tr.get("R", 28.0)))
		if HeroCommon.add_convex_prism_collider(static_body, tpts, float(tr.get("y0", 4.0)), float(tr.get("y1", 6.5))):
			stats["box_colliders"] += 1
	for st_v: Variant in (site_meta.get("stairs", []) as Array):
		var st: Dictionary = st_v
		var sa: Array = st["a"]
		var sb: Array = st["b"]
		var p0 := Vector3(float(sa[0]), float(sa[2]), float(sa[1]))
		var p1 := Vector3(float(sb[0]), float(sb[2]), float(sb[1]))
		if HeroCommon.add_ramp_collider(static_body, p0, p1, float(st.get("w", 18.0)), minf(p0.y, p1.y) - 0.5):
			stats["box_colliders"] += 1

	# 7. All 18 Tiered Gatehouses (`outer`, `court`, `inner`) with Open Walkable Archways!
	for gt_v: Variant in (site_meta.get("gates", []) as Array):
		var gt: Dictionary = gt_v
		var gx := float(gt.get("x", 0.0))
		var gz := float(gt.get("z", 850.0))
		var gy0 := float(gt.get("y0", 4.0))
		var gyaw := atan2(gx, gz)
		stats["box_colliders"] += HeroCommon.add_gate_arch_colliders(
			static_body,
			Vector3(gx, gy0, gz),
			gyaw,
			float(gt.get("w", 34.0)),
			float(gt.get("d", 14.0)),
			float(gt.get("wall", 12.0)) + float(gt.get("rise", 9.0)),
			float(gt.get("archW", 10.0)),
			float(gt.get("archH", 12.0))
		)

	# 8. All 51 Star Halls, 54 Ministry/Court Ranges, Perimeter Walls & Corner Turrets
	for sh_v: Variant in (site_meta.get("stars", []) as Array):
		var sh: Dictionary = sh_v
		var sy0 := float(sh.get("base", 4.0))
		var sy1 := sy0 + float(sh.get("height", 24.0))
		stats["box_colliders"] += HeroCommon.add_star_prism_colliders(
			static_body, float(sh.get("cx", 0.0)), float(sh.get("cz", 0.0)),
			sh.get("footprint", []) as Array, sy0, sy1
		)
	for rg_v: Variant in (site_meta.get("ranges", []) as Array):
		var rg: Dictionary = rg_v
		var ry0 := float(rg.get("y0", 4.0))
		var rh := float(rg.get("h", 8.6))
		add_box_collider(
			Vector3(float(rg["cx"]), ry0 + rh * 0.5, float(rg["cz"])),
			Vector3(float(rg.get("len", 40.0)), rh, float(rg.get("depth", 12.0))),
			float(rg.get("rot", 0.0))
		)
	for wl_v: Variant in (site_meta.get("walls", []) as Array):
		var wl: Dictionary = wl_v
		var wa: Array = wl["a"]
		var wb: Array = wl["b"]
		var wy0 := float(wl.get("y0", 4.0))
		if HeroCommon.add_segment_box_collider(
			static_body, Vector2(float(wa[0]), float(wa[1])), Vector2(float(wb[0]), float(wb[1])),
			wy0, wy0 + float(wl.get("h", 12.0)), float(wl.get("t", 6.0))
		):
			stats["box_colliders"] += 1
	for tu_v: Variant in (site_meta.get("turrets", []) as Array):
		var tu: Dictionary = tu_v
		var cs := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = float(tu.get("r", 6.5))
		cyl.height = float(tu.get("h", 20.0))
		cs.shape = cyl
		cs.position = Vector3(float(tu["x"]), 4.0 + cyl.height * 0.5, float(tu["z"]))
		static_body.add_child(cs)
		stats["box_colliders"] += 1


func _plant_court_trees() -> void:
	var t_pts: Array = []
	var src: Array = site_meta.get("trees", []) as Array
	for i in range(src.size()):
		var tr: Dictionary = src[i]
		t_pts.append({
			"pos": Vector3(float(tr["x"]), float(tr["y"]), float(tr["z"])),
			"scale": clampf(float(tr.get("scale", 0.7)) * 1.4, 0.75, 1.5),
			"ry": float(i) * 2.11,
		})
	build_simple_trees(t_pts)


func _sync_time_of_day() -> void:
	if sky == null:
		return
	var h := float(sky.hour)
	if absf(h - _last_glow_hour) > 0.01:
		_last_glow_hour = h
		var nk := HeroCommon.update_night_glow(_night_targets, h, sky)
		for ol: OmniLight3D in _palace_lights:
			if ol != null:
				ol.light_energy = lerpf(0.0, 1.65, nk)


func _unhandled_input(ev: InputEvent) -> void:
	if HeroCommon.handle_hero_keys(self, ev, pois):
		_sync_time_of_day()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_sync_time_of_day()
	var extra := "Imperial Forbidden City (501 m Sanctum · 6 Hexagonal Courts · 51 Star Halls · bevel 9.0 cm)\nMirror Moat + Outer Moat · 18 Tiered Gates · Palace Lanterns · [1..6] Views · [T]/[ / ] Time"
	_tick_shots_and_cam(dt, "FORBIDDEN CITY · Imperial Hexagram & Sanctum", extra)
