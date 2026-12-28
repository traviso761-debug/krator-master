extends RefCounted
## THE LONG TRAILS' PLANK BRIDGES (xanadu_open.gd _build_trails), in the timber of the provinces' own (xanadu/xa_bridges.gd): boards laid across two
## beams, a sill on either bank, and the beams on posts in pairs under a cap. The boards are wood.weathered_brown_planks, the frame is wood.timber.
## A trail's bridge turns where the trail turns and lies level or in one arch, so it is laid from the trail's points, not from a span.
##
##   the boards    one every BOARD metres, their widths varying, a GAP between them, cut on the angle where the way turns. Each takes one of the 13
##                 boards of the picture, between two of its painted joints, its grain from hand to hand
##   further off   than NEAR metres a stretch is one slab with the boards painted on: a board seen along the bridge is soon thinner than a pixel,
##                 and forty of them crawl as one walks, where the picture's mipmaps lie still
##   the body      each bridge is a StaticBody3D at its first point, solid as it is drawn: a convex piece for each stretch (the boards and the beams
##                 under them), each cap and each post, never a trimesh. What is drawn hangs under it, in its own frame: 10 km from the scene's
##                 middle a float is a millimetre wide
##   the ramps     are not drawn: from the boards' ends down into the bank. The walker's ground has 4 m cells and lies up to half a metre under the
##                 drawn one at a river's edge, and without them he stood before the boards as before a wall
##
## tests/xa_trail_bridges_test.gd (a made-up bridge, in a second), tests/xanadu_trail_test.gd (the five of them, and the game's walker on them)

const KRand := preload("res://tests/rand/krand.gd")

const BOARD := 0.26                 # metres of the way to a board and the gap after it
const GAP := 0.02
const THICK := 0.07
const EDGE := 0.008                 # how far down a board's sides the light on its top reaches (Timber.piece)
const BEAMS := [0.765, 0.935]       # where a beam lies to either hand, of half the bridge's width (0.24 m of 1.4)
const BEAM_H := 0.28
const POST_AT := 0.85
const POST := 0.25                  # a post's side
const CAP := Vector2(0.22, 0.2)     # the timber on a pair of posts, under the beams: along the way, and its height
const SILL := 0.24
const APART := 6.0                  # metres from one pair of posts to the next, at the least
const NEAR := 45.0
const PAINTED := 13                 # the boards in the picture, its first joint, and how far a board keeps from its two (parts of the picture's height)
const JOINT := 0.0391
const RIM := 0.003
const BOARDS_TILE := 3.3            # metres of a board's length to a picture; and of a beam's
const FRAME_TILE := 2.0
const TURN := 2.5                   # metres to either side of a point that say which way the way goes there (hands)

var boards_mat := _wood("wood.weathered_brown_planks", 1.45, Color(0.17, 0.11, 0.06))
var frame_mat := _wood("wood.timber", 0.8, Color(0.18, 0.13, 0.10))


## half a way's width, to one hand of each of its points: along the bisector where it turns. Where two of its bends lie closer than AROUND metres the
## boards turn over the stretches on either side of them too: between the two alone (0.7 m on Qiblai's trail) they were three wedges, 10 cm at one end
## and 38 at the other
static func hands(way: PackedVector3Array, half: float, around := TURN) -> PackedVector3Array:
	var out := PackedVector3Array()
	for k in way.size():
		var on := [way[k], way[k]]                  # the way, AROUND metres behind the point and before it
		var side := [Vector3.ZERO, Vector3.ZERO]    # and across the stretches that meet there
		for f in 2:
			var to := 2 * f - 1
			var j := k + to
			var left := around
			while left > 0.0 and j >= 0 and j < way.size():
				var go := Vector3(way[j].x - on[f].x, 0.0, way[j].z - on[f].z)
				if side[f] == Vector3.ZERO:
					side[f] = Vector3(-go.z, 0.0, go.x).normalized() * to
				on[f] += go.limit_length(left)
				left -= go.length()
				j += to
		var m := Vector3(on[0].z - on[1].z, 0.0, on[1].x - on[0].x).normalized()
		out.append(m * half / maxf(maxf(m.dot(side[0]), m.dot(side[1])), 0.5))
	return out


## lay one under PARENT. TOP: the middle of the boards at each of the trail's points it runs over, in PARENT's frame; HAND: the trail's hands() there;
## OUT0, OUT1: how the path goes on from its two ends; GROUND: a height by x and z. The body's metas "boards" and "posts" count them
func lay(parent: Node, nm: String, top: PackedVector3Array, hand: PackedVector3Array, out0: Vector3, out1: Vector3, ground: Callable) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = nm
	body.position = top[0]
	parent.add_child(body)
	var sd := KRand.hash_ints(0x504C4E4B, [roundi(top[0].x), roundi(top[0].z)])
	var frame := Timber.new()
	var boards := 0
	var posts := 0
	var run := 0.0
	var since := APART
	var last := top.size() - 2
	for k in last + 1:
		var a := top[k] - top[0]
		var b := top[k + 1] - top[0]
		var ha := hand[k]
		var hb := hand[k + 1]
		var long := a.distance_to(b)
		if long < 1e-3:
			continue
		var under := Vector3.DOWN * THICK
		# across the bridge at a part of the stretch, from one part of half its width to another
		var at := func(t: float, s: float) -> Vector3: return a.lerp(b, t) + ha.lerp(hb, t) * s
		boards += _boards(body, at, long, run, KRand.hash_ints(sd, [k]))
		_solid(body, _down([at.call(0.0, -1.0), at.call(0.0, 1.0), at.call(1.0, 1.0), at.call(1.0, -1.0)], THICK + BEAM_H))
		# the beams, from sill to sill
		var t0 := SILL / long if k == 0 else 0.0
		var t1 := 1.0 - (SILL / long if k == last else 0.0)
		for sg: float in [-1.0, 1.0]:
			frame.piece(_down([at.call(t0, sg * BEAMS[0]) + under, at.call(t1, sg * BEAMS[0]) + under, at.call(t1, sg * BEAMS[1]) + under,
				at.call(t0, sg * BEAMS[1]) + under], BEAM_H), Vector2(0.31 * k + 0.17 * sg, run / FRAME_TILE), Vector2.ONE / FRAME_TILE, true)
		for e: Array in ([[0.0, t0]] if k == 0 else []) + ([[t1, 1.0]] if k == last else []):
			frame.piece(_down([at.call(e[0], -0.98) + under, at.call(e[0], 0.98) + under, at.call(e[1], 0.98) + under, at.call(e[1], -0.98) + under],
				BEAM_H), Vector2(0.4 + e[0], 0.1), Vector2.ONE / FRAME_TILE, true)
		since = since + long if k > 0 else APART
		if k > 0 and since >= APART:
			posts += _posts(body, frame, a, ha, top[0], ground, 0.37 * k)
			since = 0.0
		run += long
	_ramp(body, Vector3.ZERO, hand[0], out0)
	_ramp(body, top[last + 1] - top[0], hand[last + 1], out1)
	_draw(body, "Frame", frame, frame_mat)
	body.set_meta("boards", boards)
	body.set_meta("posts", posts)
	return body


## a stretch's boards, each its own, and the slab that stands for them further off. Returns how many
func _boards(body: Node3D, at: Callable, long: float, run: float, sd: int) -> int:
	var n := maxi(1, roundi(long / BOARD))
	var near := Timber.new()
	var from := 0.0
	for i in n:
		var r: Array = range(7).map(func(salt: int) -> float: return KRand.unit(KRand.hash_ints(sd, [i, salt])))
		var to: float = 1.0 if i == n - 1 else (i + 1 + 0.24 * (r[0] - 0.5)) / n
		var t0 := from + 0.5 * GAP / long
		var t1 := to - 0.5 * GAP / long
		from = to
		# sawn by hand, up to 4 cm short at either end
		var l: float = -1.0 + 0.03 * r[1]
		var q: float = 1.0 - 0.03 * r[2]
		var v := JOINT + floorf(r[3] * PAINTED) / PAINTED + RIM
		var dv := 1.0 / PAINTED - 2.0 * RIM
		var turn: bool = r[4] < 0.5
		var tone := Color.WHITE.lerp(Color(0.62, 0.60, 0.57), r[5])
		near.piece(_down([at.call(t0, l), at.call(t0, q), at.call(t1, q), at.call(t1, l)], THICK), Vector2(r[6], v + dv if turn else v),
			Vector2(1.0 / BOARDS_TILE, (-dv if turn else dv) / ((t1 - t0) * long)), false, tone, EDGE)
	var far := Timber.new()
	far.piece(_down([at.call(0.0, -0.985), at.call(0.0, 0.985), at.call(1.0, 0.985), at.call(1.0, -0.985)], THICK),
		Vector2(0.0, run / (PAINTED * BOARD)), Vector2(1.0 / BOARDS_TILE, 1.0 / (PAINTED * BOARD)), false, Color(0.78, 0.77, 0.757))
	# (a hand's breadth of both at the change: their middles lie 4 cm apart, and a stretch with neither would be a hole)
	_draw(body, "Boards", near, boards_mat).visibility_range_end = NEAR + 0.1
	_draw(body, "Painted", far, boards_mat).visibility_range_begin = NEAR
	return n


## two posts and the cap on them, at a point of the way: down past the ground, half a metre into it. Returns how many posts
func _posts(body: StaticBody3D, frame: Timber, a: Vector3, ha: Vector3, seat: Vector3, ground: Callable, uv: float) -> int:
	var v := Vector3(ha.x, 0.0, ha.z).normalized()
	var u := Vector3(-v.z, 0.0, v.x)
	var y := Vector3.DOWN * (THICK + BEAM_H)
	var cu := u * CAP.x * 0.5
	var cap := _down([a - ha * 0.97 - cu + y, a + ha * 0.97 - cu + y, a + ha * 0.97 + cu + y, a - ha * 0.97 + cu + y], CAP.y)
	frame.piece(cap, Vector2(uv, 0.3), Vector2.ONE / FRAME_TILE, true)
	_solid(body, cap)
	for sg: float in [-1.0, 1.0]:
		var head := a + ha * sg * POST_AT + y + Vector3.DOWN * CAP.y
		var foot := minf(float(ground.call(seat.x + head.x, seat.z + head.z)) - seat.y, head.y) - 0.5
		var h := POST * 0.5
		var down := Vector3(0.0, foot - head.y, 0.0)
		# (a post's grain runs down it: its ring is a side of it, and the opposite side lies under that)
		var side := PackedVector3Array([head - u * h - v * h, head - u * h - v * h + down, head + u * h - v * h + down, head + u * h - v * h])
		for p in side.duplicate():
			side.append(p + v * POST)
		frame.piece(side, Vector2(uv + 0.5 * sg, 0.7), Vector2.ONE / FRAME_TILE, true)
		_solid(body, side)
	return 2


## the way up to a deck's end: solid from its boards down into the bank, 4 m out along the path and half a deck's width to either side of it
func _ramp(body: StaticBody3D, end: Vector3, hand: Vector3, out: Vector3) -> void:
	var low := end + Vector3.DOWN
	var foot := low + Vector3(out.x, 0.0, out.z).normalized() * 4.0
	_solid(body, [end - hand, end + hand, low - hand * 2.0, low + hand * 2.0, foot - hand * 2.0, foot + hand * 2.0], "Ramp")


## one solid piece of a body: what these corners hold between them
func _solid(body: StaticBody3D, corners: PackedVector3Array, what := "Piece") -> void:
	var sh := ConvexPolygonShape3D.new()
	sh.points = corners
	var cs := CollisionShape3D.new()
	cs.shape = sh
	cs.name = what
	body.add_child(cs, true)


func _draw(body: Node3D, what: String, timber: Timber, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = what
	mi.mesh = timber.mesh()
	mi.material_override = mat
	body.add_child(mi, true)
	return mi


## the eight corners of a timber: the four round its top, and the same HOW metres under them
static func _down(ring: PackedVector3Array, how: float) -> PackedVector3Array:
	var c := ring.duplicate()
	for p in ring:
		c.append(p + Vector3.DOWN * how)
	return c


## a wood of the library, made LIGHT times as bright; PLAIN where its pictures are not checked out (linear colours)
static func _wood(set_name: String, light: float, plain: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = set_name
	m.vertex_color_use_as_albedo = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var dir := ProjectSettings.globalize_path("res://..").simplify_path().path_join("core/materials/library").path_join(set_name)
	m.albedo_texture = KratorCook.texture_file(dir + "/albedo.jpg", "albedo")
	m.albedo_color = (Color(light, light, light) if m.albedo_texture != null else plain).linear_to_srgb()
	m.normal_texture = KratorCook.texture_file(dir + "/normal.jpg", "normal")
	m.normal_enabled = m.normal_texture != null
	m.roughness_texture = KratorCook.texture_file(dir + "/roughness.png", "data")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = 1.0 if m.roughness_texture != null else 0.85
	return m


## timbers of one wood, drawn as one mesh
class Timber:
	# a timber's faces by its corners (_down's): its top and underside, its two long sides, the first edge of each along the grain, and its two ends
	const FACES := [[0, 1, 2, 3], [4, 5, 6, 7], [0, 1, 5, 4], [3, 2, 6, 7], [0, 4, 7, 3], [1, 5, 6, 2]]

	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()

	## one timber, its grain along the first edge of its corners. UV0: where its picture begins; PER: how much of the picture goes to a metre along the
	## grain and across it; UPRIGHT: in the picture the grain runs up, not across. EDGE: a board beside others: its two long sides are lit as its top is
	## at their upper edge, and dark from EDGE metres down. Along the bridge one sees the less of a gap's depth the further off it is, and so it fades as
	## it gets thinner than a pixel: lit as sides are, black against the sun, the gaps came and went as dashes from 5 m on
	func piece(c: PackedVector3Array, uv0: Vector2, per: Vector2, upright: bool, tone := Color.WHITE, edge := 0.0) -> void:
		var mid := Vector3.ZERO
		for p in c:
			mid += p / 8.0
		for f in 6:
			var p := PackedVector3Array(FACES[f].map(func(i: int) -> Vector3: return c[i]))
			var n := (p[2] - p[0]).cross(p[3] - p[1]).normalized()
			if n.dot(p[0] + p[2] - mid * 2.0) < 0.0:
				n = -n
			if edge > 0.0 and (f == 2 or f == 3):
				var dark := tone.darkened(0.88)
				var rim := [p[0] + Vector3.DOWN * edge, p[1] + Vector3.DOWN * edge]
				_face([p[0], p[1], rim[1], rim[0]], n, Vector3.UP, uv0, per, upright, tone, dark)
				_face([rim[0], rim[1], p[2], p[3]], n, n, uv0, per, upright, dark, dark)
			else:
				_face(p, n, n, uv0, per, upright, tone, tone)

	## one face of it, which looks to N and is lit as one that looks to LIT; its tone at its first edge and at the opposite one
	func _face(p: PackedVector3Array, n: Vector3, lit: Vector3, uv0: Vector2, per: Vector2, upright: bool, tone: Color, tone1: Color) -> void:
		var e := Vector2(p[0].distance_to(p[1]), p[0].distance_to(p[3]))
		var k := V.size()
		for j in 4:
			var g := Vector2(e.x if j == 1 or j == 2 else 0.0, e.y if j > 1 else 0.0) * per
			V.append(p[j])
			N.append(lit)
			UV.append(uv0 + (Vector2(g.y, g.x) if upright else g))
			C.append(tone if j < 2 else tone1)
		# (Godot's front faces wind clockwise seen from the front)
		var ccw := (p[1] - p[0]).cross(p[2] - p[0]).dot(n) > 0.0
		I.append_array([k, k + 2, k + 1, k, k + 3, k + 2] if ccw else [k, k + 1, k + 2, k, k + 2, k + 3])

	func mesh() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = V
		a[Mesh.ARRAY_NORMAL] = N
		a[Mesh.ARRAY_TEX_UV] = UV
		a[Mesh.ARRAY_COLOR] = C
		a[Mesh.ARRAY_INDEX] = I
		var st := SurfaceTool.new()
		st.create_from_arrays(a)
		st.generate_tangents()
		return st.commit()
