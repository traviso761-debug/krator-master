extends RefCounted
## GREATER XANADU'S BUILT PLACES in the open world (openworld/xanadu-sphere/PLAN-SE-EXPANSION.md, "The placed sites"): the
## towns, the fort, the ruin, the wayhouses and the camps that existed before the SE expansion was drawn, each at its pin.
##   towns    Mount Esper, Mantis, the Resinmonger Estates, Solta: their own builders (esper/es_town.gd and its kin, with
##            Mantis's and Solta's works) on the drawn ground, the town's page ground stamped into it as a town cut
##            and the five of the new-settlements pass: Jabal, Eidolon, Ruinsgate, Wadi Winda, Upsprings, each its own town module
##            and works (jabal/, eidolon/, ruinsgate/, wadi_winda/, upsprings/)
##   exports  Ranger HQ (kits/yuni's sites page) and the ruin south of the range (kits/ancients), as glbs with their pads
##            (tools/export_gx_sites_godot.py)
##   camps    the Stalker Gate's ten kept wayhouses and thirty-nine bothies, the Rangers' last cairn, the outlaws' camps: the
##            catch-bowl network's own layouts (krator/catch_bowl_network.gd), without its markers and labels
##   roads    the Rangers' three trails, the two highways, and a spur from each town's track to the road nearest its end
## MOUNT ESPER ALONE RUNS ITS SIM (the owner's order for this pass). Out of range it sleeps, hidden, and catches up with the
## clock when the eye returns, so its books run on; every other place is freed and built again.
## THE RUIN IS NEVER NAMED in anything a player reads, no road goes to it, and it is a silhouette with a body, nothing to enter.
##
## Frames: a town's node stands at its zero in the scene frame, `lift` up, so its builders' own coordinates and datum hold.

const KWorkers := preload("res://krator/kworkers.gd")
const PlacedGround := preload("res://xanadu/xa_placed_ground.gd")
const PlacedEsperSim := preload("res://xanadu/xa_placed_esper_sim.gd")
const EsperScene := preload("res://esper.gd")
const EsperTown := preload("res://esper/es_town.gd")
const EsperInteriors := preload("res://esper/es_interiors.gd")
const MantisTown := preload("res://mantis/mn_town.gd")
const MantisWorks := preload("res://mantis/mn_works.gd")
const SoltaWorks := preload("res://solta/so_works.gd")
const JabalTown := preload("res://jabal/jb_town.gd")
const JabalWorks := preload("res://jabal/jb_works.gd")
const EidolonTown := preload("res://eidolon/eid_town.gd")
const EidolonCitadel := preload("res://eidolon/eid_citadel.gd")
const RuinsgateTown := preload("res://ruinsgate/rg_town.gd")
const RuinsgateSever := preload("res://ruinsgate/rg_sever.gd")
const RuinsgateWorks := preload("res://ruinsgate/rg_works.gd")
const WadiWindaTown := preload("res://wadi_winda/ww_town.gd")
const UpspringsTown := preload("res://upsprings/us_town.gd")
const UpspringsWorks := preload("res://upsprings/us_works.gd")
## a data folder's own town module (Esper's, where it has none)
const TOWNS := {"mantis": MantisTown, "jabal": JabalTown, "eidolon": EidolonTown, "ruinsgate": RuinsgateTown,
	"wadi-winda": WadiWindaTown, "upsprings": UpspringsTown}
const EsperSimLayer := preload("res://esper/es_sim_layer.gd")
const KRand := preload("res://tests/rand/krand.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XaBanditCampsMount := preload("res://xanadu/xa_bandit_camps_mount.gd")

const DATA := "res://data/gx-placed/"
const KEEP_BIN := 4.0
const STATION_EASE := 55.0       # metres over which a cut fades out before a station's box
const FULL := 0.97               # a cut's weight at which the ground is the town's own
## rects [x0, z0, x1, z1] in the town's frame: the ground that is wholly the town's. `fit` is the one whose median height sets
## the town on the drawn ground, `bias` metres over that. `centre` and `half` frame the cut's grid; `pin_at` is where the
## town's frame holds its pin (Mantis stands 250 m south of its own so that the Bowl's Mantis station lies outside its wall);
## `at` a place of its own (the Estates, 5.5 km out at 1:1, inside Mantis's wall on the 1:20 ground)
## the drawn river ran through Esper's streets, corner to corner. The town's own plan has the Bruk cedra pass south-west of it, so
## its line is taken round the west and south, outside the plots: the least-climb line over the drawn ground (town's frame, metres)
## It keeps past the ground eased into the town's (`ease`): a bed is the drawn world's own height, so on ground eased down beside it
## the river stood on a wall 25 m high, and nearer still its banks (RIV_GRADE) cut the town's ground away
const ESPER_RIVER := [[-521, -719], [-580, -600], [-610, -400], [-620, -150], [-620, 150], [-610, 360], [-540, 490], [-330, 620],
	[-290, 690], [-56, 880], [300, 912], [960, 904]]
## The five of the new-settlements pass were laid on their own pages' ground. The drawn world stands a slope of kilometres in a few
## hundred metres, so three stand off their pins (`off_pin`: how far, at the most), on the nearest ground their plans fit: at the
## pins their edges were 275 (Ruinsgate), 261 (Jabal) and 75 m (Upsprings) off the drawn ground; here 34, 30 and 16.
##   Jabal 1.5 km west, clear of the Hmm and the Brk Jbl, which met inside its walls; Ruinsgate 1.2 km north; Upsprings 1.9 km
##   SE; Eidolon 340 m NW, its pin still inside its walls, its plan not turned (24 deg on its page's map)
## Wadi Winda stands at its pin, on the floor of the Winda Riba's valley, and the river takes the bed its plan gives it, round
## the west and south of the gardens (`own_river`: it runs over the site's own ground)
const WINDA_RIBA := [[-852, -232], [-770, -280], [-672, -306], [-615, -255], [-545, -155], [-460, -32], [-299, 201], [-215, 325], [-120, 375],
	[0, 385], [140, 370], [260, 320], [340, 250], [372, 190]]
## Solta and its pin stand on the north shore of the Bowl's lake, in Jabal's land (the owner, 2026-12-23: "can we move it to a drier
## spot", near the lake: "almost 1 km is a long way to haul salt water", "Move the pin", "Jabal's shore"): 327 mm of rain a year
## against 815 over its ground at the old pin (px 1169, 1150), its pans 230 m from the water, no river within 280 m. The lake lies
## between it and the highway, so its salt road goes round the east end: from the pans to the highway north of Jabal (town's frame;
## the least-climb line over the drawn ground, 6.5 % at the steepest)
const SOLTA_ROAD := [[-390, 1468], [-310, 1512], [234, 1448], [1834, 1480], [2218, 1288], [2602, 1160], [2986, 1096], [4714, 1096],
	[4938, 1160], [5162, 1320]]
const SITES := [
	{"key": "esper", "name": "Mount Esper", "pin": "settlement:sq11desertw7", "kind": "town", "data": "esper", "laid": "esper-laid.json",
		"rects": [[-400, -340, 420, 320]], "ease": 160.0, "half": 640.0, "mask_cell": 10.0, "track_m": 1500.0,
		"river": "gxse.river.-14.-7.0", "river_pts": ESPER_RIVER},
	{"key": "mantis", "name": "Mantis", "pin": "settlement:slw9dufqfs", "kind": "town", "data": "mantis", "laid": "mantis-laid.json",
		"pin_at": [90.0, -250.0], "rects": [[-790, -320, 930, 520], [-1000, -320, -780, 740], [-790, 520, -300, 740]],
		"ease": 220.0, "half": 1240.0, "mask_cell": 10.0, "track_m": 1300.0, "bias": 8.0, "lake": [-985, -300, -700, 725]},
	{"key": "estates", "name": "Resinmonger Estates", "pin": "settlement:slw9dufqfs", "kind": "town", "data": "mantis", "laid": "mantis-laid.json",
		"at": [30100.0, -37500.0], "centre": [5984.0, 5440.0], "grid": "mid", "rects": [[5200, 5050, 6750, 5850]],
		"ease": 180.0, "half": 1088.0, "mask_cell": 16.0, "track_m": 0.0,
		"lanes": {"upper": [[6356.8, 5257.7], [5753.0, 5645.8]]}, "met_by": ["mantis", "izani", [[5318.0, 5575.0], [5326.0, 5549.5], [5339.4, 5552.5]]]},
	{"key": "solta", "name": "Solta", "pin": "settlement:s0zgu7u6yb", "kind": "town", "data": "solta", "laid": "solta-laid.json",
		"lanes": {"salt": SOLTA_ROAD}, "rects": [[-170, -130, 190, 160], [-1560, 1130, -330, 1630], [-430, 100, 40, 1140]], "ease": 160.0, "half": 1840.0,
		"mask_cell": 20.0, "track_m": 1500.0, "bias": 12.0},
	{"key": "jabal", "name": "Jabal", "pin": "settlement:sa5o6dvjdv", "kind": "town", "data": "jabal", "laid": "jabal-laid.json",
		"pin_at": [1480.0, -129.0], "off_pin": 1600.0, "rects": [[-640, -600, 640, 690], [40, 180, 900, 1000]], "ease": 150.0,
		"half": 1200.0, "mask_cell": 10.0, "track_m": 1300.0},
	{"key": "eidolon", "name": "Eidolon", "pin": "settlement:skz25tuq0w", "kind": "town", "data": "eidolon", "laid": "eidolon-laid.json",
		"pin_at": [300.0, 150.0], "rects": [[-640, -575, 640, 575], [-180, 560, 500, 1010]], "ease": 150.0, "half": 1200.0,
		"mask_cell": 10.0, "track_m": 1300.0},
	{"key": "ruinsgate", "name": "Ruinsgate", "pin": "settlement:scyeauyek7", "kind": "town", "data": "ruinsgate", "laid": "ruinsgate-laid.json",
		"pin_at": [100.0, 1200.0], "off_pin": 1300.0, "rects": [[-290, -270, 430, 270], [-230, 260, 60, 400]], "ease": 200.0,
		"half": 680.0, "mask_cell": 10.0, "track_m": 1300.0, "own_lake": true},
	{"key": "wadi_winda", "name": "Wadi Winda", "pin": "settlement:wadi-winda", "kind": "town", "data": "wadi-winda", "laid": "wadi-winda-laid.json",
		"rects": [[-215, -185, 215, 230], [-645, -390, -170, 300]], "ease": 110.0, "half": 800.0, "mask_cell": 10.0,
		"track_m": 900.0, "bias": 10.0, "river": "gxse.river.-13.-8.5", "river_pts": WINDA_RIBA, "own_river": true},
	{"key": "upsprings", "name": "Upsprings", "pin": "settlement:upsprings", "kind": "town", "data": "upsprings", "laid": "upsprings-laid.json",
		"pin_at": [-1300.0, -1400.0], "off_pin": 2000.0, "rects": [[-240, -420, 240, 290]], "ease": 130.0, "half": 600.0,
		"mask_cell": 10.0, "track_m": 1300.0},
	{"key": "ranger_hq", "name": "Ranger HQ", "pin": "settlement:sz85a8i5js", "kind": "glb", "rects": [[-134, -70, 88, 70]], "ease": 90.0,
		"half": 240.0, "mask_cell": 8.0},
	{"key": "hub01", "name": "", "pin": "settlement:sodpa02bfv", "kind": "glb", "disc": 1850.0, "ease": 800.0, "half": 2704.0, "dry_r": 2650.0,
		"mask_cell": 32.0, "bias": 40.0, "hidden": true, "mount_r": 9000.0, "drop_r": 13000.0},
]
const FURNITURE_FAR := 320.0          # an exported site's furniture is drawn this near its middle (m)
const QAHT_PIN := "camp:BF-05.qaht"
const CAMP_R := 26.0             # a camp's level pad, eased out by CAMP_EASE
const CAMP_EASE := 46.0
const CAMP_CLEAR := 8.0          # ... and the plants kept back past its edge (a crown is wider than its trunk)
const GATE_CLEAR := [60.0, 9.0]  # the ground before a gate: how far out it is kept clear of trees, and how far each side
const CAMP_LOOKS := 26           # a camp's level spot is looked for on so many rings round its point, CAMP_LOOK_M apart
const CAMP_LOOK_M := 20.0
const BOTHY_LOOKS := 13
const BOTHY_LOOK_M := 12.0
const STANDS := "res://data/xanadu-sphere/stands.json"
const BOTHY_R := 6.5             # a bothy's footing: its nearest level spot is looked for, and a pad cut only where there is none
const LAKE_RIM := 2.0            # metres the ground stands over a lake sheet's edge, and
const LAKE_SLOPE := 0.2          # the bed's fall from there
const CAMP_MOUNT := 1500.0
const CAMP_DROP := 2300.0
const ROAD_STEP := 5.0
const ROAD_PIECE := 260.0
const ROAD_MOUNT := 1300.0
const ROAD_DROP := 2000.0
const ROAD_LIFT := 0.22
const SPUR_MAX := 3500.0

var region: RefCounted = null
var holder: Node3D = null
var boxes: Array = []            # the stations' boxes in the scene (Rect2)
var sites: Array = []            # {key, name, kind, rec, pin, origin, lift, centre, xf, laid, ground, cut, mount_r, drop_r, node, town, failed, asleep}
var camps: Array = []            # {key, kind, name, pin, at, node, cut}
var roads: Array = []            # {id, cls, half, pts}: scene frame, smoothed and clipped
var _road_lines: Array = []      # the roads as given, before they are smoothed: the camps keep off them
var pieces: Array = []           # {road, pts, c, r, node}
var cut_records: Array = []
var missing: Array = []
var keep_bins := {}
var auto := DisplayServer.get_name() != "headless"
var with_crowd := DisplayServer.get_name() != "headless"
var with_sim := true
var stats := {"sites": 0, "camps": 0, "roads": 0, "road_km": 0.0, "mounted": 0, "dropped": 0, "failed": 0, "built": {}}
var qaht := Vector2.INF

var sim: Node3D = null           # Esper's
var crowd: Node3D = null
var interiors: RefCounted = null

var _task := -1
var _job: Dictionary = {}
var _stands := {}                # a camp -> where it stood when the land was last baked (_stood)
var _sim_steps: Array = []       # Esper's sim coming up: [name, call] left to run, a few a frame
const SIM_STEP_MS := 6.0         # ... as many as fit in this a frame (one at the least)
var _road_mat: StandardMaterial3D = null
var _tents: RefCounted = null    # the camps' tents (KratorMultikitCity, four pieces of the tents kit), read once on a worker
var _tents_task := -1
var _tent_meshes := {}           # piece -> its surfaces' meshes, shared by every camp


# ------------------------------------------------------------------------------------------------------------ setup
func setup(p_region: RefCounted, p_holder: Node3D, p_boxes: Array = []) -> bool:
	region = p_region
	holder = p_holder
	boxes = p_boxes
	var idx: Dictionary = region.get("idx") if region != null and region.get("idx") is Dictionary else {}
	var pins: Dictionary = (idx.get("se_expansion", {}) as Dictionary).get("pins", {})
	if holder == null or pins.is_empty():
		return false
	if pins.has(QAHT_PIN):
		qaht = _pin_scene(pins, QAHT_PIN)
	for R_v: Variant in SITES:
		var R: Dictionary = R_v
		if not pins.has(str(R["pin"])):
			missing.append("%s: no pin" % str(R["key"]))
			continue
		var S := _site(R, _pin_scene(pins, str(R["pin"])))
		if S.is_empty():
			missing.append("%s: no data here" % str(R["key"]))
			continue
		sites.append(S)
		cut_records.append(S["cut"])
	if qaht != Vector2.INF:
		cut_records.append(_pad_cut("qaht", qaht))
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA + "places.json")) if FileAccess.file_exists(DATA + "places.json") else null
	if doc is Dictionary:
		for r_v: Variant in ((doc as Dictionary)["roads"] as Array):
			_road_lines.append(((r_v as Dictionary)["pts"] as Array).map(func(p: Variant) -> Vector2:
				return region.call("sphere_to_scene", float((p as Array)[0]), float((p as Array)[1]))))
		for c_v: Variant in ((doc as Dictionary)["camps"] as Array):
			_add_camp(c_v as Dictionary)
		_lay_roads((doc as Dictionary)["roads"] as Array)
	else:
		missing.append("places.json")
	stats["sites"] = sites.size()
	stats["camps"] = camps.size()
	stats["roads"] = roads.size()
	return not sites.is_empty()


func _pin_scene(pins: Dictionary, id: String) -> Vector2:
	var d: Array = (pins[id] as Dictionary)["drawn"]
	return region.call("sphere_to_scene", float(d[0]), float(d[1]))


func _h(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


func _site(R: Dictionary, pin: Vector2) -> Dictionary:
	var S := {"key": str(R["key"]), "name": str(R["name"]), "kind": str(R["kind"]), "rec": R, "pin": pin, "node": null, "town": null,
		"failed": false, "asleep": false, "laid": {}, "ground": null, "site": {},
		"mount_r": float(R.get("mount_r", 5500.0)), "drop_r": float(R.get("drop_r", 9500.0))}
	var ca: Array = R.get("centre", [0.0, 0.0])
	var centre := Vector2(float(ca[0]), float(ca[1]))
	var o := _origin(R, pin)
	S["centre"] = centre
	S["origin"] = o
	var G := {}
	if str(R["kind"]) == "town":
		var g: RefCounted = PlacedGround.new()
		g.set("data_dir", "res://data/%s/" % str(R["data"]))
		if not FileAccess.file_exists("res://data/%s/ground.json" % str(R["data"])) or not bool(g.call("load_data")):
			return {}
		G = _slice(g.get(str(R.get("grid", "near"))), int(g.get("n_" + str(R.get("grid", "near")))), float(g.get("c_" + str(R.get("grid", "near")))),
			float(g.get("h_" + str(R.get("grid", "near")))), centre, float(R["half"]))
		for k: String in ["near", "mid", "wide", "far_f32"]:
			g.set(k, PackedFloat32Array())
		g.set("far_img", null)
		S["ground"] = g
	else:
		var sp := DATA + "%s/site.json" % str(R["key"])
		if not FileAccess.file_exists(sp) or not FileAccess.file_exists(DATA + "%s/%s.glb" % [R["key"], R["key"]]) \
				or KratorGalleryNav.is_lfs_pointer(DATA + "%s/%s.glb" % [R["key"], R["key"]]):
			return {}
		S["site"] = JSON.parse_string(FileAccess.get_file_as_string(sp))
		var gd: Dictionary = (S["site"] as Dictionary).get("ground", {})
		if gd.is_empty():
			var z := PackedFloat32Array([0.0, 0.0, 0.0, 0.0])
			G = {"grid": z, "gn": 2, "gcell": 2.0 * float(R["half"]), "ghalf": float(R["half"])}
		else:
			var raw := FileAccess.get_file_as_bytes(DATA + "%s/%s" % [R["key"], gd["file"]]).to_float32_array()
			G = _slice(raw, int(gd["n"]), float(gd["cell"]), float(gd["half"]), centre, float(R["half"]))
	if R.has("lake") and S["ground"] != null:
		_lake_rim(G, centre, R["lake"], float(((S["ground"].get("meta") as Dictionary)["lake"] as Dictionary)["level_m"]))
	var cut := {"key": "gx_" + str(R["key"]), "pin": o + centre, "rot": PI, "c0": 0.0, "c1": 0.0, "grid": G["grid"], "gn": G["gn"],
		"gcell": G["gcell"], "ghalf": G["ghalf"]}
	S["cut"] = cut
	_mask(S, R)
	var lift := _fit(S, R) + float(R.get("bias", 0.0))
	cut["level"] = lift
	S["lift"] = lift
	S["xf"] = Transform3D(Basis.IDENTITY, Vector3(o.x, lift, o.y))
	if S["ground"] != null:
		var g2: RefCounted = S["ground"]
		g2.set("region", region)
		g2.set("off", o)
		g2.set("lift", lift)
		_trim_ground(S, R)
		S["laid"] = _load_laid(S)
		if (S["laid"] as Dictionary).is_empty():
			return {}
	return S


## the lake's sheet ends at its rect here (its page's lake runs on for kilometres): along the rect's three water sides the bed
## is raised to a bank over the level, its line in bays and points inside the sheet and its corners rounded. The town's side
## is its own shore
static func _lake_rim(G: Dictionary, c: Vector2, r: Array, level: float) -> void:
	var a: PackedFloat32Array = G["grid"]
	var n: int = G["gn"]
	var cell: float = G["gcell"]
	var half: float = G["ghalf"]
	for j in range(n):
		var z := c.y - half + j * cell
		for i in range(n):
			var x := c.x - half + i * cell
			if x > float(r[2]):
				break
			var d := minf(x - float(r[0]), minf(z - float(r[1]), float(r[3]) - z))    # inside the sheet > 0
			a[j * n + i] = maxf(a[j * n + i], level + LAKE_RIM - maxf(0.0, lake_in(x, z, r) - cell * 1.5) * LAKE_SLOPE - maxf(0.0, -d - 24.0) * 0.12)
	G["grid"] = a


## how far inside the lake's drawn bank a point of the town's frame is (under the sheet's own edge by 0 to LAKE_BAY metres)
const LAKE_BAY := 80.0
const LAKE_ROUND := 110.0        # the corners' radius
static func lake_in(x: float, z: float, r: Array) -> float:
	var dx := x - float(r[0])
	var dz := minf(z - float(r[1]), float(r[3]) - z)
	var d := minf(dx, dz)
	if dx < LAKE_ROUND and dz < LAKE_ROUND:
		d = LAKE_ROUND - Vector2(LAKE_ROUND - dx, LAKE_ROUND - dz).length()
	var bay := 0.42 + 0.75 * KRand.gnoise(x / 170.0, z / 170.0, 20261222) + 0.28 * KRand.gnoise(x / 58.0, z / 58.0, 20261223)
	return d - clampf(bay, 0.0, 1.0) * LAKE_BAY


## a square of a height grid about `c`, its edge heights carried past the grid's own edge
static func _slice(a: PackedFloat32Array, n: int, cell: float, half: float, c: Vector2, want: float) -> Dictionary:
	var hn := int(round(want / cell))
	var ci := int(round((c.x + half) / cell))
	var cj := int(round((c.y + half) / cell))
	var out := PackedFloat32Array()
	for j in range(cj - hn, cj + hn + 1):
		var row := clampi(j, 0, n - 1) * n
		if ci - hn >= 0 and ci + hn < n:
			out.append_array(a.slice(row + ci - hn, row + ci + hn + 1))
		else:
			for i in range(ci - hn, ci + hn + 1):
				out.append(a[row + clampi(i, 0, n - 1)])
	return {"grid": out, "gn": 2 * hn + 1, "gcell": cell, "ghalf": hn * cell}


static func _rect_d(p: Vector2, r: Array) -> float:
	return Vector2(maxf(maxf(float(r[0]) - p.x, p.x - float(r[2])), 0.0), maxf(maxf(float(r[1]) - p.y, p.y - float(r[3])), 0.0)).length()


static func _box_d(p: Vector2, b: Rect2) -> float:
	return Vector2(maxf(maxf(b.position.x - p.x, p.x - b.end.x), 0.0), maxf(maxf(b.position.y - p.y, p.y - b.end.y), 0.0)).length()


## a cut's weight: 1 on the site's rects, eased out past them, and out before every station's box (their ground is their own)
func _mask(S: Dictionary, R: Dictionary) -> void:
	var cut: Dictionary = S["cut"]
	var o: Vector2 = S["origin"]
	var c: Vector2 = S["centre"]
	var half: float = cut["ghalf"]
	var cell: float = float(R["mask_cell"])
	var mn := int(floor(2.0 * half / cell)) + 1
	cell = 2.0 * half / float(mn - 1)
	var ease: float = R["ease"]
	var near_boxes: Array = boxes.filter(func(b: Rect2) -> bool: return _box_d(o + c, b) < half * 1.5 + STATION_EASE)
	var m := PackedFloat32Array()
	m.resize(mn * mn)
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for j in range(mn):
		for i in range(mn):
			var p := c + Vector2(-half + i * cell, -half + j * cell)
			var d := INF
			if R.has("disc"):
				d = maxf(0.0, (p - c).length() - float(R["disc"]))
			else:
				for r_v: Variant in (R["rects"] as Array):
					d = minf(d, _rect_d(p, r_v as Array))
			var w := 1.0 - smoothstep(0.0, ease, d)
			if w > 0.0:
				for b: Rect2 in near_boxes:
					w *= smoothstep(0.0, STATION_EASE, _box_d(o + p, b) - 4.0)
			if i == 0 or j == 0 or i == mn - 1 or j == mn - 1:
				w = 0.0
			m[j * mn + i] = w
			if w > 0.0:
				lo = lo.min(p)
				hi = hi.max(p)
	cut["mask"] = m
	cut["mn"] = mn
	cut["mcell"] = cell
	cut["box"] = Rect2(o + lo - Vector2(cell, cell), hi - lo + Vector2(cell, cell) * 2.0)


## the cut's weight at a point of the site's own frame
func weight_at(S: Dictionary, x: float, z: float) -> float:
	var cut: Dictionary = S["cut"]
	var q := Vector2(x, z) - (S["centre"] as Vector2)
	var half: float = cut["ghalf"]
	if absf(q.x) >= half or absf(q.y) >= half:
		return 0.0
	return XsLakeMount._bil(cut["mask"], int(cut["mn"]), float(cut["mcell"]), half, q.x, q.y)


func _own_h(S: Dictionary, p: Vector2) -> float:
	var cut: Dictionary = S["cut"]
	var q := p - (S["centre"] as Vector2)
	return XsLakeMount._bil(cut["grid"], int(cut["gn"]), float(cut["gcell"]), float(cut["ghalf"]), q.x, q.y)


## the drawn height of the site's zero datum: the median of the drawn ground less the site's own over its first rect
func _fit(S: Dictionary, R: Dictionary) -> float:
	var o: Vector2 = S["origin"]
	var r: Array = (R["rects"] as Array)[0] if R.has("rects") else [-900.0, -900.0, 900.0, 900.0]
	var d: Array = []
	for j in range(13):
		for i in range(13):
			var p := Vector2(lerpf(float(r[0]), float(r[2]), i / 12.0), lerpf(float(r[1]), float(r[3]), j / 12.0))
			d.append(_h(o + p) - _own_h(S, p))
	d.sort()
	return float(d[d.size() / 2])


func _kept(S: Dictionary, x: float, z: float) -> bool:
	for r_v: Variant in ((S["rec"] as Dictionary)["rects"] as Array):
		if _rect_d(Vector2(x, z), r_v as Array) <= 0.0:
			return weight_at(S, x, z) >= FULL
	return false


## the town's ground record held to what stands here: tracks to track_m from the gate and never into a station's box, its lake
## to the lake rect, its springs and streams to its own ground
func _trim_ground(S: Dictionary, R: Dictionary) -> void:
	var g: RefCounted = S["ground"]
	var meta: Dictionary = g.get("meta")
	var o: Vector2 = S["origin"]
	var tracks := {}
	for id: String in (meta.get("tracks", {}) as Dictionary).keys():
		var pts: Array = (meta["tracks"] as Dictionary)[id]
		var run := 0.0
		var keep: Array = []
		if float(R["track_m"]) > 0.0 and _kept(S, float(pts[0][0]), float(pts[0][1])) and id != "quarry" and id != "loading":
			for k in range(pts.size()):
				var p := Vector2(float(pts[k][0]), float(pts[k][1]))
				if k > 0:
					run += p.distance_to(Vector2(float(pts[k - 1][0]), float(pts[k - 1][1])))
				if run > float(R["track_m"]) or boxes.any(func(b: Rect2) -> bool: return _box_d(o + p, b) < 12.0):
					break
				keep.append(pts[k])
		if keep.size() >= 2:
			tracks[id] = keep
	meta["tracks"] = tracks
	if meta.has("lake"):
		if R.has("lake"):
			(meta["lake"] as Dictionary)["rect"] = R["lake"]
		elif bool(R.get("own_lake", false)):            # (Ruinsgate's fills its own pit, wall to wall: a half and a level)
			var lk: Dictionary = meta["lake"]
			var lh := float(lk["half"])
			lk["rect"] = [-lh, -lh, lh, lh]
			lk["level_m"] = float(lk["y"])
		else:
			meta.erase("lake")
	meta["springs"] = (meta.get("springs", []) as Array).filter(func(s: Variant) -> bool: return _kept(S, float((s as Dictionary)["x"]), float((s as Dictionary)["z"])))
	if (meta["springs"] as Array).is_empty():
		meta.erase("springs")


## the town's laid plan, held to what stands on its own ground here; what is left out is counted
func _load_laid(S: Dictionary) -> Dictionary:
	var R: Dictionary = S["rec"]
	var T: RefCounted = (TOWNS.get(str(R["data"]), EsperTown) as GDScript).new()
	T.set("repo_root", ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/"))
	T.set("data_dir", "res://data/%s/" % str(R["data"]))
	T.set("laid_file", str(R["laid"]))
	T.set("ground", S["ground"])
	T.set("own_look", false)
	if not bool(T.call("load_data")):
		return {}
	var laid: Dictionary = T.get("laid")
	var left := {}
	for k: String in ["lots", "extras", "fields", "gates", "towers", "garrison", "cisterns"]:
		var a: Array = laid.get(k, [])
		var b: Array = a.filter(func(e: Variant) -> bool: return _kept(S, float((e as Dictionary)["x"]), float((e as Dictionary)["z"])))
		if b.size() < a.size():
			left[k] = a.size() - b.size()
		if laid.has(k):
			laid[k] = b
	var ways: Array = laid.get("ways", [])
	laid["ways"] = ways.filter(func(w: Variant) -> bool:
		return ((w as Dictionary)["pts"] as Array).all(func(p: Variant) -> bool: return _kept(S, float((p as Array)[0]), float((p as Array)[1]))))
	left["ways"] = ways.size() - (laid["ways"] as Array).size()
	if laid.has("wall"):
		var wl: Array = laid["wall"]
		if not wl.all(func(r: Variant) -> bool: return _kept(S, float(((r as Dictionary)["a"] as Array)[0]), float(((r as Dictionary)["a"] as Array)[1]))):
			laid["wall"] = []           # (the Estates: Mantis's wall is not theirs)
	var mg: Dictionary = laid.get("megalith", {})
	if not mg.is_empty() and not _kept(S, float(mg.get("x", INF)), float(mg.get("z", INF))):
		laid.erase("megalith")              # (Ruinsgate's overlook is 5.7 km from it)
	if laid.has("village"):
		(laid["village"] as Dictionary)["parts"] = []       # its own height map: the region's ground is the ground here
	S["left_out"] = left
	S["town_new"] = T
	return laid


func _pad_cut(key: String, at: Vector2) -> Dictionary:
	var half := CAMP_R + CAMP_EASE
	var mn := 19
	var cell := 2.0 * half / float(mn - 1)
	var m := PackedFloat32Array()
	for j in range(mn):
		for i in range(mn):
			var p := Vector2(-half + i * cell, -half + j * cell)
			var w := 1.0 - smoothstep(CAMP_R, half - cell, p.length())
			for b: Rect2 in boxes:
				w *= smoothstep(0.0, 20.0, _box_d(at + p, b) - 1.0)
			m.append(w)
	var lv := 0.0
	for k in range(12):
		lv += _h(at + Vector2.from_angle(TAU * k / 12.0) * CAMP_R * 0.7) / 12.0
	return {"key": "gx_" + key, "pin": at, "rot": PI, "c0": 0.0, "c1": 0.0, "grid": PackedFloat32Array([0.0, 0.0, 0.0, 0.0]), "gn": 2,
		"gcell": 2.0 * half, "ghalf": half, "mn": mn, "mcell": cell, "mask": m, "level": lv, "box": Rect2(at - Vector2(half, half), Vector2(half, half) * 2.0)}


func _add_camp(c: Dictionary) -> void:
	var pin: Vector2 = region.call("sphere_to_scene", float((c["at"] as Array)[0]), float((c["at"] as Array)[1]))
	var at := pin.round()
	# a camp whose pin falls in a station's box stands just outside it
	for b: Rect2 in boxes:
		var g := b.grow(CAMP_R + 24.0)
		if g.has_point(at):
			var sides := [Vector2(g.position.x, at.y), Vector2(g.end.x, at.y), Vector2(at.x, g.position.y), Vector2(at.x, g.end.y)]
			sides.sort_custom(func(p: Vector2, q: Vector2) -> bool: return p.distance_squared_to(at) < q.distance_squared_to(at))
			at = sides[0]
	var bothy := str(c["kind"]) == "bothy"
	# (where it stood when the land under it was last baked, if that is still in its reach and free: the bake smooths the land round about,
	# and a look for the nearest level spot comes to another after each)
	var stood := _stood(str(c["key"]))
	var reach := (BOTHY_LOOKS - 1) * BOTHY_LOOK_M if bothy else (CAMP_LOOKS - 1) * CAMP_LOOK_M
	at = stood if stood.distance_to(at) < reach + 1.5 and _spot_ok(stood, BOTHY_R if bothy else CAMP_R) else _settle(at, bothy)
	var C := {"key": str(c["key"]), "kind": str(c["kind"]), "name": str(c["name"]), "pin": pin, "at": at, "node": null}
	if C["kind"] != "bothy" or _relief(at, BOTHY_R) > 1.6:
		cut_records.append(_pad_cut(str(c["key"]), at))
	camps.append(C)


## where a camp stood when the land was last baked round what stands on it (STANDS, tools/xanadu_stands.gd), INF for one that is not there
func _stood(key: String) -> Vector2:
	if _stands.is_empty():
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(STANDS)) if FileAccess.file_exists(STANDS) else null
		_stands[""] = Vector2.INF
		if doc is Dictionary:
			for r_v: Variant in (doc as Dictionary).get("camps", []):
				_stands[str((r_v as Array)[2])] = region.call("sphere_to_scene", float((r_v as Array)[0]), float((r_v as Array)[1]))
	return _stands.get(key, Vector2.INF)


## how far the ground falls away from a spot, the most of any side
func _relief(p: Vector2, r: float) -> float:
	var h0 := _h(p)
	var w := 0.0
	for k in range(8):
		w = maxf(w, absf(_h(p + Vector2.from_angle(TAU * k / 8.0) * r) - h0))
	return w


## a place's own origin in the scene: its pin less where the pin stands in the page's frame (or the record's own spot)
static func _origin(R: Dictionary, pin: Vector2) -> Vector2:
	var ca: Array = R.get("centre", [0.0, 0.0])
	var pa: Array = R.get("pin_at", [0.0, 0.0])
	var o := pin - Vector2(float(pa[0]), float(pa[1]))
	if R.has("at"):
		o = Vector2(float((R["at"] as Array)[0]), float((R["at"] as Array)[1])) - Vector2(float(ca[0]), float(ca[1]))
	return o.round()


## the wadis that ran over a closed floor to a pit at its middle (hub01's, inside its ring of hills) end at its foot: a bed carved
## down to the drawn world's own hollow there trenched the floor 121 m deep. The lines are cut at `r` from `c`; how many were
static func _dry_disc(p_region: RefCounted, c: Vector2, r: float) -> int:
	var L: Array = p_region.get("region_streams")
	var out: Array = []
	var n := 0
	for W_v: Variant in L:
		var W: Dictionary = W_v
		var b: Array = W["box"]
		if _box_d(c, Rect2(float(b[0]), float(b[1]), float(b[2]) - float(b[0]), float(b[3]) - float(b[1]))) >= r:
			out.append(W)
			continue
		var runs: Array = [[]]
		var hit := false
		var prev := Vector2.INF
		for p_v: Variant in (W["pts"] as Array):
			var p := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
			var dry := p.distance_to(c) < r
			if prev != Vector2.INF and dry != (prev.distance_to(c) < r):        # the line meets the rim: end, or begin, on it
				var a := prev if dry else p
				var k := Geometry2D.segment_intersects_circle(a, p if dry else prev, c, r)
				var m := a.lerp(p if dry else prev, maxf(k, 0.0))
				(runs[-1] as Array).append([m.x, m.y])
			if dry:
				hit = true
				if not (runs[-1] as Array).is_empty():
					runs.append([])
			else:
				(runs[-1] as Array).append([p.x, p.y])
			prev = p
		if not hit:
			out.append(W)
			continue
		n += 1
		var part := 0
		for run_v: Variant in runs:
			var run: Array = run_v
			if run.size() < 4:
				continue
			var V := W.duplicate()
			V["id"] = str(W["id"]) + ("" if part == 0 else ".%d" % part)
			V["pts"] = run
			V.erase("wq")
			var bx := Rect2(float(run[0][0]), float(run[0][1]), 0, 0)
			for p_v: Variant in run:
				bx = bx.expand(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
			V["box"] = [bx.position.x, bx.position.y, bx.end.x, bx.end.y]
			out.append(V)
			part += 1
	if n > 0:
		p_region.set("region_streams", out)
	return n


## the rivers that would run through a town, taken round it. Called before carve_rivers, so the bed is cut along the new line and
## the old one is left alone (xanadu_open.gd). How many were bent
static func bend_rivers(p_region: RefCounted) -> int:
	var idx: Dictionary = p_region.get("idx") if p_region.get("idx") is Dictionary else {}
	var pins: Dictionary = (idx.get("se_expansion", {}) as Dictionary).get("pins", {})
	var n := 0
	for R_v: Variant in SITES:
		var R: Dictionary = R_v
		if R.has("dry_r") and pins.has(str(R["pin"])):
			var e: Array = (pins[str(R["pin"])] as Dictionary)["drawn"]
			n += _dry_disc(p_region, _origin(R, p_region.call("sphere_to_scene", float(e[0]), float(e[1]))), float(R["dry_r"]))
		if R.has("river") and pins.has(str(R["pin"])):
			var d: Array = (pins[str(R["pin"])] as Dictionary)["drawn"]
			n += 1 if _bend_river(p_region, R, _origin(R, p_region.call("sphere_to_scene", float(d[0]), float(d[1])))) else 0
	return n


## a region's river, its line between the record's first and last points replaced by the record's
static func _bend_river(p_region: RefCounted, R: Dictionary, o: Vector2) -> bool:
	for W_v: Variant in (p_region.get("region_streams") as Array):
		var W: Dictionary = W_v
		if str(W["id"]) != str(R["river"]):
			continue
		var line: Array = (R["river_pts"] as Array).map(func(p: Variant) -> Vector2: return o + Vector2(float((p as Array)[0]), float((p as Array)[1])))
		var pts: Array = W["pts"]
		var ends := [0, 0]
		for e in range(2):
			var to: Vector2 = line[0] if e == 0 else line[-1]
			var best := INF
			for i in range(pts.size()):
				var d := to.distance_to(Vector2(float(pts[i][0]), float(pts[i][1])))
				if d < best:
					best = d
					ends[e] = i
		if ends[0] >= ends[1]:
			push_warning("xa_placed_sites_mount: %s runs the other way; not bent" % str(R["river"]))
			return false
		# it leaves the river and comes back to it where that is drawn now (bake_natural_land.py lets the rivers wander: Esper's by 57 m at its end)
		for e in range(2):
			line[-e] = Vector2(float(pts[ends[e]][0]), float(pts[ends[e]][1]))
		for _k in range(3):
			line = _chaikin(line)
		var out: Array = pts.slice(0, ends[0])
		for i in range(line.size() - 1):
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			var n := maxi(1, int(round(a.distance_to(b) / 7.0)))
			for k in range(n):
				var p := a.lerp(b, float(k) / n)
				out.append([p.x, p.y])
		out.append_array(pts.slice(ends[1]))
		W["pts"] = out
		W.erase("wq")
		var bx := Rect2(float(out[0][0]), float(out[0][1]), 0, 0)
		for p_v: Variant in out:
			bx = bx.expand(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
		W["box"] = [bx.position.x, bx.position.y, bx.end.x, bx.end.y]
		return true
	push_warning("xa_placed_sites_mount: no river %s to bend" % str(R["river"]))
	return false


## how far a point is from the nearest stream's bank (under 0 in its water; 400 where none is that near)
func stream_d(p: Vector2) -> float:
	var best := 400.0
	for S_v: Variant in (region.get("region_streams") as Array if region.get("region_streams") is Array else []):
		var S: Dictionary = S_v
		var b: Array = S["box"]
		if not Rect2(float(b[0]), float(b[1]), float(b[2]) - float(b[0]), float(b[3]) - float(b[1])).grow(best + 30.0).has_point(p):
			continue
		var P: Array = S["pts"]
		var W: Variant = S.get("wq")
		var each := W is PackedFloat32Array and (W as PackedFloat32Array).size() == P.size()
		for i in range(P.size() - 1):
			var q := Geometry2D.get_closest_point_to_segment(p, Vector2(float(P[i][0]), float(P[i][1])), Vector2(float(P[i + 1][0]), float(P[i + 1][1])))
			var w: float = maxf((W as PackedFloat32Array)[i], (W as PackedFloat32Array)[i + 1]) if each else float(S.get("w", 6.0))
			best = minf(best, q.distance_to(p) - w * 0.5)
	return best


func _spot_ok(p: Vector2, r: float) -> bool:
	if _in_site(p, r) or boxes.any(func(b: Rect2) -> bool: return b.grow(r).has_point(p)):
		return false
	for k in range(5):
		var q := p + (Vector2.ZERO if k == 0 else Vector2.from_angle(TAU * k / 4.0) * r)
		if not (region.call("lake_at", q.x, q.y) as Dictionary).is_empty():
			return false
	if stream_d(p) < r + 2.0:
		return false
	for L_v: Variant in _road_lines:
		var P: Array = L_v
		for i in range(P.size() - 1):
			var a: Vector2 = P[i]
			var b: Vector2 = P[i + 1]
			if Geometry2D.get_closest_point_to_segment(p, a, b).distance_squared_to(p) < (r * 0.5 + 6.0) * (r * 0.5 + 6.0):
				return false
	return true


## the nearest spot to a camp's point that is dry, clear of the stations, the places and the roads, and (a bothy, which has no
## pad of its own) level; a bothy with none in reach takes the least steep
func _settle(at: Vector2, bothy: bool) -> Vector2:
	var r := BOTHY_R if bothy else CAMP_R
	var best := at
	var best_w := INF
	for ring in range(0, CAMP_LOOKS if not bothy else BOTHY_LOOKS):
		for k in range(1 if ring == 0 else 12):
			var p := (at + Vector2.from_angle(TAU * k / 12.0 + ring * 0.26) * ring * (CAMP_LOOK_M if not bothy else BOTHY_LOOK_M)).round()
			if not _spot_ok(p, r):
				continue
			var w := _relief(p, r)
			if w < (1.2 if bothy else 9.0):
				return p
			if w < best_w:
				best_w = w
				best = p
	return best


# ------------------------------------------------------------------------------------------------------------ the roads
func _in_site(p: Vector2, grow := 0.0) -> bool:
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var R: Dictionary = S["rec"]
		var q: Vector2 = p - (S["origin"] as Vector2)
		if R.has("disc"):
			if (q - (S["centre"] as Vector2)).length() < float(R["disc"]):
				return true
			continue
		for r_v: Variant in (R["rects"] as Array):
			if _rect_d(q, r_v as Array) <= grow:
				return true
	return false


func _road_ok(p: Vector2) -> bool:
	return not _in_site(p) and not boxes.any(func(b: Rect2) -> bool: return b.grow(6.0).has_point(p))


func _lay_roads(src: Array) -> void:
	for r_v: Variant in src:
		var r: Dictionary = r_v
		var P: Array = []
		for p_v: Variant in (r["pts"] as Array):
			P.append(region.call("sphere_to_scene", float((p_v as Array)[0]), float((p_v as Array)[1])))
		for _k in range(2):
			P = _chaikin(P)
		_add_road(str(r["id"]), str(r["cls"]), P)
	# a town's tracks, where they end, to the road nearest: the spur the town is reached by
	var main := roads.duplicate()
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["ground"] == null:
			continue
		var tracks: Dictionary = ((S["ground"] as RefCounted).get("meta") as Dictionary)["tracks"]
		for id: String in tracks:
			var e: Array = (tracks[id] as Array)[-1]
			var a: Vector2 = Vector2(float(e[0]), float(e[1])) + (S["origin"] as Vector2)
			if _in_site(a):
				continue               # (Solta's pans road ends at the pans)
			var best := _spur_end(a, main)
			if best != Vector2.INF:
				_add_road("spur.%s.%s" % [S["key"], id], "highway", [a, best])
	# the lanes a place's record adds between its own hamlets, and the neighbour's track that ends short of it, carried to its lane
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var o: Vector2 = S["origin"]
		var lanes: Dictionary = (S["rec"] as Dictionary).get("lanes", {})
		for id: String in lanes:
			_add_road("lane.%s.%s" % [S["key"], id], "highway", (lanes[id] as Array).map(func(q: Array) -> Vector2: return o + Vector2(q[0], q[1])), true)
		var by: Array = (S["rec"] as Dictionary).get("met_by", [])
		var T := site_of(str(by[0])) if not by.is_empty() else {}
		if not T.is_empty():
			var tr: Array = (((T["ground"] as RefCounted).get("meta") as Dictionary)["tracks"] as Dictionary).get(by[1], [])
			if not tr.is_empty():
				var way: Array = [Vector2(float(tr[-1][0]), float(tr[-1][1])) + (T["origin"] as Vector2)]
				way.append_array((by[2] as Array).map(func(q: Array) -> Vector2: return o + Vector2(q[0], q[1])))
				_add_road("spur.%s.%s" % [S["key"], by[1]], "highway", way, true)


## the nearest road point within SPUR_MAX that a straight line reaches clear of the stations and places; INF: none. Nearest
## first, so the first clear one is it: walking every road's points with a line test each, near and far, was 138 s of the open
## world's load (2026-12-24)
func _spur_end(a: Vector2, from: Array) -> Vector2:
	var near: Array = []
	for M_v: Variant in from:
		for q: Vector2 in ((M_v as Dictionary)["pts"] as Array):
			var d := q.distance_squared_to(a)
			if d < SPUR_MAX * SPUR_MAX:
				near.append([d, near.size(), q])
	near.sort()
	for n: Array in near:
		if _clear_line(a, n[2]):
			return n[2]
	return Vector2.INF


func _clear_line(a: Vector2, b: Vector2) -> bool:
	var n := maxi(2, int(a.distance_to(b) / 40.0))
	for k in range(1, n):
		if not _road_ok(a.lerp(b, float(k) / n)):
			return false
	return true


static func _chaikin(P: Array) -> Array:
	var out: Array = [P[0]]
	for k in range(P.size() - 1):
		var a: Vector2 = P[k]
		var b: Vector2 = P[k + 1]
		out.append(a.lerp(b, 0.25))
		out.append(a.lerp(b, 0.75))
	out.append(P[-1])
	return out


## a line resampled to ROAD_STEP, broken where it would cross a station or (unless it is the site's own
## lane) a site, and cut into pieces to stream
func _add_road(id: String, cls: String, P: Array, own := false) -> void:
	var run: Array = []
	var flush := func() -> void:
		if run.size() >= 4:
			roads.append({"id": id, "cls": cls, "half": 3.0 if cls == "highway" else 1.4, "pts": run.duplicate()})
			var R: Dictionary = roads[-1]
			var per := int(ROAD_PIECE / ROAD_STEP)
			var k := 0
			while k < run.size() - 1:
				var pc: Array = run.slice(k, mini(k + per + 1, run.size()))
				pieces.append({"road": R, "pts": pc, "c": (pc[0] as Vector2).lerp(pc[-1], 0.5), "node": null})
				k += per
			stats["road_km"] = float(stats["road_km"]) + (run.size() - 1) * ROAD_STEP / 1000.0
		run.clear()
	var carry := 0.0
	for k in range(P.size() - 1):
		var a: Vector2 = P[k]
		var b: Vector2 = P[k + 1]
		var L := a.distance_to(b)
		var s := carry
		while s < L:
			var p := a.lerp(b, s / L)
			if _road_ok(p) if not own else not boxes.any(func(b: Rect2) -> bool: return b.grow(6.0).has_point(p)):
				run.append(p)
			else:
				flush.call()
			s += ROAD_STEP
		carry = s - L
	flush.call()


func _build_piece(pc: Dictionary) -> void:
	var pts: Array = pc["pts"]
	var half: float = (pc["road"] as Dictionary)["half"]
	var o: Vector2 = (pts[0] as Vector2).round()
	var y0 := _h(o)
	var cols := 5 if half > 2.0 else 3
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var I := PackedInt32Array()
	for k in range(pts.size()):
		var d: Vector2 = ((pts[mini(k + 1, pts.size() - 1)] as Vector2) - (pts[maxi(k - 1, 0)] as Vector2)).normalized()
		var side := Vector2(-d.y, d.x)
		for c in range(cols):
			var p: Vector2 = (pts[k] as Vector2) + side * lerpf(-half, half, float(c) / (cols - 1))
			V.append(Vector3(p.x - o.x, _h(p) - y0 + ROAD_LIFT, p.y - o.y))
			N.append(Vector3(_h(p - Vector2(2, 0)) - _h(p + Vector2(2, 0)), 4.0, _h(p - Vector2(0, 2)) - _h(p + Vector2(0, 2))).normalized())
	for k in range(pts.size() - 1):
		for c in range(cols - 1):
			var a := k * cols + c
			for t: Array in [[a, a + 1, a + cols + 1], [a, a + cols + 1, a + cols]]:
				var up: float = (V[t[1]] - V[t[0]]).cross(V[t[2]] - V[t[0]]).y
				I.append_array([t[0], t[2], t[1]] if up > 0.0 else t)         # clockwise from above
	var arr: Array = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = I
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	if _road_mat == null:
		_road_mat = StandardMaterial3D.new()
		_road_mat.albedo_color = Color(0.30, 0.22, 0.14)      # linear: the region's own trail tread (xanadu_open.gd _build_trails)
		_road_mat.roughness = 0.95
	var mi := MeshInstance3D.new()
	mi.name = "GxRoad"
	mi.mesh = am
	mi.material_override = _road_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = Vector3(o.x, y0, o.y)
	holder.add_child(mi)
	pc["node"] = mi


# ------------------------------------------------------------------------------------------------------------ the plants keep off
func _stamp(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _stamp_box(o: Vector2, x: float, z: float, ry: float, w: float, d: float) -> void:
	var ca := cos(ry)
	var sa := sin(ry)
	var nu := maxi(1, int(ceil(w / 2.0)))
	var nv := maxi(1, int(ceil(d / 2.0)))
	for i in range(nu + 1):
		for j in range(nv + 1):
			var u := w * (float(i) / nu - 0.5)
			var v := d * (float(j) / nv - 0.5)
			_stamp(o + Vector2(x + u * ca + v * sa, z - u * sa + v * ca))


func _stamp_line(o: Vector2, pts: Array, half: float) -> void:
	for k in range(pts.size() - 1):
		var a: Vector2 = pts[k] if pts[k] is Vector2 else Vector2(float(pts[k][0]), float(pts[k][1]))
		var b: Vector2 = pts[k + 1] if pts[k + 1] is Vector2 else Vector2(float(pts[k + 1][0]), float(pts[k + 1][1]))
		var d := b - a
		_stamp_box(o, (a.x + b.x) * 0.5, (a.y + b.y) * 0.5, -d.angle(), d.length() + half, half * 2.0)


func _stamp_disc(c: Vector2, r: float) -> void:
	var n := int(ceil(r / KEEP_BIN))
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			if Vector2(i, j).length() * KEEP_BIN <= r:
				_stamp(c + Vector2(i, j) * KEEP_BIN)


func keep_plants(flora: Object) -> void:
	if flora == null:
		return
	if keep_bins.is_empty():
		_bin_keeps()
	stats["keep_bins"] = keep_bins.size()
	(flora.get("trail_bins") as Dictionary).merge(keep_bins)


func _bin_keeps() -> void:
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var o: Vector2 = S["origin"]
		if S["kind"] == "glb":
			for p_v: Variant in ((S["site"] as Dictionary).get("pieces", []) as Array):
				var p: Dictionary = p_v
				_stamp_box(o, float(p["x"]), float(p["z"]), float(p["ry"]), float(p["w"]) + 3.0, float(p["d"]) + 3.0)
				if str(p["role"]) == "gate":
					var gf := Vector2(sin(float(p["ry"])), cos(float(p["ry"])))
					_stamp_line(o + Vector2(float(p["x"]), float(p["z"])), [Vector2.ZERO, gf * float(GATE_CLEAR[0])], float(GATE_CLEAR[1]))
			for y_v: Variant in ((S["site"] as Dictionary).get("yards", []) as Array):
				var y: Dictionary = y_v
				_stamp_box(o, (float(y["x0"]) + float(y["x1"])) * 0.5, (float(y["z0"]) + float(y["z1"])) * 0.5, 0.0, float(y["x1"]) - float(y["x0"]), float(y["z1"]) - float(y["z0"]))
			if (S["site"] as Dictionary).has("pit"):
				_stamp_disc(o, float(((S["site"] as Dictionary)["pit"] as Dictionary)["r"]) + 120.0)
			continue
		var laid: Dictionary = S["laid"]
		for k: String in ["lots", "fields"]:
			for L_v: Variant in (laid.get(k, []) as Array):
				var L: Dictionary = L_v
				_stamp_box(o, float(L["x"]), float(L["z"]), float(L.get("ry", 0.0)), float(L.get("w", 8.0)) + 4.0, float(L.get("d", 8.0)) + 4.0)
		for e_v: Variant in ((laid.get("extras", []) as Array) + (laid.get("gates", []) as Array) + (laid.get("towers", []) as Array)):
			var e: Dictionary = e_v
			_stamp_disc(o + Vector2(float(e["x"]), float(e["z"])), float(e.get("r", 8.0)) + 3.0)
		var cen := Vector2(float((laid.get("centre", [0, 0]) as Array)[0]), float((laid.get("centre", [0, 0]) as Array)[1]))
		for g_v: Variant in (laid.get("gates", []) as Array):
			var gp := Vector2(float((g_v as Dictionary)["x"]), float((g_v as Dictionary)["z"]))
			_stamp_line(o, [gp, gp + (gp - cen).normalized() * float(GATE_CLEAR[0])], float(GATE_CLEAR[1]))
		for w_v: Variant in (laid.get("ways", []) as Array):
			_stamp_line(o, (w_v as Dictionary)["pts"], float((w_v as Dictionary).get("w", 5.0)) * 0.5 + 1.2)
		for r_v: Variant in (laid.get("wall", []) as Array):
			_stamp_line(o, [(r_v as Dictionary)["a"], (r_v as Dictionary)["b"]], 5.0)
		var meta: Dictionary = (S["ground"] as RefCounted).get("meta")
		for t_v: Variant in (meta["tracks"] as Dictionary).values():
			_stamp_line(o, t_v as Array, 4.5)
		for p_v: Variant in ((meta.get("pans", {}) as Dictionary).get("ponds", []) as Array):
			var p2: Dictionary = p_v
			_stamp_box(o, (float(p2["x0"]) + float(p2["x1"])) * 0.5, (float(p2["z0"]) + float(p2["z1"])) * 0.5, 0.0, float(p2["x1"]) - float(p2["x0"]) + 8.0, float(p2["z1"]) - float(p2["z0"]) + 8.0)
		if meta.has("lake"):
			# the lake's bed: every cell of the sheet whose ground, as cut, lies under the water
			var lk: Dictionary = meta["lake"]
			var x := float((lk["rect"] as Array)[0])
			while x < float((lk["rect"] as Array)[2]):
				var z := float((lk["rect"] as Array)[1])
				while z < float((lk["rect"] as Array)[3]):
					if weight_at(S, x, z) > 0.5 and _own_h(S, Vector2(x, z)) < float(lk["level_m"]) + 0.4:
						_stamp(o + Vector2(x, z))
					z += KEEP_BIN
				x += KEEP_BIN
	for C_v: Variant in camps:
		_stamp_disc((C_v as Dictionary)["at"], (CAMP_R + CAMP_CLEAR) if (C_v as Dictionary)["kind"] != "bothy" else 13.0)
	if qaht != Vector2.INF:
		_stamp_disc(qaht, CAMP_R)
	for r_v: Variant in roads:
		_stamp_line(Vector2.ZERO, (r_v as Dictionary)["pts"], float((r_v as Dictionary)["half"]) + 1.2)


## the treads the grass keeps off, in the flora's 4 m squares: the roads, and the towns' own tracks from their gates to them
func road_bins() -> Dictionary:
	var was := keep_bins
	keep_bins = {}
	for r_v: Variant in roads:
		_stamp_line(Vector2.ZERO, (r_v as Dictionary)["pts"], float((r_v as Dictionary)["half"]))
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["ground"] != null:
			for t_v: Variant in (((S["ground"] as RefCounted).get("meta") as Dictionary)["tracks"] as Dictionary).values():
				_stamp_line(S["origin"], t_v as Array, 3.0)
	var out := keep_bins
	keep_bins = was
	return out


## what the sward keeps off: [{xf, lots, ways, pin}] (xanadu/xa_sampler.gd register_settlement_paving)
func paving_sets() -> Array:
	var out: Array = []
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var lots: Array = (S["site"] as Dictionary).get("pieces", []) if S["kind"] == "glb" else (S["laid"] as Dictionary).get("lots", [])
		if lots.is_empty():
			continue
		var c: Vector2 = S["origin"] + S["centre"]
		out.append({"xf": S["xf"], "lots": lots, "ways": (S["laid"] as Dictionary).get("ways", []), "pin": c})
	return out


# ------------------------------------------------------------------------------------------------------------ streaming
func site_of(key: String) -> Dictionary:
	for S_v: Variant in sites:
		if str((S_v as Dictionary)["key"]) == key:
			return S_v
	return {}


func camp_of(key: String) -> Dictionary:
	for C_v: Variant in camps:
		if str((C_v as Dictionary)["key"]) == key:
			return C_v
	return {}


## a place's frame in the scene: a site's own, or a camp's ground (key "qaht" is Bani Qaht's)
func frame_of(key: String) -> Transform3D:
	var S := site_of(key)
	if not S.is_empty():
		return S["xf"]
	var at := qaht
	if key != "qaht":
		var C := camp_of(key)
		if C.is_empty():
			return Transform3D(Basis.IDENTITY, Vector3(INF, INF, INF))
		at = C["at"]
	return Transform3D(Basis.IDENTITY, Vector3(at.x, _h(at), at.y))


func _global(p: Vector2, y: float) -> Vector3:
	return holder.global_transform * Vector3(p.x, y, p.y)


func _site_d(S: Dictionary, cam: Vector3) -> float:
	return _global((S["origin"] as Vector2) + (S["centre"] as Vector2), float(S["lift"]) + _own_h(S, S["centre"])).distance_to(cam)


func _flat_d(p: Vector2, cam: Vector3) -> float:
	var g := _global(p, 0.0)
	return Vector2(g.x - cam.x, g.z - cam.z).length()


func distance_to_nearest(cam: Vector3) -> float:
	var best := INF
	if holder != null and holder.is_inside_tree():
		for S_v: Variant in sites:
			best = minf(best, _site_d(S_v as Dictionary, cam))
	return best


func is_busy() -> bool:
	return _task >= 0 or not _sim_steps.is_empty()


func update(cam: Vector3) -> void:
	if holder == null or not holder.is_inside_tree():
		return
	if not _sim_steps.is_empty():
		_run_sim_steps(SIM_STEP_MS)
		return
	_stream_small(cam, 1)
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
		if not _sim_steps.is_empty():      # Esper, its eye gone while it was built: dropped now, its sim's steps would run on a freed sim
			return
	var best := {}
	var best_d := INF
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var d := _site_d(S, cam)
		if S["node"] != null:
			if d > float(S["drop_r"]):
				_drop(S)
			elif bool(S["asleep"]) and d < float(S["mount_r"]):
				_wake(S, true)
		elif not bool(S["failed"]) and d < float(S["mount_r"]) and d < best_d:
			best = S
			best_d = d
	if not best.is_empty():
		_job = _new_job(best)
		_task = KWorkers.track(WorkerThreadPool.add_task(_work.bind(_job), false, "placed site " + str(best["key"])), "placed site")


## the camps and the road pieces near the eye, `n` of each a call; those far off are freed
func _stream_small(cam: Vector3, n: int) -> void:
	var left := n
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		var d := _flat_d(C["at"], cam)
		if C["node"] != null:
			if d > CAMP_DROP:
				(C["node"] as Node).queue_free()
				C["node"] = null
				C["city_root"] = null
		elif left > 0 and d < CAMP_MOUNT:
			_build_camp(C)
			left -= 1
	left = n
	for pc_v: Variant in pieces:
		var pc: Dictionary = pc_v
		var d2 := _flat_d(pc["c"], cam)
		if pc["node"] != null:
			if d2 > ROAD_DROP:
				(pc["node"] as Node).queue_free()
				pc["node"] = null
		elif left > 0 and d2 < ROAD_MOUNT:
			_build_piece(pc)
			left -= 1


## everything within its range of a point (or one place by key), at once
func mount_now(only := "", near: Vector3 = Vector3.INF) -> void:
	if holder == null:
		return
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	_run_sim_steps(INF)
	if near != Vector3.INF:    # a shot batch runs no update(): what the last eye left behind is freed here, or the towns pile up
		for F_v: Variant in sites:
			var F: Dictionary = F_v
			if F["node"] != null and _site_d(F, near) > float(F["drop_r"]):
				_drop(F)
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["node"] != null and bool(S["asleep"]) and (str(S["key"]) == only or (near != Vector3.INF and _site_d(S, near) < float(S["mount_r"]))):
			_wake(S, true)       # Esper, left and come back to
		if S["node"] != null or bool(S["failed"]):
			continue
		if str(S["key"]) == only or (only == "" and near != Vector3.INF and _site_d(S, near) < float(S["mount_r"])):
			_job = _new_job(S)
			_work(_job)
			_finish()
			_run_sim_steps(INF)
	var C := camp_of(only)
	if not C.is_empty() and C["node"] == null:
		_build_camp(C)
	if near != Vector3.INF:
		_stream_small(near, 1 << 20)


func _drop(S: Dictionary) -> void:
	if str(S["key"]) == "esper" and sim != null:
		if not bool(S["asleep"]):
			_wake(S, false)
			stats["dropped"] += 1
		return
	(S["node"] as Node).queue_free()
	S["node"] = null
	S["town"] = null
	stats["dropped"] += 1


## Esper out of range: hidden, still, its books kept; back in range the clock's next tick catches it up
func _wake(S: Dictionary, on: bool) -> void:
	S["asleep"] = not on
	var nd := S["node"] as Node3D
	nd.visible = on
	nd.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


## Esper's day: its sim stepped to the world's clock, seen from the eye in the town's own frame
func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if sim == null or not is_instance_valid(sim):
		return
	var S := site_of("esper")
	if S["node"] == null or bool(S["asleep"]):
		return
	sim.call("tick_frame", dt, day, hour, (S["node"] as Node3D).global_transform.affine_inverse() * cam)


# ------------------------------------------------------------------------------------------------------------ building
func _new_job(S: Dictionary) -> Dictionary:
	var nd := Node3D.new()
	nd.name = "Placed_" + str(S["key"]) if not bool((S["rec"] as Dictionary).get("hidden", false)) else "Placed_ruin"
	nd.transform = S["xf"]
	return {"site": S, "node": nd, "t0": Time.get_ticks_msec(), "ok": false}


func _work(J: Dictionary) -> void:
	var S: Dictionary = J["site"]
	if S["kind"] == "glb":
		J["ok"] = _build_glb(S, J["node"])
	else:
		J["ok"] = _build_town(S, J)


func _build_town(S: Dictionary, J: Dictionary) -> bool:
	var nd: Node3D = J["node"]
	var g: RefCounted = S["ground"]
	var T: RefCounted = S.get("town_new")
	if T == null:
		T = (TOWNS.get(str((S["rec"] as Dictionary)["data"]), EsperTown) as GDScript).new()
		T.set("repo_root", ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/"))
		T.set("ground", g)
		T.set("own_look", false)
		T.set("laid", S["laid"])
	S.erase("town_new")
	var parts := {}
	for k: String in ["Wall", "Gardens", "Water", "Works"]:
		var r := Node3D.new()
		r.name = k
		nd.add_child(r)
		parts[k] = r
	T.call("build_all", nd, parts["Wall"], parts["Gardens"], parts["Water"])
	match str(S["key"]):
		"mantis", "estates":
			var W: RefCounted = MantisWorks.new()
			W.call("build", T, g, parts["Works"], parts["Water"])
			J["works"] = W.get("stats")
		"solta":
			var W2: RefCounted = SoltaWorks.new()
			W2.call("build", T, g, parts["Works"], parts["Water"])
			J["works"] = W2.get("stats")
		"jabal":
			J["works"] = _works([[JabalWorks, true]], T, g, parts)
		"eidolon":
			J["works"] = _works([[EidolonCitadel, false]], T, g, parts)
		"ruinsgate":
			J["works"] = _works([[RuinsgateSever, false], [RuinsgateWorks, true]], T, g, parts)
		"upsprings":
			J["works"] = _works([[UpspringsWorks, true]], T, g, parts)
		"esper":
			# the leat's last run, on the town's own ground, into the tanks
			var run: Array = (g.get("leat") as Array).filter(func(p: Variant) -> bool: return _kept(S, float((p as Array)[0]), float((p as Array)[1])))
			if run.size() >= 2:
				g.call("_ribbon", parts["Water"], "Leat", run, 2.6, -0.12, Color(0.16, 0.30, 0.26), Color(0.03, 0.08, 0.07))
	J["town"] = T
	return true


## a town's own works, each [its script, whether it draws water], built in order; their counts
static func _works(list: Array, T: RefCounted, g: RefCounted, parts: Dictionary) -> Dictionary:
	var out := {}
	for w: Array in list:
		var W: RefCounted = (w[0] as GDScript).new()
		if bool(w[1]):
			W.call("build", T, g, parts["Works"], parts["Water"])
		else:
			W.call("build", T, g, parts["Works"])
		out.merge(W.get("stats") as Dictionary)
	return out


## an exported site: the glb, its materials given their library textures, its bodies
func _build_glb(S: Dictionary, nd: Node3D) -> bool:
	KratorGltf._register_instancing()
	var key := str(S["key"])
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(DATA + "%s/%s.glb" % [key, key]), st) != OK:
		return false
	var scene := doc.generate_scene(st) as Node3D
	if scene == null:
		return false
	scene.name = "Site"
	nd.add_child(scene)
	var repo := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	if key == "ranger_hq":
		var rep := KratorMultikitCity._upgrade_kit_scene_materials(scene, st, [repo + "/settlements/yuni/tex", repo + "/kits/catalog/tex"], repo, "yuni")
		S["materials"] = {"replaced": rep.get("replaced"), "unmatched": rep.get("unmatched")}
		_linear_colours(scene)
	# the furniture goes at a distance; the buildings never do (their walls are scaled copies of a 1 m block, so a mesh's own size says nothing)
	for n: Node in scene.find_children("furniture*", "GeometryInstance3D", true, false):
		(n as GeometryInstance3D).visibility_range_end = FURNITURE_FAR
		(n as GeometryInstance3D).visibility_range_end_margin = 20.0
	var body := StaticBody3D.new()
	body.name = "SiteCollision"
	nd.add_child(body)
	var site: Dictionary = S["site"]
	for p_v: Variant in (site.get("pieces", []) as Array):
		var p: Dictionary = p_v
		var w := float(p["w"])
		var d := float(p["d"])
		var h := float(p["h"])
		var at := Vector3(float(p["x"]), float(p["y"]) + h * 0.5, float(p["z"]))
		var ry := float(p["ry"])
		if str(p["role"]) == "gate":
			var side := (w - 5.0) * 0.5
			for sg: float in [-1.0, 1.0]:
				_box(body, at + Vector3(sg * (2.5 + side * 0.5), 0, 0).rotated(Vector3.UP, ry), Vector3(side, h, d), ry)
		elif str(p["kind"]) != "yard" and h > 0.5:
			_box(body, at, Vector3(w * (1.0 if str(p["kind"]) == "wall" else 0.92), h, d * 0.92), ry)
	for c_v: Variant in (site.get("sections", []) as Array):
		var c: Dictionary = c_v
		var cy := CylinderShape3D.new()
		cy.radius = float(c["r"])
		cy.height = float(c["y1"]) - float(c["y0"])
		var cs := CollisionShape3D.new()
		cs.shape = cy
		cs.position.y = (float(c["y1"]) + float(c["y0"])) * 0.5
		body.add_child(cs)
	return true


static func _box(body: StaticBody3D, at: Vector3, size: Vector3, ry: float) -> void:
	var b := BoxShape3D.new()
	b.size = size
	var cs := CollisionShape3D.new()
	cs.shape = b
	cs.transform = Transform3D(Basis(Vector3.UP, ry), at)
	body.add_child(cs)


## the pages' vertex colours are sRGB; the library's shader takes them linear (krator/multikit_city.gd ensure_kit does the same)
static func _linear_colours(scene: Node) -> void:
	var done := {}
	for n: Node in scene.find_children("*", "GeometryInstance3D", true, false):
		var mm: MultiMesh = (n as MultiMeshInstance3D).multimesh if n is MultiMeshInstance3D else null
		var mesh := ((n as MeshInstance3D).mesh if n is MeshInstance3D else (mm.mesh if mm != null else null)) as ArrayMesh
		if mesh == null:
			continue
		if not done.has(mesh):
			var out := ArrayMesh.new()
			var any := false
			for s in range(mesh.get_surface_count()):
				var arr := mesh.surface_get_arrays(s)
				var mat := mesh.surface_get_material(s)
				if mat is ShaderMaterial and mat.has_meta("srgb_vcol") and arr[Mesh.ARRAY_COLOR] is PackedColorArray:
					var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR]
					for i in range(cols.size()):
						cols[i] = cols[i].srgb_to_linear()
					arr[Mesh.ARRAY_COLOR] = cols
					any = true
				if mat is ShaderMaterial and KratorKmat.is_lib((mat as ShaderMaterial).shader) and (mat as ShaderMaterial).shader != KratorKmat.LIB_CUTOUT:
					KratorKmat.bake_crease_uv2(arr)
					any = true
				out.add_surface_from_arrays(mesh.surface_get_primitive_type(s), arr)
				out.surface_set_material(s, mat)
			done[mesh] = out if any else mesh
		if n is MeshInstance3D:
			(n as MeshInstance3D).mesh = done[mesh]
		else:
			mm.mesh = done[mesh]


func _finish() -> void:
	var J := _job
	_job = {}
	if J.is_empty():
		return
	var S: Dictionary = J["site"]
	if not bool(J["ok"]):
		S["failed"] = true
		stats["failed"] += 1
		push_warning("xa_placed_sites_mount: %s did not build" % str(S["key"]))
		(J["node"] as Node).free()
		return
	holder.add_child(J["node"])
	S["node"] = J["node"]
	S["town"] = J.get("town")
	stats["mounted"] += 1
	var rec := {"ms": Time.get_ticks_msec() - int(J["t0"]), "left_out": S.get("left_out", {}), "works": J.get("works", {})}
	if S["town"] != null:
		var ts: Dictionary = (S["town"] as RefCounted).get("stats")
		for k: String in ["lots_placed", "kit_lots", "massing_lots", "wall_runs_built", "plots", "palms", "colliders", "doors"]:
			rec[k] = ts.get(k, 0)
	(stats["built"] as Dictionary)[str(S["key"])] = rec
	if str(S["key"]) == "esper" and with_sim:
		_start_sim(S)


## Esper's sim, as its own scene starts it (esper.gd _setup_sim): the crowd, the sim, the interiors and their seats, in
## steps (es_sim_layer.gd setup_steps), so the frames go on while the town comes up. `sim` is set when it is all there
func _start_sim(S: Dictionary) -> void:
	var people := Node3D.new()
	people.name = "People"
	(S["node"] as Node3D).add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "EsperSimCrowd"
		cr.set("mode", "esper")
		cr.set("ground_fn", Callable(S["ground"], "height_at"))
		cr.set("cloth_hero_dist", 0.0)
	var sm: Node3D = PlacedEsperSim.new()
	sm.name = "EsperSim"
	if qaht != Vector2.INF:
		sm.set("camp_at", qaht - (S["origin"] as Vector2))
	people.add_child(sm)
	var day := 30.0
	var hour := 9.5
	var host := holder.get_parent()
	while host != null and not ("sky" in host and host.get("sky") != null):
		host = host.get_parent()
	if host != null:
		day = float((host.get("sky") as Object).get("day"))
		hour = float((host.get("sky") as Object).get("hour"))
	stats["sim_ms"] = 0.0
	stats["sim_step_ms"] = {}
	for st: Array in sm.call("setup_steps", S["town"], S["ground"], day, hour, cr):
		_sim_steps.append([st[0], sm.call.bind("run_step", st)])
	_sim_steps.append(["crowd", func() -> void:
		if cr != null:
			people.add_child(cr)])
	_sim_steps.append(["interiors", func() -> void:
		interiors = EsperInteriors.new()
		interiors.call("build", S["node"], S["town"], sm)])
	_sim_steps.append(["seats", func() -> void:
		EsperScene.seats_for(interiors, sm)
		sm.call("seat_present")
		crowd = cr
		sim = sm])


func _run_sim_steps(budget_ms: float) -> void:
	var t0 := Time.get_ticks_usec()
	while not _sim_steps.is_empty():
		var st: Array = _sim_steps.pop_front()
		var t := Time.get_ticks_usec()
		(st[1] as Callable).call()
		var ms := (Time.get_ticks_usec() - t) / 1000.0
		stats["sim_ms"] = float(stats["sim_ms"]) + ms
		var by: Dictionary = stats["sim_step_ms"]
		by[st[0]] = maxf(float(by.get(st[0], 0.0)), ms)
		if (Time.get_ticks_usec() - t0) / 1000.0 >= budget_ms:
			return


# ------------------------------------------------------------------------------------------------------------ the camps
## each camp is its own: what stands round its fire, in order from the left of its mouth to the right, the mouth's bearing by
## the place's hash. A band's camps carry its own marks, leavings and breastwork (data/props/outlaws) and its headquarters its
## court's station; a wayhouse is the kept house with what its stretch of the trunk needs. `ring` is laid out by _ring, clear
## of one another by RADII; `mouth` stands either side of the way in. (tents.glb's tn-camp-halt is a whole caravan's laager of
## 40 m by 55, not a tent: it is not for these)
const RINGS := {
	"BF-05": {"ring": ["tn-black-m", "BdtSth_SlitSaltSackLeavings", "sth-culvert-sworn", "sth-culvert-court", "@bdt_sth_sluice_wheel_court_rig", "tn-black-l",
			"@bdt_outlaw_hq_cage_winch_and_cache_rig", "tn-wedge-s"], "mouth": ["BdtSth_WagonWreckBarricade", "BdtSth_CrackedWaterskinPole"]},
	"BF-05.sub0": {"ring": ["tn-wedge-s", "sth-solta-sworn", "BdtSth_SlitSaltSackLeavings", "tn-black-m"], "mouth": ["BdtSth_WaterRansomDropCairn"]},
	"BF-05.sub1": {"ring": ["sth-highway-sworn", "tn-struck-camel-bale", "tn-black-m", "tn-wedge-m", "tn-struck-camel-bale"], "mouth": ["BdtSth_CrackedWaterskinPole", "BdtSth_WagonWreckBarricade"]},
	"BF-06": {"ring": ["yu_ge_booth", "yu_ge_vault", "@bdt_ge_cullet_quern_court_rig", "yu_ge_camp_chief", "@bdt_glass_eater_naphtha_retort_rig", "tn-ridge-l",
			"tn-ridge-m", "BdtGe_BurntKeroseneTrain"], "mouth": ["BdtGe_FirePotBreastwork", "BdtGe_CrackedRetortDaubStele"]},
	"BF-06.sub0": {"ring": ["yu_ge_booth", "tn-ridge-s", "yu_ge_camp_chief", "BdtGe_BurntKeroseneTrain"], "mouth": ["BdtGe_RetortTributeCairn"]},
	"BF-06.sub1": {"ring": ["yu_ge_vault", "tn-ridge-m", "tn-struck-pony-load", "tn-ridge-s"], "mouth": ["BdtGe_CrackedRetortDaubStele", "BdtGe_FirePotBreastwork"]},
	"BF-07": {"ring": ["ts-wreck-unit", "BdtTs_StrippedCartLeavings", "ts-wreck-senior", "@bdt_ts_dead_cell_court_rig", "ts-wreck-prime", "@bdt_lookout_mirror_tripwire_rig",
			"tn-bell-m", "tn-bell-s"], "mouth": ["BdtTs_TinSkullTotem", "BdtTs_DeclarationPost"]},
	"BF-07.sub0": {"ring": ["ts-wreck-unit", "tn-wagon-m", "BdtTs_StrippedCartLeavings", "tn-bell-s"], "mouth": ["BdtTs_TinSkullTotem"]},
	"BF-07.sub1": {"ring": ["ts-wreck-senior", "tn-bell-s", "tn-wedge-m"], "mouth": ["BdtTs_SandBedAmbushPit", "BdtTs_TinSkullTotem"]},
	"gate.w1": {"ring": ["tn-ridge-m", "SEWall_GateBellFoghornCache", "StalkerGate_KeptWayhouseAndTank", "#beasts", "tn-struck-pony-load"], "mouth": ["@stalker_pneumatic_gategun_turret"]},
	"gate.w2": {"ring": ["#beasts", "StalkerGate_KeptWayhouseAndTank", "Catch_DomedSabilAndBirka", "tn-awning-m"], "mouth": ["Catch_FourTongueWaterRationBoard"]},
	"gate.w3": {"ring": ["tn-wagon-m", "tn-wagon-m", "StalkerGate_KeptWayhouseAndTank", "#beasts", "tn-fly-l"], "mouth": ["SEWall_GateBellFoghornCache"]},
	"gate.w4": {"ring": ["tn-yurt-m", "#beasts", "tn-yurt-s", "StalkerGate_KeptWayhouseAndTank"], "mouth": ["Catch_FourTongueWaterRationBoard"]},
	"gate.w5": {"ring": ["Catch_LassoFreightTransferYard", "#beasts", "StalkerGate_KeptWayhouseAndTank"], "mouth": ["SEWall_GateBellFoghornCache"]},
	"gate.e1": {"ring": ["StalkerGate_KeptWayhouseAndTank", "SEWall_GateBellFoghornCache", "tn-bell-m", "#beasts"], "mouth": []},
	"gate.ne1": {"ring": ["tn-fly-m", "StalkerGate_KeptWayhouseAndTank", "tn-struck-yak-load", "#beasts", "tn-struck-yak-load"], "mouth": ["@stalker_pneumatic_gategun_turret", "SEWall_GateBellFoghornCache"]},
	"gate.ne2": {"ring": ["#beasts", "Catch_DomedSabilAndBirka", "StalkerGate_KeptWayhouseAndTank", "tn-ridge-l"], "mouth": ["SEWall_GateBellFoghornCache"]},
	"gate.se1": {"ring": ["tn-marquee-m", "StalkerGate_KeptWayhouseAndTank", "#beasts", "tn-awning-m"], "mouth": ["Catch_FourTongueWaterRationBoard"]},
	"gate.se2": {"ring": ["StalkerGate_KeptWayhouseAndTank", "tn-cone-s", "#beasts", "tn-cone-m"], "mouth": ["SEWall_GateBellFoghornCache"]},
	"rangers.last_cairn": {"ring": ["tn-wedge-m", "StalkerGate_KeptWayhouseAndTank", "tn-wedge-s"], "mouth": ["Frontier_RangersLastCairnAndSillStones"]},
}
## what a passer-by has left by an unkept bothy, by the place's hash
const BOTHY_LEFT := ["", "tn-struck-yak-load", "", "tn-wedge-s", "tn-struck-pony-load", ""]
## how far a piece reaches from its middle (its files' bounds; a rig's with the one who works it)
const RADII := {"tn-black-m": 5.9, "tn-black-l": 7.7, "tn-fly-m": 3.6, "tn-fly-l": 4.6, "tn-wedge-s": 4.2, "tn-wedge-m": 4.5, "tn-ridge-s": 4.6,
	"tn-ridge-m": 5.5, "tn-ridge-l": 6.8, "tn-awning-m": 3.6, "tn-bell-s": 6.2, "tn-bell-m": 6.9, "tn-wagon-m": 4.0, "tn-yurt-s": 4.7, "tn-yurt-m": 5.6,
	"tn-marquee-m": 6.4, "tn-cone-s": 4.6, "tn-cone-m": 5.2, "tn-struck-camel-bale": 1.4, "tn-struck-pony-load": 1.4, "tn-struck-yak-load": 1.4,
	"sth-culvert-court": 6.8, "sth-culvert-sworn": 6.6, "sth-highway-sworn": 6.8, "sth-solta-sworn": 6.6,
	"yu_ge_booth": 3.8, "yu_ge_vault": 3.6, "yu_ge_camp_chief": 3.6,
	"ts-wreck-unit": 6.0, "ts-wreck-senior": 6.8, "ts-wreck-prime": 7.8,
	"StalkerGate_KeptWayhouseAndTank": 6.7, "SEWall_GateBellFoghornCache": 2.8, "Catch_DomedSabilAndBirka": 5.0, "Catch_FourTongueWaterRationBoard": 2.4,
	"Catch_LassoFreightTransferYard": 10.8, "Frontier_RangersLastCairnAndSillStones": 2.1, "Twins_ThreeBreathsWindbreakBothy": 7.7, "#beasts": 4.6}
const KIT_DIMS := {
	"sth-culvert-court": ["salt-thirsters", 12.0, 9.0, 5.5, "boss"],
	"sth-culvert-sworn": ["salt-thirsters", 12.0, 9.0, 5.5, "sworn"],
	"sth-highway-sworn": ["salt-thirsters", 12.0, 9.5, 4.0, "sworn"],
	"sth-solta-sworn": ["salt-thirsters", 12.0, 9.0, 4.0, "sworn"],
	"yu_ge_booth": ["glass-eaters", 4.8, 5.4, 3.6, "store"],
	"yu_ge_vault": ["glass-eaters", 6.0, 3.6, 5.0, "vault"],
	"yu_ge_camp_chief": ["glass-eaters", 5.0, 4.5, 2.8, "boss"],
	"ts-wreck-unit": ["tin-skulls", 9.0, 10.0, 6.0, "raider"],
	"ts-wreck-senior": ["tin-skulls", 12.5, 10.0, 6.0, "sworn"],
	"ts-wreck-prime": ["tin-skulls", 16.0, 10.0, 6.5, "boss"],
}
const BDT_R := 2.8
const RIG_R := 3.0
const RING_GAP := 1.6            # between two neighbours' reaches
const MOUTH_HALF := 5.0          # the way in, each side of its middle
const RING_MIN := 11.0


static func _reach(piece: String) -> float:
	return float(RADII.get(piece, RIG_R if piece.begins_with("@") else BDT_R))


## a camp's pieces as [name, offset from its middle, yaw]: round the fire, each turned to it, the ring as wide as they need
static func _ring(R: Dictionary, mouth: float) -> Array:
	var ring: Array = R["ring"]
	var need := func(rad: float) -> float:
		var sum := 0.0
		for i in range(ring.size() - 1):
			sum += 2.0 * asin(clampf((_reach(ring[i]) + _reach(ring[i + 1]) + RING_GAP) * 0.5 / rad, 0.0, 1.0))
		var ends := 0.0
		for k: String in [ring[0], ring[-1]]:
			ends += 2.0 * asin(clampf((_reach(k) + MOUTH_HALF) * 0.5 / rad, 0.0, 1.0))
		return sum + ends
	var rad := RING_MIN
	while float(need.call(rad)) > TAU and rad < 40.0:
		rad += 0.25
	var spare: float = (TAU - float(need.call(rad))) / float(ring.size() + 1)
	var a := mouth + 2.0 * asin(clampf((_reach(ring[0]) + MOUTH_HALF) * 0.5 / rad, 0.0, 1.0)) + spare
	var out: Array = []
	for i in range(ring.size()):
		if i > 0:
			a += 2.0 * asin(clampf((_reach(ring[i - 1]) + _reach(ring[i]) + RING_GAP) * 0.5 / rad, 0.0, 1.0)) + spare
		var p := Vector2.from_angle(a) * rad
		out.append([ring[i], p, atan2(-p.x, -p.y)])
	# at the mouth, facing who comes: beyond the ring, one each side of the way in
	var M: Array = R["mouth"]
	for i in range(M.size()):
		var side := 1.0 if i == 0 else -1.0
		var out_r := rad + _reach(ring[0] if i == 0 else ring[-1]) + _reach(M[i]) + RING_GAP
		var q := Vector2.from_angle(mouth) * out_r + Vector2.from_angle(mouth + PI * 0.5) * side * (MOUTH_HALF * 0.6 + _reach(M[i]))
		var f := Vector2.from_angle(mouth)
		out.append([M[i], q, atan2(f.x, f.y)])
	return out


static func layout_of(kind: String, key: String) -> Dictionary:
	var out := {"setpieces": [], "kits": [], "stations": [], "beasts": Vector2.INF, "fire": kind != "bothy"}
	var u := KRand.unit(KRand.hash_ints(20261222, [key.hash()]))
	var items: Array = []
	if kind == "bothy":
		items.append(["Twins_ThreeBreathsWindbreakBothy", Vector2.ZERO, u * TAU])
		var left := str(BOTHY_LEFT[KRand.hash_ints(20261223, [key.hash()]) % BOTHY_LEFT.size()])
		if left != "":
			# (by the door's side of the lee wall)
			items.append([left, Vector2.from_angle(-u * TAU + PI * 0.25) * (_reach("Twins_ThreeBreathsWindbreakBothy") + _reach(left) + 0.6), u * TAU + 0.5])
	else:
		items = _ring(RINGS[key], u * TAU)
	for it: Array in items:
		var nm := str(it[0])
		if nm == "#beasts":
			out["beasts"] = it[1]
		elif nm.begins_with("@"):
			(out["stations"] as Array).append([nm.substr(1), it[1], it[2]])
		elif nm.begins_with("tn-") or KIT_DIMS.has(nm):
			(out["kits"] as Array).append([nm + "__v0", it[1], it[2]])
		else:
			(out["setpieces"] as Array).append([nm, it[1], it[2]])
	return out


func _corner_dh(p: Vector2, y: float, half: float) -> float:
	var mn := 0.0
	for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		mn = minf(mn, _h(p + c * half) - y)
	return mn


## the tents kit's pieces the camps pitch, with the kit's textures (the network's own loader finds none in the present pack:
## its pieces lie under one root, and it carries no textures)
func _read_tents() -> void:
	var city := KratorMultikitCity.new("res://data/kits", "tents")
	for C_v: Variant in camps:
		for it: Array in (layout_of(str((C_v as Dictionary)["kind"]), str((C_v as Dictionary)["key"]))["kits"] as Array):
			city.only_protos["tents:%s#0" % str(it[0]).trim_suffix("__v0")] = true
	city.ensure_kit("tents")
	_tents = city


## the tents are read (wait: finish the read now); starts the read the first time it is asked
func _tents_ready(wait: bool) -> bool:
	if _tents_task < 0:
		_tents_task = KWorkers.track(WorkerThreadPool.add_task(_read_tents, false, "placed camps' tents"), "placed camps' tents")
	if _tents_task == 0x7fffffff:
		return true
	if not wait and not WorkerThreadPool.is_task_completed(_tents_task):
		return false
	KWorkers.join(_tents_task)
	_tents_task = 0x7fffffff
	return true


func _tent(piece: String) -> Node3D:
	var pid := "tents:%s#0" % piece.trim_suffix("__v0")
	if not _tent_meshes.has(pid):
		var list: Array = []
		for sf_v: Variant in ((_tents.get("protos") as Dictionary).get(pid, {}) as Dictionary).get("surfaces", []):
			var sf: Dictionary = sf_v
			var am := ArrayMesh.new()
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, sf["arrays"])
			if sf["material"] != null:
				am.surface_set_material(0, sf["material"])
			list.append(am)
		_tent_meshes[pid] = list
	if (_tent_meshes[pid] as Array).is_empty():
		return null
	var nd := Node3D.new()
	nd.name = piece
	for am_v: Variant in (_tent_meshes[pid] as Array):
		var mi := MeshInstance3D.new()
		mi.mesh = am_v
		nd.add_child(mi)
	return nd


static func _needs_tents(C: Dictionary) -> bool:
	return not (layout_of(str(C["kind"]), str(C["key"]))["kits"] as Array).is_empty()


func _build_camp(C: Dictionary) -> void:
	var o: Vector2 = C["at"]
	var y0 := _h(o)
	var root := Node3D.new()
	root.name = "Camp_" + str(C["key"]).replace(".", "_")
	root.position = Vector3(o.x, y0, o.y)
	holder.add_child(root)
	C["node"] = root
	C["xf"] = Transform3D(Basis.IDENTITY, Vector3(o.x, y0, o.y))
	var L := layout_of(str(C["kind"]), str(C["key"]))
	var placed := 0
	for it: Array in (L["setpieces"] as Array):
		var p: Vector2 = o + (it[1] as Vector2)
		var y := _h(p)
		var nrm := Vector3(_h(p - Vector2(2, 0)) - _h(p + Vector2(2, 0)), 4.0, _h(p - Vector2(0, 2)) - _h(p + Vector2(0, 2))).normalized()
		var inst := KratorTrailsideSetpieces.instantiate_setpiece(str(it[0]))
		if inst != null:
			inst.transform = KratorTrailsideSetpieces.compute_aligned_transform(str(it[0]), Vector3(p.x - o.x, y - y0, p.y - o.y), float(it[2]), nrm, _corner_dh(p, y, minf(4.5, _reach(str(it[0])) * 0.7)))
			root.add_child(inst)
			placed += 1
	var kit_lots: Array = []
	var ki := 0
	for it: Array in (L["kits"] as Array):
		var raw_nm := str(it[0]).trim_suffix("__v0")
		var p: Vector2 = o + (it[1] as Vector2)
		var y := _h(p)
		var rch := _reach(raw_nm)
		var ly := y - y0 + _corner_dh(p, y, minf(5.0, rch * 0.7)) - (0.12 if rch > 2.0 else 0.02)
		var kd: Array = KIT_DIMS.get(raw_nm, ["tents", rch * 1.35, rch * 1.35, 3.2, "raider"])
		kit_lots.append({
			"id": "%s.k%d" % [str(C["key"]), ki],
			"kit": str(kd[0]),
			"key": raw_nm,
			"v": 0,
			"slot": str(kd[4]),
			"x": p.x - o.x,
			"y": ly,
			"z": p.y - o.y,
			"ry": float(it[2]),
			"w": float(kd[1]),
			"d": float(kd[2]),
			"h": float(kd[3]),
		})
		ki += 1
	if not kit_lots.is_empty():
		var st_c := XaBanditCampsMount.build_camp_kit_lots(root, XaBanditCampsMount.shared_camp_city(), kit_lots, str(C["key"]))
		C["city_root"] = st_c["city_root"]
		C["laid"] = {"lots": kit_lots, "frame": {"datum_m": 0.0}}
		C["stats"] = st_c
		placed += int(st_c.get("standing_lots", 0))
	for it: Array in (L["stations"] as Array):
		var p: Vector2 = o + (it[1] as Vector2)
		var rig := KratorHeroStationRig.make(str(it[0]), Transform3D(Basis(Vector3.UP, float(it[2])), Vector3(p.x - o.x, _h(p) - y0 - 0.04, p.y - o.y)))
		if rig != null:
			root.add_child(rig)
			placed += 1
	if bool(L["fire"]):
		root.add_child(EsperSimLayer.camp_fire(Vector3.ZERO))
	if L["beasts"] != Vector2.INF:
		var sp: Node3D = KratorCaravanSpawner.make()
		root.add_child(sp)
		var beasts := [["bactrian-camel", "Slot_Tack_XanaduCaravan"], ["strongbow_basalt_mule", "Slot_Tack_LavaTubePack"]]
		for b in range(beasts.size()):
			var rec: Dictionary = sp.call("spawn_fauna", beasts[b][0], [beasts[b][1]])
			if rec.is_empty():
				continue
			var p := o + (L["beasts"] as Vector2) + (L["beasts"] as Vector2).normalized().orthogonal() * (2.1 if b == 0 else -2.1)
			var br := rec["root"] as Node3D
			br.transform = Transform3D(Basis(Vector3.UP, atan2(o.x - p.x, o.y - p.y) + (0.35 if b == 0 else -0.25)), Vector3(p.x - o.x, _h(p) - y0, p.y - o.y))
			root.add_child(br)
	C["placed"] = placed
	C["want"] = (L["setpieces"] as Array).size() + (L["kits"] as Array).size() + (L["stations"] as Array).size()


func active_camp_city_roots() -> Array:
	var out: Array = []
	var city := XaBanditCampsMount.shared_camp_city()
	for C_v: Variant in camps:
		var cr: Variant = (C_v as Dictionary).get("city_root")
		if cr is Node3D and is_instance_valid(cr) and (cr as Node3D).is_inside_tree():
			out.append([city, cr])
	return out
