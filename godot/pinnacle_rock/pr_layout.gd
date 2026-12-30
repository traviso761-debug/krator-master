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
const PRPlan := preload("res://pinnacle_rock/pr_plan.gd")
# the plan's rock (settlements/pinnacle-rock/src/40-pr-layout.js PR.MESA: 1.2 km north-south by 0.8 km; the exact rims are
# the plan's own tables, PRPlan.norm_r): these are the ellipses' half-axes, for rough bounds only
const MESA_RX := 400.0
const MESA_RZ := 600.0
const MESA_TOP_Y := 250.0
const GARDEN_CENTER := Vector2(0.0, 10.0)
const GARDEN_RX := 212.0
const GARDEN_RZ := 192.0
const GARDEN_TOP_Y := 305.0
const HEART_CENTER := Vector2(-4.0, 10.0)
const HEART_RX := 76.0
const HEART_RZ := 70.0
const HEART_TOP_Y := 415.0
const CAVERN_CENTER := Vector2(-215.0, -205.0)   # PR.TOP.precinct: the Deep Root's stones
const CAVERN_FLOOR_Y := 232.0
const GORGE_Z0 := -730.0        # PR.GORGE's line (z = -730 + 25 sin(0.004 x))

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
var roost_climbs: Array[Dictionary] = []     # the station's climbs up each stack to its decks (PRR.plan)
var roost_shelters: Array[Dictionary] = []   # the keepers' shelters on the decks (PRR.plan)

# the fins' names (the plan's ids; English for the HUD, the Tł'aai for the carved plaques)
const FIN_NAMES := {
	"fin-n0": ["North Wingclaw Fin West", "Tsé-Bit'a' Náhookǫs I"], "fin-n1": ["North Wingclaw Fin East", "Tsé-Bit'a' Náhookǫs II"],
	"fin-e0": ["East Quetzal Fin North", "K'etsaal Tsé-Íí'áh I"], "fin-e1": ["East Quetzal Fin Mid", "K'etsaal Tsé-Íí'áh II"],
	"fin-e2": ["East Quetzal Fin South", "K'etsaal Tsé-Íí'áh III"], "fin-w0": ["West Nightwing Fin North", "Ch'osh-Bit'a' Tsé I"],
	"fin-w1": ["West Nightwing Fin South", "Ch'osh-Bit'a' Tsé II"], "fin-ne": ["Northeast Signal Fin", "Tsé-Ha'a'aah"],
	"fin-sw": ["Southwest Watch Fin", "Tsé-Shádi'ááh-E'e"], "fin-se": ["Southeast Caravan Fin", "Tsé-Ha'a'aah-Shá"],
	"garden-0": ["Garden Pinnacle West Roost", "Dá'ák'eh-Tsé I"], "garden-2": ["Garden Pinnacle North Roost", "Dá'ák'eh-Tsé II"],
	"garden-4": ["Heart Pinnacle Roost", "Ats'íís-Tsé"], "garden-7": ["Garden Pinnacle South Roost", "Dá'ák'eh-Tsé III"],
}
var water_ponds: Array[Dictionary] = []

var assembly_hall: Dictionary = {}
var market_stall_defs: Array[Dictionary] = []
var mesa_civic_lots: Array[Dictionary] = []
var town_civic_lots: Array[Dictionary] = [] # union of mesa + garden + floor civic lots for keepouts & furnishers
var mesa_slots: Array[Dictionary] = []      # procedural double-fronted mesa houses w/ warm occupancy windows
var garden_lots: Array[Dictionary] = []
var rock_cut_facades: Array[Dictionary] = []
var town_kit_lots: Array[Dictionary] = []    # every kit building the plan lays (top, Garden, floor), drawn by KratorMultikitCity

# the houses the sim beds its households in, and what each kit building's keeper does
# the Queue 3 transshipment yard's middle on the floor, outside the east gate (see _build_pads_and_roads)
const TRANSSHIP_YARD := Vector2(905.0, 540.0)
const DWELLING_KEYS := ["br_port_girder_dwelling", "br_port_girder_house", "br_bldg_terrace_row", "br_bldg_great_house"]
const TRADE_OF_KEY := {
	"br_bldg_shophouse": "weaver", "br_bldg_storehouse": "saddler", "br_bldg_beetle_pen": "storehouse", "br_bldg_weaver": "weaver",
	"br_bldg_granary": "granary", "br_bldg_mead_hall": "brewer", "br_bldg_potter": "weaver", "br_bldg_butcher": "butcher",
	"br_bldg_bakehouse": "baker", "br_port_mavs_shrine": "priest", "br_bldg_healer": "fungus_grower", "br_bldg_chief_compound": "guard",
	"br_bldg_tannery": "saddler", "br_bldg_smithy": "scrap_smith", "br_bldg_barracks": "guard", "br_bldg_beacon_tower": "guard",
	"br_bldg_temple": "priest", "br_bldg_school": "weaver", "br_bldg_fungus_house": "fungus_grower", "br_bldg_raptor_stable": "saddler",
	"br_bldg_riders_inn": "innkeeper", "br_bldg_market_hall": "storehouse", "br_bldg_toll_house": "guard", "br_bldg_beast_stage": "storehouse",
	"br_bldg_watch_tower": "guard", "br_bldg_mill": "miller", "br_bldg_hauling_yard": "storehouse", "br_bldg_quarry": "storehouse",
	"br_bldg_ropewalk": "fletcher",
}

var floor_terraces: Array[Dictionary] = []
const LIFT_LEDGE: Array[Vector2] = [Vector2(13.0, -620.6), Vector2(0.0, -620.6), Vector2(-8.5, -620.6), Vector2(-44.0, -620.8)]      # the lift road's first way, before the lift's stage and the mesa's foot
const LIFT_LEDGE_FALL := 8.2
const WEST_TRACK: Array[Vector2] = [Vector2(-764.73, 441.52), Vector2(-714.0, 403.7), Vector2(-694.0, 393.0), Vector2(-677.0, 375.0), Vector2(-659.0, 365.6),
	Vector2(-651.5, 363.2), Vector2(-645.5, 363.6), Vector2(-640.0, 366.6)]      # the west gate's track, between the fields and round the end of the last one
var farm_cells: Array[Dictionary] = []       # PRF.plan's field cells (corners in x, z)
var palisade_runs: Array = []                # PRF.plan's palisade runs (Array[Vector2] each)
var palisade_poly := PackedVector2Array()
var floor_palisade_gates: Array[Dictionary] = []
var floor_watch_posts: Array[Dictionary] = []
var fair_ground: Dictionary = {}
var hamlets: Array[Dictionary] = []
var ranches: Array[Dictionary] = []
var nomad_berths: Array[Dictionary] = [] # all 18 canonical Beast-Rider & Flyer band berths!


static func ground_plane(x: float, z: float) -> float:
	return VALLEY_Y - 0.0032 * (0.35 * x + 0.78 * z)


## 1 on a tier's top rim, < 1 inside it: read on the plan's own rims (the KSTACKS bodies the station drew)
static func mesa_norm_r(x: float, z: float) -> float:
	return PRPlan.norm_r(PRPlan.body("mesa"), x, z)


static func garden_norm_r(x: float, z: float) -> float:
	return PRPlan.norm_r(PRPlan.body("garden-mesa"), x, z)


static func heart_norm_r(x: float, z: float) -> float:
	return PRPlan.norm_r(PRPlan.body("heart-mesa"), x, z)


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
	# The station's plan has no brook inside the palisade (its water is the spring, the paddies and the seep pond: PR.SPRING,
	# PR.POND): this port's forest brook runs outside it, through the western pastures and past the dragonfly pond, so it
	# never crosses a farm cell, a camp or the town's ways.
	var ctrl: Array[Vector2] = [
		Vector2(-1500.0, -480.0), Vector2(-1090.0, -260.0), Vector2(-985.0, 280.0),
		Vector2(-1000.0, 800.0),  Vector2(-700.0, 1340.0),  Vector2(-300.0, 1565.0),
		Vector2(250.0, 1565.0),   Vector2(560.0, 1480.0),   Vector2(980.0, 1520.0),
		Vector2(1650.0, 1620.0),  Vector2(2600.0, 1780.0),  Vector2(3550.0, 1980.0),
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
		var d: float = river_pts[i].distance_to(Vector2(-990.0, 520.0))
		if d < best_d:
			best_d = d
			best_idx = i
	cataracts = [{
		"name": "West Pasture Spillway",
		"tlaai": "Tsé-Tó Baa-Ch'il",
		"x": river_pts[best_idx].x,
		"z": river_pts[best_idx].y,
		"s": river_cum[best_idx],
		"drop": 3.8,
		"run": 22.0,
	}]

	water_ponds = [
		{"id": "south_spring", "name": "South Spring Basin", "tlaai": "Shádi'ááh Tó", "x": -180.0, "z": 720.0, "rx": 40.0, "rz": 26.0, "kind": "ground"},
		{"id": "west_seep",    "name": "West Cliff Seep Pond", "tlaai": "E'e'aah Tsé-Tó", "x": -560.0, "z": -90.0, "rx": 70.0, "rz": 45.0, "kind": "ground"},
		{"id": "dragonfly_pond", "name": "Dragonfly Netted Breeding Pond", "tlaai": "Tániil'áí Be'ek'id", "x": 560.0, "z": 1420.0, "rx": 34.0, "rz": 26.0, "kind": "ground"},
		{"id": "deep_root_pool", "name": "Deep Root Rain Pool", "tlaai": "Kétł'óól Tó-Bił", "x": _cav_pool()[0], "z": _cav_pool()[1], "rx": _cav_pool()[2], "rz": _cav_pool()[2], "y": CAVERN_FLOOR_Y + 0.12, "kind": "cavern"},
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


## a bridge over the brook at the point of it nearest target_pt; reach: how far past the water's edge its ends lie, rise: how high over it
func _make_brook_bridge(br_id: String, br_name: String, target_pt: Vector2, bw: float, reach: float = 8.0, rise: float = 2.05) -> Dictionary:
	var rv: Vector2 = river_near(target_pt.x, target_pt.y)
	var s_br: float = rv.y
	var rp: Dictionary = river_at(s_br)
	var wl: float = river_level(s_br)
	var hw: float = river_half_at(s_br)
	var nx: float = -float(rp["tz"])
	var nz: float = float(rp["tx"])
	var span_half: float = hw + reach
	var deck_y: float = wl + rise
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
	roost_climbs.clear()
	roost_shelters.clear()
	var P: Dictionary = PRPlan.plan()
	var R: Dictionary = P.get("roost", {})

	# THE ROCK, as the station's KSTACKS bodies (settlements/pinnacle-rock/src/45-host-stage.js): the seven spurs, the ten fins
	# (set in from the rim where the station set them), the Garden's sixteen pinnacles and the shrine's balanced rock. Each
	# keeps its lowest bed's half-axes and strike (rx along ry, the angle atan2(z, x)) and its top.
	for b_v: Variant in (P.get("rock", []) as Array):
		var b: Dictionary = b_v
		var bid: String = str(b["id"])
		var b0: Dictionary = (b["beds"] as Array)[0]
		var rec := {"id": bid, "kind": str(b["kind"]), "x": float(b["x"]), "z": float(b["z"]), "y0": float(b["y0"]), "top": float(b["top"]),
			"rx": float(b0["rx"]), "rz": float(b0["rz"]), "ry": float(b0["ry"]), "name": str(b.get("name", ""))}
		if bid.begins_with("spur-"):
			rec["ang"] = atan2(float(b["z"]), float(b["x"]))
			rec["h"] = float(b["top"])
			rec["r"] = 0.5 * (float(b0["rx"]) + float(b0["rz"]))
			mesa_spurs.append(rec)
		elif bid.begins_with("fin-"):
			var names: Array = FIN_NAMES.get(bid, [bid, bid])
			var out2 := Vector2(float(b["x"]), float(b["z"])).normalized()
			rec["name"] = str(names[0])
			rec["tlaai"] = str(names[1])
			rec["y0"] = MESA_TOP_Y
			rec["L"] = float(b0["rx"]) * 2.0
			rec["w"] = float(b0["rz"]) * 2.0
			rec["H"] = float(b["top"]) - MESA_TOP_Y
			rec["wing"] = str(b["wing"]) if b.get("wing") != null else ""
			rec["out"] = out2
			rec["plat_id"] = -1
			rec["deck_y"] = 0.0
			rim_fins.append(rec)
		elif bid.begins_with("garden-") and bid != "garden-mesa":
			var on_heart: bool = float(b["y0"]) > GARDEN_TOP_Y + 20.0
			rec["y0"] = HEART_TOP_Y if on_heart else GARDEN_TOP_Y
			rec["r"] = 0.5 * (float(b0["rx"]) + float(b0["rz"]))
			rec["H"] = float(b["top"]) - float(rec["y0"])
			rec["has_roost_ring"] = bool(b.get("ring", false))
			rec["ring_y"] = 0.0
			garden_spires.append(rec)
		elif bid == "shrine-rock":
			rec["y0"] = MESA_TOP_Y
			rec["r"] = 0.5 * (float(b0["rx"]) + float(b0["rz"]))
			rec["H"] = float(b["top"]) - MESA_TOP_Y
			rec["name"] = "Balanced Rock of the Winged Ones"
			rec["tlaai"] = "Tsé-Dah-Azká"
			shrine_rock = rec

	# THE ROOSTS (PRR.plan, 43-pr-roosts.js): every deck a ring round its stack, its stalls, shelters, climbs and bridges
	var plat_of: Dictionary = {}
	for d_v: Variant in (R.get("decks", []) as Array):
		var D: Dictionary = d_v
		var pid: int = plats.size()
		var inner: Array = D.get("inner", [])
		var outer: Array = D.get("outer", [])
		var rin_t: Array = D.get("rin", [])
		var r_in_m := 0.0
		for v: Variant in rin_t:
			r_in_m += float(v)
		r_in_m /= maxf(1.0, float(rin_t.size()))
		var stack: String = str(D.get("stack", ""))
		var is_main: bool = str(D.get("level", "")) == "stall"
		var p_rec: Dictionary = {
			"id": pid, "plan_id": str(D["id"]), "tree_id": -1, "stack": stack,
			"name": "%s (%s)" % [str(FIN_NAMES.get(stack, [stack])[0]), str(D.get("level", ""))],
			"tlaai": str(FIN_NAMES.get(stack, ["", stack])[1]),
			"kind": "main" if is_main else "look",
			"tribe": str(D.get("wing", "")) if D.get("wing") != null else "",
			"x": float(D["x"]), "z": float(D["z"]), "y": float(D["y"]),
			"R": r_in_m + float(D.get("W", 6.0)), "rt": r_in_m, "W": float(D.get("W", 6.0)),
			"half": r_in_m + float(D.get("W", 6.0)), "inner_poly": inner, "outer_poly": outer, "feet": D.get("feet", []),
			"below": str(D.get("below", "")), "sx": 1.0, "sz": 1.0, "yBottom": float(D["y"]) - 6.0, "lobe": 0.0, "phi": 0.0,
			"levels": [{"k": 0, "y": float(D["y"]), "H": 5.0, "Rin": r_in_m, "Rout": r_in_m + float(D.get("W", 6.0))}],
			"nav_rings": {0: {"inner": []}},
		}
		plats.append(p_rec)
		plat_by_name[str(p_rec["name"])] = p_rec
		plat_of[str(D["id"])] = pid
		if is_main:
			main_plats.append(p_rec)
		else:
			sat_plats.append(p_rec)
	for fn: Dictionary in rim_fins:
		var dk: String = "deck-" + str(fn["id"])
		if plat_of.has(dk):
			fn["plat_id"] = int(plat_of[dk])
			fn["deck_y"] = float((plats[int(plat_of[dk])] as Dictionary)["y"])
	for gs: Dictionary in garden_spires:
		var dk2: String = "deck-" + str(gs["id"])
		if plat_of.has(dk2):
			gs["ring_y"] = float((plats[int(plat_of[dk2])] as Dictionary)["y"])
			gs["plat_id"] = int(plat_of[dk2])
	for r_v: Variant in (R.get("roosts", []) as Array):
		var RS: Dictionary = r_v
		roosts.append({
			"id": roosts.size(), "plan_id": str(RS["id"]), "plat_id": int(plat_of.get(str(RS["plat"]), -1)),
			"fin_id": str((plats[int(plat_of.get(str(RS["plat"]), 0))] as Dictionary)["stack"]),
			"tribe": str(RS.get("wing", "")) if RS.get("wing") != null else "",
			"x": float(RS["x"]), "y": float(RS["y"]), "z": float(RS["z"]), "ox": float(RS["ox"]), "oz": float(RS["oz"]),
			"w": float(RS["w"]), "H": float(RS.get("H", 7.0)), "quad": RS.get("quad", []), "lip_l": 4.2, "big": false,
		})
	for sh_v: Variant in (R.get("shelters", []) as Array):
		var SH: Dictionary = sh_v
		roost_shelters.append({"id": str(SH["id"]), "plat_id": int(plat_of.get(str(SH["deck"]), -1)), "pos": Vector3(float(SH["x"]), float(SH["y"]), float(SH["z"])),
			"ry": float(SH["ry"]), "w": float(SH["w"]), "d": float(SH["d"])})
	for c_v: Variant in (R.get("climbs", []) as Array):
		var C: Dictionary = c_v
		roost_climbs.append({"id": str(C["id"]), "plat_id": int(plat_of.get(str(C["deck"]), -1)),
			"from_plat": int(plat_of.get(str(C["from"]), -1)), "w": float(C.get("w", 1.8)), "pts": _plan_pts3(C["pts"])})
	for b2_v: Variant in (R.get("bridges", []) as Array):
		var BR: Dictionary = b2_v
		var ha: Dictionary = BR["a"]
		var hb: Dictionary = BR["b"]
		bridges.append({
			"id": bridges.size(), "plan_id": str(BR["id"]),
			"a": {"plat_id": int(plat_of.get(str(ha["deck"]), -1)), "x": float(ha["x"]), "y": float(ha["y"]), "z": float(ha["z"])},
			"b": {"plat_id": int(plat_of.get(str(hb["deck"]), -1)), "x": float(hb["x"]), "y": float(hb["y"]), "z": float(hb["z"])},
			"L": float(BR["L"]), "w": float(BR["w"]), "sag": float(BR["sag"]),
		})
	if not plats.is_empty():
		council_plat = plats[0]

	# THE LIFTS (PRR.plan's two: the beast lift down the gorge face, the capstan lift up the south nose). The car runs at the
	# jib's tip; its foot stands on this world's drawn ground there (feed the builder the open world's ground), its head at
	# the rim's level, and a boom carries the way from the head back over the rim to the capstan.
	var lift_names := {"lift-north": "Náhookǫs Naaldlooshii-Lift", "lift-south": "Shádi'ááh Hééł-Lift"}
	for l_v: Variant in (R.get("lifts", []) as Array):
		var LF: Dictionary = l_v
		var foot: Dictionary = LF["foot"]
		var root_d: Dictionary = LF["root"]
		var cap: Dictionary = LF["capstan"]
		var fx2: float = float(foot["x"])
		var fz2: float = float(foot["z"])
		var out_v := Vector2(fx2 - float(root_d["x"]), fz2 - float(root_d["z"])).normalized()
		var y0_l: float = raw_terrain_h(fx2, fz2, false)
		var y_top: float = MESA_TOP_Y
		var y_mid: float = 0.5 * (y0_l + y_top)
		lifts.append({
			"id": lifts.size(), "plan_id": str(LF["id"]), "plat_id": -1, "name": str(LF["name"]), "tlaai": str(lift_names.get(str(LF["id"]), "Tsé-Lift")),
			"x": fx2, "z": fz2, "ox": out_v.x, "oz": out_v.y, "a": atan2(out_v.y, out_v.x),
			"y0": y0_l, "y_mid": y_mid, "y_top": y_top,
			"boom": Vector2(fx2, fz2).distance_to(Vector2(float(cap["x"]), float(cap["z"]))) + 6.0,
			"stops": [
				{"idx": 0, "y": y0_l, "label": "Base Stage (%.0f m)" % y0_l},
				{"idx": 1, "y": y_mid, "label": "Mid Cliff Gallery (%.0f m)" % y_mid},
				{"idx": 2, "y": y_top, "label": "Upper Rim Deck (%.0f m)" % y_top},
			],
			"capstan": Vector3(float(cap["x"]), MESA_TOP_Y, float(cap["z"])),
		})

	# THE STAIR (PRR.plan's: cut in the south nose, its flights and landings, the head and foot gates) and its path down the
	# debris slope; the station's treads are kept, the foot seated on this world's ground
	var S: Dictionary = R.get("stair", {})
	var spts: Array[Vector3] = _plan_pts3(S.get("pts", []))
	var gpts: Array = S.get("ground", [])
	for g_v: Variant in gpts:
		var g: Array = g_v
		spts.append(Vector3(float(g[0]), raw_terrain_h(float(g[0]), float(g[2]), false), float(g[2])))
	var stair_wp: Array[Vector3] = _thin_pts(spts, 12.0)
	var gates: Array = S.get("gates", [])
	south_stair = {
		"name": "The Great South Stair",
		"tlaai": "Tsé-Bił-Haaz'éí",
		"w": float(S.get("w", 3.0)),
		"pts": spts,
		"waypoints": stair_wp,
		"gate_head": Vector3(float((gates[0] as Dictionary)["x"]), MESA_TOP_Y, float((gates[0] as Dictionary)["z"])) if gates.size() > 0 else stair_wp[0],
		"gate_foot": stair_wp[stair_wp.size() - 1],
		# the station's own records, for drawing it as 89-host-roosts.js does: every tread [x, y, z, r, k, rf, w] (r its
		# distance from the mesa's centre, k its flight: even cut in the face, odd a timber return; rf the rock's reach),
		# the head's last tread (shoulder), the landings' slabs, the gates, the path down the slope (2.4 m)
		"raw": S.get("pts", []), "shoulder": int(S.get("shoulder", 0)), "slabs": S.get("slabs", []), "gates": gates,
		"ground": spts.slice((S.get("pts", []) as Array).size()),
		"c": Vector2(float(_mesa_body()["x"]), float(_mesa_body()["z"])),
	}

	# THE GARDEN'S WAYS UP (PRR.plan's ascents: the Garden's stair and its beasts' ramp, the stair up the Heart)
	garden_stairs.clear()
	for a_v: Variant in (R.get("ascents", []) as Array):
		var A: Dictionary = a_v
		var apts: Array[Vector3] = _plan_pts3(A["pts"])
		garden_stairs.append({
			"id": str(A["id"]), "name": str(A["name"]), "kind": str(A.get("kind", "stair")), "body": str(A.get("body", "")),
			"w": 3.4 if str(A.get("kind", "")) == "stair" else 4.2,
			"pts": apts, "waypoints": _thin_pts(apts, 14.0),
			"bot": apts[0], "top": apts[apts.size() - 1], "mid": apts[apts.size() / 2],
		})


## the station's tread lists ([x, y, z, ...] each: a tread's middle, then its riser's foot) as points
static func _plan_pts3(pts_v: Variant) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for p_v: Variant in (pts_v as Array):
		var p: Array = p_v
		if p.size() >= 3:
			out.append(Vector3(float(p[0]), float(p[1]), float(p[2])))
	return out


## a polyline thinned to points about `step` apart (its ends kept), for the walk graph
static func _thin_pts(pts: Array[Vector3], step: float) -> Array[Vector3]:
	var out: Array[Vector3] = []
	if pts.is_empty():
		return out
	out.append(pts[0])
	var acc := 0.0
	for i: int in range(1, pts.size()):
		acc += pts[i].distance_to(pts[i - 1])
		if acc >= step or i == pts.size() - 1:
			out.append(pts[i])
			acc = 0.0
	return out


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
	town_kit_lots.clear()
	var P: Dictionary = PRPlan.plan()
	var stall_goods: Array[String] = ["grain", "roasted_meat", "dried_fish", "glow_fungus", "fungus_ale", "silk_cloth", "leather_tack", "scrap_iron", "bone_spears", "lamp_oil"]
	var tribes_cycle: Array[String] = ["wingclaw", "quetzal", "nightwing", "threehorn", "hardshell", "staghorn", "longcrawler", "raptor", "tiger", "mammoth", "spider", "dragonfly"]

	# THE TOWN ON THE TOP (PRT.plan on core/city, 54-pr-town.js): every lot the station laid, drawn from its own kit piece.
	# The assembly hall is the one Godot-native landmark (the Girder hall's walkable round Tajug, at the hall's lot); the
	# stalls are kit pieces with a hold each; the houses are kit pieces furnished inside (beds, hearths) for the sim.
	for L_v: Variant in ((P.get("town", {}) as Dictionary).get("lots", []) as Array):
		var L: Dictionary = L_v
		if L.get("died") != null:
			continue
		var key: String = str(L["key"])
		var lid: String = str(L["id"])
		var pos := Vector3(float(L["x"]), float(L["y"]), float(L["z"]))
		var ry: float = float(L.get("ry", 0.0))
		if key == "br_port_girder_hall":
			assembly_hall = {"name": "Confederacy Crown Tajug Assembly Hall", "tlaai": "Tsé-Íí'áh Aláahdi-Khaan", "id": lid,
				"x": pos.x, "y": MESA_TOP_Y, "z": pos.z, "R": minf(18.0, float(L["w"]) * 0.45), "rw": 13.0,
				"doors": [0.0, PI * 0.5, PI, -PI * 0.5]}
			continue
		town_kit_lots.append(_kit_lot(L, "town"))
		if key == "br_port_girder_stall":
			market_stall_defs.append({"id": "pr_stall_" + lid, "lot": lid, "pos": pos, "yaw": ry, "kit": true,
				"good": stall_goods[market_stall_defs.size() % stall_goods.size()], "warm": market_stall_defs.size() % 2 == 0})
			continue
		if key in DWELLING_KEYS:
			var fwd := Vector2(sin(ry), cos(ry))
			mesa_slots.append({"id": "pr_home_" + lid, "lot": lid, "k": mesa_slots.size() % 6,
				"kind": "home", "tribe": tribes_cycle[mesa_slots.size() % tribes_cycle.size()],
				"x": pos.x, "y": pos.y, "z": pos.z, "ox": fwd.x, "oz": fwd.y, "kit": true,
				"w": maxf(4.0, float(L["w"]) - 1.6), "d": maxf(4.0, float(L["d"]) - 1.6), "h": maxf(3.0, float(L.get("h", 4.0))),
				"open_above": false})
			continue
		var rec_c: Dictionary = {"id": "pr_" + lid, "lot": lid, "proto": key, "trade": str(TRADE_OF_KEY.get(key, "storehouse")),
			"pos": pos, "yaw": ry, "tier": "mesa", "kit": true, "name": str(L.get("name", ""))}
		mesa_civic_lots.append(rec_c)
		town_civic_lots.append(rec_c)

	# THE GARDEN (PRG.plan, 58-pr-garden.js): its great-houses, the chiefs' compounds and the rock longhouses among the
	# pinnacles, and the storerooms cut in its wall
	var G: Dictionary = P.get("garden", {})
	for H_v: Variant in (G.get("houses", []) as Array):
		var H: Dictionary = H_v
		var gid: String = "garden_" + str(H.get("tag", garden_lots.size()))
		H["id"] = gid
		town_kit_lots.append(_kit_lot(H, "garden"))
		var grec: Dictionary = {"id": "pr_" + gid, "lot": gid, "proto": str(H["key"]), "trade": "guard" if str(H["key"]) == "br_bldg_chief_compound" else "storehouse",
			"pos": Vector3(float(H["x"]), float(H["y"]), float(H["z"])), "yaw": float(H.get("ry", 0.0)), "tier": "garden", "kit": true}
		garden_lots.append(grec)
		town_civic_lots.append(grec)
	for S_v: Variant in (G.get("stores", []) as Array):
		var Sd: Dictionary = S_v
		var sid: String = "store_" + str(Sd.get("tag", rock_cut_facades.size()))
		Sd["id"] = sid
		town_kit_lots.append(_kit_lot(Sd, "garden"))
		rock_cut_facades.append({"id": "pr_" + sid, "lot": sid, "proto": str(Sd["key"]), "kit": true,
			"pos": Vector3(float(Sd["x"]), float(Sd["y"]), float(Sd["z"])), "yaw": float(Sd.get("ry", 0.0))})

	# THE DEEP ROOT as the station lays it (PRD.plan, 57-pr-cavern.js; exported as the plan's `cavern`): the door cut in the
	# Garden's mesa's wall with the kit's carved face round it, the passage in level, down round its newel one and a half
	# turns inside the Garden's mesa, then under the first mesa's top as the passage of the tribes (a niche for each tribe)
	# to the hall (44 by 26 m, 15 m to its vault's crown, 18 m under the top): the lamp niches, the offering ledges, the
	# altar; the light well up to the top, and round it the ring of twelve standing stones and the stack fig
	var CV: Dictionary = P.get("cavern", {})
	var hall: Dictionary = CV.get("hall", {})
	var poly: Array = hall.get("poly", [])
	var hc := Vector2.ZERO
	for q_v: Variant in poly:
		hc += Vector2(float((q_v as Array)[0]), float((q_v as Array)[1]))
	hc /= maxf(1.0, float(poly.size()))
	var ax: Array = (CV.get("axis", {}) as Dictionary).get("u", [1.0, 0.0])
	var u_h := Vector2(float(ax[0]), float(ax[1])).normalized()
	var v_h := Vector2(-u_h.y, u_h.x)
	var hall_l: float = 44.0
	var hall_w: float = 26.0
	if poly.size() == 4:
		var p0 := Vector2(float((poly[0] as Array)[0]), float((poly[0] as Array)[1]))
		var p1 := Vector2(float((poly[1] as Array)[0]), float((poly[1] as Array)[1]))
		var p3 := Vector2(float((poly[3] as Array)[0]), float((poly[3] as Array)[1]))
		hall_l = p0.distance_to(p1)
		hall_w = p0.distance_to(p3)
		u_h = (p1 - p0).normalized()
		v_h = (p3 - p0).normalized()
	var hy: float = float(hall.get("y", CAVERN_FLOOR_Y))
	var well: Dictionary = CV.get("well", {})
	var wc_a: Array = well.get("c", [hc.x, hc.y])
	var well_c := Vector2(float(wc_a[0]), float(wc_a[1]))
	var door: Dictionary = CV.get("door", {})
	var door_p := Vector3(float(door.get("x", hc.x)), float((CV.get("y", {}) as Dictionary).get("door", MESA_TOP_Y)), float(door.get("z", hc.y)))
	var dn_a: Array = door.get("n", [1.0, 0.0])
	var cpath: Array[Vector3] = []
	var cpath_w: Array[float] = []
	for q2_v: Variant in (CV.get("path", []) as Array):
		var q2: Array = q2_v
		cpath.append(Vector3(float(q2[0]), float(q2[1]), float(q2[2])))
		cpath_w.append(float(q2[3]) if q2.size() > 3 else 3.6)
	# the newel the passage turns round: the middle of the legs that go down inside the Garden's mesa
	var sp_c := Vector2.ZERO
	var sp_n: int = 0
	for q3: Vector3 in cpath:
		if q3.y < door_p.y - 0.2 and q3.y > door_p.y - 13.0 and Vector2(q3.x, q3.z).distance_to(Vector2(door_p.x, door_p.z)) < 40.0:
			sp_c += Vector2(q3.x, q3.z)
			sp_n += 1
	sp_c = sp_c / float(sp_n) if sp_n > 0 else Vector2(door_p.x, door_p.z)
	deep_root_cavern = {
		"id": "cavern",
		"name": "The Deep Root Sanctuary",
		"tlaai": "Kétł'óól Hodílzin",
		"center": Vector3(hc.x, hy, hc.y),
		"u": u_h, "v": v_h, "hall_l": hall_l, "hall_w": hall_w,
		"hall_h": float(hall.get("h", 10.0)), "hall_rise": float(hall.get("rise", 5.0)),
		"well_c": well_c, "skylight_r": float(well.get("r1", 3.9)),
		"surface_pos": Vector3(well_c.x, MESA_TOP_Y, well_c.y),
		"portal_pos": door_p,
		"door_n": Vector2(float(dn_a[0]), float(dn_a[1])).normalized(),
		"path": cpath, "path_w": cpath_w, "pass_h": 5.4,
		"spiral_c": sp_c, "spiral_r": 10.0,
		"stones": CV.get("stones", []),
		"fig": CV.get("fig", {}),
		"pool": CV.get("pool", {}),
		# the pieces round the passage and in the hall
		"hall_rx": hall_l * 0.5, "hall_rz": hall_w * 0.5,
	}
	# the rock-cut dressing (the kit's carved face, the twelve tribes' niches, the lamp niches, the offering ledges, the
	# altar) from the Beast Riders' pack, each standing as the station set it against its wall
	var di: int = 0
	for d_v: Variant in (CV.get("dress", []) as Array):
		var Dd: Dictionary = (d_v as Dictionary).duplicate()
		Dd["id"] = "cavern.dress." + str(di)
		town_kit_lots.append(_kit_lot(Dd, "cavern"))
		di += 1


## the rain pool under the light well as the plan sets it: [x, z, r]
static func _cav_pool() -> Array:
	var pl: Dictionary = (PRPlan.plan().get("cavern", {}) as Dictionary).get("pool", {})
	var c: Array = pl.get("c", [CAVERN_CENTER.x, CAVERN_CENTER.y])
	return [float(c[0]), float(c[1]), float(pl.get("r", 3.2))]


## a plan record as a kit lot for KratorMultikitCity ("<kit>:<key>": the Girder and Mav's ports live in their towns' packs)
static func _kit_lot(L: Dictionary, tier: String) -> Dictionary:
	var key: String = str(L["key"])
	var kit: String = "beast-riders"
	if key.begins_with("br_port_girder_"):
		kit = "girder"
	elif key.begins_with("br_port_mavs_"):
		kit = "mavs-refuge"
	return {"id": str(L["id"]), "key": kit + ":" + key, "v": int(L.get("v", 0)), "x": float(L["x"]), "y": float(L["y"]), "z": float(L["z"]),
		"ry": float(L.get("ry", 0.0)), "w": float(L.get("w", 8.0)), "d": float(L.get("d", 8.0)), "h": float(L.get("h", 6.0)), "tier": tier}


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

	# A. THE FARMS (PRF.plan, 55-pr-farms.js): the ring's 637 cells in six terraces measured out from the mesa's foot (crops,
	# orchards, paddies by the spring, pens, gardens, farmsteads), the twelve farmhouses, the palisade's runs, gates and
	# watch posts. Each is seated on this world's drawn ground where it is drawn (the station's ground is the scale model's).
	var P: Dictionary = PRPlan.plan()
	var F: Dictionary = P.get("farms_full", {})
	farm_cells.clear()
	for c_v: Variant in (F.get("cells", []) as Array):
		var C: Dictionary = c_v
		var cn: Array[Vector2] = []
		for q_v: Variant in (C.get("corners", []) as Array):
			cn.append(Vector2(float((q_v as Array)[0]), float((q_v as Array)[1])))
		farm_cells.append({"id": str(C["id"]), "kind": str(C["kind"]), "crop": str(C.get("crop", "")), "terrace": int(C.get("k", 0)),
			"x": float(C["x"]), "z": float(C["z"]), "corners": cn, "along": float(C.get("along", 0.0)), "across": float(C.get("across", 0.0))})
	for t_i: int in range(6):
		floor_terraces.append({"id": "terrace_%d" % t_i, "idx": t_i, "cells": farm_cells.filter(func(c: Dictionary) -> bool: return int(c["terrace"]) == t_i).size()})
	for H_v: Variant in (F.get("houses", []) as Array):
		var Hh: Dictionary = H_v
		var fl: Dictionary = _kit_lot(Hh, "floor")
		fl["seat"] = true
		town_kit_lots.append(fl)
	var PAL: Dictionary = F.get("palisade", {})
	palisade_runs.clear()
	for r_v: Variant in (PAL.get("runs", []) as Array):
		var run: Array[Vector2] = []
		for q2: Variant in ((r_v as Dictionary).get("pts", []) as Array):
			run.append(Vector2(float((q2 as Array)[0]), float((q2 as Array)[1])))
		palisade_runs.append(run)
	var gate_tlaai := ["Tsintah Ch'é'étiin", "Náhookǫs Ch'é'étiin", "E'e'aah Ch'é'étiin", "Ha'a'aah Ch'é'étiin"]
	for gi: int in range((PAL.get("gates", []) as Array).size()):
		var Gt: Dictionary = (PAL["gates"] as Array)[gi]
		Gt["id"] = "palisade_gate_%d" % gi
		var gl: Dictionary = _kit_lot(Gt, "floor")
		gl["seat"] = true
		town_kit_lots.append(gl)
		floor_palisade_gates.append({"id": "palisade_gate_%d" % gi, "name": str(Gt["name"]), "tlaai": gate_tlaai[gi % gate_tlaai.size()],
			"x": float(Gt["x"]), "z": float(Gt["z"]), "a": float(Gt.get("ry", 0.0)), "road": bool(Gt.get("road", false))})
	for pi_p: int in range((PAL.get("posts", []) as Array).size()):
		var Po: Dictionary = (PAL["posts"] as Array)[pi_p]
		Po["id"] = "palisade_post_%d" % pi_p
		var pl: Dictionary = _kit_lot(Po, "floor")
		pl["seat"] = true
		town_kit_lots.append(pl)
		floor_watch_posts.append({"id": str(Po["id"]), "pos": Vector3(float(Po["x"]), 0.0, float(Po["z"]))})

	# the fair ground below the Stair (PR.FAIR)
	fair_ground = {
		"name": "South Stair Fair Ground",
		"tlaai": "Nda-Na'iniihí",
		"pos": Vector3(0.0, 0.0, 820.0),
		"r": 70.0,
	}

	# the bands' grounds (PRC.plan, 56-pr-camps.js): every tent and pen the station pitched, top and floor
	for cp_v: Variant in (P.get("camps", []) as Array):
		var CP: Dictionary = cp_v
		for t_v: Variant in (CP.get("tents", []) as Array):
			var T: Dictionary = t_v
			var tl: Dictionary = _kit_lot(T, "camp")
			tl["seat"] = str(CP.get("ground", "")) != "upper"
			tl["camp"] = str(CP["id"])
			town_kit_lots.append(tl)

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
			# on the brook's far bank, 65 m clear of it (until 2026-12-24 it lay across the water at (-940, 1020)): a house or piece nearer
			# the bank than a ground cell (12.5 m) stands on drawn ground that slopes into the bed (tests/pinnacle_clearings_test.gd)
			"clearing_hardshell_sw", "Hardshell Southwest Clearing", "Ch'osh-Ntł'iz Dá'ák'eh",
			Vector2(-1050.0, 1020.0), 66.0, 56.0, 229, "hardshell",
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
		["pr_band_quetzal_up",    "Quetzal Sovereign Sky-Wing",     "quetzal",     214.0, -198.0, true,  "br_quetzalcoatlus",         Vector3(302.0, MESA_TOP_Y, -144.5), "inter_hub", "Tsé-Íí'áh <-> Maabin Erepyuj Skyway"],
		["pr_band_nightwing_up",  "Nightwing Dusk-Hunter Wing",     "nightwing",  -238.0,  188.0, true,  "br_nightwing_bat",          Vector3(-281.0, MESA_TOP_Y,  96.0), "inter_hub", "Port Goto Night-Recon & Gördar"],
		["pr_band_threehorn_up",  "Threehorn Upper Clan Moot",      "threehorn",  -128.0, -356.0, false, "br_threehorn_tricorn",      Vector3(-41.5, MESA_TOP_Y, -451.0), "rooted",    "West Savanna & North Gorge"],
		["pr_band_hardshell_up",  "Hardshell Upper Shield-Camp",    "hardshell",   196.0,  228.0, false, "br_hardshell_glyptodont",   Vector3( 62.0, MESA_TOP_Y,  428.0), "rooted",    "Talon & Fort Kreia Grain Road"],
		["pr_band_staghorn_up",   "Staghorn Upper Chitin-Camp",     "staghorn",   -156.0,  312.0, false, "br_staghorn_beetle",        Vector3(-39.0, MESA_TOP_Y,  418.0), "inter_hub", "Shade Dasri Oasis & Spore-Woods"],
		["pr_band_longcrawler_up","Longcrawler Upper Train-Camp",   "longcrawler", -76.0,  386.0, false, "br_draught_millipede",      Vector3( 36.0, MESA_TOP_Y,  445.0), "inter_hub", "Tsé-Íí'áh <-> Gördar <-> Fort Kreia"],
		["pr_band_raptor_up",     "Ridge-Raptor Upper Outriders",   "raptor",       82.0,  394.0, false, "br_ridge_raptor",           Vector3( 50.0, MESA_TOP_Y,  463.0), "inter_hub", "Coyote Canyon & Nusidi Frontier"],
		["pr_band_tiger_up",      "Jungle-Tiger Upper Fang-Camp",   "tiger",       154.0,  308.0, false, "br_arena_tiger",            Vector3( 46.0, MESA_TOP_Y,  442.0), "rooted",    "Tsékooh Gorge Stalking Grounds"],
	]
	var camp_at := {}
	for cp2_v: Variant in (P.get("camps", []) as Array):
		camp_at[str((cp2_v as Dictionary)["tribe"]) + ":" + str((cp2_v as Dictionary)["ground"])] = Vector2(float((cp2_v as Dictionary)["x"]), float((cp2_v as Dictionary)["z"]))
	for ubs: Array in upper_berth_specs:
		var cu: Vector2 = camp_at.get(str(ubs[2]) + ":upper", Vector2(float(ubs[3]), float(ubs[4])))
		ubs[3] = cu.x
		ubs[4] = cu.y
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
		var cl: Vector2 = camp_at.get(str(lbs[2]) + ":lower", Vector2(float(lbs[3]), float(lbs[4])))
		var lx_b: float = cl.x
		var lz_b: float = cl.y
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

	# Level the fair ground (PR.FAIR) and the lifts' landing stages
	var fy: float = _add_flat_pad(0.0, 820.0, 110.0, 75.0, 24.0)
	fair_ground["pos"] = Vector3(0.0, fy, 820.0)
	for lf_p: Dictionary in lifts:
		var ly: float = _add_flat_pad(float(lf_p["x"]), float(lf_p["z"]), 12.0, 12.0, 10.0)
		lf_p["y0"] = ly
		lf_p["y_mid"] = 0.5 * (ly + float(lf_p["y_top"]))
		(lf_p["stops"] as Array)[0]["y"] = ly
		(lf_p["stops"] as Array)[1]["y"] = float(lf_p["y_mid"])
	# Queue 3 `transshipment_yard` (Rulings #59, #106): the 1.88 atm Longcrawler-to-Dasri caravan yard, where the bands' millipede
	# strings hand the Shade/Dasri caravans' freight on for Wahat al-Shamal (1165, 652). Not in the station's plan (it predates
	# the venue matrix): this port lays it outside the east gate (the gate toward the NE road), clear of the bands' tracks, as a
	# kit lot seated on the floor (levelled below like the farmhouses) and a civic lot whose store hold is the sim's place.
	var ty_rec: Dictionary = {"id": "pr_transship_yard", "key": "beast-riders:br_bldg_hauling_yard", "v": 0,
		"x": TRANSSHIP_YARD.x, "y": VALLEY_Y, "z": TRANSSHIP_YARD.y, "ry": -PI * 0.5, "w": 25.5, "d": 22.5, "h": 11.0,
		"tier": "floor", "seat": true}
	town_kit_lots.append(ty_rec)
	# a level yard under each farmhouse and gate, and under each band's ground on the floor (its tents' extent)
	for kl: Dictionary in town_kit_lots:
		if str(kl["tier"]) == "floor":
			_add_flat_pad(float(kl["x"]), float(kl["z"]), 0.6 * maxf(float(kl["w"]), float(kl["d"])) + 2.0, 0.6 * maxf(float(kl["w"]), float(kl["d"])) + 2.0, 8.0)
	for cp_v: Variant in (PRPlan.plan().get("camps", []) as Array):
		var CP: Dictionary = cp_v
		if str(CP.get("ground", "")) == "upper":
			continue
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for t_v: Variant in (CP.get("tents", []) as Array):
			var T: Dictionary = t_v
			var r_t: float = 0.5 * maxf(float(T.get("w", 6.0)), float(T.get("d", 6.0))) + 3.0
			lo = Vector2(minf(lo.x, float(T["x"]) - r_t), minf(lo.y, float(T["z"]) - r_t))
			hi = Vector2(maxf(hi.x, float(T["x"]) + r_t), maxf(hi.y, float(T["z"]) + r_t))
		if lo.x < hi.x:
			_add_flat_pad(0.5 * (lo.x + hi.x), 0.5 * (lo.y + hi.y), 0.5 * (hi.x - lo.x), 0.5 * (hi.y - lo.y), 14.0)

	town_civic_lots.append({"id": "pr_transship_yard", "lot": "pr_transship_yard", "proto": "br_bldg_hauling_yard", "trade": "transship",
		"pos": Vector3(TRANSSHIP_YARD.x, terrain_h(TRANSSHIP_YARD.x, TRANSSHIP_YARD.y), TRANSSHIP_YARD.y), "yaw": -PI * 0.5,
		"tier": "floor", "kit": true, "name": "Longcrawler-to-Dasri Transshipment Caravan Yard", "venue": "transshipment_yard", "keep_r": 18.0})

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
			nb["hangar_pos"] = Vector3(np.x + 16.0, ny, np.z - 22.0) if nb["is_flyer"] else Vector3(np.x - 12.0, ny, np.z - 9.5)          # (a ground band ties its beast beside its tents: this far off the longest is clear of the largest pair)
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

	# 4 walkable bridges where the forest road, the western and dragonfly tracks and the Hardshell clearing's track cross the brook
	# (the last one's reach and rise lay its ends on the ground as it is drawn there: tests/pinnacle_clearings_test.gd)
	brook_bridges = [
		_make_brook_bridge("pr_bridge_south_road", "South Forest-Road Bridge", Vector2(0.0, 1565.0), 5.2),
		_make_brook_bridge("pr_bridge_west_seep",  "West Pasture Ford Bridge", Vector2(-990.0, 520.0), 5.0),
		_make_brook_bridge("pr_bridge_se_pond",    "Southeast Dragonfly Bridge", Vector2(700.0, 1480.0), 5.0),
		_make_brook_bridge("pr_bridge_sw_clearing", "Hardshell Clearing Bridge", Vector2(-954.8, 927.7), 5.0, 12.0, 1.85),
	]

	# THE FLOOR'S WAYS, the station's own: the Stair's path down the debris slope, the lift road to the north-west gate, the
	# forest road (PR.ROAD) through the forest gate, the farms' tracks and the terrace way, the bands' tracks to the gates;
	# and this port's tracks out to the region's four clearing hamlets and the Yuni seep, joined to the nearest of them
	var P: Dictionary = PRPlan.plan()
	var R: Dictionary = P.get("roost", {})
	ground_trails = []
	var stair_g: Array = []
	for g_v: Variant in ((R.get("stair", {}) as Dictionary).get("ground", []) as Array):
		stair_g.append(Vector2(float((g_v as Array)[0]), float((g_v as Array)[2])))
	# (the moot stands where this path and the forest road would meet: they go round its tents and its fire, and meet past its hitching rail)
	var rail := Vector2(22.0, 820.0)
	var steps := _thin2(stair_g, 24.0)
	ground_trails.append({"id": "way_stair_path", "steps": steps.size() - 1, "pts": steps + [Vector2(-24.0, 768.0), Vector2(11.0, 796.0), Vector2(21.0, 807.0), rail, Vector2(20.0, 824.4)]})
	for rd_v: Variant in (R.get("roads", []) as Array):
		var rp: Array = []
		for q_v: Variant in ((rd_v as Dictionary).get("pts", []) as Array):
			rp.append(Vector2(float((q_v as Array)[0]), float((q_v as Array)[2])))
		var rt := _thin2(rp, 24.0)
		if str((rd_v as Dictionary)["id"]) == "road-lift":
			# (the plan's begins on the lift's stage and runs 40 m in the mesa's drawn foot: from the shelf before them, down the ledge)
			rt = LIFT_LEDGE + [Vector2(-62.0, -624.0), Vector2(-80.0, -627.0)] + rt.filter(func(q: Vector2) -> bool: return q.x < -90.0)
		ground_trails.append({"id": str((rd_v as Dictionary)["id"]), "pts": rt})
	ground_trails.append({"id": "road_forest", "pts": [rail, Vector2(0.0, 868.0), Vector2(0.0, 1000.0), Vector2(0.0, 1260.0), Vector2(0.0, 1565.0), Vector2(0.0, 1730.0), Vector2(0.0, 2400.0)]})
	for tk_v: Variant in ((P.get("farms_full", {}) as Dictionary).get("tracks", []) as Array):
		var tp: Array = []
		for q2_v: Variant in ((tk_v as Dictionary).get("pts", []) as Array):
			tp.append(Vector2(float((q2_v as Array)[0]), float((q2_v as Array)[1])))
		var tt := _thin2(tp, 24.0)
		if str((tk_v as Dictionary).get("name", "")) == "the track from the west gate":
			# (the plan's runs straight through three fields)
			tt = tt.filter(func(q: Vector2) -> bool: return q.x < -770.0) + WEST_TRACK
			_fields_back_from(WEST_TRACK, 2.3)
			_fields_back_from(WEST_TRACK.slice(5), 4.3)          # (the beasts turn round there)
		ground_trails.append({"id": "farm_" + str((tk_v as Dictionary).get("name", "")).validate_node_name(), "pts": tt})
	for ct_v: Variant in ((P.get("camps_full", {}) as Dictionary).get("tracks", []) as Array):
		var cp: Array = []
		for q3_v: Variant in ((ct_v as Dictionary).get("pts", []) as Array):
			cp.append(Vector2(float((q3_v as Array)[0]), float((q3_v as Array)[1])))
		ground_trails.append({"id": str((ct_v as Dictionary)["id"]), "pts": _thin2(cp, 24.0)})
	# out to the clearings and the seep lease: from the nearest point of the station's ways, over the brook's bridges
	var outs: Array = []
	for hm2: Dictionary in hamlets:
		outs.append(hm2["center"] as Vector2)
	outs.append(Vector2((geomancer_enclave["pos"] as Vector3).x, (geomancer_enclave["pos"] as Vector3).z))
	for o: Vector2 in outs:
		var best := Vector2.ZERO
		var bd := INF
		for tr0: Dictionary in ground_trails:
			for q4: Vector2 in (tr0["pts"] as Array):
				var d4: float = q4.distance_to(o)
				if d4 < bd:
					bd = d4
					best = q4
		var ends: Array = _bridge_between(best, o)
		ground_trails.append({"id": "track_out_%d_%d" % [int(o.x), int(o.y)],
			"pts": _thin2([best, o], 40.0) if ends.is_empty() else _thin2([best, ends[0]], 40.0) + _thin2([ends[1], o], 40.0)})
	# the transshipment yard's spur in from the east gate
	for gt_t: Dictionary in floor_palisade_gates:
		if str(gt_t["name"]).begins_with("the east gate"):
			ground_trails.append({"id": "track_transship_yard", "pts": [Vector2(float(gt_t["x"]), float(gt_t["z"])), TRANSSHIP_YARD]})


## the fields beside a track end `gap` metres short of its middle: either long side of one that comes nearer is cut back from the end next to the track
func _fields_back_from(track: Array, gap: float) -> void:
	for fc: Dictionary in farm_cells:
		var cn: Array[Vector2] = fc["corners"]
		if cn.size() != 4:
			continue
		for k: int in range(1, track.size()):
			for i: int in [0, 2]:
				var off := func(c: Vector2) -> float: return Geometry2D.get_closest_point_to_segment(c, track[k - 1], track[k]).distance_to(c)
				var near: int = i if off.call(cn[i]) < off.call(cn[i + 1]) else i + 1
				while cn[i].distance_to(cn[i + 1]) > 1.0:
					var q := Geometry2D.get_closest_points_between_segments(cn[i], cn[i + 1], track[k - 1], track[k])
					if q[0].distance_to(q[1]) >= gap:
						break
					cn[near] = cn[near].move_toward(cn[near ^ 1], 0.1)


## the two ends, in the order walked, of the bridge that takes a straight track from p to q over the brook (none: it stays dry)
func _bridge_between(p: Vector2, q: Vector2) -> Array:
	var n: int = maxi(1, int(ceil(p.distance_to(q) / 4.0)))
	for i: int in range(n + 1):
		var w: Vector2 = p.lerp(q, float(i) / float(n))
		if river_dist(w.x, w.y) >= 0.0:
			continue
		var ends: Array = []
		var bd: float = INF
		for br: Dictionary in brook_bridges:
			var a := Vector2((br["a"] as Vector3).x, (br["a"] as Vector3).z)
			var b := Vector2((br["b"] as Vector3).x, (br["b"] as Vector3).z)
			var d: float = Geometry2D.get_closest_point_to_segment(w, a, b).distance_to(w)
			if d < bd:
				bd = d
				ends = [a, b] if p.distance_to(a) < p.distance_to(b) else [b, a]
		return ends
	return []


static func _thin2(pts: Array, step: float) -> Array:
	var out: Array = []
	if pts.is_empty():
		return out
	out.append(pts[0])
	for i: int in range(1, pts.size()):
		var a2: Vector2 = out[out.size() - 1]
		var b2: Vector2 = pts[i]
		var dd: float = a2.distance_to(b2)
		if dd >= step or i == pts.size() - 1:
			var n: int = maxi(1, int(ceil(dd / (step * 2.0))))
			for k: int in range(1, n + 1):
				out.append(a2.lerp(b2, float(k) / float(n)))
	return out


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
	if _in_farm_ring(x, z, pad_extra):
		return true
	# North Dry Gorge floor
	var gz_n: float = GORGE_Z0 + 25.0 * sin(0.004 * x)
	if absf(x) < 760.0 and absf(z - gz_n) < 44.0 + pad_extra:
		return true
	for wp: Dictionary in water_ponds:
		if str(wp["kind"]) == "ground":
			var dx_p: float = (x - float(wp["x"])) / (float(wp["rx"]) + 8.0 + pad_extra)
			var dz_p: float = (z - float(wp["z"])) / (float(wp["rz"]) + 8.0 + pad_extra)
			if dx_p * dx_p + dz_p * dz_p < 1.0:
				return true
	return false


var _mesa_b: Dictionary = {}


func _mesa_body() -> Dictionary:
	if _mesa_b.is_empty():
		_mesa_b = PRPlan.body("mesa")
	return _mesa_b


## inside the palisade's ring (PRF.plan: the farms, the fair ground, the Stair's foot), where no forest grows
func _in_farm_ring(x: float, z: float, pad: float = 0.0) -> bool:
	if palisade_poly.is_empty():
		for run_v: Variant in palisade_runs:
			for q: Vector2 in (run_v as Array):
				palisade_poly.append(q)
		if palisade_poly.size() > 2:
			# the ring is open against the mesa's foot: close it there
			palisade_poly.append(Vector2(0.0, 300.0))
	if palisade_poly.size() < 3:
		return false
	if Geometry2D.is_point_in_polygon(Vector2(x, z), palisade_poly):
		return true
	return pad > 0.0 and Geometry2D.is_point_in_polygon(Vector2(x, z + pad), palisade_poly)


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
		var gz_c: float = GORGE_Z0 + 25.0 * sin(0.004 * x)   # PR.GORGE: under the north rim
		var gd: float = absf(z - gz_c)
		if gd < 68.0 and Vector2(x, z + 608.0).length() > 54.0: # preserve the beast lift's landing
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

	# THE DEBRIS APRON the station piles against the mesa's foot (the Stair's path down it, PRR.plan's stair ground): about
	# 88 m above the plan's floor (y -8) at the foot, falling away over 145 m. In absolute height it meets this world's
	# plain (about 25 m) some 80 m out, so the apron is the plan's own wherever it stands above the plain: the Stair's foot,
	# both lifts' feet and the debris slope's path stand where the station planned them.
	var mr: float = mesa_norm_r(x, z)
	var fd: float = PRPlan.foot_d(_mesa_body(), x, z)
	if fd < 150.0:
		# level at the foot's height under the rock (the cliff covers it; rising further would poke through the beds)
		var prof: float = pow(clampf(1.0 - fd / 145.0, 0.0, 1.0), 1.25)
		var apron_y: float = -8.0 + 88.0 * prof + 1.6 * sig2(x, z, 0.045) * clampf(prof, 0.0, 1.0)
		h = maxf(h, apron_y)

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

		# the ledge the lift road goes down on: level before the lift, then an even fall to the debris slope
		if x > LIFT_LEDGE[3].x - 11.0 and x < LIFT_LEDGE[0].x + 16.0 and z < LIFT_LEDGE[0].y + 11.0 and z > LIFT_LEDGE[3].y - 11.0 and not lifts.is_empty():
			var q := Vector2(x, z)
			var on := Geometry2D.get_closest_point_to_segment(q, LIFT_LEDGE[0] + Vector2(5.0, 0.0), LIFT_LEDGE[3])
			var fall: float = clampf((LIFT_LEDGE[2].x - on.x) / (LIFT_LEDGE[2].x - LIFT_LEDGE[3].x), 0.0, 1.0)
			h = lerpf(h, float(lifts[0]["y0"]) - LIFT_LEDGE_FALL * fall, 1.0 - smooth01(4.0, 11.0, q.distance_to(on)))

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
	var P: Dictionary = PRPlan.plan()

	# 1. THE TOP: the town's streets and squares as the station laid them (PRT.plan's ways), joined where they meet
	var mesa_trunk: Array[int] = _nav_ways(((P.get("town", {}) as Dictionary).get("ways", []) as Array), MESA_TOP_Y, 10, "mesa_street")
	var mesa_ring: Array[int] = mesa_trunk
	if assembly_hall.has("x"):
		var hp := Vector3(float(assembly_hall["x"]), MESA_TOP_Y, float(assembly_hall["z"]))
		var hn: int = _nav_add(hp, -1, 10, "market")
		_nav_edge(hn, _nearest_in_list(mesa_trunk, hp), "deck")
		mesa_trunk.append(hn)
	for cv: Dictionary in mesa_civic_lots:
		var cp: Vector3 = cv["pos"]
		var cn: int = _nav_add(cp, -1, 10, "civic")
		_nav_edge(cn, _nearest_in_list(mesa_trunk, cp), "deck")
		cv["nav_id"] = cn
	for sl: Dictionary in mesa_slots:
		var sp := Vector3(float(sl["x"]), float(sl["y"]), float(sl["z"]))
		var sn: int = _nav_add(sp, -1, 10, "home")
		_nav_edge(sn, _nearest_in_list(mesa_trunk, sp), "deck")
		sl["nav_id"] = sn
	for st: Dictionary in market_stall_defs:
		var stp: Vector3 = st["pos"]
		var stn: int = _nav_add(stp, -1, 10, "market")
		_nav_edge(stn, _nearest_in_list(mesa_trunk, stp), "deck")
		st["nav_id"] = stn

	var n_cav_portal: int = _nav_add(deep_root_cavern["portal_pos"] as Vector3, -1, 10, "cavern_portal")
	var n_cav_hall: int = _nav_add(deep_root_cavern["center"] as Vector3, -1, 9, "cavern_hall")
	_nav_edge(n_cav_portal, _nearest_in_list(mesa_trunk, deep_root_cavern["portal_pos"] as Vector3), "deck")
	var prev_c: int = n_cav_portal
	var cwp: Array[Vector3] = _thin_pts(deep_root_cavern["path"] as Array[Vector3], 8.0)
	for ci: int in range(1, cwp.size() - 1):
		var pa_c: Vector3 = (nav_nodes[prev_c] as Dictionary)["pos"] as Vector3
		var pb_c: Vector3 = cwp[ci]
		var n_sub_c: int = maxi(1, int(ceil(pa_c.distance_to(pb_c) / 16.0)))
		for sc_i: int in range(1, n_sub_c + 1):
			var nc: int = _nav_add(pa_c.lerp(pb_c, float(sc_i) / float(n_sub_c)), -1, 9, "cavern_passage")
			_nav_edge(prev_c, nc, "stair")
			prev_c = nc
	var pa_end: Vector3 = (nav_nodes[prev_c] as Dictionary)["pos"] as Vector3
	var pb_end: Vector3 = deep_root_cavern["center"] as Vector3
	var n_end_c: int = maxi(1, int(ceil(pa_end.distance_to(pb_end) / 16.0)))
	for sc_e: int in range(1, n_end_c):
		var nc_e: int = _nav_add(pa_end.lerp(pb_end, float(sc_e) / float(n_end_c)), -1, 9, "cavern_passage")
		_nav_edge(prev_c, nc_e, "stair")
		prev_c = nc_e
	_nav_edge(prev_c, n_cav_hall, "stair")
	deep_root_cavern["nav_id"] = n_cav_hall

	# 2. THE GARDEN'S MESA AND THE HEART: the Garden's paths (PRG.plan), its ascents (PRR.plan's stair, ramp and Heart stair)
	var garden_ring: Array[int] = _nav_ways(((P.get("garden", {}) as Dictionary).get("ways", []) as Array), GARDEN_TOP_Y, 12, "garden_path")
	for gl: Dictionary in garden_lots:
		var gp_l: Vector3 = gl["pos"]
		var gn_l: int = _nav_add(gp_l, -1, 12, "garden_house")
		if garden_ring.is_empty():
			garden_ring.append(gn_l)
		else:
			_nav_edge(gn_l, _nearest_in_list(garden_ring, gp_l), "deck")
		gl["nav_id"] = gn_l
	for rf: Dictionary in rock_cut_facades:
		var rp: Vector3 = rf["pos"]
		var rn: int = _nav_add(rp, -1, 10, "rock_store")
		_nav_edge(rn, _nearest_in_list(mesa_trunk, rp), "deck")
	var heart_top: Array[int] = []
	for gst: Dictionary in garden_stairs:
		var wps: Array[Vector3] = gst["waypoints"]
		var ids: Array[int] = []
		for wi: int in range(wps.size()):
			ids.append(_nav_add(wps[wi], -1, 11, "stair"))
			if wi > 0:
				_nav_edge(ids[wi - 1], ids[wi], "stair")
		if str(gst["body"]) == "heart-mesa":
			_nav_edge(ids[0], _nearest_in_list(garden_ring, wps[0]), "deck")
			heart_top.append(ids[ids.size() - 1])
		else:
			_nav_edge(ids[0], _nearest_in_list(mesa_trunk, wps[0]), "deck")
			_nav_edge(ids[ids.size() - 1], _nearest_in_list(garden_ring, wps[wps.size() - 1]), "deck")

	# 3. THE ROOSTS: each deck's ring (its own inner and outer edges), the climbs up each stack, the bridges between decks
	var deck_rings: Dictionary = {}
	for pl: Dictionary in plats:
		var pid: int = int(pl["id"])
		var inner: Array = pl.get("inner_poly", [])
		var outer: Array = pl.get("outer_poly", [])
		var ring: Array[int] = []
		var n_s: int = 12
		for ri: int in range(n_s):
			var k: int = int(float(ri) / float(n_s) * float(maxi(1, inner.size())))
			var pos := Vector3(float(pl["x"]), float(pl["y"]), float(pl["z"]))
			if k < inner.size() and k < outer.size():
				var a_i: Array = inner[k]
				var a_o: Array = outer[k]
				pos = Vector3(0.5 * (float(a_i[0]) + float(a_o[0])), float(pl["y"]), 0.5 * (float(a_i[1]) + float(a_o[1])))
			ring.append(_nav_add(pos, pid, 14, "roost_ring"))
		for ri2: int in range(n_s):
			_nav_edge(ring[ri2], ring[(ri2 + 1) % n_s], "deck")
		deck_rings[pid] = ring
		((pl["nav_rings"] as Dictionary)[0] as Dictionary)["inner"] = ring
	for cl: Dictionary in roost_climbs:
		var cpts: Array[Vector3] = _thin_pts(cl["pts"] as Array[Vector3], 10.0)
		if cpts.is_empty() or not deck_rings.has(int(cl["plat_id"])):
			continue
		var cids: Array[int] = []
		for ci: int in range(cpts.size()):
			cids.append(_nav_add(cpts[ci], -1, 13, "climb"))
			if ci > 0:
				_nav_edge(cids[ci - 1], cids[ci], "stair")
		var fp: int = int(cl["from_plat"])
		var base: Array[int] = mesa_trunk
		if fp >= 0 and deck_rings.has(fp):
			base = deck_rings[fp]
		elif cpts[0].y > HEART_TOP_Y - 3.0 and not heart_top.is_empty():
			base = heart_top
		elif cpts[0].y > GARDEN_TOP_Y - 3.0:
			base = garden_ring
		_nav_edge(cids[0], _nearest_in_list(base, cpts[0]), "deck")
		_nav_edge(cids[cids.size() - 1], _nearest_in_list(deck_rings[int(cl["plat_id"])], cpts[cpts.size() - 1]), "deck")
	for br: Dictionary in bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		if not deck_rings.has(int(ha["plat_id"])) or not deck_rings.has(int(hb["plat_id"])):
			continue
		var pa := Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"]))
		var pb := Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"]))
		var na_h: int = _nav_add(pa, int(ha["plat_id"]), 14, "bridgehead")
		var nb_h: int = _nav_add(pb, int(hb["plat_id"]), 14, "bridgehead")
		var n_mid: int = _nav_add(Vector3(0.5 * (pa.x + pb.x), bridge_y(br, 0.5), 0.5 * (pa.z + pb.z)), -1, 14, "bridge")
		_nav_edge(na_h, _nearest_in_list(deck_rings[int(ha["plat_id"])], pa), "deck")
		_nav_edge(nb_h, _nearest_in_list(deck_rings[int(hb["plat_id"])], pb), "deck")
		_nav_edge(na_h, n_mid, "bridge")
		_nav_edge(n_mid, nb_h, "bridge")

	# 4. THE STAIR, the floor's ways and the two lifts
	var wp_arr: Array = south_stair["waypoints"]
	var stair_ids: Array[int] = []
	for wi2: int in range(wp_arr.size()):
		stair_ids.append(_nav_add(wp_arr[wi2] as Vector3, -1, 10, "south_stair"))
		if wi2 > 0:
			_nav_edge(stair_ids[wi2 - 1], stair_ids[wi2], "stair")
	_nav_edge(stair_ids[0], _nearest_in_list(mesa_trunk, wp_arr[0] as Vector3), "deck")
	var n_fair: int = stair_ids[stair_ids.size() - 1]
	var valley_nodes: Array[int] = [n_fair]
	for tr_d: Dictionary in ground_trails:
		var pts: Array = tr_d["pts"]
		var prev_v: int = -1
		for pi_t: int in range(pts.size()):
			var p2: Vector2 = pts[pi_t]
			var py: float = _valley_pt_y(p2)
			var existing: int = -1
			for vn_id: int in valley_nodes:
				var vp_n: Vector3 = (nav_nodes[vn_id] as Dictionary)["pos"]
				if Vector2(vp_n.x - p2.x, vp_n.z - p2.y).length() < 12.0:
					existing = vn_id
					break
			if existing < 0:
				existing = _nav_add(Vector3(p2.x, py, p2.y), -1, 0, "country_road")
				valley_nodes.append(existing)
			if prev_v >= 0 and prev_v != existing:
				_valley_chain(prev_v, existing, valley_nodes, 48.0)
			prev_v = existing

	# Farm-terrace lanes across the 6 floor terraces around the mesa's apron (so every Terrace Farmer and farmstead
	# stands well within OFF_WAY_M of a way, and a continuous ring skirts the mesa without ever crossing its rock)
	var by_terrace := {}
	for fc_v: Variant in farm_cells:
		var fc: Dictionary = fc_v
		var tk: int = int(fc.get("terrace", 0))
		if not by_terrace.has(tk):
			by_terrace[tk] = []
		(by_terrace[tk] as Array).append(fc)
	var farm_ring_nodes: Array[int] = []
	for tk_v: Variant in by_terrace.keys():
		var cells_t: Array = by_terrace[tk_v]
		cells_t.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			return atan2(float(a["z"]), float(a["x"])) < atan2(float(b["z"]), float(b["x"])))
		var ring_t: Array[int] = []
		for fc_d: Dictionary in cells_t:
			var fp2 := Vector2(float(fc_d["x"]), float(fc_d["z"]))
			if PRPlan.foot_d(_mesa_body(), fp2.x, fp2.y) < 4.0:
				continue
			var too_close := false
			for rid: int in ring_t:
				var rp3: Vector3 = (nav_nodes[rid] as Dictionary)["pos"]
				if Vector2(rp3.x - fp2.x, rp3.z - fp2.y).length() < 36.0:
					too_close = true
					break
			if too_close:
				continue
			var near_ex: int = -1
			for vn_id: int in valley_nodes:
				var vp_n: Vector3 = (nav_nodes[vn_id] as Dictionary)["pos"]
				if Vector2(vp_n.x - fp2.x, vp_n.z - fp2.y).length() < 20.0:
					near_ex = vn_id
					break
			var fn_id: int = near_ex if near_ex >= 0 else _nav_add(Vector3(fp2.x, _valley_pt_y(fp2), fp2.y), -1, 0, "farm_lane")
			if near_ex < 0:
				valley_nodes.append(fn_id)
			ring_t.append(fn_id)
			farm_ring_nodes.append(fn_id)
		for ri_f: int in range(ring_t.size()):
			var u_f: int = ring_t[ri_f]
			var v_f: int = ring_t[(ri_f + 1) % ring_t.size()]
			if u_f == v_f:
				continue
			var pu_f: Vector3 = (nav_nodes[u_f] as Dictionary)["pos"]
			var pv_f: Vector3 = (nav_nodes[v_f] as Dictionary)["pos"]
			var d_f: float = Vector2(pu_f.x - pv_f.x, pu_f.z - pv_f.z).length()
			if d_f < 140.0 and _valley_seg_clears_mesa(Vector2(pu_f.x, pu_f.z), Vector2(pv_f.x, pv_f.z)):
				_valley_chain(u_f, v_f, valley_nodes, 48.0)
	# Cross-link nearby farm-lane & trail nodes (< 78 m, clear of mesa rock) so radial tracks and terrace arcs meet cleanly
	for fi_a: int in range(farm_ring_nodes.size()):
		var ua: int = farm_ring_nodes[fi_a]
		var pa_f: Vector3 = (nav_nodes[ua] as Dictionary)["pos"]
		var best_t: int = -1
		var best_d: float = 78.0
		for vn_id: int in valley_nodes:
			if vn_id == ua:
				continue
			var pb_f: Vector3 = (nav_nodes[vn_id] as Dictionary)["pos"]
			var d_ft: float = Vector2(pa_f.x - pb_f.x, pa_f.z - pb_f.z).length()
			if d_ft > 1.0 and d_ft < best_d and not _nav_has_edge(ua, vn_id):
				if _valley_seg_clears_mesa(Vector2(pa_f.x, pa_f.z), Vector2(pb_f.x, pb_f.z)):
					best_d = d_ft
					best_t = vn_id
		if best_t >= 0:
			_valley_chain(ua, best_t, valley_nodes, 48.0)

	for lf_d: Dictionary in lifts:
		var lbx := Vector3(float(lf_d["x"]), float(lf_d["y0"]), float(lf_d["z"]))
		var ltx := Vector3(float(lf_d["x"]), float(lf_d["y_top"]), float(lf_d["z"]))
		var n_lb: int = _nav_add(lbx, -1, 0, "liftfoot")
		var n_lt: int = _nav_add(ltx, int(lf_d["plat_id"]), 10, "lifthead")
		_nav_edge(n_lb, n_lt, "lift")
		var lb_near: int = _nearest_valley_clear(valley_nodes, lbx)
		_valley_chain(n_lb, lb_near, valley_nodes, 48.0)
		_nav_edge(n_lt, _nearest_in_list(mesa_trunk, ltx), "deck")
		valley_nodes.append(n_lb)
		lf_d["nav_bot_id"] = n_lb
		lf_d["nav_top_id"] = n_lt

	# 5. The clearings, the ranches, the seep lease and the eighteen bands' grounds
	for hm: Dictionary in hamlets:
		var hp2: Vector3 = hm["pos"]
		var hn2: int = _nav_add(hp2, -1, -2, "hamlet")
		_valley_chain(hn2, _nearest_valley_clear(valley_nodes, hp2), valley_nodes, 48.0)
		valley_nodes.append(hn2)
		hm["nav_id"] = hn2
	for rn_d: Dictionary in ranches:
		var rp2: Vector3 = rn_d["pos"]
		var rnn: int = _nav_add(rp2, -1, -2, "ranch")
		_valley_chain(rnn, _nearest_valley_clear(valley_nodes, rp2), valley_nodes, 48.0)
		valley_nodes.append(rnn)
		rn_d["nav_id"] = rnn
	var yn: int = _nav_add(geomancer_enclave["pos"] as Vector3, -1, -2, "enclave")
	_valley_chain(yn, _nearest_valley_clear(valley_nodes, geomancer_enclave["pos"] as Vector3), valley_nodes, 48.0)
	valley_nodes.append(yn)
	for nb: Dictionary in nomad_berths:
		var np_b: Vector3 = nb["pos"]
		var nbn: int = _nav_add(np_b, -1, 10 if str(nb["tier"]) == "upper" else -2, "nomad_berth")
		if str(nb["tier"]) == "upper":
			_nav_edge(nbn, _nearest_in_list(mesa_trunk, np_b), "deck")
		else:
			_valley_chain(nbn, _nearest_valley_clear(valley_nodes, np_b), valley_nodes, 48.0)
			valley_nodes.append(nbn)
		nb["nav_id"] = nbn

	# Join any separate valley components strictly along mesa-clearing ground segments (never cutting through mesa rock!)
	_connect_valley_components(valley_nodes, n_fair)

	# BFS: every node reached from the first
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


## a set of the station's ways (polylines of [x, z]) as walk nodes on a level top: nodes about 12 m apart, one node where
## ways meet (within 4 m), each way's nodes chained; returns the nodes, and joins any piece left apart to the largest
func _nav_ways(ways: Array, y: float, lvl: int, tag: String) -> Array[int]:
	var out: Array[int] = []
	var grid := {}
	var piece_of := {}
	for w_v: Variant in ways:
		var pts: Array = (w_v as Dictionary).get("pts", [])
		var prev := -1
		var acc := 0.0
		for i: int in range(pts.size()):
			var q: Array = pts[i]
			var p := Vector2(float(q[0]), float(q[1]))
			if i > 0:
				var qp: Array = pts[i - 1]
				acc += p.distance_to(Vector2(float(qp[0]), float(qp[1])))
			if i > 0 and i < pts.size() - 1 and acc < 12.0:
				continue
			acc = 0.0
			var key := Vector2i(int(floor(p.x / 4.0)), int(floor(p.y / 4.0)))
			var nid: int = int(grid.get(key, -1))
			if nid < 0:
				nid = _nav_add(Vector3(p.x, y, p.y), -1, lvl, tag)
				for dx: int in range(-1, 2):
					for dz: int in range(-1, 2):
						var k2 := Vector2i(key.x + dx, key.y + dz)
						if not grid.has(k2):
							grid[k2] = nid
				out.append(nid)
			if prev >= 0 and prev != nid:
				_nav_edge(prev, nid, "deck")
			prev = nid
	# join pieces: any node with no way to the first node is tied to its nearest reached neighbour
	if out.size() > 1:
		var seen := {out[0]: true}
		var stack: Array[int] = [out[0]]
		while not stack.is_empty():
			var u: int = stack.pop_back()
			for eid_v: Variant in nav_adj[u]:
				var ed: Dictionary = nav_edges[int(eid_v)]
				var v: int = int(ed["b"]) if int(ed["a"]) == u else int(ed["a"])
				if not seen.has(v):
					seen[v] = true
					stack.append(v)
		for nid2: int in out:
			if seen.has(nid2):
				continue
			var reached: Array[int] = []
			for k3: Variant in seen:
				reached.append(int(k3))
			var nn: int = _nearest_in_list(reached, (nav_nodes[nid2] as Dictionary)["pos"] as Vector3)
			_nav_edge(nid2, nn, "deck")
			var st2: Array[int] = [nid2]
			seen[nid2] = true
			while not st2.is_empty():
				var u2: int = st2.pop_back()
				for eid2: Variant in nav_adj[u2]:
					var ed2: Dictionary = nav_edges[int(eid2)]
					var v2: int = int(ed2["b"]) if int(ed2["a"]) == u2 else int(ed2["a"])
					if not seen.has(v2):
						seen[v2] = true
						st2.append(v2)
	return out


func _nearest_in_list(ids: Array[int], target: Vector3) -> int:
	var best: int = -1
	var bd2: float = 1e18
	for nid: int in ids:
		var d2: float = ((nav_nodes[nid] as Dictionary)["pos"] as Vector3).distance_squared_to(target)
		if d2 < bd2:
			bd2 = d2
			best = nid
	return best


## core/quest's resolver for this place (KQuestHooks): a hook's reference by the plan's ids to a point in this world.
## Points on the top, the Garden and the decks are the plan's; points on the floor are seated on this world's ground.
func quest_at(at: Dictionary) -> Variant:
	var P: Dictionary = PRPlan.plan()
	var e: Variant = null
	var on_floor := false
	if at.has("lot"):
		e = _q_find((P.get("town", {}) as Dictionary).get("lots"), "id", str(at["lot"]))
	elif at.has("deck"):
		e = _q_find((P.get("roost", {}) as Dictionary).get("decks"), "id", str(at["deck"]))
	elif at.has("house"):
		e = _q_find((P.get("garden", {}) as Dictionary).get("houses"), "tag", str(at["house"]))
	elif at.has("body"):
		e = _q_find(P.get("rock"), "id", str(at["body"]))
		if e != null:
			return Vector3(float(e["x"]), float(e["top"]), float(e["z"]))
	elif at.has("camp"):
		e = _q_find(P.get("camps"), "id", str(at["camp"]))
		on_floor = e != null and str((e as Dictionary).get("ground", "")) != "upper"
		if e != null and not on_floor:
			return Vector3(float(e["x"]), MESA_TOP_Y, float(e["z"]))
	elif at.has("farm"):
		var farms: Dictionary = P.get("farms", {})
		e = _q_find(farms.get("houses"), "id", str(at["farm"]))
		if e == null:
			e = _q_find(farms.get("fields"), "id", str(at["farm"]))
		on_floor = true
	elif at.has("cavern"):
		var cv: Dictionary = deep_root_cavern
		match str(at["cavern"]):
			"door":
				return cv.get("portal_pos")
			"hall":
				return cv.get("center")
			"well":
				var wc: Vector2 = cv["well_c"]
				return Vector3(wc.x, (cv["center"] as Vector3).y, wc.y)
		return null
	elif at.has("lift"):
		var lf: Variant = _q_find((P.get("roost", {}) as Dictionary).get("lifts"), "id", str(at["lift"]))
		if lf == null:
			return null
		on_floor = str(at.get("end", "top")) == "foot"
		e = (lf as Dictionary).get("foot") if on_floor else (lf as Dictionary).get("capstan")
	if not (e is Dictionary):
		return null
	var x: float = float(e["x"])
	var z: float = float(e["z"])
	return Vector3(x, terrain_h(x, z) if on_floor else float((e as Dictionary).get("y", MESA_TOP_Y)), z)


static func _q_find(arr: Variant, key: String, v: String) -> Variant:
	if not (arr is Array):
		return null
	for e: Variant in arr:
		if e is Dictionary and str((e as Dictionary).get(key, "")) == v:
			return e
	return null


## Valley ground height at `p2`, snapped to any brook bridge deck within 4.5 m
func _valley_pt_y(p2: Vector2) -> float:
	var py: float = terrain_h(p2.x, p2.y)
	for bbr: Dictionary in brook_bridges:
		for end_k: String in ["a", "b"]:
			var ep: Vector3 = bbr[end_k]
			if Vector2(ep.x - p2.x, ep.z - p2.y).length() < 4.5:
				py = ep.y
	return py


## True when the ground segment from `a` to `b` stays outside the solid mesa rock cliff (PRPlan.foot_d > 2 m,
## and never cuts deeper inward toward the cliff than its endpoints)
func _valley_seg_clears_mesa(a: Vector2, b: Vector2) -> bool:
	var mb: Dictionary = _mesa_body()
	var fd_a: float = PRPlan.foot_d(mb, a.x, a.y)
	var fd_b: float = PRPlan.foot_d(mb, b.x, b.y)
	var floor_fd: float = maxf(2.0, minf(22.0, minf(fd_a, fd_b) - 8.0))
	var dist: float = a.distance_to(b)
	var n: int = maxi(2, int(ceil(dist / 24.0)))
	for k: int in range(1, n):
		var p: Vector2 = a.lerp(b, float(k) / float(n))
		if PRPlan.foot_d(mb, p.x, p.y) < floor_fd:
			return false
	return true


func _nav_has_edge(a: int, b: int) -> bool:
	if a < 0 or a >= nav_adj.size():
		return false
	for eid_v: Variant in nav_adj[a]:
		var ed: Dictionary = nav_edges[int(eid_v)]
		if (int(ed["a"]) == a and int(ed["b"]) == b) or (int(ed["a"]) == b and int(ed["b"]) == a):
			return true
	return false


## Connect valley nodes `a_id` and `b_id` along terrain, subdividing edges longer than `max_step` metres
func _valley_chain(a_id: int, b_id: int, valley_nodes: Array[int], max_step: float = 48.0) -> void:
	if a_id < 0 or b_id < 0 or a_id == b_id or _nav_has_edge(a_id, b_id):
		return
	var pa: Vector3 = (nav_nodes[a_id] as Dictionary)["pos"]
	var pb: Vector3 = (nav_nodes[b_id] as Dictionary)["pos"]
	var a2 := Vector2(pa.x, pa.z)
	var b2 := Vector2(pb.x, pb.z)
	var flat: float = a2.distance_to(b2)
	var n: int = maxi(1, int(ceil(flat / max_step)))
	var prev: int = a_id
	for k: int in range(1, n):
		var q2: Vector2 = a2.lerp(b2, float(k) / float(n))
		var nid: int = _nav_add(Vector3(q2.x, _valley_pt_y(q2), q2.y), -1, 0, "country_road")
		valley_nodes.append(nid)
		_nav_edge(prev, nid, "ground")
		prev = nid
	_nav_edge(prev, b_id, "ground")


## Nearest valley node to `target` whose connecting segment clears the mesa rock
func _nearest_valley_clear(valley_nodes: Array[int], target: Vector3) -> int:
	var t2 := Vector2(target.x, target.z)
	var best := -1
	var bd := INF
	for nid: int in valley_nodes:
		var p: Vector3 = (nav_nodes[nid] as Dictionary)["pos"]
		var d2: float = p.distance_squared_to(target)
		if d2 < bd and _valley_seg_clears_mesa(Vector2(p.x, p.z), t2):
			bd = d2
			best = nid
	if best >= 0:
		return best
	return _nearest_in_list(valley_nodes, target)


## Connect any disconnected valley components strictly along mesa-clearing segments
func _connect_valley_components(valley_nodes: Array[int], seed_id: int) -> void:
	if valley_nodes.is_empty():
		return
	var in_valley := {}
	for v_id: int in valley_nodes:
		in_valley[v_id] = true
	var seen := {}
	var stack: Array[int] = [seed_id]
	seen[seed_id] = true
	while not stack.is_empty():
		var u: int = stack.pop_back()
		for eid_v: Variant in nav_adj[u]:
			var ed: Dictionary = nav_edges[int(eid_v)]
			if str(ed.get("kind", "")) != "ground":
				continue
			var w: int = int(ed["b"]) if int(ed["a"]) == u else int(ed["a"])
			if in_valley.has(w) and not seen.has(w):
				seen[w] = true
				stack.append(w)
	for _guard: int in range(64):
		var unreached: Array[int] = []
		for v_id: int in valley_nodes:
			if not seen.has(v_id):
				unreached.append(v_id)
		if unreached.is_empty():
			break
		var best_u := -1
		var best_v := -1
		var best_d := INF
		var reached: Array[int] = []
		for rk: Variant in seen.keys():
			reached.append(int(rk))
		for u_id: int in unreached:
			var pu: Vector3 = (nav_nodes[u_id] as Dictionary)["pos"]
			var pu2 := Vector2(pu.x, pu.z)
			for r_id: int in reached:
				var pr: Vector3 = (nav_nodes[r_id] as Dictionary)["pos"]
				var d2: float = pu.distance_squared_to(pr)
				if d2 < best_d and _valley_seg_clears_mesa(pu2, Vector2(pr.x, pr.z)):
					best_d = d2
					best_u = u_id
					best_v = r_id
		if best_u < 0:
			# Fallback if an isolated pocket exists: nearest without mesa test
			best_u = unreached[0]
			best_v = _nearest_in_list(reached, (nav_nodes[best_u] as Dictionary)["pos"] as Vector3)
		_valley_chain(best_u, best_v, valley_nodes, 48.0)
		seen[best_u] = true
		var st2: Array[int] = [best_u]
		while not st2.is_empty():
			var u2: int = st2.pop_back()
			for eid2_v: Variant in nav_adj[u2]:
				var ed2: Dictionary = nav_edges[int(eid2_v)]
				if str(ed2.get("kind", "")) != "ground":
					continue
				var w2: int = int(ed2["b"]) if int(ed2["a"]) == u2 else int(ed2["a"])
				if not seen.has(w2):
					seen[w2] = true
					st2.append(w2)
