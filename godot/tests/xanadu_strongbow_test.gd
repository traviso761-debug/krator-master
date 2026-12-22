extends SceneTree
## Strongbow on the Oidong scarp (xanadu/xa_strongbow_mount.gd): the town table's pin walked down to the spur's end face and the
## full design (the strongbow-today export) stood up there at one scale (strongbow/sb_seat.gd), with what people use at people's
## size (strongbow/sb_human.gd) and the lifts, halls, caravan and line fitted to it (strongbow/sb_refit.gd). Headless:
##   godot --headless --path godot --script res://tests/xanadu_strongbow_test.gd -- --drawn --no-grass --no-flora
## Every check has its negative. The passage checks use a person's capsule (0.35 x 1.8 m) and the built colliders.

const SbHuman := preload("res://strongbow/sb_human.gd")
const SbSeat := preload("res://strongbow/sb_seat.gd")
const SbRefit := preload("res://strongbow/sb_refit.gd")
const SbMount := preload("res://xanadu/xa_strongbow_mount.gd")

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var built_at := -1
var sb: Node3D = null
var rg: RefCounted = null
var space: PhysicsDirectSpaceState3D = null
var riding := false
var rider: CharacterBody3D = null
var ride_from := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name)
	else:
		fails += 1
		print("FAIL  ", name, "  ", detail)


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_d: float) -> bool:
	frame += 1
	if riding:
		return _ride()
	if built_at < 0:
		if (scene.get("oidong_sites") == null and frame < 6000) or frame < 30:
			return false
		rg = scene.get("region")
		sb = scene.get("strongbow")
		ok("the scene mounts Strongbow from the town table (sfgtxw10kr)", sb != null)
		if sb == null:
			return _end()
		_site()
		sb.call("build_now")
		if not bool(sb.get("built")):
			ok("the design's export builds", false)
			return _end()
		for l: Node in _refit().get("lifts"):
			l.set_physics_process(false)
		_refit().set_physics_process(false)
		built_at = Engine.get_physics_frames()
		return false
	if Engine.get_physics_frames() < built_at + 4:      # the bodies are in the space after a step
		return false
	space = sb.get_world_3d().direct_space_state
	_shell()
	_town()
	_ground()
	_lifts()
	_doors()
	_rooms()
	_caravan()
	_line()
	_ride_start()
	riding = true
	print("report: ", _rep(["rows", "stalls", "doors", "cleared", "drape", "rock", "colliders", "phase_ms", "metrics"]))
	return false


func _refit() -> Node3D:
	return sb.get("refit")


func _rep(keys: Array) -> Dictionary:
	var R: Dictionary = sb.get("report")
	var o := {}
	for k: String in keys:
		o[k] = R.get(k)
	return o


# ---------------------------------------------------------------- helpers: this frame's points, in the built colliders

func _w(p: Vector3) -> Vector3:
	return sb.global_transform * p


## the first thing under p within `down`, as a height in the mount's frame; -INF none
func _under(p: Vector3, down: float, skip: Array[RID] = []) -> float:
	var q := PhysicsRayQueryParameters3D.create(_w(p), _w(p - Vector3(0.0, down, 0.0)))
	q.exclude = skip
	var h := space.intersect_ray(q)
	return -INF if h.is_empty() else (sb.global_transform.affine_inverse() * (h["position"] as Vector3)).y


## what a shape at p (its middle) meets
func _meets(shape: Shape3D, p: Vector3, ry := 0.0, skip: Array[RID] = []) -> Array:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = shape
	q.transform = sb.global_transform * Transform3D(Basis(Vector3.UP, ry), p)
	q.exclude = skip
	return space.intersect_shape(q, 16)


## a person with feet at p meets nothing
func _stands(p: Vector3, skip: Array[RID] = []) -> bool:
	var c := CapsuleShape3D.new()
	c.radius = 0.35
	c.height = 1.8
	return _meets(c, p + Vector3(0.0, 0.98, 0.0), 0.0, skip).is_empty()


# ---------------------------------------------------------------- the checks

func _site() -> void:
	var W: Dictionary = sb.get("walk")
	var face := float(W["lip_h"]) - float(W["foot_h"])
	ok("the pin walks down to a face %.0f m high (lip %.0f, foot %.0f; %.0f to %.0f m from the pin)" % [face, W["lip_h"], W["foot_h"], W["lip_s"], W["foot_s"]],
		face > 400.0)
	var probe: Node3D = (load("res://xanadu/xa_strongbow_mount.gd") as GDScript).new()
	var n_pads := (rg.get("shapes") as Array).size()
	var apron := Vector2(18444.8, 8074.5) + Vector2(-0.936, -0.352) * 2300.0
	ok("  negative: from the lake's apron no face is found, and no bay laid", not bool(probe.call("site", rg, apron, Vector2(-0.936, -0.352))) and (rg.get("shapes") as Array).size() == n_pads)
	probe.free()
	var empty: Node3D = (load("res://xanadu/xa_strongbow_mount.gd") as GDScript).new()
	empty.call("build_now")
	ok("  negative: a mount with no ground builds nothing", not bool(empty.get("built")) and empty.get_child_count() == 0)
	empty.free()


func _shell() -> void:
	var d: Node3D = sb.get("arcology")
	var k := float(sb.get("design_k"))
	var W: Dictionary = sb.get("walk")
	var s := d.transform.basis.get_scale()
	var want := (float(W["table_h"]) - float(W["foot_h"])) / 900.0
	var even := func(v: Vector3) -> bool: return absf(v.x - v.y) < 0.001 and absf(v.z - v.y) < 0.001 and absf(v.y - want) < 0.001
	ok("the full design stands at one scale, %.1f%% of its 900 m on the drawn face" % [k * 100.0], even.call(s) and d.get_node("Buckets").get_child_count() >= 36 and d.get_node("Items").get_child_count() >= 6)
	ok("  negative: the face's height alone (the stand-in's squeeze) is not one scale", not even.call(Vector3(1.0, s.y, 1.0)))
	var top := -INF
	for b: Node in d.get_node("Buckets").get_children():
		var A := (b as MeshInstance3D).mesh.get_aabb()
		top = maxf(top, A.end.y)
	ok("its tower stands %.0f m over the lip (%.0f m drawn)" % [top, top * k], top > 55.0)
	# the storeys
	var R: Dictionary = (sb.get("report") as Dictionary)["rows"]
	ok("its storeys are a person's: %d rows a repeat, %.2f m floor to floor, on %d of its faces" % [R["rows"], R["storey_m"], R["buckets"]],
		int(R["buckets"]) == 1 and float(R["storey_m"]) > 3.2 and float(R["storey_m"]) < 4.0)
	ok("  negative: all seven rows would leave %.2f m" % (SbHuman.STOREY * k), SbHuman.STOREY * k < 2.7)


func _town() -> void:
	var k := float(sb.get("design_k"))
	var T: Dictionary = (sb.get("report") as Dictionary)["town"]
	var P: Array = T["plots"]
	ok("%d of the town's %d houses stand, at full size" % [T["kept"], T["houses"]], int(T["houses"]) == 438 and int(T["kept"]) >= 200 and int(T["kept"]) < 438)
	var worst := 0.0
	for p: Dictionary in P:
		worst = maxf(worst, absf(float((p["plot"] as Dictionary)["a"]) * 2.0 * k - float(p["w"])))
	ok("  each plot is its house's own width again (worst %.3f m off)" % worst, worst < 0.01)
	var D := SbHuman.data()
	var S := SbHuman.streets(D)
	var clash := func(A: Array) -> int:
		var n := 0
		for i in A.size():
			for j in i:
				if SbHuman.touch(A[i], A[j]):
					n += 1
		return n
	var boxes := P.map(func(p: Dictionary) -> Dictionary: return p["plot"])
	var on_street := boxes.filter(func(b: Dictionary) -> bool: return S.any(func(s: Dictionary) -> bool: return SbHuman.touch(b, s, -SbHuman.GAP))).size()
	ok("  no house stands in another, or in a street or on the line (%d, %d)" % [clash.call(boxes), on_street], clash.call(boxes) == 0 and on_street == 0)
	var all := SbHuman.lots(D).map(func(q: Dictionary) -> Dictionary: return SbHuman.plot(q, 1.0 / k))
	ok("  negative: all of them at full size would (%d pairs)" % clash.call(all), clash.call(all) > 100)
	var publics := SbHuman.lots(D).filter(func(q: Dictionary) -> bool: return bool(q["civic"]))
	var have := P.map(func(p: Dictionary) -> String: return p["id"])
	var lost := publics.filter(func(q: Dictionary) -> bool: return not have.has(q["id"]))
	ok("  every public building is among them (%d)" % publics.size(), publics.size() >= 10 and lost.is_empty(), str(lost.map(func(q: Dictionary) -> String: return q["key"])))
	# seated: on the hillside each house goes up or down whole, its floor on the ground before its door, a footing under what hangs
	var X: Transform3D = (sb.get("arcology") as Node3D).transform
	var hash := SbHuman.plot_hash(P)
	var lo := {}
	var hi := {}
	for n: Node in (sb.get("arcology") as Node3D).get_node("Buckets").get_children():
		if not SbHuman.is_town(n as MeshInstance3D):
			continue
		for v: Vector3 in ((n as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			if v.y > SbSeat.FLOOR + 90.0:
				continue
			var i := SbHuman.house_at(v, P, hash, 0.2)
			if i >= 0:
				lo[i] = minf(float(lo.get(i, INF)), v.y)
				hi[i] = maxf(float(hi.get(i, -INF)), v.y)
	var off := 0.0
	var step := 0.0
	var gap := -INF
	var low_top := INF
	var lean := 0.0
	var feet := 0
	for i: int in lo:
		var h: Dictionary = P[i]
		var y0 := float(h["level"]) + float(h["y"])
		# (its foundation is drawn up to 2.3 m under its floor)
		off = maxf(off, maxf(lo[i] - y0 - 0.3, y0 - lo[i] - 3.4) * k)
		if not bool(h["extra"]):
			step = maxf(step, (float(h["level"]) - float(h["front"])) * k)
			low_top = minf(low_top, (float(hi[i]) - float(h["high"])) * k)
		lean = maxf(lean, (float(h["high"]) - float(h["low"])) * k)
		if float(h["level"]) - float(h["low"]) > 0.6:
			var c := X * Vector3((h["plot"]["o"] as Vector2).x + SbHuman.PAGE.x, float(h["level"]) + 1.0, (h["plot"]["o"] as Vector2).y + SbHuman.PAGE.z)
			var at := _under(c, 3.0)
			feet += 1
			gap = maxf(gap, (c.y - 1.0 * k) - at if at > -INF else 99.0)
	ok("  %d houses stand level on their floors (worst %.2f m out of it), their doors at the ground (worst step %.2f m), none sunk (lowest top %.1f m over the hill)" % [lo.size(), off, step, low_top],
		lo.size() == P.size() and off < 0.1 and step < 0.3 and low_top > 1.5)
	ok("  negative: leaned with the slope a house would be up to %.1f m out of level" % lean, lean > 3.0)
	ok("  a footing stands under each of the %d that overhang the slope (worst %.2f m under its floor)" % [feet, gap], feet > 50 and gap < 0.1)


func _ground() -> void:
	var k := float(sb.get("design_k"))
	var X: Transform3D = sb.call("design_xf")
	var over := func(x: float, y: float, z: float) -> float:      # the ground over a point of the design
		var m := X * Vector3(x, y, z)
		return float(sb.call("height_at", m.x, m.z)) - m.y
	var worst := 0.0
	for x: float in [-88.0, 0.0, 88.0]:
		for z: float in [-54.0, -30.0, 0.0, 60.0, 140.0, 220.0]:
			worst = maxf(worst, absf(over.call(x, SbSeat.FLOOR, z)))
	ok("the bay is open to its back wall and the foot is one floor (worst %.2f m off)" % worst, worst < 0.35)
	ok("  negative: beside the bay the scarp stands (%.0f m over the floor)" % over.call(-300.0, SbSeat.FLOOR, -54.0), over.call(-300.0, SbSeat.FLOOR, -54.0) > 100.0)
	# the lip: the design's plateau, and the world's table under it, below the floor of what stands there
	var rock := SbSeat.rock_of(sb.get("arcology"))
	var high := -INF
	var past := -INF
	for v: Vector3 in (rock.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		if v.y < -20.0:
			continue
		if SbSeat.LIP_BOX.has_point(Vector2(v.x, v.z)) and v.x > -500.0:
			high = maxf(high, v.y)
		elif v.x > 150.0 and v.x < 500.0 and v.z < -60.0 and v.z > -160.0:
			past = maxf(past, v.y)
	ok("the lip's plateau lies under the toll post, yard and gatehouse (its highest %.2f m off their floor)" % high, high <= 0.0)
	ok("  negative: where it was not cut it rolls %.1f m over it" % past, past > 1.5)
	var tab := -INF
	for x in range(-500, -100, 25):
		for z in range(-145, -20, 15):
			tab = maxf(tab, over.call(float(x), 0.0, float(z)))
	ok("  and the world's table lies under it too (%.2f m)" % tab, tab < 0.0)
	# the cliff's ends are let into the scarp: at the taper's end the design's face stands behind the drawn one
	var out := 0
	var n := 0
	for v: Vector3 in (rock.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		if (v.x < -SbMount.FACE_TO.x / k or v.x > SbMount.FACE_TO.y / k) and v.y > -880.0 and v.y < -60.0:
			n += 1
			if over.call(v.x, v.y, v.z) < 0.0:
				out += 1
	ok("the cliff's ends go into the scarp (%d of %d end points stand out of it)" % [out, n], n > 20 and float(out) < 0.1 * float(n))
	# past the spur, where the scarp turns away, nothing of the design's plateau hangs before it
	var hang := -INF
	var ends := 0
	for v: Vector3 in (rock.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		if v.x > 460.0 / k and v.y > -400.0 and v.z < -60.0:
			ends += 1
			hang = maxf(hang, -over.call(v.x, v.y, v.z) * 1.0)
	ok("its plateau's east end hangs before no cliff (%d corners, the highest %.1f m over the ground)" % [ends, hang], hang < 12.0)
	ok("  negative: a corner of the wedge that hung there stood %.0f m over it" % -over.call(510.0 / k, -163.0, -290.0), -over.call(510.0 / k, -163.0, -290.0) > 100.0)
	var S := SbSeat.rock_shape(rock).get_faces()
	var F := rock.mesh.get_faces()
	var down := Vector2i.ZERO
	for i in range(0, F.size(), 3):
		down += Vector2i(int(SbSeat.floor_down(S, i)), int(SbSeat.floor_down(F, i)))
	ok("a walker meets the rock's floors from above (%d face down)" % down.x, down.x == 0)
	ok("  negative: as the design winds them %d do" % down.y, down.y > 1000)
	sb.call("prefetch_ground")
	var gw := 0.0
	for p: Vector2 in [Vector2(-200, -300), Vector2(0, 0), Vector2(120, 250), Vector2(-48, 130), Vector2(37, -133)]:
		var wp: Vector3 = sb.transform * Vector3(p.x, 0.0, p.y)
		gw = maxf(gw, absf(float(sb.call("height_at", p.x, p.y)) - (float(rg.call("height_at", wp.x, wp.z)) - sb.transform.origin.y)))
	ok("the worker's ground grid reads the region's ground (worst %.2f m)" % gw, gw < 0.5)
	var wp2: Vector3 = sb.transform * Vector3(37.0, 0.0, -133.0)
	var gw2 := absf(float(sb.call("height_at", 37.0, -133.0)) + 30.0 - (float(rg.call("height_at", wp2.x, wp2.z)) - sb.transform.origin.y))
	ok("  negative: 30 m off it would read wrong (%.1f m)" % gw2, gw2 > 29.0)


func _lifts() -> void:
	var L: Array = _refit().get("lifts")
	ok("three working lifts stand in the design's own shafts", L.size() == 3)
	for l: Node3D in L:
		var car: AnimatableBody3D = l.get("car")
		var skip: Array[RID] = [car.get_rid()]
		var deck: Vector3 = l.get("deck_size")
		var id := str(l.get("lift_id"))
		var stops: Array = l.get("stops")
		var y0 := float(stops[0]["y"])
		var y1 := float(stops[stops.size() - 1]["y"])
		# the shaft: the car's own box, its canopy too, all the way up
		var box := BoxShape3D.new()
		box.size = Vector3(deck.x, 2.7, deck.z)
		var hits := 0
		var y := y0
		while true:
			hits += 0 if _meets(box, l.transform * Vector3(0.0, y + 1.5, 0.0), l.rotation.y, skip).is_empty() else 1
			if y >= y1:
				break
			y = minf(y + 2.0, y1)
		ok("  %s: a %.1f m car runs %.0f m clear of the shell" % [id, deck.x, y1 - y0], hits == 0 and deck.x > 2.5, "%d places" % hits)
		# each stop: its landing level with the car, and a person walks from one to the other upright
		var off := 0.0
		var stuck := []
		var edge := float((SbRefit.CARS[id] as Dictionary)["edge"]) * float(sb.get("design_k"))
		for s: Dictionary in stops:
			var a := l.transform * Vector3(0.0, float(s["y"]) + 1.2, edge + 0.9)
			off = maxf(off, absf(_under(a, 3.0, skip) - (a.y - 1.2)))
			for t in range(0, 9):
				var p := l.transform * Vector3(0.0, float(s["y"]) + 0.08, lerpf(0.0, edge + 1.2, float(t) / 8.0))
				if not _stands(p, skip):
					stuck.append("%s %.1f m out" % [s["y"], (p - l.transform * Vector3(0.0, float(s["y"]), 0.0)).length()])
		ok("  %s: its %d stops land on the design's decks (worst %.2f m off), the way out clear" % [id, stops.size(), off], off < 0.15 and stuck.is_empty(), str(stuck))
		var mid := l.transform * Vector3(0.0, (y0 + float(stops[1]["y"])) * 0.5 + 1.2, edge + 0.9)
		ok("  negative: between its stops there is no landing", absf(_under(mid, 3.0, skip) - (mid.y - 1.2)) > 0.5)
		# it runs
		l.call("call_to_stop", stops.size() - 1)
		for i in 4000:
			l.call("step_lift", 1.0 / 30.0)
			if int(l.get("_stop_idx")) == stops.size() - 1:
				break
		ok("  %s: called, it comes to its top stop" % id, absf(float(l.get("_car_y")) - y1) < 0.01)


func _doors() -> void:
	var k := float(sb.get("design_k"))
	var X: Transform3D = sb.call("design_xf")
	for id: String in SbRefit.DOORS:
		var D: Array = SbRefit.DOORS[id]
		var c := X * ((D[0] as Vector3) + SbRefit.PAGE)
		var axis := Vector3(0.0, 0.0, 1.0)
		if id.contains("T1"):
			axis = Vector3((D[0] as Vector3).x, 0.0, (D[0] as Vector3).z - 127.872).normalized()
		elif id.contains("neck"):
			axis = Vector3((D[0] as Vector3).x, 0.0, (D[0] as Vector3).z - 127.872).normalized()
		var shut := []
		for t: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			if not _stands(c + axis * t + Vector3(0.0, 0.06, 0.0)):
				shut.append(t)
		ok("a person walks upright through %s" % id, shut.is_empty(), str(shut))
		var side := axis.cross(Vector3.UP) * (float(D[1]) * k + 1.6)
		var wall := false
		for t: float in [-1.6, -0.8, 0.0, 0.8, 1.6]:
			wall = wall or not _stands(c + side + axis * t + Vector3(0.0, 0.06, 0.0)) or not _stands(c - side + axis * t + Vector3(0.0, 0.06, 0.0))
		ok("  negative: beside it stands a wall", wall)


func _rooms() -> void:
	var M: Dictionary = _refit().get("metrics")
	var X: Transform3D = sb.call("design_xf")
	var F: Array = M["hall_floors"]
	ok("two furnished halls, %d pieces of furniture" % M["props"], int(M["interiors"]) == 2 and int(M["props"]) >= 7)
	var a: Vector3 = F[0]
	var b: Vector3 = F[1]
	var c := X * (SbRefit.LOBBY_HALL + SbRefit.PAGE)
	var core := X * (Vector3(0.0, 0.25, 127.872) + SbRefit.PAGE)
	var far := 0.0
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			far = maxf(far, Vector2(a.x + sx * 8.9 - core.x, a.z + sz * 12.9 - core.z).length())
	ok("the grand lobby hall stands inside the lobby rotunda, on its floor (its corner %.1f m from the core, the glass at %.1f)" % [far, 59.4 * X.basis.x.length()],
		far < 59.4 * X.basis.x.length() and absf(a.y - c.y) < 0.06)
	# out of its open side, round the head of the great stair and in along the gangway to the core's door (metres about the core)
	var way := [Vector2(22.3, -2.0), Vector2(17.0, -1.5), Vector2(13.5, 2.0), Vector2(5.5, 9.5), Vector2(2.6, 12.8), Vector2(2.6, 22.5), Vector2(1.2, 24.3), Vector2(0.0, 24.3), Vector2(0.0, 11.5)]
	var shut := []
	for i in way.size() - 1:
		var steps := int(ceil((way[i] as Vector2).distance_to(way[i + 1]) / 0.4))
		for j in steps + 1:
			var q := (way[i] as Vector2).lerp(way[i + 1], float(j) / float(steps))
			var p := Vector3(core.x + q.x, a.y + 0.12, core.z + q.y)
			if not _stands(p) and not _stands(p + Vector3(0.0, 0.14, 0.0)):     # (or up on the stair's lowest tread, 0.24 m)
				shut.append("%.1f, %.1f" % [q.x, q.y])
	ok("  a person walks from it to the core's door and lift L1", shut.is_empty(), str(shut))
	ok("  negative: straight to the core they would meet the great stair", not _stands(Vector3(core.x + 16.0, a.y + 0.12, core.z + 5.0)))
	ok("  negative: its back wall is shut", not _stands(a + Vector3(7.28, 0.12, 0.0)))
	var roof := -INF
	for m: Node in (_refit().get("interiors_root") as Node3D).get_children():
		if m is MeshInstance3D and str(m.name).begins_with("ArcologyGrandLobby"):
			roof = maxf(roof, ((m as MeshInstance3D).transform * (m as MeshInstance3D).mesh.get_aabb()).end.y)
	var gallery := (X * (Vector3(43.0, 9.0, 127.872) + SbRefit.PAGE)).y
	ok("  its ceiling clears a person by %.1f m, its roof the gallery over it by %.2f m" % [SbRefit.LOBBY_HALL_SIZE.y - 1.8, gallery - roof], gallery - roof > 0.0 and SbRefit.LOBBY_HALL_SIZE.y > 3.5)
	var post := X * (Vector3(SbRefit.LIP_HALL_X, 900.0, SbRefit.POST_WALL_Z) + SbRefit.PAGE)
	var gap := post.z - (b.z + SbRefit.LIP_HALL_SIZE.z * 0.5 + 0.93)
	ok("the lip's customs hall backs on the toll post's wall (%.2f m)" % gap, gap >= 0.0 and gap < 0.3 and absf(b.y - post.y - 0.42) < 0.02)
	var north := true
	for t: float in [3.0, 4.0, 5.5, 7.0]:
		north = north and _stands(Vector3(b.x, post.y + 0.06, b.z - 6.0 - t))
	ok("  it opens on the caravan yard", north)
	var untex := 0
	for m: Node in (_refit().get("interiors_root") as Node3D).find_children("*", "MeshInstance3D", true, false):
		var mt := (m as MeshInstance3D).material_override
		if mt is StandardMaterial3D and (mt as StandardMaterial3D).albedo_texture == null and not (mt as StandardMaterial3D).emission_enabled:
			untex += 1
	ok("  every face of both is textured", untex == 0, str(untex))


## the name of what a query met (the collider's shape)
func _name(h: Dictionary) -> String:
	var b := h["collider"] as CollisionObject3D
	return str((b.shape_owner_get_owner(b.shape_find_owner(int(h["shape"]))) as Node).name)


func _caravan() -> void:
	var R: PackedVector3Array = _refit().get("route")
	ok("a caravan of %d yaks walks a %d-point road" % [_refit().get("metrics")["caravan_beasts"], R.size()], int(_refit().get("metrics")["caravan_beasts"]) == 3 and R.size() > 60)
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 1.9, 2.2)
	var shut := func(P: PackedVector3Array) -> Array:
		var o := []
		for p: Vector3 in P:
			# (but for the roadway itself: on the slope it comes up beside the beast)
			var m := _meets(box, p + Vector3(0.0, 1.5, 0.0)).filter(func(h: Dictionary) -> bool: return not _name(h) in ["Bucket_bucket_8", "Bucket_bucket_34"])
			if not m.is_empty():
				o.append("%d, %d %s" % [p.x, p.z, _name(m[0])])
		return o
	var off := 0.0
	for p: Vector3 in R:
		off = maxf(off, absf(p.y - SbRefit.STREET_UP - float(sb.call("height_at", p.x, p.z))))
	var s: Array = shut.call(R)
	var sunk := 0.0
	var paved := 0
	for p: Vector3 in R:
		# (the last way up to the plaza is the forecourt's grass: no paving there, the ground itself)
		var top := maxf(_under(p + Vector3(0.0, 0.6, 0.0), 1.6), float(sb.call("height_at", p.x, p.z)))
		sunk = maxf(sunk, absf(top - p.y))
		paved += 1 if top > float(sb.call("height_at", p.x, p.z)) + 0.01 else 0
	ok("  its beasts walk on the roadway (worst %.2f m off it; %d of %d points paved)" % [sunk, paved, R.size()], sunk < 0.45 and paved > R.size() * 0.85)
	ok("  the road lies on the ground (worst %.2f m) and is clear for a laden yak" % off, off < 0.05 and s.is_empty(), str(s))
	var X: Transform3D = sb.call("design_xf")
	var straight := PackedVector3Array()
	for t in 21:
		var q := Vector2(-260.0, 300.0).lerp(Vector2(-110.0, 224.87), float(t) / 20.0)
		var m := X * (Vector3(q.x, 0.0, q.y) + SbRefit.PAGE)
		straight.append(Vector3(m.x, float(sb.call("height_at", m.x, m.z)), m.z))
	ok("  negative: the page's own straight road runs through the fallen hull (%d of 21 points)" % (shut.call(straight) as Array).size(), (shut.call(straight) as Array).size() >= 4)
	var before: float = (_refit().get("_caravan_trains")[0] as Dictionary)["s"]
	for i in 60:
		_refit().call("step_caravan_trains", 1.0 / 30.0)
	ok("  it moves", absf(float((_refit().get("_caravan_trains")[0] as Dictionary)["s"]) - before) > 1.0)


func _line() -> void:
	var t: Node3D = _refit().get("train")
	ok("the derelict train stands on the line: %d cars" % _refit().get("metrics")["train_cars"], t != null and int(_refit().get("metrics")["train_cars"]) == 2 and str(t.get("state_mode")) == "derelict")
	var L: PackedVector3Array = _refit().get("line")
	var off := 0.0
	var worst := 0
	var under_rubble := 0
	var ground := INF
	for i in L.size():
		var p := L[i] + (L[mini(i + 1, L.size() - 1)] - L[maxi(i - 1, 0)]).normalized().cross(Vector3.UP) * 2.0     # beside the rails, on the bed
		# the cliff's rubble lies over the last of it, the rails run in under that
		var d := _under(p + Vector3(0.0, 0.6, 0.0), 3.0) - p.y
		if d > 0.1 and i >= L.size() - 4:
			under_rubble += 1
			continue
		d = absf(d)
		if d > off:
			off = d
			worst = i
		ground = minf(ground, p.y - float(sb.call("height_at", p.x, p.z)))
	ok("  its rails lie on the design's bed (worst %.2f m off; the last %d of %d points under the rubble), the bed out of the ground (%.2f m at least)" % [off, under_rubble, L.size(), ground], off < 0.2 and ground > 0.1, "at point %d of %d" % [worst, L.size()])
	var mid := L[SbRefit.LINE_CUTS / 2] + (L[SbRefit.LINE_CUTS / 2 + 1] - L[SbRefit.LINE_CUTS / 2]).normalized().cross(Vector3.UP) * 9.0
	mid.y = float(sb.call("height_at", mid.x, mid.z)) + 3.0
	ok("  negative: 9 m off its middle there is no bed", _under(mid, 2.2) == -INF)
	var inside := 0
	for c: Dictionary in t.get("cars"):
		var body: Node3D = c["body"]
		var bx := BoxShape3D.new()
		bx.size = Vector3(3.2, 2.2, 22.0)
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = bx
		q.transform = body.global_transform * Transform3D(Basis.IDENTITY, Vector3(0.0, 2.6, 0.0))
		for h: Dictionary in space.intersect_shape(q, 8):
			if not t.is_ancestor_of(h["collider"] as Node):
				inside += 1
	ok("  nothing of the town or the wreck stands in the train", inside == 0, str(inside))


## the open world has moved its origin under the town (by SHIFT): the cars and the train are where their shafts and rails are, and a
## person standing in L1's car is carried from the lobby to the first drum's deck
const SHIFT := Vector3(-640.0, 12.0, 410.0)

func _ride_start() -> void:
	sb.position += SHIFT
	var l: Node3D = _refit().get("lifts")[0]
	l.call("call_to_stop", 0)
	for i in 4000:
		if int(l.get("_stop_idx")) == 0:
			break
		l.call("step_lift", 1.0 / 30.0)
	rider = CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.4
	c.height = 1.8
	cs.shape = c
	cs.position.y = 0.9
	rider.add_child(cs)
	sb.add_child(rider)
	rider.position = l.transform * Vector3(0.0, 0.25, 0.0)
	l.call("call_to_stop", 1)
	l.set_physics_process(true)
	physics_frame.connect(_ride_step)
	ride_from = Engine.get_physics_frames()


func _ride_step() -> void:
	rider.velocity = Vector3(0.0, rider.velocity.y - 9.8 / 60.0, 0.0) if not rider.is_on_floor() else Vector3.ZERO
	rider.move_and_slide()


func _ride() -> bool:
	var l: Node3D = _refit().get("lifts")[0]
	if Engine.get_physics_frames() < ride_from + 10 or (int(l.get("_stop_idx")) != 1 and Engine.get_physics_frames() < ride_from + 1200):
		return false
	physics_frame.disconnect(_ride_step)
	var top := float((l.get("stops") as Array)[1]["y"])
	var off := 0.0
	for q: Node3D in _refit().get("lifts"):
		var p := (q.get("car") as Node3D).position
		off = maxf(off, Vector2(p.x, p.z).length())
	ok("after the world's origin moves the lifts' cars are in their shafts (%.2f m off)" % off, off < 0.05)
	var L: PackedVector3Array = _refit().get("line")
	var far := 0.0
	for c: Dictionary in _refit().get("train").get("cars"):
		var p := sb.global_transform.affine_inverse() * (c["body"] as Node3D).global_position
		var near := INF
		for i in L.size() - 1:
			near = minf(near, p.distance_to(Geometry3D.get_closest_point_to_segment(p, L[i], L[i + 1])))
		far = maxf(far, near)
	ok("  and the train on its rails (%.2f m off)" % far, far < 1.0)
	ok("  negative: left behind they would be %.0f m off" % SHIFT.length(), SHIFT.length() > 100.0)
	var R: PackedVector3Array = _refit().get("route")
	var stray := 0.0
	var beasts := 0
	for g: Dictionary in (_refit().get("_caravan_trains")[0] as Dictionary)["rigs"]:
		var p := sb.global_transform.affine_inverse() * (g["beast_root"] as Node3D).global_position
		var near := INF
		for i in R.size() - 1:
			near = minf(near, p.distance_to(Geometry3D.get_closest_point_to_segment(p, R[i], R[i + 1])))
		stray = maxf(stray, near)
		beasts += 1
	ok("  and the caravan's %d yaks on their road (%.2f m off)" % [beasts, stray], beasts == 3 and stray < 0.5)
	var y := (l.transform.affine_inverse() * rider.position).y
	ok("a person rides L1 from the lobby to the first drum's deck (%.1f of %.1f m)" % [y, top], absf(y - top) < 0.5)
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
