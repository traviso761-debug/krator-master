extends SceneTree
## THE NEAREST WATER COMES FIRST (krator/eh_region_ground.gd _update_water and _scan_water, krator/xa_region_ground.gd _lake_rank): after a jump the lakes
## and streams are laid a few milliseconds' worth a frame, and the one beside the eye must be among the first few and not the thousandth:
##   godot --headless --path godot --script res://tests/xanadu_water_first_test.gd
## The region here is the game's own script with a list of made-up lakes and streams and nothing drawn, each lake two milliseconds' work: what is judged is
## the order, the few a frame, and that all of it comes in the end.

const N := 400
const HERE := Vector2(3000.0, -2000.0)
const WORK_US := 2000


class Reg extends "res://krator/xa_region_ground.gd":
	var laid: Array[String] = []
	var laid_s: Array[String] = []

	func _lake(parent: Node3D, L: Dictionary) -> void:
		var n := Node3D.new()
		parent.add_child(n)
		laid.append(str(L["id"]))
		OS.delay_usec(WORK_US)

	func stream_runs(_S: Dictionary) -> Array:
		return []

	func _stream_extras(_holder: Node3D, S: Dictionary) -> void:
		laid_s.append(str(S["id"]))

	func _site_at(_x: float, _z: float) -> Array:
		return []


var fails := 0
var passes := 0


func ok(name: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", name, ("  (" + detail + ")") if detail != "" else ""])


func _lakes(R: Reg) -> void:
	# lakes on a spiral about the eye, the nearest of them last in the list; one of ten rows whose first row lies 9 km off and whose sixth is the eye's
	for k in N:
		var at := HERE + Vector2.from_angle(float(k) * 2.4) * (13000.0 - 12800.0 * float(k) / float(N - 1))
		R.region_lakes.append({"id": "l.%d" % k, "x": at.x, "z": at.y})
	var rows: Array = []
	for r in 10:
		var x0 := HERE.x - 9000.0 + 1650.0 * float(r)
		var L := {"id": "xd.lake.7.%d" % r, "model_lake": true, "x": x0 + 800.0, "z": HERE.y, "box": [x0, HERE.y - 50.0, x0 + 1650.0, HERE.y + 50.0]}
		rows.append(L)
		R.region_lakes.append(L)
		R._sheet_of[str(L["id"])] = "xd.lake.7"
	R._sheet_rows["xd.lake.7"] = rows
	for k in 60:
		var c := HERE + Vector2.from_angle(float(k) * 1.7) * (5900.0 - 5800.0 * float(k) / 59.0)
		R.region_streams.append({"id": "s.%d" % k, "box": [c.x - 5.0, c.y - 5.0, c.x + 5.0, c.y + 5.0], "w": 4.0})


## a region set down at HERE and its water laid: the rounds it took, and the most lakes laid in one
func _run(R: Reg) -> Vector2i:
	R.water_node = Node3D.new()
	root.add_child(R.water_node)
	R.ready_once = true
	_lakes(R)
	var n := 0
	var most := 0
	while n < 2000 and not R.water_done():
		n += 1
		var had := R.laid.size()
		R._update_water(Vector3(HERE.x, 0.0, HERE.y))
		most = maxi(most, R.laid.size() - had)
	return Vector2i(n, most)


func _off(R: Reg, id: String) -> float:
	for L: Dictionary in R.region_lakes:
		if str(L["id"]) == id:
			return Vector2(float(L["x"]), float(L["z"])).distance_to(HERE)
	return INF


func _initialize() -> void:
	var R := Reg.new()
	ok("no water is done before it is looked up", not R.water_done())
	var run := _run(R)
	var n := run.x
	ok("all the water within reach comes, and once each", R.laid.size() == N + 10 and _once(R.laid) and R.laid_s.size() == 60 and _once(R.laid_s), "%d lakes, %d streams, %d rounds" % [R.laid.size(), R.laid_s.size(), n])
	# (one at the least, or the last would never come; a sleep may run over, so a slow machine lays fewer)
	var few := int(ceil(float(R.WATER_US) / float(WORK_US))) + 1
	ok("a few milliseconds' worth a frame, and never none", run.y >= 1 and run.y <= few and n >= (N + 10) / few, "%d at the most (%d allowed), %d rounds" % [run.y, few, n])
	ok("the lake one stands in is laid first, by its first row, 9 km off", R.laid[0] == "xd.lake.7.0", R.laid[0])
	ok("then the nearest", R.laid[1] == "l.%d" % (N - 1), "%s, %.0f m off" % [R.laid[1], _off(R, R.laid[1])])
	var up := true
	for k in range(2, N + 1):
		up = up and _off(R, R.laid[k]) >= _off(R, R.laid[k - 1])
	ok("each farther than the last", up)
	var tail := R.laid.slice(N + 1)
	ok("the rows that draw nothing come last", tail.size() == 9 and tail.all(func(i: String) -> bool: return i.begins_with("xd.lake.7.")), ", ".join(tail))
	ok("the nearest stream first", R.laid_s[0] == "s.59" and R.laid_s[59] == "s.0", "%s, %s" % [R.laid_s[0], R.laid_s[59]])
	ok("looked up once, not in every frame", int(R.stats["water_lookups"]) == 1, "%d times in %d rounds" % [R.stats["water_lookups"], n])
	# (what the check would say of the lists' own order)
	var O := Reg.new()
	O.water_nearest = false
	var m := _run(O).x
	ok("in the lists' order the nearest came last (--water-in-order)", O.laid[N - 1] == "l.%d" % (N - 1) and O.laid.find("xd.lake.7.0") == N and O.laid.size() == N + 10, "the lake one stands in after %d others" % O.laid.find("xd.lake.7.0"))
	# walking on: nothing is laid anew within 400 m, and what falls out of reach goes
	var before := R.laid.size()
	R._update_water(Vector3(HERE.x + 300.0, 0.0, HERE.y))
	ok("nothing more within 400 m", R.laid.size() == before)
	R._update_water(Vector3(HERE.x + 200000.0, 0.0, HERE.y))
	ok("all of it goes when one is far away", R._lake_nodes.is_empty() and R._stream_nodes.is_empty())
	# while they are being laid: a lake that is new is seen at once by whoever says so, and one who has gone on has them looked up from where he is
	var W := Reg.new()
	W.water_node = Node3D.new()
	root.add_child(W.water_node)
	W.ready_once = true
	_lakes(W)
	for k in 5:
		W._update_water(Vector3(HERE.x, 0.0, HERE.y))
	W.region_lakes.append({"id": "new", "x": HERE.x + 1.0, "z": HERE.y})
	W._update_water(Vector3(HERE.x, 0.0, HERE.y))
	ok("a new lake no one has told of waits", not W.laid.has("new") and int(W.stats["water_lookups"]) == 1)
	W._last_water = Vector2(INF, INF)
	var had := W.laid.size()
	W._update_water(Vector3(HERE.x, 0.0, HERE.y))
	ok("told of, it is the next to be laid", W.laid.find("new") == had and int(W.stats["water_lookups"]) == 2, "place %d of %d" % [W.laid.find("new"), W.laid.size()])
	var there := HERE + Vector2(-6000.0, 5000.0)
	var near_id := ""
	var near_m := INF
	for L: Dictionary in W.region_lakes:
		var far := Vector2(float(L["x"]), float(L["z"])).distance_to(there)
		if not L.has("box") and not W.laid.has(str(L["id"])) and far < near_m:
			near_m = far
			near_id = str(L["id"])
	had = W.laid.size()
	W._update_water(Vector3(there.x, 0.0, there.y))
	ok("400 m on, the nearest there comes first", W.laid[had] == near_id and int(W.stats["water_lookups"]) == 3, "%s, %.0f m off: %s" % [near_id, near_m, ", ".join(W.laid.slice(had))])
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


static func _once(a: Array[String]) -> bool:
	var seen := {}
	for i in a:
		seen[i] = true
	return seen.size() == a.size()
