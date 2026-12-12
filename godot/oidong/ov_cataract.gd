extends Node3D
## The Great Cataract's water (godot/oidong.gd, the station that has one: ground.json `cataract`, laid by
## openworld/oidong-highrift/tools/bake_valley.py): the river goes over the table's lip and falls about 1,200 m into the
## cauldron's pool. Drawn on core/water's own kinds, as krator/water_import.gd draws an exported fall:
##   THE CURTAIN   shaders/water_fall.gdshader (wk_streak, wk_fall_foam): a sheet from the lip to the foot, UV = (u across
##                 the lip, f down the fall); it leaves the lip as a parabola (its foot `foot` out from under the lip) and
##                 widens to `foot_w` (a second, wider veil behind it drew as a sheet of blocks seen from the side: left out)
##   THE PLUNGE    shaders/water_plunge.gdshader: the churned disc on the pool at the curtain's foot, its rings running out
##   THE MIST      two emitters of soft sprites: the cauldron's cloud boiling up from the foot, and the spray the curtain
##                 sheds down its lower half, both drifting on the fall's own draught
## Nothing here is a ground: the cauldron, the pool's level and the lip are the bake's (the pool is one of ground.json's lakes).

const FALL := preload("res://shaders/water_fall.gdshader")
const PLUNGE := preload("res://shaders/water_plunge.gdshader")

var spec: Dictionary = {}
var stats := {"curtain_tris": 0, "mist": 0}


func build(C: Dictionary) -> void:
	spec = C
	var lip := _v3(C["lip"])
	var foot := _v3(C["foot"])
	var d := Vector3(float((C["dir"] as Array)[0]), 0.0, float((C["dir"] as Array)[1])).normalized()
	var lip_w := float(C.get("lip_w", 150.0))
	var foot_w := float(C.get("foot_w", lip_w * 1.6))
	var drop := lip.y - foot.y
	var out := Vector2(foot.x - lip.x, foot.z - lip.z).length()
	add_child(_curtain("Curtain", lip, d, drop, out, lip_w, foot_w, 0.95, 0.0))
	# the plunge on the pool
	var pr := minf(float(C.get("pool_r", 400.0)) * 0.62, foot_w * 1.5)
	var disc := MeshInstance3D.new()
	disc.name = "Plunge"
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.0 * pr, 2.0 * pr)
	pm.subdivide_width = 8
	pm.subdivide_depth = 8
	disc.mesh = pm
	var pmat := ShaderMaterial.new()
	pmat.shader = PLUNGE
	pmat.set_shader_parameter("wk_plunge", Vector4(foot.x, foot.z, pr * 0.42, 0.0))
	pmat.set_shader_parameter("plunge_fade", Vector3(foot.x, foot.z, pr))
	disc.material_override = pmat
	disc.position = Vector3(foot.x, foot.y + 0.12, foot.z)
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(disc)
	# the mist (`mist_k`: its sprites, their speeds and the cloud's rise scaled for a smaller fall; 1 the station's 1,200 m one.
	# The open world's 260 m Great Cataract, xanadu/xa_oidong_sites.gd, takes 0.6: at 1 its cloud hid the curtain, at 0.4 it broke into puffs)
	var mk := float(C.get("mist_k", 1.0))
	add_child(_mist("CauldronMist", Vector3(foot.x, foot.y + 30.0 * mk, foot.z), Vector3(foot_w * 0.6, 24.0 * mk, foot_w * 0.6), 520, 18.0, Vector3(0.0, 1.0, 0.0), 9.0 * mk, 22.0 * mk, 55.0 * mk, 150.0 * mk, 0.42 * lerpf(0.6, 1.0, mk)))
	add_child(_mist("CurtainSpray", Vector3(lip.x + d.x * out * 0.8, foot.y + drop * 0.32, lip.z + d.z * out * 0.8), Vector3(foot_w * 0.45, drop * 0.3, foot_w * 0.25), 260, 11.0, Vector3(d.x * 0.3, -1.0, d.z * 0.3), 8.0 * mk, 20.0 * mk, 35.0 * mk, 90.0 * mk, 0.26 * lerpf(0.6, 1.0, mk)))


func _v3(a: Variant) -> Vector3:
	var p: Array = a
	return Vector3(float(p[0]), float(p[1]), float(p[2]))


## the sheet: NU across by NF down; it leaves the lip as a parabola (`out` metres out at the foot) and widens to foot_w
func _curtain(nm: String, lip: Vector3, d: Vector3, drop: float, out: float, lip_w: float, foot_w: float, opacity: float, u_shift: float) -> MeshInstance3D:
	const NU := 28
	const NF := 72
	var across := Vector3(-d.z, 0.0, d.x)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var I := PackedInt32Array()
	for j in range(NF + 1):
		var f := float(j) / NF
		var c := lip + d * (out * sqrt(f)) - Vector3(0.0, drop * f, 0.0)
		var w := lerpf(lip_w, foot_w, pow(f, 0.7))
		# the sheet's own normal: out from the cliff, tipping up as the water turns down
		var tang := (d * (out * 0.5 / maxf(sqrt(f), 0.05)) - Vector3(0.0, drop, 0.0)).normalized()
		var nrm := across.cross(tang).normalized()
		for i in range(NU + 1):
			var u := float(i) / NU
			# the lip is not straight: the sheet bows out in its middle and frays at its sides
			var bow := sin(u * PI) * (6.0 + 22.0 * f)
			V.append(c + across * ((u - 0.5) * w) + d * bow)
			N.append(nrm)
			UV.append(Vector2(u if u_shift == 0.0 else 1.0 - u, f))      # the veil's streaks are the curtain's, mirrored
	for j in range(NF):
		for i in range(NU):
			var a := j * (NU + 1) + i
			var b := a + 1
			var cc := a + NU + 1
			var dd := cc + 1
			I.append_array([a, b, cc, b, dd, cc])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := ShaderMaterial.new()
	mat.shader = FALL
	mat.set_shader_parameter("colour", Vector3(0.74, 0.84, 0.86))
	mat.set_shader_parameter("opacity", opacity)
	mat.set_shader_parameter("lip_w", lip_w)
	mat.set_shader_parameter("side_margin", 0.0)
	mat.set_shader_parameter("side_edge", lip_w * 0.16)
	mat.set_shader_parameter("lip_k", 1.0)
	mat.set_shader_parameter("foot_k", 0.9 if u_shift == 0.0 else 0.5)
	# the streaks' pace: a fall this high takes a quarter of a minute to come down
	mat.set_shader_parameter("wk_fall", Vector4(0.34, 0.34 * 15.6, lip_w * 0.22, 0.0))
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stats["curtain_tris"] += I.size() / 3
	return mi


func _mist(nm: String, at: Vector3, ext: Vector3, amount: int, life: float, dir: Vector3, v0: float, v1: float, s0: float, s1: float, alpha: float) -> GPUParticles3D:
	var gp := GPUParticles3D.new()
	gp.name = nm
	gp.amount = amount
	gp.lifetime = life
	gp.preprocess = life
	gp.local_coords = false
	gp.position = at
	gp.visibility_aabb = AABB(Vector3(-900.0, -900.0, -900.0), Vector3(1800.0, 2400.0, 1800.0))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = ext
	pm.direction = dir.normalized()
	pm.spread = 38.0
	pm.initial_velocity_min = v0
	pm.initial_velocity_max = v1
	pm.gravity = Vector3(0.0, -0.4, 0.0)
	pm.scale_min = s0
	pm.scale_max = s1
	var sc := Curve.new()
	sc.add_point(Vector2(0.0, 0.35))
	sc.add_point(Vector2(1.0, 1.0))
	var sct := CurveTexture.new()
	sct.curve = sc
	pm.scale_curve = sct
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.0))
	g.add_point(0.18, Color(1, 1, 1, alpha))
	g.set_color(g.get_point_count() - 1, Color(1, 1, 1, 0.0))
	var gt := GradientTexture1D.new()
	gt.gradient = g
	pm.color_ramp = gt
	gp.process_material = pm
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	var sm := StandardMaterial3D.new()
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	sm.billboard_keep_scale = true          # without it a particle's sprite is the quad's own 1 m, whatever its scale
	sm.vertex_color_use_as_albedo = true
	sm.albedo_color = Color(0.93, 0.96, 0.98, 1.0)
	var rg := Gradient.new()
	rg.set_color(0, Color(1, 1, 1, 1))
	rg.set_color(1, Color(1, 1, 1, 0))
	var rt := GradientTexture2D.new()
	rt.gradient = rg
	rt.fill = GradientTexture2D.FILL_RADIAL
	rt.fill_from = Vector2(0.5, 0.5)
	rt.fill_to = Vector2(1.0, 0.5)
	rt.width = 128
	rt.height = 128
	sm.albedo_texture = rt
	sm.disable_receive_shadows = true
	q.material = sm
	gp.draw_pass_1 = q
	gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	stats["mist"] += amount
	return gp
