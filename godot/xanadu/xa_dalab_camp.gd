extends RefCounted
## Grōv-Kāmp — The Dalab Genepriests' Expedition Camp at Godshearth (`settlements/dalab-camp/PLAN.md`).
## Sited at `px [835, 1390]` (`+3,688 m`), on the cool subalpine steppe margin 4.5 km south of the Hearths Grove
## (`station 2`, `ventgrove`, `+3,740 m`).
## Shared by the standalone scene (`res://dalab_camp.tscn` / `res://dalab_camp.gd`) and the open-world mount
## (`res://xanadu/xa_godshearth_camps_mount.gd` -> `mount_dalab_camp(parent, height_fn)`):
##   - Real scale-model 5.1 Godshearth relief (`+3,688.1 m` at camp center, grading north into the geothermal Hearths Grove
##     with `GhHearthFlora` 5-stage Climax Hearths + `GhStationLook` warm discs & steam plumes, and south toward the basin);
##   - Strict Thermal Keep-Out: every tent, store, drying frame, God's post, seep, cookfire, and bedroll sits on cool
##     ground strictly outside all `>= 26 °C` warm thermal discs (`dist > disc_radius + footprint_r + margin`);
##   - Zero Dalab cultural taboos: ZERO nephrite or iron excess — built of Dalab rammed earth, mountain stone, carved timber,
##     reed-mat shade racks, carved `DalabGodsPost` + `dalab_post` / `dalab_granaries` / `dalab_banners` / `dalab_hut_c`,
##     `tn-dress-dalab` genepriest pavilions, and plain canvas Thalaba hired-hand tents;
##   - Seasonal Schedule (`"summer"` default = `40` people: `6` Dalab genepriests + `34` Thalaba hired hands;
##     `"winter"` = `0` people: tents struck to stone guy-rings, shuttered permanent Seed Store, bare drying frames,
##     and carved God's post standing in frost).

const KBuild := preload("res://krator/kbuild.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const GhHearthFlora := preload("res://godshearth/gh_hearth_flora.gd")
const GhStationLook := preload("res://godshearth/gh_station_look.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const PrismaticSpringShader := preload("res://shaders/gh_prismatic_spring.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const KSimNames := preload("res://krator/ksim_names.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

const SITE_PX := Vector2(835.0, 1390.0)
const SPHERE_ORIGIN := Vector2(-238970.0, -81027.3)
const DATUM_M := 3688.1
const GRID_N := 257
const GRID_CELL := 4.0
const GRID_HALF := 512.0

const KIT_DIR_PRIMARY := "res://data/dalab_camp/kits"
const KIT_DIR_FALLBACK := "res://data/kits"

# Real Scale-Model 5.1 5x5 elevation patch around px [835, 1390] (metres ASL; step 260 m in camp scene frame so north grove
# grade +3,688 -> +3,735 m and south basin grade +3,688 -> +3,658 m enter the 1,024 m window).
const SCALE_GRID_STEP := 256.0
const SCALE_H_5X5 := [
	[3754.5, 3710.7, 3735.5, 3740.1, 3734.6],
	[3700.3, 3698.5, 3725.1, 3734.6, 3722.9],
	[3692.2, 3682.2, 3688.1, 3695.3, 3680.9],
	[3686.8, 3675.5, 3667.3, 3661.9, 3658.8],
	[3681.3, 3667.8, 3657.8, 3652.4, 3650.2],
]

# North Hearths Grove geothermal warm thermal discs (>= 26 °C warm soil discs + boiling pools in the north sector z <= -96 m).
# Camp ring and all buildings sit in z in [-34 .. +78], strictly > 35 m clear of every warm disc rim!
const WARM_DISCS := [
	{"id": "grove_disc_0", "x": -44.0, "z": -122.0, "pool_r": 12.5, "warm_r": 28.0, "core_t": 64.0, "kind": "prismatic"},
	{"id": "grove_disc_1", "x": 28.0,  "z": -114.0, "pool_r": 10.5, "warm_r": 25.0, "core_t": 58.0, "kind": "prismatic"},
	{"id": "grove_disc_2", "x": -96.0, "z": -156.0, "pool_r": 11.0, "warm_r": 26.0, "core_t": 52.0, "kind": "pool"},
	{"id": "grove_disc_3", "x": 82.0,  "z": -148.0, "pool_r": 13.0, "warm_r": 29.0, "core_t": 61.0, "kind": "prismatic"},
	{"id": "grove_disc_4", "x": -6.0,  "z": -176.0, "pool_r": 16.5, "warm_r": 34.0, "core_t": 68.0, "kind": "prismatic"},
]

# Permanent Dalab kit lots (standing year-round)
const PERMANENT_KIT_LOTS := [
	{"id": "dalab_seed_baskets", "kit": "dalab", "key": "dalab_granaries", "v": 0, "x": -16.5, "z": 6.5,  "ry": 0.0,  "w": 17.0, "d": 14.0, "h": 8.0, "role": "seed_granary", "collide": true},
	{"id": "dalab_wax_hut",      "kit": "dalab", "key": "dalab_hut_c",     "v": 0, "x": 16.5,  "z": 6.5,  "ry": -0.4, "w": 12.0, "d": 12.0, "h": 7.0, "role": "specimen_hut", "collide": true},
	{"id": "dalab_gate_banners", "kit": "dalab", "key": "dalab_banners",   "v": 0, "x": 17.5,  "z": 39.5, "ry": 0.55, "w": 10.0, "d": 2.0,  "h": 8.0, "role": "gate_banners", "collide": true},
	{"id": "dalab_waypost",      "kit": "dalab", "key": "dalab_post",      "v": 0, "x": 58.0,  "z": 60.0, "ry": 0.45, "w": 36.0, "d": 36.0, "h": 5.0, "role": "waypost",      "collide": false},
]

# Shaded Drying & Pressing Frames around the central Seed Store work yard (standing year-round; laden in summer, bare in winter)
const DRYING_FRAME_SPECS := [
	{"id": "dry_frame_0", "x": -9.5, "z": -6.5, "ry": 0.15,  "w": 5.4, "d": 2.6},
	{"id": "dry_frame_1", "x": 0.0,  "z": -8.0, "ry": 0.0,   "w": 5.8, "d": 2.6},
	{"id": "dry_frame_2", "x": 9.5,  "z": -6.5, "ry": -0.15, "w": 5.4, "d": 2.6},
	{"id": "dry_frame_3", "x": -9.0, "z": 17.5, "ry": 0.25,  "w": 5.2, "d": 2.5},
	{"id": "dry_frame_4", "x": 9.5,  "z": 17.5, "ry": -0.25, "w": 5.2, "d": 2.5},
	{"id": "dry_frame_5", "x": -22.5,"z": 19.5, "ry": 0.85,  "w": 5.0, "d": 2.5},
]

class GroveSampler extends "res://krator/biome_testbed_sampler.gd":
	var h_fn: Callable = Callable()

	func terrain_h(x: float, z: float) -> float:
		if h_fn.is_valid():
			return float(h_fn.call(x, z))
		return DATUM_M

	func water_h(_x: float, _z: float) -> float:
		return -1e9

	func slope(x: float, z: float) -> float:
		var e: float = 2.0
		var dx: float = (terrain_h(x + e, z) - terrain_h(x - e, z)) / (2.0 * e)
		var dz: float = (terrain_h(x, z + e) - terrain_h(x, z - e)) / (2.0 * e)
		return sqrt(dx * dx + dz * dz)

	func terrain_normal(x: float, z: float, step_m: float = 2.0) -> Vector3:
		var hl: float = terrain_h(x - step_m, z)
		var hr: float = terrain_h(x + step_m, z)
		var hd: float = terrain_h(x, z - step_m)
		var hu: float = terrain_h(x, z + step_m)
		return Vector3(hl - hr, 2.0 * step_m, hd - hu).normalized()


var season: String = "summer"
var enable_crowd: bool = true
var pads: Array = []                   # [{x, z, rx, rz, ry, y}] graded flat pads
var tent_specs: Array = []             # [{id, kit, key, x, z, ry, w, d, h, role, pad_r}]
var structure_records: Array = []      # every tent, store, drying frame, post, seep, hearth & bedroll with position & radius
var warm_disc_records: Array = []
var citizens: Array = []               # live simulated expedition roster (40 in summer, 0 in winter)
var stats: Dictionary = {}

var camp_root: Node3D = null
var permanent_root: Node3D = null
var seasonal_tents_root: Node3D = null
var tent_colliders_body: StaticBody3D = null
var drying_summer_root: Node3D = null
var seed_store_shutters: Node3D = null
var seed_store_awning: Node3D = null
var hearth_summer_fire: Node3D = null
var winter_frost_root: Node3D = null
var grove_root: Node3D = null
var people_holder: Node3D = null
var crowd: Node3D = null

var _h_fn: Callable = Callable()
var _ext_terrain: bool = false
var _mats: Dictionary = {}
var _tex_cache: Dictionary = {}
var _crease_cache: Dictionary = {}
var _flora_protos: Dictionary = {}
var _flora_by_species: Dictionary = {}
var _sim_time: float = 0.0


func _init() -> void:
	_build_tent_ring_specs()
	_build_pads()


func _kit_dir_for(kit_id: String) -> String:
	var p: String = "%s/%s.glb" % [KIT_DIR_PRIMARY, kit_id]
	if FileAccess.file_exists(p):
		return KIT_DIR_PRIMARY
	return KIT_DIR_FALLBACK


func _build_tent_ring_specs() -> void:
	tent_specs.clear()
	# 1. Inner North Arc facing the Hearths Grove: 6 `tn-dress-dalab` Dalab Genepriest Pavilions
	# Arc centered on (0, 8), r = 26.5 m, angles in [-142 deg .. -38 deg] (north arc, z ~ -8 .. -18 m, facing -z grove!)
	var inner_cx: float = 0.0
	var inner_cz: float = 8.0
	var inner_r: float = 26.5
	for i: int in range(6):
		var t: float = float(i) / 5.0
		var ang: float = deg_to_rad(lerpf(-145.0, -35.0, t))
		var tx: float = inner_cx + cos(ang) * inner_r
		var tz: float = inner_cz + sin(ang) * inner_r
		# Face inward/north-ward nicely without overlapping neighbors (spacing ~9.8 m > 9.5 m marquee width)
		var ry: float = atan2(inner_cx - tx, inner_cz - tz)
		tent_specs.append({
			"id": "priest_pavilion_%d" % i,
			"kit": "tents",
			"key": "tn-dress-dalab",
			"v": 0,
			"x": tx,
			"z": tz,
			"ry": ry,
			"w": 9.5,
			"d": 9.5,
			"h": 5.1,
			"pad_r": 6.4,
			"role": "genepriest_pavilion",
		})

	# 2. Outer Arc (West, South-West, South, East — leaving SE entry gap around +45 deg open!):
	# 12 plain canvas/felt Thalaba hired-hand tents housing all 34 hired men + mess/shade awnings
	var outer_defs: Array = [
		[-168.0, "tn-ridge-m",    7.6, 8.4, 3.45, "hired_tent"],
		[-148.0, "tn-bell-m",    10.5,10.5, 4.80, "hired_tent"],
		[ 188.0, "tn-ridge-m",    7.6, 8.4, 3.45, "hired_tent"],
		[ 166.0, "tn-ridge-s",    6.6, 6.8, 3.05, "hired_tent"],
		[ 144.0, "tn-bell-m",    10.5,10.5, 4.80, "hired_tent"],
		[ 122.0, "tn-roundend-m",11.2, 7.4, 3.50, "mess_tent"],
		[  98.0, "tn-ridge-m",    7.6, 8.4, 3.45, "hired_tent"],
		[  76.0, "tn-ridge-s",    6.6, 6.8, 3.05, "hired_tent"],
		# SE gate gap at ~48 deg left wide open for Dalab God's Post & Kāmp track!
		[  18.0, "tn-ridge-m",    7.6, 8.4, 3.45, "hired_tent"],
		[  -2.0, "tn-bell-m",    10.5,10.5, 4.80, "hired_tent"],
		[ -20.0, "tn-ridge-s",    6.6, 6.8, 3.05, "hired_tent"],
		[ 110.0, "tn-awning-m",   5.4, 5.0, 2.80, "cook_awning"],
	]
	for j: int in range(outer_defs.size()):
		var od: Array = outer_defs[j] as Array
		var ang_deg: float = float(od[0])
		var key_s: String = str(od[1])
		var tw: float = float(od[2])
		var td: float = float(od[3])
		var th: float = float(od[4])
		var rl: String = str(od[5])
		var rad_o: float = 28.0 if rl == "cook_awning" else 40.5
		var ang_r: float = deg_to_rad(ang_deg)
		var ox: float = inner_cx + cos(ang_r) * rad_o
		var oz: float = inner_cz + sin(ang_r) * rad_o
		var ory: float = atan2(inner_cx - ox, inner_cz - oz)
		tent_specs.append({
			"id": "hand_tent_%02d" % j,
			"kit": "tents",
			"key": key_s,
			"v": 0,
			"x": ox,
			"z": oz,
			"ry": ory,
			"w": tw,
			"d": td,
			"h": th,
			"pad_r": maxf(tw, td) * 0.56 + 0.8,
			"role": rl,
		})


func _raw_scale_height(x: float, z: float) -> float:
	var gx: float = clampf(x / SCALE_GRID_STEP + 2.0, 0.0, 4.0)
	var gz: float = clampf(z / SCALE_GRID_STEP + 2.0, 0.0, 4.0)
	var ix: int = clampi(int(floor(gx)), 0, 3)
	var iz: int = clampi(int(floor(gz)), 0, 3)
	var tx: float = gx - float(ix)
	var tz: float = gz - float(iz)
	var r0: Array = SCALE_H_5X5[iz] as Array
	var r1: Array = SCALE_H_5X5[iz + 1] as Array
	var h00: float = float(r0[ix])
	var h10: float = float(r0[ix + 1])
	var h01: float = float(r1[ix])
	var h11: float = float(r1[ix + 1])
	var base: float = lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)
	# Subalpine frost-steppe micro-undulation, damped inside the camp bench and warm pool discs
	var n1: float = SamplerScript.vnoise2(x * 0.014 + 3.1, z * 0.014 - 1.9, 7301) - 0.5
	var n2: float = SamplerScript.vnoise2(x * 0.042 - 0.7, z * 0.042 + 2.3, 7307) - 0.5
	var camp_d: float = Vector2(x, z - 10.0).length()
	var damp: float = smoothstep(50.0, 96.0, camp_d)
	var h: float = base + (n1 * 2.4 + n2 * 0.65) * damp
	# Graded flat camp meadow across the tent ring (r <= 48 m around (0, 10)), easing smoothly into subalpine slope
	var bench_w: float = 1.0 - smoothstep(48.0, 92.0, camp_d)
	h = lerpf(h, DATUM_M - 0.35, bench_w)
	return h


func _build_pads() -> void:
	pads.clear()
	# Central Seed Store & Drying Yard terrace
	pads.append({"x": 0.0, "z": 6.0, "rx": 14.0, "rz": 16.5, "ry": 0.0, "y": _raw_scale_height(0.0, 6.0)})
	# Permanent Dalab kit lots
	for L_v: Variant in PERMANENT_KIT_LOTS:
		var L: Dictionary = L_v as Dictionary
		var lx: float = float(L["x"])
		var lz: float = float(L["z"])
		pads.append({
			"x": lx,
			"z": lz,
			"rx": float(L["w"]) * 0.55 + 1.5,
			"rz": float(L["d"]) * 0.55 + 1.5,
			"ry": float(L["ry"]),
			"y": _raw_scale_height(lx, lz),
		})
	# Cooled spring seep, central cookfire hearth, SE God's Post & pack-frame rack
	for sp_v: Variant in [
		[33.0, -4.0, 6.5, 6.5],
		[0.0, 21.5, 6.0, 6.0],
		[23.5, 37.5, 6.0, 6.0],
		[30.5, 35.5, 4.5, 4.5],
	]:
		var sp: Array = sp_v as Array
		var px: float = float(sp[0])
		var pz: float = float(sp[1])
		pads.append({"x": px, "z": pz, "rx": float(sp[2]), "rz": float(sp[3]), "ry": 0.0, "y": _raw_scale_height(px, pz)})
	# Tent ring pads
	for T_v: Variant in tent_specs:
		var T: Dictionary = T_v as Dictionary
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		var pr: float = float(T["pad_r"])
		pads.append({"x": tx, "z": tz, "rx": pr, "rz": pr, "ry": float(T["ry"]), "y": _raw_scale_height(tx, tz)})
	# North warm discs leveled gently so pool rims never overhang
	for D_v: Variant in WARM_DISCS:
		var D: Dictionary = D_v as Dictionary
		var dx: float = float(D["x"])
		var dz: float = float(D["z"])
		var pr2: float = float(D["pool_r"]) + 3.0
		pads.append({"x": dx, "z": dz, "rx": pr2, "rz": pr2, "ry": 0.0, "y": _raw_scale_height(dx, dz)})


func height_at(x: float, z: float) -> float:
	var h: float = _raw_scale_height(x, z)
	for P_v: Variant in pads:
		var P: Dictionary = P_v as Dictionary
		var dx: float = x - float(P["x"])
		var dz: float = z - float(P["z"])
		var ry: float = float(P["ry"])
		var ca: float = cos(ry)
		var sa: float = sin(ry)
		var u: float = absf(dx * ca - dz * sa) / maxf(1.0, float(P["rx"]))
		var v: float = absf(dx * sa + dz * ca) / maxf(1.0, float(P["rz"]))
		var d: float = maxf(u, v)
		if d < 1.85:
			var w: float = 1.0 - smoothstep(1.0, 1.85, d)
			h = lerpf(h, float(P["y"]), w)
	return h


## Soil temperature (°C) at camp-frame `(x, z)`: subalpine background `7 °C` rising to `>= 26..68 °C` inside `WARM_DISCS`.
static func soil_temp_at(x: float, z: float) -> float:
	var base_t: float = 7.0 + 4.0 * smoothstep(-42.0, -98.0, z)
	var best_t: float = base_t
	var p := Vector2(x, z)
	for D_v: Variant in WARM_DISCS:
		var D: Dictionary = D_v as Dictionary
		var c := Vector2(float(D["x"]), float(D["z"]))
		var pr: float = float(D["pool_r"])
		var wr: float = float(D["warm_r"])
		var ct: float = float(D["core_t"])
		var dist: float = p.distance_to(c)
		if dist <= pr:
			best_t = maxf(best_t, ct)
		elif dist <= wr:
			var u: float = (dist - pr) / maxf(1.0, wr - pr)
			best_t = maxf(best_t, lerpf(ct, 26.0, u))
		elif dist <= wr + 28.0:
			var u2: float = (dist - wr) / 28.0
			best_t = maxf(best_t, lerpf(26.0, base_t, smoothstep(0.0, 1.0, u2)))
	return best_t


## Signed clearance (metres) outside the nearest `>= 26 °C` warm thermal disc rim (`warm_r`), subtracting `footprint_r`.
static func min_warm_disc_clearance(x: float, z: float, footprint_r: float = 0.0) -> float:
	var min_clr: float = INF
	var p := Vector2(x, z)
	for D_v: Variant in WARM_DISCS:
		var D: Dictionary = D_v as Dictionary
		var c := Vector2(float(D["x"]), float(D["z"]))
		var wr: float = float(D["warm_r"])
		var clr: float = p.distance_to(c) - (wr + footprint_r)
		if clr < min_clr:
			min_clr = clr
	return min_clr


static func warm_materials() -> void:
	XaPbrMaterials.get_palette()


func _ensure_materials() -> void:
	if not _mats.is_empty():
		return
	var pal: Dictionary = XaPbrMaterials.get_palette()
	_mats = {
		"stone": pal["terrace_stone"],
		"ashlar": pal["ashlar_plinth"],
		"rammed": pal["rubble_limewash"],
		"sandstone": pal["sandstone_ashlar"],
		"flag": pal["flagstone"],
		"timber": pal["timber_beam"],
		"raw_wood": pal["raw_beam"],
		"carved": pal["carved_wood"],
		"plaster": pal["ganch_plaster"],
		"alabaster": pal["alabaster"],
		"bronze": pal["bronze_trim"],
		"carpet": pal["crimson_carpet"],
		"cloth_mat": pal["yeseria_trim"],
		"ember": XaPbrMaterials.get_helper().call("make_moonglass_material", 1.15, 1.2),
	}
	var wmat := ShaderMaterial.new()
	wmat.shader = STILL_SHADER
	wmat.set_shader_parameter("colour", Vector3(0.035, 0.145, 0.165))
	wmat.set_shader_parameter("roughness", 0.045)
	_mats["water"] = wmat


func build(parent: Node3D, ext_height: Callable = Callable(), p_season: String = "summer") -> Dictionary:
	var t0: int = Time.get_ticks_msec()
	_ext_terrain = ext_height.is_valid()
	_h_fn = ext_height if _ext_terrain else Callable(self, "height_at")
	season = "winter" if p_season == "winter" else "summer"
	_ensure_materials()

	structure_records.clear()
	warm_disc_records.clear()
	citizens.clear()
	stats = {
		"site_id": "sdalabcamp01",
		"name": "Grōv-Kāmp",
		"px": [835, 1390],
		"datum_m": DATUM_M,
		"season": season,
		"kit_lots": 0,
		"massing_lots": 0,
		"pitched_tents": 0,
		"tent_pad_rings": 0,
		"drying_frames": 0,
		"drying_frames_laden": false,
		"seed_store_shuttered": false,
		"warm_discs": 0,
		"hearth_trees": 0,
		"hearth_clusters": 0,
		"steam_plumes": 0,
		"min_thermal_clearance_m": INF,
		"max_structure_soil_temp_c": -INF,
		"population": 0,
		"priests": 0,
		"hands": 0,
		"box_npcs_vis": 0,
	}

	if camp_root != null and is_instance_valid(camp_root):
		camp_root.queue_free()
	camp_root = Node3D.new()
	camp_root.name = "DalabCampRoot"
	parent.add_child(camp_root)

	permanent_root = Node3D.new()
	permanent_root.name = "PermanentStructures"
	camp_root.add_child(permanent_root)

	grove_root = Node3D.new()
	grove_root.name = "HearthsGroveEdge"
	camp_root.add_child(grove_root)

	seasonal_tents_root = Node3D.new()
	seasonal_tents_root.name = "SeasonalTentRing"
	camp_root.add_child(seasonal_tents_root)

	people_holder = Node3D.new()
	people_holder.name = "ExpeditionParty"
	camp_root.add_child(people_holder)

	_build_north_hearths_grove()
	_build_tracks_and_tent_pad_rings()
	_build_permanent_dalab_kit_lots()
	_build_central_seed_store()
	_build_drying_and_pressing_frames()
	_build_gate_gods_post_and_pack_rack()
	_build_cooled_seep_and_camp_hearth()
	_build_winter_frost_patches()

	set_season(season)
	stats["build_ms"] = Time.get_ticks_msec() - t0
	return stats


func _register_structure(id: String, kind: String, x: float, z: float, radius: float, node: Node3D = null) -> void:
	var clr: float = min_warm_disc_clearance(x, z, radius)
	var st_c: float = soil_temp_at(x, z)
	structure_records.append({
		"id": id,
		"kind": kind,
		"x": x,
		"z": z,
		"r": radius,
		"soil_temp_c": st_c,
		"warm_disc_clearance_m": clr,
		"node": node,
	})
	if clr < float(stats["min_thermal_clearance_m"]):
		stats["min_thermal_clearance_m"] = clr
	if st_c > float(stats["max_structure_soil_temp_c"]):
		stats["max_structure_soil_temp_c"] = st_c


func _build_north_hearths_grove() -> void:
	var repo: String = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var lib_dir: String = repo + "/core/materials/library/"

	var smp := GroveSampler.new()
	smp.h_fn = _h_fn
	smp.biome_id = "godshearth"
	smp.station_id = "ventgrove"
	smp.core_box = Vector4(-220.0, -260.0, 220.0, -72.0)

	var prism_mat: ShaderMaterial = _make_spring_mat(0, lib_dir, Color(0.015, 0.12, 0.50), Color(0.03, 0.72, 0.82), Color(0.96, 0.36, 0.05))
	var pool_mat: ShaderMaterial = _make_spring_mat(1, lib_dir, Color(0.06, 0.44, 0.58), Color(0.24, 0.76, 0.78), Color(0.88, 0.82, 0.68))
	var apron_mat: ShaderMaterial = _make_spring_mat(3, lib_dir, Color(0.015, 0.12, 0.50), Color(0.03, 0.72, 0.82), Color(0.96, 0.36, 0.05))
	var steam_tex: ImageTexture = GhStationLook._build_soft_steam_puff_texture()

	for i: int in range(WARM_DISCS.size()):
		var D: Dictionary = WARM_DISCS[i] as Dictionary
		var dx: float = float(D["x"])
		var dz: float = float(D["z"])
		var pr: float = float(D["pool_r"])
		var wr: float = float(D["warm_r"])
		var gy: float = float(_h_fn.call(dx, dz))
		var wy: float = gy + 0.12
		var skind: String = str(D["kind"])

		var d_mi := MeshInstance3D.new()
		d_mi.name = "HearthWarmDisc_%d" % i
		d_mi.mesh = GhStationLook._build_spring_disc_mesh(pr, 0.16)
		d_mi.position = Vector3(dx, wy, dz)
		d_mi.material_override = pool_mat if skind == "pool" else prism_mat
		d_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		grove_root.add_child(d_mi)

		var amesh: ArrayMesh = GhStationLook._build_sinter_outflow_apron_mesh(smp, dx, dz, wy, pr * 0.88, wr)
		if amesh != null:
			var ami := MeshInstance3D.new()
			ami.name = "HearthSinterApron_%d" % i
			ami.mesh = amesh
			ami.position = Vector3(dx, wy, dz)
			ami.material_override = apron_mat
			ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			grove_root.add_child(ami)

		_spawn_steam_plume(grove_root, Vector3(dx, wy + 0.3, dz), pr, 18.0, steam_tex)
		stats["steam_plumes"] = int(stats["steam_plumes"]) + 1
		warm_disc_records.append({"id": str(D["id"]), "pos": Vector3(dx, wy, dz), "pool_r": pr, "warm_r": wr, "core_t": float(D["core_t"])})

	stats["warm_discs"] = warm_disc_records.size()

	# Populate GhHearthFlora 5-stage Climax Hearths, Cathedral Organ-Hearths, Boil-Cups & endemic warm-disc understory on the north sector
	if _flora_protos.is_empty():
		GhHearthFlora.build_prototypes(_flora_protos, _flora_by_species)
		GhHearthFlora.dress_materials(_flora_protos, repo, _tex_cache, 0.45)

	var proto_xf: Dictionary = {}
	# A. Boil-cup chalices & brimstone-lilies ringing the 5 warm discs
	for di: int in range(WARM_DISCS.size()):
		var D2: Dictionary = WARM_DISCS[di] as Dictionary
		var cx: float = float(D2["x"])
		var cz: float = float(D2["z"])
		var pr2: float = float(D2["pool_r"])
		var n_cups: int = 8
		for ci: int in range(n_cups):
			var ang: float = float(ci) / float(n_cups) * TAU + float(di) * 0.4
			var rr: float = pr2 * lerpf(1.03, 1.18, SamplerScript.hash01(di, ci, 8101))
			var bx: float = cx + cos(ang) * rr
			var bz: float = cz + sin(ang) * rr
			var by: float = float(_h_fn.call(bx, bz))
			var stg_n: String = str(GhHearthFlora.STAGES[(di + ci) % 5])
			var bkey: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, "boil_cup", stg_n, true, SamplerScript.hash01(di, ci, 8111)))
			GhStationLook._append_plant(proto_xf, bkey, bx, by, bz, Vector3.UP, 0.08, ang + PI, 0.92, 0.92, 0.03)
			stats["hearth_trees"] = int(stats["hearth_trees"]) + 1

			var lx: float = cx + cos(ang + 0.2) * (pr2 * 1.42)
			var lz: float = cz + sin(ang + 0.2) * (pr2 * 1.42)
			var ly: float = float(_h_fn.call(lx, lz))
			var lkey: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, "gh_brimstone_lily", "", true, SamplerScript.hash01(di, ci, 8123)))
			GhStationLook._append_plant(proto_xf, lkey, lx, ly, lz, smp.terrain_normal(lx, lz, 1.5), 0.2, ang, 0.95, 0.95, 0.03)
			stats["hearth_clusters"] = int(stats["hearth_clusters"]) + 1

	# B. Climax Hearth Forest on the warm northern grove (z in [-260 .. -64]) + scattered alpine caldera cushions on cool margins
	var step_m: float = 13.0
	for j: int in range(-20, -4):
		for i: int in range(-14, 15):
			var wx: float = (float(i) + (SamplerScript.hash01(i, j, 8203) - 0.5) * 0.78) * step_m
			var wz: float = (float(j) + (SamplerScript.hash01(i, j, 8209) - 0.5) * 0.78) * step_m
			if wz > -64.0:
				continue
			# Keep north Grove track clear (x in [-4..+8] for z in [-120..-50])
			if absf(wx - 2.0) < 5.5 and wz > -125.0:
				continue
			var inside_pool: bool = false
			for D3_v: Variant in WARM_DISCS:
				var D3: Dictionary = D3_v as Dictionary
				if Vector2(wx - float(D3["x"]), wz - float(D3["z"])).length() < float(D3["pool_r"]) + 2.8:
					inside_pool = true
					break
			if inside_pool:
				continue
			if SamplerScript.hash01(i, j, 8219) > 0.68:
				continue
			var wy2: float = float(_h_fn.call(wx, wz))
			var t_soil: float = soil_temp_at(wx, wz)
			var u_sp: float = SamplerScript.hash01(i, j, 8231)
			var sp_name: String = "caldera_hearth"
			if t_soil >= 30.0 and u_sp < 0.52:
				sp_name = "cathedral_siphon"
			elif t_soil < 16.0 and u_sp < 0.55:
				sp_name = "bobbysock_ghost"
			var stg_i: int = clampi(int(floor(SamplerScript.hash01(i, j, 8243) * 5.0)), 0, 4)
			var stg_s: String = str(GhHearthFlora.STAGES[stg_i])
			var pkey: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, sp_name, stg_s, true, u_sp))
			var sc: float = lerpf(0.88, 1.16, SamplerScript.hash01(i, j, 8263))
			var yaw_p: float = SamplerScript.hash01(i, j, 8273) * TAU
			var snrm: Vector3 = smp.terrain_normal(wx, wz, 2.0)
			var sink: float = 0.04 if stg_i <= 1 else 0.09
			GhStationLook._append_plant(proto_xf, pkey, wx, wy2, wz, snrm, 0.14, yaw_p, sc, sc, sink)
			stats["hearth_trees"] = int(stats["hearth_trees"]) + 1

			# Shadecap & cushion floor guild under grove trees
			var sx_c: float = wx + cos(yaw_p + 0.9) * 2.3
			var sz_c: float = wz + sin(yaw_p + 0.9) * 2.3
			var sy_c: float = float(_h_fn.call(sx_c, sz_c))
			var ug_sp: String = "gh_shadecap" if t_soil >= 24.0 else "gh_caldera_cushion"
			var ukey: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, ug_sp, "", true, u_sp))
			GhStationLook._append_plant(proto_xf, ukey, sx_c, sy_c, sz_c, snrm, 0.22, yaw_p, sc, sc, 0.04)
			stats["hearth_clusters"] = int(stats["hearth_clusters"]) + 1

	# C. Cool subalpine caldera cushions scattered outside the camp clearing (r > 62 m)
	for k: int in range(90):
		var ang_c: float = SamplerScript.hash01(k, 3, 8311) * TAU
		var rad_c: float = lerpf(64.0, 185.0, SamplerScript.hash01(k, 7, 8317))
		var cx2: float = cos(ang_c) * rad_c
		var cz2: float = 10.0 + sin(ang_c) * rad_c
		if cz2 < -62.0:
			continue
		if absf(cx2 - cz2 * 0.88) < 9.0 and cx2 > 12.0 and cz2 > 24.0:
			continue
		var cy2: float = float(_h_fn.call(cx2, cz2))
		var ckey2: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, "gh_caldera_cushion", "", true, SamplerScript.hash01(k, 11, 8329)))
		var csc2: float = lerpf(0.75, 1.22, SamplerScript.hash01(k, 13, 8353))
		GhStationLook._append_plant(proto_xf, ckey2, cx2, cy2, cz2, smp.terrain_normal(cx2, cz2, 1.5), 0.24, ang_c, csc2, csc2, 0.04)
		stats["hearth_clusters"] = int(stats["hearth_clusters"]) + 1

	_instantiate_flora_multimeshes(grove_root, proto_xf)


func _instantiate_flora_multimeshes(holder: Node3D, proto_xf: Dictionary) -> void:
	for pkey_v: Variant in proto_xf.keys():
		var pkey: String = str(pkey_v)
		var xfs: Array = proto_xf[pkey] as Array
		var cnt: int = xfs.size()
		if cnt <= 0 or not _flora_protos.has(pkey):
			continue
		var pr: Dictionary = _flora_protos[pkey] as Dictionary
		var is_tree: bool = pkey.begins_with("0|")
		var c_origin := Vector3.ZERO
		for xf_v: Variant in xfs:
			c_origin += (xf_v as Transform3D).origin
		c_origin /= float(cnt)
		var pi: int = 0
		for pt_v: Variant in (pr.get("parts", []) as Array):
			var pt: Dictionary = pt_v as Dictionary
			var mesh := pt.get("mesh") as ArrayMesh
			var mat := pt.get("material") as Material
			if mesh == null or mat == null:
				continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = cnt
			for idx_i: int in range(cnt):
				var lxf: Transform3D = xfs[idx_i] as Transform3D
				lxf.origin -= c_origin
				mm.set_instance_transform(idx_i, lxf)
			var mmi := MultiMeshInstance3D.new()
			mmi.name = "%s_p%d" % [pkey.replace("|", "_"), pi]
			mmi.position = c_origin
			mmi.multimesh = mm
			mmi.material_override = mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (is_tree and pi <= 1) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 580.0 if is_tree else 260.0
			holder.add_child(mmi)
			pi += 1


func _make_spring_mat(mode_i: int, lib_dir: String, core_c: Color, mid_c: Color, rim_c: Color) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = PrismaticSpringShader
	sm.set_shader_parameter("spring_mode", mode_i)
	sm.set_shader_parameter("core_col", Vector3(core_c.r, core_c.g, core_c.b))
	sm.set_shader_parameter("mid_col", Vector3(mid_c.r, mid_c.g, mid_c.b))
	sm.set_shader_parameter("rim_col", Vector3(rim_c.r, rim_c.g, rim_c.b))
	var ma: Texture2D = KratorCook.texture_file(lib_dir + "ground.mat.thermal/albedo.jpg", "albedo")
	var mn: Texture2D = KratorCook.texture_file(lib_dir + "ground.mat.thermal/normal.jpg", "normal")
	if ma != null:
		sm.set_shader_parameter("mat_albedo", ma)
		sm.set_shader_parameter("has_mat_tex", true)
	if mn != null:
		sm.set_shader_parameter("mat_normal", mn)
	var sa: Texture2D = KratorCook.texture_file(lib_dir + "stone.geyserite/albedo.jpg", "albedo")
	var sn: Texture2D = KratorCook.texture_file(lib_dir + "stone.geyserite/normal.jpg", "normal")
	if sa != null:
		sm.set_shader_parameter("sinter_albedo", sa)
		sm.set_shader_parameter("has_sinter_tex", true)
	if sn != null:
		sm.set_shader_parameter("sinter_normal", sn)
	return sm


func _spawn_steam_plume(holder: Node3D, pos: Vector3, radius: float, height: float, steam_tex: Texture2D) -> void:
	if DisplayServer.get_name() == "headless" or steam_tex == null:
		return
	var gp := GPUParticles3D.new()
	gp.name = "GeothermalSteamPlume"
	gp.position = pos
	gp.amount = 30
	gp.lifetime = 6.2
	gp.preprocess = 5.0
	gp.randomness = 0.38
	gp.visibility_aabb = AABB(Vector3(-80.0, -8.0, -80.0), Vector3(160.0, height * 2.5 + 40.0, 160.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(0.6, radius * 0.44)
	pm.direction = Vector3(0.16, 1.0, 0.08).normalized()
	pm.spread = 18.0
	pm.initial_velocity_min = 1.8
	pm.initial_velocity_max = 3.2
	pm.gravity = Vector3(0.42, 0.32, 0.20)
	pm.damping_min = 0.22
	pm.damping_max = 0.58
	pm.scale_min = maxf(1.8, radius * 0.24)
	pm.scale_max = maxf(3.4, radius * 0.48)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.20, 0.68, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.99, 0.97, 0.0),
		Color(0.99, 0.98, 0.97, 0.16),
		Color(0.95, 0.96, 0.99, 0.08),
		Color(0.93, 0.95, 0.98, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(5.6, 5.6)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.billboard_keep_scale = true
	smat.vertex_color_use_as_albedo = true
	smat.albedo_texture = steam_tex
	smat.roughness = 0.95
	smat.proximity_fade_enabled = true
	smat.proximity_fade_distance = 2.0
	qm.material = smat
	gp.draw_pass_1 = qm
	holder.add_child(gp)


func _build_tracks_and_tent_pad_rings() -> void:
	# 1. Compacted dirt/gravel tracks: North into the Hearths Grove, and South-East through the Gate toward Kāmp
	_build_ground_ribbon(permanent_root, "NorthGroveTrack", [
		Vector2(0.0, -4.0), Vector2(1.0, -24.0), Vector2(2.5, -48.0), Vector2(2.0, -76.0), Vector2(-4.0, -102.0),
	], 2.8, _mats["sandstone"] as Material)
	_build_ground_ribbon(permanent_root, "SouthEastKampTrack", [
		Vector2(0.0, 15.0), Vector2(11.0, 26.0), Vector2(24.0, 38.0), Vector2(46.0, 58.0), Vector2(86.0, 96.0), Vector2(148.0, 152.0),
	], 3.2, _mats["sandstone"] as Material)

	# 2. Permanent packed-earth tent pads & dressed stone guy-weight rings (visible year-round, especially in winter when tents are struck!)
	var B := KBuild.new()
	for idx: int in range(tent_specs.size()):
		var T: Dictionary = tent_specs[idx] as Dictionary
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		var ry: float = float(T["ry"])
		var tw: float = float(T["w"])
		var td: float = float(T["d"])
		var span: Vector2 = KBuild.ground_span(_h_fn, tx, tz, ry, tw * 0.52, td * 0.52)
		var y_top: float = span.y + 0.02 if _ext_terrain else (span.x + 0.02)
		var y_bot: float = span.x - 0.45
		var ring_r: float = maxf(tw, td) * 0.48 + 0.35
		if _ext_terrain and span.y - span.x > 0.06:
			B.cone("rammed", tx, tz, y_bot, y_top, ring_r + 0.45, ring_r + 0.15, 14, true, false, true)
		var n_stones: int = 12
		for si: int in range(n_stones):
			var ang: float = float(si) / float(n_stones) * TAU + ry
			# Leave front tent doorway gap clear
			if absf(wrapf(ang - (ry + PI * 0.5), -PI, PI)) < 0.34:
				continue
			var sx: float = tx + cos(ang) * ring_r
			var sz: float = tz + sin(ang) * ring_r
			var sg: float = float(_h_fn.call(sx, sz))
			var sy_top: float = maxf(sg, y_top) + 0.15
			var sy_bot: float = minf(sg, span.x) - 0.25
			B.box_bevel("stone", Vector3(sx, (sy_top + sy_bot) * 0.5, sz), Vector3(0.46, sy_top - sy_bot, 0.34), 0.045, ang, false, true)
		stats["tent_pad_rings"] = int(stats["tent_pad_rings"]) + 1
	B.commit(permanent_root, _mats, "TentPadStoneRings", true, 0.045)


func _build_ground_ribbon(holder: Node3D, nm: String, pts2: Array, width_m: float, mat: Material) -> void:
	if pts2.size() < 2:
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hw: float = width_m * 0.5
	var v_acc: float = 0.0
	for i: int in range(1, pts2.size()):
		var pa: Vector2 = pts2[i - 1] as Vector2
		var pb: Vector2 = pts2[i] as Vector2
		var dir: Vector2 = pb - pa
		var seg_l: float = dir.length()
		if seg_l < 0.2:
			continue
		var nrm: Vector2 = Vector2(-dir.y, dir.x) / seg_l
		var sub: int = maxi(1, int(ceil(seg_l / 3.0)))
		for k: int in range(sub):
			var t0: float = float(k) / float(sub)
			var t1: float = float(k + 1) / float(sub)
			var q0: Vector2 = pa.lerp(pb, t0)
			var q1: Vector2 = pa.lerp(pb, t1)
			var l0 := Vector3(q0.x - nrm.x * hw, float(_h_fn.call(q0.x - nrm.x * hw, q0.y - nrm.y * hw)) + 0.035, q0.y - nrm.y * hw)
			var r0 := Vector3(q0.x + nrm.x * hw, float(_h_fn.call(q0.x + nrm.x * hw, q0.y + nrm.y * hw)) + 0.035, q0.y + nrm.y * hw)
			var l1 := Vector3(q1.x - nrm.x * hw, float(_h_fn.call(q1.x - nrm.x * hw, q1.y - nrm.y * hw)) + 0.035, q1.y - nrm.y * hw)
			var r1 := Vector3(q1.x + nrm.x * hw, float(_h_fn.call(q1.x + nrm.x * hw, q1.y + nrm.y * hw)) + 0.035, q1.y + nrm.y * hw)
			var dv: float = (seg_l / float(sub)) / 2.4
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, v_acc)); st.add_vertex(l0)
			st.set_uv(Vector2(1.0, v_acc)); st.add_vertex(r0)
			st.set_uv(Vector2(1.0, v_acc + dv)); st.add_vertex(r1)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.0, v_acc)); st.add_vertex(l0)
			st.set_uv(Vector2(1.0, v_acc + dv)); st.add_vertex(r1)
			st.set_uv(Vector2(0.0, v_acc + dv)); st.add_vertex(l1)
			v_acc += dv
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mi)


func _build_permanent_dalab_kit_lots() -> void:
	var kdir: String = _kit_dir_for("dalab")
	var city := KratorMultikitCity.new(kdir, "dalab")
	var placed_lots: Array = []
	var plinth_b := KBuild.new()
	var body := StaticBody3D.new()
	body.name = "PermanentKitColliders"
	permanent_root.add_child(body)

	for L_v: Variant in PERMANENT_KIT_LOTS:
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var lx: float = float(L["x"])
		var lz: float = float(L["z"])
		var ry: float = float(L["ry"])
		var lw: float = float(L["w"])
		var ld: float = float(L["d"])
		var lh: float = float(L["h"])
		var span: Vector2 = KBuild.ground_span(_h_fn, lx, lz, ry, lw * 0.48, ld * 0.48)
		var ly: float = (span.y if _ext_terrain else span.x) - 0.02
		if _ext_terrain and span.y - span.x > 0.05:
			plinth_b.box_bevel("stone", Vector3(lx, (ly + span.x - 0.55) * 0.5, lz), Vector3(lw + 0.6, ly - (span.x - 0.55), ld + 0.6), 0.06, ry, true, true)
		L["y"] = ly
		city.only_protos["dalab:%s#0" % str(L["key"])] = true
		placed_lots.append(L)

		if bool(L.get("collide", true)):
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(maxf(1.2, lw * 0.86), maxf(2.0, lh), maxf(1.2, ld * 0.86))
			cs.shape = bs
			cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(lx, ly + bs.size.y * 0.5, lz))
			body.add_child(cs)
		_register_structure(str(L["id"]), str(L["role"]), lx, lz, maxf(lw, ld) * 0.5)

	city.ensure_kit("dalab")
	var plan_root: Node3D = city.build_plan({"lots": placed_lots}, {})
	plan_root.name = "DalabPermanentKitPieces"
	permanent_root.add_child(plan_root)
	_bevel_and_upgrade_multimeshes(plan_root)
	if not plinth_b.parts.is_empty():
		plinth_b.commit(permanent_root, _mats, "PermanentKitPlinths", true, 0.045)

	var rep: Dictionary = plan_root.get_meta("report", {}) as Dictionary
	var standing: int = int(rep.get("standing_lots", 0))
	var massing: int = int(rep.get("massing_lots", 0))
	stats["kit_lots"] = int(stats["kit_lots"]) + (standing - massing)
	stats["massing_lots"] = int(stats["massing_lots"]) + massing


func _bevel_and_upgrade_multimeshes(holder: Node3D) -> void:
	for n: Node in holder.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi := n as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
			continue
		mmi.multimesh.mesh = KratorKmat.bake_crease_uv2_mesh(mmi.multimesh.mesh, _crease_cache, 300000)
		var msh: Mesh = mmi.multimesh.mesh
		if mmi.material_override != null:
			mmi.material_override = KratorKmat.beveled(mmi.material_override, 0.045)
		elif msh is ArrayMesh:
			var am := msh as ArrayMesh
			for si: int in range(am.get_surface_count()):
				var smat: Material = am.surface_get_material(si)
				if smat != null:
					am.surface_set_material(si, KratorKmat.beveled(smat, 0.045))


func _build_central_seed_store() -> void:
	# Permanent low Dalab rammed-earth & mountain-stone seed/cutting vault at (0.0, 5.5) facing +Z toward the Camp Hearth!
	# Zero nephrite, zero iron: beveled stone plinth, thick battered/chamfered rammed-earth walls, exposed timber roof beams,
	# walk-in vault interior with carved wooden seed chests, ceramic specimen jars, and hearth-wax blocks.
	var cx: float = 0.0
	var cz: float = 5.5
	var w: float = 10.6
	var d: float = 7.8
	var wt: float = 0.62
	var span: Vector2 = KBuild.ground_span(_h_fn, cx, cz, 0.0, w * 0.56, d * 0.56 + 1.4)
	var floor_y: float = span.y + 0.28
	var foot_y: float = span.x - 0.65
	var wall_top: float = floor_y + 3.15

	var B := KBuild.new()
	B.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz)))

	# Beveled mountain stone plinth + approach threshold ramp/step on +Z door axis
	B.box_bevel("stone", Vector3(0.0, (floor_y + foot_y) * 0.5, 0.0), Vector3(w + 0.7, floor_y - foot_y, d + 0.7), 0.075, 0.0, true, true)
	B.box_bevel("flag", Vector3(0.0, floor_y - 0.04, 0.0), Vector3(w - 0.2, 0.12, d - 0.2), 0.04, 0.0, false, true)
	B.ramp_solid("stone", Vector3(0.0, span.x - 0.04, d * 0.5 + 1.35), Vector3(0.0, floor_y, d * 0.5 + 0.25), 2.8, foot_y)

	# Thick Dalab rammed-earth walls (trimmed side walls d - 2*wt to prevent corner Z-fighting!)
	var hw: float = w * 0.5
	var hd: float = d * 0.5
	var door_hw: float = 1.08
	var door_h: float = 2.32
	# Back (-Z) wall
	B.box_bevel("rammed", Vector3(0.0, (floor_y + wall_top) * 0.5, -hd + wt * 0.5), Vector3(w, wall_top - floor_y, wt), 0.055)
	# Left (-X) and Right (+X) walls trimmed by 2*wt
	B.box_bevel("rammed", Vector3(-hw + wt * 0.5, (floor_y + wall_top) * 0.5, 0.0), Vector3(wt, wall_top - floor_y, d - 2.0 * wt), 0.055)
	B.box_bevel("rammed", Vector3(hw - wt * 0.5, (floor_y + wall_top) * 0.5, 0.0), Vector3(wt, wall_top - floor_y, d - 2.0 * wt), 0.055)
	# Front (+Z) wall split cleanly around central doorway [-door_hw .. +door_hw]
	var side_w: float = hw - door_hw
	B.box_bevel("rammed", Vector3(-hw + side_w * 0.5, (floor_y + wall_top) * 0.5, hd - wt * 0.5), Vector3(side_w, wall_top - floor_y, wt), 0.055)
	B.box_bevel("rammed", Vector3(hw - side_w * 0.5, (floor_y + wall_top) * 0.5, hd - wt * 0.5), Vector3(side_w, wall_top - floor_y, wt), 0.055)
	# Front lintel & carved Dalab timber architrave beam over door
	B.box_bevel("rammed", Vector3(0.0, (floor_y + door_h + wall_top) * 0.5, hd - wt * 0.5), Vector3(door_hw * 2.0 + 0.04, wall_top - (floor_y + door_h), wt), 0.045)
	B.box_bevel("carved", Vector3(0.0, floor_y + door_h + 0.12, hd - wt * 0.5), Vector3(door_hw * 2.0 + 0.72, 0.24, wt + 0.14), 0.04, 0.0, false)

	# Heavy exposed Dalab timber roof beams, earth-and-slab flat roof deck & parapet coping
	var n_beams: int = 7
	for bi: int in range(n_beams):
		var bx: float = lerpf(-hw + 0.65, hw - 0.65, float(bi) / float(n_beams - 1))
		B.box_bevel("timber", Vector3(bx, wall_top + 0.14, 0.15), Vector3(0.24, 0.28, d + 1.35), 0.035, 0.0, false)
	B.box_bevel("rammed", Vector3(0.0, wall_top + 0.38, 0.0), Vector3(w + 0.48, 0.26, d + 0.56), 0.055)
	B.box_bevel("sandstone", Vector3(0.0, wall_top + 0.56, 0.0), Vector3(w + 0.62, 0.12, d + 0.70), 0.04)

	# Shaded porch posts on +Z front
	for sx: float in [-1.85, 1.85]:
		B.box_bevel("timber", Vector3(sx, (floor_y + wall_top - 0.15) * 0.5, hd + 1.15), Vector3(0.20, wall_top - 0.15 - floor_y, 0.20), 0.03)
		B.box_bevel("stone", Vector3(sx, floor_y + 0.14, hd + 1.15), Vector3(0.38, 0.28, 0.38), 0.04)
	B.box_bevel("timber", Vector3(0.0, wall_top - 0.08, hd + 1.15), Vector3(4.2, 0.18, 0.22), 0.03, 0.0, false)

	# Interior Seed Chests, Specimen Jars & Hearth-Wax Loaves along back & side shelves
	for s_side: float in [-1.0, 1.0]:
		var sx_shelf: float = s_side * (hw - wt - 0.52)
		# Timber storage bench
		B.box_bevel("timber", Vector3(sx_shelf, floor_y + 0.42, -0.35), Vector3(0.86, 0.84, d - 2.4), 0.04)
		# Carved wooden seed chests on bench
		for ci: int in range(3):
			var cz_c: float = -1.6 + float(ci) * 1.45
			B.box_bevel("carved", Vector3(sx_shelf, floor_y + 1.04, cz_c), Vector3(0.68, 0.42, 0.96), 0.035, 0.0, false)
	# Back specimen table & sealed ceramic/alabaster specimen jars + wax cakes
	B.box_bevel("timber", Vector3(0.0, floor_y + 0.44, -hd + wt + 0.55), Vector3(4.6, 0.88, 0.92), 0.04)
	for ji: int in range(7):
		var jx: float = -1.95 + float(ji) * 0.65
		var jkey: String = "alabaster" if (ji % 2 == 0) else "sandstone"
		B.cone(jkey, jx, -hd + wt + 0.55, floor_y + 0.88, floor_y + 1.24, 0.15, 0.19, 10, true, false, false)
		B.cone(jkey, jx, -hd + wt + 0.55, floor_y + 1.24, floor_y + 1.38, 0.19, 0.10, 10, true, false, false)
		B.cone("carved", jx, -hd + wt + 0.55, floor_y + 1.38, floor_y + 1.43, 0.11, 0.11, 10, true, false, false)

	B.pop()
	var vault_node: Node3D = B.commit(permanent_root, _mats, "CentralSeedStore", true, 0.045)
	for mi_v: Node in vault_node.find_children("*", "MeshInstance3D", true, false):
		(mi_v as MeshInstance3D).layers = 3
	_register_structure("central_seed_store", "seed_store", cx, cz, 7.2, vault_node)

	# Summer porch reed-mat shade awning vs Winter heavy timber door shutters
	var B_awn := KBuild.new()
	B_awn.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz)))
	B_awn.ramp("cloth_mat", Vector3(0.0, wall_top + 0.05, hd + 0.02), Vector3(0.0, wall_top - 0.35, hd + 1.42), 4.3, 0.07, 0.0, "", false)
	B_awn.pop()
	seed_store_awning = B_awn.commit(permanent_root, _mats, "SeedStoreSummerAwning", true, 0.03)

	var B_shut := KBuild.new()
	B_shut.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz)))
	B_shut.box_bevel("timber", Vector3(-0.54, floor_y + door_h * 0.5, hd - wt * 0.35), Vector3(1.06, door_h - 0.04, 0.14), 0.03)
	B_shut.box_bevel("timber", Vector3(0.54, floor_y + door_h * 0.5, hd - wt * 0.35), Vector3(1.06, door_h - 0.04, 0.14), 0.03)
	B_shut.box_bevel("carved", Vector3(0.0, floor_y + door_h * 0.52, hd - wt * 0.22), Vector3(2.35, 0.16, 0.12), 0.025, 0.0, false)
	B_shut.pop()
	seed_store_shutters = B_shut.commit(permanent_root, _mats, "SeedStoreWinterShutters", true, 0.035)


func _build_drying_and_pressing_frames() -> void:
	var B_bare := KBuild.new()
	var B_load := KBuild.new()

	for i: int in range(DRYING_FRAME_SPECS.size()):
		var F: Dictionary = DRYING_FRAME_SPECS[i] as Dictionary
		var fx: float = float(F["x"])
		var fz: float = float(F["z"])
		var ry: float = float(F["ry"])
		var fw: float = float(F["w"])
		var fd: float = float(F["d"])
		var span: Vector2 = KBuild.ground_span(_h_fn, fx, fz, ry, fw * 0.52, fd * 0.52)
		var gy: float = span.y
		var bot_y: float = span.x - 0.35
		var post_top: float = gy + 2.35

		var xf_f := Transform3D(Basis(Vector3.UP, ry), Vector3(fx, 0.0, fz))
		B_bare.push(xf_f)
		B_load.push(xf_f)

		# Stone footing pads + 4 timber upright posts + cross-rails + slatted drying table
		for sx: float in [-fw * 0.44, fw * 0.44]:
			for sz: float in [-fd * 0.42, fd * 0.42]:
				var h_top: float = post_top + (0.24 if sz < 0.0 else 0.0)
				B_bare.box_bevel("stone", Vector3(sx, (gy + 0.12 + bot_y) * 0.5, sz), Vector3(0.36, gy + 0.12 - bot_y, 0.36), 0.035)
				B_bare.box_bevel("raw_wood", Vector3(sx, (gy + 0.10 + h_top) * 0.5, sz), Vector3(0.15, h_top - (gy + 0.10), 0.15), 0.025)
		# Top wall-plates & rafters (standing year-round)
		B_bare.box_bevel("timber", Vector3(0.0, post_top + 0.24, -fd * 0.42), Vector3(fw + 0.3, 0.13, 0.14), 0.02, 0.0, false)
		B_bare.box_bevel("timber", Vector3(0.0, post_top, fd * 0.42), Vector3(fw + 0.3, 0.13, 0.14), 0.02, 0.0, false)
		for ri: int in range(5):
			var rx_r: float = lerpf(-fw * 0.44, fw * 0.44, float(ri) / 4.0)
			B_bare.ramp("raw_wood", Vector3(rx_r, post_top + 0.30, -fd * 0.48), Vector3(rx_r, post_top + 0.04, fd * 0.48), 0.11, 0.09, 0.0, "", false)
		# Waist-high drying bench frame
		B_bare.box_bevel("timber", Vector3(0.0, gy + 0.88, 0.0), Vector3(fw - 0.18, 0.10, fd - 0.22), 0.025)

		# Summer botanical load: reed-mat shade canopy, seed trays, pressed Hearth cuttings, stone pressing blocks & hung herb bundles
		B_load.ramp("cloth_mat", Vector3(0.0, post_top + 0.34, -fd * 0.54), Vector3(0.0, post_top + 0.06, fd * 0.54), fw + 0.44, 0.05, 0.0, "", false)
		for ti: int in range(4):
			var tx_t: float = lerpf(-fw * 0.34, fw * 0.34, float(ti) / 3.0)
			# Wooden seed tray
			B_load.box_bevel("carved", Vector3(tx_t, gy + 0.97, -0.22), Vector3(0.92, 0.09, 0.78), 0.02, 0.0, false)
			# Golden hearth-seed & wax spread inside tray
			B_load.box_bevel("cloth_mat", Vector3(tx_t, gy + 1.03, -0.22), Vector3(0.78, 0.05, 0.64), 0.015, 0.0, false)
			# Flat dressed pressing stone on botanical cutting press
			B_load.box_bevel("ashlar", Vector3(tx_t, gy + 1.02, 0.48), Vector3(0.56, 0.18, 0.46), 0.03, 0.15 * float(ti), false)
			# Hanging herb/cutting bundle under rafters
			B_load.cone("carved", tx_t, 0.0, post_top - 0.52, post_top - 0.05, 0.16, 0.05, 7, true, true, false)

		B_bare.pop()
		B_load.pop()
		stats["drying_frames"] = int(stats["drying_frames"]) + 1
		_register_structure(str(F["id"]), "drying_frame", fx, fz, maxf(fw, fd) * 0.55)

	B_bare.commit(permanent_root, _mats, "DryingBareFrames", true, 0.04)
	drying_summer_root = B_load.commit(permanent_root, _mats, "DryingSummerLoad", true, 0.035)


func _build_gate_gods_post_and_pack_rack() -> void:
	# 1. Carved Dalab God's Post (`DalabGodsPost`) flanking the South-East ring gate `(20.2, 40.2)`
	var gx: float = 20.2
	var gz: float = 40.2
	var g_span: Vector2 = KBuild.ground_span(_h_fn, gx, gz, 0.55, 2.2, 2.2)
	var gy: float = g_span.y
	var g_bot: float = g_span.x - 0.55

	var B := KBuild.new()
	B.push(Transform3D(Basis(Vector3.UP, 0.55), Vector3(gx, 0.0, gz)))
	# Stepped rammed-earth & beveled mountain stone altar base
	B.box_bevel("stone", Vector3(0.0, (gy + 0.36 + g_bot) * 0.5, 0.0), Vector3(2.8, gy + 0.36 - g_bot, 2.8), 0.065)
	B.box_bevel("rammed", Vector3(0.0, gy + 0.60, 0.0), Vector3(1.95, 0.48, 1.95), 0.055)
	# Tall carved Dalab timber God's Post shaft + stepped-fret collars + cross-totem arms (zero iron/nephrite!)
	B.box_bevel("carved", Vector3(0.0, gy + 2.85, 0.0), Vector3(0.48, 4.10, 0.48), 0.05)
	for cy_off: float in [1.45, 2.55, 3.65]:
		B.box_bevel("cloth_mat", Vector3(0.0, gy + cy_off, 0.0), Vector3(0.64, 0.22, 0.64), 0.035, 0.0, false)
	B.box_bevel("carved", Vector3(0.0, gy + 3.95, 0.0), Vector3(1.95, 0.24, 0.30), 0.04, 0.0, false)
	B.cone("carved", 0.0, 0.0, gy + 4.90, gy + 5.55, 0.38, 0.06, 8, true, false, false)
	# Ceramic & stone offering bowls with golden hearth-wax & seeds on the plinth
	for oa: float in [0.0, PI * 0.5, PI, PI * 1.5]:
		var ox: float = cos(oa) * 0.74
		var oz: float = sin(oa) * 0.74
		B.cone("alabaster", ox, oz, gy + 0.84, gy + 1.02, 0.14, 0.22, 10, true, false, false)
		B.cone("cloth_mat", ox, oz, gy + 1.02, gy + 1.10, 0.18, 0.04, 10, true, false, false)
	B.pop()
	var post_node: Node3D = B.commit(permanent_root, _mats, "DalabGodsPost", true, 0.045)
	_register_structure("dalab_gods_post", "gods_post", gx, gz, 2.4, post_node)

	# 2. Pack-Frame Rack at `(30.5, 35.5)` beside the SE entry gate
	var rx: float = 30.5
	var rz: float = 35.5
	var r_span: Vector2 = KBuild.ground_span(_h_fn, rx, rz, -0.35, 2.6, 1.4)
	var ry_g: float = r_span.y
	var r_bot: float = r_span.x - 0.35
	var Br := KBuild.new()
	Br.push(Transform3D(Basis(Vector3.UP, -0.35), Vector3(rx, 0.0, rz)))
	for sx: float in [-2.1, 0.0, 2.1]:
		Br.box_bevel("stone", Vector3(sx, (ry_g + 0.12 + r_bot) * 0.5, 0.0), Vector3(0.36, ry_g + 0.12 - r_bot, 0.86), 0.035)
		Br.box_bevel("raw_wood", Vector3(sx, ry_g + 0.88, -0.28), Vector3(0.14, 1.56, 0.14), 0.025)
		Br.box_bevel("raw_wood", Vector3(sx, ry_g + 0.88, 0.28), Vector3(0.14, 1.56, 0.14), 0.025)
	Br.box_bevel("timber", Vector3(0.0, ry_g + 1.48, -0.28), Vector3(4.6, 0.13, 0.13), 0.025)
	Br.box_bevel("timber", Vector3(0.0, ry_g + 1.48, 0.28), Vector3(4.6, 0.13, 0.13), 0.025)
	Br.box_bevel("timber", Vector3(0.0, ry_g + 0.62, 0.0), Vector3(4.5, 0.12, 0.72), 0.025)
	# Wooden cross-buck pack frames resting on the rack
	for pi: int in range(4):
		var px_p: float = -1.55 + float(pi) * 1.03
		Br.box_bevel("carved", Vector3(px_p, ry_g + 0.96, 0.0), Vector3(0.58, 0.52, 0.66), 0.03, 0.0, false)
	Br.pop()
	var rack_node: Node3D = Br.commit(permanent_root, _mats, "PackFrameRack", true, 0.04)
	_register_structure("pack_frame_rack", "pack_rack", rx, rz, 2.8, rack_node)


func _build_cooled_seep_and_camp_hearth() -> void:
	# 1. Stone-lined Cooled Spring Seep Basin (`CooledSpringSeep`) on the cool east margin `(33.0, -4.0)`
	var sx: float = 33.0
	var sz: float = -4.0
	var s_span: Vector2 = KBuild.ground_span(_h_fn, sx, sz, 0.0, 4.6, 4.6)
	var sy: float = s_span.y
	var s_bot: float = s_span.x - 0.65

	var Bs := KBuild.new()
	Bs.push(Transform3D(Basis.IDENTITY, Vector3(sx, 0.0, sz)))
	# Paved flagstone apron & hollow 12-gon dressed mountain-stone seep basin curb
	Bs.cone("flag", 0.0, 0.0, s_bot, sy + 0.10, 4.6, 4.4, 12, true, false, true)
	Bs.shell("stone", 0.0, 0.0, sy + 0.08, sy + 0.56, 2.65, 2.55, 2.05, 2.05, 12, 0.0, 0.0, true, true)
	# Uphill (-Z) rock springhead hood
	Bs.box_bevel("stone", Vector3(0.0, sy + 0.78, -2.35), Vector3(1.45, 0.96, 0.85), 0.055)
	# 8 ceramic water-cooling jars standing around the wet stone apron
	for ji: int in range(8):
		var ja: float = float(ji) / 8.0 * TAU + 0.35
		if absf(wrapf(ja + PI * 0.5, -PI, PI)) < 0.45:
			continue
		var jx: float = cos(ja) * 3.35
		var jz: float = sin(ja) * 3.35
		Bs.cone("sandstone", jx, jz, sy + 0.10, sy + 0.54, 0.16, 0.24, 10, true, false, false)
		Bs.cone("sandstone", jx, jz, sy + 0.54, sy + 0.74, 0.24, 0.11, 10, true, false, false)
		Bs.cone("alabaster", jx, jz, sy + 0.74, sy + 0.79, 0.13, 0.13, 10, true, false, false)
	Bs.pop()
	var seep_node: Node3D = Bs.commit(permanent_root, _mats, "CooledSpringSeep", true, 0.045)

	# Water surface inside the Cooled Spring Seep (`water_still.gdshader`)
	var cyl_w := CylinderMesh.new()
	cyl_w.top_radius = 2.08
	cyl_w.bottom_radius = 2.08
	cyl_w.height = 0.04
	cyl_w.radial_segments = 20
	var w_mi := MeshInstance3D.new()
	w_mi.name = "CooledSeepWater"
	w_mi.mesh = cyl_w
	w_mi.material_override = _mats["water"] as Material
	w_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	w_mi.position = Vector3(sx, sy + 0.38, sz)
	seep_node.add_child(w_mi)
	_register_structure("cooled_spring_seep", "water_seep", sx, sz, 4.6, seep_node)

	# 2. Central Sunken Stone Cookfire Hearth (`CentralCookfireHearth`) at `(0.0, 21.5)`
	var hx: float = 0.0
	var hz: float = 21.5
	var h_span: Vector2 = KBuild.ground_span(_h_fn, hx, hz, 0.0, 4.2, 4.2)
	var hy: float = h_span.y
	var h_bot: float = h_span.x - 0.55

	var Bh := KBuild.new()
	Bh.push(Transform3D(Basis.IDENTITY, Vector3(hx, 0.0, hz)))
	Bh.cone("flag", 0.0, 0.0, h_bot, hy + 0.06, 4.1, 3.95, 12, true, false, true)
	Bh.shell("stone", 0.0, 0.0, hy + 0.04, hy + 0.42, 1.55, 1.48, 1.08, 1.08, 12, 0.0, 0.0, true, true)
	# 4 split-timber benches surrounding the fire pit
	for bi: int in range(4):
		var ba: float = float(bi) * PI * 0.5 + PI * 0.25
		var bx_b: float = cos(ba) * 2.85
		var bz_b: float = sin(ba) * 2.85
		Bh.box_bevel("timber", Vector3(bx_b, hy + 0.44, bz_b), Vector3(2.15, 0.12, 0.44), 0.03, -ba + PI * 0.5)
		for leg_s: float in [-0.75, 0.75]:
			var lofs: Vector3 = Basis(Vector3.UP, -ba + PI * 0.5) * Vector3(leg_s, 0.0, 0.0)
			Bh.box_bevel("stone", Vector3(bx_b + lofs.x, hy + 0.22, bz_b + lofs.z), Vector3(0.28, 0.34, 0.36), 0.03, -ba + PI * 0.5, false)
	Bh.pop()
	var hearth_node: Node3D = Bh.commit(permanent_root, _mats, "CentralCookfireHearth", true, 0.045)
	_register_structure("central_cookfire_hearth", "cookfire", hx, hz, 4.1, hearth_node)

	# Summer active fire embers, timber tripod & bronze/ceramic stew kettles (packed away in winter!)
	var Bf := KBuild.new()
	Bf.push(Transform3D(Basis.IDENTITY, Vector3(hx, 0.0, hz)))
	Bf.cone("ember", 0.0, 0.0, hy + 0.06, hy + 0.26, 0.92, 0.35, 10, true, false, false)
	for ti: int in range(3):
		var ta: float = float(ti) / 3.0 * TAU
		Bf.ramp("raw_wood", Vector3(cos(ta) * 1.18, hy + 0.35, sin(ta) * 1.18), Vector3(0.0, hy + 1.85, 0.0), 0.09, 0.09, 0.0, "", false)
	Bf.cone("bronze", 0.0, 0.0, hy + 0.62, hy + 1.04, 0.28, 0.36, 12, true, true, false)
	Bf.pop()
	hearth_summer_fire = Bf.commit(hearth_node, _mats, "SummerCookfireKettle", true, 0.03)
	var fire_light := OmniLight3D.new()
	fire_light.name = "CookfireWarmLight"
	fire_light.light_color = Color(1.0, 0.64, 0.28)
	fire_light.light_energy = 1.65
	fire_light.omni_range = 14.0
	fire_light.position = Vector3(hx, hy + 0.85, hz)
	hearth_summer_fire.add_child(fire_light)


func _build_winter_frost_patches() -> void:
	var Bw := KBuild.new()
	for i: int in range(tent_specs.size()):
		var T: Dictionary = tent_specs[i] as Dictionary
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		var gy: float = float(_h_fn.call(tx, tz))
		var r_f: float = maxf(float(T["w"]), float(T["d"])) * 0.38
		Bw.cone("alabaster", tx, tz, gy - 0.12, gy + 0.045, r_f + 0.35, r_f * 0.65, 10, true, false, false)
	winter_frost_root = Bw.commit(permanent_root, _mats, "WinterFrostPatches", false, 0.0)
	winter_frost_root.visible = false


func _rebuild_seasonal_tents(is_summer: bool) -> void:
	for ch: Node in seasonal_tents_root.get_children():
		seasonal_tents_root.remove_child(ch)
		ch.free()
	tent_colliders_body = null

	# Remove old tent entries from structure_records
	var kept_recs: Array = []
	for r_v: Variant in structure_records:
		var r: Dictionary = r_v as Dictionary
		if not str(r.get("kind", "")).ends_with("tent") and not str(r.get("kind", "")).ends_with("pavilion") and not str(r.get("kind", "")).ends_with("awning"):
			kept_recs.append(r)
	structure_records = kept_recs

	if not is_summer:
		stats["pitched_tents"] = 0
		return

	var kdir: String = _kit_dir_for("tents")
	var city := KratorMultikitCity.new(kdir, "tents")
	var lots: Array = []
	tent_colliders_body = StaticBody3D.new()
	tent_colliders_body.name = "SeasonalTentColliders"
	seasonal_tents_root.add_child(tent_colliders_body)

	for T_v: Variant in tent_specs:
		var T: Dictionary = (T_v as Dictionary).duplicate()
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		var ry: float = float(T["ry"])
		var tw: float = float(T["w"])
		var td: float = float(T["d"])
		var th: float = float(T["h"])
		var span: Vector2 = KBuild.ground_span(_h_fn, tx, tz, ry, tw * 0.46, td * 0.46)
		var ty: float = (span.y if _ext_terrain else span.x) - 0.02
		T["y"] = ty
		city.only_protos["tents:%s#0" % str(T["key"])] = true
		lots.append(T)

		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(maxf(1.4, tw * 0.80), maxf(1.8, th * 0.88), maxf(1.4, td * 0.80))
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(tx, ty + bs.size.y * 0.5, tz))
		tent_colliders_body.add_child(cs)
		_register_structure(str(T["id"]), str(T["role"]), tx, tz, maxf(tw, td) * 0.52)

	# Also place 2 struck pony-loads beside the SE Pack-Frame Rack in summer!
	for pi: int in range(2):
		var px_l: float = 28.2 + float(pi) * 2.1
		var pz_l: float = 33.2 + float(pi) * 0.8
		var py_l: float = float(_h_fn.call(px_l, pz_l)) - 0.01
		city.only_protos["tents:tn-struck-pony-load#0"] = true
		lots.append({
			"id": "struck_pack_%d" % pi,
			"kit": "tents",
			"key": "tn-struck-pony-load",
			"v": 0,
			"x": px_l,
			"y": py_l,
			"z": pz_l,
			"ry": 0.4 * float(pi),
			"w": 1.5,
			"d": 2.5,
			"h": 1.22,
		})

	city.ensure_kit("tents")
	var plan_root: Node3D = city.build_plan({"lots": lots}, {})
	plan_root.name = "PitchedTentMeshes"
	seasonal_tents_root.add_child(plan_root)
	_bevel_and_upgrade_multimeshes(plan_root)
	stats["pitched_tents"] = tent_specs.size()


func _rebuild_seasonal_crowd(is_summer: bool) -> void:
	citizens.clear()
	if crowd != null and is_instance_valid(crowd):
		people_holder.remove_child(crowd)
		crowd.free()
	crowd = null
	for ch: Node in people_holder.get_children():
		people_holder.remove_child(ch)
		ch.free()

	if not is_summer:
		stats["population"] = 0
		stats["priests"] = 0
		stats["hands"] = 0
		return

	var crowd_specs: Array[Dictionary] = []

	# 1. Six Dalab Genepriests (6): examining drying frames, seed store chests, and north Hearths grove specimens
	var priest_targets: Array = [
		Vector2(-9.5, -4.5),
		Vector2(0.0, -6.0),
		Vector2(9.5, -4.5),
		Vector2(0.0, 9.5),
		Vector2(2.0, -56.0),
		Vector2(-14.0, -54.0),
	]
	for i: int in range(6):
		var T_p: Dictionary = tent_specs[i] as Dictionary
		var hx: float = float(T_p["x"]) * 0.84
		var hz: float = float(T_p["z"]) + 3.2
		var home_p := Vector3(hx, float(_h_fn.call(hx, hz)), hz)
		var wt2: Vector2 = priest_targets[i] as Vector2
		var work_p := Vector3(wt2.x, float(_h_fn.call(wt2.x, wt2.y)), wt2.y)
		var sex: String = "f" if (i % 2 == 1) else "m"
		var nm_rec: Dictionary = KSimNames.draw_person("dalab_camp", "priest_%02d" % i, "dalab", sex, "noble", {}, 7)
		var people_id: String = "giants" if (i == 0) else "dalabites"
		var tier_id: String = "temple" if (i == 0) else ("arch_biologist" if i < 4 else "noble")
		var cid: String = "dalab_priest_%02d" % i
		citizens.append({
			"id": cid,
			"name": str(nm_rec.get("name", cid)),
			"role": "genepriest",
			"people": people_id,
			"tier": tier_id,
			"home": home_p,
			"work": work_p,
			"pos": home_p.lerp(work_p, 0.65),
			"phase": float(i) * 0.17,
			"activity": "specimen_assay" if i < 4 else "grove_survey",
		})
		var cspec := {
			"id": cid,
			"people": people_id,
			"tier": tier_id,
			"body": "mpfb_giant" if people_id == "giants" else ("mpfb_female" if sex == "f" else "mpfb_male"),
			"seed": 7100 + i * 41,
			"schedules": {
				"day": [
					KratorSimCrowdScript._wp(home_p, 4.0),
					KratorSimCrowdScript._wp(work_p, 5.5),
				],
			},
		}
		if people_id == "giants":
			cspec["scale"] = 2.0
			cspec["mods"] = ["mod_arms_flesh"]
		crowd_specs.append(cspec)

	# 2. Thirty-Four Thalaba Hired Hands (34): hauling water from Cooled Seep, sorting seed trays, tending cookfire, patrolling tracks
	var hand_work_posts: Array = [
		[30.5, -4.0, "water_hauling"],
		[26.0, 0.5,  "water_hauling"],
		[-9.0, 15.5, "seed_sorting"],
		[9.5,  15.5, "seed_sorting"],
		[-18.0, 17.5,"seed_sorting"],
		[-6.0, -3.5, "seed_sorting"],
		[6.0,  -3.5, "seed_sorting"],
		[-2.5, 20.5, "cookfire_tending"],
		[2.8,  21.5, "cookfire_tending"],
		[0.5,  24.2, "cookfire_tending"],
		[21.5, 35.5, "gate_watch"],
		[28.5, 33.5, "pack_staging"],
		[40.0, 50.0, "track_patrol"],
		[1.5, -36.0, "grove_wax_haul"],
		[-4.0,-44.0, "grove_wax_haul"],
	]
	var hand_tiers: Array = ["town", "craft_cacao_tea_hand", "warehouseman", "salvager_xanadui"]
	for j: int in range(34):
		var t_idx: int = 6 + (j % 12)
		var T_h: Dictionary = tent_specs[t_idx] as Dictionary
		var dir_in: Vector2 = (Vector2(0.0, 10.0) - Vector2(float(T_h["x"]), float(T_h["z"]))).normalized()
		var jit: float = float((j / 12) - 1) * 1.65
		var perp := Vector2(-dir_in.y, dir_in.x)
		var hx2: float = float(T_h["x"]) + dir_in.x * 4.4 + perp.x * jit
		var hz2: float = float(T_h["z"]) + dir_in.y * 4.4 + perp.y * jit
		var home_h := Vector3(hx2, float(_h_fn.call(hx2, hz2)), hz2)
		var wp_rec: Array = hand_work_posts[j % hand_work_posts.size()] as Array
		var wx2: float = float(wp_rec[0]) + cos(float(j) * 1.9) * 1.35
		var wz2: float = float(wp_rec[1]) + sin(float(j) * 1.9) * 1.35
		var work_h := Vector3(wx2, float(_h_fn.call(wx2, wz2)), wz2)
		var sex_h: String = "f" if (j % 3 == 2) else "m"
		var nm_h: Dictionary = KSimNames.draw_person("dalab_camp", "hand_%02d" % j, "xanadu", sex_h, "common", {}, 7)
		var tier_h: String = str(hand_tiers[j % hand_tiers.size()])
		var cid_h: String = "thalaba_hand_%02d" % j
		citizens.append({
			"id": cid_h,
			"name": str(nm_h.get("name", cid_h)),
			"role": "hired_hand",
			"people": "xanadu",
			"tier": tier_h,
			"home": home_h,
			"work": work_h,
			"pos": home_h.lerp(work_h, fposmod(0.22 + float(j) * 0.19, 1.0)),
			"phase": float(j) * 0.11,
			"activity": str(wp_rec[2]),
		})
		crowd_specs.append({
			"id": cid_h,
			"people": "xanadu",
			"tier": tier_h,
			"body": "mpfb_female" if sex_h == "f" else "mpfb_male",
			"seed": 7400 + j * 29,
			"schedules": {
				"day": [
					KratorSimCrowdScript._wp(home_h, 3.5),
					KratorSimCrowdScript._wp(work_h, 4.5),
				],
			},
		})

	stats["priests"] = 6
	stats["hands"] = 34
	stats["population"] = citizens.size()

	if enable_crowd and KratorSimCrowdScript.has_character_pieces():
		var c := KratorSimCrowdScript.new()
		c.name = "DalabCampSimCrowd"
		c.mode = "esper"
		c.ground_fn = _h_fn
		c.set("cloth_hero_dist", 0.0)
		c.set("spawn_specs", crowd_specs)
		c.set("spawn_batch_per_frame", 6)
		people_holder.add_child(c)
		crowd = c


func set_season(new_season: String) -> void:
	season = "winter" if new_season == "winter" else "summer"
	var is_summer: bool = (season == "summer")
	stats["season"] = season

	if drying_summer_root != null:
		drying_summer_root.visible = is_summer
	stats["drying_frames_laden"] = is_summer

	if seed_store_awning != null:
		seed_store_awning.visible = is_summer
	if seed_store_shutters != null:
		seed_store_shutters.visible = not is_summer
	stats["seed_store_shuttered"] = not is_summer

	if hearth_summer_fire != null:
		hearth_summer_fire.visible = is_summer
	if winter_frost_root != null:
		winter_frost_root.visible = not is_summer

	# Recompute thermal metrics from permanent structures + active seasonal tents
	stats["min_thermal_clearance_m"] = INF
	stats["max_structure_soil_temp_c"] = -INF
	_rebuild_seasonal_tents(is_summer)
	for r_v: Variant in structure_records:
		var r: Dictionary = r_v as Dictionary
		var clr: float = float(r["warm_disc_clearance_m"])
		var st_c: float = float(r["soil_temp_c"])
		if clr < float(stats["min_thermal_clearance_m"]):
			stats["min_thermal_clearance_m"] = clr
		if st_c > float(stats["max_structure_soil_temp_c"]):
			stats["max_structure_soil_temp_c"] = st_c

	_rebuild_seasonal_crowd(is_summer)


func step_sim(dt: float, hour_24: float = 10.5, cam_pos: Vector3 = Vector3.ZERO) -> void:
	_sim_time += dt
	for i: int in range(citizens.size()):
		var c: Dictionary = citizens[i] as Dictionary
		var u: float = 0.5 + 0.5 * sin(_sim_time * 0.28 + float(c["phase"]) * TAU)
		var p0: Vector3 = c["home"] as Vector3
		var p1: Vector3 = c["work"] as Vector3
		var p: Vector3 = p0.lerp(p1, u)
		p.y = float(_h_fn.call(p.x, p.z))
		c["pos"] = p
	if crowd != null and is_instance_valid(crowd):
		crowd.call("step_crowd", dt, hour_24, 0.0, cam_pos)
