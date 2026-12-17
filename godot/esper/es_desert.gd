extends Node3D
## The desert round Esper (the owner, 2026-11-30: "making the wider desert terrain looks good - it's very montonous -
## needs more rocks etc"). Three layers, every one the region's own module where it has one (CLAUDE.md: take the core
## module), placed in Esper's frame by deterministic hashes (core/rand's KRand), never on the town:
##   BOULDERS   krator/catch_bowl_rocks.gd (the region's faceted, desert-varnished boulders, 3-20 m, on the slopes and
##              the rises, a 4.4 km field round the camera), bound to this node as its host: height_at, rock_allowed_at
##              (the exclusion grid below) and surface_tint_at (the ground's colour for the rock's foot)
##   STONES     the same boulder meshes and material at 0.3-2.4 m, in clustered stone fields over the flats (desert
##              pavement where the ground is gravel, lag where the wind took the sand), a 320 m ring round the camera
##   SCRUB      krator/catch_bowl_flora.gd's own plant meshes and LOD buckets (broom, saltbush, thorn scrub, aloe on the dry
##              ground; tamarisk, reeds and grass tufts where the river and the leat wet it), a 220 m ring
## THE EXCLUSION GRID: 4 m cells over +-1300 m, marked once: the walled town and 22 m round it, every garden plot and 4 m
## round it, the tracks, the leat, the halt and the refugees' tents, the tanks, and the river itself (ground wetness).

const KRand := preload("res://tests/rand/krand.gd")
const RocksScript := preload("res://krator/catch_bowl_rocks.gd")
const FloraScript := preload("res://krator/catch_bowl_flora.gd")

const SEED := 9133
const EX_CELL := 4.0
const EX_HALF := 1300.0
const STONE_R := 300.0
const STONE_CELL := 10.0
const SCRUB_R := 200.0
const SCRUB_CELL := 7.0
const MOVED := 30.0

var scene: Node3D = null
var ground: RefCounted = null
var cam: Camera3D = null
var rocks: Node3D = null
var flora: Node3D = null
var stone_mmis: Array = []
var outcrop_xz := PackedVector2Array()   # every outcrop's place (the tests read these: a headless MultiMesh keeps no transforms)
var ex := PackedByteArray()
var ex_n := 0
var _last := Vector3(1e12, 0, 1e12)
var stats := {"stones": 0, "scrub": 0, "ms_grid": 0, "ms_rebuild": 0.0}


func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> void:
	scene = p_scene
	ground = p_ground
	cam = p_cam
	var t0 := Time.get_ticks_msec()
	_build_exclusion()
	stats["ms_grid"] = Time.get_ticks_msec() - t0
	rocks = RocksScript.new()
	rocks.name = "Boulders"
	add_child(rocks)
	rocks.call("bind", self, cam)
	# the stones: the boulders' three meshes and material at a tenth of their size
	var shapes: Array = rocks.get("_shapes")
	for i in range(shapes.size()):
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.use_custom_data = true
		m.mesh = shapes[i]
		m.instance_count = 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Stones_%d" % i
		mmi.multimesh = m
		mmi.material_override = rocks.get("rock_mat")
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mmi)
		stone_mmis.append(mmi)
	_build_outcrops(shapes)
	flora = FloraScript.new()
	flora.name = "Scrub"
	add_child(flora)   # its _ready builds the plant meshes and buckets; it streams nothing itself (no host bound)
	stats["ms_setup"] = Time.get_ticks_msec() - t0


## OUTCROPS: the flats beyond the rings would be bare (the region's boulders take only the slopes), so a fixed layer of
## sparse rock outcrops, 1.5-5 m, clustered on a 300 m noise, out to 1.6 km from the town, built once (three MultiMeshes)
const OUTCROP_R := 1600.0
const OUTCROP_CELL := 55.0
const OUTCROP_CHUNK := 800.0   # 4 x 4 cells over the 3.2 km disc, three shapes each: about 25 draws in view, against the gate's 2,500
const OUTCROP_SEEN := 1500.0   # a cell is drawn while the camera is within this of its box


func _build_outcrops(shapes: Array) -> void:
	var xfs: Array = [[], [], []]
	var cols: Array = [[], [], []]
	var custs: Array = [[], [], []]
	var n := int(ceil(OUTCROP_R / OUTCROP_CELL))
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var h := KRand.cell(SEED + 41, i, j)
			var x := (float(i) + KRand.unit(h)) * OUTCROP_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * OUTCROP_CELL
			if x * x + z * z > OUTCROP_R * OUTCROP_R or x * x + z * z < 260.0 * 260.0:
				continue
			var cl := _vnoise(x, z, 300.0, 13)
			if KRand.unit(KRand.mix32(h + 2)) > smoothstep(0.48, 0.78, cl) * 0.9:
				continue
			if not rock_allowed_at(x, z):
				continue
			# a little group: the outcrop and two or three smaller blocks round it
			var parts := 1 + int(KRand.unit(KRand.mix32(h + 3)) * 3.0)
			for q in range(parts):
				var hq := KRand.mix32(h + 10 + q * 7)
				var ox := x + (KRand.unit(hq) - 0.5) * 9.0 * float(q > 0)
				var oz := z + (KRand.unit(KRand.mix32(hq + 1)) - 0.5) * 9.0 * float(q > 0)
				var us := KRand.unit(KRand.mix32(hq + 2))
				var s: float = (1.5 + 3.5 * us) * (1.0 if q == 0 else 0.45)
				var g := height_at(ox, oz)
				var b := Basis(Vector3.UP, KRand.unit(KRand.mix32(hq + 3)) * TAU).scaled(Vector3(s, s * (0.5 + 0.3 * us), s))
				var k := int(KRand.mix32(hq + 4) & 0x7fffffff) % 3
				(xfs[k] as Array).append(Transform3D(b, Vector3(ox, g - s * 0.18, oz)))
				outcrop_xz.append(Vector2(ox, oz))
				var shade := 0.72 + 0.30 * KRand.unit(KRand.mix32(hq + 5))
				(cols[k] as Array).append(Color(0.47 * shade, 0.37 * shade, 0.29 * shade))
				var gt := surface_tint_at(ox, oz)
				(custs[k] as Array).append(Color(gt.r, gt.g, gt.b, g))
	# one MultiMesh an 800 m cell and shape, so the camera culls what is behind it and the far cells by range; no shadows
	# (the sun's two cascades end at 160 m and the outcrops start 260 m out): one MultiMesh over 3 km in every shadow pass
	# had cost 2.4 M primitives at the market
	var cells := {}
	for k in range(shapes.size()):
		var arr: Array = xfs[k]
		for q in range(arr.size()):
			var o: Vector3 = (arr[q] as Transform3D).origin
			var ck := Vector3i(int(floor(o.x / OUTCROP_CHUNK)), int(floor(o.z / OUTCROP_CHUNK)), k)
			if not cells.has(ck):
				cells[ck] = []
			(cells[ck] as Array).append(q)
	var total := 0
	for ck: Vector3i in cells.keys():
		var k: int = ck.z
		var idx: Array = cells[ck]
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.use_colors = true
		m.use_custom_data = true
		m.mesh = shapes[k]
		m.instance_count = idx.size()
		for q in range(idx.size()):
			var src: int = idx[q]
			m.set_instance_transform(q, (xfs[k] as Array)[src])
			m.set_instance_color(q, (cols[k] as Array)[src])
			m.set_instance_custom_data(q, (custs[k] as Array)[src])
		total += idx.size()
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "Outcrops_%d_%d_%d" % [ck.x, ck.y, k]
		mmi.multimesh = m
		mmi.material_override = rocks.get("rock_mat")
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_end = OUTCROP_SEEN
		add_child(mmi)
	stats["outcrops"] = total


# ------------------------------------------------------------------------------------------------ the host's side
func height_at(x: float, z: float) -> float:
	return float(ground.height_at(x, z))


func _ex_at(x: float, z: float) -> bool:
	var i := int(floor((x + EX_HALF) / EX_CELL))
	var j := int(floor((z + EX_HALF) / EX_CELL))
	if i < 0 or j < 0 or i >= ex_n or j >= ex_n:
		return false
	return ex[j * ex_n + i] != 0


func rock_allowed_at(x: float, z: float) -> bool:
	# and never on a salt crust (Solta's sabkha: a dead-level skin with no stone on it); Esper has none
	return not _ex_at(x, z) and float(ground.wet_at(x, z)) < 0.55 and float(ground.crust_at(x, z)) < 0.3


func surface_tint_at(_x: float, _z: float) -> Color:
	return Color(0.58, 0.46, 0.33)


# ------------------------------------------------------------------------------------------------ the exclusion grid
func _build_exclusion() -> void:
	ex_n = int(2.0 * EX_HALF / EX_CELL)
	ex.resize(ex_n * ex_n)
	var town: RefCounted = scene.get("town")
	var laid: Dictionary = town.get("laid")
	var cen := Vector2(float((laid["centre"] as Array)[0]), float((laid["centre"] as Array)[1]))
	# the town: its zone pushed 22 m out from the centre
	var zp := PackedVector2Array()
	for p_v: Variant in (laid.get("zone", []) as Array):
		var p := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
		zp.append(p + (p - cen).normalized() * 22.0)
	var bb := Rect2(zp[0], Vector2.ZERO)
	for q: Vector2 in zp:
		bb = bb.expand(q)
	_mark_rect(bb, func(x: float, z: float) -> bool: return Geometry2D.is_point_in_polygon(Vector2(x, z), zp))
	for f_v: Variant in (laid.get("fields", []) as Array):
		var f: Dictionary = f_v
		_mark_obb(float(f["x"]), float(f["z"]), float(f["w"]) * 0.5 + 4.0, float(f["d"]) * 0.5 + 4.0, float(f["ry"]))
	var gm: Dictionary = ground.get("meta")
	for t_k: String in (gm.get("tracks", {}) as Dictionary).keys():
		var tr: Array = (gm["tracks"] as Dictionary)[t_k]
		for i in range(tr.size() - 1):
			_mark_strip(Vector2(float(tr[i][0]), float(tr[i][1])), Vector2(float(tr[i + 1][0]), float(tr[i + 1][1])), 9.0)
	var leat: Array = ground.get("leat")
	for i in range(leat.size() - 1):
		_mark_strip(Vector2(float(leat[i][0]), float(leat[i][1])), Vector2(float(leat[i + 1][0]), float(leat[i + 1][1])), 5.0)
	for e_v: Variant in (laid.get("extras", []) as Array):
		var e: Dictionary = e_v
		_mark_obb(float(e["x"]), float(e["z"]), 26.0, 26.0, 0.0)
	# the gardens' shades and huts (es_town._add_field_shades) stand outside the zone: no stone or bush in or against them
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if bool(L.get("field_shade", false)) or bool(L.get("field_hut", false)):
			_mark_obb(float(L["x"]), float(L["z"]), float(L["w"]) * 0.5 + 3.0, float(L["d"]) * 0.5 + 3.0, float(L["ry"]))
	_mark_obb(-185.0, -182.0, 20.0, 20.0, 0.0)
	# a site's earthworks (Solta's pans field, ground.json pans.field [x0, z0, x1, z1]), 30 m round; Esper has none
	if gm.get("pans") is Dictionary:
		var fd: Array = (gm["pans"] as Dictionary)["field"]
		_mark_obb((float(fd[0]) + float(fd[2])) * 0.5, (float(fd[1]) + float(fd[3])) * 0.5, (float(fd[2]) - float(fd[0])) * 0.5 + 30.0, (float(fd[3]) - float(fd[1])) * 0.5 + 30.0, 0.0)


func _mark_rect(r: Rect2, test: Callable) -> void:
	var i0 := clampi(int(floor((r.position.x + EX_HALF) / EX_CELL)), 0, ex_n - 1)
	var i1 := clampi(int(floor((r.end.x + EX_HALF) / EX_CELL)), 0, ex_n - 1)
	var j0 := clampi(int(floor((r.position.y + EX_HALF) / EX_CELL)), 0, ex_n - 1)
	var j1 := clampi(int(floor((r.end.y + EX_HALF) / EX_CELL)), 0, ex_n - 1)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var x := -EX_HALF + (float(i) + 0.5) * EX_CELL
			var z := -EX_HALF + (float(j) + 0.5) * EX_CELL
			if bool(test.call(x, z)):
				ex[j * ex_n + i] = 1


func _mark_obb(cx: float, cz: float, hx: float, hz: float, ry: float) -> void:
	var r := sqrt(hx * hx + hz * hz)
	var c := cos(ry)
	var s := sin(ry)
	_mark_rect(Rect2(cx - r, cz - r, 2.0 * r, 2.0 * r), func(x: float, z: float) -> bool:
		var dx := x - cx
		var dz := z - cz
		return absf(dx * c - dz * s) <= hx and absf(dx * s + dz * c) <= hz)


func _mark_strip(a: Vector2, b: Vector2, w: float) -> void:
	var d := b - a
	if d.length() < 0.01:
		return
	_mark_obb((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, w * 0.5, d.length() * 0.5 + w * 0.5, atan2(d.x, d.y))


# ------------------------------------------------------------------------------------------------ the rings
## the rings are computed on a worker thread (WorkerThreadPool, as catch_bowl_flora streams) and applied on the main one:
## the compute reads only the ground's arrays, the exclusion grid and the hashes, and writes only its own result
var _task := -1
var _task_res := {}


func _process(_dt: float) -> void:
	if cam == null or ground == null:
		return
	if _task >= 0:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_task_res)
		return
	var p := cam.global_position
	if Vector2(p.x - _last.x, p.z - _last.z).length() < MOVED:
		return
	_last = p
	_task_res = {}
	_task = WorkerThreadPool.add_task(func() -> void: _task_res = _compute(p))


func _exit_tree() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1


## value noise in [0, 1] on a lattice of `scale` metres (integer hashes: no sin hash, CLAUDE.md)
func _vnoise(x: float, z: float, scale: float, salt: int) -> float:
	var fx := x / scale
	var fz := z / scale
	var ix := int(floor(fx))
	var iz := int(floor(fz))
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	tx = tx * tx * (3.0 - 2.0 * tx)
	tz = tz * tz * (3.0 - 2.0 * tz)
	var a := KRand.unit(KRand.cell(SEED + salt, ix, iz))
	var b := KRand.unit(KRand.cell(SEED + salt, ix + 1, iz))
	var c := KRand.unit(KRand.cell(SEED + salt, ix, iz + 1))
	var d := KRand.unit(KRand.cell(SEED + salt, ix + 1, iz + 1))
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


## the same, at once on this thread (the tests and the first frame)
func rebuild(p: Vector3) -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_last = p
	_apply(_compute(p))


func _compute(p: Vector3) -> Dictionary:
	var t0 := Time.get_ticks_usec()
	var res := {"stones": _compute_stones(p), "scrub": _compute_scrub(p)}
	res["ms"] = float(Time.get_ticks_usec() - t0) / 1000.0
	return res


func _apply(res: Dictionary) -> void:
	if res.is_empty():
		return
	var st: Dictionary = res["stones"]
	var total := 0
	for k in range(stone_mmis.size()):
		var m: MultiMesh = (stone_mmis[k] as MultiMeshInstance3D).multimesh
		var arr: Array = (st["xfs"] as Array)[k]
		m.instance_count = arr.size()
		for q in range(arr.size()):
			m.set_instance_transform(q, arr[q])
			m.set_instance_color(q, ((st["cols"] as Array)[k] as Array)[q])
			m.set_instance_custom_data(q, ((st["custs"] as Array)[k] as Array)[q])
		total += arr.size()
	stats["stones"] = total
	var sc: Dictionary = res["scrub"]
	flora.call("_apply_buffers", {"origin": sc["origin"], "bufs": sc["bufs"]})
	stats["scrub"] = int(sc["count"])
	stats["ms_rebuild"] = float(res["ms"])


func _compute_stones(p: Vector3) -> Dictionary:
	var xfs: Array = [[], [], []]
	var cols: Array = [[], [], []]
	var custs: Array = [[], [], []]
	var n := int(ceil(STONE_R / STONE_CELL))
	var ci := int(floor(p.x / STONE_CELL))
	var cj := int(floor(p.z / STONE_CELL))
	var r2 := STONE_R * STONE_R
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 11, i, j)
			var x := (float(i) + KRand.unit(h)) * STONE_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * STONE_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2:
				continue
			# clustered: stone fields where a 90 m noise is high, a scatter of single stones between
			var field := _vnoise(x, z, 90.0, 3)
			var keep: float = smoothstep(0.52, 0.80, field) * 0.85 + 0.06
			if KRand.unit(KRand.mix32(h + 2)) > keep:
				continue
			if not rock_allowed_at(x, z):
				continue
			var us := KRand.unit(KRand.mix32(h + 3))
			var s: float = 0.28 + 2.1 * us * us * us * (0.6 + field)
			var g := height_at(x, z)
			var b := Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 4)) * TAU).scaled(Vector3(s, s * (0.5 + 0.35 * us), s))
			var k := int(KRand.mix32(h + 5) & 0x7fffffff) % 3
			(xfs[k] as Array).append(Transform3D(b, Vector3(x, g - s * 0.16, z)))
			var shade := 0.74 + 0.30 * KRand.unit(KRand.mix32(h + 6))
			(cols[k] as Array).append(Color(0.45 * shade, 0.37 * shade, 0.30 * shade))
			var gt := surface_tint_at(x, z)
			(custs[k] as Array).append(Color(gt.r, gt.g, gt.b, g))
	return {"xfs": xfs, "cols": cols, "custs": custs}


func _scrub_species(x: float, z: float, u: float, wet: float, slope: float) -> String:
	if wet > 0.30:
		# the river's and the leat's banks
		if u > 0.62:
			return "tamarisk"
		if u > 0.34:
			return "shore_reed"
		return "savanna_grass"
	if slope > 0.35:
		return "desert_aloe" if u > 0.55 else ""
	if u > 0.72:
		return "broom"
	if u > 0.46:
		return "saltbush"
	if u > 0.30:
		return "thorn_scrub"
	if u > 0.20:
		return "desert_aloe"
	return "savanna_grass"


func _compute_scrub(p: Vector3) -> Dictionary:
	var sp_tab: Dictionary = FloraScript.SPECIES
	var lists := {}
	var origin := Vector3(floor(p.x / 16.0) * 16.0, height_at(p.x, p.z), floor(p.z / 16.0) * 16.0)
	var n := int(ceil(SCRUB_R / SCRUB_CELL))
	var ci := int(floor(p.x / SCRUB_CELL))
	var cj := int(floor(p.z / SCRUB_CELL))
	var r2 := SCRUB_R * SCRUB_R
	var count := 0
	for dj in range(-n, n + 1):
		for di in range(-n, n + 1):
			var i := ci + di
			var j := cj + dj
			var h := KRand.cell(SEED + 23, i, j)
			var x := (float(i) + KRand.unit(h)) * SCRUB_CELL
			var z := (float(j) + KRand.unit(KRand.mix32(h + 1))) * SCRUB_CELL
			if (x - p.x) * (x - p.x) + (z - p.z) * (z - p.z) > r2:
				continue
			var wet := float(ground.wet_at(x, z))
			# sparse on the dry ground, in loose clumps; thick along the water
			var dens: float = 0.05 + 0.16 * smoothstep(0.45, 0.85, _vnoise(x, z, 70.0, 7)) + 0.55 * smoothstep(0.25, 0.7, wet)
			if KRand.unit(KRand.mix32(h + 2)) > dens:
				continue
			if _ex_at(x, z) or wet > 0.82 or float(ground.crust_at(x, z)) > 0.7:
				continue
			var g := height_at(x, z)
			var slope := Vector2(height_at(x + 3.0, z) - g, height_at(x, z + 3.0) - g).length() / 3.0
			var sp_key := _scrub_species(x, z, KRand.unit(KRand.mix32(h + 3)), wet, slope)
			if sp_key == "" or not sp_tab.has(sp_key):
				continue
			var sp: Dictionary = sp_tab[sp_key]
			var hh := lerpf(float((sp["h"] as Array)[0]), float((sp["h"] as Array)[1]), KRand.unit(KRand.mix32(h + 4)))
			var cr := lerpf(float((sp["cr"] as Array)[0]), float((sp["cr"] as Array)[1]), KRand.unit(KRand.mix32(h + 5)))
			var b := (Basis(Vector3.UP, KRand.unit(KRand.mix32(h + 6)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(h + 7)) - 0.5) * 0.08)).scaled(Vector3(cr, hh, cr))
			var sh := 0.86 + 0.26 * KRand.unit(KRand.mix32(h + 8))
			var tag := "lv2" if str(sp["tier"]) == "tree" else "u"
			FloraScript._push_species_inst(lists, sp_key, tag, b, Vector3(x - origin.x, g - origin.y - 0.08, z - origin.z), Color(sh, sh, sh))
			count += 1
	var bufs := {}
	for bid: String in lists.keys():
		bufs[bid] = PackedFloat32Array(lists[bid])
	return {"origin": origin, "bufs": bufs, "count": count}
