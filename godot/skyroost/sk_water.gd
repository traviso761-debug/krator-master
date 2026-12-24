extends RefCounted
const SkLayout := preload("res://skyroost/sk_layout.gd")
## Skyroost's water: the river as a ribbon on the layout's centre line (the hanging valley's reach above the falls,
## the meanders below), the falls as two arcing curtains from the lip to the plunge pool, the pool's surface and
## foam, and the mist at the foot.
##
##   SkWater.new(layout).build(parent)

var L: SkLayout
var ribbon_tris := 0


func _init(layout: SkLayout) -> void:
	L = layout


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Water"
	parent.add_child(root)
	var river_mat := ShaderMaterial.new()
	river_mat.shader = load("res://skyroost/sk_river.gdshader")
	# the river: two reaches, split at the lip (the falls draw the drop between them)
	var pts := L.river_pts
	var lip_at := -1
	for i in pts.size() - 1:
		if pts[i].y - pts[i + 1].y > 20.0:
			lip_at = i
			break
	var upper := pts.slice(0, lip_at + 1)
	var lower := pts.slice(lip_at + 1)
	for reach: Array in [upper, lower]:
		var mi := MeshInstance3D.new()
		mi.name = "River"
		mi.mesh = _ribbon(reach, SkLayout.RIVER_HALF_W + 2.5)
		mi.material_override = river_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	_build_falls(root)


## A flat ribbon along pts (each at its own level), half-width hw; UV.x across (0..1), UV.y the distance along in m.
func _ribbon(pts: Array, hw: float) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var I := PackedInt32Array()
	var along := 0.0
	for k in pts.size():
		var p: Vector3 = pts[k]
		var a: Vector3 = pts[maxi(0, k - 1)]
		var b: Vector3 = pts[mini(pts.size() - 1, k + 1)]
		var tan_v := Vector3(b.x - a.x, 0.0, b.z - a.z).normalized()
		var side := Vector3(-tan_v.z, 0.0, tan_v.x)
		if k > 0:
			along += Vector2(p.x - (pts[k - 1] as Vector3).x, p.z - (pts[k - 1] as Vector3).z).length()
		V.append(p - side * hw)
		V.append(p + side * hw)
		N.append(Vector3.UP)
		N.append(Vector3.UP)
		UV.append(Vector2(0.0, along))
		UV.append(Vector2(1.0, along))
		if k > 0:
			var i0 := (k - 1) * 2
			var tri_a := [i0, i0 + 1, i0 + 3]
			var tri_b := [i0, i0 + 3, i0 + 2]
			for tri: Array in [tri_a, tri_b]:
				# wind clockwise seen from above
				var g := (V[tri[2]] - V[tri[0]]).cross(V[tri[1]] - V[tri[0]])
				if g.y >= 0.0:
					I.append_array([tri[0], tri[1], tri[2]])
				else:
					I.append_array([tri[0], tri[2], tri[1]])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	ribbon_tris += I.size() / 3
	return m


## The falls: the water leaves the lip with a forward speed and drops under gravity to the plunge pool, drawn as
## a curved sheet (two layers, the outer wider and thinner), the pool's foam, and a mist of soft particles.
func _build_falls(root: Node3D) -> void:
	var lip := L.lip()
	var pool := L.plunge()
	var drop := lip.y - pool.y
	var t_fall := sqrt(2.0 * drop / 9.81)
	var dir := Vector3(pool.x - lip.x, 0.0, pool.z - lip.z).normalized()
	var side := Vector3(-dir.z, 0.0, dir.x)
	var v0 := 6.5        # m/s over the lip
	var falls_mat := ShaderMaterial.new()
	falls_mat.shader = load("res://skyroost/sk_falls.gdshader")
	for layer in 2:
		var hw := 9.5 + float(layer) * 2.2
		var push := float(layer) * 0.8
		var V := PackedVector3Array()
		var N := PackedVector3Array()
		var UV := PackedVector2Array()
		var I := PackedInt32Array()
		var rows := 28
		var cols := 12
		for r in rows + 1:
			var t := float(r) / float(rows) * t_fall
			var fwd := v0 * t + push
			var y := lip.y - 0.5 * 9.81 * t * t + 0.4
			var spread := 1.0 + 0.35 * float(r) / float(rows)
			for c in cols + 1:
				var u := float(c) / float(cols) * 2.0 - 1.0
				V.append(lip + dir * (fwd + 1.0) + side * (u * hw * spread) + Vector3(0, y - lip.y, 0))
				N.append((dir * 0.3 - Vector3(0, -1, 0) * 0.0 + dir).normalized())
				UV.append(Vector2(float(c) / float(cols), float(r) / float(rows)))
		for r in rows:
			for c in cols:
				var a := r * (cols + 1) + c
				var b := a + 1
				var cc := a + cols + 1
				var d := cc + 1
				I.append_array([a, b, d, a, d, cc])
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = V
		arr[Mesh.ARRAY_NORMAL] = N
		arr[Mesh.ARRAY_TEX_UV] = UV
		arr[Mesh.ARRAY_INDEX] = I
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.name = "Falls%d" % layer
		mi.mesh = m
		var mat := falls_mat.duplicate() as ShaderMaterial
		mat.set_shader_parameter("layer", float(layer))
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)
	# the pool: a disc of water with foam rings where the falls strike
	var land := lip + dir * (v0 * t_fall + 1.0)
	var pool_mi := MeshInstance3D.new()
	pool_mi.name = "PlungePool"
	var disc := CylinderMesh.new()
	disc.top_radius = 34.0
	disc.bottom_radius = 34.0
	disc.height = 0.02
	disc.radial_segments = 48
	pool_mi.mesh = disc
	var pm := ShaderMaterial.new()
	pm.shader = load("res://skyroost/sk_river.gdshader")
	pm.set_shader_parameter("pool_centre", Vector2(land.x, land.z))
	pm.set_shader_parameter("pool_foam", 1.0)
	pool_mi.material_override = pm
	pool_mi.position = Vector3(pool.x, pool.y, pool.z)
	pool_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(pool_mi)
	root.add_child(_mist(Vector3(land.x, pool.y + 1.0, land.z)))


func _mist(at: Vector3) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.name = "FallsMist"
	p.amount = 220
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.position = at
	p.visibility_aabb = AABB(Vector3(-40, -5, -40), Vector3(80, 50, 80))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(11.0, 1.0, 4.0)
	pm.direction = Vector3(0, 1, 0)
	pm.spread = 70.0
	pm.initial_velocity_min = 2.0
	pm.initial_velocity_max = 5.0
	pm.gravity = Vector3(0, 0.25, 0)
	pm.damping_min = 0.6
	pm.damping_max = 1.0
	pm.scale_min = 0.7
	pm.scale_max = 1.6
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 0.3))
	curve.add_point(Vector2(0.4, 1.0))
	curve.add_point(Vector2(1.0, 1.4))
	var ct := CurveTexture.new()
	ct.curve = curve
	pm.scale_curve = ct
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 1, 1, 0.0))
	grad.set_color(1, Color(1, 1, 1, 0.0))
	grad.add_point(0.2, Color(1, 1, 1, 0.22))
	grad.add_point(0.6, Color(1, 1, 1, 0.12))
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	pm.color_ramp = gt
	p.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(9.0, 9.0)
	var qm := StandardMaterial3D.new()
	qm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	qm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	qm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	qm.billboard_keep_scale = true
	qm.vertex_color_use_as_albedo = true
	qm.albedo_color = Color(0.86, 0.9, 0.93)
	qm.albedo_texture = _soft_puff()
	qm.proximity_fade_enabled = true
	qm.proximity_fade_distance = 2.0
	quad.material = qm
	p.draw_pass_1 = quad
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


## A soft round puff (radial falloff), so no particle shows a square edge.
static func _soft_puff() -> ImageTexture:
	var n := 64
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for j in n:
		for i in n:
			var d := Vector2(float(i) - n * 0.5 + 0.5, float(j) - n * 0.5 + 0.5).length() / (n * 0.5)
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 2.0)
			img.set_pixel(i, j, Color(1, 1, 1, a))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
