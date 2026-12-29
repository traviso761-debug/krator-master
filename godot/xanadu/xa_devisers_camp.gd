extends RefCounted
## Kāmp — The Rare Devisers' Semi-Permanent Expedition Camp at Godshearth (`settlements/devisers-camp/PLAN.md`).
## Sited at `px [839, 1398]` (`+3,625 m`), on the south shore of the hot caldera lake & the *Āirã Siṭrīm* warm outlet river,
## with the `tube_god_ssw_14` pyroduct lava-tube mouth carved into the east basalt scarp.
## Shared by the standalone scene (`res://devisers_camp.tscn` / `res://devisers_camp.gd`) and the open-world mount
## (`res://xanadu/xa_godshearth_camps_mount.gd` -> `mount_devisers_camp(parent, height_fn)`):
##   - Real scale-model 5.1 Godshearth basin ground (`+3,624.9 m`), steaming geothermal Hot Caldera Lake along the north shore
##     (`water_still.gdshader` + mineral travertine/sulfur crust rim + rising steam banks), *Āirã Siṭrīm* warm outlet stream
##     (`water_flow.gdshader`) curving SW under a stone pack-bridge, NW fumarole sulfur diggings, and the vaulted
##     `tube_god_ssw_14` lava-tube mouth in the east basalt scarp (gleaming crystal veins, timber shoring, winch & crates);
##   - Permanent beveled Xanadu stone core (`KBuild` + `XaPbrMaterials` + `xanadu`/`thalaba` subset kit packs):
##     Counting House & Iron-Bound Rarities Strongroom, Sulfur Sheds & Mineral-Wax Store, Outfitting Yard & Mule Corrals
##     with active walking pack-mule caravan, SW Watch Tower, Warm-Outlet Bathhouse (*Bāṭh*), and South Gate Imperial Decree
##     Shrine (`kscript_plaques.gd` carved seal-script stele, `0` English `Label3D`s);
##   - Seasonal Tent Field & Embodied Crowd: `"summer"` (`150` people: `30` Devisers/factors/guards + `120` Thalaba sulfur
##     diggers, crystal haulers, muleteers & bathers across `32` ordered rows of `tn-dress-xanadu` silk pavilions & plain
##     canvas worker tents) vs `"winter"` (`7` winter keepers garrisoning the shuttered Counting House, Watch Tower & *Bāṭh*
##     with all summer tent rows struck to stone guy-rings & gravel pads).

const KBuild := preload("res://krator/kbuild.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const KScript := preload("res://krator/kscript_plaques.gd")
const GhHearthFlora := preload("res://godshearth/gh_hearth_flora.gd")
const GhStationLook := preload("res://godshearth/gh_station_look.gd")
const SamplerScript := preload("res://krator/biome_testbed_sampler.gd")
const PrismaticSpringShader := preload("res://shaders/gh_prismatic_spring.gdshader")
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const FLOW_SHADER := preload("res://shaders/water_flow.gdshader")
const KSimNames := preload("res://krator/ksim_names.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const KratorCaravanSpawnerScript := preload("res://krator/caravan_spawner.gd")

const SITE_PX := Vector2(839.0, 1398.0)
const SPHERE_ORIGIN := Vector2(-238477.9, -80229.9)
const DATUM_M := 3624.9
const LAKE_WATER_Y := 3623.6
const GRID_N := 257
const GRID_CELL := 4.0
const GRID_HALF := 512.0

const KIT_DIR_PRIMARY := "res://data/devisers_camp/kits"
const KIT_DIR_FALLBACK := "res://data/kits"

# Real Scale-Model 5.1 elevation patch around px [839, 1398] (metres ASL)
const SCALE_GRID_STEP := 256.0
const SCALE_H_5X5 := [
	[3639.8, 3643.8, 3641.1, 3641.1, 3660.6],
	[3622.7, 3626.8, 3628.8, 3642.2, 3664.7],
	[3621.2, 3625.3, 3624.9, 3654.8, 3680.0],
	[3638.8, 3634.0, 3624.0, 3656.1, 3690.9],
	[3652.4, 3642.6, 3622.6, 3655.2, 3694.0],
]

# Scalding fumarole vents & hot-lake thermal boiling zones (>= 26..78 °C; strict keep-out for all tents & buildings!)
const THERMAL_HAZARDS := [
	{"id": "fumarole_nw_0", "x": -118.0, "z": -64.0, "pool_r": 7.5,  "warm_r": 18.0, "core_t": 74.0, "kind": "mud"},
	{"id": "fumarole_nw_1", "x": -142.0, "z": -44.0, "pool_r": 6.5,  "warm_r": 16.5, "core_t": 68.0, "kind": "mud"},
	{"id": "fumarole_nw_2", "x": -104.0, "z": -88.0, "pool_r": 8.5,  "warm_r": 19.5, "core_t": 72.0, "kind": "prismatic"},
	{"id": "lake_boil_n_0", "x": -22.0,  "z": -132.0,"pool_r": 16.0, "warm_r": 28.0, "core_t": 66.0, "kind": "prismatic"},
	{"id": "lake_boil_n_1", "x": 46.0,   "z": -128.0,"pool_r": 14.0, "warm_r": 26.0, "core_t": 62.0, "kind": "pool"},
]

# Āirã Siṭrīm warm outlet stream centerline (leaving the hot lake SW bay at (-64, -108) and curving SW)
const STREAM_PTS := [
	Vector2(-62.0, -112.0),
	Vector2(-64.0, -82.0),
	Vector2(-65.0, -50.0),
	Vector2(-66.0, -18.0),
	Vector2(-66.0, 18.0),
	Vector2(-68.0, 52.0),
	Vector2(-78.0, 96.0),
	Vector2(-96.0, 148.0),
	Vector2(-120.0, 210.0),
]

# Diverted warm channel branching from Āirã Siṭrīm through the vaulted Bāṭh (-48, -18) and rejoining downstream
const BATH_LEAT_PTS := [
	Vector2(-64.5, -56.0),
	Vector2(-52.0, -38.0),
	Vector2(-48.0, -18.0),
	Vector2(-52.0, 2.0),
	Vector2(-65.5, 14.0),
]

# Permanent Xanadu & Thalaba stone core kit pieces (standing year-round)
const PERMANENT_KIT_LOTS := [
	{"id": "devisers_hall",      "kit": "thalaba", "key": "tb_devisers",       "v": 0, "x": 0.0,   "z": -46.0, "ry": 0.0,       "w": 52.0, "d": 42.0, "h": 13.0, "role": "devisers_factor_house", "collide": true},
	{"id": "strongroom_annex",   "kit": "xanadu",  "key": "xa_treasury",       "v": 0, "x": -26.0, "z": -14.0, "ry": 0.0,       "w": 26.0, "d": 24.0, "h": 15.0, "role": "treasury_annex",       "collide": true},
	{"id": "clerk_customs",      "kit": "xanadu",  "key": "xa_customs_house",  "v": 0, "x": 24.0,  "z": -16.0, "ry": 0.0,       "w": 22.0, "d": 18.0, "h": 10.0, "role": "clerk_office",         "collide": true},
	{"id": "sulfur_works_shed",  "kit": "xanadu",  "key": "xa_sulfur_works",   "v": 0, "x": 54.0,  "z": -22.0, "ry": -PI * 0.5, "w": 28.0, "d": 22.0, "h": 6.0,  "role": "sulfur_shed",          "collide": true},
	{"id": "wax_sorting_shed",   "kit": "xanadu",  "key": "xa_sorting_shed",   "v": 0, "x": 54.0,  "z": 6.0,   "ry": -PI * 0.5, "w": 30.0, "d": 11.0, "h": 5.5,  "role": "wax_shed",             "collide": true},
	{"id": "wax_warehouse",      "kit": "xanadu",  "key": "xa_warehouse",      "v": 0, "x": 56.0,  "z": 28.0,  "ry": -PI * 0.5, "w": 30.0, "d": 20.0, "h": 11.0, "role": "wax_store",            "collide": true},
	{"id": "sulfur_calcarone_0", "kit": "thalaba", "key": "tb_calcarone",      "v": 0, "x": -78.0, "z": -42.0, "ry": 0.4,       "w": 12.0, "d": 12.0, "h": 4.5,  "role": "calcarone_kiln",       "collide": true},
	{"id": "mule_corral_main",   "kit": "xanadu",  "key": "xa_corral",         "v": 0, "x": 46.0,  "z": 56.0,  "ry": 0.0,       "w": 20.0, "d": 20.0, "h": 1.6,  "role": "mule_corral",          "collide": false},
	{"id": "mule_pens_east",     "kit": "xanadu",  "key": "xa_pens",           "v": 0, "x": 68.0,  "z": 56.0,  "ry": 0.0,       "w": 14.0, "d": 14.0, "h": 1.6,  "role": "mule_pens",            "collide": false},
	{"id": "keeper_bunkhouse",   "kit": "xanadu",  "key": "xa_mine_bunkhouse", "v": 0, "x": -25.0, "z": 6.0,   "ry": 0.0,       "w": 22.0, "d": 9.0,  "h": 5.0,  "role": "keeper_quarters",      "collide": true},
	{"id": "sw_watchhouse",      "kit": "thalaba", "key": "tb_watchhouse",     "v": 0, "x": -45.0, "z": 86.0,  "ry": 0.35,      "w": 14.0, "d": 14.0, "h": 8.0,  "role": "watchhouse",           "collide": true},
	{"id": "bath_plunge_court",  "kit": "xanadu",  "key": "xa_plunge_pool",    "v": 0, "x": -48.0, "z": -31.0, "ry": 0.0,       "w": 8.0,  "d": 8.0,  "h": 4.0,  "role": "bath_plunge",          "collide": false},
	{"id": "wayside_shrine_kit", "kit": "xanadu",  "key": "xa_wayside_shrine", "v": 0, "x": 14.0,  "z": 78.0,  "ry": PI,        "w": 6.0,  "d": 6.0,  "h": 4.0,  "role": "gate_shrine_kit",      "collide": true},
	{"id": "outlet_pack_bridge", "kit": "xanadu",  "key": "xa_bridge",         "v": 0, "x": -66.0, "z": 18.0,  "ry": PI * 0.5,  "w": 13.0, "d": 20.0, "h": 3.0,  "role": "pack_bridge",          "collide": false},
]

const TUBE_PORTAL_POS := Vector2(138.0, -8.0)
const WATCH_TOWER_POS := Vector2(-46.0, 72.0)
const BATHHOUSE_POS := Vector2(-48.0, -18.0)
const COUNTING_HOUSE_POS := Vector2(0.0, -14.0)
const DECREE_SHRINE_POS := Vector2(-8.0, 78.0)


class BasinSampler extends "res://krator/biome_testbed_sampler.gd":
	var h_fn: Callable = Callable()

	func terrain_h(x: float, z: float) -> float:
		if h_fn.is_valid():
			return float(h_fn.call(x, z))
		return DATUM_M

	func water_h(_x: float, z: float) -> float:
		return LAKE_WATER_Y if z < -104.0 else -1e9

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
var pads: Array = []
var tent_specs: Array = []             # 32 ordered tent rows (10 Deviser silk/command pavilions + 22 plain canvas worker tents)
var structure_records: Array = []
var citizens: Array = []               # 150 in summer, 7 keepers in winter
var mule_units: Array = []             # active walking pack-mule caravan units
var mule_route: PackedVector3Array = PackedVector3Array()
var mule_route_len: float = 0.0
var stats: Dictionary = {}

var camp_root: Node3D = null
var permanent_root: Node3D = null
var water_holder: Node3D = null
var lava_tube_root: Node3D = null
var seasonal_tents_root: Node3D = null
var tent_colliders_body: StaticBody3D = null
var winter_shutters_root: Node3D = null
var winter_frost_root: Node3D = null
var summer_fires_root: Node3D = null
var caravan_root: Node3D = null
var caravan_spawner: Node3D = null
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
	_build_tent_field_specs()
	_build_pads()


func _kit_dir_for(kit_id: String) -> String:
	var p: String = "%s/%s.glb" % [KIT_DIR_PRIMARY, kit_id]
	if FileAccess.file_exists(p):
		return KIT_DIR_PRIMARY
	return KIT_DIR_FALLBACK


func _build_tent_field_specs() -> void:
	tent_specs.clear()
	# Ordered rows across the graded south-central tent field: x in [-26 .. +26], z in [20 .. 64]
	# Row 0 (z = 20.0): 5 `tn-dress-xanadu` Sultanate Silk Deviser/Factor Pavilions
	for c0: int in range(5):
		var x0: float = -22.0 + float(c0) * 11.0
		tent_specs.append({
			"id": "deviser_silk_r0_%d" % c0,
			"kit": "tents",
			"key": "tn-dress-xanadu",
			"v": 0,
			"x": x0,
			"z": 20.0,
			"ry": 0.0,
			"w": 9.5,
			"d": 9.5,
			"h": 5.1,
			"role": "deviser_silk_pavilion",
		})
	# Row 1 (z = 32.0): 3 `tn-dress-xanadu` Silk Factor Pavilions + 2 `tn-marquee-m` Assay/Command Marquees
	for c1: int in range(5):
		var x1: float = -22.0 + float(c1) * 11.0
		var k1: String = "tn-dress-xanadu" if c1 < 3 else "tn-marquee-m"
		tent_specs.append({
			"id": "deviser_silk_r1_%d" % c1,
			"kit": "tents",
			"key": k1,
			"v": 0,
			"x": x1,
			"z": 32.0,
			"ry": PI,
			"w": 9.5,
			"d": 9.5,
			"h": 5.1,
			"role": "deviser_silk_pavilion",
		})
	# Rows 2, 3, 4 (z = 43.5, 53.5, 63.0): 22 Plain Canvas Thalaba Miner, Sulfur Digger, Crystal Hauler & Muleteer Tents
	var worker_rows: Array = [
		[43.5, ["tn-ridge-m", "tn-bell-m", "tn-ridge-m", "tn-roundend-m", "tn-ridge-m", "tn-bell-m", "tn-ridge-s"]],
		[53.5, ["tn-ridge-s", "tn-ridge-m", "tn-bell-m", "tn-awning-m", "tn-bell-m", "tn-ridge-m", "tn-ridge-s", "tn-wedge-m"]],
		[63.0, ["tn-wedge-m", "tn-ridge-s", "tn-ridge-m", "tn-roundend-m", "tn-ridge-m", "tn-ridge-s", "tn-wedge-m"]],
	]
	var dims_by_key: Dictionary = {
		"tn-ridge-m": [7.6, 8.4, 3.45],
		"tn-ridge-s": [6.6, 6.8, 3.05],
		"tn-bell-m": [10.5, 10.5, 4.80],
		"tn-roundend-m": [11.2, 7.4, 3.50],
		"tn-awning-m": [5.4, 5.0, 2.80],
		"tn-wedge-m": [3.2, 5.2, 1.75],
	}
	var w_idx: int = 0
	for ri: int in range(worker_rows.size()):
		var rdef: Array = worker_rows[ri] as Array
		var rz: float = float(rdef[0])
		var keys: Array = rdef[1] as Array
		var n_cols: int = keys.size()
		for ci: int in range(n_cols):
			var ks: String = str(keys[ci])
			var dm: Array = dims_by_key[ks] as Array
			var span_x: float = 56.0
			var wx: float = -26.0 + (float(ci) / maxf(1.0, float(n_cols - 1))) * span_x
			# Keep central south gate avenue (x in [-4..+4] at z > 58) clear!
			if rz > 58.0 and absf(wx) < 6.5:
				wx += 7.5 if wx >= 0.0 else -7.5
			tent_specs.append({
				"id": "worker_tent_%02d" % w_idx,
				"kit": "tents",
				"key": ks,
				"v": 0,
				"x": wx,
				"z": rz,
				"ry": 0.0 if (ri % 2 == 0) else PI,
				"w": float(dm[0]),
				"d": float(dm[1]),
				"h": float(dm[2]),
				"role": "worker_canvas_tent",
			})
			w_idx += 1


static func stream_distance_and_bed(x: float, z: float) -> Vector2:
	var p := Vector2(x, z)
	var best_d: float = INF
	var best_u: float = 0.0
	var total_seg: float = float(STREAM_PTS.size() - 1)
	for i: int in range(STREAM_PTS.size() - 1):
		var a: Vector2 = STREAM_PTS[i] as Vector2
		var b: Vector2 = STREAM_PTS[i + 1] as Vector2
		var ab: Vector2 = b - a
		var t: float = clampf((p - a).dot(ab) / maxf(1.0, ab.length_squared()), 0.0, 1.0)
		var d: float = p.distance_to(a + ab * t)
		if d < best_d:
			best_d = d
			best_u = (float(i) + t) / total_seg
	var water_y: float = lerpf(LAKE_WATER_Y - 0.05, LAKE_WATER_Y - 3.10, best_u)
	return Vector2(best_d, water_y)


func _raw_basin_height(x: float, z: float) -> float:
	var gx: float = clampf(x / SCALE_GRID_STEP + 2.0, 0.0, 4.0)
	var gz: float = clampf(z / SCALE_GRID_STEP + 2.0, 0.0, 4.0)
	var ix: int = clampi(int(floor(gx)), 0, 3)
	var iz: int = clampi(int(floor(gz)), 0, 3)
	var tx: float = gx - float(ix)
	var tz: float = gz - float(iz)
	var r0: Array = SCALE_H_5X5[iz] as Array
	var r1: Array = SCALE_H_5X5[iz + 1] as Array
	var base: float = lerpf(
		lerpf(float(r0[ix]), float(r0[ix + 1]), tx),
		lerpf(float(r1[ix]), float(r1[ix + 1]), tx),
		tz
	)
	var n1: float = SamplerScript.vnoise2(x * 0.015 - 1.4, z * 0.015 + 2.1, 8609) - 0.5
	var n2: float = SamplerScript.vnoise2(x * 0.045 + 0.8, z * 0.045 - 1.7, 8623) - 0.5
	var camp_box: float = maxf(absf(x - 10.0) / 72.0, absf(z - 12.0) / 76.0)
	var h: float = base + (n1 * 2.1 + n2 * 0.55) * smoothstep(0.92, 1.45, camp_box)

	# Level the main camp bench cleanly at +3,625.25 m so stone core & ordered tent rows sit dead-flat above the lake (+3,623.6 m)
	var bench_w: float = 1.0 - smoothstep(0.90, 1.38, camp_box)
	h = lerpf(h, DATUM_M + 0.35, bench_w)

	# South-West Watch Tower rocky rise at (-46, 76) (+5.6 m commanding knoll, clear of the tent field x >= -28, z <= 63!)
	var d_wt: float = Vector2(x - (-46.0), z - 76.0).length()
	if d_wt < 23.0:
		h += 5.6 * (1.0 - smoothstep(8.0, 22.0, d_wt))

	# East Basalt Scarp rising sharply around `tube_god_ssw_14` portal (x >= 136, z around -8):
	# Flat haulage apron & walkable tunnel bore (x in [104..156], |z - (-8)| <= 3.8 m kept at apron_y under the vaulted basalt arch!),
	# while the surrounding basalt scarp cliffs rise +24.5 m on both flanks and over the rear!
	if x > 92.0 and absf(z - TUBE_PORTAL_POS.y) < 68.0:
		var z_off: float = absf(z - TUBE_PORTAL_POS.y)
		var z_w: float = 1.0 - smoothstep(36.0, 66.0, z_off)
		var apron_y: float = DATUM_M + 0.85
		if x <= 136.5:
			var aw: float = smoothstep(94.0, 112.0, x) * z_w
			h = lerpf(h, apron_y, aw)
		else:
			var scarp_rise: float = 24.5 * smoothstep(136.5, 154.0, x)
			var scarp_h: float = lerpf(h, apron_y + scarp_rise, z_w)
			# Carve walkable pyroduct tunnel floor bore (x in [136.5..156.5], |z - (-8)| <= 3.8 m) roofed by LavaTubeMouth_tube_god_ssw_14
			if x <= 157.5 and z_off < 7.5:
				var bore_x: float = 1.0 - smoothstep(154.5, 157.5, x)
				var bore_z: float = 1.0 - smoothstep(3.6, 7.2, z_off)
				scarp_h = lerpf(scarp_h, apron_y, bore_x * bore_z)
			h = scarp_h

	# Steaming Hot Caldera Lake basin along the north shore (z < -104 m, curving gently with noise)
	var shore_z: float = -104.0 + 7.5 * sin(x * 0.022) + 4.0 * cos(x * 0.051)
	if z < shore_z + 14.0:
		var lake_t: float = smoothstep(shore_z + 12.0, shore_z - 22.0, z)
		h = lerpf(h, LAKE_WATER_Y - 5.2, lake_t)

	# Āirã Siṭrīm warm outlet stream channel carved smoothly through the west flank
	var sd: Vector2 = stream_distance_and_bed(x, z)
	if sd.x < 17.0 and z >= shore_z - 4.0:
		var cw: float = 1.0 - smoothstep(5.2, 16.5, sd.x)
		h = minf(h, lerpf(h, sd.y - 1.35, cw))

	# Diverted warm channel under the Bāṭh (-48, -18)
	var best_ld: float = INF
	for li: int in range(BATH_LEAT_PTS.size() - 1):
		var la: Vector2 = BATH_LEAT_PTS[li] as Vector2
		var lb: Vector2 = BATH_LEAT_PTS[li + 1] as Vector2
		var lab: Vector2 = lb - la
		var lt: float = clampf((Vector2(x, z) - la).dot(lab) / maxf(1.0, lab.length_squared()), 0.0, 1.0)
		best_ld = minf(best_ld, Vector2(x, z).distance_to(la + lab * lt))
	if best_ld < 4.5:
		var lw2: float = 1.0 - smoothstep(1.6, 4.4, best_ld)
		h = minf(h, lerpf(h, LAKE_WATER_Y - 1.15, lw2))

	return h


func _build_pads() -> void:
	pads.clear()
	# Counting House courtyard pad
	pads.append({"x": COUNTING_HOUSE_POS.x, "z": COUNTING_HOUSE_POS.y, "rx": 12.0, "rz": 9.0, "ry": 0.0, "y": DATUM_M + 0.45})
	# Custom Sulfur & Wax Vented Shed pad
	pads.append({"x": 34.0, "z": 6.0, "rx": 8.5, "rz": 14.0, "ry": 0.0, "y": DATUM_M + 0.40})
	# Outfitting yard & custom corral pad
	pads.append({"x": 34.0, "z": 36.0, "rx": 13.0, "rz": 11.0, "ry": 0.0, "y": DATUM_M + 0.35})
	# Watch Tower summit pad on SW rise
	pads.append({"x": WATCH_TOWER_POS.x, "z": WATCH_TOWER_POS.y, "rx": 8.5, "rz": 8.5, "ry": 0.0, "y": _raw_basin_height(WATCH_TOWER_POS.x, WATCH_TOWER_POS.y)})
	# Gate Decree Shrine pad
	pads.append({"x": DECREE_SHRINE_POS.x, "z": DECREE_SHRINE_POS.y, "rx": 5.5, "rz": 5.5, "ry": 0.0, "y": _raw_basin_height(DECREE_SHRINE_POS.x, DECREE_SHRINE_POS.y)})
	# Permanent kit lots (excluding bridge & bath plunge which straddle water)
	for L_v: Variant in PERMANENT_KIT_LOTS:
		var L: Dictionary = L_v as Dictionary
		var rl: String = str(L["role"])
		if rl == "pack_bridge" or rl == "bath_plunge":
			continue
		var lx: float = float(L["x"])
		var lz: float = float(L["z"])
		pads.append({
			"x": lx,
			"z": lz,
			"rx": float(L["w"]) * 0.52 + 1.4,
			"rz": float(L["d"]) * 0.52 + 1.4,
			"ry": float(L["ry"]),
			"y": _raw_basin_height(lx, lz),
		})
	# Tent field gravel pads (rows 0..4)
	for T_v: Variant in tent_specs:
		var T: Dictionary = T_v as Dictionary
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		pads.append({
			"x": tx,
			"z": tz,
			"rx": float(T["w"]) * 0.54 + 0.8,
			"rz": float(T["d"]) * 0.54 + 0.8,
			"ry": float(T["ry"]),
			"y": DATUM_M + 0.35,
		})


func height_at(x: float, z: float) -> float:
	var h: float = _raw_basin_height(x, z)
	# Never flatten over the stream channel or hot lake
	var sd: Vector2 = stream_distance_and_bed(x, z)
	if z < -98.0 or sd.x < 10.5:
		return h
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
		if d < 1.75:
			var w: float = 1.0 - smoothstep(1.0, 1.75, d)
			h = lerpf(h, float(P["y"]), w)
	return h


static func soil_temp_at(x: float, z: float) -> float:
	var base_t: float = 7.2
	if z < -102.0:
		base_t = lerpf(28.0, 62.0, smoothstep(-98.0, -118.0, z))
	var best_t: float = base_t
	var p := Vector2(x, z)
	for D_v: Variant in THERMAL_HAZARDS:
		var D: Dictionary = D_v as Dictionary
		var c := Vector2(float(D["x"]), float(D["z"]))
		var pr: float = float(D["pool_r"])
		var wr: float = float(D["warm_r"])
		var ct: float = float(D["core_t"])
		var dist: float = p.distance_to(c)
		if dist <= pr:
			best_t = maxf(best_t, ct)
		elif dist <= wr:
			best_t = maxf(best_t, lerpf(ct, 26.0, (dist - pr) / maxf(1.0, wr - pr)))
		elif dist <= wr + 20.0:
			best_t = maxf(best_t, lerpf(26.0, 8.0, (dist - wr) / 20.0))
	return best_t


static func min_thermal_clearance(x: float, z: float, footprint_r: float = 0.0) -> float:
	var best: float = (-98.0 - z) * -1.0 - footprint_r # distance south of -98 m hot lake scalding rim
	best = (z - (-96.0)) - footprint_r
	var p := Vector2(x, z)
	for D_v: Variant in THERMAL_HAZARDS:
		var D: Dictionary = D_v as Dictionary
		var c := Vector2(float(D["x"]), float(D["z"]))
		var clr: float = p.distance_to(c) - (float(D["warm_r"]) + footprint_r)
		if clr < best:
			best = clr
	return best


static func warm_materials() -> void:
	XaPbrMaterials.get_palette()
	var hlp: RefCounted = XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.2)


func _ensure_materials() -> void:
	if not _mats.is_empty():
		return
	var pal: Dictionary = XaPbrMaterials.get_palette()
	var hlp: RefCounted = XaPbrMaterials.get_helper()
	_mats = {
		"basalt": pal["slate_wall"],
		"ashlar": pal["terrace_stone"],
		"marble_blk": pal["marble_black"],
		"marble_flr": pal["marble_floor"],
		"sandstone": pal["sandstone_ashlar"],
		"stucco": pal["white_stucco"],
		"ganch": pal["ganch_plaster"],
		"flag": pal["flagstone"],
		"teal": pal["teal_tile"],
		"turq": pal["turquoise_tile"],
		"azure": pal["azure_roof"],
		"gold": pal["gold_trim"],
		"bronze": pal["bronze_trim"],
		"iron": pal["marble_black"],
		"timber": pal["timber_beam"],
		"raw_wood": pal["raw_beam"],
		"carved": pal["carved_wood"],
		"alabaster": pal["alabaster"],
		"carpet": pal["crimson_carpet"],
		"sulfur": hlp.call("make_tinted_marble", Vector3(0.88, 0.78, 0.16), 1.4),
		"wax": hlp.call("make_tinted_marble", Vector3(0.82, 0.70, 0.42), 1.5),
		"travertine": hlp.call("make_tinted_marble", Vector3(0.84, 0.80, 0.68), 2.2),
		"crystal_gold": hlp.call("make_moonglass_material", 1.45, 1.1),
		"crystal_cyan": _make_crystal_vein_mat(Vector3(0.28, 0.86, 0.94), 1.35),
		"decree_script": KScript.order_sign_mat("Imperial Decree of Godshearth", "Summer Licence Only · Rare Devisers"),
	}

	var lake_mat := ShaderMaterial.new()
	lake_mat.shader = STILL_SHADER
	lake_mat.set_shader_parameter("colour", Vector3(0.035, 0.24, 0.28))
	lake_mat.set_shader_parameter("roughness", 0.04)
	_mats["hot_lake_water"] = lake_mat

	var bath_mat := ShaderMaterial.new()
	bath_mat.shader = STILL_SHADER
	bath_mat.set_shader_parameter("colour", Vector3(0.045, 0.30, 0.32))
	bath_mat.set_shader_parameter("roughness", 0.035)
	_mats["bath_water"] = bath_mat

	var flow_mat := ShaderMaterial.new()
	flow_mat.shader = FLOW_SHADER
	flow_mat.set_shader_parameter("colour", Vector3(0.038, 0.19, 0.22))
	flow_mat.set_shader_parameter("foam_colour", Vector3(0.80, 0.88, 0.90))
	flow_mat.set_shader_parameter("flow_speed", 1.25)
	_mats["stream_water"] = flow_mat


func _make_crystal_vein_mat(glow_rgb: Vector3, strength: float) -> ShaderMaterial:
	var hlp: RefCounted = XaPbrMaterials.get_helper()
	var sm: ShaderMaterial = (hlp.call("make_moonglass_material", strength, 1.0) as ShaderMaterial).duplicate() as ShaderMaterial
	sm.set_shader_parameter("tint", Vector3(0.70, 0.88, 0.94))
	sm.set_shader_parameter("glow_col", glow_rgb)
	return sm


func build(parent: Node3D, ext_height: Callable = Callable(), p_season: String = "summer") -> Dictionary:
	var t0: int = Time.get_ticks_msec()
	_ext_terrain = ext_height.is_valid()
	_h_fn = ext_height if _ext_terrain else Callable(self, "height_at")
	season = "winter" if p_season == "winter" else "summer"
	_ensure_materials()

	structure_records.clear()
	citizens.clear()
	mule_units.clear()
	stats = {
		"site_id": "sdevcamp0001",
		"name": "Kāmp",
		"px": [839, 1398],
		"datum_m": DATUM_M,
		"season": season,
		"kit_lots": 0,
		"massing_lots": 0,
		"pitched_tents": 0,
		"tent_pad_rings": 0,
		"hot_lake_meshes": 0,
		"outlet_stream_meshes": 0,
		"fumarole_vents": 0,
		"has_lava_tube": false,
		"lava_tube_crystals": 0,
		"has_counting_house": false,
		"has_bathhouse": false,
		"has_watch_tower": false,
		"has_decree_shrine": false,
		"has_sulfur_wax_sheds": false,
		"has_mule_corrals": false,
		"pack_mules": 0,
		"min_thermal_clearance_m": INF,
		"max_structure_soil_temp_c": -INF,
		"population": 0,
		"devisers": 0,
		"workers": 0,
		"keepers": 0,
		"box_npcs_vis": 0,
	}

	if camp_root != null and is_instance_valid(camp_root):
		camp_root.queue_free()
	camp_root = Node3D.new()
	camp_root.name = "DevisersCampRoot"
	parent.add_child(camp_root)

	water_holder = Node3D.new()
	water_holder.name = "HotLakeAndAiraSitrim"
	camp_root.add_child(water_holder)

	permanent_root = Node3D.new()
	permanent_root.name = "PermanentStoneCore"
	camp_root.add_child(permanent_root)

	lava_tube_root = Node3D.new()
	lava_tube_root.name = "Pyroduct_tube_god_ssw_14"
	camp_root.add_child(lava_tube_root)

	seasonal_tents_root = Node3D.new()
	seasonal_tents_root.name = "SeasonalTentField"
	camp_root.add_child(seasonal_tents_root)

	caravan_root = Node3D.new()
	caravan_root.name = "PackMuleCaravan"
	camp_root.add_child(caravan_root)

	people_holder = Node3D.new()
	people_holder.name = "ExpeditionRoster"
	camp_root.add_child(people_holder)

	_build_hot_lake_outlet_and_fumaroles()
	_build_roads_and_tent_field_pads()
	_build_permanent_kit_lots()
	_build_counting_house_and_strongroom()
	_build_sulfur_and_wax_sheds()
	_build_outfitting_yard_and_mule_corrals()
	_build_watch_tower_bastion()
	_build_warm_outlet_bathhouse()
	_build_gate_decree_shrine()
	_build_lava_tube_mouth_ssw_14()
	_build_caldera_flora()
	_build_winter_frost_and_summer_fires()
	_build_pack_mule_caravan()

	set_season(season)
	stats["build_ms"] = Time.get_ticks_msec() - t0
	return stats


func _register_structure(id: String, kind: String, x: float, z: float, radius: float, node: Node3D = null) -> void:
	var clr: float = min_thermal_clearance(x, z, radius)
	var st_c: float = soil_temp_at(x, z)
	structure_records.append({
		"id": id,
		"kind": kind,
		"x": x,
		"z": z,
		"r": radius,
		"soil_temp_c": st_c,
		"thermal_clearance_m": clr,
		"node": node,
	})
	if clr < float(stats["min_thermal_clearance_m"]):
		stats["min_thermal_clearance_m"] = clr
	if st_c > float(stats["max_structure_soil_temp_c"]):
		stats["max_structure_soil_temp_c"] = st_c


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


func _build_hot_lake_outlet_and_fumaroles() -> void:
	var repo: String = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	var lib_dir: String = repo + "/core/materials/library/"
	var steam_tex: ImageTexture = GhStationLook._build_soft_steam_puff_texture()

	# 1. Steaming Geothermal Hot Caldera Lake along the north sector (z in [-500 .. -100])
	var pm := PlaneMesh.new()
	pm.size = Vector2(960.0, 396.0)
	pm.subdivide_width = 32
	pm.subdivide_depth = 20
	var lake_y: float = (float(_h_fn.call(-20.0, -140.0)) + 2.2) if _ext_terrain else LAKE_WATER_Y
	var lake_mi := MeshInstance3D.new()
	lake_mi.name = "HotCalderaLakeWater"
	lake_mi.mesh = pm
	lake_mi.material_override = _mats["hot_lake_water"] as Material
	lake_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lake_mi.position = Vector3(0.0, lake_y, -302.0)
	water_holder.add_child(lake_mi)
	stats["hot_lake_meshes"] = 1

	# Mineral travertine & yellow sulfur crust shelves along the hot lake's south rim
	var Brim := KBuild.new()
	for i: int in range(22):
		var rx: float = -180.0 + float(i) * 16.5
		var rz: float = -103.5 + 7.2 * sin(rx * 0.022) + 3.8 * cos(rx * 0.051)
		var gy: float = float(_h_fn.call(rx, rz))
		var mat_k: String = "sulfur" if (i % 3 == 0) else "travertine"
		var rr: float = 4.2 + 2.4 * SamplerScript.hash01(i, 5, 8701)
		Brim.cone(mat_k, rx, rz, minf(gy, lake_y) - 0.55, maxf(gy, lake_y) + 0.22, rr * 1.25, rr * 0.85, 10, true, false, false)
	Brim.commit(water_holder, _mats, "HotLakeMineralRim", false, 0.03)

	for sx_st: float in [-110.0, -52.0, 4.0, 62.0]:
		_spawn_steam_plume(water_holder, Vector3(sx_st, lake_y + 0.4, -122.0), 15.0, 22.0, steam_tex)

	# 2. Āirã Siṭrīm Warm Outlet Stream + Bathhouse Warm Diversion Channel (`water_flow.gdshader`)
	_build_stream_ribbon(water_holder, "AiraSitrimStream", STREAM_PTS, 10.6, true)
	_build_stream_ribbon(water_holder, "BathhouseWarmChannel", BATH_LEAT_PTS, 2.8, false)
	stats["outlet_stream_meshes"] = 2

	# Walkable Beveled Stone Pack-Bridge Deck & Abutments over Āirã Siṭrīm at (-66.0, 18.0)
	var bx: float = -66.0
	var bz: float = 18.0
	var g_east: float = float(_h_fn.call(bx + 12.5, bz))
	var g_west: float = float(_h_fn.call(bx - 12.5, bz))
	var deck_y: float = maxf(g_east, g_west) + 0.85
	var bot_y: float = float(_h_fn.call(bx, bz)) - 0.95
	var Bbr := KBuild.new()
	Bbr.push(Transform3D(Basis.IDENTITY, Vector3(bx, 0.0, bz)))
	# East & West stone abutments + approach ramps + central cutwater piers + walkable stone deck & low parapets
	Bbr.box_bevel("ashlar", Vector3(-9.8, (deck_y + bot_y) * 0.5, 0.0), Vector3(4.2, deck_y - bot_y, 6.2), 0.065)
	Bbr.box_bevel("ashlar", Vector3(9.8, (deck_y + bot_y) * 0.5, 0.0), Vector3(4.2, deck_y - bot_y, 6.2), 0.065)
	Bbr.box_bevel("ashlar", Vector3(0.0, (deck_y - 0.35 + bot_y) * 0.5, 0.0), Vector3(1.8, deck_y - 0.35 - bot_y, 5.8), 0.055)
	Bbr.box_bevel("flag", Vector3(0.0, deck_y - 0.22, 0.0), Vector3(19.6, 0.44, 5.8), 0.05)
	Bbr.ramp_solid("flag", Vector3(15.6, g_east - 0.05, 0.0), Vector3(9.6, deck_y, 0.0), 5.4, bot_y)
	Bbr.ramp_solid("flag", Vector3(-15.6, g_west - 0.05, 0.0), Vector3(-9.6, deck_y, 0.0), 5.4, bot_y)
	for side_z: float in [-2.65, 2.65]:
		Bbr.box_bevel("sandstone", Vector3(0.0, deck_y + 0.38, side_z), Vector3(19.4, 0.76, 0.44), 0.04)
	Bbr.pop()
	Bbr.commit(permanent_root, _mats, "AiraSitrimPackBridgeDeck", true, 0.045)

	# 3. Fumarole Sulfur Diggings on the NW flat (`THERMAL_HAZARDS`)
	var smp := BasinSampler.new()
	smp.h_fn = _h_fn
	var mud_mat: ShaderMaterial = _make_spring_mat(2, lib_dir, Color(0.26, 0.24, 0.20), Color(0.52, 0.46, 0.28), Color(0.86, 0.74, 0.14))
	var prism_mat: ShaderMaterial = _make_spring_mat(0, lib_dir, Color(0.015, 0.12, 0.50), Color(0.03, 0.72, 0.82), Color(0.96, 0.36, 0.05))
	var apron_mat: ShaderMaterial = _make_spring_mat(3, lib_dir, Color(0.18, 0.22, 0.16), Color(0.62, 0.58, 0.22), Color(0.92, 0.80, 0.16))

	for hi: int in range(THERMAL_HAZARDS.size()):
		var H: Dictionary = THERMAL_HAZARDS[hi] as Dictionary
		var hx: float = float(H["x"])
		var hz: float = float(H["z"])
		var pr: float = float(H["pool_r"])
		var hy: float = float(_h_fn.call(hx, hz))
		var wy: float = maxf(hy + 0.10, lake_y + 0.06) if hz < -110.0 else (hy + 0.12)
		var d_mi := MeshInstance3D.new()
		d_mi.name = "FumaroleVentPool_%d" % hi
		d_mi.mesh = GhStationLook._build_spring_disc_mesh(pr, 0.14)
		d_mi.position = Vector3(hx, wy, hz)
		d_mi.material_override = mud_mat if str(H["kind"]) == "mud" else prism_mat
		d_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		water_holder.add_child(d_mi)

		if hz > -110.0:
			var am: ArrayMesh = GhStationLook._build_sinter_outflow_apron_mesh(smp, hx, hz, wy, pr * 0.88, float(H["warm_r"]))
			if am != null:
				var ami := MeshInstance3D.new()
				ami.name = "FumaroleSulfurApron_%d" % hi
				ami.mesh = am
				ami.position = Vector3(hx, wy, hz)
				ami.material_override = apron_mat
				ami.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				water_holder.add_child(ami)
			var Bc := KBuild.new()
			for ci: int in range(4):
				var ca: float = float(ci) * PI * 0.5 + 0.4
				var cx_s: float = hx + cos(ca) * (pr + 3.2)
				var cz_s: float = hz + sin(ca) * (pr + 3.2)
				var cy_s: float = float(_h_fn.call(cx_s, cz_s))
				Bc.cone("sulfur", cx_s, cz_s, cy_s - 0.65, cy_s + 0.85, 1.45, 0.36, 9, true, false, true)
			Bc.commit(water_holder, _mats, "FumaroleSulfurCollars_%d" % hi, true, 0.04)
		_spawn_steam_plume(water_holder, Vector3(hx, wy + 0.25, hz), pr, 17.0, steam_tex)
		stats["fumarole_vents"] = int(stats["fumarole_vents"]) + 1

	# Cut yellow sulfur block stacks & timber staging deck on the cool edge of the NW sulfur diggings (-88, -26)
	var Bdig := KBuild.new()
	var stg_x: float = -88.0
	var stg_z: float = -26.0
	var stg_span: Vector2 = KBuild.ground_span(_h_fn, stg_x, stg_z, 0.0, 3.0, 2.0)
	var stg_y: float = stg_span.y + 0.10
	var stg_bot: float = stg_span.x - 0.55
	Bdig.box_bevel("ashlar", Vector3(stg_x, (stg_y + stg_bot) * 0.5, stg_z), Vector3(5.8, stg_y - stg_bot, 3.8), 0.05)
	Bdig.box_bevel("timber", Vector3(stg_x, stg_y + 0.08, stg_z), Vector3(5.6, 0.16, 3.6), 0.03)
	for r_i: int in range(3):
		for c_i: int in range(4):
			Bdig.box_bevel("sulfur", Vector3(stg_x - 1.8 + float(c_i) * 1.2, stg_y + 0.34 + float(r_i) * 0.36, stg_z), Vector3(0.95, 0.34, 1.45), 0.04, 0.0, false)
	Bdig.commit(permanent_root, _mats, "FumaroleSulfurDiggings", true, 0.04)


func _build_stream_ribbon(holder: Node3D, nm: String, pts2: Array, width_m: float, use_stream_bed: bool) -> void:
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
		var sub: int = maxi(1, int(ceil(seg_l / 4.0)))
		for k: int in range(sub):
			var t0: float = float(k) / float(sub)
			var t1: float = float(k + 1) / float(sub)
			var q0: Vector2 = pa.lerp(pb, t0)
			var q1: Vector2 = pa.lerp(pb, t1)
			var y0: float = stream_distance_and_bed(q0.x, q0.y).y if (use_stream_bed and not _ext_terrain) else (float(_h_fn.call(q0.x, q0.y)) + 0.32)
			var y1: float = stream_distance_and_bed(q1.x, q1.y).y if (use_stream_bed and not _ext_terrain) else (float(_h_fn.call(q1.x, q1.y)) + 0.32)
			var l0 := Vector3(q0.x - nrm.x * hw, y0, q0.y - nrm.y * hw)
			var r0 := Vector3(q0.x + nrm.x * hw, y0, q0.y + nrm.y * hw)
			var l1 := Vector3(q1.x - nrm.x * hw, y1, q1.y - nrm.y * hw)
			var r1 := Vector3(q1.x + nrm.x * hw, y1, q1.y + nrm.y * hw)
			var dv: float = (seg_l / float(sub)) / 6.0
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
	mi.material_override = _mats["stream_water"] as Material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(mi)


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
	gp.amount = 34
	gp.lifetime = 6.5
	gp.preprocess = 5.0
	gp.randomness = 0.40
	gp.visibility_aabb = AABB(Vector3(-100.0, -8.0, -100.0), Vector3(200.0, height * 2.5 + 45.0, 200.0))
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = maxf(0.6, radius * 0.45)
	pm.direction = Vector3(0.15, 1.0, 0.08).normalized()
	pm.spread = 20.0
	pm.initial_velocity_min = 1.9
	pm.initial_velocity_max = 3.5
	pm.gravity = Vector3(0.45, 0.34, 0.22)
	pm.damping_min = 0.22
	pm.damping_max = 0.60
	pm.scale_min = maxf(2.0, radius * 0.25)
	pm.scale_max = maxf(3.8, radius * 0.50)

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.18, 0.66, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 0.99, 0.97, 0.0),
		Color(0.99, 0.98, 0.97, 0.17),
		Color(0.95, 0.96, 0.99, 0.08),
		Color(0.93, 0.95, 0.98, 0.0),
	])
	var gtex := GradientTexture1D.new()
	gtex.gradient = grad
	pm.color_ramp = gtex
	gp.process_material = pm

	var qm := QuadMesh.new()
	qm.size = Vector2(6.4, 6.4)
	var smat := StandardMaterial3D.new()
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.billboard_keep_scale = true
	smat.vertex_color_use_as_albedo = true
	smat.albedo_texture = steam_tex
	smat.roughness = 0.95
	smat.proximity_fade_enabled = true
	smat.proximity_fade_distance = 2.2
	qm.material = smat
	gp.draw_pass_1 = qm
	holder.add_child(gp)


func _build_roads_and_tent_field_pads() -> void:
	# 1. South Expedition Gorge Road -> Gate Decree Shrine -> Counting House -> Outfitting Yard
	_build_ground_ribbon(permanent_root, "ExpeditionGorgeRoad", [
		Vector2(-12.0, 210.0), Vector2(-6.0, 145.0), Vector2(2.0, 88.0), Vector2(2.0, 68.0),
		Vector2(2.0, 10.0), Vector2(0.0, -4.0),
	], 4.4, _mats["flag"] as Material)
	# 2. East Lava-Tube Haulage Track to `tube_god_ssw_14`
	_build_ground_ribbon(permanent_root, "LavaTubeHaulTrack", [
		Vector2(14.0, -6.0), Vector2(42.0, -8.0), Vector2(78.0, -8.0), Vector2(128.0, -8.0),
	], 3.6, _mats["sandstone"] as Material)
	# 3. West Pack-Bridge & Fumarole Track (stopping before bridge deck and resuming on west bank!)
	_build_ground_ribbon(permanent_root, "BridgeEastApproach", [
		Vector2(2.0, 14.0), Vector2(-28.0, 18.0), Vector2(-51.0, 18.0),
	], 3.6, _mats["flag"] as Material)
	_build_ground_ribbon(permanent_root, "FumaroleWestTrack", [
		Vector2(-81.0, 18.0), Vector2(-92.0, 0.0), Vector2(-90.0, -24.0),
	], 3.2, _mats["sandstone"] as Material)

	# 4. Permanent gravel tent pads & dressed stone guy-weight rings for all 32 summer tent berths
	var B := KBuild.new()
	for idx: int in range(tent_specs.size()):
		var T: Dictionary = tent_specs[idx] as Dictionary
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		var ry: float = float(T["ry"])
		var tw: float = float(T["w"])
		var td: float = float(T["d"])
		var span: Vector2 = KBuild.ground_span(_h_fn, tx, tz, ry, tw * 0.50, td * 0.50)
		var y_top: float = span.y + 0.02 if _ext_terrain else (span.x + 0.02)
		var y_bot: float = span.x - 0.45
		# Gravel bed slab
		B.box_bevel("flag", Vector3(tx, (y_top + y_bot) * 0.5, tz), Vector3(tw + 0.55, y_top - y_bot, td + 0.55), 0.04, ry, _ext_terrain, true)
		# Ring of stone guy-weights around each pad
		var hx: float = tw * 0.5 + 0.32
		var hz: float = td * 0.5 + 0.32
		var rot := Basis(Vector3.UP, ry)
		for sx_s: float in [-1.0, 0.0, 1.0]:
			for sz_s: float in [-1.0, 1.0]:
				if absf(sx_s) < 0.1 and sz_s > 0.0:
					continue
				var off: Vector3 = rot * Vector3(sx_s * hx, 0.0, sz_s * hz)
				var sg: float = float(_h_fn.call(tx + off.x, tz + off.z))
				var sy1: float = maxf(sg, y_top) + 0.14
				var sy0: float = minf(sg, span.x) - 0.25
				B.box_bevel("ashlar", Vector3(tx + off.x, (sy1 + sy0) * 0.5, tz + off.z), Vector3(0.42, sy1 - sy0, 0.34), 0.04, ry, false, true)
		stats["tent_pad_rings"] = int(stats["tent_pad_rings"]) + 1
	B.commit(permanent_root, _mats, "TentFieldStoneRings", true, 0.045)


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
		var sub: int = maxi(1, int(ceil(seg_l / 3.5)))
		for k: int in range(sub):
			var t0: float = float(k) / float(sub)
			var t1: float = float(k + 1) / float(sub)
			var q0: Vector2 = pa.lerp(pb, t0)
			var q1: Vector2 = pa.lerp(pb, t1)
			var l0 := Vector3(q0.x - nrm.x * hw, float(_h_fn.call(q0.x - nrm.x * hw, q0.y - nrm.y * hw)) + 0.035, q0.y - nrm.y * hw)
			var r0 := Vector3(q0.x + nrm.x * hw, float(_h_fn.call(q0.x + nrm.x * hw, q0.y + nrm.y * hw)) + 0.035, q0.y + nrm.y * hw)
			var l1 := Vector3(q1.x - nrm.x * hw, float(_h_fn.call(q1.x - nrm.x * hw, q1.y - nrm.y * hw)) + 0.035, q1.y - nrm.y * hw)
			var r1 := Vector3(q1.x + nrm.x * hw, float(_h_fn.call(q1.x + nrm.x * hw, q1.y + nrm.y * hw)) + 0.035, q1.y + nrm.y * hw)
			var dv: float = (seg_l / float(sub)) / 2.6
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


func _build_permanent_kit_lots() -> void:
	var by_dir: Dictionary = {}
	var plinth_b := KBuild.new()
	var body := StaticBody3D.new()
	body.name = "PermanentStoneCoreKitColliders"
	permanent_root.add_child(body)

	for L_v: Variant in PERMANENT_KIT_LOTS:
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var kid: String = str(L["kit"])
		var kdir: String = _kit_dir_for(kid)
		var lx: float = float(L["x"])
		var lz: float = float(L["z"])
		var ry: float = float(L["ry"])
		var lw: float = float(L["w"])
		var ld: float = float(L["d"])
		var lh: float = float(L["h"])
		var rl: String = str(L["role"])
		var ly: float = 0.0
		if rl == "pack_bridge":
			ly = maxf(float(_h_fn.call(lx + 12.0, lz)), float(_h_fn.call(lx - 12.0, lz))) + 0.10
		else:
			var span: Vector2 = KBuild.ground_span(_h_fn, lx, lz, ry, lw * 0.48, ld * 0.48)
			ly = (span.y if _ext_terrain else span.x) - 0.02
			if _ext_terrain and span.y - span.x > 0.05:
				plinth_b.box_bevel("ashlar", Vector3(lx, (ly + span.x - 0.65) * 0.5, lz), Vector3(lw + 0.6, ly - (span.x - 0.65), ld + 0.6), 0.065, ry, true, true)
		L["y"] = ly
		if not by_dir.has(kdir):
			by_dir[kdir] = []
		(by_dir[kdir] as Array).append(L)

		if bool(L.get("collide", true)):
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = Vector3(maxf(1.4, lw * 0.86), maxf(2.0, lh), maxf(1.4, ld * 0.86))
			cs.shape = bs
			cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(lx, ly + bs.size.y * 0.5, lz))
			body.add_child(cs)
		_register_structure(str(L["id"]), rl, lx, lz, maxf(lw, ld) * 0.48)

	var bi: int = 0
	for kdir_v: Variant in by_dir.keys():
		var kdir2: String = str(kdir_v)
		var sub: Array = by_dir[kdir2] as Array
		var first_kit: String = str((sub[0] as Dictionary)["kit"])
		var city := KratorMultikitCity.new(kdir2, first_kit)
		var kits_needed: Dictionary = {}
		for s_v: Variant in sub:
			var sL: Dictionary = s_v as Dictionary
			var sk: String = str(sL["kit"])
			city.only_protos["%s:%s#0" % [sk, str(sL["key"])]] = true
			kits_needed[sk] = true
		for sk_v: Variant in kits_needed.keys():
			city.ensure_kit(str(sk_v))
		var root: Node3D = city.build_plan({"lots": sub}, {})
		root.name = "PermanentKitBatch_%d" % bi
		permanent_root.add_child(root)
		_bevel_and_upgrade_multimeshes(root)
		bi += 1
		var rep: Dictionary = root.get_meta("report", {}) as Dictionary
		var standing: int = int(rep.get("standing_lots", 0))
		var massing: int = int(rep.get("massing_lots", 0))
		stats["kit_lots"] = int(stats["kit_lots"]) + (standing - massing)
		stats["massing_lots"] = int(stats["massing_lots"]) + massing

	if not plinth_b.parts.is_empty():
		plinth_b.commit(permanent_root, _mats, "PermanentKitPlinths", true, 0.045)


func _build_counting_house_and_strongroom() -> void:
	# Walkable Beveled Basalt & Plastered Xanadu Stone Counting House & Iron-Bound Rarities Strongroom at (0.0, -14.0)
	var cx: float = COUNTING_HOUSE_POS.x
	var cz: float = COUNTING_HOUSE_POS.y
	var w: float = 14.8
	var d: float = 10.2
	var wt: float = 0.64
	var span: Vector2 = KBuild.ground_span(_h_fn, cx, cz, 0.0, w * 0.56, d * 0.56 + 1.5)
	var floor_y: float = span.y + 0.34
	var foot_y: float = span.x - 0.75
	var wall_top: float = floor_y + 4.10

	var B := KBuild.new()
	B.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz)))

	# Heavy beveled mountain basalt plinth + marble interior floor + approach stair ramp on +Z axis
	B.box_bevel("basalt", Vector3(0.0, (floor_y + foot_y) * 0.5, 0.0), Vector3(w + 0.9, floor_y - foot_y, d + 0.9), 0.085, 0.0, true, true)
	B.box_bevel("marble_flr", Vector3(0.0, floor_y - 0.04, 0.0), Vector3(w - 0.25, 0.12, d - 0.25), 0.04, 0.0, false, true)
	B.ramp_solid("basalt", Vector3(0.0, span.x - 0.05, d * 0.5 + 1.55), Vector3(0.0, floor_y, d * 0.5 + 0.35), 3.2, foot_y)

	var hw: float = w * 0.5
	var hd: float = d * 0.5
	var door_hw: float = 1.25
	var door_h: float = 2.65
	# Lower battered basalt dado + upper ganch-plastered Xanadu stone walls (trimmed side walls d - 2*wt!)
	B.box_bevel("stucco", Vector3(0.0, (floor_y + wall_top) * 0.5, -hd + wt * 0.5), Vector3(w, wall_top - floor_y, wt), 0.06)
	B.box_bevel("stucco", Vector3(-hw + wt * 0.5, (floor_y + wall_top) * 0.5, 0.0), Vector3(wt, wall_top - floor_y, d - 2.0 * wt), 0.06)
	B.box_bevel("stucco", Vector3(hw - wt * 0.5, (floor_y + wall_top) * 0.5, 0.0), Vector3(wt, wall_top - floor_y, d - 2.0 * wt), 0.06)
	var sw: float = hw - door_hw
	B.box_bevel("stucco", Vector3(-hw + sw * 0.5, (floor_y + wall_top) * 0.5, hd - wt * 0.5), Vector3(sw, wall_top - floor_y, wt), 0.06)
	B.box_bevel("stucco", Vector3(hw - sw * 0.5, (floor_y + wall_top) * 0.5, hd - wt * 0.5), Vector3(sw, wall_top - floor_y, wt), 0.06)
	B.box_bevel("stucco", Vector3(0.0, (floor_y + door_h + wall_top) * 0.5, hd - wt * 0.5), Vector3(door_hw * 2.0 + 0.04, wall_top - (floor_y + door_h), wt), 0.05)

	# Corner basalt pilasters + turquoise kashi tile cornice frieze + hipped azure-trimmed stone roof
	for sx_p: float in [-hw + 0.35, hw - 0.35]:
		for sz_p: float in [-hd + 0.35, hd - 0.35]:
			B.box_bevel("basalt", Vector3(sx_p, (floor_y + wall_top) * 0.5, sz_p), Vector3(0.84, wall_top - floor_y + 0.08, 0.84), 0.06, 0.0, false)
	B.box_bevel("teal", Vector3(0.0, wall_top + 0.16, 0.0), Vector3(w + 0.42, 0.32, d + 0.42), 0.05)
	B.box_bevel("basalt", Vector3(0.0, wall_top + 0.46, 0.0), Vector3(w + 0.78, 0.28, d + 0.78), 0.06)

	# Interior Partition: Iron-Bound Rarities Strongroom Vault in the West Bay (x in [-hw+wt .. -2.1])
	var vx: float = -2.1
	B.box_bevel("basalt", Vector3(vx, (floor_y + wall_top - 0.1) * 0.5, -2.55), Vector3(0.48, wall_top - floor_y - 0.1, 3.8), 0.045)
	B.box_bevel("basalt", Vector3(vx, (floor_y + wall_top - 0.1) * 0.5, 2.55), Vector3(0.48, wall_top - floor_y - 0.1, 3.8), 0.045)
	B.box_bevel("iron", Vector3(vx, floor_y + 2.95, 0.0), Vector3(0.54, 1.9, 1.4), 0.04)
	# Iron-bound strongroom grill bars & iron-banded rarity chests + gleaming crystal prisms inside the Strongroom
	for gi: float in [-0.45, -0.15, 0.15, 0.45]:
		B.box_bevel("iron", Vector3(vx, floor_y + 1.0, gi), Vector3(0.08, 2.0, 0.08), 0.015, 0.0, false)
	for ci: int in range(3):
		var cz_box: float = -2.4 + float(ci) * 2.4
		B.box_bevel("carved", Vector3(-4.8, floor_y + 0.45, cz_box), Vector3(1.15, 0.86, 1.45), 0.04)
		B.box_bevel("iron", Vector3(-4.8, floor_y + 0.46, cz_box), Vector3(1.20, 0.88, 0.16), 0.02, 0.0, false)
		B.cone("crystal_cyan" if ci == 1 else "crystal_gold", -4.8, cz_box, floor_y + 0.88, floor_y + 1.38, 0.18, 0.03, 6, true, false, false)

	# East & Center Assay Hall: Crimson carpet runner, clerk ledger desks, brass assay balance scales & crystal inspection table
	B.box_bevel("carpet", Vector3(1.6, floor_y + 0.02, 0.2), Vector3(4.8, 0.04, 6.2), 0.01, 0.0, false)
	# Prism / Crystal Assay Table
	B.box_bevel("timber", Vector3(1.8, floor_y + 0.45, -1.8), Vector3(3.2, 0.88, 1.25), 0.04)
	# Brass Assay Balance Scale (`column + beam + twin pans`)
	B.box_bevel("bronze", Vector3(1.1, floor_y + 1.22, -1.8), Vector3(0.08, 0.68, 0.08), 0.015, 0.0, false)
	B.box_bevel("gold", Vector3(1.1, floor_y + 1.54, -1.8), Vector3(0.76, 0.06, 0.06), 0.015, 0.0, false)
	for pan_x: float in [0.76, 1.44]:
		B.cone("gold", pan_x, -1.8, floor_y + 1.18, floor_y + 1.24, 0.16, 0.12, 10, true, true, false)
	# Glowing lava-tube crystal prisms on the assay table
	for pri: int in range(3):
		var px_c: float = 2.0 + float(pri) * 0.42
		B.cone("crystal_cyan" if (pri % 2 == 0) else "crystal_gold", px_c, -1.8, floor_y + 0.89, floor_y + 1.34, 0.14, 0.02, 6, true, false, false)
	# Clerk Ledger Desks along East Wall
	for di: int in range(2):
		var dz_d: float = -1.6 + float(di) * 3.1
		B.box_bevel("carved", Vector3(4.8, floor_y + 0.42, dz_d), Vector3(1.1, 0.84, 1.9), 0.04)
		B.box_bevel("alabaster", Vector3(4.75, floor_y + 0.87, dz_d - 0.2), Vector3(0.55, 0.06, 0.72), 0.015, 0.1, false)
		B.box_bevel("bronze", Vector3(4.75, floor_y + 0.96, dz_d + 0.45), Vector3(0.16, 0.22, 0.16), 0.02, 0.0, false)

	B.pop()
	var ch_node: Node3D = B.commit(permanent_root, _mats, "CountingHouseStrongroom", true, 0.045)
	for mi_v: Node in ch_node.find_children("*", "MeshInstance3D", true, false):
		(mi_v as MeshInstance3D).layers = 3
	var lamp := OmniLight3D.new()
	lamp.name = "AssayHallLamp"
	lamp.light_color = Color(1.0, 0.84, 0.56)
	lamp.light_energy = 1.35
	lamp.omni_range = 12.0
	lamp.layers = 3
	lamp.position = Vector3(cx + 1.5, floor_y + 2.8, cz)
	ch_node.add_child(lamp)

	# Winter heavy iron-bound shutters for Counting House portal
	var Bsh := KBuild.new()
	Bsh.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz)))
	Bsh.box_bevel("carved", Vector3(-0.62, floor_y + door_h * 0.5, hd - wt * 0.3), Vector3(1.22, door_h - 0.04, 0.14), 0.03, 0.0, false)
	Bsh.box_bevel("carved", Vector3(0.62, floor_y + door_h * 0.5, hd - wt * 0.3), Vector3(1.22, door_h - 0.04, 0.14), 0.03, 0.0, false)
	Bsh.box_bevel("iron", Vector3(0.0, floor_y + door_h * 0.5, hd - wt * 0.18), Vector3(2.55, 0.16, 0.12), 0.025, 0.0, false)
	Bsh.pop()
	winter_shutters_root = Bsh.commit(permanent_root, _mats, "CountingHouseWinterShutters", true, 0.035)

	stats["has_counting_house"] = true
	_register_structure("counting_house_strongroom", "counting_house", cx, cz, 9.5, ch_node)


func _build_sulfur_and_wax_sheds() -> void:
	# Vented Stone-and-Timber Sulfur & Mineral-Wax Shed (`SulfurAndWaxShed`) at (34.0, 6.0) stacked with yellow sulfur blocks,
	# corded mineral-wax casks, and brass/iron steelyard weighing beams!
	var sx: float = 34.0
	var sz: float = 6.0
	var w: float = 9.2
	var d: float = 20.0
	var span: Vector2 = KBuild.ground_span(_h_fn, sx, sz, 0.0, w * 0.55, d * 0.55)
	var fy: float = span.y + 0.22
	var bot_y: float = span.x - 0.65
	var eave_y: float = fy + 3.45

	var B := KBuild.new()
	B.push(Transform3D(Basis.IDENTITY, Vector3(sx, 0.0, sz)))
	B.box_bevel("ashlar", Vector3(0.0, (fy + bot_y) * 0.5, 0.0), Vector3(w + 0.6, fy - bot_y, d + 0.6), 0.065)
	B.box_bevel("flag", Vector3(0.0, fy - 0.03, 0.0), Vector3(w - 0.2, 0.10, d - 0.2), 0.03, 0.0, false)
	# Vented stone piers along East & West sides + gable roof
	for pz: float in [-8.4, -4.2, 0.0, 4.2, 8.4]:
		for px_p: float in [-w * 0.5 + 0.45, w * 0.5 - 0.45]:
			B.box_bevel("ashlar", Vector3(px_p, (fy + eave_y) * 0.5, pz), Vector3(0.86, eave_y - fy, 0.86), 0.05)
	B.gable_roof("timber", "stucco", 0.0, 0.0, eave_y, w - 0.4, d, 1.55, 0.65, 0.18, true, true)

	# North Bay: Stacked Yellow Sulfur Loaves (90 t expedition haul)
	for ri: int in range(3):
		for ci: int in range(3):
			for li: int in range(3):
				B.box_bevel("sulfur", Vector3(-1.8 + float(ci) * 1.8, fy + 0.26 + float(li) * 0.44, -7.2 + float(ri) * 1.6), Vector3(1.45, 0.42, 1.25), 0.04, 0.0, li == 0)

	# South Bay: Sealed Mineral-Wax Casks (40 t hearth-wax haul)
	for wi: int in range(4):
		for wj: int in range(3):
			var wx_c: float = -1.9 + float(wj) * 1.9
			var wz_c: float = 2.6 + float(wi) * 1.55
			B.cone("wax", wx_c, wz_c, fy + 0.02, fy + 0.96, 0.48, 0.52, 12, true, false, true)
			B.cone("timber", wx_c, wz_c, fy + 0.96, fy + 1.04, 0.50, 0.46, 12, true, false, false)

	# Center Bay: Suspended Steelyard Weighing Beam & Scale Pan
	B.box_bevel("timber", Vector3(0.0, eave_y - 0.18, -0.4), Vector3(w - 1.2, 0.22, 0.22), 0.03, 0.0, false)
	B.box_bevel("iron", Vector3(0.0, fy + 2.35, -0.4), Vector3(0.10, 1.55, 0.10), 0.02, 0.0, false)
	B.box_bevel("bronze", Vector3(0.15, fy + 1.62, -0.4), Vector3(2.25, 0.10, 0.10), 0.02, 0.0, false)
	B.box_bevel("timber", Vector3(-0.75, fy + 0.65, -0.4), Vector3(1.15, 0.10, 1.15), 0.025, 0.0, false)
	B.cone("iron", 0.98, -0.4, fy + 1.22, fy + 1.56, 0.16, 0.12, 10, true, true, false)

	B.pop()
	var shed_node: Node3D = B.commit(permanent_root, _mats, "SulfurAndWaxShed", true, 0.045)
	stats["has_sulfur_wax_sheds"] = true
	_register_structure("sulfur_and_wax_shed", "sulfur_wax_shed", sx, sz, 11.5, shed_node)


func _build_outfitting_yard_and_mule_corrals() -> void:
	# Walled Pack-Yard & Timber Rail Mule Corral (`OutfittingMuleCorral`) at (34.0, 36.0) beside `xa_corral` & `xa_pens`
	var cx: float = 34.0
	var cz: float = 36.0
	var w: float = 18.0
	var d: float = 14.0
	var span: Vector2 = KBuild.ground_span(_h_fn, cx, cz, 0.0, w * 0.54, d * 0.54)
	var gy: float = span.y
	var bot_y: float = span.x - 0.55

	var B := KBuild.new()
	B.push(Transform3D(Basis.IDENTITY, Vector3(cx, 0.0, cz)))
	# Low battered stone pack-yard boundary wall on N/E/S + timber post-and-rail corral fence with West gate gap
	B.box_bevel("ashlar", Vector3(0.0, (gy + 0.85 + bot_y) * 0.5, -d * 0.5), Vector3(w, gy + 0.85 - bot_y, 0.55), 0.05)
	B.box_bevel("ashlar", Vector3(0.0, (gy + 0.85 + bot_y) * 0.5, d * 0.5), Vector3(w, gy + 0.85 - bot_y, 0.55), 0.05)
	B.box_bevel("ashlar", Vector3(w * 0.5, (gy + 0.85 + bot_y) * 0.5, 0.0), Vector3(0.55, gy + 0.85 - bot_y, d - 1.1), 0.05)
	# Timber rail fence along West front with 4 m corral gate
	for z_seg: Array in [[-d * 0.5 + 0.3, -2.2], [2.2, d * 0.5 - 0.3]]:
		var z0: float = float(z_seg[0])
		var z1: float = float(z_seg[1])
		var zc: float = (z0 + z1) * 0.5
		var zl: float = z1 - z0
		B.box_bevel("raw_wood", Vector3(-w * 0.5, gy + 0.52, zc), Vector3(0.14, 0.12, zl), 0.02)
		B.box_bevel("raw_wood", Vector3(-w * 0.5, gy + 1.04, zc), Vector3(0.14, 0.12, zl), 0.02)
		for zp: float in [z0, zc, z1]:
			B.box_bevel("timber", Vector3(-w * 0.5, (gy + 1.32 + bot_y) * 0.5, zp), Vector3(0.22, gy + 1.32 - bot_y, 0.22), 0.03)
	# Stone water & feed troughs + pack-saddle rack + roped cargo bales
	B.box_bevel("ashlar", Vector3(4.5, gy + 0.38, -4.2), Vector3(4.8, 0.76, 1.1), 0.05)
	B.box_bevel("wax", Vector3(4.5, gy + 0.72, -4.2), Vector3(4.3, 0.12, 0.74), 0.02, 0.0, false)
	B.box_bevel("timber", Vector3(-3.5, gy + 0.65, -4.6), Vector3(5.6, 1.30, 0.90), 0.035)
	for si: int in range(4):
		B.box_bevel("carved", Vector3(-5.4 + float(si) * 1.25, gy + 1.42, -4.6), Vector3(0.75, 0.46, 0.82), 0.03, 0.0, false)
	for bi: int in range(5):
		var bx_b: float = -4.2 + float(bi) * 2.1
		B.box_bevel("sulfur" if (bi % 2 == 0) else "wax", Vector3(bx_b, gy + 0.44, 4.4), Vector3(1.35, 0.88, 1.15), 0.045)
	B.pop()
	var corral_node: Node3D = B.commit(permanent_root, _mats, "OutfittingMuleCorral", true, 0.045)
	stats["has_mule_corrals"] = true
	_register_structure("outfitting_mule_corral", "mule_corral", cx, cz, 11.5, corral_node)


func _build_watch_tower_bastion() -> void:
	# Beveled Basalt & Plastered Xanadu Watch Tower (`WatchTowerBastion`) on the SW rise (-46.0, 44.0)
	var wx: float = WATCH_TOWER_POS.x
	var wz: float = WATCH_TOWER_POS.y
	var span: Vector2 = KBuild.ground_span(_h_fn, wx, wz, 0.0, 4.2, 4.2)
	var gy: float = span.y
	var bot_y: float = span.x - 1.10

	var B := KBuild.new()
	B.push(Transform3D(Basis.IDENTITY, Vector3(wx, 0.0, wz)))
	# Battered basalt tower base & shaft tapering from 6.6 m to 5.4 m over 10.5 m height
	B.box_bevel("basalt", Vector3(0.0, (gy + 0.6 + bot_y) * 0.5, 0.0), Vector3(7.4, gy + 0.6 - bot_y, 7.4), 0.08)
	B.frustum("basalt", 0.0, 0.0, gy + 0.55, gy + 6.4, 6.4, 6.4, 5.5, 5.5, true, true, false, "flag")
	B.frustum("stucco", 0.0, 0.0, gy + 6.4, gy + 10.6, 5.4, 5.4, 5.0, 5.0, true, true, false, "flag")
	B.box_bevel("teal", Vector3(0.0, gy + 10.75, 0.0), Vector3(5.6, 0.34, 5.6), 0.05)
	# Crenellated watch parapet + 4 corner lantern piers + azure pyramidal watch roof + signal brazier
	for side_i: int in range(4):
		var ang: float = float(side_i) * PI * 0.5
		var rot := Basis(Vector3.UP, ang)
		var p_c: Vector3 = rot * Vector3(0.0, gy + 11.35, 2.55)
		B.box_bevel("basalt", p_c, Vector3(5.2, 0.92, 0.42), 0.045, ang)
		var c_p: Vector3 = rot * Vector3(2.25, gy + 12.45, 2.25)
		B.box_bevel("timber", c_p, Vector3(0.32, 2.2, 0.32), 0.03)
	B.cone("azure", 0.0, 0.0, gy + 13.5, gy + 15.2, 3.85, 0.16, 4, true, true, false)
	B.cone("bronze", 0.0, 0.0, gy + 10.92, gy + 11.65, 0.48, 0.62, 10, true, false, false)
	B.cone("crystal_gold", 0.0, 0.0, gy + 11.65, gy + 11.95, 0.44, 0.14, 8, true, false, false)
	# Approach stone stair ramp on East (+X) side
	B.ramp_solid("basalt", Vector3(6.2, span.x - 0.05, 0.0), Vector3(3.4, gy + 0.6, 0.0), 2.2, bot_y)
	B.pop()
	var wt_node: Node3D = B.commit(permanent_root, _mats, "WatchTowerBastion", true, 0.045)
	stats["has_watch_tower"] = true
	_register_structure("watch_tower_bastion", "watch_tower", wx, wz, 5.2, wt_node)


func _build_warm_outlet_bathhouse() -> void:
	# Stone Vaulted Warm-Outlet Bathhouse (*Bāṭh*, `WarmOutletBathhouse`) at (-48.0, -18.0) straddling the diverted
	# warm channel of *Āirã Siṭrīm* with steaming plunge pool, pierced stone jali screens, and timber dressing porch!
	var bx: float = BATHHOUSE_POS.x
	var bz: float = BATHHOUSE_POS.y
	var w: float = 11.6
	var d: float = 12.4
	var span_e: Vector2 = KBuild.ground_span(_h_fn, bx + 4.4, bz, 0.0, 1.4, 5.2)
	var span_w: Vector2 = KBuild.ground_span(_h_fn, bx - 4.4, bz, 0.0, 1.4, 5.2)
	var deck_y: float = maxf(span_e.y, span_w.y) + 0.32
	var bot_y: float = minf(span_e.x, span_w.x) - 1.65
	var pool_water_y: float = deck_y - 0.38
	var wall_top: float = deck_y + 3.45

	var B := KBuild.new()
	B.push(Transform3D(Basis.IDENTITY, Vector3(bx, 0.0, bz)))

	# East & West stone bridge-abutment piers straddling the warm water channel + flagged bathing decks
	B.box_bevel("basalt", Vector3(-4.2, (deck_y + bot_y) * 0.5, 0.0), Vector3(3.2, deck_y - bot_y, d), 0.065)
	B.box_bevel("basalt", Vector3(4.2, (deck_y + bot_y) * 0.5, 0.0), Vector3(3.2, deck_y - bot_y, d), 0.065)
	B.box_bevel("marble_flr", Vector3(-4.1, deck_y - 0.04, 0.0), Vector3(3.0, 0.12, d - 0.4), 0.03)
	B.box_bevel("marble_flr", Vector3(4.1, deck_y - 0.04, 0.0), Vector3(3.0, 0.12, d - 0.4), 0.03)
	# North & South arched culvert lintels spanning over the warm channel so water flows freely beneath!
	B.box_bevel("basalt", Vector3(0.0, deck_y - 0.14, -d * 0.5 + 1.1), Vector3(5.4, 0.36, 2.2), 0.05)
	B.box_bevel("basalt", Vector3(0.0, deck_y - 0.14, d * 0.5 - 1.1), Vector3(5.4, 0.36, 2.2), 0.05)

	# East Entry Ramp & Timber Dressing Porch (+X facing the Counting House)
	B.ramp_solid("basalt", Vector3(w * 0.5 + 2.8, span_e.x - 0.05, 0.0), Vector3(w * 0.5 - 0.1, deck_y, 0.0), 3.0, bot_y)
	for pz_p: float in [-3.4, 3.4]:
		B.box_bevel("timber", Vector3(w * 0.5 + 1.35, (deck_y + wall_top - 0.25) * 0.5, pz_p), Vector3(0.22, wall_top - 0.25 - deck_y, 0.22), 0.03)
		B.box_bevel("carved", Vector3(4.3, deck_y + 0.44, pz_p), Vector3(1.1, 0.46, 2.1), 0.035)
	B.box_bevel("teal", Vector3(w * 0.5 + 0.85, wall_top - 0.18, 0.0), Vector3(1.95, 0.18, 8.2), 0.04)

	# Bathhouse Stucco Walls + Pierced Carved Stone Jali Lattice Screens on West (-X) & North/South Gables
	var hw: float = w * 0.5
	var hd: float = d * 0.5
	# East wall split for central bathhouse doorway
	B.box_bevel("stucco", Vector3(hw - 0.28, (deck_y + wall_top) * 0.5, -3.8), Vector3(0.56, wall_top - deck_y, 4.6), 0.05)
	B.box_bevel("stucco", Vector3(hw - 0.28, (deck_y + wall_top) * 0.5, 3.8), Vector3(0.56, wall_top - deck_y, 4.6), 0.05)
	B.box_bevel("stucco", Vector3(hw - 0.28, wall_top - 0.42, 0.0), Vector3(0.56, 0.84, 3.0), 0.045)
	# West wall with pierced carved stone jali screen Mullions overlooking Āirã Siṭrīm
	B.box_bevel("stucco", Vector3(-hw + 0.28, deck_y + 0.55, 0.0), Vector3(0.56, 1.10, d - 1.1), 0.05)
	B.box_bevel("stucco", Vector3(-hw + 0.28, wall_top - 0.38, 0.0), Vector3(0.56, 0.76, d - 1.1), 0.05)
	for jm: int in range(9):
		var jz: float = -4.4 + float(jm) * 1.1
		B.box_bevel("alabaster", Vector3(-hw + 0.28, deck_y + 1.90, jz), Vector3(0.24, 1.65, 0.18), 0.025, 0.0, false)
	for jh: float in [1.45, 1.90, 2.35]:
		B.box_bevel("alabaster", Vector3(-hw + 0.28, deck_y + jh, 0.0), Vector3(0.20, 0.12, 9.2), 0.02, 0.0, false)
	# North & South end walls above the water arches
	for sz_end: float in [-hd + 0.28, hd - 0.28]:
		B.box_bevel("stucco", Vector3(0.0, (deck_y + wall_top) * 0.5, sz_end), Vector3(w, wall_top - deck_y, 0.56), 0.05)

	# Stepped Vaulted Stone & Turquoise-Tile Bathhouse Dome Tambour & Ocular Steam Vent
	B.box_bevel("teal", Vector3(0.0, wall_top + 0.18, 0.0), Vector3(w + 0.4, 0.36, d + 0.4), 0.05)
	B.frustum("stucco", 0.0, 0.0, wall_top + 0.36, wall_top + 1.75, w - 0.8, d - 1.2, 6.2, 6.6, true, true, false, "teal")
	B.shell("turq", 0.0, 0.0, wall_top + 1.75, wall_top + 2.65, 2.4, 1.6, 1.2, 1.0, 12, 0.0, 0.0, false, true)

	B.pop()
	var bath_node: Node3D = B.commit(permanent_root, _mats, "WarmOutletBathhouse", true, 0.045)
	for mi_v: Node in bath_node.find_children("*", "MeshInstance3D", true, false):
		(mi_v as MeshInstance3D).layers = 3

	# Steaming Turquoise Plunge Pool Water Plane inside the Bāṭh (`water_still.gdshader`)
	var pm_pool := PlaneMesh.new()
	pm_pool.size = Vector2(5.4, 8.2)
	var pool_mi := MeshInstance3D.new()
	pool_mi.name = "BathhousePlungeWater"
	pool_mi.mesh = pm_pool
	pool_mi.material_override = _mats["bath_water"] as Material
	pool_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool_mi.position = Vector3(bx, pool_water_y, bz)
	bath_node.add_child(pool_mi)

	var steam_tex: ImageTexture = GhStationLook._build_soft_steam_puff_texture()
	_spawn_steam_plume(bath_node, Vector3(bx, wall_top + 2.5, bz), 1.8, 10.0, steam_tex)

	stats["has_bathhouse"] = true
	_register_structure("warm_outlet_bathhouse", "bathhouse", bx, bz, 7.2, bath_node)


func _build_gate_decree_shrine() -> void:
	# Carved Xanadu Stone Niche & Imperial Decree Stele (`GateDecreeShrine`) at (-8.0, 78.0) beside the South Road Gate!
	# Uses `KScript.order_sign_mat` (`res://krator/kscript_plaques.gd`) — ZERO English text or Label3D!
	var sx: float = DECREE_SHRINE_POS.x
	var sz: float = DECREE_SHRINE_POS.y
	var span: Vector2 = KBuild.ground_span(_h_fn, sx, sz, 0.25, 2.6, 2.4)
	var gy: float = span.y
	var bot_y: float = span.x - 0.65

	var B := KBuild.new()
	B.push(Transform3D(Basis(Vector3.UP, 0.25), Vector3(sx, 0.0, sz)))
	# Stepped basalt & sandstone plinth
	B.box_bevel("basalt", Vector3(0.0, (gy + 0.34 + bot_y) * 0.5, 0.0), Vector3(3.8, gy + 0.34 - bot_y, 3.2), 0.065)
	B.box_bevel("sandstone", Vector3(0.0, gy + 0.52, 0.0), Vector3(3.0, 0.36, 2.4), 0.05)
	# Vaulted Xanadu stone shrine niche framing the Imperial Decree stele (+Z road-facing)
	B.box_bevel("stucco", Vector3(0.0, gy + 2.15, -0.58), Vector3(2.55, 2.90, 0.48), 0.05)
	for px_s: float in [-1.05, 1.05]:
		B.box_bevel("sandstone", Vector3(px_s, gy + 2.05, 0.12), Vector3(0.44, 2.70, 0.96), 0.045)
	B.box_bevel("turq", Vector3(0.0, gy + 3.56, -0.10), Vector3(2.85, 0.36, 1.65), 0.05)
	B.frustum("azure", 0.0, -0.10, gy + 3.74, gy + 4.45, 2.65, 1.48, 0.65, 0.45, true, true, false, "gold")
	# Carved Dark Indigo/Basalt Imperial Decree Stele Slab + UV-mapped Seal-Script Plaque (`decree_script`)
	B.box_bevel("marble_blk", Vector3(0.0, gy + 1.98, -0.22), Vector3(1.48, 2.15, 0.24), 0.035)
	B.quad_uv(
		"decree_script",
		Vector3(-0.64, gy + 1.15, -0.08),
		Vector3(0.64, gy + 1.15, -0.08),
		Vector3(0.64, gy + 2.72, -0.08),
		Vector3(-0.64, gy + 2.72, -0.08),
		Vector3.BACK
	)
	# Bronze incense/blessing brazier before the stele
	B.cone("bronze", 0.0, 0.68, gy + 0.70, gy + 1.12, 0.24, 0.34, 10, true, false, false)
	B.pop()
	var shrine_node: Node3D = B.commit(permanent_root, _mats, "GateDecreeShrine", true, 0.045)
	stats["has_decree_shrine"] = true
	_register_structure("gate_decree_shrine", "decree_shrine", sx, sz, 2.8, shrine_node)


func _build_lava_tube_mouth_ssw_14() -> void:
	# `tube_god_ssw_14` Pyroduct Lava-Tube Mouth carved into the East Basalt Scarp at (138.0, -8.0):
	# Dark vaulted basalt portal & 20 m deep walkable cavern gallery, gleaming crystalline rarity veins inside,
	# heavy timber shoring frames, geared haulage winch, and roped crystal/casting specimen crates!
	var px: float = TUBE_PORTAL_POS.x
	var pz: float = TUBE_PORTAL_POS.y
	var apron_g: float = float(_h_fn.call(px - 6.0, pz))
	var floor_y: float = apron_g + 0.08
	var bot_y: float = apron_g - 1.45

	var B := KBuild.new()
	# Local frame at (px, 0, pz) where +X goes DEEPER INTO the east basalt scarp and -X faces West toward Kāmp!
	B.push(Transform3D(Basis.IDENTITY, Vector3(px, 0.0, pz)))

	# 1. Sculpted Basalt Scarp Wing Buttresses & Brow Collar sealing the portal seamlessly into the east scarp!
	B.frustum("basalt", -1.2, -9.2, bot_y, floor_y + 11.5, 9.5, 9.5, 6.2, 6.5, true, true, false)
	B.frustum("basalt", -1.2, 9.2, bot_y, floor_y + 11.5, 9.5, 9.5, 6.2, 6.5, true, true, false)
	B.frustum("basalt", 2.5, 0.0, floor_y + 6.4, floor_y + 13.8, 9.0, 18.0, 7.0, 14.0, true, true, false)

	# 2. Walkable Basalt Pyroduct Floor Slab + Vaulted Dark Basalt Tunnel Chamber (x from -2.0 to +20.0, width 8.4 m, clear height 6.4 m)
	B.box_bevel("basalt", Vector3(8.0, (floor_y + bot_y) * 0.5, 0.0), Vector3(24.0, floor_y - bot_y, 11.2), 0.06)
	# Side basalt tube walls & stepped corbelled basalt arch ribs (volumetric BoxShape3D colliders, 0 trimesh!)
	B.box_bevel("marble_blk", Vector3(9.5, floor_y + 3.2, -4.8), Vector3(22.0, 6.4, 1.6), 0.07)
	B.box_bevel("marble_blk", Vector3(9.5, floor_y + 3.2, 4.8), Vector3(22.0, 6.4, 1.6), 0.07)
	B.box_bevel("marble_blk", Vector3(9.5, floor_y + 5.6, -3.4), Vector3(22.0, 2.2, 1.8), 0.07)
	B.box_bevel("marble_blk", Vector3(9.5, floor_y + 5.6, 3.4), Vector3(22.0, 2.2, 1.8), 0.07)
	B.box_bevel("marble_blk", Vector3(9.5, floor_y + 6.9, 0.0), Vector3(22.0, 1.6, 8.6), 0.07)
	# Dark rear choke wall at x = +20.2 m
	B.box_bevel("marble_blk", Vector3(20.2, floor_y + 3.6, 0.0), Vector3(1.6, 7.4, 10.4), 0.07)

	# 3. Heavy Timber Shoring Props & Collar Sets (`4` portal & tunnel timber bents)
	for bx_t: float in [-0.6, 4.2, 9.4, 14.6]:
		for sz_t: float in [-3.75, 3.75]:
			B.box_bevel("timber", Vector3(bx_t, floor_y + 2.65, sz_t), Vector3(0.34, 5.30, 0.34), 0.035)
		B.box_bevel("timber", Vector3(bx_t, floor_y + 5.42, 0.0), Vector3(0.36, 0.36, 7.9), 0.035)
		B.ramp("raw_wood", Vector3(bx_t, floor_y + 4.1, -3.65), Vector3(bx_t, floor_y + 5.3, -2.1), 0.26, 0.24, 0.0, "", false)
		B.ramp("raw_wood", Vector3(bx_t, floor_y + 4.1, 3.65), Vector3(bx_t, floor_y + 5.3, 2.1), 0.26, 0.24, 0.0, "", false)

	# 4. Gleaming Crystalline Rarity Veins & Strange Pyroduct Castings inside the Lava Tube (`16` crystal clusters!)
	var n_crystals: int = 0
	for ci: int in range(16):
		var cx_v: float = 2.2 + float(ci) * 1.05
		var side_s: float = -1.0 if (ci % 2 == 0) else 1.0
		var cz_v: float = side_s * (3.55 - 0.35 * SamplerScript.hash01(ci, 3, 8911))
		var cy_v: float = floor_y + 0.45 + 2.8 * SamplerScript.hash01(ci, 7, 8923)
		var ckey: String = "crystal_cyan" if (ci % 3 != 0) else "crystal_gold"
		B.cone(ckey, cx_v, cz_v, cy_v, cy_v + 1.15, 0.26, 0.03, 6, true, true, false)
		B.cone(ckey, cx_v + 0.25, cz_v - side_s * 0.18, cy_v - 0.15, cy_v + 0.78, 0.19, 0.02, 6, true, true, false)
		n_crystals += 2
	stats["lava_tube_crystals"] = n_crystals

	# 5. Geared Timber & Iron Haulage Winch + Wooden Skid Rails + Roped Specimen Crates on the West Portal Apron (x in [-11 .. -2])
	for rz_rail: float in [-0.75, 0.75]:
		B.box_bevel("raw_wood", Vector3(1.5, floor_y + 0.06, rz_rail), Vector3(21.0, 0.12, 0.16), 0.02, 0.0, false)
	# Winch frame at (-8.5, -3.2)
	var wx_w: float = -8.5
	var wz_w: float = -3.2
	B.box_bevel("timber", Vector3(wx_w, floor_y + 0.65, wz_w - 0.85), Vector3(1.5, 1.30, 0.24), 0.03)
	B.box_bevel("timber", Vector3(wx_w, floor_y + 0.65, wz_w + 0.85), Vector3(1.5, 1.30, 0.24), 0.03)
	B.box_bevel("carved", Vector3(wx_w, floor_y + 0.96, wz_w), Vector3(0.46, 0.46, 1.55), 0.04)
	B.box_bevel("iron", Vector3(wx_w + 0.35, floor_y + 0.96, wz_w + 1.08), Vector3(0.85, 0.85, 0.10), 0.02, 0.0, false)
	B.box_bevel("bronze", Vector3(wx_w + 0.72, floor_y + 1.25, wz_w + 1.24), Vector3(0.12, 0.12, 0.42), 0.02, 0.0, false)
	# Roped Specimen Crates stacked with gleaming crystal tips on the apron (-7.5, +3.4)
	for cr_i: int in range(5):
		var cr_x: float = -9.5 + float(cr_i % 3) * 1.65
		var cr_z: float = 2.8 + float(cr_i / 3) * 1.55
		var cr_y: float = floor_y + 0.48
		B.box_bevel("timber", Vector3(cr_x, cr_y, cr_z), Vector3(1.25, 0.92, 1.15), 0.035)
		B.box_bevel("iron", Vector3(cr_x, cr_y, cr_z), Vector3(1.29, 0.12, 1.19), 0.02, 0.0, false)
		if cr_i < 2:
			B.cone("crystal_cyan", cr_x, cr_z, cr_y + 0.46, cr_y + 0.88, 0.20, 0.03, 6, true, false, false)

	B.pop()
	var tube_node: Node3D = B.commit(lava_tube_root, _mats, "LavaTubeMouth_tube_god_ssw_14", true, 0.045)
	for mi_v: Node in tube_node.find_children("*", "MeshInstance3D", true, false):
		(mi_v as MeshInstance3D).layers = 3
	for lx_l: float in [3.0, 12.0]:
		var tl := OmniLight3D.new()
		tl.name = "TubeLantern_%d" % int(lx_l)
		tl.light_color = Color(0.58, 0.88, 1.0) if lx_l > 8.0 else Color(1.0, 0.76, 0.44)
		tl.light_energy = 1.75
		tl.omni_range = 14.0
		tl.layers = 3
		tl.position = Vector3(px + lx_l, floor_y + 3.8, pz)
		tube_node.add_child(tl)

	stats["has_lava_tube"] = true
	_register_structure("tube_god_ssw_14_portal", "lava_tube_mouth", px - 4.0, pz, 10.0, tube_node)


func _build_caldera_flora() -> void:
	var repo: String = ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/")
	if _flora_protos.is_empty():
		GhHearthFlora.build_prototypes(_flora_protos, _flora_by_species)
		GhHearthFlora.dress_materials(_flora_protos, repo, _tex_cache, 0.45)

	var smp := BasinSampler.new()
	smp.h_fn = _h_fn
	var proto_xf: Dictionary = {}

	# Hearth trees along the warm NE lake fringe (x in [72 .. 175], z in [-96 .. -34], clear of camp & lava-tube apron)
	for i: int in range(28):
		var wx: float = lerpf(78.0, 178.0, SamplerScript.hash01(i, 3, 9011))
		var wz: float = lerpf(-94.0, -34.0, SamplerScript.hash01(i, 7, 9019))
		var wy: float = float(_h_fn.call(wx, wz))
		var sp_n: String = "caldera_hearth" if (i % 3 != 0) else "bobbysock_ghost"
		var stg_s: String = str(GhHearthFlora.STAGES[i % 5])
		var pkey: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, sp_n, stg_s, true, SamplerScript.hash01(i, 11, 9029)))
		var sc: float = lerpf(0.85, 1.15, SamplerScript.hash01(i, 13, 9041))
		GhStationLook._append_plant(proto_xf, pkey, wx, wy, wz, smp.terrain_normal(wx, wz, 2.0), 0.14, float(i) * 1.7, sc, sc, 0.06)

	# Caldera cushions across the cool outer meadow (clear of stone core, tent field, river & roads)
	for k: int in range(85):
		var ang: float = SamplerScript.hash01(k, 5, 9059) * TAU
		var rad: float = lerpf(88.0, 195.0, SamplerScript.hash01(k, 9, 9067))
		var cx: float = cos(ang) * rad
		var cz: float = 10.0 + sin(ang) * rad
		if cz < -92.0 or stream_distance_and_bed(cx, cz).x < 14.0:
			continue
		if absf(cx) < 16.0 and cz > 60.0:
			continue
		if cx > 85.0 and absf(cz - TUBE_PORTAL_POS.y) < 28.0:
			continue
		var cy: float = float(_h_fn.call(cx, cz))
		var ckey: String = str(GhHearthFlora.pick_stage_key(_flora_by_species, "gh_caldera_cushion", "", true, SamplerScript.hash01(k, 17, 9091)))
		var csc: float = lerpf(0.75, 1.22, SamplerScript.hash01(k, 19, 9103))
		GhStationLook._append_plant(proto_xf, ckey, cx, cy, cz, smp.terrain_normal(cx, cz, 1.5), 0.24, ang, csc, csc, 0.04)

	var flora_holder := Node3D.new()
	flora_holder.name = "CalderaMeadowFlora"
	camp_root.add_child(flora_holder)
	for pkey_v: Variant in proto_xf.keys():
		var pk: String = str(pkey_v)
		var xfs: Array = proto_xf[pk] as Array
		var cnt: int = xfs.size()
		if cnt <= 0 or not _flora_protos.has(pk):
			continue
		var pr: Dictionary = _flora_protos[pk] as Dictionary
		var is_tree: bool = pk.begins_with("0|")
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
			mmi.name = "%s_p%d" % [pk.replace("|", "_"), pi]
			mmi.position = c_origin
			mmi.multimesh = mm
			mmi.material_override = mat
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if (is_tree and pi <= 1) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			mmi.visibility_range_end = 560.0 if is_tree else 260.0
			flora_holder.add_child(mmi)
			pi += 1


func _build_winter_frost_and_summer_fires() -> void:
	# 3 Summer Camp Cookfires along the worker tent lanes
	var Bf := KBuild.new()
	var Bfire := KBuild.new()
	for fp_v: Variant in [Vector2(-16.0, 38.0), Vector2(16.0, 38.0), Vector2(0.0, 48.5)]:
		var fp: Vector2 = fp_v as Vector2
		var fy: float = float(_h_fn.call(fp.x, fp.y))
		Bf.shell("ashlar", fp.x, fp.y, fy - 0.25, fy + 0.34, 1.15, 1.10, 0.78, 0.78, 10, 0.0, 0.0, true, true)
		Bfire.cone("crystal_gold", fp.x, fp.y, fy + 0.02, fy + 0.24, 0.70, 0.22, 8, true, false, false)
		Bfire.cone("bronze", fp.x, fp.y, fy + 0.42, fy + 0.78, 0.24, 0.30, 10, true, true, false)
	Bf.commit(permanent_root, _mats, "CampCookfireRings", true, 0.04)
	summer_fires_root = Bfire.commit(permanent_root, _mats, "SummerCookfires", true, 0.03)

	# Winter snow/frost patches over struck tent gravel pads
	var Bw := KBuild.new()
	for T_v: Variant in tent_specs:
		var T: Dictionary = T_v as Dictionary
		var tx: float = float(T["x"])
		var tz: float = float(T["z"])
		var gy: float = float(_h_fn.call(tx, tz))
		var rf: float = maxf(float(T["w"]), float(T["d"])) * 0.42
		Bw.cone("alabaster", tx, tz, gy - 0.10, gy + 0.05, rf + 0.25, rf * 0.65, 10, true, false, false)
	winter_frost_root = Bw.commit(permanent_root, _mats, "WinterTentPadFrost", false, 0.0)
	winter_frost_root.visible = false


func _build_pack_mule_caravan() -> void:
	# Active Pack-Mule Caravan (`8` loaded pack mules) walking between the Outfitting Yard (34, 36), South Gate (2, 74),
	# and Expedition Gorge Road (-8, 165)! Uses `KratorCaravanSpawner` if `fauna_rigged.glb` is hydrated (> 1 KB),
	# otherwise builds articulated 4-legged walking PBR pack mules with wooden cross-buck saddles & sulfur/wax panniers!
	var wps: Array = [
		Vector2(24.0, 38.0),
		Vector2(10.0, 44.0),
		Vector2(2.0, 62.0),
		Vector2(2.0, 88.0),
		Vector2(-4.0, 128.0),
		Vector2(-8.0, 168.0),
	]
	mule_route.clear()
	mule_route_len = 0.0
	for i: int in range(wps.size()):
		var p2: Vector2 = wps[i] as Vector2
		var p3 := Vector3(p2.x, float(_h_fn.call(p2.x, p2.y)), p2.y)
		if i > 0:
			mule_route_len += mule_route[i - 1].distance_to(p3)
		mule_route.append(p3)

	var rigged_ok: bool = false
	var fg_p: String = "res://data/vehicles/fauna_rigged.glb"
	if FileAccess.file_exists(fg_p) and FileAccess.get_file_as_bytes(fg_p).size() > 2048:
		caravan_spawner = KratorCaravanSpawnerScript.make()
		caravan_spawner.name = "MuleCaravanSpawner"
		caravan_spawner.set("own_frame", true)      # the route is the camp's, which the open world stands elsewhere
		caravan_root.add_child(caravan_spawner)
		rigged_ok = true

	var n_mules: int = 8
	for mi: int in range(n_mules):
		var s_dist: float = 8.0 + float(mi) * 5.2
		if rigged_ok and caravan_spawner != null:
			var rec: Dictionary = caravan_spawner.call("spawn_fauna", "mule", ["Slot_Tack_FellDrover"]) as Dictionary
			if not rec.is_empty() and rec.get("root") is Node3D:
				var rt: Node3D = rec["root"] as Node3D
				rt.name = "PackMule_%02d" % mi
				caravan_root.add_child(rt)
				mule_units.append({"root": rt, "rig": {"beast": rec, "beast_root": rt}, "s": s_dist, "dir": 1.0, "procedural": false, "legs": []})
				continue
		# Procedural articulated PBR pack mule with 4 pivoting walking legs, cross-buck saddle & sulfur/wax panniers
		var pmule: Dictionary = _make_procedural_pack_mule(mi)
		var mroot: Node3D = pmule["root"] as Node3D
		caravan_root.add_child(mroot)
		mule_units.append({"root": mroot, "rig": {}, "s": s_dist, "dir": 1.0, "procedural": true, "legs": pmule["legs"]})

	stats["pack_mules"] = mule_units.size()
	_step_mules(0.0)


func _make_procedural_pack_mule(idx: int) -> Dictionary:
	var root := Node3D.new()
	root.name = "PackMule_%02d" % idx

	var B := KBuild.new()
	# Body barrel, chest, neck, head, long mule ears & tail in PBR warm brown hide/wood-toned triplanar material
	B.box_bevel("carved", Vector3(0.0, 1.04, 0.0), Vector3(0.56, 0.54, 1.38), 0.14, 0.0, false)
	B.ramp("carved", Vector3(0.0, 1.18, 0.56), Vector3(0.0, 1.56, 0.96), 0.30, 0.32, 0.0, "", false)
	B.box_bevel("carved", Vector3(0.0, 1.56, 1.12), Vector3(0.26, 0.28, 0.48), 0.07, 0.0, false)
	# Twin long mule ears
	for sx_e: float in [-0.11, 0.11]:
		B.cone("carved", sx_e, 1.00, 1.68, 1.96, 0.05, 0.02, 6, true, false, false)
	# Tail
	B.ramp("raw_wood", Vector3(0.0, 1.16, -0.68), Vector3(0.0, 0.66, -0.86), 0.09, 0.09, 0.0, "", false)
	# Wooden cross-buck pack saddle + twin roped yellow sulfur & hearth-wax pannier bales
	B.box_bevel("timber", Vector3(0.0, 1.36, 0.0), Vector3(0.66, 0.22, 0.82), 0.035, 0.0, false)
	var cargo_k: String = "sulfur" if (idx % 2 == 0) else "wax"
	for side_p: float in [-0.42, 0.42]:
		B.box_bevel(cargo_k, Vector3(side_p, 1.24, 0.0), Vector3(0.32, 0.46, 0.76), 0.045, 0.0, false)
		B.box_bevel("raw_wood", Vector3(side_p, 1.24, 0.0), Vector3(0.35, 0.49, 0.10), 0.02, 0.0, false)
	B.commit(root, _mats, "MuleBodyAndLoad", true, 0.03)

	var legs: Array = []
	var leg_offsets: Array = [
		Vector3(-0.19, 0.84, 0.46),
		Vector3(0.19, 0.84, 0.46),
		Vector3(-0.19, 0.84, -0.46),
		Vector3(0.19, 0.84, -0.46),
	]
	for li: int in range(4):
		var piv := Node3D.new()
		piv.name = "LegPivot_%d" % li
		piv.position = leg_offsets[li] as Vector3
		root.add_child(piv)
		var Bl := KBuild.new()
		Bl.box_bevel("raw_wood", Vector3(0.0, -0.42, 0.0), Vector3(0.13, 0.84, 0.14), 0.035, 0.0, false)
		Bl.box_bevel("basalt", Vector3(0.0, -0.80, 0.01), Vector3(0.14, 0.10, 0.16), 0.02, 0.0, false)
		Bl.commit(piv, _mats, "LegMesh", true, 0.02)
		legs.append(piv)

	return {"root": root, "legs": legs}


func _sample_mule_route(dist_m: float) -> Transform3D:
	if mule_route.size() < 2:
		return Transform3D.IDENTITY
	var rem: float = clampf(dist_m, 0.0, mule_route_len)
	for i: int in range(mule_route.size() - 1):
		var a: Vector3 = mule_route[i]
		var b: Vector3 = mule_route[i + 1]
		var seg: float = a.distance_to(b)
		if rem <= seg or i == mule_route.size() - 2:
			var t: float = clampf(rem / maxf(0.01, seg), 0.0, 1.0)
			var pos: Vector3 = a.lerp(b, t)
			pos.y = float(_h_fn.call(pos.x, pos.z))
			var fwd: Vector3 = (b - a).normalized()
			var yaw_m: float = atan2(fwd.x, fwd.z)
			return Transform3D(Basis(Vector3.UP, yaw_m), pos)
		rem -= seg
	return Transform3D(Basis.IDENTITY, mule_route[mule_route.size() - 1])


func _step_mules(dt: float) -> void:
	if mule_route.size() < 2 or mule_units.is_empty():
		return
	var spd: float = 1.15
	for i: int in range(mule_units.size()):
		var u: Dictionary = mule_units[i] as Dictionary
		var dir_f: float = float(u["dir"])
		var s: float = float(u["s"]) + spd * dt * dir_f
		if s >= mule_route_len - 1.0:
			s = mule_route_len - 1.0
			dir_f = -1.0
		elif s <= 1.0:
			s = 1.0
			dir_f = 1.0
		u["s"] = s
		u["dir"] = dir_f
		var rt: Node3D = u["root"] as Node3D
		if not bool(u["procedural"]) and caravan_spawner != null:
			caravan_spawner.call("pose_along_polyline", u["rig"], mule_route, s, spd, dt)
			rt.position.y = float(_h_fn.call(rt.position.x, rt.position.z))
		else:
			var xf_m: Transform3D = _sample_mule_route(s)
			if dir_f < 0.0:
				xf_m.basis = xf_m.basis.rotated(Vector3.UP, PI)
			rt.transform = xf_m
			var legs: Array = u["legs"] as Array
			var ph: float = s * 1.65 + float(i) * 0.9
			for li: int in range(legs.size()):
				var lp: Node3D = legs[li] as Node3D
				var sgn: float = 1.0 if (li == 0 or li == 3) else -1.0
				lp.rotation.x = sin(ph) * 0.34 * sgn


func _rebuild_seasonal_tents(is_summer: bool) -> void:
	for ch: Node in seasonal_tents_root.get_children():
		seasonal_tents_root.remove_child(ch)
		ch.free()
	tent_colliders_body = null

	var kept_recs: Array = []
	for r_v: Variant in structure_records:
		var r: Dictionary = r_v as Dictionary
		var kd: String = str(r.get("kind", ""))
		if kd != "deviser_silk_pavilion" and kd != "worker_canvas_tent":
			kept_recs.append(r)
	structure_records = kept_recs

	if not is_summer:
		stats["pitched_tents"] = 0
		return

	var kdir: String = _kit_dir_for("tents")
	var city := KratorMultikitCity.new(kdir, "tents")
	var lots: Array = []
	tent_colliders_body = StaticBody3D.new()
	tent_colliders_body.name = "SeasonalTentFieldColliders"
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
		bs.size = Vector3(maxf(1.4, tw * 0.80), maxf(1.6, th * 0.88), maxf(1.4, td * 0.80))
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), Vector3(tx, ty + bs.size.y * 0.5, tz))
		tent_colliders_body.add_child(cs)
		_register_structure(str(T["id"]), str(T["role"]), tx, tz, maxf(tw, td) * 0.52)

	# Downstream latrine screens & struck yak-loads by the Outfitting Yard
	for li: int in range(2):
		var lx_s: float = -34.0
		var lz_s: float = 70.0 + float(li) * 4.2
		city.only_protos["tents:tn-screen-s#0"] = true
		lots.append({"id": "latrine_%d" % li, "kit": "tents", "key": "tn-screen-s", "v": 0, "x": lx_s, "y": float(_h_fn.call(lx_s, lz_s)) - 0.02, "z": lz_s, "ry": 0.0, "w": 2.0, "d": 2.0, "h": 1.9})
	for yi: int in range(3):
		var yx: float = 22.5
		var yz: float = 31.0 + float(yi) * 2.8
		city.only_protos["tents:tn-struck-yak-load#0"] = true
		lots.append({"id": "yak_load_%d" % yi, "kit": "tents", "key": "tn-struck-yak-load", "v": 0, "x": yx, "y": float(_h_fn.call(yx, yz)) - 0.01, "z": yz, "ry": 0.3 * float(yi), "w": 1.6, "d": 2.55, "h": 1.38})

	city.ensure_kit("tents")
	var plan_root: Node3D = city.build_plan({"lots": lots}, {})
	plan_root.name = "PitchedTentFieldMeshes"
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

	var crowd_specs: Array[Dictionary] = []

	if not is_summer:
		# Winter: 7 Keepers garrisoning the shuttered Counting House, Watch Tower, and steaming Bāṭh!
		var keeper_posts: Array = [
			["storekeeper", "deviser_licence_keeper", Vector2(-18.0, 6.0),  Vector2(0.0, -5.0),    "counting_house_watch"],
			["guard_0",     "askari",                 Vector2(-22.0, 6.0),  Vector2(-4.0, -6.0),   "strongroom_guard"],
			["guard_1",     "askari",                 Vector2(-26.0, 6.0),  Vector2(4.0, -6.0),    "strongroom_guard"],
			["watch_0",     "hired_musketeer",        Vector2(-40.0, 56.0), Vector2(-42.0, 44.0),  "watch_tower_sentry"],
			["watch_1",     "askari",                 Vector2(-38.0, 58.0), Vector2(-2.0, 74.0),   "gate_decree_sentry"],
			["bath_keeper", "serai_keeper",           Vector2(-28.0, 6.0),  Vector2(-40.0, -18.0), "bathhouse_warden"],
			["yard_keeper", "warehouseman",           Vector2(-20.0, 6.0),  Vector2(30.0, 12.0),   "stores_warden"],
		]
		for ki: int in range(keeper_posts.size()):
			var kp: Array = keeper_posts[ki] as Array
			var h2: Vector2 = kp[2] as Vector2
			var w2: Vector2 = kp[3] as Vector2
			var hp := Vector3(h2.x, float(_h_fn.call(h2.x, h2.y)), h2.y)
			var wp := Vector3(w2.x, float(_h_fn.call(w2.x, w2.y)), w2.y)
			var sex_k: String = "f" if ki == 5 else "m"
			var nm_k: Dictionary = KSimNames.draw_person("devisers_camp", "keeper_%02d" % ki, "xanadu", sex_k, "common", {}, 9)
			var cid_k: String = "winter_keeper_%02d" % ki
			citizens.append({
				"id": cid_k,
				"name": str(nm_k.get("name", cid_k)),
				"role": "winter_keeper",
				"people": "xanadu",
				"tier": str(kp[1]),
				"home": hp,
				"work": wp,
				"pos": hp.lerp(wp, 0.7),
				"phase": float(ki) * 0.14,
				"activity": str(kp[4]),
			})
			crowd_specs.append({
				"id": cid_k,
				"people": "xanadu",
				"tier": str(kp[1]),
				"body": "mpfb_female" if sex_k == "f" else "mpfb_male",
				"seed": 8800 + ki * 43,
				"schedules": {"day": [KratorSimCrowdScript._wp(hp, 4.0), KratorSimCrowdScript._wp(wp, 5.0)]},
			})
		stats["devisers"] = 0
		stats["workers"] = 0
		stats["keepers"] = 7
		stats["population"] = citizens.size()
	else:
		# Summer: 150 Embodied Expedition People (30 Theodiga Rare Devisers/factors/guards + 120 Thalaba hired workers)
		var deviser_tiers: Array = [
			"house_rare_devisers", "deviser_licence_keeper", "assayer_strongwall", "tears_clerk", "askari", "hired_musketeer",
		]
		var deviser_works: Array = [
			[0.0, -9.0, "rarity_assay"],
			[2.5, -13.5, "strongroom_ledger"],
			[22.0, -8.0, "customs_tally"],
			[31.0, 6.0, "sulfur_weighing"],
			[-41.0, 44.0, "watch_tower_guard"],
			[-4.0, 74.0, "decree_gate_guard"],
			[122.0, -8.0, "lava_tube_overseer"],
			[-40.0, -18.0, "bathhouse_leisure"],
		]
		for di: int in range(30):
			var td_spec: Dictionary = tent_specs[di % 10] as Dictionary
			var hx: float = float(td_spec["x"]) + float((di / 10) - 1) * 1.4
			var hz: float = float(td_spec["z"]) + 5.2
			var hp_d := Vector3(hx, float(_h_fn.call(hx, hz)), hz)
			var dw: Array = deviser_works[di % deviser_works.size()] as Array
			var wx: float = float(dw[0]) + cos(float(di) * 1.7) * 1.5
			var wz: float = float(dw[1]) + sin(float(di) * 1.7) * 1.5
			var wp_d := Vector3(wx, float(_h_fn.call(wx, wz)), wz)
			var sex_d: String = "f" if (di % 3 == 1) else "m"
			var nm_d: Dictionary = KSimNames.draw_person("devisers_camp", "deviser_%02d" % di, "xanadu", sex_d, "noble" if di < 10 else "common", {}, 9)
			var tr_d: String = str(deviser_tiers[di % deviser_tiers.size()])
			var cid_d: String = "deviser_%03d" % di
			citizens.append({
				"id": cid_d,
				"name": str(nm_d.get("name", cid_d)),
				"role": "deviser_staff",
				"people": "xanadu",
				"tier": tr_d,
				"home": hp_d,
				"work": wp_d,
				"pos": hp_d.lerp(wp_d, fposmod(0.18 + float(di) * 0.23, 1.0)),
				"phase": float(di) * 0.09,
				"activity": str(dw[2]),
			})
			crowd_specs.append({
				"id": cid_d,
				"people": "xanadu",
				"tier": tr_d,
				"body": "mpfb_female" if sex_d == "f" else "mpfb_male",
				"seed": 8100 + di * 31,
				"schedules": {"day": [KratorSimCrowdScript._wp(hp_d, 3.5), KratorSimCrowdScript._wp(wp_d, 4.5)]},
			})

		# 120 Thalaba Hired Workers: Sulfur Diggers, Lava-Tube Crystal Haulers, Muleteers & Bathers
		var worker_posts: Array = [
			[-86.0, -24.0, "sulfur_digging",       "koldlod_miner"],
			[-92.0, -14.0, "sulfur_digging",       "salvager_xanadui"],
			[32.0,  -4.0,  "sulfur_loaf_stacking", "warehouseman"],
			[32.0,  14.0,  "wax_cask_rolling",     "warehouseman"],
			[126.0, -8.0,  "lava_tube_crystal_haul","koldlod_miner"],
			[114.0, -5.0,  "lava_tube_winch_crew", "salvager_xanadui"],
			[76.0,  -8.0,  "crystal_crate_porter", "warehouseman"],
			[26.0,  36.0,  "mule_corral_outfitting","serai_keeper"],
			[44.0,  46.0,  "mule_drover",          "town"],
			[-40.0, -18.0, "bathhouse_bather",     "town"],
			[-15.0, 38.0,  "camp_cookfire",        "craft_cacao_tea_hand"],
			[15.0,  38.0,  "camp_cookfire",        "craft_cacao_tea_hand"],
		]
		for wi: int in range(120):
			var tw_spec: Dictionary = tent_specs[10 + (wi % 22)] as Dictionary
			var hx_w: float = float(tw_spec["x"]) + float((wi % 5) - 2) * 0.85
			var hz_w: float = float(tw_spec["z"]) + 4.4
			var hp_w := Vector3(hx_w, float(_h_fn.call(hx_w, hz_w)), hz_w)
			var wpost: Array = worker_posts[wi % worker_posts.size()] as Array
			var wx_w: float = float(wpost[0]) + cos(float(wi) * 2.1) * 2.2
			var wz_w: float = float(wpost[1]) + sin(float(wi) * 2.1) * 2.2
			var wp_w := Vector3(wx_w, float(_h_fn.call(wx_w, wz_w)), wz_w)
			var sex_w: String = "f" if (wi % 4 == 3) else "m"
			var nm_w: Dictionary = KSimNames.draw_person("devisers_camp", "worker_%03d" % wi, "xanadu", sex_w, "common", {}, 9)
			var tr_w: String = str(wpost[3])
			var cid_w: String = "thalaba_worker_%03d" % wi
			citizens.append({
				"id": cid_w,
				"name": str(nm_w.get("name", cid_w)),
				"role": str(wpost[2]),
				"people": "xanadu",
				"tier": tr_w,
				"home": hp_w,
				"work": wp_w,
				"pos": hp_w.lerp(wp_w, fposmod(0.11 + float(wi) * 0.17, 1.0)),
				"phase": float(wi) * 0.07,
				"activity": str(wpost[2]),
			})
			crowd_specs.append({
				"id": cid_w,
				"people": "xanadu",
				"tier": tr_w,
				"body": "mpfb_female" if sex_w == "f" else "mpfb_male",
				"seed": 9100 + wi * 19,
				"schedules": {"day": [KratorSimCrowdScript._wp(hp_w, 3.0), KratorSimCrowdScript._wp(wp_w, 4.0)]},
			})

		stats["devisers"] = 30
		stats["workers"] = 120
		stats["keepers"] = 0
		stats["population"] = citizens.size()

	if enable_crowd and KratorSimCrowdScript.has_character_pieces():
		var c := KratorSimCrowdScript.new()
		c.name = "DevisersCampSimCrowd"
		c.mode = "esper"
		c.ground_fn = _h_fn
		c.set("cloth_hero_dist", 0.0)
		c.set("spawn_specs", crowd_specs)
		c.set("spawn_batch_per_frame", 8)
		people_holder.add_child(c)
		crowd = c


func set_season(new_season: String) -> void:
	season = "winter" if new_season == "winter" else "summer"
	var is_summer: bool = (season == "summer")
	stats["season"] = season

	if winter_shutters_root != null:
		winter_shutters_root.visible = not is_summer
	if winter_frost_root != null:
		winter_frost_root.visible = not is_summer
	if summer_fires_root != null:
		summer_fires_root.visible = is_summer
	if caravan_root != null:
		caravan_root.visible = is_summer

	stats["min_thermal_clearance_m"] = INF
	stats["max_structure_soil_temp_c"] = -INF
	_rebuild_seasonal_tents(is_summer)
	for r_v: Variant in structure_records:
		var r: Dictionary = r_v as Dictionary
		var clr: float = float(r["thermal_clearance_m"])
		var st_c: float = float(r["soil_temp_c"])
		if clr < float(stats["min_thermal_clearance_m"]):
			stats["min_thermal_clearance_m"] = clr
		if st_c > float(stats["max_structure_soil_temp_c"]):
			stats["max_structure_soil_temp_c"] = st_c

	_rebuild_seasonal_crowd(is_summer)


func step_sim(dt: float, hour_24: float = 10.5, cam_pos: Vector3 = Vector3.ZERO) -> void:
	_sim_time += dt
	if season == "summer":
		_step_mules(dt)
	for i: int in range(citizens.size()):
		var c: Dictionary = citizens[i] as Dictionary
		var u: float = 0.5 + 0.5 * sin(_sim_time * 0.25 + float(c["phase"]) * TAU)
		var p0: Vector3 = c["home"] as Vector3
		var p1: Vector3 = c["work"] as Vector3
		var p: Vector3 = p0.lerp(p1, u)
		p.y = float(_h_fn.call(p.x, p.z))
		c["pos"] = p
	if crowd != null and is_instance_valid(crowd):
		crowd.call("step_crowd", dt, hour_24, 0.0, cam_pos)
