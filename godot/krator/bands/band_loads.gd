extends Node3D
## The band's loads, beasts and herd (openworld/catch-bowl/PLAN-BANDS.md section 3, stage B2), drawn for the band nearest the
## camera by krator/catch_bowl_bands.gd:
##   AT A TENT COMING DOWN   its roof cloth folded into a roll and its poles bundled on the ground beside it, growing as the tent
##                           comes down (the cloth's metres are the tent's), and its pack camels led up to be loaded
##   A STRUCK TENT           the camels loaded (the kit's pack camel: the bags and the rolled tent) standing at the tent's place;
##                           the hearth stones and the zaribas' thorn are left behind
##   ON THE MARCH            the caravan in three files along the track, head to tail 4.2 m apart, the riding camels at the
##                           files' heads and flanks, the herd driven behind in a loose drift, at the march's place on the leg
##   AT A HALT               the camels hobbled in a ring round the loads piled in the middle
##   CAMPED                  the pack and riding camels hobbled downwind of the tents; the herd out on the pasture by day,
##                           in the zaribas from dusk to dawn
## The herd is drawn at one animal in five (a band's 800-980 head would be 6,000 draws of the kit's goats and sheep); the
## counts say so (`stats`). Every place is a hash of the band, the tent and the beast: nothing by draw order.
const HERD_DRAWN := 0.2
const FILE_GAP := 4.2

var bands: Node3D = null       # krator/catch_bowl_bands.gd
var city: KratorMultikitCity = null
var stats := {"pack": 0, "riding": 0, "goats": 0, "sheep": 0, "rolls": 0, "mode": ""}
var _mmis: Dictionary = {}     # proto id -> [MultiMeshInstance3D] one a surface
var _roll_mi: MultiMeshInstance3D = null
var _pole_mi: MultiMeshInstance3D = null


func setup(p_bands: Node3D, p_city: KratorMultikitCity) -> void:
	bands = p_bands
	city = p_city
	_roll_mi = _prim_mm("Rolls", _roll_mesh(), Color(0.11, 0.09, 0.08))
	_pole_mi = _prim_mm("Poles", _pole_mesh(), Color(0.42, 0.33, 0.22))


func clear() -> void:
	for pid: String in _mmis.keys():
		for mi_v: Variant in (_mmis[pid] as Array):
			(mi_v as MultiMeshInstance3D).multimesh.instance_count = 0
	_roll_mi.multimesh.instance_count = 0
	_pole_mi.multimesh.instance_count = 0
	stats["mode"] = ""


func _h(a: int, b: int) -> float:
	var h: int = (a * 73856093) ^ (b * 19349663) ^ 0x2545F491
	h = ((h ^ (h >> 13)) * 1274126177) & 0x7fffffff
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0


func _gy(x: float, z: float) -> float:
	return float(bands.host.call("height_at", x, z))


## everything the band shows besides its standing tents, at op state `s` with each tent's progress `prog`
func show_band(b: Dictionary, s: Dictionary, prog: Dictionary) -> void:
	var o: Dictionary = s["op"]
	var xf := {"desert-nomads:camel-pack#0": [], "desert-nomads:camel-pack#1": [], "desert-nomads:camel-riding#0": [],
		"desert-nomads:goat#0": [], "desert-nomads:goat#1": [], "desert-nomads:sheep#0": [], "desert-nomads:sheep#1": []}
	var rolls: Array = []
	var poles: Array = []
	var bi: int = int(b["i"])
	var herd: Dictionary = b["herd"]
	var op: String = str(o["op"])
	stats["mode"] = op
	if o.has("camp"):
		var c: Dictionary = (b["camps"] as Dictionary)[o["camp"]]
		var recs := {}
		for r_v: Variant in (c["records"] as Array):
			recs[(r_v as Dictionary).get("tent", (r_v as Dictionary)["id"])] = r_v
		var pack_left: int = int(herd["pack"])
		for t_v: Variant in (b["tents"] as Array):
			var t: Dictionary = t_v
			if str(t["role"]) == "stable" or not recs.has(t["id"]):
				continue
			var r: Dictionary = recs[t["id"]]
			var p: float = float(prog.get(t["id"], 1.0))
			var n: int = int(t["camels"])
			pack_left -= n
			var rp := Vector2(float(r["x"]), float(r["z"]))
			var ry: float = float(r["ry"])
			var fwd := Vector2(sin(ry), cos(ry))          # the tent's front (its local +z), toward the hearth
			var side := Vector2(fwd.y, -fwd.x)
			var dep: float = float(r["d"]) * 0.5 + 3.2
			if p < 1.0:
				# the folded cloth and the pole bundle, laid out in front as the tent comes down (or before it goes up)
				var k := 1.0 - p
				var rl := rp + fwd * (dep - 1.6)
				var roll_len: float = clampf(float(r["w"]) * 0.35, 1.4, 4.5)
				rolls.append(Transform3D(Basis(Vector3.UP, ry + PI * 0.5).scaled(Vector3(roll_len, 0.35 + 0.35 * k, 0.35 + 0.35 * k)), Vector3(rl.x, _gy(rl.x, rl.y) + 0.25, rl.y)))
				var pb := rp + fwd * (dep - 1.6) + side * (roll_len * 0.5 + 0.8)
				poles.append(Transform3D(Basis(Vector3.UP, ry + PI * 0.5).scaled(Vector3(float(r["w"]) * 0.45, 0.25 + 0.15 * k, 0.25 + 0.15 * k)), Vector3(pb.x, _gy(pb.x, pb.y) + 0.15, pb.y)))
			if op == "camped" and p >= 1.0:
				continue
			# its camels, side by side in front of it: brought up while it comes down, loaded once it is down
			for q in range(n):
				var cp := rp + fwd * (dep + 1.4) + side * ((float(q) - float(n - 1) * 0.5) * 2.4)
				var yaw := ry + PI * 0.5 + 0.2 * (_h(bi * 131 + q, str(t["id"]).hash() & 4095) - 0.5)
				var v := 0 if p <= 0.0 else 1
				(xf["desert-nomads:camel-pack#%d" % v] as Array).append(_beast_xf(cp, yaw))
		# the rest of the camels and the riding camels hobbled downwind of the camp; the herd out by day, penned by night
		var wind := Vector2(0.7071, 0.7071)
		var hc := Vector2(float((c["hearth"] as Dictionary)["x"]), float((c["hearth"] as Dictionary)["z"]))
		var R: float = float(c["R"])
		var free: int = int(herd["riding"]) + (maxi(0, pack_left) if op == "camped" else 0)
		if op == "camped":
			free += int(herd["pack"]) - maxi(0, pack_left)
		for q in range(free):
			var a := TAU * _h(bi, q * 7 + 1)
			var rr := R + 18.0 + 22.0 * _h(bi, q * 7 + 2)
			var cp2 := hc + wind * (R + 30.0) + Vector2(cos(a), sin(a)) * rr * 0.45
			var key := "desert-nomads:camel-riding#0" if q < int(herd["riding"]) else "desert-nomads:camel-pack#1"
			(xf[key] as Array).append(_beast_xf(cp2, a))
		var day_hour: float = fposmod(float(s["t"]), 1440.0) / 60.0
		var out_grazing: bool = op == "camped" and day_hour > 7.0 and day_hour < 18.5
		var centre := hc + (Vector2(-wind.y, wind.x) * (R + 260.0) if out_grazing else wind * (R + 40.0))
		var spread := 120.0 if out_grazing else 14.0
		_herd(xf, bi, int(herd["goats"]), int(herd["sheep"]), centre, spread, 0.0)
	else:
		# on the march (or halted): the caravan along the leg
		var leg: Dictionary = (b["legs"] as Dictionary)[o["leg"]]
		var km: float = float(o["s"]) if o.has("s") else lerpf(float(o["s0"]), float(o["s1"]), float(s["f"]))
		var head: Vector2 = bands.along(leg, km)
		var ahead: Vector2 = bands.along(leg, km + 0.05)
		var dir := (ahead - head).normalized() if ahead.distance_to(head) > 0.01 else Vector2(0, 1)
		var yaw2 := atan2(dir.x, dir.y)
		var side2 := Vector2(dir.y, -dir.x)
		var pack: int = int(herd["pack"])
		if op == "halt":
			# the camels hobbled in a ring round the loads piled in the middle
			for q in range(pack + int(herd["riding"])):
				var a2 := TAU * float(q) / float(pack + int(herd["riding"]))
				var cp3 := head + Vector2(cos(a2), sin(a2)) * (16.0 + 3.0 * _h(bi, q))
				(xf["desert-nomads:camel-pack#0" if q < pack else "desert-nomads:camel-riding#0"] as Array).append(_beast_xf(cp3, a2 + PI * 0.5))
			for q in range(int(b["tents"].size())):
				var lp := head + Vector2(_h(bi, q * 3) - 0.5, _h(bi, q * 3 + 1) - 0.5) * 12.0
				rolls.append(Transform3D(Basis(Vector3.UP, TAU * _h(bi, q * 3 + 2)).scaled(Vector3(2.6, 0.6, 0.6)), Vector3(lp.x, _gy(lp.x, lp.y) + 0.3, lp.y)))
			_herd(xf, bi, int(herd["goats"]), int(herd["sheep"]), head - dir * 60.0, 30.0, 0.0)
		else:
			# three files of pack camels head to tail, the riding camels leading and on the flanks; the herd behind
			for q in range(pack):
				var file := q % 3
				var rank := q / 3
				var along_km := km - float(rank) * FILE_GAP / 1000.0
				var p0: Vector2 = bands.along(leg, maxf(0.0, along_km)) + side2 * ((float(file) - 1.0) * 3.0)
				(xf["desert-nomads:camel-pack#0"] as Array).append(_beast_xf(p0, yaw2 + 0.06 * (_h(bi, q) - 0.5)))
			for q in range(int(herd["riding"])):
				var lead := q < 6
				var off_km := (-0.006 * float(q) + 0.015) if lead else -float(q - 6) * 0.004
				var flank := (float(q % 2) * 2.0 - 1.0) * (6.0 if lead else 9.0)
				var p1: Vector2 = bands.along(leg, maxf(0.0, km + off_km)) + side2 * flank
				(xf["desert-nomads:camel-riding#0"] as Array).append(_beast_xf(p1, yaw2))
			var tail_km := maxf(0.0, km - float(pack / 3 + 4) * FILE_GAP / 1000.0 - 0.03)
			_herd(xf, bi, int(herd["goats"]), int(herd["sheep"]), bands.along(leg, tail_km), 26.0, yaw2)
	for pid: String in xf.keys():
		_set_proto(pid, xf[pid])
	stats["rolls"] = rolls.size()
	_set_prim(_roll_mi, rolls)
	_set_prim(_pole_mi, poles)
	stats["pack"] = (xf["desert-nomads:camel-pack#0"] as Array).size() + (xf["desert-nomads:camel-pack#1"] as Array).size()
	stats["riding"] = (xf["desert-nomads:camel-riding#0"] as Array).size()
	stats["goats"] = (xf["desert-nomads:goat#0"] as Array).size() + (xf["desert-nomads:goat#1"] as Array).size()
	stats["sheep"] = (xf["desert-nomads:sheep#0"] as Array).size() + (xf["desert-nomads:sheep#1"] as Array).size()


## the herd at one in five, a loose drift round `centre` (heads all one way when driven, `yaw`; scattered when grazing)
func _herd(xf: Dictionary, bi: int, goats: int, sheep: int, centre: Vector2, spread: float, yaw: float) -> void:
	var ng := int(round(float(goats) * HERD_DRAWN))
	var ns := int(round(float(sheep) * HERD_DRAWN))
	for q in range(ng + ns):
		var a := TAU * _h(bi * 17 + 3, q)
		var r := spread * sqrt(_h(bi * 17 + 4, q))
		var p := centre + Vector2(cos(a), sin(a)) * r
		var y := yaw if yaw != 0.0 else TAU * _h(bi * 17 + 5, q)
		var key := "desert-nomads:goat#%d" % (q % 2) if q < ng else "desert-nomads:sheep#%d" % (q % 2)
		(xf[key] as Array).append(_beast_xf(p, y + 0.5 * (_h(bi * 17 + 6, q) - 0.5)))


func _beast_xf(p: Vector2, yaw: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, _gy(p.x, p.y), p.y))


## a kit piece's instances: one MultiMesh a surface, made the first time the piece is wanted
func _set_proto(pid: String, xfs: Array) -> void:
	if not _mmis.has(pid):
		var P: Dictionary = city.protos.get(pid, {})
		if P.is_empty():
			return
		var list: Array = []
		for s_v: Variant in (P["surfaces"] as Array):
			var surf: Dictionary = s_v
			var mesh := ArrayMesh.new()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surf["arrays"])
			if surf["material"] != null:
				mesh.surface_set_material(0, surf["material"])
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			var mi := MultiMeshInstance3D.new()
			mi.name = pid.replace(":", "_").replace("#", "_")
			mi.multimesh = mm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			add_child(mi)
			list.append(mi)
		_mmis[pid] = list
	for mi_v: Variant in (_mmis[pid] as Array):
		var mm2: MultiMesh = (mi_v as MultiMeshInstance3D).multimesh
		mm2.instance_count = xfs.size()
		for i in range(xfs.size()):
			mm2.set_instance_transform(i, xfs[i])


func _prim_mm(nm: String, mesh: Mesh, col: Color) -> MultiMeshInstance3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.roughness = 0.95
	mesh.surface_set_material(0, mat)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	var mi := MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	add_child(mi)
	return mi


func _set_prim(mi: MultiMeshInstance3D, xfs: Array) -> void:
	mi.multimesh.instance_count = xfs.size()
	for i in range(xfs.size()):
		mi.multimesh.set_instance_transform(i, xfs[i])


## a folded cloth roll: a unit cylinder along local x (1 long, 1 across), its ends flattened a little
func _roll_mesh() -> ArrayMesh:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.5
	cm.bottom_radius = 0.5
	cm.height = 1.0
	cm.radial_segments = 10
	cm.rings = 1
	var st := SurfaceTool.new()
	st.create_from(cm, 0)
	var am := st.commit()
	# lay it on its side along x
	var arr := am.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	for i in range(V.size()):
		V[i] = Vector3(V[i].y, V[i].x, V[i].z)
		N[i] = Vector3(N[i].y, N[i].x, N[i].z)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TANGENT] = null
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


## a bundle of tent poles: seven thin staves side by side along local x (1 long), lashed
func _pole_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in range(7):
		var oy := 0.12 * float(k / 3)
		var oz := 0.12 * float(k % 3) - 0.12
		var bx := BoxMesh.new()
		bx.size = Vector3(1.0, 0.07, 0.07)
		var a2 := bx.get_mesh_arrays()
		var V: PackedVector3Array = a2[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = a2[Mesh.ARRAY_NORMAL]
		var I: PackedInt32Array = a2[Mesh.ARRAY_INDEX]
		for i in I:
			st.set_normal(N[i])
			st.add_vertex(V[i] + Vector3(0.0, oy, oz))
	return st.commit()
