extends SceneTree
## The crater drylands' fire in Godot (krator/fire/: KFireFX, KBurnCycle, KBurnable; BURN-CYCLE.md), headless:
##   <godot> --headless --path godot --script res://tests/fire/crater_fire_test.gd
## On the export's own fire record (data/world-crater-drylands/world.json: the page's preset wildfire and its burn history
## over the tile): the fire runs as the page ran it, the cells it burns go through char, bloom, regrowth and mature by the
## years, a fresh burn carries no new fire until it has grown back, a walker in the front burns, a tent on its path burns
## down to unsafe and gives way under a walker, stone hardly chars, and the bloom's plants come up and go again.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _box_building(at: Vector3, size: Vector3) -> Node3D:
	var h := Node3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.position.y = size.y * 0.5
	h.add_child(mi)
	h.position = at
	root.add_child(h)
	return h


func _initialize() -> void:
	var path := "res://data/world-crater-drylands/world.json"
	if not FileAccess.file_exists(path):
		print("SKIP  no export (tools/harness.py export ... --inject godot/tools/craterdry_fire_export.js)")
		quit(0)
		return
	var w: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path))
	var rec: Dictionary = {}
	for r_v: Variant in (w.get("hazards", {}) as Dictionary).get("records", []):
		if (r_v as Dictionary).has("front"):
			rec = r_v
	ok("the export carries the page's preset fire: its front and the burn history over the tile", not rec.is_empty() and (rec["front"]["cells"] as Array).size() > 50
		and (rec["history"]["age"] as Array).size() == int(rec["history"]["ni"]) * int(rec["history"]["nj"]),
		"%d front cells, %dx%d history" % [(rec.get("front", {}).get("cells", []) as Array).size(), int(rec.get("history", {}).get("ni", 0)), int(rec.get("history", {}).get("nj", 0))])
	if rec.is_empty():
		_end()
		return
	var hz := KHazardSet.new()
	root.add_child(hz)
	var fx := KFireFX.new()
	root.add_child(fx)
	fx.setup(rec, Callable(), hz)
	fx.light_front(rec)
	ok("lit, the fire is a hazard record in the world's set", hz.by_id.has(String(rec["id"])) and fx.on and fx.order.size() > 50, "%d cells on the tile" % fx.order.size())
	# the front at 120 s: the cells it reached are burning, the far ones not yet
	fx.step(120.0)
	var burning := 0
	var unburnt := 0
	var a_burning := Vector2.ZERO
	for c in fx.order:
		var p := Vector2(fx.x0 + (c % fx.N) * fx.cs, fx.z0 + (c / fx.N) * fx.cs)
		var s: String = fx.state(p.x, p.y)["fire"]
		if s == "burning":
			burning += 1
			a_burning = p
		elif s == "unburnt":
			unburnt += 1
	ok("at two minutes the front is burning and the far cells are not reached yet", burning > 0 and unburnt > 0, "%d burning, %d unburnt" % [burning, unburnt])
	# a walker in the front catches fire (KHazard's KFIRE.run on the same clock)
	var st := KCombatStats.new()
	var ex := KHazardExposure.new()
	ex.step(hz, Vector3(a_burning.x, fx.ground[fx._cell_of(a_burning.x, a_burning.y)], a_burning.y), 0.5, st)
	ok("a walker standing in the burning front catches fire", st.status.has("burning"), st.status.describe())
	# a tent and a stone house beside each other in the fire's path, both reached by it
	var later := fx.order[mini(fx.order.size() - 1, fx.order.size() / 3)]
	var lp := Vector3(fx.x0 + (later % fx.N) * fx.cs, 0.0, fx.z0 + (later / fx.N) * fx.cs)
	var tent := KBurnable.new()
	root.add_child(tent)
	tent.take(_box_building(lp, Vector3(5, 3, 5)), {"material": "fabric", "id": "tent"}, hz)
	var stone := KBurnable.new()
	root.add_child(stone)
	stone.take(_box_building(lp + Vector3(3, 0, 3), Vector3(5, 3, 5)), {"material": "stone", "id": "stone"}, hz)
	var weak_at := -1.0
	var t := fx.t
	while t < fx.arrive[later] + 60.0:
		fx.step(1.0)
		tent.step(1.0, fx)
		stone.step(1.0, fx)
		t += 1.0
		if weak_at < 0.0 and tent.state == "weak":
			weak_at = t
	ok("the tent burns to unsafe within seconds of the fire reaching it, then down by itself to rubble", weak_at >= fx.arrive[later] - 15.0 and weak_at <= fx.arrive[later] + 20.0
		and tent.state == "rubble" and hz.by_id.has("tent:rubble"), "unsafe at %.0f s, the fire there at %.0f s, now %s" % [weak_at, fx.arrive[later], tent.state])
	ok("the stone house beside it hardly chars", stone.hp > stone.hp_max * 0.85 and stone.state == "standing", "structure %.0f" % stone.hp)
	# a timber shelter: unsafe in the heat, then the fire passes on and it still stands; a walker inside brings it down
	var shed := KBurnable.new()
	root.add_child(shed)
	shed.take(_box_building(Vector3(0, 0, 0), Vector3(6, 3, 6)), {"material": "timber", "id": "shed"}, hz)
	for i in 300:
		if shed.state == "weak":
			break
		shed.hp -= 3.2 * 0.1                              # (as the heat of a burning cell would take it)
		shed.step(0.1, null)
	var still := shed.state == "weak" and hz.by_id.has("shed")
	var sp := shed.foot.get_center()
	var gave := false
	for i in 12:
		if shed.load_at(Vector3(sp.x, 0.0, sp.y), 0.05):
			gave = true
	for i in 40:
		shed.step(0.05, null)
	ok("an unsafe timber shelter still stands, a hazard record; a walker inside brings it down to rubble", still and gave and shed.state == "rubble" and hz.by_id.has("shed:rubble") and not hz.by_id.has("shed"))
	# the cells finish: their year is set and their cycle starts
	while fx._done < fx.order.size() / 2:
		fx.step(5.0)
	var c0 := fx.order[0]
	var p0 := Vector2(fx.x0 + (c0 % fx.N) * fx.cs, fx.z0 + (c0 / fx.N) * fx.cs)
	var s0 := fx.state(p0.x, p0.y)
	ok("a cell whose smoulder is over is burnt, its age 0, its stage char", s0["fire"] == "burnt" and absf(float(s0["age"])) < 0.01 and float(s0["stages"]["char"]) > 0.9 and bool(s0["live"]),
		str(s0))
	# the bloom's plants: a world with a fire lily and a fireweed item, seeded into the burnt cells by the cycle
	var wroot := Node3D.new()
	root.add_child(wroot)
	for nm: String in ["fire-lily", "fireweed", "red-buckwheat"]:
		var mmi := MultiMeshInstance3D.new()
		mmi.name = nm
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = BoxMesh.new()
		mm.instance_count = 1
		mm.set_instance_transform(0, Transform3D.IDENTITY)
		mmi.multimesh = mm
		wroot.add_child(mmi)
	var bc := KBurnCycle.new()
	root.add_child(bc)
	bc.setup(wroot, fx)
	ok("the bloom species are found by name (fire lily, fireweed; not the buckwheat)", bc.species.size() == 2, str(bc.species.map(func(s): return s["key"])))
	var counts := {}
	for yr: float in [0.1, 1.2, 4.5, 9.0]:
		fx.year = yr
		bc._acc = 1.0
		bc.step(0.0)
		counts[yr] = bc.standing()
		var sy := fx.state(p0.x, p0.y)
		counts[str(yr) + "s"] = sy["stages"]
	ok("through the years: char (no bloom yet), the bloom's plants up, then gone in the regrowth and the mature scrub", counts[0.1] == 0 and counts[1.2] > 100 and counts[4.5] == 0 and counts[9.0] == 0,
		"%d, %d, %d, %d plants" % [counts[0.1], counts[1.2], counts[4.5], counts[9.0]])
	var st12: Dictionary = counts["1.2s"]
	var st45: Dictionary = counts["4.5s"]
	var st9: Dictionary = counts["9.0s"]
	ok("the stages by the years: bloom at 1.2, regrowth at 4.5, mature at 9", float(st12["bloom"]) > 0.9 and float(st45["regrow"]) > 0.9 and float(st9["mature"]) > 0.9)
	# a fresh burn carries no new fire: one lit beside it (KFIRE lights the nearest fuel) stays out of it
	fx.year = 0.2
	var burnt := {}
	for c in fx.N * fx.N:
		if fx.live_year[c] > KFireFX.NONE_YEAR:
			burnt[c] = true
	var took := fx.light(p0.x, p0.y, 600.0)
	var into := 0
	for c in fx.order:
		if burnt.has(c):
			into += 1
	ok("a fire lit on the fresh burn stays out of it (no fuel there)", into == 0, "%s, %d of its %d cells in the burn" % [str(took), into, fx.order.size()])
	# grown back, it burns again
	fx.year = 9.0
	var took9 := fx.light(p0.x, p0.y, 600.0)
	var into9 := 0
	for c in fx.order:
		if burnt.has(c):
			into9 += 1
	ok("nine years on, a fire lit there runs through the old burn again", took9 and into9 > 10, "%d of its cells in the old burn, fuel %.2f" % [into9, float(fx.state(p0.x, p0.y)["fuel"])])
	_end()


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
