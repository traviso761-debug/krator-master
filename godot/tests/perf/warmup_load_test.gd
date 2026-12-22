# The shader warm-up's walk and registry (krator/kwarmup.gd) and the loader's threaded read (krator/scene_loader.gd).
# Headless: nothing is drawn and no pipeline is compiled here; what is checked is which materials and keys the walk
# finds, that the registry skips what it holds, that a threaded read ends with progress 1.0, and that a read that cannot
# work is reported and not waited on. The pipeline counts themselves are a GPU matter (tests/perf/road_perf.gd).
#   godot --headless --path godot -s res://tests/perf/warmup_load_test.gd      exits 0 when every check passes
extends SceneTree

const KWarmup := preload("res://krator/kwarmup.gd")
const SceneLoader := preload("res://krator/scene_loader.gd")

const TINY := "user://warmup_load_test_tiny.tscn"
const TINY2 := "user://warmup_load_test_tiny2.tscn"
const MISSING := "user://warmup_load_test_missing.tscn"
const WATCHDOG_MS := 90000

var passes := 0
var fails := 0
var finished_run := false
var t_start := 0


func ok(c: bool, m: String) -> void:
	print(("ok   " if c else "FAIL ") + m)
	if c:
		passes += 1
	else:
		fails += 1


func _initialize() -> void:
	t_start = Time.get_ticks_msec()
	_run()


func _process(_dt: float) -> bool:
	if not finished_run and Time.get_ticks_msec() - t_start > WATCHDOG_MS:
		ok(false, "the run ended inside %d s (a wait that never returned)" % int(WATCHDOG_MS / 1000.0))
		finished_run = true
	if finished_run:
		print("RESULT pass=%d fail=%d" % [passes, fails])
		quit(1 if fails > 0 else 0)
	return false


func _mi(parent: Node, nm: String, mesh: Mesh, override: Material = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = override
	parent.add_child(mi)
	return mi


func _std(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m


func _job_keys(jobs: Array) -> int:
	var n := 0
	for j: Variant in jobs:
		n += ((j as Dictionary)["keys"] as Array).size()
	return n


func _run() -> void:
	# ---- a small built place: seven materials, two of them met twice, one mesh with none
	var scene := Node3D.new()
	scene.name = "Place"
	root.add_child(scene)
	var mat_a := _std(Color.RED)
	var mat_b := _std(Color.GREEN)
	var mat_c := _std(Color.BLUE)
	var mat_d := _std(Color.WHITE)
	var box := BoxMesh.new()
	box.material = mat_a
	_mi(scene, "A1", box)
	_mi(scene, "A2", box)                                    # the same mesh and material again
	_mi(scene, "B", KWarmup.proxy_mesh(), mat_b)             # an override on an ArrayMesh
	_mi(scene, "ASphere", SphereMesh.new(), mat_a)           # the same material on another layout
	_mi(scene, "Bare", CylinderMesh.new())                   # no material at all
	var box_c := BoxMesh.new()
	box_c.material = mat_c
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = box_c
	mm.instance_count = 4
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Crowd"
	mmi.multimesh = mm
	scene.add_child(mmi)
	var proc := ParticleProcessMaterial.new()
	var quad := QuadMesh.new()
	quad.material = mat_d
	var gp := GPUParticles3D.new()
	gp.name = "Smoke"
	gp.process_material = proc
	gp.draw_pass_1 = quad
	gp.emitting = false
	scene.add_child(gp)
	var sh := Shader.new()
	sh.code = "shader_type spatial;\nvoid fragment() { ALBEDO = vec3(0.5); }\n"
	var sm1 := ShaderMaterial.new()
	sm1.shader = sh
	var sm2 := ShaderMaterial.new()
	sm2.shader = sh
	var grp := Node3D.new()
	grp.name = "Group"
	scene.add_child(grp)
	_mi(grp, "S1", KWarmup.proxy_mesh(), sm1)
	_mi(grp, "S2", KWarmup.proxy_mesh(), sm2)                # another material, the same shader and layout

	var c := KWarmup.collect(scene)
	var want_ids := [mat_a, mat_b, mat_c, mat_d, proc, sm1, sm2]
	var all_in := true
	for m: Variant in want_ids:
		all_in = all_in and c.materials.has((m as Material).get_instance_id())
	ok(c.materials.size() == 7 and all_in, "the walk lists the place's seven materials, each once (%d listed)" % c.materials.size())
	ok(c.entries.size() == 7 and c.jobs.size() == 6 and _job_keys(c.jobs) == c.entries.size(),
		"seven keys in six draws, no key in two draws (%d keys, %d draws, %d keys over the draws)" % [c.entries.size(), c.jobs.size(), _job_keys(c.jobs)])
	ok(int(c.stats["shared"]) == 2 and int(c.stats["no_material"]) == 1,
		"negative: the repeated box and the second material of one shader add no draw; the bare mesh is counted, not drawn (shared %d, bare %d)" % [int(c.stats["shared"]), int(c.stats["no_material"])])
	var has_mm := false
	var part_keys := 0
	for j: Variant in c.jobs:
		var jd := j as Dictionary
		if int(jd.get("variant", 0)) & KWarmup.V_MULTIMESH and jd["mesh"] == box_c:
			has_mm = true
		if str(jd["kind"]) == "particles":
			part_keys = (jd["keys"] as Array).size()
	ok(has_mm and c.entries.has(KWarmup.key_of(mat_c, "BoxMesh", KWarmup.V_MULTIMESH)) and not c.entries.has(KWarmup.key_of(mat_c, "BoxMesh", 0)),
		"the MultiMesh's material is filed as a MultiMesh draw, not as a plain one")
	ok(part_keys == 2 and c.entries.has(KWarmup.key_of(proc, "process", KWarmup.V_PROCESS)) and c.entries.has(KWarmup.key_of(mat_d, "QuadMesh", KWarmup.V_PARTICLES)),
		"the particle system brings its process material and its draw material in one draw (%d keys)" % part_keys)

	# a duplicate reference must change nothing; a skinned use of a known material is a new key
	_mi(scene, "A3", box)
	var c_dup := KWarmup.collect(scene)
	ok(c_dup.materials.size() == 7 and c_dup.entries.size() == 7 and c_dup.jobs.size() == 6 and int(c_dup.stats["shared"]) == 3,
		"negative: a third instance of the box adds no material, key or draw")
	var sk := Skeleton3D.new()
	sk.name = "Rig"
	sk.add_bone("hip")
	scene.add_child(sk)
	var skin := Skin.new()
	skin.add_bind(0, Transform3D.IDENTITY)
	var smi := _mi(sk, "Body", box)
	smi.skin = skin
	var c_sk := KWarmup.collect(scene)
	ok(c_sk.materials.size() == 7 and c_sk.entries.size() == 8 and c_sk.entries.has(KWarmup.key_of(mat_a, "BoxMesh", KWarmup.V_SKINNED)),
		"the box's material on a skinned instance is one more key and no more materials (%d keys)" % c_sk.entries.size())

	# ---- a node freed under the walk
	var mat_v := _std(Color.BLACK)
	var victim := _mi(scene, "Victim", SphereMesh.new(), mat_v)
	var walk = KWarmup.Collector.new()
	walk.add_root(scene)
	var over: bool = walk.step(1)                            # the root is read, its children are waiting
	victim.free()
	var guard := 0
	while not over and guard < 1000:
		over = walk.step(3)
		guard += 1
	walk.finish()
	ok(over and int(walk.stats["freed"]) == 1 and not walk.materials.has(mat_v.get_instance_id()) and walk.entries.size() == 8,
		"negative: a node freed between two steps of the walk is passed over, the rest is still found (freed %d, keys %d)" % [int(walk.stats["freed"]), walk.entries.size()])

	# ---- explicit items: a material alone, and a scene that is instanced, walked and freed
	var mat_x := _std(Color.YELLOW)
	var mat_p := _std(Color.PURPLE)
	var fx := Node3D.new()
	var fx_mi := _mi(fx, "Spark", SphereMesh.new(), mat_p)
	fx_mi.owner = fx
	var fx_scene := PackedScene.new()
	fx_scene.pack(fx)
	fx.free()
	var c_it := KWarmup.collect(null, [mat_x, [fx_scene]])
	ok(c_it.materials.size() == 2 and c_it.materials.has(mat_x.get_instance_id()) and c_it.materials.has(mat_p.get_instance_id()) and c_it.jobs.size() == 2 and c_it._temp.is_empty(),
		"a material given alone and a scene given packed are both listed (%d materials, %d draws)" % [c_it.materials.size(), c_it.jobs.size()])

	# ---- the pass itself, headless: nothing drawn, the registry filled, a second pass all skipped
	KWarmup.registry_clear()
	var seen: Array = []
	var w1: Node = KWarmup.warm(root, scene, {"per_frame": 2, "on_progress": func(f: float, _l: String) -> void: seen.append(f)})
	var r1: Dictionary = await w1.finished
	ok(not bool(r1["draw"]) and int(r1["jobs"]) == 7 and int(r1["skipped"]) == 0 and int(r1["drawn"]) == 0 and KWarmup.registry_size() == 8,
		"headless the pass walks and files its eight keys and draws nothing (draws %d, skipped %d, drawn %d, registry %d)" % [int(r1["jobs"]), int(r1["skipped"]), int(r1["drawn"]), KWarmup.registry_size()])
	var mono := true
	for i: int in range(1, seen.size()):
		mono = mono and float(seen[i]) >= float(seen[i - 1])
	ok(seen.size() >= 4 and mono and float(seen[-1]) == 1.0 and float(seen[0]) < 1.0, "progress climbs over the frames to 1.0 (%d reports, 7 draws at 2 a frame)" % seen.size())
	await process_frame
	await process_frame
	ok(not is_instance_valid(w1) and root.find_child("KWarmup*", true, false) == null, "the pass leaves no node behind")
	var w2: Node = KWarmup.warm(root, scene)
	var r2: Dictionary = await w2.finished
	ok(int(r2["jobs"]) == 7 and int(r2["skipped"]) == 7 and KWarmup.registry_size() == 8, "a second pass over the same place skips all seven draws (%d skipped)" % int(r2["skipped"]))
	_mi(scene, "New", SphereMesh.new(), _std(Color.ORANGE))
	var w3: Node = KWarmup.warm(root, scene)
	var r3: Dictionary = await w3.finished
	ok(int(r3["jobs"]) == 8 and int(r3["skipped"]) == 7 and KWarmup.registry_size() == 9 and KWarmup.pending(KWarmup.collect(scene).jobs).is_empty(),
		"negative: one new material is the one draw not skipped (%d of %d skipped)" % [int(r3["skipped"]), int(r3["jobs"])])

	# ---- the loader's threaded read
	for p: String in [TINY, TINY2]:
		var tiny := Node3D.new()
		tiny.name = "Tiny"
		var child := _mi(tiny, "Box", BoxMesh.new())
		child.owner = tiny
		var packed := PackedScene.new()
		packed.pack(tiny)
		tiny.free()
		var err := ResourceSaver.save(packed, p)
		if err != OK:
			ok(false, "the test's scene is saved at %s (%s)" % [p, error_string(err)])
	var prog: Array = []
	var got: Dictionary = await SceneLoader.load_threaded(self, TINY, "PackedScene", func(f: float) -> void: prog.append(f))
	var ps := got["res"] as PackedScene
	var inst: Node = ps.instantiate() if ps != null else null
	ok(ps != null and bool(got["threaded"]) and not bool(got["fallback"]) and str(got["error"]) == "" and inst != null and inst.get_child_count() == 1,
		"a scene under user:// is read on the loading thread (threaded %s, fallback %s, %d ms)" % [str(got["threaded"]), str(got["fallback"]), int(got["ms"])])
	if inst != null:
		inst.free()
	var pmono := true
	for i: int in range(1, prog.size()):
		pmono = pmono and float(prog[i]) >= float(prog[i - 1])
	ok(not prog.is_empty() and pmono and float(prog[-1]) == 1.0 and float(got["progress"]) == 1.0, "its progress never falls and ends at 1.0 (%d reports)" % prog.size())

	print("     (the engine errors below, if any, are the missing file being asked for)")
	var prog_m: Array = []
	var t_m := Time.get_ticks_msec()
	var miss: Dictionary = await SceneLoader.load_threaded(self, MISSING, "PackedScene", func(f: float) -> void: prog_m.append(f))
	var ms_m := Time.get_ticks_msec() - t_m
	ok(miss["res"] == null and bool(miss["fallback"]) and not bool(miss["threaded"]) and str(miss["error"]) != "" and ms_m < 10000 and not prog_m.has(1.0),
		"negative: a missing scene takes the fallback and comes back as an error, not a hang (%d ms: %s)" % [ms_m, str(miss["error"])])
	ok(SceneLoader.last_load == miss and str(SceneLoader.last_load["path"]) == MISSING, "the loader keeps the failed read's account")

	SceneLoader.force_sync = true
	var got_s: Dictionary = await SceneLoader.load_threaded(self, TINY2, "PackedScene")
	SceneLoader.force_sync = false
	ok(got_s["res"] is PackedScene and not bool(got_s["threaded"]) and not bool(got_s["fallback"]) and float(got_s["progress"]) == 1.0,
		"the blocking read asked for by flag still reads the scene, and is not counted a fallback")

	DirAccess.remove_absolute(TINY)
	DirAccess.remove_absolute(TINY2)
	scene.queue_free()
	finished_run = true
