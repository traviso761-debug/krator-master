# The Xanadu long-tail ferry (godot/krator/xa_longtail_ferry.gd), bound in RideCars.WATERCRAFT_SPECS as
# `xanadu_longtail_ferry` (engine) and `xanadu_longtail_ferry_sweep`. Checks, each with a negative:
#   - the bounds: the spec's bounds_whd agree with the meshes' measured extent (a bounds 1 m short fails); the hull's length
#     14-18 m, its beam 2.2-2.8 m, its draft 0.4-0.6 m and its keel at -draft_m (a keel 10 cm high fails)
#   - every face wound clockwise against its normal (godot/CLAUDE.md rule 3): 0 inverted (a flipped surface counts)
#   - the deck holds a CharacterBody3D: one walks the aisle from the helm to the forward benches and stays on the floor,
#     the -x rail stops a walk to port, the gangway's gap on +x lets one off (the negative: with the floor's colliders off
#     the walker falls through)
#   - every passenger offset and the helm stand on the deck (a ray down meets the floor at deck_y); the negative: an offset
#     off the hull (x 2.4 m) does not
#   - the pivots exist and move with RideCars.set_time: on a ride built of one ferry, every pivot's pose changes between two
#     times under way, the propeller spins, the gangway is down at a stop and up under way (the negative: a pivot name the
#     craft lacks is not found)
#   godot --headless --path godot --script res://tests/xa_longtail_ferry_test.gd
extends SceneTree

const B := preload("res://krator/xa_longtail_ferry.gd")
const KEYS := ["xanadu_longtail_ferry", "xanadu_longtail_ferry_sweep"]

var bad := 0
var phase := 0
var frames := 0
var body: AnimatableBody3D
var walker: CharacterBody3D
var start := Vector3.ZERO
var spec: Dictionary
var R: RideCars
var hull: Node3D
var walks: Array = []    # [{name, from, dir, frames, check: Callable, neg}]
var wi := 0
var ride_ts: Array = []
var ri := 0
var gw: Node3D
var hl: Node3D
var gw_stop := 0.0
var gw_stop_y := 0.0
var pose_a := {}
var pivs: Array = []


func ok(name: String, pass_: bool, neg: bool = false) -> void:
	var r := pass_ and not neg
	if not r:
		bad += 1
	print(("PASS  " if r else "FAIL  ") + name + (" (its negative passed)" if neg else ""))


func _initialize() -> void:
	spec = RideCars.WATERCRAFT_SPECS["xanadu_longtail_ferry"]
	# --- the bounds and the draft
	for key: String in KEYS:
		var sp: Dictionary = RideCars.WATERCRAFT_SPECS[key]
		var e := B.extent(str(sp["variant"]))
		var sz: Vector3 = (e["hi"] as Vector3) - (e["lo"] as Vector3)
		var bw: Array = sp["bounds_whd"]
		var close := func(b: Array) -> bool:
			return absf(sz.x - float(b[0])) < 0.05 and absf(sz.y - float(b[1])) < 0.05 and absf(sz.z - float(b[2])) < 0.05
		print("      %s: measured w %.3f h %.3f d %.3f (spec %s)" % [key, sz.x, sz.y, sz.z, str(bw)])
		ok(key + ": bounds_whd agree with the meshes' extent", close.call(bw), close.call([float(bw[0]), float(bw[1]), float(bw[2]) - 1.0]))
		var hl: Vector3 = e["hull_lo"]
		var hh: Vector3 = e["hull_hi"]
		var L := hh.z - hl.z
		var W := hh.x - hl.x
		var draft := float(sp["draft_m"])
		var keel_ok := func(k: float) -> bool: return absf(k + draft) < 0.01
		print("      %s: hull %.2f m long, %.2f m wide, keel at %.3f m, draft %.2f m" % [key, L, W, hl.y, draft])
		ok(key + ": the hull 14-18 m by 2.2-2.8 m, draft 0.4-0.6 m, its keel at -draft",
			L >= 14.0 and L <= 18.0 and W >= 2.2 and W <= 2.8 and draft >= 0.4 and draft <= 0.6 and keel_ok.call(hl.y),
			keel_ok.call(hl.y + 0.1))
	# --- the winding
	var inv := B.inverted()
	var g := B.gather("hull")
	var S = g["maroon"]
	var flipped: PackedInt32Array = S.i.duplicate()
	for t in range(0, flipped.size(), 3):
		var a: int = flipped[t + 1]
		flipped[t + 1] = flipped[t + 2]
		flipped[t + 2] = a
	S.i = flipped
	ok("every face wound clockwise against its normal (0 inverted; got %d)" % inv, inv == 0, B.inverted_in(g) == 0)
	# --- the deck: a body with the hull on it
	body = AnimatableBody3D.new()
	body.name = "Ferry"
	root.add_child(body)
	hull = RideCars.attach_watercraft_hull(body, "xanadu_longtail_ferry", true)
	ok("attach_watercraft_hull takes xanadu_longtail_ferry (a hull and %d deck colliders)" % body.get_child_count(), hull != null and body.get_child_count() > 20)
	var hs := RideCars.attach_watercraft_hull(AnimatableBody3D.new(), "xanadu_longtail_ferry_sweep", true)
	ok("attach_watercraft_hull takes xanadu_longtail_ferry_sweep (its drive the sweep)", hs != null and str(hs.get_meta("drive", "")) == "sweep"
		and hs.find_child("Pivot_Propeller", true, false) == null)
	if hs != null:
		hs.get_parent().free()
	walker = CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	walker.add_child(cs)
	walker.floor_snap_length = 0.2
	root.add_child(walker)
	var dy := float(spec["deck_y"])
	walks = [
		{"name": "a walker goes up the aisle from the helm to the forward benches and stays on the deck", "from": Vector3(0, dy + 0.02, -6.3), "dir": Vector3(0, 0, 1), "frames": 480, "kind": "aisle"},
		{"name": "the port rail stops a walker", "from": Vector3(0, dy + 0.02, 0.0), "dir": Vector3(-1, 0, 0), "frames": 150, "kind": "port"},
		{"name": "the gangway's gap lets a walker off to starboard", "from": Vector3(0, dy + 0.02, 0.0), "dir": Vector3(1, 0, 0), "frames": 150, "kind": "gang"},
		{"name": "(negative) the floor's colliders off: the walker falls through", "from": Vector3(0, dy + 0.02, -1.0), "dir": Vector3(0, 0, 0), "frames": 90, "kind": "nofloor"},
	]
	_start_walk()


func _start_walk() -> void:
	var w: Dictionary = walks[wi]
	if str(w["kind"]) == "nofloor":
		for c: Node in body.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D and absf((c as CollisionShape3D).position.y - (float(spec["deck_y"]) - 0.1)) < 1e-3:
				(c as CollisionShape3D).disabled = true
	walker.position = w["from"]   # (the root at the origin: local is world, before the tree is live too)
	walker.velocity = Vector3.ZERO
	start = w["from"]
	frames = 0


func _physics_process(delta: float) -> bool:
	if phase == 0:
		var w: Dictionary = walks[wi]
		var v: Vector3 = (w["dir"] as Vector3) * 1.6
		walker.velocity = Vector3(v.x, walker.velocity.y - 9.8 * delta, v.z)
		walker.move_and_slide()
		frames += 1
		if frames >= int(w["frames"]):
			var p := walker.global_position
			var dy := float(spec["deck_y"])
			match str(w["kind"]):
				"aisle":
					print("      the walker went from z %.2f to z %.2f, y %.3f" % [start.z, p.z, p.y])
					ok(str(w["name"]), p.z > 4.0 and absf(p.y - dy) < 0.05 and absf(p.x) < 0.2)
				"port":
					print("      stopped at x %.2f" % p.x)
					ok(str(w["name"]), p.x > -1.15 and absf(p.y - dy) < 0.05)
				"gang":
					print("      went to x %.2f, y %.2f" % [p.x, p.y])
					ok(str(w["name"]), p.x > 1.4)
				"nofloor":
					print("      fell to y %.2f" % p.y)
					ok("the deck holds a walker (its negative: no floor, it falls)", true, not (p.y < dy - 0.5))
			wi += 1
			frames = 0
			if wi >= walks.size():
				phase = 1
				for c: Node in body.get_children():
					if c is CollisionShape3D:
						(c as CollisionShape3D).disabled = false
				walker.global_position = Vector3(50, 50, 50)
			else:
				_start_walk()
		return false
	if phase == 1:
		frames += 1
		if frames > 3:
			_offsets()
			_ride()
		return false
	if phase == 3:   # the ride: one set_time a physics frame, as the game calls it (the body's pose lands on the step)
		var e: Array = ride_ts[ri]
		R.set_time(float(e[0]))
		if str(e[1]) == "stop":
			gw_stop = gw.rotation.z
			gw_stop_y = gw.rotation.y
		elif str(e[1]) == "a":
			for p: String in pivs:
				pose_a[p] = (hl.find_child(p, true, false) as Node3D).transform
		ri += 1
		if ri >= ride_ts.size():
			_ride_end()
		return false
	return phase == 2


## a ray down onto the deck's colliders from over a point (the hull at the origin)
func _on_deck(p: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3(0, 0.6, 0), p - Vector3(0, 0.6, 0))
	q.exclude = [walker.get_rid()]
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	return not hit.is_empty() and hit["collider"] == body and absf((hit["position"] as Vector3).y - float(spec["deck_y"])) < 0.02


func _offsets() -> void:
	var all := true
	var pax: Array = spec["passenger_offsets"]
	for p: Vector3 in pax:
		if not _on_deck(p):
			all = false
			print("      off the deck: %s" % str(p))
	all = all and _on_deck(spec["helm_offset"])
	var D: Dictionary = spec["deck"]
	for c: Vector3 in [Vector3(D["x"], 0, D["z"]), Vector3(-float(D["x"]), 0, D["z"]), Vector3(D["x"], 0, -float(D["z"])), Vector3(-float(D["x"]), 0, -float(D["z"]))]:
		all = all and _on_deck(c + Vector3(0, float(D["y"]), 0))
	ok("every passenger offset (%d), the helm and the party deck's corners stand on the deck" % pax.size(), all and pax.size() >= 8,
		_on_deck(Vector3(2.4, float(spec["deck_y"]), 0.0)))


func _ride() -> void:
	# one ferry on a straight run: half a minute at a stop, a minute under way to the far end, half a minute there
	var src := {"id": "ferry.test", "kind": "ferry", "name": "test",
		"track": {"pts": [[0.0, 0.0, 0.0], [0.0, 0.0, 400.0]], "cum": [0.0, 400.0], "len": 400.0},
		"timeline": {"period": 120.0, "phase": 0.0, "segments": [
			{"dur": 30.0, "from": 20.0, "to": 20.0, "ease": "smooth", "name": "stop:a"},
			{"dur": 60.0, "from": 20.0, "to": 380.0, "ease": "linear", "name": "run"},
			{"dur": 30.0, "from": 380.0, "to": 380.0, "ease": "smooth", "name": "stop:b"}]},
		"cars": [{"k": 0, "off": 0.0, "b": 4.0, "sealed": false, "hull": "xanadu_longtail_ferry", "doors": [], "seats": [], "stand": []}],
		"stops": {}, "doorLag": 3.0, "doorClose": 3.0}
	var M := {"ride": {"sources": [src]}, "walk": {"frames": [{"id": "ferry.test.0", "source": {"ride": "ferry.test", "k": 0},
		"floors": [], "blocks": [], "vessel": "xanadu_longtail_ferry", "add_deck_collider": true}]}}
	R = RideCars.build(M)
	root.add_child(R)
	var h: Node3D = R.cars[0]["hull"]
	pivs = spec["pivots"]
	var found := 0
	for p: String in pivs:
		if h.find_child(p, true, false) != null:
			found += 1
	ok("the craft has its %d pivots" % pivs.size(), found == pivs.size(), h.find_child("Pivot_Mainsail", true, false) != null)
	gw = h.find_child("Pivot_Gangway", true, false) as Node3D
	hl = h
	ride_ts = []
	for k in 61:
		ride_ts.append([10.0 + 0.25 * float(k), "stop" if k == 60 else ""])   # at the stop: the gangway swung down over the dwell
	ride_ts.append([40.0, ""])
	ride_ts.append([40.2, "a"])
	for k in 20:
		ride_ts.append([40.2 + 0.25 * float(k + 1), ""])
	ri = 0
	phase = 3


func _ride_end() -> void:
	var h := hl
	var moved := 0
	for p: String in pivs:
		if not (h.find_child(p, true, false) as Node3D).transform.is_equal_approx(pose_a[p]):
			moved += 1
		else:
			print("      did not move: " + p)
	var gw_way := gw.rotation.y
	print("      gangway at the stop swung %.2f, dipped %.2f rad; under way swung %.2f rad (along the rail)" % [gw_stop_y, gw_stop, gw_way])
	ok("every pivot moves with set_time under way (%d/%d)" % [moved, pivs.size()], moved == pivs.size())
	ok("the gangway is out and down at a stop and stowed along the rail under way", gw_stop < -0.1 and absf(gw_stop_y) < 0.01 and gw_way > 1.5)
	phase = 2
	print("%s: %d failed" % ["xa_longtail_ferry_test", bad])
	quit(1 if bad > 0 else 0)
