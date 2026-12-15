extends RefCounted
## Mantis's works outside the kits (settlements/mantis/PLAN.md section 4, stage M1), drawn from the ground bake
## (godot/data/mantis/ground.json: the lake, the springs) and the laid extras (mantis-laid.json): the kit buildings, the wall,
## the streets and the date gardens are Esper's town module's.
##   THE LAKE     the fresh lake at -1,071 m: one still sheet over the model's lake cells (the ground is cut 3 m under the
##                level, so the shore is the ground's own line)
##   THE SPRINGS  a pool at each spring (still water in the cut the bake made) and its rill running down to the lake on the
##                flow shader (Esper's ground module's ribbon): the water only ever falls
##   THE STRAND   the fishers' boats hauled out on the shore and the drying frames above them. STAND-INS, native geometry in
##                the timber set: a lofted plank hull with thwarts; poles and rails (openworld/catch-bowl/PROPS-NEEDED.md 44, 45)
## The shrimp ponds are records only until stage M2 cuts their floors and banks into the ground.
## Records in, nodes out: nothing here decides where a thing goes.
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const EsperTown := preload("res://esper/es_town.gd")

var town: RefCounted = null     # es_town.gd: its lib_mat, MeshBuild and _mi
var ground: RefCounted = null
var meta: Dictionary = {}
var laid: Dictionary = {}
var stats := {"lake": 0, "springs": 0, "rills": 0, "boats": 0, "frames": 0, "ponds_recorded": 0}


func _h(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _gy(x: float, z: float) -> float:
	return float(ground.call("height_at", x, z))


func build(p_town: RefCounted, p_ground: RefCounted, works_root: Node3D, water_root: Node3D) -> void:
	town = p_town
	ground = p_ground
	meta = ground.get("meta")
	laid = town.get("laid")
	_build_lake(water_root)
	_build_springs(water_root)
	_build_strand(works_root)
	_build_village_ground(works_root)
	_build_weigh_yard(works_root)
	for e_v: Variant in (laid.get("extras", []) as Array):
		if str((e_v as Dictionary).get("kind", "")) == "shrimp-pond":
			stats["ponds_recorded"] += 1


func _still(colour: Vector3) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = STILL_SHADER
	m.set_shader_parameter("colour", colour)
	m.set_shader_parameter("roughness", 0.05)
	return m


# ------------------------------------------------------------------------------------------------------------ the lake
func _build_lake(water_root: Node3D) -> void:
	var lk: Dictionary = meta.get("lake", {})
	if lk.is_empty():
		return
	var r: Array = lk["rect"]
	var plane := PlaneMesh.new()
	plane.size = Vector2(float(r[2]) - float(r[0]), float(r[3]) - float(r[1]))
	plane.material = _still(Vector3(0.030, 0.082, 0.090))
	KWaterBake.shore_material(plane.material as ShaderMaterial)   # the shore (krator/water_bake.gd; --no-water-shore off)
	var mi: MeshInstance3D = town.call("_mi", water_root, "FreshLake", plane, false)
	mi.position = Vector3((float(r[0]) + float(r[2])) * 0.5, float(lk["level_m"]), (float(r[1]) + float(r[3])) * 0.5)
	stats["lake"] = 1


# ------------------------------------------------------------------------------------------------------------ the springs
func _build_springs(water_root: Node3D) -> void:
	var lvl: float = float((meta.get("lake", {}) as Dictionary).get("level_m", -1e9))
	var pool_mat := _still(Vector3(0.050, 0.110, 0.095))
	var i := 0
	for s_v: Variant in (meta.get("springs", []) as Array):
		var s: Dictionary = s_v
		var sx: float = float(s["x"])
		var sz: float = float(s["z"])
		# the pool: still water 0.4 m over the cut's floor, a disc wider than the cut (its rim is under the ground)
		var disc := CylinderMesh.new()
		disc.top_radius = 6.4
		disc.bottom_radius = 6.4
		disc.height = 0.04
		disc.radial_segments = 20
		disc.material = pool_mat
		var mi: MeshInstance3D = town.call("_mi", water_root, "SpringPool_%d" % i, disc, false)
		mi.position = Vector3(sx, _gy(sx, sz) + 0.42, sz)
		stats["springs"] += 1
		# the rill: down the cut the bake made, from the pool's lip to the lake; its level never rises along the way
		var a: Array = (s["rill"] as Array)[0]
		var b: Array = (s["rill"] as Array)[1]
		var line: Array = []
		var n: int = int(Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length() / 6.0)
		var last := 1e9
		for k in range(1, n + 1):
			var x: float = lerpf(float(a[0]), float(b[0]), float(k) / n)
			var z: float = lerpf(float(a[1]), float(b[1]), float(k) / n)
			if Vector2(x - sx, z - sz).length() < 6.0:
				continue
			var y: float = minf(_gy(x, z) + 0.14, last)
			if y < lvl + 0.05:
				line.append([x, z, lvl + 0.05])
				break
			line.append([x, z, y])
			last = y
		if line.size() >= 2:
			ground.call("_ribbon", water_root, "Rill_%d" % i, line, 1.7, 0.0, Color(0.15, 0.30, 0.25), Color(0.03, 0.09, 0.08))
			stats["rills"] += 1
		i += 1


# ------------------------------------------------------------------------------------------------------------ the village's ground
## The estate stands on the mid grid (32 m cells), whose collision Esper's ground module sets 0.35 m under the drawn ground
## so the near map is the one walked on where both cover. Out here there is no near map, so each of the estate's settlements
## gets its own: the drawn ground's heights on an 8 m lattice round its green (480 m round the village's, 1.6 pads round the
## hamlet's; the ground module's own heightmap body), exact.
func _build_village_ground(root: Node3D) -> void:
	var v: Dictionary = laid.get("village", {})
	var k := 0
	for p_v: Variant in (v.get("parts", []) as Array):
		var pt: Dictionary = p_v
		var cell := 8.0
		var half: float = maxf(288.0, float(pt["r"]) * 1.6)
		var n := int(round(2.0 * half / cell)) + 1
		var vx: float = float(pt["x"])
		var vz: float = float(pt["z"])
		var a := PackedFloat32Array()
		a.resize(n * n)
		for j in range(n):
			for i in range(n):
				a[j * n + i] = _gy(vx - half + i * cell, vz - half + j * cell)
		var holder := Node3D.new()
		holder.name = "VillageGround_%d" % k
		holder.position = Vector3(vx, 0.0, vz)
		root.add_child(holder)
		ground.call("_heightmap_body", holder, "VillageHeightMap", a, n, cell)
		stats["village_ground"] = int(stats.get("village_ground", 0)) + 1
		k += 1


# ------------------------------------------------------------------------------------------------------------ the weigh yard
## The Resinmongers' factor's weigh yard beside his house (a laid record, kind `weigh-yard`): a packed-earth apron laid on
## the ground, and the weigh beam on its tripod with two pans. The beam is a STAND-IN, native timber (PROPS-NEEDED 48: the
## steelyard, its weights, the sacks and the grading trays).
func _build_weigh_yard(root: Node3D) -> void:
	var earth: Material = town.call("lib_mat", "earth.floor.packed", 2.4, Vector3(1.06, 1.0, 0.92), 0.4)
	var timber: Material = town.call("lib_mat", "wood.timber", 1.2, Vector3(1.1, 1.0, 0.86), 0.4)
	var ab = EsperTown.MeshBuild.new()
	var tb = EsperTown.MeshBuild.new()
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("kind", "")) != "weigh-yard":
			continue
		var cx: float = float(e["x"])
		var cz: float = float(e["z"])
		var b := Basis(Vector3.UP, float(e.get("ry", 0.0)))
		var w: float = float(e["w"])
		var d: float = float(e["d"])
		var nu := int(ceil(w / 3.0))
		var nv := int(ceil(d / 3.0))
		var P := func(u: float, v2: float) -> Vector3:
			var q: Vector3 = Vector3(cx, 0, cz) + b * Vector3(u, 0, v2)
			return Vector3(q.x, _gy(q.x, q.z) + 0.07, q.z)
		for j in range(nv):
			for i in range(nu):
				var u0: float = -w * 0.5 + w * i / nu
				var u1: float = -w * 0.5 + w * (i + 1) / nu
				var v0: float = -d * 0.5 + d * j / nv
				var v1: float = -d * 0.5 + d * (j + 1) / nv
				ab.quad(P.call(u0, v0), P.call(u1, v0), P.call(u1, v1), P.call(u0, v1), Vector3.UP)
		# the weigh beam: a tripod of three poles, the beam slung under its head, a pan hung from each arm
		var g: float = _gy(cx, cz)
		var head := Vector3(cx, g + 3.0, cz)
		for k in range(3):
			var a: float = TAU * k / 3.0 + 0.4
			var foot := Vector3(cx + 1.25 * cos(a), _gy(cx + 1.25 * cos(a), cz + 1.25 * sin(a)), cz + 1.25 * sin(a))
			var dir: Vector3 = (head - foot)
			var up: Vector3 = dir.normalized()
			var side: Vector3 = up.cross(Vector3.UP).normalized()
			tb.box((foot + head) * 0.5, Vector3(0.05, dir.length() * 0.5 + 0.1, 0.05), Basis(side, up, side.cross(up)))
		tb.box(head + Vector3(0, -0.55, 0), Vector3(1.25, 0.035, 0.035), b)
		for sgn: float in [-1.0, 1.0]:
			var arm: Vector3 = head + Vector3(0, -0.55, 0) + b * Vector3(sgn * 1.15, 0, 0)
			tb.box(arm + Vector3(0, -0.5, 0), Vector3(0.012, 0.5, 0.012), b)
			tb.box(arm + Vector3(0, -1.02, 0), Vector3(0.34, 0.02, 0.34), b)
		stats["weigh_yards"] = int(stats.get("weigh_yards", 0)) + 1
	town.call("_mi", root, "WeighYardApron", ab.mesh(earth), false)
	town.call("_mi", root, "WeighBeam", tb.mesh(timber), true)


# ------------------------------------------------------------------------------------------------------------ the strand
## a lofted plank hull: seven stations stem to stern, the sides from keel to gunwale (both faces: an open boat is seen from
## inside), two thwarts. Local x along the keel, y up, z across; `len` overall
func _hull(mb: RefCounted, origin: Vector3, basis: Basis, length: float) -> void:
	var beam: float = length * 0.16
	var depth: float = length * 0.11
	var st: Array = []
	for k in range(7):
		var t: float = -1.0 + float(k) / 3.0
		var half: float = beam * pow(maxf(0.0, 1.0 - t * t), 0.62) + 0.02
		st.append([t * length * 0.5, depth * 0.5 * t * t, half, depth * (1.0 + 0.8 * t * t)])
	var P := func(x: float, y: float, z: float) -> Vector3: return origin + basis * Vector3(x, y, z)
	for k in range(6):
		var a: Array = st[k]
		var b: Array = st[k + 1]
		for sgn: float in [-1.0, 1.0]:
			var k0: Vector3 = P.call(a[0], a[1], 0.0)
			var k1: Vector3 = P.call(b[0], b[1], 0.0)
			var g0: Vector3 = P.call(a[0], a[3], a[2] * sgn)
			var g1: Vector3 = P.call(b[0], b[3], b[2] * sgn)
			var nrm: Vector3 = ((k1 - k0).cross(g0 - k0)).normalized() * sgn
			if nrm.length() < 0.5:
				nrm = basis * Vector3(0, 0, sgn)
			mb.call("quad", k0, k1, g1, g0, nrm)
			mb.call("quad", k0, k1, g1, g0, -nrm)
	for tx: float in [-0.22, 0.2]:
		var half2: float = beam * pow(1.0 - 4.0 * tx * tx, 0.62) * 0.94
		mb.call("box", P.call(tx * length, depth * 0.78, 0.0), Vector3(0.11, 0.025, half2), basis)
	# the mast stepped a little forward of the middle, the lateen's yard lashed along it
	mb.call("box", P.call(length * 0.08, depth * 0.5 + length * 0.26, 0.0), Vector3(0.05, length * 0.26, 0.05), basis)
	mb.call("box", P.call(length * 0.02, depth * 0.5 + length * 0.40, 0.0), Vector3(length * 0.36, 0.035, 0.035), basis * Basis(Vector3(0, 0, 1), 0.5))


func _build_strand(root: Node3D) -> void:
	var timber: Material = town.call("lib_mat", "wood.timber", 1.2, Vector3(1.25, 1.12, 0.92), 0.5)
	var mb = EsperTown.MeshBuild.new()
	var fb = EsperTown.MeshBuild.new()
	var bi := 0
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		var kind: String = str(e.get("kind", ""))
		var x: float = float(e["x"])
		var z: float = float(e["z"])
		var ry: float = float(e.get("ry", 0.0))
		if kind == "boat":
			# hauled out and heeled over on its bilge, the keel on the ground
			var heel: float = (0.12 + 0.08 * _h(bi, 3)) * (1.0 if _h(bi, 4) > 0.5 else -1.0)
			var b := Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, heel)
			_hull(mb, Vector3(x, _gy(x, z) + 0.06, z), b, float(e.get("len", 7.0)))
			stats["boats"] += 1
			bi += 1
		elif kind == "drying-frame":
			# two trestles of crossed poles and three rails between them
			var w: float = float(e.get("w", 9.0))
			var h: float = float(e.get("h", 2.2))
			var b2 := Basis(Vector3.UP, ry)
			for sgn: float in [-1.0, 1.0]:
				var foot := Vector3(x, 0, z) + b2 * Vector3(sgn * w * 0.5, 0, 0)
				var gy := _gy(foot.x, foot.z)
				for lean: float in [-1.0, 1.0]:
					var pb := b2 * Basis(Vector3.RIGHT, lean * 0.30)
					fb.box(Vector3(foot.x, gy + h * 0.5 - 0.1, foot.z) + b2 * Vector3(0, 0, lean * -h * 0.15), Vector3(0.05, h * 0.54, 0.05), pb)
			var gm: float = _gy(x, z)
			for r in range(3):
				fb.box(Vector3(x, gm + h * (0.5 + 0.22 * r), z), Vector3(w * 0.5 + 0.3, 0.035, 0.035), b2)
			stats["frames"] += 1
	town.call("_mi", root, "StrandBoats", mb.mesh(timber), true)
	town.call("_mi", root, "DryingFrames", fb.mesh(timber), true)
