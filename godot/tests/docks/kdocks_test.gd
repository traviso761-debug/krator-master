extends SceneTree
## The timber port (krator/docks/kdocks.gd) on a stand-in shore, then on Erehwon City's own waterfront (its laid lots and
## baked ground, xanadu/xa_erehwon_city_town.gd port_plan). Each check has its negative.
##   godot --headless --path godot -s res://tests/docks/kdocks_test.gd
## Ends in the shared result (tests/kresult.gd): couldn't check without the docks set (then the plan must be empty) or without
## Erehwon City's data.

const KResult := preload("res://tests/kresult.gd")
const KDocks := preload("res://krator/docks/kdocks.gd")
const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const LAKE := -520.0
var KR := KResult.new("kdocks_test")
var deep := false


func check(ok: bool, what: String) -> void:
	KR.ok(what, ok)


## a beach rising inland (+z), the bed falling to 3 m by 20 m out (-z) and on down; deep: a cliff into 30 m of water
func height_at(_x: float, z: float) -> float:
	if z >= 0.0:
		return LAKE + 0.4 + 0.06 * z
	if deep:
		return LAKE - 30.0
	return LAKE + 0.4 - 3.4 * smoothstep(0.0, -20.0, z) - 10.0 * smoothstep(-20.0, -120.0, z)


func stand_in(route: Array, lots: Array) -> Array:
	return KDocks.plan([{"a": Vector2(-60.0, 0.0), "b": Vector2(60.0, 0.0), "lake": Vector2(0.0, -1.0)}], lots,
		Callable(self, "height_at"), LAKE, route)


func checks(label: String, recs: Array, hf: Callable, route: Array, lots: Array) -> Dictionary:
	var A := KDocks.audit(recs, hf, LAKE, route, lots)
	print("%s: %s" % [label, A])
	check(int(A["decks"]) >= 12, "%s: a wharf (%d tiles)" % [label, int(A["decks"])])
	check(int(A["fingers"]) >= 2, "%s: finger piers (%d)" % [label, int(A["fingers"])])
	check(int(A["floating"]) == 0, "%s: every frame and pile stands in the bed (worst gap %.2f m)" % [label, float(A["worst_gap_m"])])
	check(int(A["decks_off"]) == 0, "%s: every deck at the wharf's height" % label)
	check(int(A["detached"]) == 0, "%s: every run of wharf touches the land" % label)
	check(int(A["boats_dry"]) == 0, "%s: every moored boat afloat" % label)
	check(int(A["on_lots"]) == 0, "%s: nothing on a lot" % label)
	check(float(A["route_min_m"]) >= KDocks.ROUTE_CLEAR, "%s: the route kept clear (%.1f m)" % [label, float(A["route_min_m"])])
	return A


func _initialize() -> void:
	var hf := Callable(self, "height_at")
	var route := [Vector3(-300, LAKE, -70), Vector3(300, LAKE, -70)]
	var shed := {"key": "xa_boatshed", "x": 0.0, "z": 8.0, "ry": PI, "w": 18.0, "d": 20.0}
	var recs := stand_in(route, [shed])
	if not KDocks.available():
		check(recs.is_empty(), "without the docks set nothing is planned")
		KR.couldnt("no docks set in this checkout (godot/assets/third-party/loafbrr-docks)")
		KR.finish(self)
		return
	for w: String in KDocks.why:
		print("  ", w)
	checks("stand-in", recs, hf, route, [shed])
	# the boatshed's front is kept clear into the water
	var front := false
	for R: Dictionary in recs:
		if absf(float(R["x"])) < 9.0 and float(R["z"]) > -14.0 and str(R["role"]) in ["deck", "pier"]:
			front = true
	check(not front, "nothing laid across the boatshed's slip")
	# negatives: a frame lifted off the bed floats; a deck dropped is off; a wharf slid off the beach is detached
	var lifted: Array = []
	var dropped: Array = []
	var slid: Array = []
	for R: Dictionary in recs:
		var a := R.duplicate()
		var b := R.duplicate()
		var c := R.duplicate()
		if str(R["role"]) in ["frame", "pile"]:
			a["y"] = float(R["y"]) + 1.0
		if str(R["role"]) == "deck":
			b["y"] = float(R["y"]) - 0.3
		c["z"] = float(R["z"]) - 30.0
		lifted.append(a)
		dropped.append(b)
		slid.append(c)
	check(int(KDocks.audit(lifted, hf, LAKE, route, [])["floating"]) > 0, "frames lifted 1 m are seen floating")
	check(int(KDocks.audit(dropped, hf, LAKE, route, [])["decks_off"]) > 0, "a deck dropped 0.3 m is seen off")
	check(int(KDocks.audit(slid, hf, LAKE, route, [])["detached"]) > 0, "a wharf slid 30 m out is seen cut off from the land")
	# a route along the shore leaves no fingers; deep water leaves no wharf
	var near := [Vector3(-300, LAKE, -16), Vector3(300, LAKE, -16)]
	var NR := KDocks.audit(stand_in(near, []), hf, LAKE, near, [])
	check(int(NR["fingers"]) == 0, "a route 16 m off the shore leaves no finger piers (%d)" % int(NR["fingers"]))
	deep = true
	check(stand_in(route, []).is_empty(), "a cliff into deep water leaves no wharf")
	deep = false
	# drawn: every record, with collision on the decks
	var root := Node3D.new()
	get_root().add_child(root)
	var n := KDocks.build(root, recs)
	check(n == recs.size(), "every record drawn (%d of %d)" % [n, recs.size()])
	var bodies := root.find_children("*", "StaticBody3D", true, false).size()
	check(bodies >= n, "the pieces have their collision (%d bodies)" % bodies)
	root.queue_free()
	# Erehwon City's own waterfront
	var T := XaErehwonCityTown.new()
	if T.load_data():
		var ehf := Callable(T, "height_at")
		var lots: Array = T.split_lots()["buildings"]
		var er := T.port_plan(ehf, lots)
		for w: String in KDocks.why:
			print("  ", w)
		var keep := lots.duplicate()
		keep.append_array(T._boat_keepouts())
		checks("erehwon", er, ehf, [], keep)
	else:
		KR.couldnt("Erehwon City's data is not here, so its own port is not checked")
	KR.finish(self)
