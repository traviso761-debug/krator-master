extends RefCounted
## GREATER XANADU'S BUILT PLACES in the open world (openworld/xanadu-sphere/PLAN-SE-EXPANSION.md, "The placed sites"): the
## towns, the fort, the ruin, the wayhouses and the camps that existed before the SE expansion was drawn, each at its pin.
##   towns    Mount Esper, Mantis, the Resinmonger Estates, Solta: their own builders (esper/es_town.gd and its kin, with
##            Mantis's and Solta's works) on the drawn ground, the town's page ground stamped into it as a town cut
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
const Network := preload("res://krator/catch_bowl_network.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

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
const ESPER_RIVER := [[-400, -600], [-400, -424], [-448, -376], [-448, -152], [-432, -136], [-432, -88], [-408, -64], [-408, 104],
	[-392, 120], [-392, 160], [-136, 416], [328, 416], [560, 648]]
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
		"rects": [[-170, -130, 190, 160], [-1560, 1130, -330, 1630], [-430, 100, 40, 1140]], "ease": 160.0, "half": 1840.0,
		"mask_cell": 20.0, "track_m": 1500.0, "bias": 12.0},
	{"key": "ranger_hq", "name": "Ranger HQ", "pin": "settlement:sz85a8i5js", "kind": "glb", "rects": [[-134, -70, 88, 70]], "ease": 90.0,
		"half": 240.0, "mask_cell": 8.0},
	{"key": "hub01", "name": "", "pin": "settlement:sodpa02bfv", "kind": "glb", "disc": 1850.0, "ease": 800.0, "half": 2704.0,
		"mask_cell": 32.0, "bias": 40.0, "hidden": true, "mount_r": 9000.0, "drop_r": 13000.0},
]
const FURNITURE_FAR := 320.0          # an exported site's furniture is drawn this near its middle (m)
const QAHT_PIN := "camp:BF-05.qaht"
const CAMP_R := 26.0             # a camp's level pad, eased out by CAMP_EASE
const CAMP_EASE := 46.0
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
	for S_v: Variant in sites:
		_bend_river(S_v)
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
	var pa: Array = R.get("pin_at", [0.0, 0.0])
	var o := pin - Vector2(float(pa[0]), float(pa[1]))
	if R.has("at"):
		o = Vector2(float((R["at"] as Array)[0]), float((R["at"] as Array)[1])) - centre
	o = o.round()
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
## is raised to a bank over the level. The town's side is its own shore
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
			a[j * n + i] = maxf(a[j * n + i], level + LAKE_RIM - maxf(0.0, d - cell * 1.5) * LAKE_SLOPE - maxf(0.0, -d - 24.0) * 0.12)
	G["grid"] = a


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
		else:
			meta.erase("lake")
	meta["springs"] = (meta.get("springs", []) as Array).filter(func(s: Variant) -> bool: return _kept(S, float((s as Dictionary)["x"]), float((s as Dictionary)["z"])))
	if (meta["springs"] as Array).is_empty():
		meta.erase("springs")


## the town's laid plan, held to what stands on its own ground here; what is left out is counted
func _load_laid(S: Dictionary) -> Dictionary:
	var R: Dictionary = S["rec"]
	var T: RefCounted = MantisTown.new() if str(R["data"]) == "mantis" else EsperTown.new()
	T.set("repo_root", ProjectSettings.globalize_path("res://..").simplify_path().trim_suffix("/"))
	T.set("data_dir", "res://data/%s/" % str(R["data"]))
	T.set("laid_file", str(R["laid"]))
	T.set("ground", S["ground"])
	T.set("own_look", false)
	if not bool(T.call("load_data")):
		return {}
	var laid: Dictionary = T.get("laid")
	var left := {}
	for k: String in ["lots", "extras", "fields", "gates", "towers"]:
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
	at = _settle(at, str(c["kind"]) == "bothy")
	var C := {"key": str(c["key"]), "kind": str(c["kind"]), "name": str(c["name"]), "pin": pin, "at": at, "node": null}
	if C["kind"] != "bothy" or _relief(at, BOTHY_R) > 1.6:
		cut_records.append(_pad_cut(str(c["key"]), at))
	camps.append(C)


## how far the ground falls away from a spot, the most of any side
func _relief(p: Vector2, r: float) -> float:
	var h0 := _h(p)
	var w := 0.0
	for k in range(8):
		w = maxf(w, absf(_h(p + Vector2.from_angle(TAU * k / 8.0) * r) - h0))
	return w


## a region's river that would run through a town, its line between the record's first and last points replaced by the record's.
## Only its line: these rivers have no carved bed (carve_rivers cuts the xd.river ones), the ribbon lies on the drawn ground
func _bend_river(S: Dictionary) -> void:
	var R: Dictionary = S["rec"]
	if not R.has("river"):
		return
	for W_v: Variant in (region.get("region_streams") as Array):
		var W: Dictionary = W_v
		if str(W["id"]) != str(R["river"]):
			continue
		var o: Vector2 = S["origin"]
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
			return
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
		stats["rivers_bent"] = int(stats.get("rivers_bent", 0)) + 1
		return
	push_warning("xa_placed_sites_mount: no river %s to bend" % str(R["river"]))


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
	for ring in range(0, 26 if not bothy else 13):
		for k in range(1 if ring == 0 else 12):
			var p := (at + Vector2.from_angle(TAU * k / 12.0 + ring * 0.26) * ring * (20.0 if not bothy else 12.0)).round()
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
			var best := Vector2.INF
			for M_v: Variant in main:
				for q: Vector2 in ((M_v as Dictionary)["pts"] as Array):
					if q.distance_squared_to(a) < best.distance_squared_to(a) and _clear_line(a, q):
						best = q
			if best != Vector2.INF and best.distance_to(a) < SPUR_MAX:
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
		_stamp_disc((C_v as Dictionary)["at"], CAMP_R if (C_v as Dictionary)["kind"] != "bothy" else 8.0)
	if qaht != Vector2.INF:
		_stamp_disc(qaht, CAMP_R)
	for r_v: Variant in roads:
		_stamp_line(Vector2.ZERO, (r_v as Dictionary)["pts"], float((r_v as Dictionary)["half"]) + 1.2)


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
	return _task >= 0


func update(cam: Vector3) -> void:
	if holder == null or not holder.is_inside_tree():
		return
	_stream_small(cam, 1)
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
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
		elif left > 0 and d < CAMP_MOUNT and (n > 1 or str(C["kind"]) == "bothy" or _tents_ready(false)):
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
	if near != Vector3.INF:    # a shot batch runs no update(): what the last eye left behind is freed here, or the towns pile up
		for F_v: Variant in sites:
			var F: Dictionary = F_v
			if F["node"] != null and _site_d(F, near) > float(F["drop_r"]):
				_drop(F)
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["node"] != null or bool(S["failed"]):
			continue
		if str(S["key"]) == only or (only == "" and near != Vector3.INF and _site_d(S, near) < float(S["mount_r"])):
			_job = _new_job(S)
			_work(_job)
			_finish()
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
		T = MantisTown.new() if str((S["rec"] as Dictionary)["data"]) == "mantis" else EsperTown.new()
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
		"esper":
			# the leat's last run, on the town's own ground, into the tanks
			var run: Array = (g.get("leat") as Array).filter(func(p: Variant) -> bool: return _kept(S, float((p as Array)[0]), float((p as Array)[1])))
			if run.size() >= 2:
				g.call("_ribbon", parts["Water"], "Leat", run, 2.6, -0.12, Color(0.16, 0.30, 0.26), Color(0.03, 0.08, 0.07))
	J["town"] = T
	return true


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


## Esper's sim, as its own scene starts it (esper.gd _setup_sim): the crowd, the sim, the interiors and their seats
func _start_sim(S: Dictionary) -> void:
	var t0 := Time.get_ticks_msec()
	var people := Node3D.new()
	people.name = "People"
	(S["node"] as Node3D).add_child(people)
	if with_crowd and KratorSimCrowd.has_character_pieces():
		crowd = KratorSimCrowd.new()
		crowd.name = "EsperSimCrowd"
		crowd.mode = "esper"
		crowd.ground_fn = Callable(S["ground"], "height_at")
		crowd.set("cloth_hero_dist", 0.0)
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
	sm.call("setup_simulation", S["town"], S["ground"], day, hour, crowd)
	if crowd != null:
		people.add_child(crowd)
	interiors = EsperInteriors.new()
	interiors.call("build", S["node"], S["town"], sm)
	EsperScene.seats_for(interiors, sm)
	sm.call("seat_present")
	sim = sm
	stats["sim_ms"] = Time.get_ticks_msec() - t0


# ------------------------------------------------------------------------------------------------------------ the camps
static func layout_of(kind: String, key: String) -> Dictionary:
	match kind:
		"wayhouse", "cairn":
			var L: Dictionary = Network._stop_compound_layout(key, kind).duplicate(true)
			if key in ["gate.w1", "gate.ne1"]:
				L["stations"] = [["stalker_pneumatic_gategun_turret", Vector2(0.0, 18.0), 0.0]]
			return L
		"bothy":
			return {"setpieces": [["Twins_ThreeBreathsWindbreakBothy", Vector2.ZERO, 0.0]], "kits": [], "stations": []}
		"outlaw_hq":
			return {"setpieces": [["Outlaws_BrokenCountAndSaltThirsters" if key == "BF-05" else "Outlaws_GlassEatersAndTinSkulls", Vector2.ZERO, 0.0]],
				"kits": [["tn-black-l__v0", Vector2(-16.0, 10.0), 0.4], ["tn-camp-halt__v0", Vector2(14.0, -10.0), -0.3]], "stations": []}
	return {"setpieces": [], "kits": [["tn-black-l__v0", Vector2(-9.0, 5.0), 0.4], ["tn-camp-halt__v0", Vector2(9.0, -6.0), -0.3]], "stations": []}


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


func _build_camp(C: Dictionary) -> void:
	if str(C["kind"]) != "bothy":
		_tents_ready(true)
	var o: Vector2 = C["at"]
	var y0 := _h(o)
	var root := Node3D.new()
	root.name = "Camp_" + str(C["key"]).replace(".", "_")
	root.position = Vector3(o.x, y0, o.y)
	holder.add_child(root)
	C["node"] = root
	var L := layout_of(str(C["kind"]), str(C["key"]))
	var placed := 0
	for it: Array in (L["setpieces"] as Array):
		var p: Vector2 = o + (it[1] as Vector2)
		var y := _h(p)
		var nrm := Vector3(_h(p - Vector2(2, 0)) - _h(p + Vector2(2, 0)), 4.0, _h(p - Vector2(0, 2)) - _h(p + Vector2(0, 2))).normalized()
		var inst := KratorTrailsideSetpieces.instantiate_setpiece(str(it[0]))
		if inst != null:
			inst.transform = KratorTrailsideSetpieces.compute_aligned_transform(str(it[0]), Vector3(p.x - o.x, y - y0, p.y - o.y), float(it[2]), nrm, _corner_dh(p, y, 4.5))
			root.add_child(inst)
			placed += 1
	for it: Array in (L["kits"] as Array):
		var p: Vector2 = o + (it[1] as Vector2)
		var y := _h(p)
		var k := _tent(str(it[0]))
		if k != null:
			k.transform = Transform3D(Basis(Vector3.UP, float(it[2])), Vector3(p.x - o.x, y - y0 + _corner_dh(p, y, 5.0) - 0.18, p.y - o.y))
			root.add_child(k)
			placed += 1
	for it: Array in (L["stations"] as Array):
		var p: Vector2 = o + (it[1] as Vector2)
		var rig := KratorHeroStationRig.make(str(it[0]), Transform3D(Basis(Vector3.UP, float(it[2])), Vector3(p.x - o.x, _h(p) - y0 - 0.04, p.y - o.y)))
		if rig != null:
			root.add_child(rig)
			placed += 1
	if str(C["kind"]) == "wayhouse":
		var sp: Node3D = KratorCaravanSpawner.make()
		root.add_child(sp)
		var beasts := [["bactrian-camel", "Slot_Tack_XanaduCaravan"], ["strongbow_basalt_mule", "Slot_Tack_LavaTubePack"]]
		for b in range(beasts.size()):
			var rec: Dictionary = sp.call("spawn_fauna", beasts[b][0], [beasts[b][1]])
			if rec.is_empty():
				continue
			var p := o + Vector2(15.0 + b * 5.2, -13.0 + b * 3.4)
			var br := rec["root"] as Node3D
			br.transform = Transform3D(Basis(Vector3.UP, -0.55 + b * 0.65), Vector3(p.x - o.x, _h(p) - y0, p.y - o.y))
			root.add_child(br)
	C["placed"] = placed
	C["want"] = (L["setpieces"] as Array).size() + (L["kits"] as Array).size() + (L["stations"] as Array).size()
