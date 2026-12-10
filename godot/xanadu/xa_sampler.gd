extends "res://oidong/ov_sampler.gd"
## THE XANADU SPHERE'S SWARD's sampler (01-FLORA-AIR-PLAN.md P2): the Oidong meadow's (oidong/ov_sampler.gd: the grass module's
## valley-lush mode, sedge where the wet field says so, the river's channel as water) on the drawn ground, in the scene frame
## (krator/biome_testbed_grass.gd with parent_frame, under xanadu_open's SceneAnchor), with the plants' keep-outs
## (xanadu/xa_flora.gd): a town's core and a trail's tread read as water, so no blade grows on them. Read from the grass
## module's worker: everything here is built once in _init and only read after.

const XaFlora := preload("res://xanadu/xa_flora.gd")
const BIN := 512.0                 # metres: the towns' cores binned, so a sample tests only the cores near it

var flora: Node = null
var core_bins := {}                 # Vector2i -> Array of [x, z, r]
var trail_bins := {}


func _init(p_ground: RefCounted, p_flora: Node = null) -> void:
	super._init(p_ground)
	biome_id = "xanadu"
	grass_density = 0.85
	grass_tint = Vector3(0.34, 0.56, 0.18)
	flora = p_flora
	_bin_streams()
	if flora == null:
		return
	trail_bins = flora.get("trail_bins")
	for t_v: Variant in (flora.get("towns_r") as Array):
		var t: Array = t_v
		var r := float(t[2])
		var a := Vector2i(floori((float(t[0]) - r) / BIN), floori((float(t[1]) - r) / BIN))
		var b := Vector2i(floori((float(t[0]) + r) / BIN), floori((float(t[1]) + r) / BIN))
		for j in range(a.y, b.y + 1):
			for i in range(a.x, b.x + 1):
				(core_bins.get_or_add(Vector2i(i, j), []) as Array).append([float(t[0]), float(t[1]), r])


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
		t = _fill_tile(key)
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


func _fill_tile(key: Vector2i) -> PackedFloat32Array:
	var n := H_TILE + 1
	var T := PackedFloat32Array()
	T.resize(n * n)
	var x0 := float(key.x * H_TILE) * H_CELL
	var z0 := float(key.y * H_TILE) * H_CELL
	for j in n:
		for i in n:
			T[j * n + i] = float(ground.call("height_at", x0 + float(i) * H_CELL, z0 + float(j) * H_CELL))
	_ht_mutex.lock()
	if not _ht.has(key):
		_ht[key] = T
		_ht_order.append(key)
		ht_fills += 1
		if _ht_order.size() > H_TILES_MAX:
			_ht.erase(_ht_order.pop_front())
	_ht_mutex.unlock()
	return T


## the drawn world's slopes are about 3x the real ones (xanadu_open ground_look): the sward climbs what reads as a hill
var grass_slope_max := 0.42


## in a town's core or on a trail's tread (the trail's 4 m bin)
func kept_out(x: float, z: float) -> bool:
	if bool(ground.call("dam_keep", x, z)):
		return true
	if trail_bins.has(Vector2i(floori(x / XaFlora.TRAIL_BIN), floori(z / XaFlora.TRAIL_BIN))):
		return true
	for c_v: Variant in (core_bins.get(Vector2i(floori(x / BIN), floori(z / BIN)), []) as Array):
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


func _bin_streams() -> void:
	for S_v: Variant in (ground.get("region_streams") as Array):
		var S: Dictionary = S_v
		var pts: Array = S["pts"]
		var hw := 0.5 * float(S.get("w", 2.0)) + 0.8
		for k in range(pts.size() - 1):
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
					(stream_bins.get_or_add(Vector2i(i, j), []) as Array).append([ax, az, bx, bz, hw])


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
	var w00 := float(ground.call("wet_at", ax, az))
	var w10 := float(ground.call("wet_at", ax + c, az))
	var w01 := float(ground.call("wet_at", ax, az + c))
	var w11 := float(ground.call("wet_at", ax + c, az + c))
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
	var c: Vector3 = ground.call("clim_at", x, z)
	var wet := wet_smooth(x, z)
	var green := Color(0.13, 0.23, 0.06)
	if c.x >= 0.0:
		green = green.lerp(Color(0.26, 0.26, 0.14), (1.0 - smoothstep(-1.0, 6.0, c.y)) * 0.7)
	return green.lerp(Color(0.07, 0.16, 0.04), smoothstep(0.3, 0.8, wet))
