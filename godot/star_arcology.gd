extends "res://xanadu/xa_scene_base.gd"
## Star Arcology — 12-Point Star Fort Arcology & Beveled Grand Star Atrium (`res://star_arcology.tscn`).
## Mounts `kits/star-arcology/` (`res://data/arcologies/star_arcology/star_arcology.glb`, `bevel_m = 0.095`,
## `packFormat: 2` `oct8` + `mipVariance` `tex/`):
##   - 12-point star fort plinth (`y = 4.0 m`) encircled by a carved Star Moat (`water_still.gdshader`) & walkable Star Gate causeway,
##   - 3 Processional Reflecting Pools (`y = 4.35 m`, `water_still.gdshader`), radial avenues, 38 star halls & terraced bastions,
##   - `KBuild` (`0.095 m` bevel) Grand Star Central Atrium Interior Hall & South Portal Vestibule with volumetric colliders (`0` trimesh!),
##   - Sky-coupled zero-night-glow atmosphere (`[T]` / `[`/`]` / `[N]`), clock-coupled window glow, `[1..6]` presets & WASD walk/fly.

const KBuild := preload("res://krator/kbuild.gd")
const HeroCommon := preload("res://krator/hero_arcology_common.gd")

const SA_GLB := "res://data/arcologies/star_arcology/star_arcology.glb"
const SA_JSON := "res://data/arcologies/star_arcology/star_arcology_site.json"
const BEVEL_M := 0.095
const MOAT_LEVEL := -0.45

var site_meta: Dictionary = {}
var arcology_holder: Node3D = null
var atrium_root: Node3D = null
var pois: Array = []
var _night_targets: Array = []
var _last_glow_hour := -99.0


func _star_moat_radius(ang: float) -> float:
	# Mirrors the 12-point star fort outline (`n = 12, R = 640, r = 545, rot = PI/2 - PI/12`)
	var n := 12.0
	var rot := PI * 0.5 - PI / 12.0
	var u := fposmod((ang - rot) * n / TAU, 1.0)
	var tri := 1.0 - absf(u * 2.0 - 1.0)
	return lerpf(640.0, 545.0, tri)


func _sa_ground_h(x: float, z: float) -> float:
	var r := Vector2(x, z).length()
	if r < 525.0:
		return -0.15
	# Walkable South Star Gate causeway (`|x| <= 26 m, z in [535..735]`) bridging the Star Moat cleanly at y = 0.0 m
	var on_causeway := (z > 520.0 and z < 738.0 and absf(x) < 28.0)
	var causeway_k := 0.0
	if on_causeway:
		causeway_k = (1.0 - smoothstep(20.0, 28.0, absf(x))) * (1.0 - smoothstep(720.0, 738.0, z))
	var fort_r := _star_moat_radius(atan2(z, x))
	var moat_in := fort_r + 6.0
	var moat_out := fort_r + 64.0
	var h_base := 0.0
	if r > 740.0:
		var t := clampf((r - 740.0) / 520.0, 0.0, 1.0)
		h_base = smoothstep(0.0, 1.0, t) * (12.0 + 9.0 * sin(x * 0.0042) * cos(z * 0.0039))
	if r >= moat_in and r <= moat_out:
		var u := (r - moat_in) / maxf(1.0, moat_out - moat_in)
		var trench := sin(clampf(u, 0.0, 1.0) * PI)
		var moat_y := lerpf(0.0, -3.4, smoothstep(0.0, 0.32, trench))
		return lerpf(moat_y, 0.05, causeway_k)
	return lerpf(h_base, 0.05, causeway_k)


func _ready() -> void:
	_parse_base_cli()
	var doc: Variant = KData.read_json(SA_JSON)
	if doc is Dictionary:
		site_meta = doc as Dictionary

	_setup_sky_and_roots(Vector2(620.0, 1180.0), 1.18, 10.4, 1400.0)
	HeroCommon.enforce_zero_night_glow(sky)
	_setup_player_and_camera()
	cam.cull_mask = 0xFFFFF
	cam.far = 22000.0

	build_heightfield_terrain(225, 10.0, Callable(self, "_sa_ground_h"), "rift-floor", MOAT_LEVEL, {
		"verdure": 0.22,
		"desert_variety": 0.32,
		"ground_tint": Vector3(0.36, 0.37, 0.39),
	})

	_mount_star_arcology()
	_build_water_bodies()
	_build_grand_star_atrium_hall()
	_build_volumetric_colliders()
	_plant_garden_trees()

	_night_targets = HeroCommon.collect_night_glow_targets(world_root, Color(0.45, 0.88, 1.0))
	_sync_time_of_day()

	pois = [
		{"label": "1 · South Star Gate & Moat Vista", "eye": Vector3(290.0, 118.0, 940.0), "target": Vector3(0.0, 68.0, 40.0)},
		{"label": "2 · Walk Star Gate Causeway & Pools", "walk": true, "walk_pos": Vector3(0.0, 0.45, 625.0), "yaw_deg": 0.0},
		{"label": "3 · Processional Reflecting Pools", "eye": Vector3(14.0, 14.5, 535.0), "target": Vector3(0.0, 48.0, 165.0)},
		{"label": "4 · Walk Grand Star Central Atrium Hall", "walk": true, "walk_pos": Vector3(0.0, 6.45, 28.0), "yaw_deg": 0.0},
		{"label": "5 · Grand Star 5-Tier Folded Roofs", "eye": Vector3(178.0, 148.0, 252.0), "target": Vector3(0.0, 108.0, 0.0)},
		{"label": "6 · East Chevron Spine & Bastion Moat", "eye": Vector3(635.0, 74.0, 195.0), "target": Vector3(375.0, 18.0, 0.0)},
	]
	_setup_standard_hud(pois)
	_apply_cli_view_or_batch(Vector2(0.0, 625.0), 0.0)
	if walk_mode and _cli_walk.x == INF and not _cli_has_eye:
		_place_walker(0.0, 625.0, 0.45)


func _mount_star_arcology() -> void:
	arcology_holder = Node3D.new()
	arcology_holder.name = "StarArcologyMegastructure"
	var built := KratorGltf.build(SA_GLB, BEVEL_M)
	built.name = "Model"
	arcology_holder.add_child(built)
	town_root.add_child(arcology_holder)


func _build_water_bodies() -> void:
	# 1. 12-Point Star Moat surrounding the outer star fort (`y = MOAT_LEVEL`, `water_still.gdshader`)
	var outer_pts: Array = []
	var inner_pts: Array = []
	var segs := 96
	for i in range(segs):
		var a := TAU * float(i) / float(segs)
		var fr := _star_moat_radius(a)
		outer_pts.append([cos(a) * (fr + 66.0), sin(a) * (fr + 66.0)])
		inner_pts.append([cos(a) * (fr + 4.0), sin(a) * (fr + 4.0)])
	HeroCommon.build_moat_ring_water(water_root, "StarFortMoatWater", outer_pts, inner_pts, MOAT_LEVEL, Vector3(0.016, 0.052, 0.072), 0.055)

	# 2. Three Processional Reflecting Pools down the South Axis (`y = 4.35 m`, `water_still.gdshader`)
	var pools_arr: Array = site_meta.get("pools", []) as Array
	for pi in range(pools_arr.size()):
		var pl: Dictionary = pools_arr[pi]
		var x0 := float(pl.get("x0", -9.0))
		var x1 := float(pl.get("x1", 9.0))
		var z0 := float(pl.get("z0", 290.0))
		var z1 := float(pl.get("z1", 355.0))
		var lvl := float(pl.get("level", 4.35))
		add_water_plane("ReflectingPool_%d" % pi, Vector3((x0 + x1) * 0.5, lvl, (z0 + z1) * 0.5), Vector2(x1 - x0, z1 - z0), Vector3(0.018, 0.064, 0.082), 0.045)


func _build_grand_star_atrium_hall() -> void:
	# Walkable KBuild beveled Grand Star Central Atrium Interior Hall & South Causeway Bridge (`bevel_m = 0.095`)
	var raw_pal := XaPbrMaterials.get_palette()
	var mats := {}
	for k: Variant in raw_pal.keys():
		if raw_pal[k] is Material:
			mats[str(k)] = KratorKmat.beveled(raw_pal[k] as Material, BEVEL_M)

	var B := KBuild.new()
	# 1. Beveled Star Gate South Causeway Bridge across the Star Moat (`z = 567..618, y = 0.08 m`)
	B.box_bevel("ashlar_plinth", Vector3(0.0, -0.85, 593.0), Vector3(26.0, 1.9, 54.0), 0.12, 0.0, true)
	B.box_bevel("marble_floor", Vector3(0.0, 0.12, 593.0), Vector3(23.6, 0.10, 52.0), 0.05, 0.0, false)
	for sx: float in [-1.0, 1.0]:
		B.box_bevel("slate_wall", Vector3(sx * 12.4, 0.62, 593.0), Vector3(0.85, 1.05, 52.0), 0.08, 0.0, true)
		B.box_bevel("gold_trim", Vector3(sx * 12.4, 1.22, 593.0), Vector3(1.02, 0.22, 52.4), 0.05, 0.0, false)
		for pi in range(4):
			var pz := 572.0 + float(pi) * 14.0
			B.box_bevel("ancient_white", Vector3(sx * 12.4, 1.65, pz), Vector3(1.35, 1.2, 1.35), 0.08, 0.0, false)
			B.box_bevel("moonglass", Vector3(sx * 12.4, 2.45, pz), Vector3(0.75, 0.55, 0.75), 0.05, 0.0, false)

	# 2. Grand Star Central Atrium Rotunda (`cx = 0, cz = 0, y_floor = 6.0 m`, 8-fold radial piers, mezzanine & holo-orrery dais)
	var base_y := 6.0
	var r_atrium := 52.0
	var mez_y := base_y + 8.6
	var vault_y := base_y + 21.5

	# Polished octagonal marble & gold-inlaid atrium floor plate
	var oct_pts: Array = []
	for i in range(8):
		var a := TAU * float(i) / 8.0 + PI / 8.0
		oct_pts.append(Vector2(cos(a) * r_atrium, sin(a) * r_atrium))
	B.prism("marble_floor", oct_pts, base_y - 0.35, base_y + 0.04, true, "marble_floor")

	# South Portal Processional Gallery linking South Chevron Doors (`z = 148 m`) into the Central Atrium (`z = 48 m`)
	B.box_bevel("marble_floor", Vector3(0.0, base_y - 0.16, 98.0), Vector3(24.0, 0.38, 102.0), 0.08, 0.0, true)
	for gi in range(7):
		var gz := 56.0 + float(gi) * 14.0
		for sx: float in [-1.0, 1.0]:
			B.box_bevel("ancient_white", Vector3(sx * 10.6, base_y + 5.2, gz), Vector3(1.65, 10.4, 1.85), 0.10, 0.0, true)
			B.box_bevel("gold_trim", Vector3(sx * 10.6, base_y + 10.55, gz), Vector3(2.05, 0.48, 2.25), 0.07, 0.0, false)
			B.box_bevel("moonglass", Vector3(sx * 9.65, base_y + 5.6, gz), Vector3(0.18, 6.8, 0.62), 0.04, 0.0, false)
		B.box_bevel("bronze_trim", Vector3(0.0, base_y + 11.0, gz), Vector3(23.0, 0.75, 1.55), 0.08, 0.0, false)

	# Eight Monumental Beveled Ferrocrete Atrium Piers + Coffered Mezzanine Gallery Ring (`y = 14.6 m`)
	for i in range(8):
		var a := TAU * float(i) / 8.0 + PI / 8.0
		var px := cos(a) * 38.0
		var pz := sin(a) * 38.0
		B.box_bevel("ancient_white", Vector3(px, base_y + 10.6, pz), Vector3(3.2, 21.2, 3.8), 0.12, -a, true)
		B.box_bevel("gold_trim", Vector3(px, mez_y - 0.35, pz), Vector3(3.65, 0.72, 4.25), 0.08, -a, false)
		B.box_bevel("moonglass", Vector3(cos(a) * 36.1, base_y + 10.4, sin(a) * 36.1), Vector3(0.32, 16.5, 0.95), 0.05, -a, false)

	# Walkable Octagonal Mezzanine Ring (`r_in = 28, r_out = 43, y = mez_y`) + Twin Grand Ramps from Atrium Floor
	B.shell("ancient_white", 0.0, 0.0, mez_y - 0.75, mez_y, 43.0, 43.0, 28.0, 28.0, 16, PI * 0.5, 0.28, true, true)
	B.shell("gold_trim", 0.0, 0.0, mez_y, mez_y + 1.05, 28.55, 28.55, 28.0, 28.0, 16, PI * 0.5, 0.32, true, true)
	for sx: float in [-1.0, 1.0]:
		B.ramp_solid("ancient_white", Vector3(sx * 24.5, base_y, 26.0), Vector3(sx * 32.5, mez_y, -2.0), 4.2, base_y - 0.3, 0.95, "gold_trim", true)

	# Coffered Star Atrium Vault Ring & Lit Cyan/Moonglass Oculus Crown (`y = vault_y`)
	B.shell("slate_wall", 0.0, 0.0, vault_y - 2.4, vault_y, 44.0, 40.0, 16.0, 14.0, 16, 0.0, 0.0, false, true)
	B.shell("gold_trim", 0.0, 0.0, vault_y - 2.6, vault_y - 1.8, 16.4, 16.2, 13.8, 13.8, 16, 0.0, 0.0, false, true)
	B.cone("moonglass", 0.0, 0.0, vault_y - 1.8, vault_y + 1.6, 14.0, 0.4, 16, true, false, false)

	# Central Grand Star Holo-Orrery Dais (`r = 8.4 m` stepped octagonal plinth + cyan/gold spire crystal)
	var dais_pts: Array = []
	for i in range(8):
		var a := TAU * float(i) / 8.0
		dais_pts.append(Vector2(cos(a) * 8.2, sin(a) * 8.2))
	B.prism("marble_black", dais_pts, base_y, base_y + 0.72, true, "gold_trim")
	B.cone("bronze_trim", 0.0, 0.0, base_y + 0.72, base_y + 2.15, 3.4, 2.2, 16, true, false, true)
	B.cone("moonglass", 0.0, 0.0, base_y + 2.15, base_y + 6.4, 1.45, 0.12, 8, true, false, false)

	atrium_root = B.commit(interiors_root, mats, "GrandStarAtriumHall", true, BEVEL_M)


func _build_volumetric_colliders() -> void:
	# 1. Outer 12-point Star Fort Plinth (`y = 0..4 m`) & Inner 8-point Grand Star Terrace (`y = 4..6 m`)
	for pl_v: Variant in (site_meta.get("plinths", []) as Array):
		var pl: Dictionary = pl_v
		var n_added := HeroCommon.add_star_prism_colliders(
			static_body, 0.0, 0.0, pl.get("pts", []) as Array,
			float(pl.get("y0", 0.0)) - 1.0, float(pl.get("y1", 4.0))
		)
		stats["box_colliders"] += n_added

	# 2. Gate Stair (`y = 0 -> 4 m`) & Grand Terrace Stair (`y = 4 -> 6 m`) as smooth walkable convex wedges
	for st_v: Variant in (site_meta.get("stairs", []) as Array):
		var st: Dictionary = st_v
		var a: Array = st.get("a", [0.0, 567.0, 0.0])
		var b: Array = st.get("b", [0.0, 551.0, 4.0])
		var p0 := Vector3(float(a[0]), float(a[2]), float(a[1]))
		var p1 := Vector3(float(b[0]), float(b[2]), float(b[1]))
		if HeroCommon.add_ramp_collider(static_body, p0, p1, float(st.get("w", 22.0)), minf(p0.y, p1.y) - 0.5):
			stats["box_colliders"] += 1

	# 3. Walkable Star Gate (`z = 545`) & Grand Star South Portal (`z = 176`) arch piers + upper lintels
	for gk: String in ["gate", "portal"]:
		if site_meta.get(gk) is Dictionary:
			var gd: Dictionary = site_meta[gk]
			var gy0 := float(gd.get("y0", 0.0))
			var tot_h := float(gd.get("wall", 20.0)) + float(gd.get("rise", 20.0))
			stats["box_colliders"] += HeroCommon.add_gate_arch_colliders(
				static_body,
				Vector3(float(gd.get("x", 0.0)), gy0, float(gd.get("z", 545.0))),
				0.0,
				float(gd.get("w", 56.0)),
				float(gd.get("d", 14.0)),
				tot_h,
				float(gd.get("archW", 16.0)),
				float(gd.get("archH", 20.0))
			)

	# 4. Fort Parapet Wall Segments & 12 Tip Bastion Turrets
	if site_meta.get("fort") is Dictionary:
		var fd: Dictionary = site_meta["fort"]
		for seg_v: Variant in (fd.get("segments", []) as Array):
			var seg: Dictionary = seg_v
			var sa: Array = seg["a"]
			var sb: Array = seg["b"]
			if HeroCommon.add_segment_box_collider(
				static_body, Vector2(float(sa[0]), float(sa[1])), Vector2(float(sb[0]), float(sb[1])),
				float(seg.get("y0", 4.0)), float(seg.get("y1", 10.0)), float(seg.get("t", 4.0))
			):
				stats["box_colliders"] += 1
		for tr_v: Variant in (fd.get("turrets", []) as Array):
			var tr: Dictionary = tr_v
			var cs := CollisionShape3D.new()
			var cyl := CylinderShape3D.new()
			cyl.radius = float(tr.get("r", 5.5))
			cyl.height = float(tr.get("h", 18.0))
			cs.shape = cyl
			cs.position = Vector3(float(tr["x"]), 4.0 + cyl.height * 0.5, float(tr["z"]))
			static_body.add_child(cs)
			stats["box_colliders"] += 1

	# 5. All 38 Star Halls: non-grand stars get solid volumetric star-tier prisms;
	#    Grand Star (`sa.grand`) gets perimeter wall segments with the south chevron portal left open for interior entry!
	for st_v: Variant in (site_meta.get("stars", []) as Array):
		var st_d: Dictionary = st_v
		var sid := str(st_d.get("id", ""))
		var cx := float(st_d.get("cx", 0.0))
		var cz := float(st_d.get("cz", 0.0))
		if sid == "sa.grand":
			var fp: Array = st_d.get("footprint", [])
			var m := fp.size()
			for ei in range(m):
				# Leave south-tip chevron edges (0 and m-1) open so the South Portal gallery walks straight into the Atrium!
				if ei == 0 or ei == m - 1:
					continue
				var pa: Array = fp[ei]
				var pb: Array = fp[(ei + 1) % m]
				if HeroCommon.add_segment_box_collider(
					static_body, Vector2(float(pa[0]), float(pa[1])), Vector2(float(pb[0]), float(pb[1])),
					6.0, 18.0, 1.4
				):
					stats["box_colliders"] += 1
			# Upper Grand Star tiers (`k >= 1`, `y >= 36 m`) above the Atrium vault
			var g_tiers: Array = st_d.get("tiers", [])
			for tk in range(1, g_tiers.size()):
				var td: Dictionary = g_tiers[tk]
				stats["box_colliders"] += HeroCommon.add_star_prism_colliders(
					static_body, cx, cz, td.get("pts", []) as Array,
					maxf(28.5, float(td.get("y0", 42.0))), float(td.get("topY", 66.0))
				)
		else:
			for td_v: Variant in (st_d.get("tiers", []) as Array):
				var td2: Dictionary = td_v
				stats["box_colliders"] += HeroCommon.add_star_prism_colliders(
					static_body, cx, cz, td2.get("pts", []) as Array,
					float(td2.get("y0", 4.0)), float(td2.get("topY", 16.0))
				)


func _plant_garden_trees() -> void:
	var t_pts: Array = []
	var src: Array = site_meta.get("trees", []) as Array
	for i in range(src.size()):
		var tr: Dictionary = src[i]
		t_pts.append({
			"pos": Vector3(float(tr["x"]), float(tr["y"]), float(tr["z"])),
			"scale": clampf(float(tr.get("scale", 0.55)) * 1.6, 0.75, 1.45),
			"ry": float(i) * 1.73,
		})
	build_simple_trees(t_pts)


func _sync_time_of_day() -> void:
	if sky == null:
		return
	var h := float(sky.hour)
	if absf(h - _last_glow_hour) > 0.01:
		_last_glow_hour = h
		HeroCommon.update_night_glow(_night_targets, h, sky)


func _unhandled_input(ev: InputEvent) -> void:
	if HeroCommon.handle_hero_keys(self, ev, pois):
		_sync_time_of_day()
		return
	super._unhandled_input(ev)


func _physics_process(dt: float) -> void:
	_physics_step_walker(dt)


func _process(dt: float) -> void:
	_sync_time_of_day()
	var slots: Dictionary = site_meta.get("slots", {}) as Dictionary
	var extra := "Star Arcology (12-Point Star Fort · 38 Star Halls · Grand Star 200 m · bevel 9.5 cm)\nStar Moat + 3 Reflecting Pools · Grand Star Atrium Hall · [1..6] Views · [T]/[ / ] Time"
	if slots.has("capacityPopulation"):
		extra = "Star Arcology (12-Point Star Fort · 38 Star Halls · Pop %d · bevel 9.5 cm)\nStar Moat + 3 Reflecting Pools · Grand Star Atrium · [1..6] Views · [T]/[ / ] Time" % int(slots["capacityPopulation"])
	_tick_shots_and_cam(dt, "STAR ARCOLOGY · 12-Point Star Fort & Grand Star", extra)
