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
##                 kept as wreckage: its glass shattered, the rest broken into fragments of `frag` m, each turned 18-62 deg
##                 and seated with its lowest points on the ground under it (core/ruins' rule, ported: nothing floats),
##                 soot over its materials, a box collider from its turned bounds
##   THE HEAPS     the other bins' masonry is rubble: each bin's loose volume (its area x 0.35 m of shell, bulked) put into a
##                 KDestructHeap over the ground below it (one heap a 44 m cell; mounds of radius (6V/pi)^(1/3), laid as put
##                 down: the heap's slump is the destruct sim's and costs minutes over a field this size)
##   COLLIDERS     the pit's four rock-cut cliffs as boxes (the lake's banks)
const KHeap := preload("res://krator/destruct/kdestruct_heap.gd")

var stats := {"ruin": 0, "meshes": 0, "mesa_hidden": 0, "tris_kept": 0, "tris_fallen": 0, "wrecks": 0, "wreck_tris": 0,
	"heaps": 0, "heap_m3": 0.0, "wreck_float_max": 0.0, "colliders": 0, "glass_shattered": 0, "instances_down": 0, "instances_kept": 0, "long_tris_shattered": 0}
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


## a triangle comes down when its centre is east of the jagged line and above the cut height; and, above the cut height,
## when it is small (under 12 m2: a pane, a rail, a roof fitting) and no standing floor slab lies within 6 m under it (4 m
## cells, its own and the eight round it): its slab has gone, so it would hang in the air (the first GPU shots showed them
## floating over the roof by the line)
var _inst_lo := Vector3(INF, INF, INF)   # the instances' centres in the cut's frame, for the report
var _inst_hi := -Vector3(INF, INF, INF)
var _slabs := {}                 # Vector2i 4 m cell -> PackedFloat32Array of standing slab heights


func _cut(c: Vector3) -> bool:
	return c.y > float(_sev.get("above_y", 31.0)) and c.x > float(_sev.get("line_x", 28.0)) + float(_sev.get("jag", 22.0)) * _noise(c.z)


func _down(c: Vector3, area: float = INF) -> bool:
	if c.y <= float(_sev.get("above_y", 31.0)):
		return false
	if _cut(c):
		return true
	if area >= 12.0 or _slabs.is_empty():
		return false
	var k := Vector2i(int(floor(c.x / 4.0)), int(floor(c.z / 4.0)))
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var ys: Variant = _slabs.get(k + Vector2i(dx, dz))
			if ys == null:
				continue
			for y: float in (ys as PackedFloat32Array):
				if y <= c.y + 0.5 and y >= c.y - 6.0:
					return false
	return true


## the prepass: every standing slab (a near-level triangle over 12 m2 the cut leaves up), by 4 m cell over its whole extent
func _collect_slabs(mis: Array) -> void:
	_slabs = {}
	for mi_v: Variant in mis:
		var mi := mi_v as MeshInstance3D
		var am := mi.mesh as ArrayMesh
		if am == null or not mi.visible:
			continue
		var xf := mi.transform
		for s in am.get_surface_count():
			var arr := am.surface_get_arrays(s)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var n := I.size() if not I.is_empty() else V.size()
			for t in range(0, n - 2, 3):
				var p0 := xf * V[I[t] if not I.is_empty() else t]
				var p1 := xf * V[I[t + 1] if not I.is_empty() else t + 1]
				var p2 := xf * V[I[t + 2] if not I.is_empty() else t + 2]
				var cr := (p1 - p0).cross(p2 - p0)
				var area := 0.5 * cr.length()
				if area < 12.0 or absf(cr.normalized().y) < 0.8:
					continue
				var c := (p0 + p1 + p2) / 3.0
				if _cut(c):
					continue
				var lo := Vector2(minf(p0.x, minf(p1.x, p2.x)), minf(p0.z, minf(p1.z, p2.z)))
				var hi := Vector2(maxf(p0.x, maxf(p1.x, p2.x)), maxf(p0.z, maxf(p1.z, p2.z)))
				for cx in range(int(floor(lo.x / 4.0)), int(floor(hi.x / 4.0)) + 1):
					for cz in range(int(floor(lo.y / 4.0)), int(floor(hi.y / 4.0)) + 1):
						var key := Vector2i(cx, cz)
						var ys: PackedFloat32Array = _slabs.get(key, PackedFloat32Array())
						ys.append(c.y)
						_slabs[key] = ys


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
	_collect_slabs(mis)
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
	for c0 in built.get_children():
		_sever_instances(c0, Transform3D.IDENTITY)
	# (a headless run's dummy renderer keeps no MultiMesh data: every instance reads back at the origin, and none is cut)
	print("rg_sever: %d instances down, %d kept; their centres %s .. %s" % [int(stats["instances_down"]), int(stats["instances_kept"]), _inst_lo, _inst_hi])
	_fall(root, bins, soot)


func _collect(n: Node, out: Array) -> void:
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		_collect(c, out)


## the export's instanced parts (EXT_mesh_gpu_instancing: windows, shutters, the smoked glass; 28 MultiMeshes) are not in the
## merged meshes the triangle cut runs on: an instance whose centre is down by the same rule (east of the line, or small and
## with no standing slab under it) is hidden (its transform scaled to nothing). Glass instances count as shattered; the rest
## went into the rubble with their walls. The second GPU shots showed them hanging in the air east of the line
## (`up`: the parents' transforms down from the built root, so an instance is placed in the kit's frame like the cut)
func _sever_instances(n: Node, up: Transform3D) -> void:
	var here := up * (n as Node3D).transform if n is Node3D else up
	if n is MultiMeshInstance3D:
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm != null and mm.transform_format == MultiMesh.TRANSFORM_3D and mm.mesh != null:
			var bb := mm.mesh.get_aabb()
			var glass := _is_glass(mm.mesh.surface_get_material(0)) if mm.mesh.get_surface_count() > 0 else false
			if not glass and mmi.material_override != null:
				glass = _is_glass(mmi.material_override)
			var gone := Transform3D(Basis().scaled(Vector3.ZERO), Vector3.ZERO)
			for k in mm.instance_count:
				var t := mm.get_instance_transform(k)
				var w := here * t
				var sz := bb.size * w.basis.get_scale()
				var area := maxf(sz.x * sz.y, maxf(sz.y * sz.z, sz.x * sz.z))
				var wc := w * bb.get_center()
				_inst_lo = _inst_lo.min(wc)
				_inst_hi = _inst_hi.max(wc)
				if _down(wc, area):
					mm.set_instance_transform(k, Transform3D(gone.basis, t.origin))
					stats["instances_down"] = int(stats.get("instances_down", 0)) + 1
					if glass:
						stats["glass_shattered"] = int(stats.get("glass_shattered", 0)) + 1
				else:
					stats["instances_kept"] = int(stats.get("instances_kept", 0)) + 1
	for c in n.get_children():
		_sever_instances(c, here)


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


## a wreck bin breaks as it falls: its glass shatters (no pane survives the fall: the shards are in the heaps' rubble), and
## the rest breaks into fragments of `frag` m (x, z) and 8 m of height, each turned 18-62 deg about its own horizontal axis,
## thrown a little east and apart, and seated on the lowest ground under it (nothing floats). The first GPU shots showed whole
## 22 m bins tilted as one: they read as big glass slabs, not wreckage
func _wreck(wroot: Node3D, body: StaticBody3D, b: Dictionary, c: Vector3, i: int, soot: Material) -> void:
	var frag := float(_sev.get("frag", 7.0))
	var parts := {}                  # Vector3i -> {material key: {v, n, uv, mat}}
	for mk: Variant in (b["surf"] as Dictionary).keys():
		var S: Dictionary = (b["surf"] as Dictionary)[mk]
		var V: PackedVector3Array = S["v"]
		var N: PackedVector3Array = S["n"]
		var U: PackedVector2Array = S["uv"]
		if V.size() < 3:
			continue
		if _is_glass(S["mat"]):
			stats["glass_shattered"] = int(stats.get("glass_shattered", 0)) + V.size() / 3
			continue
		for t in range(0, V.size() - 2, 3):
			# a triangle with an edge over 16 m (a facade's long strip) would stand as a spike once turned: it breaks to rubble
			if maxf(V[t].distance_to(V[t + 1]), maxf(V[t + 1].distance_to(V[t + 2]), V[t + 2].distance_to(V[t]))) > 16.0:
				stats["long_tris_shattered"] += 1
				continue
			var cc := (V[t] + V[t + 1] + V[t + 2]) / 3.0
			var key := Vector3i(int(floor(cc.x / frag)), int(floor(cc.y / 8.0)), int(floor(cc.z / frag)))
			if not parts.has(key):
				parts[key] = {}
			var P: Dictionary = parts[key]
			if not P.has(mk):
				P[mk] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array(), "mat": S["mat"]}
			var Q: Dictionary = P[mk]
			var qv: PackedVector3Array = Q["v"]
			var qn: PackedVector3Array = Q["n"]
			var qu: PackedVector2Array = Q["uv"]
			for k in 3:
				qv.append(V[t + k])
				qn.append(N[t + k] if t + k < N.size() else Vector3.UP)
				qu.append(U[t + k] if t + k < U.size() else Vector2.ZERO)
			Q["v"] = qv
			Q["n"] = qn
			Q["uv"] = qu
	var fi := 0
	for key: Vector3i in parts:
		var P: Dictionary = parts[key]
		var sum := Vector3.ZERO
		var cnt := 0
		for Q_v: Variant in P.values():
			for v: Vector3 in ((Q_v as Dictionary)["v"] as PackedVector3Array):
				sum += v
				cnt += 1
		if cnt < 3:
			continue
		var pc := sum / float(cnt)
		var h := absi(hash(Vector3i(i, fi, 977)))
		var ang := float(h % 6283) * 0.001
		var tilt := deg_to_rad(18.0 + float((h >> 13) % 44))
		var spin := float((h >> 7) % 628) * 0.01
		var basis := Basis(Vector3.UP, spin) * Basis(Vector3(cos(ang), 0.0, sin(ang)), tilt)
		# thrown east (the blast) and apart from the bin's centre
		var at := Vector2(pc.x + 6.0 + (pc.x - c.x) * 0.35, pc.z + (pc.z - c.z) * 0.35)
		_fragment(wroot, body, P, pc, basis, at, "Wreck_%d_%d" % [i, fi], soot)
		fi += 1


func _is_glass(m: Variant) -> bool:
	if m is BaseMaterial3D:
		var bm := m as BaseMaterial3D
		# the export's glass: blended panes (kglass:smoked), or the curtain walls' opaque glazing (roughness 0.04-0.1)
		return (bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or bm.albedo_color.a < 0.95 or bm.roughness < 0.15
			or str(bm.resource_name).to_lower().contains("glass"))
	if m is Material:
		return str((m as Material).resource_name).to_lower().contains("glass")
	return false


func _fragment(wroot: Node3D, body: StaticBody3D, P: Dictionary, pivot: Vector3, basis: Basis, at: Vector2, nm: String, soot: Material) -> void:
	var am := ArrayMesh.new()
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var tris := 0
	for Q_v: Variant in P.values():
		var Q: Dictionary = Q_v
		var V: PackedVector3Array = Q["v"]
		var N: PackedVector3Array = Q["n"]
		var V2 := PackedVector3Array()
		var N2 := PackedVector3Array()
		V2.resize(V.size())
		N2.resize(V.size())
		for k in V.size():
			V2[k] = basis * (V[k] - pivot)
			N2[k] = basis * N[k]
			lo = lo.min(V2[k])
			hi = hi.max(V2[k])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V2
		arr[Mesh.ARRAY_NORMAL] = N2
		arr[Mesh.ARRAY_TEX_UV] = Q["uv"]
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, Q["mat"])
		tris += V.size() / 3
	if tris == 0:
		return   # nothing to seat: an empty wreck would give an infinite collider
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_overlay = soot
	# seat: the lowest vertex of the turned fragment onto the lowest ground under its plan (a 2 m lattice)
	var gl := INF
	var x := lo.x
	while x <= hi.x + 0.01:
		var z := lo.z
		while z <= hi.z + 0.01:
			gl = minf(gl, _gy(at.x + x, at.y + z) + 0.15)
			z += 2.0
		x += 2.0
	mi.position = Vector3(at.x, gl - lo.y - 0.3, at.y)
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
