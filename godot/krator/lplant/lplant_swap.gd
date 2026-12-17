extends RefCounted
## KLPLANT's trees in place of the kit's (the owner, 2026-12-16: "yes, behind a switch"): every prototype of a species
## KLPLANT grows (lplant_xanadu.gd's keys, less KEEP_KIT: the dawn redwood stays the kit's) has its parts replaced by one
## of KLPLANT's baked variants, scaled to the prototype's own height so the kit's placement (its sizes, its spacing, its
## zones) stands unchanged. A hero prototype (its key ends "|2", drawn near) takes LOD 0, a mid one LOD 1.
##   var st := KLPlantSwap.swap_protos(protos, by_species, keys, 7)   # {protos, species, tris, ms}
## The realistic tree shader reads its crown's centre and reach in the mesh's frame: a scaled variant gets its own copy
## of the material with both scaled.

const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLX := preload("res://krator/lplant/lplant_xanadu.gd")

const VARIANTS := 3

static var _scaled := {}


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


static func swap_protos(protos: Dictionary, by_species: Dictionary, keys: PackedStringArray, seed: int) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var st := {"protos": 0, "species": 0, "tris": 0}
	for key in keys:
		var d: Dictionary = by_species.get(key, {})
		if d.is_empty():
			continue
		var vs: Array = KLPlantLib.variants("xa." + key, seed, VARIANTS)
		if vs.is_empty():
			continue
		st["species"] += 1
		var vi := 0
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
				var v: Dictionary = vs[vi % vs.size()]
				vi += 1
				var lod := 0 if pk.ends_with("|2") or tier == "hero" else 1
				var meshes: Array = v["meshes"]
				lod = mini(lod, meshes.size() - 1)
				var base: Mesh = meshes[lod]
				var bh := maxf(0.5, (meshes[0] as Mesh).get_aabb().end.y)
				var s := float(pr.get("H", bh)) / bh
				var sk := "%s|%d|%d|%.2f" % [key, int(v["seed"]), lod, s]
				if not _scaled.has(sk):
					_scaled[sk] = [_scale_mesh(base, s), _scale_mat(v["material"], v["centre"], float(v["radius"]), s)]
				var sm: Array = _scaled[sk]
				pr["parts"] = [{"mesh": sm[0], "material": sm[1], "use_colors": false, "lplant_tree": true}]
				st["protos"] += 1
				st["tris"] += int((v["tris"] as Array)[lod]) if v["tris"] is Array else int(v["tris"])
	st["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return st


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
		if m.surface_get_material(si) != null:
			out.surface_set_material(si, m.surface_get_material(si))
	return out


static func _scale_mat(m: ShaderMaterial, centre: Vector3, radius: float, s: float) -> ShaderMaterial:
	var c := m.duplicate() as ShaderMaterial
	c.set_shader_parameter("leaf_center_position", centre * s)
	c.set_shader_parameter("distance_from_center_factor_offset", -centre * s)
	c.set_shader_parameter("distance_from_center_factor", maxf(0.1, radius * s))
	return c
