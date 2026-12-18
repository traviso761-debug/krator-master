extends RefCounted
## KLPLANT's trees in place of the kit's (the owner, 2026-12-16: "yes, behind a switch"; 2026-12-17: "yes, do that", on by
## default once baked off the main thread): every prototype of a species KLPLANT grows (lplant_xanadu.gd's keys, less
## KEEP_KIT: the dawn redwood stays the kit's) has its parts replaced by one of KLPLANT's baked variants, scaled to the
## prototype's own height so the kit's placement (its sizes, its spacing, its zones) stands unchanged. A hero prototype
## (its key ends "|2", drawn near) takes LOD 1, a mid one LOD 2 (LOD 0 drew 11 times the kit's triangles).
## In two halves, so the open world never waits on it (the bake was 12 to 21 s on the main thread):
##   var job := KLPlantSwap.plan(protos, by_species, keys)        # main thread: what to bake (plain data, copied)
##   var baked := KLPlantSwap.bake(job, 7)                          # a worker: the meshes, scaled (no texture is made)
##   var st := KLPlantSwap.adopt(protos, baked)                      # main thread: the materials, and the parts replaced
## swap_protos() does all three at once (the tests, a scene with no worker).
## The realistic tree shader reads its crown's centre and reach in the mesh's frame: a scaled variant gets its own copy
## of the material with both scaled.

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLX := preload("res://krator/lplant/lplant_xanadu.gd")

const VARIANTS := 3
const KImpostor := preload("res://krator/kimpostor.gd")
## THE FAR TIER (the owner, 2026-12-17, from CosmoTreeGen's impostors): a mid tree past IMP_R draws as an octahedral
## impostor of its variant, two triangles (krator/kimpostor.gd's software baker: a worker can run it), baked once a variant
## from its coarsest LOD and kept in the disk cache beside the meshes. KRATOR_LPLANT_IMPOSTORS=0 turns it off
const IMP_R := 320.0
const IMP_LOD := 2
const IMP_GRID := 8
const IMP_TILE := 48
## the leaves' colour in the bake: realistic_tree lights a leaf as an edge-lit card through a crown's light gradient (dark at
## its heart), so the mesh reads much darker and greener than its card lit plainly; the first bake (white) drew beige crowns
## beside green ones (the owner's far shot, 2026-12-17). IMP_VER is in the cache's name: raise it when the bake changes
const IMP_LEAF_K := Color(0.5, 0.6, 0.55)
const IMP_VER := 2
static var _mats := {}


## the species keys the switch names: "*" (every key KLPLANT grows, less the kit's keepers) or a list
static func keys_for(spec: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	var all: Array = KLX.keys()
	for k_v: Variant in all:
		var k := str(k_v)
		if KLX.keeps_kit(k):
			continue
		if spec == PackedStringArray(["*"]) or spec.has(k):
			out.append(k)
	return out


## what to bake: [[species, pkey, lod, height], ...] for every prototype not yet swapped (read from protos on the main
## thread; the worker never touches protos)
static func plan(protos: Dictionary, by_species: Dictionary, keys: PackedStringArray) -> Array:
	var job: Array = []
	for key in keys:
		var d: Dictionary = by_species.get(key, {})
		for tier: String in ["hero", "mid"]:
			for k_v: Variant in (d.get(tier, []) as Array):
				var pk := str(k_v)
				if not protos.has(pk):
					continue
				var pr: Dictionary = protos[pk]
				var parts: Array = pr.get("parts", [])
				# once only: xa_flora adopts its library more than once
				if not parts.is_empty() and bool((parts[0] as Dictionary).get("lplant_tree", false)):
					continue
				var tris := 0
				for pt_v: Variant in parts:
					var m: Variant = (pt_v as Dictionary).get("mesh")
					if m is Mesh:
						tris += _tri_count(m as Mesh)
				# LOD 1 near, 2 mid (LOD 0 near was 3.2 M triangles, the kit's 0.28 M; 2026-12-17)
				job.append([key, pk, 1 if pk.ends_with("|2") or tier == "hero" else 2, float(pr.get("H", 0.0)), tris])
	return job


## the meshes, on a worker: {pkey: {mesh, key, seed, lod, s, centre, radius, tris, kit_tris}}
static func bake(job: Array, seed: int) -> Dictionary:
	var out := {}
	var scaled := {}
	for j_v: Variant in job:
		var j: Array = j_v
		var key := str(j[0])
		var vs: Array = KLPlantLib.variants("xa." + key, seed, VARIANTS, 3, false)
		if vs.is_empty():
			continue
		var pk := str(j[1])
		# the variant by the prototype's key (stable whatever order the job lists them in)
		var v: Dictionary = vs[absi(hash(pk)) % vs.size()]
		var meshes: Array = v["meshes"]
		var lod := mini(int(j[2]), meshes.size() - 1)
		var bh := maxf(0.5, (meshes[0] as Mesh).get_aabb().end.y)
		var H := float(j[3])
		var s := (H if H > 0.0 else bh) / bh
		var sk := "%s|%d|%d|%.2f" % [key, int(v["seed"]), lod, s]
		if not scaled.has(sk):
			scaled[sk] = _scale_mesh(meshes[lod], s)
		var imp := {}
		if int(j[2]) >= 1 and OS.get_environment("KRATOR_LPLANT_IMPOSTORS") != "0":
			var ik := "%s|%d" % [key, int(v["seed"])]
			if not scaled.has(ik):
				scaled[ik] = _bake_impostor(key, seed, vs.find(v), v)
			imp = scaled[ik]
		var tr: Variant = v["tris"]
		out[pk] = {"mesh": scaled[sk], "key": key, "seed": int(v["seed"]), "lod": lod, "s": s, "centre": v["centre"],
			"radius": float(v["radius"]), "tris": int((tr as Array)[lod]) if tr is Array else int(tr), "kit_tris": int(j[4]), "imp": imp}
	return out


## on the main thread: each baked prototype's material, and its parts replaced. Returns {protos, species, tris, kit_tris}
static func adopt(protos: Dictionary, baked: Dictionary) -> Dictionary:
	var st := {"protos": 0, "species": 0, "tris": 0, "kit_tris": 0, "far": {}}
	var sp := {}
	for pk: String in baked.keys():
		if not protos.has(pk):
			continue
		var b: Dictionary = baked[pk]
		var mk := "%s|%d|%.2f" % [b["key"], b["seed"], b["s"]]
		if not _mats.has(mk):
			var pr := KLPlantLib.preset("xa." + str(b["key"]))
			var c: Vector3 = b["centre"]
			var s := float(b["s"])
			_mats[mk] = KLPlantLib.material(pr, c * s, float(b["radius"]) * s)
		(protos[pk] as Dictionary)["parts"] = [{"mesh": b["mesh"], "material": _mats[mk], "use_colors": false, "lplant_tree": true}]
		st["protos"] += 1
		var imp: Dictionary = b.get("imp", {})
		if not imp.is_empty() and pk.ends_with("|1"):
			var ipk := pk.left(pk.length() - 1) + "3"
			var im := _imp_material(imp, float(b["s"]))
			var pr0: Dictionary = protos[pk]
			protos[ipk] = {"H": pr0.get("H", 0.0), "crown_r": pr0.get("crown_r", 0.0),
				"parts": [{"mesh": im[0], "material": im[1], "use_colors": false, "lplant_tree": true, "impostor": true}]}
			(st["far"] as Dictionary)[pk] = ipk
		st["tris"] += int(b["tris"])
		st["kit_tris"] += int(b["kit_tris"])
		sp[b["key"]] = true
	st["species"] = sp.size()
	return st


## all three at once (the tests; a scene with no worker)
static func swap_protos(protos: Dictionary, by_species: Dictionary, keys: PackedStringArray, seed: int) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var st := adopt(protos, bake(plan(protos, by_species, keys), seed))
	st["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return st


## one variant's impostor: {albedo_image, normal_depth_image, base material, bound_center, bound_radius, grid_n, tile_px},
## read from the disk cache or baked from its coarsest LOD split into wood and leaves (the baker reads one image a part
## through the part's own UVs, and multiplies vertex colours in: KLPLANT's colours are flags, so both parts are white)
static func _bake_impostor(key: String, seed: int, vi: int, v: Dictionary) -> Dictionary:
	var pname := "xa." + key
	var pr := KLPlantLib.preset(pname)
	var dk := KLPlantLib._disk_key(pname, pr, seed, 3)
	var cp := "%s%s_v%d_imp%d_%d_c%d" % [KLPlantLib.DISK_DIR, dk, vi, IMP_GRID, IMP_TILE, IMP_VER] if dk != "" else ""
	if cp != "" and FileAccess.file_exists(cp + ".json"):
		var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(cp + ".json"))
		var ai := Image.load_from_file(ProjectSettings.globalize_path(cp + ".alb.png"))
		var ni := Image.load_from_file(ProjectSettings.globalize_path(cp + ".nd.png"))
		if meta is Dictionary and ai != null and ni != null:
			var m: Dictionary = meta
			var bc: Array = m["c"]
			var out := KImpostor._assemble_impostor_resources(ai, ni, IMP_GRID, IMP_TILE, Vector3(bc[0], bc[1], bc[2]), float(m["r"]), int(m["occ"]))
			out["cached"] = true
			return out
	var meshes: Array = v["meshes"]
	var mesh: Mesh = meshes[mini(IMP_LOD, meshes.size() - 1)]
	var parts := _impostor_parts(mesh, pr)
	if parts.is_empty():
		return {}
	var out := KImpostor.bake_octahedral(parts, IMP_GRID, IMP_TILE)
	if cp != "" and not out.is_empty():
		var ai: Image = (out["albedo_image"] as Image).duplicate()
		var ni: Image = (out["normal_depth_image"] as Image).duplicate()
		ai.clear_mipmaps()
		ni.clear_mipmaps()
		DirAccess.make_dir_recursive_absolute(KLPlantLib.DISK_DIR)
		ai.save_png(cp + ".alb.png")
		ni.save_png(cp + ".nd.png")
		var c: Vector3 = out["bound_center"]
		var f := FileAccess.open(cp + ".json", FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify({"c": [c.x, c.y, c.z], "r": out["bound_radius"], "occ": out["occupied_views"]}))
	return out


## the baker's parts from one KLPLANT mesh: the wood (COLOR (1, 0, 0)) with the bark's albedo through its own UVs, the
## leaves with their UVs moved into their atlas cell (realistic_tree.gdshader's KRATOR 3), each in its preset's tint
static func _impostor_parts(mesh: Mesh, pr: Dictionary) -> Array:
	var cells := 3.0 if int(pr.get("leaf_cells", 9)) == 9 else 1.0
	var wv := PackedVector3Array(); var wn := PackedVector3Array(); var wu := PackedVector2Array()
	var lv := PackedVector3Array(); var ln := PackedVector3Array(); var lu := PackedVector2Array()
	for si in mesh.get_surface_count():
		var arr: Array = mesh.surface_get_arrays(si)
		var vx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nx: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var ux: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var cx: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var nt := ix.size() / 3 if not ix.is_empty() else vx.size() / 3
		for ti in nt:
			var i0 := ix[ti * 3] if not ix.is_empty() else ti * 3
			var c0: Color = cx[i0] if i0 < cx.size() else Color(0, 0, 0)
			var wood := c0.r > 0.99 and c0.g < 0.01 and c0.b < 0.01
			for q in 3:
				var ii := ix[ti * 3 + q] if not ix.is_empty() else ti * 3 + q
				var n: Vector3 = nx[ii] if ii < nx.size() else Vector3.UP
				var uv: Vector2 = ux[ii] if ii < ux.size() else Vector2.ZERO
				if wood:
					wv.append(vx[ii]); wn.append(n); wu.append(uv)
				else:
					var ci := floorf(c0.b * 8.0 + 0.5)
					var cell := Vector2(fmod(ci, cells), floorf(ci / cells))
					var cuv := Vector2(clampf(uv.x, 0.002, 0.998), clampf(1.0 - uv.y, 0.002, 0.998))
					lv.append(vx[ii]); ln.append(n); lu.append((cell + cuv) / cells)
	var out: Array = []
	var bark := str(pr.get("bark", "bark.smooth"))
	var bt: Color = pr.get("bark_tint", Color.WHITE)
	var lt: Color = pr.get("tint", Color.WHITE)
	for part: Array in [[wv, wn, wu, KLPlantLib._leaf_tex(bark, float(pr.get("bark_con", 1.0)), float(pr.get("bark_sat", 1.0))), bt, 0.0],
			[lv, ln, lu, KLPlantLib._leaf_tex(str(pr.get("leaf", "card.orchard.small"))), lt * IMP_LEAF_K, 0.4]]:
		if (part[0] as PackedVector3Array).is_empty():
			continue
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = part[0]
		a[Mesh.ARRAY_NORMAL] = part[1]
		a[Mesh.ARRAY_TEX_UV] = part[2]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var tex: Texture2D = part[3]
		out.append({"mesh": am, "image": tex.get_image() if tex != null else null, "tint": part[4], "alpha_cut": part[5],
			"dome_center": Vector3.ZERO, "dome_k": 0.0})
	return out


## an impostor at a prototype's scale: its quad and a copy of its material with the bounds scaled (the textures shared)
static func _imp_material(imp: Dictionary, s: float) -> Array:
	var ck := "imp|%d|%.3f" % [(imp["albedo_tex"] as Object).get_instance_id(), s]
	if _mats.has(ck):
		return _mats[ck]
	var m := (imp["material"] as ShaderMaterial).duplicate() as ShaderMaterial
	var c: Vector3 = imp["bound_center"]
	var r := float(imp["bound_radius"])
	m.set_shader_parameter("bound_center", c * s)
	m.set_shader_parameter("bound_radius", r * s)
	var q := KImpostor._build_impostor_quad_mesh(m, c * s, r * s)
	_mats[ck] = [q, m]
	return _mats[ck]


## the far tier's split, on the lattice's worker: each swapped mid prototype's trees past IMP_R move to its impostor
static func far_key(far: Dictionary, pkey: String, d: float) -> String:
	return str(far[pkey]) if d > IMP_R and far.has(pkey) else pkey


static func _tri_count(m: Mesh) -> int:
	var n := 0
	for si in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(si)
		var ix: Variant = arr[Mesh.ARRAY_INDEX]
		if ix is PackedInt32Array and (ix as PackedInt32Array).size() > 0:
			n += (ix as PackedInt32Array).size() / 3
		else:
			n += (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return n


## a copy of a mesh with every vertex scaled about the root (a uniform scale keeps the normals)
static func _scale_mesh(m: Mesh, s: float) -> ArrayMesh:
	var out := ArrayMesh.new()
	for si in m.get_surface_count():
		var arr: Array = m.surface_get_arrays(si)
		var vx: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i in vx.size():
			vx[i] *= s
		arr[Mesh.ARRAY_VERTEX] = vx
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out
