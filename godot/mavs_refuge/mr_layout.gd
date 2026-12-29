class_name MavsRefugeLayout
extends RefCounted
## Engine-neutral spatial, hydrological, hypertree, platform, bridge, outpost, and 3D nav-graph planner
## for Godot-Native Mav's Refuge (`Maabin Erepyuj`, Scale Model 5.1 `px = 1049, py = 841`, `-1,462.7 m` ASL,
## `1.921 atm`, `XA` perhumid hyperjungle `33.0 °C`, `1,898 mm/yr` rain).
##
## Faithful to `settlements/mavs-refuge/src/{10-core,30-layout,32-branches}.js` while refurbishing & expanding:
##   - `3.2 x 3.2 km` (`±1,600 m`) detailed valley stage + far horizon rim to `±3,400 m`
##   - `Béesh Baatar` stepped cataract gorge (`East Cataract` x=+560 drop 7.5 m, `West Cataract` x=-430 drop 6.0 m),
##     fallen hypertree log-bridge, and north/south rope-ferry & voyaging-canoe river landing
##   - 4 hypertree species (`Ironbark`, `Ghostwood`, `Prism gum`, `Gate baobab`), 11 occupied + 24 near wild + 140 far
##   - 79 canopy platforms (`11` main + `Council Chamber` + `67` bough satellites), 82 catenary rope bridges,
##     554+ flyer roost bays, 3 multi-stop working Baobab Trunk Lifts + helical trunk ramps
##   - Distinct tribal visual trademarks per Hold (`LORE.md §6.6`), missing `MR_TRADES` forest-floor & river works,
##     4 seasonal `KCAMP` clan grounds, and the fenced Yuni Geomancer oil enclave (`yuni.oil.mavs`) downstream.

const SITE_PX := Vector2(1049.0, 841.0)
const SITE_ELEV_ASL := -1462.7
const SITE_PRESSURE_ATM := 1.921
const SITE_MEAN_TEMP_C := 33.0
const SITE_RAIN_MM := 1898.0
const SITE_LAT_DEG := -43.595

const WORLD_HALF := 1600.0
const FAR_HALF := 3400.0
const SLAB := 0.80
const LANE_W := 3.20
const BRIDGE_ARCH := 0.55               # m the middle of a brook bridge's deck is higher than its ends
const BRIDGE_RAMP := 12.0               # m of planks from either end down to the bank, falling 1 in 6: the ends stand up to 2.6 m over the ground
const BENCH := Vector2(1.61, 0.55)          # (the catalog pieces' floors: breadth and depth)
const STORE := Vector2(0.81, 0.55)
const SHELTER := Vector2(2.12, 2.12)
const HEADROOM := 2.3          # over a small platform's stair where it goes in under the slab
const STEEPEST := 51.0         # of a stair, in degrees: at 52 the player's walker slides

const SPECIES := [
	{"id": 0, "name": "Ironbark",    "h_min": 410.0, "h_max": 470.0, "rb_min": 25.0, "rb_max": 29.0, "crown0": 0.50, "cr_min": 170.0, "cr_max": 215.0, "bark_mat": "bark_ironbark", "leaf_mat": "foliage_ironbark"},
	{"id": 1, "name": "Ghostwood",   "h_min": 390.0, "h_max": 445.0, "rb_min": 19.0, "rb_max": 23.0, "crown0": 0.46, "cr_min": 150.0, "cr_max": 190.0, "bark_mat": "bark_ghostwood", "leaf_mat": "foliage_ghostwood"},
	{"id": 2, "name": "Prism gum",   "h_min": 365.0, "h_max": 425.0, "rb_min": 22.0, "rb_max": 26.0, "crown0": 0.52, "cr_min": 185.0, "cr_max": 230.0, "bark_mat": "bark_prismgum",  "leaf_mat": "foliage_prismgum"},
	{"id": 3, "name": "Gate baobab", "h_min": 285.0, "h_max": 312.0, "rb_min": 36.0, "rb_max": 40.0, "crown0": 0.80, "cr_min": 120.0, "cr_max": 150.0, "bark_mat": "bark_baobab",    "leaf_mat": "foliage_baobab"},
]

const LIMB_HABIT := [
	{"n_min": 9, "n_max": 12, "b0": 0.50, "b1": 0.90, "l0": 0.55, "l1": 1.00, "e0": 0.12, "e1": 0.44, "droop": 0.10},
	{"n_min": 7, "n_max": 9,  "b0": 0.46, "b1": 0.86, "l0": 0.60, "l1": 0.95, "e0": 0.52, "e1": 0.90, "droop": -0.05},
	{"n_min": 6, "n_max": 8,  "b0": 0.52, "b1": 0.78, "l0": 0.78, "l1": 1.02, "e0": 0.24, "e1": 0.54, "droop": 0.20},
	{"n_min": 8, "n_max": 10, "b0": 0.80, "b1": 0.92, "l0": 0.52, "l1": 0.95, "e0": 0.15, "e1": 0.58, "droop": 0.05},
]

const LEVEL_SPEC := {
	"apt":    {"H": 4.2, "depth": 9.0,  "gw": 3.6, "label": "Apartments"},
	"store":  {"H": 5.2, "depth": 14.0, "gw": 3.6, "label": "Storehouses"},
	"work":   {"H": 5.2, "depth": 14.0, "gw": 3.6, "label": "Workshops"},
	"roost":  {"H": 7.5, "depth": 13.0, "gw": 3.0, "label": "Beast roosts"},
	"hangar": {"H": 10.0,"depth": 17.0, "gw": 3.0, "label": "Beast hangars"},
	"web":    {"H": 7.0, "depth": 14.0, "gw": 3.6, "label": "Spider nests"},
}

## Tribal visual trademarks (`LORE.md §6.6` & `lore/tongues-of-krator.html` `Tł'aai` Council names)
const TRIBAL_TRADEMARKS := {
	"quetzal": {
		"tribe_en": "Quetzal", "tlaai": "K'etsaal", "motto": "Tł'aa erimembar",
		"accent_mat": "trim_quetzal_emerald", "banner_mat": "banner_quetzal", "roof_mat": "shingle_emerald",
		"totem": "winged_crest", "lantern_cool": false,
	},
	"wingclaw": {
		"tribe_en": "Wingclaw", "tlaai": "Bįtł'aa", "motto": "Bįtł'aa Baar",
		"accent_mat": "trim_wingclaw_ochre", "banner_mat": "banner_wingclaw", "roof_mat": "shingle_warm",
		"totem": "lance_talon", "lantern_cool": false,
	},
	"dragonfly": {
		"tribe_en": "Dragonfly", "tlaai": "Daraghanplai", "motto": "Erę Plai",
		"accent_mat": "trim_dragonfly_teal", "banner_mat": "banner_dragonfly", "roof_mat": "thatch_palm",
		"totem": "reed_wings", "lantern_cool": true,
	},
	"nightwing": {
		"tribe_en": "Nightwing", "tlaai": "Naatbį", "motto": "Naat' Bį",
		"accent_mat": "trim_nightwing_indigo", "banner_mat": "banner_nightwing", "roof_mat": "shingle_mahogany",
		"totem": "echo_fang", "lantern_cool": true,
	},
	"spider": {
		"tribe_en": "Spider", "tlaai": "Ispaadar", "motto": "Ispaadar Istik",
		"accent_mat": "trim_spider_pearl", "banner_mat": "banner_spider", "roof_mat": "silk_canopy",
		"totem": "eight_eye_loom", "lantern_cool": true,
	},
	"raptor": {
		"tribe_en": "Raptor", "tlaai": "Araptar", "motto": "Araptar Tł'aa",
		"accent_mat": "trim_raptor_crimson", "banner_mat": "banner_raptor", "roof_mat": "thatch_warm",
		"totem": "three_claw_skull", "lantern_cool": false,
	},
	"staghorn": {
		"tribe_en": "Staghorn", "tlaai": "Istagkhon", "motto": "Istagkhon Khaad",
		"accent_mat": "trim_staghorn_amber", "banner_mat": "banner_staghorn", "roof_mat": "shingle_warm",
		"totem": "mandible_arch", "lantern_cool": false,
	},
	"threehorn": {
		"tribe_en": "Threehorn", "tlaai": "Łiikhon", "motto": "Łii Khon",
		"accent_mat": "trim_threehorn_ochre", "banner_mat": "banner_threehorn", "roof_mat": "thatch_warm",
		"totem": "triple_horn", "lantern_cool": false,
	},
	"tiger": {
		"tribe_en": "Tiger", "tlaai": "Taagar", "motto": "Taagar Tł'aa",
		"accent_mat": "trim_raptor_crimson", "banner_mat": "banner_tiger", "roof_mat": "shingle_warm",
		"totem": "sabre_fang", "lantern_cool": false,
	},
	"mammoth": {
		"tribe_en": "Mammoth", "tlaai": "Mamuł", "motto": "Mamuł Khon",
		"accent_mat": "trim_mammoth_magenta", "banner_mat": "banner_mammoth", "roof_mat": "thatch_warm",
		"totem": "crossed_tusks", "lantern_cool": false,
	},
	"longcrawler": {
		"tribe_en": "Longcrawler", "tlaai": "Lǫtł'oolar", "motto": "Lǫtł'oolar Port'a",
		"accent_mat": "trim_crawler_ironwood", "banner_mat": "banner_longcrawler", "roof_mat": "shingle_warm",
		"totem": "caravan_wheel_ring", "lantern_cool": false,
	},
}

var _seed: int = 20260920

# River spline & cataracts
var river_pts: PackedVector2Array = PackedVector2Array()
var river_cum: PackedFloat32Array = PackedFloat32Array()
var river_len: float = 0.0
var cataracts: Array[Dictionary] = []
var log_bridge: Dictionary = {}
var ferry_crossing: Dictionary = {}

# Terrain shaping mounds & graded outpost pads
var terrain_mounds: Array[Vector4] = [] # (x, z, radius, height)
var flat_pads: Array[Dictionary] = []   # {x, z, rx, rz, ry, y, blend}

# Hypertrees & boughs
var trees: Array[Dictionary] = []
var occ_tree_count: int = 0
var far_trees: Array[Dictionary] = []
var branches: Array[Dictionary] = []

# Canopy platforms, bridges, spirals, lifts, ladders, roosts
var plats: Array[Dictionary] = []
var plat_by_name: Dictionary = {}
var main_plats: Array[Dictionary] = []
var sat_plats: Array[Dictionary] = []
var council_plat: Dictionary = {}
var crown_plat: Dictionary = {}
var bridges: Array[Dictionary] = []
var spirals: Array[Dictionary] = []
var lifts: Array[Dictionary] = []
var ladders: Array[Dictionary] = []
var roosts: Array[Dictionary] = []

# Ground precincts, seasonal `KCAMP` clan camps, Nomadic Moot Campground, Yuni Geomancer enclave & Izani-Quetzal Coterie Village
var ground_precincts: Array[Dictionary] = []
var clan_camps: Array[Dictionary] = []
var nomad_campground: Dictionary = {}
var flyer_camp_berths: Array[Dictionary] = []
var geomancer_enclave: Dictionary = {}
var izani_village: Dictionary = {}
var river_quays: Dictionary = {}
var public_council_auditorium: Dictionary = {}
var ground_trails: Array[Dictionary] = []
var brook_bridges: Array[Dictionary] = []  # the plank bridges of Girder's and Pinnacle Rock's roads (none in Mav's Refuge)
var _nomad_pad_xz := Vector2(235.0, 325.0)

# Connected 3D navigation graph (ground + lifts + ramps + galleries + stairs + bridges + council)
var nav_nodes: Array[Dictionary] = [] # {id, pos: Vector3, plat: int, lvl: int, tag: String, ang: float, r: float}
var nav_edges: Array[Dictionary] = [] # {id, a: int, b: int, len: float, kind: String, bridge_id: int, lift_id: int}
var nav_adj: Array = []               # Array[PackedInt32Array]
var nav_reachable_count: int = 0
var nav_places: int = 0                # how many of nav_nodes are places; the bends of the ground trails come after them


# ---------------------------------------------------------------------------
# Deterministic LCG & Noise Helpers
# ---------------------------------------------------------------------------
func _reseed(s: int) -> void:
	_seed = maxi(1, s % 2147483647)


func _rnd() -> float:
	_seed = int((int(_seed) * 16807) % 2147483647)
	return float(_seed - 1) / 2147483646.0


func _rr(a: float, b: float) -> float:
	return a + (b - a) * _rnd()


func _ri(a: int, b: int) -> int:
	return int(floorf(float(a) + float(b - a + 1) * _rnd()))


func _chance(p: float) -> bool:
	return _rnd() < p


static func hash2_i(ix: int, iz: int) -> float:
	var n: int = (ix * 374761393 + iz * 668265263) & 0x7FFFFFFF
	n = (n ^ (n >> 13)) * 1274126177
	n = (n ^ (n >> 16)) & 0x7FFFFFFF
	return float(n) / float(0x7FFFFFFF)


static func vnoise2(x: float, z: float) -> float:
	var ix: int = int(floorf(x))
	var iz: int = int(floorf(z))
	var fx: float = x - float(ix)
	var fz: float = z - float(iz)
	var u: float = fx * fx * (3.0 - 2.0 * fx)
	var v: float = fz * fz * (3.0 - 2.0 * fz)
	var a: float = hash2_i(ix, iz)
	var b: float = hash2_i(ix + 1, iz)
	var c: float = hash2_i(ix, iz + 1)
	var d: float = hash2_i(ix + 1, iz + 1)
	return lerpf(lerpf(a, b, u), lerpf(c, d, u), v)


static func fbm2(x: float, z: float) -> float:
	return (
		0.5000 * vnoise2(x, z)
		+ 0.2500 * vnoise2(x * 2.03 + 11.3, z * 2.01 - 7.1)
		+ 0.1250 * vnoise2(x * 4.07 - 3.3, z * 4.03 + 5.9)
		+ 0.0625 * vnoise2(x * 8.11 + 17.0, z * 8.05 + 23.0)
	) / 0.9375


static func sig2(x: float, z: float, f: float) -> float:
	return (fbm2(x * f, z * f) - 0.5) * 2.0


static func phash(x: float, y: float, z: float, salt: int = 0) -> float:
	var ix: int = int(roundf(x * 100.0))
	var iy: int = int(roundf(y * 100.0))
	var iz: int = int(roundf(z * 100.0))
	var h: int = (ix * 73856093) ^ (iy * 19349663) ^ (iz * 83492791) ^ (salt * 374761393)
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7FFFFFFF
	return float(h) / float(0x7FFFFFFF)


static func wrap_pi(a: float) -> float:
	return wrapf(a, -PI, PI)


static func ang_dist(a: float, b: float) -> float:
	return absf(wrap_pi(a - b))


static func smooth01(e0: float, e1: float, x: float) -> float:
	var t: float = clampf((x - e0) / maxf(1e-5, e1 - e0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


static func loc_xz(cx: float, cz: float, lx: float, lz: float, ry: float) -> Vector2:
	var c: float = cos(ry)
	var s: float = sin(ry)
	return Vector2(cx + lx * c + lz * s, cz - lx * s + lz * c)


static func seg_dist2(px: float, pz: float, ax: float, az: float, bx: float, bz: float) -> float:
	var vx: float = bx - ax
	var vz: float = bz - az
	var wx: float = px - ax
	var wz: float = pz - az
	var l2: float = vx * vx + vz * vz
	var t: float = clampf((wx * vx + wz * vz) / l2, 0.0, 1.0) if l2 > 1e-6 else 0.0
	return Vector2(px - (ax + vx * t), pz - (az + vz * t)).length()


# ---------------------------------------------------------------------------
# Build Whole Layout
# ---------------------------------------------------------------------------
func build_all() -> void:
	_build_river()
	_build_trees()
	_build_outskirts_pads_before_heights()
	for t: Dictionary in trees:
		t["y0"] = raw_terrain_h(float(t["x"]), float(t["z"])) - 1.2
	for ft: Dictionary in far_trees:
		ft["y0"] = raw_terrain_h(float(ft["x"]), float(ft["z"])) - 1.2
	_build_platforms_and_bridges()
	_build_branches()
	_build_spirals_and_lifts()
	_build_roosts()
	_build_ground_precincts_and_camps()
	for p: Dictionary in sat_plats:
		_set_out_deck_pieces(p)
	_build_nav_graph()


# ---------------------------------------------------------------------------
# 1. River `Béesh Baatar` & Stepped Cataract Gorge
# ---------------------------------------------------------------------------
func _build_river() -> void:
	var ctrl: Array[Vector2] = [
		Vector2(3600.0, 180.0), Vector2(2700.0, 60.0), Vector2(1900.0, 150.0),
		Vector2(1300.0, 40.0),  Vector2(820.0, -30.0), Vector2(420.0, 30.0),
		Vector2(60.0, 10.0),    Vector2(-300.0, -40.0),Vector2(-700.0, 40.0),
		Vector2(-1150.0, -30.0),Vector2(-1700.0, 90.0),Vector2(-2400.0, -40.0),
		Vector2(-3000.0, -260.0), Vector2(-3600.0, -640.0),
	]
	river_pts.clear()
	for i: int in range(ctrl.size() - 1):
		var p0: Vector2 = ctrl[maxi(0, i - 1)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[mini(ctrl.size() - 1, i + 2)]
		for k: int in range(8):
			var t: float = float(k) / 8.0
			var t2: float = t * t
			var t3: float = t2 * t
			var pt: Vector2 = 0.5 * (
				(2.0 * p1)
				+ (-p0 + p2) * t
				+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
				+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3
			)
			river_pts.append(pt)
	river_pts.append(ctrl[ctrl.size() - 1])

	river_cum.resize(river_pts.size())
	river_cum[0] = 0.0
	for i: int in range(1, river_pts.size()):
		river_cum[i] = river_cum[i - 1] + river_pts[i].distance_to(river_pts[i - 1])
	river_len = river_cum[river_cum.size() - 1]

	cataracts = [
		{"name": "East Cataract", "tlaai": "Béesh Baatar Khon", "x": 560.0, "drop": 7.5, "run": 46.0, "s": 0.0, "z": 0.0},
		{"name": "West Cataract", "tlaai": "Béesh Baatar Tł'aa", "x": -430.0, "drop": 6.0, "run": 40.0, "s": 0.0, "z": 0.0},
	]
	for c: Dictionary in cataracts:
		var cx: float = float(c["x"])
		for i: int in range(river_pts.size() - 1):
			var x0: float = river_pts[i].x
			var x1: float = river_pts[i + 1].x
			if (x0 - cx) * (x1 - cx) <= 0.0 and absf(x1 - x0) > 1e-4:
				var u: float = (cx - x0) / (x1 - x0)
				c["s"] = lerpf(river_cum[i], river_cum[i + 1], u)
				c["z"] = lerpf(river_pts[i].y, river_pts[i + 1].y, u)
				break

	# Fallen giant hypertree log-bridge spanning `Béesh Baatar` at `x = +295 m`
	var s_log: float = _arc_at_x(295.0)
	var rl_log: Dictionary = river_at(s_log)
	var hw_log: float = river_half_at(s_log)
	var wl_log: float = river_level(s_log)
	var n_perp := Vector2(-float(rl_log["tz"]), float(rl_log["tx"]))
	if n_perp.y > 0.0:
		n_perp = -n_perp # points North (-Z)
	log_bridge = {
		"center": Vector3(float(rl_log["x"]), wl_log + 4.4, float(rl_log["z"])),
		"north": Vector2(float(rl_log["x"]), float(rl_log["z"])) + n_perp * (hw_log + 14.0),
		"south": Vector2(float(rl_log["x"]), float(rl_log["z"])) - n_perp * (hw_log + 14.0),
		"radius": 2.35,
		"deck_w": 2.8,
		"water_y": wl_log,
	}

	# Rope-ferry & voyaging-canoe crossing at `x = +120 m` (calm mid-reach between the two cataracts)
	var s_ferry: float = _arc_at_x(120.0)
	var rl_f: Dictionary = river_at(s_ferry)
	var hw_f: float = river_half_at(s_ferry)
	var wl_f: float = river_level(s_ferry)
	var fn_perp := Vector2(-float(rl_f["tz"]), float(rl_f["tx"]))
	if fn_perp.y > 0.0:
		fn_perp = -fn_perp
	ferry_crossing = {
		"s": s_ferry,
		"water_y": wl_f,
		"north_quay": Vector2(float(rl_f["x"]), float(rl_f["z"])) + fn_perp * (hw_f + 4.0),
		"south_quay": Vector2(float(rl_f["x"]), float(rl_f["z"])) - fn_perp * (hw_f + 4.0),
		"half_w": hw_f,
	}


func _arc_at_x(target_x: float) -> float:
	for i: int in range(river_pts.size() - 1):
		var x0: float = river_pts[i].x
		var x1: float = river_pts[i + 1].x
		if (x0 - target_x) * (x1 - target_x) <= 0.0 and absf(x1 - x0) > 1e-4:
			var u: float = (target_x - x0) / (x1 - x0)
			return lerpf(river_cum[i], river_cum[i + 1], u)
	return river_len * 0.5


## Returns Vector2(dist_to_centerline, arc_length_s)
func river_near(x: float, z: float) -> Vector2:
	var p := Vector2(x, z)
	var best_d2: float = 1e18
	var best_s: float = 0.0
	for i: int in range(river_pts.size() - 1):
		var a: Vector2 = river_pts[i]
		var b: Vector2 = river_pts[i + 1]
		var ab: Vector2 = b - a
		var l2: float = ab.length_squared()
		var t: float = clampf((p - a).dot(ab) / l2, 0.0, 1.0) if l2 > 1e-6 else 0.0
		var q: Vector2 = a + ab * t
		var d2: float = p.distance_squared_to(q)
		if d2 < best_d2:
			best_d2 = d2
			best_s = lerpf(river_cum[i], river_cum[i + 1], t)
	return Vector2(sqrt(best_d2), best_s)


func river_level(s: float) -> float:
	var y: float = 0.0
	for c: Dictionary in cataracts:
		var cs: float = float(c["s"])
		var crun: float = float(c["run"])
		y += float(c["drop"]) * (1.0 - smooth01(cs - crun * 0.5, cs + crun * 0.5, s))
	return y + (river_len - s) * 0.0006


func cataract_k(s: float) -> float:
	var k: float = 0.0
	for c: Dictionary in cataracts:
		var cs: float = float(c["s"])
		var crun: float = float(c["run"])
		k = maxf(k, 1.0 - smooth01(crun * 0.35, crun * 0.80, absf(s - cs)))
	return k


## Reconciles `Béesh Baatar` (~43–64 m river width) with rocky cataract chutes (~44 m) & plunge pools (~64 m)
func river_half_at(s: float) -> float:
	var ck: float = cataract_k(s)
	var plunge_w: float = 0.0
	for c: Dictionary in cataracts:
		var ds_down: float = s - float(c["s"]) # >0 downstream of cataract lip
		if ds_down > 8.0 and ds_down < 72.0:
			plunge_w = maxf(plunge_w, sin((ds_down - 8.0) / 64.0 * PI) * 7.5)
	return 27.5 + 5.5 * sin(s * 0.0061) + 3.2 * sin(s * 0.0173 + 1.3) - 6.5 * ck + plunge_w


func river_at(s: float) -> Dictionary:
	var sc: float = clampf(s, 0.0, river_len - 0.02)
	var lo: int = 0
	var hi: int = river_cum.size() - 1
	while lo < hi - 1:
		var m: int = (lo + hi) >> 1
		if river_cum[m] <= sc:
			lo = m
		else:
			hi = m
	var seg_l: float = maxf(1e-4, river_cum[lo + 1] - river_cum[lo])
	var t: float = (sc - river_cum[lo]) / seg_l
	var a: Vector2 = river_pts[lo]
	var b: Vector2 = river_pts[lo + 1]
	var dir: Vector2 = (b - a).normalized()
	return {
		"x": lerpf(a.x, b.x, t),
		"z": lerpf(a.y, b.y, t),
		"tx": dir.x,
		"tz": dir.y,
	}


func river_dist(x: float, z: float) -> float:
	var rv: Vector2 = river_near(x, z)
	return rv.x - river_half_at(rv.y)


## how high water stands at a place: -INF away from the river (its banks have risen over its level 20 m from its bed)
func water_height_at(x: float, z: float) -> float:
	var rv: Vector2 = river_near(x, z)
	return river_level(rv.y) if rv.x < river_half_at(rv.y) + 20.0 else -INF


## the ground at the river quays, where people land and work: nothing grows there and no boulder lies there
func at_quay(x: float, z: float, pad: float) -> bool:
	for q: Variant in river_quays.values():
		if q is Vector3 and absf(x - q.x) < 20.0 + pad and absf(z - q.z) < 12.0 + pad:
			return true
	return false


# ---------------------------------------------------------------------------
# 2. Hypertrees & Trunk Profile (`trunk_r` Contract)
# ---------------------------------------------------------------------------
static func trunk_r(tree: Dictionary, y: float) -> float:
	var y0: float = float(tree.get("y0", 0.0))
	var th: float = maxf(1.0, float(tree["H"]))
	var rb: float = float(tree["rb"])
	var sp: int = int(tree["sp"])
	var yy: float = maxf(0.0, y - y0)
	var u: float = clampf(yy / th, 0.0, 1.0)
	if sp == 3:
		var b: float = 1.0
		if u < 0.15:
			b = 1.0
		elif u < 0.35:
			b = lerpf(1.0, 1.08, (u - 0.15) / 0.20)
		elif u < 0.60:
			b = lerpf(1.08, 0.92, (u - 0.35) / 0.25)
		elif u < 0.78:
			b = lerpf(0.92, 0.64, (u - 0.60) / 0.18)
		else:
			b = lerpf(0.64, 0.10, smooth01(0.78, 1.0, u))
		return rb * b * (1.0 + 0.38 * exp(-yy / 9.0))
	var t_lin: float = (1.0 - 0.42 * u) if u < 0.62 else lerpf(0.74, 0.07, smooth01(0.62, 1.0, u))
	return rb * t_lin * (1.0 + 0.80 * exp(-yy / 15.0))


func _add_tree(x: float, z: float, sp: int, role: String, tribe_key: String, h_ovr: float = 0.0, rb_ovr: float = 0.0) -> Dictionary:
	var spec: Dictionary = SPECIES[sp]
	var t := {
		"id": trees.size(),
		"x": x,
		"z": z,
		"sp": sp,
		"role": role,
		"tribe": tribe_key,
		"H": h_ovr if h_ovr > 0.0 else _rr(float(spec["h_min"]), float(spec["h_max"])),
		"rb": rb_ovr if rb_ovr > 0.0 else _rr(float(spec["rb_min"]), float(spec["rb_max"])),
		"crownR": _rr(float(spec["cr_min"]), float(spec["cr_max"])),
		"crown0": float(spec["crown0"]),
		"seed": _ri(1, 1000000),
		"y0": 0.0,
		"plat_id": -1,
	}
	trees.append(t)
	return t


func _build_trees() -> void:
	_reseed(300001)
	trees.clear()
	terrain_mounds.clear()

	# 11 occupied city hypertrees, each paired with its dominant clan trademark (`LORE.md §6.6`)
	_add_tree(-40.0,  -250.0, 0, "central", "quetzal", 478.0, 31.0) # 0: Mav's Crown & Council Chamber
	_add_tree(-430.0, -300.0, 1, "res",     "nightwing")            # 1: Ghostwood Hold
	_add_tree(330.0,  -330.0, 2, "res",     "dragonfly")            # 2: Prism Hold
	_add_tree(-170.0, -640.0, 2, "res",     "wingclaw")             # 3: Highbough
	_add_tree(250.0,  -700.0, 0, "rook",    "wingclaw")             # 4: The Rookery
	_add_tree(-250.0,  260.0, 1, "res",     "raptor")               # 5: Southbank Hold
	_add_tree(220.0,   280.0, 0, "res",     "staghorn")             # 6: Riders' Rest
	_add_tree(600.0,   380.0, 2, "spider",  "spider")               # 7: The Silk Loft
	_add_tree(-610.0, -650.0, 3, "gate",    "longcrawler")          # 8: Northwest Gate Baobab
	_add_tree(-20.0,   680.0, 3, "gate",    "longcrawler")          # 9: South Gate Baobab
	_add_tree(720.0,  -170.0, 3, "gate",    "longcrawler")          # 10: East Gate Baobab
	occ_tree_count = trees.size()

	var link_pairs: Array = [
		[0, 1], [0, 2], [0, 3], [3, 4], [2, 4], [1, 8], [3, 8],
		[0, 5], [0, 6], [5, 6], [6, 7], [5, 9], [6, 9], [2, 10], [7, 10],
	]

	# 24 unoccupied wild hypertrees inside the `±1,380 m` forest, keeping bridge & enclave corridors clear
	var want_wild: int = occ_tree_count * 2 + 2
	var tries: int = 0
	while trees.size() < occ_tree_count + want_wild and tries < 6000:
		tries += 1
		var wx: float = _rr(-1380.0, 1380.0)
		var wz: float = _rr(-1380.0, 1380.0)
		if river_dist(wx, wz) < 92.0:
			continue
		# Keep Yuni Geomancer oil enclave clearing (`-1060, -110`, R=150 m) free of giant trunks
		if Vector2(wx + 1060.0, wz + 110.0).length() < 165.0:
			continue
		var ok: bool = true
		for et: Dictionary in trees:
			var min_sep: float = 295.0 if str(et["role"]) != "" else 245.0
			if Vector2(float(et["x"]) - wx, float(et["z"]) - wz).length() < min_sep:
				ok = false
				break
		if ok:
			for lp: Array in link_pairs:
				var ta: Dictionary = trees[int(lp[0])]
				var tb: Dictionary = trees[int(lp[1])]
				if seg_dist2(wx, wz, float(ta["x"]), float(ta["z"]), float(tb["x"]), float(tb["z"])) < 70.0:
					ok = false
					break
		if not ok:
			continue
		var sp_w: int = 3 if _chance(0.12) else _ri(0, 2)
		_add_tree(wx, wz, sp_w, "", "")

	# Post-RNG clearing nudge for the 400-person Izani-Quetzal Coterie Village + Orchards (`-875, -135`) so existing platform/bridge RNG stays 100% invariant!
	for wt_i: int in range(occ_tree_count, trees.size()):
		var wt: Dictionary = trees[wt_i]
		var dv_iz := Vector2(float(wt["x"]) - (-875.0), float(wt["z"]) - (-135.0))
		if dv_iz.length() < 152.0:
			var push_d: Vector2 = dv_iz.normalized() if dv_iz.length() > 0.1 else Vector2(0.0, -1.0)
			wt["x"] = -875.0 + push_d.x * 162.0
			wt["z"] = -135.0 + push_d.y * 162.0

	# Far forest silhouettes (`140` trees in the `1,500..3,300 m` mist ring)
	far_trees.clear()
	var ftries: int = 0
	while far_trees.size() < 140 and ftries < 6000:
		ftries += 1
		var fx: float = _rr(-3280.0, 3280.0)
		var fz: float = _rr(-3280.0, 3280.0)
		if absf(fx) < 1520.0 and absf(fz) < 1520.0:
			continue
		if river_dist(fx, fz) < 105.0:
			continue
		var fok: bool = true
		for ef: Dictionary in far_trees:
			if Vector2(float(ef["x"]) - fx, float(ef["z"]) - fz).length() < 255.0:
				fok = false
				break
		if fok:
			var fsp: int = 3 if _chance(0.10) else _ri(0, 2)
			var fspec: Dictionary = SPECIES[fsp]
			far_trees.append({
				"x": fx, "z": fz, "sp": fsp,
				"H": _rr(float(fspec["h_min"]), float(fspec["h_max"])),
				"rb": _rr(float(fspec["rb_min"]), float(fspec["rb_max"])),
				"crownR": _rr(float(fspec["cr_min"]), float(fspec["cr_max"])),
				"crown0": float(fspec["crown0"]),
				"seed": _ri(1, 1000000),
				"y0": 0.0,
			})

	for t: Dictionary in trees:
		terrain_mounds.append(Vector4(float(t["x"]), float(t["z"]), float(t["rb"]) * 3.4, 3.6))


# ---------------------------------------------------------------------------
# 3. Terrain Heightfield & Outskirts Bench Pads
# ---------------------------------------------------------------------------
func _add_flat_pad(x: float, z: float, rx: float, rz: float, blend: float = 16.0, y_override: float = NAN) -> float:
	var base_y: float = raw_terrain_h(x, z, false) if is_nan(y_override) else y_override
	flat_pads.append({"x": x, "z": z, "rx": rx, "rz": rz, "y": base_y, "blend": blend})
	return base_y


func _build_outskirts_pads_before_heights() -> void:
	flat_pads.clear()
	# North & South River Landing Quays (`x = +120`)
	var nq: Vector2 = ferry_crossing["north_quay"] as Vector2
	var sq: Vector2 = ferry_crossing["south_quay"] as Vector2
	var wl_f: float = float(ferry_crossing["water_y"])
	_add_flat_pad(nq.x, nq.y - 22.0, 44.0, 26.0, 14.0, wl_f + 2.35)
	_add_flat_pad(sq.x, sq.y + 18.0, 28.0, 20.0, 12.0, wl_f + 2.35)

	# Forest-floor craft, healing, lore & mount-stable clearings
	_add_flat_pad(-210.0, -115.0, 32.0, 28.0, 14.0) # Glow-Fungus & Dark-Crop Hollow
	_add_flat_pad(440.0,  -135.0, 46.0, 34.0, 16.0) # Tannery, Bakehouse, Mill & Granary Clearing
	_add_flat_pad(-140.0, -430.0, 48.0, 38.0, 16.0) # Sanctuary, Healer, Beast-Healer & Lore-School Clearing
	_add_flat_pad(65.0,    450.0, 46.0, 36.0, 16.0) # Ground Mount Yard (Raptor Stable, Beetle Pen, Great Byre)
	# Systemic venues (Queue 3): the Free-Soil moot court's clearing on the forest road between the Sanctuary and the Fungus Hollow, and the 1.92 atm Longcrawler
	# transshipment staging yard outside the East Gate Baobab's yard, on the caravan road toward (1053, 836)
	_add_flat_pad(-153.5, -267.7, 16.0, 16.0, 12.0) # Free-Soil Sanctuary Moot Court & Warrant-Nullification Clearing
	_add_flat_pad(880.0,  -150.0, 16.0, 16.0, 12.0) # Longcrawler Caravan Moot Transshipment Staging

	# 4 Seasonal `KCAMP` Tribal Grounds
	_add_flat_pad(835.0,  -210.0, 44.0, 40.0, 16.0) # Longcrawler Annual Clan Moot (`Lǫtł'oolar`)
	_add_flat_pad(-740.0, -540.0, 42.0, 38.0, 16.0) # Threehorn Envoy Camp (`Łiikhon`)
	_add_flat_pad(-160.0,  760.0, 40.0, 38.0, 16.0) # Tiger & Raptor Hunter Camp (`Taagar / Araptar`)
	_add_flat_pad(490.0,   160.0, 42.0, 38.0, 16.0) # Mammoth Timber-Hauler Camp (`Mamuł`)

	# Great Nomadic Clan-Moot, Trade & Envoy Campground (`Maab-Nda Khaan-Kamp`) — positioned southeast of Riders' Rest (`tree[6]` at `220, 280`) so the Nomad Moot Envoy Lift drops directly onto its ceremonial northern gateway!
	var cand_xz := Vector2(220.0 + cos(0.96) * 146.0, 280.0 + sin(0.96) * 146.0)
	for step_try: int in range(24):
		var try_ang: float = 0.96 + float(step_try) * (0.14 if step_try % 2 == 0 else -0.14) * ceilf(float(step_try) * 0.5)
		var tx_c: float = 220.0 + cos(try_ang) * 146.0
		var tz_c: float = 280.0 + sin(try_ang) * 146.0
		if river_near(tx_c, tz_c).x < 78.0:
			continue
		var clear_ok: bool = true
		for tr_d: Dictionary in trees:
			if Vector2(tx_c - float(tr_d["x"]), tz_c - float(tr_d["z"])).length() < float(tr_d["rb"]) * 2.2 + 54.0:
				clear_ok = false
				break
		if clear_ok:
			cand_xz = Vector2(tx_c, tz_c)
			break
	_nomad_pad_xz = cand_xz
	_add_flat_pad(cand_xz.x, cand_xz.y, 48.0, 46.0, 18.0)

	# Fenced Yuni Geomancer Licensed Oil Enclave (`yuni.oil.mavs`) downstream at `(-1060, -110)`
	var s_oil: float = _arc_at_x(-1060.0)
	var wl_oil: float = river_level(s_oil)
	_add_flat_pad(-1060.0, -110.0, 68.0, 54.0, 20.0, wl_oil + 4.20)

	# 400-Person Quetzal-Assimilated Izani Palisaded Coterie Village (`-875, -92`), Orchards (`-875, -184`) & River Quays
	var s_iz: float = _arc_at_x(-875.0)
	var wl_iz: float = river_level(s_iz)
	var rl_iz: Dictionary = river_at(s_iz)
	var hw_iz: float = river_half_at(s_iz)
	var qz_iz: float = float(rl_iz["z"]) - hw_iz - 6.0
	_add_flat_pad(-875.0, -92.0, 62.0, 46.0, 16.0, wl_iz + 3.45)
	_add_flat_pad(-875.0, -184.0, 66.0, 36.0, 16.0, wl_iz + 4.25)
	_add_flat_pad(-875.0, qz_iz, 30.0, 14.0, 10.0, wl_iz + 1.55)
	var s_wp: float = _arc_at_x(-525.0)
	var wl_wp: float = river_level(s_wp)
	var rl_wp: Dictionary = river_at(s_wp)
	var hw_wp: float = river_half_at(s_wp)
	_add_flat_pad(-525.0, float(rl_wp["z"]) - hw_wp - 6.0, 22.0, 12.0, 10.0, wl_wp + 1.65)


func raw_terrain_h(x: float, z: float, apply_pads: bool = true) -> float:
	var rv: Vector2 = river_near(x, z)
	var d: float = rv.x
	var s: float = rv.y
	var wl: float = river_level(s)
	var half: float = river_half_at(s)
	var ck: float = cataract_k(s)
	var away: float = smooth01(half + 8.0, half + 400.0, d)

	# Stepped gorge walls around the two cataracts (`PROPOSAL-BEAST-RIDERS.md §6 Q3`)
	var gorge_shelf: float = ck * 6.2 * smooth01(half + 2.0, half + 26.0, d) * (1.0 - smooth01(half + 65.0, half + 170.0, d))

	var h: float = wl + 2.2 \
		+ 9.0 * away \
		+ gorge_shelf \
		+ 12.5 * sig2(x + 900.0, z - 400.0, 0.0017) * smooth01(half + 30.0, half + 360.0, d) \
		+ 4.2 * sig2(x - 300.0, z + 700.0, 0.0058) * smooth01(half + 10.0, half + 160.0, d) \
		+ 0.85 * sig2(x, z, 0.031)
	h = maxf(h, wl + 1.35 + 0.65 * sig2(x, z, 0.02))

	# Far valley rim hills outside the detailed `±1,600 m` box
	var edge: float = maxf(absf(x), absf(z))
	if edge > 1650.0:
		h += 68.0 * smooth01(1650.0, 3300.0, edge) * (0.5 + 0.5 * fbm2(x * 0.0011 + 3.0, z * 0.0011 - 8.0))

	# Riverbed channel & cataract rock shelves
	if d < half + 24.0:
		var bed: float = wl - (3.1 - 1.8 * ck) * (1.0 - smooth01(half * 0.35, half, d)) - 0.55 \
			+ ck * 0.85 * sig2(x, z, 0.09)
		h = lerpf(bed, h, smooth01(half - 2.5, half + 22.0, d))

	# Hypertree root-buttress mounds
	for m: Vector4 in terrain_mounds:
		var dx: float = x - m.x
		var dz: float = z - m.y
		var q: float = (dx * dx + dz * dz) / (m.z * m.z)
		if q < 1.0:
			var f: float = 1.0 - q
			h += m.w * f * f

	if apply_pads:
		for pad: Dictionary in flat_pads:
			var px: float = absf(x - float(pad["x"]))
			var pz: float = absf(z - float(pad["z"]))
			var rx: float = float(pad["rx"])
			var rz: float = float(pad["rz"])
			var bl: float = float(pad["blend"])
			if px < rx + bl and pz < rz + bl:
				var wx: float = 1.0 - smooth01(rx, rx + bl, px)
				var wz: float = 1.0 - smooth01(rz, rz + bl, pz)
				h = lerpf(h, float(pad["y"]), wx * wz)

	return h


func terrain_h(x: float, z: float) -> float:
	return raw_terrain_h(x, z, true)


## how much higher than the ends of its deck a brook bridge's planks are, `s` m along a deck of `span` m (below 0 and beyond `span`: its ramps)
static func plank_rise(s: float, span: float) -> float:
	return sin(s / span * PI) * BRIDGE_ARCH if s > 0.0 and s < span else minf(s, span - s) / 6.0


## how high the planks of a brook bridge are here, -INF beside them
func bridge_h(x: float, z: float) -> float:
	for br: Dictionary in brook_bridges:
		var a: Vector3 = br["a"]
		var way := Vector2(br["b"].x - a.x, br["b"].z - a.z)
		var at := Vector2(x - a.x, z - a.z)
		var s := at.dot(way.normalized())
		if s >= -BRIDGE_RAMP and s <= way.length() + BRIDGE_RAMP and absf(at.cross(way.normalized())) <= float(br["w"]) / 2.0:
			return a.y + plank_rise(s, way.length())
	return -INF


# ---------------------------------------------------------------------------
# 4. Canopy Platforms (79), Rope Bridges (82), Stair Bays & Room Slots
# ---------------------------------------------------------------------------
static func plat_xz(p: Dictionary, r: float, a: float) -> Vector2:
	var sx: float = float(p.get("sx", 1.0))
	var sz: float = float(p.get("sz", 1.0))
	var lx: float = r * cos(a) * sx
	var lz: float = r * sin(a) * sz
	if str(p.get("shape", "round")) == "square":
		var c: float = cos(a)
		var s: float = sin(a)
		var m: float = maxf(1e-4, maxf(absf(c), absf(s)))
		lx = r * c / m
		lz = r * s / m
	return loc_xz(float(p["x"]), float(p["z"]), lx, lz, float(p.get("ry", 0.0)))


static func plat_out_dir(p: Dictionary, a: float) -> Vector2:
	var p0: Vector2 = plat_xz(p, 1.0, a)
	var p1: Vector2 = plat_xz(p, 2.0, a)
	return (p1 - p0).normalized()


static func plat_angle_to(p: Dictionary, wx: float, wz: float) -> float:
	var dx: float = wx - float(p["x"])
	var dz: float = wz - float(p["z"])
	var ry: float = float(p.get("ry", 0.0))
	var lx: float = dx * cos(ry) - dz * sin(ry)
	var lz: float = dx * sin(ry) + dz * cos(ry)
	var sx: float = maxf(0.1, float(p.get("sx", 1.0)))
	var sz: float = maxf(0.1, float(p.get("sz", 1.0)))
	return atan2(lz / sz, lx / sx)


func _add_plat(cfg: Dictionary) -> Dictionary:
	var p: Dictionary = cfg.duplicate(true)
	p["id"] = plats.size()
	p["shape"] = str(p.get("shape", "round"))
	p["ry"] = float(p.get("ry", 0.0))
	p["sx"] = float(p.get("sx", 1.0))
	p["sz"] = float(p.get("sz", 1.0))
	p["main"] = bool(p.get("main", false))
	p["heads"] = []
	p["bays"] = []
	p["slots"] = []
	p["rooms"] = []
	p["subs"] = []

	var y0: float = float(p["y"])
	var r0: float = float(p["R"])
	var rt: float = float(p["rt"])
	var is_main: bool = bool(p["main"])
	var levels: Array[Dictionary] = [{
		"k": 0, "kind": "deck", "y": y0, "H": 0.0,
		"Rout": r0, "gw": 5.0 if is_main else 2.2, "depth": 0.0, "Rin": rt, "label": "Deck",
	}]
	var cur_y: float = y0
	var cur_r: float = r0
	var below: Array = p.get("below", []) as Array
	for i: int in range(below.size()):
		var kind_s: String = str(below[i])
		var sp: Dictionary = LEVEL_SPEC[kind_s]
		cur_y -= SLAB + float(sp["H"])
		cur_r -= (4.0 if is_main else 1.6) if i == 0 else (3.0 if is_main else 1.2)
		var gw: float = float(sp["gw"])
		var depth: float = minf(float(sp["depth"]), maxf(3.0, cur_r - gw - rt - 1.0))
		levels.append({
			"k": i + 1, "kind": kind_s, "y": cur_y, "H": float(sp["H"]),
			"Rout": cur_r, "gw": gw, "depth": depth, "Rin": cur_r - gw - depth, "label": str(sp["label"]),
		})
	p["levels"] = levels
	p["yBottom"] = cur_y - SLAB
	plats.append(p)
	plat_by_name[str(p["name"])] = p
	return p


func _add_main_plat(tree_idx: int, p_name: String, tlaai_name: String, kind_s: String, r: float, y: float, below: Array) -> Dictionary:
	var t: Dictionary = trees[tree_idx]
	var p: Dictionary = _add_plat({
		"name": p_name,
		"tlaai_name": tlaai_name,
		"kind": kind_s,
		"tribe": str(t["tribe"]),
		"tree_id": tree_idx,
		"main": true,
		"x": float(t["x"]),
		"z": float(t["z"]),
		"y": y,
		"R": r,
		"rt": trunk_r(t, y) + 0.2,
		"below": below,
	})
	t["plat_id"] = int(p["id"])
	main_plats.append(p)
	return p


func _add_bridge(pa: Dictionary, pb: Dictionary, w: float) -> Dictionary:
	var aa: float = plat_angle_to(pa, float(pb["x"]), float(pb["z"]))
	var ab: float = plat_angle_to(pb, float(pa["x"]), float(pa["z"]))
	var xza: Vector2 = plat_xz(pa, float(pa["R"]) - 0.4, aa)
	var xzb: Vector2 = plat_xz(pb, float(pb["R"]) - 0.4, ab)
	var ha := {"plat_id": int(pa["id"]), "ang": aa, "x": xza.x, "y": float(pa["y"]), "z": xza.y, "w": w, "bridge_id": bridges.size()}
	var hb := {"plat_id": int(pb["id"]), "ang": ab, "x": xzb.x, "y": float(pb["y"]), "z": xzb.y, "w": w, "bridge_id": bridges.size()}
	(pa["heads"] as Array).append(ha)
	(pb["heads"] as Array).append(hb)
	var span_l: float = xza.distance_to(xzb)
	var br := {
		"id": bridges.size(),
		"a": ha,
		"b": hb,
		"L": span_l,
		"w": w,
		"sag": maxf(1.2, span_l * 0.045),
	}
	bridges.append(br)
	return br


static func bridge_y(br: Dictionary, t: float) -> float:
	var ha: Dictionary = br["a"]
	var hb: Dictionary = br["b"]
	return lerpf(float(ha["y"]), float(hb["y"]), t) - float(br["sag"]) * 4.0 * t * (1.0 - t)


static func lane_w_of(p: Dictionary) -> float:
	return LANE_W if bool(p.get("main", false)) else 1.70


static func stair_of(p: Dictionary, bay_ang: float, k: int) -> Dictionary:
	var levels: Array = p["levels"]
	var l0: Dictionary = levels[k]
	var l1: Dictionary = levels[k + 1]
	var rise: float = float(l0["y"]) - float(l1["y"])
	var r_top: float = float(l0["Rout"]) - float(l0["gw"])
	var run: float = (rise * 1.45) if bool(p.get("main", false)) else minf(rise * 1.2, maxf(2.4, r_top - float(p["rt"]) - 2.2))
	var r_bot: float = r_top - run
	var rm: float = maxf(3.0, (r_top + r_bot) * 0.5)
	var da: float = (lane_w_of(p) * 0.5 + 0.15) / rm
	# In the world: from "top" the way "in" for "len" metres. (The angles above are the platform's own: a satellite is turned by "ry" and stretched)
	var top: Vector2 = plat_xz(p, r_top, bay_ang)
	var way: Vector2 = plat_xz(p, r_bot, bay_ang) - top
	return {
		"rTop": r_top, "rBot": r_bot,
		"yTop": float(l0["y"]), "yBot": float(l1["y"]),
		"angA": bay_ang - da, "angB": bay_ang + da,
		"run": run, "rise": rise,
		"top": top, "in": way.normalized(), "len": maxf(way.length(), rise / tan(deg_to_rad(STEEPEST))),
	}


## The opening in level `k` of a small platform over its stair down, `more` metres larger all round: its corners, two at the stair's head and two at its inner
## end. As broad as the stair with its handrails. As long as one needs to come in under the slab with HEADROOM over him, and past the middle of the stair:
## the deck goes on over the rest of it, and with it what stands there. (No corners where no stair goes down)
static func small_opening(p: Dictionary, k: int, more: float = 0.0) -> PackedVector2Array:
	if bool(p.get("main", false)) or (p["bays"] as Array).is_empty() or k >= (p["levels"] as Array).size() - 1:
		return PackedVector2Array()
	var st: Dictionary = stair_of(p, float((p["bays"][0] as Dictionary)["ang"]), k)
	var way: Vector2 = st["in"]
	var length: float = float(st["len"]) * minf(1.0, maxf((SLAB + HEADROOM) / float(st["rise"]), 0.53))
	var side: Vector2 = way.orthogonal() * (lane_w_of(p) * 0.5 + 0.15 + more)
	var head: Vector2 = (st["top"] as Vector2) - way * more
	var end: Vector2 = (st["top"] as Vector2) + way * (length + more)
	return PackedVector2Array([head + side, end + side, end - side, head - side])


## How far to either side of the stair level `k` of a small platform keeps free of rooms, as an angle: `half`, or more, so that whoever has come down gets out
## between the foot of the stair and the walls of the rooms beside it
static func _bay_half(p: Dictionary, k: int, half: float) -> float:
	var ang: float = float((p["bays"][0] as Dictionary)["ang"])
	var st: Dictionary = stair_of(p, ang, k - 1)
	var middle := Vector2(float(p["x"]), float(p["z"]))
	var foot: Vector2 = (st["top"] as Vector2) + (st["in"] as Vector2) * (float(st["len"]) + 0.4) - middle
	for side: float in [-1.0, 1.0]:
		while half < 1.2 and absf((plat_xz(p, 10.0, ang + side * half) - middle).normalized().cross(foot)) < lane_w_of(p) * 0.5 + 0.9:
			half += 0.01
	return half


## The floor a small platform's hut takes, out to `more` metres from its walls: its corners
static func hut_floor(p: Dictionary, sub: Dictionary, more: float = 0.0) -> PackedVector2Array:
	var at: Vector2 = plat_xz(p, float(sub["r"]), float(sub["ang"]))
	var ahead: Vector2 = Vector2.from_angle(float(sub["ang"])) * (float(sub["size"]) * 0.45 + 0.11 + more)
	var side: Vector2 = ahead.orthogonal()
	return PackedVector2Array([at + ahead + side, at - ahead + side, at - ahead - side, at + ahead - side])


static func overlap(a: PackedVector2Array, b: PackedVector2Array) -> bool:
	return not (a.is_empty() or b.is_empty() or Geometry2D.intersect_polygons(a, b).is_empty())


## The four corners of a piece's floor, `half` its breadth and its depth, turned by `yaw`
static func piece_floor(at: Vector2, yaw: float, half: Vector2) -> PackedVector2Array:
	var x := Vector2(cos(yaw), -sin(yaw)) * half.x
	var z := Vector2(sin(yaw), cos(yaw)) * half.y
	return PackedVector2Array([at + x + z, at - x + z, at - x - z, at + x - z])


## The ropes a small platform hangs by from its bough, as [foot on the deck's rim, upper end]
static func hawsers(p: Dictionary) -> Array[PackedVector3Array]:
	var out: Array[PackedVector3Array] = []
	var ups: Array = p.get("sup_pts", [])
	for i: int in range(ups.size()):
		var up: Vector3 = ups[i]
		for side: float in [-0.75, 0.75]:
			var rim_a: float = float(i) * PI + side
			for bv: Variant in p["bays"]:          # (its foot not at the head of the stair: 1.9 m to the side that its upper end is on)
				var ba: float = float((bv as Dictionary)["ang"])
				if ang_dist(rim_a, ba) * float(p["R"]) < 1.9:
					var st: Dictionary = stair_of(p, ba, 0)
					var up_side: float = (Vector2(up.x, up.z) - (st["top"] as Vector2)).dot((st["in"] as Vector2).orthogonal())
					rim_a = ba + (1.9 if up_side > 0.0 else -1.9) / float(p["R"])
			var rim: Vector2 = plat_xz(p, float(p["R"]) - 0.5, rim_a)
			out.append(PackedVector3Array([Vector3(rim.x, float(p["y"]), rim.y), up]))
	return out


## Whether the platform's own bough, or a rope it hangs by, goes through a hut or its roof (eaves 3.17 m up, the top 5.1 m)
func _bough_in_hut(p: Dictionary, sub: Dictionary) -> bool:
	var at: Vector2 = plat_xz(p, float(sub["r"]), float(sub["ang"]))
	var lines: Array = hawsers(p).map(func(rope: PackedVector3Array) -> Array: return [Vector4(rope[0].x, rope[0].y, rope[0].z, 0.1), Vector4(rope[1].x, rope[1].y, rope[1].z, 0.1)])
	if p.has("sup_branch_id"):
		lines.append(branches[int(p["sup_branch_id"])]["pts"])
	for line: Array in lines:
		for i: int in range(line.size() - 1):
			for k: int in range(101):
				var q: Vector4 = (line[i] as Vector4).lerp(line[i + 1], k / 100.0)
				var up: float = q.y - float(p["y"])
				if up < -q.w or up > 5.1 + q.w:
					continue
				var off: Vector2 = (Vector2(q.x, q.z) - at).rotated(-float(sub["ang"])).abs()
				var eave: float = float(sub["size"]) * 0.5 + 0.72
				var half: float = float(sub["size"]) * 0.45 + 0.11 if up < 3.17 - q.w else eave * clampf(1.0 - (up - q.w - 3.17) / 1.93, 0.0, 1.0)
				if maxf(off.x, off.y) < half + q.w:
					return true
	return false


## The planters of a small platform that farms: {"at", "ang", "len", "tall"}, 1.45 m broad, their length square to `ang`.
## They stand in rows along the deck's own outline, however it is stretched, turned or squared, evenly along each row (or each side of a square one).
static func farm_beds(p: Dictionary) -> Array[Dictionary]:
	var beds: Array[Dictionary] = []
	if not str(p.get("use", "")) in ["farm", "mixed"]:
		return beds
	var kept_free: Array[PackedVector2Array] = [small_opening(p, 0, 0.3)]          # (no bed over the stair)
	for sub: Dictionary in p["subs"]:
		kept_free.append(hut_floor(p, sub, 0.6))
	var r_ring: float = 4.8
	var ring_idx: int = 0
	while r_ring < float(p["R"]) - 2.6:
		for slot: Dictionary in _bed_slots(p, r_ring, float(ring_idx) * 0.37):
			var at: Vector2 = slot["at"]
			var a_bed: float = plat_angle_to(p, at.x, at.y)
			var near: bool = false
			for sub: Dictionary in p["subs"]:
				near = near or ang_dist(a_bed, float(sub["ang"])) * r_ring < float(sub["size"]) * 0.65 + 2.2
			for head: Dictionary in p["heads"]:
				near = near or ang_dist(a_bed, float(head["ang"])) * r_ring < 3.2
			slot["tall"] = (int(slot["i"]) + ring_idx) % 3 == 0
			var ground: PackedVector2Array = bed_floor(slot)
			if not near and not kept_free.any(func(q: PackedVector2Array) -> bool: return overlap(ground, q)):
				beds.append(slot)
		r_ring += 2.65
		ring_idx += 1
	return beds


## The places for planters in the row at `r` of a small platform, a planter's length and 1.1 m from one to the next: {"i", "at", "ang", "len"}
static func _bed_slots(p: Dictionary, r: float, shift: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if str(p.get("shape", "round")) == "square":
		var run: float = 2.0 * r - 1.45          # (a side, without the corners: these are the next side's ends and the way through)
		var n_side: int = maxi(1, int(floorf(run / 5.2)))
		for side: int in range(4):
			var from: Vector2 = plat_xz(p, r, (side - 0.5) * PI * 0.5)
			var to: Vector2 = plat_xz(p, r, (side + 0.5) * PI * 0.5)
			var along: Vector2 = (to - from).normalized()
			for i: int in range(n_side):
				out.append({"i": side * n_side + i, "at": (from + to) * 0.5 + along * run * ((i + 0.5) / n_side - 0.5), "ang": along.angle() - PI * 0.5, "len": clampf(run / n_side - 1.1, 2.2, 4.4)})
		return out
	var line := PackedVector2Array()
	var gone := PackedFloat32Array([0.0])          # (how far along the row each point of it is)
	for k: int in range(181):
		line.append(plat_xz(p, r, k * TAU / 180.0))
		if k > 0:
			gone.append(gone[k - 1] + line[k].distance_to(line[k - 1]))
	var n_beds: int = maxi(4, int(floorf(gone[180] / 5.2)))
	for i: int in range(n_beds):
		var way: float = fposmod((i + 0.5 + shift) / n_beds, 1.0) * gone[180]
		var k: int = clampi(gone.bsearch(way), 1, 180)
		var along: Vector2 = (line[k] - line[k - 1]).normalized()
		out.append({"i": i, "at": line[k - 1] + along * (way - gone[k - 1]), "ang": along.angle() - PI * 0.5, "len": clampf(gone[180] / n_beds - 1.1, 2.2, 4.4)})
	return out


static func bed_floor(bed: Dictionary) -> PackedVector2Array:
	return piece_floor(bed["at"], PI * 0.5 - float(bed["ang"]), Vector2(float(bed["len"]), 1.45) * 0.5)


## Sets out what stands on a small platform's deck: "deck_pieces", its two benches (0 and 2), its two stores (1 and 3) and the guard shelter (4) of a camp's
## waypost, as {"at", "yaw"}. Each has its usual place; if a hut, the bough, a planter or a piece before it is there, it goes to the nearest place on the deck clear of
## the huts and the way to their doors, the stair, the bridges, the planters, the camp and the other pieces.
func _set_out_deck_pieces(p: Dictionary) -> void:
	var huts: Array[PackedVector2Array] = []
	var shut: Array[PackedVector2Array] = []          # (where nothing is moved to, though what stands there may stay)
	for sub: Dictionary in p["subs"]:
		huts.append(hut_floor(p, sub))
		var door: Vector2 = plat_xz(p, float(sub["r"]), float(sub["ang"])) - Vector2.from_angle(float(sub["ang"])) * (float(sub["size"]) * 0.45 + 1.1)
		shut.append(piece_floor(door, PI * 0.5 - float(sub["ang"]), Vector2(1.0, 1.1)))
	if p.has("sup_branch_id"):
		var bough: Array = branches[int(p["sup_branch_id"])]["pts"]
		for i: int in range((bough.size() - 1) * 20):          # (where it comes up through the deck, to a man's height over it)
			var q: Vector4 = (bough[i / 20] as Vector4).lerp(bough[i / 20 + 1], (i % 20) / 20.0)
			if q.y + q.w > float(p["y"]) and q.y - q.w < float(p["y"]) + 2.0:
				huts.append(piece_floor(Vector2(q.x, q.z), 0.0, Vector2(q.w, q.w) * 0.8))
	shut.append(small_opening(p, 0, 0.8))
	var planters: Array[PackedVector2Array] = []
	for bed: Dictionary in farm_beds(p):
		planters.append(bed_floor(bed))
	shut.append_array(planters)
	for rope: PackedVector3Array in hawsers(p):
		shut.append(piece_floor(Vector2(rope[0].x, rope[0].z), 0.0, Vector2(0.9, 0.9)))
	for berth: Dictionary in flyer_camp_berths:
		if int(berth["sat_plat_id"]) == int(p["id"]):
			shut.append(piece_floor(Vector2(berth["pos"].x, berth["pos"].z), 0.0, Vector2(7.0, 7.0)))
	var middle := Vector2(float(p["x"]), float(p["z"]))
	shut.append(piece_floor(middle, 0.0, Vector2(3.4, 3.4)))          # (the trunk's hole or the hearth, and the rack beside it)
	for head: Dictionary in p["heads"]:
		var rim: Vector2 = plat_xz(p, float(p["R"]), float(head["ang"]))
		shut.append(piece_floor((middle + rim) * 0.5, atan2(rim.x - middle.x, rim.y - middle.y), Vector2(1.4, middle.distance_to(rim) * 0.5)))
	var pieces: Array[Dictionary] = []
	var taken: Array[PackedVector2Array] = []
	for i: int in range(5):
		var usual: Vector2 = deck_seat(p, i) if i < 4 else shelter_spot(p)
		var ang: float = float(i) / 4.0 * TAU + 0.55 if i < 4 else 0.8
		var turn: float = -1.6 if i == 4 else (PI if i % 2 == 0 else 0.0)          # (what its yaw is more than its angle)
		var half: Vector2 = [BENCH, STORE, BENCH, STORE, SHELTER][i] * 0.5
		if i == 4:          # (the shelter is higher than the huts' eaves)
			for sub: Dictionary in p["subs"]:
				huts.append(hut_eaves(p, sub))
		var best := {"at": usual, "yaw": ang + turn}
		var there: PackedVector2Array = piece_floor(usual, ang + turn, half)
		var in_way := func(q: PackedVector2Array, whats: Array[PackedVector2Array]) -> bool: return whats.any(func(o: PackedVector2Array) -> bool: return overlap(q, o))
		if in_way.call(there, huts) or in_way.call(there, planters) or in_way.call(there, taken):
			var all: Array[PackedVector2Array] = huts + taken + shut
			var rounds: Array[Vector3] = []          # (the circle round each, to pass over what is far off)
			for o: PackedVector2Array in all:
				var box := Rect2(o[0], Vector2.ZERO) if not o.is_empty() else Rect2(INF, INF, 0.0, 0.0)
				for q: Vector2 in o:
					box = box.expand(q)
				rounds.append(Vector3(box.get_center().x, box.get_center().y, box.size.length() * 0.5))
			var found: bool = false
			for reach: Vector2 in [Vector2(5.0, 0.35), Vector2(5.0, 0.2), Vector2(1000.0, 0.35)]:          # (within 5 m rather a little closer to its neighbours)
				if found:
					break
				var spots: Array[Vector3] = []          # (how far from its place, at what radius and angle: the nearest first)
				var r: float = 4.0
				while r < float(p["R"]) - 1.6 - half.length():
					for side: int in [1, -1]:
						var last: float = INF
						for k: int in range(0 if side > 0 else 1, 91 if side > 0 else 90):
							var a: float = ang + side * k * TAU / 180.0
							var off: float = plat_xz(p, r, a).distance_to(usual)
							if off > reach.x + 1.0 and off > last:          # (going away from it)
								break
							last = off
							if off <= reach.x:
								spots.append(Vector3(off, r, a))
					r += 0.3
				spots.sort()
				for spot: Vector3 in spots:
					var at: Vector2 = plat_xz(p, spot.y, spot.z)
					var yaw: float = spot.z + turn
					if i < 4:          # (in line with the deck's outline there, as the rows of planters are; a bench faces the middle)
						yaw = PI - (plat_xz(p, spot.y, spot.z + 0.01) - plat_xz(p, spot.y, spot.z - 0.01)).angle() + turn
					var wide: PackedVector2Array = piece_floor(at, yaw, half + Vector2(reach.y, reach.y))
					var wide_r: float = (half + Vector2(reach.y, reach.y)).length()
					var clear: bool = true
					for i_o: int in range(all.size()):
						if at.distance_to(Vector2(rounds[i_o].x, rounds[i_o].y)) < rounds[i_o].z + wide_r and overlap(wide, all[i_o]):
							clear = false
							break
					if clear:
						best = {"at": at, "yaw": yaw}
						found = true
						break
			if not found:
				push_warning("Mav's Refuge: no clear place for deck piece %d on %s" % [i, p["name"]])
		if i < 4 or str(p.get("use", "")) == "waypost":
			taken.append(piece_floor(best["at"], best["yaw"], half))
		pieces.append(best)
	p["deck_pieces"] = pieces


## Where a small platform usually has its two benches (0 and 2) and its two stores (1 and 3)
static func deck_seat(p: Dictionary, i: int) -> Vector2:
	return plat_xz(p, maxf(3.8, float(p["R"]) - 2.6) * 0.62, float(i) / 4.0 * TAU + 0.55)


## Where a small platform usually has its guard shelter, if it is a flyer camp's waypost (which is settled after its huts)
static func shelter_spot(p: Dictionary) -> Vector2:
	return plat_xz(p, maxf(3.8, float(p["R"]) - 2.6) * 0.55, 0.8)


## The floor under a hut's roof, to its eaves
static func hut_eaves(p: Dictionary, sub: Dictionary) -> PackedVector2Array:
	return hut_floor(p, sub, float(sub["size"]) * 0.05 + 0.61)


## A hut that chance has put over the stair, right beside its opening, into a hut before it or in the way of the bough or a rope, goes round the platform to the nearest place clear of the
## stair, the bridges, the benches, the guard shelter and the other huts. (No number is drawn for it: all that is laid out later hangs on the row of them)
func _clear_huts(p: Dictionary) -> void:
	var huts: Array = p.get("subs", [])          # (Pinnacle Rock's platforms have none)
	for hi: int in range(huts.size()):
		var sub: Dictionary = huts[hi]
		var in_another: bool = huts.slice(0, hi).any(func(before: Dictionary) -> bool: return overlap(hut_eaves(p, sub), hut_eaves(p, before)))
		if not in_another and not overlap(hut_floor(p, sub, 0.4), small_opening(p, 0)) and not _bough_in_hut(p, sub):
			continue
		var was: float = float(sub["ang"])
		var found: bool = false
		for i: int in range(2, 630):
			sub["ang"] = was + 0.01 * floorf(i * 0.5) * (1.0 if i % 2 == 0 else -1.0)
			found = not overlap(hut_floor(p, sub, 0.4), small_opening(p, 0))
			for h: Dictionary in p["heads"]:
				found = found and ang_dist(float(h["ang"]), float(sub["ang"])) >= 0.75
			for other: Dictionary in huts:
				found = found and (is_same(other, sub) or not overlap(hut_eaves(p, sub), hut_eaves(p, other)))
			for j: int in range(4):
				found = found and not Geometry2D.is_point_in_polygon(deck_seat(p, j), hut_floor(p, sub, 0.9))
			found = found and not Geometry2D.is_point_in_polygon(shelter_spot(p), hut_floor(p, sub, 1.6))
			found = found and not _bough_in_hut(p, sub)
			if found:
				break
		if not found:
			sub["ang"] = was
			push_warning("Mav's Refuge: no clear place for a hut on %s" % p["name"])


func _arc_free(p: Dictionary, r: float, min_w: float) -> Array:
	var cuts: Array = []
	for h_v: Variant in p["heads"]:
		var h: Dictionary = h_v
		cuts.append([wrap_pi(float(h["ang"])), (float(h["w"]) * 0.5 + 2.4) / r])
	for b_v: Variant in p["bays"]:
		var b: Dictionary = b_v
		cuts.append([wrap_pi(float(b["ang"])), (LANE_W + 1.4) / r])
	if cuts.is_empty():
		return [[0.0, TAU]]
	cuts.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out: Array = []
	for i: int in range(cuts.size()):
		var c0: Array = cuts[i]
		var c1: Array = cuts[(i + 1) % cuts.size()]
		var a0: float = float(c0[0]) + float(c0[1])
		var a1: float = float(c1[0]) - float(c1[1])
		if i == cuts.size() - 1:
			a1 += TAU
		if a1 - a0 > min_w / r:
			out.append([a0, a1])
	return out


func _build_platforms_and_bridges() -> void:
	plats.clear()
	plat_by_name.clear()
	main_plats.clear()
	sat_plats.clear()
	bridges.clear()

	crown_plat = _add_main_plat(0, "Mav's Crown", "Maabin K'etsaal", "central", 130.0, 205.0, ["store", "work", "store", "work", "store", "hangar"])
	_add_main_plat(1, "Ghostwood Hold", "Naatbį Khool",    "res",    95.0, 188.0, ["apt", "apt", "apt", "roost"])
	_add_main_plat(2, "Prism Hold",     "Daraghanplai",    "res",    98.0, 196.0, ["apt", "apt", "roost"])
	_add_main_plat(3, "Highbough",      "Bįtł'aa Bough",   "res",    95.0, 212.0, ["apt", "apt", "apt", "roost"])
	_add_main_plat(4, "The Rookery",    "Bįtł'aa Rükari",  "rook",   84.0, 224.0, ["roost", "roost", "roost"])
	_add_main_plat(5, "Southbank Hold", "Araptar Khool",   "res",    95.0, 184.0, ["apt", "apt", "roost"])
	_add_main_plat(6, "Riders' Rest",   "Istagkhon Rest",  "res",    98.0, 192.0, ["apt", "apt", "apt", "roost"])
	_add_main_plat(7, "The Silk Loft",  "Ispaadar Silk",   "spider", 88.0, 178.0, ["web", "web", "web"])
	_add_main_plat(8, "Northwest Gate", "Lǫtł'oolar NW",   "gate",   86.0, 150.0, ["apt", "roost"])
	_add_main_plat(9, "South Gate",     "Lǫtł'oolar S",    "gate",   86.0, 148.0, ["apt", "roost"])
	_add_main_plat(10,"East Gate",      "Lǫtł'oolar E",    "gate",   86.0, 152.0, ["apt", "roost"])

	var t_c: Dictionary = trees[0]
	var cc_y: float = float(crown_plat["y"]) + 64.0
	council_plat = _add_plat({
		"name": "Council Chamber",
		"display_name": "Queen Mav's Spire — Royal Residence & Diplomatic Quarters",
		"tlaai_name": "Maabin Kįį-Spaya",
		"kind": "council",
		"tribe": "quetzal",
		"tree_id": 0,
		"main": false,
		"councilOf": int(crown_plat["id"]),
		"x": float(t_c["x"]),
		"z": float(t_c["z"]),
		"y": cc_y,
		"R": 46.0,
		"rt": trunk_r(t_c, cc_y) + 0.2,
		"holeR": trunk_r(t_c, cc_y) + 5.4,
		"below": [],
	})
	var aud_ang: float = 1.15
	var aud_r: float = 84.5
	public_council_auditorium = {
		"id": "public_council_auditorium",
		"name": "Public Confederacy Council Auditorium",
		"tlaai_name": "Khaan-Tł'aai Moot",
		"plat_id": int(crown_plat["id"]),
		"ang": aud_ang,
		"r": aud_r,
		"pos": Vector3(float(crown_plat["x"]) + cos(aud_ang) * aud_r, float(crown_plat["y"]), float(crown_plat["z"]) + sin(aud_ang) * aud_r),
		"rostrum_pos": Vector3(float(crown_plat["x"]) + cos(aud_ang) * 97.5, float(crown_plat["y"]), float(crown_plat["z"]) + sin(aud_ang) * 97.5),
	}

	# Chains of way-satellites along all 15 inter-tree links (`82` total bridges, max span <= ~76 m)
	var link_pairs: Array = [
		[0, 1], [0, 2], [0, 3], [3, 4], [2, 4], [1, 8], [3, 8],
		[0, 5], [0, 6], [5, 6], [6, 7], [5, 9], [6, 9], [2, 10], [7, 10],
	]
	var sat_uses: Array[String] = ["homes", "homes", "mixed", "farm"]
	for li: int in range(link_pairs.size()):
		var lp: Array = link_pairs[li]
		var pa: Dictionary = plats[int(trees[int(lp[0])]["plat_id"])]
		var pb: Dictionary = plats[int(trees[int(lp[1])]["plat_id"])]
		var ax: float = float(pa["x"])
		var az: float = float(pa["z"])
		var bx: float = float(pb["x"])
		var bz: float = float(pb["z"])
		var dx: float = bx - ax
		var dz: float = bz - az
		var d: float = Vector2(dx, dz).length()
		var ux: float = dx / d
		var uz: float = dz / d
		var free_d: float = d - float(pa["R"]) - float(pb["R"])
		var spans: int = maxi(2, int(ceilf(free_d / 92.0)))
		var prev_p: Dictionary = pa
		for si: int in range(1, spans):
			var t_f: float = (float(pa["R"]) + free_d * float(si) / float(spans)) / d
			var lat: float = _rr(-16.0, 16.0)
			var sr: float = _rr(15.0, 24.0)
			var sx_w: float = ax + dx * t_f - uz * lat
			var sz_w: float = az + dz * t_f + ux * lat
			var over_river: bool = river_dist(sx_w, sz_w) < 30.0
			var use_s: String = "waypost" if over_river else sat_uses[_ri(0, sat_uses.size() - 1)]
			var is_oval: bool = _chance(0.35)
			var s_sx: float = _rr(1.15, 1.42) if is_oval else 1.0
			var s_sz: float = (1.0 / s_sx * _rr(0.95, 1.08)) if is_oval else 1.0
			var s_below: Array = []
			if not over_river and _chance(0.70):
				s_below = ["apt", "apt"] if _chance(0.40) else ["apt"]
			var sat: Dictionary = _add_plat({
				"name": "Waystage %d.%d" % [li + 1, si],
				"tlaai_name": "Istik %d.%d" % [li + 1, si],
				"kind": "sat",
				"tribe": str(pa["tribe"]),
				"use": use_s,
				"shape": "oval" if is_oval else "round",
				"sx": s_sx, "sz": s_sz,
				"ry": _rr(0.0, PI),
				"x": sx_w, "z": sz_w,
				"y": lerpf(float(pa["y"]), float(pb["y"]), t_f) + _rr(-5.0, 5.0),
				"R": sr, "rt": 0.9,
				"main": false,
				"below": s_below,
				"support": "hang",
				"link": li,
			})
			sat_plats.append(sat)
			_add_bridge(prev_p, sat, 3.0)
			prev_p = sat
		_add_bridge(prev_p, pb, 3.0)

	# Leaf bough satellites around each main platform (homes & raised bough-farms)
	var shapes_pool: Array[String] = ["round", "round", "oval", "square"]
	var leaf_uses: Array[String] = ["homes", "homes", "farm", "farm", "mixed"]
	for mp: Dictionary in main_plats:
		var mkind: String = str(mp["kind"])
		var want_l: int = 5 if mkind == "central" else (2 if mkind == "gate" else _ri(3, 4))
		var ltries: int = 0
		var made_l: int = 0
		while made_l < want_l and ltries < 85:
			ltries += 1
			var a: float = _rr(0.0, TAU)
			var ok: bool = true
			for h_v: Variant in mp["heads"]:
				if ang_dist(float((h_v as Dictionary)["ang"]), a) < 0.55:
					ok = false
					break
			if not ok:
				continue
			var lr: float = _rr(14.0, 29.0)
			var dist: float = float(mp["R"]) + lr + _rr(26.0, 56.0)
			var lx_w: float = float(mp["x"]) + cos(a) * dist
			var lz_w: float = float(mp["z"]) + sin(a) * dist
			for qp: Dictionary in plats:
				if int(qp["id"]) != int(mp["id"]) and Vector2(float(qp["x"]) - lx_w, float(qp["z"]) - lz_w).length() < float(qp["R"]) + lr + 22.0:
					ok = false
					break
			if ok:
				for br: Dictionary in bridges:
					var ha: Dictionary = br["a"]
					var hb: Dictionary = br["b"]
					if seg_dist2(lx_w, lz_w, float(ha["x"]), float(ha["z"]), float(hb["x"]), float(hb["z"])) < lr + 8.0:
						ok = false
						break
			if not ok:
				continue
			var sh_s: String = shapes_pool[_ri(0, shapes_pool.size() - 1)]
			var u_s: String = leaf_uses[_ri(0, leaf_uses.size() - 1)]
			var lsx: float = _rr(1.15, 1.38) if sh_s == "oval" else 1.0
			var lsz: float = (1.0 / lsx) if sh_s == "oval" else 1.0
			var lbelow: Array = []
			if _chance(0.75):
				lbelow = ["apt", "apt"] if _chance(0.45) else ["apt"]
				if _chance(0.30):
					lbelow.append("roost")
			elif _chance(0.40):
				lbelow = ["roost"]
			var lsat: Dictionary = _add_plat({
				"name": "%s Bough %d" % [str(mp["name"]), made_l + 1],
				"tlaai_name": "%s %d" % [str(mp["tlaai_name"]), made_l + 1],
				"kind": "sat",
				"tribe": str(mp["tribe"]),
				"use": u_s,
				"shape": sh_s,
				"sx": lsx, "sz": lsz,
				"ry": _rr(0.0, PI),
				"x": lx_w, "z": lz_w,
				"y": float(mp["y"]) + _rr(-16.0, 20.0),
				"R": lr, "rt": 0.9,
				"main": false,
				"leafOf": int(mp["id"]),
				"below": lbelow,
				"support": "hang",
			})
			sat_plats.append(lsat)
			_add_bridge(mp, lsat, 2.2)
			made_l += 1

	# 3 radial stair bays per main platform, clear of bridgeheads; 1 bay on multi-level satellites
	for mp: Dictionary in main_plats:
		var best_a0: float = 0.0
		var best_sc: float = -1.0
		for k: int in range(48):
			var a0: float = float(k) / 48.0 * (TAU / 3.0)
			var sc: float = 1e9
			for j: int in range(3):
				var aj: float = a0 + float(j) * TAU / 3.0
				for h_v: Variant in mp["heads"]:
					sc = minf(sc, ang_dist(float((h_v as Dictionary)["ang"]), aj))
			if sc > best_sc:
				best_sc = sc
				best_a0 = a0
		var mbays: Array = mp["bays"]
		for j2: int in range(3):
			mbays.append({"ang": best_a0 + float(j2) * TAU / 3.0, "plat_id": int(mp["id"])})

	for sp_p: Dictionary in sat_plats:
		if (sp_p["levels"] as Array).size() < 2:
			continue
		var best_sa: float = _rr(0.0, TAU)
		var bsc: float = -1.0
		for k: int in range(24):
			var ta: float = float(k) / 24.0 * TAU
			var sc2: float = 1e9
			for h_v: Variant in sp_p["heads"]:
				sc2 = minf(sc2, ang_dist(float((h_v as Dictionary)["ang"]), ta))
			if sc2 > bsc:
				bsc = sc2
				best_sa = ta
		(sp_p["bays"] as Array).append({"ang": best_sa, "plat_id": int(sp_p["id"])})

	# Deck lots & lower-level rooms (including dedicated communal level kitchens per `KNOWN_ISSUES.md:124`!)
	var res_kinds: Array[String] = ["home", "home", "home", "fancy", "fancy", "shrine", "shop", "shop", "tavern"]
	var rook_kinds: Array[String] = ["barracks", "barracks", "armoury", "mess"]
	var gate_kinds: Array[String] = ["inn", "barracks", "store", "toll_house", "shop"]
	var spider_kinds: Array[String] = ["home", "silkhouse", "silkhouse", "dyeworks", "shrine"]
	for mp: Dictionary in main_plats:
		var mkind: String = str(mp["kind"])
		var levels: Array = mp["levels"]
		var prom: float = float((levels[0] as Dictionary)["gw"])
		if mkind != "central":
			var bd: float = 16.0 if mkind == "rook" else _rr(13.0, 16.5)
			var r1: float = float(mp["R"]) - prom
			var r0: float = r1 - bd
			for iv_v: Variant in _arc_free(mp, r1, 9.5):
				var iv: Array = iv_v
				var arc_len: float = (float(iv[1]) - float(iv[0])) * r1
				var n_lots: int = maxi(1, int(roundf(arc_len / _rr(11.5, 16.0))))
				var da: float = (float(iv[1]) - float(iv[0])) / float(n_lots)
				for li2: int in range(n_lots):
					var gap_a: float = 0.70 / r1
					var lkind: String = ""
					if mkind == "rook":
						lkind = rook_kinds[_ri(0, rook_kinds.size() - 1)]
					elif mkind == "gate":
						lkind = gate_kinds[_ri(0, gate_kinds.size() - 1)]
					elif mkind == "spider":
						lkind = spider_kinds[_ri(0, spider_kinds.size() - 1)]
					else:
						lkind = res_kinds[_ri(0, res_kinds.size() - 1)]
					var floors: int = 2 if lkind in ["fancy", "tavern", "inn", "barracks", "silkhouse"] else (2 if _chance(0.30) else 1)
					(mp["slots"] as Array).append({
						"id": "%s_slot_%d" % [str(mp["name"]).to_snake_case(), (mp["slots"] as Array).size()],
						"plat_id": int(mp["id"]), "lvl": 0,
						"a0": float(iv[0]) + float(li2) * da + gap_a,
						"a1": float(iv[0]) + float(li2 + 1) * da - gap_a,
						"r0": r0 + (_rr(0.0, 2.6) if lkind == "home" else 0.0),
						"r1": r1,
						"y": float(mp["y"]),
						"kind": lkind,
						"floors": floors,
						"tribe": str(mp["tribe"]),
					})

		# Lower-level rooms, assigning 1 communal core-wall kitchen per 7 apartment sectors!
		for k: int in range(1, levels.size()):
			var lv: Dictionary = levels[k]
			var lv_kind: String = str(lv["kind"])
			var rr1: float = float(lv["Rout"]) - float(lv["gw"])
			var rr0: float = float(lv["Rin"])
			var want_w: float = 8.8 if lv_kind == "apt" else (15.0 if lv_kind == "hangar" else (10.5 if lv_kind == "roost" else 12.0))
			var bcuts: Array = []
			for b_v: Variant in mp["bays"]:
				bcuts.append([wrap_pi(float((b_v as Dictionary)["ang"])), (LANE_W + 0.9) / rr1])
			bcuts.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			var apt_idx: int = 0
			for ci: int in range(bcuts.size()):
				var c0: Array = bcuts[ci]
				var c1: Array = bcuts[(ci + 1) % bcuts.size()]
				var a0: float = float(c0[0]) + float(c0[1])
				var a1: float = float(c1[0]) - float(c1[1])
				if ci == bcuts.size() - 1:
					a1 += TAU
				var n_rm: int = maxi(1, int(roundf((a1 - a0) * rr1 / want_w)))
				var da2: float = (a1 - a0) / float(n_rm)
				for qi: int in range(n_rm):
					var use_kind: String = lv_kind
					if lv_kind == "apt":
						use_kind = "communal_kitchen" if (apt_idx % 7 == 2) else "apt"
						apt_idx += 1
					elif lv_kind == "web":
						var w_modes: Array[String] = ["web_reel", "web_nursery", "web_larder", "web_bunks"]
						use_kind = w_modes[qi % w_modes.size()]
					(mp["rooms"] as Array).append({
						"id": "%s_L%d_R%d" % [str(mp["name"]).to_snake_case(), k, (mp["rooms"] as Array).size()],
						"plat_id": int(mp["id"]), "lvl": k,
						"a0": a0 + float(qi) * da2,
						"a1": a0 + float(qi + 1) * da2,
						"r0": rr0, "r1": rr1,
						"y": float(lv["y"]), "H": float(lv["H"]),
						"kind": lv_kind, "use": use_kind,
						"tribe": str(mp["tribe"]),
					})

	# Satellite huts, farm beds & enclosed lower apartment rooms
	for sp_p: Dictionary in sat_plats:
		var s_levels: Array = sp_p["levels"]
		for sk: int in range(1, s_levels.size()):
			var slv: Dictionary = s_levels[sk]
			var srr1: float = float(slv["Rout"]) - float(slv["gw"])
			var srr0: float = maxf(float(sp_p["rt"]) + 0.8, float(slv["Rin"]))
			var sbcuts: Array = []
			for sb_v: Variant in sp_p["bays"]:
				sbcuts.append([wrap_pi(float((sb_v as Dictionary)["ang"])), (lane_w_of(sp_p) + 0.6) / maxf(4.0, srr1)])
			if sbcuts.is_empty():
				sbcuts.append([0.0, 0.12])
			sbcuts.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			for sci: int in range(sbcuts.size()):
				var sc0: Array = sbcuts[sci]
				var sc1: Array = sbcuts[(sci + 1) % sbcuts.size()]
				var sa0: float = float(sc0[0]) + float(sc0[1])
				var sa1: float = float(sc1[0]) - float(sc1[1])
				if sci == sbcuts.size() - 1:
					sa1 += TAU
				if sa1 - sa0 < 0.22:
					continue
				var sn_rm: int = maxi(1, int(roundf((sa1 - sa0) * srr1 / 9.5)))
				if str(slv["kind"]) != "roost" and not (sp_p["bays"] as Array).is_empty():          # (a roost has no walls there)
					var room_beside: float = _bay_half(sp_p, sk, float(sc0[1])) - float(sc0[1])
					sa0 += room_beside
					sa1 -= room_beside
				var sda: float = (sa1 - sa0) / float(sn_rm)
				for sqi: int in range(sn_rm):
					(sp_p["rooms"] as Array).append({
						"id": "%s_L%d_R%d" % [str(sp_p["name"]).to_snake_case(), sk, (sp_p["rooms"] as Array).size()],
						"plat_id": int(sp_p["id"]), "lvl": sk,
						"a0": sa0 + float(sqi) * sda,
						"a1": sa0 + float(sqi + 1) * sda,
						"r0": srr0, "r1": srr1,
						"y": float(slv["y"]), "H": float(slv["H"]),
						"kind": str(slv["kind"]), "use": str(slv["kind"]),
						"tribe": str(sp_p["tribe"]),
					})
		var suse: String = str(sp_p.get("use", "homes"))
		if suse in ["homes", "mixed"]:
			var pr: float = float(sp_p["R"])
			var n_huts: int = 3 if pr > 22.0 else (2 if pr > 17.0 else 1)
			var ha0: float = _rr(0.0, TAU)
			var placed_h: int = 0
			var htries: int = 0
			while placed_h < n_huts and htries < 30:
				htries += 1
				ha0 += TAU / float(n_huts) + _rr(-0.3, 0.3)
				var hok: bool = true
				for hv: Variant in sp_p["heads"]:
					if ang_dist(float((hv as Dictionary)["ang"]), ha0) < 0.75:
						hok = false
						break
				if not hok:
					continue
				(sp_p["subs"] as Array).append({
					"plat_id": int(sp_p["id"]),
					"ang": ha0,
					"r": pr * 0.52,
					"size": _rr(5.6, 7.8),
					"kind": "hut",
				})
				placed_h += 1
			_clear_huts(sp_p)


# ---------------------------------------------------------------------------
# 5. Branch Skeletons (Natural Limbs + Satellite Under/Over Boughs)
# ---------------------------------------------------------------------------
static func _bz3(a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> Vector3:
	var u: float = 1.0 - t
	return u * u * u * a + 3.0 * u * u * t * b + 3.0 * u * t * t * c + t * t * t * d


func _limb_fouls(pts: Array[Vector4], skip_plat_id: int) -> bool:
	for i: int in range(1, pts.size()):
		var p: Vector4 = pts[i]
		for pl: Dictionary in plats:
			if int(pl["id"]) == skip_plat_id:
				continue
			var rr0: float = float(pl["R"]) * maxf(float(pl["sx"]), float(pl["sz"])) + p.w + 3.0
			var top_clear: float = 40.0 if str(pl["kind"]) == "council" else 17.0
			if p.y > float(pl["yBottom"]) - 4.0 - p.w and p.y < float(pl["y"]) + top_clear + p.w:
				if Vector2(p.x - float(pl["x"]), p.z - float(pl["z"])).length() < rr0:
					return true
		for br: Dictionary in bridges:
			var ha: Dictionary = br["a"]
			var hb: Dictionary = br["b"]
			var ax: float = float(ha["x"])
			var az: float = float(ha["z"])
			var dx: float = float(hb["x"]) - ax
			var dz: float = float(hb["z"]) - az
			var l2: float = maxf(1e-4, dx * dx + dz * dz)
			var t_b: float = clampf(((p.x - ax) * dx + (p.z - az) * dz) / l2, 0.0, 1.0)
			var by: float = bridge_y(br, t_b)
			if Vector2(p.x - (ax + dx * t_b), p.z - (az + dz * t_b)).length() < p.w + 3.5:
				if p.y > by - p.w - 2.5 and p.y < by + 4.0 + p.w:
					return true
	return false


func _build_branches() -> void:
	_reseed(320001)
	branches.clear()

	# Natural canopy limbs on all 35 near hypertrees
	for t: Dictionary in trees:
		var sp: int = int(t["sp"])
		var hb: Dictionary = LIMB_HABIT[sp]
		var want: int = _ri(int(hb["n_min"]), int(hb["n_max"]))
		var made: int = 0
		var tries: int = 0
		var a: float = _rr(0.0, TAU)
		var y_min: float = float(t["y0"]) + float(t["H"]) * float(hb["b0"])
		var y_max: float = float(t["y0"]) + float(t["H"]) * float(hb["b1"])
		var pid: int = int(t["plat_id"])
		if pid >= 0:
			y_min = maxf(y_min, float(plats[pid]["y"]) + 27.0)
		while made < want and tries < want * 7:
			tries += 1
			a += 2.399963 + _rr(-0.35, 0.35)
			var f: float = (float(made) + _rr(0.0, 0.8)) / float(want)
			var ys: float = lerpf(y_min, y_max, f)
			if int(t["id"]) == 0 and ys > float(council_plat["yBottom"]) - 24.0 and ys < float(council_plat["y"]) + 44.0:
				ys = float(council_plat["y"]) + 44.0 + _rr(0.0, 40.0) * f
			if ys > float(t["y0"]) + float(t["H"]) * 0.94:
				continue
			var top_k: float = (ys - y_min) / maxf(1.0, y_max - y_min)
			var len_m: float = float(t["crownR"]) * _rr(float(hb["l0"]), float(hb["l1"])) * ((1.0 - 0.55 * top_k) if sp == 0 else (1.0 - 0.25 * top_k))
			var el: float = _rr(float(hb["e0"]), float(hb["e1"])) + (0.20 * top_k if sp == 1 else 0.0)
			var r0: float = trunk_r(t, ys)
			var bend: float = _rr(-0.5, 0.5)
			var rise: float = sin(el) * len_m
			var reach: float = cos(el) * len_m
			var droop: float = float(hb["droop"])
			var s_pt := Vector3(float(t["x"]) + cos(a) * (r0 - 1.0), ys, float(t["z"]) + sin(a) * (r0 - 1.0))
			var e_pt := Vector3(float(t["x"]) + cos(a + bend * 0.5) * (r0 + reach), ys + rise * (1.0 - droop * 2.2), float(t["z"]) + sin(a + bend * 0.5) * (r0 + reach))
			var c1 := Vector3(float(t["x"]) + cos(a) * (r0 + reach * 0.33), ys + rise * 0.50, float(t["z"]) + sin(a) * (r0 + reach * 0.33))
			var c2 := Vector3(float(t["x"]) + cos(a + bend * 0.3) * (r0 + reach * 0.70), ys + rise * (0.98 + droop), float(t["z"]) + sin(a + bend * 0.3) * (r0 + reach * 0.70))
			var rb_l: float = clampf(r0 * _rr(0.22, 0.32), 2.2, 8.5)
			var pts: Array[Vector4] = []
			for i: int in range(10):
				var tf: float = float(i) / 9.0
				var bp: Vector3 = _bz3(s_pt, c1, c2, e_pt, tf)
				pts.append(Vector4(bp.x, bp.y, bp.z, lerpf(rb_l, 0.55, pow(tf, 0.8))))
			if _limb_fouls(pts, -1):
				continue
			branches.append({"id": branches.size(), "tree_id": int(t["id"]), "kind": "limb", "pts": pts, "sat_id": -1})
			made += 1

	# Supporting boughs (`under` or `over`) carrying each satellite platform
	for sat: Dictionary in sat_plats:
		var sx_w: float = float(sat["x"])
		var sz_w: float = float(sat["z"])
		var cands: Array = []
		for t: Dictionary in trees:
			var d: float = Vector2(float(t["x"]) - sx_w, float(t["z"]) - sz_w).length()
			if d > 40.0 and d < 330.0:
				cands.append([d, int(t["id"])])
		cands.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var done: bool = false
		for cand_v: Variant in cands:
			if done:
				break
			var cand: Array = cand_v
			var d: float = float(cand[0])
			var t: Dictionary = trees[int(cand[1])]
			var sp: int = int(t["sp"])
			var a: float = atan2(sz_w - float(t["z"]), sx_w - float(t["x"]))
			var ca: float = cos(a)
			var sa: float = sin(a)
			var t_pid: int = int(t["plat_id"])
			var crown_top: float = float(t["y0"]) + float(t["H"]) * 0.90
			var modes: Array[String] = []
			if sp != 3 and not (t_pid >= 0 and d < float(plats[t_pid]["R"]) + 75.0):
				modes.append("under")
			if float(sat["y"]) + 30.0 < crown_top:
				modes.append("over")
			for mode_s: String in modes:
				if done:
					break
				for attempt: int in range(5):
					var jit: float = float(attempt) * 0.09 * (1.0 if attempt % 2 == 1 else -1.0)
					var a2: float = a + jit
					var c2: float = cos(a2)
					var s2: float = sin(a2)
					var pts: Array[Vector4] = []
					var sup_pts: Array[Vector3] = []
					if mode_s == "under":
						var ye: float = float(sat["yBottom"]) - 1.3
						var ys: float = ye - maxf(24.0, d * 0.33) - float(attempt) * 6.0
						if t_pid >= 0:
							ys = minf(ys, float(plats[t_pid]["yBottom"]) - 44.0)
						if ys < float(t["y0"]) + float(t["H"]) * 0.18:
							continue
						var r0: float = trunk_r(t, ys)
						var s_p := Vector3(float(t["x"]) + c2 * (r0 - 1.0), ys, float(t["z"]) + s2 * (r0 - 1.0))
						var e_p := Vector3(sx_w, ye, sz_w)
						var c1 := Vector3(float(t["x"]) + c2 * (r0 + d * 0.45), ys + (ye - ys) * 0.10, float(t["z"]) + s2 * (r0 + d * 0.45))
						var c2p := Vector3(sx_w - ca * d * 0.16, ye - (ye - ys) * 0.30, sz_w - sa * d * 0.16)
						var rb_u: float = clampf(3.0 + d * 0.018, 3.2, 8.0)
						var rs_u: float = maxf(1.7, float(sat["R"]) * 0.15)
						for i: int in range(11):
							var tf: float = float(i) / 10.0
							var bp: Vector3 = _bz3(s_p, c1, c2p, e_p, tf)
							pts.append(Vector4(bp.x, bp.y, bp.z, lerpf(rb_u, rs_u, pow(tf, 0.85))))
						pts.append(Vector4(sx_w + ca * 9.0, ye + 3.0, sz_w + sa * 9.0, rs_u * 0.65))
						pts.append(Vector4(sx_w + ca * 17.0, ye + 11.0, sz_w + sa * 17.0, 0.50))
					else:
						var y_over: float = float(sat["y"]) + _rr(24.0, 32.0) + float(attempt) * 4.0
						var mp_y: float = float(plats[t_pid]["y"]) + 27.0 if t_pid >= 0 else 0.0
						var ys2: float = (float(t["y0"]) + float(t["H"]) * _rr(0.80, 0.88)) if sp == 3 else maxf(y_over + d * 0.10, mp_y)
						if int(t["id"]) == 0 and ys2 > float(council_plat["yBottom"]) - 24.0 and ys2 < float(council_plat["y"]) + 44.0:
							ys2 = float(crown_plat["y"]) + _rr(27.0, 36.0)
						if ys2 > crown_top:
							continue
						var r02: float = trunk_r(t, ys2)
						var s_p2 := Vector3(float(t["x"]) + c2 * (r02 - 1.0), ys2, float(t["z"]) + s2 * (r02 - 1.0))
						var e_p2 := Vector3(sx_w + ca * 14.0, y_over - 5.0, sz_w + sa * 14.0)
						var c12 := Vector3(float(t["x"]) + c2 * (r02 + d * 0.40), ys2 + maxf(6.0, d * 0.10), float(t["z"]) + s2 * (r02 + d * 0.40))
						var c22 := Vector3(sx_w - ca * d * 0.22, y_over + 6.0, sz_w - sa * d * 0.22)
						var rb2: float = clampf(2.8 + d * 0.016, 3.0, 7.0)
						for i: int in range(11):
							var tf2: float = float(i) / 10.0
							var bp2: Vector3 = _bz3(s_p2, c12, c22, e_p2, tf2)
							pts.append(Vector4(bp2.x, bp2.y, bp2.z, lerpf(rb2, 0.90, pow(tf2, 0.80))))
						sup_pts = [
							Vector3(pts[8].x, pts[8].y - pts[8].w * 0.7, pts[8].z),
							Vector3(pts[9].x, pts[9].y - pts[9].w * 0.7, pts[9].z),
						]
					if _limb_fouls(pts, int(sat["id"])):
						continue
					var br_id: int = branches.size()
					branches.append({"id": br_id, "tree_id": int(t["id"]), "kind": mode_s, "pts": pts, "sat_id": int(sat["id"])})
					sat["support"] = mode_s
					sat["sup_tree_id"] = int(t["id"])
					sat["sup_branch_id"] = br_id
					sat["sup_pts"] = sup_pts
					done = true
					break
		_clear_huts(sat)          # (now that its bough and its ropes are known)


# ---------------------------------------------------------------------------
# 6. Helical Trunk Spirals, Multi-Stop Working Baobab Lifts & Council Stair
# ---------------------------------------------------------------------------
func helix_point(sp: Dictionary, t: float) -> Dictionary:
	var tr: Dictionary = trees[int(sp["tree_id"])]
	var y: float = lerpf(float(sp["y0"]), float(sp["y1"]), t)
	var a: float = float(sp["a0"]) + float(sp["dir"]) * float(sp["turns"]) * TAU * t
	var r: float = trunk_r(tr, y) + float(sp["off"])
	return {
		"x": float(tr["x"]) + cos(a) * r,
		"y": y,
		"z": float(tr["z"]) + sin(a) * r,
		"a": a,
		"r": r,
	}


func _build_spirals_and_lifts() -> void:
	spirals.clear()
	lifts.clear()
	ladders.clear()

	var gate_plat_names: Array[String] = ["Northwest Gate", "South Gate", "East Gate"]
	var t_c: Dictionary = trees[0]
	for gi: int in range(gate_plat_names.size()):
		var gp: Dictionary = plat_by_name[gate_plat_names[gi]]
		var tr: Dictionary = trees[int(gp["tree_id"])]
		var ground_y: float = float(tr["y0"]) + 1.5
		var y_bot: float = ground_y + _rr(31.5, 35.5)
		var levels: Array = gp["levels"]
		var k_low: int = levels.size() - 1
		var y_top: float = float((levels[k_low] as Dictionary)["y"])
		var dir_f: float = 1.0 if (gi % 2 == 1) else -1.0
		var bay0_ang: float = float(((gp["bays"] as Array)[0] as Dictionary)["ang"])
		var a_end: float = float(stair_of(gp, bay0_ang, k_low - 1)["angB"])
		var want_a: float = atan2(float(t_c["z"]) - float(tr["z"]), float(t_c["x"]) - float(tr["x"])) + PI
		var fr: float = fposmod((dir_f * (a_end - want_a)) / TAU, 1.0)
		var turns: float = 2.0 + fr
		var a0: float = a_end - dir_f * turns * TAU

		var sp := {
			"id": spirals.size(),
			"kind": "gate",
			"tree_id": int(tr["id"]),
			"plat_id": int(gp["id"]),
			"y0": y_bot, "y1": y_top,
			"turns": turns, "dir": dir_f, "a0": a0,
			"off": 3.2, "w": 5.2,
		}
		gp["gatePassage"] = {"ang": a_end, "r0": trunk_r(tr, y_top) + 1.0, "y": y_top, "lvl": k_low}

		var p0: Dictionary = helix_point(sp, 0.0)
		var lift_r: float = maxf(float(p0["r"]) + 12.5, maxf(float(gp["R"]) + 5.8, trunk_r(tr, ground_y) * 1.32 + 7.5))
		var land_r: float = (lift_r - float(p0["r"])) * 0.5 + 3.5
		var land_c: float = lift_r - land_r - 1.6
		sp["landing"] = {
			"x": float(tr["x"]) + cos(a0) * land_c,
			"y": y_bot,
			"z": float(tr["z"]) + sin(a0) * land_c,
			"a": a0,
			"r": land_r,
		}
		spirals.append(sp)
		gp["spiral_id"] = int(sp["id"])

		# Multi-stop Longcrawler Trunk Lift: stops at Ground Yard (`y0`), Ramp Landing (`yBot`), and Top Gate Deck (`gp.y`)!
		var lx: float = float(tr["x"]) + cos(a0) * lift_r
		var lz: float = float(tr["z"]) + sin(a0) * lift_r
		var pad_y: float = _add_flat_pad(lx, lz, 26.0, 26.0, 14.0)
		var y_ground_stop: float = pad_y + 0.40
		lifts.append({
			"id": lifts.size(),
			"name": "%s Baobab Lift" % str(gp["name"]),
			"plat_id": int(gp["id"]),
			"tree_id": int(tr["id"]),
			"x": lx, "z": lz,
			"a": a0,
			"y0": y_ground_stop,
			"y_mid": y_bot,
			"y_top": float(gp["y"]),
			"stops": [
				{"y": y_ground_stop, "label": "Ground Freight Yard"},
				{"y": y_bot,         "label": "Spiral Ramp Jetty"},
				{"y": float(gp["y"]),"label": "%s Promenade" % str(gp["name"])},
			],
		})

		for sg: float in [-1.0, 1.0]:
			var la: float = a0 + sg * 0.20
			var ldx: float = float(tr["x"]) + cos(la) * (lift_r - 4.0)
			var ldz: float = float(tr["z"]) + sin(la) * (lift_r - 4.0)
			ladders.append({
				"plat_id": int(gp["id"]),
				"x": ldx, "z": ldz,
				"y0": terrain_h(ldx, ldz),
				"y1": y_bot,
			})

	# Council Stair spiraling up the central Ironbark from Mav's Crown (`y = 205`) to Council Chamber (`y = 269`)
	var c_bay0_ang: float = float(((crown_plat["bays"] as Array)[0] as Dictionary)["ang"])
	var c_sp := {
		"id": spirals.size(),
		"kind": "council",
		"tree_id": 0,
		"plat_id": int(council_plat["id"]),
		"from_plat_id": int(crown_plat["id"]),
		"y0": float(crown_plat["y"]),
		"y1": float(council_plat["y"]),
		"turns": 1.35, "dir": 1.0,
		"a0": c_bay0_ang + 0.50,
		"off": 2.6, "w": 3.8,
	}
	spirals.append(c_sp)
	council_plat["spiral_id"] = int(c_sp["id"])
	var door_angs: Array[float] = []
	for hd: int in range(4):
		door_angs.append(float(c_sp["a0"]) + float(hd) * TAU / 4.0 + 0.60)
	council_plat["hall"] = {
		"r0": float(council_plat["rt"]) + 10.5,
		"r1": float(council_plat["R"]) - 5.5,
		"doors": door_angs,
	}

	# Usable Nomad Moot Envoy Lift connecting Riders' Rest (`+192 m`) <-> Roost Gallery <-> Nomad Moot Campground (`Maab-Nda Khaan-Kamp`)!
	if plat_by_name.has("Riders' Rest"):
		var rr_plat: Dictionary = plat_by_name["Riders' Rest"]
		var rr_x: float = float(rr_plat["x"])
		var rr_z: float = float(rr_plat["z"])
		var rr_r: float = float(rr_plat["R"])
		var base_nm_a: float = atan2(_nomad_pad_xz.y - rr_z, _nomad_pad_xz.x - rr_x)
		var best_nm_a: float = base_nm_a
		for step_nm: int in range(19):
			var cand_a: float = base_nm_a + (0.0 if step_nm == 0 else (0.07 * ceilf(float(step_nm) * 0.5) * (1.0 if step_nm % 2 == 1 else -1.0)))
			var ok_nm: bool = true
			for hv_nm: Variant in rr_plat["heads"]:
				if ang_dist(cand_a, float((hv_nm as Dictionary)["ang"])) < 0.16:
					ok_nm = false
					break
			if ok_nm:
				for bv_nm: Variant in rr_plat["bays"]:
					if ang_dist(cand_a, float((bv_nm as Dictionary)["ang"])) < 0.16:
						ok_nm = false
						break
			if ok_nm:
				best_nm_a = cand_a
				break
		# Open a clean radial boarding avenue through `rr_plat["slots"]` to the Nomad Moot Lift landing
		var kept_slots: Array = []
		for sl_nm_v: Variant in rr_plat["slots"]:
			var sl_nm: Dictionary = sl_nm_v
			var sl_am: float = 0.5 * (float(sl_nm["a0"]) + float(sl_nm["a1"]))
			if ang_dist(sl_am, best_nm_a) < 5.6 / rr_r:
				continue
			kept_slots.append(sl_nm)
		rr_plat["slots"] = kept_slots

		var lift_r_nm: float = rr_r + 5.8
		var lx_nm: float = rr_x + cos(best_nm_a) * lift_r_nm
		var lz_nm: float = rr_z + sin(best_nm_a) * lift_r_nm
		var pad_nm_y: float = _add_flat_pad(lx_nm, lz_nm, 20.0, 20.0, 12.0, raw_terrain_h(_nomad_pad_xz.x, _nomad_pad_xz.y, true))
		var y_ground_nm: float = pad_nm_y + 0.40
		var rr_levels: Array = rr_plat["levels"]
		var rr_low_lv: Dictionary = rr_levels[rr_levels.size() - 1]
		var y_mid_nm: float = float(rr_low_lv["y"])
		lifts.append({
			"id": lifts.size(),
			"name": "Nomad Moot Envoy Lift",
			"is_nomad_lift": true,
			"connect_mid_plat": true,
			"plat_id": int(rr_plat["id"]),
			"tree_id": int(rr_plat["tree_id"]),
			"x": lx_nm, "z": lz_nm,
			"a": best_nm_a,
			"y0": y_ground_nm,
			"y_mid": y_mid_nm,
			"y_top": float(rr_plat["y"]),
			"stops": [
				{"y": y_ground_nm,        "label": "Nomad Moot Campground"},
				{"y": y_mid_nm,           "label": "Riders' Rest Roost Gallery"},
				{"y": float(rr_plat["y"]),"label": "Riders' Rest Canopy Promenade"},
			],
		})


# ---------------------------------------------------------------------------
# 7. Flyer Roost Bays (`554` Bays Centered Between Gallery Posts)
# ---------------------------------------------------------------------------
func _build_roosts() -> void:
	roosts.clear()
	for p: Dictionary in plats:
		var is_main: bool = bool(p.get("main", false))
		var sx: float = float(p["sx"])
		var sz: float = float(p["sz"])
		for lv_v: Variant in p["levels"]:
			var lv: Dictionary = lv_v
			var lkind: String = str(lv["kind"])
			if lkind != "roost" and lkind != "hangar":
				continue
			var rout: float = float(lv["Rout"])
			var r: float = rout - 1.2
			var step_m: float = 15.0 if lkind == "hangar" else 10.5
			var n: int = maxi(1, int(floorf(TAU * r * (sx + sz) * 0.5 / step_m)))
			if not is_main:
				n = mini(n, 2)
			var np: int = int(roundf(TAU * rout / 5.2)) if is_main else maxi(6, int(roundf(TAU * rout / 3.4)))
			var step_a: float = TAU / float(np)
			for i: int in range(n):
				var a: float = roundf((float(i) + 0.5) / float(n) * TAU / step_a) * step_a
				var skip: bool = false
				for bv: Variant in p["bays"]:
					if ang_dist(float((bv as Dictionary)["ang"]), a) < (LANE_W + 2.0) / r:
						skip = true
						break
				if not skip:
					for lf_chk: Dictionary in lifts:
						if int(lf_chk["plat_id"]) == int(p["id"]) and ang_dist(float(lf_chk["a"]), a) < 5.5 / r:
							skip = true
							break
				if skip:
					continue
				var xz: Vector2 = plat_xz(p, r, a)
				var od: Vector2 = plat_out_dir(p, a)
				var lip_l: float = 3.8 if lkind == "hangar" else (3.3 if is_main else 2.2)
				roosts.append({
					"id": roosts.size(),
					"plat_id": int(p["id"]),
					"lvl": int(lv["k"]),
					"ang": a,
					"x": xz.x, "y": float(lv["y"]), "z": xz.y,
					"ox": od.x, "oz": od.y,
					"H": float(lv["H"]),
					"big": lkind == "hangar",
					"lip_l": lip_l,
					"tribe": str(p.get("tribe", "wingclaw")),
				})


# ---------------------------------------------------------------------------
# 8. Ground Precincts, Seasonal `KCAMP` Clan Grounds & Yuni Geomancer Enclave
# ---------------------------------------------------------------------------
func _build_ground_precincts_and_camps() -> void:
	var nq: Vector2 = ferry_crossing["north_quay"] as Vector2
	var sq: Vector2 = ferry_crossing["south_quay"] as Vector2

	ground_precincts = [
		{
			"id": "mr_river_landing",
			"name": "Béesh Baatar River Landing & Canoe Shed",
			"tlaai": "Béesh Baatar Boda-Yarda",
			"pos": Vector3(nq.x, terrain_h(nq.x, nq.y - 18.0), nq.y - 18.0),
			"south_pos": Vector3(sq.x, terrain_h(sq.x, sq.y + 14.0), sq.y + 14.0),
			"buildings": [
				{"proto": "br_bldg_river_landing#0", "offset": Vector3(-14.0, 0.0, 6.0), "yaw": PI},
				{"proto": "br_bldg_canoe_shed#0",    "offset": Vector3(16.0, 0.0, 4.0),  "yaw": PI},
				{"proto": "br_bldg_butcher#0",       "offset": Vector3(-18.0, 0.0, -14.0),"yaw": 0.25},
				{"proto": "br_bldg_storehouse#0",    "offset": Vector3(18.0, 0.0, -14.0), "yaw": -0.20},
			],
		},
		{
			"id": "mr_fungus_hollow",
			"name": "Bioluminescent Glow-Fungus & Alecap House",
			"tlaai": "Naat' Lamba-Khaus",
			"pos": Vector3(-210.0, terrain_h(-210.0, -115.0), -115.0),
			"buildings": [
				{"proto": "br_bldg_fungus_house#0", "offset": Vector3(-10.0, 0.0, 0.0), "yaw": 0.4},
				{"proto": "br_bldg_fungus_house#0", "offset": Vector3(12.0, 0.0, 4.0),  "yaw": -0.6},
			],
		},
		{
			"id": "mr_east_works",
			"name": "Cataract Tannery, Bakehouse & Beast-Mill",
			"tlaai": "Shit-Khaus & Mamuł-Mil",
			"pos": Vector3(440.0, terrain_h(440.0, -135.0), -135.0),
			"buildings": [
				{"proto": "br_bldg_tannery#0",   "offset": Vector3(-22.0, 0.0, -8.0), "yaw": 0.2},
				{"proto": "br_bldg_bakehouse#0", "offset": Vector3(4.0, 0.0, -12.0),  "yaw": 0.0},
				{"proto": "br_bldg_mill#0",      "offset": Vector3(24.0, 0.0, -4.0),  "yaw": -0.4},
				{"proto": "br_bldg_granary#0",   "offset": Vector3(8.0, 0.0, 14.0),   "yaw": PI},
			],
		},
		{
			"id": "mr_sanctuary_lore",
			"name": "Green Silence Shrine, Healer & Lore-House",
			"tlaai": "Tł'aai Skuul & K'etsaal Khaus",
			"pos": Vector3(-140.0, terrain_h(-140.0, -430.0), -430.0),
			"buildings": [
				{"proto": "br_bldg_temple#0", "offset": Vector3(0.0, 0.0, -16.0),  "yaw": 0.0},
				{"proto": "br_bldg_healer#0", "offset": Vector3(-22.0, 0.0, 8.0),  "yaw": 0.55},
				{"proto": "br_bldg_school#0", "offset": Vector3(22.0, 0.0, 8.0),   "yaw": -0.55},
			],
		},
		{
			"id": "mr_ground_stables",
			"name": "South-Root Mount Yard (Raptors, Staghorns & Threehorns)",
			"tlaai": "Bii-Yarda Araptar & Istagkhon",
			"pos": Vector3(65.0, terrain_h(65.0, 450.0), 450.0),
			"buildings": [
				{"proto": "br_bldg_raptor_stable#0", "offset": Vector3(-20.0, 0.0, -8.0), "yaw": 0.2},
				{"proto": "br_bldg_beetle_pen#0",    "offset": Vector3(20.0, 0.0, -8.0),  "yaw": -0.2},
				{"proto": "br_bldg_great_byre#0",    "offset": Vector3(0.0, 0.0, 16.0),   "yaw": PI},
			],
		},
		# Queue 3 `magistrate_court`: the Free-Soil Sanctuary Moot Court (Rulings #78, #98, #110), nullifying debt-peonage and
		# foreign slavery warrants for those who reach the Refuge; the Confederacy's own council tent in its clearing
		{
			"id": "mr_free_soil_moot",
			"name": "Free-Soil Sanctuary Moot Court & Warrant-Nullification Clearing",
			"tlaai": "Bii-Nda Tł'aai Moot",
			"venue": "magistrate_court",
			"pos": Vector3(-153.5, terrain_h(-153.5, -267.7), -267.7),
			"buildings": [
				{"proto": "br_tent_council#0", "offset": Vector3(0.0, 0.0, 0.0), "yaw": -1.79}, # its front to the forest road
			],
		},
		# Queue 3 `transshipment_yard`: the 1.92 atm Longcrawler caravan staging (Ruling #106), where the valley's millipede
		# strings hand their freight on, outside the East Gate Baobab's toll yard toward (1053, 836)
		{
			"id": "mr_transship_staging",
			"name": "Longcrawler Caravan Moot Transshipment Staging",
			"tlaai": "Lǫtł'oolar Khaan-Yarda",
			"venue": "transshipment_yard",
			"pos": Vector3(880.0, terrain_h(880.0, -150.0), -150.0),
			"buildings": [
				{"proto": "br_bldg_beast_stage#0", "offset": Vector3(0.0, 0.0, 0.0), "yaw": -PI * 0.5},
			],
		},
	]

	# Add Gate Yard buildings at the 3 Gate Baobab Lifts (skipping Nomad Moot Envoy Lift so the Moot Campground stays open!)
	for lf: Dictionary in lifts:
		if bool(lf.get("is_nomad_lift", false)):
			continue
		var lx: float = float(lf["x"])
		var lz: float = float(lf["z"])
		var la: float = float(lf["a"])
		var fwd := Vector2(cos(la), sin(la))
		var side := Vector2(-fwd.y, fwd.x)
		var yard_c: Vector2 = Vector2(lx, lz) + fwd * 14.0
		ground_precincts.append({
			"id": "mr_gate_yard_%d" % int(lf["id"]),
			"name": "%s Toll & Capstan Yard" % str(lf["name"]),
			"tlaai": "Lǫtł'oolar Port'a %d" % (int(lf["id"]) + 1),
			"pos": Vector3(yard_c.x, terrain_h(yard_c.x, yard_c.y), yard_c.y),
			"lift_id": int(lf["id"]),
			"buildings": [
				{"proto": "br_bldg_toll_house#0",   "offset": Vector3(side.x * 15.0, 0.0, side.y * 15.0),   "yaw": atan2(-side.x, -side.y)},
				{"proto": "br_bldg_hauling_yard#0", "offset": Vector3(-side.x * 16.0, 0.0, -side.y * 16.0), "yaw": atan2(side.x, side.y)},
			],
		})

	clan_camps = [
		{
			"id": "camp_longcrawler_moot",
			"name": "Longcrawler Annual Clan Moot",
			"tribe": "longcrawler",
			"tlaai": "Lǫtł'oolar Moot",
			"pos": Vector3(835.0, terrain_h(835.0, -210.0), -210.0),
			"mount_species": "br_draught_millipede",
			"tents": ["br_tent_council#0", "br_tent_chief#0", "br_tent_crawler_shed#0", "br_tent_trader#0", "br_tent_tackmaker#0", "br_tent_dome_family#0"],
		},
		{
			"id": "camp_threehorn_envoys",
			"name": "Threehorn Savannah Clan Ground",
			"tribe": "threehorn",
			"tlaai": "Łiikhon Bii-Kamp",
			"pos": Vector3(-740.0, terrain_h(-740.0, -540.0), -540.0),
			"mount_species": "br_threehorn_tricorn",
			"tents": ["br_tent_chief#0", "br_tent_corral#0", "br_tent_feed_shelter#0", "br_tent_shaman#0", "br_tent_dome_double#0"],
		},
		{
			"id": "camp_raptor_tiger_band",
			"name": "Raptor & Sabercat Raider Ground",
			"tribe": "raptor",
			"tlaai": "Araptar & Taagar Baar",
			"pos": Vector3(-160.0, terrain_h(-160.0, 760.0), 760.0),
			"mount_species": "br_ridge_raptor",
			"tents": ["br_tent_chief#0", "br_tent_kennel_row#0", "br_tent_training_yard#0", "br_tent_hidemaker#0", "br_tent_dome_family#0"],
		},
		{
			"id": "camp_mammoth_haulers",
			"name": "Mammoth Timber-Hauler Paddock",
			"tribe": "mammoth",
			"tlaai": "Mamuł Istik-Kamp",
			"pos": Vector3(490.0, terrain_h(490.0, 160.0), 160.0),
			"mount_species": "br_jungle_mammoth",
			"tents": ["br_tent_chief#0", "br_tent_mammoth_paddock#0", "br_tent_smithy#0", "br_tent_dome_double#0"],
		},
	]

	geomancer_enclave = {
		"id": "yuni_oil_mavs",
		"name": "Yuni Geomancer Licensed Oil Concession",
		"yuni_sign": "LEASE IV - BEESH BAATAR",
		"pos": Vector3(-1060.0, terrain_h(-1060.0, -110.0), -110.0),
		"half_extents": Vector2(58.0, 44.0),
		"royalty_share": 0.10,
		"local_oil_discount": 0.20,
	}

	var nc_y: float = terrain_h(_nomad_pad_xz.x, _nomad_pad_xz.y)
	var nc_center := Vector3(_nomad_pad_xz.x, nc_y, _nomad_pad_xz.y)
	var nc_pads: Array[Dictionary] = []
	var pad_angles: Array[float] = [-1.85, -0.92, -0.02, 0.88, 1.78, 2.68]
	for pi_nc: int in range(6):
		var pa_nc: float = pad_angles[pi_nc]
		var px_nc: float = nc_center.x + cos(pa_nc) * 28.0
		var pz_nc: float = nc_center.z + sin(pa_nc) * 28.0
		var py_nc: float = terrain_h(px_nc, pz_nc)
		var pyaw_nc: float = atan2(nc_center.x - px_nc, nc_center.z - pz_nc)
		# The tether: beside the camp. Whichever band comes, its beast has all its room there (KTownStanding.MOUNT): no tent, fire or cargo, no other
		# camp, no road and no way in reaches into it (tests/tied_beasts_test.gd)
		var tie_nc: Vector3 = Vector3(px_nc, py_nc, pz_nc) + Vector3(12.0, 0.0, -4.5).rotated(Vector3.UP, pyaw_nc)
		tie_nc.y = terrain_h(tie_nc.x, tie_nc.z)
		# The way in: round the outside of the camps, by the east and the south (the lift stands in the west), and in behind the band's own pad
		var way_nc := PackedVector2Array([Vector2(490.0, 160.0), Vector2(lerpf(490.0, nc_center.x, 0.52), lerpf(160.0, nc_center.z, 0.48))])
		var turn_nc: float = 0.33          # (where a straight way from that bend touches a circle 46 m out)
		while turn_nc < pa_nc - 0.1:
			way_nc.append(Vector2(nc_center.x + cos(turn_nc) * 46.0, nc_center.z + sin(turn_nc) * 46.0))
			turn_nc += 0.3
		way_nc.append(Vector2(nc_center.x + cos(pa_nc) * 46.0, nc_center.z + sin(pa_nc) * 46.0))
		way_nc.append(Vector2(px_nc, pz_nc))
		way_nc.append(Vector2(tie_nc.x, tie_nc.z))
		nc_pads.append({
			"idx": pi_nc,
			"pos": Vector3(px_nc, py_nc, pz_nc),
			"yaw": pyaw_nc,
			"tether": tie_nc,
			"approach": way_nc,
		})
	nomad_campground = {
		"id": "nomad_moot_campground",
		"name": "Nomadic Clan-Moot & Envoy Campground",
		"tlaai": "Maab-Nda Khaan-Kamp",
		"pos": nc_center,
		"radius": 48.0,
		"envoy_pos": Vector3(nc_center.x - 13.5, terrain_h(nc_center.x - 13.5, nc_center.z - 14.0), nc_center.z - 14.0),
		"pads": nc_pads,
	}

	# 10 Canopy Flyer-Band Camp Berths on smaller accessory platforms (`sat_plats`) paired with Main-Platform Hangar/Roost Bays!
	flyer_camp_berths.clear()
	var sat_cands: Array[Dictionary] = []
	for sp_fb: Dictionary in sat_plats:
		var sp_use: String = str(sp_fb.get("use", "homes"))
		var sp_r: float = float(sp_fb["R"])
		if sp_use != "farm" and sp_r >= 14.0:
			var pref_bonus: float = 6.0 if sp_use == "waypost" else (3.0 if sp_use == "mixed" else 0.0)
			sat_cands.append({"plat": sp_fb, "score": sp_r + pref_bonus})
	sat_cands.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))

	var used_roosts: Dictionary = {}
	var chosen_sat_xz: Array[Vector2] = []
	for sc_d: Dictionary in sat_cands:
		if flyer_camp_berths.size() >= 10:
			break
		var sp_c: Dictionary = sc_d["plat"]
		var sp_xz := Vector2(float(sp_c["x"]), float(sp_c["z"]))
		var too_close: bool = false
		for ex_xz: Vector2 in chosen_sat_xz:
			if sp_xz.distance_to(ex_xz) < 75.0 and flyer_camp_berths.size() < 7:
				too_close = true
				break
		if too_close:
			continue
		chosen_sat_xz.append(sp_xz)
		# Reserve accessory platform deck as an open flyer-camp waypost (no garden crop boxes overlapping tents!)
		sp_c["use"] = "waypost"

		# Pick angle on accessory platform deck with maximum clearance from bridgeheads & huts
		var best_ang: float = 0.0
		var best_clr: float = -1.0
		for ai_fb: int in range(36):
			var ta_fb: float = float(ai_fb) / 36.0 * TAU
			var min_da: float = TAU
			for hv_fb: Variant in sp_c["heads"]:
				min_da = minf(min_da, ang_dist(float((hv_fb as Dictionary)["ang"]), ta_fb))
			for sub_fb: Variant in sp_c["subs"]:
				min_da = minf(min_da, ang_dist(float((sub_fb as Dictionary)["ang"]), ta_fb))
			if min_da > best_clr:
				best_clr = min_da
				best_ang = ta_fb

		var pr_c: float = float(sp_c["R"])
		var r_camp: float = clampf(pr_c * 0.50, float(sp_c["rt"]) + 2.8, maxf(float(sp_c["rt"]) + 3.2, pr_c - 4.4))
		var camp_xz: Vector2 = plat_xz(sp_c, r_camp, best_ang)
		var camp_p := Vector3(camp_xz.x, float(sp_c["y"]), camp_xz.y)
		var camp_yaw: float = atan2(float(sp_c["x"]) - camp_xz.x, float(sp_c["z"]) - camp_xz.y)

		# Pair with nearest unused main-platform Hangar / Roost Bay (`roosts`)
		var best_ri: int = 0
		var best_rd: float = 1e12
		for ri_fb: int in range(roosts.size()):
			if used_roosts.has(ri_fb):
				continue
			var rst_c: Dictionary = roosts[ri_fb]
			var rp_c := Vector3(float(rst_c["x"]), float(rst_c["y"]), float(rst_c["z"]))
			var d_rst: float = camp_p.distance_to(rp_c)
			if d_rst < best_rd:
				best_rd = d_rst
				best_ri = ri_fb
		used_roosts[best_ri] = true
		var rst_pick: Dictionary = roosts[best_ri] if not roosts.is_empty() else {"x": camp_p.x + 18.0, "y": camp_p.y, "z": camp_p.z, "ox": 1.0, "oz": 0.0, "lip_l": 3.5, "plat_id": int(sp_c["id"])}
		var out_h := Vector3(float(rst_pick["ox"]), 0.0, float(rst_pick["oz"])).normalized()
		var bay_p := Vector3(float(rst_pick["x"]), float(rst_pick["y"]) + 0.06, float(rst_pick["z"]))
		var lip_p: Vector3 = bay_p + out_h * (float(rst_pick.get("lip_l", 3.4)) - 0.35)

		flyer_camp_berths.append({
			"idx": flyer_camp_berths.size(),
			"sat_plat_id": int(sp_c["id"]),
			"sat_plat_name": str(sp_c["name"]),
			"sat_radius": pr_c,
			"pos": camp_p,
			"yaw": camp_yaw,
			"hangar_roost_id": best_ri,
			"hangar_plat_id": int(rst_pick.get("plat_id", int(sp_c["id"]))),
			"hangar_bay_pos": bay_p,
			"hangar_lip_pos": lip_p,
			"hangar_out_v": out_h,
		})
	var s_iz_q: float = _arc_at_x(-875.0)
	var wl_iz_q: float = river_level(s_iz_q)
	var rl_iz_q: Dictionary = river_at(s_iz_q)
	var hw_iz_q: float = river_half_at(s_iz_q)
	var coterie_quay_pos := Vector3(-875.0, wl_iz_q + 1.55, float(rl_iz_q["z"]) - hw_iz_q - 2.0)

	var s_oil_q: float = _arc_at_x(-1060.0)
	var wl_oil_q: float = river_level(s_oil_q)
	var rl_oil_q: Dictionary = river_at(s_oil_q)
	var hw_oil_q: float = river_half_at(s_oil_q)
	var oil_jetty_pos := Vector3(-1060.0, wl_oil_q + 1.55, float(rl_oil_q["z"]) - hw_oil_q - 2.0)

	var s_wp_q: float = _arc_at_x(-525.0)
	var wl_wp_q: float = river_level(s_wp_q)
	var rl_wp_q: Dictionary = river_at(s_wp_q)
	var hw_wp_q: float = river_half_at(s_wp_q)
	var west_portage_pos := Vector3(-525.0, wl_wp_q + 1.65, float(rl_wp_q["z"]) - hw_wp_q - 2.0)

	var river_wps := PackedVector3Array()
	var xs_canoe: Array[float] = [-1480.0, -1310.0, -1160.0, -1060.0, -965.0, -875.0, -780.0, -650.0, -525.0]
	for xc: float in xs_canoe:
		var sc_w: float = _arc_at_x(xc)
		var rlc: Dictionary = river_at(sc_w)
		river_wps.append(Vector3(float(rlc["x"]), river_level(sc_w), float(rlc["z"])))

	izani_village = {
		"id": "izani_coterie_village",
		"name": "Mav's Coterie — Izani-Quetzal Palisaded Village & Quay",
		"tlaai": "K'etsaal-Iziz Kįį",
		"population": 400,
		"pos": Vector3(-875.0, terrain_h(-875.0, -92.0), -92.0),
		"half_extents": Vector2(56.0, 42.0),
		"orchard_pos": Vector3(-875.0, terrain_h(-875.0, -184.0), -184.0),
		"orchard_half": Vector2(62.0, 32.0),
		"quay_pos": coterie_quay_pos,
		"water_y": wl_iz_q,
	}
	river_quays = {
		"coterie_quay": coterie_quay_pos,
		"oil_jetty": oil_jetty_pos,
		"west_portage": west_portage_pos,
		"water_y": wl_iz_q,
		"canoe_waypoints": river_wps,
	}

	# The roads of the forest floor. Their caravans' beasts are 3 m wide and stop for nobody, so the middle of a road keeps 3 m or more from every
	# house, tent, fence, trunk, giant root and shore, and no road ends on another (tests/town_seats_test.gd goes along them with the caravans).
	#   "stops"  the points that are places of the path graph (all of them where it is left out); the others are only bends
	#   "foot"   from this point on it is a way for people (0: a street, no caravan and no highway)
	#   "steps"  up to this point it is for people alone, a flight of steps (Pinnacle Rock) or a yard: the caravan turns round there
	ground_trails = [
		# the door of the oil yard's bunkhouse (a caravan turns at the next point, in the yard's corner) -> the yard's gate -> under the coterie's palisade
		# to its quay -> the west portage quay -> past the NW clan camp and gate lift, round the gate tree's roots -> sanctuary, hollow, ferry landing ->
		# the works' yard -> along the shore round the east gate tree -> its lift and camp
		{"name": "North Forest Road", "steps": 1, "stops": [0, 5, 7, 12, 14, 25, 30, 33, 35, 38, 40, 43, 57, 58, 62], "pts": [
			Vector2(-1024.0, -73.0), Vector2(-1013.0, -74.0), Vector2(-1009.0, -80.0), Vector2(-1009.0, -101.0), Vector2(-1007.5, -109.5),
			Vector2(-996.0, -110.5), Vector2(-978.0, -104.0), Vector2(-943.0, -88.0), Vector2(-943.0, -60.0), Vector2(-938.0, -45.0),
			Vector2(-926.0, -38.5), Vector2(-900.0, -32.0), Vector2(-868.0, -29.5), Vector2(-560.0, -30.0), Vector2(-536.0, -31.0),
			Vector2(-525.0, -39.0), Vector2(-526.0, -51.0), Vector2(-545.0, -59.0), Vector2(-592.0, -80.0), Vector2(-744.0, -438.0),
			Vector2(-796.0, -545.0), Vector2(-797.0, -566.0), Vector2(-783.0, -622.0), Vector2(-719.0, -716.0), Vector2(-695.0, -739.0),
			Vector2(-666.0, -736.0), Vector2(-560.0, -800.0), Vector2(-480.0, -750.0), Vector2(-440.0, -640.0), Vector2(-172.0, -461.0),
			Vector2(-155.0, -435.5), Vector2(-146.5, -422.0), Vector2(-148.0, -400.0), Vector2(-175.0, -272.5), Vector2(-199.0, -146.0),
			Vector2(-196.0, -133.0), Vector2(-180.0, -124.0), Vector2(0.0, -64.0), Vector2(124.0, -64.0), Vector2(154.0, -64.0),
			Vector2(297.0, -31.0), Vector2(400.0, -129.0), Vector2(416.0, -134.0), Vector2(430.0, -135.5), Vector2(431.5, -141.0),
			Vector2(431.0, -154.0), Vector2(444.0, -158.0), Vector2(495.0, -149.0), Vector2(552.0, -137.0), Vector2(605.0, -70.0),
			Vector2(624.5, -47.5), Vector2(762.5, -69.5), Vector2(784.5, -56.5), Vector2(791.5, -57.5), Vector2(796.5, -69.5),
			Vector2(799.0, -95.0), Vector2(797.5, -115.0), Vector2(797.5, -128.0), Vector2(798.5, -160.0), Vector2(798.0, -184.0),
			Vector2(807.5, -204.0), Vector2(813.5, -207.7), Vector2(823.0, -214.5),
		]},
		# the ferry's south landing -> log bridge -> timber camp -> between the nomad moot and its lift -> stables -> the south clan camp -> south gate lift
		{"name": "South Cataract Trail", "stops": [0, 1, 4, 7, 8, 10, 17, 20], "pts": [
			Vector2(117.0, 60.0), Vector2(286.0, 92.0), Vector2(440.0, 132.0), Vector2(455.0, 143.0), Vector2(455.0, 163.0), Vector2(445.0, 200.0),
			Vector2(290.0, 337.0), Vector2(264.0, 361.0), Vector2(263.5, 389.0), Vector2(250.0, 396.0), Vector2(72.0, 417.0), Vector2(28.0, 424.0),
			Vector2(18.0, 446.0), Vector2(4.0, 466.0), Vector2(-141.0, 610.0), Vector2(-144.0, 722.0), Vector2(-131.0, 738.0), Vector2(-126.0, 753.0),
			Vector2(-117.0, 766.0), Vector2(-100.0, 768.0), Vector2(-14.0, 760.0),
		]},
		# the forest road -> past a rope ladder to the NW gate lift's inner yard -> the clan camp's gate
		{"name": "NW Envoy Spur", "stops": [0, 2, 5], "pts": [
			Vector2(-667.0, -727.0), Vector2(-676.0, -715.0), Vector2(-672.0, -706.0), Vector2(-688.0, -676.0), Vector2(-744.0, -584.0), Vector2(-746.5, -552.0),
		]},
		# the Queue 3 venues' spurs: the Free-Soil moot court off the forest road, the transshipment staging off the East Gate (the beasts stop at its front)
		{"name": "Free-Soil Moot Spur", "pts": [Vector2(-175.0, -272.5), Vector2(-153.5, -267.7)]},
		{"name": "Longcrawler Staging Spur", "stops": [0, 4], "foot": 3, "pts": [
			Vector2(808.0, -128.0), Vector2(822.0, -132.0), Vector2(840.0, -133.0), Vector2(864.0, -149.0), Vector2(880.0, -150.0),
		]},
		# the coterie's own streets: from its west gate to its middle, quay, orchard and east gate
		{"name": "Coterie Streets", "foot": 0, "pts": [
			Vector2(-934.0, -92.0), Vector2(-875.0, -92.0), Vector2(-875.0, coterie_quay_pos.z - 5.0), Vector2(-875.0, -92.0),
			Vector2(-875.0, -152.0), Vector2(-875.0, -92.0), Vector2(-815.0, -92.0),
		]},
	]


# ---------------------------------------------------------------------------
# 9. Unified 3D Navigation Graph (Canopy + Spirals + Working Lifts + Ground)
# ---------------------------------------------------------------------------
func _nav_add(pos: Vector3, plat_id: int, lvl: int, tag: String, ang: float = 0.0, r: float = 0.0) -> int:
	var id: int = nav_nodes.size()
	nav_nodes.append({"id": id, "pos": pos, "plat": plat_id, "lvl": lvl, "tag": tag, "ang": ang, "r": r})
	nav_adj.append([])
	return id


func _nav_edge(a: int, b: int, kind_s: String, bridge_id: int = -1, lift_id: int = -1) -> int:
	if a < 0 or b < 0 or a == b:
		return -1
	for eid_v: Variant in nav_adj[a]:
		var ex: Dictionary = nav_edges[int(eid_v)]
		if (int(ex["a"]) == a and int(ex["b"]) == b) or (int(ex["a"]) == b and int(ex["b"]) == a):
			return int(ex["id"])
	var pa: Vector3 = (nav_nodes[a] as Dictionary)["pos"]
	var pb: Vector3 = (nav_nodes[b] as Dictionary)["pos"]
	var eid: int = nav_edges.size()
	nav_edges.append({"id": eid, "a": a, "b": b, "len": pa.distance_to(pb), "kind": kind_s, "bridge_id": bridge_id, "lift_id": lift_id})
	(nav_adj[a] as Array).append(eid)
	(nav_adj[b] as Array).append(eid)
	return eid


## `opening`: the ring does not lead over it. (A point that is itself over it, as on the smallest platform, keeps one way: it can be reached, but no route
## goes on from there)
func _nav_ring(p: Dictionary, lvl: int, r: float, y: float, step_m: float, tag: String, opening := PackedVector2Array()) -> Array[int]:
	var pid: int = int(p["id"])
	var n: int = maxi(6, int(roundf(TAU * r / step_m)))
	var ring: Array[int] = []
	for i: int in range(n):
		var a: float = float(i) / float(n) * TAU
		var xz: Vector2 = plat_xz(p, r, a)
		ring.append(_nav_add(Vector3(xz.x, y, xz.y), pid, lvl, tag, a, r))
	for j: int in range(n):
		if not _leads_over(opening, ring[j], ring[(j + 1) % n]):
			_nav_edge(ring[j], ring[(j + 1) % n], "deck")
	for j: int in range(n):
		if (nav_adj[ring[j]] as Array).is_empty():
			_nav_edge(ring[j], ring[(j + 1) % n], "deck")
	return ring


func _leads_over(opening: PackedVector2Array, a: int, b: int) -> bool:
	if opening.is_empty():
		return false
	var pa: Vector3 = (nav_nodes[a] as Dictionary)["pos"]
	var pb: Vector3 = (nav_nodes[b] as Dictionary)["pos"]
	return not Geometry2D.intersect_polyline_with_polygon(PackedVector2Array([Vector2(pa.x, pa.z), Vector2(pb.x, pb.z)]), opening).is_empty()


## (from the point `from`: the nearest that it has a way to beside the `opening`)
func _ring_nearest(ring: Array[int], ang: float, from: int = -1, opening := PackedVector2Array()) -> int:
	var best: int = ring[0]
	var bd: float = 1e9
	for nid: int in ring:
		var d: float = ang_dist(float((nav_nodes[nid] as Dictionary)["ang"]), ang)
		if d < bd and not (from >= 0 and _leads_over(opening, from, nid)):
			bd = d
			best = nid
	return best


func _ring_insert(p: Dictionary, ring: Array[int], ang: float, lvl: int, y: float, tag: String) -> int:
	var r: float = float((nav_nodes[ring[0]] as Dictionary)["r"])
	var xz: Vector2 = plat_xz(p, r, ang)
	var nid: int = _nav_add(Vector3(xz.x, y, xz.y), int(p["id"]), lvl, tag, ang, r)
	var lo: int = ring[0]
	var hi: int = ring[ring.size() - 1]
	var dlo: float = 1e9
	var dhi: float = 1e9
	for qid: int in ring:
		var da: float = wrap_pi(float((nav_nodes[qid] as Dictionary)["ang"]) - ang)
		if da < 0.0 and -da < dlo:
			dlo = -da
			lo = qid
		elif da >= 0.0 and da < dhi:
			dhi = da
			hi = qid
	_nav_edge(nid, lo, "deck")
	_nav_edge(nid, hi, "deck")
	ring.append(nid)
	return nid


func _build_nav_graph() -> void:
	nav_nodes.clear()
	nav_edges.clear()
	nav_adj.clear()
	var rostrum: Vector3 = public_council_auditorium["rostrum_pos"]

	# 1. Platform rings, radial streets, lower galleries & stairs
	for p: Dictionary in plats:
		var pid: int = int(p["id"])
		var is_main: bool = bool(p.get("main", false))
		var is_council: bool = str(p["kind"]) == "council"
		var levels: Array = p["levels"]
		var l0: Dictionary = levels[0]
		var y0: float = float(p["y"])
		var rings_by_lvl: Dictionary = {}

		if is_main or is_council:
			var inner_r: float = float(p["rt"]) + (7.5 if is_council else 4.5)
			var outer_r: float = float(p["R"]) - float(l0["gw"]) * 0.5
			var inner_ring: Array[int] = _nav_ring(p, 0, inner_r, y0, 12.0, "trunkpath")
			var outer_ring: Array[int] = _nav_ring(p, 0, outer_r, y0, 14.0, "promenade")
			rings_by_lvl[0] = {"inner": inner_ring, "outer": outer_ring}

			for hv: Variant in p["heads"]:
				var h: Dictionary = hv
				var ha: float = float(h["ang"])
				var on_out: int = _ring_insert(p, outer_ring, ha, 0, y0, "street")
				var on_in: int = _ring_insert(p, inner_ring, ha, 0, y0, "street")
				var mid_xz: Vector2 = plat_xz(p, (inner_r + outer_r) * 0.5, ha)
				var mid_id: int = _nav_add(Vector3(mid_xz.x, y0, mid_xz.y), pid, 0, "street", ha)
				# (the council's rostrum stands in one of these streets: from that bridge one goes round it, along the promenade)
				if Geometry3D.get_closest_point_to_segment(rostrum, nav_nodes[on_out]["pos"], nav_nodes[mid_id]["pos"]).distance_to(rostrum) > 6.0:
					_nav_edge(on_out, mid_id, "deck")
				_nav_edge(mid_id, on_in, "deck")
				var hn_id: int = _nav_add(Vector3(float(h["x"]), float(h["y"]), float(h["z"])), pid, 0, "bridgehead", ha)
				_nav_edge(hn_id, on_out, "deck")
				h["nav_id"] = hn_id

			for bv: Variant in p["bays"]:
				var b: Dictionary = bv
				var ba: float = float(b["ang"])
				var ab: float = float(stair_of(p, ba, 0)["angB"]) if levels.size() > 1 else ba
				var bo: int = _ring_insert(p, outer_ring, ab, 0, y0, "street")
				var bi: int = _ring_insert(p, inner_ring, ab, 0, y0, "street")
				var bm_xz: Vector2 = plat_xz(p, (inner_r + outer_r) * 0.5, ab)
				var bm: int = _nav_add(Vector3(bm_xz.x, y0, bm_xz.y), pid, 0, "street", ab)
				_nav_edge(bm, bi, "deck")                # (not on to the promenade: the opening over the stair down lies between them)
				b["deck_outer"] = bo
				b["corridor"] = {}

			if is_council:
				var hall: Dictionary = p["hall"]
				for da: float in hall["doors"]:
					var ho: int = _ring_insert(p, outer_ring, da, 0, y0, "street")
					var hi: int = _ring_insert(p, inner_ring, da, 0, y0, "street")
					var hp: Vector2 = plat_xz(p, float(hall["r1"]), da)
					var hd_id: int = _nav_add(Vector3(hp.x, y0, hp.y), pid, 0, "door", da)
					_nav_edge(ho, hd_id, "deck")
					_nav_edge(hd_id, hi, "deck")

			for k: int in range(1, levels.size()):
				var lv: Dictionary = levels[k]
				var gr: Array[int] = _nav_ring(p, k, float(lv["Rout"]) - float(lv["gw"]) * 0.5, float(lv["y"]), 13.0, "gallery")
				rings_by_lvl[k] = {"outer": gr}

			for bv: Variant in p["bays"]:
				var b: Dictionary = bv
				var ba: float = float(b["ang"])
				for k: int in range(levels.size() - 1):
					var st: Dictionary = stair_of(p, ba, k)
					var pt_xz: Vector2 = plat_xz(p, float(st["rTop"]) + 0.6, float(st["angA"]))
					var pb_xz: Vector2 = plat_xz(p, float(st["rBot"]) - 0.6, float(st["angA"]))
					var top_id: int = _nav_add(Vector3(pt_xz.x, float(st["yTop"]), pt_xz.y), pid, k, "stairtop", float(st["angA"]))
					var bot_id: int = _nav_add(Vector3(pb_xz.x, float(st["yBot"]), pb_xz.y), pid, k + 1, "stairfoot", float(st["angA"]))
					_nav_edge(top_id, bot_id, "stair")
					if k == 0:
						_nav_edge(top_id, int(b["deck_outer"]), "deck")
					else:
						var gk_ring: Array[int] = (rings_by_lvl[k] as Dictionary)["outer"]
						_nav_edge(top_id, _ring_insert(p, gk_ring, float(st["angA"]), k, float(st["yTop"]), "gallery"), "deck")
					var pc_xz: Vector2 = plat_xz(p, float(st["rBot"]) - 0.6, float(st["angB"]))
					var cor_id: int = _nav_add(Vector3(pc_xz.x, float(st["yBot"]), pc_xz.y), pid, k + 1, "corridor", float(st["angB"]))
					_nav_edge(bot_id, cor_id, "deck")
					(b["corridor"] as Dictionary)[k + 1] = cor_id
					var gk1_ring: Array[int] = (rings_by_lvl[k + 1] as Dictionary)["outer"]
					_nav_edge(cor_id, _ring_insert(p, gk1_ring, float(st["angB"]), k + 1, float((levels[k + 1] as Dictionary)["y"]), "gallery"), "deck")
		else:
			var sring: Array[int] = _nav_ring(p, 0, maxf(2.5, float(p["R"]) * 0.62), y0, 10.0, "satdeck", small_opening(p, 0))
			rings_by_lvl[0] = {"inner": sring, "outer": sring}
			for hv: Variant in p["heads"]:
				var h: Dictionary = hv
				var on_s: int = _ring_insert(p, sring, float(h["ang"]), 0, y0, "street")
				var hn_s: int = _nav_add(Vector3(float(h["x"]), float(h["y"]), float(h["z"])), pid, 0, "bridgehead", float(h["ang"]))
				_nav_edge(hn_s, on_s, "deck")
				h["nav_id"] = hn_s
			for k2: int in range(1, levels.size()):
				var lv2: Dictionary = levels[k2]
				rings_by_lvl[k2] = {"outer": _nav_ring(p, k2, maxf(2.2, float(lv2["Rout"]) - float(lv2["gw"]) * 0.5), float(lv2["y"]), 10.0, "gallery")}
			for bv: Variant in p["bays"]:
				var ba2: float = float((bv as Dictionary)["ang"])
				var foot_id: int = -1
				for k2: int in range(levels.size() - 1):
					var st2: Dictionary = stair_of(p, ba2, k2)
					var pt2: Vector2 = plat_xz(p, float(st2["rTop"]), float(st2["angA"]))
					var pb2: Vector2 = plat_xz(p, float(st2["rBot"]), float(st2["angA"]))
					var tid2: int = _nav_add(Vector3(pt2.x, float(st2["yTop"]), pt2.y), pid, k2, "stairtop")
					var bid2: int = _nav_add(Vector3(pb2.x, float(st2["yBot"]), pb2.y), pid, k2 + 1, "stairfoot")
					_nav_edge(tid2, bid2, "stair")
					var r_top_arr: Array[int] = sring if k2 == 0 else ((rings_by_lvl[k2] as Dictionary)["outer"] as Array[int])
					var r_bot_arr: Array[int] = (rings_by_lvl[k2 + 1] as Dictionary)["outer"] as Array[int]
					_nav_edge(tid2, _ring_nearest(r_top_arr, float(st2["angA"]), tid2, small_opening(p, k2, -0.2)), "deck")          # (at its edge, or a hand's breadth over it)
					if k2 == levels.size() - 2:
						_nav_edge(bid2, _ring_nearest(r_bot_arr, float(st2["angB"])), "deck")
					_nav_edge(foot_id, tid2, "deck")          # (from the foot of a flight one goes along the side of the next opening to the head of the next flight)
					foot_id = bid2

		p["nav_rings"] = rings_by_lvl

	# 2. Rope bridges
	for br: Dictionary in bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		br["nav_edge"] = _nav_edge(int(ha["nav_id"]), int(hb["nav_id"]), "bridge", int(br["id"]))

	# 3. Helical spirals & Multi-stop Baobab Trunk Lifts
	for sp: Dictionary in spirals:
		var n_seg: int = maxi(8, int(roundf(float(sp["turns"]) * 24.0)))
		var prev_id: int = -1
		var s_nodes: Array[int] = []
		var pid_sp: int = int(sp["plat_id"])
		for i: int in range(n_seg + 1):
			var hp: Dictionary = helix_point(sp, float(i) / float(n_seg))
			var nid: int = _nav_add(Vector3(float(hp["x"]), float(hp["y"]), float(hp["z"])), pid_sp, -1, "spiral", float(hp["a"]), float(hp["r"]))
			if prev_id >= 0:
				_nav_edge(prev_id, nid, "spiral")
			prev_id = nid
			s_nodes.append(nid)
		sp["nav_nodes"] = s_nodes
		if str(sp["kind"]) == "gate":
			var gp: Dictionary = plats[pid_sp]
			var k_low: int = (gp["levels"] as Array).size() - 1
			var bay0: Dictionary = (gp["bays"] as Array)[0]
			var cor_low: int = int((bay0["corridor"] as Dictionary)[k_low])
			_nav_edge(s_nodes[n_seg], cor_low, "deck")
			var ld: Dictionary = sp["landing"]
			var ln_id: int = _nav_add(Vector3(float(ld["x"]), float(ld["y"]), float(ld["z"])), pid_sp, -1, "landing")
			_nav_edge(ln_id, s_nodes[0], "deck")
			ld["nav_id"] = ln_id
		else:
			var from_p: Dictionary = plats[int(sp["from_plat_id"])]
			var to_p: Dictionary = plats[pid_sp]
			var in_from: Array[int] = ((from_p["nav_rings"] as Dictionary)[0] as Dictionary)["inner"]
			var in_to: Array[int] = ((to_p["nav_rings"] as Dictionary)[0] as Dictionary)["inner"]
			var p_bot: Vector3 = (nav_nodes[s_nodes[0]] as Dictionary)["pos"]
			var p_top: Vector3 = (nav_nodes[s_nodes[n_seg]] as Dictionary)["pos"]
			_nav_edge(s_nodes[0], _ring_nearest(in_from, plat_angle_to(from_p, p_bot.x, p_bot.z)), "deck")
			_nav_edge(s_nodes[n_seg], _ring_nearest(in_to, plat_angle_to(to_p, p_top.x, p_top.z)), "deck")

	# Working Trunk & Envoy Lifts: link Ground Yard / Nomad Moot <-> Mid Landing / Gallery <-> Top Promenade
	var lift_ground_nodes: Dictionary = {}
	for lf: Dictionary in lifts:
		var lfid: int = int(lf["id"])
		var gp: Dictionary = plats[int(lf["plat_id"])]
		var g_id: int = _nav_add(Vector3(float(lf["x"]), float(lf["y0"]), float(lf["z"])), -1, -2, "lift_ground")
		var out_ring: Array[int] = ((gp["nav_rings"] as Dictionary)[0] as Dictionary)["outer"]
		var t_id: int = _ring_nearest(out_ring, float(lf["a"]))
		if gp.has("spiral_id"):
			var sp: Dictionary = spirals[int(gp["spiral_id"])]
			var ld: Dictionary = sp["landing"]
			var m_id: int = int(ld["nav_id"])
			_nav_edge(g_id, m_id, "lift", -1, lfid)
			_nav_edge(m_id, t_id, "lift", -1, lfid)
		else:
			var gp_levels: Array = gp["levels"]
			var k_low_nm: int = gp_levels.size() - 1
			var low_ring_nm: Array[int] = ((gp["nav_rings"] as Dictionary)[k_low_nm] as Dictionary)["outer"]
			var m_id_nm: int = _ring_nearest(low_ring_nm, float(lf["a"]))
			_nav_edge(g_id, m_id_nm, "lift", -1, lfid)
			_nav_edge(m_id_nm, t_id, "lift", -1, lfid)
		lf["nav_ground_id"] = g_id
		lf["nav_top_id"] = t_id
		lift_ground_nodes[lfid] = g_id

	# 4. Ground trails, Log-Bridge & Rope-Ferry linking all Gate Yards, River Landing, Camps & Geomancer Enclave: first the trails' stops
	var trail_wp_ids: Array[int] = []
	var trail_stops: Array[Dictionary] = []       # of each trail: the number of a point -> its node
	for tr_d: Dictionary in ground_trails:
		var pts: Array = tr_d["pts"]
		var stop_ids := {}
		for pi_g: int in tr_d.get("stops", range(pts.size())):
			var pt: Vector2 = pts[pi_g]
			# Reuse nearby ground node within 14 m so trails stitch seamlessly into Gate Lifts & Log-Bridge
			var best_g: int = -1
			var best_d: float = 14.0
			for ex_id: int in trail_wp_ids:
				var ep: Vector3 = (nav_nodes[ex_id] as Dictionary)["pos"]
				var dd: float = Vector2(ep.x - pt.x, ep.z - pt.y).length()
				if dd < best_d:
					best_d = dd
					best_g = ex_id
			for lfid_k: Variant in lift_ground_nodes.keys():
				var lg_id: int = int(lift_ground_nodes[lfid_k])
				var lp: Vector3 = (nav_nodes[lg_id] as Dictionary)["pos"]
				var dd2: float = Vector2(lp.x - pt.x, lp.z - pt.y).length()
				if dd2 < 24.0 and dd2 < best_d:
					best_d = dd2
					best_g = lg_id
			if best_g < 0:
				best_g = _nav_add(Vector3(pt.x, terrain_h(pt.x, pt.y), pt.y), -1, -2, "ground")
				trail_wp_ids.append(best_g)
			stop_ids[pi_g] = best_g
		trail_stops.append(stop_ids)
	nav_places = nav_nodes.size()

	# ... then the ways between them, bend by bend
	for ti_g: int in range(ground_trails.size()):
		var bends: Array = ground_trails[ti_g]["pts"]
		var prev_g: int = -1
		for pi_g: int in range(bends.size()):
			var bd: Vector2 = bends[pi_g]
			var next_g: int = trail_stops[ti_g].get(pi_g, -1)
			if next_g < 0:
				next_g = _nav_add(Vector3(bd.x, terrain_h(bd.x, bd.y), bd.y), -1, -2, "bend")
			if prev_g >= 0:
				_nav_edge(prev_g, next_g, "ground")
			prev_g = next_g

	# Link North <-> South Ferry Quays across Béesh Baatar
	var fnq: Vector2 = ferry_crossing["north_quay"] as Vector2
	var fsq: Vector2 = ferry_crossing["south_quay"] as Vector2
	var fnq_id: int = nearest_nav_node(Vector3(fnq.x, terrain_h(fnq.x, fnq.y - 18.0), fnq.y - 18.0), 40.0)
	var fsq_id: int = nearest_nav_node(Vector3(fsq.x, terrain_h(fsq.x, fsq.y + 14.0), fsq.y + 14.0), 40.0)
	if fnq_id >= 0 and fsq_id >= 0:
		_nav_edge(fnq_id, fsq_id, "ferry")

	# Verify full graph connectivity from Mav's Crown plaza
	var crown_inner: Array[int] = ((crown_plat["nav_rings"] as Dictionary)[0] as Dictionary)["inner"]
	var start_nid: int = crown_inner[0]
	var visited := PackedByteArray()
	visited.resize(nav_nodes.size())
	var queue: Array[int] = [start_nid]
	visited[start_nid] = 1
	var reach_n: int = 1
	var head: int = 0
	while head < queue.size():
		var u: int = queue[head]
		head += 1
		for eid_v: Variant in nav_adj[u]:
			var ed: Dictionary = nav_edges[int(eid_v)]
			var v: int = int(ed["b"]) if int(ed["a"]) == u else int(ed["a"])
			if visited[v] == 0:
				visited[v] = 1
				reach_n += 1
				queue.append(v)
	nav_reachable_count = reach_n


## the points of a ground trail that its caravans go along, fewer than two where it is a street for people
func beasts_way(trail: Dictionary) -> Array:
	var pts: Array = trail["pts"]
	return pts.slice(int(trail.get("steps", 0)), int(trail.get("foot", pts.size())) + 1)


func nearest_nav_node(world_pos: Vector3, max_dist: float = 1e9) -> int:
	var best_id: int = -1
	var best_d2: float = max_dist * max_dist
	for nd: Dictionary in nav_nodes:
		var d2: float = (nd["pos"] as Vector3).distance_squared_to(world_pos)
		if d2 < best_d2:
			best_d2 = d2
			best_id = int(nd["id"])
	return best_id


## A* shortest 3D path on the unified canopy + trunk-lift + forest-floor graph
func find_nav_path(from_id: int, to_id: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	if from_id < 0 or to_id < 0 or from_id >= nav_nodes.size() or to_id >= nav_nodes.size():
		return out
	if from_id == to_id:
		out.append((nav_nodes[from_id] as Dictionary)["pos"] as Vector3)
		return out

	var goal_p: Vector3 = (nav_nodes[to_id] as Dictionary)["pos"]
	var g_score := PackedFloat32Array()
	var prev_node := PackedInt32Array()
	var closed := PackedByteArray()
	g_score.resize(nav_nodes.size())
	prev_node.resize(nav_nodes.size())
	closed.resize(nav_nodes.size())
	g_score.fill(1e18)
	prev_node.fill(-1)
	g_score[from_id] = 0.0

	var open: Array[int] = [from_id]
	while not open.is_empty():
		var bi: int = 0
		var best_f: float = 1e18
		for oi: int in range(open.size()):
			var nid: int = open[oi]
			var f: float = g_score[nid] + ((nav_nodes[nid] as Dictionary)["pos"] as Vector3).distance_to(goal_p)
			if f < best_f:
				best_f = f
				bi = oi
		var cur: int = open[bi]
		open[bi] = open[open.size() - 1]
		open.pop_back()
		if cur == to_id:
			break
		if closed[cur] != 0:
			continue
		closed[cur] = 1
		for eid_v: Variant in nav_adj[cur]:
			var ed: Dictionary = nav_edges[int(eid_v)]
			var nxt: int = int(ed["b"]) if int(ed["a"]) == cur else int(ed["a"])
			if closed[nxt] != 0:
				continue
			# Lifts are fast vertical transit (`0.35x` effective distance cost)
			var w_k: float = 0.35 if str(ed["kind"]) == "lift" else 1.0
			var cand_g: float = g_score[cur] + float(ed["len"]) * w_k
			if cand_g < g_score[nxt]:
				g_score[nxt] = cand_g
				prev_node[nxt] = cur
				if not open.has(nxt):
					open.append(nxt)

	if prev_node[to_id] < 0:
		out.append((nav_nodes[from_id] as Dictionary)["pos"] as Vector3)
		out.append(goal_p)
		return out

	var rev: Array[Vector3] = []
	var walk: int = to_id
	while walk >= 0:
		rev.append((nav_nodes[walk] as Dictionary)["pos"] as Vector3)
		walk = prev_node[walk]
	for i: int in range(rev.size() - 1, -1, -1):
		out.append(rev[i])
	return out
