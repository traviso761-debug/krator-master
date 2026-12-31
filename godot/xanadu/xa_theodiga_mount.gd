extends RefCounted
## Theodiga's town mounted from the town table (openworld/xanadu-sphere: godot/data/xanadu-sphere/towns.json, entry s4zvgepuru,
## kind arcology): built on a worker when the camera comes within the entry's mount_r of the town, added to the tree whole when
## done (no pop-in inside the radius: at 9 km the town is under the horizon's haze and the far LOD), dropped past drop_r. The
## pattern is ehighlands_open.gd's (_update_towns, _build_town_job, _finish_town): one task at a time, the node built out of the
## tree. The town stands in the dam frame (the levels' holder: the dam's foot and turn, scale 1), on the bench where
## settlements/theodiga/world/lay_town.js laid it; its seat is the bake's ground (town-ground.bin), not a table height.
const KWorkers := preload("res://krator/kworkers.gd")
const XaTown := preload("res://xanadu/xa_theodiga_town.gd")
const XaFields := preload("res://xanadu/xa_fields.gd")
const XaBridges := preload("res://xanadu/xa_bridges.gd")
const RareDevisersOpen := preload("res://rare_devisers/rd_open_mount.gd")
const DEVISERS_HQ_LOCAL := Vector3(176.0, 0.0, 340.0)
const BORE_CUT_KEY := "theodiga_devisers_bore"
const TABLE := "res://data/xanadu-sphere/towns.json"
## the province's villages (settlements/theodiga/world/lay_villages.js, PLAN-PROVINCE.md 9a): drawn by the town's drawer from their
## own records, in the same dam frame, built with the town (they are within its mount radius)
const VILLAGES := "res://data/theodiga/villages-laid.json"
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const TABLE_ID := "s4zvgepuru"

var holder: Node3D = null          # the dam frame (a sibling of the ruin, under the anchor)
var centre := Vector3.ZERO         # the town's centre in the dam frame (the bake's placement)
var box := Vector4.ZERO            # the town's lots' extent in the dam frame (x0, z0, x1, z1): the distance gate's box (xa_dam.gd gate)
var mount_r := 9000.0
var drop_r := 16000.0
var town: RefCounted = null
var villages: RefCounted = null    # the villages' drawer (XaTown on villages-laid.json), built with the town
var node: Node3D = null
var devisers_hq: Node3D = null
var _rd_mats: RefCounted = null
var _boxes_at := 0   # ms: the next shadow-box tick
var _task := -1
## driven by the camera each frame (xanadu_open); a test drives it itself. Off in a headless run (the tools, the tests): a scene
## that quits while the worker builds never exits (the build's RenderingServer calls wait on a main thread that has stopped:
## settlements/theodiga/KNOWN_ISSUES.md), and a headless run that wants the town calls mount_now or drives update itself
var auto := DisplayServer.get_name() != "headless"
var _job: Dictionary = {}
var stats := {"mounted": 0, "dropped": 0, "build_ms": 0, "failed": 0}
var _failed := false   # a build that failed is not retried (its records or packs are missing: the warning says which)


func setup(dam_holder: Node3D) -> bool:
	holder = dam_holder
	var L: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/town-laid.json"))
	if not (L is Dictionary):
		return false
	var P: Dictionary = (L as Dictionary).get("place", {})
	var y := 0.0
	box = Vector4(INF, INF, -INF, -INF)
	for l_v: Variant in ((L as Dictionary).get("lots", []) as Array):
		var l := l_v as Dictionary
		y += float(l["y"])
		var r := 0.5 * maxf(float(l.get("w", 0.0)), float(l.get("d", 0.0)))
		box = Vector4(minf(box.x, float(l["x"]) - r), minf(box.y, float(l["z"]) - r), maxf(box.z, float(l["x"]) + r), maxf(box.w, float(l["z"]) + r))
	y /= maxf(1.0, float(((L as Dictionary).get("lots", []) as Array).size()))
	centre = Vector3(float(P.get("x", 0.0)), y, float(P.get("z", 0.0)))
	_cut_benches(L as Dictionary)
	_cut_fields(L as Dictionary)
	_cut_devisers_bore()
	if not OS.get_cmdline_user_args().has("--no-rare-devisers-hq"):
		_rd_mats = RareDevisersOpen.warm_materials()
	var T: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if T is Dictionary:
		for r_v: Variant in ((T as Dictionary).get("towns", []) as Array):
			if str((r_v as Dictionary).get("id", "")) == TABLE_ID:
				mount_r = float((r_v as Dictionary).get("mount_r", mount_r))
				drop_r = float((r_v as Dictionary).get("drop_r", drop_r))
	return true


## THE BENCHES IN THE REGION'S GROUND (hill_town.js `benches`): the terrace streets are cut level into the slope, so the ground the
## open world draws is cut too, through the lake towns' cut (krator/xa_region_ground.gd set_town_cuts, xsphere/xs_lake_mount.gd
## cut_h: a record's own ground, weighted in): its ground is the town's (lay_town.js town-cut.bin: the bake's with the benches cut in, read whole), its weight
## 1 within CUT_NEAR of a bench and 0 elsewhere, so nothing past the benches moves. Added to the region's cuts, never replacing them;
## key BENCH_CUT_KEY (godot/tools/theodiga_town_ground.gd leaves it out of the bake, which samples the uncut ground)
const BENCH_CUT_KEY := "theodiga_benches"
const CUT_NEAR := 30.0
## a bench's weight is taken from its street, its terrace's middle and past its wall's top (hill_town.js: a row's buildings stand on
## its terrace, pts [6] the verge to the wall's foot, up to 22 m; the owner, 2026-12-19, fronts outward): from the street alone the
## 20 m weight cells faded the cut out under the houses and the open world's slope ran over their feet and the walls
var cut_record := {}
var col_ground: RefCounted = null   # the TownGround whose col_low_at the region's collision worker calls (kept alive here)


func _cut_benches(L: Dictionary) -> void:
	var benches: Array = L.get("benches", [])
	if benches.is_empty() or not holder.is_inside_tree():
		return
	var region: Object = null
	var n: Node = holder
	while n != null and region == null:
		var r: Variant = n.get("region")
		if r is Object and (r as Object).has_method("set_town_cuts"):
			region = r
		n = n.get_parent()
	if region == null:
		return
	var groot: Node3D = region.get("root")
	if groot == null or not groot.is_inside_tree():
		return
	var G := XaTown.TownGround.new()
	if not G.load_cut("res://data/theodiga/", L.get("bench_cut", null)):
		push_warning("xa_theodiga_mount: no town-cut.bin (lay_town.js): the region's ground is not cut for the benches")
		return
	var to_region := groot.global_transform.affine_inverse() * holder.global_transform
	var Mc: Dictionary = G.cut_meta
	var cen := Vector2(float(Mc["cx"]), float(Mc["cz"]))
	var ghalf := float(Mc["ghalf"])
	var gn := G.cn
	var grid := G.cut
	# the weight on the cut's 20 m cells (XsLakeMount.CUT_CELL): 1 within CUT_NEAR of a bench point
	var cc := float(XsLakeMount.CUT_CELL)
	var mn := int(round(2.0 * ghalf / cc)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for b_v: Variant in benches:
		var bw := float((b_v as Dictionary)["w"]) * 0.5
		var srcs: Array = []
		for q_v: Variant in ((b_v as Dictionary)["pts"] as Array):
			var qa: Array = q_v
			var q0 := Vector2(float(qa[0]), float(qa[1]))
			var nd := Vector2(float(qa[3]), float(qa[4]))
			var back := bw + (float(qa[6]) if qa.size() > 6 else float((b_v as Dictionary).get("apron", 0.0))) + 0.6 + (float(qa[5]) - float(qa[2])) * 0.125
			if qa.size() > 8 and float(qa[8]) > 0.0:   # a stepped wall: its upper course's back (hill_town.js STEP_MIN)
				back = maxf(back, float(qa[8]) + 0.6 + (float(qa[5]) - float(qa[7])) * 0.125)
			srcs.append(q0)
			srcs.append(q0 - nd * (back * 0.5))
			srcs.append(q0 - nd * (back + 2.0))
		for q_v: Variant in srcs:
			var q := (q_v as Vector2) - cen
			for j in range(maxi(0, int((q.y + ghalf - CUT_NEAR) / cc)), mini(mn, int((q.y + ghalf + CUT_NEAR) / cc) + 2)):
				for i in range(maxi(0, int((q.x + ghalf - CUT_NEAR) / cc)), mini(mn, int((q.x + ghalf + CUT_NEAR) / cc) + 2)):
					if Vector2(-ghalf + i * cc, -ghalf + j * cc).distance_to(q) <= CUT_NEAR:
						mask[j * mn + i] = 1.0
	var bx := Rect2(Vector2(to_region.origin.x, to_region.origin.z), Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := to_region * Vector3(cen.x + sx, 0.0, cen.y + sz)
			bx = bx.expand(Vector2(p3.x, p3.z))
	# cut_h: o = scene - pin; with rot = turn + PI its inverse turn gives the dam frame's (x, z) less (c0, c1), the grid's centre
	cut_record = {"key": BENCH_CUT_KEY, "pin": Vector2(to_region.origin.x, to_region.origin.z), "rot": to_region.basis.get_euler().y + PI,
		"c0": cen.x, "c1": cen.y, "level": to_region.origin.y, "grid": grid, "gn": gn, "gcell": G.ccell, "ghalf": ghalf,
		"mn": mn, "mask": mask, "box": bx}
	var cuts: Array = []
	for r_v: Variant in (region.get("town_cuts") as Array):
		if str((r_v as Dictionary).get("key", "")) != BENCH_CUT_KEY:
			cuts.append(r_v)
	cuts.append(cut_record)
	region.call("set_town_cuts", cuts)
	stats["bench_cut_cells"] = gn * gn
	# the walker's 4 m cells held under the town's own ground body at the walls (XaTown.TownGround.col_low_at, build_ground_body)
	if not G.col_low.is_empty() and region.has_method("set_col_lows"):
		col_ground = G
		var lows: Array = []
		for r_v: Variant in (region.get("col_lows") as Array):
			if str((r_v as Dictionary).get("key", "")) != BENCH_CUT_KEY:
				lows.append(r_v)
		lows.append({"key": BENCH_CUT_KEY, "box": bx, "inv": to_region.affine_inverse(), "at": Callable(G, "col_low_at"), "dy": to_region.origin.y})
		region.call("set_col_lows", lows)
		stats["bench_col_low"] = true
	# the ground as drawn split to the town's 1 m at the walls (krator/kground_fine.gd): its 4 m cells sloped through the faces
	if not G.col_body.is_empty() and region.has_method("set_fine_grounds") and not OS.get_cmdline_user_args().has("--no-fine-ground"):
		var fines: Array = []
		for r_v: Variant in (region.get("fine_grounds") as Array):
			if str((r_v as Dictionary).get("key", "")) != BENCH_CUT_KEY:
				fines.append(r_v)
		fines.append({"key": BENCH_CUT_KEY, "box": bx, "inv": to_region.affine_inverse(), "grid": XaTown.draw_ground(G, L), "n": G.cn, "cell": G.ccell,
			"x0": G.cx0, "z0": G.cz0, "dy": to_region.origin.y})
		region.call("set_fine_grounds", fines)
		stats["bench_fine_ground"] = true


## THE FIELDS IN THE REGION'S GROUND (xanadu/xa_fields.gd cut_records): the town's fields and the villages' farmland drawn on the
## bake's ground, so the open world's ground under them is held to it (its gullies and 4 m detail ploughed level), one cut a
## village (key FIELD_CUT_KEY:<village>), added to the region's cuts after the benches'
const FIELD_CUT_KEY := "theodiga_fields"


## the open world's heights by the streams under the villages' ways (XaBridges.bank_heights), read by the build's worker
## (2026-12-24, as Misṭ-Gārḍan's: xa_viridian_mount.gd). The region and the frames are taken here, on the main thread
func _bank_frame() -> Dictionary:
	if not holder.is_inside_tree() or not FileAccess.file_exists(VILLAGES) or OS.get_cmdline_user_args().has("--no-theodiga-villages"):
		return {}
	var region: Object = null
	var n: Node = holder
	while n != null and region == null:
		var r: Variant = n.get("region")
		if r is Object and (r as Object).has_method("set_town_cuts"):
			region = r
		n = n.get_parent()
	if region == null:
		return {}
	var groot: Node3D = region.get("root")
	if groot == null or not groot.is_inside_tree():
		return {}
	return {"region": region, "to": groot.global_transform.affine_inverse() * holder.global_transform}


func _bank_over(F: Dictionary) -> Dictionary:
	if F.is_empty():
		return {}
	var V: Variant = JSON.parse_string(FileAccess.get_file_as_string(VILLAGES))
	var PGj: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/province-ground.json"))
	if not (V is Dictionary) or not (PGj is Dictionary):
		return {}
	return XaBridges.bank_heights((V as Dictionary).get("ways", []), (PGj as Dictionary).get("rivers", []), F["region"], F["to"])


func _cut_fields(L: Dictionary) -> void:
	if not holder.is_inside_tree():
		return
	var region: Object = null
	var n: Node = holder
	while n != null and region == null:
		var r: Variant = n.get("region")
		if r is Object and (r as Object).has_method("set_town_cuts"):
			region = r
		n = n.get_parent()
	if region == null:
		return
	var groot: Node3D = region.get("root")
	if groot == null or not groot.is_inside_tree():
		return
	var G := XaTown.TownGround.new()
	if not G.load_from(XaTown.GROUND):
		return
	# the benches cut in (town-cut.bin), so a town way is held to the ground it is drawn on: its deck where it crosses a bench
	G.load_cut("res://data/theodiga/", L.get("bench_cut", null))
	var o := XaTown.TownGround.new()
	if o.load_from("res://data/theodiga/province-ground"):
		G.outer = o
	var F: Array = (L.get("fields", []) as Array).duplicate()
	# the town's own ways too (the terrace streets, the stair lanes, Bazaar Street: the owner, 2026-12-17, "make sure the roads
	# don't have gaps"; the stair lanes showed as dashes where the region's ground stood over them between the benches)
	var W: Array = (L.get("ways", []) as Array).duplicate()
	if FileAccess.file_exists(VILLAGES) and not OS.get_cmdline_user_args().has("--no-theodiga-villages"):
		var V: Variant = JSON.parse_string(FileAccess.get_file_as_string(VILLAGES))
		if V is Dictionary:
			F.append_array((V as Dictionary).get("fields", []) as Array)
			W.append_array((V as Dictionary).get("ways", []) as Array)      # (the villages' lanes, roads and tracks: held to the bake too)
	if F.is_empty() and W.is_empty():
		return
	var to_region := groot.global_transform.affine_inverse() * holder.global_transform
	var recs := XaFields.cut_records(F, G, to_region, FIELD_CUT_KEY, 4.0, 4.0, 24.0, W)
	var cuts: Array = []
	for r_v: Variant in (region.get("town_cuts") as Array):
		if not str((r_v as Dictionary).get("key", "")).begins_with(FIELD_CUT_KEY):
			cuts.append(r_v)
	cuts.append_array(recs)
	region.call("set_town_cuts", cuts)
	stats["field_cuts"] = recs.size()


## Flat canyon-floor pad (x:138..212, z:298..382 -> -0.18 m) & depressed Bore-to-Stair tunnel floor (x:212..266, z:331..349 -> -0.25 m)
## so open-world terrain never blocks the 6.5 m-radius Pre-Cataclysm Nine-Lamp Bore tunnel while keeping all Theodiga bench lots (x>=263.8) untouched!
func _cut_devisers_bore() -> void:
	if OS.get_cmdline_user_args().has("--no-rare-devisers-hq") or holder == null or not holder.is_inside_tree():
		return
	var region: Object = null
	var n: Node = holder
	while n != null and region == null:
		var r: Variant = n.get("region")
		if r is Object and (r as Object).has_method("set_town_cuts"):
			region = r
		n = n.get_parent()
	if region == null:
		return
	var groot: Node3D = region.get("root")
	if groot == null or not groot.is_inside_tree():
		return
	var to_region := groot.global_transform.affine_inverse() * holder.global_transform
	var cen := Vector2(200.0, 340.0)
	var ghalf := 100.0
	var gcell := 4.0
	var gn := int(round(2.0 * ghalf / gcell)) + 1
	var grid := PackedFloat32Array(); grid.resize(gn * gn)
	var mask := PackedFloat32Array(); mask.resize(gn * gn)
	for j in range(gn):
		var lz := cen.y - ghalf + float(j) * gcell
		for i in range(gn):
			var lx := cen.x - ghalf + float(i) * gcell
			var in_yard := lx >= 138.0 and lx <= 212.0 and lz >= 298.0 and lz <= 382.0
			var in_bore := lx > 212.0 and lx <= 265.0 and lz >= 331.0 and lz <= 349.0
			if in_yard:
				grid[j * gn + i] = -0.18
				mask[j * gn + i] = 1.0
			elif in_bore:
				grid[j * gn + i] = -0.25
				mask[j * gn + i] = 1.0
	var bx := Rect2(Vector2(to_region.origin.x, to_region.origin.z), Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := to_region * Vector3(cen.x + sx, 0.0, cen.y + sz)
			bx = bx.expand(Vector2(p3.x, p3.z))
	var rec := {
		"key": BORE_CUT_KEY, "pin": Vector2(to_region.origin.x, to_region.origin.z),
		"rot": to_region.basis.get_euler().y + PI, "c0": cen.x, "c1": cen.y,
		"level": to_region.origin.y, "grid": grid, "gn": gn, "gcell": gcell, "ghalf": ghalf,
		"mcell": gcell, "mn": gn, "mask": mask, "box": bx,
	}
	var cuts: Array = []
	for r_v: Variant in (region.get("town_cuts") as Array):
		if str((r_v as Dictionary).get("key", "")) != BORE_CUT_KEY:
			cuts.append(r_v)
	cuts.append(rec)
	region.call("set_town_cuts", cuts)


## THE PLANTS KEPT OFF THE TOWN (xanadu_open's _register_town_grass_paving and keep_plants, as the other mounts): its lots, its
## ways (the terrace streets' decks, the stair lanes, Bazaar Street), the leat's channel and the head cistern, in the town's frame
## (`xf`: the dam frame to the scene's, the holder under the anchor). The ways' points [x, z] (the records keep y too)
func paving() -> Dictionary:
	var L: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/theodiga/town-laid.json"))
	if not (L is Dictionary) or holder == null:
		return {}
	var D: Dictionary = L
	var lots: Array = (D.get("lots", []) as Array).duplicate()
	# the fields (xanadu/xa_fields.gd box_of): no wild tree or sward in a crop
	lots.append_array(XaFields.boxes(D.get("fields", []) as Array))
	var ways: Array = []
	# the villages' lots and lanes too (lay_villages.js)
	var all_ways: Array = (D.get("ways", []) as Array).duplicate()
	var V: Variant = JSON.parse_string(FileAccess.get_file_as_string(VILLAGES)) if FileAccess.file_exists(VILLAGES) else null
	if V is Dictionary:
		lots.append_array((V as Dictionary).get("lots", []) as Array)
		lots.append_array(XaFields.boxes((V as Dictionary).get("fields", []) as Array))
		# each village's green, held open (core/hamlet's): no wild trees on it
		for v_v: Variant in ((V as Dictionary).get("villages", []) as Array):
			var g: Variant = (v_v as Dictionary).get("green", null)
			if g is Dictionary:
				lots.append(g)
		all_ways.append_array((V as Dictionary).get("ways", []) as Array)
	for w_v: Variant in all_ways:
		var w: Dictionary = (w_v as Dictionary).duplicate()
		var p2: Array = []
		for p_v: Variant in (w["pts"] as Array):
			p2.append([float((p_v as Array)[0]), float((p_v as Array)[2])])
		w["pts"] = p2
		ways.append(w)
	ways.append_array(XaTown.top_walk_ways(D))   # (grass stood up through their flags)
	var W: Variant = D.get("water", null)
	if W is Dictionary:
		for s_v: Variant in ((W as Dictionary).get("leat", []) as Array):
			var s: Dictionary = s_v
			var yaw := float(s["yaw"])
			var h := float(s["len"]) * 0.5
			var u := Vector2(cos(yaw), -sin(yaw))
			var c := Vector2(float(s["x"]), float(s["z"]))
			ways.append({"w": float(s["w"]) + 1.2, "pts": [[c.x - u.x * h, c.y - u.y * h], [c.x + u.x * h, c.y + u.y * h]]})
		for k_v: Variant in ((W as Dictionary).get("works", []) as Array):
			var k: Dictionary = k_v
			lots.append({"x": k["x"], "z": k["z"], "ry": k.get("yaw", 0.0), "w": 2.0 * float(k.get("hx", 5.0)), "d": 2.0 * float(k.get("hz", 4.0))})
	if not OS.get_cmdline_user_args().has("--no-rare-devisers-hq"):
		lots.append({"x": 176.0, "z": 340.0, "ry": 0.0, "w": 76.0, "d": 88.0})
	return {"xf": holder.transform, "lots": lots, "ways": ways}


## the wild trees and bushes kept off the town (into the flora's trail_bins, its 4 m cells in the scene frame)
func keep_plants(flora: Object) -> void:
	var P := paving()
	if flora == null or P.is_empty():
		return
	var xf: Transform3D = P["xf"]
	var tb: Dictionary = flora.get("trail_bins")
	var cell := 4.0
	var stamp := func(x: float, z: float) -> void:
		var q := xf * Vector3(x, 0.0, z)
		tb[Vector2i(floori(q.x / cell), floori(q.z / cell))] = true
	for L_v: Variant in (P["lots"] as Array):
		var Ld: Dictionary = L_v
		var ry := float(Ld.get("ry", 0.0))
		var w := float(Ld.get("w", 8.0)) + 4.0
		var d := float(Ld.get("d", 8.0)) + 4.0
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				stamp.call(float(Ld["x"]) + u * cos(ry) + v * sin(ry), float(Ld["z"]) - u * sin(ry) + v * cos(ry))
				v += 2.0
			u += 2.0
	for w_v: Variant in (P["ways"] as Array):
		var wd: Dictionary = w_v
		var half := float(wd.get("w", 4.4)) * 0.5 + 1.2
		var pts: Array = wd["pts"]
		for i in range(1, pts.size()):
			var a := Vector2(float(pts[i - 1][0]), float(pts[i - 1][1]))
			var b := Vector2(float(pts[i][0]), float(pts[i][1]))
			if a.distance_to(b) < 0.05:
				continue
			var nrm := (b - a).normalized().orthogonal()
			var m := maxi(1, int(ceil(a.distance_to(b) / 2.0)))
			for q in range(m + 1):
				var c := a.lerp(b, float(q) / float(m))
				var s := -half
				while s <= half + 0.01:
					stamp.call(c.x + nrm.x * s, c.y + nrm.y * s)
					s += 2.0
	stats["keep_bins"] = tb.size()


func distance_to(cam_global: Vector3) -> float:
	return (holder.global_transform * centre).distance_to(cam_global) if holder != null and holder.is_inside_tree() else INF


## each frame: a finished build added, a new one started within mount_r, the town dropped past drop_r
func update(cam_global: Vector3) -> void:
	if holder == null:
		return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
	_shadow_boxes(cam_global)
	var d := distance_to(cam_global)
	if node == null and d < mount_r and not _failed:
		_job = {"node": Node3D.new(), "t0": Time.get_ticks_msec(), "bank": _bank_frame()}
		(_job["node"] as Node3D).name = "TheodigaTown"
		_task = KWorkers.track(WorkerThreadPool.add_task(_build.bind(_job), false, "theodiga town"), "theodiga town")
	elif node != null and d > drop_r:
		node.queue_free()
		node = null
		devisers_hq = null
		town = null
		villages = null
		stats["dropped"] += 1


## four times a second: the far houses joined (XaTown._merge_far) and their shadows by their boxes (XaTown._tune_city), the
## town's and the villages' (the open world's own tick, esper.gd _process, reaches the town's buildings alone, and only within 1200 m)
func _shadow_boxes(cam_global: Vector3) -> void:
	var now := Time.get_ticks_msec()
	if node == null or now < _boxes_at:
		return
	_boxes_at = now + 250
	if devisers_hq != null and is_instance_valid(devisers_hq):
		devisers_hq.call("update_lights", cam_global)
	for T: Variant in [town, villages]:
		var cr: Node3D = (T as Object).get("city_root") if T != null else null
		if cr != null and is_instance_valid(cr) and cr.is_inside_tree():
			KratorMultikitCity.update_shadow_stand_ins(cr, cam_global)
			(T as Object).call("update_far", cam_global)
			(T as Object).call("update_plants", cam_global)


## at once on the main thread (a shot's jump, a test)
func mount_now() -> void:
	if node != null or holder == null:
		return
	_job = {"node": Node3D.new(), "t0": Time.get_ticks_msec(), "bank": _bank_frame()}
	(_job["node"] as Node3D).name = "TheodigaTown"
	_build(_job)
	_finish()


## the falls' foam held to the river they land in (its apron ran on over the bank's grass): the river's width at the cascade's
## foot from the region's lead (xa_dam.gd join_river)
func _fit_falls() -> void:
	var n: Node = holder
	var lead: Dictionary = {}
	while n != null and lead.is_empty():
		var r: Variant = n.get("region")
		if r is Object and (r as Object).get("dam") is Dictionary:
			lead = ((r as Object).get("dam") as Dictionary).get("lead", {})
		n = n.get_parent()
	if lead.is_empty() or holder.get_parent() == null:
		return
	var w := INF
	for i in mini(3, (lead["pts"] as Array).size()):
		w = minf(w, float((lead["pts"] as Array)[i][3]))
	for d: Node in holder.get_parent().find_children("FallDress_*", "Node3D", true, false):
		if d is KFallDress:
			stats["fall_apron"] = (d as KFallDress).hold_apron(w * 0.45)


func _build(J: Dictionary) -> void:
	var T := XaTown.new()
	if not T.load_data():
		return
	T.build(J["node"])
	J["town"] = T
	# --no-theodiga-villages: the town alone (the perf gate's theodiga stop measures the villages' cost against it)
	if FileAccess.file_exists(VILLAGES) and not OS.get_cmdline_user_args().has("--no-theodiga-villages"):
		var Vt := XaTown.new()
		Vt.laid_file = VILLAGES.get_file()
		J["over"] = _bank_over(J["bank"])
		Vt.ground_over = J["over"]
		if Vt.load_data():
			var vn := Node3D.new()
			vn.name = "TheodigaVillages"
			(J["node"] as Node3D).add_child(vn)
			Vt.build(vn)
			J["villages"] = Vt


func _finish() -> void:
	if _job.is_empty() or _job.get("town") == null:
		if not _job.is_empty():
			_failed = true
			stats["failed"] += 1
			push_warning("xa_theodiga_mount: the town did not build (res://data/theodiga/town-laid.json, town-ground.bin)")
		_job = {}
		return
	node = _job["node"]
	town = _job["town"]
	villages = _job.get("villages", null)
	if not OS.get_cmdline_user_args().has("--no-rare-devisers-hq"):
		devisers_hq = RareDevisersOpen.new()
		devisers_hq.name = "RareDevisersHQ"
		devisers_hq.position = DEVISERS_HQ_LOCAL
		node.add_child(devisers_hq)
		var rd_st: Dictionary = devisers_hq.call("build_all", _rd_mats)
		stats["devisers_hq_zones"] = int(rd_st.get("zones", 0))
	holder.add_child(node)
	_fit_falls()
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	stats["bank_nodes"] = (_job.get("over", {}) as Dictionary).size()
	if villages != null:
		stats["villages"] = (villages.get("stats") as Dictionary).duplicate()
	_job = {}


func contains_underground(world_p: Vector3) -> bool:
	if devisers_hq != null and is_instance_valid(devisers_hq):
		return bool(devisers_hq.call("contains_underground", world_p))
	return false
