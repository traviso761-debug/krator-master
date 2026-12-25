extends SceneTree
## The Bowl's bands on the move (openworld/catch-bowl/PLAN-BANDS.md, stages B1-B2), headless, on a stub host (a smooth ground
## and the region's clock) so the region itself need not load:
##   & <godot> --headless --path godot --script res://tests/catchbowl/bands_test.gd
## The camp pitched where the year puts it; a strike seen half done (tents coming down, rolls and poles on the ground, camels
## brought up) and done (no tent standing, every load on a camel); the caravan on the march along its leg; the halt; a pitch
## seen done (every tent up). Every check prints PASS or FAIL; any FAIL exits 1.
const BandsScript := preload("res://krator/catch_bowl_bands.gd")

var fails := 0
var passes := 0
var frame := 0
var host: Node3D = null
var cam: Camera3D = null
var B: Node3D = null


class StubHost:
	extends Node3D
	var minute := 0.0
	var sky_node: Node = null
	var grass: Node3D = null
	var falls := Vector2.ZERO        # a hillside: its rise a metre, east and south

	func height_at(x: float, z: float) -> float:
		return 200.0 + 8.0 * sin(x * 0.0011) + 6.0 * cos(z * 0.0009) + falls.x * x + falls.y * z


class StubGrass:
	extends Node3D
	var _snap_static := {"stub": true}
	var rebuilds := 0

	func rebuild_now(_p: Vector3) -> void:
		rebuilds += 1


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", name, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	host = StubHost.new()
	root.add_child(host)
	host.grass = StubGrass.new()
	host.add_child(host.grass)
	cam = Camera3D.new()
	host.add_child(cam)
	B = BandsScript.new()
	B.set_process(false)
	host.add_child(B)


func _process(_dt: float) -> bool:
	frame += 1
	if frame == 2:
		_run()
		return true
	return false


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	B.call("bind", host, cam)
	var st: Dictionary = B.get("stats")
	ok("binding the bands loads no kit (%d ms; the kits wait for a band within reach)" % int(st["ms_bind"]), not bool(st.get("kits_ready", false)) and int(st["ms_bind"]) < 2000)
	B.call("ensure_kits")
	ok("the four bands and their %d camps load, the kits in %d ms" % [int(st["camps"]), int(st["ms_kits"])], int(st["bands"]) == 4 and int(st["camps"]) >= 36, "%d ms" % (Time.get_ticks_msec() - t0))
	var bands: Array = B.get("bands")
	var b: Dictionary = bands[2]
	# 1. the dead heat: every band on its summer pasture
	var where := []
	for bb: Variant in bands:
		var s: Dictionary = B.call("op_at", bb, 30.0 * 1440.0 + 720.0)
		where.append(str((s["op"] as Dictionary).get("camp", (s["op"] as Dictionary)["op"])))
	ok("on day 30 every band is camped on its summer pasture (%s)" % ", ".join(where), where.all(func(w: String) -> bool: return w.begins_with("summer.")))
	# 2. the camp near the camera: every tent pitched, the herd out grazing at noon
	var ops: Array = b["ops"]
	var camped: Dictionary = {}
	var strike: Dictionary = {}
	var march: Dictionary = {}
	var halt: Dictionary = {}
	var pitch: Dictionary = {}
	for o_v: Variant in ops:
		var o: Dictionary = o_v
		match str(o["op"]):
			"strike":
				if strike.is_empty():
					strike = o
			"march":
				if march.is_empty():
					march = o
			"halt":
				if halt.is_empty():
					halt = o
			"pitch":
				if pitch.is_empty() and not strike.is_empty():
					pitch = o
	camped = ops[0]
	var tm: float = float(camped["t0"]) + 2.0 * 1440.0 + 720.0
	var cp: Vector2 = B.call("band_pos", b, tm)
	cam.global_position = Vector3(cp.x + 60.0, 230.0, cp.y + 60.0)
	B.set("forced_minute", tm)
	B.call("refresh")
	var c: Dictionary = (b["camps"] as Dictionary)[camped["camp"]]
	var ls: Dictionary = (B.get("_loads") as Node).get("stats")
	ok("camped at %s: %d of %d tents and pens standing, %d goats and %d sheep drawn out grazing, %d camels hobbled" % [str(camped["camp"]), int(st["built"]), (c["records"] as Array).size(),
		int(ls["goats"]), int(ls["sheep"]), int(ls["pack"]) + int(ls["riding"])],
		int(st["built"]) == (c["records"] as Array).size() and int(ls["goats"]) > 50 and int(ls["pack"]) + int(ls["riding"]) == int((b["herd"] as Dictionary)["pack"]) + int((b["herd"] as Dictionary)["riding"]))
	# 3. the strike half done: some tents down, some coming down, the cloth rolled, the camels at the tents
	var mid: float = (float(strike["t0"]) + float(strike["t1"])) * 0.5
	B.set("forced_minute", mid)
	B.call("refresh")
	var s2: Dictionary = B.call("op_at", b, mid)
	var prog: Dictionary = B.call("tent_progress", b, s2)
	var down := 0
	var going := 0
	for k: String in prog.keys():
		if float(prog[k]) <= 0.0:
			down += 1
		elif float(prog[k]) < 1.0:
			going += 1
	ok("half way through the strike: %d tents down, %d coming down, %d rolls and pole bundles on the ground, %d pack camels at the tents" % [down, going, int(ls["rolls"]), int(ls["pack"])],
		down > 0 and going > 0 and int(ls["rolls"]) > 0 and int(ls["pack"]) > 0)
	var cons := _count_name(B, "Construct_")
	ok("the tents coming down are drawn in the kit's build order run backwards (%d sliced)" % cons, cons == going)
	# 4. the strike done: nothing standing but the pens, every load on its camels
	var end_t: float = float(strike["t1"]) - 1.0
	B.set("forced_minute", end_t)
	B.call("refresh")
	var pens := 0
	for t_v: Variant in (b["tents"] as Array):
		if bool((t_v as Dictionary)["pen"]):
			pens += 1
	ok("the strike done: %d left standing (the %d pens: the zaribas' thorn is left), %d pack camels loaded of %d" % [int(st["built"]), pens, int(ls["pack"]), int((b["herd"] as Dictionary)["pack"])],
		int(st["built"]) <= pens + 2 and int(ls["pack"]) == int((b["herd"] as Dictionary)["pack"]))
	# 5. the caravan on the march: no camp drawn, every pack camel in the files near the band's place on its leg
	var mt: float = (float(march["t0"]) + float(march["t1"])) * 0.5
	var mp: Vector2 = B.call("band_pos", b, mt)
	cam.global_position = Vector3(mp.x + 40.0, 230.0, mp.y)
	B.set("forced_minute", mt)
	B.call("refresh")
	ok("on the march (%s): no camp drawn, %d pack and %d riding camels in the caravan, %d head of the herd drawn behind" % [str(march["leg"]), int(ls["pack"]), int(ls["riding"]), int(ls["goats"]) + int(ls["sheep"])],
		B.get("_view") == null and int(ls["pack"]) == int((b["herd"] as Dictionary)["pack"]) and int(ls["riding"]) == int((b["herd"] as Dictionary)["riding"]))
	var lead: Vector2 = B.call("band_pos", b, mt + 30.0)
	ok("the caravan moves along its leg (%.0f m in half an hour)" % lead.distance_to(mp), lead.distance_to(mp) > 800.0 and lead.distance_to(mp) < 2000.0)
	# 6. a halt for the night
	if not halt.is_empty():
		var ht: float = (float(halt["t0"]) + float(halt["t1"])) * 0.5
		var hp: Vector2 = B.call("band_pos", b, ht)
		cam.global_position = Vector3(hp.x + 40.0, 230.0, hp.y)
		B.set("forced_minute", ht)
		B.call("refresh")
		ok("halted for the night: the camels hobbled in a ring (%d) round the loads piled in it (%d)" % [int(ls["pack"]) + int(ls["riding"]), int(ls["rolls"])], int(ls["rolls"]) == (b["tents"] as Array).size())
	# 7. the pitch done at the new camp: every tent up
	var pe: float = float(pitch["t1"]) + 1.0
	var pp: Vector2 = B.call("band_pos", b, pe)
	cam.global_position = Vector3(pp.x + 60.0, 230.0, pp.y)
	B.set("forced_minute", pe)
	B.call("refresh")
	var c2: Dictionary = (b["camps"] as Dictionary)[pitch["camp"]]
	ok("pitched at %s: every tent standing again (%d of %d), no rolls left on the ground" % [str(pitch["camp"]), int(st["built"]), (c2["records"] as Array).size()],
		int(st["built"]) == (c2["records"] as Array).size() and int(ls["rolls"]) == 0)
	# the people: at the strike, each household at its tent carrying; on the march, leaders, riders and herders
	var P: Node3D = B.get("people")
	var sa: Dictionary = B.call("op_at", b, mid)
	var acts: Array = P.call("actors", b, sa, B.call("tent_progress", b, sa))
	var carrying := 0
	for a_v: Variant in acts:
		if bool((a_v as Dictionary)["moving"]):
			carrying += 1
	ok("the strike's people: %d at work, %d carrying between tent and camels" % [acts.size(), carrying], acts.size() >= 10 and carrying >= 2)
	var sm: Dictionary = B.call("op_at", b, mt)
	var acts2: Array = P.call("actors", b, sm, {})
	var riders := 0
	for a_v: Variant in acts2:
		if bool((a_v as Dictionary).get("ride", false)):
			riders += 1
	ok("the march's people: %d (3 leading the files, %d riding, the herders behind)" % [acts2.size(), riders], riders == int((b["herd"] as Dictionary)["riding"]) and acts2.size() == riders + 7)
	_sitting(b, tm)
	_living(bands[0])
	ok("no English Label3D in the bands", _count_class(B, "Label3D") == 0)
	print("bands_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


## those of a camp who sit by their tents by day sit on the ground there, along its slope: near by, and on their far meshes
func _sitting(b: Dictionary, t: float) -> void:
	var P: Node3D = B.get("people")
	if P.get("crowd") == null:
		print("SKIP  the people who sit (no character pieces)")
		return
	var GroundSit: GDScript = load("res://tests/character/ground_sit_test.gd")
	var crowd: Node3D = P.get("crowd")
	crowd.call("flush_spawns")
	crowd.call("build_far_meshes")
	var s: Dictionary = B.call("op_at", b, t)
	var acts: Array = P.call("actors", b, s, B.call("tent_progress", b, s))
	var sit: Array = acts.filter(func(a: Dictionary) -> bool: return a.has("clip") and String(a["clip"]).contains("sit"))
	for fall: Vector2 in [Vector2.ZERO, Vector2(0.15, -0.1)]:
		host.falls = fall
		P.set("_ups", {})                # (in the game the ground stays as it is)
		var on := Vector3(-fall.x, 1.0, -fall.y).normalized()
		for far: float in [3.0, 30.0, 60.0]:
			var worst := Vector2.ZERO
			var n := 0
			for a: Dictionary in sit.slice(0, 6):
				var p: Vector2 = a["pos"]
				var from := Vector3(p.x + far, float(host.call("height_at", p.x, p.y)) + 1.6, p.y)
				for k in 20:
					P.call("step", 1.0 / 30.0, from, b, s, {})
				for i: int in P.get("_slots"):
					if P.get("_slots")[i] == a["id"]:
						var e: Dictionary = (crowd.get("npcs") as Array)[i]
						n += 1
						var at: Vector2 = GroundSit.seat_of(e)
						worst = Vector2(maxf(worst.x, at.x), maxf(worst.y, at.y + rad_to_deg((e.get("ground_up", Vector3.UP) as Vector3).angle_to(on))))
			ok("%d of the camp's people who sit, %.0f m off, on ground of %.0f degrees: on it and along it" % [n, far, rad_to_deg(on.angle_to(Vector3.UP))], n >= 4 and worst.x < 0.25 and worst.y < 1.0,
				"the highest hips %.0f cm over it, %.1f degrees off it" % [worst.x * 100.0, worst.y])
	host.falls = Vector2.ZERO
	P.set("_ups", {})


## stage B3: the pasture eaten down and grown back, the herd at the grazing front, the water rounds, the fuel beats
func _living(b: Dictionary) -> void:
	var L: Node3D = B.get("living")
	var P: Node3D = B.get("people")
	var spent: Dictionary = {}
	for o_v: Variant in (b["ops"] as Array):
		var o: Dictionary = o_v
		if str(o["op"]) == "camped" and float(o["g1"]) < 0.05 and float(o["t1"]) - float(o["t0"]) > 20.0 * 1440.0:
			spent = o
			break
	var cid: String = str(spent["camp"])
	var c: Dictionary = (b["camps"] as Dictionary)[cid]
	var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
	var ta: float = float(spent["t0"]) + 1440.0 + 720.0
	var tz: float = floorf(float(spent["t1"]) / 1440.0) * 1440.0 - 720.0
	var ga: float = B.call("pasture_at", b, cid, ta)
	var gz: float = B.call("pasture_at", b, cid, tz)
	var da: float = (B.call("herd_centre", b, B.call("op_at", b, ta)) as Vector2).distance_to(hc)
	var dz: float = (B.call("herd_centre", b, B.call("op_at", b, tz)) as Vector2).distance_to(hc)
	ok("the pasture at %s is eaten down over the stay (%.0f %% standing to %.0f %%) and the herd grazes further out (%.0f m to %.0f m)" % [cid, ga * 100.0, gz * 100.0, da, dz],
		ga > 0.9 and gz < 0.1 and dz > da + 400.0 and dz <= 1351.0)
	var gl: float = B.call("pasture_at", b, cid, float(spent["t1"]) + 30.0 * 1440.0)
	ok("thirty days after the band has left it has grown back to %.0f %%" % (gl * 100.0), gl > gz + 0.25 and gl < 1.0)
	# the grass takes the eaten disc
	cam.global_position = Vector3(hc.x + 50.0, 230.0, hc.y + 50.0)
	L.call("update_grass", tz, cam.global_position)
	var snap: Dictionary = host.grass.get("_snap_static")
	var discs: Array = snap.get("graze_discs", [])
	var mine := 0.0
	for d_v: Variant in discs:
		if Vector2((d_v as Vector3).x, (d_v as Vector3).y).distance_to(Vector2(float(c["x"]), float(c["z"]))) < 1.0:
			mine = (d_v as Vector3).z
	ok("the region's grass is handed the eaten ground (%d discs; this camp's %.0f m) and rebuilt" % [discs.size(), mine], mine > 1300.0 and int(host.grass.get("rebuilds")) == 1)
	# the water rounds through one day
	B.set("forced_minute", ta)
	B.call("refresh")
	var W: Dictionary = (b["living"] as Dictionary)["water"]
	var rounds := {}
	var fills := 0
	var far := 0.0
	var day0: float = floorf(ta / 1440.0) * 1440.0
	for m in range(0, 1440):
		var st: Dictionary = L.call("water_state", b, c, float(m))
		if bool(st["active"]):
			rounds["%d|%d" % [0 if m < 720 else 1, int(st["round"])]] = true
			far = maxf(far, float(st["s"]))
			if str(st["phase"]) == "fill":
				fills += 1
	var ls: Dictionary = L.get("stats")
	ok("the day's water: %d rounds to the %s %.0f m off (%d l on %d donkeys), the skins filled at it" % [rounds.size(), str((c["water"] as Dictionary)["kind"]), far, int(W["l_day"]), int(ls["donkeys"])],
		rounds.size() == int(W["trips"]) and fills >= int(W["trips"]) * 9 and int(ls["donkeys"]) == int(W["donkeys"]) and int(ls["well"]) == (1 if str((c["water"] as Dictionary)["kind"]) == "well" else 0))
	var t_w: float = day0 + 6.0 * 60.0 + 4.0
	B.set("forced_minute", t_w)
	B.call("refresh")
	L.call("step", 0.1, b, B.call("op_at", b, t_w))
	var sw: Dictionary = B.call("op_at", b, t_w)
	var acts: Array = P.call("actors", b, sw, B.call("tent_progress", b, sw))
	var walkers := 0
	for a_v: Variant in acts:
		if str((a_v as Dictionary)["id"]).contains(".water."):
			walkers += 1
	var first := ((L.get("_donkeys") as Array)[0] as Dictionary)["root"] as Node3D
	var out_m := Vector2(first.position.x, first.position.z).distance_to(hc)
	ok("at 06:04 the water party is on its way: %d walkers, the first donkey %.0f m from the hearth" % [walkers, out_m], walkers == 2 and out_m > 150.0 and int(ls["water_active"]) == 1)
	# the fuel beats
	var F: Dictionary = (b["living"] as Dictionary)["fuel"]
	var fw: Array = L.call("fuel_walkers", b, c, 15.5 * 60.0, int(ta / 1440.0))
	var worst := 0.0
	var stoop := 0
	for f_v: Variant in fw:
		worst = maxf(worst, ((f_v as Dictionary)["pos"] as Vector2).distance_to(hc))
		if str((f_v as Dictionary).get("clip", "")) == "pick_up":
			stoop += 1
	var home: Array = L.call("fuel_walkers", b, c, 17.5 * 60.0 - 0.2, int(ta / 1440.0))
	var near := 0
	for f_v: Variant in home:
		if ((f_v as Dictionary)["pos"] as Vector2).distance_to(hc) < 30.0 and str((f_v as Dictionary).get("clip", "")) == "walk_carry":
			near += 1
	ok("the fuel: %d children out on the pasture at 15:30 (the furthest %.0f m, %d stooping), all back at the hearth carrying by 17:30, none out at noon" % [fw.size(), worst, stoop],
		fw.size() == mini(6, int(F["gatherers"])) and worst < 460.0 and worst > 100.0 and near == fw.size() and (L.call("fuel_walkers", b, c, 720.0, 1) as Array).is_empty())
	# the books, as baked
	var worst_r := 0.0
	for g: String in ((b["living"] as Dictionary)["books"] as Dictionary):
		worst_r = maxf(worst_r, absf(float((((b["living"] as Dictionary)["books"] as Dictionary)[g] as Dictionary)["residual"])))
	ok("the band's books close (the worst residual %.9f over %d goods)" % [worst_r, ((b["living"] as Dictionary)["books"] as Dictionary).size()], worst_r < 1e-6)


func _count_name(n: Node, prefix: String) -> int:
	var c := 1 if str(n.name).begins_with(prefix) and not n.is_queued_for_deletion() else 0
	for ch in n.get_children():
		if not ch.is_queued_for_deletion():
			c += _count_name(ch, prefix)
	return c


func _count_class(n: Node, cls: String) -> int:
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c
