extends SceneTree
## Qiblai's eight grand chapels, lit (res://grand_chapels.tscn; godot/qiblai/qb_grand_chapels.gd, godot/krator/temple_lights.gd).
## The scene builds from its three exports; every light of the records is a node (less the rooms' bounce, which the interior
## shader's ambience stands for); indoor lights keep to the indoor layer and the sun to layer 1; by day the daylight is in and
## the porch lamps and the beacon are out, by night the reverse, and at noon the Flashing Eye's flash runs the nave; the
## beacon's sweep turns; a building's lights go out together with distance; a walker enters a hall by its door, reaches the
## sanctum's portal, and is stopped by a wall and by a column.
##   godot --headless --path godot --script res://tests/qiblai/grand_chapels_lighting_test.gd

const TempleLights := preload("res://krator/temple_lights.gd")
const QbGrandChapels := preload("res://qiblai/qb_grand_chapels.gd")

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


func _run() -> void:
	var ps: PackedScene = load("res://grand_chapels.tscn")
	var scene: Node = ps.instantiate()
	root.add_child(scene)
	for i in 4:
		await process_frame
	var gc: RefCounted = scene.chapels
	var doc: Dictionary = gc.doc
	var st: Dictionary = gc.stats
	ok("the scene built from its exports", str(st["error"]) == "" and int(st["chapels"]) == (doc["chapels"] as Array).size() and int(st["halls"]) == int(st["chapels"]) and int(st["chapels"]) >= 10, str(st))
	var want_pieces := 0
	var want_lights := 0
	var want_flames := 0
	for c_v: Variant in (doc["chapels"] as Array):
		var c: Dictionary = c_v
		want_pieces += ((c["hall"] as Dictionary)["pieces"] as Array).size()
		want_flames += ((c["lights"] as Dictionary)["flames"] as Array).size()
		for l_v: Variant in ((c["lights"] as Dictionary)["hall"] as Array) + ((c["lights"] as Dictionary)["outside"] as Array):
			if str((l_v as Dictionary)["kind"]) != "bounce":
				want_lights += 1
	ok("every catalog piece of the layouts is placed", int(st["pieces"]) == want_pieces and (st["missing"] as Array).is_empty(), "%d of %d, missing %s" % [int(st["pieces"]), want_pieces, str(st["missing"])])
	ok("every light of the records is a node, and every flame a point", int(st["lights"]) == want_lights and int(st["flames"]) == want_flames, "%d of %d lights, %d of %d flames" % [int(st["lights"]), want_lights, int(st["flames"]), want_flames])
	ok("each hall's inside faces are on the indoor layer", int(st["indoor_tris"]) > 80000, "%d indoor triangles" % int(st["indoor_tris"]))
	ok("the sun keeps to layer 1", scene.sky.sun.light_cull_mask == 1)

	var masks_ok := true
	var shadows_ok := true
	for e_v: Variant in (gc.chapels as Array):
		var e: Dictionary = e_v
		var n_sh := 0
		for l_v: Variant in ((e["rig_hall"] as Dictionary)["lights"] as Array):
			var node: Light3D = (l_v as Dictionary)["node"]
			if node.light_cull_mask != TempleLights.INDOOR_LAYER:
				masks_ok = false
			if node.shadow_enabled:
				n_sh += 1
		if n_sh > 4:
			shadows_ok = false
		for l_v: Variant in ((e["rig_out"] as Dictionary)["lights"] as Array):
			if ((l_v as Dictionary)["node"] as Light3D).light_cull_mask != 1:
				masks_ok = false
	ok("indoor lights shine on the indoor layer only, outside lights on layer 1", masks_ok)
	ok("no hall has more than four lights casting shadows", shadows_ok)

	var crimson: Dictionary = (gc.chapels as Array)[0]
	var gold: Dictionary = (gc.chapels as Array)[2]
	var turq: Dictionary = (gc.chapels as Array)[4]
	var near_c: Vector3 = (crimson["hall"] as Vector3) + Vector3(0.0, 2.0, 0.0)

	# noon
	var s12 := set_hour(scene, 12.0, near_c)
	var shaft: Light3D = (by_kind(crimson["rig_hall"], "shaft")[0] as Dictionary)["node"]
	var flash: Light3D = (by_kind(crimson["rig_hall"], "flash")[0] as Dictionary)["node"]
	var porch: Light3D = (by_kind(crimson["rig_out"], "porch")[0] as Dictionary)["node"]
	var wheel: Light3D = (by_kind(crimson["rig_hall"], "wheel")[0] as Dictionary)["node"]
	ok("noon: the shaft of daylight is on the Eye and the flash runs the nave", shaft.visible and shaft.light_energy > 5.0 and flash.visible and flash.light_energy > 2.0,
		"shaft %.2f, flash %.2f, day %.2f" % [shaft.light_energy, flash.light_energy, float(s12["day"])])
	ok("noon: the porch lamps are out, the lamps inside burn", not porch.visible and wheel.visible and wheel.light_energy > 1.0)
	var glass := by_kind(turq["rig_hall"], "glass")
	set_hour(scene, 12.0, (turq["hall"] as Vector3) + Vector3(0.0, 2.0, 0.0))
	var cols := {}
	for g_v: Variant in glass:
		cols[((g_v as Dictionary)["node"] as Light3D).light_color.to_html(false)] = true
	ok("noon: the Light Wall throws seven colours", glass.size() == 7 and cols.size() == 7 and ((glass[0] as Dictionary)["node"] as Light3D).visible)
	var g0: SpotLight3D = (glass[0] as Dictionary)["node"]
	var dir_noon := -g0.global_transform.basis.z
	set_hour(scene, 16.5, (turq["hall"] as Vector3) + Vector3(0.0, 2.0, 0.0))
	var dir_late := -g0.global_transform.basis.z
	ok("the Light Wall's bands move through the day", dir_noon.distance_to(dir_late) > 0.05, "%.3f" % dir_noon.distance_to(dir_late))

	# three in the afternoon: no flash
	set_hour(scene, 15.0, near_c)
	ok("mid-afternoon: the flash is gone, the shaft still falls", not flash.visible and shaft.visible, "flash %.3f" % flash.light_energy)

	# night
	var s23 := set_hour(scene, 23.0, near_c)
	ok("night: the daylight is out, the porch lamps lit", not shaft.visible and not flash.visible and float(s23["night"]) > 0.9 and porch.visible and porch.light_energy > 0.8,
		"night %.2f, porch %.2f" % [float(s23["night"]), porch.light_energy])
	set_hour(scene, 23.0, (gold["chapel"] as Vector3) + Vector3(0.0, 2.0, 30.0))
	var beacon: Light3D = (by_kind(gold["rig_out"], "beacon")[0] as Dictionary)["node"]
	var sweep: SpotLight3D = (by_kind(gold["rig_out"], "sweep")[0] as Dictionary)["node"]
	var d0 := -sweep.global_transform.basis.z
	scene._update_lights(3.0)
	var d1 := -sweep.global_transform.basis.z
	ok("night: the Beacon's lamp room is lit and its beam turns", beacon.visible and beacon.light_energy > 5.0 and sweep.visible and d0.distance_to(d1) > 0.3, "beacon %.2f, turned %.2f" % [beacon.light_energy, d0.distance_to(d1)])
	var gold_rep: Dictionary = TempleLights.report(gold["rig_hall"])
	ok("the Beacon's hall shows its 365 lamps", int(gold_rep["flames"]) >= 365 and int((gold_rep["counts"] as Dictionary).get("tier", 0)) >= 8, str(gold_rep["counts"]))

	# a flame flickers, an electric lamp is steady
	set_hour(scene, 23.0, near_c)
	var lo := 9e9
	var hi := -9e9
	for i in 40:
		scene._update_lights(0.07)
		lo = minf(lo, wheel.light_energy)
		hi = maxf(hi, wheel.light_energy)
	var saffron: Dictionary = (gc.chapels as Array)[1]
	set_hour(scene, 23.0, (saffron["hall"] as Vector3) + Vector3(0.0, 2.0, 0.0))
	var reading: Light3D = (by_kind(saffron["rig_hall"], "reading")[0] as Dictionary)["node"]
	var r_lo := 9e9
	var r_hi := -9e9
	for i in 40:
		scene._update_lights(0.07)
		r_lo = minf(r_lo, reading.light_energy)
		r_hi = maxf(r_hi, reading.light_energy)
	ok("a butter lamp flickers and an electric reading lamp is steady", hi - lo > 0.05 and r_hi - r_lo < 0.001 and reading.visible, "wheel %.2f..%.2f, reading %.3f..%.3f" % [lo, hi, r_lo, r_hi])
	ok("the Library has a lamp at each of its shelves' stands", by_kind(saffron["rig_hall"], "reading").size() == (((saffron["rec"] as Dictionary)["hall"] as Dictionary)["shelves"] as Array).size())

	# distance: a building's lights go out as one
	set_hour(scene, 23.0, (crimson["hall"] as Vector3) + Vector3(-400.0, 30.0, 0.0))
	var far_on := int((TempleLights.report(crimson["rig_hall"]) as Dictionary)["on"])
	set_hour(scene, 23.0, near_c)
	var near_on := int((TempleLights.report(crimson["rig_hall"]) as Dictionary)["on"])
	ok("far off a hall's lights are out as one, near they burn", far_on == 0 and near_on >= 15, "far %d, near %d" % [far_on, near_on])

	# the Library's shelf under the reader
	var sh0: Dictionary = ((((saffron["rec"] as Dictionary)["hall"] as Dictionary)["shelves"] as Array)[0] as Dictionary)
	var rp: Array = sh0["read"]
	var found: Dictionary = gc.shelf_near((saffron["hall"] as Vector3) + Vector3(float(rp[0]), float(saffron["floor_y"]) + 0.1, float(rp[1])))
	ok("a reader at a shelf of the Library is offered its book", str(found.get("id", "")) == str(sh0["id"]) and str(found.get("title", "")) != "", str(found.get("title", "")))

	# a walker: in by the street door, up the nave to the portal; a wall and a column stop it
	var hall: Dictionary = (crimson["rec"] as Dictionary)["hall"]
	var N: Dictionary = hall["nave"]
	var o: Vector3 = crimson["hall"]
	var w: CharacterBody3D = scene.walker
	scene.walk_mode = false
	w.global_position = o + Vector3(0.0, 0.6, float(N["z1"]) + 4.5)
	await _walk(w, Vector3(0.0, 0.0, -1.0), 150)
	var in_z := w.global_position.z - o.z
	ok("the walker comes in by the street door and up the nave", in_z < float(N["z1"]) - 6.0 and absf(w.global_position.y - float(crimson["floor_y"])) < 0.25, "z %.2f (door %.2f), y %.2f" % [in_z, float(N["z1"]), w.global_position.y])
	await _walk(w, Vector3(0.0, 0.0, -1.0), 260)
	ok("and reaches the sanctum's portal", w.global_position.z - o.z < float(N["z0"]) + 1.0, "z %.2f (portal %.2f)" % [w.global_position.z - o.z, float(N["z0"])])
	w.global_position = o + Vector3(0.0, float(crimson["floor_y"]) + 0.1, (float(N["z0"]) + float(N["z1"])) * 0.5 + 0.9)
	await _walk(w, Vector3(1.0, 0.0, 0.0), 300)
	ok("a wall stops the walker", w.global_position.x - o.x < float(N["x1"]) + 0.05, "x %.2f (wall %.2f)" % [w.global_position.x - o.x, float(N["x1"])])
	var col: Array = []
	for c_v: Variant in (hall["cols"] as Array):
		if float((c_v as Array)[1]) > float(N["z0"]) and float((c_v as Array)[0]) > 0.0:
			col = c_v
			break
	w.global_position = o + Vector3(float(col[0]), float(crimson["floor_y"]) + 0.1, float(col[1]) + 3.0)
	await _walk(w, Vector3(0.0, 0.0, -1.0), 200)
	ok("a column stops the walker", w.global_position.z - o.z > float(col[1]) + float(col[2]), "z %.2f (column %.2f)" % [w.global_position.z - o.z, float(col[1])])

	# the Grand Library of Longsong: up the flight to the gallery, along the walk, and a book at an upper shelf
	var lib: Dictionary = {}
	var gjar: Dictionary = {}
	for e_v: Variant in (gc.chapels as Array):
		if str((e_v as Dictionary)["order"]) == "library":
			lib = e_v
		elif str((e_v as Dictionary)["order"]) == "gjar":
			gjar = e_v
	ok("the Order's two houses stand in the row", not lib.is_empty() and not gjar.is_empty())
	var lh: Dictionary = (lib["rec"] as Dictionary)["hall"]
	var lib_o: Vector3 = lib["hall"]
	var stair: Array = (lh["stairs"] as Array)[1]
	var walk: Array = (lh["walks"] as Array)[1]
	var gy := float(lib["floor_y"]) + float(walk[2])
	w.global_position = lib_o + Vector3((float(stair[0]) + float(stair[1])) * 0.5, float(lib["floor_y"]) + 0.15, float(stair[2]) - 0.8)
	await _walk(w, Vector3(0.0, 0.0, 1.0), 170)
	ok("the walker climbs the library's flight to the gallery", absf(w.global_position.y - gy) < 0.3 and w.global_position.z - lib_o.z > float(stair[3]), "y %.2f (gallery %.2f), z %.2f" % [w.global_position.y, gy, w.global_position.z - lib_o.z])
	await _walk(w, Vector3(-1.0, 0.0, 0.0), 120)
	ok("the gallery's rail keeps the walker on the walk", absf(w.global_position.y - gy) < 0.3 and w.global_position.x - lib_o.x >= float(walk[0]) - 0.1, "x %.2f (rail %.2f), y %.2f" % [w.global_position.x - lib_o.x, float(walk[0]), w.global_position.y])
	var up_shelf: Dictionary = {}
	for s_v: Variant in (lh["shelves"] as Array):
		if float((s_v as Dictionary).get("y", 0.0)) > 1.0 and float(((s_v as Dictionary)["read"] as Array)[0]) > 0.0:
			up_shelf = s_v
			break
	var urd: Array = up_shelf["read"]
	var at_up: Dictionary = gc.shelf_near(lib_o + Vector3(float(urd[0]), gy + 0.1, float(urd[1])))
	var under: Dictionary = gc.shelf_near(lib_o + Vector3(float(urd[0]), float(lib["floor_y"]) + 0.1, float(urd[1])))
	ok("a reader on the gallery is offered the upper shelf's book, and one below it is not", str(at_up.get("id", "")) == str(up_shelf["id"]) and str(under.get("id", "")) != str(up_shelf["id"]), str(at_up.get("title", "")))
	set_hour(scene, 23.0, (gjar["hall"] as Vector3) + Vector3(0.0, 2.0, 0.0))
	ok("the Gjar chapterhouse: a lamp at each of the eight watch desks, its lookout lit by night", by_kind(gjar["rig_hall"], "reading").size() == 8 and by_kind(gjar["rig_out"], "crown").size() == 1 and ((by_kind(gjar["rig_out"], "crown")[0] as Dictionary)["node"] as Light3D).visible)

	print("grand_chapels_lighting_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _walk(w: CharacterBody3D, dir: Vector3, frames: int) -> void:
	var vy := 0.0
	for i in frames:
		await physics_frame
		vy = -0.5 if w.is_on_floor() else maxf(vy - 20.0 / 60.0, -30.0)
		w.velocity = Vector3(dir.x * 5.0, vy, dir.z * 5.0)
		w.move_and_slide()
