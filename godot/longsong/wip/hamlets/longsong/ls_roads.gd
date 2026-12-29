extends RefCounted
## WHERE THE ROADS BEGIN. Below the bank by which the road comes up to the bridge, the valley lies on the ground at a thousandth: twenty metres across, a thousand paces to one. It is
## made of sixteen kinds of stone, and every hamlet has brought its own; the river in it is the house's water, which has come out of the long pool and under the bridge in a lead pipe.
## Each hamlet has a stone standing where it lies, and on it, in bronze, what one sees of it first (ls_marks.gd). Who wants to go there goes there, and lays a hand on it (longsong.gd, travel).
##   Nothing in the land has been made higher than it is. The south rim lies level with the path; the west one looks over it by a hand's breadth or two, because that is where the mountain is.
## Part of the zone `front` (ls_z_front.gd). Its own metres are those of the disc: its middle is the house, x east, z south, y 0 the path round it.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const Land := preload("res://longsong/ls_land.gd")
const Valley := preload("res://longsong/ls_valley.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")
const A := preload("res://longsong/ls_approach.gd")
const Flora := preload("res://longsong/ls_tree.gd")
const LsMats := preload("res://longsong/ls_mats.gd")
const Marks := preload("res://longsong/ls_marks.gd")

const C := Land.ROADS          # its middle, in the house's metres
const R := 10.0                # ten kilometres
const RK := 10.34              # the kerb's outer edge
const RP := 13.2               # the path's
const SOUTH := 261.0           # how high the south rim lies over the seat, in the valley (metres)
const G := 0.125               # a cell of it
const N := 165
## what each has brought, in the order of tools/valley_stones.py (which has made one sheet of them), and how rough it is
const LANDS := ["", "jang", "shingkha", "serpo", "shar", "nub", "lho", "tsomo", "nyima", "dzoling", "ngonpo", "drokri", "dongkar", "ribo", "chumig", "darling"]
const ROUGH := [0.62, 0.80, 0.86, 0.48, 0.50, 0.34, 0.74, 0.26, 0.72, 0.55, 0.44, 0.60, 0.24, 0.76, 0.34, 0.88]
const SOCKET := Vector2(3.875, -8.25)      # sixteen holes were cut
const STONE := [0.74, 0.12, 0.10, 0.17, 0.10]      # how high a stone stands; half its breadth at the foot and at the head; half its plinth, and how high that is
const RIVER := [117.14, 302.37]            # where it comes in over the rim, and where it goes out
const HOLLOW := 355.1                      # from here the white loaf stands under the house itself
const LIT := ["jang", "lho", "ribo", "dzoling", "dongkar"]
const PEBBLES := {"jang": 2, "serpo": 1, "lho": 1, "tsomo": 3, "ribo": 1, "darling": 1}

## (`roads`: the place is in the disc's own metres)
const NOTES := [
	{"kind": "look", "id": "valley", "roads": true, "name": "The valley underfoot", "say": "Look at the valley", "sub": "A thousand paces are one", "p": Vector3(4.2, 1.4, 10.9), "reach": 2.6, "toward": Vector3(2.6, 0.1, 6.0), "wide": 6.0,
		"title": "The valley underfoot", "text": "Twenty metres from rim to rim, in sixteen kinds of stone, and every hamlet has brought its own. A thousand paces are one.\n\nNothing in it has been made higher than it is. People are surprised how flat the valley is, and then they walk to Ribo."},
	{"kind": "look", "id": "loaf", "roads": true, "name": "The house", "say": "Look at the white stone", "sub": "About as large as a loaf", "p": Vector3(0, 1.0, 0.6), "reach": 1.7, "toward": Vector3(0, -0.15, 0), "box": [-0.20, -0.30, -0.14, 0.20, -0.02, 0.14],
		"title": "The house", "text": "A white stone about as large as a loaf, where the house stands. It had corners once.\n\nWhoever sets out lays a hand on its north side, and whoever comes home on its south side. More has been worn off the north."},
	{"kind": "look", "id": "socket", "roads": true, "name": "A square hole", "say": "Look into the hole", "sub": "It has been swept", "p": Vector3(3.9, 1.2, -7.6), "reach": 1.8, "toward": Vector3(3.875, -0.2, -8.25), "box": [3.72, -0.60, -8.41, 4.03, -0.10, -8.09],
		"title": "The sixteenth", "text": "There are fifteen stones and sixteen holes. This one is as deep as the others, in a place where there are only sheep.\n\nIt is swept whenever the rest is."},
	{"kind": "look", "id": "stream", "roads": true, "name": "The river", "say": "Look at the water", "sub": "It comes out of the wall", "p": Vector3(10.6, 1.2, 4.0), "reach": 2.2, "toward": Vector3(10.9, 0.4, 5.4), "box": [10.3, 0.0, 4.8, 11.9, 0.80, 6.3],
		"title": "The river", "text": "It runs the right way. The water is the house's own: out of the long pool, under the gate and the bridge in a lead pipe, and in at the wall.\n\nOn the other side of the valley it goes into the ground. Nobody has looked where it comes out."},
	{"kind": "look", "id": "lichen", "roads": true, "name": "A pebble by Ribo's stone", "say": "Look at the pebble", "sub": "It has been there for some time", "p": Vector3(-8.3, 1.3, 1.1), "reach": 1.7, "toward": Vector3(-8.80, 0.35, 0.50), "wide": 0.5,
		"title": "Pebbles", "text": "Whoever sets out leaves a pebble at the foot of the stone they are going to, and takes it up again on the way home.\n\nThe one here has lichen on it. The lichen goes on over the edge of the pebble and across the stone."},
]


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


## a direction on the ground, by its azimuth in radians
static func dir(a: float) -> Vector2: return Vector2(sin(a), -cos(a))
static func at3(r: float, a: float, y: float) -> Vector3: return Vector3(sin(a) * r, y, -cos(a) * r)


static func materials(m: RefCounted) -> void:
	Marks.materials(m)
	if (m.get("added") as Dictionary).has("rd.land"):
		for q: String in ["rd.land", "rd.path", "rd.edge", "rd.lamp", "rd.run", "rd.lake", "rd.mossy"]:
			LsMats.again(m, q)
		return
	var s := ShaderMaterial.new()
	s.shader = load("res://longsong/shaders/ls_model.gdshader")
	s.set_shader_parameter("alb", _sheets("valley_stones.jpg", false))
	s.set_shader_parameter("grain", _sheets("valley_stones_n.jpg", true))
	s.set_shader_parameter("rough", PackedFloat32Array(ROUGH))
	s.set_shader_parameter("south", SOUTH * 0.001)
	m.call("add", "rd.land", {"mat": s, "gi": Color(0.30, 0.28, 0.24), "lit": 1.0, "cast": true})
	LsMats.variant(m, "w.run", "rd.run", {"speed": 0.42, "white": 0.03})
	LsMats.variant(m, "w.still", "rd.lake", {"wave": 0.0012, "rough": 0.04})
	LsMats.variant(m, "g.oil", "rd.lamp", {"energy": 1.6})
	LsMats.variant(m, "m.gran", "rd.mossy", {"tint": Vector3(0.50, 0.55, 0.34)})
	# where one goes round
	var way := PackedVector4Array()
	var foot: Vector2 = dir(deg_to_rad(Land.STAIR[0]))
	way.append(Vector4(C.x + foot.x * 13.4, C.z + foot.y * 13.4, 0.0, 1.0))
	for j in 33:
		var d := dir(deg_to_rad(Land.STAIR[0]) + TAU * j / 32.0) * 11.35
		way.append(Vector4(C.x + d.x, C.z + d.y, 1.0 if j == 32 else 0.0, 0.62))
	var n := way.size()
	way.resize(36)
	A.lay(m, "rd.path", {"course": 0.4767, "len": 1.05, "jag": 0.34, "joint": 0.010, "vary": 0.10, "moss": 0.62, "tint": Vector3(0.335, 0.322, 0.298), "worn": way, "worn_n": n})
	A.lay(m, "rd.edge", {"course": 40.0, "len": 1.65, "jag": 0.35, "joint": 0.008, "moss": 0.30, "lichen": 0.25, "rough_mul": 0.70, "nscale": 0.35, "tint": Vector3(0.375, 0.360, 0.332), "worn": way, "worn_n": n, "worn_k": 0.4})


## the sheet of sixteen as sixteen pictures one over the other
static func _sheets(file: String, normal: bool) -> Texture2DArray:
	var im := Image.new()
	var err := im.load_jpg_from_buffer(FileAccess.get_file_as_bytes("res://longsong/data/" + file))
	if err != OK:
		push_error("ls_roads: %s is not there (longsong/tools/valley_stones.py makes it)" % file)
		return null
	var each := im.get_width() / 4
	var l: Array[Image] = []
	for j in LANDS.size():
		var p := im.get_region(Rect2i((j % 4) * each, (j / 4) * each, each, each))
		p.generate_mipmaps(normal)
		l.append(p)
	var t := Texture2DArray.new()
	t.create_from_images(l)
	return t


# ------------------------------------------------------------------ how high
static var _h := PackedFloat32Array()
static func _sample() -> void:
	if not _h.is_empty():
		return
	Land.load_data()
	_h.resize(N * N)
	for j in N:
		for i in N:
			var q := _at(i, j)
			_h[j * N + i] = (Land.ground(q.x * 1000.0, q.y * 1000.0) - SOUTH) / 1000.0


static func _at(i: int, j: int) -> Vector2:
	return Vector2(i - (N - 1) / 2, j - (N - 1) / 2) * G


## the height of the stone at a place on it (kilometres east, south), over the path
static func up(q: Vector2) -> float:
	_sample()
	var u := clampf(q.x / G + (N - 1) / 2.0, 0.0, N - 1.001)
	var v := clampf(q.y / G + (N - 1) / 2.0, 0.0, N - 1.001)
	var i := int(u)
	var j := int(v)
	var a := lerpf(_h[j * N + i], _h[j * N + i + 1], u - i)
	return lerpf(a, lerpf(_h[(j + 1) * N + i], _h[(j + 1) * N + i + 1], u - i), v - j)


static func _slope(q: Vector2) -> Vector3:
	return Vector3(-(up(q + Vector2(G, 0)) - up(q - Vector2(G, 0))) / (2.0 * G), 1.0, -(up(q + Vector2(0, G)) - up(q - Vector2(0, G))) / (2.0 * G)).normalized()


## its top, where the kerb goes round
static func kerb(a: float) -> float:
	return maxf(0.0, up(dir(a) * R) + 0.012)


static func sites() -> Array:
	var o: Array = []
	for id: String in LANDS:
		var h := Valley.of(id)
		o.append([id, Vector2.ZERO if h.is_empty() else Vector2(h["at"][0], float(h["at"][1]) - (210.0 if id == "jang" else 0.0)) * 0.001])      # (Jang stands on the bank: its stone a hand's breadth back from the water)
	return o


# ------------------------------------------------------------------ the lands
## each land is what lies nearest to its hamlet. (A polygon and, for each of its edges, whose land lies beyond it; -1: the rim)
static func _land(i: int, s: Array) -> Array:
	var p: Array = []
	for j in 120:
		p.append([dir(TAU * j / 120.0) * R, -1])
	for o in s.size():
		if o == i:
			continue
		var a: Vector2 = s[i][1]
		var b: Vector2 = s[o][1]
		var mid := (a + b) * 0.5
		var n := (b - a).normalized()
		var r: Array = []
		for j in p.size():
			var q0: Vector2 = p[j][0]
			var q1: Vector2 = p[(j + 1) % p.size()][0]
			var d0 := (q0 - mid).dot(n)
			var d1 := (q1 - mid).dot(n)
			if d0 <= 0.0:
				r.append([q0, p[j][1]])
				if d1 > 0.0:
					r.append([q0.lerp(q1, d0 / (d0 - d1)), o])
			elif d1 <= 0.0:
				r.append([q0.lerp(q1, d0 / (d0 - d1)), p[j][1]])
		p = r
	return p


static func _clip(p: PackedVector2Array, mid: Vector2, n: Vector2) -> PackedVector2Array:
	var r := PackedVector2Array()
	for j in p.size():
		var a := p[j]
		var b := p[(j + 1) % p.size()]
		var da := (a - mid).dot(n)
		var db := (b - mid).dot(n)
		if da <= 0.0:
			r.append(a)
		if (da < 0.0 and db > 0.0) or (da > 0.0 and db < 0.0):
			r.append(a.lerp(b, da / (da - db)))
	return r


static func _nearest(s: Array, q: Vector2) -> int:
	var best := 0
	for o in s.size():
		if q.distance_squared_to(s[o][1]) < q.distance_squared_to(s[best][1]):
			best = o
	return best


## A sheet of the sixteen stones (`rd.land`): corners, which way they look, which stone, how much they have been walked on, are they the ground (or something standing on it), how much sky they see
class Sheet:
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var c := PackedColorArray()
	var i := PackedInt32Array()
	func corner(p: Vector3, nn: Vector3, which: int, walked := 0.0, ground := 0.0, sky := 1.0) -> int:
		v.append(p)
		n.append(nn)
		c.append(Color(which / 255.0, walked, ground, sky))
		return v.size() - 1
	func tri(a: int, b: int, d: int) -> void:
		var up := n[a] + n[b] + n[d]
		if (v[b] - v[a]).cross(v[d] - v[a]).dot(up) > 0.0:
			i.append_array(PackedInt32Array([a, d, b]))
		else:
			i.append_array(PackedInt32Array([a, b, d]))
	func quad(p: Array, nn: Vector3, which: int, walked := 0.0, sky := 1.0) -> void:
		var a := corner(p[0], nn, which, walked, 0.0, sky)
		for j in 3:
			corner(p[j + 1], nn, which, walked, 0.0, sky)
		tri(a, a + 1, a + 2)
		tri(a, a + 2, a + 3)
	func mesh() -> ArrayMesh:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = v
		a[Mesh.ARRAY_NORMAL] = n
		a[Mesh.ARRAY_COLOR] = c
		a[Mesh.ARRAY_INDEX] = i
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		return m


## how much people have walked here: round every stone, and by the shortest way to it from where the stair comes down
static func _walked(q: Vector2, s: Array) -> float:
	var k := 0.0
	var from := dir(deg_to_rad(Land.STAIR[0])) * R
	for o: Array in s:
		var to: Vector2 = o[1]
		var d := q.distance_to(to)
		k = maxf(k, smoothstep(0.95, 0.30, d))
		var e := to - from
		var t := clampf((q - from).dot(e) / e.length_squared(), 0.0, 1.0)
		k = maxf(k, 0.55 * smoothstep(0.42, 0.05, q.distance_to(from + e * t)))
	return k


static func relief(sh: Sheet) -> void:
	_sample()
	var s := sites()
	var own := PackedInt32Array()
	own.resize(N * N)
	for j in N:
		for i in N:
			var q := _at(i, j)
			own[j * N + i] = _nearest(s, q) if q.length() <= R else -1
	var had: Array = []
	for o in s.size():
		had.append({})
	for j in N - 1:
		for i in N - 1:
			var q := PackedVector2Array([_at(i, j), _at(i + 1, j), _at(i + 1, j + 1), _at(i, j + 1)])
			var mid := (q[0] + q[2]) * 0.5
			if absf(mid.x - SOCKET.x) < G and absf(mid.y - SOCKET.y) < G:      # (the sixteenth hole)
				continue
			var c := [own[j * N + i], own[j * N + i + 1], own[(j + 1) * N + i + 1], own[(j + 1) * N + i]]
			if c[0] == c[1] and c[1] == c[2] and c[2] == c[3]:
				if c[0] >= 0:
					_lay(sh, s, c[0], q, had[c[0]])
				continue
			var first := mid.distance_to(s[_nearest(s, mid)][1])
			var near: Array = []
			for o in s.size():      # (a corner of a land can lie in a cell none of whose corners is in it)
				if mid.distance_to(s[o][1]) < first + G * 1.6:
					near.append(o)
			for o: int in near:
				var r := q
				for u: int in near:
					if u != o:
						r = _clip(r, ((s[o][1] as Vector2) + (s[u][1] as Vector2)) * 0.5, ((s[u][1] as Vector2) - (s[o][1] as Vector2)).normalized())
				var far := 0.0
				for w in r:
					far = maxf(far, w.length())
				if far > R - 0.001 and r.size() > 2:
					var a := mid.normalized()
					r = _clip(r, a * (R + 0.02), a)
				if r.size() > 2:
					_lay(sh, s, o, r, had[o])


static func _lay(sh: Sheet, s: Array, o: int, p: PackedVector2Array, had: Dictionary) -> void:
	var ids := PackedInt32Array()
	for q in p:
		var key := Vector2i((q * 2000.0).round())
		if not had.has(key):
			var y := up(q)
			var rim := R - q.length()
			var sky := 1.0
			if rim < 0.7:      # (under the kerb, where that stands over it)
				sky -= 0.5 * smoothstep(0.5, 0.0, rim) * clampf((kerb(atan2(q.x, -q.y)) - y) / 0.22, 0.0, 1.0)
			had[key] = sh.corner(Vector3(q.x, y, q.y), _slope(q), o, _walked(q, s), 1.0, sky)
		ids.append(had[key])
	for j in range(1, ids.size() - 1):
		sh.tri(ids[0], ids[j], ids[j + 1])


## a line let into the stone, or laid on it: w half as wide, so high over it
static func inlay(k: Kit, key: String, line: PackedVector2Array, w: float, y: float, water := false) -> void:
	var pts := PackedVector2Array()
	for j in line.size() - 1:
		var n := maxi(1, ceili(line[j].distance_to(line[j + 1]) / 0.125))
		for i in n:
			pts.append(line[j].lerp(line[j + 1], float(i) / n))
	pts.append(line[line.size() - 1])
	var b := k.buf(key)
	var base := b.v.size()
	var along := 0.0
	for j in pts.size():
		var d := (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized()
		var side := Vector2(-d.y, d.x) * w
		along += pts[j].distance_to(pts[j - 1]) if j > 0 else 0.0
		var h := up(pts[j]) + y
		for e: float in [-1.0, 1.0]:
			var q := pts[j] + side * e
			b.v.append(k.xf * Vector3(q.x, h if water else up(q) + y, q.y))
			b.n.append((k.xf.basis * (Vector3.UP if water else _slope(q))).normalized())
			var t := (k.xf.basis * Vector3(d.x, 0, d.y)).normalized()
			b.t.append_array(PackedFloat32Array([t.x, t.y, t.z, 1.0]))
			b.u.append(Vector2(w * e, along))
	for j in pts.size() - 1:
		var i := base + j * 2
		if (b.v[i + 1] - b.v[i]).cross(b.v[i + 2] - b.v[i]).y > 0.0:
			b.i.append_array(PackedInt32Array([i, i + 2, i + 1, i + 1, i + 2, i + 3]))
		else:
			b.i.append_array(PackedInt32Array([i, i + 1, i + 2, i + 1, i + 3, i + 2]))


# ------------------------------------------------------------------ the water
static func _course(id: String, every: float) -> PackedVector2Array:
	var o := PackedVector2Array()
	for s: Dictionary in Land.meta.get("streams_lines", []):
		if str(s["id"]) != id:
			continue
		for p: Array in s["pts"]:
			var q := Vector2(p[0], p[1]) * 0.001
			if q.length() < R - 0.01 and (o.is_empty() or q.distance_to(o[-1]) > every):
				o.append(q)
	return o


static func water(k: Kit) -> void:
	# the river: between two lips of lead, and the water stands a little over the stone
	var r := _course("ov.river.r105", 0.16)
	if r.size() > 4:
		r.insert(0, dir(deg_to_rad(RIVER[0])) * (R - 0.005))
		r.append(dir(deg_to_rad(RIVER[1])) * (R - 0.005))
		inlay(k, "rd.run", r, 0.058, 0.006, true)
		for e: float in [-1.0, 1.0]:
			var l := PackedVector2Array()
			for j in r.size():
				var d := (r[mini(j + 1, r.size() - 1)] - r[maxi(j - 1, 0)]).normalized()
				l.append(r[j] + Vector2(-d.y, d.x) * 0.066 * e)
			_lip(k, l)
	for s: Dictionary in Land.meta.get("streams_lines", []):
		var id := str(s["id"])
		if id != "ov.river.r105":
			var c := _course(id, 0.12)
			if c.size() > 3:
				inlay(k, "m.lead", c, 0.007, 0.003)
	# what stands: the lakes, each as far as its own shore
	for l: Dictionary in Land.meta.get("lakes", []):
		if str(l["id"]) == "ov.tarn.13":
			continue
		var b: Array = l["box"]
		if Vector2(maxf(absf(b[0]), absf(b[2])), maxf(absf(b[1]), absf(b[3]))).length() > R * 1000.0 - 150.0 or float(b[2]) - float(b[0]) < 380.0:
			continue
		_lake(k, b, float(l["level"]) - Land.SEA)


static func _lip(k: Kit, line: PackedVector2Array) -> void:
	var rows: Array = []
	for q: Array in [[-0.011, -0.01], [-0.011, 0.012], [0.011, 0.012], [0.011, -0.01]]:
		var row := PackedVector3Array()
		for j in line.size():
			var d := (line[mini(j + 1, line.size() - 1)] - line[maxi(j - 1, 0)]).normalized()
			var p := line[j] + Vector2(-d.y, d.x) * float(q[0])
			row.append(Vector3(p.x, up(line[j]) + float(q[1]), p.y))
		rows.append(row)
	k.sheet("m.lead", rows, false, -1.0)


static func _lake(k: Kit, b: Array, level: float) -> void:
	var st := 32.0
	var nx := int((float(b[2]) - float(b[0])) / st) + 1
	var nz := int((float(b[3]) - float(b[1])) / st) + 1
	var g := PackedFloat32Array()
	for j in nz:
		for i in nx:
			g.append(level - Land.valley(float(b[0]) + st * i, float(b[1]) + st * j) if i > 0 and j > 0 and i < nx - 1 and j < nz - 1 else -0.2)
	var y := (level - SOUTH) / 1000.0
	var bf := k.buf("rd.lake")
	for j in nz - 1:
		for i in nx - 1:
			var c := [Vector3(i, j, g[j * nx + i]), Vector3(i + 1, j, g[j * nx + i + 1]), Vector3(i + 1, j + 1, g[(j + 1) * nx + i + 1]), Vector3(i, j + 1, g[(j + 1) * nx + i])]
			var p := PackedVector2Array()
			for e in 4:
				var a: Vector3 = c[e]
				var d: Vector3 = c[(e + 1) % 4]
				if a.z >= 0.0:
					p.append(Vector2(a.x, a.y))
				if (a.z >= 0.0) != (d.z >= 0.0):
					var t := a.z / (a.z - d.z)
					p.append(Vector2(lerpf(a.x, d.x, t), lerpf(a.y, d.y, t)))
			if p.size() < 3:
				continue
			var base := bf.v.size()
			for w in p:
				var q := Vector2(float(b[0]) + st * w.x, float(b[1]) + st * w.y) * 0.001
				bf.v.append(k.xf * Vector3(q.x, maxf(y, up(q)) + 0.005, q.y))
				bf.n.append(Vector3.UP)
				bf.t.append_array(PackedFloat32Array([1, 0, 0, 1]))
				bf.u.append(q)
			for e in range(1, p.size() - 1):
				if (bf.v[base + e] - bf.v[base]).cross(bf.v[base + e + 1] - bf.v[base]).y > 0.0:
					bf.i.append_array(PackedInt32Array([base, base + e + 1, base + e]))
				else:
					bf.i.append_array(PackedInt32Array([base, base + e, base + e + 1]))


# ------------------------------------------------------------------ what goes round it
## Something turned about the middle whose section may change on the way: prof(azimuth) -> its section as [(r, y)], so that what one sees lies on its left hand (inside: upward; over the top:
## outward; outside: downward). Every strip has its own edge. u: metres along at `um` from the middle, v: metres along the section, from `v0`
static func ring(k: Kit, key: String, a0: float, a1: float, step: float, prof: Callable, um := 11.8, also := [], v0 := 0.0) -> void:
	var as_: Array[float] = []
	var n := maxi(1, ceili((a1 - a0) / step))
	for j in n + 1:
		as_.append(lerpf(a0, a1, float(j) / n))
	for e: float in also:
		if e > a0 and e < a1:
			as_.append(e)
	as_.sort()
	var had: PackedVector2Array = prof.call(as_[0])
	for j in as_.size() - 1:
		var now: PackedVector2Array = prof.call(as_[j + 1])
		var v := v0
		for i in had.size() - 1:
			var l := had[i].distance_to(had[i + 1])
			if maxf(l, now[i].distance_to(now[i + 1])) > 1e-4:
				var n0 := (had[i + 1] - had[i]).normalized() if l > 1e-4 else (now[i + 1] - now[i]).normalized()
				var n1 := (now[i + 1] - now[i]).normalized() if now[i].distance_to(now[i + 1]) > 1e-4 else n0
				var m0 := at3(-n0.y, as_[j], n0.x)
				var m1 := at3(-n1.y, as_[j + 1], n1.x)
				M.q4(k, key, [at3(had[i].x, as_[j], had[i].y), at3(now[i].x, as_[j + 1], now[i].y), at3(now[i + 1].x, as_[j + 1], now[i + 1].y), at3(had[i + 1].x, as_[j], had[i + 1].y)],
					[m0, m1, m1, m0], [V(as_[j] * um, v), V(as_[j + 1] * um, v), V(as_[j + 1] * um, v + l), V(as_[j] * um, v + l)])
			v += l
		had = now


static func round_it(k: Kit) -> void:
	var a_in := deg_to_rad(RIVER[0])
	var a_out := deg_to_rad(RIVER[1])
	var st := TAU / 240.0
	var foot := deg_to_rad(Land.STAIR[0])
	# the kerb: it rises where the land does. A notch where the river comes in over it
	var top := func(a: float) -> float: return -0.045 if absf(a - a_in) < 0.0108 else kerb(a)
	var notch := [a_in - 0.0112, a_in - 0.0107, a_in + 0.0107, a_in + 0.0112]
	ring(k, "rd.edge", 0.0, TAU, st, func(a: float) -> PackedVector2Array:
		var t: float = top.call(a)
		return PackedVector2Array([V(R, minf(up(dir(a) * R), 0.0) - 0.03), V(R, t - 0.018), V(R + 0.018, t), V(RK - 0.018, t), V(RK, t - 0.018), V(RK, -0.03)]), 10.2, notch)
	# the path, as far as the bench, and between the stair's walls as far as its first step
	var bay := asin(2.0 / 13.4)
	ring(k, "rd.path", 0.0, TAU, st, func(a: float) -> PackedVector2Array:
		return PackedVector2Array([V(RK - 0.01, 0.0), V(13.32 / cos(a - foot) + 0.02 if absf(a - foot) < bay else RP + 0.06, 0.0)]), 11.8, [foot - bay - 0.0002, foot - bay + 0.0002, foot + bay - 0.0002, foot + bay + 0.0002], RP - RK)
	# the bench, all the way but for the stair
	var gap := deg_to_rad(9.15)
	var seat := func(_a: float) -> PackedVector2Array:
		return PackedVector2Array([V(RP + 0.05, -0.02), V(RP + 0.05, 0.35), V(RP - 0.01, 0.36), V(RP - 0.01, 0.44), V(RP + 0.012, 0.46), V(Land.ROADR, 0.46), V(Land.ROADR + 0.03, 0.43), V(Land.ROADR + 0.03, 0.20)])
	ring(k, "rd.edge", foot + gap, foot + TAU - gap, st, seat, 13.4)
	# from here the loaf stands under the house: a slab with two hollows in it
	k.push(Transform3D(Basis(Vector3.UP, -deg_to_rad(HOLLOW)), at3(11.45, deg_to_rad(HOLLOW), 0.0)))
	var rows: Array = []
	for i in 15:
		var row := PackedVector3Array()
		for j in 21:
			var x := lerpf(-0.40, 0.40, j / 20.0)
			var zz := lerpf(-0.30, 0.30, i / 14.0)
			var y := 0.007
			for e: float in [-1.0, 1.0]:
				y -= 0.024 * exp(-pow((x - 0.135 * e) / 0.060, 4.0) - pow(zz / 0.155, 4.0))
			row.append(Vector3(x, y if absf(x) < 0.399 and absf(zz) < 0.299 else -0.004, zz))
		rows.append(row)
	k.sheet("m.white", rows, false, -1.0)
	k.pop()
	loaf(k, up(Vector2.ZERO), 1.0)
	# the river goes into the ground: a hood of lead before a hole
	k.push(Transform3D(Basis(Vector3.UP, PI - a_out), at3(R, a_out, up(dir(a_out) * R))))      # (+z toward the middle)
	k.quad("m.black", Vector3(-0.09, 0.0, 0.012), Vector3(0.09, 0.0, 0.012), Vector3(0.09, 0.13, 0.012), Vector3(-0.09, 0.13, 0.012), Vector3.BACK)
	k.bx("m.lead", -0.11, -0.02, 0.0, -0.08, 0.13, 0.075, 0.006, "b")
	k.bx("m.lead", 0.08, -0.02, 0.0, 0.11, 0.13, 0.075, 0.006, "b")
	k.bx("m.lead", -0.12, 0.13, 0.0, 0.12, 0.155, 0.095, 0.006)
	k.pop()


## the house, in white stone: it had corners once
static func loaf(k: Kit, y0: float, s_: float) -> void:
	var rows: Array = []
	for i in 13:
		var f := lerpf(0.0, PI * 0.5, i / 12.0)
		var row := PackedVector3Array()
		for j in 33:
			var a := TAU * j / 32.0
			var c := cos(a)
			var s := sin(a)
			var r := pow(pow(absf(c), 4.0) + pow(absf(s), 4.0), -0.25)      # (nearly a box, seen from above)
			var w := pow(cos(f), 0.45)
			var north := 0.020 * smoothstep(0.2, 1.0, -s * r) * smoothstep(0.1, 0.7, sin(f))
			row.append(Vector3(c * r * w * 0.165 * s_, y0 + (-0.01 + 0.135 * pow(sin(f), 0.62) * (1.0 - 0.10 * c * c) - north * 0.6) * s_, (s * r * w * 0.105 + north) * s_))
		rows.append(row)
	k.sheet("m.white", rows, true, 1.0)


# ------------------------------------------------------------------ the stones
## ONE STANDING STONE, of the stone of the land it stands for: at a frame whose +z is its face, `o` its number in LANDS, `n` how many quarters of an hour it is to there.
## (the ring has fifteen, and there are four before every hamlet: ls_vale.gd)
static func stone(k: Kit, sh: Sheet, fr: Transform3D, o: int, id: String, n: int, solid_ := true) -> void:
	var b := fr.basis
	var hi: float = STONE[0]
	var put := func(x0: float, y0: float, x1: float, y1: float, sky0: float, sky1: float) -> void:      # (one storey of it: half as wide below and above)
		for e in 4:
			var u := Basis(Vector3.UP, PI * 0.5 * e)
			var nn := (u * Vector3(0, x0 - x1, y1 - y0)).normalized()
			var l := [Vector3(-x0, y0, x0), Vector3(x0, y0, x0), Vector3(x1, y1, x1), Vector3(-x1, y1, x1)]
			var a := -1
			for j in 4:
				var g := sh.corner(fr * (u * (l[j] as Vector3)), (b * nn).normalized(), o, 0.0, 0.0, sky0 if j < 2 else sky1)
				a = g if j == 0 else a
			sh.tri(a, a + 1, a + 2)
			sh.tri(a, a + 2, a + 3)
	var lid := func(x: float, yy: float, walked: float) -> void:
		sh.quad([fr * Vector3(-x, yy, -x), fr * Vector3(x, yy, -x), fr * Vector3(x, yy, x), fr * Vector3(-x, yy, x)], Vector3.UP, o, walked)
	var pl: float = STONE[3]
	var ph: float = STONE[4]
	put.call(pl, -0.10, pl, ph - 0.012, 0.6, 1.0)
	put.call(pl, ph - 0.012, pl - 0.012, ph, 1.0, 1.0)
	lid.call(pl - 0.012, ph, 0.2)
	put.call(STONE[1], ph, STONE[2], hi - 0.014, 0.65, 1.0)
	put.call(STONE[2], hi - 0.014, float(STONE[2]) - 0.014, hi, 1.0, 1.0)
	lid.call(float(STONE[2]) - 0.014, hi, 1.0)
	k.push(fr)
	if solid_:
		k.sol_cyl(Vector3.ZERO, 0.20, hi)
	# its sign, a niche for a light under that; on the other side a stroke for every quarter of an hour on foot, the hours longer
	var lean := atan2(float(STONE[1]) - float(STONE[2]), hi - ph)
	var face := func(yy: float) -> float: return lerpf(STONE[1], STONE[2], (yy - ph) / (hi - ph)) + 0.001
	k.put(P.sigil(k, 5 if id == "" else int(Valley.of(id)["sign"]), "m.brass2", false), Transform3D(Basis(Vector3.RIGHT, -lean).scaled(Vector3(0.135, 0.135, 0.10)), Vector3(0, 0.60, face.call(0.60))))
	k.push(Transform3D(Basis(Vector3.RIGHT, -lean), Vector3(0, 0.36, face.call(0.36))))
	k.quad("rd.lamp", Vector3(-0.030, -0.045, 0.002), Vector3(0.030, -0.045, 0.002), Vector3(0.030, 0.045, 0.002), Vector3(-0.030, 0.045, 0.002), Vector3.BACK)
	for q: Array in [[-0.040, -0.055, -0.030, 0.055], [0.030, -0.055, 0.040, 0.055], [-0.030, 0.045, 0.030, 0.055], [-0.050, -0.063, 0.050, -0.045]]:
		k.bx("m.brass2", q[0], q[1], 0.0, q[2], q[3], 0.012, 0.0, "n")
	k.pop()
	n = maxi(1, n)
	for j in n:
		var x := (j - (n - 1) * 0.5) * 0.0165
		var tall := 0.040 if (j + 1) % 4 == 0 else 0.024
		k.bx("m.brass2", x - 0.0035, 0.60 - tall, -float(face.call(0.60)) - 0.004, x + 0.0035, 0.60 + tall, -float(face.call(0.60 + tall)) + 0.006, 0.0, "s")
	# what one sees of it first
	k.push(k.at(Vector3(0, hi, 0)))
	if id == "":
		loaf(k, 0.0, 0.52)
	else:
		Marks.casting(k, id, 0.082)
	k.pop()
	k.pop()


static func stones(k: Kit, sh: Sheet) -> void:
	var s := sites()
	for o in range(1, s.size()):
		var id: String = s[o][0]
		var c: Vector2 = s[o][1]
		var fr := Transform3D(Basis(Vector3.UP, PI - atan2(-c.x, c.y)), Vector3(c.x, up(c), c.y))      # (its +z toward the house)
		stone(k, sh, fr, o, id, roundi(Valley.hours("", id) * 4.0))
		k.push(fr)
		for j in int(PEBBLES.get(id, 0)):
			var a := 0.9 + 2.3 * j + o
			var rr := 0.019 + 0.008 * F.rnd(o, j)
			var q := Vector3(cos(a) * 0.145, STONE[4] + rr * 0.55, sin(a) * 0.145)
			if id == "ribo":
				q = fr.affine_inverse() * Vector3(c.x + 0.125, fr.origin.y + float(STONE[4]) + rr * 0.55, c.y + 0.110)
			k.ball(["m.gran", "m.white", "m.bas"][j % 3] if id != "ribo" else "rd.mossy", q, rr, 12, 0.62)
		k.pop()
	# the sixteenth hole: as deep as the others, and swept
	var y0 := up(SOCKET)
	k.push(k.at(Vector3(SOCKET.x, y0, SOCKET.y)))
	var h := G
	for e in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * e), Vector3.ZERO))
		k.quad("m.grand", Vector3(-h, -0.42, -h), Vector3(h, -0.42, -h), Vector3(h, 0.012, -h), Vector3(-h, 0.012, -h), Vector3.BACK)
		k.bx("m.brass2", -h - 0.014, -0.006, -h - 0.014, h + 0.014, 0.012, -h, 0.0, "b")
		k.pop()
	k.quad("m.grand", Vector3(-h, -0.42, -h), Vector3(h, -0.42, -h), Vector3(h, -0.42, h), Vector3(-h, -0.42, h), Vector3.UP)
	k.pop()


# ------------------------------------------------------------------ the stair, with the house's own water in its wall
## its frame: x up it, z from the wall with the water to the other
static func frame() -> Transform3D:
	var d := dir(deg_to_rad(Land.STAIR[0]))
	return Transform3D(Basis(Vector3(d.x, 0, d.y), Vector3.UP, Vector3(-d.y, 0, d.x)), Vector3(d.x, 0, d.y) * float(Land.STAIR[1]) - Vector3(-d.y, 0, d.x) * float(Land.STAIR[5]) * 0.5)


static func stair(k: Kit) -> void:
	var t: float = Land.STAIR[3]
	var n: int = Land.STAIR[2]
	var w: float = Land.STAIR[5]
	var land: float = Land.STAIR[4]
	var rise := Land.STEP
	k.push(frame())
	var nm := A._step(k, "rd_step", 1.0, t, "w.stepr", w)
	for f in 2:
		var x0 := f * (n * t + land)
		var y0 := f * n * rise
		for j in n:
			k.put(nm, k.at(Vector3(x0 + t * j, y0 + rise * j, 0.0)))
		A._ramp(k, x0 - t * 0.5, y0, x0 + t * (n - 0.5), y0 + rise * n, -0.3, w + 0.3)
	A._flags(k, n * t, 0.0, n * t + land, w, n * rise, "w.walkz")
	var L := 2.0 * n * t + land
	k.sol_box(L - t * 0.5, 2.0 * n * rise - 0.5, -0.3, L + 0.3, 2.0 * n * rise, w + 0.3)
	# its walls. The one on the right hand of whoever goes down has the water in it, from where that comes up out of the bank
	var pts := [V(0.0, rise * 0.5), V((n - 0.5) * t, n * rise), V((n - 0.5) * t + land, n * rise), V(L - t * 0.5, 2.0 * n * rise), V(L, 2.0 * n * rise)]
	var sp := 12.2
	var sy := lerpf(pts[2].y, pts[3].y, (sp - float(pts[2].x)) / (float(pts[3].x) - float(pts[2].x)))
	for e: float in [-1.0, 1.0]:
		var zz := -A.T if e < 0.0 else w + A.T
		var o := Vector3(0, 0, e)
		var l: Array = pts.duplicate()
		if e < 0.0:
			l.insert(3, V(sp, sy))
		for j in range(l.size() - 1, 0, -1):
			A.wall(k, Vector3(l[j].x, l[j].y, zz), Vector3(l[j - 1].x, l[j - 1].y, zz), o, 1 if e < 0.0 and l[j].x < sp + 0.01 else 0, 1.5)
	# where it comes up: out of a post, by a spout of lead
	var back := Basis(Vector3.UP, PI)
	k.put(A.post(k, true, 2.0), Transform3D(back, Vector3(sp, sy, -A.T)))
	A._firm(k, Transform3D(back, Vector3(sp, sy, -A.T)))
	k.tube("m.lead", PackedVector3Array([Vector3(sp, sy + 1.05, -0.46), Vector3(sp, sy + 1.055, -0.335), Vector3(sp, sy + 1.035, -0.300), Vector3(sp, sy + 0.995, -0.292)]), 0.026, 8, true)
	k.tube("w.fall", PackedVector3Array([Vector3(sp, sy + 0.997, -0.292), Vector3(sp - 0.004, sy + 0.930, -0.290)]), 0.017, 6)
	# where it leaves the wall: over a lip, into a bowl
	var yb: float = pts[0].y + 0.89
	k.bx("o.lime", -0.45, -0.05, -A.T - 0.03, 0.02, yb - 0.16, 0.03, 0.0, "tb")
	k.bx("m.grand", -0.50, yb - 0.16, -A.T - 0.08, 0.03, yb, 0.08, 0.02, "")
	for q: Array in [[-A.T - 0.08, -0.420], [-0.190, 0.08]]:
		k.bx("m.grand", -0.50, yb - 0.01, q[0], 0.03, yb + 0.115, q[1], 0.02, "b")
	k.bx("m.grand", -0.66, yb - 0.05, -0.385, -0.48, yb + 0.004, -0.225, 0.012)
	k.sol_box(-0.52, -0.1, -A.T - 0.08, 0.1, 1.15, 0.08)
	M.q4(k, "w.run", [Vector3(0.05, yb + 0.048, -0.412), Vector3(0.05, yb + 0.048, -0.198), Vector3(-0.50, yb + 0.030, -0.198), Vector3(-0.50, yb + 0.030, -0.412)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(0, 0), V(0.214, 0), V(0.214, 0.55), V(0, 0.55)])
	M.q4(k, "w.run", [Vector3(-0.50, yb + 0.030, -0.385), Vector3(-0.50, yb + 0.030, -0.225), Vector3(-0.662, yb + 0.018, -0.235), Vector3(-0.662, yb + 0.018, -0.375)], [Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP], [V(0, 0.55), V(0.16, 0.55), V(0.15, 0.71), V(0.01, 0.71)])
	var fall: Array = []
	for j in 7:
		var u := j / 6.0
		var row := PackedVector3Array()
		for i in 5:
			row.append(Vector3(-0.660 - 0.085 * sqrt(u), lerpf(yb + 0.018, 0.70, u * u), -0.305 + lerpf(-0.070, 0.070, i / 4.0) * (1.0 - 0.30 * u)))
		fall.append(row)
	k.sheet("w.fall", fall, false, 1.0, true)
	k.pop()
	# the bowl, worn down on the side where it runs over; and across the path to the river
	var c := frame() * Vector3(-1.02, 0.0, -0.305)
	var e0 := dir(deg_to_rad(RIVER[0])) * RK
	var to := (Vector2(e0.x, e0.y) - V(c.x, c.z)).normalized()
	k.push(Transform3D(Basis(Vector3(to.x, 0, to.y), Vector3.UP, Vector3(-to.y, 0, to.x)), Vector3(c.x, 0, c.z)))      # (x toward the river)
	var prof := [V(0.30, 0.0), V(0.34, 0.10), V(0.26, 0.30), V(0.40, 0.52), V(0.62, 0.64), V(0.655, 0.70), V(0.655, 0.725), V(0.645, 0.738), V(0.615, 0.742), V(0.595, 0.735), V(0.575, 0.70), V(0.54, 0.66), V(0.30, 0.56), V(0.02, 0.54)]
	var rows: Array = []
	for q: Vector2 in prof:
		var row := PackedVector3Array()
		for j in 41:
			var a := TAU * j / 40.0
			var th := absf(wrapf(a, -PI, PI))
			row.append(Vector3(cos(a) * q.x, q.y - (0.050 * exp(-pow(th / 0.15, 2.0)) if q.y > 0.695 else 0.0), sin(a) * q.x))
		rows.append(row)
	k.sheet("m.hone", rows, true, -1.0)
	k.lathe("w.still", PackedVector2Array([V(0.585, 0.700), V(0.0, 0.700)]), 28)
	k.sol_cyl(Vector3.ZERO, 0.62, 0.74)
	var over: Array = []
	for q: Array in [[0.50, 0.7010], [0.60, 0.7005], [0.655, 0.690], [0.690, 0.640], [0.715, 0.45], [0.735, 0.20], [0.745, -0.05]]:
		var row := PackedVector3Array()
		for i in 5:
			row.append(Vector3(q[0], q[1], lerpf(-0.075, 0.075, i / 4.0) * (1.0 if float(q[1]) > 0.6 else 0.72)))
		over.append(row)
	k.sheet("w.fall", over, false, -1.0)
	k.pop()
	var a := V(c.x, c.z) + to * 0.60
	(load("res://longsong/ls_avenue.gd") as GDScript).call("rill", k, a, e0, 0.34, 0.0045)
	# through the kerb, and down
	var ai := deg_to_rad(RIVER[0])
	k.push(Transform3D(Basis(Vector3.UP, PI - ai), at3(R, ai, 0.0)))      # (+z toward the middle)
	k.quad("w.run", Vector3(-0.10, -0.040, -0.36), Vector3(0.10, -0.040, -0.36), Vector3(0.10, -0.040, 0.012), Vector3(-0.10, -0.040, 0.012), Vector3.UP)
	var yr := up(dir(ai) * (R - 0.02))
	var last: Array = []
	for j in 6:
		var u := j / 5.0
		var row := PackedVector3Array()
		for i in 5:
			row.append(Vector3(lerpf(-0.075, 0.075, i / 4.0) * (1.0 - 0.25 * u), lerpf(-0.040, yr + 0.004, u * u), 0.010 + 0.045 * sqrt(u)))
		last.append(row)
	k.sheet("w.fall", last, false, 1.0, true)
	k.pop()


# ------------------------------------------------------------------ the place before the bridge
static func head(z: Node3D, k: Kit) -> void:
	var Y := Land.SHELF
	var fr := Transform3D(Basis.IDENTITY, C) * frame()
	var L := 2.0 * float(Land.STAIR[2]) * float(Land.STAIR[3]) + float(Land.STAIR[4])
	var at := func(x: float, zz: float) -> Vector2:
		var p := fr * Vector3(x, 0, zz)
		return V(p.x, p.z)
	A._flags(k, -5.6, -271.0, 5.6, -262.0, Y)
	k.bx("w.rim", -5.6, Y - 0.35, -271.22, 5.6, Y + 0.004, -270.98, 0.03, "b")
	var h0: Vector2 = at.call(L, 0.0)
	var h1: Vector2 = at.call(L, Land.STAIR[5])
	var poly := PackedVector2Array([V(-5.6, -262.0), V(-9.75, -262.0), h1 + V(-0.1, 0.3), h1, h0, h0 + V(0.12, -0.30), V(-5.6, -271.0)])
	if Geometry2D.is_polygon_clockwise(poly):
		poly.reverse()
	k.flat("w.walk", poly, Y)
	for tri: Array in [[0, 1, 2], [0, 2, 5], [0, 5, 6]]:
		var p := PackedVector2Array()
		for j: int in tri:
			p.append([V(-5.6, -262.0), V(-9.75, -262.0), h1, h0, h0, h0 + V(0.12, -0.30), V(-5.6, -271.0)][j])
		k.sol_floor(p, Y)
	var Av := load("res://longsong/ls_avenue.gd") as GDScript
	var w1: Vector2 = at.call(L - 0.1, float(Land.STAIR[5]) + 0.09)
	var w0: Vector2 = at.call(L - 0.1, -0.09)
	Av.call("low", k, PackedVector2Array([V(-5.95, -262.05), V(-9.72, -262.05), w1]), -1.0, Y, 0.95, {"t": 0.46, "up": 1.15})
	Av.call("low", k, PackedVector2Array([w0, V(-5.75, -270.98)]), -1.0, Y, 0.95, {"t": 0.46, "up": 1.15})
	for q: Array in [[L - 0.13, float(Land.STAIR[5]) + 0.275], [L - 0.13, -0.275]]:
		var p: Vector2 = at.call(q[0], q[1])
		k.put(Av.call("_post", k), Transform3D(fr.basis, Vector3(p.x, Y, p.y)))
		k.sol_cyl(Vector3(p.x, Y, p.y), 0.36, 2.2)
	var fo: Vector2 = at.call(0.14, float(Land.STAIR[5]) + 0.275)
	k.put(Av.call("_post", k), Transform3D(fr.basis, Vector3(fo.x, C.y, fo.y)))
	k.sol_cyl(Vector3(fo.x, C.y, fo.y), 0.36, 2.2)
	# somebody is always waiting for somebody
	k.sb("w.rim", -9.05, Y, -262.62, -6.55, Y + 0.44, -262.18, 0.03, "b")
	# an old juniper, a mast by it, and flags over the head of the stair
	var tree := Vector3(-10.35, Y - 0.12, -272.2)
	k.put(Flora.juniper(k, 5, 5.2), Transform3D(Basis(Vector3.UP, 1.1), tree))
	k.sol_cyl(tree, 0.42, 3.0)
	var mast := Vector3(-9.15, Y, -270.7)
	k.tube("m.timb", PackedVector3Array([mast + Vector3(0, -0.4, 0), mast + Vector3(0.02, 3.0, 0.0), mast + Vector3(0.0, 6.4, 0.03)]), 0.055, 8, true)
	k.sol_cyl(mast, 0.14, 3.0)
	k.ball("m.gilt2", mast + Vector3(0, 6.45, 0.03), 0.075, 12)
	for q: Array in [[Vector3(-5.75, Y + 2.25, -262.1), 5.6, 0.55], [Vector3(-9.72, Y + 0.95, -262.05), 5.2, 0.45], [Vector3(-15.6, Y - 3.4, -276.6), 6.2, 0.5]]:
		P.flags(k, mast + Vector3(0, q[1], 0), q[0], q[2], {"w": 0.34, "h": 0.30, "gap": 0.48})
	var peg := Vector3(-15.6, Y - 3.4, -276.6)
	k.tube("m.timb", PackedVector3Array([peg + Vector3(0, -1.6, 0), peg + Vector3(0, 0.05, 0)]), 0.045, 6, true)
	# the pipe: out of the long pool, under the gate, along the bridge's west face and into the bank
	var pipe := PackedVector3Array()
	for j in 9:
		pipe.append(Vector3(-4.585, lerpf(-7.98, -8.06, j / 8.0), lerpf(-198.0, -254.0, j / 8.0)))
	pipe.append(Vector3(-4.70, -8.12, -257.0))
	pipe.append(Vector3(-5.6, -8.5, -259.4))
	k.tube("m.lead", pipe, 0.075, 8, true)
	for j in 12:
		var zz := -200.6 - 4.7 * j
		if absf(zz + 228.2) > 2.8:
			k.bx("m.iron", -4.68, -8.13, zz - 0.02, -4.28, -8.09, zz + 0.02, 0.0)
	_grass(z, k)


## long grass about the ring, and behind its bench
static func _grass(_z: Node3D, k: Kit) -> void:
	var foot := deg_to_rad(Land.STAIR[0])
	for j in 46:
		var a := TAU * (j + 0.6 * F.rnd(j, 611)) / 46.0
		if absf(wrapf(a - foot, -PI, PI)) < 0.24:
			continue
		var r := 15.0 + 2.6 * F.rnd(j, 612)
		var p := C + at3(r, a, 0.0)
		if Land.on_roads(p.x, p.z):
			continue
		p.y = Land.ground(p.x, p.z)
		k.put(Flora.grass(k, j % 4, 0.26, 26, "l.long", 52.0) if F.rnd(j, 613) > 0.45 else Flora.grass(k, j % 4), Transform3D(Basis(Vector3.UP, TAU * F.rnd(j, 614)), p))


# ------------------------------------------------------------------ what one walks on
static func solid(z: Node3D) -> void:
	var each := 0.25
	var half := 14.75
	var n := int(half * 2.0 / each) + 1
	var h := PackedFloat32Array()
	h.resize(n * n)
	for j in n:
		for i in n:
			var q := V(-half + each * i, -half + each * j)
			var r := q.length()
			var y := -90.0
			if r < 9.45:
				y = up(q)
			elif r < RK + 0.05:
				var a := atan2(q.x, -q.y)
				y = lerpf(up(q.normalized() * 9.45), kerb(a), smoothstep(9.45, R + 0.05, r))
			elif r < RP:
				y = 0.0
			elif r < 14.7:
				y = 0.46 if r < Land.ROADR + 0.1 else 0.44
				var e := Land.on_stair(C.x + q.x, C.z + q.y)
				if absf(e.y) < 2.3 and e.x > -0.45:
					y = -90.0 if e.x > 0.35 else 0.0
			h[j * n + i] = y
	var c := Land.sheet_shape(h, n, n, each)
	var b := StaticBody3D.new()
	b.name = "ValleyFloor"
	b.position = C
	b.add_child(c)
	z.add_child(b)


# ------------------------------------------------------------------ all of it
static func build(z: Node3D, k: Kit) -> void:
	var sh := Sheet.new()
	relief(sh)
	k.push(k.at(C))
	round_it(k)
	stones(k, sh)
	var s := sites()
	for i in s.size():      # the joints between the lands: a finger of brass
		var p := _land(i, s)
		for j in p.size():
			if int(p[j][1]) > i:
				inlay(k, "m.brass2", PackedVector2Array([p[j][0], p[(j + 1) % p.size()][0]]), 0.009, 0.004)
	water(k)
	stair(k)
	k.pop()
	head(z, k)
	solid(z)
	var mi := MeshInstance3D.new()
	mi.name = "Valley"
	mi.mesh = sh.mesh()
	mi.position = C
	mi.material_override = (z.get("mats") as Object).call("mat", "rd.land")
	mi.layers = z.call("layers")
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	z.add_child(mi)
	lamps(z)
	uses(z)
	z.set_meta("roads", [C + at3(12.0, deg_to_rad(Land.STAIR[0]) + 0.05, 0.1), 188.0])


static func lamps(z: Node3D) -> void:
	(z.get("host") as Node).call("with_day", "rd.lamp", "energy", 0.0, 1.7)
	var s := sites()
	for o in range(1, s.size()):
		if s[o][0] in LIT:
			var c: Vector2 = s[o][1]
			var to := -c.normalized() * 0.16
			var l: OmniLight3D = z.call("omni", C + Vector3(c.x + to.x, up(c) + 0.40, c.y + to.y), Color(1.0, 0.68, 0.36), 0.22, 2.2, {"att": 1.3, "shadow": false, "fog": 0.0, "nogi": true, "name": "Stone_" + str(s[o][0])})
			z.call("lit", l, "night", 0.0)
	var fr := Transform3D(Basis.IDENTITY, C) * frame()
	for q: Array in [[fr * Vector3(0.14, 1.72, float(Land.STAIR[5]) + 0.275), 1.3, 7.0], [fr * Vector3(12.2, 4.962 + 1.72, -0.95), 1.2, 6.5], [fr * Vector3(14.97, 6.208 + 1.72, float(Land.STAIR[5]) + 0.275), 1.3, 7.0]]:
		var l: OmniLight3D = z.call("omni", q[0], Color(1.0, 0.70, 0.40), q[1], q[2], {"att": 1.15, "shadow": false, "fog": 0.6, "nogi": true, "name": "Roads"})
		l.light_cull_mask |= 1      # (the grass beside them is the outside's)
		z.call("lit", l, "night", 0.0)


static func uses(z: Node3D) -> void:
	var host: Node = z.get("host")
	for o: Array in sites():
		var id: String = o[0]
		if id == "":
			continue
		var h := Valley.of(id)
		var c: Vector2 = o[1]
		var p := C + Vector3(c.x, up(c), c.y)
		var t := Valley.said(Valley.hours("", id))
		z.call("use", p + Vector3(0, 0.80, 0), "Take the road to " + str(h["name"]), func() -> void: host.call("travel", id),
			{"id": "road_" + id, "name": h["called"], "sub": "%s. %s on foot." % [h["called"], t.left(1).to_upper() + t.substr(1)], "reach": 1.9, "box": [p.x - 0.17, p.y, p.z - 0.17, p.x + 0.17, p.y + 1.0, p.z + 0.17],
			"when": func() -> bool: return (host.get("its_builders") as Dictionary).has("h_" + id)})
	var a := deg_to_rad(HOLLOW)
	var on := C + at3(11.45, a, 0.0)
	z.call("lean", on + Vector3(0, 0.9, 0), on + Vector3(0, 1.62, 0), C + Vector3(0, up(Vector2.ZERO) + 1.05, 0), "Stand in the two hollows", "They are for feet",
		"One over the other", "From here the white stone and the house stand one over the other, and are of a size.\n\nWhoever is about to go far is asked to look at both. It is said to help with the first of them.", {"id": "hollow", "plate": [on.x - 0.4, on.y + 0.007, on.z - 0.32, on.x + 0.4, on.z + 0.32], "reach": 2.0})


## a note's place, out of the disc's metres into the house's
static func placed(row: Dictionary) -> Dictionary:
	var o := {}
	for q: String in ["p", "toward"]:
		if row.has(q):
			o[q] = C + (row[q] as Vector3)
	if row.has("box"):
		var b: Array = row["box"]
		o["box"] = [C.x + float(b[0]), C.y + float(b[1]), C.z + float(b[2]), C.x + float(b[3]), C.y + float(b[4]), C.z + float(b[5])]
	return o


static func places() -> Array:
	var sweep: Array = []
	for q: Array in [[11.6, 200.0], [5.0, 30.0], [6.5, 250.0]]:
		var d := dir(deg_to_rad(q[1])) * float(q[0])
		sweep.append([C.x + d.x, C.y + (up(d) if float(q[0]) < R else 0.0), C.z + d.y, fmod(float(q[1]) + 150.0, 360.0)])
	var by: Array = []
	for o: Array in sites():
		if str(o[0]) == "":
			continue
		var c: Vector2 = o[1]
		var d := c + dir(deg_to_rad(125.0)).lerp(-c.normalized(), 0.5).normalized() * 0.62
		by.append([C.x + d.x, C.y + up(d), C.z + d.y, fposmod(rad_to_deg(atan2(c.x - d.x, -(c.y - d.y))), 360.0)])
	var sit: Array = []
	for j in 14:
		var a := 160.0 + 21.5 * j
		var d := dir(deg_to_rad(a)) * 13.34
		sit.append([C.x + d.x, C.y, C.z + d.y, fposmod(a + 180.0, 360.0)])
	return [
		{"id": "fro.sweep", "room": "fro.valley", "name": "sweeping the valley", "acts": ["WORK"], "work": "clean", "pose": "stand", "h": 0.0, "at": sweep},
		{"id": "fro.valley", "room": "fro.valley", "name": "by the stones of the valley", "acts": ["PILGRIM", "TALK"], "pose": "stand", "h": 0.0, "at": by},
		{"id": "fro.ring", "room": "fro.valley", "name": "the bench round the valley", "acts": ["REST", "PILGRIM", "TALK"], "pose": "sit", "h": 0.46, "at": sit},
		{"id": "fro.wait", "room": "fro.road", "name": "the seat before the bridge", "acts": ["REST", "WATCH"], "pose": "sit", "h": 0.44, "at": [[-8.4, Land.SHELF, -262.5, 0.0], [-7.2, Land.SHELF, -262.5, 0.0]]},
	]
