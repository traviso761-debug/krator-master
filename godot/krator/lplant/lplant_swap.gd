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
		var tr: Variant = v["tris"]
		out[pk] = {"mesh": scaled[sk], "key": key, "seed": int(v["seed"]), "lod": lod, "s": s, "centre": v["centre"],
			"radius": float(v["radius"]), "tris": int((tr as Array)[lod]) if tr is Array else int(tr), "kit_tris": int(j[4])}
	return out


## on the main thread: each baked prototype's material, and its parts replaced. Returns {protos, species, tris, kit_tris}
static func adopt(protos: Dictionary, baked: Dictionary) -> Dictionary:
	var st := {"protos": 0, "species": 0, "tris": 0, "kit_tris": 0}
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
