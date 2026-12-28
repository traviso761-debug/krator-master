class_name GirderLayout
extends MavsRefugeLayout
## Spatial, Hydrological, Ruin-Tower, Palisade-Refuge, Rural Hamlet/Ranch Network (`2,000` pop),
## Migratory Band Hub, and Unified 3D `AStar3D` Planner for Godot-Native Girder (`Gördar`,
## Scale Model 5.1 `px = 1039, py = 869`, `-1,386.4 m` ASL, `1.903 atm`, `lat = -40°`).

const GI_SITE_PX := Vector2(1039.0, 869.0)
const GI_ELEV_ASL := -1386.4
const GI_PRESSURE_ATM := 1.903
const GI_LAT_DEG := -40.0

const SETTLE_R := 222.0
const SETTLE_Y := 34.6
const PAL_R := 210.0

const TOWER_HALF := 24.0
const TOWER_N := 30
const TOWER_FH := 5.0
const TOWER_SLAB := 1.0
const TOWER_OFF := 60.0
const COL_LINES := [-22.4, -8.0, 8.0, 22.4]
const GALLERY_IN := 19.6
const GALLERY_WALK := 20.2
const DECK_W := 15.0
const DECK_K := 29

const GI_SPECIES := [
	{"id": 0, "name": "Ironbark",    "h_min": 215.0, "h_max": 270.0, "rb_min": 15.0, "rb_max": 18.0, "crown0": 0.50, "cr_min": 100.0, "cr_max": 130.0},
	{"id": 1, "name": "Ghostwood",   "h_min": 200.0, "h_max": 250.0, "rb_min": 12.0, "rb_max": 14.0, "crown0": 0.46, "cr_min": 90.0,  "cr_max": 115.0},
	{"id": 2, "name": "Prism gum",   "h_min": 190.0, "h_max": 240.0, "rb_min": 13.0, "rb_max": 16.0, "crown0": 0.52, "cr_min": 110.0, "cr_max": 140.0},
	{"id": 3, "name": "Gate baobab", "h_min": 150.0, "h_max": 175.0, "rb_min": 21.0, "rb_max": 25.0, "crown0": 0.80, "cr_min": 70.0,  "cr_max": 90.0},
]

# Girder-specific spatial registries
var towers: Array[Dictionary] = []
var tower_slots: Array[Dictionary] = []
var palisade_gates: Array[Dictionary] = []
var watch_posts: Array[Dictionary] = []
var wall_walk_stairs: Array[Dictionary] = []
var assembly_hall: Dictionary = {}
var market_stall_defs: Array[Dictionary] = []
var town_civic_lots: Array[Dictionary] = []
var town_houses: Array[Dictionary] = []
var town_plots: Array[Dictionary] = []
var hamlets: Array[Dictionary] = []
var ranches: Array[Dictionary] = []


static func ground_plane(x: float, z: float) -> float:
	return 34.0 - 0.0042 * (0.55 * x + 0.83 * z)


func build_all() -> void:
	_reseed(300001)
	_build_girder_brook()
	_build_girder_towers_roosts_and_lifts()
	_build_palisade_hall_market_and_civic()
	_build_rural_hamlets_ranches_and_moot()
	_build_girder_pads_and_roads()
	_build_girder_hypertrees()
	_build_branches()
	_build_girder_nav_graph()


# ---------------------------------------------------------------------------
# 1. Girder Brook (`10-core.js:87`), SW 3-Step Cascade & 3 Country-Road Bridges
# ---------------------------------------------------------------------------
func _build_girder_brook() -> void:
	var ctrl: Array[Vector2] = [
		Vector2(-900.0, -3600.0), Vector2(-760.0, -2500.0), Vector2(-430.0, -1600.0),
		Vector2(-330.0, -900.0),  Vector2(-300.0, -380.0),  Vector2(-268.0, 20.0),
		Vector2(-130.0, 262.0),   Vector2(120.0, 300.0),    Vector2(430.0, 372.0),
		Vector2(900.0, 640.0),    Vector2(1700.0, 930.0),   Vector2(2600.0, 1500.0),
		Vector2(3600.0, 1950.0),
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
			if i > 0 and i < ctrl.size() - 2:
				pt.x += 9.0 * sin(float(i) * 3.1 + float(k) * 0.9)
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
		var d: float = river_pts[i].distance_to(Vector2(-200.0, 170.0))
		if d < best_d:
			best_d = d
			best_idx = i
	cataracts = [{
		"name": "Southwest Cascade",
		"tlaai": "Ch'il-Mül Khon",
		"x": river_pts[best_idx].x,
		"z": river_pts[best_idx].y,
		"s": river_cum[best_idx],
		"drop": 4.4,
		"run": 24.0,
	}]


func river_level(s: float) -> float:
	var rp: Dictionary = river_at(s)
	var y: float = ground_plane(float(rp["x"]), float(rp["z"])) - 1.35
	for c: Dictionary in cataracts:
		var cs: float = float(c["s"])
		var crun: float = float(c["run"])
		y += float(c["drop"]) * (0.5 - smooth01(cs - crun * 0.5, cs + crun * 0.5, s))
	return y


func river_half_at(s: float) -> float:
	return 8.4 + 1.55 * sin(s * 0.019) + 0.65 * sin(s * 0.053 + 1.3) - 0.85 * cataract_k(s)


func _make_brook_bridge(br_id: String, br_name: String, target_pt: Vector2, bw: float) -> Dictionary:
	var rv: Vector2 = river_near(target_pt.x, target_pt.y)
	var s_br: float = rv.y
	var rp: Dictionary = river_at(s_br)
	var wl: float = river_level(s_br)
	var hw: float = river_half_at(s_br)
	var nx: float = -float(rp["tz"])
	var nz: float = float(rp["tx"])
	var span_half: float = hw + 8.5
	var ax: float = float(rp["x"]) - nx * span_half
	var az: float = float(rp["z"]) - nz * span_half
	var bx: float = float(rp["x"]) + nx * span_half
	var bz: float = float(rp["z"]) + nz * span_half
	var deck_y: float = wl + 2.05
	return {
		"id": br_id,
		"name": br_name,
		"s": s_br,
		"w": bw,
		"pos": Vector3(float(rp["x"]), deck_y, float(rp["z"])),
		"a": Vector3(ax, deck_y, az),
		"b": Vector3(bx, deck_y, bz),
	}


## a road's points over a bridge, from its end "a" to "b", with the last `straight` m before it and the first beyond in line with the deck
static func _over(br: Dictionary, straight: float) -> Array[Vector2]:
	var a := Vector2(br["a"].x, br["a"].z)
	var b := Vector2(br["b"].x, br["b"].z)
	var out := a.direction_to(b) * straight
	return [a - out, a, b, b + out]


# ---------------------------------------------------------------------------
# 2. Four Cyclopean 30-Storey Girder Towers, Sky-Roost Decks, Bridges & Lifts
# ---------------------------------------------------------------------------
func _build_girder_towers_roosts_and_lifts() -> void:
	towers.clear()
	tower_slots.clear()
	plats.clear()
	plat_by_name.clear()
	main_plats.clear()
	sat_plats.clear()
	bridges.clear()
	lifts.clear()
	roosts.clear()
	spirals.clear()
	ladders.clear()

	var floor_use: Array[float] = []
	floor_use.resize(TOWER_N)
	floor_use.fill(0.0)
	var low_use: Array[float] = [1.0, 1.0, 0.85, 0.62, 0.42, 0.24]
	for k_l: int in range(low_use.size()):
		floor_use[k_l] = low_use[k_l]
	var high_use: Array[float] = [0.24, 0.42, 0.64, 0.88, 1.0]
	for i_h: int in range(high_use.size()):
		floor_use[25 + i_h] = high_use[i_h]

	var t_signs: Array = [[-1.0, -1.0], [1.0, -1.0], [1.0, 1.0], [-1.0, 1.0]]
	var t_names: Array[String] = ["Northwest Girder Tower", "Northeast Girder Tower", "Southeast Girder Tower", "Southwest Girder Tower"]
	var t_tlaai: Array[String] = ["Gördar-NW", "Gördar-NE", "Gördar-SE", "Gördar-SW"]
	var t_tribes: Array[String] = ["quetzal", "wingclaw", "longcrawler", "nightwing"]

	for ti: int in range(4):
		var sg: Array = t_signs[ti]
		var sx: float = float(sg[0])
		var sz: float = float(sg[1])
		var tx: float = sx * TOWER_OFF
		var tz: float = sz * TOWER_OFF
		var floors: Array[Dictionary] = []
		for k: int in range(TOWER_N + 1):
			var u_k: float = floor_use[k] if k < TOWER_N else 0.0
			var kind_f: String = "roof" if k == TOWER_N else ("inhabited" if u_k > 0.0 else "wild")
			floors.append({
				"k": k,
				"y": SETTLE_Y + 0.6 + float(k) * TOWER_FH,
				"H": TOWER_FH - TOWER_SLAB,
				"use": u_k,
				"kind": kind_f,
				"missing": [],
			})
		# Ragged unfinished 30th-storey roof plate (`4–5` missing perimeter bays per tower)
		var bay_cands: Array = []
		for bi: int in [-1, 0, 1]:
			for bj: int in [-1, 0, 1]:
				if bi != 0 or bj != 0:
					bay_cands.append("%d,%d" % [bi, bj])
		# Deterministic rotation per tower
		var miss_n: int = 4 + (ti % 2)
		var miss_list: Array[String] = []
		for mi: int in range(miss_n):
			miss_list.append(str(bay_cands[(mi * 3 + ti * 2) % bay_cands.size()]))
		floors[TOWER_N]["missing"] = miss_list

		var tw := {
			"id": ti,
			"name": t_names[ti],
			"tlaai": t_tlaai[ti],
			"tribe": t_tribes[ti],
			"x": tx,
			"z": tz,
			"sx": sx,
			"sz": sz,
			"half": TOWER_HALF,
			"y0": SETTLE_Y,
			"top": float((floors[TOWER_N] as Dictionary)["y"]),
			"floors": floors,
		}
		towers.append(tw)

	# In-Tower Timber Infill Dwellings, Refuge Stores, Scrap Forges & Shrines (`floors 0..5` & `25..29`)
	var slot_kinds: Array[String] = ["home", "home", "home", "store", "workshop", "common", "shrine", "home"]
	for tw: Dictionary in towers:
		var floors_a: Array = tw["floors"]
		var miss_top: Array = (floors_a[TOWER_N] as Dictionary)["missing"]
		for fl_d: Dictionary in floors_a:
			if str(fl_d["kind"]) != "inhabited":
				continue
			var fk: int = int(fl_d["k"])
			var fy: float = float(fl_d["y"])
			var fu: float = float(fl_d["use"])
			for bi: int in [-1, 0, 1]:
				for bj: int in [-1, 0, 1]:
					if bi == 0 and bj == 0:
						continue
					var faces: Array = []
					if bi != 0:
						faces.append([float(bi), 0.0])
					if bj != 0:
						faces.append([0.0, float(bj)])
					var f_pick: Array = faces[((fk + bi + 2 * bj + 8) % 2) if (bi != 0 and bj != 0) else 0]
					var is_corner: bool = (bi != 0 and bj != 0)
					var r_mid: float = 0.5 * (8.6 + GALLERY_IN) # 14.1 m
					var deep: float = GALLERY_IN - 8.6          # 11.0 m
					for h_sg: int in [-1, 1]:
						if is_corner and h_sg == 1:
							continue
						if _rnd() > fu:
							continue
						var west_mid: bool = (bi == -1 and bj == 0) # keeps west core-stair corridor open!
						var wide: float = deep if is_corner else (5.6 if west_mid else 7.2)
						var off: float = 0.0 if is_corner else float(h_sg) * (5.5 if west_mid else 4.1)
						var cx: float
						var cz: float
						var sw: float
						var sd: float
						if absf(float(f_pick[0])) > 0.5:
							cx = float(f_pick[0]) * r_mid
							cz = float(bj) * r_mid if is_corner else off
							sw = wide
							sd = deep
						else:
							cz = float(f_pick[1]) * r_mid
							cx = float(bi) * r_mid if is_corner else off
							sw = deep
							sd = wide
						var skind: String = (["store", "workshop", "store", "common", "home"][tower_slots.size() % 5]) if fk == 0 else slot_kinds[(tower_slots.size() + fk) % slot_kinds.size()]
						var open_above: bool = (fk == TOWER_N - 1) and miss_top.has("%d,%d" % [bi, bj])
						tower_slots.append({
							"id": "tslot_%03d" % tower_slots.size(),
							"tower_id": int(tw["id"]),
							"tribe": str(tw["tribe"]),
							"k": fk,
							"x": float(tw["x"]) + cx,
							"y": fy,
							"z": float(tw["z"]) + cz,
							"w": sw,
							"d": sd - 1.2,
							"H": 3.55,
							"ox": float(f_pick[0]),
							"oz": float(f_pick[1]),
							"kind": skind,
							"high": fk >= 25,
							"open_above": open_above,
						})

	# 4 Cantilevered Sky-Roost Decks (`78 x 78 m` at `k = 29`, `y = 180.2 m`)
	for tw: Dictionary in towers:
		var dy: float = float(((tw["floors"] as Array)[DECK_K] as Dictionary)["y"])
		var r_half: float = TOWER_HALF + DECK_W # 39.0 m
		var p := {
			"id": plats.size(),
			"name": str(tw["name"]) + " Sky-Roost",
			"tlaai_name": str(tw["tlaai"]) + " Rükari",
			"kind": "roostdeck",
			"tribe": str(tw["tribe"]),
			"tower_id": int(tw["id"]),
			"main": true,
			"shape": "squarering",
			"x": float(tw["x"]),
			"y": dy,
			"z": float(tw["z"]),
			"R": r_half * 1.32,
			"half": r_half,
			"inner": TOWER_HALF,
			"rt": TOWER_HALF,
			"ry": 0.0,
			"sx": 1.0,
			"sz": 1.0,
			"yBottom": dy - 15.0,
			"levels": [{"k": 0, "kind": "roost", "y": dy, "H": 7.0, "Rout": r_half, "gw": 5.5, "depth": 9.5, "Rin": TOWER_HALF}],
			"heads": [],
			"bays": [],
			"slots": [],
			"rooms": [],
			"subs": [],
			"nav_rings": {0: {"inner": []}},
		}
		plats.append(p)
		plat_by_name[str(p["name"])] = p
		main_plats.append(p)
		tw["deck_plat_id"] = int(p["id"])
	crown_plat = plats[0]
	council_plat = plats[1]

	# 4 Suspension Catenary Rope Bridges (`L = 42 m`) linking NW <-> NE <-> SE <-> SW Sky-Roosts
	for pr: Array in [[0, 1], [1, 2], [2, 3], [3, 0]]:
		var pa: Dictionary = plats[int(pr[0])]
		var pb: Dictionary = plats[int(pr[1])]
		var dx_s: float = signf(float(pb["x"]) - float(pa["x"]))
		var dz_s: float = signf(float(pb["z"]) - float(pa["z"]))
		var h_half: float = float(pa["half"]) - 0.4
		var ha := {
			"plat_id": int(pa["id"]), "ox": dx_s, "oz": dz_s, "ang": atan2(dz_s, dx_s),
			"x": float(pa["x"]) + dx_s * h_half, "y": float(pa["y"]), "z": float(pa["z"]) + dz_s * h_half, "w": 3.0,
		}
		var hb := {
			"plat_id": int(pb["id"]), "ox": -dx_s, "oz": -dz_s, "ang": atan2(-dz_s, -dx_s),
			"x": float(pb["x"]) - dx_s * h_half, "y": float(pb["y"]), "z": float(pb["z"]) - dz_s * h_half, "w": 3.0,
		}
		(pa["heads"] as Array).append(ha)
		(pb["heads"] as Array).append(hb)
		var span_l: float = Vector2(float(hb["x"]) - float(ha["x"]), float(hb["z"]) - float(ha["z"])).length()
		bridges.append({
			"id": bridges.size(),
			"a": ha,
			"b": hb,
			"L": span_l,
			"w": 3.0,
			"sag": maxf(1.3, span_l * 0.05),
		})

	# 4 Beast-Drawn Vertical Capstan Lifts (`y = 34.9 <-> 180.2 m`, `[E]` summon & ride!)
	for tw: Dictionary in towers:
		var ox_l: float = -float(tw["sx"]) # faces inward into central court along X
		var lx: float = float(tw["x"]) + ox_l * (TOWER_HALF + 2.5)
		var lz: float = float(tw["z"]) + float(tw["sz"]) * (-13.0)
		var dp: Dictionary = plats[int(tw["deck_plat_id"])]
		var dy_l: float = float(dp["y"])
		var lf := {
			"id": lifts.size(),
			"name": str(tw["name"]) + " Capstan Lift",
			"tlaai": str(tw["tlaai"]) + " Hoist",
			"tower_id": int(tw["id"]),
			"plat_id": int(dp["id"]),
			"x": lx,
			"z": lz,
			"y0": SETTLE_Y + 0.15,
			"y_top": dy_l,
			"a": atan2(0.0, ox_l),
			"ox": ox_l,
			"oz": 0.0,
			"capstan": Vector3(lx + ox_l * 10.8, SETTLE_Y, lz),
			"stops": [
				{"label": "Terrace Court", "y": SETTLE_Y + 0.15},
				{"label": "Upper Gallery (F26)", "y": SETTLE_Y + 0.6 + 25.0 * TOWER_FH},
				{"label": "Sky-Roost Deck (F30)", "y": dy_l},
			],
		}
		lifts.append(lf)
		tw["lift_id"] = int(lf["id"])

	# Sky-Roost Flyer Stalls (`~56–64` open outer stalls across the 4 cantilevered decks, clearing bridgeheads & lift notches)
	for tw: Dictionary in towers:
		var dp: Dictionary = plats[int(tw["deck_plat_id"])]
		var lf_t: Dictionary = lifts[int(tw["lift_id"])]
		var ph: float = float(dp["half"])
		var n_st: int = 7
		var step_s: float = (2.0 * ph) / float(n_st)
		for f_dir: Array in [[1.0, 0.0], [-1.0, 0.0], [0.0, 1.0], [0.0, -1.0]]:
			var fx: float = float(f_dir[0])
			var fz: float = float(f_dir[1])
			for si: int in range(n_st):
				var t_off: float = -ph + (float(si) + 0.5) * step_s
				if absf(t_off) > ph - DECK_W * 0.55:
					continue
				var rx: float = float(dp["x"]) + (fx * (ph - 1.4) if absf(fx) > 0.5 else t_off)
				var rz: float = float(dp["z"]) + (fz * (ph - 1.4) if absf(fz) > 0.5 else t_off)
				var blocked: bool = false
				for hd_v: Variant in dp["heads"]:
					var hd: Dictionary = hd_v
					if absf(float(hd["ox"]) - fx) < 0.1 and absf(float(hd["oz"]) - fz) < 0.1 and absf(t_off) < step_s * 0.60:
						blocked = true
				if absf(fx - float(lf_t["ox"])) < 0.1 and absf(fz) < 0.1 and absf(rz - float(lf_t["z"])) < 8.5:
					blocked = true
				if blocked:
					continue
				roosts.append({
					"id": roosts.size(),
					"plat_id": int(dp["id"]),
					"x": rx,
					"y": float(dp["y"]),
					"z": rz,
					"ox": fx,
					"oz": fz,
					"ang": atan2(fz, fx),
					"w": step_s,
					"H": 7.0,
					"lip_l": 3.4,
					"big": (roosts.size() % 3 == 0),
				})


# ---------------------------------------------------------------------------
# 3. Fortified Palisade Refuge (`R = 210 m`), Round Tajug Assembly Hall,
#    `44` Regional Market Stalls & Complete `GI_TRADES` Civic/Craft Precinct
# ---------------------------------------------------------------------------
func _build_palisade_hall_market_and_civic() -> void:
	palisade_gates = [
		{"id": "gate_north", "name": "North Mav's-Road Gate", "tlaai": "Gördar-Nort Port'a", "x": 0.0,    "z": -PAL_R, "a": -PI * 0.5, "nx": 0.0,  "nz": -1.0},
		{"id": "gate_south", "name": "South Brook-Bridge Gate","tlaai": "Gördar-Süüt Port'a", "x": 0.0,    "z": PAL_R,  "a": PI * 0.5,  "nx": 0.0,  "nz": 1.0},
		{"id": "gate_west",  "name": "West Moot & Ranch Gate", "tlaai": "Gördar-Nda Port'a",  "x": -PAL_R, "z": 0.0,    "a": PI,        "nx": -1.0, "nz": 0.0},
		{"id": "gate_east",  "name": "East Orchard & Ford Gate","tlaai":"Gördar-Iist Port'a", "x": PAL_R,  "z": 0.0,    "a": 0.0,       "nx": 1.0,  "nz": 0.0},
	]

	watch_posts.clear()
	wall_walk_stairs.clear()
	for wi: int in range(8):
		var wa: float = float(wi) / 8.0 * TAU + TAU / 16.0
		var wx: float = cos(wa) * (PAL_R - 3.2)
		var wz: float = sin(wa) * (PAL_R - 3.2)
		watch_posts.append({"id": wi, "x": wx, "y": SETTLE_Y, "z": wz, "a": wa})
		# Climbable interior timber stair-ramp right beside each watch post up to `SETTLE_Y + 3.6 m` wall-walk!
		var sa: float = wa + 0.055
		wall_walk_stairs.append({
			"id": wi,
			"bot": Vector3(cos(sa) * (PAL_R - 5.4), SETTLE_Y, sin(sa) * (PAL_R - 5.4)),
			"top": Vector3(cos(sa - 0.032) * (PAL_R - 1.8), SETTLE_Y + 3.6, sin(sa - 0.032) * (PAL_R - 1.8)),
			"a": sa,
		})

	assembly_hall = {
		"name": "Gördar Round Tajug Assembly Hall",
		"tlaai": "Gördar Khaan-Tajug",
		"x": 0.0,
		"y": SETTLE_Y,
		"z": 0.0,
		"R": 15.5,
		"rw": 12.4,
		"doors": [0.0, PI * 0.5, PI, -PI * 0.5],
	}
	public_council_auditorium = {
		"id": "girder_assembly_hall",
		"name": "Gördar Round Tajug Assembly Hall",
		"rostrum_pos": Vector3(0.0, SETTLE_Y + 0.56, -4.5),
		"pos": Vector3(0.0, SETTLE_Y + 0.56, 0.0),
	}

	# 44 Regional Market Stalls ringing the Tajug Assembly Hall (`r = 25.5` & `32.5`) + N/S/E/W Market Avenues!
	market_stall_defs.clear()
	var stall_goods: Array[String] = [
		"scrap_iron", "roasted_meat", "grain", "cured_hides",
		"leather_tack", "silk_cloth", "cordage", "fungus_ale",
		"dried_fish", "glow_fungus", "bone_spears", "lamp_oil",
	]
	for ring_i: int in range(2):
		var sr: float = 25.5 if ring_i == 0 else 32.5
		var n_ring: int = 28 if ring_i == 0 else 32
		for si: int in range(n_ring):
			var a: float = (float(si) + 0.5 * float(ring_i)) / float(n_ring) * TAU
			var sx: float = cos(a) * sr
			var sz: float = sin(a) * sr
			# Leave wide 8 m N/S & E/W avenues clear!
			if absf(sx) < 6.4 or absf(sz) < 6.4:
				continue
			market_stall_defs.append({
				"id": "gi_stall_%02d" % market_stall_defs.size(),
				"pos": Vector3(sx, SETTLE_Y, sz),
				"yaw": atan2(-sx, -sz),
				"good": stall_goods[market_stall_defs.size() % stall_goods.size()],
				"tribe": ["quetzal", "longcrawler", "threehorn", "mammoth", "wingclaw", "raptor"][market_stall_defs.size() % 6],
			})

	# 16 `beast-riders.glb` Town Civic, Craft & Emergency Refuge Buildings inside the `R = 210 m` Palisade (`r = 112..168 m`)
	# Closes EVERY `65-gi-trades.js` gap: Scrap Smithy, Granary, Beast-Mill, Bakehouse, Butcher, Mead Hall,
	# Riders' Inn, Tannery, Weaver, Ropewalk, Healer, Sanctuary Temple, Wing Barracks, Lore School, Fungus House, Toll Houses!
	town_civic_lots = [
		{"id": "civic_smithy",      "proto": "br_bldg_smithy#0",      "trade": "scrap_smith",   "label": "Gördar Scrap-Iron Forge",      "pos": Vector3(-124.0, SETTLE_Y, -32.0), "yaw": PI * 0.5},
		{"id": "civic_granary",     "proto": "br_bldg_granary#0",     "trade": "granary",       "label": "Central Refuge Granary",       "pos": Vector3(124.0,  SETTLE_Y, -32.0), "yaw": -PI * 0.5},
		{"id": "civic_mill",        "proto": "br_bldg_mill#0",        "trade": "miller",        "label": "Beast-Turned Grain Mill",      "pos": Vector3(124.0,  SETTLE_Y,  32.0), "yaw": -PI * 0.5},
		{"id": "civic_bakehouse",   "proto": "br_bldg_bakehouse#0",   "trade": "baker",         "label": "Refuge Clay-Oven Bakehouse",   "pos": Vector3(32.0,   SETTLE_Y, -124.0),"yaw": 0.0},
		{"id": "civic_butcher",     "proto": "br_bldg_butcher#0",     "trade": "butcher",       "label": "Ranch Butcher & Smokehouse",   "pos": Vector3(-32.0,  SETTLE_Y, -124.0),"yaw": 0.0},
		{"id": "civic_mead_hall",   "proto": "br_bldg_mead_hall#0",   "trade": "brewer",        "label": "Longcrawler Mead Hall",        "pos": Vector3(-34.0,  SETTLE_Y,  124.0),"yaw": PI},
		{"id": "civic_riders_inn",  "proto": "br_bldg_riders_inn#0",  "trade": "innkeeper",     "label": "Sky-Riders' Caravanserai Inn", "pos": Vector3(34.0,   SETTLE_Y,  124.0),"yaw": PI},
		{"id": "civic_tannery",     "proto": "br_bldg_tannery#0",     "trade": "saddler",       "label": "Threehorn Bark-Pit Tannery",   "pos": Vector3(-124.0, SETTLE_Y,  32.0), "yaw": PI * 0.5},
		{"id": "civic_weaver",      "proto": "br_bldg_weaver#0",      "trade": "weaver",        "label": "Spider-Silk & Dye House",      "pos": Vector3(118.0,  SETTLE_Y, -112.0),"yaw": -PI * 0.75},
		{"id": "civic_ropewalk",    "proto": "br_bldg_ropewalk#0",    "trade": "fletcher",      "label": "Liana & Hawser Ropewalk",      "pos": Vector3(-118.0, SETTLE_Y, -112.0),"yaw": PI * 0.75},
		{"id": "civic_healer",      "proto": "br_bldg_healer#0",      "trade": "healer",        "label": "House of Healing & Herbs",     "pos": Vector3(118.0,  SETTLE_Y,  112.0),"yaw": -PI * 0.25},
		{"id": "civic_temple",      "proto": "br_bldg_temple#0",      "trade": "shrine",        "label": "Sanctuary of the Green Silence","pos": Vector3(-118.0, SETTLE_Y, 112.0),"yaw": PI * 0.25},
		{"id": "civic_barracks",    "proto": "br_bldg_barracks#0",    "trade": "guard",         "label": "Confederacy Wing Barracks",    "pos": Vector3(-26.0,  SETTLE_Y, -168.0),"yaw": 0.0},
		{"id": "civic_school",      "proto": "br_bldg_school#0",      "trade": "scholar",       "label": "Tł'aai Lore & Riding School",  "pos": Vector3(26.0,   SETTLE_Y, -168.0),"yaw": 0.0},
		{"id": "civic_fungus",      "proto": "br_bldg_fungus_house#0","trade": "fungus_grower", "label": "Under-Frame Glow-Fungus House","pos": Vector3(-164.0, SETTLE_Y, -24.0), "yaw": PI * 0.5},
		{"id": "civic_refuge_store","proto": "br_bldg_storehouse#0",  "trade": "storehouse",    "label": "Rural Refuge Emergency Store", "pos": Vector3(164.0,  SETTLE_Y,  24.0), "yaw": -PI * 0.5},
		{"id": "civic_toll_south",  "proto": "br_bldg_toll_house#0",  "trade": "toll",          "label": "South Gate Weigh & Toll House","pos": Vector3(24.0,   SETTLE_Y,  172.0),"yaw": -PI * 0.5},
		{"id": "civic_toll_west",   "proto": "br_bldg_toll_house#0",  "trade": "toll",          "label": "West Moot Weigh & Toll House", "pos": Vector3(-172.0, SETTLE_Y,  24.0), "yaw": 0.0},
		# Systemic venues (ALL-BUILDS-REBUILD-PLAN Queue 3, Rulings #28-29, #106, #111):
		# `transshipment_yard` — the 1.90 atm dense-air gate where lowland Longcrawler millipede freight is handed to
		# highland lung-breathers for Talia, inside the East (Talia-Ford) Gate; a store hold of the freight in hand.
		{"id": "civic_transship_yard", "proto": "br_bldg_hauling_yard#0", "trade": "transship", "label": "Dense-Air Transshipment Gate & Longcrawler Guild Station", "pos": Vector3(172.0, SETTLE_Y, -27.0), "yaw": -PI * 0.5, "venue": "transshipment_yard", "totem_off": 13.5},
		# `foreign_legation` — the external treaty-road envoy post for the Iziz/Talia & Kautoa factors, OUTSIDE the palisade
		# beside the East Gate's Talia road (Ruling #111): the Izizian embassy piece (Iziz-built), envoys lodged in it; its
		# nav joins the East Gate, not the inside ring roads.
		{"id": "civic_treaty_envoy_post", "proto": "dalab_embassy_iziz#0", "kit": "dalab", "trade": "envoy", "label": "External Treaty-Road Envoy Post (Iziz, Talia & Kautoa Factors)", "pos": Vector3(238.0, SETTLE_Y, -62.0), "yaw": 0.313, "venue": "foreign_legation", "nav_gate": "gate_east", "keep_r": 25.0, "totem_off": 18.5},
	]

	# Terrace Garden, Paddy, Orchard & Millipede-Pen Plots (`145..182 m` ring between civic lots)
	town_plots.clear()
	var plot_kinds: Array[String] = ["crop", "paddy", "orchard", "garden", "pen"]
	var plot_angles: Array[float] = [0.34, 0.56, 1.02, 1.24, 1.90, 2.12, 2.58, 2.80, 3.48, 3.70, 4.16, 4.38, 5.04, 5.26, 5.72, 5.94]
	for pi: int in range(plot_angles.size()):
		var pa: float = plot_angles[pi]
		var px: float = cos(pa) * 162.0
		var pz: float = sin(pa) * 162.0
		town_plots.append({
			"id": pi,
			"x": px,
			"y": SETTLE_Y,
			"z": pz,
			"w": 20.0,
			"d": 16.0,
			"ry": pa + PI * 0.5,
			"kind": plot_kinds[pi % plot_kinds.size()],
		})


# ---------------------------------------------------------------------------
# 4. Surrounding `2,000`-Resident Network (`4` Hamlets = `1,100` + `6` Ranches = `900`)
#    & Migratory Band Moot Hub (`Gördar Nda-Kamp`)
# ---------------------------------------------------------------------------
func _build_rural_hamlets_ranches_and_moot() -> void:
	hamlets = [
		{
			"id": "hamlet_cascade_mill",
			"name": "Cascade Mill Hamlet",
			"tlaai": "Ch'il-Mül Kįį",
			"pop": 290,
			"tribe": "wingclaw",
			"center": Vector2(-345.0, 250.0),
			"rx": 64.0, "rz": 54.0,
			"kit": "beast-riders",
			"buildings": [
				{"proto": "br_bldg_mill#0",        "off": Vector2(-18.0, -16.0), "yaw": 0.2,  "trade": "miller"},
				{"proto": "br_bldg_granary#0",     "off": Vector2(18.0,  -16.0), "yaw": -0.3, "trade": "granary"},
				{"proto": "br_bldg_bakehouse#0",   "off": Vector2(0.0,    18.0), "yaw": 3.14, "trade": "baker"},
				{"proto": "br_bldg_farmhouse#0",   "off": Vector2(-36.0,  12.0), "yaw": 1.4,  "trade": "bough_farmer"},
				{"proto": "br_bldg_farmhouse#0",   "off": Vector2(36.0,   12.0), "yaw": -1.4, "trade": "bough_farmer"},
				{"proto": "br_bldg_longhouse_block#0","off":Vector2(-22.0, 34.0),"yaw": 3.0,  "trade": "home"},
				{"proto": "br_bldg_terrace_row#0", "off": Vector2(24.0,   34.0), "yaw": 3.1,  "trade": "home"},
			],
		},
		{
			"id": "hamlet_north_salvage",
			"name": "North-Road Salvage & Charcoal Hamlet",
			"tlaai": "K'etsaal-Tł'oo",
			"pop": 280,
			"tribe": "quetzal",
			"center": Vector2(38.0, -555.0),
			"rx": 66.0, "rz": 56.0,
			"kit": "beast-riders",
			"buildings": [
				{"proto": "br_bldg_smithy#0",      "off": Vector2(-20.0, -14.0), "yaw": 0.4,  "trade": "scrap_smith"},
				{"proto": "br_bldg_hauling_yard#0","off": Vector2(22.0,  -14.0), "yaw": -0.4, "trade": "storehouse"},
				{"proto": "br_bldg_chief_compound#0","off":Vector2(0.0,  -36.0), "yaw": 0.0,  "trade": "home"},
				{"proto": "br_bldg_longhouse_block#0","off":Vector2(-34.0, 18.0),"yaw": 1.57, "trade": "home"},
				{"proto": "br_bldg_farmhouse#0",   "off": Vector2(32.0,   18.0), "yaw": -1.57,"trade": "orchard_farmer"},
				{"proto": "br_bldg_storehouse#0",  "off": Vector2(0.0,    28.0), "yaw": 3.14, "trade": "storehouse"},
				{"proto": "br_bldg_watch_tower#0", "off": Vector2(-42.0, -34.0), "yaw": 0.0,  "trade": "guard"},
			],
		},
		{
			"id": "hamlet_east_orchard",
			"name": "East-Ridge Orchard & Silk Hamlet",
			"tlaai": "Ispaadar-Bough",
			"pop": 270,
			"tribe": "spider",
			"center": Vector2(585.0, -135.0),
			"rx": 64.0, "rz": 54.0,
			"kit": "beast-riders",
			"buildings": [
				{"proto": "br_bldg_weaver#0",      "off": Vector2(-18.0, -16.0), "yaw": 0.2,  "trade": "weaver"},
				{"proto": "br_bldg_ropewalk#0",    "off": Vector2(20.0,  -16.0), "yaw": -0.2, "trade": "fletcher"},
				{"proto": "br_tent_silk_house#0",  "off": Vector2(0.0,   -36.0), "yaw": 0.0,  "trade": "silk_spinner"},
				{"proto": "br_bldg_farmhouse#0",   "off": Vector2(-34.0,  16.0), "yaw": 1.5,  "trade": "orchard_farmer"},
				{"proto": "br_bldg_farmhouse#0",   "off": Vector2(34.0,   16.0), "yaw": -1.5, "trade": "orchard_farmer"},
				{"proto": "br_bldg_terrace_row#0", "off": Vector2(0.0,    32.0), "yaw": 3.14, "trade": "home"},
			],
		},
		{
			"id": "hamlet_talia_ford",
			"name": "Talia-Ford Border Hamlet",
			"tlaai": "Nusidi-Ford Kįį",
			"pop": 260,
			"tribe": "quetzal",
			"is_mixed_izani": true,
			"center": Vector2(365.0, 525.0),
			"rx": 64.0, "rz": 54.0,
			"kit": "mixed_izani",
			"buildings": [
				{"proto": "br_bldg_toll_house#0",  "off": Vector2(-20.0, -20.0), "yaw": 0.3,  "trade": "toll",        "kit": "beast-riders"},
				{"proto": "br_bldg_watch_tower#0", "off": Vector2(-40.0, -28.0), "yaw": 0.0,  "trade": "guard",       "kit": "beast-riders"},
				{"proto": "br_bldg_farmhouse#0",   "off": Vector2(24.0,  -18.0), "yaw": -0.5, "trade": "bough_farmer","kit": "beast-riders"},
				{"proto": "vern_house_rich_a",    "off": Vector2(-24.0,  16.0), "yaw": 1.57, "trade": "home",        "kit": "iziz-vernacular"},
				{"proto": "vern_weaver",          "off": Vector2(18.0,   18.0), "yaw": -1.57,"trade": "weaver",      "kit": "iziz-vernacular"},
				{"proto": "vern_warehouse",       "off": Vector2(0.0,    34.0), "yaw": 3.14, "trade": "granary",     "kit": "iziz-vernacular"},
			],
		},
	]

	ranches = [
		{
			"id": "ranch_longcrawler",
			"name": "Longcrawler Millipede Ranch",
			"tlaai": "Lǫtł'oolar Kraal",
			"pop": 150,
			"tribe": "longcrawler",
			"species": "br_draught_millipede",
			"tack": ["Slot_Tack_LongcrawlerPanniers"],
			"herd_count": 5,
			"good": "cured_hides",
			"center": Vector2(-535.0, -255.0),
			"rx": 54.0, "rz": 46.0,
			"barn_proto": "br_tent_crawler_shed#0",
			"house_proto": "br_bldg_farmhouse#0",
		},
		{
			"id": "ranch_threehorn",
			"name": "Threehorn Grazing Ranch",
			"tlaai": "Łiikhon Pasture",
			"pop": 150,
			"tribe": "threehorn",
			"species": "br_threehorn_tricorn",
			"tack": ["Slot_Tack_BatteringProw"],
			"herd_count": 5,
			"good": "roasted_meat",
			"center": Vector2(-135.0, 540.0),
			"rx": 56.0, "rz": 48.0,
			"barn_proto": "br_bldg_great_byre#0",
			"house_proto": "br_bldg_farmhouse#0",
		},
		{
			"id": "ranch_hardshell",
			"name": "Hardshell Osteoderm Ranch",
			"tlaai": "Khaadshel Range",
			"pop": 150,
			"tribe": "threehorn",
			"species": "br_hardshell_glyptodont",
			"tack": ["Slot_Tack_BreakerBarding"],
			"herd_count": 4,
			"good": "leather_tack",
			"center": Vector2(490.0, 165.0),
			"rx": 54.0, "rz": 46.0,
			"barn_proto": "br_bldg_great_byre#0",
			"house_proto": "br_bldg_longhouse_block#0",
		},
		{
			"id": "ranch_mammoth",
			"name": "Mammoth Timber & Salvage Ranch",
			"tlaai": "Mamuł Paddock",
			"pop": 150,
			"tribe": "mammoth",
			"species": "br_jungle_mammoth",
			"tack": ["Slot_Tack_TimberHaul"],
			"herd_count": 3,
			"good": "scrap_iron",
			"center": Vector2(-240.0, -610.0),
			"rx": 56.0, "rz": 48.0,
			"barn_proto": "br_tent_mammoth_paddock#0",
			"house_proto": "br_bldg_chief_compound#0",
		},
		{
			"id": "ranch_raptor",
			"name": "Ridge-Raptor Stud Ranch",
			"tlaai": "Araptar Run",
			"pop": 150,
			"tribe": "raptor",
			"species": "br_ridge_raptor",
			"tack": ["Slot_Tack_ThreeClawWar"],
			"herd_count": 5,
			"good": "roasted_meat",
			"center": Vector2(395.0, -455.0),
			"rx": 54.0, "rz": 46.0,
			"barn_proto": "br_bldg_raptor_stable#0",
			"house_proto": "br_bldg_farmhouse#0",
		},
		{
			"id": "ranch_staghorn",
			"name": "Staghorn Beetle & Honey Stead",
			"tlaai": "Istagkhon Stead",
			"pop": 150,
			"tribe": "staghorn",
			"species": "br_staghorn_beetle",
			"tack": ["Slot_Tack_ChitinSaddle"],
			"herd_count": 5,
			"good": "fungus_ale",
			"center": Vector2(-615.0, 185.0),
			"rx": 54.0, "rz": 46.0,
			"barn_proto": "br_bldg_beetle_pen#0",
			"house_proto": "br_bldg_farmhouse#0",
		},
	]


func _build_girder_pads_and_roads() -> void:
	flat_pads.clear()
	ground_precincts.clear()
	clan_camps.clear()

	# Graded pads for all 4 Hamlets, 6 Ranches & the Migratory Band Moot (`(-385, +35)`)
	var moot_c := Vector2(-385.0, 35.0)
	var moot_y: float = _add_flat_pad(moot_c.x, moot_c.y, 56.0, 48.0, 18.0)
	# The external treaty envoy post's yard, level with the terrace it stands at (its far corner would sit 0.8 m low)
	for cv_p: Dictionary in town_civic_lots:
		if cv_p.has("nav_gate"):
			var cvp_p: Vector3 = cv_p["pos"]
			_add_flat_pad(cvp_p.x, cvp_p.z, 22.0, 22.0, 10.0, cvp_p.y)

	var pads_arr: Array[Dictionary] = []
	for pi_m: int in range(6):
		var ma: float = float(pi_m) / 6.0 * TAU + 0.25
		var mp := Vector3(moot_c.x + cos(ma) * 30.0, moot_y, moot_c.y + sin(ma) * 26.0)
		var myaw: float = atan2(moot_c.x - mp.x, moot_c.y - mp.z)
		# The tether: beside the camp, or behind it on the two pads where the road to the Staghorn stead goes by on that side. Whichever band comes,
		# its beast has all its room there (KTownStanding.MOUNT): no tent, fire or cargo, no other camp, no road and no way in reaches into it
		# (tests/tied_beasts_test.gd)
		var beside := Vector3(2.0, 0.0, -13.0) if pi_m in [1, 4] else Vector3(14.0, 0.0, -5.0)
		var tie: Vector3 = mp + beside.rotated(Vector3.UP, myaw)
		pads_arr.append({"id": pi_m, "pos": mp, "yaw": myaw, "tether": Vector3(tie.x, terrain_h(tie.x, tie.z), tie.z)})
	var roost_berths: Array[Dictionary] = []
	for rbi: int in range(mini(2, plats.size())):
		var dp_b: Dictionary = plats[rbi * 2 if plats.size() >= 3 else rbi]
		var bp_y: float = float(dp_b["y"])
		var bp_c := Vector3(float(dp_b["x"]) + 11.5, bp_y, float(dp_b["z"]) + 11.5)
		var lip_b := Vector3(float(dp_b["x"]) + float(dp_b["half"]) + 1.8, bp_y + 0.06, float(dp_b["z"]) + 8.0)
		roost_berths.append({
			"idx": rbi,
			"plat_id": int(dp_b["id"]),
			"plat_name": str(dp_b["name"]),
			"pos": bp_c,
			"yaw": -0.78,
			"hangar_bay_pos": lip_b - Vector3(2.2, 0.0, 0.0),
			"hangar_lip_pos": lip_b,
			"hangar_out_v": Vector3(1.0, 0.0, 0.0),
		})
	nomad_campground = {
		"name": "Gördar Migratory Band Moot & Grazing Commons",
		"tlaai": "Gördar Nda-Kamp",
		"pos": Vector3(moot_c.x, moot_y, moot_c.y),
		"envoy_pos": Vector3(moot_c.x + 12.0, moot_y, moot_c.y - 6.0),
		"radius": 54.0,
		"pads": pads_arr,
		"flyer_berths": roost_berths,
	}

	# Keep flora out of the `R = 214 m` central fortified palisade refuge!
	geomancer_enclave = {
		"name": "Gördar Central Refuge Terrace",
		"pos": Vector3(0.0, SETTLE_Y, 0.0),
		"half_extents": Vector2(PAL_R + 4.0, PAL_R + 4.0),
	}

	for hm: Dictionary in hamlets:
		var hc: Vector2 = hm["center"]
		var hy: float = _add_flat_pad(hc.x, hc.y, float(hm["rx"]), float(hm["rz"]), 20.0)
		hm["y"] = hy
		hm["pos"] = Vector3(hc.x, hy, hc.y)
		var b_list: Array = []
		for bd_v: Variant in hm["buildings"]:
			var bd: Dictionary = bd_v
			var off2: Vector2 = bd["off"]
			b_list.append({"offset": Vector3(off2.x, 0.0, off2.y)})
		ground_precincts.append({"id": str(hm["id"]), "name": str(hm["name"]), "pos": hm["pos"], "buildings": b_list})

	for rn: Dictionary in ranches:
		var rc: Vector2 = rn["center"]
		var ry_p: float = _add_flat_pad(rc.x, rc.y, float(rn["rx"]), float(rn["rz"]), 18.0)
		rn["y"] = ry_p
		rn["pos"] = Vector3(rc.x, ry_p, rc.y)
		clan_camps.append({"id": str(rn["id"]), "name": str(rn["name"]), "tlaai": str(rn["tlaai"]), "pos": rn["pos"]})

	# 3 Brook Bridges along the South, West & East Country Roads
	brook_bridges = [
		_make_brook_bridge("bridge_south_gate", "South Gate Brook Bridge", Vector2(0.0, 286.0), 5.2),
		_make_brook_bridge("bridge_west_moot",  "West Moot & Kraal Bridge", Vector2(-282.0, -90.0), 5.0),
		_make_brook_bridge("bridge_east_ford",  "East Talia-Ford Bridge", Vector2(365.0, 355.0), 5.0),
	]

	var over_s := _over(brook_bridges[0], 4.0)
	var over_w := _over(brook_bridges[1], BRIDGE_RAMP)          # (its ramps are the long ones)
	var over_e := _over(brook_bridges[2], 5.0)

	# Radial Country Roads (`ground_trails` -> drives trodden laterite terrain mask + rural pack convoys!)
	# The beasts on the first six are 3 m wide and stop for nobody, so the middle of a road keeps some 3 m or more from every house, pen, tent,
	# hearth, trunk and root, and a road ends in front of a ranch's gate (tests/town_seats_test.gd goes along the six with the caravans)
	ground_trails = [
		# 0: North Highway (North Gate -> the street of North Salvage Hamlet -> Mammoth Ranch)
		{"id": "road_north", "pts": [
			Vector2(0.0, -PAL_R), Vector2(18.0, -360.0), Vector2(24.0, -515.0), Vector2(22.0, -541.0), Vector2(15.0, -551.0), Vector2(9.0, -552.3),
			Vector2(-20.0, -552.3), Vector2(-190.0, -574.0), Vector2(-222.0, -577.0), Vector2(-241.0, -577.0),
		]},
		# 1: Northeast Raptor Spur, off the highway south of the hamlet
		{"id": "road_ne_raptor", "pts": [
			Vector2(24.0, -512.0), Vector2(52.0, -511.0), Vector2(220.0, -505.0), Vector2(300.0, -463.0), Vector2(366.0, -427.0), Vector2(395.0, -423.0),
		]},
		# 2: South Brook Road (South Gate -> South Bridge -> round the houses of the Threehorn Ranch)
		{"id": "road_south", "pts": [Vector2(0.0, PAL_R)] + over_s + [
			Vector2(-65.0, 410.0), Vector2(-84.0, 520.0), Vector2(-88.0, 553.0), Vector2(-104.0, 572.0), Vector2(-136.0, 574.0),
		]},
		# 3: Southwest Cascade Mill Spur, into the hamlet's south yard
		{"id": "road_sw_mill", "pts": [
			over_s[3], Vector2(-190.0, 315.0), Vector2(-322.0, 298.0), Vector2(-338.0, 293.0), Vector2(-345.0, 283.0),
		]},
		# 4: West Moot & Kraal Road (West Gate -> West Bridge -> north of the Migratory Band Moot -> Longcrawler Ranch)
		{"id": "road_west", "pts": [Vector2(-PAL_R, 0.0), Vector2(-222.0, -4.0), Vector2(-231.0, -58.0)] + over_w + [
			Vector2(-325.0, -66.0), Vector2(-383.0, -9.0), Vector2(-500.0, -172.0), Vector2(-528.0, -212.0), Vector2(-536.0, -222.0),
		]},
		# 5: West Staghorn Spur, through the moot between the bands' pads and west of its fire
		{"id": "road_w_staghorn", "pts": [
			Vector2(-383.0, -9.0), Vector2(-380.7, 12.5), Vector2(-383.0, 18.0), Vector2(-397.5, 31.0), Vector2(-396.0, 44.0), Vector2(-389.5, 53.0),
			Vector2(-389.5, 65.0), Vector2(-405.0, 75.0), Vector2(-505.0, 115.0), Vector2(-572.0, 196.0), Vector2(-590.0, 212.0), Vector2(-616.0, 218.0),
		]},
		# 6: East Orchard & Talia-Ford Road (East Gate -> East Orchard Hamlet; Hardshell Ranch -> East Bridge -> Talia-Ford Hamlet)
		{"id": "road_east", "pts": [
			Vector2(PAL_R, 0.0), Vector2(224.0, -3.0), Vector2(380.0, -55.0), Vector2(535.0, -95.0), Vector2(560.0, -100.0), Vector2(567.0, -112.0),
			Vector2(577.0, -124.0),
		]},
		{"id": "road_se_ford", "pts": [
			Vector2(PAL_R, 0.0), Vector2(224.0, 4.0), Vector2(355.0, 120.0), Vector2(445.0, 186.0), Vector2(480.0, 197.0), Vector2(484.0, 203.0),
			Vector2(455.0, 225.0),
		] + over_e + [Vector2(362.0, 480.0), Vector2(361.0, 508.0)]},
	]


# ---------------------------------------------------------------------------
# 5. Terrain Heightfield (`10-core.js:144` with Widened Cascade Vale & Rural Pads)
# ---------------------------------------------------------------------------
func raw_terrain_h(x: float, z: float, apply_pads: bool = true) -> float:
	var rv: Vector2 = river_near(x, z)
	var d: float = rv.x
	var s: float = rv.y
	var wl: float = river_level(s)
	var half: float = river_half_at(s)
	var ck: float = cataract_k(s)

	# Widened `near_brook` vale (`16..165 m`) + water-table floor so ground NEVER dips below brook water level (`KNOWN_ISSUES.md:95`)!
	var near_brook: float = smooth01(half + 14.0, half + 165.0, d)
	var h: float = ground_plane(x, z) \
		+ (22.0 * sig2(x + 900.0, z - 400.0, 0.0023) + 8.0 * sig2(x - 300.0, z + 700.0, 0.0071)) * near_brook \
		+ 0.90 * sig2(x, z, 0.033)
	h = maxf(h, wl + 1.20)

	var edge: float = maxf(absf(x), absf(z))
	if edge > 1800.0:
		h += 68.0 * smooth01(1800.0, 3450.0, edge) * (0.5 + 0.5 * fbm2(x * 0.0011 + 3.0, z * 0.0011 - 8.0))

	# Central leveled terrace (`SETTLE_R = 222 m`, `SETTLE_Y = 34.6 m`)
	var r0: float = Vector2(x, z).length()
	if r0 < SETTLE_R + 125.0:
		h = lerpf(SETTLE_Y + 0.03 * sig2(x, z, 0.05), h, smooth01(SETTLE_R, SETTLE_R + 125.0, r0))

	# Deep U-shaped river channel (`d < half + 18.0 m` — wide enough that `12.5 m` grid chords NEVER bridge above `wl`!)
	if d < half + 18.0:
		var bank_top: float = maxf(h, wl + 1.05)
		if d <= half:
			var center_u: float = smooth01(0.0, half, d)
			h = wl - (2.45 - 0.55 * ck) + 0.72 * center_u * center_u + ck * 0.25 * sig2(x, z, 0.18)
		else:
			var bank_u: float = smooth01(half, half + 18.0, d)
			h = lerpf(wl - 1.73 + 0.55 * ck, bank_top, bank_u)

	for m: Vector4 in terrain_mounds:
		var dx: float = x - m.x
		var dz: float = z - m.y
		var q: float = (dx * dx + dz * dz) / maxf(1.0, m.z * m.z)
		if q < 1.0 and d > half + 16.0:
			var f: float = 1.0 - q
			h += m.w * f * f

	if apply_pads and d > half + 14.0:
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
# 6. `46` Shorter `150–270 m` Wild Hypertrees + `220` Far Forest Silhouettes
# ---------------------------------------------------------------------------
func _build_girder_hypertrees() -> void:
	_reseed(310501)
	trees.clear()
	far_trees.clear()
	terrain_mounds.clear()
	occ_tree_count = 0

	var tries: int = 0
	while trees.size() < 46 and tries < 9000:
		tries += 1
		var wx: float = _rr(-1360.0, 1360.0)
		var wz: float = _rr(-1360.0, 1360.0)
		if Vector2(wx, wz).length() < PAL_R + 72.0:
			continue
		if river_dist(wx, wz) < 46.0:
			continue
		var clear_ok: bool = true
		for pad: Dictionary in flat_pads:
			if absf(wx - float(pad["x"])) < float(pad["rx"]) + 48.0 and absf(wz - float(pad["z"])) < float(pad["rz"]) + 48.0:
				clear_ok = false
				break
		if clear_ok:
			for tr_d: Dictionary in ground_trails:
				var pts: Array = tr_d["pts"]
				for i: int in range(pts.size() - 1):
					var p0: Vector2 = pts[i]
					var p1: Vector2 = pts[i + 1]
					if seg_dist2(wx, wz, p0.x, p0.y, p1.x, p1.y) < 32.0:
						clear_ok = false
						break
				if not clear_ok:
					break
		if clear_ok:
			for et: Dictionary in trees:
				if Vector2(float(et["x"]) - wx, float(et["z"]) - wz).length() < 168.0:
					clear_ok = false
					break
		if not clear_ok:
			continue
		var sp_i: int = 3 if _chance(0.14) else _ri(0, 2)
		var gspec: Dictionary = GI_SPECIES[sp_i]
		trees.append({
			"id": trees.size(),
			"x": wx,
			"z": wz,
			"sp": sp_i,
			"role": "",
			"tribe": "",
			"H": _rr(float(gspec["h_min"]), float(gspec["h_max"])),
			"rb": _rr(float(gspec["rb_min"]), float(gspec["rb_max"])),
			"crownR": _rr(float(gspec["cr_min"]), float(gspec["cr_max"])),
			"crown0": float(gspec["crown0"]),
			"seed": _ri(1, 1000000),
			"y0": 0.0,
			"plat_id": -1,
		})

	var ftries: int = 0
	while far_trees.size() < 220 and ftries < 10000:
		ftries += 1
		var fx: float = _rr(-3350.0, 3350.0)
		var fz: float = _rr(-3350.0, 3350.0)
		if absf(fx) < 1480.0 and absf(fz) < 1480.0:
			continue
		if river_dist(fx, fz) < 42.0:
			continue
		var fok: bool = true
		for ef: Dictionary in far_trees:
			if Vector2(float(ef["x"]) - fx, float(ef["z"]) - fz).length() < 210.0:
				fok = false
				break
		if fok:
			var fsp: int = 3 if _chance(0.12) else _ri(0, 2)
			var fspec: Dictionary = GI_SPECIES[fsp]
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
		terrain_mounds.append(Vector4(float(t["x"]), float(t["z"]), float(t["rb"]) * 3.0, 2.2))
	for t2: Dictionary in trees:
		t2["y0"] = raw_terrain_h(float(t2["x"]), float(t2["z"]), true) - 1.4
	for ft2: Dictionary in far_trees:
		ft2["y0"] = raw_terrain_h(float(ft2["x"]), float(ft2["z"]), false) - 1.4


# ---------------------------------------------------------------------------
# 7. Unified 100%-Connected 3D Navigation Graph (Town + 30-Storey Towers +
#    Sky-Roost Bridges + Lifts + 4 Rural Hamlets + 6 Ranches + Migratory Moot)
# ---------------------------------------------------------------------------
static func tower_stair_pts(tw: Dictionary, k: int) -> Array[Vector3]:
	var floors_a: Array = tw["floors"]
	var y0: float = float((floors_a[k] as Dictionary)["y"])
	var y1: float = float((floors_a[k + 1] as Dictionary)["y"])
	var ym: float = 0.5 * (y0 + y1)
	var tx: float = float(tw["x"])
	var tz: float = float(tw["z"])
	return [
		Vector3(tx - 5.2, y0, tz - 2.6),
		Vector3(tx + 5.2, ym, tz - 2.6),
		Vector3(tx + 5.2, ym, tz + 2.6),
		Vector3(tx - 5.2, y1, tz + 2.6),
	]


func _build_girder_nav_graph() -> void:
	nav_nodes.clear()
	nav_edges.clear()
	nav_adj.clear()

	# 1. Central Assembly Hall Ring (`r = 22.5 m`) & 4 Hall Doors
	var hall_ring: Array[int] = []
	for i: int in range(12):
		var a: float = float(i) / 12.0 * TAU
		hall_ring.append(_nav_add(Vector3(cos(a) * 22.5, SETTLE_Y, sin(a) * 22.5), -1, 0, "market"))
	for i2: int in range(12):
		_nav_edge(hall_ring[i2], hall_ring[(i2 + 1) % 12], "ground")

	# 2. Square Court Ring Road (`±92 m`) & N/S/E/W Avenues out to the 4 Palisade Gates
	var sq_ring: Array[int] = []
	var sq_r: float = 92.0
	for side_d: Array in [[-1.0, -1.0, 1.0, 0.0], [1.0, -1.0, 0.0, 1.0], [1.0, 1.0, -1.0, 0.0], [-1.0, 1.0, 0.0, -1.0]]:
		for si: int in range(8):
			var u: float = float(si) / 8.0 * 2.0 * sq_r
			var rx: float = float(side_d[0]) * sq_r + float(side_d[2]) * u
			var rz: float = float(side_d[1]) * sq_r + float(side_d[3]) * u
			sq_ring.append(_nav_add(Vector3(rx, SETTLE_Y, rz), -1, 0, "road"))
	for si2: int in range(sq_ring.size()):
		_nav_edge(sq_ring[si2], sq_ring[(si2 + 1) % sq_ring.size()], "ground")

	# Patrol ring (`r = PAL_R - 8`) + Wall-Walk ring (`r = PAL_R - 1.8`, `y = SETTLE_Y + 3.6`) + 8 Wall-Walk Stairs!
	var patrol_ring: Array[int] = []
	var wall_ring: Array[int] = []
	for pi: int in range(32):
		var pa: float = float(pi) / 32.0 * TAU
		patrol_ring.append(_nav_add(Vector3(cos(pa) * (PAL_R - 8.0), SETTLE_Y, sin(pa) * (PAL_R - 8.0)), -1, 0, "patrol"))
		wall_ring.append(_nav_add(Vector3(cos(pa) * (PAL_R - 1.8), SETTLE_Y + 3.6, sin(pa) * (PAL_R - 1.8)), -1, 1, "wallwalk"))
	for pi2: int in range(32):
		_nav_edge(patrol_ring[pi2], patrol_ring[(pi2 + 1) % 32], "ground")
		_nav_edge(wall_ring[pi2], wall_ring[(pi2 + 1) % 32], "deck")
	for wws: Dictionary in wall_walk_stairs:
		var nb: int = nearest_nav_node(wws["bot"] as Vector3, 40.0)
		var nt: int = _nearest_in_list(wall_ring, wws["top"] as Vector3)
		if nb >= 0 and nt >= 0:
			_nav_edge(nb, nt, "stair")

	# 4 Cardinal Gate Avenues linking `hall_ring <-> sq_ring <-> patrol_ring <-> gate_node`
	var gate_nids: Dictionary = {}
	for gt: Dictionary in palisade_gates:
		var gx: float = float(gt["x"])
		var gz: float = float(gt["z"])
		var dir2 := Vector2(gx, gz).normalized()
		var n_hr: int = _nearest_in_list(hall_ring, Vector3(dir2.x * 22.5, SETTLE_Y, dir2.y * 22.5))
		var n_sq: int = _nearest_in_list(sq_ring, Vector3(dir2.x * sq_r, SETTLE_Y, dir2.y * sq_r))
		var n_pt: int = _nearest_in_list(patrol_ring, Vector3(dir2.x * (PAL_R - 8.0), SETTLE_Y, dir2.y * (PAL_R - 8.0)))
		var n_gt: int = _nav_add(Vector3(gx, SETTLE_Y, gz), -1, 0, "gate")
		_nav_edge(n_hr, n_sq, "ground")
		_nav_edge(n_sq, n_pt, "ground")
		_nav_edge(n_pt, n_gt, "ground")
		gt["nav_id"] = n_gt
		gate_nids[str(gt["id"])] = n_gt

	# Connect Town Civic Buildings to nearest ground road node
	var ground_trunk: Array[int] = []
	ground_trunk.append_array(hall_ring)
	ground_trunk.append_array(sq_ring)
	ground_trunk.append_array(patrol_ring)
	for cv: Dictionary in town_civic_lots:
		var cp: Vector3 = cv["pos"]
		var cn: int = _nav_add(cp, -1, 0, "civic")
		if cv.has("nav_gate") and gate_nids.has(str(cv["nav_gate"])):
			_nav_edge(cn, int(gate_nids[str(cv["nav_gate"])]), "ground") # outside the palisade: in by its gate
		else:
			_nav_edge(cn, _nearest_in_list(ground_trunk, cp), "ground")
		cv["nav_id"] = cn

	# 3. 4 Cyclopean 30-Storey Towers (Switchback Core Stairs + Gallery Loops + Sky-Roost Decks + Lifts + Bridges!)
	var deck_rings: Dictionary = {}
	for tw: Dictionary in towers:
		var tid: int = int(tw["id"])
		var pid: int = int(tw["deck_plat_id"])
		var floors_a: Array = tw["floors"]
		var core_by_k: Dictionary = {}
		var prev_top: int = -1
		for k: int in range(TOWER_N):
			var sp: Array[Vector3] = tower_stair_pts(tw, k)
			if k == TOWER_N - 1:
				var nt_last: int = _nav_add(sp[0], pid, k, "core")
				if prev_top >= 0:
					_nav_edge(prev_top, nt_last, "deck")
				core_by_k[k] = nt_last
				break
			var n0: int = _nav_add(sp[0], pid, k, "core")
			var n1: int = _nav_add(sp[1], pid, k, "stair")
			var n2: int = _nav_add(sp[2], pid, k, "stair")
			var n3: int = _nav_add(sp[3], pid, k + 1, "stair")
			_nav_edge(n0, n1, "stair")
			_nav_edge(n1, n2, "deck")
			_nav_edge(n2, n3, "stair")
			if prev_top >= 0:
				_nav_edge(prev_top, n0, "deck")
			prev_top = n3
			core_by_k[k] = n0

		# Gallery loops on inhabited floors (`0..5` & `25..29`), connected via west core corridor!
		for fl_d: Dictionary in floors_a:
			if str(fl_d["kind"]) != "inhabited":
				continue
			var fk: int = int(fl_d["k"])
			var fy: float = float(fl_d["y"])
			var gloop: Array[int] = []
			for c_side: Array in [[-1.0, -1.0, 1.0, 0.0], [1.0, -1.0, 0.0, 1.0], [1.0, 1.0, -1.0, 0.0], [-1.0, 1.0, 0.0, -1.0]]:
				for gi: int in range(4):
					var u_g: float = float(gi) / 4.0 * 2.0 * GALLERY_WALK
					var gx_l: float = float(tw["x"]) + float(c_side[0]) * GALLERY_WALK + float(c_side[2]) * u_g
					var gz_l: float = float(tw["z"]) + float(c_side[1]) * GALLERY_WALK + float(c_side[3]) * u_g
					gloop.append(_nav_add(Vector3(gx_l, fy, gz_l), pid, fk, "gallery"))
			for gi2: int in range(gloop.size()):
				_nav_edge(gloop[gi2], gloop[(gi2 + 1) % gloop.size()], "deck")
			var west_g: int = _nearest_in_list(gloop, Vector3(float(tw["x"]) - GALLERY_WALK, fy, float(tw["z"])))
			if core_by_k.has(fk) and west_g >= 0:
				_nav_edge(int(core_by_k[fk]), west_g, "deck")
			if fk == 0:
				# Connect Tower Ground Plinths (`4` faces) to town ground road network!
				for p_dir: Array in [[0.0, -1.0], [0.0, 1.0], [-1.0, 0.0], [1.0, 0.0]]:
					var g_in: int = _nearest_in_list(gloop, Vector3(float(tw["x"]) + float(p_dir[0]) * GALLERY_WALK, fy, float(tw["z"]) + float(p_dir[1]) * GALLERY_WALK))
					var out_p := Vector3(float(tw["x"]) + float(p_dir[0]) * (TOWER_HALF + 4.0), SETTLE_Y, float(tw["z"]) + float(p_dir[1]) * (TOWER_HALF + 4.0))
					var g_out: int = _nav_add(out_p, -1, 0, "towerdoor")
					_nav_edge(g_in, g_out, "stair")
					_nav_edge(g_out, _nearest_in_list(ground_trunk, out_p), "ground")

		# Sky-Roost Deck Walk Loop (`y = 180.2 m`, `r_walk = TOWER_HALF + 2.8 = 26.8 m`)
		var dp: Dictionary = plats[pid]
		var dy: float = float(dp["y"])
		var dr_w: float = TOWER_HALF + 2.8
		var dloop: Array[int] = []
		for d_side: Array in [[-1.0, -1.0, 1.0, 0.0], [1.0, -1.0, 0.0, 1.0], [1.0, 1.0, -1.0, 0.0], [-1.0, 1.0, 0.0, -1.0]]:
			for di: int in range(6):
				var u_d: float = float(di) / 6.0 * 2.0 * dr_w
				var dx_l: float = float(tw["x"]) + float(d_side[0]) * dr_w + float(d_side[2]) * u_d
				var dz_l: float = float(tw["z"]) + float(d_side[1]) * dr_w + float(d_side[3]) * u_d
				dloop.append(_nav_add(Vector3(dx_l, dy, dz_l), pid, DECK_K, "deckwalk"))
		for di2: int in range(dloop.size()):
			_nav_edge(dloop[di2], dloop[(di2 + 1) % dloop.size()], "deck")
		if core_by_k.has(DECK_K):
			_nav_edge(int(core_by_k[DECK_K]), _nearest_in_list(dloop, Vector3(float(tw["x"]) - dr_w, dy, float(tw["z"]))), "deck")
		deck_rings[pid] = dloop
		((dp["nav_rings"] as Dictionary)[0] as Dictionary)["inner"] = dloop

		# Connect Tower Capstan Lift (`ground <-> Sky-Roost Deck`)
		var lf_d: Dictionary = lifts[int(tw["lift_id"])]
		var lf_bot: int = _nav_add(Vector3(float(lf_d["x"]), float(lf_d["y0"]), float(lf_d["z"])), -1, 0, "liftfoot")
		var lf_top: int = _nav_add(Vector3(float(lf_d["x"]), float(lf_d["y_top"]), float(lf_d["z"])), pid, DECK_K, "lifthead")
		_nav_edge(lf_bot, _nearest_in_list(ground_trunk, Vector3(float(lf_d["x"]), SETTLE_Y, float(lf_d["z"]))), "ground")
		_nav_edge(lf_bot, lf_top, "lift")
		_nav_edge(lf_top, _nearest_in_list(dloop, Vector3(float(lf_d["x"]), dy, float(lf_d["z"]))), "deck")
		lf_d["nav_bot_id"] = lf_bot
		lf_d["nav_top_id"] = lf_top
		var _unused_tid: int = tid

	# 4. 4 Sky-Roost Rope Bridges (`NW <-> NE <-> SE <-> SW`)
	for br: Dictionary in bridges:
		var ha: Dictionary = br["a"]
		var hb: Dictionary = br["b"]
		var ring_a: Array[int] = deck_rings[int(ha["plat_id"])]
		var ring_b: Array[int] = deck_rings[int(hb["plat_id"])]
		var na_h: int = _nav_add(Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"])), int(ha["plat_id"]), DECK_K, "bridgehead")
		var nb_h: int = _nav_add(Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"])), int(hb["plat_id"]), DECK_K, "bridgehead")
		var n_mid: int = _nav_add(Vector3(0.5 * (float(ha["x"]) + float(hb["x"])), bridge_y(br, 0.5), 0.5 * (float(ha["z"]) + float(hb["z"]))), -1, DECK_K, "bridge")
		_nav_edge(na_h, _nearest_in_list(ring_a, Vector3(float(ha["x"]), float(ha["y"]), float(ha["z"]))), "deck")
		_nav_edge(nb_h, _nearest_in_list(ring_b, Vector3(float(hb["x"]), float(hb["y"]), float(hb["z"]))), "deck")
		_nav_edge(na_h, n_mid, "bridge")
		_nav_edge(n_mid, nb_h, "bridge")

	# 5. Radial Country Roads, Brook Bridges, 4 Rural Hamlets, 6 Ranches & Migratory Band Moot!
	var rural_nodes: Array[int] = []
	for gt_k: Variant in gate_nids.keys():
		rural_nodes.append(int(gate_nids[gt_k]))

	for tr_d: Dictionary in ground_trails:
		var pts: Array = tr_d["pts"]
		var prev_r: int = -1
		for pi_r: int in range(pts.size()):
			var p2: Vector2 = pts[pi_r]
			var py: float = terrain_h(p2.x, p2.y)
			# Snap bridge endpoints to bridge deck height
			for bbr: Dictionary in brook_bridges:
				for end_k: String in ["a", "b"]:
					var ep: Vector3 = bbr[end_k]
					if Vector2(ep.x - p2.x, ep.z - p2.y).length() < 4.0:
						py = ep.y
			var existing: int = -1
			for rn_id: int in rural_nodes:
				var rp_n: Vector3 = (nav_nodes[rn_id] as Dictionary)["pos"]
				if Vector2(rp_n.x - p2.x, rp_n.z - p2.y).length() < 8.0:
					existing = rn_id
					break
			if existing < 0:
				existing = _nav_add(Vector3(p2.x, py, p2.y), -1, -2, "country_road")
				rural_nodes.append(existing)
			if prev_r >= 0 and prev_r != existing:
				_nav_edge(prev_r, existing, "ground")
			prev_r = existing

	for hm: Dictionary in hamlets:
		var hp: Vector3 = hm["pos"]
		var hn: int = _nav_add(hp, -1, -2, "hamlet")
		_nav_edge(hn, _nearest_in_list(rural_nodes, hp), "ground")
		hm["nav_id"] = hn

	for rn: Dictionary in ranches:
		var rp_c: Vector3 = rn["pos"]
		var rnn: int = _nav_add(rp_c, -1, -2, "ranch")
		_nav_edge(rnn, _nearest_in_list(rural_nodes, rp_c), "ground")
		rn["nav_id"] = rnn

	if not nomad_campground.is_empty():
		var mp_c: Vector3 = nomad_campground["pos"]
		var mn: int = _nav_add(mp_c, -1, -2, "moot")
		_nav_edge(mn, _nearest_in_list(rural_nodes, mp_c), "ground")
		nomad_campground["nav_id"] = mn

	# BFS Connectivity Audit across ALL `nav_nodes`!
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
