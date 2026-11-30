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

	func height_at(x: float, z: float) -> float:
		return 200.0 + 8.0 * sin(x * 0.0011) + 6.0 * cos(z * 0.0009)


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
	ok("no English Label3D in the bands", _count_class(B, "Label3D") == 0)
	print("bands_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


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
