extends SceneTree
## A crowd figure's far mesh (krator/character/kchar_far.gd, krator/sim_crowd.gd `far_mesh_dist`), headless:
##   & <godot> --headless --path godot --script res://tests/character/far_mesh_test.gd
## Four Dasri of the crowd's external pool: each far mesh is one surface on one small Skin, a fraction of the figure's
## triangles, with a colour a vertex and sound weights; past far_mesh_dist the figure's own meshes are hidden and off the
## skeleton and the far mesh is drawn, still following its clip, its coat on its legs whether it walks or sits, and what
## the coat covers drawn in under it;
## nearer again everything is as it was. With far_mesh_dist 0 nothing is built. Then the middle meshes (mid_mesh_dist).
## PASS or FAIL per check.
const KCharFar := preload("res://krator/character/kchar_far.gd")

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
	crowd.set("cloth_hero_dist", 0.0)
	var specs: Array[Dictionary] = []
	for i in range(4):
		var tier: String = ["peasant", "town", "peasant", "aquifer_warden"][i % 4]
		specs.append({"id": "F_%02d" % i, "people": "dasri", "tier": tier, "body": "mpfb_female" if i % 3 == 1 else "mpfb_male", "seed": 4100 + 37 * i,
			"group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	if not KratorSimCrowd.has_character_pieces():
		print("SKIP  no character pieces")
		return true
	_run()
	print("far_mesh_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _place(z: float) -> Dictionary:
	var slots := {}
	var npcs: Array = crowd.get("npcs")
	for i in range(npcs.size()):
		var e: Dictionary = npcs[i]
		e["world_pos"] = Vector3(float(i) * 2.0 - 3.0, 0.0, z)
		e["yaw"] = 0.0
		e["moving"] = true
		e["idle_clip"] = "idle"
		e["exact_y"] = true
		slots[i] = "f%d" % i
	return slots


## how far a far mesh's skirts (its vertices between the hips and the knees) stand off the thighs and shins, at most, metres:
## as it is drawn, and as they would with the cloth left on the hips
func _skirts_off(e: Dictionary) -> Vector2:
	var far := e["far_mesh"] as MeshInstance3D
	var fig: Node = e["fig"]
	var sk: Skeleton3D = fig.get("skeleton")
	var binds: Dictionary = fig.get("_binds")
	var a := far.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var b: PackedInt32Array = a[Mesh.ARRAY_BONES]
	var w: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	var at := {}
	for nm: String in ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
		at[nm] = sk.get_bone_global_pose(sk.find_bone(nm)).origin
	var hips := sk.find_bone("Hips")
	var on_hips: Transform3D = sk.get_bone_global_pose(hips) * (binds[hips] as Transform3D)
	var to: Array[Transform3D] = []
	for k in far.skin.get_bind_count():
		to.append(sk.get_bone_global_pose(far.skin.get_bind_bone(k)) * far.skin.get_bind_pose(k))
	var top: float = (binds[sk.find_bone("LeftUpLeg")] as Transform3D).affine_inverse().origin.y - 0.1
	var low: float = (binds[sk.find_bone("LeftLeg")] as Transform3D).affine_inverse().origin.y
	var off := Vector2.ZERO
	for j in v.size():
		if v[j].y > top or v[j].y < low or absf(v[j].x) > 0.33:
			continue
		var p := Vector3.ZERO
		for q in 4:
			p += to[b[j * 4 + q]] * v[j] * w[j * 4 + q]
		var d := Vector2(INF, INF)
		for s: Array in [["LeftUpLeg", "LeftLeg"], ["RightUpLeg", "RightLeg"], ["LeftLeg", "LeftFoot"], ["RightLeg", "RightFoot"]]:
			d.x = minf(d.x, p.distance_to(Geometry3D.get_closest_point_to_segment(p, at[s[0]], at[s[1]])))
			d.y = minf(d.y, (on_hips * v[j]).distance_to(Geometry3D.get_closest_point_to_segment(on_hips * v[j], at[s[0]], at[s[1]])))
		off = off.max(d)
	return off


func _run() -> void:
	crowd.call("flush_spawns")
	var npcs: Array = crowd.get("npcs")
	cam.position = Vector3(0.0, 1.7, 0.0)
	# off: nothing built, nothing swapped
	var slots := _place(-40.0)
	for k in range(3):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var none := true
	for e_v: Variant in npcs:
		if (e_v as Dictionary).get("far_mesh") != null or bool((e_v as Dictionary).get("far_on", false)):
			none = false
	ok("with far_mesh_dist 0 no far mesh is built and no figure is swapped", none and int(KCharFar.stats["built"]) == 0)
	# on, 40 m off
	crowd.set("far_mesh_dist", 22.0)
	crowd.set("far_build_ms", 60000.0)
	for k in range(3):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var all_far := true
	var worst_binds := 0
	var worst_share := 0.0
	var sound := true
	var unbound := true
	for e_v: Variant in npcs:
		var e: Dictionary = e_v
		var far := e.get("far_mesh") as MeshInstance3D
		if far == null or not bool(e.get("far_on", false)) or not far.visible:
			all_far = false
			continue
		var fig: Node = e["fig"]
		var live: Dictionary = fig.get("_live")
		var tris_live := 0
		for id: String in live:
			var mi := live[id] as MeshInstance3D
			if (e["far_hid"] as Array).has(mi):
				for s in mi.mesh.get_surface_count():
					var a := mi.mesh.surface_get_arrays(s)
					tris_live += ((a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3) if a[Mesh.ARRAY_INDEX] != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
				if mi.visible or mi.skeleton != NodePath(""):
					unbound = false
		var arr := far.mesh.surface_get_arrays(0)
		var nv: int = (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var wts: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var tris: int = (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		worst_binds = maxi(worst_binds, far.skin.get_bind_count())
		worst_share = maxf(worst_share, float(tris) / float(maxi(1, tris_live)))
		if far.mesh.get_surface_count() != 1 or (arr[Mesh.ARRAY_COLOR] as PackedColorArray).size() != nv or bones.size() != nv * 4:
			sound = false
		for j in range(0, nv, 7):
			var tot := wts[j * 4] + wts[j * 4 + 1] + wts[j * 4 + 2] + wts[j * 4 + 3]
			if absf(tot - 1.0) > 0.02:
				sound = false
			for q in 4:
				if bones[j * 4 + q] < 0 or bones[j * 4 + q] >= far.skin.get_bind_count():
					sound = false
	ok("40 m off, every figure is drawn as its far mesh", all_far)
	ok("a far mesh is one surface with a colour a vertex, four sound weights a vertex, every bone a bind of its own skin", sound)
	ok("a far mesh is under a fifth of its figure's triangles (the worst %.0f %%) on a skin of at most 64 binds (the most %d)" % [worst_share * 100.0, worst_binds], worst_share < 0.2 and worst_binds <= 64 and worst_binds >= 12)
	ok("the figure's own meshes are hidden and off the skeleton while it is far", unbound)
	# the pose follows the clip: a foot bone moves between two steps
	var fig0: Node = (npcs[0] as Dictionary)["fig"]
	var sk: Skeleton3D = fig0.get("skeleton")
	var foot := sk.find_bone("LeftLeg")
	var q0 := sk.get_bone_pose_rotation(foot)
	for k in range(8):
		crowd.call("step_external_pool", 0.1, cam.global_position, slots)
	ok("a far figure still walks (its leg turns %.2f rad in 0.8 s)" % q0.angle_to(sk.get_bone_pose_rotation(foot)), q0.angle_to(sk.get_bone_pose_rotation(foot)) > 0.02)
	# its coat goes with its legs
	var cloth := false
	for e_v: Variant in npcs:
		cloth = cloth or not (((e_v as Dictionary)["fig"] as Node).get("_cloth") as Dictionary).is_empty()
	if not cloth:
		print("SKIP  nobody's coat here has cloth joints")
	# (the decimation keeps rows of it to bend at)
	var gap := 0.0
	for T: Dictionary in KCharFar._topo.values():
		if T.has("ridden") and T.get("hangs", false):
			var ys := []
			for p: Vector3 in T["v"]:
				ys.append(p.y)
			ys.sort()
			for j in range(1, ys.size()):
				if ys[j] < 0.95:
					gap = maxf(gap, ys[j] - ys[j - 1])
	if cloth:
		ok("a coat keeps rows of cloth to bend at, from the hips to the hem (%.2f m apart at most)" % gap, gap > 0.0 and gap < 0.12)
	for clip: String in (["walk", "sit", "sit_crosslegged"] if cloth else []):
		for e_v: Variant in npcs:
			(e_v as Dictionary)["moving"] = clip == "walk"
			(e_v as Dictionary)["idle_clip"] = clip
		for k in range(30):
			crowd.call("step_external_pool", 0.05, cam.global_position, slots)
		var most := Vector2.ZERO
		for e_v: Variant in npcs:
			most = most.max(_skirts_off(e_v))
		ok("%s, a far figure's coat keeps to its legs (%.2f m off at most)" % [clip, most.x], most.x < 0.33)
		if clip != "walk":
			ok("  which one left on the hips does not (%.2f m)" % most.y, most.y > 0.4)
	for e_v: Variant in npcs:
		(e_v as Dictionary)["moving"] = true
		(e_v as Dictionary)["idle_clip"] = "idle"
	# shared poses: past far_share_dist the far meshes of one body and clip hang on one skeleton, and still walk
	crowd.set("far_share_dist", 38.0)
	slots = _place(-70.0)
	for k in range(4):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var keys := {}
	var all_shared := true
	var off_own := true
	for e_v: Variant in npcs:
		var e: Dictionary = e_v
		var k2 := String(e.get("far_pose_key", ""))
		if k2 == "":
			all_shared = false
		keys[k2] = true
		var fm := e["far_mesh"] as MeshInstance3D
		if fm.skeleton == NodePath("..") or not (fm.get_node_or_null(fm.skeleton) is Skeleton3D):
			off_own = false
	var poses: Dictionary = crowd.get("_far_poses")
	var psk: Skeleton3D = (poses[keys.keys()[0]] as Dictionary)["sk"]
	var pq := psk.get_bone_pose_rotation(psk.find_bone("LeftLeg"))
	var own0 := sk.get_bone_pose_rotation(foot)
	for k in range(36):
		crowd.call("step_external_pool", 0.1, cam.global_position, slots)
	ok("70 m off, the four far meshes hang on %d shared skeletons (by body, clip and phase), none on its own" % keys.size(), all_shared and off_own and keys.size() >= 2 and keys.size() <= 4)
	# (left alone: the same to the last bit. angle_to reads 0.0007 rad for a turn and itself, where a bit of its length is off)
	ok("a shared skeleton walks (its leg turns %.2f rad) while the figure's own is left alone" % pq.angle_to(psk.get_bone_pose_rotation(psk.find_bone("LeftLeg"))),
		pq.angle_to(psk.get_bone_pose_rotation(psk.find_bone("LeftLeg"))) > 0.02 and own0 == sk.get_bone_pose_rotation(foot))
	# back near: everything as it was
	slots = _place(-8.0)
	for k in range(3):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var restored := true
	for e_v: Variant in npcs:
		var e: Dictionary = e_v
		if bool(e.get("far_on", false)) or (e["far_mesh"] as MeshInstance3D).visible:
			restored = false
		for mi_v: Variant in (e["far_hid"] as Array):
			if not (mi_v as MeshInstance3D).visible or (mi_v as MeshInstance3D).skeleton != NodePath(".."):
				restored = false
		if (e["far_mesh"] as MeshInstance3D).skeleton != NodePath("..") or String(e.get("far_pose_key", "")) != "":
			restored = false
	ok("8 m off, the figure's own meshes are back on the skeleton, the far mesh hidden", restored)
	# what a coat covers is drawn in under it, and nothing else: beside the mesh built without (from the
	# figure's own meshes, so while they are shown)
	var moved := 0
	var astray := 0
	var deepest := 0.0
	var in_at_most := 0.0
	for e_v: Variant in npcs:
		var fig: Node = (e_v as Dictionary)["fig"]
		var rec: Dictionary = fig.get("record")
		var bare := rec.duplicate(true)
		(bare["armour"] as Dictionary).erase("torso")       # (KCharFar._hems: nothing hangs over the rest that it knows of)
		fig.set("record", bare)
		var plain := KCharFar.build(fig)
		fig.set("record", rec)
		var a: PackedVector3Array = plain.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		var b: PackedVector3Array = ((e_v as Dictionary)["far_mesh"] as MeshInstance3D).mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		plain.free()
		var binds: Dictionary = fig.get("_binds")
		var skel: Skeleton3D = fig.get("skeleton")
		var hip_y: float = (binds[skel.find_bone("LeftUpLeg")] as Transform3D).affine_inverse().origin.y
		var knee_y: float = (binds[skel.find_bone("LeftLeg")] as Transform3D).affine_inverse().origin.y
		var hand_x: float = absf((binds[skel.find_bone("LeftHand")] as Transform3D).affine_inverse().origin.x)
		for j in (a.size() if a.size() == b.size() else 0):
			var d := a[j].distance_to(b[j])
			deepest = maxf(deepest, d)
			moved += 1 if d > KCharFar.UNDER_IN * (hip_y - knee_y) * 0.5 else 0
			in_at_most = maxf(in_at_most, KCharFar.UNDER_IN * (hip_y - knee_y))
			astray += 1 if d > 0.0001 and (a[j].y < knee_y - 0.05 or a[j].y > hip_y + 0.25 or absf(a[j].x) > hand_x * 0.8) else 0
	ok("trousers and skin are drawn in where a coat covers them (%d vertices, %.3f m at most), not below the knee, on the trunk or the hands (%d)" % [moved, deepest, astray],
		moved > 200 and deepest < 1.01 * in_at_most and astray == 0)
	# a clip pack (tools/make_mpfb.py clip-pack; data/characters/<body>/clip-packs/): its clips are in the body's library
	var pl: AnimationPlayer = fig0.get("player")
	var dw: Animation = pl.get_animation("draw_water") if pl.has_animation("draw_water") else null
	ok("the bowl clip pack's draw_water is in the body's library (%.1f s, %d tracks on our bones)" % [dw.length if dw != null else 0.0, dw.get_track_count() if dw != null else 0],
		dw != null and dw.length > 3.0 and dw.get_track_count() >= 20)
	# the middle mesh (kchar_mid.gd, sim_crowd.mid_mesh_dist): off until asked; between 9 m and the far mesh a figure wears
	# its pieces at about half their triangles on the same materials and skin; nearer, the full pieces again
	var mid_none := true
	for e_v: Variant in npcs:
		if bool((e_v as Dictionary).get("mid_on", false)):
			mid_none = false
	crowd.set("mid_mesh_dist", 9.0)
	slots = _place(-15.0)
	for k in range(3):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var mid_all := true
	var mid_same := true
	var t_full := 0
	var t_mid := 0
	for e_v: Variant in npcs:
		var e: Dictionary = e_v
		if not bool(e.get("mid_on", false)) or bool(e.get("far_on", false)):
			mid_all = false
		var live2: Dictionary = (e["fig"] as Node).get("_live")
		for id: String in live2:
			var mi := live2[id] as MeshInstance3D
			if mi == null or not mi.visible or not mi.has_meta("mid_full"):
				continue
			var fm2: Mesh = mi.get_meta("mid_full")
			if fm2.get_surface_count() != mi.mesh.get_surface_count() or mi.skeleton != NodePath(".."):
				mid_same = false
			for s in fm2.get_surface_count():
				t_full += fm2.surface_get_array_index_len(s) / 3
				t_mid += mi.mesh.surface_get_array_index_len(s) / 3
				if fm2.surface_get_array_len(s) != mi.mesh.surface_get_array_len(s) or fm2.surface_get_material(s) != mi.mesh.surface_get_material(s):
					mid_same = false
	ok("with mid_mesh_dist 0 no figure wears a middle mesh", mid_none)
	ok("15 m off, every figure wears its middle meshes: %.0f %% of the triangles, the same vertices, materials and surfaces" % (100.0 * float(t_mid) / float(maxi(1, t_full))),
		mid_all and mid_same and t_mid > 0 and float(t_mid) < float(t_full) * 0.7)
	slots = _place(-5.0)
	for k in range(3):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	var mid_back := true
	for e_v: Variant in npcs:
		var e: Dictionary = e_v
		if bool(e.get("mid_on", false)):
			mid_back = false
		var live3: Dictionary = (e["fig"] as Node).get("_live")
		for id: String in live3:
			if (live3[id] as MeshInstance3D) != null and (live3[id] as MeshInstance3D).has_meta("mid_full"):
				mid_back = false
	ok("5 m off, the full pieces are back", mid_back)
	# a cap on how many are given full cloth (sim_crowd.cloth_max): the nearest so many, and all of them where nobody asks
	crowd.set("cloth_hero_dist", 7.5)
	crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	ok("5 m off, with no cap, all of them have cloth", _clothed() == [0, 1, 2, 3], str(_clothed()))
	crowd.set("cloth_max", 2)
	for k in range(6):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	ok("with a cap of two, the two nearest have it", _clothed() == [1, 2], str(_clothed()))
	(npcs[3] as Dictionary)["world_pos"] = Vector3(0.0, 0.0, -2.0)
	for k in range(6):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	ok("somebody who comes nearer takes it from one who does not", _clothed().size() == 2 and _clothed().has(3), str(_clothed()))
	crowd.set("cloth_max", 0)
	for k in range(3):
		crowd.call("step_external_pool", 0.05, cam.global_position, slots)
	ok("with a cap of none, none", _clothed().is_empty(), str(_clothed()))


func _clothed() -> Array:
	var npcs: Array = crowd.get("npcs")
	return range(npcs.size()).filter(func(i: int) -> bool: return bool(((npcs[i] as Dictionary)["fig"] as Node).get("cloth")))
