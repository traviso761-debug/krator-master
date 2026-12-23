extends SceneTree
## The random-view sampler (tests/qa/views/view_run.gd) on its toy world (views/stand_in.gd): the same seed gives the same views
## and another seed other ones; every view stands where a player can; each refusal has its case; a place that never loads is
## "couldn't check"; a record replayed stands where it stood.
##   python tools/harness.py lock --desc "..." --lane auto --stall 60 -- godot --headless --path godot --script res://tests/qa/random_views_test.gd

const KResult := preload("res://tests/kresult.gd")
const ViewRun := preload("res://tests/qa/views/view_run.gd")
const StandIn := preload("res://tests/qa/views/stand_in.gd")

var R := KResult.new("random_views_test")
var world: Node3D = null
var plan: Array = []              # [name, make: Callable -> run, check: Callable(run)]
var k := -1
var run: RefCounted = null
var first: Array = []
var _over := false


func _run_of(seed_text: String, clusters: int, faults: Dictionary, groups: Array = []) -> RefCounted:
	var ad: RefCounted = StandIn.new()
	ad.call("bind", world)
	ad.set("faults", faults)
	var r: RefCounted = ViewRun.new()
	r.set("settle_s", 1.0 if faults.has("never_loads") else 60.0)
	r.call("deal", ad, "test", seed_text, clusters, groups)
	return r


func _poses(recs: Array) -> Array:
	return recs.map(func(r: Dictionary) -> Array: return [r["id"], r.get("feet"), r.get("yaw"), r.get("pitch"), r["hour"]])


func _off_m(a: Array, b: Array) -> float:
	var worst := 0.0
	for i in a.size():
		if a[i].get("feet") == null or b[i].get("feet") == null:
			return INF
		worst = maxf(worst, Vector3(a[i]["feet"][0], a[i]["feet"][1], a[i]["feet"][2]).distance_to(Vector3(b[i]["feet"][0], b[i]["feet"][1], b[i]["feet"][2])))
	return worst


func _reasons(recs: Array) -> String:
	var out := {}
	for r: Dictionary in recs:
		for x: Dictionary in r["rejected"]:
			out[str(x["why"]).get_slice(" (", 0)] = true
	return ", ".join(out.keys())


func _initialize() -> void:
	world = StandIn.World.new()
	root.add_child(world)
	Engine.time_scale = 8.0            # the toy's physics eight times over, at the same step
	Engine.physics_ticks_per_second = 480
	Engine.max_physics_steps_per_frame = 64
	plan = [
		["a draw", _run_of.bind("alpha", 4, {}), _check_draw],
		["the same seed", _run_of.bind("alpha", 4, {}), _check_same],
		["one group alone", _run_of.bind("alpha", 4, {}, ["water"]), _check_alone],
		["another seed", _run_of.bind("beta", 4, {}), _check_other],
		["the records replayed", _replay_of, _check_replay],
		["ground that never loads", _run_of.bind("alpha", 1, {"never_loads": true}, ["street", "water"]), _check_never],
		["a world under water", _run_of.bind("alpha", 1, {"everywhere_wet": true}, ["open_country"]), _check_wet],
		["spots known to be bad", _probe_of, _check_probe],
		["a sealed court", _run_of.bind("alpha", 1, {"sealed": true}, ["street"]), _check_sealed],
	]


func _taken(recs: Array) -> Array:
	return recs.filter(func(v: Dictionary) -> bool: return v.has("file"))


func _replay_of() -> RefCounted:
	var ad: RefCounted = StandIn.new()
	ad.call("bind", world)
	var r: RefCounted = ViewRun.new()
	r.call("replay", ad, "again", first.slice(0, 6))
	return r


func _probe_of() -> RefCounted:
	var ad: RefCounted = StandIn.new()
	ad.call("bind", world)
	var r: RefCounted = ViewRun.new()
	r.call("probe", ad, ad.call("bad_spots"))
	return r


func _check_probe(r: RefCounted) -> void:
	var why: Array = (r.get("records") as Array).map(func(v: Dictionary) -> String: return str(v["refused"]))
	R.ok("the probe finds every bad spot refused", why.size() == 5 and not why.slice(0, 4).has(""), str(why))
	R.ok("negative: the probe finds an open spot accepted", why.size() == 5 and why[4] == "")


func _check_draw(r: RefCounted) -> void:
	first = r.get("records")
	var got := _taken(first)
	R.ok("every slot is taken", got.size() == 20 and first.size() == 20, "%d of %d; refused on the way: %s" % [got.size(), first.size(), _reasons(first)])
	var bad := 0
	var unsaid := 0
	var in_street := 0
	var bands := {}
	for v: Dictionary in first:
		bands[v["band"]] = true
		for x: Dictionary in v["rejected"]:
			unsaid += 1 if str(x["why"]) == "" else 0
	for v2: Dictionary in got:
		var p := Vector2(v2["feet"][0], v2["feet"][2])
		if absf(p.x) > 380.0 or absf(p.y) > 380.0 or -1.0 - StandIn.World.h(p.x, p.y) > 0.3 or absf(float(v2["over_ground_m"])) > 0.6:
			bad += 1
		if v2["group"] == "street" and absf(p.y) < 3.0 and absf(p.x) < 61.0:
			in_street += 1
	R.ok("every view stands on the ground, out of the water and inside the edge", bad == 0, "%d do not" % bad)
	R.ok("refusals are recorded with their reasons", unsaid == 0 and _reasons(first).contains("past the edge"), _reasons(first))
	R.ok("the views are spread over the hours and the groups", bands.size() == 4 and (r.call("coverage") as Dictionary).size() == 5, str(r.call("coverage")))
	R.ok("a street view stands in the street", in_street == 4, "%d of 4" % in_street)


func _check_same(r: RefCounted) -> void:
	var m := _off_m(first, r.get("records"))
	R.ok("the same seed gives the same views", m < 0.02, "worst %.3f m apart" % m)


func _check_alone(r: RefCounted) -> void:
	var w := first.filter(func(v: Dictionary) -> bool: return v["group"] == "water")
	R.ok("a slot does not move when the others are not drawn", _off_m(w, r.get("records")) < 0.02)


func _check_other(r: RefCounted) -> void:
	R.ok("negative: another seed gives other views", _off_m(first, r.get("records")) > 5.0)


func _check_replay(r: RefCounted) -> void:
	var rs: Array = r.get("records")
	var worst := 0.0
	for v: Dictionary in rs:
		worst = maxf(worst, float(v.get("moved_m", INF)))
	R.ok("a replayed record stands and looks where it did", rs.size() == 6 and worst < 0.1 and str(_poses(rs)) == str(_poses(first.slice(0, 6))), "worst %.3f m" % worst)


func _check_never(r: RefCounted) -> void:
	var rs: Array = r.get("records")
	R.ok("ground that never loads is couldn't check, with no picture", rs.size() == 2 and _taken(rs).is_empty() and str(rs[0].get("unchecked")).contains("never loaded"), str(rs[0].get("unchecked")))


func _check_wet(r: RefCounted) -> void:
	var v: Dictionary = (r.get("records") as Array)[0]
	R.ok("a world with nowhere to stand is couldn't check, not a picture", not v.has("file") and str(v.get("unchecked")).contains("underwater"), str(v.get("unchecked")))


func _check_sealed(r: RefCounted) -> void:
	var v: Dictionary = (r.get("records") as Array)[0]
	R.ok("a court with no way out is refused", not v.has("file") and _reasons([v]).contains("shut in"), _reasons([v]))


var _probe := 0
var _probe_t := 0


## the solid rock: the walker is put in it by hand and must be found inside
func _rock_step() -> bool:
	var w: CharacterBody3D = world.get("walker")
	if _probe == 0:
		world.set_physics_process(false)
		w.global_position = Vector3(100, 2, 60)
		_probe_t = Engine.get_physics_frames()
		_probe = 1
	elif _probe == 1 and Engine.get_physics_frames() - _probe_t > 3:
		var r := _run_of("alpha", 1, {})
		R.ok("a walker inside a rock is found there", str(r.call("standing_fault")) == "inside Rock", str(r.call("standing_fault")))
		w.global_position = Vector3(100, 30, 100)
		_probe_t = Engine.get_physics_frames()
		_probe = 2
	elif _probe == 2 and Engine.get_physics_frames() - _probe_t > 3:
		var r2 := _run_of("alpha", 1, {})
		R.ok("a walker in the air has nothing to stand on", str(r2.call("standing_fault")).contains("nothing to stand on"))
		return true
	return false


func _process(_dt: float) -> bool:
	if _over:
		return false
	if run == null:
		k += 1
		if k >= plan.size():
			k = plan.size()
			if _rock_step():
				_over = true
				R.finish(self)
			return false
		run = (plan[k][1] as Callable).call()
	run.call("step")
	if bool(run.call("wants_picture")):
		run.call("taken", "(test)")
	if bool(run.call("finished")):
		(plan[k][2] as Callable).call(run)
		run = null
	return false
