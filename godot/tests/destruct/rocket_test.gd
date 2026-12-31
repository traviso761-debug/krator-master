extends SceneTree
## Rockets that hole buildings (krator/destruct/kdestruct_rockets.gd, KDestructible.ray), headless:
##   <godot> --headless --path godot --script res://tests/destruct/rocket_test.gd
## A rocket strikes the face of the stone house's wall, on its triangles, and holes it there and nowhere else; one
## aimed past the house's side strikes the ground and breaks nothing of it; one into the hole flies on through it;
## the same warhead holes the mud house's earth wider than the stone. Needs the kit packs (highlands-rustic, yuni).
var fails := 0
var passes := 0
var city: KratorMultikitCity = null

const STONE := "highlands-rustic:hl_rus_wynd_house_a#0"
const MUD := "yuni:poor_mud_house#0"


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	city = KratorMultikitCity.new()
	city.load_textures = false
	for pid: String in [STONE, MUD]:
		city.only_protos[pid] = true
	city.ensure_kit("highlands-rustic")
	city.ensure_kit("yuni")
	for pid: String in [STONE, MUD]:
		if not city.protos.has(pid):
			ok("the pack holds " + pid, false, "missing: link godot/data/kits")
			_end()
			return
	KDestructParams.on = true
	var w := KDestructWorld.new()
	root.add_child(w)
	var stone := _make(w, STONE, Vector3.ZERO, "stone")
	var mud := _make(w, MUD, Vector3(60.0, 0.0, 0.0), "mud")
	var rk := KDestructRockets.new()
	root.add_child(rk)
	rk.dw = w
	var fz := _front_z(stone)
	# the ray: from 20 m out, square on to the wall, it meets the wall's face
	var mark := Vector3(0.0, 1.4, fz)
	var h := stone.ray(mark + Vector3(0.0, 0.0, -20.0), mark + Vector3(0.0, 0.0, 5.0))
	ok("a ray square on to the stone wall meets its face", bool(h["hit"]) and absf((h["at"] as Vector3).z - fz) < 0.35 and (h["normal"] as Vector3).z < -0.7,
		"at %s, the face at z %.2f, normal %s" % [str(h.get("at", "-")), fz, str(h.get("normal", "-"))])
	ok("the same ray past the house's side meets nothing (negative)", not bool(stone.ray(Vector3(stone.w + 3.0, 1.4, fz - 20.0), Vector3(stone.w + 3.0, 1.4, fz + 5.0))["hit"]))
	# a rocket at the wall from 24 m: a hole where it strikes, the rest of the wall standing
	var n0 := stone.standing_count()
	var from := Vector3(5.0, 1.2, fz - 24.0)
	rk.fire(from, mark)
	_fly(w, rk, 3.0)
	var s1: Dictionary = rk.strikes[0] if rk.strikes.size() > 0 else {}
	var broke1: Array = s1.get("broke", [])
	var at1: Vector3 = s1.get("at", Vector3.INF)
	ok("a rocket strikes the stone wall's face", s1.get("building", "") == "stone" and absf(at1.z - fz) < 0.5, "at %s" % str(at1))
	var far_ok := true
	for cid: String in broke1:
		var ab: AABB = stone.chunks[stone.index_of(cid)]["aabb"]
		if KDestructible._dist_to_box(at1, ab) > KDestructRockets.RADIUS:
			far_ok = false
	var by_blast := stone.history.filter(func(e): return e["cause"] == "blast").size()
	ok("it holes the wall where it strikes: pieces broken, each within its warhead's reach", broke1.size() >= 1 and far_ok and by_blast == broke1.size(), "%d pieces" % broke1.size())
	ok("a hole, not a fall: the house stands with most of its pieces", not stone.down and stone.standing_count() >= n0 - 12, "%d -> %d standing" % [n0, stone.standing_count()])
	# a rocket aimed past the house's side
	var n1 := stone.standing_count()
	rk.fire(Vector3(stone.w + 3.0, 1.2, fz - 24.0), Vector3(stone.w + 3.0, 0.0, fz + 4.0))
	_fly(w, rk, 3.0)
	var s2: Dictionary = rk.strikes[1] if rk.strikes.size() > 1 else {}
	ok("one aimed past the house strikes the ground and breaks nothing of it (negative)", s2.get("building", "x") == "" and stone.standing_count() == n1, "struck %s" % str(s2.get("at", "-")))
	# the same mark again: it flies into the hole and strikes deeper in
	rk.fire(from, mark)
	_fly(w, rk, 3.0)
	var s3: Dictionary = rk.strikes[2] if rk.strikes.size() > 2 else {}
	var at3: Vector3 = s3.get("at", Vector3.INF)
	var hole_open := not bool(stone.ray(from, mark + (mark - from).normalized() * 0.2)["hit"])
	# (on this line it goes in at the hole and out at the back door's opening, 0.8 to 1.8 m up: KDestructible.ray reads
	# the pieces' own triangles, so an opening is open)
	ok("a second rocket at the hole flies on through it, past the wall's face", hole_open and s3.get("building", "") in ["stone", ""] and at3 != Vector3.INF and at3.z > at1.z + 0.4,
		"first at z %.2f, then %.2f; the way in %s" % [at1.z, at3.z, "open" if hole_open else "shut"])
	# the warhead on the mud house's earth: a wider hole than in stone
	var mz := _front_z(mud)
	var nm := mud.standing_count()
	rk.fire(Vector3(65.0, 1.2, mz - 24.0), Vector3(60.0, 1.4, mz))
	_fly(w, rk, 3.0)
	var s4: Dictionary = rk.strikes[3] if rk.strikes.size() > 3 else {}
	var area := func(b: KDestructible, ids: Array) -> float:
		var s := 0.0
		for cid: String in ids:
			s += float(b.chunks[b.index_of(cid)]["area"])
		return s
	var a_stone := float(area.call(stone, broke1))
	var a_mud := float(area.call(mud, s4.get("broke", [])))
	ok("the same warhead holes earth wider than stone", s4.get("building", "") == "mud" and a_mud > a_stone, "earth %.1f m2 (%d pieces), stone %.1f m2 (%d)" % [a_mud, (s4.get("broke", []) as Array).size(), a_stone, broke1.size()])
	ok("the mud house stands too", not mud.down and mud.standing_count() > nm / 2, "%d -> %d" % [nm, mud.standing_count()])
	ok("no rocket is left flying", rk.flying.is_empty() and rk.fired == 4 and rk.strikes.size() == 4)
	w.queue_free()
	rk.queue_free()
	fine_cut()
	heavy()
	_end()


## the heavy warhead (WARHEADS["heavy"]): one round at the stone house's wall brings the whole house down, where the hole
## warhead above left it standing; a house 40 m off is untouched (negative); an unknown warhead is refused (negative)
func heavy() -> void:
	var w := KDestructWorld.new()
	root.add_child(w)
	var stone := _make(w, STONE, Vector3.ZERO, "stone")
	var mud := _make(w, MUD, Vector3(40.0, 0.0, 0.0), "mud")
	var rk := KDestructRockets.new()
	root.add_child(rk)
	rk.dw = w
	var fz := _front_z(stone)
	var nm := mud.standing_count()
	var t0 := Time.get_ticks_msec()
	ok("an unknown warhead is refused (negative)", not rk.fire(Vector3(0.0, 1.2, fz - 24.0), Vector3(0.0, 1.4, fz), "nuke") and rk.fired == 0)
	ok("a heavy round is fired", rk.fire(Vector3(5.0, 1.2, fz - 24.0), Vector3(0.0, 1.4, fz), "heavy"))
	_fly(w, rk, 3.0)
	var s: Dictionary = rk.strikes[0] if rk.strikes.size() > 0 else {}
	var burst: Vector3 = s.get("burst", Vector3.INF)
	ok("it strikes the wall and bursts inside, past the face", s.get("building", "") == "stone" and burst.z > fz + 1.0, "burst at %s, the face at z %.2f" % [str(burst), fz])
	var up := 0
	for i in stone.chunks.size():
		if String(stone.chunks[i]["phase"]) != "foot" and String(stone.st[i]["state"]) == "standing":
			up += 1
	ok("one heavy round brings the whole stone house down (all but its footing)", stone.down and up == 0,
		"%d above the footing standing, down %s, %d broken by the blast, %d ms with its flight" % [up, str(stone.down), (s.get("broke", []) as Array).size(), Time.get_ticks_msec() - t0])
	ok("a house 40 m off is untouched (negative)", not mud.down and mud.standing_count() == nm, "%d -> %d" % [nm, mud.standing_count()])
	w.queue_free()
	rk.queue_free()


## the finer cut (KDestructCut.cut's `fine`) and the span in metres (KDestructParams.SPAN_M): at the default cut every
## material spans exactly its slack, so nothing cut the default way stands or falls differently; cut fine, a rocket's
## hole in the stone house is a cell or two and the stone over it spans it; with no span the wall over it falls (negative)
func fine_cut() -> void:
	var same := true
	for cls: String in KDestructParams.MATS:
		if KDestructParams.span_hops(cls, KDestructCut.CELL) != int(KDestructParams.MATS[cls]["slack"]):
			same = false
	ok("at the default cut every material spans its slack, as before", same)
	ok("cut fine (1.25 m), stone spans one hop", KDestructParams.span_hops("stone", 1.25) == 1 and KDestructParams.span_hops("cloth", 1.25) == 0)
	var c0 := KDestructCut.cut(STONE, city.protos[STONE])
	var c1 := KDestructCut.cut(STONE, city.protos[STONE], true, FINE)
	ok("the fine cut is cached apart and the default one is unchanged", (c0["chunks"] as Array).size() == DEFAULT_CHUNKS and (c1["chunks"] as Array).size() > 200 and Vector2(c0.get("org", Vector2.ONE)) == Vector2.ZERO and float(c0["cell"]) == KDestructCut.CELL,
		"%d and %d pieces" % [(c0["chunks"] as Array).size(), (c1["chunks"] as Array).size()])
	# (its triangles too: a finer cut's longest edge must not reach the default cut, which splits to 1.6 m)
	ok("the default cut's triangles are as they were", int(c0["tris"]) == DEFAULT_TRIS, "%d triangles, %d before" % [int(c0["tris"]), DEFAULT_TRIS])
	var r_span := _fine_hole()
	var keep: Dictionary = KDestructParams.SPAN_M.duplicate()
	KDestructParams.SPAN_M["stone"] = 0.0
	var r_none := _fine_hole()
	KDestructParams.SPAN_M = keep
	ok("cut fine, a rocket holes the stone wall a cell or two wide", int(r_span["blast"]) >= 1 and int(r_span["blast"]) <= 4, "%d pieces" % int(r_span["blast"]))
	ok("the stone over the hole spans it: the wall above stands", int(r_span["above_fell"]) == 0 and int(r_span["above"]) > 0, "%d of %d above fell" % [int(r_span["above_fell"]), int(r_span["above"])])
	ok("with no span the wall over the hole falls (negative)", int(r_none["above_fell"]) > 0, "%d of %d above fell" % [int(r_none["above_fell"]), int(r_none["above"])])


const FINE := {"cell": 1.25, "band": 1.5}
const DEFAULT_TRIS := 28462  # the stone house's default cut (MAX_EDGE 1.6, cut along the cells' sides), read 2026-12-30 after 5f83bca2f
const DEFAULT_CHUNKS := 79


## a fine-cut stone house, a rocket at a ground-floor cell's middle: {blast, above (wall pieces over the hole), above_fell}
func _fine_hole() -> Dictionary:
	var w := KDestructWorld.new()
	root.add_child(w)
	var b := KDestructible.new()
	w.add_child(b)
	b.take(STONE, city.protos[STONE], {"id": "fine", "xf": Transform3D(), "cut": FINE})
	w.buildings.append(b)
	var rk := KDestructRockets.new()
	root.add_child(rk)
	rk.dw = w
	var org: Vector2 = b.cut["org"]
	var fz := _front_z(b)
	var mx: float = org.x +(floor((-0.2 - org.x) / 1.25) + 0.5) * 1.25
	rk.fire(Vector3(mx + 4.0, 1.2, fz - 24.0), Vector3(mx, 2.25, fz + 0.5))
	_fly(w, rk, 2.0)
	var blasted := b.history.filter(func(e): return e["cause"] == "blast").map(func(e): return b.index_of(e["id"]))
	var x0 := INF
	var x1 := -INF
	var top := -INF
	for i: int in blasted:
		var ab: AABB = b.chunks[i]["aabb"]
		x0 = minf(x0, ab.position.x)
		x1 = maxf(x1, ab.end.x)
		top = maxf(top, ab.end.y)
	# the front wall's pieces over the hole: within its width (by their middles), wholly above it, on the front
	var above := 0
	var fell := 0
	for i in b.chunks.size():
		var ab: AABB = b.chunks[i]["aabb"]
		var c := ab.get_center()
		if String(b.chunks[i]["phase"]) == "wall" and c.x > x0 and c.x < x1 and ab.position.y >= top - 0.3 and ab.position.y < top + 3.0 and ab.position.z < fz + 0.6:
			above += 1
			if String(b.st[i]["state"]) != "standing":
				fell += 1
	w.queue_free()
	rk.queue_free()
	return {"blast": blasted.size(), "above": above, "above_fell": fell}


func _fly(w: KDestructWorld, rk: KDestructRockets, secs: float) -> void:
	var t := 0.0
	while t < secs:
		rk.step(0.02)
		w.step(0.02)
		t += 0.02


func _make(world: KDestructWorld, pid: String, at: Vector3, bid: String) -> KDestructible:
	var b := KDestructible.new()
	world.add_child(b)
	b.take(pid, city.protos[pid], {"id": bid, "xf": Transform3D(Basis(), at)})
	world.buildings.append(b)
	return b


func _front_z(b: KDestructible) -> float:
	var z := INF
	for ch: Dictionary in b.chunks:
		if String(ch["phase"]) == "wall" and float(ch["area"]) > 0.5 and (ch["aabb"] as AABB).position.y < b.lo_y + 1.0:
			z = minf(z, (ch["aabb"] as AABB).position.z)
	return z


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
