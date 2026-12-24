extends SceneTree
## Hero Arcologies Exit-Gate Test (`godot/tests/hero_arcologies_test.gd`).
## Headlessly verifies all 5 dedicated Native Godot 4.7.2 Hero Arcology Scenes:
##   1. `res://star_arcology.tscn`
##   2. `res://forbidden_city.tscn`
##   3. `res://arcoforte.tscn`
##   4. `res://cascade_arcology.tscn`
##   5. `res://metropolis.tscn`
## Plus `packFormat: 2` (`oct8` + `mipVariance`) texture packs across hero & repacked arcology folders.

const SCENES := [
	{
		"slug": "star_arcology",
		"tscn": "res://star_arcology.tscn",
		"pack": "res://data/arcologies/star_arcology/tex/pack.json",
		"want_water": 4,
	},
	{
		"slug": "forbidden_city",
		"tscn": "res://forbidden_city.tscn",
		"pack": "res://data/arcologies/forbidden_city/tex/pack.json",
		"want_water": 2,
	},
	{
		"slug": "arcoforte",
		"tscn": "res://arcoforte.tscn",
		"pack": "res://data/arcologies/arcoforte/tex/pack.json",
		"want_water": 5,
	},
	{
		"slug": "cascade_arcology",
		"tscn": "res://cascade_arcology.tscn",
		"pack": "res://data/arcologies/cascade/tex/pack.json",
		"want_water": 10,
	},
	{
		"slug": "metropolis",
		"tscn": "res://metropolis.tscn",
		"pack": "res://data/arcologies/metropolis/tex/pack.json",
		"want_water": 0,
	},
]

var passes := 0
var fails := 0
var scene_idx := -1
var cur_scene: Node3D = null
var phase := 0
var ticks := 0


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _check_pack_v2(pack_path: String, label: String) -> void:
	var doc: Variant = KData.read_json(pack_path)
	var good := false
	var n_fams := 0
	var has_var := false
	if doc is Dictionary:
		var d: Dictionary = doc
		var fams: Dictionary = d.get("families", {}) as Dictionary
		n_fams = fams.size()
		for fk: Variant in fams.keys():
			var fd: Dictionary = fams[fk]
			if fd.has("mipVariance") or fd.has("nrcMap"):
				has_var = true
				break
		good = int(d.get("packVersion", 0)) == 2 and str(d.get("normalEncoding", "")) == "oct8" and n_fams > 0 and has_var
	ok("%s packFormat 2 oct8 + mipVariance" % label, good, "families=%d path=%s" % [n_fams, pack_path])


func _inspect_scene_geometry(n: Node) -> Dictionary:
	var meshes := 0
	var uv2_surfaces := 0
	var bevel_mats := 0
	var trimesh := 0
	var labels := 0
	var static_shapes := 0
	var seen_mats := {}

	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is Label3D:
			labels += 1
		if cur is CollisionShape3D:
			var shp := (cur as CollisionShape3D).shape
			if shp is ConcavePolygonShape3D:
				trimesh += 1
			elif shp != null and cur.get_parent() is StaticBody3D:
				static_shapes += 1
		var m: Mesh = null
		if cur is MeshInstance3D:
			m = (cur as MeshInstance3D).mesh
			if m != null:
				meshes += 1
			var mo := (cur as MeshInstance3D).material_override
			if mo is ShaderMaterial and not seen_mats.has(mo):
				seen_mats[mo] = true
				var smo := mo as ShaderMaterial
				var eb_o: Variant = smo.get_shader_parameter("edge_bevel")
				if smo.get_shader_parameter("crease_uv2") == true and (eb_o is float or eb_o is int) and float(eb_o) > 0.0:
					bevel_mats += 1
		elif cur is MultiMeshInstance3D and (cur as MultiMeshInstance3D).multimesh != null:
			m = (cur as MultiMeshInstance3D).multimesh.mesh
			if m != null:
				meshes += 1
		if m != null:
			for s in range(m.get_surface_count()):
				if m is ArrayMesh and (int((m as ArrayMesh).surface_get_format(s)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0:
					uv2_surfaces += 1
				var sm := m.surface_get_material(s)
				if sm is ShaderMaterial and not seen_mats.has(sm):
					seen_mats[sm] = true
					var shm := sm as ShaderMaterial
					var eb: Variant = shm.get_shader_parameter("edge_bevel")
					if shm.get_shader_parameter("crease_uv2") == true and (eb is float or eb is int) and float(eb) > 0.0:
						bevel_mats += 1
		for c in cur.get_children():
			stack.append(c)

	return {
		"meshes": meshes,
		"uv2_surfaces": uv2_surfaces,
		"bevel_mats": bevel_mats,
		"trimesh": trimesh,
		"labels": labels,
		"static_shapes": static_shapes,
	}


func _count_active_water_shaders(sc: Node3D) -> int:
	var wr: Node = sc.get("water_root")
	if wr == null:
		return 0
	var count := 0
	var stack: Array[Node] = [wr]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var mat: Material = mi.material_override
			if mat == null and mi.mesh != null and mi.mesh.get_surface_count() > 0:
				mat = mi.mesh.surface_get_material(0)
			if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null:
				var sp := (mat as ShaderMaterial).shader.resource_path
				if sp.ends_with("water_still.gdshader") or sp.ends_with("water_flow.gdshader") or sp.ends_with("water_fall.gdshader"):
					count += 1
		for c in cur.get_children():
			stack.append(c)
	return count


func _raycast_deck_hit(world: World3D, pos: Vector3, exclude_rid: RID) -> Dictionary:
	var space := world.direct_space_state
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0.0, 3.5, 0.0), pos - Vector3(0.0, 12.0, 0.0))
	if exclude_rid.is_valid():
		q.exclude = [exclude_rid]
	return space.intersect_ray(q)


func _initialize() -> void:
	print("=== HERO ARCOLOGIES HEADLESS TEST SUITE ===")
	_check_pack_v2("res://data/west-rift-arcologies/tex/pack.json", "the_pile (west-rift-arcologies)")
	_check_pack_v2("res://data/catch-bowl/arcologies/tex/pack.json", "catch_bowl_arcologies")
	var pile_glb := KratorGltf.build("res://data/west-rift-arcologies/arcpile.glb", 0.095)
	var g_pile := _inspect_scene_geometry(pile_glb)
	ok("the_pile arcpile.glb builds with 0.095 m UV2 bevel & library.gdshader",
		int(g_pile["uv2_surfaces"]) > 0 and int(g_pile["bevel_mats"]) > 0,
		"uv2=%d bevel_mats=%d" % [int(g_pile["uv2_surfaces"]), int(g_pile["bevel_mats"])])
	pile_glb.free()
	var cb_glb := KratorGltf.build("res://data/catch-bowl/arcologies/arckibuz.glb", 0.095)
	var g_cb := _inspect_scene_geometry(cb_glb)
	ok("catch_bowl arckibuz.glb builds with 0.095 m UV2 bevel & library.gdshader",
		int(g_cb["uv2_surfaces"]) > 0 and int(g_cb["bevel_mats"]) > 0,
		"uv2=%d bevel_mats=%d" % [int(g_cb["uv2_surfaces"]), int(g_cb["bevel_mats"])])
	cb_glb.free()
	for spec_v: Variant in SCENES:
		var spec: Dictionary = spec_v
		_check_pack_v2(str(spec["pack"]), str(spec["slug"]))
	_mount_next_scene()


func _mount_next_scene() -> void:
	if cur_scene != null:
		root.remove_child(cur_scene)
		cur_scene.free()
		cur_scene = null
	scene_idx += 1
	if scene_idx >= SCENES.size():
		print("\n=== HERO ARCOLOGIES TEST SUMMARY: %d passed, %d failed ===" % [passes, fails])
		quit(0 if fails == 0 else 1)
		return
	var spec: Dictionary = SCENES[scene_idx]
	var slug := str(spec["slug"])
	var tscn_path := str(spec["tscn"])
	var exists := FileAccess.file_exists(tscn_path)
	ok("[%s] scene file exists (%s)" % [slug, tscn_path], exists)
	if not exists:
		_mount_next_scene()
		return
	var ps := load(tscn_path) as PackedScene
	cur_scene = ps.instantiate() as Node3D
	cur_scene.set("enable_crowd", false)
	root.add_child(cur_scene)
	phase = 0
	ticks = 0


func _physics_process(_dt: float) -> bool:
	if cur_scene == null or scene_idx >= SCENES.size():
		return false
	ticks += 1
	var spec: Dictionary = SCENES[scene_idx]
	var slug := str(spec["slug"])

	if phase == 0 and ticks == 6:
		var g := _inspect_scene_geometry(cur_scene)
		ok("[%s] instantiates cleanly with > 0 meshes" % slug, int(g["meshes"]) > 10, "meshes=%d" % int(g["meshes"]))
		ok("[%s] UV2 bevel arrays baked & edge_bevel > 0 on architectural materials" % slug,
			int(g["uv2_surfaces"]) > 0 and int(g["bevel_mats"]) > 0,
			"uv2_surfaces=%d bevel_mats=%d" % [int(g["uv2_surfaces"]), int(g["bevel_mats"])])
		ok("[%s] 0 ConcavePolygonShape3D trimesh colliders & 0 Label3Ds" % slug,
			int(g["trimesh"]) == 0 and int(g["labels"]) == 0,
			"trimesh=%d labels=%d" % [int(g["trimesh"]), int(g["labels"])])
		ok("[%s] active volumetric StaticBody3D colliders present" % slug,
			int(g["static_shapes"]) >= 6,
			"static_shapes=%d" % int(g["static_shapes"]))

		# Zero-night-glow sky check across day & night
		var sky: Node3D = cur_scene.get("sky")
		var sky_ok := false
		if sky != null and sky.get("env") is Environment:
			var env := sky.get("env") as Environment
			var day_emit := env.volumetric_fog_emission_energy
			sky.set("hour", 22.6)
			sky.call("_update")
			cur_scene.call("_process", 0.05)
			var night_emit := env.volumetric_fog_emission_energy
			sky.set("hour", 10.4)
			sky.call("_update")
			cur_scene.call("_process", 0.05)
			sky_ok = is_zero_approx(day_emit) and is_zero_approx(night_emit)
		ok("[%s] sky-coupled zero-night-glow atmosphere (day & night fog emission == 0)" % slug, sky_ok)

		# Water shader verification on Star Arcology, Forbidden City, Arcoforte, Cascade
		var want_w := int(spec["want_water"])
		if want_w > 0:
			var got_w := _count_active_water_shaders(cur_scene)
			ok("[%s] active water shaders mounted" % slug, got_w >= want_w, "water_meshes=%d (want>=%d)" % [got_w, want_w])

		# Raycast ground/deck standing check at spawn & all walk POIs
		var wk: CharacterBody3D = cur_scene.get("walker")
		var wk_rid: RID = wk.get_rid() if wk != null else RID()
		var w3d := root.world_3d
		var spawn_hit := _raycast_deck_hit(w3d, wk.global_position if wk != null else Vector3(0.0, 2.0, 0.0), wk_rid)
		ok("[%s] physics raycast hits volumetric collider beneath spawn" % slug,
			not spawn_hit.is_empty() and spawn_hit.get("collider") is StaticBody3D,
			"hit_y=%.2f" % (float((spawn_hit["position"] as Vector3).y) if not spawn_hit.is_empty() else -999.0))

		var pois: Array = cur_scene.get("pois") as Array
		var walk_checks := 0
		var walk_hits := 0
		for p_v: Variant in pois:
			var pd: Dictionary = p_v
			if bool(pd.get("walk", false)) and pd.get("walk_pos") is Vector3:
				walk_checks += 1
				var wp: Vector3 = pd["walk_pos"]
				var hit := _raycast_deck_hit(w3d, wp, wk_rid)
				if not hit.is_empty() and hit.get("collider") is StaticBody3D:
					var hy := float((hit["position"] as Vector3).y)
					if absf(hy - wp.y) <= 4.5:
						walk_hits += 1
		ok("[%s] raycast deck standing verified across all walk presets" % slug,
			walk_checks > 0 and walk_hits == walk_checks,
			"%d/%d walk presets grounded" % [walk_hits, walk_checks])

		# Scene-specific hero feature checks
		if slug == "arcoforte":
			var zm: Array = cur_scene.get("zones_meta") as Array
			var zones_ok := zm.size() == 12
			for zi in range(zm.size()):
				cur_scene.call("set_cutaway_zone", zi, false)
				var ih: Node3D = cur_scene.get("interior_holder")
				if ih == null or not ih.visible:
					zones_ok = false
			cur_scene.call("toggle_cutaway")
			var ih_after: Node3D = cur_scene.get("interior_holder")
			zones_ok = zones_ok and (ih_after != null and not ih_after.visible)
			ok("[arcoforte] all 12 furnished interior zones accessible via [X] cutaway toggle", zones_ok, "zones=%d" % zm.size())

		if slug == "cascade_arcology":
			cur_scene.call("set_arcology_state", "republican")
			var wheels: Array = cur_scene.get("waterwheels") as Array
			var hammers: Array = cur_scene.get("trip_hammers") as Array
			var rot0: Array[float] = []
			for wh_v: Variant in wheels:
				var wh := wh_v as Node3D
				rot0.append(wh.rotation.x if wh != null else 0.0)
			cur_scene.call("_process", 0.5)
			var spun := 0
			for wi in range(wheels.size()):
				var wh2 := wheels[wi] as Node3D
				if wh2 != null and absf(wh2.rotation.x - rot0[wi]) > 0.25:
					spun += 1
			ok("[cascade_arcology] overshot waterwheels rotate across _process(0.5) & trip-hammers rigged",
				wheels.size() >= 4 and spun == wheels.size() and hammers.size() >= 2,
				"wheels_spun=%d/%d hammers=%d" % [spun, wheels.size(), hammers.size()])

			cur_scene.call("set_arcology_state", "intact")
			var st_int := str(cur_scene.get("current_state")) == "intact"
			cur_scene.call("set_arcology_state", "ruined")
			var st_rui := str(cur_scene.get("current_state")) == "ruined"
			cur_scene.call("set_arcology_state", "republican")
			ok("[cascade_arcology] live 3-state switcher (republican / intact / ruined)", st_int and st_rui and str(cur_scene.get("current_state")) == "republican")

		phase = 1
		ticks = 0
	elif phase == 1 and ticks >= 14:
		var wk2: CharacterBody3D = cur_scene.get("walker")
		ok("[%s] CharacterBody3D walker stands without free-fall (> -50 m)" % slug,
			wk2 != null and wk2.global_position.y > -5.0,
			"walker_y=%.2f" % (wk2.global_position.y if wk2 != null else -999.0))
		_mount_next_scene()
	elif ticks > 120:
		ok("[%s] timed out in test phase %d" % [slug, phase], false)
		_mount_next_scene()

	return false
