extends SceneTree
## Shot jobs for a look at a town's drawn store pieces (RECONCILE step 2, I4): from inside a store, a shop, a works and an
## open market, looking at the containers the sim counts their room on. Writes the jobs for the town's own --shot-batch.
##   godot --headless --path godot --script res://tests/sim/store_pieces_shots.gd -- --town=erewhon --out=<jobs.json> --png=<dir>
## Then (with the GPU, not headless): godot --path godot res://erewhon.tscn -- --shot-batch=<jobs.json>

var town := "erewhon"
var out := ""
var png_dir := ""
var scene: Node = null
var frames := 0
const SCENES := {"erewhon": "res://erewhon.tscn", "battered_port": "res://battered_port.tscn"}
const KINDS := ["store", "shop", "works", "serai", "market", "harbour", "harbor", "tavern"]


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--town="):
			town = a.trim_prefix("--town=")
		elif a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--png="):
			png_dir = a.trim_prefix("--png=")
	scene = (load(str(SCENES[town])) as PackedScene).instantiate()
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frames += 1
	var sim: Variant = scene.get("sim")
	if sim == null or not (sim as Node).get("places") is Dictionary or ((sim as Node).get("places") as Dictionary).is_empty():
		return frames > 20000
	var places: Dictionary = (sim as Node).get("places")
	# (what the town's interiors drew, where it keeps a count)
	var itr: Variant = scene.get("interiors")
	if itr != null and (itr as Object).get("stats") is Dictionary:
		var ist: Dictionary = (itr as Object).get("stats")
		print("interiors: %d store pieces drawn, %s, missing %s" % [int(ist.get("stores", ist.get("store_pieces", 0))), str(ist.get("error", "no error")), str(ist.get("missing", []))])
	else:
		print("interiors: none built yet")
	# (the drawn store pieces: each multimesh, its count, the first one's place and the mesh's bounds)
	for mmi_v: Variant in scene.find_children("*_s0", "MultiMeshInstance3D", true, false):
		var mmi: MultiMeshInstance3D = mmi_v
		var nm := str(mmi.name)
		if nm.begins_with("generic_") or nm.begins_with("xanadu_trade") or nm.begins_with("xanadu_common"):
			var mm := mmi.multimesh
			print("drawn %s: %d, first at %s, mesh %s, visible %s, layers %d, range %.0f" % [nm, mm.instance_count,
				str(mmi.global_transform * mm.get_instance_transform(0).origin) if mm.instance_count > 0 else "-",
				str(mm.mesh.get_aabb()) if mm.mesh != null else "none", str(mmi.is_visible_in_tree()), mmi.layers, mmi.visibility_range_end])
	var jobs: Array = []
	var seen := {}
	for id: String in places:
		var p: Dictionary = places[id]
		var kind := str(p.get("kind", ""))
		if not kind in KINDS or seen.get(kind, 0) >= 2:
			continue
		var laid: Array = []
		for c_v: Variant in (p.get("containers", []) as Array):
			if bool((c_v as Dictionary).get("laid", (c_v as Dictionary).get("draw", false))):
				laid.append(c_v)
		if laid.size() < 2:
			continue
		seen[kind] = int(seen.get(kind, 0)) + 1
		# the pieces' middle, and an eye in the room: from its lot's middle (or its centre), at least 3.5 m back from the
		# pieces, at standing height above their floor
		var mid := Vector3.ZERO
		for c2_v: Variant in laid:
			var c2: Dictionary = c2_v
			mid += Vector3(float(c2["x"]), float(c2["y"]), float(c2["z"]))
		mid /= float(laid.size())
		var from2: Vector2 = p["centre"]
		if (laid[0] as Dictionary).get("room_c") is Vector2:
			from2 = (laid[0] as Dictionary)["room_c"]
		elif p.get("lot", null) is Dictionary:
			from2 = Vector2(float((p["lot"] as Dictionary)["x"]), float((p["lot"] as Dictionary)["z"]))
		var away := from2 - Vector2(mid.x, mid.z)
		if away.length() < 0.1:
			away = (p["door"] as Vector2) - Vector2(mid.x, mid.z)
		var back := maxf(2.5, away.length()) if (laid[0] as Dictionary).has("room_c") else maxf(3.5, away.length())
		away = away.normalized() if away.length() > 0.1 else Vector2(0, 1)
		var eye := Vector3(mid.x + away.x * back, mid.y + 1.7, mid.z + away.y * back)
		jobs.append({"out": "%s/%s_%s_%s.png" % [png_dir, town, kind, id.replace(":", "_").replace(".", "_")], "wait": 40, "hour": 11.0,
			"eye": [eye.x, eye.y, eye.z], "at": [mid.x, mid.y + 0.4, mid.z], "hide_ui": true})
		# (the floor under the pieces' middle, by a ray down onto whatever collides there)
		var sp := (scene as Node3D).get_world_3d().direct_space_state
		var hit := sp.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(mid.x, mid.y + 3.0, mid.z), Vector3(mid.x, mid.y - 6.0, mid.z)))
		print("%s %s (%s): %d pieces laid at y %.2f, floor hit %s, eye %s" % [kind, id, str(p.get("key", "")), laid.size(), mid.y,
			("%.2f" % (hit["position"] as Vector3).y) if not hit.is_empty() else "none", str(eye)])
		if town == "erewhon" and p.get("lot", null) is Dictionary:
			var XF = load("res://xanadu/xa_furnish.gd")
			var XR = load("res://xanadu/xa_rooms.gd")
			var L: Dictionary = p["lot"]
			var k := str(L.get("key", ""))
			var fr: Array = XF.plan_lot(L)["records"]
			var fm := Vector3.ZERO
			var ys := {}
			for r_v: Variant in fr:
				fm += Vector3(float(r_v["x"]), float(r_v["y"]), float(r_v["z"]))
				ys[snappedf(float(r_v["y_local"]), 0.01)] = true
			if not fr.is_empty():
				fm /= float(fr.size())
			var lt: Dictionary = XF.kit_lighting(str(L.get("kit", "xanadu")), k, int(L.get("v", 0)))
			print("  lot %s kit %s at (%.1f, %.2f, %.1f) ry %.2f w %.1f d %.1f: exact %s walkable %s, %d furniture at %s, floors %s, interiorBox %s" % [k,
				str(L.get("kit", "")), float(L["x"]), float(L.get("y", 0.0)), float(L["z"]), float(L.get("ry", 0.0)), float(L.get("w", 0.0)), float(L.get("d", 0.0)),
				str(XF.EXACT.has(k)), str(XR.walkable(k, int(L.get("v", 0)))), fr.size(), str(fm), str(ys.keys()), str(lt.get("interiorBox", []))])
			for c3_v: Variant in laid.slice(0, 3):
				print("    piece at (%.1f, %.2f, %.1f)" % [float(c3_v["x"]), float(c3_v["y"]), float(c3_v["z"])])
	var f := FileAccess.open(out, FileAccess.WRITE)
	f.store_string(JSON.stringify(jobs, "  "))
	f.close()
	print("wrote %d jobs to %s" % [jobs.size(), out])
	return true
