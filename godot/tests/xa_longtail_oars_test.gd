# The long-tail ferry's oarsmen (godot/krator/xa_longtail_ferry.gd, the sweep variant `xanadu_longtail_ferry_sweep`):
# three scullers on raised thwarts aft, each pulling a pair of oars posed from the character rig's `row` clip.
# Checks, each with a negative:
#   - the spec's rowers stand where the builder puts them (seat(k), 1 mm) and the craft has its six oar pivots (the
#     negative: an oar the craft lacks, Pivot_Oar_3_S, is not found)
#   - the hands stay on the oars: KCharFigure bodies (mpfb_male, mpfb_female) at the seats playing `row`, held at the
#     same clip time as the oars, keep each palm within 7.5 cm of its oar's grip over the stroke (the negative: the oars
#     half a stroke out of step lose the hands). Needs godot/data/characters/pieces (git-ignored): SKIP without them
#   - the blades: every blade goes under water in the drive and is clear of it over the recovery and at the rest the
#     ferry holds at a stop (the negative: an oar on a thole 0.4 m higher never reaches the water)
#   - the oars clear the canopy's posts (12 cm, axis to post) and their neighbours (16 cm) through the stroke (the
#     negative: a post where the engine-era layout had it, z -3.95, is struck)
#   - the rowers' footboards and thwarts are on the deck's colliders (a ray down meets each at its height; the negative: a
#     ray beside the footboard meets the floor), and a walker passes the first two rowers along the port side to the third
#     (the negative: up the centreline the first thwart stops it)
#   - RideCars.set_time moves the oars under way, and at a stop they come to the rest and hold (the negative: under way
#     the clock does not sit at the rest)
#   - the bench seats (both variants): the specs' bench_seats are bench_seats(variant), each on the top of a bench's
#     collider (the negative: a point in the aisle is on none); figures of both bodies seated by sit_on() on every seat
#     have their hips over the plank, their knees on it (not sunk, not floating) and their toes on or over the floor (the
#     negative: a figure stood at the seat as its clip's origin, as a seat point with no sit_on leaves it), and their
#     feet, toes and knees inside the hull's planking (the negative: the forward row's seat in the bench half's middle,
#     facing straight ahead, where the narrowing bow puts the feet through the side)
#   godot --headless --path godot --script res://tests/xa_longtail_oars_test.gd
extends SceneTree

const B := preload("res://krator/xa_longtail_ferry.gd")
const KEY := "xanadu_longtail_ferry_sweep"
const DIR := "res://data/characters"
const HAND_TOL := 0.075

var bad := 0
var spec: Dictionary
var phase := 0
var frames := 0
var body: AnimatableBody3D
var walker: CharacterBody3D
var walks: Array = []
var wi := 0
var R: RideCars
var hl: Node3D
var ride_ts: Array = []
var ri := 0
var way_a := {}
var way_moved := 0
var way_rt := 0.0
var stop_a := {}
var stop_rt := []


func ok(name: String, pass_: bool, neg: bool = false) -> void:
	var r := pass_ and not neg
	if not r:
		bad += 1
	print(("PASS  " if r else "FAIL  ") + name + (" (its negative passed)" if neg else ""))


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	spec = RideCars.WATERCRAFT_SPECS[KEY]
	var proto: Node3D = (B.build("sweep") as Dictionary)["proto"]
	root.add_child(proto)
	# --- the rowers and the pivots
	var rowers: Array = spec.get("rowers", [])
	var seats_ok := rowers.size() == 3
	for k in rowers.size():
		seats_ok = seats_ok and ((rowers[k] as Dictionary)["seat"] as Vector3).distance_to(B.seat(k)) < 0.001
	var found := 0
	for p: String in B.OAR_PIVOTS:
		var n := proto.find_child(p, true, false)
		if n != null and n.has_meta("xa_oar") and (spec["pivots"] as Array).has(p):
			found += 1
	ok("three rowers on their seats (seat(k)), six oar pivots in the craft and its spec (%d)" % found, seats_ok and found == 6,
		proto.find_child("Pivot_Oar_3_S", true, false) != null)
	# --- the hands on the oars
	await _hands(proto)
	# --- the blades
	var drive_ok := true
	var dry_ok := true
	for p: String in B.OAR_PIVOTS:
		var pn := proto.find_child(p, true, false) as Node3D
		var st := _blade_track(pn)
		drive_ok = drive_ok and float(st["min"]) < -0.05
		dry_ok = dry_ok and float(st["rec_min"]) > 0.0 and float(st["rest"]) > 0.05
		if not (float(st["min"]) < -0.05 and float(st["rec_min"]) > 0.0 and float(st["rest"]) > 0.05):
			print("      %s: deepest %.2f, lowest over the recovery %.2f, at the rest %.2f" % [p, st["min"], st["rec_min"], st["rest"]])
	var p0 := proto.find_child("Pivot_Oar_0_S", true, false) as Node3D
	var keep := p0.position
	p0.position += Vector3(0, 0.4, 0)
	var high := _blade_track(p0)
	p0.position = keep
	var s0 := _blade_track(p0)
	print("      Pivot_Oar_0_S: the blade's middle from %.2f (the finish) to %.2f; at the rest %.2f" % [s0["min"], s0["max"], s0["rest"]])
	ok("every blade goes under water in the drive, and is clear of it over the recovery and at the rest", drive_ok and dry_ok,
		float(high["min"]) < -0.05)
	# --- the clearances
	var post_min := INF
	var nb_min := INF
	var old_post := INF
	for i in 24:
		var t := B.ROW_CYCLE * float(i) / 24.0
		var segs := {}
		for p: String in B.OAR_PIVOTS:
			var pn := proto.find_child(p, true, false) as Node3D
			B.pose_oar(pn, t)
			segs[p] = _oar_axis(pn)
		for p: String in B.OAR_PIVOTS:
			var s := float((proto.find_child(p, true, false) as Node3D).get_meta("xa_oar")[1])
			for z: float in B.POSTS_Z:
				post_min = minf(post_min, _seg_to_post(segs[p], s, z))
			old_post = minf(old_post, _seg_to_post(segs[p], s, -3.95))
		for side: String in ["P", "S"]:
			for k in 2:
				nb_min = minf(nb_min, _seg_seg(segs["Pivot_Oar_%d_%s" % [k, side]], segs["Pivot_Oar_%d_%s" % [k + 1, side]]))
	print("      nearest post %.2f m, nearest neighbour oar %.2f m (the old post at z -3.95: %.2f m)" % [post_min, nb_min, old_post])
	ok("the oars clear the canopy's posts (>= 0.12 m) and each other (>= 0.16 m) through the stroke", post_min >= 0.12 and nb_min >= 0.16,
		old_post >= 0.12)
	# --- the bench seats
	_seat_specs()
	await _seated(proto)
	proto.free()
	# --- the deck: the stations' colliders and a walk past the rowers
	body = AnimatableBody3D.new()
	body.name = "Ferry"
	root.add_child(body)
	RideCars.attach_watercraft_hull(body, KEY, true)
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
	walker.position = Vector3(50, 50, 50)
	var dy := float(spec["deck_y"])
	walks = [
		{"name": "a walker passes the first two rowers along the port side to the third", "from": Vector3(-0.68, dy + 0.02, -1.0), "kind": "side"},
		{"name": "(negative) up the centreline", "from": Vector3(0.0, dy + 0.02, -1.0), "kind": "centre"},
	]
	walker.position = walks[0]["from"]
	phase = 1


func _physics_process(delta: float) -> bool:
	if phase == 1:   # one physics frame for the body's shapes, then the rays
		frames += 1
		if frames > 2:
			_stations()
			phase = 2
			frames = 0
		return false
	if phase == 2:
		var w: Dictionary = walks[wi]
		walker.velocity = Vector3(0, walker.velocity.y - 9.8 * delta, -1.6)
		walker.move_and_slide()
		frames += 1
		if frames >= 200:
			var p := walker.global_position
			print("      %s: from z %.2f to z %.2f, x %.2f, y %.3f" % [w["kind"], (w["from"] as Vector3).z, p.z, p.x, p.y])
			w["z"] = p.z
			w["y"] = p.y
			wi += 1
			frames = 0
			if wi < walks.size():
				walker.position = walks[wi]["from"]
				walker.velocity = Vector3.ZERO
			else:
				var dy := float(spec["deck_y"])
				var side: Dictionary = walks[0]
				ok(str(side["name"]), float(side["z"]) < -4.2 and absf(float(side["y"]) - dy) < 0.05, float(walks[1]["z"]) < -4.2)
				walker.queue_free()
				_ride()
		return false
	if phase == 3:   # one set_time a physics frame, as the game calls it
		var e: Array = ride_ts[ri]
		R.set_time(float(e[0]))
		match str(e[1]):
			"way_a":
				for p: String in B.OAR_PIVOTS:
					way_a[p] = (hl.find_child(p, true, false) as Node3D).transform
			"way_b":
				for p: String in B.OAR_PIVOTS:
					if not (hl.find_child(p, true, false) as Node3D).transform.is_equal_approx(way_a[p]):
						way_moved += 1
				way_rt = B.row_clip_time(hl)
			"stop_a":
				for p: String in B.OAR_PIVOTS:
					stop_a[p] = (hl.find_child(p, true, false) as Node3D).transform
				stop_rt.append(B.row_clip_time(hl))
			"stop_b":
				var held := true
				for p: String in B.OAR_PIVOTS:
					held = held and (hl.find_child(p, true, false) as Node3D).transform.is_equal_approx(stop_a[p])
				stop_rt.append(B.row_clip_time(hl))
				var rest := absf(float(stop_rt[0]) - B.ROW_REST_T) < 1e-4 and absf(float(stop_rt[1]) - B.ROW_REST_T) < 1e-4
				print("      under way %d/6 oars moved (the clock at %.2f s); at the stop the clock at %.2f and %.2f s" % [way_moved, way_rt, stop_rt[0], stop_rt[1]])
				ok("set_time strokes the oars under way, and at a stop they come to the rest and hold", way_moved == 6 and rest and held,
					absf(way_rt - B.ROW_REST_T) < 1e-4)
		ri += 1
		if ri >= ride_ts.size():
			print("%s: %d failed" % ["xa_longtail_oars_test", bad])
			quit(1 if bad > 0 else 0)
			phase = 4
		return false
	return phase == 4


func _seat_specs() -> void:
	var all := true
	var n := []
	for v: String in ["engine", "sweep"]:
		var sp: Dictionary = RideCars.WATERCRAFT_SPECS["xanadu_longtail_ferry" + ("_sweep" if v == "sweep" else "")]
		var want := B.bench_seats(v)
		var got: Array = sp.get("bench_seats", [])
		n.append(got.size())
		all = all and got.size() == want.size()
		var boxes := B.deck_shapes(v)
		for i in mini(got.size(), want.size()):
			var a: Dictionary = got[i]
			all = all and (a["seat"] as Vector3).distance_to(want[i]["seat"]) < 0.001 and str(a["clip"]) == str(want[i]["clip"])
			all = all and _on_box_top(boxes, a["seat"])
	var aisle := _on_box_top(B.deck_shapes("engine"), Vector3(0.0, B.DECK_Y + B.SEAT_Y, -3.5))
	ok("the bench seats (engine %d, sweep %d) are bench_seats(), each on a bench collider's top" % [n[0], n[1]], all and n[0] == 12 and n[1] == 4, aisle)


func _on_box_top(boxes: Array, p: Vector3) -> bool:
	for e: Dictionary in boxes:
		var c: Vector3 = (e["transform"] as Transform3D).origin
		var h: Vector3 = (e["shape"] as BoxShape3D).size * 0.5
		if absf(p.y - (c.y + h.y)) < 0.01 and absf(p.x - c.x) < h.x - 0.05 and absf(p.z - c.z) < h.z:
			return true
	return false


## figures sat by sit_on on every bench seat of both variants (the hull's frame is the same): hips over the plank, knees on
## it, toes on or over the floor, and the feet, toes and knees inside the hull's planking (its inner half-breadth there)
func _seated(proto: Node3D) -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		print("SKIP  the seated figures: no godot/data/characters/pieces in this checkout")
		return
	var all := true
	var inside := true
	var n := 0
	for body_id: String in ["mpfb_male", "mpfb_female"]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, body_id)
		proto.add_child(fig)
		await process_frame
		for v: String in ["engine", "sweep"]:
			for st: Dictionary in RideCars.WATERCRAFT_SPECS["xanadu_longtail_ferry" + ("_sweep" if v == "sweep" else "")]["bench_seats"]:
				B.sit_on(fig, st)
				var r := _sit_report(fig, st["seat"])
				n += 1
				if not _sat(r) or float(r["out"]) > 0.0:
					print("      %s %s at %s: hips %.3f over the plank, %.3f off its middle; knees %.3f; toes %.3f over the floor; %.3f outside the hull"
						% [body_id, v, st["seat"], r["hip_y"], r["hip_xz"], r["knee"], r["toe"], r["out"]])
				all = all and _sat(r)
				inside = inside and float(r["out"]) <= 0.0
		# the negatives: the figure stood at a seat as its clip's origin (no sit_on), and a seat in the bench half's middle
		# on the forward row (where the hull narrows under it)
		var fs: Dictionary = (RideCars.WATERCRAFT_SPECS[KEY]["bench_seats"] as Array)[3]
		B.sit_on(fig, fs)
		fig.position = Vector3((fs["seat"] as Vector3).x, B.DECK_Y, (fs["seat"] as Vector3).z)
		var neg1 := _sat(_sit_report(fig, fs["seat"]))
		var mid := fs.duplicate()
		mid["yaw"] = 0.0
		var z: float = (fs["seat"] as Vector3).z
		mid["seat"] = Vector3((B.AISLE + B.deck_half_width(z, B.DECK_Y + B.SEAT_Y) - 0.01) * 0.5, B.DECK_Y + B.SEAT_Y, z)
		B.sit_on(fig, mid)
		var neg2 := float(_sit_report(fig, mid["seat"])["out"]) <= 0.0
		print("      %s: the bench half's middle on the forward row, %.3f outside the hull" % [body_id, _sit_report(fig, mid["seat"])["out"]])
		ok("%s on every bench seat (%d): hips over the plank, knees on it, toes on or over the floor" % [body_id, n], all, neg1)
		ok("%s on every bench seat: feet, toes and knees inside the hull" % body_id, inside, neg2)
		fig.free()
		all = true
		inside = true
		n = 0


func _sat(r: Dictionary) -> bool:
	return float(r["hip_xz"]) < 0.06 and float(r["hip_y"]) > 0.09 and float(r["hip_y"]) < 0.16 		and float(r["knee"]) > -0.03 and float(r["knee"]) < 0.15 and float(r["toe"]) > -0.015


func _sit_report(fig: KCharFigure, seat: Vector3) -> Dictionary:
	var sk := fig.skeleton
	sk.force_update_all_bone_transforms()
	var in_parent := fig.transform * B.skeleton_in(fig, sk)
	var at := func(nm: String) -> Vector3:
		return in_parent * sk.get_bone_global_pose(sk.find_bone(nm)).origin
	var hips: Vector3 = at.call("Hips")
	var knee := minf((at.call("LeftLeg") as Vector3).y, (at.call("RightLeg") as Vector3).y)
	var toe := minf((at.call("LeftToeBase") as Vector3).y, (at.call("RightToeBase") as Vector3).y)
	var out := -INF
	for nm: String in ["LeftFoot", "RightFoot", "LeftToeBase", "RightToeBase", "LeftLeg", "RightLeg"]:
		var p: Vector3 = at.call(nm)
		out = maxf(out, absf(p.x) + 0.07 - B.deck_half_width(p.z, maxf(p.y, B.DECK_Y)))   # 7 cm: the shoe's or the knee's half
	return {"hip_y": hips.y - seat.y, "hip_xz": Vector2(hips.x - seat.x, hips.z - seat.z).length(), "knee": knee - seat.y,
		"toe": toe - B.DECK_Y, "out": out}


## the palms of figures at the seats against their oars' grips, over the stroke (and half a stroke out of step)
func _hands(proto: Node3D) -> void:
	if not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path(DIR + "/pieces/mpfb_male")):
		print("SKIP  the hands on the oars: no godot/data/characters/pieces in this checkout")
		return
	var worst := 0.0
	var worst_off := INF
	for body_id: String in ["mpfb_male", "mpfb_female"]:
		var figs: Array = []
		for k in 3:
			var fig := KCharFigure.new()
			fig.load_body(DIR, body_id)
			root.add_child(fig)
			fig.position = B.seat(k)
			fig.rotation.y = PI
			fig.play("row")
			figs.append(fig)
		await process_frame
		var off_max := 0.0
		for i in 24:
			var t := B.ROW_CYCLE * float(i) / 24.0
			for k in 3:
				var fig: KCharFigure = figs[k]
				fig.player.seek(t, true)
				fig.skeleton.force_update_all_bone_transforms()
			for off: float in [0.0, B.ROW_CYCLE * 0.5]:
				var m := 0.0
				for k in 3:
					for s: float in [-1.0, 1.0]:
						var pn := proto.find_child("Pivot_Oar_%d_%s" % [k, "S" if s > 0.0 else "P"], true, false) as Node3D
						B.pose_oar(pn, t + off)
						var grip := pn.global_transform * Vector3(0, 0, B.oar_inboard(k, s))
						m = maxf(m, grip.distance_to(_palm(figs[k], "Right" if s > 0.0 else "Left")))
				if off == 0.0:
					worst = maxf(worst, m)
				else:
					off_max = maxf(off_max, m)
		worst_off = minf(worst_off, off_max)
		for f: KCharFigure in figs:
			f.free()
	print("      the palms at most %.3f m from their grips (half a stroke out of step: %.3f m)" % [worst, worst_off])
	ok("the rowers' hands stay on the oars through the stroke (both bodies, %.1f cm)" % (HAND_TOL * 100.0), worst <= HAND_TOL, worst_off <= HAND_TOL)


func _palm(fig: KCharFigure, S: String) -> Vector3:
	var sk := fig.skeleton
	var ph := sk.get_bone_global_pose(sk.find_bone(S + "Hand")).origin
	var pm := sk.get_bone_global_pose(sk.find_bone(S + "HandMiddle1")).origin
	return sk.global_transform * ph.lerp(pm, 0.7)


## the blade's middle over the stroke: its lowest (the drive), its lowest over the recovery (1.3-1.9 s), at the rest
func _blade_track(pn: Node3D) -> Dictionary:
	var ks: Array = pn.get_meta("xa_oar")
	var lo := B.oar_inboard(int(ks[0]), float(ks[1])) * B.OAR_RATIO
	var out := {"min": INF, "max": -INF, "rec_min": INF, "rest": 0.0}
	for i in 48:
		var t := B.ROW_CYCLE * float(i) / 48.0
		B.pose_oar(pn, t)
		var y := (pn.transform * Vector3(0, 0, -lo)).y
		out["min"] = minf(out["min"], y)
		out["max"] = maxf(out["max"], y)
		if t >= 1.3 and t <= 1.9:
			out["rec_min"] = minf(out["rec_min"], y)
	B.pose_oar(pn, B.ROW_REST_T)
	out["rest"] = (pn.transform * Vector3(0, 0, -lo)).y
	return out


## the oar's axis in the hull's frame: the grip's end to the blade's tip
func _oar_axis(pn: Node3D) -> Array:
	var ks: Array = pn.get_meta("xa_oar")
	var li := B.oar_inboard(int(ks[0]), float(ks[1]))
	return [pn.transform * Vector3(0, 0, li + 0.08), pn.transform * Vector3(0, 0, -li * B.OAR_RATIO - 0.29)]


func _seg_seg(a: Array, b: Array) -> float:
	var c := Geometry3D.get_closest_points_between_segments(a[0], a[1], b[0], b[1])
	return c[0].distance_to(c[1])


## a canopy post on side s at z, as the builder draws it (its gilt foot on the gunwale up to its capital), and the nearest
## the oar's axis comes to it
func _seg_to_post(seg: Array, s: float, z: float) -> float:
	var xg := s * (B.half_beam(z) - 0.06)
	var yb := B.sheer(z) - 0.02
	var xr := s * (B.CANOPY_HALF - 0.12)
	var yt := B._canopy_y(xr) - 0.05
	var a := Vector3(xg, yb, z)
	var m := Vector3(lerpf(xg, xr, 0.15), lerpf(yb, yt, 0.5), z)
	var c := Vector3(xr, yt, z)
	return minf(_seg_seg(seg, [a, m]), _seg_seg(seg, [m, c]))


## the stations on the deck's colliders: a ray down meets each footboard at the rower's origin and each thwart at its top
func _stations() -> void:
	var all := true
	for k in 3:
		var O := B.seat(k)
		all = all and absf(_ray_y(Vector3(0.0, 0.0, O.z - 0.14)) - O.y) < 0.02
		all = all and absf(_ray_y(Vector3(0.0, 0.0, O.z + 0.28)) - (O.y + B.SEAT_TOP)) < 0.02
	var beside := _ray_y(Vector3(0.6, 0.0, float(B.ROW_Z[0]) - 0.14))
	ok("the rowers' footboards and thwarts stand on the deck's colliders", all, absf(beside - B.seat(0).y) < 0.02)


func _ray_y(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 2.0, p.z), Vector3(p.x, -1.0, p.z))
	var hit := root.get_world_3d().direct_space_state.intersect_ray(q)
	return INF if hit.is_empty() or hit["collider"] != body else (hit["position"] as Vector3).y


func _ride() -> void:
	body.free()
	var src := {"id": "ferry.test", "kind": "ferry", "name": "test",
		"track": {"pts": [[0.0, 0.0, 0.0], [0.0, 0.0, 400.0]], "cum": [0.0, 400.0], "len": 400.0},
		"timeline": {"period": 120.0, "phase": 0.0, "segments": [
			{"dur": 30.0, "from": 20.0, "to": 20.0, "ease": "smooth", "name": "stop:a"},
			{"dur": 60.0, "from": 20.0, "to": 380.0, "ease": "linear", "name": "run"},
			{"dur": 30.0, "from": 380.0, "to": 380.0, "ease": "smooth", "name": "stop:b"}]},
		"cars": [{"k": 0, "off": 0.0, "b": 4.0, "sealed": false, "hull": KEY, "doors": [], "seats": [], "stand": []}],
		"stops": {}, "doorLag": 3.0, "doorClose": 3.0}
	var M := {"ride": {"sources": [src]}, "walk": {"frames": [{"id": "ferry.test.0", "source": {"ride": "ferry.test", "k": 0},
		"floors": [], "blocks": [], "vessel": KEY, "add_deck_collider": true}]}}
	R = RideCars.build(M)
	root.add_child(R)
	hl = R.cars[0]["hull"]
	ride_ts = []
	for k in 41:   # under way, a quarter second a frame: the oars stroke
		ride_ts.append([40.0 + 0.1 * float(k), "way_a" if k == 30 else ("way_b" if k == 40 else "")])
	for k in 41:   # at the far stop: the stroke runs on to the rest and holds
		ride_ts.append([100.0 + 0.25 * float(k), "stop_a" if k == 30 else ("stop_b" if k == 40 else "")])
	ri = 0
	phase = 3
