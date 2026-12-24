extends RefCounted
## KLPLANT ON AN EXISTING TREE: twig sprays grown off a host's own wood (the biome kits' rod boughs and trunk), so the
## current method (rods + crown cards baked from the kits) and the new one combine on one plant.
##
## Points are drawn on the host's wood triangles, weighted by area, by height (upper wood first) and by reach from the
## trunk's axis (outer boughs first), each draw hashed from (the seed, the spray's index), never a draw order. At each a
## spray from a few baked templates (lplant_presets.twigs) is set with its base sunk in the wood, leaning out of the
## bough and up. All sprays are one mesh in the host's model space: a host prototype gains one part, drawn by the same
## MultiMesh transforms as its other parts (no new placement). Its material is the Realistic Tree material with the large
## wind off (the host's wood does not sway, so the spray's base stays in it).
##   var g := KLPlantGraft.graft([wood_mesh, ...], H, crown_r, seed)   # {mesh, material, sprays, tris, ms}
##   KLPlantGraft.graft_protos(protos, by_species, ["dawnredwood"], seed)  # appends a part to each prototype of those species

const KLPlant := preload("res://krator/lplant/lplant.gd")
const KLPlantLib := preload("res://krator/lplant/lplant_lib.gd")
const KLPresets := preload("res://krator/lplant/lplant_presets.gd")
const KRand := preload("res://tests/rand/krand.gd")

const TEMPLATES := 6
const MAX_SPRAYS := 120

static var _tpl_cache := {}


static func _templates(seed: int) -> Array:
	if _tpl_cache.has(seed):
		return _tpl_cache[seed]
	var g := KLPlant.new(KLPresets.twigs())
	var out: Array = []
	for k in range(TEMPLATES):
		out.append(g.build_buf(KLPlantLib.variant_seed(seed, "twigs", k), 0))
	_tpl_cache[seed] = out
	return out


## a mesh's triangles as [a, b, c, n] (model space), from every surface
static func _tris(mesh: Mesh, out: Array) -> void:
	for si in range(mesh.get_surface_count()):
		var arr := mesh.surface_get_arrays(si)
		var vv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nn: Variant = arr[Mesh.ARRAY_NORMAL]
		var ii: Variant = arr[Mesh.ARRAY_INDEX]
		var n_t := (ii as PackedInt32Array).size() / 3 if ii != null else vv.size() / 3
		for t in range(n_t):
			var i0 := (ii as PackedInt32Array)[t * 3] if ii != null else t * 3
			var i1 := (ii as PackedInt32Array)[t * 3 + 1] if ii != null else t * 3 + 1
			var i2 := (ii as PackedInt32Array)[t * 3 + 2] if ii != null else t * 3 + 2
			var n := Vector3.ZERO
			if nn != null and (nn as PackedVector3Array).size() == vv.size():
				var pn: PackedVector3Array = nn
				n = (pn[i0] + pn[i1] + pn[i2]).normalized()
			else:
				n = (vv[i1] - vv[i0]).cross(vv[i2] - vv[i0]).normalized()
			out.append([vv[i0], vv[i1], vv[i2], n])


## sprays on a host's wood: H its height, crown_r its crown's reach, `count` sprays (capped at MAX_SPRAYS)
static func graft(wood: Array, H: float, crown_r: float, seed: int, count: int = 48, h_min: float = 0.4) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var tris: Array = []
	for m_v: Variant in wood:
		if m_v is Mesh:
			_tris(m_v as Mesh, tris)
	count = mini(count, MAX_SPRAYS)
	var cdf := PackedFloat64Array()
	var acc := 0.0
	var top := 0.0
	for t_v: Variant in tris:
		var t: Array = t_v
		top = maxf(top, maxf((t[0] as Vector3).y, maxf((t[1] as Vector3).y, (t[2] as Vector3).y)))
	H = maxf(H, top) if top > 0.0 else H
	for t_v: Variant in tris:
		var t: Array = t_v
		var a: Vector3 = t[0]
		var b: Vector3 = t[1]
		var c: Vector3 = t[2]
		var n: Vector3 = t[3]
		var ctr := (a + b + c) / 3.0
		var area := 0.5 * (b - a).cross(c - a).length()
		var w := 0.0
		var hy := ctr.y / maxf(H, 0.01)
		if hy >= h_min and n.y > -0.35:
			var reach := Vector2(ctr.x, ctr.z).length() / maxf(crown_r, 0.5)
			w = area * pow(hy, 2.0) * (0.3 + minf(reach, 1.5))
		acc += w
		cdf.append(acc)
	var buf := KLPlant.Buf.new()
	var sprays := 0
	if acc > 0.0:
		var tpl := _templates(seed)
		var sz := clampf(H / 8.0, 1.0, 2.2)
		for k in range(count):
			var u := KRand.unit(KRand.hash_ints(seed, [k, 0])) * acc
			var ti := cdf.bsearch(u)
			ti = clampi(ti, 0, tris.size() - 1)
			var t: Array = tris[ti]
			var r1 := KRand.unit(KRand.hash_ints(seed, [k, 1]))
			var r2 := KRand.unit(KRand.hash_ints(seed, [k, 2]))
			if r1 + r2 > 1.0:
				r1 = 1.0 - r1
				r2 = 1.0 - r2
			var p: Vector3 = (t[0] as Vector3) + ((t[1] as Vector3) - (t[0] as Vector3)) * r1 + ((t[2] as Vector3) - (t[0] as Vector3)) * r2
			var n: Vector3 = t[3]
			var outw := Vector3(p.x, 0.0, p.z)
			outw = outw.normalized() if outw.length() > 0.01 else Vector3.ZERO
			var dir := (n * 0.6 + Vector3.UP * 0.55 + outw * 0.45).normalized()
			var x_ax := dir.cross(Vector3.RIGHT if absf(dir.x) < 0.9 else Vector3.FORWARD).normalized()
			var z_ax := x_ax.cross(dir).normalized()
			var bs := Basis(x_ax, dir, z_ax)
			bs = Basis(dir, KRand.unit(KRand.hash_ints(seed, [k, 3])) * TAU) * bs
			var s := sz * lerpf(0.8, 1.3, KRand.unit(KRand.hash_ints(seed, [k, 4])))
			var tp: Dictionary = tpl[int(KRand.unit(KRand.hash_ints(seed, [k, 5])) * TEMPLATES) % TEMPLATES]
			# the base sunk 3 cm into the wood, along its own normal
			buf.append_buf(tp["buf"], Transform3D(bs.scaled(Vector3(s, s, s)), p - n * 0.03))
			sprays += 1
	var centre := Vector3(0.0, H * 0.65, 0.0)
	var mat := KLPlantLib.material(KLPresets.twigs(), centre, maxf(crown_r, H * 0.35), {"large_wind_power": 0.0})
	return {"mesh": buf.to_mesh(), "material": mat, "sprays": sprays, "tris": buf.tris(), "wood_tris": tris.size(),
		"ms": float(Time.get_ticks_usec() - t0) / 1000.0}


## whether a prototype's part is its wood (the library's bark shader)
static func is_wood(part: Dictionary) -> bool:
	var m: Variant = part.get("material")
	if m is ShaderMaterial and (m as ShaderMaterial).shader != null:
		return (m as ShaderMaterial).shader.resource_path.contains("bark")
	return false


## every prototype (hero and mid) of the named species gains a part: its sprays. Returns {protos, sprays, tris, ms}
static func graft_protos(protos: Dictionary, by_species: Dictionary, species: PackedStringArray, seed: int) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var st := {"protos": 0, "sprays": 0, "tris": 0}
	for sp in species:
		var d: Dictionary = by_species.get(sp, {})
		for tier: String in ["hero", "mid"]:
			for k_v: Variant in (d.get(tier, []) as Array):
				var pk := str(k_v)
				if not protos.has(pk):
					continue
				var pr: Dictionary = protos[pk]
				var wood: Array = []
				var done := false
				for pt_v: Variant in (pr.get("parts", []) as Array):
					# once only: xa_flora adopts its library more than once, and a prototype keeps its sprays
					if bool((pt_v as Dictionary).get("lplant", false)):
						done = true
						break
					if is_wood(pt_v as Dictionary):
						wood.append((pt_v as Dictionary)["mesh"])
				if done or wood.is_empty():
					continue
				var g := graft(wood, float(pr.get("H", 10.0)), float(pr.get("crown_r", 4.0)), KRand.hash_ints(seed, [KRand.child(0, pk)]),
					96 if tier == "hero" else 48)
				if int(g["sprays"]) == 0:
					continue
				(pr["parts"] as Array).append({"mesh": g["mesh"], "material": g["material"], "use_colors": false, "lplant": true})
				st["protos"] += 1
				st["sprays"] += int(g["sprays"])
				st["tris"] += int(g["tris"])
	st["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return st
