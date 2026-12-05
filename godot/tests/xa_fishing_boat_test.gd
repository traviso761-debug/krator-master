# The Xanadu fishing boat (godot/krator/xa_fishing_boat.gd), bound in RideCars.WATERCRAFT_SPECS as `xanadu_fishing_boat`.
# Checks, each with a negative:
#   - the bounds: the spec's bounds_whd agree with the meshes' measured extent (a bounds 1 m short fails); the hull 6.5-8.5 m
#     by 1.6-2.0 m, its draft 0.3-0.45 m and its keel at -draft_m (a keel 10 cm high fails)
#   - every face wound clockwise against its normal (godot/CLAUDE.md rule 3): 0 inverted (a flipped surface counts)
#   - the gear lies inside the hull and on or over the floor: every vertex of the net's heap, the awning, the baskets and their
#     fish, the trap, the jar and the coil (the negative: the same gear 0.4 m to starboard is not)
#   - the sail clears the crew: at the yard's rest and at either end of its swing (RideCars's lateen sway, 0.16 rad), no sail
#     vertex is lower than 1.9 m over the floor within 0.35 m of a standing place (the helm, the passenger offsets); the
#     negative: the yard 0.6 m lower does not clear
#   - the deck holds a CharacterBody3D: one amidships stays on the floor, the port rail stops a walk to port, the thwarts stop
#     walks fore and aft (the negative: with the floor's colliders off the walker falls through)
#   - every passenger offset, the helm and the standing deck's corners are on the floor (a ray down meets it at deck_y); the
#     negative: an offset off the hull (x 1.6 m) is not
#   - the seats: the spec's bench_seats are bench_seats(), each on a thwart collider's top (the negative: the standing area is
#     not); figures of both bodies seated by XaLongtailFerry.sit_on on every seat have their hips over the plank, knees on it,
#     toes on or over the floor (the negative: a figure stood at the seat without sit_on), their feet, toes and knees inside the
#     planking (the negative: a seat at the thwart's outboard end) and clear of the net's heap (the negative: the mast
#     thwart's sitters facing the bow put their toes in it), and the aft thwart's heads under the awning (the negative: an
#     awning 0.35 m lower)
#   - the pivots exist and move with RideCars.set_time under way (the negative: a pivot name the craft lacks is not found)
#   godot --headless --path godot --script res://tests/xa_fishing_boat_test.gd
extends SceneTree

const B := preload("res://krator/xa_fishing_boat.gd")
const F := preload("res://krator/xa_longtail_ferry.gd")
const KEY := "xanadu_fishing_boat"
const DIR := "res://data/characters"

var bad := 0
var phase := 0
var frames := 0
var body: AnimatableBody3D
var walker: CharacterBody3D
var start := Vector3.ZERO
var spec: Dictionary
var R: RideCars
var hl: Node3D
var walks: Array = []
var wi := 0
var ride_ts: Array = []
var ri := 0
var pose_a := {}
var pivs: Array = []


func ok(name: String, pass_: bool, neg: bool = false) -> void:
	var r := pass_ and not neg
	if not r:
		bad += 1
	print(("PASS  " if r else "FAIL  ") + name + (" (its negative passed)" if neg else ""))


func _initialize() -> void:
	spec = RideCars.WATERCRAFT_SPECS[KEY]
	# --- the bounds and the draft
	var e := B.extent()
	var sz: Vector3 = (e["hi"] as Vector3) - (e["lo"] as Vector3)
	var bw: Array = spec["bounds_whd"]
	var close := func(b: Array) -> bool:
		return absf(sz.x - float(b[0])) < 0.05 and absf(sz.y - float(b[1])) < 0.05 and absf(sz.z - float(b[2])) < 0.05
	print("      measured w %.3f h %.3f d %.3f (spec %s)" % [sz.x, sz.y, sz.z, str(bw)])
	ok("bounds_whd agree with the meshes' extent", close.call(bw), close.call([float(bw[0]), float(bw[1]), float(bw[2]) - 1.0]))
	var hlo: Vector3 = e["hull_lo"]
	var hhi: Vector3 = e["hull_hi"]
	var L := hhi.z - hlo.z
	var W := hhi.x - hlo.x
	var draft := float(spec["draft_m"])
	var keel_ok := func(k: float) -> bool: return absf(k + draft) < 0.01
	print("      hull %.2f m long, %.2f m wide, keel at %.3f m, draft %.2f m" % [L, W, hlo.y, draft])
	ok("the hull 6.5-8.5 m by 1.6-2.0 m, draft 0.3-0.45 m, its keel at -draft",
		L >= 6.5 and L <= 8.5 and W >= 1.6 and W <= 2.0 and draft >= 0.3 and draft <= 0.45 and keel_ok.call(hlo.y), keel_ok.call(hlo.y + 0.1))
	# --- the winding
	var inv := B.inverted()
	var g := B.gather("hull")
	var S = g["fb_red"]
	var flipped: PackedInt32Array = S.i.duplicate()
	for t in range(0, flipped.size(), 3):
		var a: int = flipped[t + 1]
		flipped[t + 1] = flipped[t + 2]
		flipped[t + 2] = a
	S.i = flipped
	ok("every face wound clockwise against its normal (0 inverted; got %d)" % inv, inv == 0, F.inverted_in(g) == 0)
	_gear_inside()
	_sail_clear()
	_seat_specs()
	# --- the deck: a body with the hull on it
	body = AnimatableBody3D.new()
	body.name = "Boat"
	root.add_child(body)
	hl = RideCars.attach_watercraft_hull(body, KEY, true)
	ok("attach_watercraft_hull takes %s (a hull and %d deck colliders)" % [KEY, body.get_child_count()], hl != null and body.get_child_count() > 20)
	walker = CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.25
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	walker.add_child(cs)
	walker.floor_snap_length = 0.2
	root.add_child(walker)
	var dy := float(spec["deck_y"])
	walks = [
		{"name": "a walker amidships stays on the floor", "from": Vector3(0, dy + 0.02, 0.1), "dir": Vector3.ZERO, "frames": 60, "kind": "stand"},
		{"name": "the port rail stops a walker", "from": Vector3(0, dy + 0.02, 0.1), "dir": Vector3(-1, 0, 0), "frames": 120, "kind": "port"},
		{"name": "the mast thwart stops a walker going forward", "from": Vector3(0.35, dy + 0.02, 0.1), "dir": Vector3(0, 0, 1), "frames": 120, "kind": "fore"},
		{"name": "the aft thwart stops a walker going aft", "from": Vector3(0.35, dy + 0.02, 0.1), "dir": Vector3(0, 0, -1), "frames": 120, "kind": "aft"},
		{"name": "(negative) the floor's colliders off: the walker falls through", "from": Vector3(0, dy + 0.02, 0.1), "dir": Vector3.ZERO, "frames": 90, "kind": "nofloor"},
	]
	_start_walk()


## every vertex of the gear inside the planking and on or over the floor
func _gear_inside() -> void:
	var g := B.gather("gear")
	var worst := -INF
	var low := INF
	var worst_shift := -INF
	for m: String in g.keys():
		for v: Vector3 in g[m].v:
			if v.y > B.sheer(v.z) - 0.005:
				continue   # (the awning's crown, over the gunwale)
			worst = maxf(worst, absf(v.x) - B.deck_half_width(v.z, maxf(v.y, B.DECK_Y)))
			worst_shift = maxf(worst_shift, absf(v.x + 0.4) - B.deck_half_width(v.z, maxf(v.y, B.DECK_Y)))
			if v.z < B.FLOOR_Z1:
				low = minf(low, v.y - B.DECK_Y)
	print("      the gear: %.3f m inside the planking at its closest, %.3f m over the floor at its lowest (0.4 m to starboard: %.3f m out)" % [-worst, low, worst_shift])
	ok("the gear lies inside the hull and on or over the floor", worst <= 0.005 and low >= -0.005, worst_shift <= 0.005)


## the sail's lowest over the standing places, at the yard's rest and its swing's ends
func _sail_clear() -> void:
	var yv: Array = []
	for v: Vector3 in B.gather("yard")["fb_sail"].v:
		yv.append(v)
	var places: Array = (spec["passenger_offsets"] as Array).duplicate()
	places.append(spec["helm_offset"])
	var lowest := func(drop: float) -> float:
		var lo := INF
		for a: float in [0.0, -0.16, 0.16]:
			var bs := Basis(Vector3.UP, a)
			for v: Vector3 in yv:
				var w: Vector3 = Vector3(0.0, B.YARD_Y - drop, B.MAST_Z) + bs * v
				for p: Vector3 in places:
					if Vector2(w.x - p.x, w.z - p.z).length() < 0.35:
						lo = minf(lo, w.y - B.DECK_Y)
		return lo
	var lo0: float = lowest.call(0.0)
	var lo1: float = lowest.call(0.6)
	print("      the sail over the standing places: %.2f m over the floor at its lowest (the yard 0.6 m lower: %.2f m)" % [lo0, lo1])
	ok("the sail clears the crew standing at the helm and amidships (1.9 m), the yard at rest and swung", lo0 >= 1.9, lo1 >= 1.9)


## the seats: the spec's are bench_seats(), each on a thwart's top
func _seat_specs() -> void:
	var want: Array = B.bench_seats()
	var have: Array = spec["bench_seats"]
	var same := want.size() == have.size() and want.size() == 4
	if same:
		for k in want.size():
			same = same and ((want[k]["seat"] as Vector3).is_equal_approx(have[k]["seat"]) or ((want[k]["seat"] as Vector3) - (have[k]["seat"] as Vector3)).length() < 0.002) \
				and absf(float(want[k]["yaw"]) - float(have[k]["yaw"])) < 0.002 and str(want[k]["clip"]) == str(have[k]["clip"])
	var on_top := func(p: Vector3) -> bool:
		for sh: Dictionary in B.deck_shapes():
			var b: BoxShape3D = sh["shape"]
			var c: Vector3 = (sh["transform"] as Transform3D).origin
			if absf(p.y - (c.y + b.size.y * 0.5)) < 0.005 and absf(p.x - c.x) < b.size.x * 0.5 - 0.05 and absf(p.z - c.z) < b.size.z * 0.5 - 0.02:
				return true
		return false
	var all := same
	for s: Dictionary in have:
		all = all and on_top.call(s["seat"])
	ok("the bench seats (4) are bench_seats(), each on a thwart collider's top", all, on_top.call(Vector3(0.0, B.DECK_Y + B.SEAT_Y, 0.15)))


func _start_walk() -> void:
	var w: Dictionary = walks[wi]
	if str(w["kind"]) == "nofloor":
		for c: Node in body.get_children():
			if c is CollisionShape3D and (c as CollisionShape3D).shape is BoxShape3D and absf((c as CollisionShape3D).position.y - (float(spec["deck_y"]) - 0.1)) < 1e-3:
				(c as CollisionShape3D).disabled = true
	walker.position = w["from"]
	walker.velocity = Vector3.ZERO
	start = w["from"]
	frames = 0


func _physics_process(delta: float) -> bool:
	if phase == 0:
		var w: Dictionary = walks[wi]
		var v: Vector3 = (w["dir"] as Vector3) * 1.4
		walker.velocity = Vector3(v.x, walker.velocity.y - 9.8 * delta, v.z)
		walker.move_and_slide()
		frames += 1
		if frames >= int(w["frames"]):
			var p := walker.global_position
			var dy := float(spec["deck_y"])
			var on_floor := absf(p.y - dy) < 0.05
			match str(w["kind"]):
				"stand":
					ok(str(w["name"]), on_floor)
				"port":
					print("      stopped at x %.2f" % p.x)
					ok(str(w["name"]), p.x > -0.8 and on_floor)
				"fore":
					print("      stopped at z %.2f (the mast thwart's aft edge %.2f)" % [p.z, 1.15 - B.THWART_D * 0.5])
					ok(str(w["name"]), p.z < 1.15 - B.THWART_D * 0.5 and p.z > 0.3 and on_floor)
				"aft":
					print("      stopped at z %.2f (the aft thwart's fore edge %.2f)" % [p.z, -1.0 + B.THWART_D * 0.5])
					ok(str(w["name"]), p.z > -1.0 + B.THWART_D * 0.5 and p.z < -0.1 and on_floor)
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
			_seated()
			_ride()
		return false
	if phase == 3:
		var e: Array = ride_ts[ri]
		R.set_time(float(e[0]))
		if str(e[1]) == "a":
			for p: String in pivs:
				pose_a[p] = (R.cars[0]["hull"] as Node3D).find_child(p, true, false).transform
		ri += 1
		if ri >= ride_ts.size():
			_ride_end()
		return false
	return phase == 2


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
	ok("every passenger offset (%d), the helm and the standing deck's corners are on the floor" % pax.size(), all and pax.size() >= 2,
		_on_deck(Vector3(1.6, float(spec["deck_y"]), 0.0)))


## both bodies on every seat: seated on the plank, inside the planking, clear of the net, under the awning (aft)
func _seated() -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		print("SKIP  the seated crew: no godot/data/characters/pieces in this checkout")
		return
	var seats: Array = spec["bench_seats"]
	for body_id: String in ["mpfb_male", "mpfb_female"]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, body_id)
		body.add_child(fig)
		var sat_all := true
		var inside := true
		var net_clear := true
		var heads_ok := true
		var heads_neg := true
		for st: Dictionary in seats:
			F.sit_on(fig, st)
			var r := _report(fig, st["seat"])
			if not _sat(r) or float(r["out"]) > 0.0 or bool(r["in_net"]):
				print("      %s at %s: hips %.3f over the plank, %.3f off its middle; knees %.3f; toes %.3f over the floor; %.3f outside the hull; toes in the net %s"
					% [body_id, st["seat"], r["hip_y"], r["hip_xz"], r["knee"], r["toe"], r["out"], r["in_net"]])
			sat_all = sat_all and _sat(r)
			inside = inside and float(r["out"]) <= 0.0
			net_clear = net_clear and not bool(r["in_net"])
			if (st["seat"] as Vector3).z < 0.0:   # the aft thwart: under the awning
				var hd: Vector3 = r["head"]
				var room := B.awning_y(hd.x, hd.z) - (hd.y + 0.14)
				print("      %s at %s: the head's top %.2f m under the awning" % [body_id, st["seat"], room])
				heads_ok = heads_ok and room >= 0.03
				heads_neg = heads_neg and room - 0.35 >= 0.03
		# the negatives: stood at a seat without sit_on; a seat at the thwart's outboard end; the mast thwart's sitters facing the bow
		var fs: Dictionary = seats[2]
		F.sit_on(fig, fs)
		fig.position = Vector3((fs["seat"] as Vector3).x, B.DECK_Y, (fs["seat"] as Vector3).z)
		var neg1 := _sat(_report(fig, fs["seat"]))
		var edge := (seats[0] as Dictionary).duplicate()
		var ez: float = (edge["seat"] as Vector3).z
		edge["seat"] = Vector3(-(B.deck_half_width(ez, B.DECK_Y + B.SEAT_Y) - 0.08), B.DECK_Y + B.SEAT_Y, ez)
		F.sit_on(fig, edge)
		var re := _report(fig, edge["seat"])
		print("      %s: a seat at the aft thwart's port end, %.3f outside the hull" % [body_id, re["out"]])
		var fwd := fs.duplicate()
		fwd["yaw"] = 0.0
		F.sit_on(fig, fwd)
		var rf := _report(fig, fwd["seat"])
		print("      %s: the mast thwart's sitter facing the bow, toes in the net %s" % [body_id, rf["in_net"]])
		ok("%s on every thwart seat (%d): hips over the plank, knees on it, toes on or over the floor" % [body_id, seats.size()], sat_all, neg1)
		ok("%s on every thwart seat: feet, toes and knees inside the hull" % body_id, inside, float(re["out"]) <= 0.0)
		ok("%s on every thwart seat: toes clear of the net's heap" % body_id, net_clear, not bool(rf["in_net"]))
		ok("%s on the aft thwart: the head under the awning" % body_id, heads_ok, heads_neg)
		fig.free()


func _sat(r: Dictionary) -> bool:
	return float(r["hip_xz"]) < 0.06 and float(r["hip_y"]) > 0.09 and float(r["hip_y"]) < 0.16 and float(r["knee"]) > -0.03 \
		and float(r["knee"]) < 0.15 and float(r["toe"]) > -0.015


func _report(fig: KCharFigure, seat: Vector3) -> Dictionary:
	var sk := fig.skeleton
	sk.force_update_all_bone_transforms()
	var in_parent := fig.transform * F.skeleton_in(fig, sk)
	var at := func(nm: String) -> Vector3:
		return in_parent * sk.get_bone_global_pose(sk.find_bone(nm)).origin
	var hips: Vector3 = at.call("Hips")
	var knee := minf((at.call("LeftLeg") as Vector3).y, (at.call("RightLeg") as Vector3).y)
	var toe := minf((at.call("LeftToeBase") as Vector3).y, (at.call("RightToeBase") as Vector3).y)
	var out := -INF
	var in_net := false
	for nm: String in ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftLeg", "RightLeg"]:
		var p: Vector3 = at.call(nm)
		out = maxf(out, absf(p.x) + 0.07 - B.deck_half_width(p.z, maxf(p.y, B.DECK_Y)))
		if nm.ends_with("ToeBase") and p.z + 0.07 > B.NET_Z0 and p.z < B.NET_Z1 and absf(p.x) < B.net_half_width(p.z):
			in_net = true
	return {"hip_y": hips.y - seat.y, "hip_xz": Vector2(hips.x - seat.x, hips.z - seat.z).length(), "knee": knee - seat.y,
		"toe": toe - B.DECK_Y, "out": out, "in_net": in_net, "head": at.call("Head")}


func _ride() -> void:
	var src := {"id": "fish.test", "kind": "ferry", "name": "test",
		"track": {"pts": [[0.0, 0.0, 0.0], [0.0, 0.0, 400.0]], "cum": [0.0, 400.0], "len": 400.0},
		"timeline": {"period": 120.0, "phase": 0.0, "segments": [
			{"dur": 30.0, "from": 20.0, "to": 20.0, "ease": "smooth", "name": "stop:a"},
			{"dur": 60.0, "from": 20.0, "to": 380.0, "ease": "linear", "name": "run"},
			{"dur": 30.0, "from": 380.0, "to": 380.0, "ease": "smooth", "name": "stop:b"}]},
		"cars": [{"k": 0, "off": 0.0, "b": 4.0, "sealed": false, "hull": KEY, "doors": [], "seats": [], "stand": []}],
		"stops": {}, "doorLag": 3.0, "doorClose": 3.0}
	var M := {"ride": {"sources": [src]}, "walk": {"frames": [{"id": "fish.test.0", "source": {"ride": "fish.test", "k": 0},
		"floors": [], "blocks": [], "vessel": KEY, "add_deck_collider": true}]}}
	R = RideCars.build(M)
	root.add_child(R)
	var h: Node3D = R.cars[0]["hull"]
	pivs = spec["pivots"]
	var found := 0
	for p: String in pivs:
		if h.find_child(p, true, false) != null:
			found += 1
	ok("the craft has its %d pivots" % pivs.size(), found == pivs.size(), h.find_child("Pivot_Propeller", true, false) != null)
	ride_ts = [[40.0, ""], [40.2, "a"]]
	for k in 20:
		ride_ts.append([40.2 + 0.25 * float(k + 1), ""])
	ri = 0
	phase = 3


func _ride_end() -> void:
	var h: Node3D = R.cars[0]["hull"]
	var moved := 0
	for p: String in pivs:
		if not h.find_child(p, true, false).transform.is_equal_approx(pose_a[p]):
			moved += 1
		else:
			print("      did not move: " + p)
	ok("every pivot moves with set_time under way (%d/%d)" % [moved, pivs.size()], moved == pivs.size())
	phase = 2
	print("%s: %d failed" % ["xa_fishing_boat_test", bad])
	quit(1 if bad > 0 else 0)
