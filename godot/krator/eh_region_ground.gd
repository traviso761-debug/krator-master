## THE EASTERN HIGHLANDS' GROUND, STREAMED ROUND THE EYE (the owner, 2026-12-03: "make sure the terrain is as good everywhere as
## that surrounding the settlements"; benchmark: Oidong).
##
## The settlements' own ground (esper/es_ground.gd: the same vertex channels, the same shader, the same sampler calls the puna,
## the sward, the landforms and the fauna make), fed by the region bake (biomes/ehighlands/tools/bake_region_ground.py:
## godot/data/ehighlands-ground/, the megabreccia, the streams, the lagunas, the wet field, the climate and the rock of every
## block, in one frame over the whole cluster) and streamed in nested rings round the camera:
##   level   cell     ring half-extent   data
##     0      4 m       1,024 m          the 16 m tiles, bicubic, + the rubble the 16 m grid cannot hold (bake_ground.py's 1.2 m
##     1      8 m       2,048 m          over 50 m, the same hash): a site's near ring anywhere
##     2     16 m       4,096 m          the 16 m tiles
##     3     32 m       8,192 m          "
##     4     64 m      16,384 m          "
##     5-8  128..1024 m   to 262 km      the 128 m layer over the whole region (to the horizon)
## Each ring is the chunks (64 x 64 cells) within two of its parent's chunks of its centre (snapped to the parent's chunk), less
## the finer ring's square, so a chunk is a pure function of (level, i, j): built once on a worker, kept while it is in reach.
## The rings meet under skirts (es_ground's), the coarser a little lower. A coarse chunk stays drawn until every finer chunk
## over its area is built (to level 0), and a fine chunk leaving its ring until its parent is; the level-5 chunks under ring 4
## are built first as a fallback (_plan_fallback), so the ground never shows a hole while it streams, even after a jump.
## Round each settlement its own bake (godot/data/<site>/ground.json: the basin its town is laid in, its spring, its streets)
## is blended in over its mid ring's outer 1.6 km, so the towns stand on the ground they were laid on.
## The scene's frame is a settlement's (Guari's seat by default: metres east and south of its px), so Guari's town, trails and
## fauna are placed as in res://guari.tscn; `off` is that origin in the region's frame.
extends "res://esper/es_ground.gd"

const EsperGroundScript := preload("res://esper/es_ground.gd")
const IDX_DIR := "res://data/ehighlands-ground/"
const SEED := 20261130
const LEVEL_CELLS: Array[float] = [4.0, 8.0, 16.0, 32.0, 64.0, 128.0, 256.0, 512.0, 1024.0]
const CN := 64                       # cells a chunk side
const SITE_LOAD_R := 26000.0         # a settlement's own bake is read when the eye comes this near its seat
const LAKE_R := 14000.0              # lagunas drawn within this of the eye
const MODEL_LAKE_R := 60000.0        # a model lake's rows (the Xanadu sphere's), from their boxes
const STREAM_R := 6000.0             # streams drawn within this
const MAX_TASKS := 10                # chunks building on workers at once
const WIDE_TASKS := 5                # of them, kept for the wide layer's chunks while the tile levels are busy
const UPLOADS_PER_FRAME := 8         # chunks put in the tree a frame
var settling_blocking := false       # true during startup/jump blocking settle: drain all ready chunks, skip mid-settle visibility
var settle_max_tile_lv := -1         # >= 0 during fast startup settle: kick only tile chunks lv <= settle_max_tile_lv + wide rings
## THE GEOMORPH (opt-in: geomorph; the Xanadu sphere's, the owner, 2026-12-08: "mid/near/far LOD transitions are clunky ...
## slopes shift back and forth particularly on mt abora island and in the theodiga gorge"). A ring's chunk switched between
## its cells and its parent's (4 m and 8 m) as the eye moved, and on a steep slope the two surfaces are metres apart. Each vertex
## carries the parent's surface at its point (CUSTOM3.x: the coarse height less its own, from its chunk's own heights and the
## parent's flatter diagonal; .y its cell) and es_ground.gdshader moves it there across the outer band of its ring, by the
## camera's own distance (continuous as the eye moves): a ring's outer edge is the parent's surface, its inner edge its own
var geomorph := false
## THE SHORE BAND (opt-in: shore_band; the Xanadu sphere's, the owner, 2026-12-13, flying along Lake Erehwon by Sanles-Sī:
## "shoreline/water level also moves up and down as you move the camera along the shore"). A ring past the first is drawn a
## little low (level_drop: 0.12 m at 8 m cells to 15 m at 1024 m, so a coarse chunk left under a finer one hides), and the
## geomorph carried each ring onto its own surface thinned, not its parent's as drawn (the drop, the rubble the 8 m level has
## and the 16 m one has not, the wide layer under the 64 m level). On a gentle bank the waterline is a metre's error over the
## slope: it slid tens of metres as the eye's distance carried a point from ring to ring, and jumped where a ring re-planned.
## Now (1) the morph's target is the parent ring's surface as drawn (its drop, its own heights where its function differs,
## its band and its fit), so a vertex's height runs on without a step from ring to ring; (2) within SHORE_B0 m of a lake's
## level (fading out over SHORE_B1, wider for the deeper drops) no ring is dropped; (3) on the 8 m to 128 m rings the waterline
## is fitted (_fit_wet): a vertex within SHORE_SNAP m of the level takes the true ground's side of it, and a wet vertex beside a
## dry one is lowered so the edge crosses the level where the true ground (the 4 m level) does. The rings then draw the same
## shoreline to within their cells, and the drift falls by half (tests/xanadu_shore_drift_test.gd measures it: before and after).
## The fit costs the chunk build on a shore chunk (on the workers), not the draw. shore_smooth (off) would leave the 8 m and
## 4 m rings' rubble out in the band too, but height_at and the colliders keep it, so the drawn ground would not be the walked.
var shore_band := false
var shore_smooth := false            # the band leaves the 4 m and 8 m levels' rubble out too
var morph_parent := true             # the geomorph's target is the parent ring as drawn (false: its own surface thinned, the before)
const SHORE_B0 := 2.0
const SHORE_B1 := 4.0
const SHORE_MARGIN := 640.0          # a lake's box grown by this: the chunks that may hold its shore
const SHORE_FIT_LV := 5              # the rings whose waterline is fitted (_fit_wet): 8 m to 128 m (the 4 m one is the truth's
                                     # own; past 128 m the tiles it reads are not kept)
const SHORE_FIT_DEEP := 600.0        # the deepest a fit lowers a point (the caldera's walls drop hundreds of metres in a cell)
const SHORE_SNAP := 3.0              # a point this near a level is read on the true ground and takes its side of the level
const SHORE_FIT_STEPS := 7          # the bisection's halvings along an edge (to 1/128 of it)
var _shore_lakes: Array = []         # [Rect2 (the box grown), level] (rebuilt on the main thread when the lakes change)
var _shore_n := -1
const FALLBACK_LV := 5              # the first level on the wide layer: quick to build, drawn under the slow rings until they land

var idx: Dictionary = {}
var terr_on := false                 # the bake wrote terrace weights (t_I_J_t.z), drawn as CUSTOM2.x
var idx_dir := IDX_DIR               # the bake's folder (krator/xa_region_ground.gd points it at the Xanadu sphere's)
var off := Vector2.ZERO              # the scene's origin in the region's metres
var t_size := 16000.0
var t_cell := 16.0
var t_n := 1001
var tc_cell := 32.0
var tc_n := 501
var t_per := 1000                    # 16 m samples a tile (t_size / t_cell)
var tc_per := 500
var h_lo := -3000.0
var h_k := 10500.0 / 65535.0
var w_lo := -3000.0              # the wide layer's own range (its h_range in the index's wide, else the tiles')
var w_k := 10500.0 / 65535.0
var _tiles := {}                     # key -> {"h": bytes, "base": path} (heights only; immutable once inserted)
var _tiles_clim := {}                # key -> {"h": bytes, "c": bytes, "w": bytes, "t"?: bytes} (lazily decompressed; immutable)
var _tmutex := Mutex.new()
var wide_h := PackedByteArray()
var wide_c := PackedByteArray()
var w_nx := 0
var w_nz := 0
var w_cell := 128.0
var wc_nx := 0
var wc_nz := 0
var wc_cell := 256.0
var w_x0 := 0.0                      # the wide layer's box corner, region metres
var w_z0 := 0.0
var wide_smooth := OS.get_cmdline_user_args().has("--wide-smooth")      # the wide layer's heights and climate read smoothly (_wide): on in krator/xa_region_ground.gd. The Highlands' bake met its tiles to the straight reading
var sites: Array = []                # [{site, x, z (scene), half, blend, g (EsperGround or null), state}]
var _sites_mutex := Mutex.new()
var region_lakes: Array = []         # in the scene's frame
## THE LAND'S MIDDLE SHAPES (krator/land_shape.gd): the swells, knolls and gullies the 16 m bake cannot hold, added to its height before
## the settlements and the cuts, on every path a height is asked by. Set once (set_land_shape), before any is. null: the bake's own ground
var land_shape: RefCounted = null
const SHAPE_LV := 2                   # the last ring that has them (its LV_MAX)
## THE LAND'S WAYS (krator/land_ways.gd): where the trails run, for the chunks' vertices (UV2.y) and all that keeps off them. null: none, or
## drawn as strips
var land_ways: RefCounted = null
const WAYS_LV := 2                    # the last ring that carries them (its LV_MAX)
var _lake_hash := {}                 # 2 km cell -> [lake indices]
## a sheer wall's columns lit as one face (_wall_normal: a region's own walls, the dam's): its vertices steeper than WALL_NY
var wall_faces := false
const WALL_NY := 0.35
var region_streams: Array = []       # in the scene's frame, [{id, w, pts: [[x, z]...], box}]
var root: Node3D = null
var water_node: Node3D = null
var chunks := {}                     # key -> {"node": MeshInstance3D or null, "lv": int, "i": int, "j": int, "state": 0 queued 1 built}
var _results: Array = []             # finished worker builds, waiting for the main thread
var _rmutex := Mutex.new()
var _tasks := 0
var _queue: Array = []               # keys to build on the 16 m tiles (levels 0-4), nearest first
var _queue_wide: Array = []          # keys to build on the wide layer (levels 5-8, the fallback first): quick, so they never wait
var _tasks_wide := 0                 # behind the tiles' slow reads (WIDE_TASKS workers are theirs)
var _want := {}                      # the chunks the rings want this update: key -> true
var _fallback := {}                  # level-5 chunks under ring 4, drawn while the finer ground over them streams in
var fallback_on := true              # off only for the hole test's negative (tests/ground_holes_test.gd)
var _rings: Array = []               # per level: [centre Vector2, half-extent]
var _last_cam := Vector3(INF, INF, INF)
var _lake_nodes := {}
var _stream_nodes := {}
var _col_body: StaticBody3D = null
var _col_centre := Vector2(INF, INF)
var _col_task := -1
var _col_result := {}
var _col_mutex := Mutex.new()
var _last_water := Vector2(INF, INF)      # where the waters were last looked up from; INF: whoever sets it so has them looked up again
var _water_todo: Array = []           # the scan's lagunas and streams not drawn yet, the farthest first: [distance, stream?, record]
var water_nearest := not OS.get_cmdline_user_args().has("--water-in-order")      # the nearest waters are laid first (_scan_water); off: as the lists have them
var ready_once := false              # every wanted chunk of the first update is in the tree


static func chunk_m(lv: int) -> float:
	return LEVEL_CELLS[lv] * CN


## how far a ring's chunks stand under the ground (their node's y): a coarse chunk left drawn under a finer one hides under it
static func level_drop(lv: int) -> float:
	return -0.015 * LEVEL_CELLS[lv] if lv > 0 else 0.0


## THE SHORE BAND's lakes: their boxes grown by SHORE_MARGIN and their levels (main thread, when the lakes change)
func _shore_index() -> void:
	if region_lakes.size() == _shore_n:
		return
	_shore_n = region_lakes.size()
	var out: Array = []
	for L_v: Variant in region_lakes:
		var L: Dictionary = L_v
		var b: Array = L["box"]
		out.append([Rect2(float(b[0]) - SHORE_MARGIN, float(b[1]) - SHORE_MARGIN, float(b[2]) - float(b[0]) + 2.0 * SHORE_MARGIN,
			float(b[3]) - float(b[1]) + 2.0 * SHORE_MARGIN), float(L["level"])])
	_shore_lakes = out


## the levels of the lakes whose shore may reach a box (scene frame)
func _shore_levels(x0: float, z0: float, x1: float, z1: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	var box := Rect2(x0, z0, x1 - x0, z1 - z0)
	var lst: Array = _shore_lakes
	for e_v: Variant in lst:
		var e: Array = e_v
		if (e[0] as Rect2).intersects(box):
			var lvl: float = e[1]
			var dup := false
			for q in out:
				if absf(q - lvl) < 0.005:
					dup = true
					break
			if not dup:
				out.append(lvl)
	return out


## the shore band's weight at a height on level lv: 1 within SHORE_B0 of a level, easing to 0 over SHORE_B1 (or twice the
## level's drop, so the drop eased back in never takes the ground under the water)
func _shore_w(h: float, levels: PackedFloat32Array, lv: int) -> float:
	var b1 := maxf(SHORE_B1, 2.0 * absf(level_drop(lv)))
	var w := 0.0
	for L in levels:
		var d := absf(h - L)
		if d < SHORE_B0 + b1:
			w = maxf(w, 1.0 - smoothstep(SHORE_B0, SHORE_B0 + b1, d))
	return w


## THE WATERLINE FITTED: a ring's grid G (n x n points sp apart from gx0, gz0: the ground as drawn) with each point under a
## lake's level that has a neighbour over it (its 8: the triangles' diagonals too) lowered or raised, under the level, so every
## edge from a dry neighbour crosses the level where the true ground (level 0's, height_at) crosses it along that edge (by
## bisection), the mean of what its edges ask. A coarse ring's straight edges across a curved bank or a quay's wall put the
## waterline tens of metres off the fine ring's and the morph slid it as the eye moved; fitted, every ring's waterline lies on
## the true one at its edges, and only ground under the water (where the lake hides it) is moved. Points are read once each
func _fit_wet(G: PackedFloat32Array, n: int, gx0: float, gz0: float, sp: float, levels: PackedFloat32Array, lt: Variant) -> PackedFloat32Array:
	var T := PackedFloat32Array()        # the true ground at the grid's points, read when first wanted
	T.resize(n * n)
	T.fill(NAN)
	# first, a point near a level whose drawn ground is on the other side of it from the true (the coarse rings' heights are
	# the bake's 16 m samples, without the 4 m ring's rubble and cuts) takes the true height, so the drawn wet and dry are the true
	G = G.duplicate()
	for L in levels:
		for j in range(n):
			for i in range(n):
				var k := j * n + i
				var h := G[k]
				if is_nan(h) or absf(h - L) > SHORE_SNAP:
					continue
				if is_nan(T[k]):
					T[k] = level_h(gx0 + i * sp, gz0 + j * sp, 0, lt)
				if (T[k] > L) != (h > L):
					G[k] = T[k]
	var out := G.duplicate()
	for L in levels:
		for j in range(n):
			for i in range(n):
				var kb := j * n + i
				var hb := G[kb]
				if is_nan(hb) or hb >= L:
					continue
				var sum := 0.0
				var cnt := 0
				var wsum := 0.0
				for dj in range(-1, 2):
					var j2 := j + dj
					if j2 < 0 or j2 >= n:
						continue
					for di in range(-1, 2):
						var i2 := i + di
						if (di == 0 and dj == 0) or i2 < 0 or i2 >= n:
							continue
						var ka := j2 * n + i2
						var ha := G[ka]
						if is_nan(ha) or ha <= L:
							continue
						var xa := gx0 + i2 * sp
						var za := gz0 + j2 * sp
						var xb := gx0 + i * sp
						var zb := gz0 + j * sp
						if is_nan(T[ka]):
							T[ka] = level_h(xa, za, 0, lt)
						if is_nan(T[kb]):
							T[kb] = level_h(xb, zb, 0, lt)
						if T[ka] <= L or T[kb] >= L:
							continue              # the true ground does not cross here as the drawn does: left as it is
						var lo := 0.0
						var hi := 1.0
						for _q in range(SHORE_FIT_STEPS):
							var m := (lo + hi) * 0.5
							if level_h(xa + (xb - xa) * m, za + (zb - za) * m, 0, lt) > L:
								lo = m
							else:
								hi = m
						# the depth under the level this edge asks of b: its crossing a's height over the level times (1 - t) / t
						# along it. Weighted by how far a metre of depth moves the crossing (A len / (A + D)^2, squared: a
						# Gauss-Newton step on the crossings' errors in metres), so a steep edge where depth barely matters
						# does not pull the gentle one's crossing off
						var ts := maxf((lo + hi) * 0.5, 0.04)
						var A := ha - L
						var D := A * (1.0 - ts) / ts
						var el := sp * (1.4142135 if di != 0 and dj != 0 else 1.0)
						var wq := A * el / ((A + D) * (A + D))
						wq *= wq
						sum += D * wq
						cnt += 1
						wsum += wq
				if cnt > 0 and wsum > 0.0:
					out[kb] = clampf(L - sum / wsum, L - SHORE_FIT_DEEP, L - 0.02)
	return out


## the 4 m and 8 m levels' ground at (x, z) without the rubble's octave (the 16 m level's at its own samples, where the
## bicubic passes through them): the bake's bicubic, the settlements and the cuts of level lv. raw: the chunk's fast heights
## (_heights_fast, the rubble in), k its index there, or empty
func _smooth_at(x: float, z: float, lv: int, lt: Variant, use_sites: bool, raw: PackedFloat32Array, k: int) -> float:
	var h: float
	if not raw.is_empty():
		h = raw[k] - detail(x + off.x, z + off.y)
	else:
		h = _tile_bicubic(x + off.x, z + off.y, lt)
		if is_nan(h):
			return level_h(x, z, lv, lt, use_sites)
	return _carve_h(x, z, _site_mix(x, z, h, lv) if use_sites else h, lv)


## a settlement's grids as one chunk's worker reads them: its arrays referenced once (es_ground's height_at passes its
## member arrays by value on every call, an atomic each, and workers sharing one site's ground fight over its counters)
class SiteView:
	var near := PackedFloat32Array()
	var mid := PackedFloat32Array()
	var wide := PackedFloat32Array()
	var near_wet := PackedByteArray()
	var mid_wet := PackedByteArray()
	var near_clim := PackedByteArray()
	var mid_clim := PackedByteArray()
	var wide_clim := PackedByteArray()
	var nn := 0
	var nm := 0
	var nw := 0
	var cn := 4.0
	var cmid := 32.0
	var cw := 160.0
	var hn := 0.0
	var hm := 0.0
	var hw := 0.0

	func _init(g: Object) -> void:
		near = g.get("near")
		mid = g.get("mid")
		wide = g.get("wide")
		near_wet = g.get("near_wet")
		mid_wet = g.get("mid_wet")
		near_clim = g.get("near_clim")
		mid_clim = g.get("mid_clim")
		wide_clim = g.get("wide_clim")
		nn = g.get("n_near")
		nm = g.get("n_mid")
		nw = g.get("n_wide")
		cn = g.get("c_near")
		cmid = g.get("c_mid")
		cw = g.get("c_wide")
		hn = g.get("h_near")
		hm = g.get("h_mid")
		hw = g.get("h_wide")

	## the site's height (es_ground height_at, near then mid then wide); NAN past its wide ring. Each ring's lookup written out
	## on its own member (an array passed as an argument is a copy, an atomic on the shared buffer)
	func h(x: float, z: float) -> float:
		if absf(x) < hn - cn and absf(z) < hn - cn:
			var fx := (x + hn) / cn
			var fz := (z + hn) / cn
			var i := clampi(int(fx), 0, nn - 2)
			var j := clampi(int(fz), 0, nn - 2)
			var tx := fx - i
			var tz := fz - j
			var o := j * nn + i
			return (near[o] + (near[o + 1] - near[o]) * tx) * (1.0 - tz) + (near[o + nn] + (near[o + nn + 1] - near[o + nn]) * tx) * tz
		if absf(x) < hm - cmid and absf(z) < hm - cmid:
			var fx2 := (x + hm) / cmid
			var fz2 := (z + hm) / cmid
			var i2 := clampi(int(fx2), 0, nm - 2)
			var j2 := clampi(int(fz2), 0, nm - 2)
			var tx2 := fx2 - i2
			var tz2 := fz2 - j2
			var o2 := j2 * nm + i2
			return (mid[o2] + (mid[o2 + 1] - mid[o2]) * tx2) * (1.0 - tz2) + (mid[o2 + nm] + (mid[o2 + nm + 1] - mid[o2 + nm]) * tx2) * tz2
		if nw > 0 and absf(x) < hw - cw and absf(z) < hw - cw:
			var fx3 := (x + hw) / cw
			var fz3 := (z + hw) / cw
			var i3 := clampi(int(fx3), 0, nw - 2)
			var j3 := clampi(int(fz3), 0, nw - 2)
			var tx3 := fx3 - i3
			var tz3 := fz3 - j3
			var o3 := j3 * nw + i3
			return (wide[o3] + (wide[o3 + 1] - wide[o3]) * tx3) * (1.0 - tz3) + (wide[o3 + nw] + (wide[o3 + nw + 1] - wide[o3 + nw]) * tx3) * tz3
		return NAN

	func wet(x: float, z: float) -> float:
		if not near_wet.is_empty() and absf(x) < hn and absf(z) < hn:
			return near_wet[clampi(int(round((z + hn) / cn)), 0, nn - 1) * nn + clampi(int(round((x + hn) / cn)), 0, nn - 1)] / 255.0
		if not mid_wet.is_empty() and absf(x) < hm and absf(z) < hm:
			return mid_wet[clampi(int(round((z + hm) / cmid)), 0, nm - 1) * nm + clampi(int(round((x + hm) / cmid)), 0, nm - 1)] / 255.0
		return 0.0

	## the ten climate bytes' offset in near (0), mid (1) or wide (2): [ring, offset], or [-1, 0]
	func clim_k(x: float, z: float) -> Vector2i:
		if near_clim.size() >= nn * nn * 10 and absf(x) < hn and absf(z) < hn:
			return Vector2i(0, (clampi(int(round((z + hn) / cn)), 0, nn - 1) * nn + clampi(int(round((x + hn) / cn)), 0, nn - 1)) * 10)
		if mid_clim.size() >= nm * nm * 10 and absf(x) < hm and absf(z) < hm:
			return Vector2i(1, (clampi(int(round((z + hm) / cmid)), 0, nm - 1) * nm + clampi(int(round((x + hm) / cmid)), 0, nm - 1)) * 10)
		if nw > 0 and wide_clim.size() >= nw * nw * 10 and absf(x) < hw and absf(z) < hw:
			return Vector2i(2, (clampi(int(round((z + hw) / cw)), 0, nw - 1) * nw + clampi(int(round((x + hw) / cw)), 0, nw - 1)) * 10)
		return Vector2i(-1, 0)

	func cbyte(r: int, o: int) -> int:
		return near_clim[o] if r == 0 else (mid_clim[o] if r == 1 else wide_clim[o])

	func cs16(r: int, o: int) -> int:
		return near_clim.decode_s16(o) if r == 0 else (mid_clim.decode_s16(o) if r == 1 else wide_clim.decode_s16(o))


static func _key(lv: int, i: int, j: int) -> int:
	return (lv << 40) | ((i + 0x80000) << 20) | (j + 0x80000)


# ------------------------------------------------------------------------------------------------------------------ data
func load_data() -> bool:
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(idx_dir + "index.json"))
	if not (doc is Dictionary):
		push_error("eh_region_ground: %sindex.json will not load (its bake has not run)" % idx_dir)
		return false
	idx = doc
	var origin_px: Array = idx["origin_px"]
	var mpp := float(idx["m_per_px"])
	# the scene's frame: the settlement whose data_dir names it (Guari by default)
	var site_doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_dir + "ground.json"))
	if site_doc is Dictionary:
		meta = (site_doc as Dictionary).duplicate(true)
		var px: Array = meta.get("px", origin_px)
		off = Vector2((float(px[0]) - float(origin_px[0])) * mpp, (float(px[1]) - float(origin_px[1])) * mpp)
		site_px = Vector2(float(px[0]), float(px[1]))
	else:
		meta = {}
	meta["streams_lines"] = []         # the region's streams are drawn round the eye, not all at once
	meta["lakes"] = []
	meta["mesh"] = {"diagonal": "adaptive"}
	var T: Dictionary = idx["tile"]
	t_size = float(T["size"])
	t_cell = float(T["cell"])
	t_n = int(T["n"])
	tc_cell = float(T["clim_cell"])
	tc_n = int(T["clim_n"])
	t_per = int(round(t_size / t_cell))
	tc_per = int(round(t_size / tc_cell))
	terr_on = bool(T.get("terraces", false))
	var hr: Array = idx["h_range"]
	h_lo = float(hr[0])
	h_k = (float(hr[1]) - h_lo) / 65535.0
	var W: Dictionary = idx["wide"]
	var whr: Array = W.get("h_range", hr)
	w_lo = float(whr[0])
	w_k = (float(whr[1]) - w_lo) / 65535.0
	var bx: Array = W["box"]
	w_x0 = float(bx[0])
	w_z0 = float(bx[1])
	w_nx = int((W["h"]["n"] as Array)[0])
	w_nz = int((W["h"]["n"] as Array)[1])
	w_cell = float(W["h"]["cell"])
	wc_nx = int((W["c"]["n"] as Array)[0])
	wc_nz = int((W["c"]["n"] as Array)[1])
	wc_cell = float(W["c"]["cell"])
	wide_h = FileAccess.get_file_as_bytes(idx_dir + "wide_h.u16")
	wide_c = FileAccess.get_file_as_bytes(idx_dir + "wide_clim.bin")
	if wide_h.size() != w_nx * w_nz * 2:
		push_error("eh_region_ground: wide_h.u16 is %d bytes, wants %d" % [wide_h.size(), w_nx * w_nz * 2])
		return false
	litho_palette = idx.get("litho_palette", meta.get("litho_palette", [])) as Array
	var ly: Dictionary = idx.get("layers", {})
	layers_dir = str(ly.get("dir", "res://data/ground_layers/ehighlands/"))
	if ly.get("slots") is Dictionary:
		layer_slots = (ly["slots"] as Dictionary).duplicate()
	# the settlements' own bakes
	for s_v: Variant in (idx.get("sites", []) as Array):
		var s: Dictionary = s_v
		sites.append({"site": str(s["site"]), "dir": str(s["dir"]), "x": float(s["x"]) - off.x, "z": float(s["z"]) - off.y,
			"half": float(s["mid_half"]), "blend": float(s.get("blend_m", 1600.0)), "g": null, "state": 0})
	# the lagunas and the streams, in the scene's frame
	for L_v: Variant in (idx.get("lakes", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var b: Array = L["box"]
		L["box"] = [float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - off.x, float(b[3]) - off.y]
		L["x"] = float(L["x"]) - off.x
		L["z"] = float(L["z"]) - off.y
		var li := region_lakes.size()
		region_lakes.append(L)
		var b2: Array = L["box"]
		for cj in range(int(floor(float(b2[1]) / 2000.0)), int(floor(float(b2[3]) / 2000.0)) + 1):
			for ci in range(int(floor(float(b2[0]) / 2000.0)), int(floor(float(b2[2]) / 2000.0)) + 1):
				var hk := ci * 100003 + cj
				if not _lake_hash.has(hk):
					_lake_hash[hk] = []
				(_lake_hash[hk] as Array).append(li)
	for S_v: Variant in (idx.get("streams_lines", []) as Array):
		var S: Dictionary = S_v
		var pts: Array = []
		var x0 := INF
		var z0 := INF
		var x1 := -INF
		var z1 := -INF
		for p_v: Variant in (S["pts"] as Array):
			var p: Array = p_v
			var x := float(p[0]) - off.x
			var z := float(p[1]) - off.y
			pts.append([x, z])
			x0 = minf(x0, x); z0 = minf(z0, z); x1 = maxf(x1, x); z1 = maxf(z1, z)
		region_streams.append({"id": str(S["id"]), "name": str(S.get("name", "")), "river": bool(S.get("river", false)),
			"w": float(S.get("w", 2.0)), "km2": float(S.get("km2", 4.0)), "pts": pts, "box": [x0, z0, x1, z1]})
	# the lagunas the fauna and the host read (within 40 km of the scene's origin)
	lakes = []
	for L2_v: Variant in region_lakes:
		var L2: Dictionary = L2_v
		if Vector2(float(L2["x"]), float(L2["z"])).length() < 40000.0:
			lakes.append(L2)
	stats["region_tiles"] = (T["list"] as Array).size()
	stats["region_lakes"] = region_lakes.size()
	stats["region_streams"] = region_streams.size()
	return true


func _tile(i: int, j: int, lt: Variant = null) -> Dictionary:
	var k := (i + 4096) * 8192 + (j + 4096)
	if lt != null:
		var lv: Variant = (lt as Dictionary).get(k)
		if lv != null:
			return lv
	_tmutex.lock()
	var t: Variant = _tiles.get(k)
	if t == null:
		var base := idx_dir + "tiles/t_%d_%d_" % [i, j]
		if FileAccess.file_exists(base + "h.z"):
			var h := FileAccess.get_file_as_bytes(base + "h.z").decompress(t_n * t_n * 2, FileAccess.COMPRESSION_DEFLATE)
			t = {"h": h, "base": base} if h.size() == t_n * t_n * 2 else {}
		else:
			t = {}
		_tiles[k] = t
		stats["tiles_loaded"] = _tiles.size()
	_tmutex.unlock()
	if lt != null:
		(lt as Dictionary)[k] = t
	return t


func _tile_clim(i: int, j: int, lt: Variant = null) -> Dictionary:
	var k := (i + 4096) * 8192 + (j + 4096)
	var kc := -k - 1
	if lt != null:
		var lvc: Variant = (lt as Dictionary).get(kc)
		if lvc != null:
			return lvc
	var th := _tile(i, j, lt)
	if th.is_empty():
		if lt != null:
			(lt as Dictionary)[kc] = th
		return th
	_tmutex.lock()
	var tc: Variant = _tiles_clim.get(k)
	if tc == null:
		var base := str(th["base"])
		var c := FileAccess.get_file_as_bytes(base + "c.z").decompress(tc_n * tc_n * 10, FileAccess.COMPRESSION_DEFLATE)
		var w := FileAccess.get_file_as_bytes(base + "w.z").decompress(tc_n * tc_n, FileAccess.COMPRESSION_DEFLATE)
		var d := {"h": th["h"], "c": c, "w": w}
		if terr_on and FileAccess.file_exists(base + "t.z"):
			var tw := FileAccess.get_file_as_bytes(base + "t.z").decompress(tc_n * tc_n, FileAccess.COMPRESSION_DEFLATE)
			if tw.size() == tc_n * tc_n:
				d["t"] = tw
		tc = d
		_tiles_clim[k] = tc
	_tmutex.unlock()
	if lt != null:
		(lt as Dictionary)[kc] = tc
	return tc


## a 16 m sample by its global index (region frame), across tiles; NAN where no tile is baked
func _hs(gi: int, gj: int, lt: Variant = null) -> float:
	var ti := floori(float(gi) / t_per)
	var tj := floori(float(gj) / t_per)
	var li := gi - ti * t_per
	var lj := gj - tj * t_per
	var t := _tile(ti, tj, lt)
	if t.is_empty():
		return NAN
	var hb: PackedByteArray = t["h"]
	return h_lo + hb.decode_u16((lj * t_n + li) * 2) * h_k


## the 128 m layer (region frame), a cubic B-spline over its posts: smooth wherever it is read. Read straight between the posts it
## drew a crease along every cell and a saw's teeth on every wall that crosses them at a slant (the owner, 2026-12-24: "linear and
## square artifact on high rift"). Every level reads it here, so no ring steps into the next. wide_smooth false: straight, the before
func _wide(rx: float, rz: float) -> float:
	if not wide_smooth:
		return _wide_flat(rx, rz)
	var fx := clampf((rx - w_x0) / w_cell, 0.0, w_nx - 1.001)
	var fz := clampf((rz - w_z0) / w_cell, 0.0, w_nz - 1.001)
	var i := int(fx)
	var j := int(fz)
	var wx := _spline(fx - i)
	var wz := _spline(fz - j)
	var i0 := maxi(i - 1, 0)
	var i2 := i + 1
	var i3 := mini(i + 2, w_nx - 1)
	var acc := 0.0
	for r in range(4):
		var o := clampi(j - 1 + r, 0, w_nz - 1) * w_nx
		acc += wz[r] * (wx.x * wide_h.decode_u16((o + i0) * 2) + wx.y * wide_h.decode_u16((o + i) * 2)
			+ wx.z * wide_h.decode_u16((o + i2) * 2) + wx.w * wide_h.decode_u16((o + i3) * 2))
	return w_lo + acc * w_k


## the cubic B-spline's four weights at t of the way from one post to the next
static func _spline(t: float) -> Vector4:
	var u := 1.0 - t
	return Vector4(u * u * u, (3.0 * t - 6.0) * t * t + 4.0, ((-3.0 * t + 3.0) * t + 3.0) * t + 1.0, t * t * t) / 6.0


## a chunk's heights (with their one-cell border) off the 128 m layer alone, as _wide reads it: its posts gathered along the rows
## once, then across them
func _heights_wide(cell: float, x0: float, z0: float) -> PackedFloat32Array:
	var nb := CN + 3
	var wi := PackedInt32Array()
	var ww := PackedFloat32Array()
	wi.resize(nb * 4)
	ww.resize(nb * 4)
	for ii in range(nb):
		var fx := clampf((x0 + off.x + (ii - 1) * cell - w_x0) / w_cell, 0.0, w_nx - 1.001)
		var i := int(fx)
		var w := _spline(fx - i)
		for q in range(4):
			wi[ii * 4 + q] = clampi(i - 1 + q, 0, w_nx - 1) * 2
			ww[ii * 4 + q] = w[q]
	var out := PackedFloat32Array()
	out.resize(nb * nb)
	var acc := PackedFloat64Array()   # (in 64 bits and in _wide's own order: the two agree to the last bit, or the rings' diagonals split apart)
	acc.resize(nb)
	var rows := {}                    # a row of posts -> its nb values
	for jj in range(nb):
		var fz := clampf((z0 + off.y + (jj - 1) * cell - w_z0) / w_cell, 0.0, w_nz - 1.001)
		var j := int(fz)
		var w := _spline(fz - j)
		var ro := jj * nb
		acc.fill(0.0)
		for r in range(4):
			var k := w[r]
			if k == 0.0:
				continue
			var jr := clampi(j - 1 + r, 0, w_nz - 1)
			var R: PackedFloat64Array = rows.get(jr, PackedFloat64Array())
			if R.is_empty():
				R.resize(nb)
				var o := jr * w_nx * 2
				for ii in range(nb):
					var b := ii * 4
					R[ii] = (ww[b] * wide_h.decode_u16(o + wi[b]) + ww[b + 1] * wide_h.decode_u16(o + wi[b + 1])
						+ ww[b + 2] * wide_h.decode_u16(o + wi[b + 2]) + ww[b + 3] * wide_h.decode_u16(o + wi[b + 3]))
				rows[jr] = R
			for ii in range(nb):
				acc[ii] += k * R[ii]
		for ii in range(nb):
			out[ro + ii] = w_lo + acc[ii] * w_k
	return out


## whether no tile is baked under a box (region frame): its ground is the 128 m layer's alone
func _untiled(rx0: float, rz0: float, rx1: float, rz1: float, lt: Dictionary) -> bool:
	for tj in range(floori(rz0 / t_size), floori(rz1 / t_size) + 1):
		for ti in range(floori(rx0 / t_size), floori(rx1 / t_size) + 1):
			if not _tile(ti, tj, lt).is_empty():
				return false
	return true


## the 128 m layer read straight between its posts
func _wide_flat(rx: float, rz: float) -> float:
	var fx := clampf((rx - w_x0) / w_cell, 0.0, w_nx - 1.001)
	var fz := clampf((rz - w_z0) / w_cell, 0.0, w_nz - 1.001)
	var i := int(fx)
	var j := int(fz)
	var tx := fx - i
	var tz := fz - j
	var o := (j * w_nx + i) * 2
	var a := float(wide_h.decode_u16(o))
	var b := float(wide_h.decode_u16(o + 2))
	var c := float(wide_h.decode_u16(o + w_nx * 2))
	var d := float(wide_h.decode_u16(o + w_nx * 2 + 2))
	return w_lo + ((a + (b - a) * tx) * (1.0 - tz) + (c + (d - c) * tx) * tz) * w_k


## the 16 m tiles, bilinear (region frame); NAN where no tile is baked
func _tile_bilinear(rx: float, rz: float, lt: Variant = null) -> float:
	var fx := rx / t_cell
	var fz := rz / t_cell
	var gi := floori(fx)
	var gj := floori(fz)
	var ti := floori(float(gi) / t_per)
	var tj := floori(float(gj) / t_per)
	var li := gi - ti * t_per
	var lj := gj - tj * t_per
	var t := _tile(ti, tj, lt)
	if t.is_empty():
		return NAN
	var hb: PackedByteArray = t["h"]
	var tx := fx - gi
	var tz := fz - gj
	var o := (lj * t_n + li) * 2
	var a := float(hb.decode_u16(o))
	var b := float(hb.decode_u16(o + 2))
	var c := float(hb.decode_u16(o + t_n * 2))
	var d := float(hb.decode_u16(o + t_n * 2 + 2))
	return h_lo + ((a + (b - a) * tx) * (1.0 - tz) + (c + (d - c) * tx) * tz) * h_k


## the 16 m tiles, Catmull-Rom (region frame); NAN where no tile is baked
func _tile_bicubic(rx: float, rz: float, lt: Variant = null) -> float:
	var fx := rx / t_cell
	var fz := rz / t_cell
	var gi := floori(fx)
	var gj := floori(fz)
	var tx := fx - gi
	var tz := fz - gj
	var wx0 := ((-tx + 2.0) * tx - 1.0) * tx * 0.5
	var wx1 := (((3.0 * tx - 5.0) * tx) * tx + 2.0) * 0.5
	var wx2 := ((-3.0 * tx + 4.0) * tx + 1.0) * tx * 0.5
	var wx3 := (tx - 1.0) * tx * tx * 0.5
	var wz0 := ((-tz + 2.0) * tz - 1.0) * tz * 0.5
	var wz1 := (((3.0 * tz - 5.0) * tz) * tz + 2.0) * 0.5
	var wz2 := ((-3.0 * tz + 4.0) * tz + 1.0) * tz * 0.5
	var wz3 := (tz - 1.0) * tz * tz * 0.5
	var ti := floori(float(gi) / t_per)
	var tj := floori(float(gj) / t_per)
	var li := gi - ti * t_per
	var lj := gj - tj * t_per
	var acc := 0.0
	if li >= 1 and li <= t_per - 2 and lj >= 1 and lj <= t_per - 2:
		var t := _tile(ti, tj, lt)
		if t.is_empty():
			return NAN
		# (the four rows written out: this is most of what a height costs)
		var hb: PackedByteArray = t["h"]
		var o := ((lj - 1) * t_n + li - 1) * 2
		var n2 := t_n * 2
		acc = wz0 * (wx0 * hb.decode_u16(o) + wx1 * hb.decode_u16(o + 2) + wx2 * hb.decode_u16(o + 4) + wx3 * hb.decode_u16(o + 6))
		o += n2
		acc += wz1 * (wx0 * hb.decode_u16(o) + wx1 * hb.decode_u16(o + 2) + wx2 * hb.decode_u16(o + 4) + wx3 * hb.decode_u16(o + 6))
		o += n2
		acc += wz2 * (wx0 * hb.decode_u16(o) + wx1 * hb.decode_u16(o + 2) + wx2 * hb.decode_u16(o + 4) + wx3 * hb.decode_u16(o + 6))
		o += n2
		acc += wz3 * (wx0 * hb.decode_u16(o) + wx1 * hb.decode_u16(o + 2) + wx2 * hb.decode_u16(o + 4) + wx3 * hb.decode_u16(o + 6))
		return h_lo + acc * h_k
	var wzs := [wz0, wz1, wz2, wz3]
	var wxs := [wx0, wx1, wx2, wx3]
	for r in range(4):
		var row2 := 0.0
		for q in range(4):
			var v := _hs(gi - 1 + q, gj - 1 + r, lt)
			if is_nan(v):
				return NAN
			row2 += float(wxs[q]) * v
		acc += float(wzs[r]) * row2
	return acc


## bake_ground.py's value noise (settlements/esper/tools/bake_ground.py vnoise: the same lattice hash, so the same field)
static func vnoise(x: float, z: float, seed: int) -> float:
	var ix := floori(x)
	var iz := floori(z)
	var fx := x - ix
	var fz := z - iz
	var sx := fx * fx * (3.0 - 2.0 * fx)
	var sz := fz * fz * (3.0 - 2.0 * fz)
	# (_vh at the four corners, written out: the lattice's two products made once)
	var hx := ix * 374761393 + seed * 2147483647
	var hz := iz * 668265263
	var v := (hx + hz) & 0xFFFFFFFF
	v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
	var a := float((v ^ (v >> 16)) & 0xFFFFFF) / 16777215.0
	v = (hx + 374761393 + hz) & 0xFFFFFFFF
	v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
	var b := float((v ^ (v >> 16)) & 0xFFFFFF) / 16777215.0
	v = (hx + hz + 668265263) & 0xFFFFFFFF
	v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
	var c := float((v ^ (v >> 16)) & 0xFFFFFF) / 16777215.0
	v = (hx + 374761393 + hz + 668265263) & 0xFFFFFFFF
	v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
	var d := float((v ^ (v >> 16)) & 0xFFFFFF) / 16777215.0
	return (a + (b - a) * sx) * (1.0 - sz) + (c + (d - c) * sx) * sz


static func _vh(a: int, b: int, seed: int) -> float:
	var v: int = (a * 374761393 + b * 668265263 + seed * 2147483647) & 0xFFFFFFFF
	v = ((v ^ (v >> 13)) * 1274126177) & 0xFFFFFFFF
	return float((v ^ (v >> 16)) & 0xFFFFFF) / 16777215.0


## the rubble the 16 m grid cannot hold: bake_ground.py rubble()'s finest octave (1.2 m over 50 m, its lattice turned 71 degrees)
static func detail(rx: float, rz: float) -> float:
	const C71 := 0.32556815445715676
	const S71 := 0.9455185755993167
	var x2 := rx * C71 - rz * S71
	var z2 := rx * S71 + rz * C71
	return 1.2 * (vnoise(x2 / 50.0, z2 / 50.0, SEED + 2) - 0.5)


## the region's own ground at a level (region frame), before the settlements' bakes
func _region_h(rx: float, rz: float, lv: int, lt: Variant = null) -> float:
	var cell: float = LEVEL_CELLS[lv]
	if cell <= 8.0:
		var h := _tile_bicubic(rx, rz, lt)
		if not is_nan(h):
			h += detail(rx, rz)
			return h if land_shape == null else h + float(land_shape.at(self, rx - off.x, rz - off.y, h, lv))
	elif cell <= 64.0:
		var h2 := _tile_bilinear(rx, rz, lt)
		if not is_nan(h2):
			return h2 if land_shape == null else h2 + float(land_shape.at(self, rx - off.x, rz - off.y, h2, lv))
	return _wide(rx, rz)


## the land's middle shapes laid on (krator/land_shape.gd make), or taken off (null)
func set_land_shape(sh: RefCounted) -> void:
	land_shape = sh
	if not chunks.is_empty():
		_invalidate_box(-INF, -INF, INF, INF)


## WHILE THE LAND IS LAID OUT: what looks for a place of its own on it (a tarn's hollow, a river's way on to water) looks at the bake's own
## ground. So it finds the place it has in stands.json, whatever the shapes are, and they are held off it there; with them on, two of Opal
## Valley's tarns and two rivers' ends went elsewhere (2026-12-25). yes: the shapes are off, until it is called with no
var _shape_kept: RefCounted = null
func laying_out(yes: bool) -> void:
	if yes and land_shape != null:
		_shape_kept = land_shape
		land_shape = null
	elif not yes and _shape_kept != null:
		land_shape = _shape_kept
		_shape_kept = null


## the settlements' bakes over the region's ground (scene frame): their weight and their height, where one is near
func _site_mix(x: float, z: float, h: float, lv: int) -> float:
	if LEVEL_CELLS[lv] > 64.0:
		return h
	for s_v: Variant in sites:
		var s: Dictionary = s_v
		if int(s["state"]) != 2:
			continue
		var dx: float = x - float(s["x"])
		var dz: float = z - float(s["z"])
		var half: float = s["half"]
		var cheb := maxf(absf(dx), absf(dz))
		if cheb >= half:
			continue
		var w := 1.0 - smoothstep(half - float(s["blend"]), half - 64.0, cheb)
		if w <= 0.0:
			continue
		var g: RefCounted = s["g"]
		var hs: float = g.call("height_at", dx, dz)
		return h + (hs - h) * w
	return h


## the ground at a level (scene frame): what a chunk of that level draws
func level_h(x: float, z: float, lv: int, lt: Variant = null, use_sites: bool = true) -> float:
	var h := _region_h(x + off.x, z + off.y, lv, lt)
	return _carve_h(x, z, _site_mix(x, z, h, lv) if use_sites else h, lv)


## a subclass's own cuts in the ground (scene frame): the height at (x, z) on level lv, given the bake's. Every height the
## ground gives (its chunks, its collision, height_at) passes through it, so whatever stands on the ground follows a cut.
## Called on the chunk workers: keep it pure. The base cuts only the road grade (a subclass applies it last too)
func _carve_h(x: float, z: float, h: float, _lv: int) -> float:
	return KRoadGrade.apply(road_grade, x, z, h) if not road_grade.is_empty() else h


## whether a box (scene frame) meets a cut: a chunk it does not reach skips the per-vertex call
func _carve_box(x0: float, z0: float, x1: float, z1: float) -> bool:
	return KRoadGrade.hits(road_grade, x0, z0, x1, z1)


## a subclass's cuts that go no farther out than ring lv: whether a box meets one, and whether one stands at a point (scene frame). The next
## ring draws its ground without them, and the geomorph's target there is that ground, not this ring's own
func _cuts_end(_lv: int, _x0: float, _z0: float, _x1: float, _z1: float) -> bool:
	return false


func _cut_ends_at(_x: float, _z: float) -> bool:
	return false


## apply the subclass's cuts to a chunk's bordered height grid H (nb = CN + 3, x0/z0 chunk origin). Subclasses may override
## to pre-filter which carves overlap the chunk's box once instead of testing every carve on every vertex.
func _carve_chunk_heights(H: PackedFloat32Array, x0: float, z0: float, cell: float, nb: int, lv: int) -> void:
	var nx := nb - 2
	for jj in range(-1, nx + 1):
		var zk := z0 + jj * cell
		var rok := (jj + 1) * nb + 1
		for ii in range(-1, nx + 1):
			H[rok + ii] = _carve_h(x0 + ii * cell, zk, H[rok + ii], lv)


## THE ROAD GRADE (krator/kroad_grade.gd, 2026-12-17): the ground levelled across a town's main ways, eased out past them.
## Set once (assigned whole: the chunk workers read it through _carve_h), before the ground under the ways is built or with
## the chunks it reaches rebuilt here. --no-road-grade leaves it off in the scenes that set one
var road_grade: Dictionary = {}


func set_road_grade(R: Dictionary) -> void:
	var old: Dictionary = road_grade
	road_grade = R
	for B: Dictionary in [old, R]:
		if not B.is_empty():
			var bx: Rect2 = B["box"]
			_invalidate_box(bx.position.x, bx.position.y, bx.end.x, bx.end.y)


## the nearest site (loaded) whose bake covers (x, z) with weight over a half: [site dict, dx, dz] or []
func _site_at(x: float, z: float) -> Array:
	for s_v: Variant in sites:
		var s: Dictionary = s_v
		if int(s["state"]) != 2:
			continue
		var dx: float = x - float(s["x"])
		var dz: float = z - float(s["z"])
		var half: float = s["half"]
		if maxf(absf(dx), absf(dz)) < half - float(s["blend"]) * 0.5:
			return [s, dx, dz]
	return []


# ------------------------------------------------------------------------------------------------- the sampler's calls
func height_at(x: float, z: float, lt: Variant = null) -> float:
	return level_h(x, z, 0, lt)


func far_at(x: float, z: float) -> float:
	return _wide(x + off.x, z + off.y)


func wet_at(x: float, z: float, lt: Variant = null, use_sites: bool = true) -> float:
	if use_sites:
		var sa := _site_at(x, z)
		if not sa.is_empty():
			return float((sa[0]["g"] as RefCounted).call("wet_at", sa[1], sa[2]))
	var rx := x + off.x
	var rz := z + off.y
	var gi := int(round(rx / tc_cell))
	var gj := int(round(rz / tc_cell))
	var ti := floori(float(gi) / tc_per)
	var tj := floori(float(gj) / tc_per)
	var t := _tile_clim(ti, tj, lt)
	if t.is_empty():
		return 0.0
	var wb: PackedByteArray = t["w"]
	return wb[(gj - tj * tc_per) * tc_n + (gi - ti * tc_per)] / 255.0


func crust_at(_x: float, _z: float) -> float:
	return 0.0


## the climate bytes at a point (region frame): [bytes, offset] of the finest grid that has them
func _clim_bytes(rx: float, rz: float, lt: Variant = null) -> Array:
	var gi := int(round(rx / tc_cell))
	var gj := int(round(rz / tc_cell))
	var ti := floori(float(gi) / tc_per)
	var tj := floori(float(gj) / tc_per)
	var t := _tile_clim(ti, tj, lt)
	if not t.is_empty():
		return [t["c"], ((gj - tj * tc_per) * tc_n + (gi - ti * tc_per)) * 10]
	var i := clampi(int(round((rx - w_x0) / wc_cell)), 0, wc_nx - 1)
	var j := clampi(int(round((rz - w_z0) / wc_cell)), 0, wc_nz - 1)
	return [wide_c, (j * wc_nx + i) * 10]


func clim_at(x: float, z: float) -> Vector3:
	var sa := _site_at(x, z)
	if not sa.is_empty():
		return (sa[0]["g"] as RefCounted).call("clim_at", sa[1], sa[2])
	var cb := _clim_bytes(x + off.x, z + off.y)
	var a: PackedByteArray = cb[0]
	var k: int = cb[1]
	return Vector3(a[k] * 16.0, a[k + 1] / 4.0 - 40.0, a[k + 2] / 255.0)


func bed_at(x: float, z: float) -> Vector2:
	var sa := _site_at(x, z)
	if not sa.is_empty():
		return (sa[0]["g"] as RefCounted).call("bed_at", sa[1], sa[2])
	var cb := _clim_bytes(x + off.x, z + off.y)
	var a: PackedByteArray = cb[0]
	var k: int = cb[1]
	return Vector2(a.decode_s16(k + 3) / 16000.0, a.decode_s16(k + 5) / 16000.0)


func rock_colour_at(x: float, z: float, cl: Vector3) -> Color:
	if cl.x < 0.0:
		return Color(0, 0, 0, 0)
	var sa := _site_at(x, z)
	if not sa.is_empty():
		return (sa[0]["g"] as RefCounted).call("rock_colour_at", sa[1], sa[2], cl)
	var cb := _clim_bytes(x + off.x, z + off.y)
	var a: PackedByteArray = cb[0]
	var k: int = cb[1]
	return Color(a[k + 7] / 255.0, a[k + 8] / 255.0, a[k + 9] / 255.0, 1.0)


func lake_at(x: float, z: float, lt: Variant = null, h_known: float = NAN) -> Dictionary:
	var sa := _site_at(x, z)
	if not sa.is_empty():
		var L0: Dictionary = (sa[0]["g"] as RefCounted).call("lake_at", sa[1], sa[2])
		if not L0.is_empty():
			var Ls := L0.duplicate()
			Ls["level"] = float(L0["level"])
			return Ls
		return {}
	var hk := int(floor(x / 2000.0)) * 100003 + int(floor(z / 2000.0))
	var lst: Variant = _lake_hash.get(hk)
	if lst == null:
		return {}
	var h_val := h_known
	for li_v: Variant in (lst as Array):
		var L: Dictionary = region_lakes[int(li_v)]
		var b: Array = L["box"]
		if x >= float(b[0]) and x <= float(b[2]) and z >= float(b[1]) and z <= float(b[3]):
			if is_nan(h_val):
				h_val = height_at(x, z, lt)
			if h_val < float(L["level"]):
				return L
	return {}


## a stream's drawn runs: its points [x, z, ground] in runs of 2 or more, broken where a settlement's own bake takes it (its own
## streams run there; not for an `own` stream) and where it lies under a lake's or a laguna's water (lake_at: {} on dry ground).
## The owner, 2026-12-14: the Ālph's ribbon ran over Lake Theodiga's surface, its line the bake's, drawn before the reservoir
## flooded it. The drawer's mouth extension joins a run's end to the shore. Pure of nodes: tests/xanadu_rivers_test.gd calls it
func stream_runs(S: Dictionary) -> Array:
	var own := bool(S.get("own", false))
	var runs: Array = []
	var line: Array = []
	# a width a knot where the river has its own (krator/xa_region_ground.gd river_widths), the line's 4th figure
	var pts_s: Array = S["pts"]
	var wq: Variant = S.get("wq")
	var has_wq := wq is PackedFloat32Array and (wq as PackedFloat32Array).size() == pts_s.size()
	for pi_s in pts_s.size():
		var p: Array = pts_s[pi_s]
		var x := float(p[0])
		var z := float(p[1])
		if (not own and (not _site_at(x, z).is_empty() or _stream_cut(x, z))) or not lake_at(x, z).is_empty():
			if line.size() >= 2:
				runs.append(line)
			line = []
			continue
		if has_wq:
			line.append([x, z, height_at(x, z), (wq as PackedFloat32Array)[pi_s]])
		else:
			line.append([x, z, height_at(x, z)])
	if line.size() >= 2:
		runs.append(line)
	return runs


## a sheer vertex's normal where the region knows the wall's face (pure: the chunk workers call it); `nrm` as it was elsewhere
func _wall_normal(_x: float, _z: float, nrm: Vector3) -> Vector3:
	return nrm


# ------------------------------------------------------------------------------------------------------------- the build
func build(terrain_root: Node3D, water_root: Node3D) -> void:
	mat_ground = _layers_material()
	if geomorph:
		mat_ground.set_shader_parameter("morph_on", 1.0)
	root = Node3D.new()
	root.name = "RegionGround"
	terrain_root.add_child(root)
	water_node = water_root
	_col_body = StaticBody3D.new()
	_col_body.name = "GroundCollision"
	terrain_root.add_child(_col_body)


## the settlements' own bakes near the eye, read on the main thread (each a few MB; once)
func _update_sites(cam_x: float, cam_z: float) -> void:
	for s_v: Variant in sites:
		var s: Dictionary = s_v
		if int(s["state"]) != 0:
			continue
		if Vector2(cam_x - float(s["x"]), cam_z - float(s["z"])).length() > SITE_LOAD_R:
			continue
		var g: RefCounted = EsperGroundScript.new()
		g.set("data_dir", str(s["dir"]))
		if bool(g.call("load_data")):
			s["g"] = g
			s["state"] = 2
			# its chunks drawn before it was read are stale: the ones over its blend zone are rebuilt
			_invalidate_box(float(s["x"]) - float(s["half"]), float(s["z"]) - float(s["half"]), float(s["x"]) + float(s["half"]), float(s["z"]) + float(s["half"]))
			# its own lagunas and streams, in the scene's frame (drawn round the eye with the region's)
			var gm: Dictionary = g.get("meta")
			var sx: float = s["x"]
			var sz: float = s["z"]
			for L_v: Variant in (gm.get("lakes", []) as Array):
				var L: Dictionary = (L_v as Dictionary).duplicate()
				var b: Array = L["box"]
				L["box"] = [float(b[0]) + sx, float(b[1]) + sz, float(b[2]) + sx, float(b[3]) + sz]
				# (a station's lakes may carry only their box: Erehwon's)
				L["x"] = float(L.get("x", (float(b[0]) + float(b[2])) * 0.5)) + sx
				L["z"] = float(L.get("z", (float(b[1]) + float(b[3])) * 0.5)) + sz
				L["own"] = true
				L["id"] = "%s.%s" % [s["site"], str(L.get("id", "laguna"))]
				region_lakes.append(L)
			for S_v: Variant in (gm.get("streams_lines", []) as Array):
				var S: Dictionary = S_v
				var pts: Array = []
				var bx := [INF, INF, -INF, -INF]
				for p_v: Variant in (S["pts"] as Array):
					var p: Array = p_v
					var px := float(p[0]) + sx
					var pz := float(p[1]) + sz
					pts.append([px, pz])
					bx = [minf(bx[0], px), minf(bx[1], pz), maxf(bx[2], px), maxf(bx[3], pz)]
				region_streams.append({"id": "%s.%s" % [s["site"], str(S.get("id", "stream"))], "w": float(S.get("w", 2.0)),
					"name": str(S.get("name", "")), "pts": pts, "box": bx, "own": true})
			_last_water = Vector2(INF, INF)
		else:
			s["state"] = 3
		stats["sites_loaded"] = int(stats.get("sites_loaded", 0)) + (1 if int(s["state"]) == 2 else 0)


## where a region's stream stops for a subclass's own water (xa_region_ground: Theodiga's canyon); none here
func _stream_cut(_x: float, _z: float) -> bool:
	return false


func _invalidate_box(x0: float, z0: float, x1: float, z1: float) -> void:
	for k_v: Variant in chunks.keys():
		var c: Dictionary = chunks[k_v]
		var lv: int = c["lv"]
		if LEVEL_CELLS[lv] > 64.0 or int(c["state"]) != 1:
			continue
		var cm := chunk_m(lv)
		var cx0: float = float(c["i"]) * cm
		var cz0: float = float(c["j"]) * cm
		if cx0 > x1 or cx0 + cm < x0 or cz0 > z1 or cz0 + cm < z0:
			continue
		c["stale"] = true


## the rings round the eye: which chunks are wanted, the builds queued nearest first, the drawn ones shown or hidden; the walker's
## collision round `walk_at` (the camera's ground when none is given)
func update(cam: Vector3, walk_at: Vector3 = Vector3(INF, 0.0, 0.0)) -> void:
	_drain_results()
	_poll_collision()
	_collision_extras_step()
	if root == null:
		return
	_update_sites(cam.x, cam.z)
	if Vector2(cam.x - _last_cam.x, cam.z - _last_cam.z).length() > 24.0 or _queue.is_empty() and _queue_wide.is_empty() and _tasks == 0 and not ready_once:
		_last_cam = cam
		_plan(cam)
	_kick()
	_update_collision(cam if walk_at.x == INF else walk_at)
	_update_water(cam)
	_evict_tiles(cam)


## the tiles far from the eye let go (a tile is 4.6 MB; the rings that read them reach 16 km): a worker still holding one
## keeps it alive until its chunk is done
func _evict_tiles(cam: Vector3) -> void:
	if Engine.get_process_frames() % 120 != 0:
		return
	var rx := cam.x + off.x
	var rz := cam.z + off.y
	_tmutex.lock()
	for k_v: Variant in _tiles.keys():
		var k: int = k_v
		var ti := int(k / 8192) - 4096
		var tj := (k % 8192) - 4096
		var cx := (ti + 0.5) * t_size
		var cz := (tj + 0.5) * t_size
		if maxf(absf(cx - rx), absf(cz - rz)) > 44000.0:
			_tiles.erase(k)
			_tiles_clim.erase(k)
	stats["tiles_loaded"] = _tiles.size()
	_tmutex.unlock()


func _plan(cam: Vector3) -> void:
	if shore_band:
		_shore_index()
	var cp := Vector2(cam.x, cam.z)
	_rings.clear()
	for lv in range(LEVEL_CELLS.size()):
		var pm := chunk_m(lv) * 2.0      # the parent's chunk
		var ctr := Vector2(round(cp.x / pm) * pm, round(cp.y / pm) * pm)
		_rings.append([ctr, 2.0 * pm])
	_want.clear()
	var add: Array = []
	for lv in range(LEVEL_CELLS.size()):
		var cm := chunk_m(lv)
		var ctr: Vector2 = _rings[lv][0]
		var E: float = _rings[lv][1]
		var i0 := int(round((ctr.x - E) / cm))
		var i1 := int(round((ctr.x + E) / cm))
		var j0 := int(round((ctr.y - E) / cm))
		var j1 := int(round((ctr.y + E) / cm))
		var hole := Rect2()
		if lv > 0:
			var fc: Vector2 = _rings[lv - 1][0]
			var fE: float = _rings[lv - 1][1]
			hole = Rect2(fc.x - fE, fc.y - fE, 2.0 * fE, 2.0 * fE)
		for j in range(j0, j1):
			for i in range(i0, i1):
				if lv > 0:
					var cx := i * cm + cm * 0.5
					var cz := j * cm + cm * 0.5
					if hole.has_point(Vector2(cx, cz)):
						continue
				var k := _key(lv, i, j)
				_want[k] = true
				var c: Variant = chunks.get(k)
				if c == null or bool((c as Dictionary).get("stale", false)) and int((c as Dictionary)["state"]) == 1:
					if c == null:
						chunks[k] = {"node": null, "lv": lv, "i": i, "j": j, "state": 0}
					else:
						(c as Dictionary)["stale"] = false
						(c as Dictionary)["state"] = 0
					var d := Vector2(i * cm + cm * 0.5 - cp.x, j * cm + cm * 0.5 - cp.y).length() / cm
					add.append([float(lv) * 0.25 + d * 0.2 + float(lv), k])
	add.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	for a_v: Variant in add:
		var ak: int = (a_v as Array)[1]
		if int((chunks[ak] as Dictionary)["lv"]) >= FALLBACK_LV:
			_queue_wide.append(ak)
		else:
			_queue.append(ak)
	_plan_fallback(cp)
	_visibility()


## the fallback (the owner, 2026-12-04: "far terrain loads a second or two before medium-far terrain and leaves hollow spots"):
## levels 0 to 4 read the 16 m tiles and come slowly, levels 5 up the wide layer and come at once, so after a jump (or the
## first frame) the mid rings were holes until their tiles were read. The level-5 chunks under ring 4's square are built first
## (cheap), and each stays drawn, a little lower, until every finer chunk over its area is (_area_drawn, checked to level 0)
func _plan_fallback(cp: Vector2) -> void:
	_fallback.clear()
	if not fallback_on:
		return
	var cm := chunk_m(FALLBACK_LV)
	var box: Rect2 = _ring_box(FALLBACK_LV - 1)
	var fb_add: Array = []
	for j in range(int(round(box.position.y / cm)), int(round(box.end.y / cm))):
		for i in range(int(round(box.position.x / cm)), int(round(box.end.x / cm))):
			var k := _key(FALLBACK_LV, i, j)
			if _want.has(k):
				continue
			var c: Variant = chunks.get(k)
			if c != null:
				_fallback[k] = true           # built, or on its way: kept while _visibility says its area needs it
				continue
			if _area_drawn(FALLBACK_LV, i, j):
				continue
			_fallback[k] = true
			chunks[k] = {"node": null, "lv": FALLBACK_LV, "i": i, "j": j, "state": 0}
			var d := Vector2(i * cm + cm * 0.5 - cp.x, j * cm + cm * 0.5 - cp.y).length()
			fb_add.append([d, k])
	fb_add.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	for a_v: Variant in fb_add:
		_queue_wide.push_front((a_v as Array)[1])   # farthest pushed first, so the nearest builds first


## a ring's chunks' material (the ground's; krator/xa_region_ground.gd gives the far rings a lighter build under --far-lite)
func _chunk_material(_lv: int) -> Material:
	return mat_ground


## SKYLIGHT HOLES (optional; empty by default = zero impact on every other region).
## Each entry is Vector3(scene_x, scene_z, radius_m). Visual: per-chunk cloned ShaderMaterial ONLY for chunks
## overlapping a hole circle (es_ground.gdshader skylight_hole_count/skylight_holes). Collision: rectangular
## sub-HeightMapShape3D splitting omitting hole cells (zero NaN warnings, zero ConcavePolygonShape3D).
var skylight_holes: Array = []
var _hole_mats: Dictionary = {}
var keep_arrays := false             # the 4 m chunks' arrays stay with them (chunks[k]["arr"]): krator/near_ground.gd copies the land it draws from them
var _hole_sync_on := false


func set_skylight_holes(holes: Array) -> void:
	skylight_holes = holes.duplicate()
	_hole_mats.clear()
	if not skylight_holes.is_empty() and not _hole_sync_on:
		_hole_sync_on = true
		RenderingServer.frame_pre_draw.connect(_sync_hole_mats)
	for h_v: Variant in skylight_holes:
		var h: Vector3 = h_v
		_invalidate_box(h.x - h.z - 16.0, h.y - h.z - 16.0, h.x + h.z + 16.0, h.y + h.z + 16.0)
		_refresh_hole_mats_box(h.x - h.z - 16.0, h.y - h.z - 16.0, h.x + h.z + 16.0, h.y + h.z + 16.0)


func _holes_for_box(x0: float, z0: float, x1: float, z1: float) -> Array:
	var out: Array = []
	if skylight_holes.is_empty():
		return out
	for h_v: Variant in skylight_holes:
		var h: Vector3 = h_v
		if h.z <= 0.0:
			continue
		if h.x + h.z >= x0 and h.x - h.z <= x1 and h.y + h.z >= z0 and h.y - h.z <= z1:
			out.append(h)
			if out.size() >= 32:
				break
	return out


func _hole_material_for(key: int, lv: int, i: int, j: int, base_mat: Material) -> Material:
	if lv >= 2 or skylight_holes.is_empty() or not (base_mat is ShaderMaterial):
		return base_mat
	var cm := chunk_m(lv)
	var x0 := float(i) * cm
	var z0 := float(j) * cm
	var hs := _holes_for_box(x0, z0, x0 + cm, z0 + cm)
	if hs.is_empty():
		if _hole_mats.has(key):
			_hole_mats.erase(key)
		return base_mat
	if _hole_mats.has(key) and (_hole_mats[key] as Dictionary).get("base") == base_mat:
		return (_hole_mats[key] as Dictionary)["mat"] as Material
	var m := (base_mat as ShaderMaterial).duplicate() as ShaderMaterial
	var arr: Array[Vector3] = []
	for h_v: Variant in hs:
		arr.append(h_v as Vector3)
	while arr.size() < 32:
		arr.append(Vector3.ZERO)
	m.set_shader_parameter("skylight_hole_count", hs.size())
	m.set_shader_parameter("skylight_holes", arr)
	_hole_mats[key] = {"mat": m, "base": base_mat}
	return m


func _sync_hole_mats() -> void:
	if _hole_mats.is_empty() or mat_ground == null:
		return
	for k_v: Variant in _hole_mats.keys():
		if not chunks.has(k_v):
			_hole_mats.erase(k_v)
			continue
		var e: Dictionary = _hole_mats[k_v]
		var m := e["mat"] as ShaderMaterial
		if m == null:
			continue
		var b := e.get("base") as ShaderMaterial
		if b == null:
			b = mat_ground
		for pn: String in ["noise_off", "sun_w", "temp_overlay", "temp_shift", "far_lite_d", "perf_off", "ng_sink"]:
			var val: Variant = b.get_shader_parameter(pn)
			if val != null:
				m.set_shader_parameter(pn, val)


func _refresh_hole_mats_box(x0: float, z0: float, x1: float, z1: float) -> void:
	for k_v: Variant in chunks.keys():
		var c: Dictionary = chunks[k_v]
		var cm := chunk_m(int(c["lv"]))
		var cx0 := float(c["i"]) * cm
		var cz0 := float(c["j"]) * cm
		if cx0 + cm >= x0 and cx0 <= x1 and cz0 + cm >= z0 and cz0 <= z1:
			var mi: MeshInstance3D = c.get("node") as MeshInstance3D
			if mi != null:
				mi.material_override = _hole_material_for(int(k_v), int(c["lv"]), int(c["i"]), int(c["j"]), _chunk_material(int(c["lv"])))


## ring lv's square (its chunks, and the finer rings' inside it)
func _ring_box(lv: int) -> Rect2:
	var c: Vector2 = _rings[lv][0]
	var e: float = _rings[lv][1]
	return Rect2(c.x - e, c.y - e, 2.0 * e, 2.0 * e)


## is the area of chunk (lv, i, j) drawn by finer chunks? Each of its four children is drawn if the rings want it, or, if it is in
## the finer ring's square, its own area is drawn, down to level 0. A child outside every finer ring is nobody's to draw (true)
func _area_drawn(lv: int, i: int, j: int) -> bool:
	if lv == 0:
		return true
	var cm := chunk_m(lv - 1)
	for dj in range(2):
		for di in range(2):
			var ci := i * 2 + di
			var cj := j * 2 + dj
			var ck := _key(lv - 1, ci, cj)
			if _want.has(ck):
				var cc: Variant = chunks.get(ck)
				if cc == null or (cc as Dictionary)["node"] == null:
					return false
			elif lv - 1 > 0 and _ring_box(lv - 2).has_point(Vector2(ci * cm + cm * 0.5, cj * cm + cm * 0.5)):
				if not _area_drawn(lv - 1, ci, cj):
					return false
	return true


## a drawn chunk is shown while wanted; one not wanted any more stays until what replaces it is drawn, then goes
func _visibility() -> void:
	var drop: Array = []
	for k_v: Variant in chunks.keys():
		var k: int = k_v
		var c: Dictionary = chunks[k]
		var node: MeshInstance3D = c["node"]
		var lv: int = c["lv"]
		if _want.has(k):
			if node != null:
				node.visible = true
			continue
		# not wanted: either under the finer ring (shown until every finer chunk over its area is drawn, to level 0: a fallback
		# chunk is one of these) or out past its ring
		var i: int = c["i"]
		var j: int = c["j"]
		if lv > 0:
			var cm := chunk_m(lv)
			if _ring_box(lv - 1).has_point(Vector2(i * cm + cm * 0.5, j * cm + cm * 0.5)):
				var drawn := _area_drawn(lv, i, j)
				if node != null:
					node.visible = not drawn
				if drawn:
					drop.append(k)
				elif not _fallback.has(k) and node == null:
					drop.append(k)            # queued once, not drawn, and nobody's fallback now: let it go
				continue
		# out past its ring: kept while its parent is not yet drawn
		if lv + 1 < LEVEL_CELLS.size():
			var pk := _key(lv + 1, floori(float(i) / 2.0), floori(float(j) / 2.0))
			var pc: Variant = chunks.get(pk)
			if _want.has(pk) and (pc == null or int((pc as Dictionary)["state"]) != 1 or (pc as Dictionary)["node"] == null):
				if node != null:
					node.visible = true
				continue
		drop.append(k)
	for k2_v: Variant in drop:
		var c2: Dictionary = chunks[k2_v]
		if int(c2["state"]) == 0:
			continue                      # a build in flight: it lands, then goes next pass
		var n2: MeshInstance3D = c2["node"]
		if n2 != null:
			n2.queue_free()
		chunks.erase(k2_v)
		_fallback.erase(k2_v)


func _kick() -> void:
	var cap := maxi(MAX_TASKS, OS.get_processor_count() - 2) if settling_blocking else MAX_TASKS
	var wide_cap := cap if (settling_blocking and settle_max_tile_lv >= 0) else (maxi(WIDE_TASKS, cap / 2) if settling_blocking else WIDE_TASKS)
	while _tasks < cap:
		var k := -1
		var q_idx := -1
		if settle_max_tile_lv >= 0:
			for qi in _queue.size():
				var qk: int = _queue[qi]
				var qc: Variant = chunks.get(qk)
				if qc != null and int((qc as Dictionary)["lv"]) <= settle_max_tile_lv:
					q_idx = qi
					break
		elif not _queue.is_empty():
			q_idx = 0
		if not _queue_wide.is_empty() and (_tasks_wide < wide_cap or q_idx < 0):
			k = _queue_wide.pop_front()
		elif q_idx >= 0:
			k = _queue[q_idx]
			_queue.remove_at(q_idx)
		else:
			break
		var c: Variant = chunks.get(k)
		if c == null or not _want.has(k) and not _fallback.has(k):
			if c != null and int((c as Dictionary)["state"]) == 0 and (c as Dictionary)["node"] == null:
				chunks.erase(k)
			continue
		_tasks += 1
		var lv: int = (c as Dictionary)["lv"]
		if lv >= FALLBACK_LV:
			_tasks_wide += 1
		var i: int = (c as Dictionary)["i"]
		var j: int = (c as Dictionary)["j"]
		WorkerThreadPool.add_task(_build_chunk_task.bind(k, lv, i, j, chunk_cache), true, "eh ground chunk")


func _build_chunk_task(k: int, lv: int, i: int, j: int, cdir := "") -> void:
	var t0 := Time.get_ticks_usec()
	var arr: Array = _cached_chunk(cdir, lv, i, j) if cdir != "" else []
	if arr.is_empty():
		arr = _chunk_arrays(lv, i, j)
		# (written only while its settle is open: a build that outlives it may have read a carve laid since)
		if cdir != "" and cdir == chunk_cache:
			_save_chunk(cdir, lv, i, j, arr)
	elif cache_verify:
		# KRATOR_XA_CACHE_VERIFY=1: a chunk read from the cache is built too and the two compared array by array (the proof
		# that a cached ground is the computed one; it costs the build the cache saves)
		var fresh := _chunk_arrays(lv, i, j)
		var same := fresh.size() == arr.size()
		for q in range(mini(fresh.size(), arr.size())):
			if same and var_to_bytes(fresh[q]) != var_to_bytes(arr[q]):
				same = false
		_cache_count("verify_ok" if same else "verify_bad")
	_rmutex.lock()
	_results.append([k, arr, lv])
	stats["chunk_us"] = int(stats.get("chunk_us", 0)) + (Time.get_ticks_usec() - t0)
	_rmutex.unlock()


# ------------------------------------------------------------------------------------------------ THE CHUNK CACHE (2026-12-17)
# The first view's rings are minutes of chunk builds (Xanadu's drawn world: 100 s of its 122 s load), and they come out the same
# every launch: a chunk's arrays are a function of (lv, i, j) and the ground's state (the bake, every carve laid on it, the
# switches). Between cache_begin() and cache_end() (the scene brackets its first settle, after every carve is laid) a chunk is
# read from disk when an entry for this state has it, and written when built. The state is hashed once, at cache_begin(), from
# this object's variables (krator/kbuild_cache.gd state_hash: the streaming's own bookkeeping skipped, CACHE_SKIP), the bake's
# folder (sizes and times), the scripts' text, the command line and the switches. Outside the bracket nothing is read or
# written: a carve laid later (a town mounted as the eye comes near) invalidates and rebuilds its chunks as before.
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const CACHE_KEEP := 3                 # the newest states' folders kept (a start elsewhere, a switch, the last version)
## variables that are the stream's bookkeeping, the eye's, the scene's nodes or timings: not what a chunk is built from
const CACHE_SKIP := ["chunks", "_results", "_rmutex", "_tasks", "_queue", "_queue_wide", "_tasks_wide", "_want", "_fallback",
	"fallback_on", "_rings", "_last_cam", "_tiles", "_tiles_clim", "_tmutex", "_sites_mutex", "root", "water_node", "_lake_nodes",
	"_stream_nodes", "ready_once", "stats", "mat_ground", "lakes", "chunk_cache", "chunk_cache_stats", "chunk_cache_key",
	"_last_water", "_water_todo", "water_nearest", "far_img", "_shore_lakes", "_shore_n", "cache_verify",   # (the shore band: an index of region_lakes, built when first asked)
	"_hole_mats", "_hole_sync_on", "settling_blocking", "settle_max_tile_lv", "_close_cache_when_settled"]   # (the skylight holes' per-chunk materials and their sync: the chunks' materials, never their arrays)
const CACHE_SKIP_PREFIX := ["_col", "_rock_col"]
var chunk_cache := ""                 # the open entry's folder (cache_begin), "" when closed
var chunk_cache_key := ""
var chunk_cache_stats := {"hit": 0, "miss": 0, "saved": 0, "bad": 0, "read_us": 0, "key_ms": 0, "verify_ok": 0, "verify_bad": 0}
var cache_verify := OS.get_environment("KRATOR_XA_CACHE_VERIFY") == "1"
var _close_cache_when_settled := false


## the variables a subclass adds that are bookkeeping too (krator/xa_region_ground.gd: the origin, the far rings' sync)
func _cache_skip() -> Array:
	return CACHE_SKIP


func _cache_skip_prefix() -> Array:
	return CACHE_SKIP_PREFIX


## transitive script & shader closure for this ground instance and any attached helper objects (land_ways, land_shape, twins)
func _cache_scripts() -> Array:
	var scripts := {}
	KBuildCache.object_scripts(self, scripts, 3)
	return Array(KBuildCache.closure_files(scripts.keys()))


## open the chunk cache for the ground as it stands (name: the scene's, parts: what else the scene's chunks depend on).
## Off when KBuildCache is off (KRATOR_XA_CACHE=0; headless unless =1)
func cache_begin(name: String, parts: Array = []) -> void:
	chunk_cache = ""
	if not KBuildCache.enabled():
		return
	var t0 := Time.get_ticks_msec()
	var per := {}
	var scripts := {}
	var st := KBuildCache.state_hash(self, _cache_skip(), CACHE_SKIP_PREFIX, 3, per, scripts)
	var p2: Array = parts.duplicate()
	p2.append_array([st, KBuildCache.dir_stat(idx_dir), idx_dir])
	chunk_cache_key = KBuildCache.key(p2, scripts.keys())
	chunk_cache = KBuildCache.root().path_join("%s-ground/%s" % [name, chunk_cache_key])
	DirAccess.make_dir_recursive_absolute(chunk_cache)
	var stamp := FileAccess.open(chunk_cache.path_join("used"), FileAccess.WRITE)
	if stamp != null:
		stamp.store_string(Time.get_datetime_string_from_system())
		stamp.close()
	# the last state's per-variable hashes beside this one's: a miss names what moved (stats "moved")
	var prev_p := KBuildCache.root().path_join("%s-ground/state.json" % name)
	var prev: Variant = JSON.parse_string(FileAccess.get_file_as_string(prev_p)) if FileAccess.file_exists(prev_p) else null
	var moved: Array = []
	if prev is Dictionary and str((prev as Dictionary).get("key", "")) != chunk_cache_key:
		var pp: Dictionary = (prev as Dictionary).get("props", {})
		for nm: String in per.keys():
			if str(pp.get(nm, "")) != str(per[nm]):
				moved.append(nm)
	chunk_cache_stats["moved"] = moved
	var f := FileAccess.open(prev_p, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"key": chunk_cache_key, "props": per}))
		f.close()
	_cache_prune(KBuildCache.root().path_join("%s-ground" % name))
	chunk_cache_stats["key_ms"] = Time.get_ticks_msec() - t0


func cache_end() -> void:
	chunk_cache = ""


func _cache_prune(dir: String) -> void:
	var da := DirAccess.open(dir)
	if da == null:
		return
	var ds: Array = []
	for d: String in da.get_directories():
		ds.append([_dir_time(dir.path_join(d)), d])
	ds.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	for q in range(CACHE_KEEP, ds.size()):
		var sub := dir.path_join(str(ds[q][1]))
		if sub == chunk_cache:
			continue
		var sd := DirAccess.open(sub)
		if sd != null:
			for fl: String in sd.get_files():
				sd.remove(fl)
		DirAccess.remove_absolute(sub)


## a state folder's last use (its stamp, written by cache_begin)
static func _dir_time(d: String) -> int:
	var stamp := d.path_join("used")
	return FileAccess.get_modified_time(stamp) if FileAccess.file_exists(stamp) else 0


static func _chunk_file(cdir: String, lv: int, i: int, j: int) -> String:
	return cdir.path_join("%d_%d_%d.bin" % [lv, i, j])


func _cached_chunk(cdir: String, lv: int, i: int, j: int) -> Array:
	var t0 := Time.get_ticks_usec()
	var p := _chunk_file(cdir, lv, i, j)
	if not FileAccess.file_exists(p):
		_cache_count("miss")
		# the first misses named (lv:i:j), for a warm launch that still builds some (2026-12-21: 12 of 464, 48 s of its settle)
		_rmutex.lock()
		var mk: Array = chunk_cache_stats.get_or_add("miss_keys", [])
		if mk.size() < 32:
			mk.append("%d:%d:%d" % [lv, i, j])
		_rmutex.unlock()
		return []
	var f := FileAccess.open_compressed(p, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	var v: Variant = f.get_var() if f != null else null
	if f != null:
		f.close()
	if not (v is Array) or (v as Array).size() != Mesh.ARRAY_MAX or not ((v as Array)[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		_cache_count("bad")
		return []
	_cache_count("hit")
	_rmutex.lock()
	chunk_cache_stats["read_us"] = int(chunk_cache_stats["read_us"]) + (Time.get_ticks_usec() - t0)
	_rmutex.unlock()
	return v


func _save_chunk(cdir: String, lv: int, i: int, j: int, arr: Array) -> void:
	var p := _chunk_file(cdir, lv, i, j)
	var tmp := "%s.tmp-%d" % [p, OS.get_thread_caller_id()]
	var f := FileAccess.open_compressed(tmp, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return
	f.store_var(arr)
	f.close()
	DirAccess.remove_absolute(p)
	DirAccess.rename_absolute(tmp, p)
	_cache_count("saved")


func _cache_count(k: String) -> void:
	_rmutex.lock()
	chunk_cache_stats[k] = int(chunk_cache_stats[k]) + 1
	_rmutex.unlock()


func _drain_results() -> void:
	_rmutex.lock()
	var take: Array = []
	var n := _results.size() if settling_blocking else mini(_results.size(), UPLOADS_PER_FRAME)
	for q in range(n):
		take.append(_results[q])
	_results = _results.slice(n)
	_rmutex.unlock()
	if take.is_empty():
		return
	for r_v: Variant in take:
		var r: Array = r_v
		_tasks -= 1
		if int(r[2]) >= FALLBACK_LV:
			_tasks_wide -= 1
		var k: int = r[0]
		var c: Variant = chunks.get(k)
		if c == null:
			continue
		var arr: Array = r[1]
		var lv: int = (c as Dictionary)["lv"]
		var old: MeshInstance3D = (c as Dictionary)["node"]
		if old != null:
			old.queue_free()
		var m := ArrayMesh.new()
		var fl: int = _custom_flags(true)
		if arr[Mesh.ARRAY_CUSTOM2] != null:
			fl |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
		if arr[Mesh.ARRAY_CUSTOM3] != null:
			fl |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fl)
		var mi := MeshInstance3D.new()
		mi.name = "L%d_%d_%d" % [lv, int((c as Dictionary)["i"]), int((c as Dictionary)["j"])]
		mi.mesh = m
		mi.material_override = _hole_material_for(k, lv, int((c as Dictionary)["i"]), int((c as Dictionary)["j"]), _chunk_material(lv))
		var cm := chunk_m(lv)
		mi.position = Vector3(float((c as Dictionary)["i"]) * cm, level_drop(lv), float((c as Dictionary)["j"]) * cm)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if lv <= 1 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
		(c as Dictionary)["node"] = mi
		(c as Dictionary)["state"] = 1
		if keep_arrays and lv == 0:
			(c as Dictionary)["arr"] = arr
		stats["ground_tris"] = int(stats.get("ground_tris", 0)) + int((arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3)
	stats["ground_chunks"] = chunks.size()
	var done_now := _queue.is_empty() and _queue_wide.is_empty() and _tasks == 0
	if not settling_blocking or done_now:
		_visibility()
	if not ready_once and done_now:
		ready_once = true
		if _close_cache_when_settled:
			_close_cache_when_settled = false
			cache_end()


## a chunk's heights (with their one-cell border) the fast way, where no settlement reaches it and the tiles cover it: the 16 m
## samples it needs read once into a local grid, then (levels 0 and 1) a separable Catmull-Rom and the rubble's noise inline,
## or (levels 2 to 4) the samples themselves. Empty where a tile is missing (the slow way falls back to the wide layer)
func _heights_fast(lv: int, x0: float, z0: float, lt: Dictionary) -> PackedFloat32Array:
	var cell: float = LEVEL_CELLS[lv]
	var nb := CN + 3
	var out := PackedFloat32Array()
	var rx0 := x0 + off.x - cell
	var rz0 := z0 + off.y - cell
	if cell >= 16.0:
		var step := int(round(cell / t_cell))
		var gi0 := int(round(rx0 / t_cell))
		var gj0 := int(round(rz0 / t_cell))
		if absf(gi0 * t_cell - rx0) > 0.01 or absf(gj0 * t_cell - rz0) > 0.01:
			return _heights_between(cell, rx0, rz0, lt)
		out.resize(nb * nb)
		for jj in range(nb):
			var gj := gj0 + jj * step
			var tj := floori(float(gj) / t_per)
			var lj := gj - tj * t_per
			var ti_last := -999999
			var hb := PackedByteArray()
			for ii in range(nb):
				var gi := gi0 + ii * step
				var ti := floori(float(gi) / t_per)
				if ti != ti_last:
					var t := _tile(ti, tj, lt)
					if t.is_empty():
						return PackedFloat32Array()
					hb = t["h"]
					ti_last = ti
				out[jj * nb + ii] = h_lo + hb.decode_u16((lj * t_n + gi - ti * t_per) * 2) * h_k
		return out
	# levels 0 and 1: the local 16 m grid under the chunk (+2 samples round for the cubic)
	var fx0 := rx0 / t_cell
	var fz0 := rz0 / t_cell
	var span := (nb - 1) * cell / t_cell
	var gi_a := floori(fx0) - 1
	var gj_a := floori(fz0) - 1
	var gi_b := floori(fx0 + span) + 2
	var gj_b := floori(fz0 + span) + 2
	var gw := gi_b - gi_a + 1
	var gh := gj_b - gj_a + 1
	var G := PackedFloat32Array()
	G.resize(gw * gh)
	for gj in range(gj_a, gj_b + 1):
		var tj := floori(float(gj) / t_per)
		var lj := gj - tj * t_per
		var ti_last := -999999
		var hb := PackedByteArray()
		var ro := (gj - gj_a) * gw
		for gi in range(gi_a, gi_b + 1):
			var ti := floori(float(gi) / t_per)
			if ti != ti_last:
				var t := _tile(ti, tj, lt)
				if t.is_empty():
					return PackedFloat32Array()
				hb = t["h"]
				ti_last = ti
			G[ro + gi - gi_a] = hb.decode_u16((lj * t_n + gi - ti * t_per) * 2)
	# the cubic's weights a column and a row
	var ci_i := PackedInt32Array()
	var cw := PackedFloat32Array()
	ci_i.resize(nb)
	cw.resize(nb * 4)
	for ii in range(nb):
		var fx := fx0 + ii * cell / t_cell
		var gi := floori(fx)
		var tx := fx - gi
		ci_i[ii] = gi - 1 - gi_a
		cw[ii * 4] = ((-tx + 2.0) * tx - 1.0) * tx * 0.5
		cw[ii * 4 + 1] = (((3.0 * tx - 5.0) * tx) * tx + 2.0) * 0.5
		cw[ii * 4 + 2] = ((-3.0 * tx + 4.0) * tx + 1.0) * tx * 0.5
		cw[ii * 4 + 3] = (tx - 1.0) * tx * tx * 0.5
	# the horizontal pass over every grid row, then the vertical pass a vertex
	var R := PackedFloat32Array()
	R.resize(gh * nb)
	for r in range(gh):
		var gro := r * gw
		var rro := r * nb
		for ii in range(nb):
			var b := gro + ci_i[ii]
			var w4 := ii * 4
			R[rro + ii] = cw[w4] * G[b] + cw[w4 + 1] * G[b + 1] + cw[w4 + 2] * G[b + 2] + cw[w4 + 3] * G[b + 3]
	out.resize(nb * nb)
	const C71 := 0.32556815445715676
	const S71 := 0.9455185755993167
	var seed_k := (SEED + 2) * 2147483647
	for jj in range(nb):
		var fz := fz0 + jj * cell / t_cell
		var gj := floori(fz)
		var tz := fz - gj
		var w0 := ((-tz + 2.0) * tz - 1.0) * tz * 0.5
		var w1 := (((3.0 * tz - 5.0) * tz) * tz + 2.0) * 0.5
		var w2 := ((-3.0 * tz + 4.0) * tz + 1.0) * tz * 0.5
		var w3 := (tz - 1.0) * tz * tz * 0.5
		var r0 := (gj - 1 - gj_a) * nb
		var rz := rz0 + jj * cell
		for ii in range(nb):
			var hv := h_lo + (w0 * R[r0 + ii] + w1 * R[r0 + nb + ii] + w2 * R[r0 + 2 * nb + ii] + w3 * R[r0 + 3 * nb + ii]) * h_k
			# the rubble's finest octave (detail(), inline — bit-identical to _vh/vnoise)
			var rx := rx0 + ii * cell
			var x2 := (rx * C71 - rz * S71) / 50.0
			var z2 := (rx * S71 + rz * C71) / 50.0
			var ix := floori(x2)
			var iz := floori(z2)
			var ffx := x2 - ix
			var ffz := z2 - iz
			var sx := ffx * ffx * (3.0 - 2.0 * ffx)
			var sz := ffz * ffz * (3.0 - 2.0 * ffz)
			var hx := ix * 374761393 + seed_k
			var hz := iz * 668265263
			var vv := (hx + hz) & 0xFFFFFFFF
			vv = ((vv ^ (vv >> 13)) * 1274126177) & 0xFFFFFFFF
			var na := float((vv ^ (vv >> 16)) & 0xFFFFFF) / 16777215.0
			vv = (hx + 374761393 + hz) & 0xFFFFFFFF
			vv = ((vv ^ (vv >> 13)) * 1274126177) & 0xFFFFFFFF
			var nb_ := float((vv ^ (vv >> 16)) & 0xFFFFFF) / 16777215.0
			vv = (hx + hz + 668265263) & 0xFFFFFFFF
			vv = ((vv ^ (vv >> 13)) * 1274126177) & 0xFFFFFFFF
			var nc := float((vv ^ (vv >> 16)) & 0xFFFFFF) / 16777215.0
			vv = (hx + 374761393 + hz + 668265263) & 0xFFFFFFFF
			vv = ((vv ^ (vv >> 13)) * 1274126177) & 0xFFFFFFFF
			var nd := float((vv ^ (vv >> 16)) & 0xFFFFFF) / 16777215.0
			out[jj * nb + ii] = hv + 1.2 * ((na + (nb_ - na) * sx) * (1.0 - sz) + (nc + (nd - nc) * sx) * sz - 0.5)
	return out


## the same for the 16 m level and those over it where the scene's zero lies between the bake's samples (Greater Xanadu's: half a sample south):
## _tile_bilinear a vertex, its tile looked up once a run. Until 2026-12-25 these went the slow way, a call and four look-ups a vertex
func _heights_between(cell: float, rx0: float, rz0: float, lt: Dictionary) -> PackedFloat32Array:
	var nb := CN + 3
	var out := PackedFloat32Array()
	out.resize(nb * nb)
	for jj in range(nb):
		var fz := (rz0 + jj * cell) / t_cell
		var gj := floori(fz)
		var tz := fz - gj
		var tj := floori(float(gj) / t_per)
		var lj := gj - tj * t_per
		var ti_last := -999999
		var hb := PackedByteArray()
		for ii in range(nb):
			var fx := (rx0 + ii * cell) / t_cell
			var gi := floori(fx)
			var tx := fx - gi
			var ti := floori(float(gi) / t_per)
			if ti != ti_last:
				var t := _tile(ti, tj, lt)
				if t.is_empty():
					return PackedFloat32Array()
				hb = t["h"]
				ti_last = ti
			var o := (lj * t_n + gi - ti * t_per) * 2
			var a := float(hb.decode_u16(o))
			var b := float(hb.decode_u16(o + 2))
			var c := float(hb.decode_u16(o + t_n * 2))
			var d := float(hb.decode_u16(o + t_n * 2 + 2))
			out[jj * nb + ii] = h_lo + ((a + (b - a) * tx) * (1.0 - tz) + (c + (d - c) * tx) * tz) * h_k
	return out


## one chunk's arrays (on a worker): heights with a border for the normals, the settlements' vertex channels, the skirt
func _chunk_arrays(lv: int, ci: int, cj: int) -> Array:
	var cell: float = LEVEL_CELLS[lv]
	var cm := cell * CN
	var x0 := ci * cm
	var z0 := cj * cm
	var nx := CN + 1
	var nb := nx + 2
	var lt := {}                       # this chunk's own tile lookups (no lock after the first of each)
	# a settlement's bake only matters where its box reaches the chunk (most chunks: none); the ones that do, copied into locals
	# once (sp: x, z, half, blend a site; sg: its ground), so the vertex loops touch no shared container
	var sites_on := false
	var sp := PackedFloat64Array()
	var sg: Array[RefCounted] = []
	if cell <= 64.0:
		for s_v: Variant in sites:
			var s: Dictionary = s_v
			if int(s["state"]) != 2:
				continue
			var hf: float = s["half"]
			if float(s["x"]) + hf > x0 - cell and float(s["x"]) - hf < x0 + cm + cell and float(s["z"]) + hf > z0 - cell and float(s["z"]) - hf < z0 + cm + cell:
				sites_on = true
				sp.append_array([float(s["x"]), float(s["z"]), hf, float(s["blend"])])
				sg.append(s["g"])
	var n_s := mini(sg.size(), 3)
	var g0: SiteView = SiteView.new(sg[0]) if n_s > 0 else null
	var g1: SiteView = SiteView.new(sg[1]) if n_s > 1 else null
	var g2: SiteView = SiteView.new(sg[2]) if n_s > 2 else null
	var H := PackedFloat32Array()
	# a chunk wholly inside one settlement's core (its bake's full weight) and reached by no other settlement's box: the site's
	# own heights, the region's never read (where two boxes overlap, the blended path below, which takes them in order)
	var core_q := -1
	for q in range(n_s if n_s == 1 else 0):
		var cq := sp[q * 4 + 2] - sp[q * 4 + 3] * 0.5 - cell * 2.0
		if absf(x0 - cell - sp[q * 4]) < cq and absf(x0 + cm + cell - sp[q * 4]) < cq and absf(z0 - cell - sp[q * 4 + 1]) < cq and absf(z0 + cm + cell - sp[q * 4 + 1]) < cq:
			core_q = q
			break
	if core_q >= 0:
		var gc: SiteView = g0 if core_q == 0 else (g1 if core_q == 1 else g2)
		var csx := sp[core_q * 4]
		var csz := sp[core_q * 4 + 1]
		var chalf := sp[core_q * 4 + 2]
		var cbl := sp[core_q * 4 + 3]
		H.resize(nb * nb)
		var ok_core := true
		for jj in range(-1, nx + 1):
			var zc := z0 + jj * cell
			var roc := (jj + 1) * nb + 1
			for ii in range(-1, nx + 1):
				var xc := x0 + ii * cell
				var hc := gc.h(xc - csx, zc - csz)
				if is_nan(hc) or maxf(absf(xc - csx), absf(zc - csz)) >= chalf - cbl:
					ok_core = false
					break
				H[roc + ii] = hc
			if not ok_core:
				break
		if not ok_core:
			H = PackedFloat32Array()
	var h_core := not H.is_empty()        # a settlement's own heights: no rubble in them
	var h_raw := PackedFloat32Array()     # the 4 m and 8 m levels' bake before the settlements and the cuts (the shore band's)
	var SH := PackedFloat32Array()        # by twos: how far the ground's own gullies stand here for the shader's painted ones, and how deep in one a place lies
	if H.is_empty() and cell <= 64.0:
		H = _heights_fast(lv, x0, z0, lt)
		if H.is_empty() and wide_smooth and _untiled(x0 + off.x - cell, z0 + off.y - cell, x0 + off.x + cm + cell, z0 + off.y + cm + cell, lt):
			H = _heights_wide(cell, x0, z0)
		if lv <= 1 and (geomorph or shore_band):
			h_raw = H.duplicate()
		if land_shape != null and lv <= SHAPE_LV and not H.is_empty():
			SH.resize(nb * nb * 2)
			H = land_shape.over(self, H, nb, cell, x0 - cell, z0 - cell, lv, lt, SH)
		if not H.is_empty() and sites_on:
			for jj in range(-1, nx + 1):
				var zs := z0 + jj * cell
				var ros := (jj + 1) * nb + 1
				for ii in range(-1, nx + 1):
					var xs := x0 + ii * cell
					for q in range(n_s):
						var dx := xs - sp[q * 4]
						var dz := zs - sp[q * 4 + 1]
						var half: float = sp[q * 4 + 2]
						var cheb := maxf(absf(dx), absf(dz))
						if cheb >= half:
							continue
						var w := 1.0 - smoothstep(half - sp[q * 4 + 3], half - 64.0, cheb)
						if w > 0.0:
							var gq: SiteView = g0 if q == 0 else (g1 if q == 1 else g2)
							var hsv := gq.h(dx, dz)
							if not is_nan(hsv):
								H[ros + ii] = H[ros + ii] + (hsv - H[ros + ii]) * w
						break
	elif H.is_empty() and wide_smooth:
		H = _heights_wide(cell, x0, z0)
	if H.is_empty():
		H.resize(nb * nb)
		for jj in range(-1, nx + 1):
			var z := z0 + jj * cell
			var ro := (jj + 1) * nb + 1
			for ii in range(-1, nx + 1):
				var x := x0 + ii * cell
				var rh := _region_h(x + off.x, z + off.y, lv, lt)
				H[ro + ii] = _site_mix(x, z, rh, lv) if sites_on else rh
	if _carve_box(x0 - cell, z0 - cell, x0 + cm + cell, z0 + cm + cell):
		_carve_chunk_heights(H, x0, z0, cell, nb, lv)
	var nv := nx * nx
	# the ground as drawn a vertex (F, on the bordered grid: its ring's drop in, so the chunk's node stands at level_drop), the
	# shore band's (THE SHORE BAND, above) where a lake's level is near, and its waterline fitted (_fit_wet)
	var drop_l := level_drop(lv)
	var shl := _shore_levels(x0 - 2.0 * cell, z0 - 2.0 * cell, x0 + cm + 2.0 * cell, z0 + cm + 2.0 * cell) if shore_band else PackedFloat32Array()
	var smooth_ok := lv <= 1 and not h_core and shore_smooth
	var F := PackedFloat32Array()
	F.resize(nb * nb)
	for jj in range(-1, nx + 1):
		var hr := (jj + 1) * nb + 1
		for ii in range(-1, nx + 1):
			var h := H[hr + ii]
			var f := h + drop_l
			if not shl.is_empty():
				var w := _shore_w(h, shl, lv)
				if w > 0.0:
					if smooth_ok:
						h += (_smooth_at(x0 + ii * cell, z0 + jj * cell, lv, lt, sites_on, h_raw, hr + ii) - h) * w
					f = h + drop_l * (1.0 - w)
			F[hr + ii] = f
	if not shl.is_empty() and lv >= 1 and lv <= SHORE_FIT_LV:
		F = _fit_wet(F, nb, x0 - cell, z0 - cell, cell, shl, lt)
	var MO := PackedFloat32Array()        # CUSTOM3 (geomorph): x the parent's surface as drawn less this one's, y the cell, z and w the land's own gullies (SH)
	if geomorph:
		MO.resize(nv * 4)
		# the parent ring's ground as it draws it, at its own vertices (this chunk's even ones and one round it, for its fit):
		# the same heights where its function is this one's (4 m to 8 m, 16 m to 64 m, the wide levels), its own where not (the
		# 8 m level's rubble the 16 m one has not; the wide layer under the 64 m level), its drop, its shore band and its fit
		var lp := mini(lv + 1, LEVEL_CELLS.size() - 1)
		var drop_p := level_drop(lp)
		var to_wide: bool = cell <= 64.0 and LEVEL_CELLS[lp] > 64.0
		var np := (nx - 1) / 2 + 3
		var PG := PackedFloat32Array()
		PG.resize(np * np)
		if not morph_parent:
			# the morph before 2026-12-13 (tests/xanadu_shore_drift_test.gd's negative): onto this ring's own surface, thinned
			for qj in range(1, np - 1):
				for qi in range(1, np - 1):
					PG[qj * np + qi] = F[((qj - 1) * 2 + 1) * nb + (qi - 1) * 2 + 1]
		else:
			# the lakes the parent's chunk reads (its own box, twice this one's: a lake this chunk's box misses can be in it,
			# and its band and fit then differ from the parent's by up to hundreds of metres on the caldera's walls)
			var cmp := 2.0 * cm
			var px0 := floorf(x0 / cmp) * cmp
			var pz0 := floorf(z0 / cmp) * cmp
			var cellp := 2.0 * cell
			var shp := _shore_levels(px0 - 2.0 * cellp, pz0 - 2.0 * cellp, px0 + cmp + 2.0 * cellp, pz0 + cmp + 2.0 * cellp) if shore_band and lp != lv else PackedFloat32Array()
			var fit_p := not shp.is_empty() and lp >= 1 and lp <= SHORE_FIT_LV
			var r32 := PackedFloat32Array([0.0])
			# (the land's middle shapes change from 8 m to 16 m, and there are none past SHAPE_LV: krator/land_shape.gd)
			var own_p := lv == 1 and lp == 2 or (land_shape != null and lv == SHAPE_LV)
			# (and nor are there a long trail's ledges past TRAIL_LV: krator/xa_region_ground.gd)
			var ends_p := not own_p and lp != lv and _cuts_end(lv, x0, z0, x0 + cm, z0 + cm)
			var carve_p := (own_p or ends_p) and _carve_box(px0 - cellp, pz0 - cellp, px0 + cmp + cellp, pz0 + cmp + cellp)
			for qj in range(np):
				var jj := (qj - 1) * 2
				var z := z0 + jj * cell
				for qi in range(np):
					var ii := (qi - 1) * 2
					var x := x0 + ii * cell
					var inside := jj >= 0 and jj < nx and ii >= 0 and ii < nx
					if not inside and not fit_p:
						continue
					var hp: float
					var sm := NAN
					if inside:
						var hk := (jj + 1) * nb + ii + 1
						hp = H[hk]
						if to_wide:
							hp = level_h(x, z, lp, lt, false)
						elif own_p or ends_p and _cut_ends_at(x, z):
							# the 16 m level's own: the bake's samples, bilinear (the 8 m level's bicubic less its rubble passes
							# through them only where the tiles' grid meets this chunk's even vertices), cut only where the
							# parent's box meets a cut, as its chunk is
							hp = _region_h(x + off.x, z + off.y, lp, lt)
							if sites_on:
								hp = _site_mix(x, z, hp, lp)
							if carve_p:
								hp = _carve_h(x, z, hp, lp)
						if lp <= 1 and smooth_ok:
							sm = _smooth_at(x, z, lp, lt, sites_on, h_raw, hk)
					else:
						hp = level_h(x, z, lp, lt, true)
						if lp <= 1 and smooth_ok:
							sm = _smooth_at(x, z, lp, lt, true, PackedFloat32Array(), 0)
					# in 32 bits first, as the parent's chunk holds its heights (H): on an even slope its quads' diagonals tie,
					# and a rounding apart splits a twisted quad the other way (0.18 m off at the 8 m step)
					r32[0] = hp
					hp = r32[0]
					var fp := hp + drop_p
					if not shp.is_empty():
						var wp := _shore_w(hp, shp, lp)
						if wp > 0.0:
							if not is_nan(sm):
								hp += (sm - hp) * wp
							fp = hp + drop_p * (1.0 - wp)
					PG[qj * np + qi] = fp
			if fit_p:
				PG = _fit_wet(PG, np, x0 - 2.0 * cell, z0 - 2.0 * cell, 2.0 * cell, shp, lt)
		# the parent's vertices as its chunk stores them (its drop out, in 32 bits), so its diagonals are chosen on the same
		# numbers (a near tie on a flat lake bed otherwise splits a quad the other way: 0.2 m off at the 64 m step)
		var PV := PackedFloat32Array()
		PV.resize(np * np)
		for q in range(np * np):
			PV[q] = PG[q] - drop_p
		for jj in range(nx):
			var oj := jj % 2 == 1
			var qj := jj / 2 + 1
			for ii in range(nx):
				var oi := ii % 2 == 1
				var qk := qj * np + ii / 2 + 1
				var pc := PG[qk]
				if oi and not oj:
					pc = 0.5 * (PG[qk] + PG[qk + 1])
				elif oj and not oi:
					pc = 0.5 * (PG[qk] + PG[qk + np])
				elif oi and oj:
					var pa := PG[qk]
					var pb := PG[qk + 1]
					var pcc := PG[qk + np]
					var pd := PG[qk + np + 1]
					# the parent's quad split as its chunk splits it (the flatter diagonal, below)
					pc = 0.5 * (pa + pd) if absf(PV[qk + 1] - PV[qk + np]) > absf(PV[qk] - PV[qk + np + 1]) else 0.5 * (pb + pcc)
				var m4 := (jj * nx + ii) * 4
				MO[m4] = pc - F[(jj + 1) * nb + ii + 1]
				MO[m4 + 1] = cell
				if not SH.is_empty():
					var sk := ((jj + 1) * nb + ii + 1) * 2
					MO[m4 + 2] = SH[sk]
					MO[m4 + 3] = SH[sk + 1]
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var LC := PackedByteArray()
	var BD := PackedFloat32Array()
	var TR := PackedFloat32Array()        # CUSTOM2: x the terrace weight (es_ground.gdshader), only where the bake has terraces
	V.resize(nv)
	N.resize(nv)
	C.resize(nv)
	UV.resize(nv)
	UV2.resize(nv)
	LC.resize(nv * 4)
	BD.resize(nv * 4)
	if terr_on:
		TR.resize(nv * 4)
	var ring_k := 0.0 if cell <= 8.0 else (0.5 if cell <= 32.0 else (0.7 if cell <= 128.0 else 1.0))
	var two := 2.0 * cell
	var has_wet := cell <= 64.0
	# the climate and wet bytes resolved a tile at a time into locals (copying a packed array out of the shared tile table on
	# every vertex costs an atomic per copy, and sixteen workers doing it fight over the same counters)
	var cbuf := PackedByteArray()
	var wbuf := PackedByteArray()
	var tbuf := PackedByteArray()
	var c_ti := -999999
	var c_tj := -999999
	var c_ok := false
	for jj in range(nx):
		var z := z0 + jj * cell
		var hr := (jj + 1) * nb + 1
		var rz := z + off.y
		var fzc := rz / tc_cell
		var gjc := floori(fzc)
		var tzc := fzc - gjc
		var tjc := floori(float(gjc) / tc_per)
		var ljc := gjc - tjc * tc_per
		var wj := clampi(int(round((rz - w_z0) / wc_cell)), 0, wc_nz - 1)
		var fwz := clampf((rz - w_z0) / wc_cell, 0.0, wc_nz - 1.001)
		var gwz := int(fwz)
		for ii in range(nx):
			var x := x0 + ii * cell
			var h: float = F[hr + ii] - drop_l
			var nrm := Vector3(H[hr + ii - 1] - H[hr + ii + 1], two, H[hr + ii - nb] - H[hr + ii + nb]).normalized()
			if wall_faces and nrm.y < WALL_NY:
				nrm = _wall_normal(x, z, nrm)
			var k := jj * nx + ii
			V[k] = Vector3(x - x0, h, z - z0)
			N[k] = nrm
			var sand := clampf((nrm.y - 0.95) / 0.045, 0.0, 1.0)
			var k4 := k * 4
			if sites_on:
				var sq := -1
				var sdx := 0.0
				var sdz := 0.0
				for q in range(n_s):
					var dxq := x - sp[q * 4]
					var dzq := z - sp[q * 4 + 1]
					if maxf(absf(dxq), absf(dzq)) < sp[q * 4 + 2] - sp[q * 4 + 3] * 0.5:
						sq = q
						sdx = dxq
						sdz = dzq
						break
				if sq >= 0:
					var g: SiteView = g0 if sq == 0 else (g1 if sq == 1 else g2)
					var ck := g.clim_k(sdx, sdz)
					if ck.x >= 0:
						var ro: int = ck.y
						C[k] = Color(g.wet(sdx, sdz), sand, ring_k, 1.0)
						UV[k] = Vector2(float(g.cbyte(ck.x, ro)) * (16.0 / 4080.0), float(g.cbyte(ck.x, ro + 1)) / (4.0 * 63.75))
						UV2[k] = Vector2(float(g.cbyte(ck.x, ro + 2)) / 255.0, 0.0)
						LC[k4] = g.cbyte(ck.x, ro + 7)
						LC[k4 + 1] = g.cbyte(ck.x, ro + 8)
						LC[k4 + 2] = g.cbyte(ck.x, ro + 9)
						LC[k4 + 3] = 255
						BD[k4] = float(g.cs16(ck.x, ro + 3)) / 16000.0
						BD[k4 + 1] = float(g.cs16(ck.x, ro + 5)) / 16000.0
						BD[k4 + 3] = 1.0
						continue
				if false:
					var g: Object = null
					var cl: Vector3 = g.call("clim_at", sdx, sdz)
					var rc: Color = g.call("rock_colour_at", sdx, sdz, cl)
					var bd: Vector2 = g.call("bed_at", sdx, sdz)
					C[k] = Color(float(g.call("wet_at", sdx, sdz)), sand, ring_k, 1.0)
					UV[k] = Vector2(cl.x / 4080.0, (cl.y + 40.0) / 63.75)
					UV2[k] = Vector2(cl.z, 0.0)
					LC[k4] = int(clampf(rc.r, 0.0, 1.0) * 255.0)
					LC[k4 + 1] = int(clampf(rc.g, 0.0, 1.0) * 255.0)
					LC[k4 + 2] = int(clampf(rc.b, 0.0, 1.0) * 255.0)
					LC[k4 + 3] = 255
					BD[k4] = bd.x
					BD[k4 + 1] = bd.y
					BD[k4 + 3] = 1.0
					continue
			var rx := x + off.x
			var fxc := rx / tc_cell
			var gic := floori(fxc)
			var txc := fxc - gic
			var tic := floori(float(gic) / tc_per)
			if has_wet and (tic != c_ti or tjc != c_tj):
				c_ti = tic
				c_tj = tjc
				var t := _tile_clim(tic, tjc, lt)
				c_ok = not t.is_empty()
				if c_ok:
					cbuf = t["c"]
					wbuf = t["w"]
					tbuf = t.get("t", PackedByteArray())
			var o: int
			if c_ok:
				# bilinear between the four 32 m cells round the vertex (a tile's cells reach its far edge, so all four are in it):
				# a nearest cell would draw the 32 m grid as squares on the 4 m ground
				var c00 := ljc * tc_n + (gic - tic * tc_per)
				var c10 := c00 + 1
				var c01 := c00 + tc_n
				var c11 := c01 + 1
				var w00 := (1.0 - txc) * (1.0 - tzc)
				var w10 := txc * (1.0 - tzc)
				var w01 := (1.0 - txc) * tzc
				var w11 := txc * tzc
				var o00 := c00 * 10
				var o10 := c10 * 10
				var o01 := c01 * 10
				var o11 := c11 * 10
				var wet := (wbuf[c00] * w00 + wbuf[c10] * w10 + wbuf[c01] * w01 + wbuf[c11] * w11) / 255.0
				C[k] = Color(wet, sand, ring_k, 1.0)
				if terr_on and not tbuf.is_empty():
					TR[k4] = (tbuf[c00] * w00 + tbuf[c10] * w10 + tbuf[c01] * w01 + tbuf[c11] * w11) / 255.0
				var rain := cbuf[o00] * w00 + cbuf[o10] * w10 + cbuf[o01] * w01 + cbuf[o11] * w11
				var temp := cbuf[o00 + 1] * w00 + cbuf[o10 + 1] * w10 + cbuf[o01 + 1] * w01 + cbuf[o11 + 1] * w11
				UV[k] = Vector2(rain * (16.0 / 4080.0), temp / (4.0 * 63.75))
				var on := o00 if (w00 >= w10 and w00 >= w01 and w00 >= w11) else (o10 if (w10 >= w01 and w10 >= w11) else (o01 if w01 >= w11 else o11))
				UV2[k] = Vector2(float(cbuf[on + 2]) / 255.0, 0.0)
				LC[k4] = int(cbuf[o00 + 7] * w00 + cbuf[o10 + 7] * w10 + cbuf[o01 + 7] * w01 + cbuf[o11 + 7] * w11)
				LC[k4 + 1] = int(cbuf[o00 + 8] * w00 + cbuf[o10 + 8] * w10 + cbuf[o01 + 8] * w01 + cbuf[o11 + 8] * w11)
				LC[k4 + 2] = int(cbuf[o00 + 9] * w00 + cbuf[o10 + 9] * w10 + cbuf[o01 + 9] * w01 + cbuf[o11 + 9] * w11)
				LC[k4 + 3] = 255
				BD[k4] = (cbuf.decode_s16(o00 + 3) * w00 + cbuf.decode_s16(o10 + 3) * w10 + cbuf.decode_s16(o01 + 3) * w01 + cbuf.decode_s16(o11 + 3) * w11) / 16000.0
				BD[k4 + 1] = (cbuf.decode_s16(o00 + 5) * w00 + cbuf.decode_s16(o10 + 5) * w10 + cbuf.decode_s16(o01 + 5) * w01 + cbuf.decode_s16(o11 + 5) * w11) / 16000.0
				BD[k4 + 3] = 1.0
			elif false:
				pass
			elif wide_smooth and cell < wc_cell:
				# between the four cells of 256 m round the vertex, as on the tiles: the nearest one drew its square on finer ground
				var fwx := clampf((rx - w_x0) / wc_cell, 0.0, wc_nx - 1.001)
				var gwx := int(fwx)
				var ax := fwx - gwx
				var az := fwz - gwz
				var p00 := (gwz * wc_nx + gwx) * 10
				var p10 := p00 + 10
				var p01 := p00 + wc_nx * 10
				var p11 := p01 + 10
				var v00 := (1.0 - ax) * (1.0 - az)
				var v10 := ax * (1.0 - az)
				var v01 := (1.0 - ax) * az
				var v11 := ax * az
				C[k] = Color(0.0, sand, ring_k, 1.0)
				UV[k] = Vector2((wide_c[p00] * v00 + wide_c[p10] * v10 + wide_c[p01] * v01 + wide_c[p11] * v11) * (16.0 / 4080.0),
					(wide_c[p00 + 1] * v00 + wide_c[p10 + 1] * v10 + wide_c[p01 + 1] * v01 + wide_c[p11 + 1] * v11) / (4.0 * 63.75))
				var pn := p00 if (v00 >= v10 and v00 >= v01 and v00 >= v11) else (p10 if (v10 >= v01 and v10 >= v11) else (p01 if v01 >= v11 else p11))
				UV2[k] = Vector2(float(wide_c[pn + 2]) / 255.0, 0.0)
				for q in range(3):
					LC[k4 + q] = int(wide_c[p00 + 7 + q] * v00 + wide_c[p10 + 7 + q] * v10 + wide_c[p01 + 7 + q] * v01 + wide_c[p11 + 7 + q] * v11)
				LC[k4 + 3] = 255
				BD[k4] = (wide_c.decode_s16(p00 + 3) * v00 + wide_c.decode_s16(p10 + 3) * v10 + wide_c.decode_s16(p01 + 3) * v01 + wide_c.decode_s16(p11 + 3) * v11) / 16000.0
				BD[k4 + 1] = (wide_c.decode_s16(p00 + 5) * v00 + wide_c.decode_s16(p10 + 5) * v10 + wide_c.decode_s16(p01 + 5) * v01 + wide_c.decode_s16(p11 + 5) * v11) / 16000.0
				BD[k4 + 3] = 1.0
			else:
				var wi := clampi(int(round((rx - w_x0) / wc_cell)), 0, wc_nx - 1)
				o = (wj * wc_nx + wi) * 10
				C[k] = Color(0.0, sand, ring_k, 1.0)
				UV[k] = Vector2(float(wide_c[o]) * (16.0 / 4080.0), float(wide_c[o + 1]) / (4.0 * 63.75))
				UV2[k] = Vector2(float(wide_c[o + 2]) / 255.0, 0.0)
				LC[k4] = wide_c[o + 7]
				LC[k4 + 1] = wide_c[o + 8]
				LC[k4 + 2] = wide_c[o + 9]
				LC[k4 + 3] = 255
				BD[k4] = float(wide_c.decode_s16(o + 3)) / 16000.0
				BD[k4 + 1] = float(wide_c.decode_s16(o + 5)) / 16000.0
				BD[k4 + 3] = 1.0
	if land_ways != null and lv <= WAYS_LV:
		UV2 = land_ways.mark(UV2, nx, cell, x0, z0)
	# the quads, each split along its flatter diagonal (es_ground's adaptive diagonal: a cliff face without a sawtooth)
	var I := PackedInt32Array()
	I.resize(CN * CN * 6)
	var iw := 0
	for jj in range(CN):
		var ra := jj * nx
		for ii in range(CN):
			var a0 := ra + ii
			var b0 := a0 + 1
			var c0 := a0 + nx
			var d0 := c0 + 1
			if absf(V[b0].y - V[c0].y) > absf(V[a0].y - V[d0].y):
				I[iw] = a0; I[iw + 1] = b0; I[iw + 2] = d0
				I[iw + 3] = a0; I[iw + 4] = d0; I[iw + 5] = c0
			else:
				I[iw] = a0; I[iw + 1] = b0; I[iw + 2] = c0
				I[iw + 3] = b0; I[iw + 4] = d0; I[iw + 5] = c0
			iw += 6
	# the skirt: every edge vertex again, hung down (the rings meet under it)
	var drop := maxf(8.0, cell * 0.6)
	var ne := nx * 4 - 4
	var edge := PackedInt32Array()
	edge.resize(ne)
	var ep := 0
	for ii in range(nx):
		edge[ep] = ii; ep += 1
	for jj in range(1, nx):
		edge[ep] = jj * nx + nx - 1; ep += 1
	for ii in range(nx - 2, -1, -1):
		edge[ep] = (nx - 1) * nx + ii; ep += 1
	for jj in range(nx - 2, 0, -1):
		edge[ep] = jj * nx; ep += 1
	V.resize(nv + ne)
	N.resize(nv + ne)
	C.resize(nv + ne)
	UV.resize(nv + ne)
	UV2.resize(nv + ne)
	LC.resize((nv + ne) * 4)
	BD.resize((nv + ne) * 4)
	if terr_on:
		TR.resize((nv + ne) * 4)
	if geomorph:
		MO.resize((nv + ne) * 4)
	for ek in range(ne):
		var e: int = edge[ek]
		var dst := nv + ek
		V[dst] = V[e] - Vector3(0.0, drop, 0.0)
		N[dst] = N[e]
		C[dst] = C[e]
		UV[dst] = UV[e]
		UV2[dst] = UV2[e]
		for q in range(4):
			LC[dst * 4 + q] = LC[e * 4 + q]
			BD[dst * 4 + q] = BD[e * 4 + q]
		if terr_on:
			TR[dst * 4] = TR[e * 4]
		if geomorph:
			MO[dst * 4] = MO[e * 4]
			MO[dst * 4 + 1] = MO[e * 4 + 1]
			MO[dst * 4 + 2] = MO[e * 4 + 2]
			MO[dst * 4 + 3] = MO[e * 4 + 3]
	I.resize(iw + ne * 12)
	var si := iw
	for ek in range(ne):
		var kn := (ek + 1) % ne
		var t0: int = edge[ek]
		var t1: int = edge[kn]
		var s0 := nv + ek
		var s1 := nv + kn
		I[si] = t0; I[si + 1] = s0; I[si + 2] = t1
		I[si + 3] = t1; I[si + 4] = s0; I[si + 5] = s1
		I[si + 6] = t0; I[si + 7] = t1; I[si + 8] = s0
		I[si + 9] = t1; I[si + 10] = s1; I[si + 11] = s0
		si += 12
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_TEX_UV2] = UV2
	arr[Mesh.ARRAY_CUSTOM0] = LC
	arr[Mesh.ARRAY_CUSTOM1] = BD
	if terr_on:
		arr[Mesh.ARRAY_CUSTOM2] = TR
	if geomorph:
		arr[Mesh.ARRAY_CUSTOM3] = MO
	arr[Mesh.ARRAY_INDEX] = I
	var fine: Array = fine_grounds
	if lv < FINE_LVS and not fine.is_empty():
		# (this function's own hold on the arrays let go, so the split writes them in place)
		V = PackedVector3Array(); N = PackedVector3Array(); C = PackedColorArray(); UV = PackedVector2Array(); UV2 = PackedVector2Array()
		LC = PackedByteArray(); BD = PackedFloat32Array(); TR = PackedFloat32Array(); MO = PackedFloat32Array(); I = PackedInt32Array()
		KGroundFine.refine(arr, fine, F, CN, cell, x0, z0, drop_l, level_drop(lv + 1), lv + 1 < FINE_LVS, drop)
	return arr


## A TOWN'S FINE GROUND in the two nearest levels' chunks (krator/kground_fine.gd: a 4 m cell sloped from a retaining wall's foot
## to its top through its face): its records, assigned whole; the chunks they reach are rebuilt. None set, nothing changes
const KGroundFine := preload("res://krator/kground_fine.gd")
const FINE_LVS := 2
var fine_grounds: Array = []


func set_fine_grounds(recs: Array) -> void:
	var was := fine_grounds
	fine_grounds = recs
	for r_v: Variant in was + recs:
		var b: Rect2 = (r_v as Dictionary)["box"]
		_invalidate_box(b.position.x, b.position.y, b.end.x, b.end.y)


## every wanted chunk built (the loading screen and the tests wait on it)
func is_settled() -> bool:
	return ready_once and _queue.is_empty() and _queue_wide.is_empty() and _tasks == 0


## progressive startup settle: all wide horizon rings (lv >= FALLBACK_LV), all zero-hole _fallback cover chunks, and fine rings
## lv <= max_tile_lv (lv 0 = 4 m out to 1 km, lv 1 = 8 m out to 2 km) are built and visible; mid-far tile rings 2..4 stream after frame 1
func is_near_settled(max_tile_lv: int = 1) -> bool:
	if _want.is_empty():
		return false
	_rmutex.lock()
	var pending_res := not _results.is_empty()
	_rmutex.unlock()
	if pending_res:
		return false
	for fk_v: Variant in _fallback.keys():
		var fc: Variant = chunks.get(fk_v)
		if fc == null:
			continue
		if int((fc as Dictionary)["state"]) != 1 or (fc as Dictionary)["node"] == null:
			return false
	for wk_v: Variant in _want.keys():
		var wc: Variant = chunks.get(wk_v)
		if wc == null:
			return false
		var wlv := int((wc as Dictionary)["lv"])
		if wlv >= FALLBACK_LV or wlv <= max_tile_lv:
			if int((wc as Dictionary)["state"]) != 1 or (wc as Dictionary)["node"] == null:
				return false
	_visibility()
	return true


# ---------------------------------------------------------------------------------------------------------- collision
const COL_N := 257                   # 4 m cells: +-512 m round the walker
const COL_CELL := 4.0
const COL_MOVE := 160.0
const KWorkers := preload("res://krator/kworkers.gd")
var _col_gen := 0                    # the ask for a window that counts: a worker's heights for an earlier one are dropped
var _col_let_go: Array[int] = []     # the tasks collide_now went ahead of, joined once they have ended


func _update_collision(cam: Vector3) -> void:
	var c := Vector2(round(cam.x / 64.0) * 64.0, round(cam.z / 64.0) * 64.0)
	if _col_task >= 0 or _col_next != null or c.distance_to(_col_centre) < COL_MOVE:
		return
	_col_centre = c
	_col_task = KWorkers.track(WorkerThreadPool.add_task(_col_heights.bind(c, _col_gen), false, "eh ground collision"), "eh ground collision")


## the heights of the window round c, for ask g: the work stops, and what is made is dropped, once collide_now has asked anew
func _col_heights(c: Vector2, g: int) -> void:
	var half := (COL_N - 1) * 0.5 * COL_CELL
	var a := PackedFloat32Array()
	a.resize(COL_N * COL_N)
	var lt := {}
	var lows: Array = col_lows
	for j in range(COL_N):
		if g != _col_gen:
			return
		var z := c.y - half + j * COL_CELL
		for i in range(COL_N):
			var x := c.x - half + i * COL_CELL
			var h := level_h(x, z, 0, lt)
			for L_v: Variant in lows:
				var L: Dictionary = L_v
				if (L["box"] as Rect2).has_point(Vector2(x, z)):
					var q: Vector3 = (L["inv"] as Transform3D) * Vector3(x, 0.0, z)
					h = minf(h, float((L["at"] as Callable).call(q.x, q.z)) + float(L["dy"]))
			a[j * COL_N + i] = h / COL_CELL
	_col_mutex.lock()
	if g == _col_gen:
		_col_result = {"c": c, "a": a, "q": _col_quarters(a)}
	_col_mutex.unlock()


## A CEILING ON THE 4 M CELLS where a town carries its own finer ground body (xanadu/xa_theodiga_mount.gd: Theodiga's benches,
## whose walls a 4 m cell spanning foot and top turned into a slope out over the street): each record {box: Rect2 (this ground's
## frame), inv: Transform3D (this frame to the town's), at: Callable(x, z) the ceiling in the town's frame (INF: none; pure, the
## worker calls it), dy: the town's frame's height here}. A node in a box is held at or under its ceiling. Assigned whole;
## set_col_lows remakes the window
var col_lows: Array = []


func set_col_lows(recs: Array) -> void:
	col_lows = recs
	_col_centre = Vector2(INF, INF)


## the window's heights as four quarter maps (COL_Q square, sharing their middle row and column), [heights, offset from
## the centre]: one is added to the physics a frame (a whole 257-square map is ~10 ms on the main thread at once)
const COL_Q := (COL_N + 1) / 2
static func _col_quarters(a: PackedFloat32Array) -> Array:
	var out: Array = []
	for qj in 2:
		for qi in 2:
			var d := PackedFloat32Array()
			for j in COL_Q:
				var o := (qj * (COL_Q - 1) + j) * COL_N + qi * (COL_Q - 1)
				d.append_array(a.slice(o, o + COL_Q))
			out.append([d, Vector2(qi * 2 - 1, qj * 2 - 1) * (COL_Q - 1) * 0.5 * COL_CELL])
	return out


## THE WALKER'S GROUND, REMADE OVER SEVERAL FRAMES (2026-12-15, the owner: no hitch as the walker goes). Once a window's
## heights are made (a worker, _col_heights), a new body takes its four quarters, one a frame, and what the region adds
## (_collision_extras: the drawn world's rocks, a few a frame); then the old body is freed whole and the new one takes its
## place. The old one stands meanwhile, so the walker is never without ground. collide_now does it all at once
var _col_next: StaticBody3D = null
var _col_parts: Array = []
var _col_next_c := Vector2.ZERO
var _col_frame_max := 0.0


func _poll_collision() -> void:
	for k in range(_col_let_go.size() - 1, -1, -1):
		if WorkerThreadPool.is_task_completed(_col_let_go[k]):
			KWorkers.join(_col_let_go[k], "eh ground collision")
			_col_let_go.remove_at(k)
	if _col_next != null:
		_col_stage_step()
		return
	if _col_task < 0:
		return
	_col_mutex.lock()
	var r := _col_result
	_col_result = {}
	_col_mutex.unlock()
	if r.is_empty():
		return
	KWorkers.join(_col_task, "eh ground collision")
	_col_task = -1
	var t0 := Time.get_ticks_usec()
	_col_frame_max = 0.0
	_col_begin(r)
	_col_add_part()
	_col_frame_end(t0)


## true while a window is still being made or put in (the tests step it)
func collision_busy() -> bool:
	return _col_task >= 0 or _col_next != null


func _col_begin(r: Dictionary) -> void:
	_col_next = StaticBody3D.new()
	_col_next.name = "GroundCollisionNext"
	_col_next.collision_layer = _col_body.collision_layer
	_col_next.collision_mask = _col_body.collision_mask
	_col_body.get_parent().add_child(_col_next)
	_col_next_c = r["c"]
	_col_parts = (r["q"] as Array).duplicate() if r.has("q") else _col_quarters(r["a"])
	_collision_extras(_col_next, _col_next_c)


func _add_sub_hmap(d: PackedFloat32Array, w: int, h: int, i0: int, j0: int, x_base: float, z_base: float) -> void:
	if w < 2 or h < 2:
		return
	var sub := PackedFloat32Array()
	sub.resize(w * h)
	for jj in range(h):
		var src := (j0 + jj) * COL_Q + i0
		for ii in range(w):
			sub[jj * w + ii] = d[src + ii]
	var cs := CollisionShape3D.new()
	var hm := HeightMapShape3D.new()
	hm.map_width = w
	hm.map_depth = h
	hm.map_data = sub
	cs.shape = hm
	cs.scale = Vector3(COL_CELL, COL_CELL, COL_CELL)
	cs.position = Vector3(x_base + (float(i0) + float(w - 1) * 0.5) * COL_CELL, 0.0, z_base + (float(j0) + float(h - 1) * 0.5) * COL_CELL)
	_col_next.add_child(cs)


func _col_add_part() -> void:
	if _col_parts.is_empty():
		return
	var e: Array = _col_parts.pop_front()
	var d: PackedFloat32Array = e[0]
	var off_q: Vector2 = e[1]
	var cx := _col_next_c.x + off_q.x
	var cz := _col_next_c.y + off_q.y
	var half_q := float(COL_Q - 1) * 0.5 * COL_CELL
	var x_base := cx - half_q
	var z_base := cz - half_q
	var hs := _holes_for_box(x_base, z_base, cx + half_q, cz + half_q)
	if hs.is_empty():
		var cs := CollisionShape3D.new()
		var hm := HeightMapShape3D.new()
		hm.map_width = COL_Q
		hm.map_depth = COL_Q
		hm.map_data = d
		cs.shape = hm
		cs.scale = Vector3(COL_CELL, COL_CELL, COL_CELL)
		cs.position = Vector3(cx, 0.0, cz)
		_col_next.add_child(cs)
		return
	# Split out rectangular hole bounds (non-overlapping strips) to leave clean skylight openings with zero NaN warnings
	var holes_rect: Array = []
	for h_v: Variant in hs:
		var hv: Vector3 = h_v
		var i0 := clampi(int(floor((hv.x - hv.z - x_base) / COL_CELL)), 0, COL_Q - 2)
		var i1 := clampi(int(ceil((hv.x + hv.z - x_base) / COL_CELL)), 1, COL_Q - 1)
		var j0 := clampi(int(floor((hv.y - hv.z - z_base) / COL_CELL)), 0, COL_Q - 2)
		var j1 := clampi(int(ceil((hv.y + hv.z - z_base) / COL_CELL)), 1, COL_Q - 1)
		holes_rect.append([i0, j0, i1, j1, hv])
	# Merge overlapping rects into one hole bbox for the split (typical case: 1 hole per quarter)
	var hi0: int = holes_rect[0][0]
	var hj0: int = holes_rect[0][1]
	var hi1: int = holes_rect[0][2]
	var hj1: int = holes_rect[0][3]
	for hr: Array in holes_rect:
		hi0 = mini(hi0, int(hr[0]))
		hj0 = mini(hj0, int(hr[1]))
		hi1 = maxi(hi1, int(hr[2]))
		hj1 = maxi(hj1, int(hr[3]))
	# Top strip [0..COL_Q-1, 0..hj0]
	if hj0 >= 1:
		_add_sub_hmap(d, COL_Q, hj0 + 1, 0, 0, x_base, z_base)
	# Bottom strip [0..COL_Q-1, hj1..COL_Q-1]
	if hj1 <= COL_Q - 2:
		_add_sub_hmap(d, COL_Q, COL_Q - hj1, 0, hj1, x_base, z_base)
	# Left strip [0..hi0, hj0..hj1]
	if hi0 >= 1 and hj1 > hj0:
		_add_sub_hmap(d, hi0 + 1, hj1 - hj0 + 1, 0, hj0, x_base, z_base)
	# Right strip [hi1..COL_Q-1, hj0..hj1]
	if hi1 <= COL_Q - 2 and hj1 > hj0:
		_add_sub_hmap(d, COL_Q - hi1, hj1 - hj0 + 1, hi1, hj0, x_base, z_base)
	# Volumetric BoxShape3D collar pads covering solid cells inside the rect but outside every skylight circle
	for jj in range(hj0, hj1):
		for ii in range(hi0, hi1):
			var mx := x_base + (float(ii) + 0.5) * COL_CELL
			var mz := z_base + (float(jj) + 0.5) * COL_CELL
			var in_any := false
			for hr: Array in holes_rect:
				var hv: Vector3 = hr[4]
				if Vector2(mx - hv.x, mz - hv.y).length() < hv.z:
					in_any = true
					break
			if in_any:
				continue
			var hy := (d[jj * COL_Q + ii] + d[jj * COL_Q + ii + 1] + d[(jj + 1) * COL_Q + ii] + d[(jj + 1) * COL_Q + ii + 1]) * 0.25 * COL_CELL
			var bcs := CollisionShape3D.new()
			var bx := BoxShape3D.new()
			bx.size = Vector3(COL_CELL, 1.4, COL_CELL)
			bcs.shape = bx
			bcs.position = Vector3(mx, hy - 0.7, mz)
			_col_next.add_child(bcs)


func _col_stage_step() -> void:
	var t0 := Time.get_ticks_usec()
	if not _col_parts.is_empty():
		_col_add_part()
	elif not _collision_extras_pending():
		_col_swap()
	_col_frame_end(t0)


func _col_frame_end(t0: int) -> void:
	_col_frame_max = maxf(_col_frame_max, float(Time.get_ticks_usec() - t0) / 1000.0)
	stats["collision_frame_max_ms"] = _col_frame_max


## the new body in, the old one freed whole (one removal from the space, not one per shape)
func _col_swap() -> void:
	var old := _col_body
	old.get_parent().remove_child(old)
	old.free()
	_col_next.name = "GroundCollision"
	_col_body = _col_next
	_col_next = null
	_col_centre = _col_next_c
	stats["collision_moves"] = int(stats.get("collision_moves", 0)) + 1


## what a region adds to the walker's ground round `c` (the window's centre) each time it is remade (xa_region_ground: its
## rapids' rocks); freed with the ground at the next move
func _collision_extras(_body: StaticBody3D, _c: Vector2) -> void:
	pass


## a frame's share of what _collision_extras started (update calls it once a frame, after the ground's own poll)
func _collision_extras_step() -> void:
	pass


## true while what _collision_extras started is still coming (the old body stands until it is in)
func _collision_extras_pending() -> bool:
	return false


## the walker's ground at once (the scene's first frame, a jump): made on the main thread, swapped in this frame (what
## the region adds comes over the next frames).
## A WINDOW STILL ON ITS WORKER IS LET GO, NOT WAITED FOR (2026-12-27): its task is a low-priority one, and the pool runs only
## three in ten of its threads' worth of those at once (one on four cores). With those places held by workers that wait on the
## main thread's answer (the plants' library, a town's build: kworkers.gd), a plain wait here never ended, and the game stood
## still at the jump for good. A join would end, but only once the library or the town is whole, and what it waits for is
## thrown away here anyway (tests/ground_jump_test.gd)
func _col_heights_slice(slice_idx: int, c: Vector2, half: float, rows_per: int, lows: Array, slices: Array) -> void:
	var j0 := slice_idx * rows_per
	var j1 := mini(COL_N, j0 + rows_per)
	if j0 >= j1:
		slices[slice_idx] = PackedFloat32Array()
		return
	var sub := PackedFloat32Array()
	sub.resize((j1 - j0) * COL_N)
	var lt := {}
	for j in range(j0, j1):
		var z := c.y - half + j * COL_CELL
		var row_off := (j - j0) * COL_N
		for i in range(COL_N):
			var x := c.x - half + i * COL_CELL
			var h := level_h(x, z, 0, lt)
			for L_v: Variant in lows:
				var L: Dictionary = L_v
				if (L["box"] as Rect2).has_point(Vector2(x, z)):
					var q: Vector3 = (L["inv"] as Transform3D) * Vector3(x, 0.0, z)
					h = minf(h, float((L["at"] as Callable).call(q.x, q.z)) + float(L["dy"]))
			sub[row_off + i] = h / COL_CELL
	slices[slice_idx] = sub


func collide_now(at: Vector3) -> void:
	var c := Vector2(round(at.x / 64.0) * 64.0, round(at.z / 64.0) * 64.0)
	_col_mutex.lock()
	_col_gen += 1
	_col_result = {}
	_col_mutex.unlock()
	if _col_task >= 0:
		_col_let_go.append(_col_task)
		_col_task = -1
	if _col_next != null:
		_col_next.get_parent().remove_child(_col_next)
		_col_next.free()
		_col_next = null
		_col_parts = []
	_col_centre = c
	var n_workers := clampi(OS.get_processor_count() - 2, 1, 16)
	var r: Dictionary
	if n_workers <= 1:
		_col_heights(c, _col_gen)
		_col_mutex.lock()
		r = _col_result
		_col_result = {}
		_col_mutex.unlock()
	else:
		var half := (COL_N - 1) * 0.5 * COL_CELL
		var rows_per := int(ceil(float(COL_N) / float(n_workers)))
		var slices: Array = []
		slices.resize(n_workers)
		var gid := KWorkers.group(_col_heights_slice.bind(c, half, rows_per, col_lows, slices), n_workers, n_workers, true, "eh collide_now")
		KWorkers.join_group(gid, "eh collide_now")
		var a := PackedFloat32Array()
		for s_v: Variant in slices:
			if s_v is PackedFloat32Array and not (s_v as PackedFloat32Array).is_empty():
				a.append_array(s_v as PackedFloat32Array)
		r = {"c": c, "a": a, "q": _col_quarters(a)}
	_col_begin(r)
	while not _col_parts.is_empty():
		_col_add_part()
	_col_swap()


# -------------------------------------------------------------------------------------------------------------- water
## what a region draws in a stream's holder beside its ribbons (xa_region_ground: its rapids' rocks)
func _stream_extras(_holder: Node3D, _S: Dictionary) -> void:
	pass


## how far a point lies outside a box [x0, z0, x1, z1], 0 in it
static func _box_off(b: Array, p: Vector2) -> float:
	return Vector2(maxf(maxf(float(b[0]) - p.x, p.x - float(b[2])), 0.0), maxf(maxf(float(b[1]) - p.y, p.y - float(b[3])), 0.0)).length()


## how far off a lake's row counts when the water is laid (xa_region_ground: a sheet is drawn by its first row)
func _lake_rank(_L: Dictionary, off: float, _cp: Vector2) -> float:
	return off


## a run leaving a lake that asks for it ("lead_out": metres) begun that far back on the lake's own water: a ribbon fades in
## over its first 40 m (_ribbon END_FADE), and trimmed to the shore it did so on its bare bed below the lake (the Great
## Cataract's pool; the owner, 2026-12-23: "a distinct color/transparency difference with that water pool")
const LEAD_FALL := 0.012
const LEAD_DEEP := 1.4
func _led_out(S: Dictionary, run: Array) -> Array:
	var P: Array = S["pts"]
	var i := 0
	while i < P.size() and (absf(float(P[i][0]) - float(run[0][0])) > 0.01 or absf(float(P[i][1]) - float(run[0][1])) > 0.01):
		i += 1
	if i == 0 or i >= P.size():
		return run
	var a := Vector2(float(P[i - 1][0]), float(P[i - 1][1]))
	var L := lake_at(a.x, a.y)
	if not L.has("lead_out"):
		return run
	var b := Vector2(float(P[i][0]), float(P[i][1]))
	for k in 8:
		var m := a.lerp(b, 0.5)
		if lake_at(m.x, m.y).is_empty():
			b = m
		else:
			a = m
	var rows: Array = [a]
	var left := float(L["lead_out"])
	for j in range(i - 1, -1, -1):
		var q := Vector2(float(P[j][0]), float(P[j][1]))
		if left <= 0.0 or str(lake_at(q.x, q.y).get("id", "")) != str(L["id"]):
			break
		if q.distance_to(rows[-1]) > 0.5:
			left -= q.distance_to(rows[-1])
			rows.append(q)
	rows.reverse()
	var out: Array = []
	for q: Vector2 in rows:
		var row := [q.x, q.y, float(L["level"]) + 0.06]
		if (run[0] as Array).size() > 3:
			row.append(run[0][3])
		out.append(row)
	# and past the edge its water eases down from the lake's to its own, LEAD_FALL a metre (over a flat bed under the lake's level it
	# was a film, clear beside the lake), as far as the bed's brink: past LEAD_DEEP of water it falls with its bed
	var on := 0.0
	var ease := true
	var last: Vector2 = rows[-1]
	for r: Array in run:
		var q2 := Vector2(float(r[0]), float(r[1]))
		on += q2.distance_to(last)
		last = q2
		var y := float(L["level"]) + 0.06 - on * LEAD_FALL
		ease = ease and y > float(r[2]) and y - float(r[2]) < LEAD_DEEP
		if ease:
			r = r.duplicate()
			r[2] = y
		out.append(r)
	return out


## THE WATER ROUND THE EYE: a scan each 400 m lists what is not drawn yet, and each frame draws from the list, the nearest first,
## for WATER_US (a piece at least; a stream is its points' heights and a ribbon, a lake its flooded cells). Until 2026-12-24 a
## frame drew four rows in the bake's order and read the whole list again: the Rift's 1,849 rows (320 lakes) took 463 frames,
## and a jump there looked down on dry beds
const WATER_US := 6000                # a frame's time for it
const WATER_LOAD_US := 40000          # before the first ground stands (the load: no frame is seen)


func _update_water(cam: Vector3) -> void:
	if water_node == null:
		return
	var cp := Vector2(cam.x, cam.z)
	if cp.distance_to(_last_water) >= 400.0:
		_last_water = cp
		_scan_water(cp)
	if _water_todo.is_empty():
		return
	var t0 := Time.get_ticks_usec()
	var lim := WATER_US if ready_once else WATER_LOAD_US
	while not _water_todo.is_empty() and not _water_held():
		var w: Array = _water_todo.pop_back()
		if bool(w[1]):
			_draw_stream(w[2])
		elif not _lake_nodes.has(str((w[2] as Dictionary)["id"])):      # (two rows of one name: the first is the lake)
			var before := water_node.get_child_count()
			_lake(water_node, w[2])
			if water_node.get_child_count() > before:
				_lake_nodes[str((w[2] as Dictionary)["id"])] = water_node.get_child(water_node.get_child_count() - 1)
		if Time.get_ticks_usec() - t0 > lim:
			break
	stats["lakes_drawn"] = _lake_nodes.size()
	stats["streams_drawn"] = _stream_nodes.size()


## whether the list waits (a subclass's lakes in the making)
func _water_held() -> bool:
	return false


## what is within reach of the eye and not drawn yet, NEAREST FIRST (--water-in-order: as the lists have it, where the lake one had just been
## set down beside could be the thousandth to come), and what is out of reach taken away
func _scan_water(cp: Vector2) -> void:
	_water_todo = []
	stats["water_lookups"] = int(stats.get("water_lookups", 0)) + 1
	var keep := {}
	for li in range(region_lakes.size()):
		var L: Dictionary = region_lakes[li]
		var d := 0.0
		if bool(L.get("model_lake", false)):
			# a model lake's row (2 km deep, up to 100 km long): from its box, out to the far rings
			var lb: Array = L["box"]
			d = Vector2(maxf(maxf(float(lb[0]) - cp.x, cp.x - float(lb[2])), 0.0), maxf(maxf(float(lb[1]) - cp.y, cp.y - float(lb[3])), 0.0)).length()
			if d > MODEL_LAKE_R:
				continue
		else:
			d = Vector2(float(L["x"]), float(L["z"])).distance_to(cp)
			if d > LAKE_R:
				continue
		var id := str(L["id"])
		keep[id] = true
		if _lake_nodes.has(id):
			continue
		# a laguna inside a settlement's own bake is the site's to draw (its own lagunas, in its own frame); a model lake (the
		# Xanadu sphere's caldera lake, whose towns' stations do not carry it) is always the region's
		if not bool(L.get("own", false)) and not bool(L.get("model_lake", false)) and not _site_at(float(L["x"]), float(L["z"])).is_empty():
			continue
		_water_todo.append([_lake_rank(L, d, cp), false, L])
	for id2_v: Variant in _lake_nodes.keys():
		if not keep.has(id2_v):
			(_lake_nodes[id2_v] as Node).queue_free()
			_lake_nodes.erase(id2_v)
	var keep_s := {}
	for S_v: Variant in region_streams:
		var S: Dictionary = S_v
		var b: Array = S["box"]
		var dx := maxf(maxf(float(b[0]) - cp.x, cp.x - float(b[2])), 0.0)
		var dz := maxf(maxf(float(b[1]) - cp.y, cp.y - float(b[3])), 0.0)
		var ds := Vector2(dx, dz).length()
		if ds > STREAM_R:
			continue
		var sid := str(S["id"])
		keep_s[sid] = true
		if not _stream_nodes.has(sid):
			_water_todo.append([ds, true, S])
	for sid2_v: Variant in _stream_nodes.keys():
		if not keep_s.has(sid2_v):
			(_stream_nodes[sid2_v] as Node).queue_free()
			_stream_nodes.erase(sid2_v)
	if water_nearest:
		_water_todo.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	else:
		_water_todo.reverse()
	stats["lakes_drawn"] = _lake_nodes.size()
	stats["streams_drawn"] = _stream_nodes.size()


## whether all the water within reach of where the eye was last is drawn
func water_done() -> bool:
	return _last_water.is_finite() and _water_todo.is_empty()


func _draw_stream(S: Dictionary) -> void:
	var sid := str(S["id"])
	# its runs: stopped at a settlement's own bake and under a lake's water (stream_runs)
	var runs := stream_runs(S)
	var holder := Node3D.new()
	holder.name = sid
	water_node.add_child(holder)
	for ln_v: Variant in runs:
		var run_ln: Array = ln_v
		if run_ln.size() >= 2:
			run_ln = _led_out(S, run_ln)
			# Extend downstream river mouth smoothly into any adjacent lake/sea within 420 m so zero dry gap separates river & coast!
			var p_tail: Array = run_ln[run_ln.size() - 1]
			var p_prev: Array = run_ln[run_ln.size() - 2]
			var tdir := Vector2(float(p_tail[0]) - float(p_prev[0]), float(p_tail[1]) - float(p_prev[1]))
			if tdir.length() > 1.0:
				tdir = tdir.normalized()
				var hit_lk := {}
				var hit_d := 0.0
				for step_d: int in range(24, 432, 24):
					var tx := float(p_tail[0]) + tdir.x * float(step_d)
					var tz := float(p_tail[1]) + tdir.y * float(step_d)
					var lk := lake_at(tx, tz)
					if not lk.is_empty():
						hit_lk = lk
						hit_d = float(step_d)
						break
				if not hit_lk.is_empty():
					var lk_lv := float(hit_lk["level"])
					var reach_d := hit_d + 48.0
					var n_ext := maxi(2, int(ceil(reach_d / 24.0)))
					for ei: int in range(1, n_ext + 1):
						var ed := reach_d * (float(ei) / float(n_ext))
						var ex_m := float(p_tail[0]) + tdir.x * ed
						var ez_m := float(p_tail[1]) + tdir.y * ed
						var ext := [ex_m, ez_m, maxf(lk_lv - 0.08, height_at(ex_m, ez_m))]
						if p_tail.size() > 3:
							ext.append(float(p_tail[3]))
						run_ln.append(ext)
		_ribbon(holder, sid, run_ln, float(S["w"]), 0.24, Color(0.10, 0.20, 0.20), Color(0.02, 0.06, 0.07), S)
	_stream_extras(holder, S)
	_stream_nodes[sid] = holder
