extends RefCounted
## A torn shell on a grid: plate and ribs over (nu x nv) cells of any surface, kept only where they still hold on to something.
## One flood through the kept plates and ribs from the anchored grid points drops every floating piece, so nothing hangs in the air.

var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var kept := 0
var dropped := 0


## o: nu, nv; pos(i, j) -> Vector3; gone(i, j) -> float (0 whole, 1 gone); anchor(p, i, j) -> bool;
##    skin (keep plate where gone < this), rib (keep a rib where gone < this), ru / rv (a rib along v at each ru-th i; along u at each rv-th j; 0 none),
##    wu / wv (their widths), mu / mv (which ribs are major: every mu-th i, mv-th j), mw (major width), truss (inner chord offset of the major ru ribs, m; 0 none),
##    centre(i, j) -> Vector3 (which way is in, for the truss), wrap (v closes), soil(i, j) -> float, skin_ok(i, j) -> bool
func build(o: Dictionary) -> Dictionary:
	var nu: int = o.nu
	var nv: int = o.nv
	var wrap: bool = o.get("wrap", false)
	var w := nv + 1
	var pts := PackedVector3Array()
	var g := PackedFloat32Array()
	pts.resize((nu + 1) * w)
	g.resize((nu + 1) * w)
	for i in nu + 1:
		for j in w:
			var jj := j % nv if wrap else j
			pts[i * w + j] = o.pos.call(i, jj)
			g[i * w + j] = o.gone.call(i, jj)
	var skin: float = o.get("skin", 0.5)
	var rib: float = o.get("rib", 0.8)
	var ru: int = o.get("ru", 0)
	var rv: int = o.get("rv", 0)
	var mu: int = o.get("mu", 0)
	var mv: int = o.get("mv", 0)
	var link := {}                                                              # point -> the points it is joined to
	var plates := PackedInt32Array()
	var ribs: Array[Vector4i] = []                                              # a, b, major, along v (1) or u (0)
	for i in nu + 1:
		for j in w:
			var a := i * w + j
			if i < nu and j < nv:
				var m := (g[a] + g[a + 1] + g[a + w] + g[a + w + 1]) * 0.25
				if m < skin and (not o.has("skin_ok") or o.skin_ok.call(i, j)):
					plates.append(a)
					_join(link, a, a + 1)
					_join(link, a + 1, a + w + 1)
					_join(link, a + w + 1, a + w)
			if ru > 0 and i % ru == 0 and j < nv:
				var big := mu > 0 and i % mu == 0
				if (g[a] + g[a + 1]) * 0.5 < rib + (0.12 if big else 0.0):
					ribs.append(Vector4i(a, a + 1, 1 if big else 0, 1))
					_join(link, a, a + 1)
			if rv > 0 and j % rv == 0 and i < nu and not (wrap and j == nv):
				var big := mv > 0 and j % mv == 0
				if (g[a] + g[a + w]) * 0.5 < rib + (0.08 if big else 0.0):
					ribs.append(Vector4i(a, a + w, 1 if big else 0, 0))
					_join(link, a, a + w)
	var held := {}
	var q := PackedInt32Array()
	for a in link:
		if o.anchor.call(pts[a], a / w, a % w):
			held[a] = true
			q.append(a)
	while not q.is_empty():
		var a := q[q.size() - 1]
		q.remove_at(q.size() - 1)
		var near: Array = link.get(a, [])
		if wrap and a % w == 0:
			near = near + [a + nv]
		elif wrap and a % w == nv:
			near = near + [a - nv]
		for b in near:
			if not held.has(b):
				held[b] = true
				q.append(b)
	var up := {}
	for a in plates:
		if not held.has(a):
			dropped += 1
			continue
		kept += 1
		up[a] = true
		var soil: float = o.soil.call(a / w, a % w) if o.has("soil") else 0.0
		quad(pts[a], pts[a + w], pts[a + w + 1], pts[a + 1], Color(1.0 if soil < 0.5 else 0.0, soil, 0))
	var wu: float = o.get("wu", 10.0)
	var wv: float = o.get("wv", 10.0)
	var mw: float = o.get("mw", wu * 2.0)
	var tr: float = o.get("truss", 0.0)
	for e in ribs:
		if not held.has(e.x):
			dropped += 1
			continue
		kept += 1
		var a := pts[e.x]
		var b := pts[e.y]
		var over := (b - a) * 0.04
		var wd: float = mw if e.z == 1 else (wu if e.w == 1 else wv)
		if tr > 0.0 and e.z == 1 and e.w == 1:                                  # two chords and their lacing
			var ca: Vector3 = o.centre.call(e.x / w, e.x % w)
			var a2 := a + (ca - a).normalized() * tr
			var b2 := b + (ca - b).normalized() * tr
			beam(a - over, b + over, wd * 0.42)
			beam(a2 - over, b2 + over, wd * 0.42)
			beam(a, a2, wd * 0.2)
			if e.x % 2 == 0:
				beam(a, b2, wd * 0.2)
			else:
				beam(a2, b, wd * 0.2)
		else:
			beam(a - over, b + over, wd)
	return {"pts": pts, "w": w, "up": up, "held": held}


func _join(link: Dictionary, a: int, b: int) -> void:
	if not link.has(a):
		link[a] = []
	if not link.has(b):
		link[b] = []
	link[a].append(b)
	link[b].append(a)


func quad(a: Vector3, b: Vector3, d: Vector3, e: Vector3, col := Color(0, 0, 0)) -> void:
	var m := (d - a).cross(b - a).normalized()
	for p in [a, b, d, a, d, e]:
		v.append(p)
		n.append(m)
		c.append(col)


func beam(a: Vector3, b: Vector3, w: float, col := Color(0, 0, 0), h := 0.0) -> void:
	var f := (b - a).normalized()
	var s := (Vector3.UP if absf(f.y) < 0.95 else Vector3.RIGHT).cross(f).normalized() * w * 0.5
	var t := f.cross(s).normalized() * (h if h > 0.0 else w) * 0.5
	var r := [s + t, t - s, -s - t, s - t]
	for i in 4:
		quad(a + r[i], b + r[i], b + r[(i + 1) % 4], a + r[(i + 1) % 4], col)
	quad(a + r[0], a + r[1], a + r[2], a + r[3], col)
	quad(b + r[3], b + r[2], b + r[1], b + r[0], col)


func mesh() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
