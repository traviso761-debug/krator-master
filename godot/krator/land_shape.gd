extends RefCounted
## THE LAND'S MIDDLE SHAPES (2026-12-25, the owner: "how does micro terrain look now? wanting to get every place up to the quality of the
## hero slice"). The bake holds a height every 16 m and the ground underfoot (krator/near_ground.gd) its tufts and stones to three metres:
## whatever lies between, a swell to walk over, a knoll to stand on, a spur and the gully beside it, was missing, and every place was a
## smooth sheet to its horizon. Here it is worked out, for a place at a time or a chunk of the ground at a time, and added to the bake's own height
## before the ground's cuts (krator/eh_region_ground.gd _heights_fast and _region_h). So the drawn chunks, the ground underfoot, what the
## feet and the collision stand on, and whatever grows or lies there all have the one ground.
##
##   swells    a rolling ground, some 90, 38 and 17 m from crest to crest
##   knolls    low hills by themselves, in groups, drawn out along the country's strike: long on one side, broken off on the other
##   gullies   ribs and the gullies between them down a slope, 180, 64 and 24 m apart: the ones the ground's shader paints past these
##             rings (lib/biome_soils.gdshaderinc bs_gullies), in the same places, so what is painted there stands there when one comes
##   washes    dry channels winding through level ground
##
##   humps     a metre high at most, and small knolls: the low ones, which come much nearer to what stands
##   shoulders along the trails (krator/land_ways.gd): a trail keeps the bake's own level, and the ground beside it stands a hand to two feet
##             over it, here on one side and there on the other, so it lies in a wide shallow trough. (--old-trails: held far off them, and none)
##
## How much of each a place has is its biome's (data/xanadu-sphere/terrain_rules.json, "land"), passing over with the biomes' own borders. None within HOLD metres of
## what stands: the towns, the stations, the trails, the cuts (openworld/<land>/stands.json and the drawn index), the rivers' beds and their
## banks; none at a lake's level or under it. Their ground is the bake's to the millimetre. The low ones begin LOW metres from what stands, and
## run through a station's own square: its builder seats what it sets down on the land as it finds it, so there only the pieces too wide or too
## stiff to lie on a hump hold them off, and its waters (data/<land>/solids.json, found by godot/tools/stand_pieces.gd and
## openworld/xanadu-sphere/tools/stand_solids.py: RUN THEM AGAIN when a station is changed. Without that file a station holds its square whole).
## In the scene's frame. Read only once it is made: any worker may ask it. Off: --no-land-shape; --no-station-humps leaves the stations' squares.
## tests/xanadu_land_shape_test.gd
##   krator/xa_region_ground.gd set_land_shape(LandShape.make(region, "res://data/xanadu-sphere/stands.json")), before anything asks a height

const BiomeSoils := preload("res://krator/biome_soils.gd")
const BiomeLie := preload("res://krator/biome_lie.gd")
const LandWays := preload("res://krator/land_ways.gd")
const VERSION := 4
const SOLIDS := "solids.json"
const TOWNS := "town_solids.json"
const LV_MAX := 2                   # the rings that have it: 4, 8 and 16 m from vertex to vertex, to 4 km
const BLOCK := 256.0                # metres: the square worked out at once and kept
const POST := 32.0                  # metres between the posts that hold how much of each shape a place has
const NP := 9                       # posts a side of a block
const NG := 18                      # the bake's own posts a side of a block (16 m, and the scene's zero may lie between two)
const PV := 5                       # numbers a post: how free it is, swell, gullies, washes, the ground's broadest light and dark
const BLOCKS := 32000               # as many are kept (continent-wide Level-5 shore fit touches >6,000 blocks)
const HOLD := 40.0                  # metres round what stands that stay as they are
const FADE := 130.0                 # and over which the shapes come in
const RIVER := 45.0                 # past half a river's width
const TRAIL := 72.0                 # half a trail's bench and the cut above it (openworld/xanadu-sphere/tools/bake_natural_land.py TRAIL_HALF)
# THE LOW ONES: metres from what stands where they begin and where they are whole, past half a river's width, half a trail's bench, and over a
# lake's level
const LOW := Vector2(6.0, 22.0)
const NM := 65                      # posts a side of the block's mask that says how free for them a place is, MASK metres apart (LOW.x is past a
const MASK := 4.0                   # square's diagonal, so between the posts too nothing under what stands is touched)
const RIVER_LOW := 6.0
const TRAIL_LOW := 3.0
# A TRAIL that is worn into the ground (krator/land_ways.gd): the high shapes begin 12 m from its middle (HOLD less this); the low ones begin and are
# whole these many metres from it; its shoulders rise from the first to the second, stand to the third and are gone at the fourth, as high as WAY_H
const WAY_HIGH := -28.0
const WAY_LOW := Vector2(1.4, 8.0)
const WAY_BANK := Vector4(1.8, 6.5, 9.0, 17.0)
const WAY_H := Vector2(0.08, 0.62)
const SHORE_LOW := Vector2(0.5, 2.2)
const WATER := Vector2(6.0, 30.0)   # metres past a station's water as far as its level counts
const HELD := 0.62                  # and how high the humps are on held ground beside those of open country
const PIN_R := 110.0
const LINE := 48.0
const BIN := 512.0
const REACH := HOLD + FADE
const SHORE := Vector2(1.5, 7.0)    # metres over a lake's level: where the shapes begin, and where they are whole
const DEEP_M := Vector2(40.0, 70.0) # and metres under it, on a bed nobody sees (so that no ground steps where a box ends)
const LAKE := Vector2(240.0, 560.0) # metres past a lake's own box: as far as its level counts in full, and at all
const DEFAULT := {"swell": 1.0, "knolls": 0.6, "gullies": 1.0, "washes": 0.3}
const GULLY := [180.0, 64.0, 24.0]
const TILT := [1.10, 0.74, 0.44]    # how far the shader's gullies tilt the ground, and how deep these are cut beside that
const DEPTH := [0.26, 0.60, 0.80]
const CAV := [0.55, 0.35, 0.18]     # and how much each darkens its floor there
const KNOLL_CELL := [148.0, 61.0]   # the two sizes of knoll: a cell that may hold one, its reach and its height, metres
const KNOLL_R := [Vector2(24.0, 50.0), Vector2(8.0, 19.0)]
const KNOLL_H := [Vector2(2.4, 9.0), Vector2(0.6, 2.8)]
const KV := 9                       # numbers a knoll: x, z, reach, height, its way (cos, sin), how drawn out, the box half, its cell's key

var stats := {"blocks": 0, "stands": 0, "ms": 0.0}
var open := false                   # the low ones run through the stations' squares
var _off := Vector2.ZERO
var _lie: RefCounted = null
var _rows := PackedFloat32Array()   # a biome's four, by fours
var _box := PackedFloat32Array()    # x0 z0 x1 z1
var _disc := PackedFloat32Array()   # x z r
var _box_w := PackedByteArray()     # for whom each of them stands: 1 the high shapes, 2 the low ones, 3 both
var _disc_w := PackedByteArray()
var _seg := PackedFloat32Array()    # ax az bx bz half, half for the low shapes
var _lake := PackedFloat32Array()   # x0 z0 x1 z1 level
var _water := PackedFloat32Array()  # the same of the stations' own waters
var _bins := {}                     # Vector2i -> Bin
var _ways: RefCounted = null        # the trails that are worn into the ground, as they were when this was made
var _wide := FastNoiseLite.new()
var _mid := FastNoiseLite.new()
var _fine := FastNoiseLite.new()
var _bend := FastNoiseLite.new()
var _bend2 := FastNoiseLite.new()
var _crowd := FastNoiseLite.new()
var _strike := FastNoiseLite.new()
var _wash := FastNoiseLite.new()
var _blocks := {}
var _mx := Mutex.new()


# which of them are near a square of BIN metres
class Bin:
	var box := PackedInt32Array()
	var disc := PackedInt32Array()
	var seg := PackedInt32Array()
	var lake := PackedInt32Array()
	var water := PackedInt32Array()


class Block:
	var p := PackedFloat32Array()   # NP x NP posts of PV
	var k := PackedFloat32Array()   # the knolls that reach it
	var l := PackedFloat32Array()   # the lakes whose level may count here, as _lake has them
	var w := PackedFloat32Array()   # and the stations' waters
	var m := PackedFloat32Array()   # how free a place is for the low shapes, NM x NM posts; empty: wholly, one 0: not at all
	var s := PackedFloat32Array()   # the trails' shoulders, metres, at the same posts; empty: no trail near
	var g := PackedVector2Array()   # the ground's slope at the bake's posts, NG x NG of them
	var gi := 0                     # the first of them
	var gj := 0
	var none := false               # held whole


## what a chunk kept on disk depends on (krator/kbuild_cache.gd): the rules, what stands, the lakes. (This script's own text is in the key)
func cache_state() -> Array:
	return [VERSION, _off, _rows, _box, _disc, _box_w, _disc_w, _seg, _lake, _water, _ways.call("cache_state") if _ways != null else 0]


static func wanted() -> bool:
	return BiomeSoils.wanted() and not OS.get_cmdline_user_args().has("--no-land-shape")


## the shapes of a drawn land: gr its ground (krator/xa_region_ground.gd) with its data read and nothing built, stands the file that says what
## stands on it, map its control map. null when a file is missing
static func make(gr: RefCounted, stands: String, map := BiomeSoils.MAP) -> RefCounted:
	var t0 := Time.get_ticks_usec()
	var st: Variant = JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path(stands)))
	var solid := stands.get_base_dir().path_join(SOLIDS)
	var so: Variant = JSON.parse_string(FileAccess.get_file_as_string(solid)) if FileAccess.file_exists(solid) else null
	var town := stands.get_base_dir().path_join(TOWNS)
	var tw: Variant = JSON.parse_string(FileAccess.get_file_as_string(town)) if FileAccess.file_exists(town) else null
	var off: Vector2 = gr.get("off")
	var lie := BiomeLie.make(off, map)
	if not st is Dictionary or lie == null:
		push_warning("land_shape: %s or the biomes' map is missing: the land keeps its bake's own shape" % stands)
		return null
	var o: RefCounted = (load("res://krator/land_shape.gd") as GDScript).new()
	o.call("_set_up", gr, st, so if so is Dictionary else {}, (tw as Dictionary).get("towns", {}) if tw is Dictionary else {}, lie, off)
	(o.get("stats") as Dictionary)["ms"] = snappedf((Time.get_ticks_usec() - t0) / 1000.0, 0.1)
	return o


func _set_up(gr: RefCounted, st: Dictionary, so: Dictionary, towns: Dictionary, lie: RefCounted, off: Vector2) -> void:
	_off = off
	_lie = lie
	var rules := BiomeSoils.read(BiomeSoils.RULES)
	for id: String in lie.get("ids"):
		var s: Dictionary = ((rules["biomes"] as Dictionary)[id] as Dictionary).get("land", {})
		for k: String in ["swell", "knolls", "gullies", "washes"]:
			_rows.append(float(s.get(k, DEFAULT[k])))
	_noises()
	# WHAT STANDS, in the scene's frame
	if OS.get_cmdline_user_args().has("--open-stations"):      # (as tools/stand_pieces.gd wants them: nothing in them held)
		so = {"solids": [], "waters": []}
	open = so.has("solids") and not OS.get_cmdline_user_args().has("--no-station-humps")
	var cuts: Array[Rect2] = []       # where a town's own ground is laid: all of it, houses, yards and lanes
	for b: Array in st.get("boxes", []):
		var r := Rect2(float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - float(b[0]), float(b[3]) - float(b[1]))
		if str(b[-1]).begins_with("cut:"):
			cuts.append(r)
		_add_box(r.position.x, r.position.y, r.end.x, r.end.y, 1 if open and soft(str(b[-1])) else 3)
	for d: Array in st.get("discs", []):
		_add_disc(float(d[0]) - off.x, float(d[1]) - off.y, float(d[2]), 1 if open and soft(str(d[-1])) else 3)
	for b: Array in so.get("solids", []) if open else []:
		_add_box(float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - off.x, float(b[3]) - off.y, 2)
	for w: Array in so.get("waters", []) if open else []:
		_water.append_array([float(w[0]) - off.x, float(w[1]) - off.y, float(w[2]) - off.x, float(w[3]) - off.y, float(w[4])])
	for p: Array in st.get("pits", []):
		_add_disc(float(p[0]) - off.x, float(p[1]) - off.y, float(p[3]), 3)
	for l: Dictionary in st.get("lines", []):
		_line(l["pts"], float(l["half"]), TRAIL_LOW, off)
	var idx: Dictionary = gr.get("idx")
	# the country round a town, out to its edge: no high shape, and the low ones up to its own ground, or up to its houses and lanes where it lays
	# none and they are written down (tools/town_solids.gd). Any other is held whole
	for n: String in idx.get("towns", {}):
		var v: Array = idx["towns"][n]
		var c := Vector2(float(v[0]), float(v[1])) - off
		var known := towns.has(n)
		for b: Array in towns.get(n, []):
			_add_box(float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - off.x, float(b[3]) - off.y, 2)
		for r in cuts:
			known = known or r.has_point(c) or r.get_center().distance_to(c) < float(v[3])
		_add_disc(c.x, c.y, float(v[3]), 1 if open and known else 3)
	var ways: Variant = gr.get("land_ways")
	_ways = (ways as RefCounted).call("frozen") if ways != null else null
	for t: Dictionary in idx.get("trails", []):
		_line(t["pts"], TRAIL if _ways == null else WAY_HIGH, TRAIL_LOW if _ways == null else -1.0e5, off)
	for x: String in ["se_expansion", "west_expansion", "high_rift_expansion"]:
		var pins: Dictionary = (idx.get(x, {}) as Dictionary).get("pins", {})
		for n: String in pins:
			var at: Array = (pins[n] as Dictionary)["drawn"]
			_add_disc(float(at[0]) - off.x, float(at[1]) - off.y, PIN_R, 1 if open and soft(n) else 3)
	for p: Dictionary in ((idx.get("se", {}) as Dictionary).get("stations", {}) as Dictionary).values():
		_add_disc(float((p["drawn"] as Array)[0]) - off.x, float((p["drawn"] as Array)[1]) - off.y, PIN_R, 1 if open else 3)
	var ab: Dictionary = idx.get("abora", {})
	if not ab.is_empty():
		_add_disc(float((ab["centre"] as Array)[0]) - off.x, float((ab["centre"] as Array)[1]) - off.y, float(st.get("abora_r", 1900.0)), 3)
	var lava: Variant = (idx.get("west_expansion", {}) as Dictionary).get("lava")
	if lava is Dictionary and not (lava as Dictionary).is_empty():
		var x0 := float(lava["x0"]) - off.x
		var z0 := float(lava["z0"]) - off.y
		_add_box(x0, z0, x0 + float(lava["nx"]) * float(lava["cell"]), z0 + float(lava["nz"]) * float(lava["cell"]), 3)
	var rb: Variant = st.get("river_box")
	if rb is Array:
		_add_box(float(rb[0]) - off.x, float(rb[1]) - off.y, float(rb[2]) - off.x, float(rb[3]) - off.y, 3)
	for s: Dictionary in gr.get("region_streams"):
		var w := maxf(float(s.get("w", 0.0)) * 0.5, 4.0)
		_line(s["pts"], w + RIVER, w + RIVER_LOW, Vector2.ZERO)
	for i in _box.size() / 4:
		_bin(0, i, _box[i * 4], _box[i * 4 + 1], _box[i * 4 + 2], _box[i * 4 + 3], REACH)
	for i in _disc.size() / 3:
		var r := _disc[i * 3 + 2]
		_bin(1, i, _disc[i * 3] - r, _disc[i * 3 + 1] - r, _disc[i * 3] + r, _disc[i * 3 + 1] + r, REACH)
	for i in _seg.size() / 6:
		var h := _seg[i * 6 + 4]
		_bin(2, i, minf(_seg[i * 6], _seg[i * 6 + 2]) - h, minf(_seg[i * 6 + 1], _seg[i * 6 + 3]) - h, maxf(_seg[i * 6], _seg[i * 6 + 2]) + h, maxf(_seg[i * 6 + 1], _seg[i * 6 + 3]) + h, REACH)
	stats["stands"] = _box.size() / 4 + _disc.size() / 3 + _seg.size() / 6
	# the lakes as the bake has them (what the game does to one of them lies in the stands' boxes)
	for l: Dictionary in gr.get("region_lakes"):
		var b: Array = l["box"]
		_lake.append_array([float(b[0]), float(b[1]), float(b[2]), float(b[3]), float(l["level"])])
	for i in _lake.size() / 5:
		_bin(3, i, _lake[i * 5], _lake[i * 5 + 1], _lake[i * 5 + 2], _lake[i * 5 + 3], LAKE.y)
	for i in _water.size() / 5:
		_bin(4, i, _water[i * 5], _water[i * 5 + 1], _water[i * 5 + 2], _water[i * 5 + 3], WATER.y)


## whether what stands under this name in the stands (tools/xanadu_stands.gd) is a station's square, the ground it lays there or its pin; or the
## basin that is raised between Erehwon and Theodiga, on which the low ones lie (krator/xa_region_ground.gd _filled); or a land brought out for a
## cliff to be cut in (add_land: the table by the Great Cataract)
static func soft(n: String) -> bool:
	return n == "station" or n.begins_with("station:") or n.begins_with("shape:station:") or n.begins_with("shape:oh.") or n.begins_with("land:") or n == "fill"


func _add_box(x0: float, z0: float, x1: float, z1: float, w: int) -> void:
	_box.append_array([x0, z0, x1, z1])
	_box_w.append(w)


func _add_disc(x: float, z: float, r: float, w: int) -> void:
	_disc.append_array([x, z, r])
	_disc_w.append(w)


func _noises() -> void:
	var k := 0
	for q: Array in [[_wide, 1.0 / 92.0, 2, 0.42], [_mid, 1.0 / 38.0, 1, 0.5], [_fine, 1.0 / 17.0, 1, 0.5], [_bend, 1.0 / 27.0, 2, 0.5], [_bend2, 1.0 / 27.0, 2, 0.5],
			[_crowd, 1.0 / 520.0, 2, 0.5], [_strike, 1.0 / 2600.0, 1, 0.5], [_wash, 1.0 / 210.0, 1, 0.5]]:
		var n: FastNoiseLite = q[0]
		n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		n.seed = 7741 + 131 * k
		n.frequency = q[1]
		n.fractal_type = FastNoiseLite.FRACTAL_FBM if int(q[2]) > 1 else FastNoiseLite.FRACTAL_NONE
		n.fractal_octaves = q[2]
		n.fractal_gain = q[3]
		n.fractal_lacunarity = 2.3
		k += 1
	for n: FastNoiseLite in [_wide, _wash]:
		n.domain_warp_enabled = true
		n.domain_warp_type = FastNoiseLite.DOMAIN_WARP_SIMPLEX
		n.domain_warp_frequency = 1.0 / 74.0
		n.domain_warp_amplitude = 15.0
		n.domain_warp_fractal_type = FastNoiseLite.DOMAIN_WARP_FRACTAL_NONE


# a river's line has a point every few metres: every one LINE metres or more from the last is as good, and its strip that much wider
func _line(pts: Array, half: float, low: float, off: Vector2) -> void:
	if pts.is_empty():
		return
	var ax := float(pts[0][0]) - off.x
	var az := float(pts[0][1]) - off.y
	var bent := 0.0
	for i in range(1, pts.size()):
		var bx := float(pts[i][0]) - off.x
		var bz := float(pts[i][1]) - off.y
		if i < pts.size() - 1 and absf(bx - ax) + absf(bz - az) < LINE:
			bent = LINE * 0.25
			continue
		_seg.append_array([ax, az, bx, bz, half + bent, low + bent])
		ax = bx
		az = bz
		bent = 0.0


func _bin(kind: int, i: int, x0: float, z0: float, x1: float, z1: float, far: float) -> void:
	for bj in range(floori((z0 - far) / BIN), floori((z1 + far) / BIN) + 1):
		for bi in range(floori((x0 - far) / BIN), floori((x1 + far) / BIN) + 1):
			var k := Vector2i(bi, bj)
			var b: Bin = _bins.get(k)
			if b == null:
				b = Bin.new()
				_bins[k] = b
			match kind:
				0: b.box.append(i)
				1: b.disc.append(i)
				2: b.seg.append(i)
				3: b.lake.append(i)
				4: b.water.append(i)


## the metres from a place to the nearest thing that stands, as far as REACH
func clear_at(x: float, z: float) -> float:
	return clear_of(x, z).x


## the same, and in y as the low shapes count it (a trail and a river are narrower for them)
func clear_of(x: float, z: float) -> Vector2:
	var L: Bin = _bins.get(Vector2i(floori(x / BIN), floori(z / BIN)))
	if L == null:
		return Vector2(REACH, REACH)
	var d := REACH
	var low := REACH
	for i in L.box:
		var o := i * 4
		var dx := maxf(maxf(_box[o] - x, x - _box[o + 2]), 0.0)
		var dz := maxf(maxf(_box[o + 1] - z, z - _box[o + 3]), 0.0)
		if dx < REACH and dz < REACH:
			var l := sqrt(dx * dx + dz * dz)
			if _box_w[i] & 1:
				d = minf(d, l)
			if _box_w[i] & 2:
				low = minf(low, l)
	for i in L.disc:
		var o := i * 3
		var dx := _disc[o] - x
		var dz := _disc[o + 1] - z
		var l := sqrt(dx * dx + dz * dz) - _disc[o + 2]
		if _disc_w[i] & 1:
			d = minf(d, l)
		if _disc_w[i] & 2:
			low = minf(low, l)
	for i in L.seg:
		var o := i * 6
		var ax := _seg[o]
		var az := _seg[o + 1]
		var ux := _seg[o + 2] - ax
		var uz := _seg[o + 3] - az
		var px := x - ax
		var pz := z - az
		var t := clampf((px * ux + pz * uz) / maxf(ux * ux + uz * uz, 0.01), 0.0, 1.0)
		px -= ux * t
		pz -= uz * t
		var l := sqrt(px * px + pz * pz)
		d = minf(d, l - _seg[o + 4])
		low = minf(low, l - _seg[o + 5])
	return Vector2(maxf(d, 0.0), maxf(low, 0.0))


# ------------------------------------------------------------------------------------------------------------------ a block of the land
func _block(gr: RefCounted, bi: int, bj: int) -> Block:
	var key := Vector2i(bi, bj)
	_mx.lock()
	var b: Variant = _blocks.get(key)
	_mx.unlock()
	if b != null:
		return b
	var n := _work_out(gr, bi, bj)
	_mx.lock()
	if _blocks.size() > BLOCKS:
		_blocks = {}
	_blocks[key] = n
	stats["blocks"] = int(stats["blocks"]) + 1
	_mx.unlock()
	return n


func _work_out(gr: RefCounted, bi: int, bj: int) -> Block:
	var b := Block.new()
	var x0 := bi * BLOCK
	var z0 := bj * BLOCK
	b.m = _low_mask(x0, z0)
	if b.m.size() == 1:           # (what holds the low ones off holds the high ones off further out)
		b.none = true
		return b
	b.p.resize(NP * NP * PV)
	for j in NP:
		for i in NP:
			var x := x0 + i * POST
			var z := z0 + j * POST
			var o := (j * NP + i) * PV
			b.p[o] = smoothstep(HOLD, REACH, clear_of(x, z).x)
			b.p[o + 4] = BiomeLie.vn(x * BiomeLie.MACRO, z * BiomeLie.MACRO) * 0.6 + BiomeLie.vn(x * BiomeLie.MACRO * 3.7, z * BiomeLie.MACRO * 3.7) * 0.4
			var p: Vector4 = _lie.biomes(x, z)
			var ra := int(p.x) * 4
			var rb := int(p.y) * 4
			for q in 3:
				var k := q + mini(q, 1)      # (the knolls' share is asked where a knoll stands)
				b.p[o + 1 + q] = lerpf(_rows[ra + k], _rows[rb + k], p.z)
			# (calm stretches, and others all hummocks)
			b.p[o + 1] *= lerpf(0.42, 1.55, smoothstep(-0.38, 0.36, _crowd.get_noise_2d(x * 1.7 - 5000.0, z * 1.7 + 3100.0)))
	# the bake's slope at its own posts, each from its neighbours'
	var lt := {}
	b.gi = floori((x0 + _off.x) / 16.0)
	b.gj = floori((z0 + _off.y) / 16.0)
	var G := _grid(gr, b.gi - 1, b.gj - 1, NG + 2, NG + 2, lt)
	b.g.resize(NG * NG)
	if not G.is_empty():
		for j in NG:
			for i in NG:
				var o := (j + 1) * (NG + 2) + i + 1
				b.g[j * NG + i] = Vector2((G[o + 1] - G[o - 1]) / 32.0, (G[o + NG + 2] - G[o - NG - 2]) / 32.0)
	if _ways != null:
		_by_ways(b, x0, z0)
	# the lakes near enough
	var L: Bin = _bins.get(Vector2i(floori(x0 / BIN), floori(z0 / BIN)))
	if L != null:
		for i in L.lake:
			var o := i * 5
			if _lake[o] - LAKE.y < x0 + BLOCK and _lake[o + 2] + LAKE.y > x0 and _lake[o + 1] - LAKE.y < z0 + BLOCK and _lake[o + 3] + LAKE.y > z0:
				b.l.append_array(_lake.slice(o, o + 5))
		for i in L.water:
			var o := i * 5
			if _water[o] - WATER.y < x0 + BLOCK and _water[o + 2] + WATER.y > x0 and _water[o + 1] - WATER.y < z0 + BLOCK and _water[o + 3] + WATER.y > z0:
				b.w.append_array(_water.slice(o, o + 5))
	for s in 2:
		var cell: float = KNOLL_CELL[s]
		var far: float = (KNOLL_R[s] as Vector2).y * 2.6 + 8.0
		for cj in range(floori((z0 - far) / cell), floori((z0 + BLOCK + far) / cell) + 1):
			for ci in range(floori((x0 - far) / cell), floori((x0 + BLOCK + far) / cell) + 1):
				var k := _knoll_of(gr, s, ci, cj, lt, x0, z0)
				if not k.is_empty():
					b.k.append_array(k)
	return b


# how free for the low shapes the places of a block are, at posts MASK metres apart (Block.m)
func _low_mask(x0: float, z0: float) -> PackedFloat32Array:
	var L: Bin = _bins.get(Vector2i(floori(x0 / BIN), floori(z0 / BIN)))
	var D := PackedFloat32Array()        # the metres to what stands
	if L == null:
		return D
	var far := LOW.y
	for i in L.box:
		if _box_w[i] & 2 == 0:
			continue
		var o := i * 4
		var ax := _box[o] - x0
		var az := _box[o + 1] - z0
		var bx := _box[o + 2] - x0
		var bz := _box[o + 3] - z0
		if ax <= 0.0 and az <= 0.0 and bx >= BLOCK and bz >= BLOCK:
			return PackedFloat32Array([0.0])
		if ax - far >= BLOCK or bx + far <= 0.0 or az - far >= BLOCK or bz + far <= 0.0:
			continue
		if D.is_empty():
			D.resize(NM * NM)
			D.fill(far)
		for j in range(maxi(ceili((az - far) / MASK), 0), mini(floori((bz + far) / MASK), NM - 1) + 1):
			var dz := maxf(maxf(az - j * MASK, j * MASK - bz), 0.0)
			for k in range(maxi(ceili((ax - far) / MASK), 0), mini(floori((bx + far) / MASK), NM - 1) + 1):
				var dx := maxf(maxf(ax - k * MASK, k * MASK - bx), 0.0)
				D[j * NM + k] = minf(D[j * NM + k], sqrt(dx * dx + dz * dz))
	for i in L.disc.size() + L.seg.size():
		var ax := 0.0
		var az := 0.0
		var ux := 0.0
		var uz := 0.0
		var r := 0.0
		if i < L.disc.size():
			if _disc_w[L.disc[i]] & 2 == 0:
				continue
			var o := L.disc[i] * 3
			ax = _disc[o] - x0
			az = _disc[o + 1] - z0
			r = _disc[o + 2]
		else:
			var o := L.seg[i - L.disc.size()] * 6
			ax = _seg[o] - x0
			az = _seg[o + 1] - z0
			ux = _seg[o + 2] - _seg[o]
			uz = _seg[o + 3] - _seg[o + 1]
			r = _seg[o + 5]
		var w := r + far
		var lx := minf(ax, ax + ux) - w
		var hx := maxf(ax, ax + ux) + w
		var lz := minf(az, az + uz) - w
		var hz := maxf(az, az + uz) + w
		if lx >= BLOCK or hx <= 0.0 or lz >= BLOCK or hz <= 0.0:
			continue
		if D.is_empty():
			D.resize(NM * NM)
			D.fill(far)
		var uu := maxf(ux * ux + uz * uz, 0.01)
		for j in range(maxi(ceili(lz / MASK), 0), mini(floori(hz / MASK), NM - 1) + 1):
			for k in range(maxi(ceili(lx / MASK), 0), mini(floori(hx / MASK), NM - 1) + 1):
				var px := k * MASK - ax
				var pz := j * MASK - az
				var t := clampf((px * ux + pz * uz) / uu, 0.0, 1.0)
				px -= ux * t
				pz -= uz * t
				D[j * NM + k] = minf(D[j * NM + k], sqrt(px * px + pz * pz) - r)
	var most := 0.0
	for i in D.size():
		D[i] = smoothstep(LOW.x, LOW.y, D[i])
		most = maxf(most, D[i])
	return D if D.is_empty() or most > 0.0 else PackedFloat32Array([0.0])


# the trails in a block: the low shapes held off them, and the shoulders beside them where nothing else holds the ground
func _by_ways(b: Block, x0: float, z0: float) -> void:
	var D: PackedFloat32Array = _ways.call("grid", NM, MASK, x0, z0, WAY_BANK.w, LandWays.SHAPED)
	if D.is_empty():
		return
	if b.m.is_empty():
		b.m.resize(NM * NM)
		b.m.fill(1.0)
	b.s.resize(NM * NM)
	for j in NM:
		for i in NM:
			var a := j * NM + i
			var d := absf(D[a])
			if d >= WAY_BANK.w:
				continue
			var x := x0 + i * MASK
			var z := z0 + j * MASK
			if d > WAY_BANK.x and b.m[a] > 0.0:
				var g := b.g[mini(roundi((z + _off.y) / 16.0) - b.gj, NG - 1) * NG + mini(roundi((x + _off.x) / 16.0) - b.gi, NG - 1)].length()
				b.s[a] = b.m[a] * lerpf(WAY_H.x, WAY_H.y, smoothstep(-0.30, 0.42, _mid.get_noise_2d(x * 1.1 + 700.0, z * 1.1 - 300.0))) * smoothstep(WAY_BANK.x, WAY_BANK.y, d) \
					* (1.0 - smoothstep(WAY_BANK.z, WAY_BANK.w, d)) * (1.0 - smoothstep(0.12, 0.36, g))
			b.m[a] *= smoothstep(WAY_LOW.x, WAY_LOW.y, d)


# the mask at a place, x and z metres from its block's corner
static func _mask_at(m: PackedFloat32Array, x: float, z: float) -> float:
	x /= MASK
	z /= MASK
	var i := clampi(int(x), 0, NM - 2)
	var j := clampi(int(z), 0, NM - 2)
	x -= i
	z -= j
	var o := j * NM + i
	return (m[o] * (1.0 - x) + m[o + 1] * x) * (1.0 - z) + (m[o + NM] * (1.0 - x) + m[o + NM + 1] * x) * z


static func _r(i: int, j: int, s: int) -> float:
	var h := ((i * 73856093) ^ (j * 19349663) ^ (s * 83492791)) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	h = ((h ^ (h >> 16)) * 2246822519) & 0xFFFFFFFF
	return float((h ^ (h >> 13)) & 0xFFFFFF) / 16777216.0


# the knoll a cell holds, or none: they stand in groups with empty country between, along the strike, the steep sides all to one hand
func _knoll_of(gr: RefCounted, s: int, i: int, j: int, lt: Variant = null, bx0 := -INF, bz0 := -INF) -> PackedFloat32Array:
	var q := 100 * s
	var cell: float = KNOLL_CELL[s]
	var x := (i + 0.12 + 0.76 * _r(i, j, q + 1)) * cell
	var z := (j + 0.12 + 0.76 * _r(i, j, q + 2)) * cell
	var big := pow(_r(i, j, q + 4), 1.7)
	var r := lerpf((KNOLL_R[s] as Vector2).x, (KNOLL_R[s] as Vector2).y, big)
	var long := 1.0 + 1.2 * _r(i, j, q + 6)
	var half := r * maxf(long, 1.25) * 1.12 + 7.0
	if bx0 > -INF and (x + half <= bx0 or x - half >= bx0 + BLOCK or z + half <= bz0 or z - half >= bz0 + BLOCK):
		return PackedFloat32Array()
	var crowd := smoothstep(-0.18, 0.34, _crowd.get_noise_2d(x, z))
	var luck := _r(i, j, q + 3)
	if luck > crowd * 1.2:
		return PackedFloat32Array()
	var p: Vector4 = _lie.biomes(x, z)
	if luck > crowd * 1.2 * lerpf(_rows[int(p.x) * 4 + 1], _rows[int(p.y) * 4 + 1], p.z):
		return PackedFloat32Array()
	var h := lerpf((KNOLL_H[s] as Vector2).x, (KNOLL_H[s] as Vector2).y, clampf(0.75 * big + 0.5 * pow(_r(i, j, q + 5), 1.5) - 0.1, 0.0, 1.0))
	var way := PI * 2.0 * _strike.get_noise_2d(x, z) + 0.7 * (_r(i, j, q + 7) - 0.5)
	var c := clear_of(x, z)
	if c.x < minf(HOLD + half, REACH - 1.0) if s == 0 else c.y < LOW.x + half:
		return PackedFloat32Array()
	if s == 1 and _ways != null and absf(float(_ways.call("near", x, z, 24.0, LandWays.SHAPED))) < minf(4.0 + 0.8 * r, 23.0):      # (a trail goes round one)
		return PackedFloat32Array()
	# (on level ground or a gentle side, and out of the lakes)
	var g := _posts(gr, x, z, lt)
	if is_nan(g.x) or Vector2(g.y, g.z).length() > 0.34:
		return PackedFloat32Array()
	var L: Bin = _bins.get(Vector2i(floori(x / BIN), floori(z / BIN)))
	if L != null:
		for l in L.lake:
			var o := l * 5
			if g.x < _lake[o + 4] + (SHORE.y if s == 0 else SHORE_LOW.y) + 1.0 and x > _lake[o] - LAKE.y and x < _lake[o + 2] + LAKE.y and z > _lake[o + 1] - LAKE.y and z < _lake[o + 3] + LAKE.y:
				return PackedFloat32Array()
	return PackedFloat32Array([x, z, r, h, cos(way), sin(way), long, half, float(((i & 0x7FF) << 12) | ((j & 0x7FF) << 1) | s)])


# the bake's own ground at a place, off its 16 m posts read straight: x its height, y and z its slope east and south
func _posts(gr: RefCounted, x: float, z: float, lt: Variant = null) -> Vector3:
	var e: float = gr._tile_bilinear(x + _off.x + 16.0, z + _off.y, lt)
	var w: float = gr._tile_bilinear(x + _off.x - 16.0, z + _off.y, lt)
	var n: float = gr._tile_bilinear(x + _off.x, z + _off.y - 16.0, lt)
	var s: float = gr._tile_bilinear(x + _off.x, z + _off.y + 16.0, lt)
	return Vector3(0.25 * (e + w + n + s), (e - w) / 32.0, (s - n) / 32.0)


# ------------------------------------------------------------------------------------------------------------------- what they add
# a knoll's own height at a place (k at o in K)
func _knoll(K: PackedFloat32Array, o: int, x: float, z: float) -> float:
	var dx := x - K[o]
	var dz := z - K[o + 1]
	if absf(dx) > K[o + 7] or absf(dz) > K[o + 7]:
		return 0.0
	var r := K[o + 2]
	dx += _bend.get_noise_2d(x, z) * (0.22 * r + 2.0)
	dz += _bend2.get_noise_2d(x, z) * (0.22 * r + 2.0)
	var u := dx * K[o + 4] + dz * K[o + 5]
	var v := (dz * K[o + 4] - dx * K[o + 5]) / K[o + 6]
	u *= 1.55 if u > 0.0 else 0.84          # broken off on one side, long on the other
	var t := 1.0 - (u * u + v * v) / (r * r)
	if t <= 0.0:
		return 0.0
	return K[o + 3] * t * t * (3.0 - 2.0 * t)


# ribs and gullies down a slope (gx, gz: the way the ground rises, a metre), as lib/biome_soils.gdshaderinc bs_gullies paints them.
# As much is laid on the ribs as is cut out between them (the mean of log(1.25 + cos) is 0). y: how deep in one the place lies, as the shader counts it
func _gullies(x: float, z: float, gx: float, gz: float, macro: float, most: int) -> Vector2:
	var wx := -gx
	var wz := -gz
	var spur := 0.62 * (0.35 + 0.81 * smoothstep(0.30, 0.62, macro))
	var out := 0.0
	var cav := 0.0
	for oc in most:
		var wl: float = GULLY[oc]
		var ax := -wz + 1.0e-5
		var az := wx
		var l := 1.0 / sqrt(ax * ax + az * az)
		ax *= l
		az *= l
		var px := x / wl + 41.0 * (oc + 1) + (macro - 0.5) * 1.1
		var pz := z / wl + 3.0 * (oc + 1) - (macro - 0.5) * 0.85
		var ix := floorf(px)
		var iz := floorf(pz)
		var fx := px - ix
		var fz := pz - iz
		var u := fx * fx * (3.0 - 2.0 * fx)
		var v := fz * fz * (3.0 - 2.0 * fz)
		var x0 := (int(ix) * 73856093) & 0xFFFFFFFF
		var x1 := (x0 + 73856093) & 0xFFFFFFFF
		var z0 := (int(iz) * 19349663) & 0xFFFFFFFF
		var z1 := (z0 + 19349663) & 0xFFFFFFFF
		var d := fx * ax + fz * az
		# (BiomeLie._hf written out, bit for bit: up to twelve calls a place)
		var h0 := x0 ^ z0
		var h1 := x1 ^ z0
		var h2 := x0 ^ z1
		var h3 := x1 ^ z1
		h0 = ((h0 ^ (h0 >> 13)) * 1274126177) & 0xFFFFFFFF
		h1 = ((h1 ^ (h1 >> 13)) * 1274126177) & 0xFFFFFFFF
		h2 = ((h2 ^ (h2 >> 13)) * 1274126177) & 0xFFFFFFFF
		h3 = ((h3 ^ (h3 >> 13)) * 1274126177) & 0xFFFFFFFF
		var t0 := TAU * (float((h0 ^ (h0 >> 16)) & 16777215) / 16777215.0 + d)
		var t1 := TAU * (float((h1 ^ (h1 >> 16)) & 16777215) / 16777215.0 + d - ax)
		var t2 := TAU * (float((h2 ^ (h2 >> 16)) & 16777215) / 16777215.0 + d - az)
		var t3 := TAU * (float((h3 ^ (h3 >> 16)) & 16777215) / 16777215.0 + d - ax - az)
		var w0 := (1.0 - u) * (1.0 - v)
		var w1 := u * (1.0 - v)
		var w2 := (1.0 - u) * v
		var w3 := u * v
		var c := cos(t0) * w0 + cos(t1) * w1 + cos(t2) * w2 + cos(t3) * w3
		var s := sin(t0) * w0 + sin(t1) * w1 + sin(t2) * w2 + sin(t3) * w3
		var n := 0.25 + 0.75 * sqrt(c * c + s * s)
		c /= n
		s /= n
		var tilt: float = TILT[oc]
		out += wl / TAU * tilt * spur * float(DEPTH[oc]) * log(1.25 + c)
		cav += (0.5 - 0.5 * c) * float(CAV[oc])
		var by := s / (1.25 + c) * spur * tilt
		wx += ax * by
		wz += az * by
		spur *= 0.775 + 0.225 * c if oc == 0 else 0.725 + 0.275 * c
	return Vector2(out, cav)


# the humps at a place, s the bake's slope there: round on top, with a crease between two
func _hump(x: float, z: float, s: float, swell: float, lv: int) -> float:
	if lv >= 2 or swell <= 0.0:
		return 0.0
	var flat := 1.0 - smoothstep(0.42, 0.95, s)
	if flat <= 0.0:
		return 0.0
	var m := _mid.get_noise_2d(x, z)
	return (1.9 * sqrt(m * m + 0.004) - 0.62 + 0.62 * _fine.get_noise_2d(x, z)) * swell * flat


# all of them at a place but the knolls: gx, gz the bake's slope there; the rest off the posts (PV). y: how deep in a gully it lies, z: the humps
# apart, the one of them that is low
func _lay(x: float, z: float, gx: float, gz: float, swell: float, gully: float, wash: float, macro: float, lv: int) -> Vector3:
	var s := sqrt(gx * gx + gz * gz)
	var out := 0.0
	var cav := 0.0
	var hump := 0.0
	var flat := 1.0 - smoothstep(0.42, 0.95, s)
	if swell > 0.0 and flat > 0.0:
		out += 2.3 * _wide.get_noise_2d(x, z) * swell * flat
		hump = _hump(x, z, s, swell, lv)
	if gully > 0.0 and s > 0.07:
		var g := _gullies(x, z, gx, gz, macro, 2 if lv == 2 else 3)
		out += g.x * gully * smoothstep(0.07, 0.40, s)
		cav = g.y * minf(gully, 1.0)
	if wash > 0.0 and s < 0.16:
		var n := absf(_wash.get_noise_2d(x, z))
		if n < 0.13:
			out -= 1.5 * wash * (1.0 - smoothstep(0.02, 0.13, n)) * (1.0 - smoothstep(0.06, 0.16, s)) * smoothstep(-0.25, 0.15, _crowd.get_noise_2d(z + 900.0, x - 400.0))
	return Vector3(out, cav, hump)


# what the lakes (L, as _lake has them) leave of the shapes' s metres at a place h high: nothing at a level or near it, and never so much
# cut out of ground over a level that it goes under it
static func _by_lakes(s: float, x: float, z: float, h: float, L: PackedFloat32Array, shore := SHORE, reach := LAKE) -> float:
	for q in range(0, L.size(), 5):
		var up := h - L[q + 4]
		if up > 40.0 or up < -DEEP_M.y:
			continue
		var d := maxf(maxf(L[q] - x, x - L[q + 2]), maxf(L[q + 1] - z, z - L[q + 3]))
		if d >= reach.y:
			continue
		var t := s * (smoothstep(shore.x, shore.y, up) if up > 0.0 else smoothstep(DEEP_M.x, DEEP_M.y, -up))
		if up > 0.0:
			t = maxf(t, -0.8 * maxf(up - shore.x, 0.0))
		s = t if d <= reach.x else lerpf(t, s, smoothstep(reach.x, reach.y, d))
	return s


# whether a lake leaves nothing of any shape at a place h high (_by_lakes with SHORE_LOW): in its water, or half a metre over it. Asked first
# against the 512 m spatial bin, BEFORE _block() works out a 256 m Block: the far rings are fitted to the true shoreline (krator/eh_region_ground.gd
# _fit_wet) by tens of thousands of heights a tile, most of them right at the waterline
func _in_water_at(x: float, z: float, h: float) -> bool:
	if _lake.is_empty():
		return false
	var L: Bin = _bins.get(Vector2i(floori(x / BIN), floori(z / BIN)))
	if L == null:
		return false
	for i in L.lake:
		var o := i * 5
		var up := h - _lake[o + 4]
		if up <= SHORE_LOW.x and up >= -DEEP_M.x and maxf(maxf(_lake[o] - x, x - _lake[o + 2]), maxf(_lake[o + 1] - z, z - _lake[o + 3])) <= LAKE.x:
			return true
	return false


static func _in_water(x: float, z: float, h: float, L: PackedFloat32Array) -> bool:
	for q in range(0, L.size(), 5):
		var up := h - L[q + 4]
		if up <= SHORE_LOW.x and up >= -DEEP_M.x and maxf(maxf(L[q] - x, x - L[q + 2]), maxf(L[q + 1] - z, z - L[q + 3])) <= LAKE.x:
			return true
	return false


## what the shapes add to the bake's height h at a place of the scene, on a ring of the ground
func at(gr: RefCounted, x: float, z: float, h: float, lv: int) -> float:
	if lv > LV_MAX or _in_water_at(x, z, h):
		return 0.0
	var b := _block(gr, floori(x / BLOCK), floori(z / BLOCK))
	if b.none:
		return 0.0
	var v := _both(b, x, z, lv)
	return _sum(v.x, v.y, x, z, h, b.l, b.w)


## the low ones alone, on ground h high that a station has laid over the bake's (krator/xa_region_ground.gd shapes)
func low_at(gr: RefCounted, x: float, z: float, h: float, lv: int) -> float:
	if lv > LV_MAX or _in_water_at(x, z, h):
		return 0.0
	var b := _block(gr, floori(x / BLOCK), floori(z / BLOCK))
	return 0.0 if b.none else _sum(0.0, _both(b, x, z, lv).y, x, z, h, b.l, b.w)


# the high shapes and the low ones at a place, but for the waters
func _both(b: Block, x: float, z: float, lv: int) -> Vector2:
	var fx := x / POST - floorf(x / BLOCK) * (NP - 1)
	var fz := z / POST - floorf(z / BLOCK) * (NP - 1)
	var fx_ := fx * POST
	var fz_ := fz * POST
	var low := 1.0 if b.m.is_empty() else _mask_at(b.m, fx_, fz_)
	if low <= 0.0:
		return Vector2.ZERO
	var i := mini(int(fx), NP - 2)
	var j := mini(int(fz), NP - 2)
	fx -= i
	fz -= j
	var o := (j * NP + i) * PV
	var o2 := o + NP * PV
	var w0 := (1.0 - fx) * (1.0 - fz)
	var w1 := fx * (1.0 - fz)
	var w2 := (1.0 - fx) * fz
	var w3 := fx * fz
	var P := b.p
	var free := P[o] * w0 + P[o + PV] * w1 + P[o2] * w2 + P[o2 + PV] * w3
	var gx := (x + _off.x) / 16.0 - b.gi
	var gz := (z + _off.y) / 16.0 - b.gj
	var gk := int(gz) * NG + int(gx)
	gx -= int(gx)
	gz -= int(gz)
	var g := (b.g[gk] * (1.0 - gx) + b.g[gk + 1] * gx) * (1.0 - gz) + (b.g[gk + NG] * (1.0 - gx) + b.g[gk + NG + 1] * gx) * gz
	var held := free <= 0.0              # (near what stands: the low ones alone, and nothing of the high ones worked out)
	var swell := P[o + 1] * w0 + P[o + PV + 1] * w1 + P[o2 + 1] * w2 + P[o2 + PV + 1] * w3
	var v := Vector3(0.0, 0.0, _hump(x, z, sqrt(g.x * g.x + g.y * g.y), swell, lv)) if held else _lay(x, z, g.x, g.y, swell,
		P[o + 2] * w0 + P[o + PV + 2] * w1 + P[o2 + 2] * w2 + P[o2 + PV + 2] * w3,
		P[o + 3] * w0 + P[o + PV + 3] * w1 + P[o2 + 3] * w2 + P[o2 + PV + 3] * w3, P[o + 4] * w0 + P[o + PV + 4] * w1 + P[o2 + 4] * w2 + P[o2 + PV + 4] * w3, lv)
	var K := b.k
	var top := Vector2.ZERO
	var sum := Vector2.ZERO
	for q in range(0, K.size(), KV):
		if absf(x - K[q]) > K[q + 7] or absf(z - K[q + 1]) > K[q + 7]:      # (out of its reach: most are)
			continue
		var s := int(K[q + 8]) & 1
		if held and s == 0:
			continue
		var one := _knoll(K, q, x, z)
		top[s] = maxf(top[s], one)
		sum[s] += one
	top = 0.75 * top + 0.25 * sum        # (the highest whole and a quarter of the rest, in whatever order they come)
	return Vector2((v.x + top.x) * free, (v.z * lerpf(HELD, 1.0, free) + top.y) * low + (_mask_at(b.s, fx_, fz_) if lv < 2 and not b.s.is_empty() else 0.0))


# the high shapes and the low ones together, beside the lakes (L) and the stations' waters (W)
static func _sum(high: float, low: float, x: float, z: float, h: float, L: PackedFloat32Array, W: PackedFloat32Array) -> float:
	if not L.is_empty():
		high = _by_lakes(high, x, z, h, L)
		low = _by_lakes(low, x, z, h + high, L, SHORE_LOW)
	return high + (low if W.is_empty() else _by_lakes(low, x, z, h + high, W, SHORE_LOW, WATER))


# the bake's 16 m posts, w x h of them from (gi0, gj0); empty where no tile is baked
func _grid(gr: RefCounted, gi0: int, gj0: int, w: int, h: int, lt: Variant = null) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(w * h)
	var per: int = gr.t_per
	var tn: int = gr.t_n
	var lo: float = gr.h_lo
	var hk: float = gr.h_k
	for r in h:
		var gj := gj0 + r
		var tj := floori(float(gj) / per)
		var lj := gj - tj * per
		var last := -999999
		var hb := PackedByteArray()
		for c in w:
			var gi := gi0 + c
			var ti := floori(float(gi) / per)
			if ti != last:
				var t: Dictionary = gr._tile(ti, tj, lt)
				if t.is_empty():
					return PackedFloat32Array()
				hb = t["h"]
				last = ti
			out[r * w + c] = lo + hb.decode_u16((lj * tn + gi - ti * per) * 2) * hk
	return out


## the same over a chunk: H its heights (n a side, cell metres apart, the first at x0, z0 of the scene), added to. W, if given (n x n by twos):
## how far the gullies that stand here are to take the place of the shader's painted ones, and how deep in one each place lies (by that much)
func over(gr: RefCounted, H: PackedFloat32Array, n: int, cell: float, x0: float, z0: float, lv: int, lt: Variant = null, W := PackedFloat32Array()) -> PackedFloat32Array:
	if lv > LV_MAX or H.is_empty():
		return H
	var x1 := x0 + (n - 1) * cell
	var z1 := z0 + (n - 1) * cell
	# the posts under it and the knolls that reach it, out of its blocks
	var pi0 := floori(x0 / POST)
	var pj0 := floori(z0 / POST)
	var pw := floori(x1 / POST) - pi0 + 2
	var ph := floori(z1 / POST) - pj0 + 2
	var P := PackedFloat32Array()
	P.resize(pw * ph * PV)
	var K := PackedFloat32Array()
	var L := PackedFloat32Array()
	var Wt := PackedFloat32Array()
	var M := PackedFloat32Array()        # how free each place is for the low shapes; empty: wholly
	var S := PackedFloat32Array()        # the trails' shoulders; empty: none
	var had := {}
	var most := false
	var by := NP - 1
	for bj in range(floori(float(pj0) / by), floori(float(pj0 + ph - 1) / by) + 1):
		for bi in range(floori(float(pi0) / by), floori(float(pi0 + pw - 1) / by) + 1):
			var b := _block(gr, bi, bj)
			if not b.m.is_empty():
				if M.is_empty():
					M.resize(n * n)
					M.fill(1.0)
				for j in range(maxi(ceili((bj * BLOCK - z0) / cell), 0), mini(floori(((bj + 1) * BLOCK - z0) / cell), n - 1) + 1):
					for i in range(maxi(ceili((bi * BLOCK - x0) / cell), 0), mini(floori(((bi + 1) * BLOCK - x0) / cell), n - 1) + 1):
						M[j * n + i] = 0.0 if b.none else _mask_at(b.m, x0 + i * cell - bi * BLOCK, z0 + j * cell - bj * BLOCK)
			if b.none:
				continue
			if lv < 2 and not b.s.is_empty():
				if S.is_empty():
					S.resize(n * n)
				for j in range(maxi(ceili((bj * BLOCK - z0) / cell), 0), mini(floori(((bj + 1) * BLOCK - z0) / cell), n - 1) + 1):
					for i in range(maxi(ceili((bi * BLOCK - x0) / cell), 0), mini(floori(((bi + 1) * BLOCK - x0) / cell), n - 1) + 1):
						S[j * n + i] = _mask_at(b.s, x0 + i * cell - bi * BLOCK, z0 + j * cell - bj * BLOCK)
			most = true
			for j in range(maxi(pj0, bj * by), mini(pj0 + ph, bj * by + by)):
				for i in range(maxi(pi0, bi * by), mini(pi0 + pw, bi * by + by)):
					var a := ((j - pj0) * pw + i - pi0) * PV
					var o := ((j - bj * by) * NP + i - bi * by) * PV
					for q in PV:
						P[a + q] = b.p[o + q]
			for q in range(0, b.k.size(), KV):
				var id := Vector3(b.k[q], b.k[q + 1], b.k[q + 2])
				if not had.has(id):
					had[id] = true
					K.append_array(b.k.slice(q, q + KV))
			for q in range(0, b.l.size(), 5):
				var id := Vector4(b.l[q], b.l[q + 1], b.l[q + 2], b.l[q + 4])
				if not had.has(id):
					had[id] = true
					L.append_array(b.l.slice(q, q + 5))
			for q in range(0, b.w.size(), 5):
				var id := Vector4(b.w[q], b.w[q + 1], b.w[q + 2], b.w[q + 4])
				if not had.has(id):
					had[id] = true
					Wt.append_array(b.w.slice(q, q + 5))
	if not most:
		return H
	# the slope of every post of the bake under it
	var gi0 := floori((x0 + _off.x) / 16.0)
	var gj0 := floori((z0 + _off.y) / 16.0)
	var gw := floori((x1 + _off.x) / 16.0) - gi0 + 2
	var gh := floori((z1 + _off.y) / 16.0) - gj0 + 2
	var G := _grid(gr, gi0 - 1, gj0 - 1, gw + 2, gh + 2, lt)
	if G.is_empty():
		return H
	var GX := PackedFloat32Array()
	var GZ := PackedFloat32Array()
	GX.resize(gw * gh)
	GZ.resize(gw * gh)
	for j in gh:
		for i in gw:
			var o := (j + 1) * (gw + 2) + i + 1
			GX[j * gw + i] = (G[o + 1] - G[o - 1]) / 32.0
			GZ[j * gw + i] = (G[o + gw + 2] - G[o - gw - 2]) / 32.0
	# the knolls first, each over its own box
	var T := PackedFloat32Array()        # (the large ones' highest and all of them together, then the small ones')
	if not K.is_empty():
		T.resize(n * n * 4)
		for q in range(0, K.size(), KV):
			var r := K[q + 7]
			var s := (int(K[q + 8]) & 1) * 2
			for j in range(maxi(ceili((K[q + 1] - r - z0) / cell), 0), mini(floori((K[q + 1] + r - z0) / cell), n - 1) + 1):
				for i in range(maxi(ceili((K[q] - r - x0) / cell), 0), mini(floori((K[q] + r - x0) / cell), n - 1) + 1):
					var v := _knoll(K, q, x0 + i * cell, z0 + j * cell)
					if v > 0.0:
						var a := (j * n + i) * 4 + s
						T[a] = maxf(T[a], v)
						T[a + 1] += v
	var dry := L.is_empty() and Wt.is_empty()
	for j in n:
		var z := z0 + j * cell
		var pz := z / POST - pj0
		var pj := int(pz)
		pz -= pj
		var gz := (z + _off.y) / 16.0 - gj0
		var gj := int(gz)
		gz -= gj
		for i in n:
			var a := j * n + i
			var low := 1.0 if M.is_empty() else M[a]
			if low <= 0.0:
				continue
			var x := x0 + i * cell
			var px := x / POST - pi0
			var pi := int(px)
			px -= pi
			var o := (pj * pw + pi) * PV
			var o2 := o + pw * PV
			var w0 := (1.0 - px) * (1.0 - pz)
			var w1 := px * (1.0 - pz)
			var w2 := (1.0 - px) * pz
			var w3 := px * pz
			var free := P[o] * w0 + P[o + PV] * w1 + P[o2] * w2 + P[o2 + PV] * w3
			var gx := (x + _off.x) / 16.0 - gi0
			var gi := int(gx)
			gx -= gi
			var k := gj * gw + gi
			var u0 := (1.0 - gx) * (1.0 - gz)
			var u1 := gx * (1.0 - gz)
			var u2 := (1.0 - gx) * gz
			var u3 := gx * gz
			var sx := GX[k] * u0 + GX[k + 1] * u1 + GX[k + gw] * u2 + GX[k + gw + 1] * u3
			var sz := GZ[k] * u0 + GZ[k + 1] * u1 + GZ[k + gw] * u2 + GZ[k + gw + 1] * u3
			var swell := P[o + 1] * w0 + P[o + PV + 1] * w1 + P[o2 + 1] * w2 + P[o2 + PV + 1] * w3
			if free <= 0.0:                   # (the low ones alone, as _both; through a Vector3's 32 bits, as _lay hands them on)
				var lows := Vector3(0.0, 0.0, _hump(x, z, sqrt(sx * sx + sz * sz), swell, lv)).z * HELD
				if not T.is_empty():
					lows += 0.75 * T[a * 4 + 2] + 0.25 * T[a * 4 + 3]
				lows = lows * low + (0.0 if S.is_empty() else S[a])
				H[a] += lows if dry else _sum(0.0, lows, x, z, H[a], L, Wt)
				continue
			var v := _lay(x, z, sx, sz, swell, P[o + 2] * w0 + P[o + PV + 2] * w1 + P[o2 + 2] * w2 + P[o2 + PV + 2] * w3,
				P[o + 3] * w0 + P[o + PV + 3] * w1 + P[o2 + 3] * w2 + P[o2 + PV + 3] * w3, P[o + 4] * w0 + P[o + PV + 4] * w1 + P[o2 + 4] * w2 + P[o2 + PV + 4] * w3, lv)
			var big := v.x
			var small := v.z * lerpf(HELD, 1.0, free)
			if not T.is_empty():
				big += 0.75 * T[a * 4] + 0.25 * T[a * 4 + 1]
				small += 0.75 * T[a * 4 + 2] + 0.25 * T[a * 4 + 3]
			small = small * low + (0.0 if S.is_empty() else S[a])
			H[a] += big * free + small if dry else _sum(big * free, small, x, z, H[a], L, Wt)
			if not W.is_empty():
				W[a * 2] = free * minf(P[o + 2] * w0 + P[o + PV + 2] * w1 + P[o2 + 2] * w2 + P[o2 + PV + 2] * w3, 1.0)
				W[a * 2 + 1] = free * v.y
	return H


## the knolls that stand in a box of the scene, for what is set on them (krator/rocks): [x, z, reach, height, the way of its steep side (a unit
## vector), how drawn out it is along the other] each
func knolls(gr: RefCounted, r: Rect2) -> Array:
	var out := []
	var had := {}
	for bj in range(floori(r.position.y / BLOCK), floori(r.end.y / BLOCK) + 1):
		for bi in range(floori(r.position.x / BLOCK), floori(r.end.x / BLOCK) + 1):
			var b := _block(gr, bi, bj)
			for q in range(0, b.k.size(), KV):
				var at2 := Vector2(b.k[q], b.k[q + 1])
				if r.has_point(at2) and not had.has(at2):
					had[at2] = true
					out.append([at2.x, at2.y, b.k[q + 2], b.k[q + 3], Vector2(b.k[q + 4], b.k[q + 5]), b.k[q + 6]])
	return out
