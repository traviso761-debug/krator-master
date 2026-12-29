extends SceneTree
## GREATER XANADU'S BUILT PLACES in the open world (xanadu/xa_placed_sites_mount.gd): each at its pin, on the drawn ground,
## clear of the stations; streamed; Mount Esper's sim running. Headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_placed_sites_test.gd '--' --drawn --no-grass --start=28465,-38607
## --only=<key,...> builds only those sites; on 16 GB add --no-flora --no-rocks --no-bushes --no-life for a big town (Eidolon: 16 GB with them). Checks, each with a negative:
##   - every place is here (11 sites, 59 camps, 5 roads and the spurs) and each stands at its pin, or as near as its record says
##   - Jabal, Eidolon, Ruinsgate and Upsprings have their own works; the Winda Riba runs in Wadi Winda's own bed, off its plots
##   - the drawn ground is the town's own under it (negative: 2 m off is caught)
##   - no lot, piece, pond, camp or road lies in a station's box or another place (negative: Mantis centred on its pin does)
##   - every camp stands where data/xanadu-sphere/stands.json says the land was baked for it (tools/xanadu_stands.gd)
##   - every building stands on the ground, none floating (negative: lifted 2 m), and none is a massing box
##   - Mantis's lake is held in by its ground all round (negative: 40 m more water spills)
##   - there is one Mantis (the station leaves the houses to the town) and one Bani Qaht (the sim's camp, at its pin)
##   - no road goes near the ruin, and nothing under it carries a name or a label
##   - places are freed out of range and built again, over real frames as in play; Esper sleeps and wakes with the same sim
##   - Esper's sim runs a day in the region, its people on the drawn ground, its goods and money books closed

const FORD_DEEP := 2.5        # a river may cross a place's ground no deeper than this (m), its bank this near (Solta's brook)
const FORD_NEAR := 25.0
const SITES := ["esper", "mantis", "estates", "solta", "jabal", "eidolon", "ruinsgate", "wadi_winda", "upsprings", "ranger_hq", "hub01"]
## what each of the new settlements' works must have drawn (its script's own counts)
const WORKS := {"jabal": ["mosque", "birkas"], "eidolon": ["citadel", "garrison"], "ruinsgate": ["ruin", "lake", "cisterns"], "upsprings": ["spring", "gun"]}
var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var M: RefCounted = null
var region: RefCounted = null
# the return runs over real frames: a freed town goes only as a frame ends, the pump's time is a frame's, and the render server
# gives memory back only as frames are drawn. In a loop of its own (as it was until 2026-12-24) the first Eidolon stayed while the
# second was built, 16 GB in all on a machine of 15.4, and the build came to a stand in the page file
const SETTLE := 6
enum {BUILD, FREED, BACK, DRAIN}
var phase := BUILD
var waited := 0
var back_only: Array = []
var back_key := ""
var back_t0 := 0
var back_last := 0
var back_worst := 0
var back_frames := 0
var sim_before: Variant = null


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	M = scene.get("placed_sites_mount")
	if M != null:
		M.set("auto", false)      # the scene streams none of its own: only what this test asks for is built
	if frame < 3:
		return false
	match phase:
		BUILD:
			region = scene.get("region")
			ok("the mount is up", M != null)
			if M != null:
				_run()
				phase = FREED
				return false
		FREED:
			waited += 1
			if waited < SETTLE:
				return false
			_back_begin()
			phase = BACK
			return false
		BACK:
			if _back_step():
				phase = DRAIN
			return false
		DRAIN:                      # the worker is not left running at the end
			if bool(M.call("is_busy")):
				M.call("update", Vector3(0, 60000, 0))
				return false
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _hs(p: Vector2) -> float:
	return float(region.call("height_at", p.x, p.y))


func _hits(b: Rect2, boxes: Array) -> bool:
	return boxes.any(func(q: Variant) -> bool: return (q as Rect2).intersects(b))


## a footprint's box in the scene
func _foot(o: Vector2, L: Dictionary) -> Rect2:
	var ry := float(L.get("ry", 0.0))
	var w := float(L.get("w", 8.0))
	var d := float(L.get("d", 8.0))
	var ex := Vector2(absf(cos(ry)) * w + absf(sin(ry)) * d, absf(sin(ry)) * w + absf(cos(ry)) * d)
	return Rect2(o + Vector2(float(L["x"]), float(L["z"])) - ex * 0.5, ex)


func _feet(S: Dictionary) -> Array:
	var a: Array = (S["site"] as Dictionary).get("pieces", []) if S["kind"] == "glb" else (S["laid"] as Dictionary).get("lots", [])
	return a.map(func(L: Variant) -> Rect2: return _foot(S["origin"], L as Dictionary))


func _run() -> void:
	var only: Array = SITES
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = Array(a.trim_prefix("--only=").split(","))
	M.set("with_crowd", false)
	var sites: Array = M.get("sites")
	var camps: Array = M.get("camps")
	var boxes: Array = M.get("boxes")
	var st: Dictionary = M.get("stats")
	ok("every site is here", sites.size() == SITES.size() and (M.get("missing") as Array).is_empty(), "%d; missing %s" % [sites.size(), M.get("missing")])
	ok("every camp and road is here", camps.size() == 59 and int(st["roads"]) >= 5, "%d camps, %d roads in runs, %.1f km" % [camps.size(), int(st["roads"]), float(st["road_km"])])
	ok("the stations' boxes are known", boxes.size() >= 38, str(boxes.size()))

	# at their pins, and clear of the stations and of each other
	var off: Array = []
	var over: Array = []
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var rc_s: Dictionary = S["rec"]
		if rc_s.has("off_pin"):
			if ((S["pin"] as Vector2) - (S["origin"] as Vector2)).length() > float(rc_s["off_pin"]):
				off.append(S["key"])
		elif not rc_s.has("at") and float(M.call("weight_at", S, (S["pin"] as Vector2).x - (S["origin"] as Vector2).x, (S["pin"] as Vector2).y - (S["origin"] as Vector2).y)) < 0.97:
			off.append(S["key"])
		for f: Rect2 in _feet(S):
			if _hits(f, boxes):
				over.append(S["key"])
				break
	ok("each site stands round its pin", off.is_empty(), str(off))
	ok("no building lies in a station's box", over.is_empty(), str(over))
	var mn: Dictionary = M.call("site_of", "mantis")
	var shift: Vector2 = (mn["pin"] as Vector2) - (mn["origin"] as Vector2)
	ok("negative: Mantis centred on its pin would", _feet(mn).any(func(f: Rect2) -> bool: return _hits(Rect2(f.position + shift, f.size), boxes)))
	var pairs: Array = []
	for i in range(sites.size()):
		for j in range(i + 1, sites.size()):
			var fj := _feet(sites[j])
			for f: Rect2 in _feet(sites[i]):
				if _hits(f, fj):
					pairs.append([sites[i]["key"], sites[j]["key"]])
					break
	ok("no two places overlap", pairs.is_empty(), str(pairs))
	var bad_c: Array = []
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		var b := Rect2((C["at"] as Vector2) - Vector2(24, 24), Vector2(48, 48))
		var hit := _hits(b, boxes) or not (region.call("lake_at", (C["at"] as Vector2).x, (C["at"] as Vector2).y) as Dictionary).is_empty()
		for S_v: Variant in sites:
			hit = hit or _hits(b, _feet(S_v))
		if hit:
			bad_c.append(C["key"])
	ok("no camp lies in a station, a place or water", bad_c.is_empty(), str(bad_c))
	# the streams: the camps' ground, and each place's buildings, clear of the drawn banks
	var wet_c: Array = camps.filter(func(C: Variant) -> bool:
		return float(M.call("stream_d", (C as Dictionary)["at"])) < (6.5 if str((C as Dictionary)["kind"]) == "bothy" else 26.0))
	ok("no camp stands in a stream", wet_c.is_empty(), str(wet_c.map(func(C: Variant) -> String: return "%s %.0f" % [(C as Dictionary)["key"], float(M.call("stream_d", (C as Dictionary)["at"]))])))
	var wet_n := 0
	for C_v: Variant in camps:
		wet_n += int(float(M.call("stream_d", (C_v as Dictionary)["pin"])) < (6.5 if str((C_v as Dictionary)["kind"]) == "bothy" else 26.0))
	ok("negative: on their pins some would", wet_n > 0, str(wet_n))
	for S_v: Variant in sites:
		var wet := 0
		for f: Rect2 in _feet(S_v):
			wet += int(float(M.call("stream_d", f.get_center())) < minf(f.size.x, f.size.y) * 0.4)
		ok("%s: no building stands in a stream" % (S_v as Dictionary)["key"], wet == 0, str(wet))
	# the river taken round Esper: one unbroken line, falling all the way round, off the plots
	var E: Dictionary = M.call("site_of", "esper")
	for W_v: Variant in (region.get("region_streams") as Array):
		var W: Dictionary = W_v
		if str(W["id"]) != str((E["rec"] as Dictionary)["river"]):
			continue
		var gap := 0.0
		var low := INF
		var climb := 0.0
		var prev := Vector2.INF
		var round_n := 0
		for p_v: Variant in (W["pts"] as Array):
			var p := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
			if prev != Vector2.INF:
				gap = maxf(gap, p.distance_to(prev))
			prev = p
			if p.distance_to(E["origin"]) < 1050.0:
				round_n += 1
				low = minf(low, _hs(p))
				climb = maxf(climb, _hs(p) - low)
		ok("Esper's river runs whole and downhill round it", round_n > 100 and gap < 16.0 and climb < 2.0, "%d points near, widest gap %.1f m, worst climb %.2f m" % [round_n, gap, climb])
	# and none stands over the ground beside it where a place's cut eases that down
	var perch := _perched(0.0)
	ok("no river stands on a wall by a place", perch.x == 0 and perch.y > 20, "%d of %d points" % [perch.x, perch.y])
	ok("negative: 8 m up they would", _perched(8.0).x > perch.y / 2)
	# the expansion's rivers lie in beds (xa_region_ground.gd EXPANSION_RIVERS): the ground at the line under both banks'
	var bed := _bedded(0.0)
	ok("the expansion's rivers lie in beds", bed.y > 150 and bed.x > bed.y * 0.85, "%d of %d sections" % [bed.x, bed.y])
	var beside := _bedded(60.0)
	ok("negative: a line 60 m beside them does not", beside.x < beside.y * 0.6, "%d of %d" % [beside.x, beside.y])
	var wet_f := 0
	for F_v: Variant in ((E["laid"] as Dictionary).get("fields", []) as Array):
		var fc: Rect2 = _foot(E["origin"], F_v as Dictionary)
		wet_f += int(float(M.call("stream_d", fc.get_center())) < minf(fc.size.x, fc.size.y) * 0.5)
	ok("no plot of Esper's lies in it", wet_f == 0, str(wet_f))
	# the land is smoothed round what stands on it, from a list: a camp that stood anywhere else would stand on land nobody held for it
	var away: Array = camps.filter(func(C: Variant) -> bool: return (M.call("_stood", str((C as Dictionary)["key"])) as Vector2).distance_to((C as Dictionary)["at"]) > 1.5)
	ok("every camp stands where the land was baked for it", away.is_empty(), "%d not: %s" % [away.size(), away.slice(0, 6).map(func(C: Variant) -> String: return str((C as Dictionary)["key"]))])
	var moved: Array = camps.filter(func(C: Variant) -> bool: return ((C as Dictionary)["at"] as Vector2).distance_to((C as Dictionary)["pin"]) > 2.0)
	print("  camps stood off their pins: ", moved.map(func(C: Variant) -> String: return "%s %.0f m" % [C["key"], ((C as Dictionary)["at"] as Vector2).distance_to((C as Dictionary)["pin"])]))

	# the roads
	var ruin: Dictionary = M.call("site_of", "hub01")
	var near_ruin := INF
	var road_bad := 0
	for pc_v: Variant in (M.get("pieces") as Array):
		for p: Vector2 in ((pc_v as Dictionary)["pts"] as Array):
			near_ruin = minf(near_ruin, p.distance_to(ruin["origin"]))
			if boxes.any(func(b: Variant) -> bool: return (b as Rect2).has_point(p)):
				road_bad += 1
	ok("no road enters a station", road_bad == 0, str(road_bad))
	# the grass is kept off the treads: Esper's north track, bin by bin, and not off the ground beside it
	var rb: Dictionary = M.call("road_bins")
	var nt: Array = (((E["ground"] as RefCounted).get("meta") as Dictionary)["tracks"] as Dictionary)["north"]
	var bare := 0
	var beside_t := 0
	for q_v: Variant in nt:
		var q := (E["origin"] as Vector2) + Vector2(float((q_v as Array)[0]), float((q_v as Array)[1]))
		bare += int(rb.has(Vector2i(floori(q.x / 4.0), floori(q.y / 4.0))))
		beside_t += int(rb.has(Vector2i(floori((q.x + 40.0) / 4.0), floori(q.y / 4.0))))
	ok("no grass on Esper's north track", nt.size() > 5 and bare == nt.size() and beside_t < nt.size() / 2, "%d of %d points, %d beside it" % [bare, nt.size(), beside_t])
	# the plants are kept off every place's middle and every camp: a record one place's clearing could not read ended the lot
	var kb: Dictionary = M.get("keep_bins")
	var open_c: Array = camps.filter(func(C: Variant) -> bool:
		var q: Vector2 = (C as Dictionary)["at"]
		return not kb.has(Vector2i(floori(q.x / 4.0), floori(q.y / 4.0))))
	ok("the plants keep off every camp", not kb.is_empty() and open_c.is_empty(), "%d squares; not off %s" % [kb.size(), open_c.map(func(C: Variant) -> String: return str((C as Dictionary)["key"]))])
	var open_s: Array = []
	for S_v: Variant in sites:
		var lots_k: Array = _feet(S_v)
		var clear := lots_k.filter(func(f: Rect2) -> bool: return kb.has(Vector2i(floori(f.get_center().x / 4.0), floori(f.get_center().y / 4.0)))).size()
		if clear < lots_k.size() * 0.95:
			open_s.append("%s %d of %d" % [(S_v as Dictionary)["key"], clear, lots_k.size()])
	ok("the plants keep off every place's buildings", open_s.is_empty(), str(open_s))
	ok("no road goes near the ruin", near_ruin > 5000.0, "%.0f m" % near_ruin)
	var spurs := {}
	for R_v: Variant in (M.get("roads") as Array):
		if str((R_v as Dictionary)["id"]).begins_with("spur."):
			spurs[str((R_v as Dictionary)["id"])] = true
	ok("Esper, Mantis and Solta's roads are joined where a road is near", spurs.size() >= 1, str(spurs.keys()))
	var so: Dictionary = M.call("site_of", "solta")
	var salt: Array = []
	var salt_parts := 0
	var gap := INF
	var in_lake := 0
	for R_v: Variant in (M.get("roads") as Array):
		if str((R_v as Dictionary)["id"]) == "lane.solta.salt":
			salt_parts += 1
			salt.append_array((R_v as Dictionary)["pts"])
	for R_v: Variant in (M.get("roads") as Array):
		if str((R_v as Dictionary)["id"]).begins_with("net.") and not salt.is_empty():
			for q: Vector2 in ((R_v as Dictionary)["pts"] as Array):
				gap = minf(gap, q.distance_to(salt[-1]))
	for q: Vector2 in salt:
		in_lake += int(not (region.call("lake_at", q.x, q.y) as Dictionary).is_empty())
	ok("Solta's salt road runs whole from its pans to the highway, on dry land", salt_parts == 1 and gap < 40.0 and in_lake == 0,
		"%d part(s), %.0f m from the highway, %d points in a lake" % [salt_parts, gap, in_lake])
	var shore := INF
	for ix in range(-2300, 401, 25):
		for iz in range(500, 2401, 25):
			if not (region.call("lake_at", (so["origin"] as Vector2).x + ix, (so["origin"] as Vector2).y + iz) as Dictionary).is_empty():
				shore = minf(shore, Vector2(maxf(maxf(-1560 - ix, ix + 330), 0), maxf(maxf(1130 - iz, iz - 1630), 0)).length())
	ok("Solta's pans lie near the lake", shore > 100.0 and shore < 400.0, "%.0f m" % shore)
	var rain := func(c: Vector2) -> float:
		var sum := 0.0
		for q: Vector2 in [Vector2.ZERO, Vector2(-300, 600), Vector2(-1500, 1200), Vector2(-400, 1600)]:
			sum += (region.call("clim_at", c.x + q.x, c.y + q.y) as Vector3).x * 0.25
		return sum
	var mm: float = rain.call(so["origin"])
	ok("Solta stands on dry ground", mm > 100.0 and mm < 340.0, "%.0f mm" % mm)
	# its pin before 2026-12-23 (px 1169, 1150), south of the lake in savanna
	var was: Vector2 = region.call("sphere_to_scene", -203707.6, -104335.8)
	ok("  negative: at its old pin it did not", float(rain.call(was)) > 500.0, "%.0f mm" % float(rain.call(was)))
	ok("Solta stands at its pin", (so["pin"] as Vector2).distance_to(so["origin"]) < 1.0 and was.distance_to(so["pin"]) > 2000.0,
		"%.1f m from it, %.0f m from the old one" % [(so["pin"] as Vector2).distance_to(so["origin"]), was.distance_to(so["pin"])])
	# each of the Estates' two joins is one unbroken run, from the end of Mantis's track (or the upper hamlet) to the lane it is carried to
	var est: Dictionary = M.call("site_of", "estates")
	var mt: Dictionary = M.call("site_of", "mantis")
	var rec: Dictionary = est["rec"]
	var tr: Array = (((mt["ground"] as RefCounted).get("meta") as Dictionary)["tracks"] as Dictionary)["izani"]
	var lane: Array = (rec["lanes"] as Dictionary)["upper"]
	var met: Array = (rec["met_by"] as Array)[2]
	var v2 := func(S: Dictionary, q: Array) -> Vector2: return (S["origin"] as Vector2) + Vector2(float(q[0]), float(q[1]))
	var want := {"spur.estates.izani": [v2.call(mt, tr[-1]), v2.call(est, met[-1])], "lane.estates.upper": [v2.call(est, lane[0]), v2.call(est, lane[-1])]}
	for id: String in want:
		var runs: Array = (M.get("roads") as Array).filter(func(r: Dictionary) -> bool: return str(r["id"]) == id)
		var miss := INF
		if runs.size() == 1:
			var wp: Array = (runs[0] as Dictionary)["pts"]
			miss = maxf((wp[0] as Vector2).distance_to(want[id][0]), (wp[-1] as Vector2).distance_to(want[id][1]))
		ok("%s is one run that meets both its ends" % id, miss < 8.0, "%d runs, %.1f m off" % [runs.size(), miss])

	# the ground under each is its own
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		var o: Vector2 = S["origin"]
		var c: Vector2 = S["centre"]
		var n := 0
		var worst := 0.0
		var far := 0
		var fords := 0
		var h: float = (S["cut"] as Dictionary)["ghalf"]
		for i in range(60):
			for j in range(60):
				var p := c + Vector2(lerpf(-h, h, (i + 0.37) / 60.0), lerpf(-h, h, (j + 0.61) / 60.0))
				if float(M.call("weight_at", S, p.x, p.y)) < 0.999:
					continue
				n += 1
				var e := absf(_hs(o + p) - float(S["lift"]) - float(M.call("_own_h", S, p)))
				if bool((S["rec"] as Dictionary).get("own_river", false)) and float(M.call("stream_d", o + p)) < FORD_NEAR:
					n -= 1                     # its plan's own river, cut into its own ground
					continue
				if e > 0.3 and e < FORD_DEEP and float(M.call("stream_d", o + p)) < FORD_NEAR:      # a river's shallow bed: a ford
					fords += 1
					continue
				worst = maxf(worst, e)
				far += int(e > 0.3)
		ok("%s: the drawn ground is its own" % S["key"], n > 20 and far <= n / 200 and fords <= n / 50, "%d points, worst %.2f m, %d off, %d at a ford" % [n, worst, far, fords])
	# the Winda Riba round Wadi Winda's gardens: whole, falling, near the level its plan gives it, and off the plots
	var ww: Dictionary = M.call("site_of", "wadi_winda")
	if not ww.is_empty():
		var wo: Vector2 = ww["origin"]
		var on := 0
		var ww_low := INF
		var ww_climb := 0.0
		var ww_off := 0.0
		for W_v: Variant in (region.get("region_streams") as Array):
			var W: Dictionary = W_v
			if str(W["id"]) != str((ww["rec"] as Dictionary)["river"]):
				continue
			for p_v: Variant in (W["pts"] as Array):
				var p := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
				if p.distance_to(wo) > 900.0:
					continue
				var h := _hs(p)
				ww_low = minf(ww_low, h)
				ww_climb = maxf(ww_climb, h - ww_low)
				if float(M.call("weight_at", ww, p.x - wo.x, p.y - wo.y)) > 0.999:
					on += 1
					ww_off = maxf(ww_off, absf(h - float(ww["lift"]) - float(M.call("_own_h", ww, p - wo))))
		ok("the Winda Riba runs downhill through Wadi Winda's own ground", on > 40 and ww_climb < 2.0 and ww_off < 8.0, "%d points on it, worst climb %.2f m, bed %.1f m under the plan's at the most" % [on, ww_climb, ww_off])
		var ww_wet := 0
		for F_v: Variant in ((ww["laid"] as Dictionary).get("fields", []) as Array):
			var fc: Rect2 = _foot(wo, F_v as Dictionary)
			ww_wet += int(float(M.call("stream_d", fc.get_center())) < minf(fc.size.x, fc.size.y) * 0.5)
		ok("no plot of Wadi Winda's lies in it", ww_wet == 0, str(ww_wet))
	# no river reaches the ruin's floor (its wadis end at the ring of hills), and they still run outside it
	var hb: Dictionary = M.call("site_of", "hub01")
	var dry: float = (hb["rec"] as Dictionary)["dry_r"]
	var inside := 0
	var around := 0
	for W_v: Variant in (region.get("region_streams") as Array):
		for p_v: Variant in ((W_v as Dictionary)["pts"] as Array):
			var wd := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])).distance_to(hb["origin"])
			inside += int(wd < dry - 1.0)
			around += int(wd >= dry - 1.0 and wd < dry + 1500.0)
	ok("the ruin's floor is dry and the wadis reach its hills", inside == 0 and around > 20, "%d points inside, %d round it" % [inside, around])
	var es: Dictionary = M.call("site_of", "esper")
	ok("negative: ground 2 m off is caught", absf(_hs(es["origin"]) + 2.0 - float(es["lift"]) - float(M.call("_own_h", es, Vector2.ZERO))) > 0.3)

	# Mantis's lake is held in: no path over ground under its level from the shore to the sheet's edge
	var spill := _lake_spills(mn, 0.0)
	ok("Mantis's lake is held by its ground", spill == 0, "%d edge cells under water" % spill)
	ok("negative: 40 m more water spills", _lake_spills(mn, 40.0) > 0)
	# ... and its far bank is no ruled line: where the bank stands along the sheet's west side, from its own edge
	var lr: Array = (((mn["ground"] as RefCounted).get("meta") as Dictionary)["lake"] as Dictionary)["rect"]
	var lo := INF
	var hi := 0.0
	for k in range(60):
		var bz := lerpf(float(lr[1]) + 130.0, float(lr[3]) - 130.0, k / 59.0)
		var bx := 0.0
		while float(M.call("lake_in", float(lr[0]) + bx, bz, lr)) < 0.0 and bx < 120.0:
			bx += 1.0
		lo = minf(lo, bx)
		hi = maxf(hi, bx)
	ok("its west bank runs in bays and points", hi - lo > 25.0 and hi < 100.0, "%.0f to %.0f m in from the sheet's edge" % [lo, hi])

	# build them, and look at what stands
	for key: String in only:
		var t0 := Time.get_ticks_msec()
		M.call("mount_now", key)
		_built(M.call("site_of", key), Time.get_ticks_msec() - t0)
	_camps(camps)
	_one_each()
	if only.has("esper"):
		_sim()
	back_only = only
	_leave()


func _lake_spills(S: Dictionary, up: float) -> int:
	var lk: Dictionary = ((S["ground"] as RefCounted).get("meta") as Dictionary)["lake"]
	var r: Array = lk["rect"]
	var o: Vector2 = S["origin"]
	var lv := float(lk["level_m"]) + float(S["lift"]) + up
	var n := 0
	for k in range(0, 201):
		var f := k / 200.0
		for p: Vector2 in [Vector2(lerpf(r[0], r[2], f), r[1]), Vector2(lerpf(r[0], r[2], f), r[3]), Vector2(r[0], lerpf(r[1], r[3], f)), Vector2(r[2], lerpf(r[1], r[3], f))]:
			n += int(_hs(o + p) < lv)
	return n


func _built(S: Dictionary, ms: int) -> void:
	var key: String = S["key"]
	var nd := S["node"] as Node3D
	ok("%s: built" % key, nd != null, "%d ms" % ms)
	if nd == null:
		return
	var o: Vector2 = S["origin"]
	print("  ", key, " ", ((M.get("stats") as Dictionary)["built"] as Dictionary)[key], " ", S.get("materials", ""))
	if S["kind"] == "town":
		var lots: Array = (S["town"] as RefCounted).call("_plan_lots")
		var fl := [0, 0]
		var deep := 0
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			var y := float(L["y"]) + float(S["lift"])
			var g := _hs(o + Vector2(float(L["x"]), float(L["z"])))
			fl[0] += int(y > g + 0.05)
			fl[1] += int(y + 2.0 > g + 0.05)
			deep += int(g - y > 4.0)
		ok("%s: every building stands on the ground" % key, fl[0] == 0 and lots.size() > 20, "%d buildings, %d dug in over 4 m" % [lots.size(), deep])
		ok("negative: %s lifted 2 m floats" % key, fl[1] > lots.size() / 2)
		var ts: Dictionary = (S["town"] as RefCounted).get("stats")
		ok("%s: every building is its kit's" % key, int(ts["massing_lots"]) == 0 and int(ts["lots_placed"]) == lots.size(), "%d of %d, %d massing" % [int(ts["lots_placed"]), lots.size(), int(ts["massing_lots"])])
		if WORKS.has(key):
			var wk: Dictionary = ((M.get("stats") as Dictionary)["built"] as Dictionary)[key]["works"]
			var none: Array = (WORKS[key] as Array).filter(func(w: String) -> bool: return int(wk.get(w, 0)) <= 0)
			ok("%s: its own works stand" % key, none.is_empty(), "%s; missing %s" % [wk, none])
	else:
		var bad := 0
		var pcs: Array = (S["site"] as Dictionary).get("pieces", [])
		for p_v: Variant in pcs:
			var p: Dictionary = p_v
			bad += int(absf(_hs(o + Vector2(float(p["x"]), float(p["z"]))) - float(S["lift"]) - float(p["y"])) > 0.4)
		ok("%s: its pieces stand on its pad" % key, bad == 0, "%d of %d off" % [bad, pcs.size()])
		var gone := 0          # drawn parts that go at a distance and are not furniture: the HQ's walls did
		var far_n := 0
		for gi: Node in nd.find_children("*", "GeometryInstance3D", true, false):
			if (gi as GeometryInstance3D).visibility_range_end > 0.0:
				far_n += 1
				gone += 0 if str(gi.name).begins_with("furniture") else 1
		ok("%s: its buildings are drawn from afar" % key, gone == 0 and (key != "ranger_hq" or far_n > 20), "%d hidden, %d of furniture" % [gone, far_n - gone])
		ok("%s: it draws and it is solid" % key, nd.find_children("*", "GeometryInstance3D", true, false).size() > 20 and nd.get_node("SiteCollision").get_child_count() > 3)
	var labels := nd.find_children("*", "Label3D", true, false).size()
	ok("%s: no lettering on it" % key, labels == 0, str(labels))
	if key == "hub01":
		var named := nd.find_children("*[Hh]ub*", "", true, false).size() + int(str(nd.name).to_lower().contains("hub"))
		ok("the ruin is not named", str(S["name"]) == "" and named == 0, "%d nodes" % named)


## river points on the places' cut ground: (those over 5 m above the ground 6 m past the bed's own keep on either side, all).
## `up` lifts the line, for the negative
func _perched(up: float) -> Vector2i:
	var out := Vector2i.ZERO
	for W_v: Variant in (region.get("region_streams") as Array):
		var W: Dictionary = W_v
		var P: Array = W["pts"]
		for k in range(0, P.size() - 1, 2):
			var p := Vector2(float((P[k] as Array)[0]), float((P[k] as Array)[1]))
			var on := false
			for S_v: Variant in (M.get("sites") as Array):
				on = on or (((S_v as Dictionary)["cut"] as Dictionary)["box"] as Rect2).grow(60.0).has_point(p)
			if not on or not bool(region.call("river_in_bed", p.x, p.y)):
				continue
			var nx := (Vector2(float((P[k + 1] as Array)[0]), float((P[k + 1] as Array)[1])) - p).normalized().orthogonal()
			var side := float(region.call("riv_half_at", W, k, 0.0)) + 12.0
			out.y += 1
			out.x += int(_hs(p) + up - minf(_hs(p + nx * side), _hs(p - nx * side)) > 5.0)
	return out


## sections across the expansion's rivers near the start, the line moved `aside` metres: (those with both banks over it, all)
func _bedded(aside: float) -> Vector2i:
	var o: Vector2 = (M.call("site_of", "esper") as Dictionary)["origin"]
	var out := Vector2i.ZERO
	for W_v: Variant in (region.get("region_streams") as Array):
		var W: Dictionary = W_v
		if not str(W["id"]).begins_with("gxse.river."):
			continue
		var P: Array = W["pts"]
		for k in range(4, P.size() - 4, 6):
			var p := Vector2(float((P[k] as Array)[0]), float((P[k] as Array)[1]))
			if p.distance_to(o) > 9000.0:
				continue
			var q := Vector2(float((P[k + 1] as Array)[0]), float((P[k + 1] as Array)[1]))
			var nx := (q - p).normalized().orthogonal()
			var half := float(region.call("riv_half_at", W, k, 0.0))
			var h := _hs(p + nx * aside)
			out.y += 1
			out.x += int(minf(_hs(p + nx * (aside + half + 8.0)), _hs(p + nx * (aside - half - 8.0))) > h + 0.25)
	return out


## a camp's pieces by their reach: each clear of the others, and the layouts not one drawn many times
func _layouts(camps: Array) -> void:
	var clash: Array = []
	var laid := {}
	var wide := 0.0
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		var L: Dictionary = M.call("layout_of", str(C["kind"]), str(C["key"]))
		var its: Array = (L["setpieces"] as Array) + (L["kits"] as Array)
		for st_v: Variant in (L["stations"] as Array):
			its.append(["@" + str((st_v as Array)[0]), (st_v as Array)[1]])
		if L["beasts"] != Vector2.INF:
			its.append(["#beasts", L["beasts"]])
		var names: Array = its.map(func(it: Variant) -> String: return str((it as Array)[0]))
		if str(C["kind"]) != "bothy":
			laid[",".join(names)] = true
		for i in range(its.size()):
			var ri := float(M.call("_reach", str(names[i]).trim_suffix("__v0")))
			wide = maxf(wide, ((its[i] as Array)[1] as Vector2).length() + ri)
			for k in range(i):
				var gap := ((its[i] as Array)[1] as Vector2).distance_to((its[k] as Array)[1]) - ri - float(M.call("_reach", str(names[k]).trim_suffix("__v0")))
				if gap < 0.3:
					clash.append("%s %s/%s %.1f" % [C["key"], names[i], names[k], gap])
	ok("no two pieces of a camp touch", clash.is_empty(), "%s; the widest reaches %.1f m" % [clash.slice(0, 8), wide])
	ok("the 20 camps, wayhouses and the cairn are each their own", laid.size() == 20, str(laid.size()))
	ok("negative: the long shelter and the wagon tent as they stood do touch", Vector2(-9.0, 5.0).distance_to(Vector2(9.0, -6.0)) - float(M.call("_reach", "tn-black-l")) < 28.0)


func _camps(camps: Array) -> void:
	_layouts(camps)
	var short: Array = []
	var fl: Array = []
	var fl_neg := 0
	var t0 := Time.get_ticks_msec()
	for C_v: Variant in camps:
		var C: Dictionary = C_v
		M.call("mount_now", str(C["key"]))
		var nd := C["node"] as Node3D
		if nd == null or int(C["placed"]) < int(C["want"]):
			short.append(C["key"])
			continue
		for ch: Node in nd.get_children():
			if not (ch is Node3D) or ch is KratorCaravanSpawner:
				continue
			var p := nd.position + (ch as Node3D).position
			var up := p.y - _hs(Vector2(p.x, p.z))
			if up > 0.35 or up < -3.0:
				fl.append("%s/%s %.1f" % [C["key"], ch.name, up])
			fl_neg += int(up + 4.0 > 0.35)
	ok("every camp is whole", short.is_empty(), "%s in %d ms" % [short, Time.get_ticks_msec() - t0])
	ok("every camp piece sits on the ground", fl.is_empty(), str(fl.slice(0, 12)))
	ok("negative: camps lifted 4 m float", fl_neg > 60)


func _one_each() -> void:
	var bs: Node = scene.get("bowl_se_sites")
	var look := (bs.get("looks") as Dictionary).get("mantis") as Node3D if bs != null else null
	ok("one Mantis: the station leaves the houses to the town", look != null and bool(look.get_meta("town_built", false)))
	for r_v: Variant in ((bs.get("records") as Array) if bs != null else []):
		if str((r_v as Dictionary)["station"]) == "mantis":
			ok("the station keeps its trees and beasts", int(((r_v as Dictionary)["stats"] as Dictionary).get("trees_placed", 0)) > 20 and int(((r_v as Dictionary)["stats"] as Dictionary).get("compounds_placed", 9)) <= 1, str((r_v as Dictionary)["stats"]).left(240))


func _sim() -> void:
	var sim := M.get("sim") as Node3D
	ok("Esper's sim is up", sim != null, "%s ms" % str((M.get("stats") as Dictionary).get("sim_ms")))
	if sim == null:
		return
	var S: Dictionary = M.call("site_of", "esper")
	var q: Vector2 = M.get("qaht")
	var rc: Vector2 = sim.get("raid_camp")
	ok("one Bani Qaht: the band's camp is at its pin", ((S["origin"] as Vector2) + rc).distance_to(q) < 1.0 and sim.find_children("RaidCamp", "", true, false).size() == 1)
	var fire := sim.get_node("RaidCamp").get_child(0) as Node3D
	var at := (S["node"] as Node3D).position + fire.position
	ok("the band's tents stand on the drawn ground", absf(at.y - _hs(Vector2(at.x, at.z))) < 0.3, "%.2f m" % (at.y - _hs(Vector2(at.x, at.z))))
	sim.call("reset_ledger")
	var day: float = floorf(float(sim.get("clock_min")) / 1440.0)
	var hour: float = fposmod(float(sim.get("clock_min")) / 60.0, 24.0)
	var acts := {}
	var cam: Vector3 = (S["node"] as Node3D).global_position + Vector3(0, 40, 0)
	var t0 := Time.get_ticks_msec()
	var c0: float = sim.get("clock_min")
	for k in range(24 * 12):
		hour += 1.0 / 12.0
		if hour >= 24.0:
			hour -= 24.0
			day += 1.0
		M.call("tick", 0.05, day, hour, cam)
		if k % 24 == 0:
			for c_v: Variant in (sim.get("citizens") as Array):
				acts[str((c_v as Dictionary)["act"])] = int(acts.get(str((c_v as Dictionary)["act"]), 0)) + 1
	ok("a day passes in Esper", absf(float(sim.get("clock_min")) - c0 - 1440.0) < 10.0, "%.0f min in %d ms" % [float(sim.get("clock_min")) - c0, Time.get_ticks_msec() - t0])
	ok("its people sleep, eat and work", int(acts.get("SLEEP", 0)) > 0 and int(acts.get("EAT", 0)) > 0 and int(acts.get("WORK", 0)) > 0, str(acts))
	_ledger(sim, "over the day")
	var W: RefCounted = S["ground"]
	var off_g := 0
	var seen := 0
	for c_v: Variant in (sim.get("citizens") as Array):
		var cp: Dictionary = sim.call("citizen_pos", c_v)
		var p: Vector2 = cp["pos"]
		seen += 1
		off_g += int(absf(float(W.call("height_at", p.x, p.y)) + float(S["lift"]) - _hs((S["origin"] as Vector2) + p)) > 0.01)
	ok("its people walk the drawn ground", seen > 100 and off_g == 0, "%d people" % seen)


func _ledger(sim: Node, when: String) -> void:
	var L: Dictionary = sim.call("get_ledger_report")
	ok("Esper's books close %s" % when, bool(L.get("ok", false)) and absf(float(L.get("max_abs_residual", 1.0))) < 1e-3, "goods %s money %s" % [L.get("max_abs_residual"), L.get("money_residual")])


func _leave() -> void:
	sim_before = M.get("sim")
	var far := Vector3(0, 60000, 0)
	M.call("update", far)
	var left: Array = []
	for S_v: Variant in (M.get("sites") as Array):
		var S: Dictionary = S_v
		if S["node"] != null and not (S["key"] == "esper" and bool(S["asleep"]) and not (S["node"] as Node3D).visible):
			left.append(S["key"])
	for C_v: Variant in (M.get("camps") as Array):
		var at := (M.get("holder") as Node3D).global_transform * Vector3(((C_v as Dictionary)["at"] as Vector2).x, 0, ((C_v as Dictionary)["at"] as Vector2).y)
		if (C_v as Dictionary)["node"] != null and Vector2(at.x, at.z).length() > 2300.0:
			left.append((C_v as Dictionary)["key"])
	ok("out of range every place is freed, Esper asleep", left.is_empty(), str(left))
	var es3: Dictionary = M.call("site_of", "esper")
	if es3["node"] != null and bool(es3["asleep"]):      # a picture run calls mount_now, never update: it wakes the town too
		M.call("mount_now", "esper")
		ok("mount_now wakes Esper", not bool(es3["asleep"]) and (es3["node"] as Node3D).visible)
		M.call("_wake", es3, false)


## back near one: built again on its worker, a step a frame
func _back_begin() -> void:
	ok("the freed places are gone", (M.get("holder") as Node3D).find_children("Placed_*", "Node3D", false, false).all(func(n: Node) -> bool: return n.name == "Placed_esper"),
			str((M.get("holder") as Node3D).find_children("Placed_*", "Node3D", false, false).map(func(n: Node) -> String: return str(n.name))))
	back_key = "ranger_hq" if back_only.has("ranger_hq") else str(back_only[0])
	if back_only.has("esper"):
		back_key = "esper"
	back_t0 = Time.get_ticks_msec()
	back_last = back_t0


func _back_step() -> bool:
	var now := Time.get_ticks_msec()
	back_worst = maxi(back_worst, now - back_last)
	back_last = now
	back_frames += 1
	var S: Dictionary = M.call("site_of", back_key)
	var xf: Transform3D = (M.get("holder") as Node3D).global_transform * (S["xf"] as Transform3D)
	var near := xf * Vector3((S["centre"] as Vector2).x, 60.0, (S["centre"] as Vector2).y)
	# headless the worker is answered once a frame, not by the pump (krator/kworkers.gd): a big town takes longer
	var limit := 600000 if DisplayServer.get_name() == "headless" else 120000
	M.call("update", near)
	if (S["node"] == null or bool(S["asleep"])) and Time.get_ticks_msec() - back_t0 < limit:
		return false
	ok("back in range %s stands again" % back_key, S["node"] != null and (S["node"] as Node3D).visible,
			"%d ms, %d frames, the longest %d ms" % [Time.get_ticks_msec() - back_t0, back_frames, back_worst])
	var sim: Variant = M.get("sim")
	if back_key == "esper" and sim != null:
		ok("Esper wakes with the same sim", sim == sim_before and is_instance_valid(sim))
		var cm: float = (sim as Node).get("clock_min")
		M.call("tick", 0.05, floorf(cm / 1440.0) + 2.0, 9.0, near)
		ok("and catches up with the clock", float((sim as Node).get("clock_min")) > cm + 1000.0)
		_ledger(sim as Node, "after its sleep")
	return true
