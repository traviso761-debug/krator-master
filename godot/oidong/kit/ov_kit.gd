extends RefCounted
## THE OIDONG VILLAGE KIT (the owner, 2026-12-01: "make a unique oidong village kit to supplement the other kits"). The
## valley's villages are drawn two thirds from the Qiblai kit and a third from the Xanadu kit (oidong/ov_village.gd); both
## are towns' kits, and neither has a valley farm. This kit is the valley's own, Godot-native, and stands beside them:
##   ov_farmhouse_a/b/c   the valley farmhouse in three sizes: a stone footing, battered rammed-earth and whitewashed
##                        walls, the byre's gate at the ground, an outside stair to the living floor, the timber bay of
##                        windows (the rabsel) on the top storey's front, an open drying loft under a low shingled roof
##                        that floats on posts, the shingles held down by battens and stones
##   ov_cottage           a herder's one-room house of limewashed rubble under the same roof
##   ov_byre              a dry-stone byre open to the front, the hay loft over it
##   ov_haystack          a stack round its pole          ov_hayrack   the drying rack, sheaves over its rails
##   ov_mani_wall         a wall of carved slates along the lane's approach (the Order's: a saffron band)
##   ov_darchor           a stand of tall prayer-flag poles, the flags upright along them (the villagers' own: no saffron)
##   ov_lhakhang          the village temple (the Order's): battered white walls, the saffron band under the eaves with
##                        its gilt bosses, two tiers of shingled roof, the gilt pinnacle, a timber porch, prayer wheels
##                        along both sides
##   ov_kani              the gate chorten over the lane's foot (the Order's)
##   ov_chukhor           the water-turned prayer wheel in its hut, the flume behind it (the Order's)
## and `terraces` (the fields on a slope as level steps behind dry-stone risers).
## THE RECORDS (DEFS) are plain data: a piece's key, footprint (w along the lane, d back from it), role and whether the
## Order's. A PIECE is drawn into a local frame: origin on the ground at its middle, +z its front, metres. Each is one
## mesh, one surface a material, every material a library PBR set at world-metre scale (esper/es_triplanar.gdshader:
## no untextured surface, no UVs to stretch). Faces are wound clockwise seen from outside (Godot's front), each face's
## normal turned away from a point inside its solid. The Order's saffron is the material "saffron" (ov_village.gd
## SAFFRON, linear). No text in the world.

const TRI_SHADER := preload("res://esper/es_triplanar.gdshader")
const KRand := preload("res://tests/rand/krand.gd")
const KIT := "oidong"
const SAFFRON := Vector3(0.80, 0.27, 0.015)
const BATTER := 0.035          # the walls lean in this many metres a metre of height

## name -> [library set, metres a repeat, tint (linear), how much of the tint, metal]
const MATS := {
	"white": ["plaster.white_stucco_02", 2.4, Vector3(1.0, 0.95, 0.86), 1.0, 0.0],        # limewash, a little warm
	"earth": ["earth.rammed", 2.4, Vector3(0.86, 0.66, 0.46), 0.7, 0.0],
	"rubble": ["rock.old_stone_wall", 1.92, Vector3(1, 1, 1), 0.0, 0.0],
	"lime": ["wall.rubble.limewash", 1.92, Vector3(1, 1, 1), 0.0, 0.0],
	"slate": ["wall.slate.coursed", 1.2, Vector3(1, 1, 1), 0.0, 0.0],
	"timber": ["wood.timber", 1.6, Vector3(1, 1, 1), 0.0, 0.0],
	"red": ["wood.carved.reddish", 1.2, Vector3(1, 1, 1), 0.0, 0.0],
	"dark": ["wood.tarred", 1.6, Vector3(0.22, 0.20, 0.18), 0.85, 0.0],
	"door": ["wood.wooden_gate", 2.0, Vector3(1, 1, 1), 0.0, 0.0],
	"shingle": ["roof.shingle.cedar", 1.6, Vector3(1, 1, 1), 0.0, 0.0],
	"hay": ["roof.thatch", 1.3, Vector3(1.0, 0.84, 0.46), 0.55, 0.0],
	"rock": ["rock.rock_boulder_dry", 1.1, Vector3(1, 1, 1), 0.0, 0.0],
	"gilt": ["metal.gold", 0.6, Vector3(1, 1, 1), 0.0, 0.9],
	"copper": ["metal.copper.mantra", 0.55, Vector3(1, 1, 1), 0.0, 0.75],
	"saffron": ["plaster.white_stucco_02", 2.4, Vector3(0.94, 0.33, 0.02), 1.0, 0.0],
	"flag_white": ["cloth.plain", 0.8, Vector3(0.85, 0.85, 0.80), 1.0, 0.0],
	"flag_blue": ["cloth.plain", 0.8, Vector3(0.03, 0.13, 0.52), 1.0, 0.0],
	"flag_red": ["cloth.plain", 0.8, Vector3(0.60, 0.035, 0.03), 1.0, 0.0],
	"flag_green": ["cloth.plain", 0.8, Vector3(0.04, 0.30, 0.09), 1.0, 0.0],
	"flag_yellow": ["cloth.plain", 0.8, Vector3(0.85, 0.60, 0.04), 1.0, 0.0],
}

## key -> the footprint a lot needs (w along the lane, d back from it), its role, the Order's or not, and the solid a
## walker stops at ([w, h, d] round the origin; none for the light pieces)
const DEFS := {
	"ov_farmhouse_a": {"w": 13.0, "d": 11.5, "role": "house", "order": false, "solid": [9.0, 7.0, 7.5]},
	"ov_farmhouse_b": {"w": 16.0, "d": 13.5, "role": "house", "order": false, "solid": [12.0, 9.5, 9.5]},
	"ov_farmhouse_c": {"w": 19.0, "d": 15.0, "role": "house", "order": false, "solid": [15.0, 12.0, 11.0]},
	"ov_cottage": {"w": 10.0, "d": 8.5, "role": "house", "order": false, "solid": [7.0, 3.6, 5.5]},
	"ov_byre": {"w": 12.0, "d": 9.0, "role": "works", "order": false, "solid": [9.0, 2.4, 6.0]},
	"ov_haystack": {"w": 5.0, "d": 5.0, "role": "yard", "order": false, "solid": [3.6, 4.0, 3.6]},
	"ov_hayrack": {"w": 8.0, "d": 3.0, "role": "yard", "order": false, "solid": []},
	"ov_mani_wall": {"w": 13.0, "d": 3.0, "role": "sacred", "order": true, "solid": [11.4, 1.8, 1.5]},
	"ov_darchor": {"w": 6.0, "d": 4.0, "role": "sacred", "order": false, "solid": []},
	"ov_lhakhang": {"w": 15.0, "d": 18.0, "role": "sacred", "order": true, "solid": [11.7, 7.0, 11.7]},
	"ov_kani": {"w": 7.5, "d": 4.0, "role": "sacred", "order": true, "solid": []},
	"ov_chukhor": {"w": 4.5, "d": 8.0, "role": "sacred", "order": true, "solid": [3.2, 2.4, 3.2]},
}

static var _meshes := {}
static var _mats := {}
static var _tex := {}


## a surface being gathered: every face of one material in a piece
class Surf:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var i := PackedInt32Array()


static func _s(g: Dictionary, m: String) -> Surf:
	if not g.has(m):
		g[m] = Surf.new()
	return g[m]


static func _u(sd: int, k: int) -> float:
	return KRand.unit(KRand.mix32(sd * 2654435 + k * 7919 + 17))


# ---------------------------------------------------------------------------------------------------------- geometry
## a flat polygon (a fan from its first point), its normal turned away from `inside`, wound clockwise seen from outside
static func _face(g: Dictionary, m: String, pts: Array, inside: Vector3) -> void:
	var a: Vector3 = pts[0]
	var n := ((pts[1] as Vector3) - a).cross((pts[2] as Vector3) - a).normalized()
	var c := Vector3.ZERO
	for p: Vector3 in pts:
		c += p
	c /= float(pts.size())
	if n.dot(c - inside) < 0.0:
		n = -n
	var S := _s(g, m)
	var base := S.v.size()
	for p: Vector3 in pts:
		S.v.append(p)
		S.n.append(n)
	for k in range(1, pts.size() - 1):
		var p1: Vector3 = pts[k]
		var p2: Vector3 = pts[k + 1]
		if (p1 - a).cross(p2 - a).dot(n) < 0.0:
			S.i.append_array([base, base + k, base + k + 1])
		else:
			S.i.append_array([base, base + k + 1, base + k])


## a box widening or narrowing with height: w0 x d0 at its foot `c`, w1 x d1 at `h` over it, turned `yaw` round the up axis
static func _frustum(g: Dictionary, m: String, c: Vector3, w0: float, d0: float, w1: float, d1: float, h: float, yaw: float = 0.0, top: bool = true, bottom: bool = false) -> void:
	var b := Basis(Vector3.UP, yaw)
	var P: Array = []
	for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		P.append(c + b * Vector3(float(q[0]) * w0 * 0.5, 0.0, float(q[1]) * d0 * 0.5))
	for q: Array in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		P.append(c + b * Vector3(float(q[0]) * w1 * 0.5, h, float(q[1]) * d1 * 0.5))
	var mid := c + Vector3(0, h * 0.5, 0)
	for k in range(4):
		_face(g, m, [P[k], P[(k + 1) % 4], P[4 + (k + 1) % 4], P[4 + k]], mid)
	if top:
		_face(g, m, [P[4], P[5], P[6], P[7]], mid)
	if bottom:
		_face(g, m, [P[0], P[1], P[2], P[3]], mid)


static func _box(g: Dictionary, m: String, c: Vector3, w: float, h: float, d: float, yaw: float = 0.0) -> void:
	_frustum(g, m, c, w, d, w, d, h, yaw, true, true)


## a slab: the quad a, b, c, d its upper face, `t` thick under it
static func _slab(g: Dictionary, m: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, t: float) -> void:
	var n := (b - a).cross(d - a).normalized()
	if n.y < 0.0:
		n = -n
	var T: Array = [a, b, c, d]
	var B: Array = [a - n * t, b - n * t, c - n * t, d - n * t]
	var mid := (a + b + c + d) * 0.25 - n * t * 0.5
	_face(g, m, T, mid)
	_face(g, m, B, mid)
	for k in range(4):
		_face(g, m, [T[k], T[(k + 1) % 4], B[(k + 1) % 4], B[k]], mid)


## a solid of revolution round the up axis at `c`: `prof` its outline, [radius, height] pairs from the foot up; smooth
static func _lathe(g: Dictionary, m: String, c: Vector3, prof: Array, n: int = 12, cap: bool = true) -> void:
	var S := _s(g, m)
	for k in range(prof.size() - 1):
		var r0 := float((prof[k] as Array)[0])
		var y0 := float((prof[k] as Array)[1])
		var r1 := float((prof[k + 1] as Array)[0])
		var y1 := float((prof[k + 1] as Array)[1])
		var nr := y1 - y0
		var ny := r0 - r1
		var nl := maxf(sqrt(nr * nr + ny * ny), 1e-6)
		nr /= nl
		ny /= nl
		for j in range(n):
			var a0 := TAU * float(j) / float(n)
			var a1 := TAU * float(j + 1) / float(n)
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			var base := S.v.size()
			S.v.append_array([c + d0 * r0 + Vector3(0, y0, 0), c + d1 * r0 + Vector3(0, y0, 0), c + d1 * r1 + Vector3(0, y1, 0), c + d0 * r1 + Vector3(0, y1, 0)])
			var n0 := (d0 * nr + Vector3(0, ny, 0)).normalized()
			var n1 := (d1 * nr + Vector3(0, ny, 0)).normalized()
			S.n.append_array([n0, n1, n1, n0])
			var gn := (S.v[base + 1] - S.v[base]).cross(S.v[base + 3] - S.v[base])
			if gn.length() < 1e-9:
				gn = (S.v[base + 2] - S.v[base + 1]).cross(S.v[base + 3] - S.v[base + 1])
			if gn.dot(n0 + n1) < 0.0:
				S.i.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
			else:
				S.i.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	var top: Array = prof[prof.size() - 1]
	if cap and float(top[0]) > 0.03:
		var ring: Array = []
		for j in range(n):
			var a := TAU * float(j) / float(n)
			ring.append(c + Vector3(cos(a) * float(top[0]), float(top[1]), sin(a) * float(top[0])))
		_face(g, m, ring, c)


static func _cyl(g: Dictionary, m: String, c: Vector3, r: float, h: float, n: int = 10) -> void:
	_lathe(g, m, c, [[r, 0.0], [r, h]], n, true)


## a box on a wall's face: `face` 0 front (+z), 1 right (+x), 2 back, 3 left; `u` along the wall (the wall seen from
## outside, to its right), `yb` its foot, `half` the wall's face from the middle at that height; bw along the wall, bh
## high, bd out from the wall, its back `off` in front of the face
static func _fbox(g: Dictionary, m: String, face: int, u: float, yb: float, half: float, bw: float, bh: float, bd: float, off: float = 0.0) -> void:
	var r := half + off + bd * 0.5
	match face:
		0:
			_box(g, m, Vector3(u, yb, r), bw, bh, bd)
		1:
			_box(g, m, Vector3(r, yb, -u), bd, bh, bw)
		2:
			_box(g, m, Vector3(-u, yb, -r), bw, bh, bd)
		_:
			_box(g, m, Vector3(-r, yb, u), bd, bh, bw)


## a window or a door on a face: its dark leaf, the jambs, the sill and the lintel standing proud of the wall
static func _opening(g: Dictionary, face: int, u: float, yb: float, half: float, pw: float, ph: float, frame: String = "timber", leaf: String = "dark") -> void:
	_fbox(g, leaf, face, u, yb, half, pw, ph, 0.1, -0.03)
	_fbox(g, frame, face, u - pw * 0.5 - 0.05, yb, half, 0.12, ph, 0.16, -0.03)
	_fbox(g, frame, face, u + pw * 0.5 + 0.05, yb, half, 0.12, ph, 0.16, -0.03)
	_fbox(g, frame, face, u, yb + ph, half, pw + 0.44, 0.17, 0.24, -0.03)
	_fbox(g, frame, face, u, yb - 0.1, half, pw + 0.3, 0.1, 0.2, -0.03)


## a gable roof, its ridge along x: the eaves at `ye` over a w x d plan, `oe` past the long walls and `og` past the gables;
## the shingles' battens and the stones that hold them down; returns the ridge's height
static func _gable(g: Dictionary, sd: int, ye: float, w: float, d: float, oe: float, og: float, pitch_deg: float, stones: bool = true) -> float:
	var hd := d * 0.5 + oe
	var hw := w * 0.5 + og
	var rise := hd * tan(deg_to_rad(pitch_deg))
	var t := 0.14
	for s: float in [1.0, -1.0]:
		_slab(g, "shingle", Vector3(-hw, ye, s * hd), Vector3(hw, ye, s * hd), Vector3(hw, ye + rise, 0), Vector3(-hw, ye + rise, 0), t)
		_box(g, "timber", Vector3(0, ye - 0.2, s * (hd - 0.05)), 2.0 * hw, 0.16, 0.09)            # the eave's board
		# the battens along the slope and the stones on them
		for q: float in [0.3, 0.68]:
			var z := s * hd * (1.0 - q)
			var y := ye + rise * q
			_box(g, "timber", Vector3(0, y + 0.01, z), 2.0 * hw - 0.3, 0.07, 0.09)
			if stones:
				var ns := int(hw * 2.0 / 1.5)
				for k in range(ns):
					var x := -hw + 0.6 + (2.0 * hw - 1.2) * (float(k) + 0.25 + 0.5 * _u(sd, 300 + k + int(q * 100.0) + (7 if s > 0.0 else 0))) / float(ns)
					var sz := 0.26 + 0.2 * _u(sd, 340 + k + int(q * 77.0))
					_frustum(g, "rock", Vector3(x, y + 0.02, z + s * 0.14), sz, sz * 0.8, sz * 0.7, sz * 0.5, sz * 0.5, TAU * _u(sd, 380 + k + int(q * 50.0)))
	_box(g, "timber", Vector3(0, ye + rise - 0.06, 0), 2.0 * hw + 0.1, 0.16, 0.24)                 # the ridge's cap
	return ye + rise


## a roof hipped on four sides: from the eaves' we x de at `ye` up to wu x du at `rise` over them
static func _hip(g: Dictionary, m: String, ye: float, we: float, de: float, wu: float, du: float, rise: float, t: float = 0.14) -> void:
	var E: Array = [Vector3(-we * 0.5, ye, -de * 0.5), Vector3(we * 0.5, ye, -de * 0.5), Vector3(we * 0.5, ye, de * 0.5), Vector3(-we * 0.5, ye, de * 0.5)]
	var U: Array = [Vector3(-wu * 0.5, ye + rise, -du * 0.5), Vector3(wu * 0.5, ye + rise, -du * 0.5), Vector3(wu * 0.5, ye + rise, du * 0.5), Vector3(-wu * 0.5, ye + rise, du * 0.5)]
	for k in range(4):
		_slab(g, m, E[k], E[(k + 1) % 4], U[(k + 1) % 4], U[k], t)
	if wu > 0.05 and du > 0.05:
		_face(g, m, U, Vector3(0, ye, 0))


# ------------------------------------------------------------------------------------------------------------ pieces
## THE FARMHOUSE: w x d on the ground, `uppers` storeys over the ground's (0: a cottage), the rabsel on the top one
static func _farmhouse(g: Dictionary, sd: int, w: float, d: float, uppers: int, lower: String, rabsel: bool) -> void:
	_frustum(g, "rubble", Vector3(0, -0.7, 0), w + 0.5, d + 0.5, w + 0.36, d + 0.36, 1.2)        # the footing, its foot in the ground
	var y := 0.5
	var ww := w
	var dd := d
	var y_first := 0.0
	var half_first := 0.0
	for s in range(uppers + 1):
		var h := 2.7 if s == 0 else 2.6
		var w1 := ww - 2.0 * BATTER * h
		var d1 := dd - 2.0 * BATTER * h
		_frustum(g, lower if s == 0 else "white", Vector3(0, y, 0), ww, dd, w1, d1, h, 0.0, s == uppers)
		if s > 0:
			# the joists' ends and a board over them, front and back
			var nj := maxi(4, int(ww / 0.85))
			for k in range(nj):
				var x := -ww * 0.5 + 0.4 + (ww - 0.8) * float(k) / float(nj - 1)
				_fbox(g, "timber", 0, x, y - 0.12, dd * 0.5, 0.13, 0.15, 0.3, -0.05)
				_fbox(g, "timber", 2, x, y - 0.12, dd * 0.5, 0.13, 0.15, 0.3, -0.05)
			_fbox(g, "timber", 0, 0.0, y + 0.03, dd * 0.5, ww + 0.1, 0.06, 0.34, -0.05)
			_fbox(g, "timber", 2, 0.0, y + 0.03, dd * 0.5, ww + 0.1, 0.06, 0.34, -0.05)
		if s == 0:
			if uppers == 0:
				_opening(g, 0, -w * 0.2, y, dd * 0.5, 1.05, 1.85, "timber", "door")
				_opening(g, 0, w * 0.22, y + 0.95, dd * 0.5 - BATTER * 0.95, 0.8, 0.85)
				_opening(g, 1, 0.0, y + 1.0, ww * 0.5 - BATTER, 0.7, 0.8)
			else:
				# the ground floor is the beasts' and the store's: a gate and two slits
				_opening(g, 0, -w * 0.2, y, dd * 0.5, 1.7, 1.9, "timber", "door")
				_opening(g, 0, w * 0.26, y + 1.3, dd * 0.5 - BATTER * 1.3, 0.34, 0.6)
				_opening(g, 3, 0.0, y + 1.3, ww * 0.5 - BATTER * 1.3, 0.34, 0.6)
				_opening(g, 2, w * 0.2, y + 1.3, dd * 0.5 - BATTER * 1.3, 0.34, 0.6)
		elif s == uppers and rabsel:
			_rabsel(g, y, ww, dd)
			_opening(g, 3, 0.0, y + 0.9, ww * 0.5 - BATTER * 0.9, 0.9, 1.05, "red")
			_opening(g, 2, -ww * 0.22, y + 0.9, dd * 0.5 - BATTER * 0.9, 0.8, 1.0, "red")
			_opening(g, 2, ww * 0.22, y + 0.9, dd * 0.5 - BATTER * 0.9, 0.8, 1.0, "red")
		else:
			for q: float in [-0.3, 0.0, 0.3]:
				_opening(g, 0, ww * q, y + 0.85, dd * 0.5 - BATTER * 0.85, 0.85, 1.1, "red")
			_opening(g, 3, 0.0, y + 0.9, ww * 0.5 - BATTER * 0.9, 0.8, 1.0, "red")
			_opening(g, 2, 0.0, y + 0.9, dd * 0.5 - BATTER * 0.9, 0.8, 1.0, "red")
		if s == 1:
			y_first = y
			half_first = ww * 0.5
		y += h
		ww = w1
		dd = d1
	# THE OUTSIDE STAIR to the living floor, on the right: a landing on posts, the door off it, the flight down to the front
	if uppers > 0:
		var lx := half_first + 0.62
		var lz := d * 0.08
		_box(g, "timber", Vector3(lx, y_first - 0.12, lz), 1.25, 0.12, 1.7)
		for q: float in [-0.7, 0.7]:
			_box(g, "timber", Vector3(lx + 0.5, 0.0, lz + q), 0.16, y_first - 0.12, 0.16)
		_opening(g, 1, -lz, y_first, half_first, 0.9, 1.85, "red", "door")
		var steps := 10
		var run := 3.6
		for k in range(steps):
			var f := (float(k) + 0.5) / float(steps)
			_box(g, "timber", Vector3(lx, (y_first - 0.12) * (1.0 - f) - 0.03, lz + 0.85 + run * f), 1.0, 0.07, 0.32)
		for q: float in [-0.5, 0.5]:
			_slab(g, "timber", Vector3(lx + q - 0.05, y_first - 0.12, lz + 0.85), Vector3(lx + q + 0.05, y_first - 0.12, lz + 0.85),
				Vector3(lx + q + 0.05, 0.0, lz + 0.85 + run), Vector3(lx + q - 0.05, 0.0, lz + 0.85 + run), 0.22)
	# THE LOFT: posts on the walls' head, the plates on them, hay drying, and the roof floating over it
	var ph := 1.25 if uppers > 0 else 0.5
	var nx := maxi(2, int(ww / 3.2) + 1)
	for k in range(nx):
		var x := -ww * 0.5 + 0.15 + (ww - 0.3) * float(k) / float(nx - 1)
		for sz: float in [-1.0, 1.0]:
			_box(g, "timber", Vector3(x, y, sz * (dd * 0.5 - 0.15)), 0.2, ph, 0.2)
	for sz: float in [-1.0, 1.0]:
		_box(g, "timber", Vector3(0, y + ph, sz * (dd * 0.5 - 0.15)), ww + 0.5, 0.2, 0.24)
	for sx: float in [-1.0, 1.0]:
		_box(g, "timber", Vector3(sx * (ww * 0.5 - 0.15), y + ph, 0), 0.22, 0.2, dd)
		_box(g, "timber", Vector3(sx * (ww * 0.5 - 0.15), y + ph + 0.2, 0), 0.16, (dd * 0.5 + 1.2) * tan(deg_to_rad(17.0)) - 0.25, 0.16)      # the king post
	if uppers > 0:
		_frustum(g, "hay", Vector3(ww * 0.1, y, 0), ww * 0.56, dd * 0.62, ww * 0.44, dd * 0.44, 0.8)
		_frustum(g, "hay", Vector3(-ww * 0.26, y, dd * 0.1), ww * 0.22, dd * 0.3, ww * 0.16, dd * 0.2, 0.5)
	_gable(g, sd, y + ph + 0.2, ww, dd, 1.2, 0.95, 17.0)


## the rabsel: the timber bay of windows across the top storey's front, on brackets, its lights under small heads, a
## band of white blocks under its top board
static func _rabsel(g: Dictionary, y: float, ww: float, dd: float) -> void:
	var bw := ww * 0.74
	var yb := y + 0.68
	var half := dd * 0.5 - BATTER * 0.68
	var nb := maxi(4, int(bw / 1.3))
	for k in range(nb):
		_fbox(g, "timber", 0, -bw * 0.5 + 0.2 + (bw - 0.4) * float(k) / float(nb - 1), yb - 0.3, half, 0.16, 0.3, 0.42, -0.04)
	_fbox(g, "red", 0, 0.0, yb, half, bw + 0.3, 0.2, 0.62, -0.04)
	_fbox(g, "white", 0, 0.0, yb + 0.2, half, bw, 0.28, 0.5, -0.04)
	_fbox(g, "dark", 0, 0.0, yb + 0.48, half, bw - 0.2, 1.15, 0.4, -0.04)
	var nl := maxi(3, int(bw / 1.05))
	var lw := bw / float(nl)
	for k in range(nl + 1):
		_fbox(g, "timber", 0, -bw * 0.5 + lw * float(k), yb + 0.48, half, 0.13, 1.15, 0.5, -0.04)
	for k in range(nl):
		var xc := -bw * 0.5 + lw * (float(k) + 0.5)
		_fbox(g, "red", 0, xc, yb + 0.48 + 0.92, half, lw - 0.13, 0.23, 0.46, -0.04)
		for q: float in [-1.0, 1.0]:
			_fbox(g, "red", 0, xc + q * (lw * 0.5 - 0.17), yb + 0.48 + 0.74, half, 0.14, 0.18, 0.46, -0.04)
	_fbox(g, "red", 0, 0.0, yb + 1.63, half, bw + 0.3, 0.22, 0.62, -0.04)
	var nd := int(bw / 0.3)
	for k in range(nd):
		_fbox(g, "white", 0, -bw * 0.5 + 0.15 + (bw - 0.3) * float(k) / float(nd - 1), yb + 1.85, half, 0.12, 0.12, 0.66, -0.04)
	_fbox(g, "timber", 0, 0.0, yb + 1.97, half, bw + 0.5, 0.1, 0.8, -0.04)


static func _byre(g: Dictionary, sd: int) -> void:
	var w := 9.0
	var d := 6.0
	_box(g, "rubble", Vector3(0, -0.5, -d * 0.5 + 0.28), w, 2.8, 0.56)
	for sx: float in [-1.0, 1.0]:
		_box(g, "rubble", Vector3(sx * (w * 0.5 - 0.28), -0.5, 0), 0.56, 2.8, d)
	for k in range(4):
		_box(g, "timber", Vector3(-w * 0.5 + 0.3 + (w - 0.6) * float(k) / 3.0, 0, d * 0.5 - 0.15), 0.22, 2.3, 0.22)
	_box(g, "timber", Vector3(0, 0, -d * 0.5 + 0.95), w - 2.0, 0.7, 0.5)                         # the manger
	_box(g, "timber", Vector3(0, 2.3, 0), w + 0.3, 0.14, d + 0.3)                                # the loft's floor
	_frustum(g, "hay", Vector3(0, 2.44, -0.2), w - 1.0, d - 1.4, w - 1.8, d - 2.2, 1.0)
	_frustum(g, "hay", Vector3(0.6, 3.44, -0.2), w - 3.0, d - 3.0, w - 4.4, d - 4.0, 0.45)
	for sx: float in [-1.0, 0.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_box(g, "timber", Vector3(sx * (w * 0.5 - 0.1), 2.44, sz * (d * 0.5 - 0.1)), 0.18, 1.35, 0.18)
	for sz: float in [-1.0, 1.0]:
		_box(g, "timber", Vector3(0, 3.79, sz * (d * 0.5 - 0.1)), w + 0.4, 0.18, 0.22)
	_gable(g, sd, 3.97, w, d, 1.0, 0.8, 16.0)


static func _haystack(g: Dictionary) -> void:
	_lathe(g, "hay", Vector3(0, -0.2, 0), [[1.5, 0.0], [2.0, 0.5], [2.15, 1.4], [1.7, 3.0], [0.7, 4.5], [0.12, 5.0]], 12, false)
	_cyl(g, "timber", Vector3(0, 4.7, 0), 0.06, 1.3, 6)
	_lathe(g, "rock", Vector3(1.9, -0.1, 0.6), [[0.3, 0.0], [0.34, 0.15], [0.12, 0.34]], 6, true)


static func _hayrack(g: Dictionary) -> void:
	for sx: float in [-3.0, 0.0, 3.0]:
		for sz: float in [-1.0, 1.0]:
			_slab(g, "timber", Vector3(sx - 0.07, -0.45, sz * 1.0), Vector3(sx + 0.07, -0.45, sz * 1.0), Vector3(sx + 0.07, 4.0, sz * 0.06), Vector3(sx - 0.07, 4.0, sz * 0.06), 0.14)
	for k in range(4):
		var y := 0.9 + 0.95 * float(k)
		var z := 0.9 * (1.0 - y / 4.0)
		for sz: float in [-1.0, 1.0]:
			_box(g, "timber", Vector3(0, y, sz * z), 6.6, 0.08, 0.08)
			_box(g, "hay", Vector3(0, y - 0.55, sz * (z + 0.1)), 6.2, 0.62, 0.3)
	_box(g, "timber", Vector3(0, 3.98, 0), 6.8, 0.1, 0.1)
	_slab(g, "hay", Vector3(-3.2, 4.1, -0.5), Vector3(3.2, 4.1, -0.5), Vector3(3.2, 4.1, 0.5), Vector3(-3.2, 4.1, 0.5), 0.3)


static func _mani_wall(g: Dictionary, sd: int) -> void:
	var l := 11.0
	_box(g, "white", Vector3(0, -0.5, 0), l + 0.4, 0.85, 1.5)
	_box(g, "rubble", Vector3(0, 0.35, 0), l, 1.05, 1.1)
	var n := 11
	for k in range(n):
		var x := -l * 0.5 + 0.5 + (l - 1.0) * float(k) / float(n - 1)
		for sz: float in [-1.0, 1.0]:
			var hh := 0.62 + 0.16 * _u(sd, k + (40 if sz > 0.0 else 0))
			_box(g, "slate", Vector3(x, 0.42, sz * 0.58), 0.82, hh, 0.07)
	_box(g, "saffron", Vector3(0, 1.4, 0), l + 0.1, 0.16, 1.2)
	for sz: float in [-1.0, 1.0]:
		_slab(g, "shingle", Vector3(-l * 0.5 - 0.25, 1.56, sz * 0.85), Vector3(l * 0.5 + 0.25, 1.56, sz * 0.85), Vector3(l * 0.5 + 0.25, 1.86, 0), Vector3(-l * 0.5 - 0.25, 1.86, 0), 0.07)
	for sx: float in [-1.0, 1.0]:
		_box(g, "white", Vector3(sx * (l * 0.5 + 0.55), -0.5, 0), 0.8, 1.9, 0.8)
		_lathe(g, "white", Vector3(sx * (l * 0.5 + 0.55), 1.4, 0), [[0.36, 0.0], [0.42, 0.22], [0.2, 0.5]], 8, true)
		_lathe(g, "gilt", Vector3(sx * (l * 0.5 + 0.55), 1.9, 0), [[0.07, 0.0], [0.1, 0.12], [0.02, 0.4]], 6, false)


static func _darchor(g: Dictionary, sd: int) -> void:
	var cols := ["flag_white", "flag_blue", "flag_white", "flag_red", "flag_yellow", "flag_green"]
	for k in range(5):
		var x := -2.2 + 1.1 * float(k) + 0.3 * (_u(sd, k) - 0.5)
		var z := 0.9 * (_u(sd, 10 + k) - 0.5)
		var h := 8.5 + 3.2 * _u(sd, 20 + k)
		_lathe(g, "rock", Vector3(x, -0.3, z), [[0.45, 0.0], [0.4, 0.4], [0.16, 0.62]], 7, true)
		_lathe(g, "timber", Vector3(x, 0, z), [[0.075, 0.0], [0.045, h]], 6, true)
		_box(g, cols[(k + int(_u(sd, 30) * 5.0)) % cols.size()], Vector3(x + 0.34, h * 0.2, z), 0.56, h * 0.76, 0.02, 0.5 * (_u(sd, 40 + k) - 0.5))
		_lathe(g, "gilt", Vector3(x, h, z), [[0.05, 0.0], [0.11, 0.1], [0.02, 0.38]], 6, false)


static func _sertog(g: Dictionary, c: Vector3, k: float = 1.0) -> void:
	_lathe(g, "gilt", c, [[0.5 * k, 0.0], [0.55 * k, 0.15 * k], [0.25 * k, 0.3 * k], [0.42 * k, 0.55 * k], [0.3 * k, 0.9 * k], [0.1 * k, 1.1 * k], [0.16 * k, 1.3 * k], [0.02 * k, 1.75 * k]], 10, false)


static func _wheel_rail(g: Dictionary, a: Vector3, b: Vector3, n: int) -> void:
	var dir := (b - a).normalized()
	var mid := (a + b) * 0.5
	var len := a.distance_to(b)
	var yaw := atan2(-dir.z, dir.x)
	_box(g, "red", mid + Vector3(0, 0.55, 0), len + 0.3, 0.1, 0.3, yaw)
	_box(g, "red", mid + Vector3(0, 1.5, 0), len + 0.3, 0.12, 0.36, yaw)
	for k in range(n + 1):
		_box(g, "red", a + dir * (len * float(k) / float(n)) , 0.12, 1.5, 0.12, yaw)
	for k in range(n):
		var p := a + dir * (len * (float(k) + 0.5) / float(n))
		_cyl(g, "copper", p + Vector3(0, 0.72, 0), 0.2, 0.62, 10)
		_cyl(g, "timber", p + Vector3(0, 0.65, 0), 0.03, 0.85, 5)


static func _lhakhang(g: Dictionary, sd: int) -> void:
	var w := 10.5
	var h := 6.2
	_frustum(g, "rubble", Vector3(0, -0.8, 0), w + 1.6, w + 1.6, w + 1.2, w + 1.2, 1.7)           # the plinth, 0.9 over the ground
	for k in range(3):
		_box(g, "rubble", Vector3(0, -0.6, w * 0.5 + 0.6 + 2.6 + 0.4 * float(2 - k)), 4.2, 0.6 + 0.3 * float(k + 1), 0.4)
	var y := 0.9
	var wt := w - 2.0 * 0.04 * h
	_frustum(g, "white", Vector3(0, y, 0), w, w, wt, wt, h, 0.0, true)
	for f in range(4):
		if f != 0:
			_opening(g, f, -w * 0.22, y + 3.4, w * 0.5 - 0.04 * 3.4, 0.7, 1.0, "red")
			_opening(g, f, w * 0.22, y + 3.4, w * 0.5 - 0.04 * 3.4, 0.7, 1.0, "red")
	_opening(g, 0, -w * 0.3, y + 3.4, w * 0.5 - 0.04 * 3.4, 0.7, 1.0, "red")
	_opening(g, 0, w * 0.3, y + 3.4, w * 0.5 - 0.04 * 3.4, 0.7, 1.0, "red")
	_opening(g, 0, 0.0, y, w * 0.5, 1.8, 2.6, "red", "door")
	# THE SAFFRON BAND under the eaves, its gilt bosses, the white blocks and the cornice over it
	var yb := y + h - 0.95
	_box(g, "saffron", Vector3(0, yb, 0), wt + 0.16, 0.85, wt + 0.16)
	for f in range(4):
		for q: float in [-0.36, -0.12, 0.12, 0.36]:
			_fbox(g, "gilt", f, wt * q, yb + 0.25, wt * 0.5 + 0.08, 0.34, 0.34, 0.05)
		var nd := int(wt / 0.36)
		for k in range(nd):
			_fbox(g, "white", f, -wt * 0.5 + 0.18 + (wt - 0.36) * float(k) / float(nd - 1), yb + 0.86, wt * 0.5, 0.14, 0.14, 0.34)
	_box(g, "timber", Vector3(0, yb + 1.0, 0), wt + 0.9, 0.14, wt + 0.9)
	# the two tiers of roof, the lantern between them, the pinnacle
	var ye := yb + 1.14
	_hip(g, "shingle", ye, wt + 3.4, wt + 3.4, 3.6, 3.6, 1.5)
	_box(g, "saffron", Vector3(0, ye + 1.4, 0), 3.2, 1.25, 3.2)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_box(g, "red", Vector3(sx * 1.6, ye + 1.4, sz * 1.6), 0.2, 1.25, 0.2)
	_box(g, "timber", Vector3(0, ye + 2.65, 0), 3.7, 0.1, 3.7)
	_hip(g, "shingle", ye + 2.75, 5.6, 5.6, 0.5, 0.5, 1.1)
	_sertog(g, Vector3(0, ye + 3.8, 0), 1.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_lathe(g, "gilt", Vector3(sx * (wt * 0.5 + 1.6), ye + 0.02, sz * (wt * 0.5 + 1.6)), [[0.08, 0.0], [0.13, 0.12], [0.03, 0.42]], 6, false)
	# THE PORCH: four posts, the beam, a shingled pent over the door
	var pz := w * 0.5 + 0.6 + 2.2
	for q: float in [-2.6, -0.9, 0.9, 2.6]:
		_cyl(g, "red", Vector3(q, 0.9, pz), 0.15, 3.0, 8)
		_box(g, "red", Vector3(q, 3.75, pz), 0.5, 0.15, 0.4)
	_box(g, "rubble", Vector3(0, -0.6, w * 0.5 + 0.6 + 1.3), 6.4, 1.5, 2.6)                        # the porch's floor
	_box(g, "timber", Vector3(0, 3.9, pz), 6.2, 0.24, 0.28)
	_slab(g, "shingle", Vector3(-3.4, 4.1, pz + 0.7), Vector3(3.4, 4.1, pz + 0.7), Vector3(3.4, 4.95, w * 0.5 - 0.2), Vector3(-3.4, 4.95, w * 0.5 - 0.2), 0.12)
	# THE PRAYER WHEELS along both sides, on the plinth's edge
	for sx: float in [-1.0, 1.0]:
		_wheel_rail(g, Vector3(sx * (w * 0.5 + 0.38), 0.9, -w * 0.36), Vector3(sx * (w * 0.5 + 0.38), 0.9, w * 0.36), 7)


static func _chorten(g: Dictionary, c: Vector3, k: float) -> void:
	var y := c.y
	for s: Array in [[2.6, 0.5], [2.2, 0.3], [1.8, 0.3]]:
		_box(g, "white", Vector3(c.x, y, c.z), float(s[0]) * k, float(s[1]) * k, float(s[0]) * k)
		y += float(s[1]) * k
	_lathe(g, "white", Vector3(c.x, y, c.z), [[0.7 * k, 0.0], [1.0 * k, 0.55 * k], [0.96 * k, 0.9 * k], [0.55 * k, 1.25 * k]], 12, true)
	y += 1.25 * k
	_box(g, "white", Vector3(c.x, y, c.z), 0.7 * k, 0.32 * k, 0.7 * k)
	_box(g, "saffron", Vector3(c.x, y + 0.32 * k, c.z), 0.84 * k, 0.1 * k, 0.84 * k)
	_lathe(g, "gilt", Vector3(c.x, y + 0.42 * k, c.z), [[0.26 * k, 0.0], [0.07 * k, 1.1 * k], [0.2 * k, 1.15 * k], [0.12 * k, 1.3 * k], [0.02 * k, 1.6 * k]], 8, false)


static func _kani(g: Dictionary) -> void:
	for sx: float in [-1.0, 1.0]:
		_frustum(g, "white", Vector3(sx * 2.25, -0.5, 0), 1.75, 3.1, 1.6, 2.9, 3.8)
		_box(g, "rubble", Vector3(sx * 2.25, -0.6, 0), 2.0, 1.0, 3.3)
	for q: float in [-1.1, -0.37, 0.37, 1.1]:
		_box(g, "timber", Vector3(0, 3.3, q), 6.5, 0.26, 0.24)
	_box(g, "timber", Vector3(0, 3.56, 0), 6.6, 0.1, 3.2)
	_box(g, "saffron", Vector3(0, 3.66, 0), 6.1, 0.5, 2.9)
	_box(g, "white", Vector3(0, 4.16, 0), 6.5, 0.14, 3.3)
	_chorten(g, Vector3(0, 4.3, 0), 0.95)


static func _chukhor(g: Dictionary, sd: int) -> void:
	var w := 3.2
	_box(g, "rubble", Vector3(0, -0.5, -w * 0.5 + 0.22), w, 2.8, 0.44)
	for sx: float in [-1.0, 1.0]:
		_box(g, "rubble", Vector3(sx * (w * 0.5 - 0.22), -0.5, 0), 0.44, 2.8, w)
		_box(g, "red", Vector3(sx * (w * 0.5 - 0.12), 0, w * 0.5 - 0.1), 0.16, 2.3, 0.16)
	_box(g, "rubble", Vector3(0, -0.5, 0), w, 0.75, w)                                           # the floor over the race
	_box(g, "saffron", Vector3(0, 2.3, 0), w + 0.1, 0.34, w + 0.1)
	_box(g, "timber", Vector3(0, 2.64, 0), w + 0.6, 0.1, w + 0.6)
	_hip(g, "shingle", 2.74, w + 1.5, w + 1.5, 0.3, 0.3, 1.25)
	_lathe(g, "gilt", Vector3(0, 3.95, 0), [[0.12, 0.0], [0.2, 0.15], [0.03, 0.6]], 8, false)
	_cyl(g, "timber", Vector3(0, 0.25, 0), 0.06, 2.05, 6)
	_lathe(g, "copper", Vector3(0, 0.55, 0), [[0.5, 0.0], [0.62, 0.08], [0.62, 1.3], [0.5, 1.38]], 14, true)
	_cyl(g, "red", Vector3(0, 0.45, 0), 0.7, 0.1, 14)
	# the flume in from behind, on two trestles, and the tail race out under the front
	_slab(g, "timber", Vector3(-0.3, 1.5, -5.6), Vector3(0.3, 1.5, -5.6), Vector3(0.3, 0.5, -1.4), Vector3(-0.3, 0.5, -1.4), 0.08)
	for sx: float in [-1.0, 1.0]:
		_slab(g, "timber", Vector3(sx * 0.3 - 0.04, 1.75, -5.6), Vector3(sx * 0.3 + 0.04, 1.75, -5.6), Vector3(sx * 0.3 + 0.04, 0.75, -1.4), Vector3(sx * 0.3 - 0.04, 0.75, -1.4), 0.3)
	for z: float in [-5.2, -3.2]:
		for sx: float in [-1.0, 1.0]:
			_box(g, "timber", Vector3(sx * 0.42, -0.3, z), 0.12, 1.6 - (z + 5.2) * 0.24, 0.12)
	for k in range(4):
		_frustum(g, "rock", Vector3(-1.0 + 0.7 * float(k), -0.15, w * 0.5 + 0.5 + 0.3 * _u(sd, k)), 0.5, 0.4, 0.3, 0.25, 0.3, TAU * _u(sd, 9 + k))


## a piece's geometry, gathered by material
static func gather(key: String) -> Dictionary:
	var g := {}
	var sd := key.hash() & 0xFFFF
	match key:
		"ov_farmhouse_a":
			_farmhouse(g, sd, 9.0, 7.5, 1, "earth", true)
		"ov_farmhouse_b":
			_farmhouse(g, sd, 12.0, 9.5, 2, "white", true)
		"ov_farmhouse_c":
			_farmhouse(g, sd, 15.0, 11.0, 2, "earth", true)
		"ov_cottage":
			_farmhouse(g, sd, 7.0, 5.5, 0, "lime", false)
		"ov_byre":
			_byre(g, sd)
		"ov_haystack":
			_haystack(g)
		"ov_hayrack":
			_hayrack(g)
		"ov_mani_wall":
			_mani_wall(g, sd)
		"ov_darchor":
			_darchor(g, sd)
		"ov_lhakhang":
			_lhakhang(g, sd)
		"ov_kani":
			_kani(g)
		"ov_chukhor":
			_chukhor(g, sd)
	return g


# ---------------------------------------------------------------------------------------------------------- materials
static func _lib_tex(set_name: String, file: String, is_normal: bool = false) -> Texture2D:
	var key := set_name + "/" + file
	if _tex.has(key):
		return _tex[key]
	var path := ProjectSettings.globalize_path("res://..").trim_suffix("/") + "/core/materials/library/" + set_name + "/" + file
	var t: Texture2D = null
	if KratorCook.enabled():
		t = KratorCook.texture_file(path, "normal" if is_normal else ("data" if file.begins_with("rough") else "albedo"))
	if t == null:
		var img := Image.new()
		if img.load(path) != OK:
			push_warning("oidong kit: missing texture " + path)
			_tex[key] = null
			return null
		img.generate_mipmaps(is_normal)
		t = ImageTexture.create_from_image(img)
	_tex[key] = t
	return t


static func material(name: String) -> ShaderMaterial:
	if _mats.has(name):
		return _mats[name]
	var M: Array = MATS[name]
	var m := ShaderMaterial.new()
	m.shader = TRI_SHADER
	m.set_shader_parameter("albedo_tex", _lib_tex(str(M[0]), "albedo.jpg"))
	m.set_shader_parameter("normal_tex", _lib_tex(str(M[0]), "normal.jpg", true))
	m.set_shader_parameter("rough_tex", _lib_tex(str(M[0]), "roughness.png"))
	m.set_shader_parameter("tile_m", float(M[1]))
	m.set_shader_parameter("tint", M[2])
	m.set_shader_parameter("tint_k", float(M[3]))
	m.set_shader_parameter("metallic_k", float(M[4]))
	if float(M[4]) > 0.0:
		m.set_shader_parameter("rough_bias", -0.25)
	m.set_meta("ov_mat", name)
	_mats[name] = m
	return m


## a flat face for another builder (the terraces' risers, oidong/ov_village.gd)
static func face(g: Dictionary, m: String, pts: Array, inside: Vector3) -> void:
	_face(g, m, pts, inside)


## a piece's mesh: one surface a material, in the materials' own order
static func mesh(key: String) -> ArrayMesh:
	if _meshes.has(key):
		return _meshes[key]
	_meshes[key] = mesh_of(gather(key))
	return _meshes[key]


## gathered geometry as a mesh
static func mesh_of(g: Dictionary) -> ArrayMesh:
	var am := ArrayMesh.new()
	var names: Array = g.keys()
	names.sort()
	for name: String in names:
		var S: Surf = g[name]
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = S.v
		arr[Mesh.ARRAY_NORMAL] = S.n
		arr[Mesh.ARRAY_INDEX] = S.i
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(am.get_surface_count() - 1, material(name))
		am.surface_set_name(am.get_surface_count() - 1, name)
	return am


## faces wound against their own normals in a piece (0 for every piece: the test's check)
static func inverted(key: String) -> int:
	return inverted_in(gather(key))


static func inverted_in(g: Dictionary) -> int:
	var bad := 0
	for name: String in g.keys():
		var S: Surf = g[name]
		for t in range(0, S.i.size(), 3):
			var a := S.v[S.i[t]]
			var gn := (S.v[S.i[t + 1]] - a).cross(S.v[S.i[t + 2]] - a)
			if gn.length() > 1e-9 and gn.dot(S.n[S.i[t]] + S.n[S.i[t + 1]] + S.n[S.i[t + 2]]) > 0.0:
				bad += 1
	return bad


## the lowest and the highest point of a piece, and its triangles
static func extent(key: String) -> Dictionary:
	var g := gather(key)
	var lo := Vector3(INF, INF, INF)
	var hi := -lo
	var tris := 0
	for name: String in g.keys():
		var S: Surf = g[name]
		tris += S.i.size() / 3
		for p: Vector3 in S.v:
			lo = lo.min(p)
			hi = hi.max(p)
	return {"lo": lo, "hi": hi, "tris": tris, "materials": g.keys()}


## the kit's lots drawn: one MultiMesh a piece (the lots are {key, x, y, z, ry}, a kit pack's lots' shape), and one body
## of boxes a walker stops at. The node's meta "pieces" counts them, "order" the Order's among them
static func build(parent: Node3D, lots: Array) -> Node3D:
	var root := Node3D.new()
	root.name = "OidongKit"
	parent.add_child(root)
	var by := {}
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		if not DEFS.has(str(L["key"])):
			continue
		if not by.has(L["key"]):
			by[L["key"]] = []
		(by[L["key"]] as Array).append(L)
	var body := StaticBody3D.new()
	body.name = "Solids"
	root.add_child(body)
	var n := 0
	var order := 0
	var keys: Array = by.keys()
	keys.sort()
	for key: String in keys:
		var list: Array = by[key]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh(key)
		mm.instance_count = list.size()
		var D: Dictionary = DEFS[key]
		for k in range(list.size()):
			var L: Dictionary = list[k]
			var xf := Transform3D(Basis(Vector3.UP, float(L["ry"])), Vector3(float(L["x"]), float(L["y"]), float(L["z"])))
			mm.set_instance_transform(k, xf)
			var sol: Array = D["solid"]
			if sol.size() == 3:
				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = Vector3(float(sol[0]), float(sol[1]), float(sol[2]))
				cs.shape = bs
				cs.transform = xf * Transform3D(Basis.IDENTITY, Vector3(0, float(sol[1]) * 0.5, 0))
				body.add_child(cs)
			n += 1
			order += 1 if bool(D["order"]) else 0
		var mmi := MultiMeshInstance3D.new()
		mmi.name = key
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		mmi.set_meta("ov_key", key)
		root.add_child(mmi)
	root.set_meta("pieces", n)
	root.set_meta("order", order)
	return root
