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
	switch()
	KDestructParams.on = true
	cuts()
	caps()
	support()
	fire()
	clock()
	blasts()
	rams()
	records()
	doors()
	debris()
	posts()
	door_step()
	nav_debris()
	hazard_heat()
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


## the broken edges are capped at cut time: every edge where the cut tore a chunk's shell has a break face along it in the
## chunk's own mesh, checked against the uncut geometry (the open cut's torn edges: each one's middle must lie on an edge
## of another face of the capped chunk); the open cut fails the same check (negative)
func caps() -> void:
	for pid: String in [MUD, SHELTER]:
		var t0 := Time.get_ticks_msec()
		var capped := KDestructCut.cut(pid, city.protos[pid])
		var ms_cap := Time.get_ticks_msec() - t0
		var open := KDestructCut.cut(pid, city.protos[pid], false)
		var all := {}
		var tris_open: Array = []
		for ch: Dictionary in open["chunks"]:
			var tv := _tris_of(ch["mesh"])
			tris_open.append(tv)
			for k in range(0, tv.size(), 3):
				for e in 3:
					var ek := KDestructCut.edge_key(tv[k + e], tv[k + (e + 1) % 3])
					all[ek] = int(all.get(ek, 0)) + 1
		var torn_n := 0
		var open_left := 0
		var cap_left := 0
		var by_rec := true
		for ci in (open["chunks"] as Array).size():
			var tv: Array = tris_open[ci]
			var torn := KDestructCut.torn_edges(tv, all)
			var cap_tv := _tris_of(capped["chunks"][ci]["mesh"])
			for te: Array in torn:
				var a: Vector3 = tv[int(te[0]) + int(te[1])]
				var b: Vector3 = tv[int(te[0]) + (int(te[1]) + 1) % 3]
				# (slivers under a centimetre, where layers a hair apart were cut, are past this check's 2 mm reach)
				if a.distance_to(b) < 0.01:
					continue
				torn_n += 1
				var sd := KDestructCut._side(a, b, tv[int(te[0]) + (int(te[1]) + 2) % 3])
				if not _covered(a, b, sd, cap_tv):
					cap_left += 1
				if not _covered(a, b, sd, tv):
					open_left += 1
			var rec: Dictionary = capped["chunks"][ci]
			if int(rec["capped"]) != int(rec["torn"]):
				by_rec = false
		ok("%s: every chunk is closed where the cut tore it (%d torn edges capped, %.0f ms)" % [pid, torn_n, ms_cap], torn_n > 0 and cap_left == 0 and by_rec, "%d left open" % cap_left)
		# (a few torn edges run along a neighbour face of the same chunk, split there: those read as met without a cap; the
		# thatch's layers a hair apart, cut along the cells' sides, make more of those: 6 in 100 of the shelter's)
		ok("%s: the same chunks cut without caps are open there (negative)" % pid, open_left >= torn_n * 0.9, "%d of %d open" % [open_left, torn_n])
	ok("caps are cached with the cut", KDestructCut.cut(MUD, city.protos[MUD]) == KDestructCut.cut(MUD, city.protos[MUD]))


static func _tris_of(mesh: ArrayMesh) -> Array:
	var out: Array = []
	for s in mesh.get_surface_count():
		var arr := mesh.surface_get_arrays(s)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for i in I:
			out.append(V[i])
	return out


## another face's edge runs along a..b at its middle, that face lying off it another way than the torn face (side): a
## break face's. (A layer drawn over the torn face, a render on its backing, lies exactly the same way and does not count;
## a battered wall's break face in the cut along its thickness lies only a few degrees off it, and does)
static func _covered(a: Vector3, b: Vector3, side: Vector3, tv: Array) -> bool:
	var m := (a + b) * 0.5
	for k in range(0, tv.size(), 3):
		for e in 3:
			var u: Vector3 = tv[k + e]
			var v: Vector3 = tv[k + (e + 1) % 3]
			var uv := v - u
			var L2 := uv.length_squared()
			if L2 < 1e-10:
				continue
			var t := clampf((m - u).dot(uv) / L2, 0.0, 1.0)
			if (u + uv * t).distance_to(m) < 0.002 and KDestructCut._side(u, v, tv[k + (e + 2) % 3]).dot(side) < 0.999:
				return true
	return false


## the switch is off by default (a host's opt-in): off, a blast breaks nothing and a torch lights nothing
func switch() -> void:
	ok("destruction is off until a host turns it on", not KDestructParams.on)
	var w := _world()
	var sh := _make(w, SHELTER, Vector3.ZERO, "shelter", w.hazards)
	var broke := sh.blast(Vector3(0.0, 1.0, _front_z(sh) - 1.0), 7.5, 400.0)
	sh.ignite(sh.transform * (sh.chunks[0]["aabb"] as AABB).get_center(), 5.0)
	_run(w, 5.0)
	ok("off, a heavy charge breaks nothing and a torch lights nothing (negative)", broke.is_empty() and sh.burning_count() == 0 and sh.history.is_empty())
	w.queue_free()


## the fire on the game clock: at a 5x clock step thatch catches in a fifth of the real time it takes at 1x
func clock() -> void:
	var at := {}
	for rate: float in [1.0, 5.0]:
		KDestructParams.clock_rate = rate
		var w := _world()
		var sh := _make(w, SHELTER, Vector3.ZERO, "shelter")
		var roof_i := -1
		for i in sh.chunks.size():
			if String(sh.chunks[i]["burn_cls"]) == "thatch":
				roof_i = i
				break
		sh.ignite(sh.transform * (sh.chunks[roof_i]["aabb"] as AABB).get_center(), 0.5)
		var t := 0.0
		var first := -1.0
		while t < 60.0 and first < 0.0:
			w.step(0.05)
			t += 0.05
			if sh.history.any(func(h): return String(h["cause"]) == "fire"):
				first = t
		at[rate] = first
		w.queue_free()
	KDestructParams.clock_rate = 1.0
	ok("at a 5x clock the thatch burns through five times as fast in real seconds", float(at[1.0]) > 0.0 and float(at[5.0]) > 0.0
		and absf(float(at[1.0]) / float(at[5.0]) - 5.0) < 0.6, "1x %.2f s, 5x %.2f s" % [float(at[1.0]), float(at[5.0])])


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
	# what a render hides: the wynd house's walls are masonry though its floors and stairs hold more wood (by area)
	var hs := KDestructCut.cut(STONE, city.protos[STONE])
	var skins := (hs["chunks"] as Array).filter(func(c: Dictionary) -> bool: return c.has("skin"))
	ok("the stone house's rendered walls stand on stone, not on its floors' wood", skins.size() > 0 and skins.all(func(c: Dictionary) -> bool: return c["cls"] == "stone"),
		"%d rendered chunks: %s" % [skins.size(), str(skins.map(func(c: Dictionary) -> String: return c["cls"]))])
	# negatives: masonry that is less than the wood beside the render, or only a trace of it, leaves the wall wood
	var fake := func() -> Array:
		return [{"phase": "wall", "cls": "plaster", "area": 10.0, "mix": {"plaster": 10.0, "wood": 30.0, "stone": 12.0}}]
	ok("a timber wall under render stays wood (negative)",
		KDestructCut._backing(fake.call(), func() -> Dictionary: return {"~skin": 40.0, "wood": 10.0, "stone": 8.0}) == "wood"
		and KDestructCut._backing(fake.call(), func() -> Dictionary: return {"~skin": 400.0, "wood": 1.0, "stone": 8.0}) == "wood"
		and KDestructCut._backing(fake.call(), func() -> Dictionary: return {"~skin": 40.0, "wood": 5.0, "stone": 8.0}) == "stone")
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
	# the wall that holds shields the wood inside; with that wall gone the same frag reaches it (negative)
	var bare := _make(w, STONE, Vector3(120.0, 0.0, 0.0), "bare")
	var fz := _front_z(bare)
	ok("a frag with a mine's reach (15 m) breaks nothing behind a stone front that holds", bare.blast(Vector3(120.0, 1.0, fz - 2.0), 15.0, 70.0).is_empty())
	for i in bare.chunks.size():
		if String(bare.chunks[i]["cls"]) == "stone" and (bare.chunks[i]["aabb"] as AABB).position.z < fz + 1.5:
			bare.st[i]["state"] = "gone"
	var b_bare := bare.blast(Vector3(120.0, 1.0, fz - 2.0), 15.0, 70.0)
	ok("  with the stone front gone the same frag breaks the wood behind it (negative)", b_bare.any(func(id: String) -> bool: return String(bare.chunks[bare.index_of(id)]["cls"]) == "wood"), "%d chunks" % b_bare.size())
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


## a kit door falls with the wall chunk it is in: out of the rig (no opening, no collision), hung from the chunk as it
## falls; a door in a wall that stands stays in the rig
func doors() -> void:
	var w := _world()
	var b := _make(w, STONE, Vector3.ZERO, "stone", w.hazards)
	var rig := KratorKitDoors.create_rig(w, "Doors")
	var meta: Dictionary = b.cut["meta"]
	var ents := KratorKitDoors.add_building_doors(rig, {"id": "stone", "transform": b.transform, "lighting": meta.get("lighting", {}), "kit_id": "highlands-rustic"}, true)
	var tied := b.attach_doors(rig, ents)
	ok("the stone house's doors are tied to the wall chunks they stand in", ents.size() > 0 and tied == ents.size(), "%d doors, %d tied" % [ents.size(), tied])
	if ents.is_empty():
		w.queue_free()
		return
	var fell: Array = []
	b.door_fell.connect(func(did: String, _cid: String): fell.append(did))
	var ent: Dictionary = ents[0]
	var p0: Array = (ent["rec"] as Dictionary)["p0"]
	var at := Vector3(float(p0[0]), float(p0[1]), float(p0[2]))
	var dn := ent["node"] as Node3D
	var y0 := KDestructible._chain(dn) * KDoor.p0_of(ent["rec"])
	# a heavy charge at the door: its wall chunk goes, and the door with it
	b.blast(at + (at - b.position).normalized() * Vector3(1.0, 0.0, 1.0) * 0.8, 3.0, 400.0)
	ok("the door's wall chunk breaks and the door comes away with it", fell.has(String(ent["id"])) and not (rig["doors"] as Array).has(ent) and ent.get("body") == null,
		"fell %s; still in the rig: %s" % [str(fell), str((rig["doors"] as Array).has(ent))])
	ok("a fallen door no longer opens", not KratorKitDoors.toggle_entry(ent) or bool((ent["rec"] as Dictionary).get("locked", false)))
	_run(w, 4.0)
	var moved := (KDestructible._chain(dn) * KDoor.p0_of(ent["rec"])).distance_to(y0)
	ok("the door falls with its chunk (hung from its pivot)", dn.get_parent() != rig["root"] and moved > 0.3, "moved %.2f m" % moved)
	# negative: a second house's doors, nothing broken, all still in the rig
	var b2 := _make(w, STONE, Vector3(40.0, 0.0, 0.0), "stone2", w.hazards)
	var ents2 := KratorKitDoors.add_building_doors(rig, {"id": "stone2", "transform": b2.transform, "lighting": meta.get("lighting", {}), "kit_id": "highlands-rustic"}, true)
	b2.attach_doors(rig, ents2)
	_run(w, 1.0)
	ok("a standing house's doors stay in the rig and open (negative)", ents2.all(func(e): return (rig["doors"] as Array).has(e)) and KratorKitDoors.toggle_entry(ents2[0]))
	w.queue_free()


## fallen chunks are walked on: floor_at over one is its own face there (a step up at most), and with collision on each
## lies as a body (its hull)
func debris() -> void:
	var w := _world()
	var b := KDestructible.new()
	w.add_child(b)
	b.take(MUD, city.protos[MUD], {"id": "mud", "xf": Transform3D(Basis(), Vector3.ZERO), "collide": true}, w.hazards)
	w.buildings.append(b)
	ok("standing, nothing of it is underfoot (negative)", b.floor_at(0.0, -b.d * 0.5 - 2.0, 0.0) == -INF)
	b.collapse(Vector3(0.0, 0.0, b.d))
	_run(w, 6.0)
	var spot := low_spot(b)
	var fy := b.floor_at(spot.x, spot.z, b.support_at(spot.x, spot.z))
	ok("over a fallen chunk a walker stands on its top (or on another piece over it within a step)", spot != Vector3.INF and fy >= spot.y - 0.01 and fy <= spot.y + KRuin.STEP,
		"stands at %.2f m, its top %.2f m" % [fy, spot.y])
	ok("the debris covers where it lies, past the footprint too", spot != Vector3.INF and b.covers(spot.x, spot.z))
	var bodies := b.st.filter(func(s): return s.has("rest_body")).size()
	ok("with collision on, each piece lying is a body to stand on", bodies == b._grids.size() and bodies > 0, "%d of %d" % [bodies, b._grids.size()])
	var tall := tall_spot(b)
	ok("a walker does not step up onto debris taller than a step (negative)", tall != Vector3.INF and b.floor_at(tall.x, tall.z, b.support_at(tall.x, tall.z)) < tall.y - 0.01,
		"a top %.2f m over %.2f m" % [tall.y, b.support_at(tall.x, tall.z)])
	w.queue_free()


## a cell of a lying piece's heightfield between 0.15 m and a step over what is under it (local x, its top, z); INF for none
static func low_spot(b: KDestructible) -> Vector3:
	return _spot(b, 0.15, KRuin.STEP - 0.05)


## a cell more than a step over what is under it
static func tall_spot(b: KDestructible) -> Vector3:
	return _spot(b, KRuin.STEP + 0.1, 100.0)


static func _spot(b: KDestructible, lo: float, hi: float) -> Vector3:
	for i: int in b._grids:
		var g: Dictionary = b._grids[i]
		var H: PackedFloat32Array = g["h"]
		var cell := float(g["cell"])
		for j in int(g["nz"]):
			for k in int(g["nx"]):
				var hy := H[j * int(g["nx"]) + k]
				if hy == -INF:
					continue
				var x := (g["o"] as Vector2).x + (k + 0.5) * cell
				var z := (g["o"] as Vector2).y + (j + 0.5) * cell
				var over := hy - b.support_at(x, z)
				if over > lo and over < hi:
					return Vector3(x, hy, z)
	return Vector3.INF


## a chunk's real points relative to its box's middle (every vertex of its faces)
static func _verts(ch: Dictionary) -> PackedVector3Array:
	var c := (ch["aabb"] as AABB).get_center()
	var out := PackedVector3Array()
	for p: Vector3 in KDestructCut.tris(ch):
		out.append(p - c)
	return out


## how far a piece's weight is off what it stands on at pose (bs, p): 0 over its feet (its real points within 2 cm of the
## lowest over what is under each), else the distance out; and the least gap of its real points over what is under them
static func _weight_off(b: KDestructible, bs: Basis, p: Vector3, V: PackedVector3Array, com: Vector3, under_tv: PackedVector3Array = PackedVector3Array()) -> Vector2:
	var gmin := INF
	var G := PackedFloat32Array()
	G.resize(V.size())
	for k in V.size():
		var wv := bs * V[k]
		G[k] = p.y + wv.y - b.support_at(p.x + wv.x, p.z + wv.z)
		gmin = minf(gmin, G[k])
	var C := PackedVector2Array()
	for k in V.size():
		if G[k] < gmin + 0.02:
			var wv2 := bs * V[k]
			C.append(Vector2(wv2.x, wv2.z))
	# (and its underside where it meets what is under it in the middle of a face: a plinth's edge across a slab)
	if under_tv.size() > 0:
		var und := KDestructCut.grid(under_tv, Transform3D(bs, p), 0.1, true)
		var Hu: PackedFloat32Array = und["h"]
		var o: Vector2 = und["o"]
		var gu: Array = []
		for j in int(und["nz"]):
			for k2 in int(und["nx"]):
				var hy := Hu[j * int(und["nx"]) + k2]
				if hy == INF:
					continue
				var x := o.x + (k2 + 0.5) * 0.1
				var z := o.y + (j + 0.5) * 0.1
				gu.append([hy - b.support_at(x, z), Vector2(x - p.x, z - p.z)])
		for e: Array in gu:
			gmin = minf(gmin, float(e[0]))
		C.clear()
		for k3 in V.size():
			if G[k3] < gmin + 0.02:
				var wv3 := bs * V[k3]
				C.append(Vector2(wv3.x, wv3.z))
		for e2: Array in gu:
			if float(e2[0]) < gmin + 0.03:
				C.append(e2[1])
	var cm := bs * com
	var m2 := Vector2(cm.x, cm.z)
	var near := KDestructible.support_near(C, m2)
	return Vector2(0.0 if bool(near[0]) else m2.distance_to(near[1]), gmin)


## the old pose: a chunk's box laid on its broadest face (its smallest side turned up) where it stood, set down on what is
## under its real points
static func _box_pose(b: KDestructible, ab: AABB, V: PackedVector3Array) -> Array:
	var bs := Basis()
	if ab.size.x <= ab.size.y and ab.size.x <= ab.size.z:
		bs = Basis(Vector3(0.0, 0.0, 1.0), PI * 0.5)
	elif ab.size.z <= ab.size.y and ab.size.z <= ab.size.x:
		bs = Basis(Vector3(1.0, 0.0, 0.0), PI * 0.5)
	var c := ab.get_center()
	var p := Vector3(c.x, b.lo_y + 20.0, c.z)
	var gmin := INF
	for v: Vector3 in V:
		var wv := bs * v
		gmin = minf(gmin, p.y + wv.y - b.support_at(p.x + wv.x, p.z + wv.z))
	p.y -= gmin
	return [bs, p]


## a fallen piece rests on its real shape (its support points: a post's foot), not on its box laid flat. Negative: of the
## kit pieces, the box laid flat leaves some piece's weight off what it really stands on (a frame on its posts, a table on
## a box). From that same pose the solver tips it till its weight is over its feet; and a real fall leaves it there, no
## point of it in the ground
func posts() -> void:
	var w := _world()
	var best := {"off": 0.0}
	for pid: String in [SHELTER, MUD, STONE]:
		var bb := _make(w, pid, Vector3(0.0, 0.0, 0.0) if pid == SHELTER else Vector3(60.0 if pid == MUD else 120.0, 0.0, 0.0), pid.get_slice(":", 0), w.hazards)
		for i in bb.chunks.size():
			var ch: Dictionary = bb.chunks[i]
			if String(ch["phase"]) == "foot" or (ch["aabb"] as AABB).size.length() < 1.0:
				continue
			var V0 := _verts(ch)
			var pose := _box_pose(bb, ch["aabb"], V0)
			var rp := KDestructCut.rest_points(ch)
			var wo := _weight_off(bb, pose[0], pose[1], V0, rp["com"])
			if wo.x > float(best["off"]):
				best = {"off": wo.x, "b": bb, "i": i, "pose": pose}
	ok("laid flat as a box, a piece with posts has its weight off its real feet (negative)", float(best["off"]) > 0.05,
		"%s, %.2f m off" % [str((best["b"] as KDestructible).chunks[best["i"]]["key"]) if best.has("b") else "-", float(best["off"])])
	if not best.has("b"):
		w.queue_free()
		return
	var b: KDestructible = best["b"]
	var i: int = best["i"]
	var ch2: Dictionary = b.chunks[i]
	var rp2 := KDestructCut.rest_points(ch2)
	var V := _verts(ch2)
	var sp := b.rest_pose(i, best["pose"][0], best["pose"][1])
	var wo2 := _weight_off(b, sp[0], sp[1], V, rp2["com"], V)
	ok("from there it tips onto its real feet: its weight over them, nothing of it in the ground", wo2.x == 0.0 and wo2.y > -0.03 and wo2.y < 0.03,
		"%.2f m off, its lowest point %.3f m over the ground" % [wo2.x, wo2.y])
	# a real fall: pushed out of the building, it lands and settles on its own
	var out := (ch2["aabb"] as AABB).get_center()
	out.y = 0.0
	b._break(i, "test", out.normalized() * 3.0 if out.length() > 0.1 else Vector3(0.0, 0.0, -3.0))
	var guard := 0
	while not b.is_settled() and guard < 200:
		w.step(0.05)
		guard += 1
	_run(w, 1.0, 0.05)
	var pv := (b.st[i]["node"] as Node3D).get_parent() as Node3D
	# (against what it landed on: the heap its own rubble made after it lies over its feet, as it should)
	b.heap_on = false
	var wo3 := _weight_off(b, pv.basis, pv.position, V, rp2["com"], V)
	b.heap_on = true
	ok("fallen for real it lies on its feet: its weight over them, nothing of it in the ground", b._grids.has(i) and wo3.x == 0.0 and wo3.y > -0.05,
		"%.2f m off, its lowest point %.3f m over the ground" % [wo3.x, wo3.y])
	w.queue_free()


## a fallen door lies on the steps and threshold, never through them: every point of its leaf on or over the standing
## footing under it. Negative: laid flat on the ground where it lies, as before, the steps cut into it
func door_step() -> void:
	var w := _world()
	var b := _make(w, STONE, Vector3.ZERO, "stone", w.hazards)
	var rig := KratorKitDoors.create_rig(w, "Doors")
	var meta: Dictionary = b.cut["meta"]
	var ents := KratorKitDoors.add_building_doors(rig, {"id": "stone", "transform": b.transform, "lighting": meta.get("lighting", {}), "kit_id": "highlands-rustic"}, true)
	b.attach_doors(rig, ents)
	if ents.is_empty():
		ok("the stone house has a door", false)
		w.queue_free()
		return
	var ent: Dictionary = ents[0]
	var p0: Array = (ent["rec"] as Dictionary)["p0"]
	var at := Vector3(float(p0[0]), float(p0[1]), float(p0[2]))
	b.blast(at + (at - b.position).normalized() * Vector3(1.0, 0.0, 1.0) * 0.8, 3.0, 400.0)
	_run(w, 5.0)
	var dr: Dictionary = b.door_rest.get(String(ent["id"]), {})
	if dr.is_empty():
		ok("the door falls and lies", false)
		w.queue_free()
		return
	var xf: Transform3D = dr["xf"]
	var size: Vector3 = dr["size"]
	var gmin := INF
	var step_hi := 0.0
	var old_min := INF
	# (against the ground and the footing: the heap of what fell after it may lie over it)
	b.heap_on = false
	# (laid flat on the ground as before: its broadest face down, at its own place and heading)
	var yaw := atan2(-xf.basis.x.z, xf.basis.x.x)
	var old := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3(1.0, 0.0, 0.0), -PI * 0.5), Vector3(xf.origin.x, b.lo_y + size.z * 0.5, xf.origin.z))
	for su in 11:
		for sv in 21:
			for sz in [-0.5, 0.5]:
				var q := Vector3((su / 10.0 - 0.5) * size.x, (sv / 20.0 - 0.5) * size.y, sz * size.z)
				var wq := xf * q
				var s := b.support_at(wq.x, wq.z)
				gmin = minf(gmin, wq.y - s)
				step_hi = maxf(step_hi, s - b.lo_y)
				var oq := old * q
				old_min = minf(old_min, oq.y - b.support_at(oq.x, oq.z))
	ok("the fallen door lies over the footing's steps (they stand under it)", step_hi > 0.05, "the footing %.2f m over the ground under it" % step_hi)
	ok("the fallen door lies on the steps and threshold, nothing of it in them", gmin > -0.03, "its lowest point %.3f m over what is under it" % gmin)
	ok("laid flat on the ground as before, the steps cut into it (negative)", old_min < -0.05, "%.2f m into them" % -old_min)
	w.queue_free()


## a fallen piece taller than a step is steered round: it is in the nav's blocks, a fight's path goes round it, and from
## the ground a walker does not step onto it. Negative: the same bake without the blocks walks straight through it. A
## piece lower than a step is walked over: no block, the path straight across it, a walker on its top
func nav_debris() -> void:
	var w := _world()
	var b := _make(w, MUD, Vector3.ZERO, "mud", w.hazards)
	# (the ground storey's largest wall piece: an outer wall's, which falls out of the house)
	var it := -1
	var big := 0.0
	for i in b.chunks.size():
		var kk := String(b.chunks[i]["key"])
		if kk.begins_with("wall:") and kk.ends_with(":0") and float(b.chunks[i]["area"]) > big:
			big = float(b.chunks[i]["area"])
			it = i
	var tc := (b.chunks[it]["aabb"] as AABB).get_center()
	var dir := Vector3(tc.x, 0.0, tc.z).normalized()
	b._break(it, "test", dir * 7.0)
	_run(w, 5.0)
	ok("a fallen piece taller than a step is an obstacle (in the nav's blocks)", b._blocks.has(it), "it lies %.2f m high" % ((b._rest[it] as AABB).end.y - b.lo_y) if b._rest.has(it) else "not landed")
	if not b._blocks.has(it):
		w.queue_free()
		return
	var outl: PackedVector2Array = b._blocks[it][0]
	var c2 := Vector2.ZERO
	for v: Vector2 in outl:
		c2 += v
	c2 /= outl.size()
	var rad := 0.0
	for v2: Vector2 in outl:
		rad = maxf(rad, v2.distance_to(c2))
	var tan := Vector2(-dir.z, dir.x)
	var A := c2 - tan * (rad + 2.0)
	var B := c2 + tan * (rad + 2.0)
	var a3 := Vector3(A.x, 0.0, A.y)
	var b3 := Vector3(B.x, 0.0, B.y)
	var rect := Rect2(c2.x - 30.0, c2.y - 30.0, 60.0, 60.0)
	var gnd := func(_x: float, _z: float) -> float: return 0.0
	var nav := KNav.new()
	nav.bake(w.hazards, [b], gnd, rect, {})
	var p := nav.path(a3, b3)
	var crosses := _crosses(a3, p, outl)
	var ln := _len(a3, p)
	ok("a fight's path goes round the fallen piece", not p.is_empty() and not crosses and ln > A.distance_to(B) + 0.3, "%.1f m against %.1f m straight" % [ln, A.distance_to(B)])
	var keep: Dictionary = b._blocks.duplicate()
	b._blocks.clear()
	nav.bake(w.hazards, [b], gnd, rect, {})
	var p2 := nav.path(a3, b3)
	b._blocks = keep
	ok("without its block the path walks straight through it (negative)", not p2.is_empty() and _crosses(a3, p2, outl), "%.1f m" % _len(a3, p2))
	var tall := tall_spot(b)
	ok("from the ground a walker does not step onto it", tall != Vector3.INF and b.floor_at(tall.x, tall.z, b.support_at(tall.x, tall.z)) < tall.y - 0.01)
	# a low piece: a strip of wall's crown, thrown out of another house
	var b2 := _make(w, MUD, Vector3(60.0, 0.0, 0.0), "mud2", w.hazards)
	# (whole: the strip thrown at 4 m/s would break up on landing, heap_test's shatter checks that)
	b2.shatter_on = false
	# (the upper storey's lowest strip of the wall's whole thickness that is no corner: a crown, which falls flat)
	var il := -1
	var low := INF
	for i2 in b2.chunks.size():
		var k2 := String(b2.chunks[i2]["key"])
		var bx2 := b2.chunks[i2]["aabb"] as AABB
		if k2.begins_with("wall:") and k2.ends_with(":1") and minf(bx2.size.x, bx2.size.z) > 0.25 and minf(bx2.size.x, bx2.size.z) < 0.8 and bx2.size.y > 0.25 and bx2.size.y < low:
			low = bx2.size.y
			il = i2
	var lc := (b2.chunks[il]["aabb"] as AABB).get_center()
	var ldir := Vector3(lc.x, 0.0, lc.z).normalized()
	b2._break(il, "test", ldir * 4.0)
	_run(w, 5.0)
	var lg: Dictionary = b2._grids.get(il, {})
	ok("a fallen piece lower than a step is no obstacle", not lg.is_empty() and not b2._blocks.has(il) and float((lg["hi"] as Vector3).y) - b2.lo_y > 0.05,
		"it lies %.2f m high" % (float((lg["hi"] as Vector3).y) - b2.lo_y) if not lg.is_empty() else "not landed")
	if lg.is_empty():
		w.queue_free()
		return
	var lo3: Vector3 = lg["lo"]
	var hi3: Vector3 = lg["hi"]
	var lmid := (lo3 + hi3) * 0.5
	# (across it, along the house's front, as for the tall one)
	var ax := Vector2(-ldir.z, ldir.x)
	var ext := maxf(hi3.x - lo3.x, hi3.z - lo3.z)
	var foot := PackedVector2Array([Vector2(lo3.x, lo3.z), Vector2(hi3.x, lo3.z), Vector2(hi3.x, hi3.z), Vector2(lo3.x, hi3.z)])
	var la := Vector2(lmid.x, lmid.z) - ax * (ext * 0.5 + 2.5) + Vector2(60.0, 0.0)
	var lb := Vector2(lmid.x, lmid.z) + ax * (ext * 0.5 + 2.5) + Vector2(60.0, 0.0)
	var foot_w := PackedVector2Array()
	for v3: Vector2 in foot:
		foot_w.append(v3 + Vector2(60.0, 0.0))
	nav.bake(w.hazards, [b2], gnd, Rect2(la.x - 20.0, la.y - 20.0, 40.0, 40.0), {})
	var lp := nav.path(Vector3(la.x, 0.0, la.y), Vector3(lb.x, 0.0, lb.y))
	for kb: int in b2._blocks:
		print("    block %s %s" % [b2.chunks[kb]["key"], str((b2._blocks[kb][0] as PackedVector2Array))])
	print("    the piece %s..%s, from %s to %s" % [str(lo3.snappedf(0.1)), str(hi3.snappedf(0.1)), str(la), str(lb)])
	ok("the path goes straight across the low piece", not lp.is_empty() and _crosses(Vector3(la.x, 0.0, la.y), lp, foot_w) and _len(Vector3(la.x, 0.0, la.y), lp) < la.distance_to(lb) + 0.3,
		"%.1f m against %.1f m straight" % [_len(Vector3(la.x, 0.0, la.y), lp), la.distance_to(lb)])
	var ls := low_spot(b2)
	var on := b2.floor_at(ls.x + 60.0, ls.z, b2.support_at(ls.x, ls.z)) if ls != Vector3.INF else -INF
	ok("a walker stands on the low piece", ls != Vector3.INF and absf(on - ls.y) < 0.01, "on %.2f m, its top %.2f m" % [on, ls.y])
	w.queue_free()


static func _len(from: Vector3, p: Array) -> float:
	var ln := 0.0
	var a := from
	for q: Variant in p:
		ln += Vector2(a.x, a.z).distance_to(Vector2((q as Vector3).x, (q as Vector3).z))
		a = q
	return ln


## does the walk from `from` along p pass inside the polygon?
static func _crosses(from: Vector3, p: Array, poly: PackedVector2Array) -> bool:
	var line := PackedVector2Array([Vector2(from.x, from.z)])
	for q: Variant in p:
		line.append(Vector2((q as Vector3).x, (q as Vector3).z))
	return not Geometry2D.intersect_polyline_with_polygon(line, poly).is_empty()


## a hazard's burning ground (an incendiary's `heat` record) beside a timber wall lights it; 9 m off, nothing
func hazard_heat() -> void:
	var w := _world()
	var sh := _make(w, SHELTER, Vector3.ZERO, "shelter", w.hazards)
	var mud := _make(w, SHELTER, Vector3(40.0, 0.0, 0.0), "shelter2", w.hazards)
	var spec: Dictionary = KHazard.MINES["incendiary"]["leaves"]
	w.hazards.add(KHazard.record("burn-sh", Vector3(0.0, 0.0, _front_z(sh) - 0.8), spec.duplicate(true)))
	w.hazards.add(KHazard.record("burn-far", Vector3(40.0, 0.0, _front_z(mud) - 9.0), spec.duplicate(true)))
	var caught := -1.0
	var t := 0.0
	while t < 30.0:
		w.step(0.25)
		w.hazards.step(0.25)
		t += 0.25
		if caught < 0.0 and sh.burning_count() > 0:
			caught = t
	ok("an incendiary's burning ground lights the timber shelter's wall", caught > 0.0, "at %.1f s" % caught)
	ok("the same 9 m off another shelter lights nothing (negative)", mud.burning_count() == 0 and mud.history.is_empty())
	w.queue_free()
	hot_day()


## the Sim master's condition on hazard_burn: the ambient `hot` field (a 70 C day, KHazard.AMBIENT) burns people, never
## a building; only heat, fire and lava records heat a chunk
func hot_day() -> void:
	var w := _world()
	var sh := _make(w, SHELTER, Vector3.ZERO, "shelter", w.hazards)
	w.hazards.provide("temperature", func(_p: Vector3, _t: float) -> float: return 70.0)
	var hits: Array = w.hazards.ambient(Vector3(0.0, 1.0, 0.0))
	var burn := 0.0
	for h_v: Variant in hits:
		if String((h_v as Dictionary).get("effect", "")) == "burn":
			burn = maxf(burn, float((h_v as Dictionary).get("dose", 0.0)))
	ok("a 70 C day is an ambient burn where the shelter stands (the field is live)", burn > 0.0, "dose %.2f" % burn)
	var t := 0.0
	while t < 120.0:
		w.step(0.25)
		w.hazards.step(0.25)
		t += 0.25
	ok("a 70 C day lights nothing in the thatch-and-timber shelter in 2 min (60 game min)", sh.burning_count() == 0 and sh.history.is_empty())
	w.queue_free()


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
