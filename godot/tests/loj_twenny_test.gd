extends SceneTree
## Loj Twenny's scene, headless: the hold drawn from the page's export (the rock, the station, the kit's defs, the
## furniture and the laid store pieces, the lamps, the colliders) and the sim on it (its census on the drawn berths, its
## places and containers, a day stepped with its books closing).
##   & <godot> --headless --path godot --script res://tests/loj_twenny_test.gd '--' [--no-crowd]

var scene: Node3D = null
var frame := 0
var fails := 0


func _ok(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond:
		fails += 1


func _initialize() -> void:
	scene = (load("res://loj_twenny.tscn") as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 5:
		return false
	var st: Dictionary = scene.get("stats")
	var hs: Dictionary = st.get("hold", {})
	print("  hold: %s" % str(hs))
	_ok(int(hs.get("rock_chunks", 0)) > 100, "the rock: %d chunks" % int(hs.get("rock_chunks", 0)))
	_ok(int(hs.get("station_meshes", 0)) > 100, "the station: %d meshes" % int(hs.get("station_meshes", 0)))
	_ok(int(hs.get("vehicle_meshes", 0)) > 50, "the trains: %d meshes" % int(hs.get("vehicle_meshes", 0)))
	_ok(int(hs.get("kit_lots", 0)) >= 60, "the Tungang defs: %d lots from the kit pack" % int(hs.get("kit_lots", 0)))
	_ok(int(hs.get("pieces", 0)) >= 550 and (hs.get("missing", []) as Array).is_empty(), "the furniture: %d pieces, missing %s" % [int(hs.get("pieces", 0)), str(hs.get("missing", []))])
	_ok(int(hs.get("lights", 0)) > 200, "the lamps: %d" % int(hs.get("lights", 0)))
	_ok(int(hs.get("colliders", 0)) > 500, "the colliders: %d" % int(hs.get("colliders", 0)))
	var hst: Dictionary = hs.get("hold_stairs", {})
	_ok(int(hst.get("stairs", 0)) == 2 and int(hst.get("cut_tris", 0)) > 0, "the hold's own stairs: %d drawn, the balcony rail cut (%d triangles clipped, %d dropped)" % [int(hst.get("stairs", 0)), int(hst.get("cut_tris", 0)), int(hst.get("dropped_tris", 0))])
	var sim: Node3D = scene.get("sim")
	_ok(sim != null, "the sim is up")
	# who works at the very spot of a piece looks the way one who comes to it from the door does; at the door itself, any way (the seed's)
	var who: Dictionary = (sim.get("citizens") as Array)[0]
	var had: Vector3 = who["spot"]
	var P: Array = (sim.get("places") as Dictionary).values()
	var odd := P.filter(func(p: Dictionary) -> bool:
		who["spot"] = sim.call("_work_piece", who, p)
		var way := Vector2(who["spot"].x, who["spot"].z) - (p["door"] as Vector2)
		var want := atan2(way.x, way.y) if way.length() >= 0.4 else deg_to_rad(float(posmod(int(who["seed"]), 360)))
		var got: Variant = sim.call("_face", who, p, "WORK")
		return not (got is float and absf(angle_difference(got, want)) < 0.001))
	who["spot"] = had
	_ok(odd.is_empty() and P.size() > 10, "who works at the very spot of a piece has a heading: at %d places of %d not" % [odd.size(), P.size()])
	if sim == null:
		quit(1)
		return true
	# the stairs shorten the north homes' walks: an n1 home to the Fixers' shop, an n4 home to the signal box
	var w1 := float(sim.call("walk_min", "lt.n1.l0", "lt.shop"))
	var w2 := float(sim.call("walk_min", "lt.n4.l0", "lt.signal-box"))
	_ok(w1 < 40.0 and w2 < 30.0, "the north stairs: n1 to the shop %.0f game minutes, n4 to the signal box %.0f (were 92 and 103)" % [w1, w2])
	scene.set_process(false)
	var mt: Dictionary = sim.get("metrics")
	print("  census: %d people on %d berths (%d the beds do not hold), %d households, seats %s" % [int(mt["population"]), int(mt["berths"]),
		int(mt.get("not_housed", 0)), (sim.get("households") as Array).size(), str(mt.get("seats", {}))])
	print("  not housed by role: %s" % str(mt.get("not_housed_by", {})))
	_ok(int(mt["population"]) == 166 and int(mt.get("not_housed", 0)) == 0, "the JS census, everyone on a drawn bed: %d of 166 (mats %d)" % [int(mt["population"]), int(hs.get("mats", 0))])
	_ok((mt.get("store_pieces_assumed", []) as Array).is_empty(), "every store piece has its cargo rule")
	var pls: Dictionary = sim.get("places")
	var no_cap: Array = []
	for id: String in ["lt.stores", "lt.stop", "lt.market", "lt.shop", "lt.vein", "lt.shaftfoot", "lt.cistern", "lt.fan-house", "lt.beds-a"]:
		if not pls.has(id) or float((pls[id] as Dictionary).get("cap_kg", 0.0)) <= 0.0:
			no_cap.append(id)
	_ok(no_cap.is_empty(), "the goods' places have drawn containers (none missing: %s)" % str(no_cap))
	var t0 := Time.get_ticks_msec()
	sim.call("step_minutes", 1440.0)
	var rep: Dictionary = sim.call("get_ledger_report")
	print("  a day in %.1f s: %s" % [float(Time.get_ticks_msec() - t0) / 1000.0, str(sim.call("hud_line"))])
	_ok(float(rep["max_abs_residual"]) < 1e-3 and absf(float(rep["money_residual"])) < 0.01, "the books close after a day (goods %.5f, money %.4f)" % [float(rep["max_abs_residual"]), float(rep["money_residual"])])
	_ok(int(mt["meals"]) > 200, "the hold ate: %d meals, %d pails, %d purchases, %d hungry" % [int(mt["meals"]), int(mt["pails"]), int(mt["purchases"]), int(mt["hungry"])])
	_ok(int(mt["bells"]) >= 3, "the turns' bell rang %d times" % int(mt["bells"]))
	# the blight (the crisis: KTownCrisis): the dark beds make nothing while it lasts, and the hold's mood falls
	var L: Dictionary = sim.get("ledger")
	var made0 := float((L["fungus"] as Dictionary)["made"])
	var ore0 := float((L["ore"] as Dictionary)["made"])
	var hap0 := 0.0
	var needs: RefCounted = sim.get("needs")
	var cits: Array = sim.get("citizens")
	for c: Dictionary in cits:
		hap0 += float(needs.call("happiness", c, float(sim.get("clock_min"))))
	sim.call("start_blight", 0.5)
	var hap1 := 0.0
	for c2: Dictionary in cits:
		hap1 += float(needs.call("happiness", c2, float(sim.get("clock_min"))))
	sim.call("step_minutes", 600.0)
	var made1 := float((L["fungus"] as Dictionary)["made"])
	var ore1 := float((L["ore"] as Dictionary)["made"])
	_ok(absf(made1 - made0) < 1e-6 and ore1 > ore0, "the blight: the beds made %.1f kg in ten hours, the vein %.0f kg" % [made1 - made0, ore1 - ore0])
	_ok(hap1 < hap0, "the blight lowers the hold's mood (%.1f to %.1f mean)" % [hap0 / cits.size(), hap1 / cits.size()])
	sim.call("step_minutes", 600.0)
	_ok(float((L["fungus"] as Dictionary)["made"]) > made1, "the beds grow again when it passes")
	print("loj_twenny_test: %d failed" % fails)
	quit(1 if fails > 0 else 0)
	return true
