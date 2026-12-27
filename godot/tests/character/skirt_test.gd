extends SceneTree
## A kilt as a ring of cloth hung from the hips (krator/character/kchar_skirt.gd), headless:
##   <godot> --headless --path godot --script res://tests/character/skirt_test.gd
## A Yonni reef champion (a Godot-native kilt: a closed tube, a grid in UV, built over thigh plates) stepped in full.
## The piece's mesh is rebuilt (the plate bulge pulled in, the hidden plates left out, the tube's place in the grid in
## CUSTOM2); standing, the ring hangs near the cone; run at 4.6 m/s it is pushed out by the legs (no particle in a leg),
## no column stretches; with `cloth` off the figure wears the still mesh.
var crowd: Node3D = null
var cam: Camera3D = null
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
	cam = Camera3D.new()
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 30.0)
	var specs: Array[Dictionary] = []
	specs.append({"id": "KILT_00", "people": "yonni", "tier": "trident_reef_champion", "body": "mpfb_female", "seed": 7100, "group": "x",
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _run_for(frames: int, speed: float, pos: Vector3, clip: String) -> Vector3:
	var en: Dictionary = (crowd.get("npcs") as Array)[0]
	for k in frames:
		pos += Vector3(0.0, 0.0, speed / 60.0)
		en["world_pos"] = pos
		en["yaw"] = 0.0
		en["moving"] = false
		en["idle_clip"] = clip
		en["exact_y"] = true
		cam.global_position = pos + Vector3(0.0, 1.6, 3.0)
		cam.look_at(pos + Vector3(0.0, 1.0, 0.0))
		crowd.call("step_external_pool", 1.0 / 60.0, cam.global_position, {0: "c0"})
	return pos


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		return true
	crowd.call("flush_spawns")
	var en: Dictionary = (crowd.get("npcs") as Array)[0]
	var fig: Node = en["fig"]
	var kilt_mi: MeshInstance3D = null
	for id: String in (fig.get("_live") as Dictionary):
		var mi := (fig.get("_live") as Dictionary)[id] as MeshInstance3D
		if mi != null and mi.visible and mi.has_meta("part") and String((mi.get_meta("part") as Dictionary).get("slot", "")) == "legs":
			kilt_mi = mi
	ok("the reef champion wears a legs piece", kilt_mi != null)
	if kilt_mi == null:
		quit(1)
		return true
	var sv: Dictionary = kilt_mi.get_meta("skirt") if kilt_mi.has_meta("skirt") else {}
	ok("its tube is found and its mesh rebuilt (%d by %d, %d hidden plates left out, the bulge pulled in %.1f cm)" % [
		int(sv.get("nu", 0)), int(sv.get("nr", 0)), int(sv.get("dropped", 0)), float(sv.get("pulled_m", 0.0)) * 100.0],
		not sv.is_empty() and int(sv.get("nu", 0)) >= 24 and int(sv.get("nr", 0)) >= 8)
	if sv.is_empty():
		print("skirt_test: %d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	ok("the plates the tube hid are left out, and the bulge over them is pulled in more than 1.5 cm",
		int(sv["dropped"]) >= 2 and float(sv["pulled_m"]) > 0.015)
	var still := sv["still"] as ArrayMesh
	var sim := sv["sim"] as ArrayMesh
	var src := (kilt_mi.get_meta("built") as Dictionary)["mesh"] as ArrayMesh
	ok("both meshes keep the piece's blend shapes (%d) and its vertices" % src.get_blend_shape_count(),
		still.get_blend_shape_count() == src.get_blend_shape_count() and sim.get_blend_shape_count() == src.get_blend_shape_count()
		and still.surface_get_array_len(0) == src.surface_get_array_len(0))
	# the repaired tube: no column stands further out above than at its hem by more than the smoothing leaves
	var arr := still.surface_get_arrays(0)
	var P: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var c2: PackedFloat32Array = arr[Mesh.ARRAY_CUSTOM2]
	var tube := 0
	var hem_r := 0.0
	var max_r := 0.0
	for i in P.size():
		if c2[i * 2] < 0.5:
			continue
		tube += 1
		var rr := Vector2(P[i].x, P[i].z - 0.03).length()
		max_r = maxf(max_r, rr)
		if c2[i * 2 + 1] > 1.999:
			hem_r = maxf(hem_r, rr)
	ok("the tube's %d vertices carry their place in the grid, and none stands more than 2 cm outside the hem's widest (%.3f against %.3f m)" % [tube, max_r, hem_r],
		tube == int(sv["nu"]) * int(sv["nr"]) and max_r < hem_r + 0.02)
	var pos := _run_for(90, 0.0, Vector3.ZERO, "idle")
	var skirts: Array = fig.get("_skirts")
	ok("stepped in full, the kilt is simulated", skirts.size() == 1, "%d" % skirts.size())
	if skirts.is_empty():
		print("skirt_test: %d passed, %d failed" % [passes, fails])
		quit(1)
		return true
	var skirt: RefCounted = skirts[0]
	ok("and the figure wears the sim mesh", kilt_mi.mesh == sim)
	var caps: Array = fig.call("_skirt_caps")
	var r0: Dictionary = skirt.call("report", caps)
	# (her stance is wide: the thighs hold the sides of the hem out of the cone)
	ok("standing, the hem hangs within 25 cm of the cone (%.3f m) on a ring of %d by %d" % [float(r0["hem_m"]), int(r0["cols"]), int(r0["rows"])],
		float(r0["hem_m"]) < 0.25 and int(r0["cols"]) >= 10 and int(r0["rows"]) >= 4)
	var caps0: Array = fig.call("_skirt_caps")
	ok("the legs' capsules are tapered and know their knee (%d of them)" % caps0.size(), caps0.size() == 4 and (caps0[0] as Dictionary).has("bend")
		and float((caps0[0] as Dictionary)["ra"]) > float((caps0[0] as Dictionary)["rb"]))
	var deep := 0.0
	var far := 0.0
	var stretch := 0.0
	# (in every frame: at every fifth one it was the phase of the stride that said how deep, 15 to 40 mm in one and the same run)
	for k in 120:
		pos = _run_for(1, 4.6, pos, "run")
		var r: Dictionary = skirt.call("report", fig.call("_skirt_caps"))
		deep = maxf(deep, float(r["in_leg_m"]))
		far = maxf(far, float(r["hem_m"]))
		stretch = maxf(stretch, float(r["stretch"]))
	ok("run at 4.6 m/s, the legs push the hem %.2f m off the cone" % far, far > 0.05)
	# (cloth does not stretch: where a leg asks for more than the column has, the particle stays short of the leg's
	# surface and the shader keeps each vertex out of the leg)
	ok("no particle is deep inside a bare leg (the deepest %.1f mm inside a capsule)" % (deep * 1000.0), deep < 0.045)
	ok("and no column is stretched (the worst %.3f of its length)" % stretch, stretch < 1.005)
	var mat: ShaderMaterial = skirt.get("mat")
	ok("the shader is handed the ring (mode 2: the grid in CUSTOM2)", (mat.get_shader_parameter("kcape_wh") as Vector3).z > 1.5)
	pos = _run_for(150, 0.0, pos, "idle")
	var r2: Dictionary = skirt.call("report", fig.call("_skirt_caps"))
	ok("stopped for 2.5 s, it has settled (the hem %.3f m from the cone, within 8 cm of where it hung before the run)" % float(r2["hem_m"]),
		absf(float(r2["hem_m"]) - float(r0["hem_m"])) < 0.08)
	print("  a step of the ring: %.2f ms" % float(r2["ms"]))
	fig.set("skirt_sim", false)
	pos = _run_for(3, 0.0, pos, "idle")
	ok("with skirt_sim off the figure wears the still mesh and the shader is not handed the ring",
		kilt_mi.mesh == still and (mat.get_shader_parameter("kcape_wh") as Vector3).z < 0.5)
	# a figure built in full (the Character Lab's, a hero's: every body shape a blend shape of the piece)
	var fig2 := KCharFigure.new()
	root.add_child(fig2)
	fig2.load_body("res://data/characters", "mpfb_female")
	fig2.apply((fig.get("record") as Dictionary).duplicate(true))
	fig2.play("run")
	for k in 40:
		fig2._process(1.0 / 60.0)
	var mi2: MeshInstance3D = null
	for id: String in (fig2.get("_live") as Dictionary):
		var m2 := (fig2.get("_live") as Dictionary)[id] as MeshInstance3D
		if m2 != null and m2.visible and m2.has_meta("skirt"):
			mi2 = m2
	ok("a figure built in full takes the kilt too", mi2 != null and (fig2.get("_skirts") as Array).size() == 1)
	if mi2 != null and not (fig2.get("_skirts") as Array).is_empty():
		var sv2: Dictionary = mi2.get_meta("skirt")
		var src2 := (mi2.get_meta("built") as Dictionary)["mesh"] as ArrayMesh
		var nb := src2.get_blend_shape_count()
		ok("its two meshes carry the piece's %d blend shapes, each repaired (%d sets of the grid's places)" % [nb, (sv2["gpos"] as Array).size()],
			nb > 0 and (sv2["sim"] as ArrayMesh).get_blend_shape_count() == nb and (sv2["gpos"] as Array).size() == nb + 1)
		var wsum := 0.0
		for k in mi2.get_blend_shape_count():
			wsum += absf(mi2.get_blend_shape_value(k))
		ok("the change of mesh kept the figure's blend weights (their sum %.2f)" % wsum, mi2.mesh == sv2["sim"] and wsum > 0.05)
		var rep: Dictionary = ((fig2.get("_skirts") as Array)[0] as RefCounted).call("report", fig2.call("_skirt_caps"))
		ok("and its ring runs: no column stretched (%.3f), no particle deep in a leg (%.1f mm)" % [float(rep["stretch"]), float(rep["in_leg_m"]) * 1000.0],
			float(rep["stretch"]) < 1.005 and float(rep["in_leg_m"]) < 0.03)
	fig2.queue_free()
	# what a kilt wears under its tube is tucked in (Kiri's mail skirt: its seat band stood out through the tube's top);
	# what crosses it from outside and goes only part of the way round (the Gaulish piece's hip quiver) is left as built
	var sk_gd := load("res://krator/character/kchar_skirt.gd") as GDScript
	var kiri: Array = KCharFigure._build("res://data/characters/pieces/mpfb_female/yok_kiri_f_mail_skirt.glb", true)
	var kv: Dictionary = sk_gd.call("variant", kiri[0]) if not kiri.is_empty() else {}
	ok("Kiri's mail skirt: its seat band is tucked inside the tube (%d part, %.1f cm)" % [int(kv.get("tucked_parts", 0)), float(kv.get("tucked_m", 0.0)) * 100.0],
		int(kv.get("tucked_parts", 0)) == 1 and float(kv.get("tucked_m", 0.0)) > 0.03 and float(kv.get("tucked_m", 0.0)) < 0.08)
	# what the tube covers is left out (the breeches' tops came through at the front in a step); below the hem they stay
	var kstill := kv.get("still") as ArrayMesh
	var kidx: PackedInt32Array = kstill.surface_get_arrays(0)[Mesh.ARRAY_INDEX] if kstill != null else PackedInt32Array()
	var kpos: PackedVector3Array = kstill.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] if kstill != null else PackedVector3Array()
	var low := 0
	for t in range(0, kidx.size(), 3):
		if kpos[kidx[t]].y < 0.3:
			low += 1
	ok("and what it covers is left out (%d triangles), the breeches below the hem kept (%d triangles below 0.3 m)" % [int(kv.get("hidden_tris", 0)), low],
		int(kv.get("hidden_tris", 0)) > 200 and low > 100)
	var gaul: Array = KCharFigure._build("res://data/characters/pieces/mpfb_female/hnx_f_gaulish_braccae_quiver.glb", true)
	var gv: Dictionary = sk_gd.call("variant", gaul[0]) if not gaul.is_empty() else {}
	ok("the Gaulish breeches' hip quiver is left outside (the most anything is tucked: %.1f cm)" % (float(gv.get("tucked_m", 0.0)) * 100.0),
		not gv.is_empty() and float(gv.get("tucked_m", 0.0)) < 0.05)
	print("skirt_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
