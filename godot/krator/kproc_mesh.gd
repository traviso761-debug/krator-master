class_name KProcMesh
extends RefCounted
## A procedural mesh builder for props drawn in GDScript (no imported model): triangles collected by material key and each
## wound clockwise round its normal (Godot 4, Vulkan: a front face has ((b - a) x (c - a)) . n < 0), whatever order the
## caller gives. Normals come from the shape (a lathe's or a sweep's grid), so a curved part is smooth and a repeated
## profile point makes a hard edge. From KAncientLauncher (krator/combat), shared with the item models (krator/items).
##   var m := KProcMesh.new()
##   m.lathe("white", [Vector2(r, z), ...], 32, xf)   a profile turned about Z (superellipse sections if asked)
##   m.ring(...), m.sphere(...), m.sweep(...), m.band(...), m.box(...)
##   var mi := m.finish("Body", func(key): return my_material(key))
##   KProcMesh.tex("cloth.linen.sea", "albedo")        a map of the material library (core/materials/library), or null
##   KProcMesh.lib_mat("cloth.linen.sea", 0.3, "e8e2d4") a triplanar 1:1-metre PBR material on a library set (cached)

static var _tex_cache := {}
static var _tex_mx := Mutex.new()      # the towns' workers read the library's maps too
static var _lib_cache := {}

var sts := {}


func _st(key: String) -> SurfaceTool:
	if not sts.has(key):
		var s := SurfaceTool.new()
		s.begin(Mesh.PRIMITIVE_TRIANGLES)
		sts[key] = s
	return sts[key]

func tri(key: String, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	var cr := (b - a).cross(c - a)
	if cr.length_squared() < 1e-14:
		return
	var s := _st(key)
	if cr.dot(na + nb + nc) > 0.0:
		s.set_normal(na)
		s.add_vertex(a)
		s.set_normal(nc)
		s.add_vertex(c)
		s.set_normal(nb)
		s.add_vertex(b)
	else:
		s.set_normal(na)
		s.add_vertex(a)
		s.set_normal(nb)
		s.add_vertex(b)
		s.set_normal(nc)
		s.add_vertex(c)

## a surface from rows of points (each row a loop round the axis); normals from the grid, flipped by `sgn`.
## A row repeated marks a hard edge: each copy takes its normal from its own side.
func grid(key: String, rows: Array, wrap_rows: bool, sgn: float) -> void:
	var nr := rows.size()
	var m: int = (rows[0] as PackedVector3Array).size()
	var nrm: Array = []
	for i in nr:
		var row: PackedVector3Array = rows[i]
		var out := PackedVector3Array()
		out.resize(m)
		var ip := (i - 1 + nr) % nr if wrap_rows else maxi(i - 1, 0)
		var inx := (i + 1) % nr if wrap_rows else mini(i + 1, nr - 1)
		if _same(rows[i], rows[inx]):
			inx = i
		if _same(rows[i], rows[ip]):
			ip = i
		for j in m:
			var dt := row[(j + 1) % m] - row[(j - 1 + m) % m]
			var ds := (rows[inx] as PackedVector3Array)[j] - (rows[ip] as PackedVector3Array)[j]
			out[j] = (dt.cross(ds) * sgn).normalized()
		nrm.append(out)
	# a pole (a row shrunk to a point) takes the mean of its neighbour row's normals
	for i in nr:
		var row: PackedVector3Array = rows[i]
		if row[0].distance_to(row[m / 2]) > 1e-6:
			continue
		var nb := i + 1 if i + 1 < nr and (rows[i + 1] as PackedVector3Array)[0].distance_to((rows[i + 1] as PackedVector3Array)[m / 2]) > 1e-6 else i - 1
		if nb < 0 or nb >= nr:
			continue
		var acc := Vector3.ZERO
		for v: Vector3 in nrm[nb]:
			acc += v
		var o := PackedVector3Array()
		o.resize(m)
		o.fill(acc.normalized())
		nrm[i] = o
	var last := nr if wrap_rows else nr - 1
	for i in last:
		var i2 := (i + 1) % nr
		var r0: PackedVector3Array = rows[i]
		var r1: PackedVector3Array = rows[i2]
		var n0: PackedVector3Array = nrm[i]
		var n1: PackedVector3Array = nrm[i2]
		if _same(r0, r1):
			continue
		for j in m:
			var j2 := (j + 1) % m
			tri(key, r0[j], r1[j], r1[j2], n0[j], n1[j], n1[j2])
			tri(key, r0[j], r1[j2], r0[j2], n0[j], n1[j2], n0[j2])

func _same(a: PackedVector3Array, b: PackedVector3Array) -> bool:
	return a[0].distance_to(b[0]) < 1e-7 and a[a.size() / 2].distance_to(b[b.size() / 2]) < 1e-7

## a profile of (r, z) turned about Z on a superellipse section (half-widths r * ex, r * ey, exponent n), then
## placed by xf. Trace a solid's outside toward +z (its inside, if hollow, back toward -z); `closed` joins the last
## point to the first
func lathe(key: String, prof: Array, seg: int, xf: Transform3D, ex: float = 1.0, ey: float = 1.0, n: float = 2.0, closed: bool = false) -> void:
	var rows: Array = []
	for p: Vector2 in prof:
		var row := PackedVector3Array()
		for j in seg:
			var th := TAU * float(j) / float(seg)
			var c := cos(th)
			var s := sin(th)
			var x := signf(c) * pow(absf(c), 2.0 / n) * p.x * ex
			var y := signf(s) * pow(absf(s), 2.0 / n) * p.x * ey
			row.append(xf * Vector3(x, y, p.y))
		rows.append(row)
	if closed and not _same(rows[0], rows[rows.size() - 1]):
		grid(key, rows, true, 1.0)
	else:
		grid(key, rows, false, 1.0)

## a band round Z from z0 to z1, r0 inside, r1 out (r0 = 0: a solid disc)
func ring(key: String, r0: float, r1: float, z0: float, z1: float, seg: int, xf: Transform3D, ex: float = 1.0, ey: float = 1.0, n: float = 2.0) -> void:
	if r0 <= 0.0:
		lathe(key, [Vector2(0.0, z0), Vector2(r1, z0), Vector2(r1, z0), Vector2(r1, z1), Vector2(r1, z1), Vector2(0.0, z1)], seg, xf, ex, ey, n, false)
	else:
		lathe(key, [Vector2(r0, z0), Vector2(r1, z0), Vector2(r1, z0), Vector2(r1, z1), Vector2(r1, z1), Vector2(r0, z1), Vector2(r0, z1), Vector2(r0, z0)], seg, xf, ex, ey, n, true)

func sphere(key: String, r: float, at: Vector3, seg: int, sc: Vector3 = Vector3.ONE) -> void:
	var prof: Array = []
	var k := seg / 2
	for i in k + 1:
		var a := PI * float(i) / float(k)
		prof.append(Vector2(r * sin(a), -r * cos(a) * sc.z))
	lathe(key, prof, seg, Transform3D(Basis.from_scale(Vector3(sc.x, sc.y, 1.0)), at), 1.0, 1.0, 2.0, false)

## a tube along a path of points, radius per point (its ends left open: bury them)
func sweep(key: String, pts: Array, rad: Array, seg: int) -> void:
	var rows: Array = []
	var nv := Vector3.ZERO
	var tan0 := ((pts[1] as Vector3) - (pts[0] as Vector3)).normalized()
	nv = (Vector3.UP if absf(tan0.y) < 0.9 else Vector3.RIGHT).cross(tan0).normalized()
	for i in pts.size():
		var a: Vector3 = pts[maxi(i - 1, 0)]
		var b: Vector3 = pts[mini(i + 1, pts.size() - 1)]
		var t := (b - a).normalized()
		nv = (nv - t * nv.dot(t)).normalized()
		var bv := t.cross(nv)
		var row := PackedVector3Array()
		for j in seg:
			var th := TAU * float(j) / float(seg)
			row.append((pts[i] as Vector3) + (nv * cos(th) + bv * sin(th)) * float(rad[i]))
		rows.append(row)
	# outward: test one vertex against its ring's centre
	var r0: PackedVector3Array = rows[0]
	var r1: PackedVector3Array = rows[1]
	var test := (r0[1] - r0[r0.size() - 1]).cross(r1[0] - r0[0])
	grid(key, rows, false, 1.0 if test.dot(r0[0] - (pts[0] as Vector3)) > 0.0 else -1.0)

## a box of `size` placed by xf
func box(key: String, size: Vector3, xf: Transform3D) -> void:
	var h := size * 0.5
	var faces := [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)],
		[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)],
	]
	for f: Array in faces:
		var nn: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var c := nn * h
		var hu := u * h
		var hv := v * h
		var p := [c - hu - hv, c + hu - hv, c + hu + hv, c - hu + hv]
		var wn := (xf.basis * nn).normalized()
		var q: Array = []
		for pp: Vector3 in p:
			q.append(xf * pp)
		tri(key, q[0], q[1], q[2], wn, wn, wn)
		tri(key, q[0], q[2], q[3], wn, wn, wn)

## the mesh, one surface per key, each with mat_fn.call(key)
func finish(nm: String, mat_fn: Callable) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	var keys := sts.keys()
	keys.sort()
	for k: String in keys:
		(sts[k] as SurfaceTool).commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, mat_fn.call(k))
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	return mi


## a flat band (a belt, a strip of cloth) along a path: an elliptical section half_w wide across `ups[i]` (made square to
## the path) and half_t thick (each a float, or an Array per point: taper both to 0 at an end to close it). closed: the
## path is a loop (its last point joins its first)
func band(key: String, pts: Array, ups: Array, half_w: Variant, half_t: Variant, seg: int = 12, closed: bool = false) -> void:
	var rows: Array = []
	var n := pts.size()
	for i in n:
		var a: Vector3 = pts[(i - 1 + n) % n] if closed else pts[maxi(i - 1, 0)]
		var b: Vector3 = pts[(i + 1) % n] if closed else pts[mini(i + 1, n - 1)]
		var t := (b - a).normalized()
		var w: Vector3 = ups[i] if ups.size() > i else ups[0]
		w = (w - t * w.dot(t)).normalized()
		var nn := t.cross(w)
		var hw := float(half_w[i]) if half_w is Array else float(half_w)
		var ht := float(half_t[i]) if half_t is Array else float(half_t)
		var row := PackedVector3Array()
		for j in seg:
			var th := TAU * float(j) / float(seg)
			row.append((pts[i] as Vector3) + w * cos(th) * hw + nn * sin(th) * ht)
		rows.append(row)
	# outward: a ring whose section is not a point, tested against its own centre
	var k := 0
	while k < n - 1 and (rows[k] as PackedVector3Array)[0].distance_to((rows[k] as PackedVector3Array)[seg / 4]) < 1e-6:
		k += 1
	var r0: PackedVector3Array = rows[k]
	var r1: PackedVector3Array = rows[(k + 1) % n]
	var test := (r0[1] - r0[r0.size() - 1]).cross(r1[0] - r0[0])
	grid(key, rows, closed, 1.0 if test.dot(r0[0] - (pts[k] as Vector3)) > 0.0 else -1.0)


## a triplanar PBR material on a library set: tile metres a repeat, tint an sRGB hex multiplied over the map (linear
## for AgX), metallic, roughness (times the map), normal strength, and how many pixels of its maps to use (tex()).
## Without the images: the tint alone. Cached by its args
static func lib_mat(lib: String, tile: float, tint: String = "ffffff", metal: float = 0.0, rough: float = 1.0, nscale: float = 0.6, px: int = 0) -> StandardMaterial3D:
	var key := "%s|%s|%s|%s|%s|%s|%s" % [lib, tile, tint, metal, rough, nscale, px]
	if _lib_cache.has(key):
		return _lib_cache[key]
	var sm := StandardMaterial3D.new()
	sm.resource_name = lib
	var col := Color.html(tint).srgb_to_linear()
	sm.metallic = metal
	sm.roughness = rough
	var alb := tex(lib, "albedo", px)
	if alb != null:
		sm.albedo_texture = alb
		sm.albedo_color = col
		var nt := tex(lib, "normal", px)
		if nt != null:
			sm.normal_enabled = true
			sm.normal_texture = nt
			sm.normal_scale = nscale
		var rt := tex(lib, "roughness", px)
		if rt != null:
			sm.roughness_texture = rt
			sm.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		sm.uv1_triplanar = true
		sm.uv1_world_triplanar = false
		sm.uv1_scale = Vector3.ONE / tile
		sm.uv1_triplanar_sharpness = 4.0
	else:
		sm.albedo_color = col
		sm.roughness = clampf(rough * 0.7, 0.0, 1.0)
	_lib_cache[key] = sm
	return sm


## a map of a library set (albedo | normal | roughness), or null where the image is missing or an LFS pointer. `px`: made no
## larger than so many pixels a side (0: as it is), for what is thin or small: a rope takes a sixteenth of the memory at 256
static func tex(lib: String, kind: String, px: int = 0) -> Texture2D:
	var k := "%s/%s@%d" % [lib, kind, px]
	_tex_mx.lock()
	var had := _tex_cache.has(k)
	var got: Texture2D = _tex_cache.get(k)
	_tex_mx.unlock()
	if had:
		return got
	var t: Texture2D = null
	var dir := ProjectSettings.globalize_path("res://").path_join("../core/materials/library/" + lib)
	var pack_on := KratorKmat.vram_mode() != "none" and OS.get_environment("KRATOR_GLB_VRAM_PACK") != "0"
	var role := "normal" if kind == "normal" else ("data" if kind == "roughness" else "albedo")
	for ext: String in [".jpg", ".png"]:
		var p := dir.path_join(kind + ext)
		if not FileAccess.file_exists(p):
			continue
		var f := FileAccess.open(p, FileAccess.READ)
		var big := f != null and f.get_length() > 2048
		if f != null:
			f.close()
		if not big:
			continue
		if pack_on:
			t = KratorCook.texture_file(p, role)
			if t != null:
				break
		var img := Image.load_from_file(p)
		if img == null or img.is_empty():
			continue
		if kind == "normal":
			img.convert(Image.FORMAT_RGB8)
		if px > 0 and img.get_width() > px:
			img.resize(px, px, Image.INTERPOLATE_LANCZOS)
		img.generate_mipmaps()
		t = ImageTexture.create_from_image(img)
		break
	_tex_mx.lock()
	if _tex_cache.has(k):
		t = _tex_cache[k]      # another thread read it meanwhile: one texture for all
	else:
		_tex_cache[k] = t
	_tex_mx.unlock()
	return t
