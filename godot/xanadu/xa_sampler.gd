extends "res://oidong/ov_sampler.gd"
## THE XANADU SPHERE'S SWARD's sampler (01-FLORA-AIR-PLAN.md P2): the Oidong meadow's (oidong/ov_sampler.gd: the grass module's
## valley-lush mode, sedge where the wet field says so, the river's channel as water) on the drawn ground, in the scene frame
## (krator/biome_testbed_grass.gd with parent_frame, under xanadu_open's SceneAnchor), with the plants' keep-outs
## (xanadu/xa_flora.gd): a town's core and a trail's tread read as water, so no blade grows on them. Read from the grass
## module's worker: everything here is built once in _init and only read after.

const XaFlora := preload("res://xanadu/xa_flora.gd")
const XaWest := preload("res://xanadu/xa_west.gd")
const BIN := 512.0                 # metres: the towns' cores binned, so a sample tests only the cores near it
const PAVE_BIN := 2.0              # metres: fine paved-surface & building-footprint keep-out inside built settlements
const PAVE_CHUNK := 512.0          # metres: lazy paving rasterization bucket (stamps 2 m bins only for visited 512 m squares)

var flora: Node = null
var lie: RefCounted = null          # the biomes' rules for what grows (krator/biome_lie.gd), where the ground is drawn by them (--soils)
var core_bins := {}                 # Vector2i -> Array of [x, z, r] (unbuilt towns only for grass)
var bush_core_bins := {}            # Vector2i -> Array of [x, z, r] (all town cores for wild maquis bushes)
var trail_bins := {}                # Vector2i -> true (inter-town overland trail treads)
var _ways: RefCounted = null        # and where they run to the metre, when they are worn into the ground (krator/land_ways.gd)
var pave_bins := {}                 # Vector2i -> true (exact building lots & road carriageways inside built towns)
var built_centres: Array = []       # Array of Vector2 scene positions of built towns
var _pave_keep_bins := {}           # Vector2i (KEEP_BIN 64 m) -> true (coarse envelope of all registered lots & ways)
var _pave_chunks := {}              # Vector2i (PAVE_CHUNK 512 m) -> Array of pending lot/way primitives
var _pave_mutex := Mutex.new()


func _init(p_ground: RefCounted, p_flora: Node = null, p_overland_trails: Dictionary = {}) -> void:
	super._init(p_ground)
	biome_id = "xanadu"
	grass_density = 0.85
	grass_tint = Vector3(0.34, 0.56, 0.18)
	flora = p_flora
	if p_ground.get("idx") is Dictionary and (p_ground.get("idx") as Dictionary).has("west_expansion") and XaWest.load_mask(p_ground.get("idx")) and XaWest.surf != null:
		_west_off = p_ground.get("off")
		_west_box = Rect2(XaWest.box().position - _west_off, XaWest.box().size)
		_lava_box = XaWest.lava_box()
		_lava_box.position -= _west_off
	_bin_streams()
	_bin_sites()
	if flora == null:
		_bin_keeps()
		return
	trail_bins = p_overland_trails if not p_overland_trails.is_empty() else (flora.get("trail_bins") as Dictionary)
	_ways = p_ground.get("land_ways") if not p_overland_trails.is_empty() else null
	rebuild_town_cores()


func rebuild_town_cores() -> void:
	core_bins.clear()
	bush_core_bins.clear()
	if flora == null:
		return
	for t_v: Variant in (flora.get("towns_r") as Array):
		var t: Array = t_v
		var tx := float(t[0])
		var tz := float(t[1])
		var r := float(t[2])
		var is_built := false
		for bc_v: Variant in built_centres:
			if (bc_v as Vector2).distance_to(Vector2(tx, tz)) < maxf(320.0, r * 0.85):
				is_built = true
				break
		var a := Vector2i(floori((tx - r) / BIN), floori((tz - r) / BIN))
		var b := Vector2i(floori((tx + r) / BIN), floori((tz + r) / BIN))
		for j in range(a.y, b.y + 1):
			for i in range(a.x, b.x + 1):
				(bush_core_bins.get_or_add(Vector2i(i, j), []) as Array).append([tx, tz, r])
				if not is_built:
					(core_bins.get_or_add(Vector2i(i, j), []) as Array).append([tx, tz, r])
		if is_built:
			# Keep exact pin monument / central plaza flagstone (r = 8 m) bare while green areas grow grass
			_stamp_disk_pave(Vector2(tx, tz), 8.0)
	_bin_keeps()


func _stamp_pave(p: Vector2) -> void:
	pave_bins[Vector2i(floori(p.x / PAVE_BIN), floori(p.y / PAVE_BIN))] = true
	var k64 := Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))
	_pave_keep_bins[k64] = true
	_keep_bins[k64] = true


func _stamp_disk_pave(c: Vector2, rad: float) -> void:
	var dx := -rad
	while dx <= rad + 0.01:
		var dz := -rad
		while dz <= rad + 0.01:
			if dx * dx + dz * dz <= rad * rad:
				_stamp_pave(c + Vector2(dx, dz))
			dz += PAVE_BIN * 0.5
		dx += PAVE_BIN * 0.5


func _mark_pave_box_coarse(x0: float, z0: float, x1: float, z1: float, prim: Array) -> void:
	for kj in range(floori(z0 / KEEP_BIN), floori(z1 / KEEP_BIN) + 1):
		for ki in range(floori(x0 / KEEP_BIN), floori(x1 / KEEP_BIN) + 1):
			var k64 := Vector2i(ki, kj)
			_pave_keep_bins[k64] = true
			_keep_bins[k64] = true
	for cj in range(floori(z0 / PAVE_CHUNK), floori(z1 / PAVE_CHUNK) + 1):
		for ci in range(floori(x0 / PAVE_CHUNK), floori(x1 / PAVE_CHUNK) + 1):
			(_pave_chunks.get_or_add(Vector2i(ci, cj), []) as Array).append(prim)


func register_settlement_paving(xf: Transform3D, lots: Array, ways: Array, pin_sc: Vector2 = Vector2.INF) -> void:
	var c_sc := pin_sc if pin_sc != Vector2.INF else Vector2(xf.origin.x, xf.origin.z)
	built_centres.append(c_sc)
	_stamp_disk_pave(c_sc, 8.0)
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if bool(L.get("walk_through", false)):
			continue
		var gkey := str(L.get("key", ""))
		if bool(L.get("garden", false)) and gkey in ["xa_garden_beds", "xa_planters"]:
			continue
		var lx := float(L.get("x", 0.0))
		var lz := float(L.get("z", 0.0))
		var ry := float(L.get("ry", 0.0))
		var ca := cos(ry)
		var sa := sin(ry)
		var hw := (float(L.get("w", 8.0)) + 0.8) * 0.5
		var hd := (float(L.get("d", 8.0)) + 0.8) * 0.5
		var c3 := xf * Vector3(lx, 0.0, lz)
		var ux := xf.basis * Vector3(ca * hw, 0.0, -sa * hw)
		var vz := xf.basis * Vector3(sa * hd, 0.0, ca * hd)
		var ex := absf(ux.x) + absf(vz.x) + PAVE_BIN
		var ez := absf(ux.z) + absf(vz.z) + PAVE_BIN
		_mark_pave_box_coarse(c3.x - ex, c3.z - ez, c3.x + ex, c3.z + ez, [0, c3.x, c3.z, ux.x, ux.z, vz.x, vz.z, hw, hd])
	for w_v: Variant in ways:
		var w_d: Dictionary = w_v
		var half := float(w_d.get("w", 4.5)) * 0.5 + 0.45
		var pts: Array = w_d.get("pts", [])
		for k in range(1, pts.size()):
			var a0: Array = pts[k - 1]
			var b0: Array = pts[k]
			var pa3 := xf * Vector3(float(a0[0]), 0.0, float(a0[1]))
			var pb3 := xf * Vector3(float(b0[0]), 0.0, float(b0[1]))
			var sa2 := Vector2(pa3.x, pa3.z)
			var sb2 := Vector2(pb3.x, pb3.z)
			var seg_len := sa2.distance_to(sb2)
			if seg_len < 0.05:
				continue
			var pad := half + PAVE_BIN
			for kj in range(floori((minf(sa2.y, sb2.y) - pad) / KEEP_BIN), floori((maxf(sa2.y, sb2.y) + pad) / KEEP_BIN) + 1):
				for ki in range(floori((minf(sa2.x, sb2.x) - pad) / KEEP_BIN), floori((maxf(sa2.x, sb2.x) + pad) / KEEP_BIN) + 1):
					var box_c := Vector2((float(ki) + 0.5) * KEEP_BIN, (float(kj) + 0.5) * KEEP_BIN)
					var near_p := Geometry2D.get_closest_point_to_segment(box_c, sa2, sb2)
					if maxf(absf(near_p.x - box_c.x), absf(near_p.y - box_c.y)) <= KEEP_BIN * 0.5 + pad:
						var k64 := Vector2i(ki, kj)
						_pave_keep_bins[k64] = true
						_keep_bins[k64] = true
			var prim := [1, sa2.x, sa2.y, sb2.x, sb2.y, half]
			for cj in range(floori((minf(sa2.y, sb2.y) - pad) / PAVE_CHUNK), floori((maxf(sa2.y, sb2.y) + pad) / PAVE_CHUNK) + 1):
				for ci in range(floori((minf(sa2.x, sb2.x) - pad) / PAVE_CHUNK), floori((maxf(sa2.x, sb2.x) + pad) / PAVE_CHUNK) + 1):
					var cbox_c := Vector2((float(ci) + 0.5) * PAVE_CHUNK, (float(cj) + 0.5) * PAVE_CHUNK)
					var cnear_p := Geometry2D.get_closest_point_to_segment(cbox_c, sa2, sb2)
					if maxf(absf(cnear_p.x - cbox_c.x), absf(cnear_p.y - cbox_c.y)) <= PAVE_CHUNK * 0.5 + pad:
						(_pave_chunks.get_or_add(Vector2i(ci, cj), []) as Array).append(prim)


func _rasterize_pave_chunk_locked(ck: Vector2i) -> void:
	if not _pave_chunks.has(ck):
		return
	var prims: Array = _pave_chunks[ck]
	_pave_chunks.erase(ck)
	var x_lo := float(ck.x) * PAVE_CHUNK - PAVE_BIN
	var x_hi := float(ck.x + 1) * PAVE_CHUNK + PAVE_BIN
	var z_lo := float(ck.y) * PAVE_CHUNK - PAVE_BIN
	var z_hi := float(ck.y + 1) * PAVE_CHUNK + PAVE_BIN
	var step := PAVE_BIN * 0.5
	for pr_v: Variant in prims:
		var pr: Array = pr_v
		if int(pr[0]) == 0:
			var cx := float(pr[1])
			var cz := float(pr[2])
			var uxx := float(pr[3])
			var uxz := float(pr[4])
			var vzx := float(pr[5])
			var vzz := float(pr[6])
			var hw := maxf(float(pr[7]), 0.01)
			var hd := maxf(float(pr[8]), 0.01)
			var nu := maxi(1, int(ceil(2.0 * hw / step)))
			var nv := maxi(1, int(ceil(2.0 * hd / step)))
			for iu in range(nu + 1):
				var fu := -1.0 + 2.0 * float(iu) / float(nu)
				for iv in range(nv + 1):
					var fv := -1.0 + 2.0 * float(iv) / float(nv)
					var px := cx + fu * uxx + fv * vzx
					var pz := cz + fu * uxz + fv * vzz
					if px >= x_lo and px <= x_hi and pz >= z_lo and pz <= z_hi:
						pave_bins[Vector2i(floori(px / PAVE_BIN), floori(pz / PAVE_BIN))] = true
		else:
			var sa := Vector2(float(pr[1]), float(pr[2]))
			var sb := Vector2(float(pr[3]), float(pr[4]))
			var half := float(pr[5])
			var seg_len := sa.distance_to(sb)
			var dir := (sb - sa) / seg_len
			var nrm := Vector2(-dir.y, dir.x)
			var m := maxi(1, int(ceil(seg_len / step)))
			for q in range(m + 1):
				var c := sa.lerp(sb, float(q) / float(m))
				if c.x < x_lo - half or c.x > x_hi + half or c.y < z_lo - half or c.y > z_hi + half:
					continue
				var s := -half
				while s <= half + 0.01:
					var tp := c + nrm * s
					if tp.x >= x_lo and tp.x <= x_hi and tp.y >= z_lo and tp.y <= z_hi:
						pave_bins[Vector2i(floori(tp.x / PAVE_BIN), floori(tp.y / PAVE_BIN))] = true
					s += step


## THE HEIGHT LATTICE: the sward's ring build asked the full height field (the drawn bake, its carves, the dam, the basins:
## 10-36 us a call) about ten times a blade sample, ~80k samples a rebuild: 5-7 s, so the grass trailed anyone moving by
## hundreds of metres (the owner, 2026-12-08: "large chunks of xanadu biome lack grass as it spawns in very slowly"). The
## heights are read once on a 1 m lattice in 32 m tiles and interpolated across each cell's two triangles (as the drawn
## ground is); a move fills only the tiles it reaches. Both the worker and the main thread read it, under a mutex
const H_TILE := 32
const H_CELL := 1.0
const H_TILES_MAX := 900             # tiles kept (~4 MB); the oldest go first
var _ht := {}                        # Vector2i -> PackedFloat32Array (H_TILE + 1)^2
var _ht_order: Array = []
var _ht_mutex := Mutex.new()
var ht_fills := 0
var exact_heights := false           # a test's negative: every call to the height field itself


func terrain_h(x: float, z: float) -> float:
	if exact_heights or monastery != null:
		return super.terrain_h(x, z)
	var fx := x / H_CELL
	var fz := z / H_CELL
	var ix := floori(fx)
	var iz := floori(fz)
	var key := Vector2i(floori(float(ix) / H_TILE), floori(float(iz) / H_TILE))
	_ht_mutex.lock()
	var t: Variant = _ht.get(key)
	_ht_mutex.unlock()
	if t == null:
		t = _tile_of(key)
	var T: PackedFloat32Array = t
	var li := ix - key.x * H_TILE
	var lj := iz - key.y * H_TILE
	var n := H_TILE + 1
	var a := lj * n + li
	var tx := fx - float(ix)
	var tz := fz - float(iz)
	var h00 := T[a]
	var h11 := T[a + n + 1]
	if tx >= tz:
		return h00 + tx * (T[a + 1] - h00) + tz * (h11 - T[a + 1])
	return h00 + tz * (T[a + n] - h00) + tx * (h11 - T[a + n])


## terrain_h where the lattice holds the point's tile, else the height field once (no tile filled): the sward's eye test on
## the main thread
func terrain_h_quick(x: float, z: float) -> float:
	if exact_heights or monastery != null:
		return super.terrain_h(x, z)
	var key := Vector2i(floori(floorf(x / H_CELL) / H_TILE), floori(floorf(z / H_CELL) / H_TILE))
	_ht_mutex.lock()
	var has := _ht.has(key)
	_ht_mutex.unlock()
	if has:
		return terrain_h(x, z)
	return float(ground.call(&"height_at", x, z))


## the height field itself at one point: for the few blades that stand where the land bends sharper than a lattice can say
func height_exact(x: float, z: float) -> float:
	return float(ground.call(&"height_at", x, z))


## a lattice tile, filled if it is not kept: one thread fills a tile, another that asks for it meanwhile waits for it (the
## sward's workers build neighbouring cells at once, and each filled the same tile: 1,089 height field calls a fill)
var _filling := {}                   # Vector2i -> true: tiles a thread is filling (under _ht_mutex)


func _tile_of(key: Vector2i) -> PackedFloat32Array:
	while true:
		_ht_mutex.lock()
		var t: Variant = _ht.get(key)
		var mine := t == null and not _filling.has(key)
		if mine:
			_filling[key] = true
		_ht_mutex.unlock()
		if t != null:
			return t
		if mine:
			return _fill_tile(key)
		OS.delay_usec(250)
	return PackedFloat32Array()


## THE SWARD'S CELLS READ IN BULK (krator/biome_testbed_grass.gd _build_cell_fast, 2026-12-14). A script function called
## from a worker slows every script call on the main thread three to seven times over in this Godot (and the workers'
## calls do not add up: five threads call little faster than one), so a cell asks the sampler once for each field over its
## whole square instead of ten times a blade: the lattice's heights (height_patch), the wet and the ground's colour on a
## coarse grid (grass_fields), and whether any water or keep-out can reach the square at all (grass_cell). Empty where the
## exact heights are asked for (a test's negative, the monastery's ground): the cell is then built a blade at a time
##
## the lattice's heights at nodes (i0 + i, j0 + j), i, j < n, row by row
func height_patch(i0: int, j0: int, n: int) -> PackedFloat32Array:
	if exact_heights or monastery != null:
		return PackedFloat32Array()
	return _patch_of(self, H_TILE, i0, j0, n)


func _patch_of(src: Object, TN: int, i0: int, j0: int, n: int) -> PackedFloat32Array:
	var P := PackedFloat32Array()
	P.resize(n * n)
	var tn := TN + 1
	var key := Vector2i(0x7FFFFFFF, 0)
	var T := PackedFloat32Array()
	for j in n:
		var gj := j0 + j
		var kj := floori(float(gj) / TN)
		var lj := (gj - kj * TN) * tn
		for i in n:
			var gi := i0 + i
			var ki := floori(float(gi) / TN)
			if ki != key.x or kj != key.y:
				key = Vector2i(ki, kj)
				T = src.call(&"_tile_of", key)
			P[j * n + i] = T[lj + gi - ki * TN]
	return P


## the wet (as shore_moisture) and the ground's colour (as ground_color_linear) at nodes (x0 + i g, z0 + j g), i, j < m:
## [wet, r, g, b] a node, row by row
func grass_fields(x0: float, z0: float, m: int, g: float) -> PackedFloat32Array:
	var F := PackedFloat32Array()
	F.resize(m * m * 4)
	for j in m:
		for i in m:
			var x := x0 + float(i) * g
			var z := z0 + float(j) * g
			var wet := wet_smooth(x, z)
			var c: Vector3 = _clim(x, z)
			var green := Color(0.13, 0.23, 0.06)
			if c.x >= 0.0:
				green = green.lerp(Color(0.26, 0.26, 0.14), (1.0 - smoothstep(-1.0, 6.0, c.y)) * 0.7)
				# the steppe's straw (grass_cell_dens): dry grass cures to straw where the rain is short
				if c.x > 5.0:
					green = green.lerp(Color(0.33, 0.27, 0.12), (1.0 - smoothstep(STEPPE_GRASS_MM.y, STEPPE_GRASS_MM.x, c.x)) * 0.75)
			green = green.lerp(Color(0.07, 0.16, 0.04), smoothstep(0.3, 0.8, wet))
			var k := (j * m + i) * 4
			F[k] = wet
			F[k + 1] = green.r
			F[k + 2] = green.g
			F[k + 3] = green.b
	return F


## THE STEPPE'S SWARD (2026-12-21, the SE expansion's RTX shots: closed turf at 80-400 mm): the sward's base density for a
## cell by its rain (the lowest of its centre and corners), full over STEPPE_GRASS_MM.x and STEPPE_GRASS_DENS of it under .y;
## under 0.42 krator/biome_testbed_grass.gd draws the cell as tussocks round the moisture. No climate (a cell past the bake):
## the density as it was
const STEPPE_GRASS_MM := Vector2(560.0, 280.0)
const STEPPE_GRASS_DENS := 0.22


func grass_cell_dens(x0: float, z0: float, x1: float, z1: float, dens: float) -> float:
	var r := INF
	for q: Vector2 in [Vector2(0.5 * (x0 + x1), 0.5 * (z0 + z1)), Vector2(x0, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1)]:
		var c: Vector3 = _clim(q.x, q.y)
		if c.x > 5.0:
			r = minf(r, c.x)
	if r == INF:
		return dens
	return dens * lerpf(STEPPE_GRASS_DENS, 1.0, smoothstep(STEPPE_GRASS_MM.y, STEPPE_GRASS_MM.x, r))


## true where nothing water_h reads can reach the square [x0, x1] x [z0, z1]: no site's box, no lake's box, no paving,
## trail, town core or stream (KEEP_BIN bins) and not the dam's box. A square that is not clear asks water_h a blade
const KEEP_BIN := 64.0
var _west_box := Rect2()             # the west expansion's box, scene frame (empty without it), and its lava's
var _lava_box := Rect2()
var _west_off := Vector2.ZERO        # scene to sphere
var _keep_bins := {}                 # Vector2i -> true: the KEEP_BIN bins a keep-out or a stream reaches


func grass_cell(x0: float, z0: float, x1: float, z1: float) -> bool:
	if exact_heights or monastery != null:
		return false
	for j in range(floori(z0 / SITE_BIN), floori(z1 / SITE_BIN) + 1):
		for i in range(floori(x0 / SITE_BIN), floori(x1 / SITE_BIN) + 1):
			if _site_bins.has(Vector2i(i, j)):
				return false
	for j in range(floori(z0 / KEEP_BIN), floori(z1 / KEEP_BIN) + 1):
		for i in range(floori(x0 / KEEP_BIN), floori(x1 / KEEP_BIN) + 1):
			if _keep_bins.has(Vector2i(i, j)):
				return false
	var r := Rect2(x0, z0, x1 - x0, z1 - z0)
	if _west_box.intersects(r):
		# the west's ice and lava: any corner or the middle near either, and the square asks kept_out a blade
		for q: Vector2 in [Vector2(x0, z0), Vector2(x1, z0), Vector2(x0, z1), Vector2(x1, z1), Vector2((x0 + x1) * 0.5, (z0 + z1) * 0.5)]:
			if XaWest.surface_at(q.x + _west_off.x, q.y + _west_off.y).g > 0.1:
				return false
		if _lava_box.intersects(r):
			return false
	var dm: Variant = ground.get("dam")
	if dm is Dictionary and not (dm as Dictionary).is_empty() and ((dm as Dictionary)["box"] as Rect2).intersects(r, true):
		return false
	if ground.has_method("house_near") and bool(ground.call("house_near", r)):
		return false
	var lh: Variant = ground.get("_lake_hash")
	var lakes: Variant = ground.get("region_lakes")
	if lh is Dictionary and lakes is Array:
		for hz in range(floori(z0 / 2000.0), floori(z1 / 2000.0) + 1):
			for hx in range(floori(x0 / 2000.0), floori(x1 / 2000.0) + 1):
				var lst: Variant = (lh as Dictionary).get(hx * 100003 + hz)
				if lst == null:
					continue
				for li_v: Variant in (lst as Array):
					var b: Array = ((lakes as Array)[int(li_v)] as Dictionary)["box"]
					if x1 >= float(b[0]) and x0 <= float(b[2]) and z1 >= float(b[1]) and z0 <= float(b[3]):
						return false
	elif ground.has_method("lake_at"):
		return false
	return true


## the keep-out bins from the trails, the town cores and the streams (the paving marks its own as it is stamped)
func _bin_keeps() -> void:
	var kb := _pave_keep_bins.duplicate()
	for k: Vector2i in pave_bins.keys():
		kb[Vector2i(floori(float(k.x) * PAVE_BIN / KEEP_BIN), floori(float(k.y) * PAVE_BIN / KEEP_BIN))] = true
	for k: Vector2i in trail_bins.keys():
		kb[Vector2i(floori(float(k.x) * XaFlora.TRAIL_BIN / KEEP_BIN), floori(float(k.y) * XaFlora.TRAIL_BIN / KEEP_BIN))] = true
	for k: Vector2i in stream_bins.keys():
		kb[Vector2i(floori(float(k.x) * STREAM_BIN / KEEP_BIN), floori(float(k.y) * STREAM_BIN / KEEP_BIN))] = true
	var seen := {}
	for lst: Array in core_bins.values():
		for c_v: Variant in lst:
			var c: Array = c_v
			if seen.has(str(c)):
				continue
			seen[str(c)] = true
			var cx := float(c[0])
			var cz := float(c[1])
			var cr := float(c[2])
			for j in range(floori((cz - cr) / KEEP_BIN), floori((cz + cr) / KEEP_BIN) + 1):
				for i in range(floori((cx - cr) / KEEP_BIN), floori((cx + cr) / KEEP_BIN) + 1):
					kb[Vector2i(i, j)] = true
	if ground != null and ground.get("site_keeps") is Array:
		for sk: Vector3 in (ground.get("site_keeps") as Array):
			for j in range(floori((sk.y - sk.z) / KEEP_BIN), floori((sk.y + sk.z) / KEEP_BIN) + 1):
				for i in range(floori((sk.x - sk.z) / KEEP_BIN), floori((sk.x + sk.z) / KEEP_BIN) + 1):
					kb[Vector2i(i, j)] = true
	_keep_bins = kb


func _fill_tile(key: Vector2i) -> PackedFloat32Array:
	var n := H_TILE + 1
	var T := PackedFloat32Array()
	T.resize(n * n)
	var x0 := float(key.x * H_TILE) * H_CELL
	var z0 := float(key.y * H_TILE) * H_CELL
	_fill_heights(T, n, x0, z0, H_CELL)
	_ht_mutex.lock()
	if not _ht.has(key):
		_ht[key] = T
		_ht_order.append(key)
		ht_fills += 1
		if _ht_order.size() > H_TILES_MAX:
			_ht.erase(_ht_order.pop_front())
	_filling.erase(key)
	_ht_mutex.unlock()
	return T


## the drawn world's slopes are about 3x the real ones (xanadu_open ground_look): the sward climbs what reads as a hill
var grass_slope_max := 0.42


func _is_paved(x: float, z: float) -> bool:
	if not _pave_keep_bins.has(Vector2i(floori(x / KEEP_BIN), floori(z / KEEP_BIN))):
		return false
	var ck := Vector2i(floori(x / PAVE_CHUNK), floori(z / PAVE_CHUNK))
	_pave_mutex.lock()
	if _pave_chunks.has(ck):
		_rasterize_pave_chunk_locked(ck)
	var hit := pave_bins.has(Vector2i(floori(x / PAVE_BIN), floori(z / PAVE_BIN)))
	_pave_mutex.unlock()
	return hit


## in an unbuilt town's core, on a built town's paved road / lot footprint, or on an overland trail's tread
func kept_out(x: float, z: float) -> bool:
	if bool(ground.call("dam_keep", x, z)):
		return true
	if _west_box.has_point(Vector2(x, z)) and XaWest.barren(x + _west_off.x, z + _west_off.y):
		return true
	if _is_paved(x, z):
		return true
	if trail_bins.has(Vector2i(floori(x / XaFlora.TRAIL_BIN), floori(z / XaFlora.TRAIL_BIN))) and (_ways == null or absf(float(_ways.call("near", x, z, 2.0))) < 1.4):
		return true
	for c_v: Variant in (core_bins.get(Vector2i(floori(x / BIN), floori(z / BIN)), []) as Array):
		var c: Array = c_v
		var dx := x - float(c[0])
		var dz := z - float(c[1])
		if dx * dx + dz * dz < float(c[2]) * float(c[2]):
			return true
	return false


## wild maquis bush keep-out: keeps wild scrub bushes out of all town cores as well as trails & paved areas
func kept_out_bush(x: float, z: float) -> bool:
	if kept_out(x, z):
		return true
	for c_v: Variant in (bush_core_bins.get(Vector2i(floori(x / BIN), floori(z / BIN)), []) as Array):
		var c: Array = c_v
		var dx := x - float(c[0])
		var dz := z - float(c[1])
		if dx * dx + dz * dz < float(c[2]) * float(c[2]):
			return true
	return false


## THE CHANNELS ARE THE DRAWN STREAMS (2026-12-08). Oidong's sampler reads the bake's wet field at 1 as a river's channel,
## but the drawn ground's wet field is a 32 m grid read by its nearest cell, and much of it marks a river this scene draws no
## water for: the sward left a bare rectangle of plain ground for each such cell (the meadow stop's "big empty rectangle",
## the owner). Here only a lake or a drawn stream (the region's streams_lines, the water eh_region_ground draws round the eye)
## clears the blades; a wet cell grows the wet sward instead, its wetness blended between cells so it has no square edge
const STREAM_BIN := 64.0
var stream_bins := {}               # Vector2i -> Array of [ax, az, bx, bz, half width]


## (again once the rivers are meandered and widened: xanadu_open.gd calls it after carve_rivers)
func _bin_streams() -> void:
	var bins := {}                      # (built aside, then swapped in: grass workers may be reading the last)
	for S_v: Variant in (ground.get("region_streams") as Array):
		var S: Dictionary = S_v
		var pts: Array = S["pts"]
		var hw := 0.5 * float(S.get("w", 2.0)) + 0.8
		var wq: Variant = S.get("wq")
		var has_wq := wq is PackedFloat32Array and (wq as PackedFloat32Array).size() == pts.size()
		for k in range(pts.size() - 1):
			if has_wq:
				hw = 0.5 * maxf((wq as PackedFloat32Array)[k], (wq as PackedFloat32Array)[k + 1]) + 0.8
			var ax := float(pts[k][0])
			var az := float(pts[k][1])
			var bx := float(pts[k + 1][0])
			var bz := float(pts[k + 1][1])
			var i0 := floori((minf(ax, bx) - hw) / STREAM_BIN)
			var i1 := floori((maxf(ax, bx) + hw) / STREAM_BIN)
			var j0 := floori((minf(az, bz) - hw) / STREAM_BIN)
			var j1 := floori((maxf(az, bz) + hw) / STREAM_BIN)
			for j in range(j0, j1 + 1):
				for i in range(i0, i1 + 1):
					(bins.get_or_add(Vector2i(i, j), []) as Array).append([ax, az, bx, bz, hw])
	stream_bins = bins


func in_stream(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	for s_v: Variant in (stream_bins.get(Vector2i(floori(x / STREAM_BIN), floori(z / STREAM_BIN)), []) as Array):
		var s: Array = s_v
		var q := Geometry2D.get_closest_point_to_segment(p, Vector2(s[0], s[1]), Vector2(s[2], s[3]))
		if p.distance_squared_to(q) < float(s[4]) * float(s[4]):
			return true
	return false


## the wet field between its cells' centres (wet_at reads the nearest), so a wet band has no square edge
func wet_smooth(x: float, z: float) -> float:
	var c := float(ground.get("tc_cell"))
	if c <= 0.0:
		return float(ground.call("wet_at", x, z))
	# the cells' centres are where (x + off) / c is whole (eh_region_ground.wet_at rounds there)
	var off: Vector2 = ground.get("off")
	var fx := (x + off.x) / c
	var fz := (z + off.y) / c
	var x0 := floorf(fx)
	var z0 := floorf(fz)
	var tx := fx - x0
	var tz := fz - z0
	var ax := x0 * c - off.x
	var az := z0 * c - off.y
	var gi := int(x0)
	var gj := int(z0)
	var w00 := _wet_node(gi, gj, ax, az)
	var w10 := _wet_node(gi + 1, gj, ax + c, az)
	var w01 := _wet_node(gi, gj + 1, ax, az + c)
	var w11 := _wet_node(gi + 1, gj + 1, ax + c, az + c)
	return lerpf(lerpf(w00, w10, tx), lerpf(w01, w11, tx), tz)


func water_h(x: float, z: float) -> float:
	var L: Dictionary = ground.call("lake_at", x, z)
	if not L.is_empty():
		return float(L["level"])
	if kept_out(x, z):
		return terrain_h(x, z) + 1.0
	if in_stream(x, z):
		return terrain_h(x, z) + 1.3
	return -1e9


func shore_moisture(x: float, z: float) -> float:
	return wet_smooth(x, z)


## the meadow's green, painterly: a fresh spring green, olive in the swales, straw-pale up in the cold
func ground_color_linear(x: float, z: float) -> Color:
	var c: Vector3 = _clim(x, z)
	var wet := wet_smooth(x, z)
	var green := Color(0.13, 0.23, 0.06)
	if c.x >= 0.0:
		green = green.lerp(Color(0.26, 0.26, 0.14), (1.0 - smoothstep(-1.0, 6.0, c.y)) * 0.7)
	return green.lerp(Color(0.07, 0.16, 0.04), smoothstep(0.3, 0.8, wet))


## a lattice tile's heights: the region's height field at each node. A tile no site's box reaches (loaded or not) reads the
## region's ground with its site loop skipped (the same heights: a site only moves the ground inside its box) and its bake
## tiles through one local cache, so a fill takes no lock a node
func _fill_heights(T: PackedFloat32Array, n: int, x0: float, z0: float, cell: float) -> void:
	var x1 := x0 + float(n - 1) * cell
	var z1 := z0 + float(n - 1) * cell
	var free := _site_free(x0, z0) and _site_free(x1, z1) and _site_free(x1, z0) and _site_free(x0, z1)
	if not free or not ground.has_method("level_h"):
		for j in n:
			for i in n:
				T[j * n + i] = float(ground.call("height_at", x0 + float(i) * cell, z0 + float(j) * cell))
		return
	var lt := {}
	for j in n:
		for i in n:
			T[j * n + i] = float(ground.call("level_h", x0 + float(i) * cell, z0 + float(j) * cell, 0, lt, false))


## THE SITES' REACH: a region's site (a station's own bake, Opal Valley's, Godshearth's) changes the ground's height, wet and
## climate only inside its box (krator/eh_region_ground.gd _site_mix, _site_at: |dx|, |dz| under its half). Every site's box,
## loaded or not, marks the SITE_BIN bins it meets; a point in no marked bin is site-free and may read the region with its
## site loop skipped (the loop over every site on every call was a fifth of a blade sample's time)
const SITE_BIN := 1024.0
var _site_bins := {}                 # Vector2i -> true


func _bin_sites() -> void:
	_site_bins.clear()
	if ground == null or ground.get("sites") == null:
		return
	for s_v: Variant in (ground.get("sites") as Array):
		var s: Dictionary = s_v
		var half := float(s["half"]) + 2.0
		var sx := float(s["x"])
		var sz := float(s["z"])
		for j in range(floori((sz - half) / SITE_BIN), floori((sz + half) / SITE_BIN) + 1):
			for i in range(floori((sx - half) / SITE_BIN), floori((sx + half) / SITE_BIN) + 1):
				_site_bins[Vector2i(i, j)] = true


func _site_free(x: float, z: float) -> bool:
	return not _site_bins.has(Vector2i(floori(x / SITE_BIN), floori(z / SITE_BIN)))


## THE COARSER LATTICES (krator/biome_testbed_grass.gd's mid and far rings, 2026-12-14): a ring whose blades stand 1.3-2.7 m
## apart and 30-196 m off asked the 1 m lattice for its heights, so each of its samples filled most of a 1 m tile (1,089 height
## field calls) for one blade: 0.2-1.1 ms a sample, the most of a move's cost. A view samples on its own lattice (2 m for the
## mid ring, 4 m for the far), everything else read from this sampler. The ground there is drawn at its coarser levels too
var _lods := {}                      # cell (m) -> LodView


func lod_sampler(cell: float) -> RefCounted:
	if cell <= H_CELL:
		return self
	var v: Variant = _lods.get(cell)
	if v == null:
		v = LodView.new(self, cell)
		_lods[cell] = v
	return v


class LodView extends RefCounted:
	var base: RefCounted
	var cell := 2.0
	var _ht := {}
	var _ht_order: Array = []
	var _ht_mutex := Mutex.new()
	var ht_fills := 0

	func _init(p_base: RefCounted, p_cell: float) -> void:
		base = p_base
		cell = p_cell

	## the base sampler's properties (grass_density, biome_id, grass_slope_max ...) read through
	func _get(p: StringName) -> Variant:
		return base.get(p)

	func terrain_h(x: float, z: float) -> float:
		if bool(base.get("exact_heights")) or base.get("monastery") != null:
			return float(base.call("terrain_h", x, z))
		var T_N := H_TILE
		var fx := x / cell
		var fz := z / cell
		var ix := floori(fx)
		var iz := floori(fz)
		var key := Vector2i(floori(float(ix) / T_N), floori(float(iz) / T_N))
		_ht_mutex.lock()
		var t: Variant = _ht.get(key)
		_ht_mutex.unlock()
		if t == null:
			t = _tile_of(key)
		var T: PackedFloat32Array = t
		var li := ix - key.x * T_N
		var lj := iz - key.y * T_N
		var n := T_N + 1
		var a := lj * n + li
		var tx := fx - float(ix)
		var tz := fz - float(iz)
		var h00 := T[a]
		var h11 := T[a + n + 1]
		if tx >= tz:
			return h00 + tx * (T[a + 1] - h00) + tz * (h11 - T[a + 1])
		return h00 + tz * (T[a + n] - h00) + tx * (h11 - T[a + n])

	var _filling := {}

	func _tile_of(key: Vector2i) -> PackedFloat32Array:
		while true:
			_ht_mutex.lock()
			var t: Variant = _ht.get(key)
			var mine := t == null and not _filling.has(key)
			if mine:
				_filling[key] = true
			_ht_mutex.unlock()
			if t != null:
				return t
			if mine:
				break
			OS.delay_usec(250)
		var n0 := H_TILE + 1
		var T0 := PackedFloat32Array()
		T0.resize(n0 * n0)
		base.call(&"_fill_heights", T0, n0, float(key.x * H_TILE) * cell, float(key.y * H_TILE) * cell, cell)
		_ht_mutex.lock()
		if not _ht.has(key):
			_ht[key] = T0
			_ht_order.append(key)
			ht_fills += 1
			if _ht_order.size() > H_TILES_MAX:
				_ht.erase(_ht_order.pop_front())
		_filling.erase(key)
		_ht_mutex.unlock()
		return T0

	func height_patch(i0: int, j0: int, n: int) -> PackedFloat32Array:
		if bool(base.get(&"exact_heights")) or base.get(&"monastery") != null:
			return PackedFloat32Array()
		return base.call(&"_patch_of", self, H_TILE, i0, j0, n)

	func terrain_normal(x: float, z: float, eps: float = 1.5) -> Vector3:
		var hl := terrain_h(x - eps, z)
		var hr := terrain_h(x + eps, z)
		var hu := terrain_h(x, z - eps)
		var hd := terrain_h(x, z + eps)
		return Vector3(hl - hr, 2.0 * eps, hu - hd).normalized()

	func slope(x: float, z: float) -> float:
		return 1.0 - terrain_normal(x, z, 1.5).y

	func water_h(x: float, z: float) -> float:
		return float(base.call("water_h", x, z))

	func shore_moisture(x: float, z: float) -> float:
		return float(base.call("shore_moisture", x, z))

	func ground_color_linear(x: float, z: float) -> Color:
		return base.call("ground_color_linear", x, z)

	func canopy_cover(x: float, z: float) -> float:
		return float(base.call("canopy_cover", x, z))

	func kept_out(x: float, z: float) -> bool:
		return bool(base.call("kept_out", x, z))


## THE WET AND CLIMATE NODES: the wet field is read at its 32 m nodes (wet_smooth blends four) and the climate at the nearest
## node, twice and once a blade, each read a site loop and a bake tile's lookup. A node no site's box reaches has one value
## for good (the bake), so it is read once and kept; a node a site's box reaches is read each time (a site loads and unloads)
const NODES_MAX := 250000
var _wet_nodes := {}                 # Vector2i -> float
var _clim_nodes := {}                # Vector2i -> Vector3
var _node_mutex := Mutex.new()


func _wet_node(gi: int, gj: int, ax: float, az: float) -> float:
	if not _site_free(ax, az):
		return float(ground.call("wet_at", ax, az))
	var k := Vector2i(gi, gj)
	_node_mutex.lock()
	var v: Variant = _wet_nodes.get(k)
	_node_mutex.unlock()
	if v != null:
		return v
	var w := float(ground.call("wet_at", ax, az, null, false))
	_node_mutex.lock()
	if _wet_nodes.size() > NODES_MAX:
		_wet_nodes.clear()
	_wet_nodes[k] = w
	_node_mutex.unlock()
	return w


## clim_at at (x, z): the region's nearest climate node (eh_region_ground _clim_bytes rounds to it) where no site reaches
func _clim(x: float, z: float) -> Vector3:
	var c := float(ground.get("tc_cell"))
	if c <= 0.0 or not _site_free(x, z):
		return ground.call("clim_at", x, z)
	var off: Vector2 = ground.get("off")
	var k := Vector2i(int(round((x + off.x) / c)), int(round((z + off.y) / c)))
	_node_mutex.lock()
	var v: Variant = _clim_nodes.get(k)
	_node_mutex.unlock()
	if v != null:
		return v
	var cl: Vector3 = ground.call("clim_at", x, z)
	_node_mutex.lock()
	if _clim_nodes.size() > NODES_MAX:
		_clim_nodes.clear()
	_clim_nodes[k] = cl
	_node_mutex.unlock()
	return cl