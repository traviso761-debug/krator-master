extends RefCounted
## Ruinsgate's severed Arckibuz (settlements/ruinsgate/PLAN.md sections 1 and 5; the owner, 2026-12-21: reading A, a new
## decay state d=2). Records in (ground.json arcology, ruinsgate-laid.json sever), nodes out:
##   THE RUIN      the region's own Arckibuz export (godot/data/catch-bowl/arcologies/arckibuz.glb, the refurbished d=3 state:
##                 the only Arckibuz Godot holds; the plan's d=1 export would need the retired HTML page in Chromium) seated
##                 with its rim on the bench's datum, its desert mesa mesh hidden (the bench is the ground), every emissive
##                 material dark (no power: the core blew)
##   THE SEVER     the glb's meshes are merged by material and span both halves, so the cut is by triangle: a triangle whose
##                 centroid is east of a jagged line (x > line_x + jag x a smooth noise of z) and more than 3 m over the rim
##                 (y > above_y in the kit's frame) is down. What stays is the sound west half, where the 130 live
##   THE WRECKS    the fallen triangles binned by `cell` m (x, z) and 20 m of height; every `wreck_every`-th bin, in order, is
##                 kept as a wreck: its triangles one mesh, tilted 14-38 deg about a horizontal axis and seated with its
##                 lowest points on the ground under it (core/ruins' rule, ported: nothing floats), soot over its materials,
##                 a box collider from its turned bounds
##   THE HEAPS     the other bins' masonry is rubble: each bin's loose volume (its area x 0.35 m of shell, bulked) put into a
##                 KDestructHeap over the ground below it (one heap a 44 m cell; mounds of radius (6V/pi)^(1/3), laid as put
##                 down: the heap's slump is the destruct sim's and costs minutes over a field this size)
##   COLLIDERS     the pit's four rock-cut cliffs as boxes (the lake's banks)
const KHeap := preload("res://krator/destruct/kdestruct_heap.gd")

var stats := {"ruin": 0, "meshes": 0, "mesa_hidden": 0, "tris_kept": 0, "tris_fallen": 0, "wrecks": 0, "wreck_tris": 0,
	"heaps": 0, "heap_m3": 0.0, "wreck_float_max": 0.0, "colliders": 0}
var ruin: Node3D = null
var wrecks: Array = []           # [{node, aabb_lo_y, ground_y}] for the test's float check
var heaps: Array = []            # KDestructHeap
var ground: RefCounted = null
var _sev: Dictionary = {}
var _origin_y := 0.0
var _town: RefCounted = null


func _gy(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z))


func _noise(z: float) -> float:
	return 0.55 * sin(z * 0.031 + 1.3) + 0.3 * sin(z * 0.083 + 0.4) + 0.15 * sin(z * 0.19 + 2.2)


## a triangle comes down when its centre is east of the jagged line and above the cut height; and, in a 16 m fringe on the
## standing side, when it is small (under 12 m2: a pane, a rail, a roof fitting): its floor slab has gone, so it would hang
## in the air (the first GPU shots showed them floating over the roof by the line)
func _down(c: Vector3, area: float = INF) -> bool:
	if c.y <= float(_sev.get("above_y", 31.0)):
		return false
	var lx := float(_sev.get("line_x", 28.0)) + float(_sev.get("jag", 22.0)) * _noise(c.z)
	return c.x > lx or (c.x > lx - 16.0 and area < 12.0)


func build(town: RefCounted, p_ground: RefCounted, root: Node3D) -> void:
	ground = p_ground
	_town = town
	var meta: Dictionary = ground.get("meta")
	var a: Dictionary = meta.get("arcology", {})
	var laid: Dictionary = town.get("laid")
	_sev = laid.get("sever", {})
	_origin_y = float(a.get("origin_y", 0.0))
	var glb := str(a.get("glb", ""))
	_colliders(root, a)
	if not FileAccess.file_exists(glb):
		return
	ruin = Node3D.new()
	ruin.name = "Ruin"
	ruin.position = Vector3(0.0, _origin_y, 0.0)
	var built := KratorGltf.build(glb)
	built.name = "Arckibuz"
	ruin.add_child(built)
	root.add_child(ruin)
	stats["ruin"] = 1
	var soot := StandardMaterial3D.new()
	soot.albedo_color = Color(0.03, 0.025, 0.02, 0.55)
	soot.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	soot.roughness = 1.0
	var bins := {}                   # bin key -> {surfaces: {material: [PackedVector3Array, PackedVector3Array normals, PackedVector2Array uvs]}, area, c}
	var mis: Array = []
	_collect(built, mis)
	for mi_v: Variant in mis:
		var mi := mi_v as MeshInstance3D
		stats["meshes"] += 1
		var am := mi.mesh as ArrayMesh
		if am == null:
			continue
		var bb := am.get_aabb()
		if bb.size.x > 600.0 and bb.size.z > 600.0 and bb.size.y < 35.0:   # the 720 m mesa, not the rim's 410 x 490 m paving
			mi.visible = false
			stats["mesa_hidden"] += 1
			continue
		var xf := mi.transform
		var keep := ArrayMesh.new()
		for s in am.get_surface_count():
			var mat := am.surface_get_material(s)
			if mi.get_surface_override_material(s) != null:
				mat = mi.get_surface_override_material(s)
			if mat != null:
				mat = mat.duplicate()
				_strip_emissive(mat)
			var arr := am.surface_get_arrays(s)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var UV: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if I.is_empty():
				I.resize(V.size())
				for k in V.size():
					I[k] = k
			var kept := PackedInt32Array()
			for t in range(0, I.size() - 2, 3):
				var p0 := xf * V[I[t]]
				var p1 := xf * V[I[t + 1]]
				var p2 := xf * V[I[t + 2]]
				var c := (p0 + p1 + p2) / 3.0
				if not _down(c, 0.5 * (p1 - p0).cross(p2 - p0).length()):
					kept.append(I[t])
					kept.append(I[t + 1])
					kept.append(I[t + 2])
					continue
				stats["tris_fallen"] += 1
				var cell := float(_sev.get("cell", 22.0))
				var key := Vector3i(int(floor(c.x / cell)), int(floor(c.y / 20.0)), int(floor(c.z / cell)))
				if not bins.has(key):
					bins[key] = {"surf": {}, "area": 0.0, "sum": Vector3.ZERO, "n": 0}
				var b: Dictionary = bins[key]
				b["area"] = float(b["area"]) + 0.5 * (p1 - p0).cross(p2 - p0).length()
				b["sum"] = (b["sum"] as Vector3) + c
				b["n"] = int(b["n"]) + 1
				var sk := s if mat == null else mat.get_instance_id()
				if not (b["surf"] as Dictionary).has(sk):
					(b["surf"] as Dictionary)[sk] = {"mat": mat, "v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array()}
				var S: Dictionary = (b["surf"] as Dictionary)[sk]
				# packed arrays are values: take each out, append, and put it back (an append through a cast is lost)
				var SV: PackedVector3Array = S["v"]
				var SN: PackedVector3Array = S["n"]
				var SU: PackedVector2Array = S["uv"]
				for q: int in [I[t], I[t + 1], I[t + 2]]:
					SV.append(xf * V[q])
					SN.append((xf.basis * N[q]).normalized() if N.size() > q else Vector3.UP)
					SU.append(UV[q] if UV.size() > q else Vector2.ZERO)
				S["v"] = SV
				S["n"] = SN
				S["uv"] = SU
			stats["tris_kept"] += kept.size() / 3
			if kept.is_empty():
				continue
			var na := arr.duplicate()
			na[Mesh.ARRAY_INDEX] = kept
			keep.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, na)
			keep.surface_set_material(keep.get_surface_count() - 1, mat)
		mi.mesh = keep
		for s2 in mi.get_surface_override_material_count():
			mi.set_surface_override_material(s2, null)
	_fall(root, bins, soot)


func _collect(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


func _strip_emissive(m: Material) -> void:
	if m is BaseMaterial3D:
		(m as BaseMaterial3D).emission_enabled = false
	elif m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("emissive_energy", 0.0)
		(m as ShaderMaterial).set_shader_parameter("emissive", Color(0.0, 0.0, 0.0))


## the fallen bins: every wreck_every-th a seated wreck, the rest rubble in the heaps
func _fall(root: Node3D, bins: Dictionary, soot: Material) -> void:
	var keys := bins.keys()
	keys.sort()
	var every := maxi(1, int(_sev.get("wreck_every", 3)))
	var wroot := Node3D.new()
	wroot.name = "Wrecks"
	root.add_child(wroot)
	var hroot := Node3D.new()
	hroot.name = "Heaps"
	root.add_child(hroot)
	var body := StaticBody3D.new()
	body.name = "WreckCollision"
	root.add_child(body)
	var heap_at := {}
	var rubble: Material = null
	for i in keys.size():
		var b: Dictionary = bins[keys[i]]
		var c: Vector3 = (b["sum"] as Vector3) / float(maxi(1, int(b["n"])))
		var cw := Vector2(c.x, c.z)
		if i % every == 0 and int(b["n"]) >= 12:
			_wreck(wroot, body, b, c, i, soot)
			continue
		var vol := float(b["area"]) * 0.35 * 1.5
		var hk := Vector2i(int(floor(cw.x / 44.0)), int(floor(cw.y / 44.0)))
		if not heap_at.has(hk):
			var hp := KHeap.new(AABB(Vector3(hk.x * 44.0 - 12.0, 0.0, hk.y * 44.0 - 12.0), Vector3(68.0, 1.0, 68.0)))
			hp.slump_on = false
			heap_at[hk] = hp
		var r := clampf(pow(6.0 * vol / PI, 1.0 / 3.0), 3.0, 16.0)
		(heap_at[hk] as RefCounted).call("deposit", cw, vol, r, "stone")
		stats["heap_m3"] = float(stats["heap_m3"]) + vol
	var gfn := func(x: float, z: float) -> float: return _gy(x, z) + 0.15
	for hk2: Vector2i in heap_at:
		var hp2: RefCounted = heap_at[hk2]
		var m: ArrayMesh = hp2.call("mesh", gfn)
		if m == null:
			continue
		var mi := MeshInstance3D.new()
		mi.name = "Heap_%d_%d" % [hk2.x, hk2.y]
		mi.mesh = m
		if rubble == null:
			# the library's demolition rubble (core/materials/library/ground.rubble.demolition), triplanar at 3 m
			rubble = _town.call("lib_mat", "ground.rubble.demolition", 3.0)
		mi.material_override = rubble
		hroot.add_child(mi)
		heaps.append(hp2)
		stats["heaps"] += 1


func _wreck(wroot: Node3D, body: StaticBody3D, b: Dictionary, c: Vector3, i: int, soot: Material) -> void:
	var am := ArrayMesh.new()
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var tilt_axis := Vector3(cos(i * 2.39), 0.0, sin(i * 2.39)).normalized()
	var tilt := deg_to_rad(14.0 + fmod(i * 7.3, 24.0))
	var basis := Basis(tilt_axis, tilt)
	var pivot := c
	var tris := 0
	for S_v: Variant in (b["surf"] as Dictionary).values():
		var S: Dictionary = S_v
		var V: PackedVector3Array = S["v"]
		var N: PackedVector3Array = S["n"]
		if V.size() < 3:
			continue
		var V2 := PackedVector3Array()
		var N2 := PackedVector3Array()
		V2.resize(V.size())
		N2.resize(N.size())
		for k in V.size():
			V2[k] = basis * (V[k] - pivot)
			N2[k] = basis * N[k]
			lo = lo.min(V2[k])
			hi = hi.max(V2[k])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V2
		arr[Mesh.ARRAY_NORMAL] = N2
		arr[Mesh.ARRAY_TEX_UV] = S["uv"]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, S["mat"])
		tris += V.size() / 3
	if tris == 0:
		return   # nothing to seat: an empty wreck would give an infinite collider
	# it fell where it stood, a little east (the blast threw the east half down and out): its lowest points on the ground
	var at := Vector2(c.x + 6.0, c.z)
	var mi := MeshInstance3D.new()
	mi.name = "Wreck_%d" % i
	mi.mesh = am
	mi.material_overlay = soot
	# seat: the lowest vertex of the turned mesh onto the lowest ground under the wreck's plan (sampled on a 3 m lattice)
	var gl := INF
	var x := lo.x
	while x <= hi.x:
		var z := lo.z
		while z <= hi.z:
			gl = minf(gl, _gy(at.x + x, at.y + z) + 0.15)
			z += 3.0
		x += 3.0
	var y := gl - lo.y - 0.3
	mi.position = Vector3(at.x, y, at.y)
	wroot.add_child(mi)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = (hi - lo).max(Vector3(0.5, 0.5, 0.5))
	cs.shape = bs
	cs.position = mi.position + (lo + hi) * 0.5
	body.add_child(cs)
	stats["colliders"] += 1
	wrecks.append({"node": mi, "lo": lo, "at": at})
	stats["wrecks"] += 1
	stats["wreck_tris"] += tris


## the lowest point of each wreck against the ground (the heaps' top included) under it: how far the worst one floats
func float_max() -> float:
	var worst := 0.0
	for w_v: Variant in wrecks:
		var w: Dictionary = w_v
		var mi: MeshInstance3D = w["node"]
		var m: ArrayMesh = mi.mesh
		var best := INF
		for s in m.get_surface_count():
			var V: PackedVector3Array = m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]
			for k in V.size():   # every vertex: a wreck of a few large triangles has its low corner anywhere
				var p := mi.position + V[k]
				var gy := _gy(p.x, p.z) + 0.15
				for hp: RefCounted in heaps:
					gy = maxf(gy, _gy(p.x, p.z) + 0.15 + float(hp.call("at", p.x, p.z)))
				best = minf(best, p.y - gy)
		worst = maxf(worst, best)
	return worst


func _colliders(root: Node3D, a: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "PitCollision"
	root.add_child(body)
	var rim := float(a.get("rim_y", 0.0))
	var pit := float(a.get("pit_y", rim - 28.0))
	var h := float(a.get("pit_half", 114.0))
	for k in range(4):
		var ry := PI * 0.5 * k
		var out := Vector3(sin(ry), 0.0, cos(ry))
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(h * 2.0 + 2.4, rim + 1.1 - pit, 1.2)
		cs.shape = bs
		cs.transform = Transform3D(Basis(Vector3.UP, ry), out * (h + 0.6) + Vector3(0.0, (pit + rim + 1.1) * 0.5, 0.0))
		body.add_child(cs)
		stats["colliders"] += 1
