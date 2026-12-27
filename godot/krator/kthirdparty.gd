extends RefCounted
## THE THIRD-PARTY PIECES, RETEXTURED (godot/assets/third-party: INTAKE.md, pieces.json). The packs' low-poly pieces come in
## with flat or stylised trim-sheet looks; Krator draws them with its own material library instead:
##   const KTP := preload("res://krator/kthirdparty.gd")
##   var n: Node3D = KTP.piece("medieval", "Prop_Wagon")            # retextured from the library, edges bevelled
##   var raw: Node3D = KTP.piece("medieval", "Prop_Wagon", false)     # the pack's own materials (stripped of maps)
## Per surface whose source material pieces.json names: the mesh gets box-projected UVs in metres over the set's tile (the
## trim sheet's UVs mean nothing to a library tile), the crease UV2 the library shader bevels by (KratorKmat.bake_crease_uv2),
## and the library surface (KratorKmat._material on the set's own maps in core/materials/library). Skinned meshes keep
## their bones and weights (the UVs are made on the bind pose); bevel 0 leaves creatures smooth.
## Decals: decal(name) gives the city-decal scene by its index name (licensed/city-decals/index.json).
## The packs whose licences forbid redistribution (the decals, the Egypt harbour, the rock sets and their shader) live in
## the private submodule assets/third-party/licensed (README.md there; godot/assets/third-party/README.md). Without it
## checked out, set_present() is false for their sets, piece(), rock() and decal() give null without an error, and the
## rest of the game runs as before.

const ROOT := "res://assets/third-party"
const LICENSED := ROOT + "/licensed"
static var _licensed := -1
static var _cfg: Dictionary = {}
static var _decals: Dictionary = {}
static var _mats := {}


static func cfg() -> Dictionary:
	if _cfg.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(ROOT + "/pieces.json"))
		_cfg = d if d is Dictionary else {}
	return _cfg


static func set_of(set_id: String) -> Dictionary:
	return (cfg().get("sets", {}) as Dictionary).get(set_id, {})


static func path_of(set_id: String, piece_id: String) -> String:
	var S := set_of(set_id)
	return "%s/%s/%s.%s" % [ROOT, S.get("dir", ""), piece_id, S.get("ext", "gltf")]


## the private submodule of licensed packs is checked out (its README is the marker). KRATOR_NO_LICENSED=1 runs a scene as
## a public checkout sees it (a shot or a test of the CC0 fallbacks)
static func licensed_present() -> bool:
	if _licensed < 0:
		_licensed = 1 if FileAccess.file_exists(LICENSED + "/README.md") and OS.get_environment("KRATOR_NO_LICENSED") != "1" else 0
		if _licensed == 0:
			print("KThirdParty: the licensed packs (", LICENSED, ") are not checked out: their sets are skipped")
	return _licensed == 1


## a set (pieces.json "sets" or "rock_sets") can be drawn: it is public, or it is licensed and the submodule is here
static func set_present(set_id: String) -> bool:
	var S := set_of(set_id)
	if S.is_empty():
		S = (cfg().get("rock_sets", {}) as Dictionary).get(set_id, {})
	var where := str(S.get("dir", S.get("file", "")))
	return not where.begins_with("licensed/") or licensed_present()


## a piece as a scene; retex false keeps the pack's own (map-less) materials
## variant: a key of the set's "variants" (pieces.json): its materials replace the set's own for this piece (the Ancient
## pieces in white, or in light and mid metallic greys)
static func piece(set_id: String, piece_id: String, retex := true, variant := "") -> Node3D:
	if not set_present(set_id):
		return null
	var ps := load(path_of(set_id, piece_id)) as PackedScene
	if ps == null:
		push_error("KThirdParty: no piece " + path_of(set_id, piece_id))
		return null
	var n := ps.instantiate() as Node3D
	# A PIECE IS COPIED BY duplicate() (KDocks, the camps): of a scene's root that instances the scene's file again, and with the
	# file let go of (a copy is all that is kept) reads it from the disk and sends its meshes to the GPU each time. Erehwon's port,
	# 2,037 pieces: 109 s, the game at 9 frames a second (2026-12-24). A piece is its own from here: no file behind it
	n.scene_file_path = ""
	var S := set_of(set_id)
	if variant != "":
		var V: Dictionary = (S.get("variants", {}) as Dictionary).get(variant, {})
		if V.is_empty():
			push_error("KThirdParty: no variant %s of %s" % [variant, set_id])
		else:
			S = S.duplicate(true)
			(S["materials"] as Dictionary).merge(V, true)
	# a hard-surface piece the pack shipped without a collision mesh (-convcolonly) gets a convex hull of what it draws
	# a set that names its collision ("trimesh": architecture with openings a hull would close) gets it per mesh
	if str(S.get("collision", "")) == "trimesh":
		_add_trimesh(n)
	elif float(S.get("bevel", 0.0)) > 0.0 and n.find_children("*", "CollisionShape3D", true, false).is_empty():
		_add_hull(n)
	# an own_maps set keeps the pack's maps; the flat-coloured materials it names (the pack left them without a map)
	# take library surfaces all the same, since retexture() touches only the materials named
	if retex and (not bool(S.get("own_maps", false)) or not (S.get("materials", {}) as Dictionary).is_empty()):
		retexture(n, S)
	return n


static func _add_trimesh(n: Node3D) -> void:
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var sh := mi.mesh.create_trimesh_shape()
		if sh == null:
			continue
		sh.backface_collision = true
		var body := StaticBody3D.new()
		body.name = "TrimeshBody"
		var cs := CollisionShape3D.new()
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)


static func _add_hull(n: Node3D) -> void:
	var pts := PackedVector3Array()
	for mi: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var xf := _rel_xf(mi, n)
		for s in mi.mesh.get_surface_count():
			for v: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				pts.append(xf * v)
	if pts.size() < 4:
		return
	var body := StaticBody3D.new()
	body.name = "HullBody"
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	body.add_child(cs)
	n.add_child(body)


## the library directory of a set (outside res://: core/materials/library)
static func lib_dir(lib: String) -> String:
	return ProjectSettings.globalize_path("res://").path_join("../core/materials/library/" + lib).simplify_path()


## the library surface for one entry of pieces.json ({lib, tile, tint}), made once per entry
static func lib_material(e: Dictionary) -> ShaderMaterial:
	var key := JSON.stringify(e)
	if _mats.has(key):
		return _mats[key]
	var dir := lib_dir(str(e["lib"]))
	var mpath := dir.path_join("meta.json")
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(mpath)) if FileAccess.file_exists(mpath) else null
	if meta == null:
		push_warning("KThirdParty: no library set " + str(e["lib"]))
	var rec: Dictionary = (meta as Dictionary).get("record", {}) if meta is Dictionary else {}
	var maps: Dictionary = (meta as Dictionary).get("maps", {}) if meta is Dictionary else {}
	var tile := float(e.get("tile", (rec.get("scale", [2.0, 2.0]) as Array)[0]))
	var F := {
		"lib": e["lib"], "files": maps, "scale": [tile, tile], "metal": float(rec.get("metal", 0.0)),
		"normalScale": float(e.get("normal", 1.0)),
	}
	var sm := KratorKmat._material(F, null, dir, {}, false, false)
	if e.has("tint"):
		var c := Color.html(str(e["tint"])).srgb_to_linear()
		sm.set_shader_parameter("colour", Vector3(c.r, c.g, c.b))
	sm.set_shader_parameter("tint", false)   # no vertex colours on these pieces
	sm.set_meta("ktp_tile", tile)
	_mats[key] = sm
	return sm


## box-projected UVs in metres / tile, from the surface's own (bind-pose) positions and normals
static func box_uvs(arrays: Array, tile: float) -> void:
	var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var nrm: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array else PackedVector3Array()
	var uv := PackedVector2Array()
	uv.resize(v.size())
	for i in v.size():
		var p: Vector3 = v[i] / tile
		var a: Vector3 = nrm[i].abs() if i < nrm.size() else Vector3.UP
		if a.y >= a.x and a.y >= a.z:
			uv[i] = Vector2(p.x, p.z)
		elif a.x >= a.z:
			uv[i] = Vector2(p.z, -p.y)
		else:
			uv[i] = Vector2(p.x, -p.y)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TANGENT] = null   # the library shader takes its frame from the derivatives


## every surface of every mesh under n whose material pieces.json names: library surface, metre UVs, bevel
static func retexture(n: Node, S: Dictionary) -> Dictionary:
	var mats: Dictionary = S.get("materials", {})
	var bevel := float(S.get("bevel", 0.0))
	var out := {"surfaces": 0, "retextured": 0, "kept": []}
	var stack: Array[Node] = [n]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		for k in c.get_children():
			stack.append(k)
		var mi := c as MeshInstance3D
		if mi == null or not (mi.mesh is ArrayMesh):
			continue
		var src := mi.mesh as ArrayMesh
		if src.get_blend_shape_count() > 0:
			continue
		var dst := ArrayMesh.new()
		var any := false
		for s in src.get_surface_count():
			out["surfaces"] += 1
			var m := mi.get_surface_override_material(s)
			if m == null:
				m = src.surface_get_material(s)
			var name := m.resource_name if m != null else ""
			var arrays := src.surface_get_arrays(s)
			var e: Variant = mats.get(name)
			if e is Dictionary and src.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES:
				var lm := lib_material(e as Dictionary)
				box_uvs(arrays, float(lm.get_meta("ktp_tile")))
				arrays[Mesh.ARRAY_TEX_UV2] = null
				var mat: Material = lm
				if bevel > 0.0 and KratorKmat.bake_crease_uv2(arrays):
					mat = KratorKmat.beveled(lm, bevel)
				dst.add_surface_from_arrays(src.surface_get_primitive_type(s), arrays)
				dst.surface_set_material(dst.get_surface_count() - 1, mat)
				out["retextured"] += 1
				any = true
			else:
				dst.add_surface_from_arrays(src.surface_get_primitive_type(s), arrays)
				dst.surface_set_material(dst.get_surface_count() - 1, m)
				if not (out["kept"] as Array).has(name):
					(out["kept"] as Array).append(name)
			dst.surface_set_name(dst.get_surface_count() - 1, src.surface_get_name(s))
		if any:
			for s in src.get_surface_count():
				mi.set_surface_override_material(s, null)
			mi.mesh = dst
	return out


## ---------------------------------------------------------------- rocks
## A rock from a third-party rock set (pieces.json "rock_sets"), dressed in a look (pieces.json "rock_looks": a primary
## library rock set and optionally a secondary one, moss, snow or sand, laid on its up-facing parts) on
## licensed/rocks/rock_triplanar.gdshader. A set with baked mesh maps (the Godot Cliffs & Rocks pack) keeps them under the
## library detail; a set without (PSX, Dark Isles) has its facets welded smooth and its arrises bevelled
## (KratorKmat.smooth_and_bevel_rock_mesh, then the shader's crease bevel). With a StaticBody3D (two-sided trimesh).
## Every rock set and the shader are in the licensed submodule: without it rock() and the materials give null.
##   var r: Node3D = KTP.rock("godot-rock-pack-1", "cliff_a", "granite_moss")
const ROCK_SHADER_PATH := LICENSED + "/rocks/rock_triplanar.gdshader"
static var _rock_shader: Shader = null
static var _rock_mats := {}
static var _rock_meshes := {}
static var _rock_tex := {}


static func rock_ids(set_id: String) -> Array:
	var R: Dictionary = (cfg().get("rock_sets", {}) as Dictionary).get(set_id, {})
	return R.get("rocks", [])


static func _abs_tex(path: String, role: String) -> Texture2D:
	var k := path + "|" + role
	if not _rock_tex.has(k):
		_rock_tex[k] = KratorCook.texture_file(path, role) if FileAccess.file_exists(path) else null
	return _rock_tex[k]


static func _lib_maps(lib: String) -> Dictionary:
	var dir := lib_dir(lib)
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir.path_join("meta.json")))
	if not (meta is Dictionary):
		return {}
	var maps: Dictionary = (meta as Dictionary).get("maps", {})
	var rec: Dictionary = (meta as Dictionary).get("record", {})
	return {
		"albedo": _abs_tex(dir.path_join(str(maps.get("map", "albedo.jpg"))), "albedo"),
		"normal": _abs_tex(dir.path_join(str(maps.get("normalMap", "normal.jpg"))), "normal"),
		"rough": _abs_tex(dir.path_join(str(maps.get("roughnessMap", "roughness.png"))), "data"),
		"tile": float((rec.get("scale", [2.0, 2.0]) as Array)[0]),
	}


static func rock_material(set_id: String, look: String) -> ShaderMaterial:
	return rock_material_def(set_id, look, (cfg().get("rock_looks", {}) as Dictionary).get(look, {}))


## a rock material from a look record given whole ({primary, secondary, ...}), cached by key; the scatter's looks
## (rocks.json "looks", krator/rocks/krock_catalog.gd) come this way. extra: shader parameters set on top (not part of the key)
static func rock_material_def(set_id: String, key_look: String, L: Dictionary, extra := {}) -> ShaderMaterial:
	var key := set_id + "|" + key_look
	if _rock_mats.has(key):
		return _rock_mats[key]
	if _rock_shader == null:
		if not licensed_present() or not ResourceLoader.exists(ROCK_SHADER_PATH):
			return null
		_rock_shader = load(ROCK_SHADER_PATH) as Shader
	var R: Dictionary = (cfg().get("rock_sets", {}) as Dictionary).get(set_id, {})
	var sm := ShaderMaterial.new()
	sm.shader = _rock_shader
	var p := _lib_maps(str(L.get("primary", "rock.granite.tor")))
	sm.set_shader_parameter("primary_albedo", p.get("albedo"))
	sm.set_shader_parameter("primary_normal", p.get("normal"))
	sm.set_shader_parameter("primary_rough", p.get("rough"))
	sm.set_shader_parameter("primary_tile_m", float(L.get("primary_tile", p.get("tile", 2.0))))
	if L.has("secondary"):
		var s := _lib_maps(str(L["secondary"]))
		sm.set_shader_parameter("has_secondary", s.get("albedo") != null)
		sm.set_shader_parameter("secondary_albedo", s.get("albedo"))
		sm.set_shader_parameter("secondary_normal", s.get("normal"))
		sm.set_shader_parameter("secondary_rough", s.get("rough"))
		sm.set_shader_parameter("secondary_tile_m", float(L.get("secondary_tile", s.get("tile", 1.5))))
		for k in ["secondary_height_offset", "secondary_height_scale", "directional_mask_offset", "directional_mask_width"]:
			if L.has(k):
				sm.set_shader_parameter(k, float(L[k]))
	var mm: Dictionary = R.get("mesh_maps", {})
	if not mm.is_empty():
		var base := ProjectSettings.globalize_path(ROOT)
		sm.set_shader_parameter("has_mesh_maps", true)
		sm.set_shader_parameter("mesh_texture_normal", _abs_tex(base.path_join(str(mm["normal"])), "normal"))
		sm.set_shader_parameter("mesh_texture_oc", _abs_tex(base.path_join(str(mm["oc"])), "data"))
	var bevel := float(R.get("bevel", 0.0))
	if bevel > 0.0:
		sm.set_shader_parameter("crease_uv2", true)
		sm.set_shader_parameter("edge_bevel", bevel)
	for k: String in extra:
		sm.set_shader_parameter(k, extra[k])
	_rock_mats[key] = sm
	return sm


## a rock's mesh (smoothed and bevelled where the set asks), made once
static func rock_mesh(set_id: String, rock_id: String) -> ArrayMesh:
	var key := set_id + "|" + rock_id
	if _rock_meshes.has(key):
		return _rock_meshes[key]
	var R: Dictionary = (cfg().get("rock_sets", {}) as Dictionary).get(set_id, {})
	if not set_present(set_id):
		return null
	var path := ROOT + "/" + (str(R["file"]) if R.has("file") else "%s/%s.%s" % [R.get("dir", ""), rock_id, R.get("ext", "glb")])
	var ps := load(path) as PackedScene
	if ps == null:
		push_error("KThirdParty: no rock " + path)
		return null
	var scene := ps.instantiate()
	var holder: Node = scene.find_child(rock_id, true, false) if R.has("file") else scene
	var mesh: ArrayMesh = null
	if holder != null:
		var mis := holder.find_children("*", "MeshInstance3D", true, false)
		if holder is MeshInstance3D:
			mis.push_front(holder)
		if not mis.is_empty():
			mesh = (mis[0] as MeshInstance3D).mesh as ArrayMesh
			# an FBX's mesh node may carry the unit scale or a rotation: bake it into the vertices
			var xf := (mis[0] as Node3D).global_transform if (mis[0] as Node3D).is_inside_tree() else _rel_xf(mis[0] as Node3D, scene as Node3D)
			if R.has("file"):
				xf.origin = Vector3.ZERO   # the pack lays its rocks out in a row; each is drawn at its own origin
			if not xf.is_equal_approx(Transform3D.IDENTITY):
				mesh = _baked(mesh, xf)
	scene.free()
	if mesh != null and float(R.get("smooth", 0.0)) > 0.0:
		mesh = KratorKmat.smooth_and_bevel_rock_mesh(mesh, float(R["smooth"]))
	_rock_meshes[key] = mesh
	return mesh


static func _rel_xf(n: Node3D, top: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != top:
		if c is Node3D:
			xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


static func _baked(src: ArrayMesh, xf: Transform3D) -> ArrayMesh:
	var out := ArrayMesh.new()
	var nb := xf.basis.inverse().transposed()
	for s in src.get_surface_count():
		var a := src.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i] = xf * v[i]
		a[Mesh.ARRAY_VERTEX] = v
		if a[Mesh.ARRAY_NORMAL] is PackedVector3Array:
			var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
			for i in n.size():
				n[i] = (nb * n[i]).normalized()
			a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_TANGENT] = null
		if xf.basis.determinant() < 0.0 and a[Mesh.ARRAY_INDEX] is PackedInt32Array:
			var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
			for t in range(0, ix.size() - 2, 3):
				var tmp := ix[t + 1]
				ix[t + 1] = ix[t + 2]
				ix[t + 2] = tmp
			a[Mesh.ARRAY_INDEX] = ix
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), a)
	return out


static func rock(set_id: String, rock_id: String, look: String, collide := true) -> Node3D:
	var mesh := rock_mesh(set_id, rock_id)
	if mesh == null:
		return null
	var root := Node3D.new()
	root.name = rock_id
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = rock_material(set_id, look)
	root.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := mesh.create_trimesh_shape()
		sh.backface_collision = true
		cs.shape = sh
		body.add_child(cs)
		root.add_child(body)
	return root


## ---------------------------------------------------------------- decals
static func decal_index() -> Dictionary:
	if _decals.is_empty() and licensed_present():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(LICENSED + "/city-decals/index.json"))
		if d is Dictionary:
			for e: Dictionary in d.get("decals", []):
				_decals[str(e["name"])] = e
	return _decals


## wall decals drawn rising from a wall's foot: their lower edge is a hard line, so they must sit on the ground
const FOOT_DECALS := ["RisingDamp", "Moss"]


## the height above the ground for a wall decal's centre: a foot decal (FOOT_DECALS) with its lower edge 4 cm into the
## ground, any other at `want`
static func wall_decal_y(decal_name: String, want: float) -> float:
	var e: Dictionary = decal_index().get(decal_name, {})
	for k: String in FOOT_DECALS:
		if decal_name.contains("_" + k + "_") and e.has("size_m"):
			# its lower edge 1.5 cm above the ground: lower, and the box reaches the ground and paints a strip on it
			return float((e["size_m"] as Array)[1]) * 0.5 + 0.015
	return want


## a city decal by its index name (Decal_Wall_Moss_02): a Decal at its real size; a wall decal projects along -Z onto a
## wall that faces +Z (turn it by atan2(n.x, n.z) for a wall whose outward normal is n), a ground decal straight down
static func decal(decal_name: String) -> Decal:
	var e: Dictionary = decal_index().get(decal_name, {})
	if e.is_empty():
		if licensed_present():
			push_error("KThirdParty: no decal " + decal_name)
		return null
	var ps := load(LICENSED + "/city-decals/" + str(e["scene"])) as PackedScene
	return ps.instantiate() as Decal if ps != null else null
