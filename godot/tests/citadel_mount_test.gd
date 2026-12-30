extends SceneTree
## THE SEAM between the citadel and the open world (2026-12-26), in a stand-in for it (citadel/tools/stand_in_world.gd: the town's own mount, the region's own arithmetic of cuts, an
## origin that is shifted). On paper: the ground is let down under every floor of ours and nowhere else, nothing of the old palace is left on the site. In the scene: it comes
## and goes, one walks up from the road into the court, things and people are where they are in its own scene, and the world has its own eye back out of doors.
##   python3 tools/harness.py lock --lane auto --stall 120 --desc "the citadel's seam" -- godot --headless --path godot -s res://tests/citadel_mount_test.gd -- --citadel --no-gi --zones=land,walls,shells,gate,court
##   (about two minutes; with --paper ten seconds)
const World := preload("res://citadel/tools/stand_in_world.gd")
const Place := preload("res://citadel/cd_place.gd")
const Steps := preload("res://citadel/cd_steps.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Ground := preload("res://citadel/cd_ground.gd")
const LAID := "res://data/erehwon-city/town-laid.json"
const PRE := "citadel_"

var passed := 0
var failed := 0
var world: Node = null
var mount: RefCounted = null


func ok(name: String, cond: bool, why: Variant = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name, "  ", why)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	world = (load("res://citadel/tools/stand_in_world.tscn") as PackedScene).instantiate()
	world.set("hold", true)
	root.add_child(world)
	mount = world.get("citadel_mount")
	_ground()
	_town()
	if not OS.get_cmdline_user_args().has("--paper"):
		await _scene()
	print("citadel_mount: %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 else 1)


# ------------------------------------------------------------------ on paper: the ground
func _in_holes(x: float, z: float) -> bool:
	return Place.HOLES.any(func(r: Rect2) -> bool: return r.has_point(Vector2(x, z)))


## how high the region's ground stands at a place of the plan, in the plan's metres
func _high(x: float, z: float) -> float:
	var o: Vector3 = (mount.get("xf") as Transform3D).origin
	return float(world.get("region").call("height_at", x + o.x, z + o.z)) - o.y


func _ground() -> void:
	var region: RefCounted = world.get("region")
	var both: Array = region.get("town_cuts")
	var pts := PackedVector2Array()
	for j in range(-130, 330, 3):
		for i in range(-255, 256, 3):
			pts.append(Vector2(i + 0.37, j + 0.61))
	var with_it := PackedFloat32Array()
	for p in pts:
		with_it.append(_high(p.x, p.y))
	region.set("town_cuts", [both[0]])
	var worst := 0.0
	var at := Vector2.ZERO
	var off := 0.0
	var sunk := 0
	for i in pts.size():
		var h := _high(pts[i].x, pts[i].y)
		if _in_holes(pts[i].x, pts[i].y):
			sunk += int(with_it[i] < h - 0.01)
			continue
		off = maxf(off, absf(h - Ground.town(pts[i].x, pts[i].y)))      # (the same ground as the standalone scene's)
		if absf(h - with_it[i]) > worst:
			worst = absf(h - with_it[i])
			at = pts[i]
	ok("outside the walls and the porch the ground is as the town has it", worst < 0.01, "%.3f m at %s; let down at %d places inside" % [worst, at, sunk])
	ok("and it is the ground the citadel's own scene draws there", off < 0.06, "%.3f m apart at most" % off)
	var wrong: Dictionary = (both[1] as Dictionary).duplicate()
	wrong["pin"] = (wrong["pin"] as Vector2) + Vector2(8, 0)
	region.set("town_cuts", [both[0], wrong])
	worst = 0.0
	for i in range(0, pts.size(), 3):
		if not _in_holes(pts[i].x, pts[i].y):
			worst = maxf(worst, absf(_high(pts[i].x, pts[i].y) - Ground.town(pts[i].x, pts[i].y)))
	ok("(a cut eight metres off would be seen)", worst > 0.5, "%.2f m" % worst)

	# every place where somebody can walk or stand, or sleep, has the ground under it
	var walk: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/walk.json"))
	for cut: bool in [true, false]:
		region.set("town_cuts", both if cut else [both[0]])
		var through := 0
		var least := INF
		var where := []
		for q: Array in walk["node"]:
			var gap := float(q[1]) - _high(float(q[0]), float(q[2]))
			if gap < 0.05 and _in_holes(float(q[0]), float(q[2])):
				through += 1
				if where.size() < 25:
					where.append(q.slice(0, 3))
			if _in_holes(float(q[0]), float(q[2])):
				least = minf(least, gap)
		if cut:
			ok("the ground lies under every way there is", through == 0, "%d stand in it %s; the nearest is %.2f m over it" % [through, where, least])
		else:
			ok("(without the cut it would stand in many)", through > 500, through)
	region.set("town_cuts", both)
	var stands: Array = (walk["node"] as Array).filter(func(q: Array) -> bool: return str(walk["rooms"][int(q[4])]).ends_with("steps") if int(q[4]) >= 0 else false)
	var rooms := 0
	var bad := []
	for r: Dictionary in Plan.rooms():
		if r.get("open", false):
			continue
		var poly: PackedVector2Array = r["poly"]
		var mid := Vector2.ZERO
		for p in poly:
			mid += p / poly.size()
		for p in poly:
			var q := p.lerp(mid, 0.04)
			rooms += 1
			if _high(q.x, q.y) > float(r["y"]) - 0.05 and not stands.any(func(s: Array) -> bool: return Vector2(s[0], s[2]).distance_to(q) < 2.5 and float(s[1]) > _high(q.x, q.y) + 0.1):      # (steps lie higher at one end)
				bad.append([r["id"], q.snappedf(0.1), snappedf(_high(q.x, q.y) - float(r["y"]), 0.01)])
	ok("and under every corner of every room", bad.is_empty(), "%d corners %s" % [rooms, bad.slice(0, 40)])


# ------------------------------------------------------------------ on paper: the town
func _foot(q: Dictionary, w: float, d: float) -> PackedVector2Array:
	var a := float(q.get("ry", 0.0))
	var u := Vector2(cos(a), -sin(a)) * w * 0.5
	var v := Vector2(sin(a), cos(a)) * d * 0.5
	var c := Vector2(float(q["x"]), float(q["z"]) - Place.TOWN_Z)
	return PackedVector2Array([c - u - v, c + u - v, c + u + v, c - u + v])


## what of a town stands in a room, in the walls, in the forebuilding or in the way of the aqueduct: by the citadel's plan, not by the rule that cleared it
func _in_the_way(laid: Dictionary) -> Array:
	var ours: Array = [PackedVector2Array([Vector2(-208, 0), Vector2(208, 0), Vector2(208, 244), Vector2(-208, 244)]), PackedVector2Array([Vector2(-34, -38), Vector2(34, -38), Vector2(34, 0), Vector2(-34, 0)])]
	for j in 19:      # (its piers stand under every arch of 8.2 m: cd_z_walls.gd `_aqueduct`)
		var c := Vector2(262, 398).lerp(Vector2(209.5, 246), j / 18.0)
		ours.append(PackedVector2Array([c + Vector2(-1, -1), c + Vector2(1, -1), c + Vector2(1, 1), c + Vector2(-1, 1)]))
	for r: Dictionary in Plan.rooms():
		ours.append(r["poly"])
	var out := []
	for kind: String in ["lots", "stations", "setpieces"]:
		for q: Dictionary in laid[kind]:
			var w := float(q.get("w", float(q.get("half", 1.0)) * 2.0))
			var d := float(q.get("d", float(q.get("half", 1.0)) * 2.0))
			if absf(float(q["x"])) > 330.0 or absf(float(q["z"]) - Place.TOWN_Z - 150.0) > 330.0:
				continue
			var f := _foot(q, w, d)
			if ours.any(func(g: PackedVector2Array) -> bool: return not Geometry2D.intersect_polygons(f, g).is_empty()):
				out.append(str(q.get("id", kind)))
	for w: Dictionary in laid["ways"]:
		var line := PackedVector2Array()
		for p: Array in w["pts"]:
			line.append(Vector2(float(p[0]), float(p[1]) - Place.TOWN_Z))
		if Geometry2D.intersect_polyline_with_polygon(line, ours[0]).size() + Geometry2D.intersect_polyline_with_polygon(line, ours[1]).size() > 0:
			out.append(str(w["tag"]))
	return out


func _town() -> void:
	var laid: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAID))
	var left := _in_the_way(world.get("town_mount").get("laid"))
	ok("nothing of the old palace is left on the site", left.is_empty(), left.slice(0, 8))
	var before := _in_the_way(laid)
	ok("(as it was laid out much would be)", before.size() > 200, before.size())
	var kept: Dictionary = Place.trim(laid)
	var road: Array = ((kept["ways"] as Array).filter(func(w: Dictionary) -> bool: return str(w["tag"]) == "Golden Way Upper Ramp"))[0]["pts"]
	var foot := Vector2(float(road[-1][0]), float(road[-1][1]) - Place.TOWN_Z)
	var tread := Place.WAY_FOOT.y
	var over := tread - _high(foot.x, foot.y)
	ok("the town's road ends where our stair begins, and its last step lies in the ground", absf(foot.x) < 0.1 and absf(foot.y - Place.STAIR.position.y) < 0.1 and over < -0.05 and over > -0.6, "at %s, %.2f m over it" % [foot, over])
	var flora := Flora.new()
	mount.call("keep_plants", flora)
	var o: Vector3 = (mount.get("xf") as Transform3D).origin
	var has := func(x: float, z: float) -> bool: return flora.trail_bins.has(Vector2i(floori((x + o.x) / 4.0), floori((z + o.z) / 4.0)))
	ok("no tree of the valley is planted in it, and those round it stay", has.call(0, 100) and has.call(-200, 10) and has.call(0, -40) and has.call(262, 398) and not has.call(0, 262) and not has.call(-230, 100) and not has.call(60, -40), flora.trail_bins.size())


class Flora extends RefCounted:
	var trail_bins := {}


# ------------------------------------------------------------------ in the scene
var host: Node3D = null


func _plan(p: Vector3) -> Vector3:
	return host.call("here", p)


## somebody stands at p of the plan and looks at q
func _stand(p: Vector3, q: Vector3) -> void:
	var walker: CharacterBody3D = world.get("walker")
	walker.global_position = host.call("there", p)
	walker.velocity = Vector3.ZERO
	var d := q - (p + Vector3(0, 1.62, 0))
	world.set("yaw", atan2(-d.x, -d.z))
	world.set("pitch", clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.4, 1.4))
	world.set("walk_mode", true)
	world.set("first_person", true)
	var cam: Camera3D = world.get("cam")
	cam.global_position = walker.global_position + Vector3(0, 1.62, 0)
	cam.rotation = Vector3(world.get("pitch"), world.get("yaw"), 0.0)
	cam.force_update_transform()


## walks from place to place of the plan on the walker's own feet; how far it came, and where it stuck
func _walk(way: Array) -> Array:
	var walker: CharacterBody3D = world.get("walker")
	walker.global_position = host.call("there", way[0]) + Vector3(0, 0.03, 0)      # (as the host sets one down: a body put exactly into the face of a floor hangs in it now and then)
	var fall := 0.0
	var dt := 1.0 / 60.0
	var long := 0.0
	for j in range(1, way.size()):
		var to: Vector3 = way[j]
		var best := INF
		var stuck := 0
		while true:
			var p := _plan(walker.global_position)
			var d := Vector2(to.x - p.x, to.z - p.z)
			if d.length() < 0.35:
				break
			if d.length() < best - 0.01:
				best = d.length()
				stuck = 0
			else:
				stuck += 1
				if stuck > 90:
					var by := []
					for i in walker.get_slide_collision_count():
						var c := walker.get_slide_collision(i)
						by.append("%s %s" % [(c.get_collider() as Node).name, c.get_normal().snappedf(0.01)])
					return [false, "stuck at %s on the way to %s, by %s" % [p, to, by], long]
			fall = -0.5 if walker.is_on_floor() else maxf(fall - 20.0 * dt, -42.0)
			d = d.normalized() * 3.0
			walker.velocity = Vector3(d.x, fall, d.y)
			walker.move_and_slide()
			var now := _plan(walker.global_position)
			long += Vector2(now.x - p.x, now.z - p.z).length()
			if now.y < to.y - 60.0:
				return [false, "fell at %s" % now, long]
		var end := _plan(walker.global_position)
		if absf(end.y - to.y) > 0.9:
			return [false, "at %s, but %.2f m too %s" % [to, absf(end.y - to.y), "high" if end.y > to.y else "low"], long]
	return [true, "%.0f m, from %.1f up to %.1f" % [long, (way[0] as Vector3).y, _plan(walker.global_position).y], long]


func _scene() -> void:
	var anchor: Node3D = world.get("anchor")
	var walker: CharacterBody3D = world.get("walker")
	var cam: Camera3D = world.get("cam")
	var env: Environment = world.get("sky").env
	var feet := walker.get_children().filter(func(n: Node) -> bool: return n is CollisionShape3D and not (n as CollisionShape3D).disabled)
	var mask := walker.collision_mask
	var was := anchor.get_child_count()

	# it comes as it does in a game: on a worker, then a zone a frame
	mount.set("auto", true)
	cam.global_position = world.call("at_plan", Vector3(0, 40, -300))
	var frames := 0
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 240000:
		mount.call("update", cam.global_position)
		frames += 1
		await process_frame
		if mount.get("node") != null and not bool(mount.call("is_busy")):
			break
	host = mount.get("node")
	mount.call("update", cam.global_position)
	var st: Dictionary = mount.get("stats")
	print("  it came in %d ms, %d frames meanwhile, %d ms of it on the main thread, the longest step %d ms" % [st["build_ms"], frames, st["steps_ms"], st["worst_step_ms"]])
	ok("it is drawn while the world goes on, and then comes in zone by zone", host != null and frames > 50, "%d frames" % frames)
	if host == null:
		return
	ok("it is not shown before the town itself is there", not host.visible, "")
	mount.set("town", null)      # (from here on without the town: its houses take half a minute, and nothing below asks for them)
	mount.set("auto", false)
	mount.call("update", cam.global_position)
	var counts: Dictionary = {}
	for id: String in host.get("zones"):
		counts[id] = ((host.get("zones")[id] as Node3D).get("stats") as Dictionary).duplicate()

	# up from the road
	await physics_frame
	await process_frame
	var up := [Vector3(0, _high(0, -111) + 0.3, -111), Vector3(0, Place.WAY_FOOT.y, Place.WAY_FOOT.z)] + Array(Steps.way()) + [Vector3(0, -29.4, -39.2), Vector3(0, -29.4, -36), Vector3(5.2, -29.4, -36), Vector3(29.3, -15.5, -36), Vector3(29.3, -15.5, -32),
		Vector3(28, -15.5, -32), Vector3(4.6, -1.5, -32), Vector3(0, -1.5, -26), Vector3(0, -1.5, -6), Vector3(0, -1.5, 8), Vector3(0, -1.5, 24)]
	_stand(up[0], up[1])
	await process_frame
	await process_frame
	await physics_frame
	var r := _walk(up)
	ok("one walks from the town's road up the stair, through the gate and into the court", r[0], r[1])
	ok("and never sinks into the ground on the way", int(world.get("rescues")) == 0, world.get("rescues"))
	var road: StaticBody3D = (host.get("zones")["land"] as Node3D).get("body")
	var lies := road.collision_layer
	road.collision_layer = 0
	await physics_frame
	r = _walk(up)
	ok("(without our stair one would not)", not r[0], r[1])
	road.collision_layer = lies

	if host.get("sim") != null:      # (our own town, its drum and its people are the standalone scene's)
		var lost := (host.get("sim").get("everybody") as Array).filter(func(c: Dictionary) -> bool: return c.has("strolls") or str(c["line"]) == "steps.jar")
		ok("nobody waits at a drum that is not there", lost.is_empty(), lost.size())

	# within: before three things of the court's and the gate's, and with everybody where they are
	var before: Array = []
	for id: String in ["court", "gate"]:
		var z: Node3D = (host.get("zones") as Dictionary).get(id)
		var got := 0
		for u: Dictionary in (z.get("uses") as Array if z != null else []):
			var at: Vector3 = z.transform * (u["p"] as Vector3)
			for a in 8:
				var from := at + Vector3(sin(a * PI / 4.0), 0.0, cos(a * PI / 4.0)) * 1.1
				from.y = -1.5
				if got < 3 and absf(at.y + 0.6) < 1.0 and str(host.call("_zone_at", from + Vector3(0, 1.62, 0))) == id:
					_stand(from, at)
					host.call("_tick_prompt", 0.02)
					if str((host.get("touch").get("best") as Dictionary).get("prompt", "")) != "":
						before.append([from, at])
						got += 1
						break
	var spots := {}
	var asked := {}
	for shift: Vector2 in [Vector2.ZERO, Vector2(-192, 448)]:
		if shift != Vector2.ZERO:
			var region: RefCounted = world.get("region")
			world.call("shift", region.call("rebase_to", (region.get("origin") as Vector2).x + shift.x, (region.get("origin") as Vector2).y + shift.y))
			await physics_frame
			await process_frame
		var key := str(shift)
		if host.get("sim") != null:
			var l := []
			for i in (host.get("folk").get("who") as Array).size():
				l.append((host.call("here", ((host.get("folk").get("who") as Array)[i]["node"] as Node3D).global_position) as Vector3).snappedf(0.01))
			spots[key] = l
		for q: Array in before:
			_stand(q[0], q[1])
			host.call("_tick_prompt", 0.02)
			var b: Dictionary = host.get("touch").get("best")
			(asked.get_or_add(key, []) as Array).append([host.call("_zone_at", host.call("eye_at")), str(b.get("prompt", "")), str(b.get("sub", ""))])
	var ks := asked.keys()
	ok("when the world shifts its origin one is still in the same room, before the same things", asked[ks[0]] == asked[ks[1]], "%s and %s" % [asked[ks[0]], asked[ks[1]]])
	var prompts := (asked[ks[0]] as Array).filter(func(q: Array) -> bool: return q[1] != "")
	ok("and there is something to do there", prompts.size() >= 4, prompts)
	if not spots.is_empty():
		var moved := 0
		var who := []
		for i in (spots[ks[0]] as Array).size():
			if (spots[ks[0]][i] as Vector3).distance_to(spots[ks[1]][i]) > 2.5:
				moved += 1
				who.append([(host.get("sim").get("citizens") as Array)[i]["id"], spots[ks[0]][i], spots[ks[1]][i]])
		ok("and so is everybody else", moved == 0, "%d of %d are not: %s" % [moved, (spots[ks[0]] as Array).size(), who.slice(0, 4)])

	# the eye: in a room ours, before the world's next frame its own again
	var ear := Ear.new()
	ear.env = env
	world.add_child(ear)
	var late := Ear.new()
	late.env = env
	late.process_priority = 100
	world.add_child(late)
	_stand(Vector3(0, -1.5, -160), Vector3(0, 0, 0))
	for j in 3:
		await process_frame
	var own := env.volumetric_fog_density
	var white := env.tonemap_white
	ear.heard.clear()
	late.heard.clear()
	host.call("_enter", "gate", true)
	_stand(Vector3(0, -1.5, 5), Vector3(0, -1.0, 30))
	for j in 90:
		_stand(Vector3(0, -1.5, 5), Vector3(0, -1.0, 30))
		await process_frame
	var share := 1.0 - float((host.get("_env") as Dictionary).get("sky", 1.0))
	ok("the world never reads the citadel's air for its own", ear.heard.size() > 60 and ear.heard.all(func(q: Vector2) -> bool: return absf(q.x - own) < 1e-7 and absf(q.y - white) < 1e-4), "%d frames, share %.2f" % [ear.heard.size(), share])
	ok("though within it is the citadel's", share > 0.5 and absf((late.heard[-1] as Vector2).y - white) > 0.5, "%s against %s" % [late.heard[-1], Vector2(own, white)])
	(host.get("lent") as Node).set_process(false)
	ear.heard.clear()
	for j in 4:
		_stand(Vector3(0, -1.5, 5), Vector3(0, -1.0, 30))
		await process_frame
	ok("(if it were not given back the world would)", ear.heard.any(func(q: Vector2) -> bool: return absf(q.y - white) > 0.5), "")
	(host.get("lent") as Node).set_process(true)
	(host.get("lent") as Node).call("give_back")
	_stand(Vector3(0, -80, -160), Vector3(0, 0, 0))
	var t1 := Time.get_ticks_msec()
	while Time.get_ticks_msec() < t1 + 9000 and (env.tonemap_white != white or Time.get_ticks_msec() < t1 + 1000):      # (one's eye takes its time)
		await process_frame
	ok("out on the road all of it is given back, the feet too", absf(env.tonemap_white - white) < 1e-4 and absf(env.volumetric_fog_density - own) < 1e-7 and walker.collision_mask == mask
		and feet.all(func(c: CollisionShape3D) -> bool: return not c.disabled), "%s %s" % [env.tonemap_white, walker.collision_mask])

	# away, and back again
	var inv: RefCounted = host.get("touch").get("inv")
	inv.call("add", PRE + "token", 1)
	inv.call("remove", PRE + "pencil", 1)
	host.call("set_flag", "lamp:seen")
	(host.get("_seen") as Dictionary)["gate"] = true
	var sim2: Node = host.get("sim")
	var purse := float(sim2.call("_bal", "player")) if sim2 != null else 0.0
	var gone: Node = host
	mount.call("drop")
	await process_frame
	await process_frame
	ok("it goes away whole", not is_instance_valid(gone) and anchor.get_child_count() == was and walker.collision_mask == mask and feet.all(func(c: CollisionShape3D) -> bool: return not c.disabled)
		and walker.get_children().filter(func(n: Node) -> bool: return n is CollisionShape3D).size() == feet.size(), "%d of %d under the anchor" % [anchor.get_child_count(), was])
	var things := Performance.get_monitor(Performance.OBJECT_COUNT)
	world.get("sky").hour = fposmod(world.get("sky").hour + 3.0, 24.0)
	mount.call("mount_now")
	host = mount.get("node")
	await process_frame
	inv = host.get("touch").get("inv")
	var sim3: Node = host.get("sim")
	ok("come back, one has what one had: the token, the seen lamp, the purse, and no second pencil", int(inv.call("count", PRE + "token")) == 1 and int(inv.call("count", PRE + "pencil")) == 0 and bool(host.call("has", "lamp:seen"))
		and (sim3 == null or absf(float(sim3.call("_bal", "player")) - purse) < 0.01), "%s %s" % [inv.call("count", PRE + "token"), inv.call("count", PRE + "pencil")])
	if sim3 != null:
		ok("and the people are where they are at this hour", sim3 == sim2 and absf(float(sim3.get("clock_min")) - (floorf(world.get("sky").day) * 1440.0 + float(world.get("sky").hour) * 60.0)) < 2.0, "%.1f" % float(sim3.get("clock_min")))
	var same := true
	for id: String in counts:
		same = same and ((host.get("zones")[id] as Node3D).get("stats") as Dictionary)["tris"] == counts[id]["tris"]
	ok("and the walls are the same walls", same, "")
	gone = host
	mount.call("drop")
	await process_frame
	await process_frame
	var more := Performance.get_monitor(Performance.OBJECT_COUNT) - things
	ok("nothing is left behind by coming and going", absf(more) < 400, "%d objects more than the time before" % more)

	# and its own scene is the same citadel
	world.queue_free()
	await process_frame
	await process_frame
	var alone: Node = (load("res://citadel.tscn") as PackedScene).instantiate()
	root.add_child(alone)
	await process_frame
	var differ := []
	for id: String in counts:
		if id == "land":
			continue
		var s: Dictionary = ((alone.get("zones") as Dictionary)[id] as Node3D).get("stats")
		for q: String in ["tris", "meshes", "parts", "cols"]:
			if int(s[q]) != int(counts[id][q]):
				differ.append([id, q, s[q], counts[id][q]])
	ok("zone for zone it is what stands in its own scene", differ.is_empty() and counts.size() >= 3, differ if not differ.is_empty() else counts.keys())
	alone.queue_free()
	await process_frame


class Ear extends Node:
	var env: Environment = null
	var heard: Array = []
	func _process(_dt: float) -> void:
		heard.append(Vector2(env.volumetric_fog_density, env.tonemap_white))
