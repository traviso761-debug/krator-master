extends SceneTree
## The Eastern Highlands open world, headless (ehighlands_open.gd on krator/eh_region_ground.gd):
##   & <godot> --headless --path godot --script res://tests/ehighlands_open_test.gd
## The region bake is present; the scene loads with the rings round the start built; the ground at Guari's seat is Guari's own;
## the ground is settlement-grade far from any town (the 4 m ring built, the blocks' relief, the climate channels); the towns are
## real (Guari's laid town, and Qoripata mounted when the eye goes there), not boxes; the trails, apachetas and megaliths stand;
## the sward and the puna's plants grow round the eye far out on the blocks; the walker stands on the ground; no text in the
## world. PASS or FAIL per check; any FAIL exits 1.

const REQUIRED := ["res://data/ehighlands-ground/index.json", "res://data/ehighlands-ground/wide_h.u16", "res://data/ehighlands-ground/trails.json",
	"res://ehighlands.tscn", "res://data/guari/ground.json", "res://data/qoripata/qoripata-laid.json"]

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var phase := 0
var wait := 0
var t_load := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("the region bake and the scene are present (python biomes/ehighlands/tools/bake_region_ground.py; bake_region_trails.py)", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	var t0 := Time.get_ticks_msec()
	scene = (load("res://ehighlands.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)
	t_load = Time.get_ticks_msec() - t0
	print("scene ready in %d ms" % t_load)


func _count(n: Node, out: Dictionary) -> void:
	if n is Label3D:
		out["labels"] = int(out.get("labels", 0)) + 1
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		out["concave"] = int(out.get("concave", 0)) + 1
	if n is MeshInstance3D and (n as MeshInstance3D).mesh is BoxMesh:
		out["boxes"] = int(out.get("boxes", 0)) + 1
	for c in n.get_children():
		_count(c, out)


func _process(_dt: float) -> bool:
	frame += 1
	if scene == null:
		return false
	var region: RefCounted = scene.get("region")
	if phase == 0 and frame == 4:
		var st: Dictionary = region.get("stats")
		ok("the rings round the start are built before the first frame (%d ms load)" % t_load, bool(region.call("is_settled")) and int(st.get("ground_chunks", 0)) >= 400,
			"%d chunks, %d tris, settled in %s ms" % [int(st.get("ground_chunks", 0)), int(st.get("ground_tris", 0)), str((scene.get("metrics") as Dictionary).get("ground_settle_ms", -1))])
		var gu_h: float = scene.call("height_at", 0.0, 0.0)
		ok("the ground at Guari's seat is Guari's own (3,503.4 m)", absf(gu_h - 3503.44) < 0.05, "%.2f m" % gu_h)
		ok("Guari's laid town is built (not a box)", bool((scene.get("metrics") as Dictionary).get("town_loaded", false)))
		var gsim: Node = scene.get("sim")
		var gkm: RefCounted = gsim.get("kmoney") if gsim != null else null
		var glr: Dictionary = gsim.call("get_ledger_report") if gsim != null else {}
		var gma: Array = (gkm.call("check") as Array) if gkm != null else ["no_kmoney"]
		var gcits: Array = (gsim.get("citizens") as Array) if gsim != null else []
		var gwho0: Dictionary = gsim.call("person", 0) if (gsim != null and gsim.has_method("person") and gcits.size() > 0) else (gcits[0] as Dictionary if gcits.size() > 0 and gcits[0] is Dictionary else {})
		var gcult := str(gwho0.get("culture", gwho0.get("people", "")))
		ok("Guari's full embodied KTown* sim is mounted on ehighlands.tscn (>= 600 Tiguantin citizens, khipu_tribute KMoney & balanced ledger)",
			gsim != null and gcits.size() >= 600 and bool(glr.get("ok", false)) and gma.is_empty() and (gcult == "" or gcult in ["tiguantin", "izani", "guari"]),
			"cits=%d cult=%s ledger_ok=%s money_bad=%s" % [gcits.size(), gcult, str(glr.get("ok", false)), str(gma)])
		var tr: Node = scene.get("trails")
		var ts: Dictionary = tr.get("stats") if tr != null else {}
		ok("the region's trails, apachetas and megaliths are loaded", int(ts.get("trails", 0)) >= 5 and int(ts.get("cairns_total", 0)) >= 50 and int(ts.get("megaliths_total", 0)) >= 1,
			"trails %d (%d pieces), cairns %d, megaliths %d" % [int(ts.get("trails", 0)), int(ts.get("pieces_total", 0)), int(ts.get("cairns_total", 0)), int(ts.get("megaliths_total", 0))])
		var cnt := {}
		_count(scene, cnt)
		ok("no text in the world and no trimesh colliders", int(cnt.get("labels", 0)) == 0 and int(cnt.get("concave", 0)) == 0, str(cnt))
		# the walker
		var w: CharacterBody3D = scene.get("walker")
		ok("the walker stands on the ground at the start", w != null and absf(w.global_position.y - gu_h) < 3.0, "walker y %.2f, ground %.2f" % [w.global_position.y if w != null else -1.0, gu_h])
		# far out on the blocks, 60 km from any town
		var cam: Camera3D = scene.get("cam")
		var fp: Vector2 = scene.call("flat_near", 90000.0, -90000.0, 600.0)
		scene.set("walk_mode", false)
		cam.global_position = Vector3(fp.x, float(scene.call("height_at", fp.x, fp.y)) + 1.7, fp.y)
		scene.call("_settle_ground", cam.global_position)
		var gr: Node = scene.get("grass")
		if gr != null:
			gr.call("rebuild_now", cam.global_position)
		phase = 1
		wait = 0
	elif phase == 1:
		wait += 1
		if wait < 240:
			return false
		var cam2: Camera3D = scene.get("cam")
		var cp := cam2.global_position
		# the 4 m ring is under the eye: the region's own detail (the rubble the 16 m grid cannot hold) varies between 4 m samples
		var h0: float = region.call("level_h", cp.x, cp.z, 0)
		var h4: float = region.call("level_h", cp.x + 4.0, cp.z, 0)
		var h2: float = region.call("level_h", cp.x + 2.0, cp.z, 0)
		ok("far from any town the ground is the settlement-grade 4 m ring (sub-16 m detail present)", absf(h2 - (h0 + h4) * 0.5) > 0.0005 or absf(h4 - h0) > 0.01, "h %.3f %.3f %.3f" % [h0, h2, h4])
		var relief := 0.0
		for k in range(60):
			relief = maxf(relief, absf(float(scene.call("height_at", cp.x + k * 50.0, cp.z)) - h0))
		ok("the megabreccia's relief stands round it (3 km transect)", relief > 40.0, "%.0f m" % relief)
		var cl: Vector3 = region.call("clim_at", cp.x, cp.z)
		ok("the climate and rock channels are baked there", cl.x > 0.0 and cl.z >= 0.0, str(cl))
		var grass: Node = scene.get("grass")
		var gc: Dictionary = grass.get("last_counts") if grass != null else {}
		ok("the sward grows round the eye out on the blocks", int(gc.get("near", 0)) + int(gc.get("mid", 0)) > 500, str(gc))
		var desert: Node = scene.get("desert")
		ok("the puna's plants and stones stand round the eye", desert != null and desert.get_child_count() > 0)
		# to Qoripata: its real town mounts
		var qs: Dictionary = scene.call("_site_record", "qoripata")
		cam2.global_position = Vector3(float(qs["x"]) + 300.0, float(scene.call("height_at", float(qs["x"]), float(qs["z"]))) + 120.0, float(qs["z"]) + 300.0)
		scene.call("_settle_ground", cam2.global_position)
		phase = 2
		wait = 0
	elif phase == 2:
		wait += 1
		var tq: Variant = (scene.get("towns") as Dictionary).get("qoripata")
		# the town builds on a worker now: wait for it to land in the tree (up to ~60 s)
		if wait < 30 or (wait < 3600 and (tq == null or int((tq as Dictionary).get("state", 0)) != 1)):
			return false
		var towns: Dictionary = scene.get("towns")
		var q: Variant = towns.get("qoripata")
		var qn: Node = (q as Dictionary)["node"] if q != null else null
		var meshes := 0
		if qn != null:
			for c in qn.find_children("*", "MeshInstance3D", true, false):
				meshes += 1
		ok("Qoripata's real town mounts when the eye comes to it", qn != null and meshes > 20, "%d mesh nodes" % meshes)
		var tr2: Node = scene.get("trails")
		ok("trail pieces are built round the eye there", int((tr2.get("stats") as Dictionary).get("pieces_built", 0)) > 0, str((tr2.get("stats") as Dictionary).get("pieces_built", 0)))
		print("ehighlands_open_test: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	if frame > 20000:
		print("FAIL timed out in phase %d" % phase)
		quit(1)
		return true
	return false
