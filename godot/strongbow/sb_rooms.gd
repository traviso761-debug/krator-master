extends Node3D
## THE ARCOLOGY'S OWN ROOMS (the owner, 2026-12-23: "wire in town, hamlet and arcology interiors"). The design's drums, terraces and
## foot blocks are empty shells; the page's plan (settlements/strongbow/src/33-sb-rooms.js) says who lives in each. This lays that
## plan out at people's size ("adjust the number of floors ... rather than make things awkwardly sized for people"):
##   - DRUMS 6.1, 6.0, 5.1, 5.0: 22 storeys of 3.46 m, each a ring of 24 rooms round a gallery, the gallery round an open well; a
##     stair a storey, lift L1 stopping at the lowest storey of the first three, and a stair up the neck from 5.1 to 5.0;
##   - RINGS: the pavilion rings of terraces T1 to T3: 29 rooms each on the garden, and a way through;
##   - BLOCKS: the three foot blocks (the governor's and the customs' offices under the barracks; the guild, sheds and stores under the
##     workshops; the granary under homes): strips of rooms on corridors that meet in a concourse with the stairs, entered from the lobby.
## Kept shut, as the page has them: the sealed, ruined and outcasts' drums, the burned top of the east block, the galleries, the Order's.
## A storey is drawn from meshes its like share, its colliders stand while the eye is near, and strongbow/sb_furnish.gd furnishes and
## lights its rooms a room at a time. In the frame of the host (xanadu/xa_strongbow_mount.gd); PLACES in the page's metres, SIZES in ours.

const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const PAGE := Vector3(0.0, -900.0, 31.876)
const UP_FLOOR := 0.05                # a lowest storey's boards over the shell's own floor
const SLAB := 0.26
const DOOR := Vector2(1.1, 2.2)
const WALL := 0.16

## the drums: middle (page x, z), floor, height, storeys, the way its stair lies from the middle (degrees, page x to z)
const DRUMS := {
	"6.1": {"c": Vector2(0.0, 127.872), "y": 42.0, "h": 30.0, "n": 6, "turn": 0.0},
	"6.0": {"c": Vector2(0.0, 127.872), "y": 75.0, "h": 30.0, "n": 6, "turn": 0.0},
	"5.1": {"c": Vector2(-8.5, 116.87), "y": 114.0, "h": 25.0, "n": 5, "turn": -37.7},
	"5.0": {"c": Vector2(-25.5, 94.87), "y": 142.0, "h": 25.0, "n": 5, "turn": -37.7},
}
const LIFT := Vector2(0.0, 127.872)
const LIFT_HALF := 2.12               # the hole its car rises through, metres
const LIFT_DRUMS := ["6.1", "6.0", "5.1"]
## a drum's storey (metres from its middle)
const SECT := 24
const R_SHELL := 24.40
const R_LINING := 24.17               # the outer wall's lining: its outer face on each room's own axis
const R_RING := 17.60                 # the gallery's wall, its gallery side
const R_WELL := 6.5
const STAIR_R := 9.6
const STAIR_W := 1.6
const STAIR_RUN := 5.5
const HEAD := 2.35                    # headroom over a flight
const ALCOVES := [45.0, 135.0, 180.0, 225.0, 315.0]
const ALCOVE_R := 9.0
const ALCOVE_KINDS := [["tavern", "living", "shrine", "school", "living"], ["living", "tavern", "library", "living", "shrine"]]
## the neck from 5.1's top storey up to 5.0's lowest: a stair along the page's x (from, to, z; page metres)
const NECK := {"x0": -11.22, "x1": -22.78, "z": 105.87, "hole": -12.95}
const HOMES := ["bedroom", "bedroom", "kitchen", "cottage", "bedroom", "workshop"]

## the pavilion rings: middle, deck, the ring's outer wall, the way through (degrees)
const RINGS := {
	"T1": {"c": Vector2(0.0, 127.872), "y": 109.6, "r": 57.5, "door": -44.99, "cut": false},
	"T2": {"c": Vector2(-34.0, 83.87), "y": 171.6, "r": 47.4, "door": 0.66, "cut": true},
	"T3": {"c": Vector2(-34.0, 83.87), "y": 231.6, "r": 57.4, "door": 0.66, "cut": true},
}
const RING_SECT := 30
const RING_IN := 39.4                 # its garden wall (page metres)
const RING_H := 2.9                   # (T1's and T3's outer rooms lie under the floor of the drum over them, 3.05 m up)
## the wedges the tower's foot slopes through, inside their walls: it is cut out of them (rounds)
const RING_CUT := {"T3": [25, 26, 27, 28, 29]}
## where it comes down over the garden before their doors they have none there, but one from each to the next: from the room before the
## first of them, through to the way in after the last
const RING_LINK := {"T3": [26, 27, 28, 29]}
const LINK_AT := 1.5                  # a side door's middle, from the garden wall
## a stay's bracket comes in by the rim: the room's outer wall stands before it, so far in (metres)
const RING_SHORT := {"T3": {15: 2.45}}
const RING_TOP := 4.6                 # the garden wall runs up to the pavilion's roof

## the wedges that lie under the drum over them: their garden wall ends at their ceiling (4.6 m up it stood in the drum's rooms)
const RING_LOW := {"T1": [17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29], "T3": [1, 2, 3, 22, 23, 24, 25, 26, 27, 28, 29]}

## the foot blocks: page box [x0, x1, z0, z1], strips, storeys, those with stairs, the rooms a wing's side takes
const BLOCKS := {
	"w": {"box": [-160.0, -62.0, 120.0, 186.0], "strips": 3, "storeys": 4, "stairs": [1], "bays": 6},
	"e": {"box": [62.0, 160.0, 20.0, 186.0], "strips": 7, "storeys": 3, "stairs": [1, 5], "bays": 6},
	"back": {"box": [-56.0, 56.0, -8.0, 64.0], "strips": 3, "storeys": 4, "stairs": [1], "bays": 7},
}
const BLOCK_Y := 0.25
const BLOCK_H := 4.15
const BLOCK_RUN := 6.6
const BAY := 5.0
const CORR := 1.2                     # half a corridor
## the corner tower's part inside the west block's walls, cut out of its rooms: page box [x0, x1, z0, z1, y0, y1]
const CORNER := [-159.8, -150.7, 120.2, 124.7, 0.31, 14.6]
## the ways in from the lobby: [block, strip, side ("x0", "x1", "z1"), the lobby's glass there (page), how far off the middle (page x)]
const ENTRIES := [["w", 0, "x1", -59.6, 0.0], ["e", 5, "x0", 55.0, 0.0], ["back", 2, "z1", 68.6, 3.0]]     # (a column stands at x 0)

const NEAR := 15.0                    # a storey's colliders stand while the eye is so near it
const DROP := 28.0
const TICK := 0.1

var k := 0.692126
var X := Transform3D.IDENTITY
var skip_parts: Array = []            # ring/part ids handed off to strongbow/inside/sbi_mounted.gd (empty under --legacy-strongbow-rooms)
var flats: Array = []                 # a storey: {id, xf, half (its box), h, parts, rooms, node, body}
var lots: Array = []                  # what sb_furnish.gd furnishes: a room, or a storey's gallery or corridors
var stats := {"storeys": 0, "rooms": 0, "bodies": 0, "worst_ms": 0.0}
var hour_node: Node = null
var _parts := {}
var _wait := 0.0
var _glass_wait := 0.0
var _hour := -1.0
static var _glass: StandardMaterial3D = null


# ---------------------------------------------------------------- the shell's cuts (page boxes to the design's)

static func cuts(kk: float, skip: Array = []) -> Array:
	var out := []
	var box := func(x0: float, x1: float, y0: float, y1: float, z0: float, z1: float) -> void:
		out.append(AABB(Vector3(x0, y0, z0) + PAGE, Vector3(x1 - x0, y1 - y0, z1 - z0)))
	var lh := LIFT_HALF / kk
	box.call(LIFT.x - lh, LIFT.x + lh, 113.4, 114.4, LIFT.y - lh, LIFT.y + lh)
	var nw := (STAIR_W * 0.5 + 0.1) / kk
	box.call(float(NECK["x1"]), float(NECK["hole"]), 138.4, 142.4, float(NECK["z"]) - nw, float(NECK["z"]) + nw)
	var tall := 2.6 / kk
	for id: String in RINGS:
		if id in skip:
			continue
		var R: Dictionary = RINGS[id]
		if bool(R["cut"]):
			var at := (R["c"] as Vector2) + Vector2.from_angle(deg_to_rad(float(R["door"]))) * float(R["r"])
			box.call(at.x - 1.2, at.x + 1.2, float(R["y"]) + 0.06, float(R["y"]) + tall, at.y - 1.1 / kk, at.y + 1.1 / kk)
	for e: Array in ENTRIES:
		var B: Array = BLOCKS[e[0]]["box"]
		var hw := 0.95 / kk
		var glass := float(e[3])
		var y0 := BLOCK_Y + 0.06
		if e[2] == "z1":
			box.call(float(e[4]) - hw, float(e[4]) + hw, y0, y0 + tall, float(B[3]) - 0.5, glass + 1.2)
		else:
			var z := strip_z(e[0], int(e[1]), kk)
			var wall: float = B[1] if e[2] == "x1" else B[0]
			box.call(minf(wall, glass) - 1.4, maxf(wall, glass) + 1.4, y0, y0 + tall, z - hw, z + hw)
	return out


## what the terraces send through the drums, inside their walls where nothing sees it (the pavilion's roof through 5.1's lowest storey,
## the corbel under T2 through 5.0's highest, the tower's foot through T3's ring, the west block's corner tower): the design's
static func rounds(kk: float) -> Array:
	var out := []
	for id: String in ["5.1", "5.0"]:
		var d: Dictionary = DRUMS[id]
		var c: Vector2 = d["c"]
		out.append([c.x + PAGE.x, c.y + PAGE.z, 35.15, float(d["y"]) + 0.06 + PAGE.y, float(d["y"]) + float(d["h"]) - 0.05 + PAGE.y])
	var o := Vector2(PAGE.x, PAGE.z)
	for id: String in RING_CUT:
		var R: Dictionary = RINGS[id]
		var c: Vector2 = (R["c"] as Vector2) + o
		for i: int in RING_CUT[id]:
			var a := Vector2.from_angle(deg_to_rad(float(R["door"]) + (float(i) - 0.5) * 360.0 / RING_SECT)) / cos(PI / RING_SECT)
			var b := Vector2.from_angle(deg_to_rad(float(R["door"]) + (float(i) + 0.5) * 360.0 / RING_SECT)) / cos(PI / RING_SECT)
			var r1 := _rim(id, kk) / kk
			out.append([PackedVector2Array([c + a * RING_IN, c + a * r1, c + b * r1, c + b * RING_IN]), float(R["y"]) + 0.06 + PAGE.y,
				float(R["y"]) + (UP_FLOOR + RING_H + 0.07) / kk + PAGE.y])
	out.append([PackedVector2Array([Vector2(CORNER[0], CORNER[2]) + o, Vector2(CORNER[1], CORNER[2]) + o, Vector2(CORNER[1], CORNER[3]) + o,
		Vector2(CORNER[0], CORNER[3]) + o]), float(CORNER[4]) + PAGE.y, float(CORNER[5]) + PAGE.y])
	return out


## a strip's middle line (page z) and width (metres)
static func strip_w(id: String, kk: float) -> float:
	var B: Array = BLOCKS[id]["box"]
	return ((float(B[3]) - float(B[2])) * kk - 0.3) / float(BLOCKS[id]["strips"])


static func strip_z(id: String, i: int, kk: float) -> float:
	return float(BLOCKS[id]["box"][2]) + (0.15 + strip_w(id, kk) * (float(i) + 0.5)) / kk


# ---------------------------------------------------------------- faces and shapes: a part of a storey

class Part:
	var faces := {}                   # a material's name -> [vertices, normals]
	var shapes: Array = []            # [Shape3D, Transform3D]
	var mesh: ArrayMesh = null

	func tri(mat: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
		if not faces.has(mat):
			faces[mat] = [PackedVector3Array(), PackedVector3Array()]
		var F: Array = faces[mat]
		var cw := (b - a).cross(c - a).dot(n) < 0.0      # (a face is drawn from the side its corners run clockwise on)
		F[0].append_array(PackedVector3Array([a, b, c] if cw else [a, c, b]))
		F[1].append_array(PackedVector3Array([n, n, n]))

	func quad(mat: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
		tri(mat, a, b, c, n)
		tri(mat, a, c, d, n)

	func box(mat: String, T: Transform3D, c: Vector3, size: Vector3, solid := true) -> void:
		var h := size * 0.5
		if mat != "":
			for ax in 3:
				for sg: float in [-1.0, 1.0]:
					var n := Vector3.ZERO
					n[ax] = sg
					var u := Vector3.ZERO
					u[(ax + 1) % 3] = h[(ax + 1) % 3]
					var v := Vector3.ZERO
					v[(ax + 2) % 3] = h[(ax + 2) % 3]
					var o := c + n * h[ax]
					quad(mat, T * (o - u - v), T * (o + u - v), T * (o + u + v), T * (o - u + v), T.basis * n)
		if solid:
			var bs := BoxShape3D.new()
			bs.size = size
			shapes.append([bs, T * Transform3D(Basis.IDENTITY, c)])

	## a convex floor piece (x, z), y0 to y1: its top, its underside
	func slab(top: String, under: String, P: PackedVector2Array, y0: float, y1: float, solid := true) -> void:
		for i in range(1, P.size() - 1):
			if top != "":
				tri(top, Vector3(P[0].x, y1, P[0].y), Vector3(P[i].x, y1, P[i].y), Vector3(P[i + 1].x, y1, P[i + 1].y), Vector3.UP)
			if under != "":
				tri(under, Vector3(P[0].x, y0, P[0].y), Vector3(P[i].x, y0, P[i].y), Vector3(P[i + 1].x, y0, P[i + 1].y), Vector3.DOWN)
		if solid:
			var pts := PackedVector3Array()
			for p: Vector2 in P:
				pts.append(Vector3(p.x, y1, p.y))
				pts.append(Vector3(p.x, y0, p.y))
			var sh := ConvexPolygonShape3D.new()
			sh.points = pts
			shapes.append([sh, Transform3D.IDENTITY])

	## a leaning bar from a to b, w wide, from lo to hi over that line
	func lean(mat: String, a: Vector3, b: Vector3, w: float, lo: float, hi: float, solid := true) -> void:
		var s := Vector3(b.z - a.z, 0.0, a.x - b.x).normalized() * w * 0.5
		var P := []
		for e: Vector3 in [a, b]:
			for q: float in [lo, hi]:
				for sg: float in [-1.0, 1.0]:
					P.append(e + s * sg + Vector3(0.0, q, 0.0))
		if mat != "":
			var f := (b - a) * Vector3(1.0, 0.0, 1.0)
			var up := (b - a).cross(s).normalized()
			up = up if up.y > 0.0 else -up
			quad(mat, P[2], P[3], P[7], P[6], up)
			quad(mat, P[0], P[1], P[5], P[4], -up)
			quad(mat, P[0], P[2], P[6], P[4], -s.normalized())
			quad(mat, P[1], P[3], P[7], P[5], s.normalized())
			quad(mat, P[0], P[1], P[3], P[2], -f.normalized())
			quad(mat, P[4], P[5], P[7], P[6], f.normalized())
		if solid:
			var sh := ConvexPolygonShape3D.new()
			sh.points = PackedVector3Array(P)
			shapes.append([sh, Transform3D.IDENTITY])

	func close(mats: Dictionary) -> Part:
		mesh = ArrayMesh.new()
		for m: String in faces:
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = faces[m][0]
			arr[Mesh.ARRAY_NORMAL] = faces[m][1]
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			mesh.surface_set_material(mesh.get_surface_count() - 1, mats.get(m) as Material)
		faces.clear()
		return self


## pieces (convex) less a rectangle r standing in the frame T: what lies to its four sides
static func less(P: Array, T: Transform2D, r: Rect2) -> Array:
	const F := 500.0
	var sides := [Rect2(-F, -F, F + r.position.x, F * 2.0), Rect2(r.end.x, -F, F - r.end.x, F * 2.0),
		Rect2(r.position.x, -F, r.size.x, F + r.position.y), Rect2(r.position.x, r.end.y, r.size.x, F - r.end.y)]
	var out := []
	for p: PackedVector2Array in P:
		var whole := T * PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)])
		if Geometry2D.intersect_polygons(p, whole).is_empty():
			out.append(p)
			continue
		for s: Rect2 in sides:
			var q := T * PackedVector2Array([s.position, Vector2(s.end.x, s.position.y), s.end, Vector2(s.position.x, s.end.y)])
			for g: PackedVector2Array in Geometry2D.intersect_polygons(p, q):
				if g.size() >= 3:
					out.append(g)
	return out


static func turned(deg: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, -deg_to_rad(deg)), Vector3.ZERO)      # its x lies deg from the x axis toward z


static func flat2(T: Transform3D) -> Transform2D:
	return Transform2D(Vector2(T.basis.x.x, T.basis.x.z), Vector2(T.basis.z.x, T.basis.z.z), Vector2(T.origin.x, T.origin.z))


## a wall h high along T's z, its inner face at x0 and t thick (x), len long, with an opening o [half width, sill, head] (none: []): `pane` glazes it
static func _wall(P: Part, mat: String, T: Transform3D, x0: float, t: float, len: float, h: float, o: Array, pane := false, trim := "timber_beam") -> void:
	var cx := x0 + t * 0.5
	if o.is_empty():
		P.box(mat, T, Vector3(cx, h * 0.5, 0.0), Vector3(t, h, len))
		return
	var hw := float(o[0])
	var s := float(o[1])
	var top := float(o[2])
	for sg: float in [-1.0, 1.0]:
		P.box(mat, T, Vector3(cx, h * 0.5, sg * (len * 0.5 + hw) * 0.5), Vector3(t, h, len * 0.5 - hw), not pane)
		P.box(trim, T, Vector3(cx, (s + top) * 0.5, sg * (hw - 0.03)), Vector3(t + 0.06, top - s, 0.06), false)
	P.box(mat, T, Vector3(cx, (top + h) * 0.5, 0.0), Vector3(t, h - top, hw * 2.0), not pane)
	P.box(trim, T, Vector3(cx, top - 0.03, 0.0), Vector3(t + 0.06, 0.06, hw * 2.0), false)
	if s > 0.0:
		P.box(mat, T, Vector3(cx, s * 0.5, 0.0), Vector3(t, s, hw * 2.0), not pane)
		P.box(trim, T, Vector3(cx, s, 0.0), Vector3(t + 0.12, 0.05, hw * 2.0), false)
	if pane:
		P.box("glass", T, Vector3(cx, (s + top) * 0.5, 0.0), Vector3(0.02, top - s, hw * 2.0 - 0.1), false)
		P.box(trim, T, Vector3(cx, (s + top) * 0.5, 0.0), Vector3(0.05, top - s, 0.05), false)
		P.box("", T, Vector3(cx, h * 0.5, 0.0), Vector3(t, h, len))


## a flight from a up to b (its middle line at floor level at each end), its rails
static func _flight(P: Part, a: Vector3, b: Vector3) -> void:
	var rise := b.y - a.y
	var n := int(ceilf(rise / 0.18))
	var way := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var len := way.length()
	way /= len
	var T := Transform3D(Basis(Vector3.UP, atan2(way.x, way.z)), a)
	for i in n:
		P.box("ashlar_plinth", T, Vector3(0.0, rise * float(i + 1) / float(n) - 0.15, len * (float(i) + 0.5) / float(n)), Vector3(STAIR_W, 0.3, len / float(n) + 0.03), false)
	P.lean("", a - way * 0.12, b, STAIR_W, -0.25, 0.0)
	var side := Vector3(way.z, 0.0, -way.x) * (STAIR_W * 0.5 + 0.05)
	for sg: float in [-1.0, 1.0]:
		P.lean("carved_wood", a.lerp(b, 0.05) + side * sg, b + side * sg, 0.07, -0.32, 0.14, false)      # (from the foot itself it came out of the ceiling under it)
		P.lean("carved_wood", a + side * sg, b + side * sg, 0.08, 0.86, 0.95, false)
		P.lean("", a + side * sg, b + side * sg, 0.07, 0.0, 0.95)
		for i in range(0, n + 1, 2):
			var q := a.lerp(b, float(i) / float(n)) + side * sg
			P.box("carved_wood", Transform3D(T.basis, q), Vector3(0.0, 0.5, 0.0), Vector3(0.05, 0.75, 0.05), false)


## a low wall round a hole: from a to b on a floor, down over the slab's edge
static func _parapet(P: Part, a: Vector3, b: Vector3, down := SLAB) -> void:
	var d := b - a
	var T := Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), (a + b) * 0.5)
	P.box("ganch_plaster", T, Vector3(0.0, (0.94 - down) * 0.5, 0.0), Vector3(0.1, 0.94 + down, d.length()))
	P.box("carved_wood", T, Vector3(0.0, 0.97, 0.0), Vector3(0.16, 0.07, d.length() + 0.04), false)


# ---------------------------------------------------------------- the drums

func _drum_h() -> float:
	return 30.0 / 6.0 * k


## the hole over a drum's flight: from where a head would meet the floor to its top
static func _hole(run: float, h: float) -> Rect2:
	var from := -run * 0.5 + (h - SLAB - HEAD) / h * run
	return Rect2(-STAIR_W * 0.5 - 0.1, from, STAIR_W + 0.2, run * 0.5 - from)


## the lift's place in a drum's storey
func _lift_in(d: Dictionary) -> Transform3D:
	var o := (LIFT - (d["c"] as Vector2)) * k
	return turned(float(d["turn"])).affine_inverse() * Transform3D(Basis.IDENTITY, Vector3(o.x, 0.0, o.y))


## the neck's hole in a drum's storey: its frame and rectangle
func _neck_in(d: Dictionary) -> Array:
	var c: Vector2 = d["c"]
	var x0 := (float(NECK["hole"]) - c.x) * k
	var x1 := (float(NECK["x1"]) - c.x) * k
	var z := (float(NECK["z"]) - c.y) * k
	var hw := STAIR_W * 0.5 + 0.1
	return [turned(float(d["turn"])).affine_inverse(), Rect2(minf(x0, x1), z - hw, absf(x1 - x0), hw * 2.0)]


static func _sectors(n: int, r0: float, r1: float) -> Array:
	var out := []
	for i in n:
		var a := Vector2.from_angle(TAU * float(i) / float(n))
		var b := Vector2.from_angle(TAU * float(i + 1) / float(n))
		out.append(PackedVector2Array([a * r0, a * r1, b * r1, b * r0]) if r0 > 0.0 else PackedVector2Array([Vector2.ZERO, a * r1, b * r1]))
	return out


func _drum_walls(h: float) -> Part:
	var P := Part.new()
	var ch := h - SLAB
	for i in SECT:
		var T := turned((float(i) + 0.5) * 360.0 / SECT)
		var t := tan(PI / SECT)
		# the gallery's wall with the room's door, the partition to the next, the outer wall with the window
		_wall(P, "white_stucco", T, R_RING, 0.18, (R_RING + 0.18) * 2.0 * t, ch, [DOOR.x * 0.5, 0.0, DOOR.y])
		_wall(P, "white_stucco", T, R_LINING - 0.15, 0.15, R_LINING * 2.0 * t, ch, [1.2, 0.9, 2.4], true)
		var S := turned(float(i) * 360.0 / SECT)
		var r0 := R_RING + 0.1
		P.box("white_stucco", S, Vector3((r0 + R_LINING) * 0.5, ch * 0.5, 0.0), Vector3(R_LINING - r0, ch, WALL))
		if i % 2 == 0:
			P.box("carved_wood", S, Vector3(R_RING - 0.17, ch * 0.5, 0.0), Vector3(0.3, ch, 0.3))
			var C := turned((float(i) + 1.0) * 360.0 / SECT)
			P.box("carved_wood", C, Vector3(R_WELL + 0.6, ch * 0.5, 0.0), Vector3(0.34, ch, 0.34))
	for a: float in ALCOVES:
		var T := turned(a)
		P.box("teal_tile", T, Vector3(ALCOVE_R, 1.05, 0.0), Vector3(0.14, 2.1, 5.0))
		P.box("carved_wood", T, Vector3(ALCOVE_R, 2.14, 0.0), Vector3(0.22, 0.08, 5.1), false)
	return P


## a drum's lowest floor: whole but for the lift's hole or the neck's
func _drum_base(id: String) -> Part:
	var d: Dictionary = DRUMS[id]
	var P := Part.new()
	var F := _sectors(SECT, 0.0, R_SHELL)
	if id in LIFT_DRUMS:
		var L := _lift_in(d)
		F = less(F, flat2(L), Rect2(-LIFT_HALF, -LIFT_HALF, LIFT_HALF * 2.0, LIFT_HALF * 2.0))
		var e := LIFT_HALF + 0.06
		for s: Array in [[Vector3(-e, 0, -e), Vector3(-e, 0, e)], [Vector3(e, 0, -e), Vector3(e, 0, e)], [Vector3(-e, 0, -e), Vector3(e, 0, -e)]]:
			_parapet(P, L * (s[0] as Vector3), L * (s[1] as Vector3), 0.0)
	else:
		var N := _neck_in(d)
		F = less(F, flat2(N[0]), N[1])
		var r := (N[1] as Rect2).grow(0.05)
		for s: Array in [[Vector3(r.position.x, 0, r.position.y), Vector3(r.end.x, 0, r.position.y)], [Vector3(r.position.x, 0, r.end.y), Vector3(r.end.x, 0, r.end.y)],
				[Vector3(r.end.x, 0, r.position.y), Vector3(r.end.x, 0, r.end.y)]]:       # (it opens at the page's -x end, the stair's head)
			_parapet(P, (N[0] as Transform3D) * (s[0] as Vector3), (N[0] as Transform3D) * (s[1] as Vector3), 0.0)
	for f: PackedVector2Array in F:
		P.slab("timber_floor", "", f, -0.07, 0.0)
	return P


## the floors over it: open round the well and over the flight
func _drum_floor(h: float) -> Part:
	var P := Part.new()
	var H := _hole(STAIR_RUN, h)
	var S := Transform3D(Basis.IDENTITY, Vector3(STAIR_R, 0.0, 0.0))
	for f: PackedVector2Array in less(_sectors(SECT, R_WELL, R_SHELL), flat2(S), H):
		P.slab("timber_floor", "ganch_plaster", f, -SLAB, 0.0)
	for i in SECT:
		var a := Vector2.from_angle(TAU * float(i) / SECT) * (R_WELL + 0.05)
		var b := Vector2.from_angle(TAU * float(i + 1) / SECT) * (R_WELL + 0.05)
		_parapet(P, Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, b.y))
	_hole_rails(P, S, H)
	return P


static func _hole_rails(P: Part, S: Transform3D, H: Rect2) -> void:
	for x: float in [H.position.x - 0.09, H.end.x + 0.09]:
		_parapet(P, S * Vector3(x, 0.0, H.position.y), S * Vector3(x, 0.0, H.end.y))
	for z: float in [H.position.y - 0.01, H.end.y + 0.01]:          # the slab's own edges
		P.box("carved_wood", S, Vector3(0.0, -SLAB * 0.5 - 0.01, z), Vector3(H.size.x, SLAB, 0.02), false)


## the last storey's: a rail where no flight goes on up, and its ceiling
func _drum_top(id: String, h: float) -> Part:
	var P := Part.new()
	var H := _hole(STAIR_RUN, h)
	_parapet(P, Vector3(STAIR_R + H.position.x - 0.1, 0.0, H.position.y - 0.06), Vector3(STAIR_R + H.end.x + 0.1, 0.0, H.position.y - 0.06))
	var F := _sectors(SECT, 0.0, R_SHELL)
	if id == "5.1":
		var N := _neck_in(DRUMS[id])
		F = less(F, flat2(N[0]), N[1])
	for f: PackedVector2Array in F:
		P.slab("", "ganch_plaster", f, h - SLAB, h - SLAB + 0.02, false)
	return P


## the neck: its flight, and its shaft's four sides from 5.1's ceiling to 5.0's floor (this node's frame)
func _neck() -> Part:
	var P := Part.new()
	var z := float(NECK["z"])
	var y0 := _y("5.1") + _drum_h() * 4.0
	var a := at(float(NECK["x0"]), 0.0, z)
	var b := at(float(NECK["x1"]), 0.0, z)
	a.y = y0
	b.y = _y("5.0")
	_flight(P, a, b)
	var r0 := at(float(NECK["x1"]), 0.0, z)
	var r1 := at(float(NECK["hole"]), 0.0, z)
	var lo := y0 + _drum_h() - SLAB
	var hi := b.y - 0.02
	var hw := STAIR_W * 0.5 + 0.1
	var I := Transform3D.IDENTITY
	for sg: float in [-1.0, 1.0]:
		P.box("white_stucco", I, Vector3((r0.x + r1.x) * 0.5, (lo + hi) * 0.5, r0.z + sg * (hw + 0.05)), Vector3(r1.x - r0.x + 0.2, hi - lo, 0.1))
	P.box("white_stucco", I, Vector3(r1.x + 0.05, (lo + hi) * 0.5, r0.z), Vector3(0.1, hi - lo, hw * 2.0))
	P.box("white_stucco", I, Vector3(r0.x - 0.06, (lo + hi) * 0.5 - 0.05, r0.z), Vector3(0.1, hi - lo - 0.1, hw * 2.0))
	return P


# ---------------------------------------------------------------- the pavilion rings

func _ring_part(id: String) -> Part:
	var P := Part.new()
	var R: Dictionary = RINGS[id]
	var t := tan(PI / RING_SECT)
	var ri := RING_IN * k
	var ro := _ring_out(id)
	var step := 360.0 / RING_SECT
	var linked: Array = RING_LINK.get(id, [])
	for i in RING_SECT:
		var T := turned(float(R["door"]) + float(i) * step)
		var a := Vector2.from_angle(deg_to_rad(float(R["door"]) + (float(i) - 0.5) * step))
		var b := Vector2.from_angle(deg_to_rad(float(R["door"]) + (float(i) + 0.5) * step))
		var c := cos(PI / RING_SECT)
		var q := PackedVector2Array([a * ri / c, a * ro / c, b * ro / c, b * ri / c])
		P.slab("flagstone" if i == 0 else "timber_floor", "", q, -0.07, 0.0)
		P.slab("terrace_stone", "ganch_plaster", q, RING_H, RING_H + 0.08, false)
		var top := RING_H + 0.08 if i in (RING_LOW.get(id, []) as Array) else RING_TOP
		if i > 0:
			_wall(P, "white_stucco", T, ri, 0.18, (ri + 0.18) * 2.0 * t, top, [] if i in linked else [DOOR.x * 0.5, 0.0, DOOR.y])
			for sg: float in [-1.0, 1.0]:       # a window each side of the door, on the garden
				P.box("glass", T, Vector3(ri - 0.01, 1.6, sg * 1.75), Vector3(0.03, 1.2, 1.1), false)
				P.box("glass", T, Vector3(ri + 0.19, 1.6, sg * 1.75), Vector3(0.03, 1.2, 1.1), false)
				for e: float in [-1.0, 1.0]:
					P.box("timber_beam", T, Vector3(ri + 0.09, 1.6 + e * 0.62, sg * 1.75), Vector3(0.28, 0.07, 1.24), false)
					P.box("timber_beam", T, Vector3(ri + 0.09, 1.6, sg * 1.75 + e * 0.58), Vector3(0.28, 1.2, 0.07), false)
			var rim := ro - float((RING_SHORT.get(id, {}) as Dictionary).get(i, 0.0))
			_wall(P, "white_stucco", T, rim - 0.15, 0.15, rim * 2.0 * t, RING_H, [])
		else:
			P.box("white_stucco", T, Vector3(ri + 0.09, (2.7 + RING_TOP) * 0.5, 0.0), Vector3(0.18, RING_TOP - 2.7, (ri + 0.18) * 2.0 * t))
		var S := turned(float(R["door"]) + (float(i) + 0.5) * step)
		if not i in linked and not (i + 1) in linked:
			P.box("white_stucco", S, Vector3((ri + 0.1 + ro) * 0.5, RING_H * 0.5, 0.0), Vector3(ro - ri - 0.1, RING_H, WALL))
			continue
		var d := ri + 0.18 + LINK_AT
		_wall(P, "white_stucco", S * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(d, 0.0, 0.0)), -WALL * 0.5, WALL, 2.0 * (d - ri - 0.1), RING_H, [DOOR.x * 0.5, 0.0, DOOR.y])
		var e := 2.0 * d - ri - 0.1
		P.box("white_stucco", S, Vector3((e + ro) * 0.5, RING_H * 0.5, 0.0), Vector3(ro - e, RING_H, WALL))
	return P


## the ring's outer lining: its outer face on each room's axis, its corners inside the shell's round wall
func _ring_out(id: String) -> float:
	return _rim(id, k)


static func _rim(id: String, kk: float) -> float:
	var r := float(RINGS[id]["r"]) * kk - 0.05
	return r * cos(PI / RING_SECT) - 0.01


# ---------------------------------------------------------------- the foot blocks

## a storey of a strip: local x along its corridor, z across; its middle at the origin
func _strip_part(id: String, i: int, storey: int) -> Part:
	var P := Part.new()
	var B: Dictionary = BLOCKS[id]
	var w := strip_w(id, k)
	var lx := _block_len(id)
	var cw := lx * 0.5 - float(B["bays"]) * BAY       # half the concourse
	var h := BLOCK_H
	var ch := h - SLAB
	var first := i == 0
	var last := i == int(B["strips"]) - 1
	var stairs: bool = i in (B["stairs"] as Array)
	var top: bool = storey == int(B["storeys"]) - 1
	var whole := [PackedVector2Array([Vector2(-lx * 0.5, -w * 0.5), Vector2(lx * 0.5, -w * 0.5), Vector2(lx * 0.5, w * 0.5), Vector2(-lx * 0.5, w * 0.5)])]
	var H := _hole(BLOCK_RUN, h)
	if storey > 0 and stairs:
		whole = less(whole, Transform2D.IDENTITY, H)
		_hole_rails(P, Transform3D.IDENTITY, H)
		if top:
			_parapet(P, Vector3(H.position.x - 0.1, 0.0, H.position.y - 0.06), Vector3(H.end.x + 0.1, 0.0, H.position.y - 0.06))
	for f: PackedVector2Array in whole:
		P.slab("flagstone" if storey == 0 else "timber_floor", "ganch_plaster", f, -SLAB, 0.0)
	if stairs and not top:
		_flight(P, Vector3(0.0, 0.0, -BLOCK_RUN * 0.5), Vector3(0.0, h, BLOCK_RUN * 0.5))
	if top:
		P.slab("", "ganch_plaster", PackedVector2Array([Vector2(-lx * 0.5, -w * 0.5), Vector2(lx * 0.5, -w * 0.5), Vector2(lx * 0.5, w * 0.5), Vector2(-lx * 0.5, w * 0.5)]), ch, ch + 0.02, false)
	var deep := w * 0.5 - CORR - WALL
	for sz: float in [-1.0, 1.0]:
		var outer := first if sz < 0.0 else last
		for sx: float in [-1.0, 1.0]:
			for b in int(B["bays"]):
				var x := sx * (cw + (float(b) + 0.5) * BAY)
				# (a wall runs along its frame's z, its thickness along x: turned to run along the corridor)
				var T := Transform3D(turned(90.0 * sz).basis, Vector3(x, 0.0, 0.0))
				_wall(P, "white_stucco", T, CORR, WALL, BAY, ch, [DOOR.x * 0.5, 0.0, DOOR.y])
				if outer:
					_wall(P, "white_stucco", T, w * 0.5 - 0.15, 0.15, BAY, ch, [1.2, 1.0, 2.7], true)
				else:
					_wall(P, "white_stucco", T, w * 0.5 - WALL * 0.5, WALL * 0.5, BAY, ch, [])
				P.box("white_stucco", Transform3D.IDENTITY, Vector3(sx * (cw + float(b) * BAY), ch * 0.5, sz * (CORR + WALL + deep * 0.5)), Vector3(WALL, ch, deep))
			P.box("white_stucco", Transform3D.IDENTITY, Vector3(sx * (lx * 0.5 - 0.075), ch * 0.5, sz * (CORR + w * 0.5) * 0.5), Vector3(0.15, ch, w * 0.5 - CORR))
		if outer:
			var T := turned(90.0 * sz)
			var door: bool = storey == 0 and ENTRIES.any(func(e: Array) -> bool: return e[0] == id and int(e[1]) == i and e[2] == "z1") and sz > 0.0
			if door:       # (off the middle: the door's own piece of the wall, and the rest of it)
				var x := float(ENTRIES.filter(func(e: Array) -> bool: return e[0] == id)[0][4]) * k
				_wall(P, "white_stucco", Transform3D(T.basis, Vector3(x, 0.0, 0.0)), w * 0.5 - 0.15, 0.15, (cw - x) * 2.0, ch, [0.95, 0.0, 2.6])
				_wall(P, "white_stucco", Transform3D(T.basis, Vector3(x - cw, 0.0, 0.0)), w * 0.5 - 0.15, 0.15, x * 2.0, ch, [])
			else:
				_wall(P, "white_stucco", T, w * 0.5 - 0.15, 0.15, cw * 2.0, ch, [1.6, 1.0, 2.9], true)
	for sx: float in [-1.0, 1.0]:
		var side := "x1" if sx > 0.0 else "x0"
		var door: bool = storey == 0 and ENTRIES.any(func(e: Array) -> bool: return e[0] == id and int(e[1]) == i and e[2] == side)
		_wall(P, "white_stucco", Transform3D(turned(0.0 if sx > 0.0 else 180.0).basis, Vector3.ZERO), lx * 0.5 - 0.15, 0.15, CORR * 2.0, ch, [0.95, 0.0, 2.6] if door else [0.8, 1.0, 2.7], not door)
		for z: float in [-CORR - 0.3, CORR + 0.3]:
			P.box("carved_wood", Transform3D.IDENTITY, Vector3(sx * (cw - 0.15), ch * 0.5, z), Vector3(0.3, ch, 0.3))
	return P


func _block_len(id: String) -> float:
	var B: Array = BLOCKS[id]["box"]
	return (float(B[1]) - float(B[0])) * k - 0.3


## the covered ways from the lobby's glass to the blocks' doors (this node's frame)
func _entries() -> Part:
	var P := Part.new()
	for e: Array in ENTRIES:
		var B: Array = BLOCKS[e[0]]["box"]
		var a: Vector3
		var b: Vector3
		if e[2] == "z1":
			a = at(float(e[4]), BLOCK_Y, float(B[3]))
			b = at(float(e[4]), BLOCK_Y, float(e[3]))
		else:
			var z := strip_z(e[0], int(e[1]), k)
			a = at(float(B[1] if e[2] == "x1" else B[0]), BLOCK_Y, z)
			b = at(float(e[3]), BLOCK_Y, z)
		a.y += UP_FLOOR
		b.y += UP_FLOOR
		var d := b - a
		var T := Transform3D(Basis(Vector3.UP, atan2(d.x, d.z)), (a + b) * 0.5)
		var l := d.length()
		P.box("flagstone", T, Vector3(0.0, -0.1, 0.225), Vector3(2.2, 0.2, l + 0.75))      # (0.15 m on to the block's floor, 0.6 m in over the lobby's)
		for sg: float in [-1.0, 1.0]:
			P.box("white_stucco", T, Vector3(sg * 1.05, 1.35, 0.0), Vector3(0.16, 2.7, l))
		P.box("timber_beam", T, Vector3(0.0, 2.7, 0.0), Vector3(2.3, 0.14, l))
	return P


# ---------------------------------------------------------------- the whole

## a point of the page in this frame
func at(x: float, y: float, z: float) -> Vector3:
	return X * (Vector3(x, y, z) + PAGE)


func _y(id: String) -> float:
	return at(0.0, float(DRUMS[id]["y"]), 0.0).y + UP_FLOOR


func _part(key: String, make: Callable) -> Part:
	if not _parts.has(key):
		_parts[key] = (make.call() as Part).close(_mats())
	return _parts[key]


static func _mats() -> Dictionary:
	var m := XaPbrMaterials.get_palette()
	if _glass == null:
		_glass = StandardMaterial3D.new()
		_glass.albedo_color = Color(0.10, 0.12, 0.14)
		_glass.roughness = 0.25
		_glass.emission_enabled = true
		_glass.emission = Color(0.80, 0.90, 1.0)
		_glass.emission_energy_multiplier = 0.9
	var o := m.duplicate()
	o["glass"] = _glass
	return o


func build(p_X: Transform3D, p_k: float, furnisher: Node3D = null, p_skip_parts: Array = []) -> void:
	X = p_X
	k = p_k
	skip_parts = p_skip_parts.duplicate()
	var h := _drum_h()
	for id: String in DRUMS:
		var d: Dictionary = DRUMS[id]
		var c: Vector2 = d["c"]
		for i in int(d["n"]):
			var o := at(c.x, 0.0, c.y)
			o.y = _y(id) + h * float(i)
			var top: bool = i == int(d["n"]) - 1
			var parts := [_part("walls", _drum_walls.bind(h)), _part("base" + id, _drum_base.bind(id)) if i == 0 else _part("floor", _drum_floor.bind(h))]
			parts.append(_part("top" + ("5.1" if id == "5.1" else ""), _drum_top.bind(id, h)) if top else _part("flight", _drum_flight.bind(h)))
			var F := _flat("%s.%d" % [id, i], Transform3D(turned(float(d["turn"])).basis, o), Vector3(R_SHELL, 0.0, R_SHELL), h, parts)
			_drum_rooms(F, id, i)
	_flat("neck", Transform3D.IDENTITY, Vector3.ZERO, 6.0, [_part("neck", _neck)], AABB(at(-17.0, 134.0, 105.87) - Vector3(5.0, 0.0, 2.0), Vector3(10.0, 6.0, 4.0)))
	for id: String in RINGS:
		if id in skip_parts:
			continue
		var R: Dictionary = RINGS[id]
		var c: Vector2 = R["c"]
		var r := float(R["r"]) * k
		var F := _flat(id, Transform3D(Basis.IDENTITY, at(c.x, float(R["y"]), c.y) + Vector3(0.0, UP_FLOOR, 0.0)), Vector3(r, 0.0, r), RING_TOP, [_part("ring" + id, _ring_part.bind(id))])
		_ring_rooms(F, id)
	for id: String in BLOCKS:
		var B: Dictionary = BLOCKS[id]
		var cx := (float(B["box"][0]) + float(B["box"][1])) * 0.5
		for s in int(B["storeys"]):
			for i in int(B["strips"]):
				var o := at(cx, BLOCK_Y, strip_z(id, i, k)) + Vector3(0.0, UP_FLOOR + BLOCK_H * float(s), 0.0)
				var F := _flat("%s.%d.%d" % [id, s, i], Transform3D(Basis.IDENTITY, o), Vector3(_block_len(id) * 0.5, 0.0, strip_w(id, k) * 0.5), BLOCK_H,
					[_part("strip.%s.%d.%d" % [id, i, 0 if s == 0 else (2 if s == int(B["storeys"]) - 1 else 1)], _strip_part.bind(id, i, s))])
				_strip_rooms(F, id, s, i)
	_flat("entries", Transform3D.IDENTITY, Vector3.ZERO, 3.0, [_part("entries", _entries)], AABB(at(-66.0, 0.0, 60.0), at(66.0, 4.0, 155.0) - at(-66.0, 0.0, 60.0)))
	stats["storeys"] = flats.size() - 2
	for L: Dictionary in lots:
		stats["rooms"] = int(stats["rooms"]) + (0 if L.has("hall") else 1)
	if furnisher != null:
		furnisher.call("add_lots", lots)


func _drum_flight(h: float) -> Part:
	var P := Part.new()
	_flight(P, Vector3(STAIR_R, 0.0, -STAIR_RUN * 0.5), Vector3(STAIR_R, h, STAIR_RUN * 0.5))
	return P


func _flat(id: String, xf: Transform3D, half: Vector3, h: float, parts: Array, box := AABB()) -> Dictionary:
	var n := Node3D.new()
	n.name = "Storey_" + id.replace(".", "_")
	n.transform = xf
	add_child(n)
	for p: Part in parts:
		var mi := MeshInstance3D.new()
		mi.mesh = p.mesh
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if id.begins_with("T") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = 150.0 if id.begins_with("T") else 62.0 + maxf(half.x, half.z)
		n.add_child(mi)
	var F := {"id": id, "xf": xf, "box": box if box.size != Vector3.ZERO else AABB(Vector3(-half.x, 0.0, -half.z), Vector3(half.x * 2.0, h, half.z * 2.0)),
		"h": h, "parts": parts, "node": n, "body": null}
	flats.append(F)
	return F


## a room as a lot of its own: its middle on the storey's floor, its door in its front (+z), its box (half width, half depth)
func _room(F: Dictionary, nm: String, kind: String, wealth: String, T: Transform3D, half: Vector2, ch: float, window: bool, hall: String) -> void:
	var W := (F["xf"] as Transform3D) * T
	var id := "arc.%s.%s" % [F["id"], nm]
	var L := {"id": id, "key": "sb_" + wealth, "kind": kind, "x": W.origin.x, "y": W.origin.y, "z": W.origin.z, "ry": W.basis.get_euler().y,
		"bounds": [-half.x, 0.0, -half.y, half.x, ch, half.y], "window": window, "storey": F["id"],
		"item": {"walk": {}, "rooms": [{"id": "r", "kind": kind, "open": true, "y": 0.0, "h": ch, "box": [-half.x, -half.y, half.x, half.y],
			"doors": [{"at": [0.0, half.y], "n": [0.0, -1.0], "w": DOOR.x, "h": DOOR.y, "to": "hall" if hall != "" else "street"}]}]}}
	var door := W * Vector3(0.0, 1.0, half.y)
	L["rec"] = {"id": id + ".r", "poly": [[-half.x, -half.y], [half.x, -half.y], [half.x, half.y], [-half.x, half.y]], "y0": -0.2, "y1": ch + 0.1,
		"inv_xf": W.affine_inverse(), "doors": [] if hall != "" else [[door.x, door.y, door.z]], "portals": [hall] if hall != "" else [], "center": W * Vector3(0.0, 1.0, 0.0)}
	lots.append(L)
	if hall != "":
		if not F.has("rooms"):
			F["rooms"] = []
		(F["rooms"] as Array).append(id + ".r")


## a storey's gallery or corridors as a lot: open corners furnished (`subs`: [transform, half, kind]), its lamps
func _hall(F: Dictionary, poly: Array, ch: float, subs: Array, lamps: Array, wealth: String, next: Array, doors: Array = []) -> void:
	var xf: Transform3D = F["xf"]
	var id := "arc.%s.hall" % F["id"]
	var S := []
	for i in subs.size():
		var W := xf * (subs[i][0] as Transform3D)
		var hf: Vector2 = subs[i][1]
		S.append({"id": id, "key": "sb_" + wealth, "x": W.origin.x, "y": W.origin.y, "z": W.origin.z, "ry": W.basis.get_euler().y,
			"item": {"walk": {}, "rooms": [{"id": "a%d" % i, "kind": subs[i][2], "open": true, "y": 0.0, "h": ch, "box": [-hf.x, -hf.y, hf.x, hf.y], "doors": []}]}})
	var b: AABB = F["box"]
	var L := {"id": id, "key": "sb_" + wealth, "kind": "hall", "x": xf.origin.x, "y": xf.origin.y, "z": xf.origin.z, "ry": xf.basis.get_euler().y,
		"bounds": [b.position.x, 0.0, b.position.z, b.end.x, ch, b.end.z], "storey": F["id"], "hall": S, "lamps": lamps.map(func(p: Vector3) -> Vector3: return xf * p),
		"rec": {"id": id, "poly": poly, "y0": -0.2, "y1": ch + 0.2, "inv_xf": xf.affine_inverse(), "doors": doors, "portals": (F.get("rooms", []) as Array) + next, "center": xf * Vector3(0.0, 1.0, 0.0)}}
	lots.append(L)


func _drum_rooms(F: Dictionary, id: String, storey: int) -> void:
	var ch := float(F["h"]) - SLAB
	var r0 := R_RING + 0.18
	var r1 := R_LINING - 0.15
	var hall := "arc.%s.hall" % F["id"]
	for i in SECT:
		var T := turned((float(i) + 0.5) * 360.0 / SECT) * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3((r0 + r1) * 0.5, 0.0, 0.0))
		_room(F, str(i), HOMES[i % HOMES.size()], "mid", T, Vector2(r0 * tan(PI / SECT) - 0.09, (r1 - r0) * 0.5), ch, true, hall)
	var subs := []
	for a in ALCOVES.size():
		var kinds: Array = ALCOVE_KINDS[storey % 2]
		subs.append([turned(ALCOVES[a]) * Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(ALCOVE_R + 0.1 + 2.6, 0.0, 0.0)), Vector2(2.4, 2.55), kinds[a]])
	var lamps := []
	for a in 8:
		var q := Vector2.from_angle(TAU * (float(a) + 0.5) / 8.0) * 13.0
		lamps.append(Vector3(q.x, ch - 0.8, q.y))
	var poly := []
	for i in SECT:
		var q := Vector2.from_angle(TAU * float(i) / SECT) * (R_RING + 0.1)
		poly.append([q.x, q.y])
	var next := []
	for s: int in [storey - 1, storey + 1]:
		if s >= 0 and s < int(DRUMS[id]["n"]):
			next.append("arc.%s.%d.hall" % [id, s])
	if id == "5.1" and storey == 4:
		next.append("arc.5.0.0.hall")
	if id == "5.0" and storey == 0:
		next.append("arc.5.1.4.hall")
	_hall(F, poly, ch, subs, lamps, "mid", next)


func _ring_rooms(F: Dictionary, id: String) -> void:
	var r0 := RING_IN * k + 0.18
	for i in range(1, RING_SECT):
		var r1 := _ring_out(id) - 0.15 - float((RING_SHORT.get(id, {}) as Dictionary).get(i, 0.0))
		var T := turned(float(RINGS[id]["door"]) + float(i) * 360.0 / RING_SECT) * Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3((r0 + r1) * 0.5, 0.0, 0.0))
		_room(F, str(i), HOMES[i % HOMES.size()], "mid", T, Vector2(r0 * tan(PI / RING_SECT) - 0.09, (r1 - r0) * 0.5), RING_H, true, "")
		var linked: Array = RING_LINK.get(id, [])
		if i in linked or (i + 1) in linked:
			_side_doors(lots[lots.size() - 1], i in linked, i in linked, (i + 1) in linked or i in linked, "arc.%s.%%d.r" % id, i)


## a ring's room joined to its neighbours: before it (its -x), after it; `own`: it has no door on the garden
func _side_doors(L: Dictionary, own: bool, before: bool, after: bool, name: String, i: int) -> void:
	var R: Dictionary = L["item"]["rooms"][0]
	var b: Array = L["bounds"]
	var z := float(b[5]) - LINK_AT
	if own:
		(R["doors"] as Array).clear()
		(L["rec"]["doors"] as Array).clear()
	for sg: float in [-1.0, 1.0]:
		if not (before if sg < 0.0 else after):
			continue
		(R["doors"] as Array).append({"at": [sg * float(b[3]), z], "n": [-sg, 0.0], "w": DOOR.x, "h": DOOR.y, "to": "side"})
		var j := i + int(sg)
		if j < RING_SECT:
			(L["rec"]["portals"] as Array).append(name % j)
		else:
			var p := (L["rec"]["inv_xf"] as Transform3D).affine_inverse() * Vector3(float(b[3]), 1.0, z)
			(L["rec"]["doors"] as Array).append([p.x, p.y, p.z])


## who has a strip's wing: [kinds, wealth] (the page's parts)
static func _use(id: String, storey: int, i: int, west: bool) -> Array:
	if id == "back":
		return [["store"], "poor"] if storey == 0 else [HOMES, "poor"]
	if id == "w":
		return [["hall", "strongroom", "hall", "committee"], "rich"] if storey == 0 else [["barracks", "barracks", "armoury", "xc_mess"], "mid"]
	if storey > 0:
		return [["workshop", "workshop", "store"], "mid"]
	if not west:
		return [["workshop", "workshop", "store"], "mid"]
	return [HOMES, "mid"] if i < 4 else [["store"], "mid"]


func _strip_rooms(F: Dictionary, id: String, storey: int, i: int) -> void:
	var B: Dictionary = BLOCKS[id]
	var w := strip_w(id, k)
	var lx := _block_len(id)
	var cw := lx * 0.5 - float(B["bays"]) * BAY
	var ch := BLOCK_H - SLAB
	var z0 := CORR + WALL
	var hall := "arc.%s.hall" % F["id"]
	for sz: float in [-1.0, 1.0]:
		var outer: bool = i == (0 if sz < 0.0 else int(B["strips"]) - 1)
		var z1 := w * 0.5 - (0.15 if outer else WALL * 0.5)
		for sx: float in [-1.0, 1.0]:
			var U := _use(id, storey, i, sx < 0.0)
			for b in int(B["bays"]):
				var x := sx * (cw + (float(b) + 0.5) * BAY)
				var T := Transform3D(Basis(Vector3.UP, PI if sz > 0.0 else 0.0), Vector3(x + (-sx * 0.04 if b == int(B["bays"]) - 1 else 0.0), 0.0, sz * (z0 + z1) * 0.5))
				var kinds: Array = U[0]
				_room(F, "%d%s%d" % [b, "w" if sx < 0.0 else "e", 0 if sz < 0.0 else 1], kinds[(b + (0 if sz < 0.0 else 2)) % kinds.size()], U[1], T,
					Vector2(BAY * 0.5 - WALL * 0.5 - 0.05, (z1 - z0) * 0.5), ch, outer, hall)
	var subs := []
	if not i in (B["stairs"] as Array):
		for sz: float in [-1.0, 1.0]:
			subs.append([Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-cw + 1.45, 0.0, sz * (CORR + 0.5 + (w * 0.5 - CORR - 0.7) * 0.5))), Vector2((w * 0.5 - CORR - 0.7) * 0.5, 1.4),
				"store" if id == "back" and storey == 0 else ("tavern" if (storey + i) % 2 == 0 else "living")])
	var lamps := [Vector3(2.2, ch - 0.8, -4.0), Vector3(2.2, ch - 0.8, 4.0)]
	for sx: float in [-1.0, 1.0]:
		for x: float in [cw + 5.0, cw + 14.0, cw + 23.0]:
			lamps.append(Vector3(sx * x, ch - 0.6, 0.0))
	var hx := lx * 0.5
	var hz := w * 0.5
	var c := CORR + 0.1
	var cc := cw + 0.05
	var poly := [[-hx, -c], [-cc, -c], [-cc, -hz], [cc, -hz], [cc, -c], [hx, -c], [hx, c], [cc, c], [cc, hz], [-cc, hz], [-cc, c], [-hx, c]]
	var next := []
	for q: Array in [[storey, i - 1], [storey, i + 1], [storey - 1, i], [storey + 1, i]]:
		if q[0] >= 0 and q[0] < int(B["storeys"]) and q[1] >= 0 and q[1] < int(B["strips"]):
			next.append("arc.%s.%d.%d.hall" % [id, q[0], q[1]])
	_hall(F, poly, ch, subs, lamps, _wealth(id, storey), next)


static func _wealth(id: String, storey: int) -> String:
	return "poor" if id == "back" else ("rich" if id == "w" and storey == 0 else "mid")


# ---------------------------------------------------------------- a room's furniture and lamps (sb_furnish.gd plan())

const LANTERN := {"amp": 0.55, "color": "#ffeacb", "reach": 1.15, "least": 5.5}
const GALLERY_LAMP := {"amp": 0.8, "color": "#ffeacb", "radius": 9.0}


## the furniture of one of the lots above, as XaFurnish.plan_lot gives a house's, with its lamps and its lamp pool's room
static func plan(L: Dictionary) -> Dictionary:
	var res := {"records": [], "beds": [], "dropped": []}
	for S: Dictionary in (L["hall"] if L.has("hall") else [L]):
		var one := {"records": [], "beds": [], "dropped": []}
		XaFurnish._rooms_into(one, S, S["item"])
		for r: Dictionary in one["records"]:
			r["y"] = float(S["y"]) + float(r["y_local"])
			if L.has("hall"):
				r["corner"] = str(r["room"]).get_slice("~", 0)
				r["room"] = L["id"]
			res["records"].append(r)
		res["beds"].append_array(one["beds"])
		res["dropped"].append_array(one["dropped"])
	res["rooms"] = [L["rec"]]
	res["lamps"] = []
	var rid := str((L["rec"] as Dictionary)["id"])
	if L.has("hall"):
		for p: Vector3 in L["lamps"]:
			res["records"].append(_lantern("xaset_lantern_cluster", p, rid))
			res["lamps"].append({"at": [p.x, p.y - 0.15, p.z], "amp": GALLERY_LAMP["amp"], "color": GALLERY_LAMP["color"], "radius": GALLERY_LAMP["radius"], "hours": [0.0, 0.0],
				"kind": "bulb", "room": rid, "key": "lantern"})
		return res
	var b: Array = L["bounds"]
	var deep := float(b[5]) - float(b[2])
	var n := 2 if deep > 8.0 else 1
	for i in n:
		var p := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(L["x"], L["y"], L["z"])) * Vector3(0.0, float(b[4]) - 0.55, (float(i) + 0.5) / float(n) * deep - deep * 0.5)
		res["records"].append(_lantern("xaset_post_lantern", p, rid))
		res["lamps"].append({"at": [p.x, p.y - 0.1, p.z], "amp": LANTERN["amp"], "color": LANTERN["color"], "radius": maxf(float(LANTERN["least"]), deep / float(n) * float(LANTERN["reach"])),
			"hours": [17.5, 31.0] if bool(L["window"]) else [0.0, 0.0], "kind": "bulb", "room": rid, "key": "lantern"})
	return res


static func _lantern(key: String, p: Vector3, room: String) -> Dictionary:
	return {"key": key, "x": p.x, "y": p.y, "z": p.z, "ry": 0.0, "q": 0, "room": room, "use": "", "layer": "ceiling"}


# ---------------------------------------------------------------- as the eye goes

static func _off(F: Dictionary, p: Vector3) -> float:
	var q := (F["xf"] as Transform3D).affine_inverse() * p
	var b: AABB = F["box"]
	return Vector3(maxf(maxf(b.position.x - q.x, q.x - b.end.x), 0.0), maxf(maxf(b.position.y - q.y, q.y - b.end.y), 0.0), maxf(maxf(b.position.z - q.z, q.z - b.end.z), 0.0)).length()


## stands the colliders of up to `most` storeys the eye (this frame's) has come near, the nearest first (0: all), and takes down those it has left
func update(eye: Vector3, most := 1) -> int:
	var want := []
	for i in flats.size():
		var F: Dictionary = flats[i]
		var d := _off(F, eye)
		if F["body"] != null:
			if d > DROP:
				(F["body"] as Node).queue_free()
				F["body"] = null
				stats["bodies"] = int(stats["bodies"]) - 1
		elif d < NEAR:
			want.append([d, i])
	want.sort()
	if most > 0:
		want = want.slice(0, most)
	for w: Array in want:
		stand(flats[w[1]])
	return want.size()


func stand(F: Dictionary) -> void:
	if F["body"] != null:
		return
	var t0 := Time.get_ticks_usec()
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "Walls"
	for p: Part in F["parts"]:
		for s: Array in p.shapes:
			body.call("queue_shape", s[0], s[1])
	F["body"] = body
	(F["node"] as Node3D).add_child(body)
	stats["bodies"] = int(stats["bodies"]) + 1
	stats["worst_ms"] = maxf(float(stats["worst_ms"]), float(Time.get_ticks_usec() - t0) / 1000.0)


func _enter_tree() -> void:
	var n: Node = get_parent()
	while n != null and hour_node == null:
		var sk: Variant = n.get("sky")
		if sk is Node:
			hour_node = sk
		n = n.get_parent()


## the windows: the sky's light by day, near dark at night
static func glass_at(hour: float) -> float:
	return lerpf(0.02, 0.9, smoothstep(5.2, 7.5, hour) * (1.0 - smoothstep(17.2, 19.6, hour)))


func _process(dt: float) -> void:
	_glass_wait -= dt
	if _glass_wait <= 0.0:
		_glass_wait = 1.0
		var h := float(hour_node.get("hour")) if hour_node != null and is_instance_valid(hour_node) else 12.0
		if absf(h - _hour) > 0.02:
			_hour = h
			_glass.emission_energy_multiplier = glass_at(fposmod(h, 24.0))
	_wait -= dt
	if _wait > 0.0:
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or update(to_local(cam.global_position)) == 0:
		_wait = TICK
