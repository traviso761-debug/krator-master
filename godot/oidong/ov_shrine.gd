extends RefCounted
## The valley's wayside shrines (godot/oidong.gd), Godot-native: a CHORTEN of whitewashed stone on a stepped plinth (the
## plinth, the throne, the four steps, the vase, the harmika, the spire of thirteen rings under a gilt finial) and its
## PRAYER FLAGS, lines of five colours in their order (blue, white, red, green, yellow) run from the harmika to poles set
## round it, each line a catenary, each flag hung by its top edge and rippling (oidong/ov_flags.gdshader, the shader
## library's flag hook). The owner's references (2026-12-01): stone chortens with flag lines over a cloud sea, a gilt
## pagoda spire. A STAND-IN for the Order's own architecture, which is not a kit yet (openworld/oidong-highrift/KNOWN_ISSUES.md):
## plain primitives, the valley's rock under the whitewash. No text and no script on it (godot/CLAUDE.md: no English in the world).
## Every flag line is tied at both ends to something drawn (the harmika's ring, a pole's head); a pole stands on the ground
## under it (the caller's height function). Colliders are volumes (a box a step, a cylinder for the vase), never a trimesh.

const FLAGS := preload("res://oidong/ov_flags.gdshader")
## linear albedo (sRGB values converted: the scene is AgX)
const WHITEWASH := Color(0.78, 0.76, 0.70)
const STONE := Color(0.20, 0.19, 0.175)
const GILT := Color(0.83, 0.52, 0.12)
const SAFFRON := Color(0.91, 0.56, 0.12)      # the Order's saffron (the owner, 2026-12-01: "Order bldgs get saffron trim"); sRGB, as ov_village.gd SAFFRON is in linear
const WOOD := Color(0.13, 0.085, 0.05)
const FLAG_COLOURS := [Color(0.03, 0.13, 0.52), Color(0.86, 0.86, 0.82), Color(0.60, 0.035, 0.03), Color(0.04, 0.30, 0.09), Color(0.85, 0.60, 0.04)]


static func _mat(c: Color, rough: float, metal: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


static func _box(parent: Node3D, body: StaticBody3D, w: float, h: float, y: float, mat: Material) -> float:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, w)
	mi.mesh = bm
	mi.material_override = mat
	mi.position = Vector3(0, y + h * 0.5, 0)
	parent.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(w, h, w)
	cs.shape = sh
	cs.position = mi.position
	body.add_child(cs)
	return y + h


static func _cyl(parent: Node3D, r_top: float, r_bot: float, h: float, y: float, mat: Material, sides: int = 24) -> float:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = sides
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = Vector3(0, y + h * 0.5, 0)
	parent.add_child(mi)
	return y + h


## a chorten `scale` times the common size (about 6.4 m to its finial); returns the node, its meta "tie" the height of the
## harmika's ring (where the flag lines tie) and "height" the whole
static func chorten(scale: float = 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Chorten"
	var body := StaticBody3D.new()
	body.name = "ChortenBody"
	root.add_child(body)
	var stone := _mat(STONE, 0.92)
	var white := _mat(WHITEWASH, 0.86)
	var gilt := _mat(GILT, 0.34, 0.75)
	var ochre := _mat(SAFFRON, 0.8)
	var s := scale
	var y := -0.5 * s                      # the plinth's foot is in the ground: a slope does not show under it
	y = _box(root, body, 4.4 * s, 0.95 * s, y, stone)
	y = _box(root, body, 3.8 * s, 0.40 * s, y, stone)
	y = _box(root, body, 3.2 * s, 0.40 * s, y, stone)
	# the throne, a band of saffron under its cornice
	y = _box(root, body, 2.7 * s, 0.95 * s, y, white)
	y = _box(root, body, 2.82 * s, 0.14 * s, y, ochre)
	y = _box(root, body, 2.96 * s, 0.12 * s, y, white)
	# the four steps
	for w: float in [2.5, 2.2, 1.9, 1.6]:
		y = _box(root, body, w * s, 0.20 * s, y, white)
	# the vase: wider at its shoulder than its foot, and its rounded shoulder
	var y_vase := y
	y = _cyl(root, 1.08 * s, 0.74 * s, 1.15 * s, y, white)
	y = _cyl(root, 0.62 * s, 1.08 * s, 0.34 * s, y, white)
	var cs := CollisionShape3D.new()
	var csh := CylinderShape3D.new()
	csh.radius = 1.08 * s
	csh.height = y - y_vase
	cs.shape = csh
	cs.position = Vector3(0, (y + y_vase) * 0.5, 0)
	body.add_child(cs)
	# the harmika and the ring the lines tie to
	y = _box(root, body, 0.72 * s, 0.34 * s, y, white)
	var tie := y - 0.06 * s
	y = _box(root, body, 0.86 * s, 0.08 * s, y, ochre)
	# the spire: thirteen rings narrowing, then the parasol, the moon and the sun
	for k in range(13):
		var r := lerpf(0.36, 0.11, float(k) / 12.0) * s
		y = _cyl(root, r * 0.9, r, 0.105 * s, y, gilt, 16)
	y = _cyl(root, 0.26 * s, 0.05 * s, 0.07 * s, y, gilt, 16)
	y = _cyl(root, 0.03 * s, 0.26 * s, 0.10 * s, y, gilt, 16)
	var fin := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.11 * s
	sm.height = 0.22 * s
	fin.mesh = sm
	fin.material_override = gilt
	fin.position = Vector3(0, y + 0.10 * s, 0)
	root.add_child(fin)
	root.set_meta("tie", tie)
	root.set_meta("height", y + 0.21 * s)
	return root


## a pole of `h` metres on the ground at p (its foot 0.4 m in the ground); returns its head
static func pole(parent: Node3D, p: Vector3, h: float) -> Vector3:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.035
	cm.bottom_radius = 0.055
	cm.height = h + 0.4
	cm.radial_segments = 8
	mi.mesh = cm
	mi.material_override = _mat(WOOD, 0.9)
	mi.position = p + Vector3(0, (h + 0.4) * 0.5 - 0.4, 0)
	mi.name = "FlagPole"
	parent.add_child(mi)
	return p + Vector3(0, h, 0)


## a line of flags from a to b (both world points on drawn things): a cord in a catenary sagging `sag` of its span, and a flag
## every 0.44 m hung by its top edge, the five colours in their order. Returns the node (meta "flags": how many)
static func flag_line(a: Vector3, b: Vector3, sag: float = 0.07) -> MeshInstance3D:
	var span := a.distance_to(b)
	var flat := Vector3(b.x - a.x, 0.0, b.z - a.z)
	var along := flat.normalized() if flat.length() > 0.01 else Vector3.RIGHT
	var across := Vector3(-along.z, 0.0, along.x)
	var n := maxi(int(span / 0.44), 2)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var I := PackedInt32Array()
	# the cord's point at t: the straight line less the sag (a parabola: a light cord's catenary)
	var at := func(t: float) -> Vector3:
		return a.lerp(b, t) - Vector3(0.0, 4.0 * sag * span * t * (1.0 - t), 0.0)
	var fw := 0.30
	var fh := 0.34
	var flags := 0
	for k in range(n):
		var t0 := (float(k) + 0.14) / float(n)
		var t1 := t0 + fw / span
		if t1 > 0.985 or t0 < 0.015:
			continue
		var p0: Vector3 = at.call(t0)
		var p1: Vector3 = at.call(t1)
		var col: Color = FLAG_COLOURS[k % 5]
		var base := V.size()
		for q: Array in [[p0, 0.0], [p1, 0.0], [p1 - Vector3(0, fh, 0), 1.0], [p0 - Vector3(0, fh, 0), 1.0]]:
			V.append(q[0])
			N.append(across)
			C.append(col)
			UV.append(Vector2(0.0, q[1]))
			UV2.append(Vector2(float(k), fh))
		I.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
		flags += 1
	# the cord itself: a thin dark ribbon along the catenary (its normal up, so it is seen from the side and from under)
	var seg := 24
	for k in range(seg + 1):
		var p: Vector3 = at.call(float(k) / float(seg))
		var base := V.size()
		V.append(p + Vector3(0, 0.008, 0))
		V.append(p - Vector3(0, 0.008, 0))
		for _q in range(2):
			N.append(across)
			C.append(Color(0.05, 0.04, 0.035))
			UV.append(Vector2(0.0, 0.0))
			UV2.append(Vector2(0.0, 0.0))
		if k > 0:
			I.append_array([base - 2, base, base + 1, base - 2, base + 1, base - 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_TEX_UV2] = UV2
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = FLAGS
	var mi := MeshInstance3D.new()
	mi.name = "PrayerFlags"
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("flags", flags)
	mi.set_meta("ends", [a, b])
	return mi


## a chorten at `at` (its plinth's foot on the ground there) with `lines` flag lines to poles `reach` metres off, each pole
## on the ground under it (height_fn(x, z)). Returns the group; meta "flags" the number of flags, "poles" the poles' heads
static func shrine(parent: Node3D, at: Vector3, height_fn: Callable, lines: int = 4, reach: float = 11.0, scale: float = 1.0, yaw: float = 0.0) -> Node3D:
	var g := Node3D.new()
	g.name = "Shrine"
	parent.add_child(g)
	var ch := chorten(scale)
	ch.position = at
	ch.rotation.y = yaw
	g.add_child(ch)
	var tie := at + Vector3(0, float(ch.get_meta("tie")), 0)
	var total := 0
	var heads: Array = []
	for k in range(lines):
		var a := yaw + TAU * (float(k) + 0.5) / float(lines)
		var r := reach * (0.85 + 0.3 * fmod(float(k) * 0.618, 1.0))
		var px := at.x + cos(a) * r
		var pz := at.z + sin(a) * r
		var head := pole(g, Vector3(px, float(height_fn.call(px, pz)), pz), 3.4)
		heads.append(head)
		# from the harmika's ring (a hand out from the axis toward the pole) to the pole's head
		var fl := flag_line(tie + Vector3(cos(a), 0.0, sin(a)) * 0.36 * scale, head)
		g.add_child(fl)
		total += int(fl.get_meta("flags"))
	g.set_meta("flags", total)
	g.set_meta("poles", heads)
	g.set_meta("tie", tie)
	return g
