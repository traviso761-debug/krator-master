extends SceneTree
## Destructible kit houses in a fight (party_yard.gd houses(): KDestructWorld.swap_lot, kparty_combat.add_ruin), headless:
##   <godot> --headless --path godot --script res://tests/destruct/destruct_fight_test.gd
## Three houses set out as a settlement's lots and swapped for KDestructibles stand between the gate and the sisters. A
## raider comes in round their walls, never through them; a frag off a timber wall breaks it and the same frag off the
## stone house breaks nothing; an incendiary's burning ground lights the timber shelter and one far off lights nothing; a
## falling house crushes who stands under it; its debris is walked on.
## Needs the kit packs (islanders, yuni, highlands-rustic) and the character pieces (the sisters).
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var dw: KDestructWorld = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, each: Callable = Callable()) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		dw.step(0.05)
		if each.is_valid():
			each.call()
		t += 0.05


static func _limb_hp(st: KCombatStats) -> float:
	var s := 0.0
	for k: String in st.limbs:
		s += float((st.limbs[k] as Dictionary)["hp"])
	return s


## inside a standing wall's box (its nav box, local to the house)
static func _in_wall(b: KDestructible, p: Vector3) -> bool:
	for w_v: Variant in b.walls:
		var mi := w_v as MeshInstance3D
		var bm := mi.mesh as BoxMesh
		var l := b.to_local(p) - mi.position
		if absf(l.x) < bm.size.x * 0.5 - 0.15 and absf(l.z) < bm.size.z * 0.5 - 0.15:
			return true
	return false


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  no character pieces in this checkout")
		quit(0)
		return true
	dw = yard.call("houses")
	if dw == null or dw.buildings.size() < 3:
		ok("the yard's three houses are built from the packs", false, "link godot/data/kits")
		_end()
		return true
	var ruins: Array = combat.get("ruins")
	var hs: Array = dw.buildings.filter(func(b): return ruins.has(b))
	ok("the three houses are swapped from their lots and in the fight as ruins", hs.size() == 3 and dw.buildings.all(func(b): return (b as KDestructible).walls.size() > 0),
		str(dw.buildings.map(func(b): return "%s %d chunks, %d wall boxes" % [b.id, b.chunks.size(), b.walls.size()])))
	var sh := dw.by_id("shelter")
	var stone := dw.by_id("stone")
	var mud := dw.by_id("mud")
	# a raider at the gate comes for the sisters, round the houses' walls
	var kira: Node3D = ms[0]
	var raiders: Array = yard.call("raid", 1, 20.0, 0.6)
	var r: Node3D = raiders[0]
	var seen := {"in": 0, "closest": INF}
	run(14.0, func() -> void:
		var p: Vector3 = r.call("feet")
		for b: KDestructible in dw.buildings:
			if _in_wall(b, p):
				seen["in"] = int(seen["in"]) + 1
		var q: Vector3 = kira.call("feet")
		seen["closest"] = minf(float(seen["closest"]), Vector2(p.x - q.x, p.z - q.z).length()))
	ok("a raider comes in round the houses' walls, never through them", int(seen["in"]) == 0 and (float(seen["closest"]) < 3.0 or int(combat.get("exchanges")) >= 1),
		"%d steps in a wall, came within %.1f m, %d exchanges" % [int(seen["in"]), float(seen["closest"]), int(combat.get("exchanges"))])
	# the fight's own blasts reach them through KRuin.damage: a frag 2 m off the timber wall, the same off the stone
	var h0 := sh.history.size()
	combat.call("explode_load", "frag", sh.global_position + Vector3(2.0, 0.8, -sh.d * 0.5 - 2.0))
	combat.call("explode_load", "frag", stone.global_position + Vector3(0.0, 0.8, -stone.d * 0.5 - 2.0))
	ok("a frag 2 m off the timber shelter's wall breaks it", sh.history.size() > h0, "%d chunks" % (sh.history.size() - h0))
	ok("the same frag 2 m off the stone house breaks no masonry (negative)", stone.history.filter(func(h): return String(stone.chunks[stone.index_of(h["id"])]["cls"]) in ["stone", "plaster", "brick", "earth"]).is_empty(),
		str(stone.history.map(func(h): return stone.chunks[stone.index_of(h["id"])]["cls"])))
	# an incendiary's burning ground (a `heat` record) lights the timber; one 25 m off the stone house lights nothing of it
	combat.call("incendiary", sh.global_position + Vector3(-2.0, 0.0, -sh.d * 0.5 - 1.0))
	combat.call("incendiary", stone.global_position + Vector3(0.0, 0.0, -stone.d * 0.5 - 25.0))
	var lit := {"sh": -1.0, "stone": 0}
	var tt := {"t": 0.0}
	run(25.0, func() -> void:
		tt["t"] = float(tt["t"]) + 0.05
		if float(lit["sh"]) < 0.0 and sh.burning_count() > 0:
			lit["sh"] = tt["t"]
		lit["stone"] = maxi(int(lit["stone"]), stone.burning_count()))
	ok("an incendiary's burning ground beside the shelter sets it alight", float(lit["sh"]) > 0.0, "at %.1f s" % float(lit["sh"]))
	ok("one 25 m off the stone house sets nothing of it alight (negative)", int(lit["stone"]) == 0)
	# a house coming down crushes a fighter standing against its wall: the mud house pushed over from behind onto Kiri
	var kiri: Node3D = ms[1]
	var fk: Dictionary = combat.call("fighter", kiri)
	var at_wall := mud.global_position + Vector3(0.0, 0.0, -mud.d * 0.5 - 0.4)
	kiri.position = at_wall
	fk["y"] = at_wall.y
	var st_k := fk["stats"] as KCombatStats
	var hp0 := _limb_hp(st_k)
	var crushes := {"n": 0}
	mud.crushed.connect(func(_a: Vector3, _r: float, _d: float): crushes["n"] = int(crushes["n"]) + 1)
	mud.collapse(mud.global_position + Vector3(0.0, 0.0, mud.d))
	run(4.0, func() -> void:
		kiri.position = Vector3(at_wall.x, kiri.position.y, at_wall.z))
	var hp1 := _limb_hp(st_k)
	ok("the mud house comes down and its falling walls crush Kiri against it", mud.down and int(crushes["n"]) > 0 and hp1 < hp0,
		"%d crushes, her limbs %.0f -> %.0f" % [int(crushes["n"]), hp0, hp1])
	# its debris is walked on: the fight's stand_y over a fallen chunk is its top, not the ground; off the debris, the ground
	var top := -INF
	var over := Vector3.ZERO
	# (a cell of a lying piece's own faces between 0.15 m and a step over the ground under it: the heap may lie round it)
	for i: int in mud._grids:
		var g: Dictionary = mud._grids[i]
		var H: PackedFloat32Array = g["h"]
		var cell := float(g["cell"])
		for j in int(g["nz"]):
			for k in int(g["nx"]):
				var hy := H[j * int(g["nx"]) + k]
				var lx := (g["o"] as Vector2).x + (k + 0.5) * cell
				var lz := (g["o"] as Vector2).y + (j + 0.5) * cell
				if hy != -INF and hy - mud.support_base(lx, lz) > 0.15 and hy - mud.support_base(lx, lz) < KRuin.STEP - 0.05 and top == -INF:
					over = mud.to_global(Vector3(lx, hy, lz))
					top = over.y
		if top > -INF:
			break
	var sy := float(combat.call("stand_y", over.x, over.z, 0.0, null)) if top > -INF else -INF
	ok("a fighter stands on the mud house's debris, not on the ground under it", top > -INF and sy > 0.1, "stand %.2f m, a chunk's top %.2f m" % [sy, top])
	var far := float(combat.call("stand_y", mud.global_position.x + 40.0, mud.global_position.z, 0.0, null))
	ok("away from it the ground (negative)", absf(far) < 0.01, "%.2f" % far)
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
