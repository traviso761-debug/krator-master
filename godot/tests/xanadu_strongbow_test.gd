extends SceneTree
## Strongbow on the Oidong scarp (xanadu/xa_strongbow_mount.gd): the town table's pin walked down to the spur's end face and the
## full design (the strongbow-today export) stood up there at one scale (strongbow/sb_seat.gd), with what people use at people's
## size (strongbow/sb_human.gd) and the lifts, halls, caravan and line fitted to it (strongbow/sb_refit.gd). Headless:
##   godot --headless --path godot --script res://tests/xanadu_strongbow_test.gd -- --drawn --no-grass --no-flora
## Every check has its negative. The passage checks use a person's capsule (0.35 x 1.8 m) and the built colliders.

const SbHuman := preload("res://strongbow/sb_human.gd")
const SbSeat := preload("res://strongbow/sb_seat.gd")
const SbRefit := preload("res://strongbow/sb_refit.gd")
const SbHomes := preload("res://strongbow/sb_homes.gd")
const SbFurnish := preload("res://strongbow/sb_furnish.gd")
const SbRooms := preload("res://strongbow/sb_rooms.gd")
const SbInner := preload("res://strongbow/sb_inner.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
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
		_wall()
		sb.call("build_now")
		if not bool(sb.get("built")):
			ok("the design's export builds", false)
			return _end()
		for l: Node in _refit().get("lifts"):
			l.set_physics_process(false)
		_refit().set_physics_process(false)
		_stand_rooms()
		built_at = Engine.get_physics_frames()
		return false
	if Engine.get_physics_frames() < built_at + 4:      # the bodies are in the space after a step
		return false
	if hill_at >= 0:
		if Engine.get_physics_frames() < hill_at + 4:
			return false
		_hill_walk()
		scene.set_process(true)
		scene.set_physics_process(true)
		_ride_start()
		riding = true
		return false
	space = sb.get_world_3d().direct_space_state
	_shell()
	_town()
	_ground()
	_lifts()
	_doors()
	_steps()
	_ways()
	_scree()
	_rooms()
	_arcology()
	_caravan()
	_line()
	hill_at = Engine.get_physics_frames()
	print("report: ", _rep(["rows", "stalls", "doors", "cleared", "drape", "rock", "colliders", "phase_ms", "metrics", "rooms"]))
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
	var dn_apron: Vector2 = ((scene.get("oidong_sites") as Node3D).get("lip_dir") as Vector2) if (scene.get("oidong_sites") != null and (scene.get("oidong_sites") as Node3D).get("lip_dir") is Vector2) else -(sb.get("into") as Vector2)
	var apron := (sb.get("foot") as Vector2) + dn_apron * 1800.0
	ok("  negative: from the lake's apron no face is found, and no bay laid", not bool(probe.call("site", rg, apron, dn_apron)) and (rg.get("shapes") as Array).size() == n_pads)
	probe.free()
	var empty: Node3D = (load("res://xanadu/xa_strongbow_mount.gd") as GDScript).new()
	empty.call("build_now")
	ok("  negative: a mount with no ground builds nothing", not bool(empty.get("built")) and empty.get_child_count() == 0)
	empty.free()


## THE WALL: the Great Cataract and the table's edge in line with Strongbow (the owner, 2026-12-23: "line it up"). In the mount's
## frame, x south along the wall, z out from it
func _wall() -> void:
	var os: Node3D = scene.get("oidong_sites")
	var F: Dictionary = os.get("fall")
	var lip: Vector2 = F["lip"]
	var inv := sb.transform.affine_inverse()
	var L := inv * Vector3(lip.x, 0.0, lip.y)
	var from: Vector2 = F["from"]
	var L0 := inv * Vector3(from.x, 0.0, from.y)
	var way: Vector2 = F["dir"]
	var square := rad_to_deg(way.angle_to(Vector2(sb.transform.basis.z.x, sb.transform.basis.z.z)))
	ok("the Great Cataract stands on Strongbow's wall: %.0f m south, %.0f m off its line, %.2f degrees off square" % [L.x, L.z, square],
		absf(L.z) < 40.0 and absf(square) < 1.0 and L.x > 780.0 and L.x < 1200.0)
	ok("  negative: the drawn lip is %.0f m behind it" % -L0.z, L0.z < -400.0)
	# the town's face is the wall's line, whatever step the two walks that read it end on (land baked anew turned it by 2.65 degrees)
	ok("the face is the wall's line where the walks read it a step off (here by %.2f degrees)" % float((sb.get("walk") as Dictionary)["read_off"]),
		SbMount.face_way(way.rotated(deg_to_rad(2.65)), way).distance_to(way) < 1e-6 and SbMount.face_way(way.rotated(deg_to_rad(-3.6)), way).distance_to(way) < 1e-6)
	var far_line := way.rotated(deg_to_rad(20.0))
	ok("  negative: a line 20 degrees off is another cliff's, and with none the reading stands", SbMount.face_way(way, far_line) == way and SbMount.face_way(way, Vector2.ZERO) == way)
	# the cliff's line: where the ground passes half way down, walked in from the plain
	var line := func() -> Array:
		var out: Array = []
		for i in range(60):
			var x := 400.0 + float(i) * 20.0
			var at := -INF
			for k in range(70):
				var z := 200.0 - float(k) * 10.0
				if _drawn(x, z) > -300.0:
					at = z
					break
			out.append(at)
		return out
	var worst := func(A: Array) -> Vector2:
		var off := 0.0
		var jog := 0.0
		for i in A.size():
			off = maxf(off, absf(float(A[i]) + 25.0))
			if i > 0:
				jog = maxf(jog, absf(float(A[i]) - float(A[i - 1])))
		return Vector2(off, jog)
	var now: Vector2 = worst.call(line.call())
	ok("one cliff runs from Strongbow past the fall, 1.2 km: %.0f m off its line at most, no step over %.0f m" % [now.x, now.y], now.x <= 65.0 and now.y <= 40.0)
	# no hollow under the lip's height on the table brought out, the river's own bed aside
	var holes := 0
	var n := 0
	for i in range(56):
		for j in range(25):
			var x := 430.0 + float(i) * 20.0
			if absf(x - L.x) < 90.0:
				continue
			n += 1
			if _drawn(x, -80.0 - float(j) * 20.0) < float(F["lip_h"]) - 1.0:
				holes += 1
	ok("the table behind it is whole: %d of %d places under the lip's height" % [holes, n], holes == 0)
	# the river goes over the lip, and from the pool on
	var near := INF
	var P: Array = []
	for S: Dictionary in rg.get("region_streams"):
		if str(S["id"]) == "xd.river.17":
			P = S["pts"]
	for q: Variant in P:
		near = minf(near, Vector2(float(q[0]), float(q[1])).distance_to(lip))
	ok("Keb Riwā runs over the lip (%.1f m from its line)" % near, near < 8.0)
	# below the fall the two rivers run in beds, not trenches (on a steep hillside, or where they meet on a slope, they undercut
	# their own banks: 17 and 25 m)
	var cut := func(id: String, from_w: float) -> Vector3:
		var most := Vector3.ZERO
		for S: Dictionary in rg.get("region_streams"):
			if str(S["id"]) != id:
				continue
			for q: Variant in S["pts"]:
				var p := Vector2(float(q[0]), float(q[1]))
				var w := (p - lip).dot(way)
				if w < from_w or not (rg.call("lake_at", p.x, p.y) as Dictionary).is_empty():
					continue
				var bed := float(rg.call("height_at", p.x, p.y))
				rg.set("riv_on", false)
				var d := float(rg.call("height_at", p.x, p.y)) - bed
				rg.set("riv_on", true)
				if d > most.x:
					most = Vector3(d, (p - lip).dot(Vector2(way.y, -way.x)), w)
		return most
	var c17: Vector3 = cut.call("xd.river.17", 20.0)
	var c19: Vector3 = cut.call("xd.river.19", 20.0)
	ok("below the fall Keb Riwā's bed is cut %.1f m deep at most (at %.0f, %.0f from the lip), Jeḍ Ḍrāi's %.1f m (%.0f, %.0f)" % [c17.x, c17.y, c17.z, c19.x, c19.y, c19.z],
		c17.x > 0.5 and c19.x > 0.5 and maxf(c17.x, c19.x) < 12.0)
	var step: Vector3 = cut.call("xd.river.17", -1.0)
	ok("  negative: from the lip on, the cliff's own step reads as %.0f m" % step.x, step.x > 50.0)
	_pool(os, lip, way)
	# the plain sees it: a line from 3 m over the ground to a third and two thirds of the way up the curtain
	var sees := func(top: Vector2, d: Vector2) -> Vector2i:
		var good := 0
		var all := 0
		for i in range(8):
			for j in range(8):
				var x := 1400.0 + float(i) * 200.0
				var z := 300.0 + float(j) * 200.0
				var e := _drawn(x, z)
				if e > -500.0:
					continue
				all += 1
				var E := sb.transform * Vector3(x, 0.0, z)
				E.y = e + 3.0
				var clear := true
				for f: float in [0.33, 0.67]:
					var T := Vector3(top.x + d.x * 25.0, float(F["lip_h"]) - 500.0 * f, top.y + d.y * 25.0)
					for k in range(2, 98):
						var p := E.lerp(T, float(k) / 100.0)
						if float(rg.call("height_at", p.x, p.z)) > p.y:
							clear = false
							break
					if not clear:
						break
				if clear:
					good += 1
		return Vector2i(good, all)
	var s1: Vector2i = sees.call(lip, way)
	ok("the south shore sees the fall from %d of %d places" % [s1.x, s1.y], s1.y > 20 and float(s1.x) / float(s1.y) > 0.6)
	# (the drawn river's ravine climbs back from the line, so half way down it stands no farther off)
	var was: Vector2 = _landless(func() -> Vector2: return worst.call(line.call()))
	ok("  negative: without the land laid the cliff leaves the line by %.0f m (65 allowed)" % was.x, was.x > 65.0)


## THE POOL takes the lakes' water, and the fall's dressing (KFallDress, where it is) stands on the curtain's own foot in it;
## the rock behind the water leans out over the ground's cliff, inside the curtain
func _pool(os: Node3D, lip: Vector2, way: Vector2) -> void:
	var R: Dictionary = (os.get("records") as Array).filter(func(r: Dictionary) -> bool: return str(r["id"]) == "oidong.great_cataract")[0]
	var k: KWater = os.get_script().call("fall_water", R)
	var at := k.curtain_at(0.5, 1.0)
	var f: Array = R["foot"]
	var foot := Vector2(at[0], at[2])
	var lake: Dictionary = rg.call("lake_at", foot.x, foot.y)
	ok("the fall as the water's dressing reads it lands in the pool, %.1f m out, %.2f m off its level" % [(foot - lip).dot(way), at[1] - float(f[1])],
		not lake.is_empty() and str(lake.get("id", "")).contains("cataract.pool") and absf(at[1] - float(f[1])) < 0.6)
	var far := foot + way * 90.0
	ok("  negative: 90 m farther out is no pool", (rg.call("lake_at", far.x, far.y) as Dictionary).is_empty())
	# its water is the lakes' (no colour of its own), and the river out of it begins on it, not on its own bare bed
	ok("  the pool is in the lakes' own colour", not lake.has("colour"))
	var S: Dictionary = (rg.get("region_streams") as Array).filter(func(q: Dictionary) -> bool: return str(q["id"]) == "xd.river.17")[0]
	var led := 0
	for run: Array in rg.call("stream_runs", S):
		var rows: Array = rg.call("_led_out", S, run)
		if rows.size() == run.size():
			continue
		led += 1
		var n := rows.size() - run.size()
		var on := 0.0
		var wet := true
		for i in n:
			wet = wet and absf(float(rows[i][2]) - float(lake["level"]) - 0.06) < 0.001 and str((rg.call("lake_at", rows[i][0], rows[i][1]) as Dictionary).get("id", "")) == str(lake["id"])
			if i > 0:
				on += Vector2(float(rows[i][0]) - float(rows[i - 1][0]), float(rows[i][1]) - float(rows[i - 1][1])).length()
		var gap := Vector2(float(rows[n][0]) - float(rows[n - 1][0]), float(rows[n][1]) - float(rows[n - 1][1])).length()
		ok("  the river out of it begins %.0f m back on its water, level with it, and goes on down its bed %.1f m past the edge" % [on, gap], wet and on >= 40.0 and gap < 14.0)
		# past the edge its water eases down onto its bed: never standing deep over it (past the bed's brink it hung metres up), never climbing
		var deep := 0.0
		var climb := 0.0
		for i in range(n, rows.size()):
			deep = maxf(deep, float(rows[i][2]) - float(rg.call("height_at", rows[i][0], rows[i][1])))
			climb = maxf(climb, minf(float(rows[i][2]) - float(rows[i - 1][2]), float(rows[i][2]) - float(run[i - n][2])))
		ok("  below the pool it stands up to %.2f m over its bed, and nowhere climbs (%.2f m)" % [deep, climb], deep > 0.5 and deep < 1.45 and climb < 0.01)
		var own: float = lake["lead_out"]
		lake.erase("lead_out")
		ok("  negative: a lake that does not ask leaves its river's run alone", (rg.call("_led_out", S, run) as Array).size() == run.size())
		lake["lead_out"] = own
	ok("  one run is begun so (%d)" % led, led == 1)
	var dress := (os.get("placed") as Dictionary).has("fall_dress")
	ok("  its mist is the dressing's or the station's own, one of them (%s)" % ("dressed" if dress else "the station's"), os.get_node("GreatCataract").has_node("CauldronMist") != dress)
	var tm := TriangleMesh.new()
	tm.create_from_faces((os.get_node("ScarpFace") as MeshInstance3D).mesh.get_faces())
	var side := Vector2(-way.y, way.x)
	var least := INF
	var most := -INF
	for u: float in [-60.0, -40.0, -25.0, -10.0, 0.0, 10.0, 25.0, 40.0, 60.0]:
		for d: float in [40.0, 100.0, 200.0, 300.0, 400.0]:
			var a := lip + side * u + way * 160.0
			var b := lip + side * u - way * 30.0
			var y := float(R["lip"][1]) - d
			var h := tm.intersect_segment(Vector3(a.x, y, a.y), Vector3(b.x, y, b.y))
			var q: Vector3 = h["position"] if not h.is_empty() else Vector3(b.x, y, b.y)
			var out := (Vector2(q.x, q.z) - lip).dot(way)
			least = minf(least, out - 20.0 * sqrt(d / 500.0))
			if absf(u) < 20.0:
				most = maxf(most, out - 80.0 * sqrt(d / 500.0))
	ok("the rock leans out behind the fall and beside it (%.1f m past what hides the ground's cliff), and stays behind the water (%.1f m)" % [least, -most], least > 0.0 and most < -5.0)


## what `f` returns with the land that was laid out to the wall's line taken away
func _landless(f: Callable) -> Variant:
	var lands: Array = rg.get("lands")
	var keep := lands.duplicate()
	var lb: Rect2 = ((scene.get("oidong_sites") as Node3D).get("land") as Dictionary).get("box", Rect2())
	lands.clear()
	rg.call("_invalidate_box_all", lb.position.x, lb.position.y, lb.end.x, lb.end.y)
	var out: Variant = f.call()
	lands.append_array(keep)
	rg.call("_invalidate_box_all", lb.position.x, lb.position.y, lb.end.x, lb.end.y)
	return out


## the drawn ground at a point of the mount's frame, scene metres
func _drawn(x: float, z: float) -> float:
	var w := sb.transform * Vector3(x, 0.0, z)
	return float(rg.call("height_at", w.x, w.z))


func _shell() -> void:
	var d: Node3D = sb.get("arcology")
	var k := float(sb.get("design_k"))
	var W: Dictionary = sb.get("walk")
	var s := d.transform.basis.get_scale()
	var want := (float(W["table_h"]) - float(W["foot_h"])) / 900.0
	var even := func(v: Vector3) -> bool: return absf(v.x - v.y) < 0.001 and absf(v.z - v.y) < 0.001 and absf(v.y - want) < 0.001
	ok("the full design stands at one scale, %.1f%% of its 900 m on the drawn face" % [k * 100.0], even.call(s) and d.get_node("Buckets").get_child_count() + int((sb.get("report") as Dictionary)["standins"]) >= 36 and d.get_node("Items").get_child_count() >= 6)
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
	var homes: Node3D = sb.get("homes")
	if homes != null:
		_homes(homes, P, k, X)
		var by := {}
		for L: Dictionary in homes.get("lots"):
			by[L["id"]] = L
		for i in P.size():
			if by.has(P[i]["id"]):
				var L: Dictionary = by[P[i]["id"]]
				var b: Array = L["bounds"]
				lo[i] = (float(L["y"]) - SbHomes.OVER - X.origin.y) / k
				if bool(P[i]["extra"]) == false:
					lo[i] = float(lo[i]) + float(P[i]["y"])
				hi[i] = (float(L["y"]) + float(b[4]) - X.origin.y) / k
	for n: Node in (sb.get("arcology") as Node3D).get_node("Buckets").get_children():
		if homes != null or not SbHuman.is_town(n as MeshInstance3D):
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


## the share of a house's sides that is wall at a person's height: rays in at 1.4 m, nine a side, that meet it before its middle
func _cover(F: PackedVector3Array, b: Array) -> float:
	var tm := TriangleMesh.new()
	if F.is_empty() or not tm.create_from_faces(F):
		return 0.0
	var c := Vector3((float(b[0]) + float(b[3])) * 0.5, 1.4, (float(b[2]) + float(b[5])) * 0.5)
	var hx := (float(b[3]) - float(b[0])) * 0.5
	var hz := (float(b[5]) - float(b[2])) * 0.5
	var n := 0
	for i in 9:
		var f := ((i + 0.5) / 4.5 - 1.0) * 0.8
		for s: float in [-1.0, 1.0]:
			if not tm.intersect_segment(c + Vector3(f * hx, 0.0, s * (hz + 1.0)), c + Vector3(f * hx, 0.0, 0.0)).is_empty():
				n += 1
			if not tm.intersect_segment(c + Vector3(s * (hx + 1.0), 0.0, f * hz), c + Vector3(0.0, 0.0, f * hz)).is_empty():
				n += 1
	return n / 36.0


## the houses are whole (strongbow/sb_homes.gd): the page's own kit, not the export's far copies
func _homes(homes: Node3D, P: Array, k: float, X: Transform3D) -> void:
	var M: Dictionary = homes.get("metrics")
	var Ls: Array = homes.get("lots")
	ok("every house standing is drawn whole from its kit (%d, %d as plain boxes; %d with the hill taken out of them, %d open with their rooms)" % [Ls.size(), M["massing"], M["in_hill"], M["hollow"]],
		Ls.size() == P.size() and int(M["massing"]) == 0 and not M.has("unknown") and int(M["hollow"]) > 0)
	var town := (sb.get("arcology") as Node3D).get_node("Buckets").get_children().filter(func(n: Node) -> bool: return SbHuman.is_town(n as MeshInstance3D)).size()
	ok("  and the export's far copies of them are gone (%d of %d left)" % [town, int((sb.get("report") as Dictionary)["standins"]) + town], town == 0)
	var faces := {}
	var size_off := 0.0
	for n: Node in homes.get("city_root").get_node("Buildings").get_children():
		var mm := (n as MultiMeshInstance3D).multimesh
		var key := str(n.get_meta("krator_proto", "")).get_slice(":", 1).get_slice("#", 0)
		var id := "%s %s" % [key, str(n.name).rsplit("_c", true, 1)[0]]
		size_off = maxf(size_off, ((n as Node3D).transform.basis.get_scale() - Vector3.ONE).length())
		if key != "" and not faces.has(id):
			faces[id] = mm.mesh.get_faces()
	ok("  at their own size, not the shell's (%.3f off)" % size_off, size_off < 0.001 and homes.transform.basis.is_equal_approx(Basis.IDENTITY))
	var far := KratorWorld.build(SbMount.CASE)
	var town_b := far.get_node("Buckets").get_children().filter(func(n: Node) -> bool: return SbHuman.is_town(n as MeshInstance3D))
	var all := SbHuman.lots(SbHuman.data())
	var good := []
	var bad := []
	for key: String in ["xa_scrap_house", "xa_scrap_row", "xa_scrap_court", "xa_scrap_glint"]:
		var F := PackedVector3Array()
		for id: String in faces:
			if id.get_slice(" ", 0) == key:
				F.append_array(faces[id])
		var L: Array = Ls.filter(func(q: Dictionary) -> bool: return q["key"] == key)
		var q: Dictionary = all.filter(func(o: Dictionary) -> bool: return o["key"] == key)[1]
		if L.is_empty():
			good.append(0.0)
			continue
		good.append(snappedf(_cover(F, L[0]["bounds"]), 0.01))
		var B := SbHuman.plot(q, 1.0)
		var G := PackedVector3Array()
		for n: Node in town_b:
			for v: Vector3 in (n as MeshInstance3D).mesh.get_faces():
				var u := Vector2(v.x - SbHuman.PAGE.x, v.z - SbHuman.PAGE.z) - (B["o"] as Vector2)
				G.append(Vector3(u.dot(B["t"]), v.y - SbHuman.PAGE.y, u.dot(B["n"])))
		bad.append(snappedf(_cover(G, L[0]["bounds"]), 0.01))
	far.free()
	ok("  a house, a row, a court and a glint house have their walls at a person's height (%s of their sides)" % str(good), good.min() >= 0.8)
	ok("  negative: the export's far copies have not (%s)" % str(bad), bad.size() == 4 and bad.max() < 0.8 and bad.min() < 0.3)
	# the walls the hill is taken out to are where the kit draws them, and its rooms have a floor
	var wide := func(key: String) -> Vector2:      # half its width and how far back its back wall is, 1 m up
		var F := PackedVector3Array()
		for id: String in faces:
			if id.get_slice(" ", 0) == key:
				F.append_array(faces[id])
		var tm := TriangleMesh.new()
		tm.create_from_faces(F)
		var ex := []
		var ez := []
		for i in 9:
			var f := (float(i) - 4.0) * 0.5
			for s: float in [-1.0, 1.0]:
				var h := tm.intersect_segment(Vector3(s * 30.0, 1.0, f), Vector3(0.0, 1.0, f))
				ex.append(absf((h["position"] as Vector3).x) if not h.is_empty() else 0.0)
			var g := tm.intersect_segment(Vector3(f, 1.0, -30.0), Vector3(f, 1.0, 0.0))
			ez.append(-(g["position"] as Vector3).z if not g.is_empty() else 0.0)
		ex.sort()
		ez.sort()
		return Vector2(ex[9], ez[4])
	var fit := func(key: String, like: String) -> float:
		var w := SbHomes._walls(like)
		var e: Vector2 = wide.call(key)
		return maxf(absf(e.x - w.end.x), absf(e.y + w.position.y))
	ok("  the walls it knows are the ones the kit draws (a house's %.2f m off, a row's %.2f)" % [fit.call("xa_scrap_house", "xa_scrap_house"), fit.call("xa_scrap_row", "xa_scrap_row")],
		float(fit.call("xa_scrap_house", "xa_scrap_house")) < 0.25 and float(fit.call("xa_scrap_row", "xa_scrap_row")) < 0.25)
	ok("  negative: a row's are not a house's (%.2f m off)" % fit.call("xa_scrap_house", "xa_scrap_row"), float(fit.call("xa_scrap_house", "xa_scrap_row")) > 2.0)
	var tank := PackedVector3Array()
	for id: String in faces:
		if id.get_slice(" ", 0) == "xa_scrap_tank_house":
			tank.append_array(faces[id])
	var drum := TriangleMesh.new()
	drum.create_from_faces(tank)
	var off := 0.0
	for i in 8:      # (its back half, from the middle out: the hill cut too narrow showed as grass up the wall inside)
		var h := drum.intersect_segment(Vector3(0.0, 1.2, 0.0), Vector3(0.0, 1.2, 0.0) + Vector3(cos(PI + (i + 0.5) * PI / 8.0), 0.0, sin(PI + (i + 0.5) * PI / 8.0)) * 6.0)
		off = maxf(off, absf(Vector2((h["position"] as Vector3).x, (h["position"] as Vector3).z).length() - SbHomes._walls("xa_scrap_tank_house").end.x) if not h.is_empty() else INF)
	ok("  and a tank's drum (%.2f m off)" % off, off < 0.1)
	ok("  their ground floors are boarded (%d rooms' floors)" % int(M.get("floors", 0)), int(M.get("floors", 0)) >= int(M["hollow"]) and homes.has_node("Floors"))
	_inner(homes.get_node("Inner"), faces)
	_hill(homes, P, k)
	_inside(homes)


## WHAT IS SOLID INSIDE A HOUSE IS DRAWN (strongbow/sb_inner.gd): `faces`, a name beginning with its kind -> what the kit draws of it
func _inner(inner: Node3D, faces: Dictionary) -> void:
	var F := {}
	for id: String in faces:
		var K: PackedVector3Array = F.get(id.get_slice(" ", 0), PackedVector3Array())
		K.append_array(faces[id])
		F[id.get_slice(" ", 0)] = K
	var had := {}
	for n: MultiMeshInstance3D in inner.get_children():
		var key: String = n.get_meta("key")
		if not had.has(key) and F.has(key):
			had[key] = true
			var G: PackedVector3Array = F[key]
			G.append_array(n.multimesh.mesh.get_faces())
			F[key] = G
	var n := {"doors": 0, "gap": 0, "shut": 0, "flights": 0, "lid": 0, "beside": 0, "rooms": 0, "hole": 0, "air": 0, "airless": 0, "sheets": 0, "one": 0.0, "apart": 0.0}
	var bad := []
	var lids := []
	var holes := []
	for key: String in F:
		if not XaRooms.walkable(key, 0):
			continue
		var tm := TriangleMesh.new()
		tm.create_from_faces(F[key])
		var it: Dictionary = XaRooms.item(key, 0)
		var by := {}
		for R: Dictionary in it["rooms"]:
			by[R["id"]] = R
			if float(R["y"]) < 0.3:
				continue
			var b: Array = R["box"]
			var under := 0
			for i in 9:
				var p := Vector3(lerpf(b[0], b[2], 0.15 + 0.35 * (i % 3)), float(R["y"]) + 0.3, lerpf(b[1], b[3], 0.15 + 0.35 * (i / 3)))
				under += int(not tm.intersect_segment(p, p + Vector3.DOWN * 0.8).is_empty())
			# (a well may take three of the nine)
			if bool(R["open"]):
				n["rooms"] += 1
				if under < 6:
					n["hole"] += 1
					holes.append(R["id"])
			else:
				n["airless"] += 1
				n["air"] += int(under < 6)
		for R: Dictionary in it["rooms"]:
			for d: Dictionary in R["doors"]:
				var to: Dictionary = by.get(d["to"], {})
				if to.is_empty() or not bool(R["open"]) or not bool(to["open"]):
					continue
				var at := Vector3(d["at"][0], float(R["y"]) + 1.2, d["at"][1])
				var nr := Vector3(d["n"][0], 0.0, d["n"][1])
				var al := Vector3(nr.z, 0.0, nr.x).abs()
				n["doors"] += 1
				if not tm.intersect_segment(at + nr * 0.3, at - nr * 0.45).is_empty():
					n["shut"] += 1
					bad.append("shut: %s to %s" % [R["id"], d["to"]])
				for q: Vector3 in [al * (float(d["w"]) * 0.5 + 0.3), al * -(float(d["w"]) * 0.5 + 0.3), Vector3.UP * 1.1]:
					if tm.intersect_segment(at + q + nr * 0.3, at + q - nr * 0.45).is_empty():
						n["gap"] += 1
						bad.append("%s to %s" % [R["id"], d["to"]])
		for h: float in (SbInner.data().get(key, {}) as Dictionary).get("sheets", []):
			n["sheets"] += 1
			var K: PackedVector3Array = F[key]
			var ways := [0.0, 0.0]       # what looks up in that plane, and down: either alone does no harm
			for i in range(0, K.size(), 3):
				var y := (K[i].y + K[i + 1].y + K[i + 2].y) / 3.0 - h
				if absf(y) > 0.012 or absf(K[i].y - K[i + 1].y) + absf(K[i].y - K[i + 2].y) > 0.001:
					continue
				var c := (K[i + 1] - K[i]).cross(K[i + 2] - K[i])
				if absf(y) < 0.004:
					ways[int(c.y > 0.0)] += c.length() * 0.5
				else:
					n["apart"] += c.length() * 0.5
			n["one"] += minf(ways[0], ways[1])
		for f: Array in (SbInner.data().get(key, {}) as Dictionary).get("flights", []):
			n["flights"] += 1
			var a := Vector3(f[0], f[2], f[1])
			var b := Vector3(f[3], f[5], f[4])
			var al := Vector3(b.z - a.z, 0.0, b.x - a.x).normalized().abs()
			for t: float in [0.3, 0.5, 0.7, 0.85]:
				var p := a.lerp(b, t)
				var h := tm.intersect_segment(Vector3(p.x, b.y + 0.5, p.z), Vector3(p.x, p.y - 0.5, p.z))
				if h.is_empty() or absf((h["position"] as Vector3).y - p.y) > 0.16:
					n["lid"] += 1
					lids.append("%s %s: %s" % [key, p, h.get("position", "none")])
				for sg: float in [-1.0, 1.0]:
					var o := Vector3(p.x, b.y + 0.5, p.z) + al * sg * 0.75
					var g := tm.intersect_segment(o, o + Vector3.DOWN * 1.0)
					n["beside"] += int(not g.is_empty() and absf((g["position"] as Vector3).y - b.y) < 0.1)
	ok("  the walls between their rooms are drawn beside and over each door (%d gaps at %d), the doors open (%d shut)" % [n["gap"], n["doors"], n["shut"]], int(n["doors"]) > 40 and int(n["gap"]) + int(n["shut"]) == 0, str(bad.slice(0, 8)))
	ok("  and their stairs, up through open wells (%d of %d places not)" % [n["lid"], int(n["flights"]) * 4], int(n["flights"]) > 15 and int(n["lid"]) == 0, str(lids.slice(0, 12)))
	ok("    negative: beside them the floor is whole (%d places)" % n["beside"], int(n["beside"]) > int(n["flights"]) * 3)
	ok("  no floor lies in one plane with the ceiling under it (%.0f m2 in %d places; %.0f m2 set apart)" % [n["one"], n["sheets"], n["apart"]], int(n["sheets"]) > 10 and float(n["one"]) < 1.0 and float(n["apart"]) > 1000.0)
	ok("  each open room upstairs has a drawn floor (%d of %d not)" % [n["hole"], n["rooms"]], int(n["rooms"]) > 20 and int(n["hole"]) == 0, str(holes.slice(0, 12)))
	ok("    negative: of the %d kept shut, %d have none" % [n["airless"], n["air"]], int(n["air"]) >= 5)


## THE ROOMS FURNISHED (strongbow/sb_furnish.gd): the town's houses and its farms
func _inside(homes: Node3D) -> void:
	var fu: Node3D = homes.get("rooms")
	ok("the houses' rooms are furnished", fu != null)
	if fu == null:
		return
	var Ls: Array = (fu.get("lots") as Array).filter(func(L: Dictionary) -> bool: return not L.has("storey"))
	var St: Dictionary = fu.get("stats")
	# every house standing is furnished or solid, and every farm is furnished
	var all: Array = homes.get("lots")
	var farms := all.filter(func(L: Dictionary) -> bool: return L["key"] == "xa_scrap_farm").size()
	var n := {"rooms": 0, "bare": 0, "pieces": 0, "out": 0, "off": 0, "door": 0, "out1": 0, "lamps": 0, "astray": 0, "farms": 0, "dark": 0, "dim": 0}
	var atmos: Node = (load("res://krator/atmos.gd") as GDScript).new()
	var D: Dictionary = XaFurnish.dims()
	for L: Dictionary in Ls:
		var p: Dictionary = SbFurnish.plan(L)
		var it: Dictionary = XaRooms.item(L["key"], 0)
		var inv := XaRooms._xf(L).affine_inverse()
		var by := {}
		for R: Dictionary in it["rooms"]:
			if bool(R["open"]):
				by["%s.%s" % [L["id"], R["id"]]] = [R, 0]
		n["farms"] += 1 if L["key"] == "xa_scrap_farm" else 0
		for r: Dictionary in p["records"]:
			var id := str(r["room"]).get_slice("~", 0)
			n["pieces"] += 1
			if str(r.get("layer", "")) == "ceiling":
				continue
			if not by.has(id):
				n["out"] += 1
				continue
			by[id][1] += 1
			var R: Dictionary = by[id][0]
			var b: Array = R["box"]
			var q: Vector3 = inv * Vector3(r["x"], r["y"], r["z"])
			var dm: Vector2 = D[r["key"]] * 0.5
			var h := Vector2(dm.y, dm.x) if int(r["q"]) % 2 == 1 else dm
			var past := func(d: float) -> bool:
				return q.x + d - h.x < float(b[0]) - 0.05 or q.x + d + h.x > float(b[2]) + 0.05 or q.z - h.y < float(b[1]) - 0.05 or q.z + h.y > float(b[3]) + 0.05
			n["out"] += int(past.call(0.0))
			n["out1"] += int(past.call(3.0))
			n["off"] += int(absf(q.y - float(R["y"])) > 0.02)
			if XaFurnish.height_of(r["key"]) < 0.12 or r["key"] in XaFurnish.RUGS:
				continue
			for d: Dictionary in R["doors"]:
				# a person's width through each door, a step into the room
				var at := Vector2(d["at"][0], d["at"][1]) + Vector2(d["n"][0], d["n"][1]) * 0.5
				n["door"] += int(absf(q.x - at.x) < h.x + 0.3 and absf(q.z - at.y) < h.y + 0.3)
		for id: String in by:
			n["rooms"] += 1
			n["bare"] += int(int(by[id][1]) == 0)
		var fires := (p["lamps"] as Array).filter(func(l: Dictionary) -> bool: return l["key"] != "day")
		n["dark"] += int(fires.is_empty() and not str(L["key"]) in ["xa_scrap_store"])
		for hour: float in [7.5, 11.99, 12.01, 17.0, 22.0]:
			var lit := (p["lamps"] as Array).filter(func(l: Dictionary) -> bool: return l["key"] == "day" and atmos.glow_lit(hour, l["hours"][0], l["hours"][1]) > 0.99).size()
			n["dim"] += int(lit != ((p["rooms"] as Array).size() if hour < 20.0 else 0))
		for l: Dictionary in p["lamps"]:
			n["lamps"] += 1
			n["astray"] += int(KratorLampPool.room_at(p["rooms"], Vector3(l["at"][0], l["at"][1], l["at"][2])) != str(l["room"]))
	ok("  %d houses, %d of them farms: %d pieces in %d open rooms, %d rooms bare (%d are open sheds, and have none)" % [Ls.size(), n["farms"], n["pieces"], n["rooms"], n["bare"], St["shut"]],
		not Ls.is_empty() and Ls.size() + int(St["shut"]) == all.size() and int(St["shut"]) == 3 and int(n["farms"]) == farms and farms > 0 and int(n["bare"]) == 0)
	ok("  each inside its room (%d not), on its floor (%d not), no door blocked (%d)" % [n["out"], n["off"], n["door"]], int(n["out"]) + int(n["off"]) + int(n["door"]) == 0)
	ok("  negative: 3 m along, %d are not" % n["out1"], int(n["out1"]) > int(n["pieces"]) / 2)
	ok("  %d lamps and hearths, each in its own room (%d astray), no house without (%d)" % [n["lamps"], n["astray"], n["dark"]], int(n["lamps"]) > 1000 and int(n["astray"]) + int(n["dark"]) == 0)
	atmos.free()
	ok("  each room has its windows' light from morning to evening, one lamp at a time, and none at night (%d not)" % n["dim"], int(n["dim"]) == 0)
	# furnished as the eye comes, cleared as it goes
	var H: Dictionary = Ls.filter(func(q: Dictionary) -> bool: return q["key"] == "xa_scrap_farm")[0]
	var eye := XaRooms._xf(H) * Vector3(-6.0, 1.6, -1.8)      # its living room
	fu.call("update", eye, 0)
	var near: Dictionary = (fu.get("stood") as Dictionary).duplicate()
	var pool: KratorLampPool = fu.get("pool")
	var lit := KratorLampPool.pick_rooms(pool.lamps, eye, 22.0, null, 48, pool.rooms)
	var own := lit.filter(func(c: Array) -> bool: return str(c[1]["room"]).begins_with(str(H["id"]) + ".")).size()
	ok("  from a farm's living room %d houses stand furnished, and %d lamps light it, all its own" % [near.size(), lit.size()],
		near.has((fu.get("lots") as Array).find(H)) and near.size() < 25 and own > 0 and own == lit.size())
	fu.call("update", eye + Vector3(0.0, 300.0, 0.0), 0)
	ok("  300 m off none do (%d), and no lamp is left (%d)" % [(fu.get("stood") as Dictionary).size(), pool.lamps.size()], (fu.get("stood") as Dictionary).is_empty() and pool.lamps.is_empty())


## THE HOUSES IN THE HILL: the hill is not drawn, grown on or solid in them; stone holds it round them
func _hill(homes: Node3D, P: Array, k: float) -> void:
	var Ls: Array = homes.get("lots")
	var to_s := func(L: Dictionary, x: float, y: float, z: float) -> Vector3:      # a lot's own frame to the scene frame
		return sb.transform * (XaRooms._xf(L) * Vector3(x, y, z))
	var over := func(L: Dictionary, x: float, z: float) -> float:                   # the hill over the house's floor there
		var q: Vector3 = to_s.call(L, x, 0.0, z)
		return float(rg.call("height_at", q.x, q.z)) - q.y
	var seen := 0
	var seen_no := 0
	var n_in := 0
	var out_of_plot := 0
	var outside := 0
	for i in Ls.size():
		var L: Dictionary = Ls[i]
		if not SbHomes.WALLS.has(L["key"]):
			continue
		var W := SbHomes._walls(L["key"]).grow(-0.1)
		for u: float in [0.1, 0.5, 0.9]:
			for v: float in [0.1, 0.5, 0.9]:
				var x := lerpf(W.position.x, W.end.x, u)
				var z := lerpf(W.position.y, W.end.y, v)
				if int(SbHomes.WALLS[L["key"]][7]) == 0 and not bool(P[i]["extra"]) and float(over.call(L, x, z)) > 0.1:
					seen_no += 1
					var q: Vector3 = to_s.call(L, x, 0.0, z)
					if float(rg.call("house_sd", q.x, q.z)) >= 0.0:
						seen += 1
		if L.has("mask"):
			n_in += 1
			var m: Rect2 = L["mask"]
			var pl: Dictionary = P[i]["plot"]
			if m.position.x < -float(pl["a"]) * k - 0.01 or m.end.x > float(pl["a"]) * k + 0.01 or m.end.y > float(pl["b"]) * k + 0.01 or m.position.y < -float(pl["b"]) * k - 0.01:
				out_of_plot += 1
			var b: Vector3 = to_s.call(L, m.get_center().x, 0.0, m.position.y - 0.6)
			if float(rg.call("house_sd", b.x, b.z)) > 0.0:
				outside += 1
	ok("no hill is drawn inside a house's walls (%d of %d points in the hill, %d houses)" % [seen, seen_no, n_in], seen == 0 and n_in > 50)
	ok("  negative: without the mask it would be, at %d" % seen_no, seen_no > 200)
	ok("  it is taken out of the plots only (%d reach past theirs), and stands behind %d of %d houses" % [out_of_plot, outside, n_in], out_of_plot == 0 and outside > n_in * 0.9)
	# the stone stands outside the house's own walls, which lean in as they rise: none shows in the room
	var tm := TriangleMesh.new()
	tm.create_from_faces((homes.get_node("HillWalls") as MeshInstance3D).mesh.get_faces())
	var w0: Array = SbHomes.WALLS["xa_scrap_house"]
	var near := INF
	var rays := 0
	for L: Dictionary in Ls:
		if str(L["key"]) != "xa_scrap_house" or not L.has("mask"):
			continue
		var Q := XaRooms._xf(L)
		for s: float in [-1.0, 1.0]:
			for y: float in [0.1, 0.5, 1.0, 1.8]:
				for z: float in [-2.6, -1.0, 0.6, 2.2]:
					var h := tm.intersect_segment(Q * Vector3(0.0, y, z), Q * Vector3(s * 4.6, y, z))
					if not h.is_empty():
						rays += 1
						near = minf(near, absf((Q.affine_inverse() * (h["position"] as Vector3)).x) - (float(w0[2]) + 0.01 - 0.094 * y))
	ok("  the stone stays outside the walls (nearest %.3f m off them, %d places)" % [near, rays], rays > 100 and near > 0.004)
	ok("  negative: walls drawn 0.1 m farther out would have it in the room", near - 0.1 < 0.0)
	var gm: ShaderMaterial = rg.get("mat_ground")
	var bx: Vector4 = gm.get_shader_parameter("house_mask_box")
	ok("  the ground's shader has the mask (%.0f x %.0f m)" % [bx.z, bx.w], bx.z > 100.0 and gm.get_shader_parameter("house_mask") is Texture2D and gm.shader.code.contains("textureLod(house_mask"))
	# a person: in at the door and up to a back room, the hill standing in the way without the mask
	var ground_rids: Array[RID] = []
	var walker: CharacterBody3D = scene.get("walker")
	var best := -1
	var gap := 0.0
	for i in Ls.size():
		var L: Dictionary = Ls[i]
		if not L.has("mask") or str(L["key"]) != "xa_scrap_house":
			continue
		var h := float(over.call(L, 0.0, 0.0))
		if h > 0.9 and h < 1.7 and best < 0:
			best = i
			gap = h
	ok("a house stands with the hill through its middle at waist to head height (%.1f m)" % gap, best >= 0)
	if best < 0:
		return
	var H: Dictionary = Ls[best]
	var W0 := SbHomes._walls(H["key"])
	var door := _door_x(H, W0)
	ok("  its front has a way in (x %.2f)" % door, is_finite(door))
	var mid: Vector3 = to_s.call(H, door, 0.0, 0.0)
	scene.set_process(false)            # (the scene would move the ground's window to its camera: _hill_walk sets it going again)
	scene.set_physics_process(false)
	rg.call("collide_now", mid)
	walker.global_position = _w(XaRooms._xf(H) * Vector3(door, 0.1, W0.end.y + 0.8))
	sb.call("let_through", walker)
	var body: StaticBody3D = rg.get("_col_body")
	ok("  before its door the ground lets the walker through", walker.get_collision_exceptions().has(body))
	ok("  and the walker is not put back on top of the hill in there", bool(scene.call("_under_ground_ok", walker.global_position)))
	hill_walk = [H, door, W0, body]
	walker.global_position = _w(XaRooms._xf(H) * Vector3(0.0, 8.0, W0.position.y - 3.0))
	sb.call("let_through", walker)
	ok("  negative: behind the house it does not, and there is no room there", not walker.get_collision_exceptions().has(body) and not bool(sb.call("room_at", walker.global_position)))


var hill_walk: Array = []
var hill_at := -1


## the middle of a gap in a house's front wall at a person's height, wide enough for one (its frame's x); INF none
func _door_x(L: Dictionary, W: Rect2) -> float:
	var xs := []
	for b: Array in ((XaRooms.item(str(L["key"]), 0)["walk"] as Dictionary)["blocks"] as Array):
		if float(b[3]) > W.end.y - 0.45 and float(b[2]) > W.end.y - 0.9 and float(b[4]) < 1.0 and float(b[5]) > 0.5:
			xs.append([float(b[0]), float(b[1])])
	xs.sort()
	var at := W.position.x
	for r: Array in xs:
		if float(r[0]) - at > 0.8:
			return (at + float(r[0])) * 0.5
		at = maxf(at, float(r[1]))
	return (at + W.end.x) * 0.5 if W.end.x - at > 0.8 else INF


## a step later (the ground's body is in the space): the way in by the door, over the yard, clear without the ground and stopped by it
func _hill_walk() -> void:
	if hill_walk.is_empty():
		return
	var H: Dictionary = hill_walk[0]
	var door: float = hill_walk[1]
	var W0: Rect2 = hill_walk[2]
	var gr: Array[RID] = [(hill_walk[3] as StaticBody3D).get_rid()]
	var X := XaRooms._xf(H)
	var m: Rect2 = H["mask"]
	var c := CapsuleShape3D.new()
	c.radius = 0.35
	c.height = 1.7
	var go := func(skip: Array[RID]) -> float:
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = c
		q.transform = sb.global_transform * X * Transform3D(Basis.IDENTITY, Vector3(door, 1.05, m.end.y - 0.8))
		q.motion = (sb.global_transform.basis * X.basis) * Vector3(0.0, 0.0, W0.end.y - 1.0 - (m.end.y - 0.8))
		q.exclude = skip
		return space.cast_motion(q)[0]
	var clear: float = go.call(gr)
	ok("  a person walks from its yard in at the door (%.0f%% of the way)" % (clear * 100.0), clear > 0.99)
	var in_room := X * Vector3(door, 1.0, W0.end.y - 1.0)
	var fl := _under(in_room, 1.5, gr) - X.origin.y
	ok("  and stands on its floor (%.2f m off)" % fl, absf(fl) < 0.12)
	var hit := {}
	var pts := 0
	var bare := 0
	var past := 0
	for L: Dictionary in homes_near(X.origin, 90.0):
		var Q := XaRooms._xf(L)
		if int(SbHomes.WALLS[L["key"]][7]) == 1:
			continue
		var r: Rect2 = L["mask"]
		for side: float in [r.position.x, r.end.x]:
			for z: float in [r.end.y - 0.5, lerpf(r.position.y, r.end.y, 0.5), r.position.y + 0.5]:
				var s := signf(side)
				var g := sb.transform * (Q * Vector3(side + s * 0.3, 0.0, z))
				var h := float(rg.call("height_at", g.x, g.z)) - g.y
				if h < 0.4:
					continue
				pts += 1
				# (from the hill inward: the stone's outer face; then as far again out in the hill, where there is none)
				for o: float in [0.0, 1.0]:
					var q := PhysicsRayQueryParameters3D.create(_w(Q * Vector3(side + s * (o + 0.6), h - 0.15, z)), _w(Q * Vector3(side + s * (o - 0.05), h - 0.15, z)))
					q.exclude = gr
					hit = space.intersect_ray(q)
					if o > 0.0:
						past += 1 if hit.is_empty() else 0
					elif hit.is_empty():
						bare += 1
						print("  bare: %s side %.1f z %.1f, hill %.2f m" % [L["key"], side, z, h])
	ok("  stone holds the hill round the houses near it (%d of %d places bare)" % [bare, pts], pts > 10 and bare == 0)
	ok("  negative: a metre farther out there is none (%d of %d bare)" % [past, pts], past > pts * 0.8)
	var top := X * Vector3(door, 0.0, 0.0)
	var hill := _under(top + Vector3(0.0, 1.95, 0.0), 1.9)
	ok("  negative: with the ground solid the hill is what a person meets inside (%.2f m over the floor)" % (hill - top.y), hill - top.y > 0.5)


func homes_near(p: Vector3, r: float) -> Array:
	return ((sb.get("homes") as Node3D).get("lots") as Array).filter(func(L: Dictionary) -> bool: return L.has("mask") and Vector2(float(L["x"]) - p.x, float(L["z"]) - p.z).length() < r)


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
	# (the wedge that hung there once stands over the land laid out to the wall's line now: the same corner past that line)
	var wedge := -float(over.call(540.0 / k, -163.0, 40.0 / k))
	ok("  negative: a corner of it past the wall's line would hang %.0f m over it" % wedge, wedge > 100.0)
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


## THE STEPS (the owner, 2026-12-23): along a steep street a house's downhill doors stand over it; a person walks up to each. Down from
## the yard before the door, over the landing and the flight, to the ground: no rise over a step's, and room to stand all the way
func _steps() -> void:
	var homes: Node3D = sb.get("homes")
	if homes == null:
		return
	var body := homes.get_node_or_null("StepColliders") as StaticBody3D
	ok("steps go up to doors that stand over the street", body != null and homes.has_node("Steps"))
	if body == null:
		return
	var skip: Array[RID] = []
	for n: String in ["_col_body", "_col_next"]:        # (the ground is read where it is, not where its collider's window is)
		var g: Variant = rg.get(n)
		if g is StaticBody3D:
			skip.append((g as StaticBody3D).get_rid())
	var bare: Array[RID] = skip.duplicate()
	bare.append(body.get_rid())
	var n := 0
	var missed := 0
	var worst := 0.0
	var shut := []
	var foot := 0.0
	var most := 0.0
	var least := INF
	var over := func(L: Dictionary, x: float, z: float) -> float:
		var q := XaRooms._xf(L) * Vector3(x, 0.0, z)
		return float(sb.call("land_at", q.x, q.z)) - q.y
	for L: Dictionary in homes.get("lots"):
		if not L.has("edge"):
			continue
		var E := float(L["edge"])
		var S: Array = L.get("steps", [])
		# every one of its doors on the street, by its own count: over the ground a metre out from its terrace by more than a step
		for d: Array in SbHomes.street_doors(str(L["key"])):
			if E - float(d[1]) < SbHomes.STEP_YARD and -float(over.call(L, float(d[0]), E + 0.5)) > SbHomes.STEP_FROM + 0.25 \
					and not S.any(func(s: Array) -> bool: return absf(float(s[0]) - float(d[0])) < 2.1):
				missed += 1
		var Q := XaRooms._xf(L)
		for s: Array in S:
			n += 1
			var from: Vector2 = s[2]
			var way: Vector2 = s[3]
			var pts := [Vector2(float(s[0]), E - 0.45), Vector2(float(s[0]), E - 0.1)]
			var turn := Vector2(float(s[0]), from.y)
			for i in range(1, 4):
				pts.append(pts[1].lerp(turn, i / 3.0) if way.x != 0.0 else pts[1].lerp(from, i / 3.0))
			var start: Vector2 = pts[pts.size() - 1]
			var end := from + way * SbHomes.TREAD * float(int(s[4]))
			var m := int(ceilf(start.distance_to(end) / 0.1))
			for i in range(1, m + 1):
				pts.append(start.lerp(end, float(i) / float(m)))
			var was := INF
			for p: Vector2 in pts:
				var y := _under(Q * Vector3(p.x, 1.0, p.y), 6.0, skip) - Q.origin.y
				if was < INF:
					worst = maxf(worst, absf(was - y))
				was = y
				if not _stands(Q * Vector3(p.x, y + 0.05, p.y), skip) and not _stands(Q * Vector3(p.x, y + 0.15, p.y), skip):     # (or up a kerb: the street's edge)
					var c := CapsuleShape3D.new()
					c.radius = 0.35
					c.height = 1.8
					var by := []
					for h: Dictionary in _meets(c, Q * Vector3(p.x, y + 1.03, p.y), 0.0, skip):
						by.append(str((h["collider"] as Node).name))
					shut.append("%s %s, door %.1f, way %s, at %.2f, %.2f, %.2f (edge %.2f): %s" % [L.get("id", ""), L["key"], s[0], way, p.x, y, p.y, E, by])
			foot = maxf(foot, absf(was - float(over.call(L, end.x, end.y))))
			# and as it would be without them
			var y0 := _under(Q * Vector3(float(s[0]), 1.0, E - 0.45), 6.0, bare) - Q.origin.y
			var gap := y0 - float(over.call(L, float(s[0]), E + 0.5))
			most = maxf(most, gap)
			least = minf(least, gap)
	ok("  every door over the street has them (%d flights, the longest %d treads; %d doors without)" % [n, int((homes.get("metrics") as Dictionary)["steps_longest"]), missed], n > 40 and missed == 0)
	ok("  a person walks down each: no rise over %.2f m, %.2f m from its foot to the ground, %d places too tight" % [worst, foot, shut.size()], worst < 0.2 and foot < 0.25 and shut.is_empty(), str(shut))
	ok("  negative: without them it is a drop of %.1f to %.1f m" % [least, most], least > 0.25 and most > 1.5)
	# they keep to the verge: the street before them stays open
	var into := 0.0
	var streets := SbHuman.streets(SbHuman.data())
	var X: Transform3D = sb.call("design_xf")
	var I := X.affine_inverse()
	for L: Dictionary in homes.get("lots"):
		for s: Array in L.get("steps", []):
			var end: Vector2 = (s[2] as Vector2) + (s[3] as Vector2) * SbHomes.TREAD * float(int(s[4]))
			for p: Vector2 in [Vector2(float(s[0]), float(L["edge"]) + SbHomes.STEPS_W), Vector2(end.x, maxf(end.y, float(L["edge"]) + (SbHomes.STEPS_W if (s[3] as Vector2).x != 0.0 else 0.0)))]:
				var q := I * (XaRooms._xf(L) * Vector3(p.x, 0.0, p.y)) - SbHuman.PAGE
				for w: Dictionary in streets:
					var d := Vector2(q.x, q.z) - (w["o"] as Vector2)
					if absf(d.dot(w["t"])) < float(w["a"]):
						into = maxf(into, (float(w["b"]) - absf(d.dot(w["n"]))) * X.basis.get_scale().x)
	ok("  they leave the streets open (%.2f m into the worst)" % into, into < 0.9)


## THE WAY TO EVERY DOOR: from the street into each house's yard, over the level of it or by its steps, and through the yard to each of
## its street doors (a person's capsule on a 0.4 m grid of the yard, filled from the way in; the yard's front half where it is deep)
func _ways() -> void:
	var homes: Node3D = sb.get("homes")
	if homes == null:
		return
	const CELL := 0.4
	var skip: Array[RID] = []
	for n: String in ["_col_body", "_col_next"]:
		var g: Variant = rg.get(n)
		if g is StaticBody3D:
			skip.append((g as StaticBody3D).get_rid())
	var c := CapsuleShape3D.new()
	c.radius = 0.3
	c.height = 1.7
	var doors_of := func(key: String) -> Array:
		var o := []
		for r: Dictionary in XaRooms.item(key, 0).get("rooms", []):
			for d: Dictionary in r.get("doors", []):
				if str(d.get("to", "")) == "street" and float(d["n"][1]) < -0.7 and float(r["y"]) < 1.0 and float(d["at"][1]) > -1.0:
					o.append(d["at"])
		return o
	var fill := func(L: Dictionary, way_in: bool) -> Array:      # the street doors not come to
		var E := float(L["edge"])
		var Q := XaRooms._xf(L)
		var doors: Array = doors_of.call(str(L["key"]))
		if doors.is_empty():
			return []
		var stands := func(i: int, j: int) -> bool:
			var p := Q * Vector3(float(i) * CELL, 0.0, E - 0.36 - float(j) * CELL)
			return _under(p + Vector3(0.0, 0.5, 0.0), 0.8, skip) != -INF and _meets(c, p + Vector3(0.0, 0.93, 0.0), 0.0, skip).is_empty()
		var seen := {}
		var todo: Array[Vector2i] = []
		for i in range(-34, 35):
			var x := float(i) * CELL
			var q := Q * Vector3(x, 0.0, E + 0.4)
			var o := float(sb.call("land_at", q.x, q.z)) - q.y
			var by_steps := (L.get("steps", []) as Array).any(func(s: Array) -> bool: return absf(float(s[0]) - x) < 0.5)
			if way_in and (absf(o) < 0.35 or by_steps) and bool(stands.call(i, 0)):
				# (nothing stands on the edge itself: the low wall)
				if _meets(c, Q * Vector3(x, 1.25, E - 0.1), 0.0, skip).is_empty():
					todo.append(Vector2i(i, 0))
					seen[Vector2i(i, 0)] = true
		var deep := int((E + 1.0) / CELL)
		while not todo.is_empty():
			var a: Vector2i = todo.pop_back()
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var b := a + d
				if b.y < 0 or b.y > deep or absi(b.x) > 40 or seen.has(b):
					continue
				if bool(stands.call(b.x, b.y)):
					seen[b] = true
					todo.append(b)
		return doors.filter(func(d: Array) -> bool:
			return not seen.keys().any(func(v: Vector2i) -> bool:
				return absf(float(v.x) * CELL - float(d[0])) < 0.8 and absf(E - 0.36 - float(v.y) * CELL - float(d[1])) < 2.1))
	var lost := []
	var none := 0
	var n := 0
	for L: Dictionary in homes.get("lots"):
		if not L.has("edge"):
			continue
		n += (doors_of.call(str(L["key"])) as Array).size()
		for d: Array in fill.call(L, true):
			lost.append("%s %s door %.1f, %.1f" % [L["id"], L["key"], d[0], d[1]])
		none += int(L["key"] == "xa_scrap_farm" and not (fill.call(L, false) as Array).is_empty())
	ok("every street door of the town is come to from its street (%d of %d are not)" % [lost.size(), n], n > 200 and lost.is_empty(), str(lost.slice(0, 20)))
	ok("  negative: with no way into their yards the farms' are not (%d)" % none, none > 0)


## THE SCREE: the design stands the houses nearest the cliff on its scree; set on the ground under it they were sunk in it, to the
## eaves. Each stands on it, and none of it is left in their rooms (the walker meets the same mesh)
func _scree() -> void:
	var homes: Node3D = sb.get("homes")
	if homes == null:
		return
	var X: Transform3D = sb.call("design_xf")
	var I := X.affine_inverse()
	var scree := SbSeat.on_scree(sb.get("arcology"), func(_x: float, _z: float) -> float: return -INF)
	var up := func(T: Transform3D, x: float, z: float) -> float:      # the scree over a house's floor there
		var q := I * (T * Vector3(x, 0.0, z))
		return (float(scree.call(q.x, q.z)) - q.y) * X.basis.get_scale().y
	var on := 0
	var most := 0.0
	var sunk := []
	var inside := []
	var behind := 0
	for L: Dictionary in homes.get("lots"):
		if not L.has("edge") or not SbHomes.WALLS.has(L["key"]):
			continue
		var T := XaRooms._xf(L)
		var E := float(L["edge"])
		var s := float(up.call(T, 0.0, E))
		var f := T * Vector3(0.0, 0.0, E)
		var lift := s + f.y - float(sb.call("height_at", f.x, f.z))
		if lift > 0.3:
			on += 1
			most = maxf(most, lift)
			if s > 0.1:
				sunk.append("%s %.2f m" % [L["id"], s])
		var W := SbHomes._walls(L["key"])
		var wet := 0.0
		for i in 9:
			for j in 9:
				var p := W.position + W.size * Vector2(i / 8.0, j / 8.0)
				if (SbHomes._round_sd(W, p) if int(SbHomes.WALLS[L["key"]][7]) == 1 else SbHomes._rect_sd(W, p)) < -0.1:
					wet = maxf(wet, float(up.call(T, p.x, p.y)))
		if wet > 0.05:
			inside.append("%s %.2f m" % [L["id"], wet])
		if float(up.call(T, 0.0, W.position.y - 1.0)) > 0.3:
			behind += 1
	ok("the houses by the cliff stand on its scree (%d of them, up to %.1f m over the ground)" % [on, most], on >= 4 and sunk.is_empty(), str(sunk))
	ok("  negative: on the ground under it one would be sunk %.1f m" % most, most > 1.5)
	ok("  none of it stands in a house's rooms", inside.is_empty(), str(inside))
	ok("  negative: a metre behind their back walls it stands over the floors of %d" % behind, behind >= 3)
	# the blocks fallen from the cliff
	var d: Node3D = sb.get("arcology")
	var bad := loose_blocks(d, SbSeat.on_scree(d, func(x: float, z: float) -> float:
		var q := X * Vector3(x, 0.0, z)
		return (I * Vector3(q.x, float(sb.call("height_at", q.x, q.z)), q.z)).y), sb.get("houses"))
	var N: Dictionary = (sb.get("report") as Dictionary)["blocks"]
	ok("the %d blocks fallen from the cliff lie on the scree or the ground, none in a house (%d left out)" % [N["seated"], N["left_out"]], int(N["seated"]) > 90 and bad.is_empty(), str(bad))
	ok("  negative: moved with the ground alone %d of them hung over it" % N["hung"], int(N["hung"]) > 0)


## the cliff's fallen blocks that hang over `land` or lie in a house (both worlds' tests; the design's frame)
static func loose_blocks(design: Node3D, land: Callable, houses: Array) -> Array:
	var out := []
	var mm := SbSeat.blocks_of(design)
	if mm == null or mm.multimesh.instance_count < 100:
		return ["no blocks"]
	var B := mm.multimesh.buffer
	var hash := SbHuman.plot_hash(houses)
	for k in mm.multimesh.instance_count:
		var T := SbHuman.get_xf(B, k * SbHuman.stride(mm.multimesh))
		if T.basis.get_scale().length() < 0.01:
			continue
		var low := INF
		for p: Vector3 in mm.multimesh.mesh.get_faces():
			low = minf(low, (T * p).y)
		if low > float(land.call(T.origin.x, T.origin.z)):
			out.append("%d hangs %.1f m" % [k, low - float(land.call(T.origin.x, T.origin.z))])
		if SbHuman.house_at(T.origin, houses, hash, 1.0) >= 0:
			out.append("%d in a house" % k)
	return out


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


# ---------------------------------------------------------------- the arcology's own rooms (strongbow/sb_rooms.gd)

## every storey's walls and floors in the space at once (the game stands those near the eye)
func _stand_rooms() -> void:
	var R: Node3D = sb.get("rooms")
	R.set_process(false)
	for F: Dictionary in R.get("flats"):
		R.call("stand", F)


## the places on the way through P (feet, this frame) where a person cannot stand or finds no floor within 0.3 m
func _blocked(P: Array, lift := 0.06) -> Array:
	var out := []
	for i in P.size() - 1:
		var a: Vector3 = P[i]
		var b: Vector3 = P[i + 1]
		var n := maxi(1, int(ceilf(a.distance_to(b) / 0.35)))
		for j in n + 1:
			var p := a.lerp(b, float(j) / float(n))
			var f := _under(p + Vector3(0.0, 0.9, 0.0), 1.3)
			if f == -INF:         # (a ray down the very joint of two floor pieces meets neither)
				f = _under(p + Vector3(0.03, 0.9, 0.02), 1.3)
			if f == -INF or absf(f - p.y) > 0.3:
				out.append("%d: no floor (%.2f)" % [i, f - p.y])
			elif not _stands(Vector3(p.x, f + lift, p.z)):
				out.append("%d: %s %s" % [i, p - (P[0] as Vector3), _name_at(Vector3(p.x, f + lift, p.z))])
	return out


## what keeps a person from standing at p: the shell's piece, or a storey's own
func _name_at(p: Vector3) -> String:
	var c := CapsuleShape3D.new()
	c.radius = 0.35
	c.height = 1.8
	for h: Dictionary in _meets(c, p + Vector3(0.0, 0.98, 0.0)):
		return str((h["collider"] as Node).get_parent().name) if (h["collider"] as Node).name == "Walls" else _name(h)
	return "nothing"


## up a flight from a to b (its middle line)
func _climbs(a: Vector3, b: Vector3) -> Array:
	return _blocked([a, b], 0.2)


func _arcology() -> void:
	var R: Node3D = sb.get("rooms")
	var k := float(sb.get("design_k"))
	var Fs: Array = R.get("flats")
	var Ls: Array = R.get("lots")
	var by := {}
	for F: Dictionary in Fs:
		by[F["id"]] = F
	var rooms := Ls.filter(func(L: Dictionary) -> bool: return not L.has("hall"))
	var n := {"drum": 0, "ring": 0, "block": 0}
	for L: Dictionary in rooms:
		var c := str(L["storey"])
		n["ring" if c.begins_with("T") else ("drum" if c[0] in ["5", "6"] else "block")] += 1
	var skip_parts: Array = R.get("skip_parts") if R.get("skip_parts") is Array else []
	var exp_rings := (3 - skip_parts.size()) * 29
	ok("the arcology has %d storeys of rooms: %d in the drums, %d in the pavilion rings, %d in the foot blocks (skipped %s)" % [R.get("stats")["storeys"], n["drum"], n["ring"], n["block"], str(skip_parts)],
		n["drum"] == 22 * 24 and n["ring"] == exp_rings and n["block"] == 1128)
	var h := float(R.call("_drum_h"))
	ok("  a drum's storey is %.2f m, %.2f clear; a block's %.2f" % [h, h - SbRooms.SLAB, SbRooms.BLOCK_H], h - SbRooms.SLAB > 3.0 and h - SbRooms.SLAB < 3.6)
	# each room is clear of the shell, has its floor, and a person walks in by its door
	var own: Array[RID] = []
	for F: Dictionary in Fs:
		own.append((F["body"] as StaticBody3D).get_rid())
	var hit := []
	var shut := []
	var walls := 0
	var through := 0
	for L: Dictionary in rooms:
		var W := XaRooms._xf(L)
		var b: Array = L["bounds"]
		var box := BoxShape3D.new()
		box.size = Vector3(float(b[3]) * 2.0 - 0.1, float(b[4]) - 0.2, float(b[5]) * 2.0 - 0.1)
		if not _meets(box, W * Vector3(0.0, float(b[4]) * 0.5, 0.0), float(L["ry"]), own).is_empty():
			hit.append(L["id"])
		var z := float(b[5])
		var P := [W * Vector3(0.0, 0.0, z + 0.9), W * Vector3(0.0, 0.0, z - 1.0), W * Vector3(0.0, 0.0, 0.0)]
		var side := (L["item"]["rooms"][0]["doors"] as Array).filter(func(d: Dictionary) -> bool: return d["to"] == "side")
		if side.size() == 2:         # (no door on the garden: through the room, from the one before it to the one after)
			var dz := float(side[0]["at"][1])
			P = [W * Vector3(-float(b[3]) - 1.0, 0.0, dz), W * Vector3(0.0, 0.0, dz), W * Vector3(float(b[3]) + 1.0, 0.0, dz), W * Vector3(0.0, 0.0, dz), W * Vector3(0.0, 0.0, 0.0)]
			through += 1
		var q := _blocked(P)
		if not q.is_empty():
			shut.append("%s %s" % [L["id"], q[0]])
		walls += int(not _stands(W * Vector3(1.4, 0.06, z + 0.1)))
	ok("  no part of the shell stands in any room (%d do)" % hit.size(), hit.is_empty(), str(hit.slice(0, 12)))
	var exp_through := 0 if ("T3" in skip_parts) else 4
	ok("  a person walks in by the door of every room (%d not), and through the %d under the tower's foot" % [shut.size(), through], shut.is_empty() and through == exp_through, str(shut.slice(0, 8)))
	ok("  negative: 1.4 m along from the door the wall stops them (%d of %d)" % [walls, rooms.size()], walls == rooms.size())
	# the drums: round every gallery, up every flight, and on round to the next
	var stuck := []
	for id: String in SbRooms.DRUMS:
		var top := int(SbRooms.DRUMS[id]["n"]) - 1
		for i in top + 1:
			var X: Transform3D = by["%s.%d" % [id, i]]["xf"]
			var ring := []
			for a in 49:         # (between the floor's joints)
				ring.append(X * (Vector3(cos(TAU * (a + 0.4) / 48.0), 0.0, sin(TAU * (a + 0.4) / 48.0)) * 16.0))
			var bad := _blocked(ring)
			var r := SbRooms.STAIR_R
			var z := SbRooms.STAIR_RUN * 0.5
			var w := r + 1.75
			bad += _blocked([X * Vector3(16.0, 0.0, 0.0), X * Vector3(w, 0.0, 0.0), X * Vector3(w, 0.0, -z - 0.8), X * Vector3(r, 0.0, -z - 0.8), X * Vector3(r, 0.0, -z - 0.2)])
			if i < top:
				bad += _climbs(X * Vector3(r, 0.0, -z), X * Vector3(r, h, z))
				bad += _blocked([X * Vector3(r, h, z + 0.1), X * Vector3(r, h, z + 0.8), X * Vector3(w, h, z + 0.8), X * Vector3(w, h, 0.0)])
			if not bad.is_empty():
				stuck.append("%s.%d %s" % [id, i, bad[0]])
	ok("  a person walks round every gallery of the four drums and climbs from the lowest to the highest", stuck.is_empty(), str(stuck.slice(0, 8)))
	var over: Transform3D = by["6.1.2"]["xf"]
	ok("  negative: the well at their middle has no floor", _under(over * Vector3(4.0, 1.0, 0.0), 3.0) == -INF)
	# the lift's three stops in them
	var way := []
	for id: String in SbRooms.LIFT_DRUMS:
		var o: Vector3 = R.call("at", SbRooms.LIFT.x, 0.0, SbRooms.LIFT.y)
		o.y = float(R.call("_y", id))
		var bad := _blocked([o + Vector3(0.0, 0.0, 2.9), o + Vector3(0.0, 0.0, 5.0)])
		if not bad.is_empty():
			way.append("%s %s" % [id, bad[0]])
	ok("  lift L1 lets them out on the lowest storey of three", way.is_empty(), str(way))
	# the neck, 5.1 to 5.0
	var N: Dictionary = SbRooms.NECK
	var a: Vector3 = R.call("at", N["x0"], 0.0, N["z"])
	var b: Vector3 = R.call("at", N["x1"], 0.0, N["z"])
	a.y = (by["5.1.4"]["xf"] as Transform3D).origin.y
	b.y = (by["5.0.0"]["xf"] as Transform3D).origin.y
	var up := _blocked([a + Vector3(1.6, 0.0, 0.0), a + Vector3(0.2, 0.0, 0.0)]) + _climbs(a, b) + _blocked([b, b - Vector3(1.0, 0.0, 0.0), b - Vector3(1.0, 0.0, 2.2)])
	ok("  a stair climbs the neck from the fifth run's lower drum to its upper", up.is_empty(), str(up.slice(0, 5)))
	# the pavilion rings: from the lift's landing through the way to the garden
	for id: String in SbRooms.RINGS:
		if id in skip_parts:
			continue
		var Q: Dictionary = SbRooms.RINGS[id]
		var X: Transform3D = by[id]["xf"]
		var d := Vector3(cos(deg_to_rad(Q["door"])), 0.0, sin(deg_to_rad(Q["door"])))
		var bad := _blocked([X * (d * (float(Q["r"]) * k + 1.6)), X * (d * (float(Q["r"]) * k - 0.8)), X * (d * (SbRooms.RING_IN * k - 1.5))])
		ok("  a person walks through %s's ring from its rim to the garden" % id, bad.is_empty(), str(bad.slice(0, 5)))
	if "T3" in skip_parts:
		var ins: Node3D = sb.get("inside")
		ok("  T3 handed off to Strongbow GrandInterior (SbiMounted live)", ins != null and bool(ins.get("stands")))
	# the blocks: in from the lobby, along the corridor to the concourse, through every strip, and up
	for e: Array in SbRooms.ENTRIES:
		var id := str(e[0])
		var B: Dictionary = SbRooms.BLOCKS[id]
		var X: Transform3D = by["%s.0.%d" % [id, e[1]]]["xf"]
		var half := float(R.call("_block_len", id)) * 0.5
		var strip := SbRooms.strip_w(id, k)
		var lobby: Vector3
		var P := []
		if e[2] == "z1":
			lobby = R.call("at", 0.0, 0.0, float(e[3]))
			var off := float(e[4]) * k
			P = [Vector3(off, X.origin.y, lobby.z + 1.5), X * Vector3(off, 0.0, strip * 0.5 - 0.6), X * Vector3(2.3, 0.0, strip * 0.5 - 1.6), X * Vector3(2.3, 0.0, 0.0)]
		else:
			var sx := 1.0 if e[2] == "x1" else -1.0
			lobby = R.call("at", float(e[3]), 0.0, 0.0)
			P = [Vector3(lobby.x + sx * 1.5, X.origin.y, X.origin.z), X * Vector3(sx * half, 0.0, 0.0), X * Vector3(sx * 2.3, 0.0, 0.0)]
		var bad := _blocked(P)
		ok("  a person walks from the lobby into the %s block" % {"w": "west", "e": "east", "back": "back"}[id], bad.is_empty(), str(bad.slice(0, 5)))
		var no := []
		for s in int(B["storeys"]):
			var T0: Transform3D = by["%s.%d.0" % [id, s]]["xf"]
			var T1: Transform3D = by["%s.%d.%d" % [id, s, int(B["strips"]) - 1]]["xf"]
			no += _blocked([T0 * Vector3(2.3, 0.0, 0.0), T1 * Vector3(2.3, 0.0, 0.0)])
			for i in int(B["strips"]):
				var T: Transform3D = by["%s.%d.%d" % [id, s, i]]["xf"]
				no += _blocked([T * Vector3(-half + 0.8, 0.0, 0.0), T * Vector3(-2.3, 0.0, 0.0)]) + _blocked([T * Vector3(2.3, 0.0, 0.0), T * Vector3(half - 0.8, 0.0, 0.0)])
				if i in (B["stairs"] as Array):
					var z := SbRooms.BLOCK_RUN * 0.5
					if s < int(B["storeys"]) - 1:
						no += _blocked([T * Vector3(2.3, 0.0, -z - 0.8), T * Vector3(0.0, 0.0, -z - 0.8), T * Vector3(0.0, 0.0, -z - 0.2)])
						no += _climbs(T * Vector3(0.0, 0.0, -z), T * Vector3(0.0, SbRooms.BLOCK_H, z))
						no += _blocked([T * Vector3(0.0, SbRooms.BLOCK_H, z + 0.1), T * Vector3(0.0, SbRooms.BLOCK_H, z + 0.8), T * Vector3(2.3, SbRooms.BLOCK_H, z + 0.8)])
		ok("    and along its corridors and up its stairs, all %d storeys" % int(B["storeys"]), no.is_empty(), str(no.slice(0, 6)))
	_arc_inside(Ls)


## what stands in them (strongbow/sb_furnish.gd)
func _arc_inside(Ls: Array) -> void:
	var fu: Node3D = (sb.get("homes") as Node3D).get("rooms") if sb.get("homes") != null else null
	ok("the arcology's rooms are the furnisher's too", fu != null and (fu.get("lots") as Array).size() >= Ls.size())
	if fu == null:
		return
	var D: Dictionary = XaFurnish.dims()
	var n := {"pieces": 0, "bare": 0, "out": 0, "off": 0, "door": 0, "along": 0, "lamps": 0, "astray": 0, "dark": 0, "halls": 0}
	var bare := []
	for L: Dictionary in Ls:
		var p: Dictionary = SbFurnish.plan(L)
		var laid := 0
		for r: Dictionary in p["records"]:
			if str(r.get("layer", "")) == "ceiling":
				continue
			laid += 1
			n["pieces"] += 1
			n["off"] += int(absf(float(r["y"]) - float(L["y"])) > 0.02)
			if L.has("hall"):
				continue
			var b: Array = L["bounds"]
			var q := XaRooms._xf(L).affine_inverse() * Vector3(r["x"], r["y"], r["z"])
			var dm: Vector2 = D[r["key"]] * 0.5
			var hf := Vector2(dm.y, dm.x) if int(r["q"]) % 2 == 1 else dm
			n["out"] += int(absf(q.x) + hf.x > float(b[3]) + 0.05 or absf(q.z) + hf.y > float(b[5]) + 0.05)
			n["along"] += int(absf(q.x + 3.0) + hf.x > float(b[3]) + 0.05)
			if XaFurnish.height_of(r["key"]) >= 0.12 and not r["key"] in XaFurnish.RUGS:
				for d: Dictionary in L["item"]["rooms"][0]["doors"]:
					n["door"] += int(absf(q.x - float(d["at"][0]) - float(d["n"][0]) * 0.5) < hf.x + 0.3 and absf(q.z - float(d["at"][1]) - float(d["n"][1]) * 0.5) < hf.y + 0.3)
		if L.has("hall"):
			n["halls"] += 1
		elif laid == 0:
			n["bare"] += 1
			bare.append("%s %s" % [L["id"], L["kind"]])
		n["dark"] += int((p["lamps"] as Array).is_empty())
		for l: Dictionary in p["lamps"]:
			n["lamps"] += 1
			n["astray"] += int(KratorLampPool.room_at(p["rooms"], Vector3(l["at"][0], l["at"][1], l["at"][2])) != str(l["room"]))
	ok("  %d pieces in %d rooms and %d galleries and halls, %d rooms bare" % [n["pieces"], Ls.size() - int(n["halls"]), n["halls"], n["bare"]], int(n["bare"]) == 0 and int(n["pieces"]) > 6000, str(bare.slice(0, 8)))
	ok("  each inside its room (%d not), on its floor (%d not), no door blocked (%d)" % [n["out"], n["off"], n["door"]], int(n["out"]) + int(n["off"]) + int(n["door"]) == 0)
	ok("  negative: 3 m along, %d are not" % n["along"], int(n["along"]) > int(n["pieces"]) / 2)
	ok("  %d lamps, each in its own room (%d astray), none dark (%d)" % [n["lamps"], n["astray"], n["dark"]], int(n["astray"]) + int(n["dark"]) == 0)
	# from a gallery: its own storey's rooms stand, the next storeys' galleries, no more
	var L0: Dictionary = Ls.filter(func(L: Dictionary) -> bool: return L["id"] == "arc.6.0.2.hall")[0]
	var eye := XaRooms._xf(L0) * Vector3(14.0, 1.6, 0.0)
	fu.call("update", eye, 0)
	var all: Array = fu.get("lots")
	var on := {}
	for i: int in (fu.get("stood") as Dictionary):
		on[all[i].get("storey", "house")] = int(on.get(all[i].get("storey", "house"), 0)) + 1
	ok("  from a gallery its own storey's rooms stand furnished, and the galleries over and under it", int(on.get("6.0.2", 0)) >= 8 and int(on.get("6.0.1", 0)) == 1 and int(on.get("6.0.3", 0)) == 1 and on.size() == 3, str(on))
	var pool: KratorLampPool = fu.get("pool")
	for hour: float in [12.5, 22.0]:
		var lit := KratorLampPool.pick_rooms(pool.lamps, eye, hour, null, 48, pool.rooms)
		ok("    and %d lamps light it" % lit.size(), lit.size() >= 16)
	fu.call("update", eye + Vector3(900.0, 0.0, 0.0), 0)
	ok("  from afar none do", (fu.get("stood") as Dictionary).is_empty())
	# their colliders come and go with the eye
	var R: Node3D = sb.get("rooms")
	R.call("update", eye, 0)
	var near := (R.get("flats") as Array).filter(func(F: Dictionary) -> bool: return F["body"] != null).size()
	ok("  %d of %d storeys keep their colliders round a person there" % [near, (R.get("flats") as Array).size()], near >= 7 and near < 20)


## the name of what a query met (the collider's shape)
func _name(h: Dictionary) -> String:
	var b := h["collider"] as CollisionObject3D
	return str((b.shape_owner_get_owner(b.shape_find_owner(int(h["shape"]))) as Node).name)


func _caravan() -> void:
	var R: PackedVector3Array = _refit().get("route")
	ok("a caravan of %d yaks walks a %d-point road" % [_refit().get("metrics")["caravan_beasts"], R.size()], int(_refit().get("metrics")["caravan_beasts"]) == 3 and R.size() > 60)
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 1.9, 2.2)
	var gr: Array[RID] = [(rg.get("_col_body") as StaticBody3D).get_rid()]      # (the slope itself: _hill had it made here)
	var shut := func(P: PackedVector3Array) -> Array:
		var o := []
		for p: Vector3 in P:
			# (but for the roadway itself: on the slope it comes up beside the beast)
			var m := _meets(box, p + Vector3(0.0, 1.5, 0.0), 0.0, gr).filter(func(h: Dictionary) -> bool: return not _name(h) in ["Bucket_bucket_8", "Bucket_bucket_34"])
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
		if i == 0 or i == L.size() - 1:
			p += (L[1 if i == 0 else i - 1] - L[i]).normalized() * 0.1        # the bed's own ends: a hand in, not along the very edge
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
	ok("Strongbow mount exposes distance_to and mount_now for start_game", sb.has_method("distance_to") and sb.has_method("mount_now"))
	if SbHomes.has_kit():
		var sim_sb: Node3D = sb.get("sim")
		sb.call("tick", 0.25, 30.0, 10.5, sb.global_transform * Vector3(0.0, 764.0, 140.0))
		var km_sb: RefCounted = sim_sb.get("kmoney") if sim_sb != null else null
		var lr_sb: Dictionary = sim_sb.call("get_ledger_report") if sim_sb != null else {}
		var ma_sb: Array = (km_sb.call("check") as Array) if km_sb != null else ["no_kmoney"]
		var pls_sb: Dictionary = sim_sb.get("places") if sim_sb != null else {}
		ok("PlacedStrongbowSim mounted (census 7000, Devisers Seal Window, Governor Captains Table, Two Horns Muster, KMoney & ledger)",
			sim_sb != null and int(sim_sb.get("census")) == 7000 and (sim_sb.get("citizens") as Array).size() >= 450
			and pls_sb.has("sb.hall.devisers_window") and pls_sb.has("sb.foot.governor") and pls_sb.has("sb.plaza.twohorns")
			and bool(lr_sb.get("ok", false)) and ma_sb.is_empty(),
			"cits=%d ledger=%s money_bad=%s" % [(sim_sb.get("citizens") as Array).size() if sim_sb != null else 0, str(lr_sb.get("ok", false)), str(ma_sb)])
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
