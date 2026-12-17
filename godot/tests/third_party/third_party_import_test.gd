extends SceneTree
## godot/assets/third-party: every taken asset imports and loads (run `--headless --path godot --import` first).
##   godot --headless --path godot -s res://tests/third_party/third_party_import_test.gd
## Decals: each index entry's scene is a Decal at its index size with its three maps. Pieces: each loads, every named
## source material is retextured onto the library surface with metre UVs, the hard-surface sets carry the crease UV2 their
## bevel needs, and the collision the packs name (-convcolonly) came through. Vermin: each loads with its skeleton and its
## clips. The negative: a material map that names no library set must fail lib_material's load (no silent flat surface).

const KTP := preload("res://krator/kthirdparty.gd")

var fails: Array[String] = []


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)


func _initialize() -> void:
	var rep := {}
	# ---- decals
	var lic := KTP.licensed_present()
	rep["licensed"] = lic
	var idx := KTP.decal_index()
	check(not lic or idx.size() >= 100, "decal index has %d entries" % idx.size())
	var n_ok := 0
	for name: String in idx:
		var e: Dictionary = idx[name]
		var d := KTP.decal(name)
		if d == null:
			fails.append("decal " + name + " did not load")
			continue
		var sz: Array = e["size_m"]
		var good := d.texture_albedo != null and d.texture_normal != null and d.texture_orm != null \
			and is_equal_approx(d.size.x, float(sz[0])) and is_equal_approx(d.size.z, float(sz[1]))
		check(good, "decal " + name + " maps or size")
		if good:
			n_ok += 1
		d.free()
	rep["decals_ok"] = n_ok
	# ---- pieces
	var C := KTP.cfg()
	for set_id: String in C["sets"]:
		var S: Dictionary = C["sets"][set_id]
		if not KTP.set_present(set_id):
			continue
		var r_set := {}
		for pid: String in S["pieces"]:
			var raw := KTP.piece(set_id, pid, false)
			if raw == null:
				fails.append(set_id + "/" + pid + " did not load")
				continue
			var info := _scan(raw)
			var own := bool(S.get("own_maps", false))
			var st: Dictionary = {"retextured": 0, "kept": 0} if own and (S.get("materials", {}) as Dictionary).is_empty() else KTP.retexture(raw, S)
			var after := _scan(raw)
			r_set[pid] = {"tris": info["tris"], "mats": info["mats"], "retextured": st["retextured"], "kept": st["kept"],
				"bodies": info["bodies"], "uv2": after["uv2"], "anims": info["anims"], "skins": info["skins"]}
			if bool(S.get("own_maps", false)):
				check(_own_mapped(raw, S.get("flat", [])), set_id + "/" + pid + " has a surface without its own albedo map")
				check(int(info["bodies"]) > 0, set_id + "/" + pid + " has no collision")
			elif set_id == "vermin":
				check(int(info["skins"]) > 0, pid + " has no skeleton")
				check((info["anims"] as Array).size() > 0, pid + " has no clips")
			else:
				check(int(st["retextured"]) > 0, set_id + "/" + pid + " retextured nothing")
				# a set's "smooth" pieces (round: rope, a turned bollard) have no hard edge to bevel
				if not (S.get("smooth", []) as Array).has(pid):
					check(int(after["uv2"]) > 0, set_id + "/" + pid + " has no crease UV2 (no bevel)")
				check(int(info["bodies"]) > 0, set_id + "/" + pid + " lost its collision")
			raw.free()
		rep[set_id] = r_set
	# ---- variants: every variant of a set draws each piece on the variant's own library sets
	for set_id: String in C["sets"]:
		var SV: Dictionary = C["sets"][set_id]
		if not KTP.set_present(set_id):
			continue
		for v: String in SV.get("variants", {}):
			for pid: String in SV["pieces"]:
				var vn := KTP.piece(set_id, pid, true, v)
				var hit := false
				for mi: MeshInstance3D in vn.find_children("*", "MeshInstance3D", true, false):
					for s in mi.mesh.get_surface_count():
						var m := mi.mesh.surface_get_material(s)
						if m != null and m.has_meta("ktp_tile") and (m as ShaderMaterial).get_shader_parameter("albedo_tex") != null:
							hit = true
				check(hit, "%s/%s in %s drew no library surface" % [set_id, pid, v])
				vn.free()
	# ---- rocks: each loads as one mesh, under the rock surface with its library maps; a smoothed set carries the crease UV2
	var r_rocks := {}
	for rs: String in C.get("rock_sets", {}):
		var R: Dictionary = C["rock_sets"][rs]
		if not KTP.set_present(rs):
			continue
		var looks: Array = C["rock_looks"].keys()
		var li := 0
		for rid: String in R["rocks"]:
			var look: String = looks[li % looks.size()]
			li += 1
			var node := KTP.rock(rs, rid, look)
			if node == null:
				fails.append("rock " + rs + "/" + rid + " did not load")
				continue
			var mi := node.get_child(0) as MeshInstance3D
			var sm := mi.material_override as ShaderMaterial
			var a := mi.mesh.surface_get_arrays(0)
			var has_uv2: bool = a[Mesh.ARRAY_TEX_UV2] != null and (a[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() > 0
			var bb := mi.mesh.get_aabb()
			check(sm != null and sm.get_shader_parameter("primary_albedo") != null, "rock " + rid + " has no library albedo")
			check(bb.size.length() > 0.2 and bb.size.length() < 200.0, "rock %s size %s (unit scale?)" % [rid, bb.size])
			if float(R.get("smooth", 0.0)) > 0.0:
				check(has_uv2, "rock " + rs + "/" + rid + " has no crease UV2 (no bevel)")
			if R.has("mesh_maps"):
				check(sm.get_shader_parameter("mesh_texture_normal") != null, "rock " + rid + " lost its baked normal atlas")
			r_rocks[rs + "/" + rid] = [snappedf(bb.size.x, 0.1), snappedf(bb.size.y, 0.1), snappedf(bb.size.z, 0.1)]
			node.free()
	rep["rocks"] = r_rocks
	check(not lic or r_rocks.size() >= 35, "only %d rocks loaded" % r_rocks.size())
	# ---- negative: an unknown set must not draw (the material has no maps)
	var bad := KTP.lib_material({"lib": "no.such.set", "tile": 1.0})
	check(bad.get_shader_parameter("albedo_tex") == null, "an unknown library set came back with a map")
	var good_m := KTP.lib_material({"lib": "wood.timber", "tile": 1.2})
	check(good_m.get_shader_parameter("albedo_tex") != null, "wood.timber has no albedo map (LFS pointer?)")
	_without_licensed(C)
	print("third-party report ", JSON.stringify(rep))
	if fails.is_empty():
		print("THIRD-PARTY IMPORT PASS")
	else:
		for f in fails:
			print("FAIL ", f)
		print("THIRD-PARTY IMPORT FAIL %d" % fails.size())
	quit(0 if fails.is_empty() else 1)


## the licensed submodule taken away (as in a public checkout): its sets, rocks and decals give null without an error, the
## public sets still load; the negative: with it back, the same harbour piece loads
func _without_licensed(C: Dictionary) -> void:
	var had := KTP._licensed
	KTP._licensed = 0
	KTP._decals = {}
	KTP._rock_shader = null
	KTP._rock_mats = {}
	KTP._rock_meshes = {}
	check(KTP.decal_index().is_empty(), "without the licensed packs the decal index is not empty")
	check(KTP.decal("Decal_Wall_Moss_02") == null, "without the licensed packs a decal loaded")
	check(not KTP.set_present("egypt-harbour") and not KTP.set_present("psx"), "licensed sets still count as present")
	var hp: String = (C["sets"]["egypt-harbour"]["pieces"] as Array)[0]
	check(KTP.piece("egypt-harbour", hp) == null, "without the licensed packs a harbour piece loaded")
	check(KTP.rock("psx", (C["rock_sets"]["psx"]["rocks"] as Array)[0], "granite_moss") == null, "without the licensed packs a rock loaded")
	check(KTP.rock_material("psx", "granite_moss") == null, "without the licensed packs a rock material was made")
	var mp: String = (C["sets"]["medieval"]["pieces"] as Array)[0]
	var m := KTP.piece("medieval", mp)
	check(m != null, "a public piece did not load without the licensed packs")
	if m != null:
		m.free()
	KTP._licensed = had
	if had == 1:
		var h := KTP.piece("egypt-harbour", hp)
		check(h != null, "with the licensed packs back the harbour piece did not load")
		if h != null:
			h.free()


## every surface of a set that keeps its own maps draws an albedo map (no flat grey from a lost texture path)
## every surface has a map: the pack's own albedo, a library surface (a flat material the set names in "materials"), or
## a material the set keeps flat by design ("flat": flames, lamp glow, water)
func _own_mapped(n: Node, flat: Array = []) -> bool:
	var any := false
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		for s in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(s)
			if m is ShaderMaterial:
				any = true
				continue
			var bm := m as BaseMaterial3D
			if bm == null or (bm.albedo_texture == null and not flat.has(bm.resource_name)):
				return false
			any = true
	return any


func _scan(n: Node) -> Dictionary:
	var out := {"tris": 0, "mats": [], "bodies": 0, "uv2": 0, "anims": [], "skins": 0}
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		if c is CollisionShape3D:
			out["bodies"] += 1
		if c is Skeleton3D:
			out["skins"] += 1
		if c is AnimationPlayer:
			for a in (c as AnimationPlayer).get_animation_list():
				(out["anims"] as Array).append(a)
		var mi := c as MeshInstance3D
		if mi != null and mi.mesh != null:
			for s in mi.mesh.get_surface_count():
				var m := mi.mesh.surface_get_material(s)
				var nm := m.resource_name if m != null else "-"
				if not (out["mats"] as Array).has(nm):
					(out["mats"] as Array).append(nm)
				var a := mi.mesh.surface_get_arrays(s)
				out["tris"] += (a[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3 if a[Mesh.ARRAY_INDEX] != null else (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
				if a[Mesh.ARRAY_TEX_UV2] != null and (a[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() > 0:
					out["uv2"] += 1
	return out
