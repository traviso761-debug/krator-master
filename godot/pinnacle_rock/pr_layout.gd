extends "res://mavs_refuge/mr_layout.gd"
## Spatial, Tectonic 3-Tier Mesa (`Tsé-Íí'áh`), 10 Rim Fins, 16 Garden Pinnacles, Deep Root Cavern,
## Great South Stair, `4` Working Roofed & Guided-Counterweight Cliff/Garden Elevators, 6-Terrace
## Palisaded Farm Ring, 4 Clearing Hamlets (`4 × 229 = 916` pop), `18` Seasonal Beast-Rider & Flyer
## Band Berths, and Unified 100%-Connected 3D `AStar3D` Planner for Godot-Native Pinnacle Rock
## (`staiytii0y`, Scale Model 5.1 `px = 1007, py = 686`, `-1,287.0 m` ASL, `1.879 atm`, `lat = -32°`).

const PR_SITE_PX := Vector2(1007.0, 686.0)
const PR_ELEV_ASL := -1287.0
const PR_PRESSURE_ATM := 1.879
const PR_LAT_DEG := -32.0

# 3-Tier Mesa & Valley Elevations (`y = 0` datum shifted so valley knoll foot is `+28.0 m`)
const VALLEY_Y := 28.0
const MESA_RX := 330.0
const MESA_RZ := 465.0
const MESA_TOP_Y := 250.0
const GARDEN_CENTER := Vector2(0.0, 10.0)
const GARDEN_RX := 156.0
const GARDEN_RZ := 174.0
const GARDEN_TOP_Y := 305.0
const HEART_CENTER := Vector2(-4.0, 10.0)
const HEART_RX := 62.0
const HEART_RZ := 68.0
const HEART_TOP_Y := 415.0
const CAVERN_CENTER := Vector2(-132.0, -142.0)
const CAVERN_FLOOR_Y := 232.0

const PR_SPECIES := [
	{"id": 0, "name": "Ironbark",    "h_min": 185.0, "h_max": 245.0, "rb_min": 13.0, "rb_max": 16.5, "crown0": 0.50, "cr_min": 92.0,  "cr_max": 120.0},
	{"id": 1, "name": "Ghostwood",   "h_min": 175.0, "h_max": 225.0, "rb_min": 11.0, "rb_max": 13.5, "crown0": 0.46, "cr_min": 84.0,  "cr_max": 108.0},
	{"id": 2, "name": "Prism gum",   "h_min": 170.0, "h_max": 220.0, "rb_min": 12.0, "rb_max": 15.0, "crown0": 0.52, "cr_min": 96.0,  "cr_max": 125.0},
	{"id": 3, "name": "Gate baobab", "h_min": 135.0, "h_max": 165.0, "rb_min": 19.0, "rb_max": 24.0, "crown0": 0.78, "cr_min": 68.0,  "cr_max": 88.0},
]

# Pinnacle Rock spatial registries
var mesa_spurs: Array[Dictionary] = []
var rim_fins: Array[Dictionary] = []
var garden_spires: Array[Dictionary] = []
var shrine_rock: Dictionary = {}
var deep_root_cavern: Dictionary = {}
var south_stair: Dictionary = {}
var garden_stairs: Array[Dictionary] = []
var water_ponds: Array[Dictionary] = []
var brook_bridges: Array[Dictionary] = []

var assembly_hall: Dictionary = {}
var market_stall_defs: Array[Dictionary] = []
var mesa_civic_lots: Array[Dictionary] = []
var town_civic_lots: Array[Dictionary] = [] # union of mesa + garden + floor civic lots for keepouts & furnishers
var mesa_slots: Array[Dictionary] = []      # procedural double-fronted mesa houses w/ warm occupancy windows
var garden_lots: Array[Dictionary] = []
var rock_cut_facades: Array[Dictionary] = []

var floor_terraces: Array[Dictionary] = []
var floor_palisade_gates: Array[Dictionary] = []
var floor_watch_posts: Array[Dictionary] = []
var fair_ground: Dictionary = {}
var hamlets: Array[Dictionary] = []
var ranches: Array[Dictionary] = []
var nomad_berths: Array[Dictionary] = [] # all 18 canonical Beast-Rider & Flyer band berths!


static func ground_plane(x: float, z: float) -> float:
	return VALLEY_Y - 0.0032 * (0.35 * x + 0.78 * z)


static func mesa_norm_r(x: float, z: float) -> float:
	var ang: float = atan2(z, x)
	var lobe: float = 1.0 + 0.065 * cos(3.0 * ang - 0.5) + 0.045 * sin(5.0 * ang + 1.1)
	var nx: float = x / (MESA_RX * lobe)
	var nz: float = z / (MESA_RZ * lobe)
	return sqrt(nx * nx + nz * nz)


static func garden_norm_r(x: float, z: float) -> float:
	var dx: float = x - GARDEN_CENTER.x
	var dz: float = z - GARDEN_CENTER.y
	var ang: float = atan2(dz, dx)
	var lobe: float = 1.0 + 0.05 * cos(4.0 * ang + 0.4)
	return sqrt(pow(dx / (GARDEN_RX * lobe), 2.0) + pow(dz / (GARDEN_RZ * lobe), 2.0))


static func heart_norm_r(x: float, z: float) -> float:
	var dx: float = x - HEART_CENTER.x
	var dz: float = z - HEART_CENTER.y
	var ang: float = atan2(dz, dx)
	var lobe: float = 1.0 + 0.07 * sin(3.0 * ang - 0.8)
	return sqrt(pow(dx / (HEART_RX * lobe), 2.0) + pow(dz / (HEART_RZ * lobe), 2.0))


func mesa_surface_y(x: float, z: float) -> float:
	if heart_norm_r(x, z) <= 0.98:
		return HEART_TOP_Y
	if garden_norm_r(x, z) <= 0.98:
		return GARDEN_TOP_Y
	if mesa_norm_r(x, z) <= 0.98:
		return MESA_TOP_Y
	return terrain_h(x, z)


func build_all() -> void:
	_reseed(700101)
	_build_irrigation_stream_and_ponds()
	_build_mesa_fins_spires_roosts_and_lifts()
	_build_mesa_town_garden_and_cavern()
	_build_floor_terraces_hamlets_and_18_bands()
	_build_pads_and_roads()
	_build_ecotone_hypertrees()
	_build_branches()
	_build_pinnacle_nav_graph()


# ---------------------------------------------------------------------------
# 1. South Spring Irrigation Stream, Paddy Cascade & 5 Canonical Water Bodies
# ---------------------------------------------------------------------------
func _build_irrigation_stream_and_ponds() -> void:
	# Flowing spring-fed irrigation brook emerging near the West Seep / South Spring, curving south-east
	# around the 6-terrace farm apron and feeding the SE Dragonfly reach!
	var ctrl: Array[Vector2] = [
		Vector2(-1500.0, -480.0), Vector2(-1040.0, -240.0), Vector2(-620.0, -90.0),
		Vector2(-490.0, 290.0),   Vector2(-240.0, 665.0),   Vector2(-45.0, 885.0),
		Vector2(240.0, 1020.0),   Vector2(540.0, 1175.0),   Vector2(980.0, 1340.0),
		Vector2(1650.0, 1520.0),  Vector2(2600.0, 1780.0),  Vector2(3550.0, 1980.0),
	]
	river_pts.clear()
	for i: int in range(ctrl.size() - 1):
		var p0: Vector2 = ctrl[maxi(0, i - 1)]
		var p1: Vector2 = ctrl[i]
		var p2: Vector2 = ctrl[i + 1]
		var p3: Vector2 = ctrl[mini(ctrl.size() - 1, i + 2)]
		for k: int in range(10):
			var t: float = float(k) / 10.0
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

	var best_idx: int = 0
	var best_d: float = 1e9
	for i: int in range(river_pts.size()):
		var d: float = river_pts[i].distance_to(Vector2(-210.0, 685.0))
		if d < best_d:
			best_d = d
			best_idx = i
	cataracts = [{
		"name": "South Spring Terrace Spillway",
		"tlaai": "Tsé-Tó Baa-Ch'il",
		"x": river_pts[best_idx].x,
		"z": river_pts[best_idx].y,
		"s": river_cum[best_idx],
		"drop": 3.8,
		"run": 22.0,
	}]

	water_ponds = [
		{"id": "south_spring", "name": "South Spring Basin", "tlaai": "Shádi'ááh Tó", "x": -185.0, "z": 660.0, "rx": 36.0, "rz": 24.0, "kind": "ground"},
		{"id": "west_seep",    "name": "West Cliff Seep Pond", "tlaai": "E'e'aah Tsé-Tó", "x": -565.0, "z": -90.0, "rx": 58.0, "rz": 38.0, "kind": "ground"},
		{"id": "dragonfly_pond", "name": "Dragonfly Netted Breeding Pond", "tlaai": "Tániil'áí Be'ek'id", "x": 545.0, "z": 1170.0, "rx": 34.0, "rz": 26.0, "kind": "ground"},
		{"id": "deep_root_pool", "name": "Deep Root Rain Pool", "tlaai": "Kétł'óól Tó-Bił", "x": CAVERN_CENTER.x, "z": CAVERN_CENTER.y, "rx": 4.2, "rz": 4.2, "y": CAVERN_FLOOR_Y + 0.12, "kind": "cavern"},
		{"id": "heart_pothole", "name": "Heart Slickrock Sky-Pool", "tlaai": "Tsé-Bijéí Tó", "x": -6.0, "z": 6.0, "rx": 9.5, "rz": 7.5, "y": HEART_TOP_Y + 0.08, "kind": "mesa"},
	]


func river_level(s: float) -> float:
	var rp: Dictionary = river_at(s)
	var y: float = ground_plane(float(rp["x"]), float(rp["z"])) - 1.30
	for c: Dictionary in cataracts:
		var cs: float = float(c["s"])
		var crun: float = float(c["run"])
		y += float(c["drop"]) * (0.5 - smooth01(cs - crun * 0.5, cs + crun * 0.5, s))
	return y


func river_half_at(s: float) -> float:
	return 7.6 + 1.4 * sin(s * 0.021) + 0.55 * cos(s * 0.049) - 0.75 * cataract_k(s)


func _make_brook_bridge(br_id: String, br_name: String, target_pt: Vector2, bw: float) -> Dictionary:
	var rv: Vector2 = river_near(target_pt.x, target_pt.y)
	var s_br: float = rv.y
	var rp: Dictionary = river_at(s_br)
	var wl: float = river_level(s_br)
	var hw: float = river_half_at(s_br)
	var nx: float = -float(rp["tz"])
	var nz: float = float(rp["tx"])
	var span_half: float = hw + 8.0
	var deck_y: float = wl + 2.05
	return {
		"id": br_id,
		"name": br_name,
		"s": s_br,
		"w": bw,
		"pos": Vector3(float(rp["x"]), deck_y, float(rp["z"])),
		"a": Vector3(float(rp["x"]) - nx * span_half, deck_y, float(rp["z"]) - nz * span_half),
		"b": Vector3(float(rp["x"]) + nx * span_half, deck_y, float(rp["z"]) + nz * span_half),
	}


# ---------------------------------------------------------------------------
# 2. 3-Tier Mesa Spurs, 10 Rim Fins, 16 Garden Spires, Roost Rings, Bridges,
#    Great South Stair & 4 Working Roofed + Counterweighted Capstan Elevators!
# ---------------------------------------------------------------------------
func _build_mesa_fins_spires_roosts_and_lifts() -> void:
	plats.clear()
	plat_by_name.clear()
	main_plats.clear()
	sat_plats.clear()
	bridges.clear()
	lifts.clear()
	roosts.clear()
	spirals.clear()
	ladders.clear()
	mesa_spurs.clear()
	rim_fins.clear()
	garden_spires.clear()

	# 7 Wall Buttress Spurs around Main Mesa (`18°, 58°, 128°, 168°, 205°, 238°, 318°` — leaving N & S clear for Lifts & Stair!)
	for ang_deg: float in [18.0, 58.0, 128.0, 168.0, 205.0, 238.0, 318.0]:
		var ar: float = deg_to_rad(ang_deg)
		mesa_spurs.append({
			"ang": ar,
			"x": cos(ar) * (MESA_RX * 0.96),
			"z": sin(ar) * (MESA_RZ * 0.96),
			"r": _rr(48.0, 68.0),
			"h": _rr(135.0, 195.0),
		})

	# 10 Canonical Rim Fins (`PR.FINS`: 2 North Wingclaw, 3 East Quetzal, 2 West Nightwing, 3 Corner Lookouts)
	var fin_specs: Array = [
		["fin-n0", "North Wingclaw Fin West",  "Tsé-Bit'a' Náhookǫs I",  -58.0, -425.0, 28.0, 86.0, "wingclaw",  Vector2(0.0, -1.0)],
		["fin-n1", "North Wingclaw Fin East",  "Tsé-Bit'a' Náhookǫs II",  58.0, -425.0, 30.0, 88.0, "wingclaw",  Vector2(0.0, -1.0)],
		["fin-e0", "East Quetzal Fin North",   "K'etsaal Tsé-Íí'áh I",   296.0, -128.0, 28.0, 78.0, "quetzal",   Vector2(1.0, 0.0)],
		["fin-e1", "East Quetzal Fin Mid",     "K'etsaal Tsé-Íí'áh II",  304.0,    0.0, 26.0, 68.0, "quetzal",   Vector2(1.0, 0.0)],
		["fin-e2", "East Quetzal Fin South",   "K'etsaal Tsé-Íí'áh III", 294.0,  128.0, 28.0, 74.0, "quetzal",   Vector2(1.0, 0.0)],
		["fin-w0", "West Nightwing Fin North", "Ch'osh-Bit'a' Tsé I",   -298.0,  -58.0, 28.0, 74.0, "nightwing", Vector2(-1.0, 0.0)],
		["fin-w1", "West Nightwing Fin South", "Ch'osh-Bit'a' Tsé II",  -292.0,   92.0, 26.0, 64.0, "nightwing", Vector2(-1.0, 0.0)],
		["fin-ne", "Northeast Signal Fin",     "Tsé-Ha'a'aah",           225.0, -335.0, 20.0, 52.0, "",          Vector2(0.7, -0.7).normalized()],
		["fin-sw", "Southwest Watch Fin",      "Tsé-Shádi'ááh-E'e",     -215.0,  345.0, 20.0, 46.0, "",          Vector2(-0.7, 0.7).normalized()],
		["fin-se", "Southeast Caravan Fin",    "Tsé-Ha'a'aah-Shá",       215.0,  345.0, 20.0, 44.0, "",          Vector2(0.7, 0.7).normalized()],
	]
	for fs: Array in fin_specs:
		var fx: float = float(fs[3])
		var fz: float = float(fs[4])
		var fh: float = float(fs[6])
		var wing_s: String = str(fs[7])
		var out2: Vector2 = fs[8]
		var pid: int = -1
		var deck_y: float = MESA_TOP_Y + fh * 0.56
		if wing_s != "":
			pid = plats.size()
			var p_rec: Dictionary = {
				"id": pid,
				"tree_id": -1,
				"name": str(fs[1]),
				"tlaai": str(fs[2]),
				"kind": "main",
				"tribe": wing_s,
				"x": fx,
				"z": fz,
				"y": deck_y,
				"R": 21.0,
				"rt": 7.5,
				"half": 21.0,
				"inner": 7.5,
				"sx": 1.0,
				"sz": 1.0,
				"yBottom": deck_y - 6.0,
				"lobe": 0.0,
				"phi": 0.0,
				"levels": [{"k": 0, "y": deck_y, "H": 5.0, "Rin": 7.5, "Rout": 21.0}],
				"nav_rings": {0: {"inner": []}},
			}
			plats.append(p_rec)
			plat_by_name[str(fs[1])] = p_rec
			main_plats.append(p_rec)
			# Register 6 Girder/Pinnacle-spec Flyer Stalls around the cantilevered fin roost ring!
			for si_r: int in range(6):
				var sa_r: float = atan2(out2.y, out2.x) + (float(si_r) - 2.5) * 0.52
				var s_dir := Vector2(cos(sa_r), sin(sa_r))
				roosts.append({
					"id": roosts.size(),
					"plat_id": pid,
					"fin_id": str(fs[0]),
					"tribe": wing_s,
					"x": fx + s_dir.x * 16.5,
					"y": deck_y,
					"z": fz + s_dir.y * 16.5,
					"ox": s_dir.x,
					"oz": s_dir.y,
					"w": 9.2,
					"lip_l": 4.2,
					"big": si_r == 2,
				})
		rim_fins.append({
			"id": str(fs[0]),
			"name": str(fs[1]),
			"tlaai": str(fs[2]),
			"x": fx,
			"z": fz,
			"y0": MESA_TOP_Y,
			"L": float(fs[5]),
			"w": 11.0,
			"H": fh,
			"wing": wing_s,
			"out": out2,
			"plat_id": pid,
			"deck_y": deck_y,
		})

	shrine_rock = {
		"x": 142.0,
		"z": -218.0,
		"y0": MESA_TOP_Y,
		"r": 9.5,
		"H": 31.0,
		"name": "Balanced Rock of the Winged Ones",
		"tlaai": "Tsé-Dah-Azká",
	}

	# 16 Garden Pinnacles (`garden-0..15`: 13 ring/mid spires on Garden's Mesa + 3 central spires crowning The Heart to `+545 m`!)
	for gi: int in range(13):
		var ga: float = float(gi) / 13.0 * TAU + 0.22
		var gr_dist: float = 116.0 if gi % 2 == 0 else 94.0
		var gx: float = GARDEN_CENTER.x + cos(ga) * gr_dist
		var gz: float = GARDEN_CENTER.y + sin(ga) * (gr_dist * 1.08)
		var gh: float = _rr(95.0, 155.0)
		var has_ring: bool = gi in [0, 3, 6, 9]
		garden_spires.append({
			"id": "garden-%d" % gi,
			"x": gx,
			"z": gz,
			"y0": GARDEN_TOP_Y,
			"r": _rr(12.5, 18.0),
			"H": gh,
			"has_roost_ring": has_ring,
			"ring_y": GARDEN_TOP_Y + gh * 0.54,
		})
	var heart_spire_specs: Array = [
		["garden-13",  14.0, 20.0, 15.5, 118.0],
		["garden-14", -18.0, 18.0, 15.0, 112.0],
		["garden-15",  -4.0, -8.0, 17.5, 130.0], # Tallest central spire reaching `415 + 130 = +545 m`!
	]
	for hs: Array in heart_spire_specs:
		garden_spires.append({
			"id": str(hs[0]),
			"x": float(hs[1]),
			"z": float(hs[2]),
			"y0": HEART_TOP_Y,
			"r": float(hs[3]),
			"H": float(hs[4]),
			"has_roost_ring": false,
			"ring_y": 0.0,
		})

	# 4 Catenary Fin-to-Fin Rope Bridges (`North n0<->n1`, `East e0<->e1`, `East e1<->e2`, `West w0<->w1`)
	var br_pairs: Array = [[0, 1], [2, 3], [3, 4], [5, 6]]
	for bp_arr: Array in br_pairs:
		var fa: Dictionary = rim_fins[int(bp_arr[0])]
		var fb: Dictionary = rim_fins[int(bp_arr[1])]
		var dv := Vector2(float(fb["x"]) - float(fa["x"]), float(fb["z"]) - float(fa["z"]))
		var dn: Vector2 = dv.normalized()
		var ax_b: float = float(fa["x"]) + dn.x * 18.5
		var az_b: float = float(fa["z"]) + dn.y * 18.5
		var bx_b: float = float(fb["x"]) - dn.x * 18.5
		var bz_b: float = float(fb["z"]) - dn.y * 18.5
		var blen: float = Vector2(bx_b - ax_b, bz_b - az_b).length()
		bridges.append({
			"id": bridges.size(),
			"a": {"plat_id": int(fa["plat_id"]), "x": ax_b, "y": float(fa["deck_y"]), "z": az_b},
			"b": {"plat_id": int(fb["plat_id"]), "x": bx_b, "y": float(fb["deck_y"]), "z": bz_b},
			"L": blen,
			"w": 2.8,
			"sag": maxf(1.8, blen * 0.045),
		})

	if not plats.is_empty():
		council_plat = plats[0]

	# 4 Working Roofed & Guided-Counterweight Capstan Elevators (`[E]` Summon & Ride!):
	#   0: North Gorge Beast Lift (`(0, -552)` — Valley Talus Stage <-> Mid Cliff Gallery <-> North Wingclaw Rim `250 m`)
	#   1: South Nose Freight Lift (`(46, 574)` — South Fair Ground <-> Mid Cliff Landing <-> Caravan Market Rim `250 m`)
	#   2: West Seep Nightwing Cliff Lift (`(-396, -18)` — West Seep Stage <-> Mid Cliff Gallery <-> West Nightwing Rim `250 m`)
	#   3: Garden's Mesa Council Hoist (`(0, 214)` — Main Mesa Ring Avenue `250 m` <-> Mid Gallery `278 m` <-> Garden's Mesa `305 m`)
	var lift_defs: Array = [
		[0, "North Gorge Beast Lift",     "Náhookǫs Naaldlooshii-Lift",   0.0, -552.0, Vector2(0.0, -1.0), 30.0, 142.0, MESA_TOP_Y,   0, Vector3( 14.0, MESA_TOP_Y,  -440.0)],
		[1, "South Nose Capstan Lift",    "Shádi'ááh Hééł-Lift",         46.0,  574.0, Vector2(0.0,  1.0), 29.0, 140.0, MESA_TOP_Y,   4, Vector3( 36.0, MESA_TOP_Y,   442.0)],
		[2, "West Seep Cliff Lift",       "E'e'aah Tsé-Lift",          -396.0,  -18.0, Vector2(-1.0, 0.0), 28.5, 139.0, MESA_TOP_Y,   5, Vector3(-302.0, MESA_TOP_Y,   -6.0)],
		[3, "Garden's Mesa Council Lift", "Dá'ák'eh-Tsé Aláahdi-Lift",    0.0,  214.0, Vector2(0.0,  1.0), MESA_TOP_Y, 277.5, GARDEN_TOP_Y, 2, Vector3( 14.0, GARDEN_TOP_Y, 162.0)],
	]
	for ld: Array in lift_defs:
		var lid: int = int(ld[0])
		var out_v: Vector2 = ld[5]
		var ly0: float = float(ld[6])
		var lym: float = float(ld[7])
		var lyt: float = float(ld[8])
		lifts.append({
			"id": lid,
			"plat_id": int(ld[9]),
			"name": str(ld[1]),
			"tlaai": str(ld[2]),
			"x": float(ld[3]),
			"z": float(ld[4]),
			"ox": out_v.x,
			"oz": out_v.y,
			"a": atan2(out_v.y, out_v.x),
			"y0": ly0,
			"y_mid": lym,
			"y_top": lyt,
			"stops": [
				{"idx": 0, "y": ly0, "label": "Base Stage (%.0f m)" % ly0},
				{"idx": 1, "y": lym, "label": "Mid Cliff Gallery (%.0f m)" % lym},
				{"idx": 2, "y": lyt, "label": "Upper Rim Deck (%.0f m)" % lyt},
			],
			"capstan": ld[10] as Vector3,
		})

	# Great South Stair (`ROOST.stair`): 6-flight alternating switchback rock-cut & timber gallery stair
	# from South Nose `(0, 462, y=250)` down the south cliff & talus to the Fair Ground `(0, 610, y=28.5)`!
	var stair_wp: Array[Vector3] = [
		Vector3(  0.0, MESA_TOP_Y, 458.0),
		Vector3(-34.0, 212.0,      472.0),
		Vector3( 28.0, 172.0,      486.0),
		Vector3(-30.0, 132.0,      504.0),
		Vector3( 24.0,  92.0,      528.0),
		Vector3(-16.0,  56.0,      562.0),
		Vector3(  0.0,  28.6,      604.0),
	]
	south_stair = {
		"name": "The Great South Stair",
		"tlaai": "Tsé-Bił-Haaz'éí",
		"w": 4.4,
		"waypoints": stair_wp,
		"gate_head": Vector3(0.0, MESA_TOP_Y, 452.0),
		"gate_foot": Vector3(0.0, 28.6, 608.0),
	}

	garden_stairs = [
		{
			"id": "garden_south_stair",
			"name": "Garden's Mesa South Stair",
			"w": 3.4,
			"bot": Vector3(-28.0, MESA_TOP_Y, 192.0),
			"mid": Vector3(-28.0, 277.5, 181.0),
			"top": Vector3(-28.0, GARDEN_TOP_Y, 170.0),
		},
		{
			"id": "garden_east_ramp",
			"name": "Garden's Mesa Beast Ramp",
			"w": 4.2,
			"bot": Vector3(166.0, MESA_TOP_Y, -36.0),
			"mid": Vector3(158.0, 277.5, 10.0),
			"top": Vector3(148.0, GARDEN_TOP_Y, 48.0),
		},
		{
			"id": "heart_east_stair",
			"name": "The Heart Slickrock Climb",
			"w": 2.6,
			"bot": Vector3(66.0, GARDEN_TOP_Y, 10.0),
			"mid": Vector3(58.0, 360.0, -14.0),
			"top": Vector3(48.0, HEART_TOP_Y, 6.0),
		},
	]


# ---------------------------------------------------------------------------
# 3. Main Mesa Town (`3,000` pop), Crown Tajug Hall, 3 Wing Barracks,
#    Garden's Mesa Great-Houses & The Deep Root Subterranean Sanctuary Cavern!
# ---------------------------------------------------------------------------
func _build_mesa_town_garden_and_cavern() -> void:
	market_stall_defs.clear()
	mesa_civic_lots.clear()
	mesa_slots.clear()
	garden_lots.clear()
	rock_cut_facades.clear()
	town_civic_lots.clear()

	# A. The Crown `(0, -268, y = 250 m)` — Round Tajug Confederacy Assembly Hall & 36 Striped Market Stalls!
	assembly_hall = {
		"name": "Confederacy Crown Tajug Assembly Hall",
		"tlaai": "Tsé-Íí'áh Aláahdi-Khaan",
		"x": 0.0,
		"y": MESA_TOP_Y,
		"z": -268.0,
		"R": 16.5,
		"rw": 13.0,
		"doors": [0.0, PI * 0.5, PI, -PI * 0.5],
	}
	var stall_goods: Array[String] = ["grain", "roasted_meat", "dried_fish", "glow_fungus", "fungus_ale", "silk_cloth", "leather_tack", "scrap_iron", "bone_spears", "lamp_oil"]
	for si: int in range(34):
		var sa: float = float(si) / 34.0 * TAU
		if absf(sin(sa)) > 0.94 or absf(cos(sa)) > 0.94:
			continue
		var sr: float = 28.5 + float(si % 2) * 5.8
		var sx: float = assembly_hall["x"] + cos(sa) * sr
		var sz: float = assembly_hall["z"] + sin(sa) * sr
		market_stall_defs.append({
			"id": "pr_crown_stall_%d" % market_stall_defs.size(),
			"pos": Vector3(sx, MESA_TOP_Y, sz),
			"yaw": atan2(assembly_hall["x"] - sx, assembly_hall["z"] - sz),
			"good": stall_goods[market_stall_defs.size() % stall_goods.size()],
			"warm": market_stall_defs.size() % 2 == 0,
		})
	# South Gate Caravan Market `(58, 368)` (`14` stalls)
	for ci_m: int in range(14):
		var ca: float = float(ci_m) / 14.0 * TAU
		var sx2: float = 58.0 + cos(ca) * 19.0
		var sz2: float = 368.0 + sin(ca) * 15.0
		market_stall_defs.append({
			"id": "pr_caravan_stall_%d" % ci_m,
			"pos": Vector3(sx2, MESA_TOP_Y, sz2),
			"yaw": atan2(58.0 - sx2, 368.0 - sz2),
			"good": stall_goods[(ci_m + 3) % stall_goods.size()],
			"warm": ci_m % 2 == 1,
		})

	# B. Main Mesa Civic, Wing Barracks & Trade Quarter `beast-riders.glb` Buildings
	var civic_specs: Array = [
		# Crown & Shrine
		["pr_crown_market_hall",  "br_bldg_market_hall",   "storehouse",    -48.0, -268.0,  1.57],
		["pr_winged_shrine",      "br_bldg_temple",        "priest",        116.0, -222.0, -0.65],
		# 3 Posted Wing Complexes (`Wingclaw` N, `Quetzal` E, `Nightwing` W)
		["pr_wingclaw_barracks",  "br_bldg_barracks",      "guard",         -36.0, -395.0,  0.00],
		["pr_wingclaw_store",     "br_bldg_storehouse",    "saddler",        36.0, -395.0,  0.00],
		["pr_wingclaw_tower",     "br_bldg_rookery_tower", "guard",           0.0, -412.0,  0.00],
		["pr_quetzal_barracks",   "br_bldg_barracks",      "guard",         248.0,  -48.0, -1.57],
		["pr_quetzal_store",      "br_bldg_storehouse",    "saddler",       248.0,   32.0, -1.57],
		["pr_nightwing_barracks", "br_bldg_barracks",      "guard",        -248.0,   12.0,  1.57],
		["pr_nightwing_store",    "br_bldg_storehouse",    "saddler",      -248.0,   72.0,  1.57],
		# Lift & Stair Gate Infrastructure
		["pr_north_beast_stage",  "br_bldg_beast_stage",   "storehouse",    -28.0, -445.0,  0.00],
		["pr_north_watch_tower",  "br_bldg_watch_tower",   "guard",          34.0, -448.0,  0.00],
		["pr_ne_beacon_tower",    "br_bldg_beacon_tower",  "guard",         198.0, -310.0, -0.75],
		["pr_stair_toll_house",   "br_bldg_toll_house",    "guard",         -22.0,  432.0,  3.14],
		["pr_south_beacon",       "br_bldg_beacon_tower",  "guard",          24.0,  436.0,  3.14],
		["pr_caravan_market_hall","br_bldg_market_hall",   "storehouse",     58.0,  396.0,  3.14],
		["pr_caravan_riders_inn", "br_bldg_riders_inn",    "innkeeper",      96.0,  368.0, -1.57],
		# East Trades Quarter (`x = +178..+242, z = -160..+240`)
		["pr_east_smithy_0",      "br_bldg_smithy",        "scrap_smith",   192.0, -118.0, -1.57],
		["pr_east_smithy_1",      "br_bldg_smithy",        "scrap_smith",   224.0,  -92.0, -1.57],
		["pr_east_tannery_0",     "br_bldg_tannery",       "saddler",       196.0,  -22.0, -1.57],
		["pr_east_weaver_0",      "br_bldg_weaver",        "weaver",        196.0,   44.0, -1.57],
		["pr_east_weaver_1",      "br_bldg_weaver",        "weaver",        228.0,   72.0, -1.57],
		["pr_east_ropewalk",      "br_bldg_ropewalk",      "fletcher",      212.0,  118.0, -1.57],
		["pr_east_bakehouse_0",   "br_bldg_bakehouse",     "baker",         186.0,  156.0, -1.57],
		["pr_east_butcher_0",     "br_bldg_butcher",       "butcher",       218.0,  164.0, -1.57],
		["pr_east_mead_hall_0",   "br_bldg_mead_hall",     "brewer",        178.0,  204.0, -0.80],
		["pr_east_granary_0",     "br_bldg_granary",       "granary",       214.0,  212.0, -1.57],
		["pr_east_mill_0",        "br_bldg_mill",          "miller",        236.0,  138.0, -1.57],
		["pr_east_fungus_0",      "br_bldg_fungus_house",  "fungus_grower", 224.0, -148.0, -1.57],
		["pr_east_potter_0",      "br_bldg_potter",        "weaver",        188.0,  -68.0, -1.57],
		["pr_east_raptor_stable", "br_bldg_raptor_stable", "saddler",       152.0,  275.0,  3.14],
		# West House & Civic Quarter (`x = -242..-178, z = -120..+260`)
		["pr_west_chief_0",       "br_bldg_chief_compound","guard",        -204.0,  -86.0,  1.57],
		["pr_west_mead_hall_0",   "br_bldg_mead_hall",     "innkeeper",    -192.0,  -28.0,  1.57],
		["pr_west_healer_0",      "br_bldg_healer",        "fungus_grower",-218.0,   38.0,  1.57],
		["pr_west_school_0",      "br_bldg_school",        "weaver",       -192.0,   92.0,  1.57],
		["pr_west_granary_0",     "br_bldg_granary",       "granary",      -222.0,  148.0,  1.57],
		["pr_west_bakehouse_0",   "br_bldg_bakehouse",     "baker",        -188.0,  196.0,  1.57],
		["pr_west_great_house_0", "br_bldg_great_house",   "storehouse",   -156.0,  258.0,  0.45],
		["pr_west_shophouse_0",   "br_bldg_shophouse",     "weaver",       -122.0, -214.0,  0.30],
		["pr_east_shophouse_0",   "br_bldg_shophouse",     "saddler",        82.0, -216.0, -0.35],
	]
	for cs: Array in civic_specs:
		var rec_c: Dictionary = {
			"id": str(cs[0]),
			"proto": str(cs[1]),
			"trade": str(cs[2]),
			"pos": Vector3(float(cs[3]), MESA_TOP_Y, float(cs[4])),
			"yaw": float(cs[5]),
			"tier": "mesa",
		}
		mesa_civic_lots.append(rec_c)
		town_civic_lots.append(rec_c)

	# C. Procedural Double-Fronted Mesa Residential & Craft Streets (`mesa_slots` -> warm `~2600 K` night occupancy windows + indoor beds!)
	var tribes_cycle: Array[String] = ["wingclaw", "quetzal", "nightwing", "threehorn", "hardshell", "staghorn", "longcrawler", "raptor", "tiger", "mammoth", "spider", "dragonfly"]
	var slot_idx: int = 0
	for street_cfg: Array in [
		# West Residential Lanes (`x = -232..-174`, avoiding Deep Root Cavern at `(-188, -168)`)
		[-228.0, -60.0,  220.0,  1.0, 0.0, 9],
		[-178.0, -45.0,  235.0, -1.0, 0.0, 9],
		# North Crown Flanking Lanes
		[-140.0, -332.0, -245.0, 1.0, 0.0, 4],
		[ 140.0, -332.0, -245.0,-1.0, 0.0, 4],
		# South Mesa Residential Terrace Lanes (`z = +235..+340`)
		[-135.0,  238.0,  338.0, 1.0, 0.0, 5],
		[ -75.0,  238.0,  338.0,-1.0, 0.0, 5],
		[ 135.0,  232.0,  325.0,-1.0, 0.0, 4],
		# East Artisan Back-Lanes
		[ 244.0, -135.0,  195.0,-1.0, 0.0, 10],
	]:
		var lx_s: float = float(street_cfg[0])
		var z_a: float = float(street_cfg[1])
		var z_b: float = float(street_cfg[2])
		var ox_s: float = float(street_cfg[3])
		var oz_s: float = float(street_cfg[4])
		var cnt_s: int = int(street_cfg[5])
		for ki: int in range(cnt_s):
			var u_k: float = (float(ki) + 0.5) / float(cnt_s)
			var sz_k: float = lerpf(z_a, z_b, u_k)
			var sx_k: float = lx_s + sin(float(slot_idx) * 1.7) * 1.8
			# Skip if overlapping a civic building
			var clash: bool = false
			for cv_chk: Dictionary in mesa_civic_lots:
				if Vector2((cv_chk["pos"] as Vector3).x - sx_k, (cv_chk["pos"] as Vector3).z - sz_k).length() < 15.5:
					clash = true
					break
			if clash:
				continue
			var skind: String = "home"
			if slot_idx % 9 == 3:
				skind = "workshop"
			elif slot_idx % 11 == 5:
				skind = "store"
			elif slot_idx % 13 == 7:
				skind = "common"
			elif slot_idx % 17 == 11:
				skind = "shrine"
			mesa_slots.append({
				"id": "pr_mesa_slot_%03d" % slot_idx,
				"k": slot_idx % 6,
				"kind": skind,
				"tribe": tribes_cycle[slot_idx % tribes_cycle.size()],
				"x": sx_k,
				"y": MESA_TOP_Y,
				"z": sz_k,
				"ox": ox_s,
				"oz": oz_s,
				"w": 8.4,
				"d": 7.2,
				"h": 3.8,
				"open_above": true,
			})
			slot_idx += 1

	# D. Garden's Mesa (`+305 m`) Clan Great-Houses, Chief Compounds & Rock-Cut Cliff Storerooms!
	for gi_h: int in range(10):
		var ga_h: float = float(gi_h) / 10.0 * TAU + 0.31
		var gx_h: float = GARDEN_CENTER.x + cos(ga_h) * 86.0
		var gz_h: float = GARDEN_CENTER.y + sin(ga_h) * 94.0
		var gyaw: float = atan2(HEART_CENTER.x - gx_h, HEART_CENTER.y - gz_h)
		var gproto: String = "br_bldg_chief_compound" if (gi_h % 5 == 0) else ("br_bldg_longhouse_block" if (gi_h % 3 == 1) else "br_bldg_great_house")
		var grec: Dictionary = {
			"id": "pr_garden_house_%d" % gi_h,
			"proto": gproto,
			"trade": "guard" if (gi_h % 5 == 0) else "storehouse",
			"pos": Vector3(gx_h, GARDEN_TOP_Y, gz_h),
			"yaw": gyaw,
			"tier": "garden",
		}
		garden_lots.append(grec)
		town_civic_lots.append(grec)

	# 12 Rock-Cut Storerooms carved into the base of the Garden's Mesa cliff facing Main Mesa (`y = 250 m`)
	for rf_i: int in range(12):
		var rfa: float = float(rf_i) / 12.0 * TAU + 0.16
		if absf(sin(rfa) - 1.0) < 0.18 or absf(cos(rfa) - 1.0) < 0.18:
			continue # keep south stair & east ramp clear
		var rx_f: float = GARDEN_CENTER.x + cos(rfa) * (GARDEN_RX + 1.5)
		var rz_f: float = GARDEN_CENTER.y + sin(rfa) * (GARDEN_RZ + 1.5)
		rock_cut_facades.append({
			"id": "pr_rock_store_%d" % rf_i,
			"proto": "br_bldg_rock_facade" if rf_i % 2 == 0 else "br_bldg_rock_room_front",
			"pos": Vector3(rx_f, MESA_TOP_Y, rz_f),
			"yaw": atan2(cos(rfa), sin(rfa)),
		})

	# E. The Deep Root Sanctuary Cavern (`(-188, -168)` — subterranean vaulted hall at `y = 232 m` under `r = 5.2 m` skylight & 12 Standing Stones!)
	deep_root_cavern = {
		"name": "The Deep Root Sanctuary",
		"tlaai": "Kétł'óól Hodílzin",
		"center": Vector3(CAVERN_CENTER.x, CAVERN_FLOOR_Y, CAVERN_CENTER.y),
		"surface_pos": Vector3(CAVERN_CENTER.x, MESA_TOP_Y, CAVERN_CENTER.y),
		"portal_pos": Vector3(CAVERN_CENTER.x + 32.0, MESA_TOP_Y, CAVERN_CENTER.y),
		"hall_rx": 21.0,
		"hall_rz": 14.0,
		"hall_h": 14.5,
		"skylight_r": 5.2,
		"standing_stones_r": 14.5,
	}


# ---------------------------------------------------------------------------
# 4. Palisaded 6-Terrace Floor Farm Ring, 4 Clearing Hamlets (`916` pop),
#    Yuni Oil Enclave & All `18` Canonical Beast-Rider & Flyer Band Berths!
# ---------------------------------------------------------------------------
func _build_floor_terraces_hamlets_and_18_bands() -> void:
	floor_terraces.clear()
	floor_palisade_gates.clear()
	floor_watch_posts.clear()
	hamlets.clear()
	ranches.clear()
	nomad_berths.clear()

	# A. 6 Stepped Contour Agricultural Terraces on the South/SE/SW Apron (`z = 590..940, x = -390..+390`)
	var crop_kinds: Array[String] = ["fonio", "millet", "paddy", "pigeon_pea", "gourd", "orchard"]
	for ti: int in range(6):
		var tz_c: float = 618.0 + float(ti) * 52.0
		var ty_t: float = 28.2 - float(ti) * 1.15
		floor_terraces.append({
			"id": "terrace_%d" % ti,
			"idx": ti,
			"z0": tz_c - 22.0,
			"z1": tz_c + 22.0,
			"x0": -360.0 + float(ti) * 14.0,
			"x1":  360.0 - float(ti) * 14.0,
			"y": ty_t,
			"crop": crop_kinds[ti % crop_kinds.size()],
		})

	fair_ground = {
		"name": "South Stair Fair Ground",
		"tlaai": "Nda-Na'iniihí",
		"pos": Vector3(0.0, 28.4, 622.0),
		"r": 34.0,
	}

	floor_palisade_gates = [
		{"id": "gate_forest_south", "name": "Forest Gate",      "tlaai": "Tsintah Ch'é'étiin", "x":    0.0, "z": 925.0, "a": PI * 0.5},
		{"id": "gate_west_terrace", "name": "West Terrace Gate","tlaai": "E'e'aah Ch'é'étiin", "x": -395.0, "z": 745.0, "a": PI},
		{"id": "gate_east_terrace", "name": "East Terrace Gate","tlaai": "Ha'a'aah Ch'é'étiin","x":  395.0, "z": 745.0, "a": 0.0},
		{"id": "gate_nw_lift_road", "name": "NW Lift-Road Gate","tlaai": "Náhookǫs Ch'é'étiin","x": -535.0, "z":  18.0, "a": PI},
	]

	# B. 4 Canonical Jungle-Clearing Farming Hamlets (`4 × 229 = 916` residents from `openworld/pinnacle/plan/sites.json`)
	var hamlet_defs: Array = [
		[
			"clearing_threehorn_w", "Threehorn West Clearing", "Łiikhon Dá'ák'eh",
			Vector2(-1060.0, -320.0), 66.0, 56.0, 229, "threehorn",
			[
				{"proto": "br_bldg_great_house", "trade": "bough_farmer",   "off": Vector2(  0.0, -24.0), "yaw": 0.0},
				{"proto": "br_bldg_farmhouse",   "trade": "bough_farmer",   "off": Vector2(-28.0, -10.0), "yaw": 1.35},
				{"proto": "br_bldg_farmhouse",   "trade": "orchard_farmer", "off": Vector2( 28.0, -10.0), "yaw": -1.35},
				{"proto": "br_bldg_granary",     "trade": "granary",        "off": Vector2(-24.0,  18.0), "yaw": 0.45},
				{"proto": "br_bldg_bakehouse",   "trade": "baker",          "off": Vector2( 24.0,  18.0), "yaw": -0.45},
				{"proto": "br_bldg_beetle_pen",  "trade": "beast_handler",  "off": Vector2(  0.0,  28.0), "yaw": 3.14},
			],
		],
		[
			"clearing_hardshell_sw", "Hardshell Southwest Clearing", "Ch'osh-Ntł'iz Dá'ák'eh",
			Vector2(-940.0, 1020.0), 66.0, 56.0, 229, "hardshell",
			[
				{"proto": "br_bldg_great_house", "trade": "orchard_farmer", "off": Vector2(  0.0, -24.0), "yaw": 0.0},
				{"proto": "br_bldg_farmhouse",   "trade": "bough_farmer",   "off": Vector2(-28.0,  -8.0), "yaw": 1.45},
				{"proto": "br_bldg_farmhouse",   "trade": "orchard_farmer", "off": Vector2( 28.0,  -8.0), "yaw": -1.45},
				{"proto": "br_bldg_granary",     "trade": "granary",        "off": Vector2(-22.0,  20.0), "yaw": 0.40},
				{"proto": "br_bldg_mill",        "trade": "miller",         "off": Vector2( 22.0,  20.0), "yaw": -0.40},
				{"proto": "br_bldg_fungus_house","trade": "fungus_grower",  "off": Vector2(  0.0,  28.0), "yaw": 3.14},
			],
		],
		[
			"clearing_staghorn_nw", "Staghorn Northwest Clearing", "Istag Dá'ák'eh",
			Vector2(-640.0, -1080.0), 66.0, 56.0, 229, "staghorn",
			[
				{"proto": "br_bldg_great_house", "trade": "bough_farmer",   "off": Vector2(  0.0, -24.0), "yaw": 0.0},
				{"proto": "br_bldg_farmhouse",   "trade": "bough_farmer",   "off": Vector2(-28.0,  -8.0), "yaw": 1.40},
				{"proto": "br_bldg_farmhouse",   "trade": "fungus_grower",  "off": Vector2( 28.0,  -8.0), "yaw": -1.40},
				{"proto": "br_bldg_smithy",      "trade": "scrap_smith",    "off": Vector2(-24.0,  20.0), "yaw": 0.50},
				{"proto": "br_bldg_granary",     "trade": "granary",        "off": Vector2( 24.0,  20.0), "yaw": -0.50},
				{"proto": "br_bldg_beetle_pen",  "trade": "beast_handler",  "off": Vector2(  0.0,  28.0), "yaw": 3.14},
			],
		],
		[
			"clearing_longcrawler_s", "Longcrawler South Clearing", "Lǫtł'oolar Dá'ák'eh",
			Vector2(220.0, 1240.0), 66.0, 56.0, 229, "longcrawler",
			[
				{"proto": "br_bldg_great_house", "trade": "orchard_farmer", "off": Vector2(  0.0, -24.0), "yaw": 0.0},
				{"proto": "br_bldg_farmhouse",   "trade": "bough_farmer",   "off": Vector2(-28.0,  -8.0), "yaw": 1.40},
				{"proto": "br_bldg_farmhouse",   "trade": "orchard_farmer", "off": Vector2( 28.0,  -8.0), "yaw": -1.40},
				{"proto": "br_bldg_granary",     "trade": "granary",        "off": Vector2(-24.0,  20.0), "yaw": 0.45},
				{"proto": "br_bldg_mead_hall",   "trade": "brewer",         "off": Vector2( 24.0,  20.0), "yaw": -0.45},
				{"proto": "br_bldg_hauling_yard","trade": "saddler",        "off": Vector2(  0.0,  28.0), "yaw": 3.14},
			],
		],
	]
	for hd: Array in hamlet_defs:
		hamlets.append({
			"id": str(hd[0]),
			"name": str(hd[1]),
			"tlaai": str(hd[2]),
			"center": hd[3] as Vector2,
			"rx": float(hd[4]),
			"rz": float(hd[5]),
			"pop": int(hd[6]),
			"tribe": str(hd[7]),
			"buildings": hd[8] as Array,
			"y": VALLEY_Y,
			"pos": Vector3.ZERO,
		})

	# Yuni Geomancer Oil Seep Concession (`yuni.oil.pinnacle`, Lease IV 10% royalty / 20% lamp-oil discount!)
	geomancer_enclave = {
		"id": "yuni_oil_pinnacle",
		"name": "Yuni Geomancer Seep Lease IV",
		"pos": Vector3(-860.0, VALLEY_Y, -740.0),
		"half_extents": Vector2(28.0, 22.0),
	}

	# C. All `18` Canonical Beast-Rider & Flyer Band Berths (`9` Upper Mesa + `9` Lower Thorn-Hedged Pastures)!
	var upper_berth_specs: Array = [
		# [id, name, tribe, x, z, is_flyer, beast_species, hangar_pos, archetype, range_target]
		["pr_band_wingclaw_up",   "Wingclaw Host Sky-Wing",         "wingclaw",    122.0, -348.0, true,  "br_wingclaw_archaeopteryx", Vector3( 58.0, MESA_TOP_Y, -395.0), "rooted",    "Red Stacks & Painted-Men March"],
		["pr_band_quetzal_up",    "Quetzal Sovereign Sky-Wing",     "quetzal",     214.0, -198.0, true,  "br_quetzalcoatlus",         Vector3(268.0, MESA_TOP_Y, -125.0), "inter_hub", "Tsé-Íí'áh <-> Maabin Erepyuj Skyway"],
		["pr_band_nightwing_up",  "Nightwing Dusk-Hunter Wing",     "nightwing",  -238.0,  188.0, true,  "br_nightwing_bat",          Vector3(-268.0, MESA_TOP_Y,  88.0), "inter_hub", "Port Goto Night-Recon & Gördar"],
		["pr_band_threehorn_up",  "Threehorn Upper Clan Moot",      "threehorn",  -128.0, -356.0, false, "br_threehorn_tricorn",      Vector3(-28.0, MESA_TOP_Y, -440.0), "rooted",    "West Savanna & North Gorge"],
		["pr_band_hardshell_up",  "Hardshell Upper Shield-Camp",    "hardshell",   196.0,  228.0, false, "br_hardshell_glyptodont",   Vector3( 62.0, MESA_TOP_Y,  428.0), "rooted",    "Talon & Fort Kreia Grain Road"],
		["pr_band_staghorn_up",   "Staghorn Upper Chitin-Camp",     "staghorn",   -156.0,  312.0, false, "br_staghorn_beetle",        Vector3(-18.0, MESA_TOP_Y,  438.0), "inter_hub", "Shade Dasri Oasis & Spore-Woods"],
		["pr_band_longcrawler_up","Longcrawler Upper Train-Camp",   "longcrawler", -76.0,  386.0, false, "br_draught_millipede",      Vector3( 36.0, MESA_TOP_Y,  445.0), "inter_hub", "Tsé-Íí'áh <-> Gördar <-> Fort Kreia"],
		["pr_band_raptor_up",     "Ridge-Raptor Upper Outriders",   "raptor",       82.0,  394.0, false, "br_ridge_raptor",           Vector3( 42.0, MESA_TOP_Y,  445.0), "inter_hub", "Coyote Canyon & Nusidi Frontier"],
		["pr_band_tiger_up",      "Jungle-Tiger Upper Fang-Camp",   "tiger",       154.0,  308.0, false, "br_arena_tiger",            Vector3( 46.0, MESA_TOP_Y,  442.0), "rooted",    "Tsékooh Gorge Stalking Grounds"],
	]
	for ubs: Array in upper_berth_specs:
		nomad_berths.append({
			"id": str(ubs[0]),
			"name": str(ubs[1]),
			"tribe": str(ubs[2]),
			"tier": "upper",
			"zone": "mesa_flyer" if bool(ubs[5]) else "mesa_ground",
			"is_flyer": bool(ubs[5]),
			"beast": str(ubs[6]),
			"pos": Vector3(float(ubs[3]), MESA_TOP_Y, float(ubs[4])),
			"hangar_pos": ubs[7] as Vector3,
			"archetype": str(ubs[8]),
			"range_target": str(ubs[9]),
		})

	var lower_berth_specs: Array = [
		["pr_band_threehorn_lo",  "Threehorn West Pasture Band",    "threehorn",   -860.0,  160.0, false, "br_threehorn_tricorn",    "rooted",    "West Savanna Browse"],
		["pr_band_hardshell_lo",  "Hardshell NW Thorn-Kraal Band",  "hardshell",   -740.0, -420.0, false, "br_hardshell_glyptodont", "inter_hub", "Fort Ordo & Talon Escort"],
		["pr_band_staghorn_lo",   "Staghorn SW Fungus-Pasture Band","staghorn",    -640.0, 1060.0, false, "br_staghorn_beetle",      "rooted",    "South Spore-Woods"],
		["pr_band_longcrawler_lo","Longcrawler Caravan Pasture",    "longcrawler", -820.0,  640.0, false, "br_draught_millipede",    "inter_hub", "Gördar & Mav's Refuge Freight"],
		["pr_band_raptor_lo",     "Ridge-Raptor SE Hunting Kraal",  "raptor",       820.0,  840.0, false, "br_ridge_raptor",         "inter_hub", "Port Goto & Nusidi Raid March"],
		["pr_band_tiger_lo",      "Jungle-Tiger East Savanna Band", "tiger",        860.0,  360.0, false, "br_arena_tiger",          "rooted",    "East Ecotone Game Trails"],
		["pr_band_mammoth_lo",    "Mammoth South Paddock Band",     "mammoth",     -165.0, 1180.0, false, "br_jungle_mammoth",       "inter_hub", "Talon Heavy Timber & Grain Train"],
		["pr_band_spider_lo",     "Silk-Spider NE Grove Band",      "spider",       760.0, -290.0, false, "br_staghorn_beetle",      "rooted",    "Northeast Silk-Grove & Shade"],
		["pr_band_dragonfly_lo",  "Dragonfly SE Netted-Pond Wing",  "dragonfly",    640.0, 1140.0, true,  "br_giant_dragonfly",      "rooted",    "South Marsh & Tsékooh Patrol"],
	]
	for lbs: Array in lower_berth_specs:
		var lx_b: float = float(lbs[3])
		var lz_b: float = float(lbs[4])
		nomad_berths.append({
			"id": str(lbs[0]),
			"name": str(lbs[1]),
			"tribe": str(lbs[2]),
			"tier": "lower",
			"zone": "floor_flyer" if bool(lbs[5]) else "floor_pasture",
			"is_flyer": bool(lbs[5]),
			"beast": str(lbs[6]),
			"pos": Vector3(lx_b, VALLEY_Y, lz_b),
			"hangar_pos": Vector3(lx_b + 16.0, VALLEY_Y, lz_b - 12.0),
			"archetype": str(lbs[7]),
			"range_target": str(lbs[8]),
		})


# ---------------------------------------------------------------------------
# 5. Leveled Terrain Pads, Stream Bridges & Radial Savanna-Jungle Roads
# ---------------------------------------------------------------------------
func _build_pads_and_roads() -> void:
	flat_pads.clear()
	ground_precincts.clear()
	clan_camps.clear()

	# Level the Fair Ground, 3 Cliff Lift Base Docks & 6 Floor Terraces
	_add_flat_pad(0.0, 622.0, 48.0, 38.0, 16.0, 28.4)
	_add_flat_pad(0.0, -552.0, 22.0, 22.0, 12.0, 30.0)
	_add_flat_pad(46.0, 574.0, 22.0, 22.0, 12.0, 29.0)
	_add_flat_pad(-396.0, -18.0, 22.0, 22.0, 12.0, 28.5)
	for tr_d: Dictionary in floor_terraces:
		var z_mid: float = 0.5 * (float(tr_d["z0"]) + float(tr_d["z1"]))
		var x_half: float = 0.5 * (float(tr_d["x1"]) - float(tr_d["x0"]))
		_add_flat_pad(0.0, z_mid, x_half, 24.0, 10.0, float(tr_d["y"]))

	# Level the 4 Clearing Hamlets
	for hm: Dictionary in hamlets:
		var hc: Vector2 = hm["center"]
		var hy: float = _add_flat_pad(hc.x, hc.y, float(hm["rx"]), float(hm["rz"]), 22.0)
		hm["y"] = hy
		hm["pos"] = Vector3(hc.x, hy, hc.y)
		var b_list: Array = []
		for bd_v: Variant in hm["buildings"]:
			var bd: Dictionary = bd_v
			var off2: Vector2 = bd["off"]
			b_list.append({"offset": Vector3(off2.x, 0.0, off2.y)})
		ground_precincts.append({"id": str(hm["id"]), "name": str(hm["name"]), "pos": hm["pos"], "buildings": b_list})

	# Level the Yuni Oil Enclave
	var gpos: Vector3 = geomancer_enclave["pos"]
	var gy_e: float = _add_flat_pad(gpos.x, gpos.z, 34.0, 28.0, 14.0)
	geomancer_enclave["pos"] = Vector3(gpos.x, gy_e, gpos.z)

	# Level all 9 Lower Pasture Band Grounds (`ranches` + `clan_camps` for automatic kraal/flora keepouts!)
	var ranch_tack_by_sp := {
		"br_threehorn_tricorn": ["Slot_Tack_BatteringProw"],
		"br_hardshell_glyptodont": ["Slot_Tack_BreakerBarding"],
		"br_staghorn_beetle": ["Slot_Tack_ChitinSaddle"],
		"br_draught_millipede": ["Slot_Tack_LongcrawlerPanniers"],
		"br_ridge_raptor": ["Slot_Tack_ThreeClawWar"],
		"br_arena_tiger": ["Slot_Tack_SabreProwler"],
		"br_jungle_mammoth": ["Slot_Tack_TimberHaul"],
		"br_giant_dragonfly": ["Slot_Tack_ReedSkimmer"],
	}
	var ranch_good_by_tribe := {
		"threehorn": "cured_hides", "hardshell": "roasted_meat", "staghorn": "glow_fungus",
		"longcrawler": "cordage", "raptor": "bone_spears", "tiger": "roasted_meat",
		"mammoth": "grain", "spider": "silk_cloth", "dragonfly": "dried_fish",
	}
	for nb: Dictionary in nomad_berths:
		if str(nb["tier"]) == "lower":
			var np: Vector3 = nb["pos"]
			var ny: float = _add_flat_pad(np.x, np.z, 54.0, 48.0, 18.0)
			# Offset permanent pasture kraal slightly south of the dynamic nomad tent pad so tents & kraal never overlap!
			var kp := Vector3(np.x, ny, np.z + 28.0)
			nb["pos"] = Vector3(np.x, ny, np.z - 14.0)
			nb["hangar_pos"] = Vector3(np.x + 16.0, ny, np.z - 22.0)
			var sp_s: String = str(nb["beast"])
			var tr_s: String = str(nb["tribe"])
			ranches.append({
				"id": str(nb["id"]) + "_kraal",
				"name": str(nb["name"]) + " Pasture",
				"tlaai": str(nb["name"]),
				"tribe": tr_s,
				"species": sp_s,
				"tack": ranch_tack_by_sp.get(sp_s, ["Slot_Tack_ChitinSaddle"]),
				"herd_count": 3,
				"pop": 0,
				"good": str(ranch_good_by_tribe.get(tr_s, "cured_hides")),
				"barn_proto": "br_bldg_raptor_stable" if tr_s in ["raptor", "tiger"] else "br_bldg_great_byre",
				"house_proto": "br_bldg_farmhouse",
				"center": Vector2(kp.x, kp.z),
				"rx": 48.0,
				"rz": 42.0,
				"y": ny,
				"pos": kp,
			})
			clan_camps.append({"id": str(nb["id"]), "name": str(nb["name"]), "tlaai": str(nb["name"]), "pos": nb["pos"]})

	nomad_campground = {
		"name": "South Stair Fair Ground & Confederacy Moot",
		"tlaai": "Tsé-Íí'áh Nda-Moot",
		"pos": fair_ground["pos"],
		"envoy_pos": (fair_ground["pos"] as Vector3) + Vector3(-18.0, 0.0, -10.0),
		"radius": 44.0,
	}

	# 3 Walkable Stream Bridges across the South Spring Irrigation Stream
	brook_bridges = [
		_make_brook_bridge("pr_bridge_south_road", "South Forest-Gate Bridge", Vector2(20.0, 910.0), 5.2),
		_make_brook_bridge("pr_bridge_west_seep",  "West Clearing Ford Bridge", Vector2(-520.0, 120.0), 5.0),
		_make_brook_bridge("pr_bridge_se_pond",    "Southeast Dragonfly Bridge", Vector2(460.0, 1120.0), 5.0),
	]
	var br_s: Dictionary = brook_bridges[0]
	var br_w: Dictionary = brook_bridges[1]
	var br_e: Dictionary = brook_bridges[2]

	ground_trails = [
		# 0: South Stair -> Fair Ground -> Terraces -> Forest Gate -> South Bridge -> Longcrawler Clearing & Mammoth Band
		{"id": "road_south_main", "pts": [
			Vector2(0.0, 608.0), Vector2(0.0, 760.0), Vector2(0.0, 925.0),
			Vector2((br_s["a"] as Vector3).x, (br_s["a"] as Vector3).z),
			Vector2((br_s["b"] as Vector3).x, (br_s["b"] as Vector3).z),
			Vector2(110.0, 1090.0), Vector2(220.0, 1240.0),
		]},
		# 1: Mammoth & Southwest Hardshell Clearing Spur
		{"id": "road_sw_clearing", "pts": [
			Vector2((br_s["b"] as Vector3).x, (br_s["b"] as Vector3).z),
			Vector2(-165.0, 1180.0), Vector2(-640.0, 1060.0), Vector2(-940.0, 1020.0),
		]},
		# 2: West Terrace Gate -> Longcrawler/Threehorn Pastures -> West Bridge -> Threehorn West Clearing
		{"id": "road_west_clearing", "pts": [
			Vector2(0.0, 622.0), Vector2(-395.0, 745.0), Vector2(-820.0, 640.0), Vector2(-860.0, 160.0),
			Vector2((br_w["b"] as Vector3).x, (br_w["b"] as Vector3).z),
			Vector2((br_w["a"] as Vector3).x, (br_w["a"] as Vector3).z),
			Vector2(-1060.0, -320.0),
		]},
		# 3: NW Lift-Road (`West Pasture` <-> `NW Gate` <-> `West Seep Lift` <-> `North Gorge Lift` & `NW Clearing`!)
		{"id": "road_nw_lift", "pts": [
			Vector2(-860.0, 160.0), Vector2(-535.0, 18.0), Vector2(-396.0, -18.0),
			Vector2(-355.0, -395.0), Vector2(0.0, -552.0),
		]},
		{"id": "road_nw_clearing", "pts": [
			Vector2(-535.0, 18.0), Vector2(-740.0, -420.0), Vector2(-860.0, -740.0), Vector2(-640.0, -1080.0),
		]},
		# 4: East Terrace Gate -> Raptor & Tiger Pastures -> Spider Grove & SE Dragonfly Bridge
		{"id": "road_east_pastures", "pts": [
			Vector2(0.0, 622.0), Vector2(395.0, 745.0), Vector2(820.0, 840.0), Vector2(860.0, 360.0), Vector2(760.0, -290.0),
		]},
		{"id": "road_se_dragonfly", "pts": [
			Vector2(395.0, 745.0),
			Vector2((br_e["a"] as Vector3).x, (br_e["a"] as Vector3).z),
			Vector2((br_e["b"] as Vector3).x, (br_e["b"] as Vector3).z),
			Vector2(640.0, 1140.0),
		]},
	]


# ---------------------------------------------------------------------------
# 6. Terrain Heightfield (Broad Natural Sandstone Talus Skirt + North Dry Gorge
#    + 6 Contour Terraces + Deep Stream Channel + Clearing Pads!)
# ---------------------------------------------------------------------------
func is_site_flora_keepout(x: float, z: float, pad_extra: float = 0.0) -> bool:
	# Keep ALL valley trees/understory out of the Mesa + Talus apron (`mesa_norm_r < 1.34`),
	# the North Dry Gorge, the 6 Floor Farm Terraces, Fair Ground, and the 3 Ground Ponds!
	var mr: float = mesa_norm_r(x, z)
	if mr < 1.34 + pad_extra * 0.003:
		return true
	# Floor farm ring & Fair Ground
	if z > 575.0 - pad_extra and z < 945.0 + pad_extra and absf(x) < 405.0 + pad_extra:
		return true
	# North Dry Gorge floor
	var gz_n: float = -650.0 + 24.0 * sin(0.004 * x)
	if absf(x) < 760.0 and absf(z - gz_n) < 44.0 + pad_extra:
		return true
	for wp: Dictionary in water_ponds:
		if str(wp["kind"]) == "ground":
			var dx_p: float = (x - float(wp["x"])) / (float(wp["rx"]) + 8.0 + pad_extra)
			var dz_p: float = (z - float(wp["z"])) / (float(wp["rz"]) + 8.0 + pad_extra)
			if dx_p * dx_p + dz_p * dz_p < 1.0:
				return true
	return false


func raw_terrain_h(x: float, z: float, apply_pads: bool = true) -> float:
	var rv: Vector2 = river_near(x, z)
	var d: float = rv.x
	var s: float = rv.y
	var wl: float = river_level(s)
	var half: float = river_half_at(s)
	var ck: float = cataract_k(s)

	var near_stream: float = smooth01(half + 14.0, half + 150.0, d)
	var h: float = ground_plane(x, z) \
		+ (16.0 * sig2(x + 700.0, z - 500.0, 0.0021) + 6.5 * sig2(x - 400.0, z + 600.0, 0.0065)) * near_stream \
		+ 0.75 * sig2(x, z, 0.031)
	h = maxf(h, wl + 1.15)

	var edge: float = maxf(absf(x), absf(z))
	if edge > 1800.0:
		h += 74.0 * smooth01(1800.0, 3450.0, edge) * (0.5 + 0.5 * fbm2(x * 0.0011 + 2.0, z * 0.0011 - 6.0))

	# North Dry Gorge (`PR.GORGE` along `z(x) = -650 + 24*sin(0.004*x)`, `depth = 26 m`)
	if absf(x) < 920.0:
		var gz_c: float = -650.0 + 24.0 * sin(0.004 * x)
		var gd: float = absf(z - gz_c)
		if gd < 68.0 and Vector2(x, z + 552.0).length() > 54.0: # preserve North Lift landing stage!
			var gu: float = 1.0 - smooth01(14.0, 68.0, gd)
			var gx_fade: float = 1.0 - smooth01(680.0, 920.0, absf(x))
			h -= 22.0 * gu * gx_fade

	# Ground ponds (`South Spring`, `West Seep`, `Dragonfly Pond`) carved `-2.2 m` below rim
	for wp: Dictionary in water_ponds:
		if str(wp["kind"]) == "ground":
			var px_n: float = (x - float(wp["x"])) / float(wp["rx"])
			var pz_n: float = (z - float(wp["z"])) / float(wp["rz"])
			var pr2: float = sqrt(px_n * px_n + pz_n * pz_n)
			if pr2 < 1.35:
				var pu: float = 1.0 - smooth01(0.55, 1.35, pr2)
				h -= 2.35 * pu

	# Broad Natural Red-Sandstone Talus Skirt (`mr` from `1.30` inward to `0.95` rises smoothly by `+62 m`,
	# burying the foot of the vertical sandstone cliff wall naturally with zero cake-stand overhang!
	# Keeps N/S/W Lift Stages & South Stair foot gently graded for clean walk-up access!)
	var mr: float = mesa_norm_r(x, z)
	if mr < 1.32:
		var gate_keep: float = 1.0
		for keep_pt: Vector2 in [Vector2(0.0, -552.0), Vector2(32.0, 580.0), Vector2(-396.0, -18.0)]:
			var kd: float = Vector2(x, z).distance_to(keep_pt)
			if kd < 85.0:
				gate_keep = minf(gate_keep, smooth01(36.0, 85.0, kd))
		var talus_u: float = 1.0 - smooth01(0.92, 1.32, mr)
		h += (58.0 * talus_u * talus_u + 3.2 * talus_u * sig2(x, z, 0.045)) * (0.12 + 0.88 * gate_keep)

	# Deep U-shaped irrigation stream channel (`d < half + 17 m`)
	if d < half + 17.0:
		var bank_top: float = maxf(h, wl + 1.05)
		if d <= half:
			var cu: float = smooth01(0.0, half, d)
			h = wl - (2.30 - 0.45 * ck) + 0.65 * cu * cu
		else:
			h = lerpf(wl - 1.65 + 0.45 * ck, bank_top, smooth01(half, half + 17.0, d))

	if apply_pads and d > half + 13.0 and mr > 1.04:
		for pad: Dictionary in flat_pads:
			var px: float = absf(x - float(pad["x"])) / maxf(1.0, float(pad["rx"]))
			var pz: float = absf(z - float(pad["z"])) / maxf(1.0, float(pad["rz"]))
			var d_box: float = maxf(px, pz)
			var bw_u: float = float(pad["blend"]) / maxf(1.0, minf(float(pad["rx"]), float(pad["rz"])))
			if d_box < 1.0 + bw_u:
				var w_p: float = 1.0 - smooth01(1.0 - bw_u * 0.25, 1.0 + bw_u, d_box)
				h = lerpf(h, float(pad["y"]), w_p)

	return h


func terrain_h(x: float, z: float) -> float:
	return raw_terrain_h(x, z, true)


# ---------------------------------------------------------------------------
# 7. Savanna-Hyperjungle Ecotone Hypertrees (`40` Margin Giants + `200` Far Giants)
# ---------------------------------------------------------------------------
func _build_ecotone_hypertrees() -> void:
	_reseed(710401)
	trees.clear()
	far_trees.clear()
	terrain_mounds.clear()
	occ_tree_count = 0

	var tries: int = 0
	while trees.size() < 40 and tries < 9000:
		tries += 1
		var wx: float = _rr(-1420.0, 1420.0)
		var wz: float = _rr(-1420.0, 1420.0)
		if is_site_flora_keepout(wx, wz, 55.0):
			continue
		if river_dist(wx, wz) < 44.0:
			continue
		var clear_ok: bool = true
		for pad: Dictionary in flat_pads:
			if absf(wx - float(pad["x"])) < float(pad["rx"]) + 52.0 and absf(wz - float(pad["z"])) < float(pad["rz"]) + 52.0:
				clear_ok = false
				break
		if clear_ok:
			for tr_d: Dictionary in ground_trails:
				var pts: Array = tr_d["pts"]
				for i: int in range(pts.size() - 1):
					var p0: Vector2 = pts[i]
					var p1: Vector2 = pts[i + 1]
					if seg_dist2(wx, wz, p0.x, p0.y, p1.x, p1.y) < 34.0:
						clear_ok = false
						break
				if not clear_ok:
					break
		if clear_ok:
			for et: Dictionary in trees:
				if Vector2(float(et["x"]) - wx, float(et["z"]) - wz).length() < 175.0:
					clear_ok = false
					break
		if not clear_ok:
			continue
		# Ecotone mix: more Gate Baobabs (`32%`) along the savannah margin!
		var sp_i: int = 3 if _chance(0.32) else _ri(0, 2)
		var pspec: Dictionary = PR_SPECIES[sp_i]
		trees.append({
			"id": trees.size(),
			"x": wx, "z": wz, "sp": sp_i, "role": "", "tribe": "",
			"H": _rr(float(pspec["h_min"]), float(pspec["h_max"])),
			"rb": _rr(float(pspec["rb_min"]), float(pspec["rb_max"])),
			"crownR": _rr(float(pspec["cr_min"]), float(pspec["cr_max"])),
			"crown0": float(pspec["crown0"]),
			"seed": _ri(1, 1000000),
			"y0": 0.0,
			"plat_id": -1,
		})

	var ftries: int = 0
	while far_trees.size() < 200 and ftries < 10000:
		ftries += 1
		var fx: float = _rr(-3350.0, 3350.0)
		var fz: float = _rr(-3350.0, 3350.0)
		if absf(fx) < 1520.0 and absf(fz) < 1520.0:
			continue
		var fok: bool = true
		for ef: Dictionary in far_trees:
			if Vector2(float(ef["x"]) - fx, float(ef["z"]) - fz).length() < 220.0:
				fok = false
				break
		if fok:
			var fsp: int = 3 if _chance(0.28) else _ri(0, 2)
			var fspec: Dictionary = PR_SPECIES[fsp]
			far_trees.append({
				"x": fx, "z": fz, "sp": fsp,
				"H": _rr(float(fspec["h_min"]), float(fspec["h_max"])),
				"rb": _rr(float(fspec["rb_min"]), float(fspec["rb_max"])),
				"crownR": _rr(float(fspec["cr_min"]), float(fspec["cr_max"])),
				"crown0": float(fspec["crown0"]),
				"seed": _ri(1, 1000000),
				"y0": 0.0,
			})

	for t2: Dictionary in trees:
		t2["y0"] = raw_terrain_h(float(t2["x"]), float(t2["z"]), true) - 1.4
	for ft2: Dictionary in far_trees:
		ft2["y0"] = raw_terrain_h(float(ft2["x"]), float(ft2["z"]), false) - 1.4


# ---------------------------------------------------------------------------
# 8. Unified 100%-Connected 3D Navigation Graph (Valley Roads + 4 Clearings +
#    9 Lower Bands + 6 Farm Terraces + Great South Stair + 4 Capstan Lifts +
#    Main Mesa Ring + Deep Root Cavern + Garden's Mesa + Heart + Fin Bridges!)
# ---------------------------------------------------------------------------
func _build_pinnacle_nav_graph() -> void:
	nav_nodes.clear()
	nav_edges.clear()
	nav_adj.clear()

	# 1. Main Mesa Outer Ring Avenue (`r_x = 215, r_z = 320` around Garden's Mesa at `y = 250 m`) & Crown Plaza Ring!
	var mesa_ring: Array[int] = []
	for i: int in range(28):
		var a: float = float(i) / 28.0 * TAU
		mesa_ring.append(_nav_add(Vector3(cos(a) * 212.0, MESA_TOP_Y, sin(a) * 315.0), -1, 10, "mesa_avenue"))
	for i2: int in range(mesa_ring.size()):
		_nav_edge(mesa_ring[i2], mesa_ring[(i2 + 1) % mesa_ring.size()], "deck")

	var crown_ring: Array[int] = []
	for ci: int in range(12):
		var ca: float = float(ci) / 12.0 * TAU
		crown_ring.append(_nav_add(Vector3(assembly_hall["x"] + cos(ca) * 24.0, MESA_TOP_Y, assembly_hall["z"] + sin(ca) * 24.0), -1, 10, "market"))
	for ci2: int in range(12):
		_nav_edge(crown_ring[ci2], crown_ring[(ci2 + 1) % 12], "deck")
	_nav_edge(crown_ring[0], _nearest_in_list(mesa_ring, Vector3(24.0, MESA_TOP_Y, -268.0)), "deck")
	_nav_edge(crown_ring[6], _nearest_in_list(mesa_ring, Vector3(-24.0, MESA_TOP_Y, -268.0)), "deck")

	var mesa_trunk: Array[int] = []
	mesa_trunk.append_array(mesa_ring)
	mesa_trunk.append_array(crown_ring)

	# South Caravan Market Plaza `(58, 368)`
	var n_caravan: int = _nav_add(Vector3(58.0, MESA_TOP_Y, 368.0), -1, 10, "market")
	_nav_edge(n_caravan, _nearest_in_list(mesa_ring, Vector3(58.0, MESA_TOP_Y, 368.0)), "deck")
	mesa_trunk.append(n_caravan)

	# Connect Mesa Civic Lots & Deep Root Cavern (`portal -> spiral -> subterranean hall`)
	for cv: Dictionary in mesa_civic_lots:
		var cp: Vector3 = cv["pos"]
		var cn: int = _nav_add(cp, -1, 10, "civic")
		_nav_edge(cn, _nearest_in_list(mesa_trunk, cp), "deck")
		cv["nav_id"] = cn

	var n_cav_portal: int = _nav_add(deep_root_cavern["portal_pos"] as Vector3, -1, 10, "cavern_portal")
	var n_cav_hall: int = _nav_add(deep_root_cavern["center"] as Vector3, -1, 9, "cavern_hall")
	_nav_edge(n_cav_portal, _nearest_in_list(mesa_ring, deep_root_cavern["portal_pos"] as Vector3), "deck")
	_nav_edge(n_cav_portal, n_cav_hall, "stair")
	deep_root_cavern["nav_id"] = n_cav_hall

	# 2. Garden's Mesa (`+305 m`) Ring Path + 2 Stairs/Ramps + Heart Climb (`+415 m`)!
	var garden_ring: Array[int] = []
	for gi: int in range(16):
		var ga: float = float(gi) / 16.0 * TAU
		garden_ring.append(_nav_add(Vector3(GARDEN_CENTER.x + cos(ga) * 92.0, GARDEN_TOP_Y, GARDEN_CENTER.y + sin(ga) * 102.0), -1, 12, "garden_ring"))
	for gi2: int in range(16):
		_nav_edge(garden_ring[gi2], garden_ring[(gi2 + 1) % 16], "deck")
	for gl: Dictionary in garden_lots:
		var gp_l: Vector3 = gl["pos"]
		var gn_l: int = _nav_add(gp_l, -1, 12, "garden_house")
		_nav_edge(gn_l, _nearest_in_list(garden_ring, gp_l), "deck")
		gl["nav_id"] = gn_l

	for gst: Dictionary in garden_stairs:
		var nb_s: int = _nav_add(gst["bot"] as Vector3, -1, 10, "stair")
		var nm_s: int = _nav_add(gst["mid"] as Vector3, -1, 11, "stair")
		var nt_s: int = _nav_add(gst["top"] as Vector3, -1, 12, "stair")
		_nav_edge(nb_s, nm_s, "stair")
		_nav_edge(nm_s, nt_s, "stair")
		if str(gst["id"]) == "heart_east_stair":
			_nav_edge(nb_s, _nearest_in_list(garden_ring, gst["bot"] as Vector3), "deck")
		else:
			_nav_edge(nb_s, _nearest_in_list(mesa_ring, gst["bot"] as Vector3), "deck")
			_nav_edge(nt_s, _nearest_in_list(garden_ring, gst["top"] as Vector3), "deck")

	# 3. 7 Wing Fin Roost Rings + Fin Stairs down to Main Mesa + 4 Catenary Rope Bridges!
	var fin_rings: Dictionary = {}
	for fn: Dictionary in rim_fins:
		var pid: int = int(fn["plat_id"])
		if pid < 0:
			continue
		var dy: float = float(fn["deck_y"])
		var fx: float = float(fn["x"])
		var fz: float = float(fn["z"])
		var dr_ring: Array[int] = []
		for ri: int in range(10):
			var ra: float = float(ri) / 10.0 * TAU
			dr_ring.append(_nav_add(Vector3(fx + cos(ra) * 14.5, dy, fz + sin(ra) * 14.5), pid, 14, "roost_ring"))
		for ri2: int in range(10):
			_nav_edge(dr_ring[ri2], dr_ring[(ri2 + 1) % 10], "deck")
		var n_fin_foot: int = _nav_add(Vector3(fx * 0.88, MESA_TOP_Y, fz * 0.88), -1, 10, "fin_stair")
		_nav_edge(n_fin_foot, _nearest_in_list(mesa_ring, Vector3(fx * 0.88, MESA_TOP_Y, fz * 0.88)), "deck")
		_nav_edge(n_fin_foot, dr_ring[0], "stair")
		fin_rings[pid] = dr_ring
		((plats[pid] as Dictionary)["nav_rings"][0] as Dictionary)["inner"] = dr_ring

	for br: Dictionary in bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		var ring_a: Array[int] = fin_rings[int(ha["plat_id"])]
		var ring_b: Array[int] = fin_rings[int(hb["plat_id"])]
		var na_h: int = _nav_add(Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"])), int(ha["plat_id"]), 14, "bridgehead")
		var nb_h: int = _nav_add(Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"])), int(hb["plat_id"]), 14, "bridgehead")
		var n_mid: int = _nav_add(Vector3(0.5 * (float(ha["x"]) + float(hb["x"])), bridge_y(br, 0.5), 0.5 * (float(ha["z"]) + float(hb["z"]))), -1, 14, "bridge")
		_nav_edge(na_h, _nearest_in_list(ring_a, Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"]))), "deck")
		_nav_edge(nb_h, _nearest_in_list(ring_b, Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"]))), "deck")
		_nav_edge(na_h, n_mid, "bridge")
		_nav_edge(n_mid, nb_h, "bridge")

	# 4. Great South Stair (`Mesa Rim <-> Fair Ground`) + Valley Road Network + 4 Capstan Lifts!
	var wp_arr: Array = south_stair["waypoints"]
	var stair_ids: Array[int] = []
	for wi: int in range(wp_arr.size()):
		var swp: Vector3 = wp_arr[wi]
		stair_ids.append(_nav_add(swp, -1, 10 - wi, "south_stair"))
		if wi > 0:
			_nav_edge(stair_ids[wi - 1], stair_ids[wi], "stair")
	_nav_edge(stair_ids[0], _nearest_in_list(mesa_ring, wp_arr[0] as Vector3), "deck")
	var n_fair: int = stair_ids[stair_ids.size() - 1]

	var valley_nodes: Array[int] = [n_fair]
	for tr_d: Dictionary in ground_trails:
		var pts: Array = tr_d["pts"]
		var prev_v: int = -1
		for pi_v: int in range(pts.size()):
			var p2: Vector2 = pts[pi_v]
			var py: float = terrain_h(p2.x, p2.y)
			for bbr: Dictionary in brook_bridges:
				for end_k: String in ["a", "b"]:
					var ep: Vector3 = bbr[end_k]
					if Vector2(ep.x - p2.x, ep.z - p2.y).length() < 4.5:
						py = ep.y
			var existing: int = -1
			for vn_id: int in valley_nodes:
				var vp_n: Vector3 = (nav_nodes[vn_id] as Dictionary)["pos"]
				if Vector2(vp_n.x - p2.x, vp_n.z - p2.y).length() < 10.0:
					existing = vn_id
					break
			if existing < 0:
				existing = _nav_add(Vector3(p2.x, py, p2.y), -1, 0, "country_road")
				valley_nodes.append(existing)
			if prev_v >= 0 and prev_v != existing:
				_nav_edge(prev_v, existing, "ground")
			prev_v = existing

	# Connect 6 Floor Terraces to Fair Ground / South Road
	for tr_f: Dictionary in floor_terraces:
		var z_m: float = 0.5 * (float(tr_f["z0"]) + float(tr_f["z1"]))
		for sx_t: float in [-180.0, 0.0, 180.0]:
			var tn: int = _nav_add(Vector3(sx_t, float(tr_f["y"]), z_m), -1, 0, "terrace")
			_nav_edge(tn, _nearest_in_list(valley_nodes, Vector3(sx_t, float(tr_f["y"]), z_m)), "ground")
			valley_nodes.append(tn)

	# Connect all 4 Working Capstan Lifts (`valley/mesa <-> upper rim`)
	for lf_d: Dictionary in lifts:
		var lbx := Vector3(float(lf_d["x"]), float(lf_d["y0"]), float(lf_d["z"]))
		var ltx := Vector3(float(lf_d["x"]), float(lf_d["y_top"]), float(lf_d["z"]))
		var n_lb: int = _nav_add(lbx, -1, 0, "liftfoot")
		var n_lt: int = _nav_add(ltx, int(lf_d["plat_id"]), 10, "lifthead")
		_nav_edge(n_lb, n_lt, "lift")
		if int(lf_d["id"]) == 3:
			_nav_edge(n_lb, _nearest_in_list(mesa_ring, lbx), "deck")
			_nav_edge(n_lt, _nearest_in_list(garden_ring, ltx), "deck")
		else:
			_nav_edge(n_lb, _nearest_in_list(valley_nodes, lbx), "ground")
			_nav_edge(n_lt, _nearest_in_list(mesa_ring, ltx), "deck")
			valley_nodes.append(n_lb)
		lf_d["nav_bot_id"] = n_lb
		lf_d["nav_top_id"] = n_lt

	# Connect 4 Clearing Hamlets, Yuni Enclave, and all 18 Nomad/Flyer Berths!
	for hm: Dictionary in hamlets:
		var hp: Vector3 = hm["pos"]
		var hn: int = _nav_add(hp, -1, -2, "hamlet")
		_nav_edge(hn, _nearest_in_list(valley_nodes, hp), "ground")
		hm["nav_id"] = hn

	var yn: int = _nav_add(geomancer_enclave["pos"] as Vector3, -1, -2, "enclave")
	_nav_edge(yn, _nearest_in_list(valley_nodes, geomancer_enclave["pos"] as Vector3), "ground")

	for nb: Dictionary in nomad_berths:
		var np_b: Vector3 = nb["pos"]
		var nbn: int = _nav_add(np_b, -1, 10 if str(nb["tier"]) == "upper" else -2, "nomad_berth")
		if str(nb["tier"]) == "upper":
			_nav_edge(nbn, _nearest_in_list(mesa_trunk, np_b), "deck")
		else:
			_nav_edge(nbn, _nearest_in_list(valley_nodes, np_b), "ground")
		nb["nav_id"] = nbn

	# BFS Connectivity Audit across 100% of `nav_nodes`!
	var visited := PackedByteArray()
	visited.resize(nav_nodes.size())
	var q: Array[int] = [0]
	visited[0] = 1
	var reach: int = 1
	var head_i: int = 0
	while head_i < q.size():
		var u: int = q[head_i]
		head_i += 1
		for eid_v: Variant in nav_adj[u]:
			var ed: Dictionary = nav_edges[int(eid_v)]
			var v: int = int(ed["b"]) if int(ed["a"]) == u else int(ed["a"])
			if visited[v] == 0:
				visited[v] = 1
				reach += 1
				q.append(v)
	nav_reachable_count = reach


func _nearest_in_list(ids: Array[int], target: Vector3) -> int:
	var best: int = -1
	var bd2: float = 1e18
	for nid: int in ids:
		var d2: float = ((nav_nodes[nid] as Dictionary)["pos"] as Vector3).distance_squared_to(target)
		if d2 < bd2:
			bd2 = d2
			best = nid
	return best
