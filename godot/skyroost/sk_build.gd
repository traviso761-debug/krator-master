extends RefCounted
## Skyroost's small geometry helpers, on top of MyMesh's buffers (godot/mycelia/my_mesh.gd): boxes, plank decks,
## rope-and-plank bridges, round huts with thatched cones, leaf clumps, and the colliders that go with them.
## Every face winds clockwise from outside (MyMesh.tri), so the winding test of mycelia_test applies here too.

const MyMesh := preload("res://mycelia/my_mesh.gd")


## A box of `size` under transform t (its centre at t.origin), into buffer B, with UVs in metres times uv_k.
static func box(B: Dictionary, t: Transform3D, size: Vector3, col: Color, uv_k := 0.5) -> void:
	var h := size * 0.5
	var faces := [
		[Vector3.RIGHT, Vector3.BACK, Vector3.UP, h.x, h.z, h.y],
		[Vector3.LEFT, Vector3.FORWARD, Vector3.UP, h.x, h.z, h.y],
		[Vector3.UP, Vector3.RIGHT, Vector3.BACK, h.y, h.x, h.z],
		[Vector3.DOWN, Vector3.RIGHT, Vector3.FORWARD, h.y, h.x, h.z],
		[Vector3.BACK, Vector3.LEFT, Vector3.UP, h.z, h.x, h.y],
		[Vector3.FORWARD, Vector3.RIGHT, Vector3.UP, h.z, h.x, h.y],
	]
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	for f: Array in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var dn: float = f[3]
		var du: float = f[4]
		var dv: float = f[5]
		var base := V.size()
		var wn := (t.basis * n).normalized()
		for c: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p := n * dn + u * du * c.x + v * dv * c.y
			V.append(t * p)
			N.append(wn)
			UV.append(Vector2((c.x * 0.5 + 0.5) * du * 2.0, (c.y * 0.5 + 0.5) * dv * 2.0) * uv_k)
			C.append(col)
		MyMesh.tri(B, base, base + 1, base + 2, wn)
		MyMesh.tri(B, base, base + 2, base + 3, wn)


## A box between two points (a beam, a rail, a plank), `w` wide and `h` thick, its width kept level.
static func beam(B: Dictionary, a: Vector3, b: Vector3, w: float, h: float, col: Color, uv_k := 0.5) -> void:
	var d := b - a
	var L := d.length()
	if L < 1e-3:
		return
	var fwd := d / L
	var side := fwd.cross(Vector3.UP)
	if side.length_squared() < 1e-4:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := side.cross(fwd).normalized()
	# local x = width (side), y = thickness (up), z = length (fwd)
	var basis := Basis(side, up, fwd)
	box(B, Transform3D(basis, (a + b) * 0.5), Vector3(w, h, L), col, uv_k)


## The points of a hanging rope from a to b, sagging `sag` m at the middle (a parabola, close to a catenary).
static func sag_pts(a: Vector3, b: Vector3, sag: float, n: int) -> Array:
	var out: Array = []
	for i in n + 1:
		var t := float(i) / float(n)
		out.append(a.lerp(b, t) - Vector3(0, sag * 4.0 * t * (1.0 - t), 0))
	return out


## A rope-and-plank bridge from a to b (deck points): planks across a sagging walk, two hand ropes on posts, the
## hangers between them. Planks into Bp, ropes into Br. Returns the walk's points (for the collider).
static func rope_bridge(Bp: Dictionary, Br: Dictionary, a: Vector3, b: Vector3, width: float, sag: float,
		col_plank: Color, col_rope: Color) -> Array:
	var L := a.distance_to(b)
	var n := maxi(4, int(L / 0.55))
	var walk := sag_pts(a, b, sag, n)
	var fwd := (b - a).normalized()
	var side := fwd.cross(Vector3.UP).normalized()
	for i in n:
		var p: Vector3 = (walk[i] as Vector3).lerp(walk[i + 1], 0.5)
		var q: Vector3 = walk[i + 1]
		var dir := (q - (walk[i] as Vector3)).normalized()
		var up := side.cross(dir).normalized()
		var basis := Basis(side, up, dir)
		var jit := 0.92 + 0.08 * sin(float(i) * 12.9898)
		box(Bp, Transform3D(basis, p), Vector3(width * jit, 0.07, 0.42), col_plank, 0.6)
	var cols: Array = []
	for i in 7:
		cols.append(col_rope)
	for s: float in [-1.0, 1.0]:
		var off := side * (width * 0.5 + 0.05) * s
		# the hand rope sags less than the walk, 1.05 m above it at the posts
		var rope := sag_pts(a + off + Vector3(0, 1.05, 0), b + off + Vector3(0, 1.05, 0), sag * 0.8, 6)
		var rads: Array = []
		for i in rope.size():
			rads.append(0.035)
		MyMesh.tube(Br, rope, rads, cols, 5, 1.0, 1.0, 0, 0.0, false)
		# the foot rope along the plank ends
		var foot := sag_pts(a + off, b + off, sag, 6)
		MyMesh.tube(Br, foot, rads, cols, 5, 1.0, 1.0, 0, 0.0, false)
		# hangers every ~1.6 m
		var nh := maxi(2, int(L / 1.6))
		for h in nh + 1:
			var t := float(h) / float(nh)
			var lo: Vector3 = a.lerp(b, t) + off - Vector3(0, sag * 4.0 * t * (1.0 - t), 0)
			var hi: Vector3 = a.lerp(b, t) + off + Vector3(0, 1.05 - sag * 0.8 * 4.0 * t * (1.0 - t), 0)
			MyMesh.tube(Br, [lo, hi], [0.02, 0.02], [col_rope, col_rope], 4, 1.0, 1.0, 0, 0.0, false)
	return walk


## A round hut: a plank drum of radius r and wall height wh standing on `at`, a door gap facing door_yaw, and a
## thatched cone. Walls into Bw, roof into Bt.
static func hut(Bw: Dictionary, Bt: Dictionary, at: Vector3, r: float, wh: float, door_yaw: float, col_wall: Color,
		col_roof: Color) -> void:
	var n := maxi(12, int(TAU * r / 0.55))
	for i in n:
		var a := TAU * (float(i) + 0.5) / float(n)
		var da := wrapf(a - door_yaw, -PI, PI)
		if absf(da) < 0.5 / r + 0.2:
			continue   # the door
		var p := at + Vector3(cos(a) * r, wh * 0.5, sin(a) * r)
		var basis := Basis(Vector3.UP, -a)
		box(Bw, Transform3D(basis, p), Vector3(0.14, wh, TAU * r / float(n) + 0.02), col_wall * (0.9 + 0.1 * sin(float(i) * 7.3)), 0.5)
	# a lintel over the door
	var dp := at + Vector3(cos(door_yaw) * r, wh - 0.15, sin(door_yaw) * r)
	box(Bw, Transform3D(Basis(Vector3.UP, -door_yaw), dp), Vector3(0.2, 0.3, 1.6), col_wall * 0.8)
	# the cone: a lathe from the eave (overhanging) to the peak, then its underside
	var eave := r + 0.9
	var peak := r * 1.25 + 1.2
	var cols := [col_roof * 0.85, col_roof, col_roof * 1.05]
	MyMesh.lathe(Bt, [Vector2(eave, -0.35), Vector2(eave * 0.5, peak * 0.55), Vector2(0.05, peak)], cols, 28,
			at + Vector3(0, wh, 0), Vector3.UP, false, false, 3.0, 0.6)
	MyMesh.lathe(Bt, [Vector2(eave, -0.35), Vector2(0.05, 0.4)], [col_roof * 0.6, col_roof * 0.5], 28,
			at + Vector3(0, wh, 0), Vector3.UP, true, false, 3.0, 0.6)


## A flat round deck of planks: a disc (or annulus from r_in) at height y, `thick` deep, its rim drawn, into B.
static func disc_deck(B: Dictionary, ctr: Vector3, r_in: float, r_out: float, thick: float, col: Color) -> void:
	var cols := [col, col]
	MyMesh.lathe(B, [Vector2(r_in, 0.0), Vector2(r_out, 0.0)], cols, maxi(24, int(r_out * 4.0)), ctr, Vector3.UP,
			true, true, 1.0, 0.5)
	MyMesh.lathe(B, [Vector2(r_out, 0.0), Vector2(r_out, -thick)], cols, maxi(24, int(r_out * 4.0)), ctr, Vector3.UP,
			true, false, r_out * 2.0, 0.5)
	MyMesh.lathe(B, [Vector2(r_in, -thick), Vector2(r_out, -thick)], [col * 0.6, col * 0.6], maxi(24, int(r_out * 4.0)),
			ctr, Vector3.UP, false, true, 1.0, 0.5)


## Posts and a rope rail round a deck's rim, leaving gaps at the given yaws (bridges, stairs).
static func rail(Bpost: Dictionary, Brope: Dictionary, ctr: Vector3, r: float, gaps: Array, col_post: Color,
		col_rope: Color, gap_w := 2.2) -> void:
	var n := maxi(8, int(TAU * r / 2.4))
	var prev := Vector3.INF
	for i in n + 1:
		var a := TAU * float(i) / float(n)
		var blocked := false
		for g: float in gaps:
			if absf(wrapf(a - g, -PI, PI)) * r < gap_w * 0.5 + 0.6:
				blocked = true
		var p := ctr + Vector3(cos(a) * r, 0.0, sin(a) * r)
		if blocked:
			prev = Vector3.INF
			continue
		if i < n:
			box(Bpost, Transform3D(Basis(Vector3.UP, -a), p + Vector3(0, 0.55, 0)), Vector3(0.14, 1.1, 0.14), col_post)
		if prev != Vector3.INF:
			MyMesh.tube(Brope, [prev + Vector3(0, 1.0, 0), p + Vector3(0, 1.0, 0)], [0.035, 0.035], [col_rope, col_rope],
					5, 1.0, 1.0, 0, 0.0, false)
			MyMesh.tube(Brope, [prev + Vector3(0, 0.55, 0), p + Vector3(0, 0.55, 0)], [0.03, 0.03], [col_rope, col_rope],
					5, 1.0, 1.0, 0, 0.0, false)
		prev = p


## A leaf clump: `n` crossed cards scattered in an ellipsoid of radii rad, each card's normal pointing out of the
## clump (so it shades as a soft mass, not as flat planes), UVs on the whole card. A unit of the canopy MultiMesh.
static func leaf_clump(n: int, rad: Vector3, card: float, seed_i: int) -> ArrayMesh:
	var B := MyMesh.buf()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_i
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var I: PackedInt32Array = B["idx"]
	for k in n:
		var dir := Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.6, 1.0), rng.randf_range(-1, 1)).normalized()
		var c := dir * rad * rng.randf_range(0.35, 0.85)
		var out_n := (c / rad).normalized()
		var basis := Basis(Quaternion(Vector3.UP, rng.randf_range(0, TAU))) * Basis(Vector3.RIGHT, rng.randf_range(-0.9, 0.9))
		var u := basis.x * card * 0.5
		var v := basis.z * card * 0.5
		var shade := rng.randf_range(0.8, 1.1) * lerpf(0.7, 1.05, out_n.y * 0.5 + 0.5)
		var base := V.size()
		for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			V.append(c + u * q.x + v * q.y)
			# the card's own normal bent towards the clump's outward direction
			N.append((out_n * 0.75 + basis.y * 0.25).normalized())
			UV.append(Vector2(q.x * 0.5 + 0.5, q.y * 0.5 + 0.5))
			C.append(Color(shade, shade, shade))
		I.append_array([base, base + 1, base + 2, base, base + 2, base + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## A leaf material: a card set's cut-out, two-sided, tinted by colour times the vertex shade, matte.
static func leaf_mat(card_set: String, tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.resource_name = card_set.replace(".", "_")
	var p := MyMesh.lib_dir().path_join(card_set).path_join("albedo.png")
	if FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p).size() > 256:
		var img := Image.load_from_file(p)
		img.generate_mipmaps()
		m.albedo_texture = ImageTexture.create_from_image(img)
	m.albedo_color = tint
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.42
	m.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.88
	m.metallic_specular = 0.2
	m.backlight_enabled = true
	m.backlight = Color(0.22, 0.28, 0.12)
	return m


# ------------------------------------------------------------------------------------------------------------------
# Colliders

static func box_collider(body: StaticBody3D, t: Transform3D, size: Vector3) -> void:
	var cs := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	cs.shape = s
	cs.transform = t
	body.add_child(cs)


static func beam_collider(body: StaticBody3D, a: Vector3, b: Vector3, w: float, h: float) -> void:
	var d := b - a
	var L := d.length()
	if L < 1e-3:
		return
	var fwd := d / L
	var side := fwd.cross(Vector3.UP)
	if side.length_squared() < 1e-4:
		side = Vector3.RIGHT
	side = side.normalized()
	var up := side.cross(fwd).normalized()
	box_collider(body, Transform3D(Basis(side, up, fwd), (a + b) * 0.5), Vector3(w, h, L))


static func cyl_collider(body: StaticBody3D, ctr: Vector3, r: float, h: float) -> void:
	var cs := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = r
	s.height = h
	cs.shape = s
	cs.position = ctr
	body.add_child(cs)
