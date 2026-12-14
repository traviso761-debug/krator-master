extends SceneTree
## The guild halls and mercenary halls, lit (res://guild_halls.tscn; godot/halls/guild_halls_builder.gd; core/modhouse/
## PLAN-GUILD-AND-MERCENARY-HALLS.md step H5). The scene builds from its exports: every view of halls.json a proto of its kit's
## pack, every catalog piece of the cuts placed, every light of the records a node and every flame a point; the lamps and
## hearths of a cut shine on layer 1 (open to the sky) and burn day and night, a body's gate lanterns only by night; a building's
## lights go out together with distance; the three streets do not overlap; a walker goes through a body's gate into its yard and
## is stopped by a range, and stands on an upper cut's floor.
##   godot --headless --path godot --script res://tests/halls/guild_halls_test.gd

var fails := 0
var passes := 0


func ok(label: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


func set_hour(scene: Node, h: float, cam_at: Vector3) -> Dictionary:
	scene.sky.hour = h
	scene.sky._update()
	scene.walk_mode = false
	scene.cam.global_position = cam_at
	scene._update_lights(0.05)
	return scene.light_state


func by_kind(rig: Dictionary, kind: String) -> Array:
	var out: Array = []
	for e_v: Variant in (rig["lights"] as Array):
		if str((e_v as Dictionary)["kind"]) == kind:
			out.append(e_v)
	return out


func view_of(h: Dictionary, cut: String) -> Dictionary:
	for v_v: Variant in (h["views"] as Array):
		var v: Dictionary = v_v
		if (v["cut"] == null and cut == "") or (v["cut"] != null and str(v["cut"]) == cut):
			return v
	return {}


## a walker from `from` toward `to` for at most `secs`, a physics frame a step: where it ends
func walk(scene: Node, from: Vector3, to: Vector3, secs: float) -> Vector3:
	var w: CharacterBody3D = scene.walker
	scene.walk_mode = false
	w.global_position = from
	w.velocity = Vector3.ZERO
	var dir := Vector3(to.x - from.x, 0.0, to.z - from.z).normalized()
	var vy := 0.0
	for i in int(secs * 60.0):
		await physics_frame
		vy = -0.5 if w.is_on_floor() else maxf(vy - 20.0 / 60.0, -30.0)
		w.velocity = Vector3(dir.x * 4.0, vy, dir.z * 4.0)
		w.move_and_slide()
		if Vector2(w.global_position.x - to.x, w.global_position.z - to.z).length() < 0.4:
			break
	return w.global_position


func _run() -> void:
	var ps: PackedScene = load("res://guild_halls.tscn")
	var scene: Node = ps.instantiate()
	root.add_child(scene)
	for i in 4:
		await process_frame
	var gh: RefCounted = scene.halls
	var doc: Dictionary = gh.doc
	var st: Dictionary = gh.stats
	var n_views := 0
	var want_pieces := 0
	var want_lights := 0
	var want_flames := 0
	for h_v: Variant in (doc["halls"] as Array):
		for v_v: Variant in ((h_v as Dictionary)["views"] as Array):
			var v: Dictionary = v_v
			n_views += 1
			want_pieces += (v["pieces"] as Array).size()
			want_flames += ((v["lights"] as Dictionary)["flames"] as Array).size()
			want_lights += ((v["lights"] as Dictionary)["hall"] as Array).size() + ((v["lights"] as Dictionary)["outside"] as Array).size()
	ok("the scene built from its exports", str(st["error"]) == "" and int(st["halls"]) == (doc["halls"] as Array).size() and int(st["halls"]) >= 13, str(st["error"]) + " %d halls" % int(st["halls"]))
	ok("every view is a proto of its kit's pack", int(st["protos"]) == n_views and int(st["views"]) == n_views and (st["missing_protos"] as Array).is_empty(),
		"%d of %d, missing %s" % [int(st["protos"]), n_views, str(st["missing_protos"])])
	var kits := {}
	for h_v: Variant in (gh.halls as Array):
		kits[str((h_v as Dictionary)["kit"])] = true
	ok("the three kits stand: Xanadu, the Iziz Vernacular, the Republic", kits.has("xanadu-halls") and kits.has("iziz-halls") and kits.has("republic-halls"))
	ok("every catalog piece of the cuts is placed", int(st["pieces"]) == want_pieces and want_pieces > 100 and (st["missing"] as Array).is_empty(),
		"%d of %d, missing %s" % [int(st["pieces"]), want_pieces, str(st["missing"])])
	ok("every light of the records is a node, and every flame a point", int(st["lights"]) == want_lights and int(st["flames"]) == want_flames and want_lights > 200,
		"%d of %d lights, %d of %d flames" % [int(st["lights"]), want_lights, int(st["flames"]), want_flames])
	var masks_ok := true
	for h_v: Variant in (gh.halls as Array):
		for v_v: Variant in ((h_v as Dictionary)["views"] as Array):
			for l_v: Variant in (((v_v as Dictionary)["rig"] as Dictionary)["lights"] as Array):
				if ((l_v as Dictionary)["node"] as Light3D).light_cull_mask != 1:
					masks_ok = false
	ok("every lamp of a cut and every lantern shines on layer 1, as the sun does", masks_ok and scene.sky.sun.light_cull_mask & 1 == 1)

	# the streets: no two views overlap, and every gate is on its street's line
	var boxes: Array = []
	var gates_ok := true
	for h_v: Variant in (gh.halls as Array):
		var h: Dictionary = h_v
		var b: Array = (h["rec"] as Dictionary)["bounds"]
		var sz: float = float(((gh.streets as Array)[int(h["street"])] as Dictionary)["z"])
		for v_v: Variant in (h["views"] as Array):
			var o: Vector3 = (v_v as Dictionary)["origin"]
			boxes.append(Rect2(o.x + float(b[0]), o.z + float(b[2]), float(b[1]) - float(b[0]), float(b[3]) - float(b[2])))
			if absf(o.z + float(b[3]) - sz) > 0.01:
				gates_ok = false
	var overlaps := 0
	for i in boxes.size():
		for j in range(i + 1, boxes.size()):
			if (boxes[i] as Rect2).intersects(boxes[j] as Rect2):
				overlaps += 1
	ok("no two halls' views overlap, and each hall's front is on its street", overlaps == 0 and gates_ok, "%d overlaps" % overlaps)

	# the lights by the hour
	var forge: Dictionary = gh.find("forgemasters")
	var fg: Dictionary = view_of(forge, "ground")
	var fb: Dictionary = view_of(forge, "")
	var near_f: Vector3 = (fg["origin"] as Vector3) + Vector3(0.0, 6.0, 0.0)
	set_hour(scene, 12.0, near_f)
	var hearths := by_kind(fg["rig"], "hearth")
	var lamps := by_kind(fg["rig"], "lamp")
	var porch: Array = by_kind(fb["rig"], "porch")
	ok("the Forgemasters' ground storey has its forges' hearths and its lamps", hearths.size() >= 4 and lamps.size() >= 3, "%d hearths, %d lamps" % [hearths.size(), lamps.size()])
	ok("noon: the hearths and lamps of a cut burn, the gate lanterns are out", ((hearths[0] as Dictionary)["node"] as Light3D).visible and ((lamps[0] as Dictionary)["node"] as Light3D).visible
		and ((lamps[0] as Dictionary)["node"] as Light3D).light_energy > 0.3 and porch.size() == 2 and not ((porch[0] as Dictionary)["node"] as Light3D).visible)
	set_hour(scene, 22.0, near_f)
	ok("night: the gate lanterns burn", ((porch[0] as Dictionary)["node"] as Light3D).visible and ((porch[1] as Dictionary)["node"] as Light3D).light_energy > 0.3,
		"%.2f" % ((porch[0] as Dictionary)["node"] as Light3D).light_energy)
	var e_hearth: float = ((hearths[0] as Dictionary)["node"] as Light3D).light_energy
	scene._update_lights(0.37)
	ok("a hearth flickers", absf(((hearths[0] as Dictionary)["node"] as Light3D).light_energy - e_hearth) > 0.001)
	var far: Vector3 = near_f + Vector3(0.0, 0.0, 600.0)
	set_hour(scene, 22.0, far)
	ok("a building's lights go out together with distance", not ((lamps[0] as Dictionary)["node"] as Light3D).visible and not ((porch[0] as Dictionary)["node"] as Light3D).visible)

	# a walker: in by a body's gate, stopped by a range; on an upper cut's floor
	var gold: Dictionary = gh.find("goldsmiths")
	var gv: Dictionary = view_of(gold, "")
	var rec: Dictionary = gold["rec"]
	var g: Dictionary = rec["gate"]
	var o: Vector3 = gv["origin"]
	var gx := o.x + (float(g["x0"]) + float(g["x1"])) * 0.5
	var court_z := o.z + (float(rec["bounds"][2]) + float(rec["bounds"][3])) * 0.5
	var p: Vector3 = await walk(scene, Vector3(gx, 0.3, o.z + float(g["z"]) + 3.0), Vector3(gx, 0.3, court_z), 14.0)
	ok("a walker goes through the Goldsmiths' gate into the court", p.z < o.z + float(g["z"]) - 9.0, "stopped at z %.1f, gate at %.1f" % [p.z, o.z + float(g["z"])])
	var side: Dictionary = {}
	for r_v: Variant in (rec["ranges"] as Array):
		if str((r_v as Dictionary)["id"]) == "left":
			side = r_v
	if not side.is_empty():
		var sz := o.z + (float(side["z0"]) + float(side["z1"])) * 0.5
		var q: Vector3 = await walk(scene, Vector3(gx, 0.3, sz), Vector3(o.x + float(side["x0"]) - 4.0, 0.3, sz), 10.0)
		ok("a walker in the court is stopped by a range", q.x > o.x + float(side["x1"]) - 0.6, "x %.2f, the range's face %.2f" % [q.x, o.x + float(side["x1"])])
	var gu: Dictionary = view_of(gold, "upper")
	var r0: Dictionary = (rec["ranges"] as Array)[0]
	var uo: Vector3 = gu["origin"]
	var w: CharacterBody3D = scene.walker
	w.global_position = uo + Vector3((float(r0["x0"]) + float(r0["x1"])) * 0.5, float(r0["h0"]) + 1.2, (float(r0["z0"]) + float(r0["z1"])) * 0.5)
	w.velocity = Vector3.ZERO
	for i in 90:
		await physics_frame
		w.velocity = Vector3(0.0, -4.0, 0.0)
		w.move_and_slide()
	ok("a walker stands on the upper cut's floor", absf(w.global_position.y - (uo.y + float(r0["h0"]))) < 0.6 and w.is_on_floor(),
		"y %.2f, floor %.2f" % [w.global_position.y, float(r0["h0"])])

	print("guild_halls_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
