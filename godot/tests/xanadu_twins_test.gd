extends SceneTree
## THE CATCH-BOWL TWINS IN THE OPEN WORLD (xanadu/xa_twins.gd, xa_twins_sites.gd): the Twins' 500 m relief
## (catch_bowl_relief.gd) on the drawn Xanadu sphere's ground, and the Catch's and the Twins' stations built by their own
## builders on their sites. Headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_twins_test.gd '--' --drawn --no-grass
## Checks, each with a negative:
##   - the inverse map lands each Twins station's drawn point on its page's 5.1 pin (negative: 400 m off lands > 0.15 px off)
##   - the open world's height over the Twins is its height without the relief plus the relief's (catch_bowl_relief.at at the
##     point's Catch-Bowl metres, / sqrt(k)), computed here from the relief itself (negative: read 1 km off it disagrees)
##   - the range stands: the relief's highest offset is tens of drawn metres, and none of it outside the Twins' box (the
##     Catch's floor at Kolli, 3 km past the box) (negative: inside, the offsets are not all zero)
##   - the routes and the stops keep the model's height: the offset is ~0 at every Twins station's drawn point
##   - every station is placed (21) and none missing; every set piece, cargo stage and hero rig stands on the drawn ground
##     (negative: the same element lifted 3 m is caught)

const CB_BOX := Vector2(913.0, 1042.0)    # the Catch-Bowl data's box corner (5.1 px; res://data/catch-bowl/meta.json box_px)
const TWINS_PINS := {                       # the Twins' pages' 5.1 pins (bake_biome_mask.py _TW_PAGE)
	"route-a-choke-portal": Vector2(980, 1467), "route-b-catch-lookout": Vector2(1056, 1462), "route-b-brazier": Vector2(1016, 1479),
	"erebus-rime-twin": Vector2(1042, 1498), "shroud-vale": Vector2(968, 1442), "trap-red-cistern": Vector2(992, 1465)}
const CARAVAN_TOL := 1.6                    # a caravan's track is laid on the ground every 6 m: so far from it in between
const SEAT_TOL := 1.6                       # a seated element's base within this of the drawn ground under it (m)
const ON_DECK := {                          # station/element -> the set piece (name contains) whose deck it stands on
	"trap-red-cistern/TradeCargoStage": "RedCisternAmbushCourt"}
const SEAT_EXEMPT := {                      # station (or station/element) -> why it stands under the surface, in Tube A1 (a1_e)
	"route-a-first-breath/Setpiece_Twins_SkylightBreakdownLadder": "enclosed inside Tube A1 East (a1_e) First Breath skylight shaft (cav_xanadu_nw_summit; verified by xanadu_twins_tubes_test.gd)",
	"route-a-tally-hall": "enclosed inside Tube A1 East (a1_e) Hall of the Tally-Marks vault (verified by xanadu_twins_tubes_test.gd)"}

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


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
	if frame < 3:
		return false
	var ts: Node = scene.get("twins_sites")
	if (ts == null or (ts.get("records") as Array).is_empty()) and frame < 600:
		return false
	_audit(ts)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _audit(ts: Node) -> void:
	var region: RefCounted = scene.get("region")
	var tw: RefCounted = scene.get("twins_relief")
	ok("the Twins' relief is built (run with '--' --drawn --no-grass)", region != null and tw != null, str(scene.get("metrics").get("twins_relief") if scene.get("metrics") is Dictionary else ""))
	if region == null or tw == null:
		return
	var relief: RefCounted = tw.get("relief")
	var cb_m: float = tw.get("cb_m")
	var vdiv: float = tw.get("v_div")
	var box: Rect2 = tw.get("box")
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-sphere/biomes/twins.json"))
	var st: Dictionary = doc["stations"]

	# 1. the inverse map: each station's drawn point back on its pin
	var worst := 0.0
	var worst_sid := ""
	# each station's own 5.1 point (its page's pin plus its box's centre, bake_biome_mask.py _page_station), not the page's pin
	for sid: String in st:
		var sd: Dictionary = st[sid]
		var dr: Array = sd["drawn"]
		var pp: Array = sd["px"]
		var p: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		var e: float = (tw.call("real_px", p.x, p.y) as Vector2).distance_to(Vector2(float(pp[0]), float(pp[1])))
		if e > worst:
			worst = e
			worst_sid = sid
	ok("the inverse map lands every Twins station on its page's pin", worst < 0.05, "worst %.3f px at %s" % [worst, worst_sid])
	var dr0: Array = (st["route-b-brazier"] as Dictionary)["drawn"]
	var p0: Vector2 = region.call("sphere_to_scene", float(dr0[0]) + 400.0, float(dr0[1]))
	var pb: Array = (st["route-b-brazier"] as Dictionary)["px"]
	ok("  negative: 400 m (drawn) off the Brazier lands off its pin", (tw.call("real_px", p0.x, p0.y) as Vector2).distance_to(Vector2(float(pb[0]), float(pb[1]))) > 0.15)

	# 2. the height: relief on minus relief off is the Twins' offset (xa_twins.gd offset_at: the relief's broad part at the
	# drawn world's height scale, its detail at the ground's own); the broad part checked here against catch_bowl_relief
	# itself, and the detail's slopes kept real (the needles the whole relief / sqrt(K) stood up, the first GPU shots)
	var pts: Array = []
	var peak := 0.0
	var nz_in := 0
	for j: int in 60:
		for i: int in 60:
			var x := box.position.x + (float(i) + 0.5) / 60.0 * box.size.x
			var z := box.position.y + (float(j) + 0.5) / 60.0 * box.size.y
			var r := float(tw.call("offset_at", x, z))
			peak = maxf(peak, r)
			if absf(r) > 0.01:
				nz_in += 1
			if absf(r) > 8.0 and pts.size() < 160 and (i + j) % 3 == 0:
				pts.append([x, z, r])
	ok("the range stands: the relief's highest offset is tens of drawn metres", peak > 40.0, "peak %.1f m, %d of 3600 samples raised" % [peak, nz_in])
	var h_on: Array = []
	for pt: Array in pts:
		h_on.append(float(region.call("height_at", pt[0], pt[1])))
	region.set("twins", null)
	var h_off: Array = []
	for pt: Array in pts:
		h_off.append(float(region.call("height_at", pt[0], pt[1])))
	region.set("twins", tw)
	var good := 0
	var shifted_good := 0
	var worst_d := 0.0
	for n: int in pts.size():
		var pt: Array = pts[n]
		var d := absf((float(h_on[n]) - float(h_off[n])) - float(pt[2]))
		worst_d = maxf(worst_d, d)
		if d < 0.05:
			good += 1
		var r2 := float(tw.call("offset_at", float(pt[0]) + 1000.0, float(pt[1])))
		if absf((float(h_on[n]) - float(h_off[n])) - r2) < 0.05:
			shifted_good += 1
	var frac := float(good) / maxf(1.0, float(pts.size()))
	ok("the open world's height is its own plus the Twins' offset", pts.size() > 40 and frac > 0.95,
		"%d of %d points within 5 cm (worst %.2f m: a river's or a place's ground may take a few)" % [good, pts.size(), worst_d])
	ok("  negative: the offset read 1 km off disagrees", float(shifted_good) / maxf(1.0, float(pts.size())) < 0.5,
		"%d of %d agree" % [shifted_good, pts.size()])
	# the broad part is catch_bowl_relief's own: at the highest offsets (the cones), the offset is the relief's 3 km box mean
	# over sqrt(K), within 25% (the detail adds its 1/K share, the blur is three passes, not one box)
	var tops: Array = pts.duplicate()
	tops.sort_custom(func(a: Array, b: Array) -> bool: return float(a[2]) > float(b[2]))
	var agree := 0
	var n_top := mini(tops.size(), 12)
	var worst_rel := 0.0
	for n: int in n_top:
		var q: Vector2 = tw.call("real_px", tops[n][0], tops[n][1])
		var cx := (q.x - CB_BOX.x) * cb_m
		var cz := (q.y - CB_BOX.y) * cb_m
		var acc := 0.0
		var cnt := 0
		for dz: int in range(-6, 7):
			for dx: int in range(-6, 7):
				acc += float(relief.call("at", cx + float(dx) * 500.0, cz + float(dz) * 500.0))
				cnt += 1
		var want := acc / float(cnt) / vdiv
		var rel := absf(float(tops[n][2]) - want) / maxf(absf(want), 1.0)
		worst_rel = maxf(worst_rel, rel)
		if rel < 0.25:
			agree += 1
	ok("the cones' offset is catch_bowl_relief's broad height over sqrt(K)", n_top >= 8 and agree == n_top,
		"%d of %d within 25%% (worst %.0f%%)" % [agree, n_top, worst_rel * 100.0])
	# the slopes: the steepest the offset adds on a 10 m (drawn) grid round the cones, against the whole relief / sqrt(K)
	var steep_off := 0.0
	var steep_whole := 0.0
	for n: int in mini(tops.size(), 4):
		var c := Vector2(float(tops[n][0]), float(tops[n][1]))
		for dz: int in range(-20, 20):
			for dx: int in range(-20, 20):
				var a := c + Vector2(float(dx), float(dz)) * 10.0
				var o0 := float(tw.call("offset_at", a.x, a.y))
				var o1 := float(tw.call("offset_at", a.x + 10.0, a.y))
				steep_off = maxf(steep_off, rad_to_deg(atan(absf(o1 - o0) / 10.0)))
				var w0 := float(tw.call("real_offset_at", a.x, a.y)) / vdiv
				var w1 := float(tw.call("real_offset_at", a.x + 10.0, a.y)) / vdiv
				steep_whole = maxf(steep_whole, rad_to_deg(atan(absf(w1 - w0) / 10.0)))
	ok("the range's added slopes stay under 70 degrees (no needles)", steep_off < 70.0, "steepest %.0f deg" % steep_off)
	ok("  negative: the whole relief over sqrt(K) is needles past 70 degrees", steep_whole > 70.0, "steepest %.0f deg" % steep_whole)
	# 3. none outside the Twins
	var outside := []
	var catch_doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/xanadu-sphere/biomes/the_catch.json"))
	var kd: Array = ((catch_doc["stations"] as Dictionary)["kolli"] as Dictionary)["drawn"]
	var kp: Vector2 = region.call("sphere_to_scene", float(kd[0]), float(kd[1]))
	outside.append(kp)
	outside.append(Vector2(box.end.x + 3000.0, box.get_center().y))
	outside.append(Vector2(box.get_center().x, box.position.y - 3000.0))
	var out_max := 0.0
	for p: Vector2 in outside:
		out_max = maxf(out_max, absf(float(tw.call("offset_at", p.x, p.y))))
	ok("no relief outside the Twins (Kolli on the Catch's floor, 3 km past the box)", out_max == 0.0, "max %.3f m" % out_max)
	ok("  negative: inside the box the offsets are not all zero", nz_in > 100)

	# 4. the routes and stops keep the model's height
	# Route A runs underground (tube A1): catch_bowl_relief keeps no line over it, so its three stops (the portal, the first
	# breath, the Tally Hall) stand on the raised range by design. Their pages' ground is laid round them on the raised ground
	# instead (xa_twins_sites.gd lay_grounds, dy from the relieved height): checked here, and their seating in section 5
	var stop_max := 0.0
	var stop_sid := ""
	var raised := []
	var unlaid := []
	var range_own := []
	var shapes: Dictionary = ts.get("shapes")
	for sid: String in st:
		var dr: Array = (st[sid] as Dictionary)["drawn"]
		var p: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		var o := absf(float(tw.call("offset_at", p.x, p.y)))
		if sid.begins_with("route-a-") and sid != "route-a-north-arch":
			raised.append("%s %.0f m" % [sid, o])
			if not shapes.has(sid):
				unlaid.append(sid)
			continue
		if not (sid.begins_with("route-b-") or sid == "route-a-north-arch"):
			# the traps and the Rime Twin are the range's own features (Trap F1 is a vale the relief digs, the Red Cistern a
			# sump on the NW cone's flank, the Rime Twin on the SE cone): their builders seat on the relieved ground
			range_own.append("%s %+.0f m" % [sid, float(tw.call("offset_at", p.x, p.y))])
			continue
		if o > stop_max:
			stop_max = o
			stop_sid = sid
	ok("Route B and the north arch keep the model's height (offset ~0 at each of their stops)", stop_max < 0.5,
		"max %.2f m at %s; raised by design over tube A1: %s; the range's own: %s" % [stop_max, stop_sid, str(raised), str(range_own)])
	ok("  Route A's stops over the tube have their pages' ground laid on the raised range", raised.size() == 3 and unlaid.is_empty(),
		"unlaid %s" % str(unlaid))
	var o_neg := 0.0
	for sid: String in ["route-a-choke-portal", "route-a-first-breath"]:
		var dr: Array = (st[sid] as Dictionary)["drawn"]
		var p: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		o_neg = maxf(o_neg, absf(float(tw.call("offset_at", p.x, p.y))))
	ok("  negative: the keep check would catch a raised stop (Route A's are)", o_neg > 0.5, "%.1f m" % o_neg)

	# 5. the stations: placed, and their elements on the drawn ground
	var placed: Dictionary = ts.get("placed")
	ok("every Twins and Catch station is placed", int(placed.get("stations", 0)) == 21 and (ts.get("missing") as Array).is_empty(),
		"%s, missing %s" % [str(placed), str(ts.get("missing"))])
	var els: Array = ts.call("elements")
	var bad := []
	var n_seat := 0
	var lifted_caught := 0
	var uncaught := []
	var n_hall := 0
	var hall_under := 0
	for e: Array in els:
		var sid: String = e[0]
		var look: Node3D = e[3]
		var nd := _find(look, str(e[1]))
		if nd == null:
			continue
		var q: Vector3 = (ts as Node3D).to_local(nd.global_position)
		if SEAT_EXEMPT.has(sid) or SEAT_EXEMPT.has(sid + "/" + str(e[1])):
			n_hall += 1
			if q.y < float(region.call("height_at", q.x, q.z)) - 5.0:
				hall_under += 1
			continue
		var g := float(region.call("height_at", q.x, q.z))
		if str(e[1]).begins_with("TradeCargoStage"):
			# the builder seats a pallet on its lowest corner 1.4 m out, at most 2.6 m under its centre
			# (ctb_caravans_and_fauna.gd _min_corner_y): the same rule here
			var hmin := g
			for co: Vector2 in [Vector2(-1.4, -1.4), Vector2(1.4, -1.4), Vector2(-1.4, 1.4), Vector2(1.4, 1.4)]:
				hmin = minf(hmin, float(region.call("height_at", q.x + co.x, q.z + co.y)))
			g = maxf(hmin, g - 2.6)
		elif str(e[1]).begins_with("Setpiece_") and absf(q.y - g) > SEAT_TOL and look.get("_living") != null:
			# a set piece: seated over its whole footprint (place_setpiece, the 2026-12-14 quality pass), a third of the way up
			# the footprint's fall, at most 1.1 m under its highest ground, less 0.1, a plinth under it: the same rule here,
			# on the builder's own footprint (its cache, by the piece's name)
			var rn := str(e[1]).trim_prefix("Setpiece_")
			var fp: AABB = (look.get("_living") as Object).call("_setpiece_footprint", rn, nd)
			var bs := nd.transform.basis
			var lo := INF
			var hi := -INF
			for iz: int in 5:
				for ix: int in 5:
					var wp := bs * Vector3(fp.position.x + fp.size.x * float(ix) / 4.0, 0.0, fp.position.z + fp.size.z * float(iz) / 4.0)
					var hh := float(region.call("height_at", q.x + wp.x, q.z + wp.z))
					lo = minf(lo, hh)
					hi = maxf(hi, hh)
			if is_finite(lo):
				g = maxf(lo + 0.30 * (hi - lo), hi - 1.10) - 0.10
		elif nd is KratorHeroStationRig and absf(q.y - g) > SEAT_TOL:
			# a hero rig: its lowest corner 2.2 m out, at most 2.6 m under its centre, less 0.06 (place_hero_station)
			var hmin2 := g
			for co: Vector2 in [Vector2(-2.2, -2.2), Vector2(2.2, -2.2), Vector2(-2.2, 2.2), Vector2(2.2, 2.2)]:
				hmin2 = minf(hmin2, float(region.call("height_at", q.x + co.x, q.z + co.y)))
			g = maxf(hmin2, g - 2.6) - 0.06
		if ON_DECK.has(sid + "/" + str(e[1])):
			# set on a deck the builder raised (its page's exact height): seated on that deck, not on the ground
			var deck := _find_part(look, str(ON_DECK[sid + "/" + str(e[1])]))
			if deck != null:
				g = (ts as Node3D).to_local(deck.global_position).y
		n_seat += 1
		if absf(q.y - g) > SEAT_TOL:
			bad.append("%s/%s %+.1f" % [sid, e[1], q.y - g])
		if absf(q.y + 4.0 - g) > SEAT_TOL:
			lifted_caught += 1
		else:
			uncaught.append("%s/%s" % [sid, e[1]])
	ok("every station element stands on the drawn ground", n_seat > 20 and bad.is_empty(), "%d elements, off: %s" % [n_seat, str(bad.slice(0, 12))])
	ok("  negative: each lifted 4 m (past the tolerance either side) is caught", lifted_caught == n_seat, "%d of %d, missed %s" % [lifted_caught, n_seat, str(uncaught)])
	ok("the Tally Hall's pieces and the skylight ladder stand inside the range, under the drawn ground (Tube A1)", n_hall > 0 and hall_under == n_hall,
		"%d of %d under" % [hall_under, n_hall])
	# the stations' caravans walk at their stations (2026-12-29: their tracks, laid in the station's frame, were read in the world's)
	var wide: Array = []
	var n_walk := 0
	var n_far := 0
	for sid: String in (ts.get("looks") as Dictionary).keys():
		var look_c: Node3D = ts.get("looks")[sid]
		if look_c.get("_living") == null:
			continue
		var g_box: Vector4 = look_c.get_meta("gate_box") if look_c.has_meta("gate_box") else Vector4(-900.0, -900.0, 900.0, 900.0)
		for nd: Node3D in (look_c.get("_living") as Object).call("caravan_nodes"):
			var in_look := look_c.to_local(nd.global_position)
			var q: Vector3 = (ts as Node3D).to_local(nd.global_position)
			n_walk += 1
			if in_look.x < g_box.x - 40.0 or in_look.x > g_box.z + 40.0 or in_look.z < g_box.y - 40.0 or in_look.z > g_box.w + 40.0:
				wide.append("%s/%s %.0f m off" % [sid, nd.name, Vector2(in_look.x, in_look.z).length()])
			elif absf(q.y - maxf(float(region.call("height_at", q.x, q.z)), _water_y(region, q))) > CARAVAN_TOL and not SEAT_EXEMPT.has(sid):
				wide.append("%s/%s %+.1f m" % [sid, nd.name, q.y - float(region.call("height_at", q.x, q.z))])
			# (as they were: what is their place in the station taken for a place in the world)
			var was: Vector3 = look_c.to_local(in_look)
			n_far += int(was.x < g_box.x - 40.0 or was.x > g_box.z + 40.0 or was.z < g_box.y - 40.0 or was.z > g_box.w + 40.0)
	if n_walk == 0:
		print("  note: no caravan is drawn: the animals' pack is not here (git lfs pull --include=\"godot/data/vehicles/*\")")
	else:
		ok("the stations' caravans walk on their stations' ground", wide.is_empty(), "%d beasts, carts and leaders, off: %s" % [n_walk, str(wide.slice(0, 12))])
		ok("  negative: their places taken for the world's are off", n_far == n_walk, "%d of %d" % [n_far, n_walk])
	for nt: Variant in ts.get("notes"):
		print("  note: ", nt)


## the water a station's caravan wades through: its lake's level, or none
func _water_y(region: RefCounted, q: Vector3) -> float:
	var L: Dictionary = region.call("lake_at", q.x, q.z)
	return float(L["level"]) if not L.is_empty() else -INF


func _find(look: Node3D, nm: String) -> Node3D:
	for root_nm: String in ["TwinsTwoHornsGuidePathsPass", "CatchOasesAndCaravansPass"]:
		var r := look.get_node_or_null(root_nm)
		if r != null and r.get_node_or_null(nm) != null:
			return r.get_node(nm) as Node3D
	return null


func _find_part(look: Node3D, part: String) -> Node3D:
	for root_nm: String in ["TwinsTwoHornsGuidePathsPass", "CatchOasesAndCaravansPass"]:
		var r := look.get_node_or_null(root_nm)
		if r == null:
			continue
		for ch: Node in r.get_children():
			if ch is Node3D and str(ch.name).contains(part):
				return ch as Node3D
	return null
