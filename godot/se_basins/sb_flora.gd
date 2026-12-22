extends Node3D
## THE SE BASINS' PLANTS AND BOULDERS BETWEEN THE STATIONS (openworld/se-basins/PLAN.md, "flora"). The stations' builders
## (se_basins/sb_sites.gd) plant their own boxes; the open ground between them takes the same kits' species, streamed round the
## eye in 512 m blocks: the Tectonic Basin kit's alien and Yuni species (tectonic_basin/tb_flora.gd, its 5-stage prototypes) in
## the three basins, the Ricochet kit's boreal and alpine species (ricochetpeaks/rp_flora_and_craters.gd) in the crater range,
## and boulders of the kits' own rock sets. The prototypes are the first station looks' (no second build).
##
## Selection is by continuous fields, never by station: the region's polygon (the scale model's, drawn), the REAL height the
## drawn ground stands for (the kits' bands are real heights: drawn = -520 + (real + 520) / sqrt 20), a patch field, and the
## slope. THE CLIFF RULE (the owner, "no trees on cliffs"): no plant where the ground's normal is steeper than the kit's own
## limits (trees n.y >= 0.72, the rest >= 0.56, as rp_flora_and_craters.gd), none in a lake, none in a station's box.
## Placement draws are hashed from (block, index, salt) (core/rand's rule), so a block is the same whenever it is built.

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const STAGES := ["seedling", "sapling", "juvenile", "mature", "veteran"]
const STAGE_W := [0.14, 0.20, 0.26, 0.28, 0.12]
const BLOCK := 512.0
const R_PLANTS := 1400.0
const N_PLANTS := 900                  # candidates a block (about one a 290 m2 before the patch, slope and band gates)
const N_ROCKS := 140
const TREE_NY := 0.72
const PLANT_NY := 0.56
const SALT_P := 0x5342464C
const SALT_R := 0x5342524B
const PER_FRAME := 1

## region -> [species, kit ("tb" / "rp"), weight, real height band [lo, hi], tree?]. The bands from the kits' own stations
## (rp: crater floors 3,250-5,100 m, its tree line under the ring rims; tb: the basins' 240-4,430 m, the wirebush high and cold)
const TABLE := {
	"ricochetpeaks": [
		["crater_spruce", "rp", 3.0, [2200.0, 4300.0], true],
		["bowl_larch", "rp", 2.0, [2800.0, 4500.0], true],
		["paper_birch", "rp", 1.2, [1800.0, 3700.0], true],
		["rim_juniper", "rp", 1.6, [2400.0, 4800.0], false],
		["alder_willow", "rp", 1.0, [1800.0, 3900.0], false],
		["bilberry", "rp", 2.0, [2200.0, 4500.0], false],
		["cloudberry", "rp", 1.2, [2600.0, 4700.0], false],
		["fireweed", "rp", 1.0, [1800.0, 4000.0], false],
		["frost_sedge", "rp", 1.6, [3000.0, 5400.0], false],
		["shatter_fern", "rp", 0.8, [2400.0, 4400.0], false],
		["suevite_moss", "rp", 1.4, [3200.0, 5600.0], false],
		["rebound_cushion", "rp", 1.0, [3800.0, 5700.0], false],
		["melt_saxifrage", "rp", 0.8, [4000.0, 5800.0], false],
	],
	"loom-chasms": [
		["cable_anchor_rosette", "tb", 2.0, [600.0, 4600.0], false],
		["cable_epiphyte_cluster", "tb", 1.2, [600.0, 4200.0], false],
		["slot_shade_drape", "tb", 1.0, [200.0, 3600.0], false],
		["woolly_siphon", "tb", 0.8, [200.0, 2800.0], false],
		["frost_wax_wirebush", "tb", 1.2, [3200.0, 5400.0], false],
		["yuni_homestead_tree", "tb", 0.25, [1200.0, 2600.0], true],
	],
	"siphon-pits": [
		["woolly_siphon", "tb", 2.4, [-400.0, 3600.0], false],
		["fumarole_broodcone", "tb", 1.0, [-400.0, 4200.0], false],
		["wax_cistern_bellows", "tb", 1.4, [400.0, 4600.0], false],
		["brine_stromatolite", "tb", 0.8, [-800.0, 1600.0], false],
		["frost_wax_wirebush", "tb", 1.4, [3000.0, 5400.0], false],
	],
	"slabfields": [
		["slab_sturzstrom_xeno", "tb", 2.4, [400.0, 4800.0], false],
		["wax_cistern_bellows", "tb", 1.2, [400.0, 4400.0], false],
		["cable_anchor_rosette", "tb", 0.8, [800.0, 4400.0], false],
		["frost_wax_wirebush", "tb", 1.2, [3000.0, 5400.0], false],
		["yuni_homestead_tree", "tb", 0.2, [1200.0, 2600.0], true],
	],
	"": [                               # the skirt round the four (the Stalker ranges, the Bowl's edge): the hardiest of both kits
		["frost_wax_wirebush", "tb", 1.4, [2600.0, 5400.0], false],
		["slab_sturzstrom_xeno", "tb", 1.0, [400.0, 4200.0], false],
		["rim_juniper", "rp", 1.0, [2000.0, 4600.0], false],
		["frost_sedge", "rp", 1.0, [2800.0, 5400.0], false],
	],
}
## region -> [rock set, share of the block's boulders kept]
const ROCKS := {"ricochetpeaks": ["suevite", 1.0], "loom-chasms": ["basalt_col", 0.8], "siphon-pits": ["basalt_vesic", 0.9],
	"slabfields": ["basalt_vesic", 1.0], "": ["basalt_col", 0.6]}

var region: RefCounted = null
var keep: Array = []                   # Rect2, scene frame: the stations' boxes
var tb_protos: Dictionary = {}         # "species:stage" -> Mesh (tb_flora.gd)
var rp_protos: Dictionary = {}         # species -> Array of 5 Mesh (rp_flora_and_craters.gd)
var rock_meshes: Dictionary = {}       # set -> Array of ArrayMesh
var blocks := {}                       # Vector2i -> Node3D
var records := {}                      # Vector2i -> {plants, trees, rocks, cliff, lake, keep, by_species, worst_tree_ny, worst_plant_ny}
var _queue: Array = []
var _eye := Vector2(INF, INF)
var stats := {"blocks": 0, "plants": 0, "trees": 0, "rocks": 0, "build_ms": 0.0}
var on := true


func setup(p_region: RefCounted, p_keep: Array, tb_look: Node3D, rp_look: Node3D) -> void:
	region = p_region
	keep = p_keep
	if tb_look != null:
		tb_protos = tb_look.get("_flora_protos")
		var pm: Dictionary = tb_look.get("_pbr_mats")
		for k: String in ["basalt_col", "basalt_vesic"]:
			if pm.get(k) is Material:
				rock_meshes[k] = _rocks(pm[k], k.hash())
	if rp_look != null:
		rp_protos = rp_look.get("_flora_protos")
		var mt: Dictionary = rp_look.get("_mats")
		if mt.get("suevite_rock") is Material:
			rock_meshes["suevite"] = _rocks(mt["suevite_rock"], 0x5355)
	for a in OS.get_cmdline_user_args():
		if a == "--no-se-flora":
			on = false


## four clasts a set. Not OrganicLoft's bevelled block: its superellipsoid is smooth, and on the open floor at 1 to 4 m it
## read as dark rounded lumps (the first GPU batch, Slabfields foot). A basalt clast is broken stone: a coarse sphere
## jittered per vertex, flattened, every face flat-shaded so the sun picks out its facets
static func _rocks(mat: Material, salt: int) -> Array:
	var out: Array = []
	for i: int in 4:
		var ex: Vector3 = [Vector3(1.0, 0.62, 0.84), Vector3(1.0, 0.44, 0.92), Vector3(0.82, 0.78, 0.74), Vector3(1.0, 0.36, 0.66)][i]
		out.append(_clast(ex, mat, salt + 17 * i))
	return out


## a faceted clast, base at y = 0, extents ex (metres), flat-shaded
static func _clast(ex: Vector3, mat: Material, salt: int) -> ArrayMesh:
	var n_az := 7
	var n_el := 5
	var g: Array = []
	for ie: int in n_el + 1:
		var phi := (float(ie) / float(n_el) - 0.5) * PI
		var row: Array = []
		for ia: int in n_az:
			var th := (float(ia) + 0.5 * float(ie % 2)) / float(n_az) * TAU
			var j := 0.0 if ie == 0 or ie == n_el else 1.0
			var r := 1.0 + j * (KRand.unit(KRand._hash3(salt, ie, ia, 0xC1)) - 0.5) * 0.42
			var p := Vector3(cos(phi) * cos(th) * r, sin(phi), cos(phi) * sin(th) * r)
			# a flat bed underneath: the lower third squashed up towards the base (it sits, it does not balance)
			p.y = maxf(p.y, -0.55 + 0.25 * p.y)
			row.append(Vector3(p.x * ex.x * 0.5, (p.y + 0.7) / 1.7 * ex.y, p.z * ex.z * 0.5))
		g.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for ie: int in n_el:
		for ia: int in n_az:
			var a: Vector3 = g[ie][ia]
			var b: Vector3 = g[ie][(ia + 1) % n_az]
			var c: Vector3 = g[ie + 1][ia]
			var d: Vector3 = g[ie + 1][(ia + 1) % n_az]
			# clockwise seen from outside (Vulkan front faces: godot/CLAUDE.md rule 3)
			for t: Array in [[a, b, c], [b, d, c]]:
				for v: Vector3 in t:
					st.set_uv(Vector2(v.x + v.y * 0.37, v.z - v.y * 0.29) * 0.5)
					st.add_vertex(v)
	st.generate_normals()
	st.set_material(mat)
	return st.commit()


func stale() -> bool:
	return not _queue.is_empty()


## the eye moved (scene frame): the blocks within reach wanted, the rest dropped
func update(eye_scene: Vector3) -> void:
	if not on or region == null:
		return
	var e := Vector2(eye_scene.x, eye_scene.z)
	if e.distance_to(_eye) > BLOCK * 0.25:
		_eye = e
		_want(e)
	var n := 0
	while not _queue.is_empty() and n < PER_FRAME:
		_build(_queue.pop_front())
		n += 1


## every wanted block built now (a shot's jump, a test)
func settle(eye_scene: Vector3) -> void:
	if not on or region == null:
		return
	_eye = Vector2(eye_scene.x, eye_scene.z)
	_want(_eye)
	while not _queue.is_empty():
		_build(_queue.pop_front())


func _want(e: Vector2) -> void:
	var want := {}
	var lst: Array = []
	for bz in range(floori((e.y - R_PLANTS) / BLOCK), floori((e.y + R_PLANTS) / BLOCK) + 1):
		for bx in range(floori((e.x - R_PLANTS) / BLOCK), floori((e.x + R_PLANTS) / BLOCK) + 1):
			var r := Rect2(bx * BLOCK, bz * BLOCK, BLOCK, BLOCK)
			var q := Vector2(clampf(e.x, r.position.x, r.end.x), clampf(e.y, r.position.y, r.end.y))
			if q.distance_to(e) <= R_PLANTS:
				var k := Vector2i(bx, bz)
				want[k] = true
				if not blocks.has(k):
					lst.append([r.get_center().distance_to(e), k])
	for k: Vector2i in blocks.keys():
		if not want.has(k):
			(blocks[k] as Node3D).queue_free()
			blocks.erase(k)
			records.erase(k)
	lst.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	_queue.clear()
	for it: Array in lst:
		_queue.append(it[1])


func _normal(x: float, z: float) -> Vector3:
	var e := 2.0
	var gx := (float(region.call("height_at", x + e, z)) - float(region.call("height_at", x - e, z))) / (2.0 * e)
	var gz := (float(region.call("height_at", x, z + e)) - float(region.call("height_at", x, z - e))) / (2.0 * e)
	return Vector3(-gx, 1.0, -gz).normalized()


func _wet(x: float, z: float, h: float) -> bool:
	var L: Dictionary = region.call("lake_at", x, z)
	return not L.is_empty() and float(L["level"]) > h - 0.12


func _kept(x: float, z: float) -> bool:
	for r_v: Variant in keep:
		if (r_v as Rect2).has_point(Vector2(x, z)):
			return true
	return false


static func _u(bx: int, bz: int, i: int, salt: int) -> float:
	return KRand.unit(KRand._hash3(bx * 7919 + bz, i, salt, 0x5E))


## the patch field: plants come in drifts (a 260 m hashed value noise, smooth), 0..1
static func _patch(x: float, z: float) -> float:
	var c := 260.0
	var fx := x / c
	var fz := z / c
	var ix := floori(fx)
	var iz := floori(fz)
	var tx := fx - ix
	var tz := fz - iz
	tx = tx * tx * (3.0 - 2.0 * tx)
	tz = tz * tz * (3.0 - 2.0 * tz)
	var a := KRand.unit(KRand._hash3(ix, iz, 0x5041, 3))
	var b := KRand.unit(KRand._hash3(ix + 1, iz, 0x5041, 3))
	var cc := KRand.unit(KRand._hash3(ix, iz + 1, 0x5041, 3))
	var d := KRand.unit(KRand._hash3(ix + 1, iz + 1, 0x5041, 3))
	return lerpf(lerpf(a, b, tx), lerpf(cc, d, tx), tz)


func _mesh_of(sp: String, kit: String, stg: int) -> Mesh:
	if kit == "rp":
		var arr: Variant = rp_protos.get(sp)
		return (arr as Array)[stg] if arr is Array and (arr as Array).size() > stg else null
	return tb_protos.get("%s:%s" % [sp, STAGES[stg]]) as Mesh


func _build(k: Vector2i) -> void:
	var t0 := Time.get_ticks_usec()
	var node := Node3D.new()
	node.name = "SeFlora_%d_%d" % [k.x, k.y]
	var org := Vector2(k.x * BLOCK, k.y * BLOCK)
	node.position = Vector3(org.x, 0.0, org.y)
	add_child(node)
	blocks[k] = node
	var R := {"plants": 0, "trees": 0, "rocks": 0, "cliff": 0, "lake": 0, "keep": 0, "by_species": {},
		"worst_tree_ny": 1.0, "worst_plant_ny": 1.0, "inst": []}
	var by_mesh := {}                   # Mesh -> Array[Transform3D] (block-local)
	for i: int in N_PLANTS:
		var x := org.x + _u(k.x, k.y, i, SALT_P) * BLOCK
		var z := org.y + _u(k.x, k.y, i, SALT_P + 1) * BLOCK
		if _patch(x, z) < 0.38 + 0.5 * _u(k.x, k.y, i, SALT_P + 2):
			continue
		if _kept(x, z):
			R["keep"] += 1
			continue
		var h := float(region.call("height_at", x, z))
		if _wet(x, z, h):
			R["lake"] += 1
			continue
		var rid: String = region.call("region_of", x, z)
		var real := float(region.call("real_of_drawn", h))
		var cand: Array = []
		var wsum := 0.0
		for row_v: Variant in (TABLE.get(rid, TABLE[""]) as Array):
			var row: Array = row_v
			var band: Array = row[3]
			if real < float(band[0]) or real > float(band[1]):
				continue
			# the band's edges thin out over its outer 15%
			var span := float(band[1]) - float(band[0])
			var edge := minf(real - float(band[0]), float(band[1]) - real) / maxf(span * 0.15, 1.0)
			var w := float(row[2]) * clampf(edge, 0.0, 1.0)
			if w > 0.0:
				cand.append([row, w])
				wsum += w
		if cand.is_empty():
			continue
		var pick := _u(k.x, k.y, i, SALT_P + 3) * wsum
		var row2: Array = (cand.back() as Array)[0]
		for c_v: Variant in cand:
			pick -= float((c_v as Array)[1])
			if pick <= 0.0:
				row2 = (c_v as Array)[0]
				break
		var sp: String = row2[0]
		var kit: String = row2[1]
		var tree: bool = row2[4]
		var n := _normal(x, z)
		if n.y < (TREE_NY if tree else PLANT_NY):
			R["cliff"] += 1
			continue
		var su := _u(k.x, k.y, i, SALT_P + 4)
		var stg := 4
		var acc := 0.0
		for s_i: int in 5:
			acc += float(STAGE_W[s_i])
			if su <= acc:
				stg = s_i
				break
		var mesh := _mesh_of(sp, kit, stg)
		if mesh == null:
			continue
		var yaw := _u(k.x, k.y, i, SALT_P + 5) * TAU
		var sc := lerpf(0.86, 1.18, _u(k.x, k.y, i, SALT_P + 6))
		var up := Vector3.UP.lerp(n, 0.16 if tree else 0.6).normalized()
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var rx := up.cross(fwd).normalized()
		var rz := rx.cross(up).normalized()
		var xf := Transform3D(Basis(rx * sc, up * sc, rz * sc), Vector3(x - org.x, h - 0.04, z - org.y))
		if not by_mesh.has(mesh):
			by_mesh[mesh] = []
		(by_mesh[mesh] as Array).append(xf)
		R["plants"] += 1
		if tree:
			R["trees"] += 1
			R["worst_tree_ny"] = minf(float(R["worst_tree_ny"]), n.y)
		else:
			R["worst_plant_ny"] = minf(float(R["worst_plant_ny"]), n.y)
		(R["by_species"] as Dictionary)[sp] = int((R["by_species"] as Dictionary).get(sp, 0)) + 1
		(R["inst"] as Array).append([x, z, h, tree])
	# the boulders: on the open ground and the talus, more on the steeper ground, half buried
	for i: int in N_ROCKS:
		var x := org.x + _u(k.x, k.y, i, SALT_R) * BLOCK
		var z := org.y + _u(k.x, k.y, i, SALT_R + 1) * BLOCK
		if _kept(x, z):
			continue
		var h := float(region.call("height_at", x, z))
		if _wet(x, z, h):
			continue
		var rid: String = region.call("region_of", x, z)
		var rs: Array = ROCKS.get(rid, ROCKS[""])
		var meshes: Array = rock_meshes.get(rs[0], [])
		if meshes.is_empty():
			continue
		var n := _normal(x, z)
		var steep := 1.0 - n.y
		if _u(k.x, k.y, i, SALT_R + 2) > float(rs[1]) * clampf(0.25 + steep * 2.2, 0.0, 1.0):
			continue
		var m: Mesh = meshes[int(_u(k.x, k.y, i, SALT_R + 3) * meshes.size()) % meshes.size()]
		var s := lerpf(0.5, 3.4, pow(_u(k.x, k.y, i, SALT_R + 4), 2.2))
		var yaw := _u(k.x, k.y, i, SALT_R + 5) * TAU
		var up := Vector3.UP.lerp(n, 0.7).normalized()
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var rx := up.cross(fwd).normalized()
		var rz := rx.cross(up).normalized()
		var sx := s * lerpf(0.8, 1.3, _u(k.x, k.y, i, SALT_R + 6))
		var xf := Transform3D(Basis(rx * sx, up * s, rz * s), Vector3(x - org.x, h - 0.3 * s * 0.62, z - org.y))
		if not by_mesh.has(m):
			by_mesh[m] = []
		(by_mesh[m] as Array).append(xf)
		R["rocks"] += 1
	for mesh: Mesh in by_mesh.keys():
		var xs: Array = by_mesh[mesh]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = xs.size()
		for ii: int in xs.size():
			mm.set_instance_transform(ii, xs[ii])
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = mm
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		node.add_child(mi)
	records[k] = R
	stats["blocks"] = blocks.size()
	stats["plants"] = 0
	stats["trees"] = 0
	stats["rocks"] = 0
	for r_v: Variant in records.values():
		stats["plants"] += int((r_v as Dictionary)["plants"])
		stats["trees"] += int((r_v as Dictionary)["trees"])
		stats["rocks"] += int((r_v as Dictionary)["rocks"])
	stats["build_ms"] = float(stats["build_ms"]) + float(Time.get_ticks_usec() - t0) / 1000.0
