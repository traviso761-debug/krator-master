extends SceneTree
## A child in the shared crowd (krator/sim_crowd.gd: a spawn spec with an `age` in years), headless:
##   python3 tools/harness.py lock --desc "the crowd's children" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/crowd_children_test.gd
## Until 2026-12-27 a crowd's figures took no shape at all: a child was drawn as a grown body on a child's bones, and the
## children of 31 peoples had lost their own clothes to those peoples' native records. Here: every people's children keep their
## clothes; a crowd's child is shaped as the full figure is at that age, and as tall in its middle and its far mesh as near by; the
## box it is culled by holds all of it; far off it keeps a pose of its own (the shared ones are a grown body's); and one whose
## clothes, or whose child's shape, this checkout has not got is not made. What needs the characters' pieces with the children's
## shapes in them, which are not in git (godot/tools/link_pieces.py), is skipped in a checkout without them, and says so.
const DIR := "res://data/characters"
const Native := preload("res://krator/character/kchar_native_kits.gd")
const Mid := preload("res://krator/character/kchar_mid.gd")
const Far := preload("res://krator/character/kchar_far.gd")
const BODIES := ["mpfb_male", "mpfb_female"]
const FACE := ["eyes", "eyebrows", "lashes", "teeth", "tongue"]     # (a far mesh leaves these out)

var frame := 0
var passes := 0
var fails := 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false                             # (a figure takes its poses once the tree runs)
	if frame > 3:
		quit(1)                                  # (it stopped half way)
		return true
	_peoples()
	if not KratorSimCrowd.has_character_pieces() or not BODIES.all(_has_shapes):
		print("crowd_children_test: the figures skipped, this checkout has no character pieces with the children's shapes in them")
	else:
		for body: String in BODIES:
			for age: float in [4.0, 9.0]:
				_as_the_full_figure(body, age)
			_from_afar(body)
			_past_the_end(body)
		_crowd()
	print("crowd_children_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


## a people's `children` in peoples.json are its children still when a native record takes the place of the people's
func _peoples() -> void:
	var page := {}
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/peoples.json"))["peoples"]:
		if p.has("children"):
			page[p["id"]] = p["children"]
	var native := {}
	for p: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(DIR + "/godot_native_peoples.json"))["peoples"]:
		native[p["id"]] = p
	KratorSimCrowd._ensure_peoples()
	var listed := {}
	for p: Dictionary in Native.load_merged_peoples_array(DIR):
		listed[p["id"]] = p
	var lost := []
	for id: String in page:
		var want: Dictionary = (native.get(id, {}) as Dictionary).get("children", page[id])
		if KratorSimCrowd._peoples_by_id[id].get("children") != want or listed[id].get("children") != want:
			lost.append(id)
	var over: int = page.keys().filter(func(id: String) -> bool: return native.has(id)).size()
	ok(page.size() > 30 and over > 0 and lost.is_empty(), "all %d peoples with children keep their clothes and ages, %d of them under a native record%s" % [page.size(), over, "" if lost.is_empty() else ": not " + ", ".join(lost)])


static func _has_shapes(body: String) -> bool:
	var path := "%s/pieces/%s/base.gshapes.bin" % [DIR, body]
	var kit: Dictionary = KratorSimCrowd._get_body_template(body)["kit"]
	return FileAccess.file_exists(path) and (KCharFigure._gsh(path)["h"]["meshes"] as Dictionary).values().any(
		func(m: Dictionary) -> bool: return (m["shapes"] as Array).has(kit["morph"]["child"][0][1]))


func _child(body: String, age: float, lite := true) -> KCharFigure:
	var fig := KratorSimCrowd.create_cached_figure(body)
	fig.crowd_lite = lite
	root.add_child(fig)
	fig.set_process(false)
	var rec := KratorSimCrowd.build_child_record(77, fig.kit, "islanders", age)
	KratorSimCrowd._prune_unbaked_pieces(fig, rec)
	if not lite:
		rec["morph"] = {}                        # (a crowd's figure takes no slider and no ancestry)
		rec["ancestry"] = null
	fig.apply(rec)
	return fig


static func _pose(fig: KCharFigure, clip: String) -> void:
	fig.play(clip)
	for k in 3:
		fig._process(0.2)
	fig.skeleton.force_update_all_bone_transforms()


## where one in `every` of a mesh's vertices is drawn: its blend shapes, then its skin
static func _drawn(fig: KCharFigure, mi: MeshInstance3D, every: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	var m := mi.mesh as ArrayMesh
	var binds: Array = range(mi.skin.get_bind_count()).map(func(b: int) -> Transform3D:
		return fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(mi.skin.get_bind_bone(b)) * mi.skin.get_bind_pose(b))
	for s in m.get_surface_count():
		var arr := m.surface_get_arrays(s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var per := bones.size() / v.size()
		var shapes: Array = []
		if m.get_blend_shape_count() > 0:
			var all := m.surface_get_blend_shape_arrays(s)
			for k in m.get_blend_shape_count():
				if mi.get_blend_shape_value(k) != 0.0:
					shapes.append([all[k][Mesh.ARRAY_VERTEX], mi.get_blend_shape_value(k)])
		for i in range(0, v.size(), every):
			var at := v[i]
			for sh: Array in shapes:             # (each the whole shape: tools/make_mpfb.py godot_shapes)
				at += float(sh[1]) * ((sh[0] as PackedVector3Array)[i] - v[i])
			var p := Vector3.ZERO
			for q in range(i * per, (i + 1) * per):
				if weights[q] > 0.0:
					p += weights[q] * ((binds[bones[q]] as Transform3D) * at)
			out.append(p)
	return out


func _as_the_full_figure(body: String, age: float) -> void:
	var a := _child(body, age)
	var b := _child(body, age, false)
	for fig: KCharFigure in [a, b]:
		_pose(fig, "ual_jog")
	var joints := 0.0
	for i in a.skeleton.get_bone_count():
		joints = maxf(joints, a.skeleton.get_bone_global_pose(i).origin.distance_to(b.skeleton.get_bone_global_pose(i).origin))
	var skin := 0.0
	var parts := 0
	for id: String in a._live:
		var of: MeshInstance3D = b._live.get(id.trim_suffix("|child"))
		if of == null:
			skin = INF
			continue
		parts += 1
		var pa := _drawn(a, a._live[id], 23)
		var pb := _drawn(b, of, 23)
		for i in pa.size():
			skin = maxf(skin, pa[i].distance_to(pb[i]))
	ok(parts >= 6 and joints < 1e-4 and skin < 1e-4 and a.stride == b.stride and KratorSimCrowd.child_dressed(a, "islanders"),
		"%s, %d years: the full figure's shape and stride, dressed (%d meshes; %.3f mm apart at the most)" % [body, age, parts, maxf(joints, skin) * 1000.0])
	a.queue_free()
	b.queue_free()


static func _tall(fig: KCharFigure, meshes: Array) -> Vector2:
	var span := Vector2(INF, -INF)
	for mi: MeshInstance3D in meshes:
		for p: Vector3 in _drawn(fig, mi, 5):
			span = Vector2(minf(span.x, p.y), maxf(span.y, p.y))
	return span


func _from_afar(body: String) -> void:
	var fig := _child(body, 5.0)
	_pose(fig, "idle")
	var worn: Array = fig._live.values().filter(func(mi: MeshInstance3D) -> bool: return not String(mi.get_meta("part")["role"]) in FACE)
	var near := _tall(fig, worn)
	Mid.swap(fig, true)
	var middle := _tall(fig, worn)
	Mid.swap(fig, false)
	var far := _tall(fig, [Far.build(fig)])
	ok(near.y > 0.95 and near.y < 1.3 and absf(near.x) < 0.04 and middle.distance_to(near) < 0.02 and far.distance_to(near) < 0.04,
		"%s, 5 years: %.2f m tall near by, %.2f in its middle meshes, %.2f in its far mesh" % [body, near.y, middle.y, far.y])
	# (in the skeleton's own space, where a mesh's box is)
	var out := 0.0
	for clip: String in ["idle", "ual_jog", "ual_jump", "sit_crosslegged"]:
		_pose(fig, clip)
		for mi: MeshInstance3D in fig._live.values():
			for p: Vector3 in _drawn(fig, mi, 11):
				var q := fig.skeleton.global_transform.affine_inverse() * p
				out = maxf(out, (q - q.clamp(mi.custom_aabb.position, mi.custom_aabb.end)).length() if mi.custom_aabb.has_volume() else INF)
	ok(out == 0.0, "%s: it is culled by a box that holds all of it, standing, running, in a jump and sat on the ground (%.2f m outside)" % [body, out])
	fig.queue_free()


## a clip that plays once runs out and the figure goes back to its stand: in the step it ends in, too, its hips are a child's.
## (They were a grown one's for that one step, and a child of three hung half a metre up. Near by it is a step of _process, further off
## one of step_crowd_lod's, a third of a second of it behind the camera)
func _past_the_end(body: String) -> void:
	var fig := _child(body, 3.0)
	var told := []
	var most := 0.0
	for clip: String in ["shrug", "nod", "wave"]:
		for near: bool in [true, false]:
			fig.play("idle")
			fig._process(0.5)
			fig.play(clip)
			var ended := false
			for k in 200:
				if near:
					fig._process(0.05)
				else:
					fig.step_crowd_lod(0.05, false)
				ended = ended or fig._clip == "idle"
				var foot := INF
				for b: String in ["LeftFoot", "RightFoot"]:
					foot = minf(foot, (fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(b))).origin.y)
				most = maxf(most, foot)
				if ended and fig.player.current_animation_position > 0.4:
					break
			told.append(ended)
	ok(told == [true, true, true, true, true, true] and most < 0.12, "%s, 3 years: a shrug, a nod or a wave over, it stands on the ground (its lower ankle %.2f m up at the most)" % [body, most])
	fig.queue_free()


func _crowd() -> void:
	# (a people whose children's clothes no checkout has)
	KratorSimCrowd._peoples_by_id["test_no_clothes"] = {"id": "test_no_clothes", "children": {"ages": [3, 12],
		"outfits": {"male": [{"torso": "no_such_shirt", "legs": "no_such_trousers", "feet": null}]}}}
	var crowd := KratorSimCrowd.new()
	crowd.external_sim_driven = true
	crowd.far_mesh_dist = 20.0
	crowd.far_share_dist = 38.0
	crowd.far_build_ms = 1000.0
	var specs: Array[Dictionary] = []
	for of: Array in [["boy", "islanders", "mpfb_male", 5.0], ["girl", "islanders", "mpfb_female", 9.0], ["bare", "test_no_clothes", "mpfb_male", 6.0], ["man", "xanadu", "mpfb_male", null]]:
		var spec := {"id": of[0], "people": of[1], "tier": "child", "body": of[2], "seed": 4100 + 37 * specs.size(), "group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}
		if of[3] == null:
			spec["tier"] = "town"
		else:
			spec["age"] = of[3]
		specs.append(spec)
	crowd.spawn_specs = specs
	root.add_child(crowd)
	crowd.flush_spawns()
	var made: Array = crowd.npcs.map(func(e: Dictionary) -> String: return e["id"])
	ok(made == ["boy", "girl", "man"] and crowd.children_left_out == 1 and crowd.get_child_count() >= 3 and crowd.find_child("bare*", true, false) == null,
		"a child whose clothes are missing is not made, the others are (%s; %d left out)" % [", ".join(made), crowd.children_left_out])
	ok(crowd.npcs.map(func(e: Dictionary) -> bool: return KratorSimCrowd.is_child(e)) == [true, true, false], "an entry says whose it is: the child's has its age, the man's none")
	# a garment, or the body, with no child's shape in it counts as missing: it would be drawn a grown one's size
	var boy: KCharFigure = crowd.npcs[0]["fig"]
	var told := []
	for slot: String in ["base", "legs", "torso"]:
		for p: Dictionary in KChar.parts(boy.record, boy.kit):
			if p["slot"] == slot:
				var built: Dictionary = boy._live_meshes(p)[0].get_meta("built")
				var shapes: PackedInt32Array = built["shapes"]
				built["shapes"] = PackedInt32Array()
				told.append(KratorSimCrowd.child_dressed(boy, "islanders"))
				built["shapes"] = shapes
	ok(told == [false, false, false] and KratorSimCrowd.child_dressed(boy, "islanders"), "nor is one whose body, trousers or shirt has no child's shape in it")
	# far off
	var slots := {}
	for i in crowd.npcs.size():
		crowd.npcs[i]["world_pos"] = Vector3(i * 2.0, 0.0, -70.0)
		crowd.npcs[i]["moving"] = true
		slots[i] = "t%d" % i
	for k in 6:
		crowd.step_external_pool(0.05, Vector3.ZERO, slots)
	var own: Array = crowd.npcs.map(func(e: Dictionary) -> bool: return bool(e.get("far_on", false)) and String(e.get("far_pose_key", "")) == "" and (e["far_mesh"] as MeshInstance3D).skeleton == NodePath(".."))
	ok(own == [true, true, false], "70 m off a child's far mesh keeps its own pose, where the man's hangs on a shared one")
	crowd.queue_free()
