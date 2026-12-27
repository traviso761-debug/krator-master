extends SceneTree
## EREHWON CITY'S PEOPLE in the open world (xanadu/xa_erehwon_city_mount.gd starts xanadu/xa_placed_erehwon_sim.gd once the
## city stands). On the sphere's drawn ground, the city and its sim mounted as in play, over real frames. Headless:
##   & <godot> --headless --path godot --script res://tests/xanadu_erehwon_sim_test.gd
##   - the sim comes up by itself after the city, its plain data on the worker, no step of the rest holding a frame long
##   - a person for every drawn bed, the rest of the census as totals; nearly all with a market in reach
##   - in play a frame's share of it is small, and no one waits long for it
##   - its people stand on the drawn ground, out of the lake (negative: raised 2 m is caught) and out of the houses they pass
##   - a day passes: they sleep, eat and work, trains and barges come, the goods and money books close (negative: a kilo lost shows)
##   - out of range the city goes and its people sleep; back in range they are the same people, moved on to the clock
const XaRegion := preload("res://krator/xa_region_ground.gd")
const Mount := preload("res://xanadu/xa_erehwon_city_mount.gd")
const PLAY_MIN_S := 1440.0 / (72.0 * 60.0)      # game minutes a real second (game_pace.json: a 72-minute day)

var region: RefCounted = null
var anchor: Node3D = null
var M: RefCounted = null
var passes := 0
var fails := 0
var near := Vector3.ZERO


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	region = XaRegion.new()
	region.call("use_drawn")
	if not bool(region.call("load_data")):
		print("couldn't check: no drawn ground (godot/data/xanadu-drawn)")
		quit(77)
		return
	anchor = Node3D.new()
	root.add_child(anchor)
	region.set("anchor", anchor)
	for nm: String in ["TerrainRoot", "WaterRoot"]:
		var n := Node3D.new()
		n.name = nm
		anchor.add_child(n)
	region.call("build", anchor.get_child(0), anchor.get_child(1))
	region.call("carve_rivers")
	M = Mount.new()
	M.set("with_crowd", false)
	ok("the city's mount is up", bool(M.call("setup", region, anchor, [])))
	region.call("set_town_cuts", [M.get("cut_record")])
	M.set("auto", true)
	await process_frame
	near = M.call("centre_global")
	await _stream_until(func() -> bool: return M.get("sim") != null, near)
	_up()
	_play()
	_ground()
	await _surface()
	_day()
	await _away()
	var t0 := Time.get_ticks_msec()
	var g2: Array = await _drop()
	print("the city's node let go in %d ms, %.0f ms the longest frame" % [Time.get_ticks_msec() - t0, g2[0]])
	t0 = Time.get_ticks_msec()
	if M.get("people") != null:
		(M.get("people") as Node3D).free()
	print("its people in %d ms" % (Time.get_ticks_msec() - t0))
	t0 = Time.get_ticks_msec()
	anchor.queue_free()
	M = null
	region = null
	for _k in range(4):
		await process_frame
	print("the world let go in %d ms" % (Time.get_ticks_msec() - t0))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## the mount's update over real frames, as the open world calls it, until `done`
func _stream_until(done: Callable, eye: Vector3) -> void:
	var t0 := Time.get_ticks_msec()
	while not bool(done.call()) and Time.get_ticks_msec() - t0 < 600000:
		M.call("update", eye)
		await process_frame


func _up() -> void:
	var sim: Node = M.get("sim")
	var st: Dictionary = M.get("stats")
	ok("the city's sim comes up after it", sim != null, "%s ms on the worker" % str(st.get("sim_worker_ms")))
	if sim == null:
		print("%d passed, %d failed" % [passes, fails])
		quit(1)
		return
	ok("no step of it holds a frame long", float(st["sim_step_ms_max"]) < 250.0, "%.0f ms the longest" % float(st["sim_step_ms_max"]))
	var r: Dictionary = sim.call("city_report")
	ok("a person a drawn bed, the rest of the census as totals", int(r["people"]) > 14000 and int(r["people"]) + int(r["as_totals"]) == int(r["census"]),
		"%d and %d of %d" % [r["people"], r["as_totals"], r["census"]])
	var pl: Dictionary = sim.get("places")
	var far := 0
	for c: Dictionary in sim.get("citizens"):
		var h: Vector2 = pl[c["home"]]["door"]
		far += 1 if (sim.get("depots") as Array).all(func(d: String) -> bool: return (pl[d]["door"] as Vector2).distance_to(h) > 350.0) else 0
	ok("nearly all live within 350 m of a market", far < int(r["people"]) / 50, "%d do not; %d markets" % [far, r["markets"]])


## at the world's own pace, sixty frames a second, for a minute and a half of play
func _play() -> void:
	var sim: Node = M.get("sim")
	var t: float = float(sim.get("clock_min"))
	var tot := 0
	var worst := 0
	var n := 5400
	for k in range(n):
		t += PLAY_MIN_S / 60.0
		var u := Time.get_ticks_usec()
		M.call("tick", 1.0 / 60.0, floorf(t / 1440.0), fposmod(t / 60.0, 24.0), near)
		var d := Time.get_ticks_usec() - u
		tot += d
		worst = maxi(worst, d)
	ok("a frame of it is small", float(tot) / n / 1000.0 < 2.0, "%.2f ms a frame on average, %.1f the longest" % [float(tot) / n / 1000.0, worst / 1000.0])
	ok("nobody waits for it", int((sim.get("metrics") as Dictionary).get("due_waiting", 0)) < 200, str((sim.get("metrics") as Dictionary).get("due_waiting")))


func _ground() -> void:
	var sim: Node = M.get("sim")
	var xf: Transform3D = M.get("xf")
	var G: RefCounted = sim.get("ground")
	var off := func(lift: float) -> int:
		var n := 0
		for c: Dictionary in sim.get("citizens"):
			var p: Vector2 = (sim.call("citizen_pos", c) as Dictionary)["pos"]
			var s := xf * Vector3(p.x, 0.0, p.y)
			n += 1 if absf(float(G.call("height_at", p.x, p.y)) + lift - float(region.call("height_at", s.x, s.z))) > 0.05 else 0
		return n
	ok("its people stand on the drawn ground", int(off.call(0.0)) == 0)
	ok("  negative: raised 2 m is caught", int(off.call(2.0)) > 1000)
	# the streets' own nodes, and where people walk, against the lake and the houses
	var wet := 0
	var walk: RefCounted = sim.get("walk")
	for v: Vector3 in walk.get("pos"):
		if walk.get("tag")[walk.call("nearest", v)] != "isle" and float(G.call("height_at", v.x, v.z)) < -520.3:
			wet += 1
	ok("no street runs in the lake", wet < walk.get("pos").size() / 50, "%d of %d nodes" % [wet, walk.get("pos").size()])


## where the drawn ones' feet are put (the sim's _stand_y), against the top of the plinth under them: a ray on the plinths
## alone, from high over the roofs. (This headless ground has no body of its own: the open ground is the shots' to show)
func _surface() -> void:
	await physics_frame
	await physics_frame
	var sim: Node = M.get("sim")
	var xf: Transform3D = M.get("xf")
	var G: RefCounted = sim.get("ground")
	var space := anchor.get_world_3d().direct_space_state
	var skip: Array[RID] = []
	for b: Node in (M.get("node") as Node).find_children("*", "CollisionObject3D", true, false):
		if str(b.name) != "PlinthColliders":
			skip.append((b as CollisionObject3D).get_rid())
	var on := 0
	var off := 0
	var bare := 0
	var deep := 0.0
	for c: Dictionary in sim.get("citizens"):
		var cp: Dictionary = sim.call("citizen_pos", c)
		if not bool(cp["outdoor"]):
			continue
		var p: Vector2 = cp["pos"]
		var gy := float(G.call("height_at", p.x, p.y))
		var w := anchor.global_transform * (xf * Vector3(p.x, gy, p.y))
		var q := PhysicsRayQueryParameters3D.create(w + Vector3.UP * 60.0, w - Vector3.UP * 0.3)
		q.exclude = skip
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			continue
		on += 1
		var top := (hit["position"] as Vector3).y - w.y
		deep = maxf(deep, top)
		bare += 1 if absf(top) > 0.1 else 0
		off += 1 if absf(float(sim.call("_stand_y", p, gy)) - gy - top) > 0.1 else 0
	ok("those on a house's plinth stand on its top", on > 50 and off < on / 50, "%d of %d not; the highest %.1f m" % [off, on, deep])
	ok("  negative: on the bare ground they are sunk in it", bare > on / 4, "%d of %d" % [bare, on])


func _in_houses(sim: Node) -> Array:
	var cells := {}
	for id: String in sim.get("places"):
		var p: Dictionary = sim.get("places")[id]
		if p.has("lot") and not bool(p["outdoor"]):
			var L: Dictionary = p["lot"]
			var r := ceili((float(L["w"]) + float(L["d"])) * 0.5 / 40.0)
			var k := Vector2i(floori(float(L["x"]) / 40.0), floori(float(L["z"]) / 40.0))
			for dx in range(-r, r + 1):
				for dz in range(-r, r + 1):
					(cells.get_or_add(k + Vector2i(dx, dz), []) as Array).append(p)
	var walking := 0
	var inside := 0
	for c: Dictionary in sim.get("citizens"):
		var cp: Dictionary = sim.call("citizen_pos", c)
		if not bool(cp["moving"]):
			continue
		walking += 1
		var q: Vector2 = cp["pos"]
		for p: Dictionary in cells.get(Vector2i(floori(q.x / 40.0), floori(q.y / 40.0)), []):
			if p["id"] == c["place"] or p["id"] == c["home"] or p["id"] == c["work"]:
				continue
			var L: Dictionary = p["lot"]
			var ry := float(L["ry"])
			var d := q - Vector2(float(L["x"]), float(L["z"]))
			var u := d.x * cos(ry) - d.y * sin(ry)
			var v := d.x * sin(ry) + d.y * cos(ry)
			if absf(u) < float(L["w"]) * 0.5 - 0.6 and absf(v) < float(L["d"]) * 0.5 - 0.6:
				inside += 1
				break
	return [walking, inside]


func _day() -> void:
	var sim: Node = M.get("sim")
	sim.set("budget_ms", INF)
	sim.call("reset_ledger")
	var t: float = float(sim.get("clock_min"))
	var t0 := Time.get_ticks_msec()
	var acts := {}
	var w := 0
	var ins := 0
	for k in range(24 * 6):
		t += 10.0
		M.call("tick", 0.05, floorf(t / 1440.0), fposmod(t / 60.0, 24.0), near)
		if k % 12 == 0:
			for c: Dictionary in sim.get("citizens"):
				acts[c["act"]] = int(acts.get(c["act"], 0)) + 1
			var h := _in_houses(sim)
			w += int(h[0])
			ins += int(h[1])
	ok("a day passes in the city", absf(float(sim.get("clock_min")) - t) < 0.01, "%d ms" % (Time.get_ticks_msec() - t0))
	ok("its people sleep, eat, work and shop", ["SLEEP", "EAT", "WORK", "BUY", "SOCIALIZE"].all(func(a: String) -> bool: return int(acts.get(a, 0)) > 0), str(acts))
	ok("those on their way pass through few houses", ins < w / 20, "%d of %d walkers looked at were in a house not theirs" % [ins, w])
	var mt: Dictionary = sim.get("metrics")
	ok("the barges and trains came", int(mt["caravan_arrivals"]) >= (sim.get("supply") as Dictionary).size() / 2, "%d, %.0f kg of food" % [mt["caravan_arrivals"], mt.get("food_in", 0.0)])
	ok("no way is missing", int(mt["route_failures"]) == 0)
	_books("over the day")
	var p: Dictionary = sim.get("places")[sim.get("depots")[0]]
	p["stock"]["grain"] = float(p["stock"].get("grain", 0.0)) - 1.0
	ok("  negative: a kilo lost shows", not bool((sim.call("get_ledger_report") as Dictionary)["ok"]))
	p["stock"]["grain"] = float(p["stock"]["grain"]) + 1.0


func _books(when: String) -> void:
	var L: Dictionary = M.get("sim").call("get_ledger_report")
	ok("the city's books close %s" % when, bool(L["ok"]) and (M.get("sim").call("money_mirror_off") as Array).is_empty(), "%.5f" % float(L["max_err"]))


## out of range until the city's last part is gone: [the longest frame in ms, the frames]
func _drop() -> Array:
	var worst := 0.0
	var n := 0
	while n < 20000:
		var u := Time.get_ticks_usec()
		M.call("update", near + Vector3(50000, 0, 0))
		await process_frame
		worst = maxf(worst, (Time.get_ticks_usec() - u) / 1000.0)
		n += 1
		if n > 2 and not is_instance_valid(M.get("_going")):
			break
	return [worst, n]


## the shapes queued on the city's wall bodies, those of them on the physics server (less the bridges' and gates', which are
## CollisionShape3D nodes on the same body), the most on one body
func _solid() -> Array:
	var queued := 0
	var there := 0
	var most := 0
	for b: Node in (M.get("node") as Node).find_children("*", "StaticBody3D", true, false):
		if b.has_method("queue_shape"):
			var k := PhysicsServer3D.body_get_shape_count((b as StaticBody3D).get_rid())
			queued += int(b.get("shape_count"))
			there += k - b.find_children("*", "CollisionShape3D", false, false).size()
			most = maxi(most, k)
	return [queued, there, most]


func _away() -> void:
	var sim: Node = M.get("sim")
	sim.set("budget_ms", 4.0)
	var meals := int(sim.get("metrics")["meals"])
	var t: float = float(sim.get("clock_min"))
	var t0 := Time.get_ticks_msec()
	var city: Node = M.get("node")
	var solid := _solid()
	ok("the city's walls are solid, a cell to a body", int(solid[0]) > 50000 and solid[0] == solid[1] and int(solid[2]) < 5000,
		"%d shapes queued, %d on the server, %d the most on one body" % solid)
	var g: Array = await _drop()
	print("  the city dropped in %d ms" % (Time.get_ticks_msec() - t0))
	ok("dropping the city holds no frame long", float(g[0]) < 100.0 and not is_instance_valid(city) and not is_instance_valid(M.get("_going")),
		"%.0f ms the longest of %d; %s" % [g[0], g[1], str((M.get("stats") as Dictionary)["let_go"])])
	ok("out of range the city goes and its people sleep", M.get("node") == null and not (M.get("people") as Node3D).visible)
	t += 2000.0
	M.call("tick", 0.02, floorf(t / 1440.0), fposmod(t / 60.0, 24.0), near)
	ok("  and are not stepped", float(sim.get("clock_min")) < t - 1000.0)
	await _stream_until(func() -> bool: return M.get("node") != null, near)
	ok("back in range they are the same people", M.get("sim") == sim and (M.get("people") as Node3D).visible)
	var frames := 0
	var worst := 0.0
	while frames < 4000:
		t += PLAY_MIN_S / 60.0
		var u := Time.get_ticks_usec()
		M.call("tick", 1.0 / 60.0, floorf(t / 1440.0), fposmod(t / 60.0, 24.0), near)
		var ms := (Time.get_ticks_usec() - u) / 1000.0
		if ms > 40.0:
			print("  frame %d: %.0f ms, chores %s" % [frames, ms, sim.get("metrics").get("chore_ms")])
		worst = maxf(worst, ms)
		frames += 1
		if frames > 5 and int(sim.get("metrics").get("due_waiting", 0)) == 0:
			break
	ok("they are moved on to the clock, a frame's share at a time", absf(float(sim.get("clock_min")) - t) < 0.01 and frames < 4000 and worst < 80.0,
		"%d frames, %.0f ms the longest; %d meals since" % [frames, worst, int(sim.get("metrics")["meals"]) - meals])
	_books("after the sleep")
