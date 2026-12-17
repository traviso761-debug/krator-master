extends SceneTree
## The lake towns' piers (xanadu/xa_lake_harbour.gd) on a stand-in shore shaped as xanadu_lake_town's: a beach rising
## from 0.4 m over the lake at z = 0, the bed falling to 2.5 m by 14 m out and on down. Each check has its negative.
##   godot --headless --path godot -s res://tests/xanadu_lake/lake_harbour_test.gd
## Prints LAKE HARBOUR PASS / FAIL n; SKIP without the licensed packs (then the plan must be empty).

const H := preload("res://xanadu/xa_lake_harbour.gd")
const LAKE := -520.0
var fails := 0
var deep := false
var dry := false
var gentle := false


func check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
		print("FAIL ", what)


func height_at(_x: float, z: float) -> float:
	if z >= 0.0:
		return LAKE + 0.4 + 0.08 * z
	if deep:
		return LAKE - 30.0
	if gentle:
		return LAKE + 0.4 - 2.6 * smoothstep(0.0, -16.0, z)
	if dry:
		return LAKE + 0.4 - 0.01 * z
	return LAKE - 2.5 * smoothstep(0.0, -14.0, z) - 18.0 * smoothstep(-14.0, -280.0, z)


func _initialize() -> void:
	var hf := Callable(self, "height_at")
	var route := [Vector3(-90, LAKE, -38), Vector3(0, LAKE, -28), Vector3(110, LAKE, -42), Vector3(160, LAKE, -145), Vector3(-140, LAKE, -145)]
	var quay := {"x": 44.0, "z": -10.7, "ry": PI, "w": 34.0, "d": 16.0, "key": "xa_quay"}
	var lots := [quay, {"x": 6.0, "z": -3.4, "ry": PI, "w": 24.0, "d": 16.0, "key": "xa_ghat"}]
	var recs := H.plan([quay], lots, hf, LAKE, route)
	if not H.available():
		check(recs.is_empty(), "without the licensed packs nothing is planned")
		print("LAKE HARBOUR SKIP (no licensed packs)" if fails == 0 else "LAKE HARBOUR FAIL %d" % fails)
		quit(0 if fails == 0 else 1)
		return
	var courses := recs.filter(func(R: Dictionary) -> bool: return R["role"] == "course")
	check(courses.size() >= H.MIN_COURSES, "a pier of at least %d courses beside the quay (%d)" % [H.MIN_COURSES, courses.size()])
	check(recs.any(func(R: Dictionary) -> bool: return R["role"] == "arm"), "the pier's head has its T (an arm)")
	check(recs.any(func(R: Dictionary) -> bool: return R["key"] == "Dock_Wood_Pier_End"), "the pier has its end")
	var A := H.audit(recs, hf, LAKE, route)
	print("lake harbour: ", A)
	check(int(A["floating"]) == 0, "every timber piece stands on its legs in the bed, the landing on the land (worst gap %.2f m)" % float(A["worst_gap_m"]))
	check(int(A["decks_off"]) == 0, "every deck is at the pier's height")
	check(float(A["route_min_m"]) >= H.ROUTE_CLEAR, "the pier keeps %.1f m from the boats' route" % float(A["route_min_m"]))
	check(int(A["boats_dry"]) == 0, "the moored boats are afloat")
	check(int(A["heads_dry"]) == 0, "every pier head stands in water")
	check(int(A["landings"]) >= 1 and int(A["roots_wet"]) == 0, "every pier's landing stands on the land (the pier is joined to the shore)")
	# negative: the pier slid a course out into the lake is seen as cut off from the land
	var slid: Array = []
	for R: Dictionary in recs:
		var R2 := R.duplicate()
		R2["x"] = float(R["x"]) + float(R["dx"]) * 3.0
		R2["z"] = float(R["z"]) + float(R["dz"]) * 3.0
		slid.append(R2)
	check(int(H.audit(slid, hf, LAKE, route)["roots_wet"]) > 0, "a pier pushed out off the beach is caught (its landing in the water)")
	var clear := true
	for R: Dictionary in courses:
		var bx := H.box(Vector2(R["x"], R["z"]), Vector2(R["dx"], R["dz"]), 2.0, 0.9)
		for L: Dictionary in lots:
			if KModBuilder.overlaps(bx, H.lot_corners(L, 0.0)):
				clear = false
	check(clear, "no course stands on a lot (the quay, the ghat)")
	# negatives: the same pier over deep water hangs on its legs; a route across the shore leaves no pier; deep water leaves none
	deep = true
	check(int(H.audit(recs, hf, LAKE, route)["floating"]) > 0, "a pier whose legs do not reach the bed floats (the audit sees it)")
	deep = false
	# the loop hugging the shore and passing just off the quay's face, as at the mouth and Alph's head
	var near_route := [Vector3(-200, LAKE, -6), Vector3(20, LAKE, -6), Vector3(30, LAKE, -21), Vector3(58, LAKE, -21), Vector3(68, LAKE, -6),
		Vector3(200, LAKE, -6), Vector3(0, LAKE, -200)]
	check(H.plan([quay], lots, hf, LAKE, near_route).is_empty(), "a route along the shore and past the quay leaves no room for a pier")
	deep = true
	check(H.plan([quay], lots, hf, LAKE, route).is_empty(), "deep water at the shore leaves no pier (the legs reach LEG)")
	deep = false
	dry = true
	check(H.plan([quay], lots, hf, LAKE, route).is_empty(), "a shore with no lake leaves no pier")
	dry = false
	gentle = true
	var G := H.plan([quay], lots, hf, LAKE, route)
	var GA := H.audit(G, hf, LAKE, route)
	check(not G.is_empty() and int(GA["heads_dry"]) == 0 and int(GA["floating"]) == 0, "a gently shelving shore still gets a pier, its head in water (%s)" % [GA])
	gentle = false
	# drawn: every piece, each with its collision
	var root := Node3D.new()
	get_root().add_child(root)
	var n := H.build(root, recs)
	check(n == recs.size(), "every record is drawn (%d of %d)" % [n, recs.size()])
	var bodies := 0
	for c: Node in root.get_children():
		if not c.find_children("*", "CollisionShape3D", true, false).is_empty():
			bodies += 1
	check(bodies == n, "every piece has its collision (%d of %d)" % [bodies, n])
	print("LAKE HARBOUR PASS" if fails == 0 else "LAKE HARBOUR FAIL %d" % fails)
	quit(0 if fails == 0 else 1)
