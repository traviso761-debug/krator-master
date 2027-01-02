extends Node3D
## THE NEAR GROUND: the drawn world's land within a stone's throw of the eye, close enough to see its lumps, its loose stones and what
## they shade. The chunks of krator/xa_region_ground.gd have a post every 4 m and nothing smaller, so to a walker the ground was a sheet
## with stones painted on it. This lays four things over them:
##
##   the rings     a clipmap round the eye, 3 cm a cell at one's feet and 1 m at 64 m, drawn by the ground's own shader built with one more
##                 define (lib/near_ground_at), so its colours cannot differ from the chunks'. The chunks step down under it
##   two maps      (32 m at 3 cm, 128 m at 12 cm; shaders/near/near_lie) how the ground lies: the relief of the very pictures the soils
##                 are drawn with, each soil's own shape (hummocks, ripples, cracked plates, tussocks, clinker: `near` in
##                 data/xanadu-sphere/terrain_rules.json) and how stony it is; and beside each what of the sun and of the sky a point sees
##                 past all that (near_shade). Drawn on the card a tile of 128 pixels at a time as the walker comes upon new ground
##   loose stones  scanned shapes in four sizes, gravel to boulders, in the biome's own rubble and its soil's dust (near_stone)
##   grass         the hero slice's tussocks and short growth, wherever the soils have grass, in the biome's two greens and as tall as its
##                 kind grows (near_grass). To 46 m, where the meadow's sward takes over (krator/biome_testbed_grass.gd near_elsewhere)
##
## Only with the biomes' soils (--soils); --no-near-ground leaves it out, --no-near-grass its grass alone. --old-meadow lays the turf as it was: no
## hummocks, no straw, the soils' tussocks as half balls, no lone tufts on bare ground; --no-near-lift leaves plants and feet on the land without its
## relief (krator/near_lift.gd). Never headless: it has nothing to draw with there.
## Towns keep their level ground: `keep_rects`, `keep_discs` (the rock stream's own), and `cuts`, whose ground is a town's by its own weight: round its
## lots, ways and fields, and past those the country's. A station's square has the ground of the country round it, and only what lies flat on that holds
## it off: a deck, a rug, a road, a pool (`floors`, `waters`: open_ground). The trails are worn into it (the region's land_ways, krator/land_ways.gd: a
## hollow tread between low banks); without those (--old-trails) their ground is level too (its trail_near).
## Where it is held off it has no grass of its own either: there the meadow's sward stands up to one's feet (grass_share, ours).
## tests/xanadu_near_ground_test.gd; the plan: openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md, T5.

const HeroGround := preload("res://krator/hero/ground/hero_ground.gd")
const BiomeSoils := preload("res://krator/biome_soils.gd")
const LIE := "res://shaders/near/near_lie.gdshader"
const SHADE := "res://shaders/near/near_shade.gdshader"
const STONE := preload("res://shaders/near/near_stone.gdshader")
const GRASS := preload("res://shaders/near/near_grass.gdshader")
const SHAPES := "res://data/hero/ground/rocks.bin"
const SCAN := "res://data/hero/ground/tex/scan_b3_"

const POSTS := 64                 # the land's posts a side of its textures, 4 m apart
const BLOCK_M := 32.0             # what is copied from a chunk at once: 8 posts a side
const LAND_R := 82.0              # metres round the eye the land must be here for the wide map's window
const SIDE := 8                   # tiles a side of a map
const PX := 128                   # pixels a side of a tile
const CELLS := 128                # cells a side of a ring
const FINEST := 0.03125
const RINGS := 6                  # to 64 m
const HALF := 64.0
const SINK := 0.5                 # metres the chunks step down under the rings
const HIGH := 70.0                # metres over the land from which none of it is drawn
const WAYS := 96                  # pieces of the trails a shader is given at most (NG_WAYS)
const WAYS_R := 78.0              # metres round the eye the rings are given them for: past the last ring's corner, and WAYS_STEP
const WAYS_STEP := 12.0
const KINDS := {"lumps": 0, "ripples": 1, "plates": 2, "tussocks": 3, "clinker": 4}
const NOWHERE := Vector2i(1 << 28, 1 << 28)
const SUN_STEP := 0.99996         # a tile's shade is drawn again when the sun has moved half a degree
## the stones: size (lib/near_ground ng_cell), which of the shapes' levels (-1: the scans a boulder is drawn with), metres from the eye it
## is drawn from and to, how many shapes take turns, in how many sectors (each is left out when it lies behind the eye)
const STONES: Array[Array] = [
	[3, -1, 0.0, 13.0, 3, 1], [3, 0, 13.0, 34.0, 3, 4], [3, 1, 34.0, 60.0, 3, 4],
	[0, 0, 0.0, 7.0, 3, 1], [0, 1, 7.0, 17.0, 3, 4], [0, 2, 17.0, 48.0, 2, 4],
	[1, 1, 0.0, 4.5, 3, 1], [1, 2, 4.5, 15.0, 2, 4],
	[2, 2, 0.0, 6.0, 2, 1],
]
const CELL := [1.0, 0.4, 0.16, 2.0]
const BOULDERS := ["stone3", "stone5", "stone4"]
## the grass, one row a level: metres from the eye it is drawn to, blades in one, joints up a blade, seed stalks, shapes that take turns, how
## much wider its blades are, sectors. Each level has about two in five of the blades of the one before it (near_grass `many`)
const TUFT := 0.4                 # metres a tussock has to itself, and a square of the short growth between (NEAR_TUFT, NEAR_TURF there)
const TURF := 0.32
const TUFTS: Array[Array] = [[5.0, 56, 3, 3, 2, 1.3, 1], [11.0, 26, 2, 2, 2, 1.9, 4], [22.0, 11, 1, 1, 1, 3.0, 4], [46.0, 5, 1, 0, 1, 5.5, 4]]
const FILL: Array[Array] = [[4.6, 42, 3, 0, 1, 1.2, 1], [10.5, 18, 2, 0, 1, 1.9, 4], [22.0, 8, 1, 0, 1, 3.3, 4], [44.0, 3, 1, 0, 1, 6.5, 4]]


## one of the two maps: a square of tiles that goes with the eye, wrapped round, and its shade
class Sheet:
	extends RefCounted
	var m := 4                         # metres of a tile
	var lie: SubViewport
	var shade: SubViewport
	var at := NOWHERE                  # the window's first tile, in tiles of the scene
	var held: Array[Vector2i] = []     # slot -> the tile whose lie is drawn there
	var seen: Array[Vector2i] = []     # slot -> the tile whose shade is
	var owes := PackedByteArray()      # slot -> 1 where a neighbour has changed since its shade was drawn
	var sun := PackedVector3Array()    # slot -> the sun its shade was drawn by
	var asked: Array = []              # [slot, tile] given to the card, not yet known to be drawn
	var asked_shade: Array = []
	var idle := false                  # every tile of the window has its relief
	var whole := false                 # and its shade

	func slot(t: Vector2i) -> int:
		return (t.x & 7) + (t.y & 7) * 8


## draws whole tiles of a map: rectangles, and the material does the rest
class Brush:
	extends Node2D
	var slots := PackedInt32Array()

	func _draw() -> void:
		for s in slots:
			draw_rect(Rect2((s & 7) * PX, (s >> 3) * PX, PX, PX), Color.WHITE)

	func paint(which: PackedInt32Array) -> void:
		slots = which
		queue_redraw()


var region: RefCounted
var mat: ShaderMaterial
var on := true                    # the look's own switch, for a before and an after in one run
var stones_on := true
var grass_on := true
var reach := Vector2.ZERO         # metres round the eye the fine and the wide map are good to, as told to the shaders
var stats := {"lie": 0, "shade": 0, "blocks": 0, "us": 0}

var _keep_rects: Array = []
var _keep_discs: Array = []
var _floors := {}                 # Vector2i, squares of FLOOR_BIN metres -> what lies flat in the stations there, [Vector4 of x0 z0 x1 z1]
var _waters: Array = []           # [Rect2, level] of the stations' own pools
var _cuts: Array = []             # the towns' own ground: krator/xa_region_ground.gd town_cuts' records (only with --flat-town-ground / --held-squares)
var _pave_tiles := {}             # Vector2i (64 m tiles) -> PaveTile (32x32 2 m cells: 1 on building footprints, streets & plazas)
var _pave_bins := {}              # Vector2i (512 m chunks) -> Array of lazy paving primitives (pave_bins_of)
var _pave_chunks_done := {}       # Vector2i (512 m chunks) -> true once rasterized into _pave_tiles
var _pave_mu := Mutex.new()
var _sheets: Array[Sheet] = []
var _rings: Array[Node3D] = []
var _ring_mesh := []
var _ring_hole := PackedInt32Array()
var _mats: Array[ShaderMaterial] = []      # the stones' and the grass's
var _stone_tiles: Array = []      # [the node, its cell]
var _grass_tiles: Array = []
var _land0 := PackedFloat32Array()
var _land1 := PackedFloat32Array()
var _tex0: ImageTexture
var _tex1: ImageTexture
var _block: Array[Vector2i] = []  # slot -> the block of posts that lies there
var _block_of: Array = []         # slot -> the chunk's arrays it was copied from
var _land_eye := Vector2(INF, INF)
var _land_tick := 0
var _land_owed := true
var _origin := Vector2(INF, INF)
var _sink := Vector4.ZERO
var _drawn_now := false
var _ways_eye := Vector2(INF, INF)      # where the eye was (the scene's frame) when the rings were given the trails' pieces

const FLOOR_BIN := 32.0
const PAVE_CHUNK_M := 512.0
const PAVE_TILE_M := 64.0
const PAVE_CELL_M := 2.0
const PAVE_N := 32
const WET := 0.35                 # metres over a pool's level up to which its bank stays level
const TOWN := Vector2(0.85, 0.95) # the weight of a town's own ground (XsLakeMount.cut_w) up to which it is the country's, and from which it is held level:
                                  # some 60 m from the lots and the ways of a village
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

# WHAT STANDS ON IT. The relief is on the card alone, and the lumps are up to a hand and a half high: the plants read it there (shaders/lib/near_lift, by
# two shader globals), and whoever walks here by a small picture of it round their feet that comes back a few frames after it was drawn (krator/near_lift.gd)
const NearLift := preload("res://krator/near_lift.gd")
const PROBE := 32                  # places a side
const PROBE_M := 0.1               # and so far apart
const PROBE_PASS := """shader_type canvas_item;
render_mode unshaded, blend_disabled;
#include "res://shaders/lib/near_ground.gdshaderinc"
uniform vec2 at = vec2(0.0);
void fragment() {
	vec2 s = at + (floor(FRAGCOORD.xy) - 15.5) * 0.1;
	COLOR = vec4(mix(textureLod(ng_wide, s / NG_WIDE, 0.0).r, textureLod(ng_fine, s / NG_FINE, 0.0).r, step(4.0, ng_reach.x)), 0.0, 0.0, 1.0);
}
"""
var feet_lift := 0.0               # how high over the land whoever walks here stands now, metres: the lumps under them, followed in a tenth of a second
var lifts := true                  # --no-near-lift: the plants and the feet on the land itself, as until 2026-12-26
var _lay := Vector4(INF, 0.0, 0.0, 0.0)      # what the shader globals were told last
var _probe: SubViewport
var _probe_state := 0              # 0 nothing asked, 1 drawn this frame, 2 on its way back, -1 there is no getting it back
var _probe_at := Vector2.INF       # the middle of the one asked for (the scene's frame)
var _probe_age := 0.0
var _lift_at := Vector2.INF        # and of the one that has come
var _lift := PackedFloat32Array()
var _on_land := false
var _feet_was := Vector2.INF


## A STATION'S SQUARE IS OPEN, AND A TOWN'S IS PAST ITS OWN GROUND (2026-12-27: held whole, every camp, ruin and spring lay in 300 to 700 m of bare level
## sheet, and a village in a square kilometre of it). keep: what is held whole (setup's opts) but for the stations, whose squares are `squares`, and
## the towns with a ground of their own, `cuts` (the region's town_cuts). Those stations that tools/stand_pieces.gd has looked at come back with what lies
## flat in them and their pools (solids.json: "looks", "floors", "waters", in drawn metres, off less than the scene's); any other is held whole. A circle
## round a town's middle goes when the town's own ground is there or beside it. The open squares come back as well (`squares`), and what lies and stands
## in them by squares of FLOOR_BIN metres (`floors`): the strewn rocks read them too. --held-squares: all of them whole
static func open_ground(keep: Dictionary, squares: Array, solids: String, off: Vector2, cuts: Array = []) -> Dictionary:
	var out := keep.duplicate()
	var rects: Array = (keep.get("keep_rects", []) as Array).duplicate()
	var whole := OS.get_cmdline_user_args().has("--held-squares")
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(solids)) if FileAccess.file_exists(solids) else null
	var looks: Array = (d as Dictionary).get("looks", []) if d is Dictionary and not whole else []
	var open: Array[Rect2] = []
	var own: Array = []
	for c: Dictionary in cuts:
		if whole or not c.has("mask"):
			rects.append(c["box"])
		else:
			own.append(c)
	out["cuts"] = own
	# (a circle goes where the town's own ground is known: a cut as wide as the circle is deep. A field's small one says nothing of its town)
	out["keep_discs"] = (keep.get("keep_discs", []) as Array).filter(func(q: Array) -> bool:
		return not own.any(func(c: Dictionary) -> bool:
			var b: Rect2 = c["box"]
			return minf(b.size.x, b.size.y) >= float(q[2]) and b.grow(200.0).has_point(Vector2(q[0], q[1]))))
	for q: Rect2 in squares:
		var known := false
		for l: Array in looks:
			known = known or q.has_point(Vector2(0.5 * (float(l[0]) + float(l[2])), 0.5 * (float(l[1]) + float(l[3]))) - off)
		if known:
			open.append(q)
		else:
			rects.append(q)
	out["keep_rects"] = rects
	out["squares"] = open
	if not open.is_empty():
		var floors := {}
		for k: String in ["floors", "solids"]:
			for b: Array in (d as Dictionary).get(k, []):
				var v := Vector4(float(b[0]) - off.x, float(b[1]) - off.y, float(b[2]) - off.x, float(b[3]) - off.y)
				for j in range(floori((v.y - 4.0) / FLOOR_BIN), floori((v.w + 4.0) / FLOOR_BIN) + 1):
					for i in range(floori((v.x - 4.0) / FLOOR_BIN), floori((v.z + 4.0) / FLOOR_BIN) + 1):
						(floors.get_or_add(Vector2i(i, j), []) as Array).append(v)
		var waters: Array = []
		for w: Array in (d as Dictionary).get("waters", []):
			waters.append([Rect2(float(w[0]) - off.x, float(w[1]) - off.y, float(w[2]) - float(w[0]), float(w[3]) - float(w[1])), float(w[4])])
		out["floors"] = floors
		out["waters"] = waters
	return out


## the rings, the maps and the stones for `ground` (a krator/xa_region_ground.gd whose material has the biomes' soils on). Before its first
## chunk: it is asked to keep the nearest chunks' arrays. opts: keep_rects, keep_discs as krator/rocks/krock_stream.gd takes them, and open_ground's
func setup(ground: RefCounted, opts: Dictionary = {}) -> bool:
	hold(ground, opts)
	var g: ShaderMaterial = region.get("mat_ground")
	if g == null or not g.shader.code.contains("#define BIOME_SOILS"):
		push_warning("near_ground: the ground has no biomes' soils (--soils)")
		return false
	region.set("keep_arrays", true)
	_land0.resize(POSTS * POSTS * 4)
	_land1.resize(POSTS * POSTS * 4)
	_tex0 = ImageTexture.create_from_image(_image(_land0))
	_tex1 = ImageTexture.create_from_image(_image(_land1))
	_block.resize(64)
	_block.fill(NOWHERE)
	_block_of.resize(64)
	_sheets = [_sheet(4), _sheet(16)]
	mat = ShaderMaterial.new()
	remake()
	_make_rings()
	_make_stones()
	_make_grass()
	RenderingServer.frame_post_draw.connect(_painted)
	visible = false
	lifts = not OS.get_cmdline_user_args().has("--no-near-lift")
	if lifts:
		# (its number, not the picture: the server would hold the picture itself until after the engine's own end)
		RenderingServer.global_shader_parameter_set("k_lift", _sheets[1].lie.get_texture().get_rid())
		NearLift.ask = _under_foot
	return true


## the rings' material from the ground's as it is now (a look that swaps the ground's shader calls it again)
func remake() -> void:
	var g: ShaderMaterial = region.get("mat_ground")
	var sh := Shader.new()
	sh.code = g.shader.code.replace("const bool NEAR_BUILD = false;", "const bool NEAR_BUILD = true;").replace("#define BIOME_SOILS", "#define BIOME_SOILS\n#define NEAR_GROUND")
	mat.shader = sh
	region.call("follow_near", mat)
	for q in _sheets:
		for v: SubViewport in [q.lie, q.shade]:
			_bind(((v.get_child(0) as Brush).material as ShaderMaterial), v != q.lie)
	_bind(mat, true)


# the maps' names on a material; a pass never reads what it draws
func _bind(m: ShaderMaterial, maps: bool) -> void:
	m.set_shader_parameter("ng_land0", _tex0)
	m.set_shader_parameter("ng_land1", _tex1)
	m.set_shader_parameter("ng_tracks", 0.0 if OS.get_cmdline_user_args().has("--no-tracks") else 1.0)
	m.set_shader_parameter("ng_meadow", 0.0 if OS.get_cmdline_user_args().has("--old-meadow") else 1.0)
	if maps:
		m.set_shader_parameter("ng_fine", _sheets[0].lie.get_texture())
		m.set_shader_parameter("ng_wide", _sheets[1].lie.get_texture())
	if m == mat or m in _mats:
		m.set_shader_parameter("ng_fine_shade", _sheets[0].shade.get_texture())
		m.set_shader_parameter("ng_wide_shade", _sheets[1].shade.get_texture())


## what it keeps off (setup's opts). A test asks no more of it than that
func hold(ground: RefCounted, opts: Dictionary) -> void:
	region = ground
	_keep_rects = opts.get("keep_rects", [])
	_keep_discs = opts.get("keep_discs", [])
	_waters = opts.get("waters", [])
	_cuts = opts.get("cuts", [])
	_floors = opts.get("floors", {})
	_pave_mu.lock()
	_pave_tiles = opts.get("pave_tiles", {})
	_pave_bins = opts.get("pave_bins", {})
	_pave_chunks_done = {}
	_pave_mu.unlock()


class PaveTile:
	var b := PackedByteArray()


static func _stamp_pave_pt(tiles: Dictionary, p: Vector2) -> void:
	var cx := floori(p.x / PAVE_CELL_M)
	var cz := floori(p.y / PAVE_CELL_M)
	var tk := Vector2i(cx >> 5, cz >> 5)
	var pt: PaveTile = tiles.get(tk)
	if pt == null:
		pt = PaveTile.new()
		pt.b.resize(PAVE_N * PAVE_N)
		tiles[tk] = pt
	pt.b[((cz & 31) << 5) | (cx & 31)] = 1


static func _stamp_pave_disc(tiles: Dictionary, c: Vector2, rad: float) -> void:
	var rr := rad * rad
	var dx := -rad
	while dx <= rad + 0.01:
		var dz := -rad
		while dz <= rad + 0.01:
			if dx * dx + dz * dz <= rr:
				_stamp_pave_pt(tiles, c + Vector2(dx, dz))
			dz += PAVE_CELL_M * 0.5
		dx += PAVE_CELL_M * 0.5


## 2 m paved-surface & building-footprint tiles for built settlements (scene frame), so NearGround runs continuously across city borders,
## hillsides, parks and shores while staying 0 on streets, plazas and building floors
static func pave_tiles_of(settlements: Array, extra_polys: Array = []) -> Dictionary:
	var tiles := {}
	for g_v: Variant in settlements:
		var G: Dictionary = g_v
		if str(G.get("name", "")) == "longsong":
			continue
		var xf: Transform3D = G["xf"]
		var lots: Array = G.get("lots", [])
		var ways: Array = G.get("ways", [])
		if lots.is_empty() and ways.is_empty():
			continue
		var pin_v: Variant = G.get("pin", Vector2.INF)
		var pin_sc: Vector2 = pin_v if (pin_v is Vector2 and (pin_v as Vector2) != Vector2.INF) else Vector2(xf.origin.x, xf.origin.z)
		_stamp_pave_disc(tiles, pin_sc, 8.0)
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("walk_through", false)):
				continue
			var lx := float(L.get("x", 0.0))
			var lz := float(L.get("z", 0.0))
			var ry := float(L.get("ry", 0.0))
			var ca := cos(ry)
			var sa := sin(ry)
			var w := float(L.get("w", 8.0)) + 1.0
			var d := float(L.get("d", 8.0)) + 1.0
			var u := -w * 0.5
			while u <= w * 0.5 + 0.01:
				var v := -d * 0.5
				while v <= d * 0.5 + 0.01:
					var p3 := xf * Vector3(lx + u * ca + v * sa, 0.0, lz - u * sa + v * ca)
					_stamp_pave_pt(tiles, Vector2(p3.x, p3.z))
					v += PAVE_CELL_M * 0.5
				u += PAVE_CELL_M * 0.5
		for w_v: Variant in ways:
			var w_d: Dictionary = w_v
			var half := float(w_d.get("w", 4.5)) * 0.5 + 0.6
			var pts: Array = w_d.get("pts", [])
			for k in range(1, pts.size()):
				var a0: Array = pts[k - 1]
				var b0: Array = pts[k]
				var a := Vector2(float(a0[0]), float(a0[1]))
				var b := Vector2(float(b0[0]), float(b0[1]))
				var seg_len := a.distance_to(b)
				if seg_len < 0.05:
					continue
				var dir := (b - a) / seg_len
				var nrm := Vector2(-dir.y, dir.x)
				var m := maxi(1, int(ceil(seg_len / (PAVE_CELL_M * 0.5))))
				for q in range(m + 1):
					var c := a.lerp(b, float(q) / float(m))
					var s := -half
					while s <= half + 0.01:
						var tp := c + nrm * s
						var p3w := xf * Vector3(tp.x, 0.0, tp.y)
						_stamp_pave_pt(tiles, Vector2(p3w.x, p3w.z))
						s += PAVE_CELL_M * 0.5
	for ep_v: Variant in extra_polys:
		var ep: Array = ep_v
		var orig: Vector2 = ep[0]
		var poly: PackedVector2Array = ep[1]
		if poly.is_empty():
			continue
		var lo := poly[0]
		var hi := poly[0]
		for q: Vector2 in poly:
			lo = lo.min(q)
			hi = hi.max(q)
		for ix in range(floori((lo.x + orig.x) / PAVE_CELL_M), floori((hi.x + orig.x) / PAVE_CELL_M) + 1):
			for iz in range(floori((lo.y + orig.y) / PAVE_CELL_M), floori((hi.y + orig.y) / PAVE_CELL_M) + 1):
				var pt := Vector2((ix + 0.5) * PAVE_CELL_M, (iz + 0.5) * PAVE_CELL_M)
				if Geometry2D.is_point_in_polygon(pt - orig, poly):
					_stamp_pave_pt(tiles, pt)
	return tiles


static func _stamp_pave_pt_chunk(tiles: Dictionary, p: Vector2, ck: Vector2i) -> void:
	var cx := floori(p.x / PAVE_CELL_M)
	var cz := floori(p.y / PAVE_CELL_M)
	if (cx >> 8) != ck.x or (cz >> 8) != ck.y:
		return
	var tk := Vector2i(cx >> 5, cz >> 5)
	var pt: PaveTile = tiles.get(tk)
	if pt == null:
		pt = PaveTile.new()
		pt.b.resize(PAVE_N * PAVE_N)
		tiles[tk] = pt
	pt.b[((cz & 31) << 5) | (cx & 31)] = 1


static func _bin_pave_item(bins: Dictionary, min_x: float, min_z: float, max_x: float, max_z: float, item: Array) -> void:
	var ix0 := floori(min_x / PAVE_CHUNK_M)
	var iz0 := floori(min_z / PAVE_CHUNK_M)
	var ix1 := floori(max_x / PAVE_CHUNK_M)
	var iz1 := floori(max_z / PAVE_CHUNK_M)
	for iz in range(iz0, iz1 + 1):
		for ix in range(ix0, ix1 + 1):
			var ck := Vector2i(ix, iz)
			var arr: Variant = bins.get(ck)
			if arr == null:
				var na: Array = [item]
				bins[ck] = na
			else:
				(arr as Array).append(item)


## Fast lazy 512 m spatial-bin index of all settlement lots, ways, pins & extra_polys (~12 ms vs ~15 s eager continental rasterization).
## Chunks are rasterized on demand into `_pave_tiles` only as NearGround or Sward queries within range of the viewer.
static func pave_bins_of(settlements: Array, extra_polys: Array = []) -> Dictionary:
	var bins := {}
	var pad_cell := PAVE_CELL_M * 2.0
	for g_v: Variant in settlements:
		var G: Dictionary = g_v
		if str(G.get("name", "")) == "longsong":
			continue
		var xf: Transform3D = G["xf"]
		var lots: Array = G.get("lots", [])
		var ways: Array = G.get("ways", [])
		if lots.is_empty() and ways.is_empty():
			continue
		var pin_v: Variant = G.get("pin", Vector2.INF)
		var pin_sc: Vector2 = pin_v if (pin_v is Vector2 and (pin_v as Vector2) != Vector2.INF) else Vector2(xf.origin.x, xf.origin.z)
		var dr := 8.0 + pad_cell
		_bin_pave_item(bins, pin_sc.x - dr, pin_sc.y - dr, pin_sc.x + dr, pin_sc.y + dr, [0, pin_sc, 8.0])
		var sc_max := maxf(xf.basis.x.length(), xf.basis.z.length())
		for L_v: Variant in lots:
			var L: Dictionary = L_v
			if bool(L.get("walk_through", false)):
				continue
			var lx := float(L.get("x", 0.0))
			var lz := float(L.get("z", 0.0))
			var ry := float(L.get("ry", 0.0))
			var ca := cos(ry)
			var sa := sin(ry)
			var w := float(L.get("w", 8.0)) + 1.0
			var d := float(L.get("d", 8.0)) + 1.0
			var c3 := xf * Vector3(lx, 0.0, lz)
			var lr := (0.5 * sqrt(w * w + d * d) + PAVE_CELL_M) * sc_max + pad_cell
			_bin_pave_item(bins, c3.x - lr, c3.z - lr, c3.x + lr, c3.z + lr, [1, xf, lx, lz, ca, sa, w, d])
		for w_v: Variant in ways:
			var w_d: Dictionary = w_v
			var half := float(w_d.get("w", 4.5)) * 0.5 + 0.6
			var pts: Array = w_d.get("pts", [])
			var wr := half * sc_max + pad_cell
			for k in range(1, pts.size()):
				var a0: Array = pts[k - 1]
				var b0: Array = pts[k]
				var a := Vector2(float(a0[0]), float(a0[1]))
				var b := Vector2(float(b0[0]), float(b0[1]))
				var seg_len := a.distance_to(b)
				if seg_len < 0.05:
					continue
				var pa3 := xf * Vector3(a.x, 0.0, a.y)
				var pb3 := xf * Vector3(b.x, 0.0, b.y)
				_bin_pave_item(bins, minf(pa3.x, pb3.x) - wr, minf(pa3.z, pb3.z) - wr, maxf(pa3.x, pb3.x) + wr, maxf(pa3.z, pb3.z) + wr, [2, xf, a, b, seg_len, half])
	for ep_v: Variant in extra_polys:
		var ep: Array = ep_v
		var orig: Vector2 = ep[0]
		var poly: PackedVector2Array = ep[1]
		if poly.is_empty():
			continue
		var lo := poly[0]
		var hi := poly[0]
		for q: Vector2 in poly:
			lo = lo.min(q)
			hi = hi.max(q)
		_bin_pave_item(bins, lo.x + orig.x - pad_cell, lo.y + orig.y - pad_cell, hi.x + orig.x + pad_cell, hi.y + orig.y + pad_cell, [3, orig, poly, lo, hi])
	return bins


func _ensure_pave_chunk_locked(ck: Vector2i) -> void:
	if _pave_bins.is_empty() or _pave_chunks_done.has(ck):
		return
	_pave_chunks_done[ck] = true
	var items_v: Variant = _pave_bins.get(ck)
	if items_v == null:
		return
	var cx_min := ck.x << 8
	var cx_max := ((ck.x + 1) << 8) - 1
	var cz_min := ck.y << 8
	var cz_max := ((ck.y + 1) << 8) - 1
	var chunk_rect := Rect2(float(ck.x) * PAVE_CHUNK_M - PAVE_CELL_M * 2.0, float(ck.y) * PAVE_CHUNK_M - PAVE_CELL_M * 2.0, PAVE_CHUNK_M + PAVE_CELL_M * 4.0, PAVE_CHUNK_M + PAVE_CELL_M * 4.0)
	for it_v: Variant in (items_v as Array):
		var it: Array = it_v
		var kind := int(it[0])
		if kind == 0:
			var c_disc: Vector2 = it[1]
			var rad: float = float(it[2])
			var rr := rad * rad
			var dx := -rad
			while dx <= rad + 0.01:
				var dz := -rad
				while dz <= rad + 0.01:
					if dx * dx + dz * dz <= rr:
						_stamp_pave_pt_chunk(_pave_tiles, c_disc + Vector2(dx, dz), ck)
					dz += PAVE_CELL_M * 0.5
				dx += PAVE_CELL_M * 0.5
		elif kind == 1:
			var xf_l: Transform3D = it[1]
			var lx: float = float(it[2])
			var lz: float = float(it[3])
			var ca: float = float(it[4])
			var sa: float = float(it[5])
			var w: float = float(it[6])
			var d: float = float(it[7])
			var u := -w * 0.5
			while u <= w * 0.5 + 0.01:
				var v := -d * 0.5
				while v <= d * 0.5 + 0.01:
					var p3 := xf_l * Vector3(lx + u * ca + v * sa, 0.0, lz - u * sa + v * ca)
					_stamp_pave_pt_chunk(_pave_tiles, Vector2(p3.x, p3.z), ck)
					v += PAVE_CELL_M * 0.5
				u += PAVE_CELL_M * 0.5
		elif kind == 2:
			var xf_w: Transform3D = it[1]
			var a: Vector2 = it[2]
			var b: Vector2 = it[3]
			var seg_len: float = float(it[4])
			var half: float = float(it[5])
			var dir := (b - a) / seg_len
			var nrm := Vector2(-dir.y, dir.x)
			var m := maxi(1, int(ceil(seg_len / (PAVE_CELL_M * 0.5))))
			var seg_box := chunk_rect.grow(half + 2.0)
			for q in range(m + 1):
				var c := a.lerp(b, float(q) / float(m))
				var cw := xf_w * Vector3(c.x, 0.0, c.y)
				if not seg_box.has_point(Vector2(cw.x, cw.z)):
					continue
				var s := -half
				while s <= half + 0.01:
					var tp := c + nrm * s
					var p3w := xf_w * Vector3(tp.x, 0.0, tp.y)
					_stamp_pave_pt_chunk(_pave_tiles, Vector2(p3w.x, p3w.z), ck)
					s += PAVE_CELL_M * 0.5
		elif kind == 3:
			var orig: Vector2 = it[1]
			var poly: PackedVector2Array = it[2]
			var lo: Vector2 = it[3]
			var hi: Vector2 = it[4]
			var ix0 := maxi(cx_min, floori((lo.x + orig.x) / PAVE_CELL_M))
			var ix1 := mini(cx_max, floori((hi.x + orig.x) / PAVE_CELL_M))
			var iz0 := maxi(cz_min, floori((lo.y + orig.y) / PAVE_CELL_M))
			var iz1 := mini(cz_max, floori((hi.y + orig.y) / PAVE_CELL_M))
			for ix in range(ix0, ix1 + 1):
				for iz in range(iz0, iz1 + 1):
					var pt := Vector2((ix + 0.5) * PAVE_CELL_M, (iz + 0.5) * PAVE_CELL_M)
					if Geometry2D.is_point_in_polygon(pt - orig, poly):
						_stamp_pave_pt_chunk(_pave_tiles, pt, ck)


func _get_pave_tile_locked(tk: Vector2i) -> PaveTile:
	if not _pave_bins.is_empty():
		var ck := Vector2i(tk.x >> 3, tk.y >> 3)
		if not _pave_chunks_done.has(ck):
			_ensure_pave_chunk_locked(ck)
	return _pave_tiles.get(tk)


## another layer's material that stands its plants on this ground (krator/wildflowers): the maps now, and every frame what the grass is told
func lend(m: ShaderMaterial) -> void:
	if m in _mats:
		return
	_mats.append(m)
	_bind(m, true)
	var org: Vector2 = _origin
	m.set_shader_parameter("ng_shift", Vector2(fposmod(org.x, 256.0), fposmod(org.y, 256.0)))
	m.set_shader_parameter("noise_off", org)
	for k: String in ["bs_map_id", "bs_rules", "bs_box", "bs_pairs", "bs_crumbs"]:
		m.set_shader_parameter(k, (region.get("mat_ground") as ShaderMaterial).get_shader_parameter(k))


static func _image(a: PackedFloat32Array) -> Image:
	return Image.create_from_data(POSTS, POSTS, false, Image.FORMAT_RGBAF, a.to_byte_array())


# --------------------------------------------------------------------------------------------------------------- the maps
func _sheet(m: int) -> Sheet:
	var q := Sheet.new()
	q.m = m
	q.held.resize(64)
	q.held.fill(NOWHERE)
	q.seen.resize(64)
	q.seen.fill(NOWHERE)
	q.owes.resize(64)
	q.sun.resize(64)
	var g: ShaderMaterial = region.get("mat_ground")
	var a := ShaderMaterial.new()
	a.shader = lie_shader(g.shader.code)
	for u: Dictionary in a.shader.get_shader_uniform_list():
		var v: Variant = g.get_shader_parameter(u["name"])
		if v != null:
			a.set_shader_parameter(u["name"], v)
	a.set_shader_parameter("ng_soils", ImageTexture.create_from_image(soils_table()))      # (set_soils)
	q.lie = _pass("Lie%d" % m, a, true)
	var b := ShaderMaterial.new()
	b.shader = load(SHADE)
	q.shade = _pass("Shade%d" % m, b, false)
	b.set_shader_parameter("ng_here", q.lie.get_texture())
	b.set_shader_parameter("ng_tufts", 0.0 if OS.get_cmdline_user_args().has("--no-near-grass") else 1.0)
	_rules_to(b)
	return q


# the biomes' map and table, and what their soils are like, on a pass that reads them
func _rules_to(m: ShaderMaterial) -> void:
	var g: ShaderMaterial = region.get("mat_ground")
	for k: String in ["bs_map_id", "bs_rules", "bs_box", "bs_pairs", "bs_crumbs"]:
		m.set_shader_parameter(k, g.get_shader_parameter(k))
	m.set_shader_parameter("ng_soils", ImageTexture.create_from_image(soils_table()))


func _pass(n: String, m: ShaderMaterial, deep: bool) -> SubViewport:
	var v := SubViewport.new()
	v.name = n
	v.size = Vector2i(SIDE * PX, SIDE * PX)
	v.disable_3d = true
	v.transparent_bg = true
	v.use_hdr_2d = deep
	v.msaa_2d = Viewport.MSAA_DISABLED
	v.gui_disable_input = true
	v.render_target_clear_mode = SubViewport.CLEAR_MODE_ONCE
	v.render_target_update_mode = SubViewport.UPDATE_ONCE
	var b := Brush.new()
	b.material = m
	v.add_child(b)
	add_child(v)
	return v


## the lie pass with the ground's own noise in it, copied from the ground's shader as it is
static func lie_shader(ground_code: String) -> Shader:
	var sh := Shader.new()
	var noise := ""
	for f: String in ["float hsh(vec2 p)", "float hsh_fin(uint h)", "float vn(vec2 p)"]:
		noise += function_of(ground_code, f) + "\n"
	sh.code = FileAccess.get_file_as_string(LIE).replace("//@noise@", noise + "//")
	return sh


## a function's text out of a shader's, by its first line
static func function_of(code: String, head: String) -> String:
	var a := code.find("\n" + head + " {")
	return "" if a < 0 else code.substr(a + 1, code.find("\n}\n", a) - a + 1)


## what each of the soils' pictures lies like: row 0 its picture's relief and its shape's height (metres), how many of the shape in 256 m, its
## kind; row 1 how stony it is, how many of its tussocks set seed, how high a layer of it stands and how much its ground heaves; row 2, for a grass, how tall a tussock stands, how many there are, how
## tall the short growth is and how thick; row 3 how many dry tussocks stand strewn on it where no turf grows, how deep the rain cuts its slopes, how high its hummocks stand and
## how far its grass falls apart into straw and green; row 4 how much of the biome's own grass stands thinly on it where it is not the meadow's soil. (--old-meadow: no
## hummocks, no straw, no thin growth, the strewn ones as few and the grass as short as it was.) (Rock laid as a soil, broken lava on a crown, is clinker)
static func soils_table() -> Image:
	var rules := BiomeSoils.read(BiomeSoils.RULES)
	var pack: Array = BiomeSoils.read(BiomeSoils.PACK + "soils.json").get("soils", [])
	var by := {}
	for s: Dictionary in rules.get("soils", []):
		by[s["id"]] = s.get("near", {})
	var img := Image.create_empty(maxi(pack.size(), 1), 5, false, Image.FORMAT_RGBAF)
	var even := OS.get_cmdline_user_args().has("--old-meadow")
	for i in pack.size():
		var d: Dictionary = by.get((pack[i] as Dictionary)["id"], {})
		if d.is_empty():
			d = {"rise": 0.05, "shape": "clinker", "m": 0.07, "wide": 1.0, "stones": 0.35}
		img.set_pixel(i, 0, Color(float(d["rise"]), float(d["m"]), roundf(256.0 / float(d["wide"])), float(KINDS[d["shape"]])))
		var gr: Dictionary = d.get("grass_old" if even and d.has("grass_old") else "grass", {})
		img.set_pixel(i, 1, Color(float(d["stones"]), float(gr.get("seed", 0.0)), float(d.get("bank", 0.0)), float(d.get("heave", 0.0))))
		var strewn := float(d.get("scrub_old" if even and d.has("scrub_old") else "scrub", 0.0))
		img.set_pixel(i, 3, Color(strewn, float(d.get("rills", 0.0)), 0.0 if even else float(d.get("lumps", 0.0)), float(gr.get("mottle", 0.0))))
		img.set_pixel(i, 4, Color(0.0 if even else float(d.get("blades", 0.0)), 0.0, 0.0, 1.0))
		img.set_pixel(i, 2, Color(float(gr.get("tall_m", 0.0)), float(gr.get("tufts", 0.0)), float(gr.get("turf_m", 0.0)), float(gr.get("turf", 0.0))))
	return img


## another table than the rules' own (a look trying a relief)
func set_soils(table: Image) -> void:
	for m in _mats:
		m.set_shader_parameter("ng_soils", ImageTexture.create_from_image(table))
	for q in _sheets:
		for v: SubViewport in [q.lie, q.shade]:
			((v.get_child(0) as Brush).material as ShaderMaterial).set_shader_parameter("ng_soils", ImageTexture.create_from_image(table))
		q.held.fill(NOWHERE)
		q.idle = false
		q.whole = false


# which tiles of a map to draw next, the nearest first; `most` of them, or all where nothing of the window is here yet
func _paint(q: Sheet, eye: Vector2, most: int) -> void:
	if not q.asked.is_empty():
		return      # (the card has not drawn the last ones)
	var c := eye / q.m
	if maxf(absf(c.x - q.at.x - 4), absf(c.y - q.at.y - 4)) > 0.75:
		q.at = Vector2i(roundi(c.x) - 4, roundi(c.y) - 4)
		q.idle = false
		q.whole = false
	if q.idle:
		return
	var owed := []
	var here := 0
	for j in SIDE:
		for i in SIDE:
			var t := q.at + Vector2i(i, j)
			var s := q.slot(t)
			if q.held[s] == t:
				here += 1
			elif _land_under(t, q.m):
				owed.append([(Vector2(t) + Vector2(0.5, 0.5) - c).length_squared(), s, t])
	q.idle = here == SIDE * SIDE
	if owed.is_empty():
		return
	if here > 0 and owed.size() > most:
		owed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		owed.resize(most)
	var which := PackedInt32Array()
	for o: Array in owed:
		which.append(o[1])
		q.held[o[1]] = NOWHERE
		if q.seen[o[1]] != o[2]:      # (one drawn again in its place stays in use)
			q.seen[o[1]] = NOWHERE
		q.asked.append([o[1], o[2]])
	_run(q.lie, q, which)
	stats["lie"] = int(stats["lie"]) + which.size()


# and which to shade: those whose relief is new, or whose neighbour's is, then one a frame that the sun has left behind
func _shade(q: Sheet, eye: Vector2, sun_: Vector3, most: int) -> void:
	if not q.asked_shade.is_empty() or (q.whole and Engine.get_process_frames() % 4 != q.m & 3):
		return
	var c := eye / q.m
	var owed := []
	var stale := -1
	var far := SUN_STEP
	var none := true
	for s in 64:
		var t := q.held[s]
		if t == NOWHERE or t.x < q.at.x or t.y < q.at.y or t.x >= q.at.x + SIDE or t.y >= q.at.y + SIDE:
			continue
		if q.seen[s] != t or q.owes[s] == 1:
			owed.append([(Vector2(t) + Vector2(0.5, 0.5) - c).length_squared() + (0.0 if q.seen[s] != t else 100.0), s, t])
		else:
			none = false
			if q.sun[s].dot(sun_) < far:
				far = q.sun[s].dot(sun_)
				stale = s
	if owed.is_empty():
		if stale < 0:
			return
		owed.append([0.0, stale, q.held[stale]])
	elif not none and owed.size() > most:
		owed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		owed.resize(most)
	var which := PackedInt32Array()
	for o: Array in owed:
		which.append(o[1])
		q.asked_shade.append([o[1], o[2]])
		q.owes[o[1]] = 0
		q.sun[o[1]] = sun_
	var m := (q.shade.get_child(0) as Brush).material as ShaderMaterial
	m.set_shader_parameter("sun_w", sun_)
	m.set_shader_parameter("noise_off", _origin)
	_run(q.shade, q, which)
	stats["shade"] = int(stats["shade"]) + which.size()


func _run(v: SubViewport, q: Sheet, which: PackedInt32Array) -> void:
	var b := v.get_child(0) as Brush
	(b.material as ShaderMaterial).set_shader_parameter("ng_window", Vector3i(q.at.x, q.at.y, q.m))
	if v == q.lie:
		var a := Vector2(q.at) * q.m      # (in metres from the window's first tile)
		_ways_to(b.material as ShaderMaterial, Rect2(a, Vector2(q.m, q.m) * SIDE).grow(9.0), a)
	b.paint(which)
	if v.render_target_clear_mode == SubViewport.CLEAR_MODE_ONCE and v.has_meta("begun"):
		v.render_target_clear_mode = SubViewport.CLEAR_MODE_NEVER
	v.set_meta("begun", true)
	v.render_target_update_mode = SubViewport.UPDATE_ONCE


# the trails' pieces within a box of the scene, on a material that reads lib/near_ground's ng_way: in metres from o
func _ways_to(m: ShaderMaterial, r: Rect2, o: Vector2) -> void:
	var ways: Variant = region.get("land_ways")
	var p: PackedVector4Array = (ways as RefCounted).call("pieces", r, o, WAYS) if ways != null else PackedVector4Array()
	m.set_shader_parameter("ng_ways", p.size())
	if not p.is_empty():
		p.resize(WAYS)
		m.set_shader_parameter("ng_way", p)


## how high the relief stands over the land at a place of the local frame, by the last picture of it that came back: 0 where that has not got it
func lift_at(x: float, z: float) -> float:
	if _lift.is_empty() or not visible:
		return 0.0
	var p := (Vector2(x, z) + _origin - _lift_at) / PROBE_M
	if maxf(absf(p.x), absf(p.y)) > PROBE:
		return 0.0
	p = (p + Vector2(PROBE, PROBE) * 0.5 - Vector2(0.5, 0.5)).clamp(Vector2.ZERO, Vector2(PROBE - 1.001, PROBE - 1.001))
	var i := int(p.x)
	var j := int(p.y)
	var k := j * PROBE + i
	return lerpf(lerpf(_lift[k], _lift[k + 1], p.x - i), lerpf(_lift[k + PROBE], _lift[k + PROBE + 1], p.x - i), p.y - j)


# the same for somebody's feet: 0 when they stand on a bridge, a floor or a rock
func _under_foot(x: float, z: float) -> float:
	return lift_at(x, z) if _on_land else 0.0


# asks the card for the relief round the walker again when they have gone half a metre, a little ahead of them, and once a second besides
func _ask_lift(feet: Vector2, dt: float) -> void:
	_probe_age += dt
	if _probe_state != 0 or (_lift_at.x != INF and feet.distance_to(_lift_at) < 0.5 and _probe_age < 1.0):
		return
	if _probe == null:
		var sh := Shader.new()
		sh.code = PROBE_PASS
		var m := ShaderMaterial.new()
		m.shader = sh
		_bind(m, true)
		_probe = SubViewport.new()
		_probe.name = "Probe"
		_probe.size = Vector2i(PROBE, PROBE)
		_probe.disable_3d = true
		_probe.transparent_bg = true
		_probe.use_hdr_2d = true
		_probe.gui_disable_input = true
		var r := ColorRect.new()
		r.size = Vector2(PROBE, PROBE)
		r.material = m
		_probe.add_child(r)
		add_child(_probe)
	var go := (feet - _feet_was) / maxf(dt, 1e-3) if _feet_was.x != INF else Vector2.ZERO
	_probe_at = ((feet + (go * 0.12).limit_length(0.8)) / PROBE_M).round() * PROBE_M
	var pm := (_probe.get_child(0) as ColorRect).material as ShaderMaterial
	pm.set_shader_parameter("at", Vector2(fposmod(_probe_at.x, 256.0), fposmod(_probe_at.y, 256.0)))
	pm.set_shader_parameter("ng_reach", Vector4(reach.x, reach.y, 1.0, 0.0))
	_probe.render_target_update_mode = SubViewport.UPDATE_ONCE
	_probe_state = 1
	_probe_age = 0.0


func _fetch_lift() -> void:
	_probe_state = 2
	var rd := RenderingServer.get_rendering_device()
	var t := RenderingServer.texture_get_rd_texture(_probe.get_texture().get_rid()) if rd != null else RID()
	var at := _probe_at
	if not t.is_valid() or rd.texture_get_data_async(t, 0, func(d: PackedByteArray) -> void: _lift_came.call_deferred(d, at)) != OK:
		_probe_state = -1


func _lift_came(d: PackedByteArray, at: Vector2) -> void:
	if d.size() != PROBE * PROBE * 8:
		_probe_state = -1
		return
	var a := PackedFloat32Array()
	a.resize(PROBE * PROBE)
	for i in a.size():
		a[i] = d.decode_half(8 * i)
	_lift = a
	_lift_at = at
	_probe_state = 0


# after a frame: what was asked for is there
func _painted() -> void:
	if _probe_state == 1:
		RenderingServer.call_on_render_thread(_fetch_lift)
	for q in _sheets:
		for o: Array in q.asked:
			q.held[o[0]] = o[1]
			for j in 3:
				for i in 3:
					q.owes[q.slot((o[1] as Vector2i) + Vector2i(i - 1, j - 1))] = 1
		q.asked.clear()
		for o: Array in q.asked_shade:
			q.seen[o[0]] = o[1]
		q.asked_shade.clear()


# metres round the eye to the nearest place of the window that is not drawn, relief and shade
func _good_to(q: Sheet, eye: Vector2) -> float:
	if q.at == NOWHERE:
		return 0.0
	var a := Vector2(q.at) * q.m
	var r := minf(minf(eye.x - a.x, eye.y - a.y), minf(a.x + q.m * SIDE - eye.x, a.y + q.m * SIDE - eye.y))
	if q.whole:
		return maxf(r, 0.0)
	q.whole = q.idle
	for j in SIDE:
		for i in SIDE:
			var t := q.at + Vector2i(i, j)
			if q.seen[q.slot(t)] != t:
				q.whole = false
				var p := Vector2(t) * q.m
				r = minf(r, Vector2(maxf(maxf(p.x - eye.x, eye.x - p.x - q.m), 0.0), maxf(maxf(p.y - eye.y, eye.y - p.y - q.m), 0.0)).length())
	return maxf(r, 0.0)


# --------------------------------------------------------------------------------------------------------------- the land
# the chunk's arrays that block lies in (8 blocks a chunk each way), or null
func _arrays(b: Vector2i) -> Variant:
	var c: Variant = (region.get("chunks") as Dictionary).get(region.call("_key", 0, b.x >> 3, b.y >> 3))
	return (c as Dictionary).get("arr") if c != null else null


# the posts round the eye copied out of the chunks, a block at a time; the maps' tiles over a block whose chunk was built again are owed again
func _land(eye: Vector2, most: int) -> void:
	_land_tick += 1
	if not _land_owed and _land_tick % 30 != 0 and eye.distance_to(_land_eye) < 2.0:
		return
	_land_eye = eye
	_land_owed = false
	var owed := []
	var here := 0
	for j in range(floori((eye.y - LAND_R) / BLOCK_M), floori((eye.y + LAND_R) / BLOCK_M) + 1):
		for i in range(floori((eye.x - LAND_R) / BLOCK_M), floori((eye.x + LAND_R) / BLOCK_M) + 1):
			var b := Vector2i(i, j)
			var s := (i & 7) + (j & 7) * 8
			var arr: Variant = _arrays(b)
			if arr == null:
				if _block[s] != b:
					_block[s] = NOWHERE
					_land_owed = true
			elif _block[s] == b and is_same(_block_of[s], arr):
				here += 1
			else:
				owed.append([(Vector2(b) + Vector2(0.5, 0.5)).distance_squared_to(eye / BLOCK_M), s, b, arr])
	if owed.is_empty():
		return
	if here > 0 and owed.size() > most:
		owed.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		owed.resize(most)
		_land_owed = true
	for o: Array in owed:
		var again: bool = _block[o[1]] == o[2]
		_copy(o[2], o[3])
		_block[o[1]] = o[2]
		_block_of[o[1]] = o[3]
		if again:
			for q in _sheets:
				var r := Rect2(Vector2(o[2]) * BLOCK_M, Vector2(BLOCK_M, BLOCK_M)).grow(4.0)
				for s in 64:
					if q.held[s] != NOWHERE and r.intersects(Rect2(Vector2(q.held[s]) * q.m, Vector2(q.m, q.m))):
						q.held[s] = NOWHERE
						q.idle = false
						q.whole = false
		else:
			for q in _sheets:
				q.idle = false
				q.whole = false
	stats["blocks"] = int(stats["blocks"]) + owed.size()
	_tex0.update(_image(_land0))
	_tex1.update(_image(_land1))


func _copy(b: Vector2i, arr: Array) -> void:
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var C: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var U: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var T: Variant = arr[Mesh.ARRAY_CUSTOM2]
	var M: Variant = arr[Mesh.ARRAY_CUSTOM3]      # (z, w: the slope's own gullies, krator/land_shape.gd)
	var w := 65      # vertices a side of a chunk
	var i0 := (b.x & 7) * 8
	var j0 := (b.y & 7) * 8
	var x0 := b.x * BLOCK_M
	var z0 := b.y * BLOCK_M
	var kept := _keep_outs(Rect2(x0, z0, BLOCK_M, BLOCK_M))
	for j in 8:
		for i in 8:
			var k := (j0 + j) * w + i0 + i
			var at := (((b.y * 8 + j) & 63) * POSTS + ((b.x * 8 + i) & 63)) * 4
			var n := N[k]
			_land0[at] = V[k].y
			_land0[at + 1] = n.x
			_land0[at + 2] = n.z
			_land0[at + 3] = _leave(kept, x0 + i * 4.0, z0 + j * 4.0, V[k].y)
			_land1[at] = C[k].r
			_land1[at + 1] = U[k].x
			_land1[at + 2] = U[k].y
			var ledge := clampf((T as PackedFloat32Array)[k * 4], 0.0, 1.0) if T is PackedFloat32Array else 0.0
			if M is PackedFloat32Array:
				# in one number with the terrace: lib/near_ground ng_air takes them apart
				ledge = minf(ledge, 0.998) + 2.0 * roundf(clampf((M as PackedFloat32Array)[k * 4 + 2], 0.0, 1.0) * 63.0) + 128.0 * roundf(clampf((M as PackedFloat32Array)[k * 4 + 3], 0.0, 1.1) * 56.0)
			_land1[at + 3] = ledge


# the keep-outs that reach a square of the land: rectangles and circles, what lies flat (Vector4), pools ([Rect2, level]), towns (their cut's record)
func _keep_outs(r: Rect2) -> Array:
	var out := []
	var wide := r.grow(14.0)
	for q: Rect2 in _keep_rects:
		if q.intersects(wide):
			out.append(q)
	for d: Array in _keep_discs:
		if wide.grow(float(d[2])).has_point(Vector2(d[0], d[1])):
			out.append(Vector3(d[0], d[1], d[2]))
	for h: Vector3 in region.get("skylight_holes"):
		if h.z > 0.0 and wide.grow(h.z + 6.0).has_point(Vector2(h.x, h.y)):
			out.append(Vector3(h.x, h.y, h.z + 6.0))
	if not _floors.is_empty():
		var near := r.grow(4.0)
		for j in range(floori(r.position.y / FLOOR_BIN), floori(r.end.y / FLOOR_BIN) + 1):
			for i in range(floori(r.position.x / FLOOR_BIN), floori(r.end.x / FLOOR_BIN) + 1):
				for b: Vector4 in _floors.get(Vector2i(i, j), []):
					if b.x < near.end.x and b.z > near.position.x and b.y < near.end.y and b.w > near.position.y:
						out.append(b)
	for w: Array in _waters:
		if (w[0] as Rect2).intersects(r.grow(2.0)):
			out.append(w)
	for c: Dictionary in _cuts:
		if (c["box"] as Rect2).intersects(r):
			out.append(c)
	if (not _pave_tiles.is_empty() or not _pave_bins.is_empty()) and _has_pave(r.grow(7.0)):
		out.append(&"pave")
	return out


func _has_pave(r: Rect2) -> bool:
	_pave_mu.lock()
	var res := _has_pave_locked(r)
	_pave_mu.unlock()
	return res


func _has_pave_locked(r: Rect2) -> bool:
	var tx0 := floori(r.position.x / PAVE_TILE_M)
	var tz0 := floori(r.position.y / PAVE_TILE_M)
	var tx1 := floori(r.end.x / PAVE_TILE_M)
	var tz1 := floori(r.end.y / PAVE_TILE_M)
	var cx0 := floori(r.position.x / PAVE_CELL_M)
	var cz0 := floori(r.position.y / PAVE_CELL_M)
	var cx1 := floori(r.end.x / PAVE_CELL_M)
	var cz1 := floori(r.end.y / PAVE_CELL_M)
	for tz in range(tz0, tz1 + 1):
		for tx in range(tx0, tx1 + 1):
			var pt: PaveTile = _get_pave_tile_locked(Vector2i(tx, tz))
			if pt == null:
				continue
			var lx0 := maxi(0, cx0 - (tx << 5))
			var lx1 := mini(31, cx1 - (tx << 5))
			var lz0 := maxi(0, cz0 - (tz << 5))
			var lz1 := mini(31, cz1 - (tz << 5))
			for lz in range(lz0, lz1 + 1):
				var ro := lz << 5
				for lx in range(lx0, lx1 + 1):
					if pt.b[ro | lx] != 0:
						return true
	return false


func _pave_leave(x: float, z: float) -> float:
	_pave_mu.lock()
	var res := _pave_leave_locked(x, z)
	_pave_mu.unlock()
	return res


func _pave_leave_locked(x: float, z: float) -> float:
	var cx := floori(x / PAVE_CELL_M)
	var cz := floori(z / PAVE_CELL_M)
	var pt0: PaveTile = _get_pave_tile_locked(Vector2i(cx >> 5, cz >> 5))
	if pt0 != null and pt0.b[((cz & 31) << 5) | (cx & 31)] != 0:
		return 0.0
	var best_d2 := 100
	var last_tk := Vector2i(999999, 999999)
	var cur_pt: PaveTile = null
	for dz in range(-3, 4):
		var nz := cz + dz
		var tz := nz >> 5
		var row := (nz & 31) << 5
		var dz2 := dz * dz
		if dz2 >= best_d2:
			continue
		for dx in range(-3, 4):
			var d2 := dx * dx + dz2
			if d2 >= best_d2:
				continue
			var nx := cx + dx
			var tk := Vector2i(nx >> 5, tz)
			if tk != last_tk:
				last_tk = tk
				cur_pt = _get_pave_tile_locked(tk)
			if cur_pt != null and cur_pt.b[row | (nx & 31)] != 0:
				best_d2 = d2
				if best_d2 <= 1:
					return 0.0
	if best_d2 >= 10:
		return 1.0
	return smoothstep(2.4, 6.2, sqrt(float(best_d2)) * PAVE_CELL_M)


## how much relief may stand at a place of the scene, y its height: none in a keep-out nor within 6 m of one (it is read off posts 4 m apart, so what a
## post allows reaches past it), all of it 14 m from one; none on what lies flat in a station and all of it a post further, none in a pool; none on a
## town's paved streets, plazas or building footprints; none on a trail
func _leave(kept: Array, x: float, z: float, y: float) -> float:
	var d := INF
	var flat := INF
	var town := 0.0
	var check_pave := false
	for q: Variant in kept:
		if q is StringName:
			check_pave = true
		elif q is Vector4:
			var b: Vector4 = q
			flat = minf(flat, Vector2(maxf(maxf(b.x - x, x - b.z), 0.0), maxf(maxf(b.y - z, z - b.w), 0.0)).length())
		elif q is Rect2:
			var r: Rect2 = q
			d = minf(d, Vector2(maxf(maxf(r.position.x - x, x - r.end.x), 0.0), maxf(maxf(r.position.y - z, z - r.end.y), 0.0)).length())
		elif q is Array:
			if y < float(q[1]) + WET and (q[0] as Rect2).grow(2.0).has_point(Vector2(x, z)):
				flat = 0.0
		elif q is Dictionary:
			town = maxf(town, XsLakeMount.cut_w(q, x, z))
		else:
			d = minf(d, maxf(Vector2(x - (q as Vector3).x, z - (q as Vector3).y).length() - (q as Vector3).z, 0.0))
	var k := smoothstep(6.0, 14.0, d) if d < 14.0 else 1.0
	k *= smoothstep(0.0, 4.0, flat) if flat < 4.0 else 1.0
	k *= 1.0 - smoothstep(TOWN.x, TOWN.y, town) if town > TOWN.x else 1.0
	if check_pave and k > 0.0:
		k *= _pave_leave(x, z)
	if region.get("land_ways") == null and region.has_method("trail_near"):
		var t: float = (region.call("trail_near", x, z) as Vector2).x
		if t < 6.0:
			k *= smoothstep(2.0, 6.0, t)
	return k


## how much of the near grass stands at the land's posts from (i0, j0) on, n a side and 4 m apart: 1 all of it, 0 none (a town's lawn, a camp's floor).
## There the meadow's sward has its own (krator/biome_testbed_grass.gd near_by). Reads what setup laid down and no more: a worker may ask it
func grass_share(i0: int, j0: int, n: int) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(n * n)
	var kept := _keep_outs(Rect2(i0 * 4.0, j0 * 4.0, (n - 1) * 4.0, (n - 1) * 4.0))
	var wet := kept.any(func(q: Variant) -> bool: return q is Array)
	for j in n:
		for i in n:
			var x := (i0 + i) * 4.0
			var z := (j0 + j) * 4.0
			out[j * n + i] = smoothstep(0.3, 0.9, _leave(kept, x, z, float(region.call("height_at", x, z)) if wet else 0.0)) if not kept.is_empty() else 1.0
	return out


## is every blade in a square this one's own?
func ours(r: Rect2) -> bool:
	return _keep_outs(r).is_empty()


# is the land under a tile, and a post past it, copied?
func _land_under(t: Vector2i, m: int) -> bool:
	var a := Vector2i(floori(t.x * m / BLOCK_M), floori(t.y * m / BLOCK_M))
	var b := Vector2i(floori(((t.x + 1) * m + 4) / BLOCK_M), floori(((t.y + 1) * m + 4) / BLOCK_M))
	for j in range(a.y, b.y + 1):
		for i in range(a.x, b.x + 1):
			if _block[(i & 7) + (j & 7) * 8] != Vector2i(i, j):
				return false
	return true


## the land's height at a place of the local frame, from the nearest post copied; NAN where none is
func height_near(x: float, z: float) -> float:
	var i := roundi((x + _origin.x) / 4.0)
	var j := roundi((z + _origin.y) / 4.0)
	if _block[((i >> 3) & 7) + ((j >> 3) & 7) * 8] != Vector2i(i >> 3, j >> 3):
		return NAN
	return _land0[((j & 63) * POSTS + (i & 63)) * 4]


# --------------------------------------------------------------------------------------------------------------- the rings
func _make_rings() -> void:
	_ring_mesh = [HeroGround.clip_grid(CELLS, -1, -1), HeroGround.clip_grid(CELLS, 0, 0), HeroGround.clip_grid(CELLS, 1, 0), HeroGround.clip_grid(CELLS, 0, 1), HeroGround.clip_grid(CELLS, 1, 1)]
	for i in RINGS:
		var r := Node3D.new()
		var c := FINEST * pow(2.0, i)
		r.name = "Ring%d" % i
		r.scale = Vector3(c, 1.0, c)
		add_child(r)
		for m: ArrayMesh in _ring_mesh[mini(i, 1)]:
			var n := MeshInstance3D.new()
			n.mesh = m
			n.material_override = mat
			n.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF      # (near_shade draws what it would throw)
			var a := m.custom_aabb
			n.custom_aabb = AABB(Vector3(a.position.x, -180.0, a.position.z), Vector3(a.size.x, 360.0, a.size.z))
			r.add_child(n)
		_rings.append(r)
		_ring_hole.append(mini(i, 1))


func _follow(eye: Vector3, y: float) -> void:
	var finer := Vector2.ZERO
	for i in RINGS:
		var n := _rings[i]
		var c := FINEST * pow(2.0, i)
		var s := 2.0 * c
		var o := Vector2(floorf(eye.x / s) * s, floorf(eye.z / s) * s)
		if i > 0:
			var k := (finer - o) / c
			var v := 1 + roundi(k.x) + 2 * roundi(k.y)
			if v != _ring_hole[i]:
				_ring_hole[i] = v
				for j in n.get_child_count():
					(n.get_child(j) as MeshInstance3D).mesh = _ring_mesh[v][j]
		n.position = Vector3(o.x, y, o.y)
		finer = o
	_step_down(Vector4(finer.x, finer.y, HALF - 4.5, SINK))


# the chunks' step down under the rings
func _step_down(to: Vector4) -> void:
	if to != _sink:
		_sink = to
		(region.get("mat_ground") as ShaderMaterial).set_shader_parameter("ng_sink", to)


# --------------------------------------------------------------------------------------------------------------- the stones
func _make_stones() -> void:
	var b := HeroGround.blob(SHAPES)
	var c := Image.load_from_file(SCAN + "c.webp")
	var n := Image.load_from_file(SCAN + "n.webp")
	if b.is_empty() or c == null or n == null:
		push_warning("near_ground: no stones (%s and %s*.webp: git lfs pull)" % [SHAPES, SCAN])
		return
	var by := {}
	var S: Array = b["head"]["surfaces"]
	var M := HeroGround.meshes(b)
	for i in S.size():
		by[str((S[i] as Dictionary)["name"])] = M[i]
	c.generate_mipmaps()
	n.generate_mipmaps()
	var m := ShaderMaterial.new()
	m.shader = STONE
	var g: ShaderMaterial = region.get("mat_ground")
	for k: String in ["bs_map_id", "bs_rules", "bs_box", "bs_pairs", "bs_crumbs", "bs_c", "bs_n"]:
		m.set_shader_parameter(k, g.get_shader_parameter(k))
	m.set_shader_parameter("grain", 0.0 if OS.get_cmdline_user_args().has("--smooth-stones") else 1.0)
	m.set_shader_parameter("scan_c", ImageTexture.create_from_image(c))
	m.set_shader_parameter("scan_n", ImageTexture.create_from_image(n))
	_mats.append(m)
	_bind(m, true)
	var last := {}
	for q in STONES:
		last[q[0]] = maxf(last.get(q[0], 0.0), q[3])
	for q in STONES:
		var cell: float = CELL[q[0]]
		for shape in int(q[4]):
			for sector in int(q[5]):
				var t := MultiMeshInstance3D.new()
				t.name = "Stones%d.%d.%d.%d" % [q[0], q[1], shape, sector]
				t.multimesh = _cells(by[BOULDERS[shape] if int(q[1]) < 0 else "pebble%d.%d" % [(shape * 2 + int(q[0])) % 5, q[1]]], cell, q[2], q[3], q[4], shape, q[5], sector)
				t.material_override = m
				t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				t.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
				t.set_instance_shader_parameter("octave", float(q[0]))
				t.set_instance_shader_parameter("reach", Vector3(q[2] if float(q[2]) > 0.0 else -1.0, q[3], 1.0 if float(q[3]) == float(last[q[0]]) else 0.0))
				add_child(t)
				_stone_tiles.append([t, cell])


# --------------------------------------------------------------------------------------------------------------- the grass
func _make_grass() -> void:
	if OS.get_cmdline_user_args().has("--no-near-grass"):
		return
	var m := ShaderMaterial.new()
	m.shader = GRASS
	_rules_to(m)
	_mats.append(m)
	_bind(m, true)
	for turf in [false, true]:
		var from := -1.0
		var rows: Array[Array] = FILL if turf else TUFTS
		var cell := TURF if turf else TUFT
		for l in rows.size():
			var q := rows[l]
			for shape in int(q[4]):
				var mesh := HeroGround._sward([0, q[1], q[2], q[0], q[5]], 7177 + l) if turf else HeroGround._tussock([0, q[1], q[2], q[3], q[0], q[4], q[5]], 7100 + l * 10 + shape)
				for sector in int(q[6]):
					var t := MultiMeshInstance3D.new()
					t.name = "%s%d.%d.%d" % ["Turf" if turf else "Tufts", l, shape, sector]
					t.multimesh = _cells(mesh, cell, maxf(from, 0.0), q[0], q[4], shape, q[6], sector)
					t.material_override = m
					t.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					t.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
					t.set_instance_shader_parameter("reach", Vector2(from, q[0]))
					t.set_instance_shader_parameter("level", -1.0 - l if turf else float(l))
					t.set_instance_shader_parameter("last", 1.0 if l == rows.size() - 1 else 0.0)
					add_child(t)
					_grass_tiles.append([t, cell])
			from = q[0]


## does it draw the grass within the sward's near ring? (Not drawn from over HIGH, where that ring is out of sight too)
func has_grass() -> bool:
	return on and grass_on and not _grass_tiles.is_empty()


# an instance for every cell of a ring of them round the eye that this shape takes, in one of `sectors` quarters; the shader does the rest
static func _cells(mesh: ArrayMesh, cell: float, from: float, to: float, shapes: int, shape: int, sectors: int, sector: int) -> MultiMesh:
	var n := ceili(to * 1.10 / cell) + 2
	var a := maxf(from * 0.90 - 2.0 * cell, 0.0)
	var b := to * 1.10 + 2.0 * cell
	var out := PackedFloat32Array()
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for j in range(-n, n):
		for i in range(-n, n):
			if posmod(i + j * 2, shapes) != shape or (sectors == 4 and (0 if i < 0 else 1) + (0 if j < 0 else 2) != sector):
				continue
			var p := Vector2((i + 0.5) * cell, (j + 0.5) * cell)
			if p.length() < a or p.length() > b:
				continue
			out.append_array([1.0, 0.0, 0.0, p.x, 0.0, 1.0, 0.0, 0.0, 0.0, 0.0, 1.0, p.y])
			lo = lo.min(p)
			hi = hi.max(p)
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = out.size() / 12
	mm.buffer = out
	mm.custom_aabb = AABB(Vector3(lo.x - 1.0, -120.0, lo.y - 1.0), Vector3(hi.x - lo.x + 2.0, 240.0, hi.y - lo.y + 2.0))
	return mm


# --------------------------------------------------------------------------------------------------------------- a frame
## once a frame, after the region's own step: eye and feet in the local frame (feet INF where nobody walks)
func step(eye: Vector3, feet: Vector3, dt: float) -> void:
	if mat == null:
		return
	var u0 := Time.get_ticks_usec()
	var org: Vector2 = region.get("origin")
	var moved := org != _origin
	_origin = org
	var at := Vector2(eye.x + org.x, eye.z + org.y)
	var y := height_near(eye.x, eye.z)
	var draw := on and not is_nan(y) and eye.y - y < HIGH
	# (with the eye high over the land nothing is copied and nothing drawn; it is all found again on the way down)
	if on and (draw or is_nan(y)) and (not is_nan(y) or eye.y - float(region.call("local_h", eye.x, eye.z)) < HIGH):
		_land(at, 2)
		var sun_: Variant = (region.get("mat_ground") as ShaderMaterial).get_shader_parameter("sun_w")
		for i in [1, 0]:      # (the fine map's shade asks the wide one where the stones lie)
			_shade(_sheets[i], at, sun_ if sun_ is Vector3 else Vector3.UP, 3)
			_paint(_sheets[i], at, 2)
	if draw:
		var to := Vector2(_good_to(_sheets[0], at), _good_to(_sheets[1], at))
		# (what is new comes up out of the ground at a run; after a jump it stands at once)
		reach = to if not visible or reach == Vector2.ZERO else Vector2(minf(to.x, reach.x + 25.0 * dt), minf(to.y, reach.y + 60.0 * dt))
		draw = _ground_here(at)
	if draw != visible:
		visible = draw
		if not draw:
			_step_down(Vector4.ZERO)
			reach = Vector2.ZERO
	if draw:
		if region.get("land_ways") != null:
			if at.distance_to(_ways_eye) > WAYS_STEP:
				_ways_eye = at
				_ways_to(mat, Rect2(at - Vector2(WAYS_R, WAYS_R), Vector2(WAYS_R, WAYS_R) * 2.0), at)
				moved = true
			if moved:
				mat.set_shader_parameter("ng_way_o", _ways_eye - org)      # (the pieces lie where they lay: only the local frame moves under them)
		_follow(eye, roundf(y / 16.0) * 16.0)
		var on_foot := feet.x != INF and feet.is_finite()
		_on_land = on_foot and absf(feet.y - float(region.call("local_h", feet.x, feet.z))) < 0.6
		if on_foot and lifts:
			var f := Vector2(feet.x + org.x, feet.z + org.y)
			_ask_lift(f, dt)
			_feet_was = f
		feet_lift = lerpf(feet_lift, _under_foot(feet.x, feet.z) if lifts else 0.0, 1.0 - exp(-dt / 0.08))
		var vp := get_viewport()
		var c := vp.get_camera_3d()
		var px := 2.0 * tan(deg_to_rad(c.fov) * 0.5) / maxf(vp.get_visible_rect().size.y * vp.scaling_3d_scale, 1.0) if c != null else 0.0013
		var thread := 0.5 if vp.msaa_3d == Viewport.MSAA_DISABLED else (0.36 if vp.msaa_3d == Viewport.MSAA_2X else 0.31)
		var sun: Variant = (region.get("mat_ground") as ShaderMaterial).get_shader_parameter("sun_w")
		for m: ShaderMaterial in [mat] + _mats:
			m.set_shader_parameter("ng_eye", eye)
			m.set_shader_parameter("ng_reach", Vector4(reach.x, reach.y, 1.0, 0.0))
			m.set_shader_parameter("ng_feet", Vector3(feet.x, feet.z, 1.0) if _on_land else Vector3(1.0e6, 1.0e6, 0.0))
			m.set_shader_parameter("ng_lift", feet_lift)
			if m != mat:
				m.set_shader_parameter("px_angle", px)
				m.set_shader_parameter("thread", thread)
				m.set_shader_parameter("sun_w", sun)
			if moved or not _drawn_now:
				m.set_shader_parameter("ng_shift", Vector2(fposmod(org.x, 256.0), fposmod(org.y, 256.0)))
				m.set_shader_parameter("noise_off", org)
		for of: Array in [[_stone_tiles, stones_on], [_grass_tiles, grass_on]]:
			for t: Array in of[0]:
				var cell: float = t[1]
				(t[0] as Node3D).visible = of[1]
				(t[0] as Node3D).position = Vector3(roundf(eye.x / cell) * cell, y, roundf(eye.z / cell) * cell)
		_holes(at)
	_drawn_now = draw
	var lay := Vector4(fposmod(org.x, 256.0), fposmod(org.y, 256.0), reach.y, 1.0 if draw and lifts else 0.0)
	if lay != _lay:
		_lay = lay
		RenderingServer.global_shader_parameter_set("k_lift_at", lay)
	stats["us"] = Time.get_ticks_usec() - u0


# the whole of what the rings cover is copied
func _ground_here(at: Vector2) -> bool:
	for j in range(floori((at.y - HALF - 4.0) / BLOCK_M), floori((at.y + HALF + 4.0) / BLOCK_M) + 1):
		for i in range(floori((at.x - HALF - 4.0) / BLOCK_M), floori((at.x + HALF + 4.0) / BLOCK_M) + 1):
			if _block[(i & 7) + (j & 7) * 8] != Vector2i(i, j):
				return false
	return true


# the region's skylights cut the rings as they cut its chunks
func _holes(at: Vector2) -> void:
	var hs: Array = region.call("_holes_for_box", at.x - HALF, at.y - HALF, at.x + HALF, at.y + HALF)
	if hs.size() != int(get_meta("holes", 0)) or not hs.is_empty():
		var arr: Array[Vector3] = []
		for h: Vector3 in hs:
			arr.append(h)
		arr.resize(32)
		mat.set_shader_parameter("skylight_holes", arr)
		mat.set_shader_parameter("skylight_hole_count", hs.size())
		set_meta("holes", hs.size())


## is all of it here, for a picture: every tile of both maps drawn and shaded
func settled() -> bool:
	return not visible or _sheets.all(func(q: Sheet) -> bool: return q.idle and q.asked.is_empty() and q.asked_shade.is_empty() and q.seen == q.held and not q.owes.has(1))


## the maps as pictures, for a look or a test: <to>_lie4.png (r relief, g lumps, both 10 cm either way of grey; b stones),
## <to>_grass4.png (g how much of the place, r how dry) and <to>_shade4.png
func save_maps(to: String) -> void:
	for q in _sheets:
		var a := q.lie.get_texture().get_image()
		a.convert(Image.FORMAT_RGBAF)
		var g := Image.create_empty(a.get_width(), a.get_height(), false, Image.FORMAT_RGB8)
		for j in a.get_height():
			for i in a.get_width():
				var c := a.get_pixel(i, j)
				a.set_pixel(i, j, Color(0.5 + 5.0 * c.r, 0.5 + 5.0 * c.g, absf(c.b), 1.0))      # (under 0 on a trail)
				var k := floorf(c.a) / 15.0
				g.set_pixel(i, j, Color(k * (1.0 - fposmod(c.a, 1.0)), k, 0.0))
		a.convert(Image.FORMAT_RGB8)
		a.save_png("%s_lie%d.png" % [to, q.m])
		g.save_png("%s_grass%d.png" % [to, q.m])
		var b := q.shade.get_texture().get_image()
		b.convert(Image.FORMAT_RGB8)
		b.save_png("%s_shade%d.png" % [to, q.m])


func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_painted):
		RenderingServer.frame_post_draw.disconnect(_painted)
	RenderingServer.global_shader_parameter_set("k_lift_at", Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("k_lift", RID())
	if NearLift.ask.is_valid() and NearLift.ask.get_object() == self:
		NearLift.ask = Callable()
	if _probe_state == 2:
		# (what is still on its way to the walker's feet is waited for: it must not come back into a game that has closed)
		var t := RenderingServer.texture_get_rd_texture(_probe.get_texture().get_rid())
		RenderingServer.call_on_render_thread(func() -> void: RenderingServer.get_rendering_device().texture_get_data(t, 0))
		RenderingServer.force_sync()
