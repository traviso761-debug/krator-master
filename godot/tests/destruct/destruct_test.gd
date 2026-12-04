extends SceneTree
## Real kit buildings that burn and come down in whole or in part (krator/destruct/: KDestructCut, KDestructible,
## KDestructWorld; PLAN.md), headless:
##   <godot> --headless --path godot --script res://tests/destruct/destruct_test.gd
## Needs the kit packs in godot/data/kits (islanders, highlands-rustic, yuni, tents).
var fails := 0
var passes := 0
var city: KratorMultikitCity = null

const SHELTER := "islanders:ie-shelter-long#0"     # timber frame, thatch roof
const STONE := "highlands-rustic:hl_rus_wynd_house_a#0"   # stone, two storeys
const MUD := "yuni:poor_mud_house#0"               # earth walls
const TENT := "tents:tn-ridge-s#0"                 # canvas on poles


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	city = KratorMultikitCity.new()
	city.load_textures = false
	for pid: String in [SHELTER, STONE, MUD, TENT]:
		city.only_protos[pid] = true
	for kit: String in ["islanders", "highlands-rustic", "yuni", "tents"]:
		var t0 := Time.get_ticks_msec()
		var got := city.ensure_kit(kit)
		print("kit %s: %s in %d ms" % [kit, str(got), Time.get_ticks_msec() - t0])
	for pid: String in [SHELTER, STONE, MUD, TENT]:
		if not city.protos.has(pid):
			ok("the pack holds " + pid, false, "missing: link godot/data/kits")
			_end()
			return
	cuts()
	support()
	fire()
	blasts()
	rams()
	records()
	_end()


func _make(world: KDestructWorld, pid: String, at: Vector3, bid: String, hz: KHazardSet = null, ry: float = 0.0) -> KDestructible:
	var b := KDestructible.new()
	world.add_child(b)
	b.take(pid, city.protos[pid], {"id": bid, "xf": Transform3D(Basis(Vector3.UP, ry), at)}, hz)
	world.buildings.append(b)
	return b


func _world() -> KDestructWorld:
	var w := KDestructWorld.new()
	root.add_child(w)
	var hz := KHazardSet.new()
	w.add_child(hz)
	w.hazards = hz
	return w


func _run(w: KDestructWorld, secs: float, dt: float = 0.1) -> void:
	var t := 0.0
	while t < secs:
		w.step(dt)
		t += dt


func cuts() -> void:
	for pid: String in [SHELTER, STONE, MUD, TENT]:
		var P: Dictionary = city.protos[pid]
		var src := 0
		for s: Dictionary in P["surfaces"]:
			src += int(s["tris"])
		var t0 := Time.get_ticks_usec()
		var c := KDestructCut.cut(pid, P)
		var ms := (Time.get_ticks_usec() - t0) / 1000.0
		var sum := 0
		var phases := {}
		var unreached := 0
		for ch: Dictionary in c["chunks"]:
			sum += int(ch["tris"])
			phases[ch["phase"]] = int(phases.get(ch["phase"], 0)) + 1
			if int(ch["cost0"]) < 0 and String(ch["phase"]) != "foot":
				unreached += 1
		ok("%s cuts into chunks, every triangle in one (%d source, %d after the splits)" % [pid, src, sum], sum == int(c["tris"]) and sum >= src and c["chunks"].size() > 3,
			"%d chunks %s, %d not reached from the ground, %.0f ms" % [c["chunks"].size(), str(phases), unreached, ms])
		var cls := {}
		for ch2: Dictionary in c["chunks"]:
			cls[ch2["cls"]] = int(cls.get(ch2["cls"], 0)) + 1
		print("      classes %s" % str(cls))
	# a cut is shared: the second take of the same prototype is the cached one
	ok("a prototype is cut once", KDestructCut.cut(SHELTER, city.protos[SHELTER]) == KDestructCut.cut(SHELTER, city.protos[SHELTER]))


func support() -> void:
	var w := _world()
	var b := _make(w, SHELTER, Vector3.ZERO, "shelter", w.hazards)
	var n0 := b.standing_count()
	b._settle()
	ok("a whole building stands by itself", b.standing_count() == n0 and not b.down, "%d chunks" % n0)
	# negative: one wall chunk out, the roof mostly stays
	var walls_g: Array = []
	for i in b.chunks.size():
		if String(b.chunks[i]["phase"]) == "wall" and (b.chunks[i]["aabb"] as AABB).position.y <= b.lo_y + 0.5:
			walls_g.append(i)
	var roof0 := b.standing_count("roof")
	b._break(walls_g[0], "test", Vector3.ZERO)
	b._settle()
	ok("one ground wall chunk out: the roof holds", b.standing_count("roof") >= roof0 - 2, "roof %d of %d" % [b.standing_count("roof"), roof0])
	# every wall chunk on the ground out: what they held comes down
	for i: int in walls_g:
		b._break(i, "test", Vector3.ZERO)
	b._settle()
	ok("all its ground walls out: the roof comes down with them, and the building is down", b.standing_count("roof") == 0 and b.down,
		"roof %d standing; by support: %d" % [b.standing_count("roof"), b.history.filter(func(h): return h["cause"] == "support").size()])
	_run(w, 6.0)
	var landed := b.st.filter(func(s): return String(s["state"]) == "rubble").size()
	ok("what fell lies on the ground as rubble, a rubble record over it", b.is_settled() and landed > 0 and w.hazards.by_id.has("shelter:rubble"), "%d pieces landed" % landed)
	var low_ok := true
	for k in b.st.size():
		if String(b.st[k]["state"]) == "rubble":
			var mi := b.st[k]["node"] as MeshInstance3D
			var gab := mi.global_transform * mi.get_aabb() if mi.is_inside_tree() else mi.get_aabb()
			if gab.position.y < b.lo_y - 0.6:
				low_ok = false
	ok("no fallen chunk sinks into the ground", low_ok)
	w.queue_free()


func fire() -> void:
	var w := _world()
	var sh := _make(w, SHELTER, Vector3.ZERO, "shelter")
	var st := _make(w, STONE, Vector3(16.0, 0.0, 0.0), "stone")      # its wall about 6 m from the shelter's
	var far := _make(w, SHELTER, Vector3(0.0, 0.0, 60.0), "far")
	var near := _make(w, TENT, Vector3(-14.0, 0.0, 0.0), "tent")       # about 6 m off the other end
	# a torch to a roof chunk
	var roof_i := -1
	for i in sh.chunks.size():
		if String(sh.chunks[i]["phase"]) == "roof" and String(sh.chunks[i]["burn_cls"]) == "thatch":
			roof_i = i
			break
	ok("the shelter's roof is thatch (from the pack's lib)", roof_i >= 0)
	var xf := sh.transform
	sh.ignite(xf * (sh.chunks[roof_i]["aabb"] as AABB).get_center(), 0.5)
	var first_roof := -1.0
	var first_wall := -1.0
	var tent_caught := -1.0
	var t := 0.0
	while t < 240.0:
		w.step(0.25)
		t += 0.25
		for h: Dictionary in sh.history:
			if String(h["cause"]) == "fire":
				var bc := String(sh.chunks[sh.index_of(h["id"])]["burn_cls"])
				if bc == "thatch" and first_roof < 0.0:
					first_roof = t
				if bc == "wood" and first_wall < 0.0:
					first_wall = t
		if tent_caught < 0.0 and near.burning_count() > 0:
			tent_caught = t
	ok("the thatch burns through before the timber does", first_roof > 0.0 and (first_wall < 0.0 or first_roof < first_wall), "thatch %.0f s, timber %.0f s" % [first_roof, first_wall])
	ok("the shelter burns down", sh.down or sh.standing_count("roof") == 0, "%d standing" % sh.standing_count())
	ok("the canvas tent 6 m off catches from its heat", tent_caught > 0.0, "at %.0f s" % tent_caught)
	var st_broke := st.history.size()
	var st_char := 0.0
	for s: Dictionary in st.st:
		st_char = maxf(st_char, float(s["char"]))
	ok("the stone house beside it chars and stands", st_broke == 0 and st_char > 0.0, "%d broke %s, char %.2f" % [st_broke, str(st.history.map(func(h): return st.chunks[st.index_of(h["id"])]["cls"] + "/" + h["cause"])), st_char])
	ok("the shelter 60 m off is untouched (negative)", far.history.is_empty() and far.burning_count() == 0)
	w.queue_free()


func blasts() -> void:
	var w := _world()
	var mud := _make(w, MUD, Vector3.ZERO, "mud", w.hazards)
	var stone := _make(w, STONE, Vector3(40.0, 0.0, 0.0), "stone", w.hazards)
	var sh := _make(w, SHELTER, Vector3(80.0, 0.0, 0.0), "shelter")
	# a frag (kparty_combat's 70, out to 2.5 x a 3 m blast) 2 m off each one's wall
	var out_mud := Vector3(0.0, 1.0, _front_z(mud) - 2.0)
	var out_stone := Vector3(40.0, 1.0, _front_z(stone) - 2.0)
	var out_sh := Vector3(80.0, 1.0, _front_z(sh) - 2.0)
	var b_sh := sh.blast(out_sh, 7.5, 70.0)
	var b_stone := stone.blast(out_stone, 7.5, 70.0)
	var b_mud := mud.blast(out_mud, 7.5, 70.0)
	ok("a frag 2 m off a timber wall breaks it", b_sh.size() > 0, "%d chunks" % b_sh.size())
	ok("the same frag 2 m off a stone wall breaks nothing (negative)", b_stone.is_empty())
	print("      mud: %d chunks" % b_mud.size())
	# a heavy charge (an Ancient weapon's 400 kPa) takes the stone wall out and the floor above it falls
	var heavy := stone.blast(Vector3(40.0, 0.5, _front_z(stone) - 1.0), 3.5, 400.0)
	var by_support := stone.history.filter(func(h): return h["cause"] == "support").size()
	ok("a heavy low charge holes the stone house's ground floor and the wall it held comes down", heavy.size() > 0 and by_support > 0, "%d by the blast, %d by support" % [heavy.size(), by_support])
	_run(w, 5.0)
	ok("the blast's debris is a rubble record", w.hazards.by_id.has("stone:rubble"))
	w.queue_free()


## the front wall's face (local z of the nearest wall chunk on the ground floor, the -z side)
func _front_z(b: KDestructible) -> float:
	var z := INF
	for ch: Dictionary in b.chunks:
		if String(ch["phase"]) == "wall" and float(ch["area"]) > 0.5 and (ch["aabb"] as AABB).position.y < b.lo_y + 1.0:
			z = minf(z, (ch["aabb"] as AABB).position.z)
	return z


func _nav_len(w: KDestructWorld, b: KDestructible, from: Vector3, to: Vector3) -> float:
	var nav := KNav.new()
	nav.bake(w.hazards, [b], func(_x: float, _z: float) -> float: return 0.0, Rect2(from.x - 30.0, from.z - 30.0, 60.0, 60.0), {})
	var p := nav.path(from, to)
	if p.is_empty():
		return INF
	var L := 0.0
	var prev := from
	for q: Vector3 in p:
		L += prev.distance_to(q)
		prev = q
	return L


func rams() -> void:
	var w := _world()
	var sh := _make(w, SHELTER, Vector3.ZERO, "shelter")
	var inside := Vector3(0.0, 0.0, 0.0)
	var outside := Vector3(0.0, 0.0, -sh.d * 0.5 - 4.0)
	var L0 := _nav_len(w, sh, outside, inside)
	var walls0 := sh.walls.size()
	# a ten-tonne walker at a run (3.6 m/s), straight at the wall, a step at a time
	var at := outside
	var speed := 3.6
	var broke: Array = []
	var stopped := false
	for k in 60:
		var r := w.ram(at + Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), 10000.0, speed, 1.2, 3.0, 0.3)
		broke.append_array(r["broke"])
		speed = float(r["speed"])
		if bool(r["stopped"]) or speed <= 0.05:
			stopped = true
			break
		at += Vector3(0.0, 0.0, speed * 0.1)
		if at.z > 0.5:
			break
	ok("a ten-tonne walker at a run bursts through the timber wall and goes on", broke.size() > 0 and not stopped and speed > 0.5, "%d chunks, %.2f m/s after" % [broke.size(), speed])
	var L1 := _nav_len(w, sh, outside, inside)
	ok("the hole is a doorway: paths go through it", sh.walls.size() < walls0 and L1 < L0 - 1.0, "%.1f m by the door, %.1f m through the hole" % [L0, L1])
	# negative: the same walker at a walk into stone stops at the wall
	var st := _make(w, STONE, Vector3(40.0, 0.0, 0.0), "stone")
	var at2 := Vector3(40.0, 0.0, -st.d * 0.5 - 1.5)
	var sp2 := 2.2
	var stopped2 := false
	var broke2: Array = []
	for k in 40:
		var r2 := w.ram(at2, Vector3(0.0, 0.0, 1.0), 10000.0, sp2, 1.2, 3.0, 0.3)
		broke2.append_array(r2["broke"])
		sp2 = float(r2["speed"])
		if bool(r2["stopped"]):
			stopped2 = true
			break
		at2 += Vector3(0.0, 0.0, sp2 * 0.1)
	var stone_broke := broke2.filter(func(cid): return String(st.chunks[st.index_of(cid)]["cls"]) in ["stone", "plaster", "brick", "earth"])
	ok("the same walker at a walk into a stone wall stops there and breaks no masonry (negative)", stopped2 and stone_broke.is_empty(), "broke %s" % str(broke2.map(func(cid): return st.chunks[st.index_of(cid)]["cls"])))
	w.queue_free()


func records() -> void:
	var w := _world()
	var b := _make(w, SHELTER, Vector3.ZERO, "shelter")
	b.blast(Vector3(0.0, 1.0, -b.d * 0.5 - 1.0), 6.0, 60.0)
	_run(w, 4.0)
	var rec := b.state_record()
	var b2 := _make(w, SHELTER, Vector3(50.0, 0.0, 0.0), "shelter")
	b2.apply_state(JSON.parse_string(JSON.stringify(rec)))
	var rec2 := b2.state_record()
	ok("a building's damage by stable chunk ids goes into a record and back (through JSON)", (rec["broken"] as Array).size() > 0
		and (rec2["broken"] as Array).size() == (rec["broken"] as Array).size() and b2.walls.size() == b.walls.size(),
		"%d broken, walls %d / %d" % [(rec["broken"] as Array).size(), b.walls.size(), b2.walls.size()])
	w.queue_free()


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
