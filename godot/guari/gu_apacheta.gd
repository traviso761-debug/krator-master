extends Node3D
## The trails out of Guari's seat and the APACHETAS on their crests (settlements/guari/tools/bake_trails.py ->
## godot/data/guari/trails.json: the puna's foot and llama trails toward the capital's neighbours, least-cost walks over the
## baked ground; an apacheta where a trail tops a crest standing 18 m or more over it 1.2 km either side).
##   THE TRAILS     a trodden path a stride wide, bare earth faded at its edges, laid on the ground in 400 m pieces each
##                  drawn to 1.4 km (the ground's own rings carry it; no text, no markers)
##   THE APACHETAS  the travellers' cairns, each passer adding a stone: a heap 1.1-1.8 m high on a 0.8-1.3 m base, faceted
##                  stones of the block's own rock (the ground shader's lithology palette), big at the foot and small at the
##                  crown, an upright slab set in the top, loose stones and a flat offering stone at the foot on the
##                  trail's side; its base follows the slope; a cylinder collider (the walker walks round it)
## Every stone placed by core/rand's hashes (KRand) on the cairn's id, so a re-bake that keeps a cairn keeps its stones.

const KRand := preload("res://tests/rand/krand.gd")
const TRAILS := "res://data/guari/trails.json"
const SEED := 7130
const PATH_W := 0.9
const PATH_PIECE := 50       # samples (8 m each) a path piece
const PATH_SEEN := 1400.0
const CAIRN_SEEN := 1900.0
const LITHO := [Color(0.34, 0.38, 0.46), Color(0.80, 0.78, 0.73), Color(0.64, 0.33, 0.18), Color(0.58, 0.47, 0.35), Color(0.22, 0.22, 0.25)]

var ground: RefCounted = null
var trails: Array = []
var cairns: Array = []      # {id, trail, pos (Vector3: the base's centre on the ground), h, r, stones, heading}
var stats := {"trails": 0, "path_pieces": 0, "cairns": 0, "stones": 0, "build_ms": 0}
var stone_mat: StandardMaterial3D
var path_mat: StandardMaterial3D


func build(_scene: Node3D, p_ground: RefCounted) -> void:
	var t0 := Time.get_ticks_msec()
	ground = p_ground
	if not FileAccess.file_exists(TRAILS):
		return
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TRAILS))
	trails = doc.get("trails", [])
	_make_materials()
	for T_v: Variant in trails:
		_path(T_v as Dictionary)
	for C_v: Variant in (doc.get("apachetas", []) as Array):
		_cairn(C_v as Dictionary)
	stats["trails"] = trails.size()
	stats["cairns"] = cairns.size()
	stats["build_ms"] = Time.get_ticks_msec() - t0


func _tex(path: String) -> Texture2D:
	if not FileAccess.file_exists(path):
		return null
	var img := Image.new()
	if img.load_webp_from_buffer(FileAccess.get_file_as_bytes(path)) != OK:
		return null
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


func _make_materials() -> void:
	# the stones: the puna's ignimbrite, triplanar in the world (a stone's grain does not stretch), coloured by vertex (the
	# block's rock, each stone its own shade)
	stone_mat = StandardMaterial3D.new()
	stone_mat.vertex_color_use_as_albedo = true
	stone_mat.vertex_color_is_srgb = true
	stone_mat.albedo_texture = _tex("res://data/ground_layers/ehighlands/tex/layer_2_ignimbrite.albedo.webp")
	stone_mat.uv1_triplanar = true
	stone_mat.uv1_world_triplanar = true
	stone_mat.uv1_scale = Vector3(1.0, 1.0, 1.0) / 1.6
	stone_mat.roughness = 0.92
	# the path: the scree's bare earth, paler where feet wore it, faded to nothing at its edges
	path_mat = StandardMaterial3D.new()
	path_mat.vertex_color_use_as_albedo = true
	path_mat.vertex_color_is_srgb = true
	path_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	path_mat.albedo_texture = _tex("res://data/ground_layers/ehighlands/tex/layer_3_scree.albedo.webp")
	path_mat.uv1_triplanar = true
	path_mat.uv1_world_triplanar = true
	path_mat.uv1_scale = Vector3(1.0, 1.0, 1.0) / 2.2
	path_mat.roughness = 1.0
	path_mat.render_priority = -1


func _rock_colour(x: float, z: float) -> Color:
	var c: Vector3 = ground.call("clim_at", x, z)
	var u: float = c.z
	var k := 0 if u < 0.28 else (1 if u < 0.45 else (2 if u < 0.62 else (3 if u < 0.86 else 4)))
	return LITHO[k]


# ---------------------------------------------------------------------------------------------------------------------
# THE PATHS
# ---------------------------------------------------------------------------------------------------------------------

func _path(T: Dictionary) -> void:
	var P: Array = T["pts"]
	var root := Node3D.new()
	root.name = String(T["id"]).replace(".", "_")
	add_child(root)
	var k0 := 0
	while k0 < P.size() - 1:
		var k1 := mini(k0 + PATH_PIECE, P.size() - 1)
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var mid := Vector3.ZERO
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		var prev_c := Vector3.ZERO
		for k in range(k0, k1 + 1):
			var a: Array = P[maxi(k - 1, 0)]
			var b: Array = P[mini(k + 1, P.size() - 1)]
			var dir := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).normalized()
			var side := Vector3(-dir.y, 0.0, dir.x)
			# the path's width wanders a little (a hand either way), seeded on the trail and the step
			var w := PATH_W * (0.85 + 0.3 * KRand.unit(KRand.cell(SEED, String(T["id"]).hash() & 0xffff, k)))
			var x := float((P[k] as Array)[0])
			var z := float((P[k] as Array)[1])
			var c := Vector3(x, float(ground.call("height_at", x, z)) + 0.05, z)
			var l := c + side * w
			var r := c - side * w
			l.y = float(ground.call("height_at", l.x, l.z)) + 0.05
			r.y = float(ground.call("height_at", r.x, r.z)) + 0.05
			mid += c
			if k > k0:
				_quad(st, prev_l, prev_c, c, l, 0.0, 0.62)
				_quad(st, prev_c, prev_r, r, c, 0.62, 0.0)
			prev_l = l
			prev_r = r
			prev_c = c
		mid /= float(k1 - k0 + 1)
		var mi := MeshInstance3D.new()
		var m := st.commit()
		# the vertices are in the world; the piece's node at the origin, its range measured to its own box's centre
		mi.mesh = m
		mi.material_override = path_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.visibility_range_end = PATH_SEEN
		root.add_child(mi)
		stats["path_pieces"] = int(stats["path_pieces"]) + 1
		k0 = k1


## a strip quad (a b at the near end, c d at the far, CW seen from above, Vulkan's front face), alphas at its two long edges
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, al: float, ar: float) -> void:
	var earth := Color(0.74, 0.66, 0.54)
	var ca := Color(earth.r, earth.g, earth.b, al)
	var cb := Color(earth.r, earth.g, earth.b, ar)
	st.set_normal(Vector3.UP)
	for v: Array in [[a, ca], [b, cb], [c, cb], [a, ca], [c, cb], [d, ca]]:
		st.set_color(v[1])
		st.add_vertex(v[0])


# ---------------------------------------------------------------------------------------------------------------------
# THE CAIRNS
# ---------------------------------------------------------------------------------------------------------------------

func _cairn(C: Dictionary) -> void:
	var cid := String(C["id"])
	var hs := cid.hash() & 0x7fffffff
	var x := float(C["x"])
	var z := float(C["z"])
	# the cairn stands beside the trail, not on its tread: 1.6 m off to the trail's left
	var hd := float(C.get("heading", 0.0))
	x += cos(hd) * 1.6
	z -= sin(hd) * 1.6
	var g0: float = ground.call("height_at", x, z)
	var H := 1.1 + 0.7 * KRand.unit(KRand.cell(SEED + 1, hs, 0))
	var R := 0.8 + 0.5 * KRand.unit(KRand.cell(SEED + 1, hs, 1))
	var rock := _rock_colour(x, z)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	var q := 0
	# the heap, ring on ring: a ring's stones round its radius (the cone's at that height), its inside filled
	var y := 0.0
	while y < H * 0.86:
		var f := y / H
		var s := lerpf(0.36, 0.15, f)
		var rr := R * pow(1.0 - f, 0.85)
		var ring_r := rr
		while ring_r > 0.0:
			var cnt := maxi(1, int(floor(TAU * ring_r / (s * 0.92))))
			var a0 := KRand.unit(KRand.cell(SEED + 2, hs, q)) * TAU
			for k in range(cnt):
				var hq := KRand.cell(SEED + 3, hs, q * 64 + k)
				# a heap, not a stepped cone: each stone off its ring's line in, out, up and down, some big ones high
				var ang := a0 + TAU * float(k) / float(cnt) + (KRand.unit(hq) - 0.5) * 0.8
				var rj := ring_r + (KRand.unit(KRand.mix32(hq + 6)) - 0.5) * s * 0.7
				var sx := cos(ang) * rj
				var sz := sin(ang) * rj
				var s2 := s * (0.7 + 0.6 * KRand.unit(KRand.mix32(hq + 7)))
				var yj := (KRand.unit(KRand.mix32(hq + 8)) - 0.5) * s * 0.5
				# the foot follows the slope; the crown keeps level
				var gy: float = (float(ground.call("height_at", x + sx, z + sz)) - g0) * (1.0 - f)
				var sz3 := Vector3(s2 * (0.9 + 0.4 * KRand.unit(KRand.mix32(hq + 1))), s2 * (0.55 + 0.25 * KRand.unit(KRand.mix32(hq + 2))), s2 * (0.8 + 0.4 * KRand.unit(KRand.mix32(hq + 3))))
				var b := Basis(Vector3.UP, KRand.unit(KRand.mix32(hq + 4)) * TAU) * Basis(Vector3.RIGHT, (KRand.unit(KRand.mix32(hq + 5)) - 0.5) * 0.7)
				# a passer's stone from elsewhere now and then: another block's rock
				var rc := rock
				if KRand.unit(KRand.mix32(hq + 9)) < 0.22:
					rc = LITHO[int(KRand.unit(KRand.mix32(hq + 10)) * 4.99)]
				_stone(st, Vector3(sx, y + yj + gy + sz3.y * 0.45, sz), sz3, b, hq, _shade(rc, hq))
				n += 1
			ring_r -= s * 0.95
			q += 1
		y += s * 0.52
	# the crown: an upright slab set in the top
	var hs2 := KRand.cell(SEED + 4, hs, 0)
	var slab := Vector3(0.22, 0.42 + 0.2 * KRand.unit(hs2), 0.09)
	_stone(st, Vector3(0.0, H * 0.86 + slab.y * 0.35, 0.0), slab, Basis(Vector3.UP, hd + 0.3 * (KRand.unit(KRand.mix32(hs2 + 1)) - 0.5)), hs2, _shade(rock, hs2) * Color(0.92, 0.92, 0.92))
	n += 1
	# loose stones at the foot, and the flat offering stone on the trail's side
	for k in range(5 + int(KRand.unit(KRand.cell(SEED + 5, hs, 0)) * 6.0)):
		var hq2 := KRand.cell(SEED + 6, hs, k)
		var ang2 := KRand.unit(hq2) * TAU
		var rr2 := R + 0.15 + 0.6 * KRand.unit(KRand.mix32(hq2 + 1))
		var lx := cos(ang2) * rr2
		var lz := sin(ang2) * rr2
		var ls := 0.12 + 0.16 * KRand.unit(KRand.mix32(hq2 + 2))
		var lg: float = float(ground.call("height_at", x + lx, z + lz)) - g0
		_stone(st, Vector3(lx, lg + ls * 0.22, lz), Vector3(ls, ls * 0.6, ls * 0.85), Basis(Vector3.UP, ang2), hq2, _shade(rock, hq2))
		n += 1
	var ox := -cos(hd) * (R + 0.45)
	var oz := sin(hd) * (R + 0.45)
	var og: float = float(ground.call("height_at", x + ox, z + oz)) - g0
	_stone(st, Vector3(ox, og + 0.05, oz), Vector3(0.42, 0.10, 0.32), Basis(Vector3.UP, hd), hs + 17, _shade(rock, hs + 17) * Color(1.06, 1.04, 1.0))
	n += 1
	var mi := MeshInstance3D.new()
	mi.name = cid.replace(".", "_")
	mi.mesh = st.commit()
	mi.material_override = stone_mat
	mi.visibility_range_end = CAIRN_SEEN
	mi.position = Vector3(x, g0 - 0.06, z)
	add_child(mi)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = R * 0.85
	cyl.height = H
	cs.shape = cyl
	cs.position = Vector3(0.0, H * 0.5, 0.0)
	body.add_child(cs)
	mi.add_child(body)
	cairns.append({"id": cid, "trail": C["trail"], "pos": Vector3(x, g0, z), "crest": Vector3(float(C["x"]), float(C["y"]), float(C["z"])),
		"h": H, "r": R, "stones": n, "heading": hd, "node": mi})
	stats["stones"] = int(stats["stones"]) + n


## a stone's own shade of the rock: lighter or darker, a little warmer or cooler, now and then a lichen's orange or pale green
func _shade(rock: Color, h: int) -> Color:
	var v := 0.78 + 0.4 * KRand.unit(KRand.mix32(h + 31))
	var warm := (KRand.unit(KRand.mix32(h + 32)) - 0.5) * 0.08
	var c := Color(rock.r * v * (1.0 + warm), rock.g * v, rock.b * v * (1.0 - warm))
	var l := KRand.unit(KRand.mix32(h + 33))
	if l > 0.9:
		c = c.lerp(Color(0.78, 0.52, 0.16), 0.35)
	elif l > 0.82:
		c = c.lerp(Color(0.62, 0.68, 0.48), 0.3)
	return c


## a field stone (the owner, 2026-12-03: "apacheta super blocky"): a once-subdivided icosphere (42 corners, 80 faces) made
## lumpy by a few seeded swellings, cut by two or three seeded fracture planes softened at their edges (a stone broken off a
## block, worn on its corners), a flatter underside; smooth-shaded (normals from the shape, not the facets); scaled to `size`
## (full extents), turned by `b`, at `c`; wound CW outward (Vulkan's front face)
const ICO_V := [Vector3(-1, 1.618, 0), Vector3(1, 1.618, 0), Vector3(-1, -1.618, 0), Vector3(1, -1.618, 0),
	Vector3(0, -1, 1.618), Vector3(0, 1, 1.618), Vector3(0, -1, -1.618), Vector3(0, 1, -1.618),
	Vector3(1.618, 0, -1), Vector3(1.618, 0, 1), Vector3(-1.618, 0, -1), Vector3(-1.618, 0, 1)]
const ICO_F := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
	[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
static var _sph_v: Array[Vector3] = []
static var _sph_f: Array = []


static func _sphere() -> void:
	if not _sph_v.is_empty():
		return
	for v_v: Variant in ICO_V:
		_sph_v.append((v_v as Vector3).normalized())
	var mids := {}
	for F_v: Variant in ICO_F:
		var F: Array = F_v
		var m: Array[int] = []
		for e in range(3):
			var a: int = F[e]
			var b: int = F[(e + 1) % 3]
			var key := mini(a, b) * 64 + maxi(a, b)
			if not mids.has(key):
				mids[key] = _sph_v.size()
				_sph_v.append(((_sph_v[a] + _sph_v[b]) * 0.5).normalized())
			m.append(mids[key])
		_sph_f.append([F[0], m[0], m[2]])
		_sph_f.append([F[1], m[1], m[0]])
		_sph_f.append([F[2], m[2], m[1]])
		_sph_f.append([m[0], m[1], m[2]])


func _stone(st: SurfaceTool, c: Vector3, size: Vector3, b: Basis, h: int, col: Color) -> void:
	_sphere()
	# the stone's own shape: three swellings and two or three fracture planes, all seeded on h
	var bumps: Array = []
	for q in range(3):
		var d := Vector3(KRand.unit(KRand.mix32(h * 7 + q * 3)) - 0.5, KRand.unit(KRand.mix32(h * 7 + q * 3 + 1)) - 0.5, KRand.unit(KRand.mix32(h * 7 + q * 3 + 2)) - 0.5)
		bumps.append([d.normalized() if d.length() > 1e-3 else Vector3.UP, 0.10 + 0.16 * KRand.unit(KRand.mix32(h * 11 + q))])
	var cuts: Array = []
	for q in range(2 + int(KRand.unit(KRand.mix32(h * 5 + 1)) * 1.99)):
		var d2 := Vector3(KRand.unit(KRand.mix32(h * 17 + q * 3)) - 0.5, (KRand.unit(KRand.mix32(h * 17 + q * 3 + 1)) - 0.5) * 0.6, KRand.unit(KRand.mix32(h * 17 + q * 3 + 2)) - 0.5)
		cuts.append([d2.normalized() if d2.length() > 1e-3 else Vector3.RIGHT, 0.62 + 0.22 * KRand.unit(KRand.mix32(h * 19 + q))])
	var P: Array[Vector3] = []
	P.resize(_sph_v.size())
	for i in range(_sph_v.size()):
		var p: Vector3 = _sph_v[i]
		var r := 1.0
		for bm: Array in bumps:
			var t := maxf(0.0, p.dot(bm[0]))
			r += float(bm[1]) * t * t
		var q3 := p * r
		# the fractures: past a plane the stone is cut back to it, the cut's edge rounded (a soft minimum over 0.12)
		for ct: Array in cuts:
			var n: Vector3 = ct[0]
			var lim: float = ct[1]
			var dd := q3.dot(n)
			if dd > lim - 0.12:
				var excess := dd - (lim - 0.12)
				var soft := 0.12 * (1.0 - exp(-excess / 0.12))
				q3 -= n * (excess - soft)
		if q3.y < -0.25:
			q3.y = -0.25 + (q3.y + 0.25) * 0.5   # a flatter underside (a stone lies on its broad face)
		P[i] = c + b * (Vector3(q3.x * size.x, q3.y * size.y, q3.z * size.z) * 0.5)
	# smooth normals: each corner's faces averaged
	var NV: Array[Vector3] = []
	NV.resize(P.size())
	for i in range(NV.size()):
		NV[i] = Vector3.ZERO
	var tris: Array = []
	for F_v: Variant in _sph_f:
		var F: Array = F_v
		var ia: int = F[0]
		var ib: int = F[1]
		var ic: int = F[2]
		var nrm := (P[ib] - P[ia]).cross(P[ic] - P[ia])
		if nrm.dot((P[ia] + P[ib] + P[ic]) / 3.0 - c) > 0.0:
			var t2 := ib
			ib = ic
			ic = t2
			nrm = -nrm
		tris.append([ia, ib, ic])
		NV[ia] -= nrm
		NV[ib] -= nrm
		NV[ic] -= nrm
	st.set_color(col)
	for T_v: Variant in tris:
		var T: Array = T_v
		for vi: int in T:
			st.set_normal(NV[vi].normalized())
			st.add_vertex(P[vi])
