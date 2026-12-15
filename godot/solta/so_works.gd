extends RefCounted
## Solta's works outside the yard (settlements/solta/PLAN.md section 4, stage S1), drawn from the ground bake's pans
## (godot/data/solta/ground.json `pans`) and the laid extras (solta-laid.json): the kit buildings are Esper's town module's.
##   THE BUNDS        every pond's earth bank, one prism a shared edge (two ponds' common bank drawn once, at the higher
##                    crest), crest 2.4 m wide 0.8 m over the higher floor, battered to the ground
##   THE BRINE        a still-water sheet a pond, coloured by how far the brine has concentrated: the wells' grey-green, the
##                    concentrators going tan, the last ones and the canal pink (the salt-loving algae of a real saltern)
##   THE CRYSTALLISERS by the season's state, one each by an integer hash: flooded (a film of pink brine over the forming
##                    salt), crusted (the white salt standing dry) or raked (the salt drawn into windrows for the ricks)
##   THE RICKS        cones of raked salt on the causeway's shoulders (one MultiMesh)
##   THE WELLS        the Dasri saqiya rig (krator/hero_station_rig.gd, dasri_saqiya_salt_rake_rig) on each brine well
##   THE LAKE         the salt lake at -1,158 m: one still sheet over the lake's basin (the ground is cut under it)
##   THE QUARRY       the halite face stepped into the rise, its spoil; the loading yard's apron and bales
## Records in, nodes out: nothing here decides where a thing goes.
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const EsperTown := preload("res://esper/es_town.gd")

## the brine's colour by grade (linear): 1-4 the concentrators, 5 the canal, 6 the crystallisers' film
const BRINE_COL := {1: Color(0.030, 0.062, 0.058), 2: Color(0.048, 0.070, 0.056), 3: Color(0.090, 0.082, 0.056),
	4: Color(0.150, 0.080, 0.062), 5: Color(0.200, 0.072, 0.070), 6: Color(0.420, 0.150, 0.165)}

var town: RefCounted = null     # es_town.gd: its lib_mat, MeshBuild and _gy
var ground: RefCounted = null
var meta: Dictionary = {}
var laid: Dictionary = {}
var states := {}                # crystalliser id -> "flooded" | "crusted" | "raked"
var stats := {"bund_runs": 0, "brine_sheets": 0, "crystallisers": 0, "ricks": 0, "rigs": 0, "quarry": 0, "lake": 0}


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
	var pans: Dictionary = meta.get("pans", {})
	if pans.is_empty():
		return
	_build_bunds(works_root, pans)
	_build_brine(water_root, works_root, pans)
	_build_ricks(works_root)
	_build_rigs(works_root)
	_build_lake(water_root)
	_build_quarry(works_root)
	_build_loading(works_root)


func _salt_mat() -> Material:
	return town.call("lib_mat", "ground.salt", 2.2, Vector3(1.30, 1.28, 1.22), 0.85)


# ------------------------------------------------------------------------------------------------------------ the bunds
func _build_bunds(root: Node3D, pans: Dictionary) -> void:
	var half: float = float(pans["bund_m"]) * 0.5
	# every pond's four edges as lines; a shared edge (the same line and span) kept once at the higher crest
	var edges := {}
	for p_v: Variant in (pans["ponds"] as Array):
		var p: Dictionary = p_v
		var x0: float = float(p["x0"]) - half
		var x1: float = float(p["x1"]) + half
		var z0: float = float(p["z0"]) - half
		var z1: float = float(p["z1"]) + half
		var top: float = float(p["floor"]) + 0.8
		for e: Array in [["h", z0, x0, x1], ["h", z1, x0, x1], ["v", x0, z0, z1], ["v", x1, z0, z1]]:
			var k := "%s|%.1f|%.1f|%.1f" % [e[0], e[1], e[2], e[3]]
			if not edges.has(k) or float((edges[k] as Array)[4]) < top:
				edges[k] = [e[0], e[1], e[2], e[3], top]
	var mb = EsperTown.MeshBuild.new()
	for e_v: Variant in edges.values():
		var e: Array = e_v
		var horiz: bool = str(e[0]) == "h"
		var a: float = float(e[2])
		var b: float = float(e[3])
		var n := maxi(1, int(ceil((b - a) / 16.0)))
		for i in range(n):
			var s0: float = lerpf(a, b, float(i) / n)
			var s1: float = lerpf(a, b, float(i + 1) / n)
			_bund_piece(mb, horiz, float(e[1]), s0, s1, float(e[4]), half)
		stats["bund_runs"] += 1
	var mesh: ArrayMesh = mb.mesh(town.call("lib_mat", "earth.clay.raw", 2.4, Vector3(1.18, 1.12, 1.02), 0.45))
	town.call("_mi", root, "Bunds", mesh, true)


## one stretch of bank: a trapezoid prism, crest 2*half wide at `top`, its foot 2*(half+1.6) wide 0.4 m into the ground
func _bund_piece(mb: Variant, horiz: bool, line: float, s0: float, s1: float, top: float, half: float) -> void:
	var foot := half + 1.6
	var pt := func(s: float, off: float, y: float) -> Vector3: return Vector3(s, y, line + off) if horiz else Vector3(line + off, y, s)
	var g0: float = minf(_gy((s0 if horiz else line), (line if horiz else s0)), top) - 0.4
	var g1: float = minf(_gy((s1 if horiz else line), (line if horiz else s1)), top) - 0.4
	var up := Vector3.UP
	var side := Vector3(0, 0, 1) if horiz else Vector3(1, 0, 0)
	# the crest
	mb.quad(pt.call(s0, -half, top), pt.call(s1, -half, top), pt.call(s1, half, top), pt.call(s0, half, top), up)
	# the two batters
	for sg: float in [-1.0, 1.0]:
		var n: Vector3 = (side * sg * 0.8 + up * 0.6).normalized()
		mb.quad(pt.call(s0, half * sg, top), pt.call(s1, half * sg, top), pt.call(s1, foot * sg, g1), pt.call(s0, foot * sg, g0), n)
	# the ends (closed: a bank ends at a corner)
	var along := Vector3(1, 0, 0) if horiz else Vector3(0, 0, 1)
	mb.quad(pt.call(s0, -foot, g0), pt.call(s0, -half, top), pt.call(s0, half, top), pt.call(s0, foot, g0), -along)
	mb.quad(pt.call(s1, foot, g1), pt.call(s1, half, top), pt.call(s1, -half, top), pt.call(s1, -foot, g1), along)


# ------------------------------------------------------------------------------------------------------------ the brine
func _brine_mat(grade: int) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = STILL_SHADER
	m.set_shader_parameter("colour", Vector3(BRINE_COL[grade].r, BRINE_COL[grade].g, BRINE_COL[grade].b))
	m.set_shader_parameter("roughness", 0.04 if grade < 6 else 0.10)
	return m


func _build_brine(water_root: Node3D, works_root: Node3D, pans: Dictionary) -> void:
	var depth: float = float(pans["brine_m"])
	var sheets := {}     # grade -> MeshBuild
	var salt_mb = EsperTown.MeshBuild.new()
	var rows_mb = EsperTown.MeshBuild.new()
	for p_v: Variant in (pans["ponds"] as Array):
		var p: Dictionary = p_v
		var role: String = str(p["role"])
		var fl: float = float(p["floor"])
		var x0: float = float(p["x0"]) - 0.2
		var x1: float = float(p["x1"]) + 0.2
		var z0: float = float(p["z0"]) - 0.2
		var z1: float = float(p["z1"]) + 0.2
		if role == "crystalliser":
			stats["crystallisers"] += 1
			var u: float = _h(int(p.get("row", 0)) + 11, int(p.get("col", 0)) + 37)
			var st: String = "flooded" if u < 0.5 else ("crusted" if u < 0.8 else "raked")
			states[str(p["id"])] = st
			# the salt bed on the floor (every state has it), 6 cm proud
			salt_mb.quad(Vector3(x0, fl + 0.06, z0), Vector3(x1, fl + 0.06, z0), Vector3(x1, fl + 0.06, z1), Vector3(x0, fl + 0.06, z1), Vector3.UP)
			if st == "flooded":
				_sheet(sheets, 6, x0, x1, z0, z1, fl + 0.10)
			elif st == "raked":
				# windrows across the pan, 3 m apart, 0.25 m high
				var zz: float = z0 + 2.0
				while zz < z1 - 1.5:
					_ridge(rows_mb, x0 + 1.5, x1 - 1.5, zz, fl + 0.06, 0.25, 0.55)
					zz += 3.0
		else:
			var grade: int = int(p.get("grade", 1))
			if role == "canal":
				grade = 5
			_sheet(sheets, grade, x0, x1, z0, z1, fl + depth)
	for g: int in sheets.keys():
		var mi: MeshInstance3D = town.call("_mi", water_root, "Brine_%d" % g, (sheets[g]).mesh(_brine_mat(g)), false)
		mi.set_meta("grade", g)
		stats["brine_sheets"] += 1
	town.call("_mi", works_root, "SaltBeds", salt_mb.mesh(_salt_mat()), false)
	if not rows_mb.I.is_empty():
		town.call("_mi", works_root, "SaltWindrows", rows_mb.mesh(_salt_mat()), false)


func _sheet(sheets: Dictionary, grade: int, x0: float, x1: float, z0: float, z1: float, y: float) -> void:
	if not sheets.has(grade):
		sheets[grade] = EsperTown.MeshBuild.new()
	(sheets[grade]).quad(Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), Vector3.UP)


## a windrow: a triangular ridge along x from xa to xb at z, `h` high, `w` across
func _ridge(mb: Variant, xa: float, xb: float, z: float, y: float, h: float, w: float) -> void:
	var nf := Vector3(0, 0.6, -0.8).normalized()
	var nb := Vector3(0, 0.6, 0.8).normalized()
	mb.quad(Vector3(xa, y, z - w), Vector3(xb, y, z - w), Vector3(xb, y + h, z), Vector3(xa, y + h, z), nf)
	mb.quad(Vector3(xa, y + h, z), Vector3(xb, y + h, z), Vector3(xb, y, z + w), Vector3(xa, y, z + w), nb)


# ------------------------------------------------------------------------------------------------------------ the ricks
func _build_ricks(root: Node3D) -> void:
	var cone := CylinderMesh.new()
	cone.top_radius = 0.08
	cone.bottom_radius = 1.0
	cone.height = 1.0
	cone.radial_segments = 14
	cone.rings = 2
	cone.material = _salt_mat()
	var xfs: Array = []
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("kind", "")) != "rick":
			continue
		var r: float = float(e["r"])
		var h: float = float(e["h"])
		var y: float = _gy(float(e["x"]), float(e["z"]))
		xfs.append(Transform3D(Basis(Vector3.UP, _h(int(e["x"]), int(e["z"])) * TAU).scaled(Vector3(r, h, r)), Vector3(float(e["x"]), y + h * 0.5 - 0.05, float(e["z"]))))
	if xfs.is_empty():
		return
	town.call("_mm", root, "Ricks", cone, xfs, true)
	stats["ricks"] = xfs.size()


# ------------------------------------------------------------------------------------------------------------ the wells
func _build_rigs(root: Node3D) -> void:
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if not e.has("station"):
			continue
		var x: float = float(e["x"])
		var z: float = float(e["z"])
		var rig: Node3D = KratorHeroStationRig.make(str(e["station"]), Transform3D(Basis(Vector3.UP, float(e.get("ry", 0.0))), Vector3(x, _gy(x, z), z)))
		rig.name = "Saqiya_" + str(e["id"]).replace(".", "_")
		root.add_child(rig)
		stats["rigs"] += 1


# ------------------------------------------------------------------------------------------------------------ the lake
func _build_lake(water_root: Node3D) -> void:
	var lk: Dictionary = meta.get("lake", {})
	if lk.is_empty():
		return
	# the salt lake's basin, west and north of the works (px 1150-1168, 1140-1149): one sheet at its level; the ground stands
	# over it everywhere but the basin, which the bake cut 2 m under the level
	var plane := PlaneMesh.new()
	plane.size = Vector2(38000.0, 22000.0)
	var m := ShaderMaterial.new()
	m.shader = STILL_SHADER
	m.set_shader_parameter("colour", Vector3(0.060, 0.090, 0.088))
	m.set_shader_parameter("roughness", 0.05)
	KWaterBake.shore_material(m)   # the shore (krator/water_bake.gd; --no-water-shore off)
	plane.material = m
	var mi: MeshInstance3D = town.call("_mi", water_root, "SaltLake", plane, false)
	mi.position = Vector3(-21000.0, float(lk["level_m"]), -9000.0)
	stats["lake"] = 1


# ------------------------------------------------------------------------------------------------------------ the quarry
func _build_quarry(root: Node3D) -> void:
	var rock: Material = town.call("lib_mat", "ground.salt.ochre", 2.8, Vector3(1.05, 1.0, 0.98), 0.25)
	var mb = EsperTown.MeshBuild.new()
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("kind", "")) != "quarry-face":
			continue
		var cx: float = float(e["x"])
		var cz: float = float(e["z"])
		var ry: float = float(e.get("ry", 0.0))
		var b := Basis(Vector3.UP, ry)
		var g: float = _gy(cx, cz)
		var w: float = float(e["w"])
		var dp: float = float(e.get("depth", 6.0))
		# the face: three benches stepped back into the rise, each 2 m high and 4 m deep, the working floor in front
		for k in range(3):
			var hh: float = 2.0 * (k + 1)
			var c := Vector3(cx, g - 1.0 + hh * 0.5, cz) + b * Vector3(0, 0, -4.0 * k - 3.0)
			mb.box(c, Vector3(w * 0.5 - 4.0 * k, hh * 0.5 + 1.0, 2.2), b)
		# spoil: the rejected crumb in low heaps beside the floor
		for s in range(5):
			var o := b * Vector3(-w * 0.5 - 6.0 + 3.5 * s, 0, 9.0 + 2.0 * _h(s, 3))
			mb.box(Vector3(cx + o.x, g + 0.4, cz + o.z), Vector3(1.6, 0.6, 1.3), Basis(Vector3.UP, ry + 0.4 * s))
		stats["quarry"] += 1
		var _d := dp
	if not mb.I.is_empty():
		town.call("_mi", root, "QuarryFace", mb.mesh(rock), true)


# ------------------------------------------------------------------------------------------------------------ the loading yard
func _build_loading(root: Node3D) -> void:
	var earth: Material = town.call("lib_mat", "earth.floor.packed", 2.4, Vector3(1.06, 1.0, 0.92), 0.4)
	var bales: Material = town.call("lib_mat", "earth.adobe.pale", 1.2, Vector3(1.25, 1.22, 1.15), 0.7)
	var ap = EsperTown.MeshBuild.new()
	var bb = EsperTown.MeshBuild.new()
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		if str(e.get("kind", "")) != "loading-yard":
			continue
		var cx: float = float(e["x"])
		var cz: float = float(e["z"])
		var w: float = float(e["w"])
		var d: float = float(e["d"])
		# the apron in 4 m cells on the ground, 6 cm proud
		var nx := int(ceil(w / 4.0))
		var nz := int(ceil(d / 4.0))
		for j in range(nz):
			for i in range(nx):
				var xa: float = cx - w * 0.5 + 4.0 * i
				var za: float = cz - d * 0.5 + 4.0 * j
				var xb: float = minf(xa + 4.0, cx + w * 0.5)
				var zb: float = minf(za + 4.0, cz + d * 0.5)
				ap.quad(Vector3(xa, _gy(xa, za) + 0.06, za), Vector3(xb, _gy(xb, za) + 0.06, za), Vector3(xb, _gy(xb, zb) + 0.06, zb), Vector3(xa, _gy(xa, zb) + 0.06, zb), Vector3.UP)
		# the baled salt waiting for the carriers: stacks of matting bales, 1.1 x 0.6 x 0.7 m, three high
		for s in range(6):
			var sx: float = cx - w * 0.5 + 6.0 + 8.0 * s
			var sz: float = cz + d * 0.5 - 4.0
			var gy: float = _gy(sx, sz)
			for k in range(3):
				for q in range(4):
					var c := Vector3(sx + (q % 2) * 1.2, gy + 0.36 + 0.7 * k, sz + (q / 2) * 0.7)
					bb.box(c, Vector3(0.55, 0.35, 0.3), Basis(Vector3.UP, 0.04 * (q - 1.5)))
	if not ap.I.is_empty():
		town.call("_mi", root, "LoadingApron", ap.mesh(earth), false)
	if not bb.I.is_empty():
		town.call("_mi", root, "SaltBales", bb.mesh(bales), true)
