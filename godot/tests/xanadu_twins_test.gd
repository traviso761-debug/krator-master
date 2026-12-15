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
const SEAT_TOL := 1.6                       # a seated element's base within this of the drawn ground under it (m)
const SEAT_EXEMPT := {}                     # station -> why its elements stand off the surface (filled from the run's notes)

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
	for sid: String in TWINS_PINS:
		if not st.has(sid):
			continue
		var dr: Array = (st[sid] as Dictionary)["drawn"]
		var p: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		var e: float = (tw.call("real_px", p.x, p.y) as Vector2).distance_to(TWINS_PINS[sid])
		if e > worst:
			worst = e
			worst_sid = sid
	ok("the inverse map lands every Twins station on its page's pin", worst < 0.05, "worst %.3f px at %s" % [worst, worst_sid])
	var dr0: Array = (st["route-b-brazier"] as Dictionary)["drawn"]
	var p0: Vector2 = region.call("sphere_to_scene", float(dr0[0]) + 400.0, float(dr0[1]))
	ok("  negative: 400 m (drawn) off the Brazier lands off its pin", (tw.call("real_px", p0.x, p0.y) as Vector2).distance_to(TWINS_PINS["route-b-brazier"]) > 0.15)

	# 2. the height: relief on minus relief off is the relief's own offset, computed here from catch_bowl_relief itself
	var pts: Array = []
	var peak := 0.0
	var nz_in := 0
	for j: int in 60:
		for i: int in 60:
			var x := box.position.x + (float(i) + 0.5) / 60.0 * box.size.x
			var z := box.position.y + (float(j) + 0.5) / 60.0 * box.size.y
			var q: Vector2 = tw.call("real_px", x, z)
			var r := float(relief.call("at", (q.x - CB_BOX.x) * cb_m, (q.y - CB_BOX.y) * cb_m)) / vdiv
			peak = maxf(peak, r)
			if r > 0.01:
				nz_in += 1
			if r > 8.0 and pts.size() < 160 and (i + j) % 3 == 0:
				pts.append([x, z, r, q])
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
		var q: Vector2 = pt[3]
		var r2 := float(relief.call("at", (q.x - CB_BOX.x) * cb_m + 1000.0, (q.y - CB_BOX.y) * cb_m)) / vdiv
		if absf((float(h_on[n]) - float(h_off[n])) - r2) < 0.05:
			shifted_good += 1
	var frac := float(good) / maxf(1.0, float(pts.size()))
	ok("the open world's height is its own plus catch_bowl_relief's over the Twins", pts.size() > 40 and frac > 0.95,
		"%d of %d points within 5 cm (worst %.2f m: a river's or a place's ground may take a few)" % [good, pts.size(), worst_d])
	ok("  negative: the relief read 1 km off disagrees", float(shifted_good) / maxf(1.0, float(pts.size())) < 0.5,
		"%d of %d agree" % [shifted_good, pts.size()])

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
	var stop_max := 0.0
	var stop_sid := ""
	for sid: String in st:
		var dr: Array = (st[sid] as Dictionary)["drawn"]
		var p: Vector2 = region.call("sphere_to_scene", float(dr[0]), float(dr[1]))
		var o := absf(float(tw.call("offset_at", p.x, p.y)))
		if o > stop_max:
			stop_max = o
			stop_sid = sid
	ok("the routes and stops keep the model's height (offset ~0 at every Twins station)", stop_max < 0.5, "max %.2f m at %s" % [stop_max, stop_sid])

	# 5. the stations: placed, and their elements on the drawn ground
	var placed: Dictionary = ts.get("placed")
	ok("every Twins and Catch station is placed", int(placed.get("stations", 0)) == 21 and (ts.get("missing") as Array).is_empty(),
		"%s, missing %s" % [str(placed), str(ts.get("missing"))])
	var els: Array = ts.call("elements")
	var bad := []
	var n_seat := 0
	var lifted_caught := 0
	for e: Array in els:
		var sid: String = e[0]
		if SEAT_EXEMPT.has(sid):
			continue
		var look: Node3D = e[3]
		var nd := _find(look, str(e[1]))
		if nd == null:
			continue
		var q: Vector3 = (ts as Node3D).to_local(nd.global_position)
		var g := float(region.call("height_at", q.x, q.z))
		n_seat += 1
		if absf(q.y - g) > SEAT_TOL:
			bad.append("%s/%s %+.1f" % [sid, e[1], q.y - g])
		if absf(q.y + 3.0 - g) > SEAT_TOL:
			lifted_caught += 1
	ok("every station element stands on the drawn ground", n_seat > 20 and bad.is_empty(), "%d elements, off: %s" % [n_seat, str(bad.slice(0, 12))])
	ok("  negative: each lifted 3 m is caught", lifted_caught == n_seat, "%d of %d" % [lifted_caught, n_seat])
	for nt: Variant in ts.get("notes"):
		print("  note: ", nt)


func _find(look: Node3D, nm: String) -> Node3D:
	for root_nm: String in ["TwinsTwoHornsGuidePathsPass", "CatchOasesAndCaravansPass"]:
		var r := look.get_node_or_null(root_nm)
		if r != null and r.get_node_or_null(nm) != null:
			return r.get_node(nm) as Node3D
	return null
