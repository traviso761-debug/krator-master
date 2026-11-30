class_name KratorKitFountains
extends RefCounted
## Builds live core/water fountain effects for every fountain record in a kit prototype:
##  1. Basin water surface on res://shaders/water_still.gdshader (concentric wk_fountain rings + Fresnel sky reflection).
##  2. Plunge foam ring on res://shaders/water_plunge.gdshader (wk_plunge_at expanding white-water rings).
##  3. Multi-tier parabolic water bell, central aerated jet spire, and upper-bowl overflow veil on res://shaders/fountain_jet.gdshader.
##  4. GPUParticles3D ballistic water droplets & mist with distance visibility fade.

const SHADER_STILL := "res://shaders/water_still.gdshader"
const SHADER_PLUNGE := "res://shaders/water_plunge.gdshader"
const SHADER_JET := "res://shaders/fountain_jet.gdshader"

static var _droplet_tex: ImageTexture = null
static var _particle_quad: QuadMesh = null


static func _ensure_particle_assets() -> void:
	if _droplet_tex != null and _particle_quad != null:
		return
	var sz := 32
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	var half := float(sz - 1) * 0.5
	for y in range(sz):
		for x in range(sz):
			var dx := (float(x) - half) / half
			var dy := (float(y) - half) / (half * 1.15)
			var r2 := dx * dx + dy * dy
			var a := clampf(exp(-r2 * 3.4) - 0.04, 0.0, 1.0)
			var core := clampf(exp(-r2 * 7.5), 0.0, 1.0)
			var lum := lerpf(0.78, 1.0, core)
			img.set_pixel(x, y, Color(lum * 0.92, lum * 0.97, 1.0, a))
	img.generate_mipmaps()
	_droplet_tex = ImageTexture.create_from_image(img)

	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _droplet_tex
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.billboard_keep_scale = true
	mat.roughness = 0.18
	mat.no_depth_test = false

	var qm := QuadMesh.new()
	qm.size = Vector2(0.075, 0.095)
	qm.material = mat
	_particle_quad = qm


static func build_fountains_for_proto(fountains: Array, cull_dist: float = 135.0) -> Node3D:
	if fountains.is_empty():
		return null
	_ensure_particle_assets()
	var root := Node3D.new()
	root.name = "KitFountains"
	var sh_still: Shader = load(SHADER_STILL)
	var sh_plunge: Shader = load(SHADER_PLUNGE)
	var sh_jet: Shader = load(SHADER_JET)

	for idx in range(fountains.size()):
		var f_var: Variant = fountains[idx]
		if not (f_var is Dictionary):
			continue
		var f: Dictionary = f_var
		var pos_arr: Array = f.get("pos", [0.0, 0.0, 0.0]) if f.get("pos") is Array else [0.0, 0.0, 0.0]
		if pos_arr.size() < 3:
			continue
		var cx := float(pos_arr[0])
		var basin_y := float(pos_arr[1])
		var cz := float(pos_arr[2])
		var r := clampf(float(f.get("r", 1.8)), 0.45, 18.0)
		var jet_h := clampf(float(f.get("jetH", r * 0.95)), 0.55, 9.0)
		var spout_y := float(f.get("spoutY", basin_y + jet_h * 0.48))
		var bowl_r := float(f.get("bowlR", 0.0))
		var bowl_y := float(f.get("bowlY", spout_y - 0.08))
		var shape_str := str(f.get("shape", "oct"))
		var sides := int(f.get("sides", 8 if shape_str == "oct" else (4 if shape_str == "rect" else 20)))
		var w_rect := float(f.get("w", r * 2.0))
		var d_rect := float(f.get("d", r * 2.0))
		var has_jet := bool(f.get("hasJet", true))

		var holder := Node3D.new()
		holder.name = "Fountain_%d" % idx
		holder.position = Vector3(cx, basin_y, cz)

		# 1. Animated core/water Still Basin Surface (concentric rings + gentle cross-ripples + sky reflection)
		if sh_still != null:
			var basin_mi := MeshInstance3D.new()
			basin_mi.name = "BasinWater"
			basin_mi.mesh = _build_basin_disc(r, sides, w_rect, d_rect, shape_str)
			basin_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var sm := ShaderMaterial.new()
			sm.shader = sh_still
			sm.set_shader_parameter("colour", Vector3(0.016, 0.078, 0.095))
			sm.set_shader_parameter("roughness", 0.045)
			sm.set_shader_parameter("metal", 0.12)
			sm.set_shader_parameter("fountain_local", true)
			sm.set_shader_parameter("wk_still_count", 3)
			sm.set_shader_parameter("wk_still", [
				Vector4(0.022, 0.72, 0.34, 0.45),
				Vector4(0.018, -0.48, 0.81, 0.62),
				Vector4(0.014, 0.25, -0.92, 0.80),
				Vector4.ZERO,
			])
			sm.set_shader_parameter("wk_still_d", [
				Vector4(0.90, 0.43, 0.0, 0.0),
				Vector4(-0.51, 0.86, 0.0, 0.0),
				Vector4(0.26, -0.96, 0.0, 0.0),
				Vector4.ZERO,
			])
			if has_jet:
				var ring_wl := clampf(r * 0.24, 0.22, 0.75)
				sm.set_shader_parameter("wk_fountain", Vector4(0.0, 0.0, 1.0, 0.0))
				sm.set_shader_parameter("wk_fountain_k", Vector4(1.0 / ring_wl, 0.85, 1.15 / maxf(r, 0.6), 0.0))
			basin_mi.material_override = sm
			holder.add_child(basin_mi)

		# Upper bowl water disc if 2-tier fountain
		if bowl_r > 0.18 and bowl_y > basin_y + 0.22 and sh_still != null:
			var upper_mi := MeshInstance3D.new()
			upper_mi.name = "UpperBowlWater"
			upper_mi.position = Vector3(0.0, bowl_y - basin_y, 0.0)
			upper_mi.mesh = _build_basin_disc(bowl_r * 0.94, maxi(8, sides), bowl_r * 1.88, bowl_r * 1.88, "oct" if sides == 8 else "circle")
			upper_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var um := ShaderMaterial.new()
			um.shader = sh_still
			um.set_shader_parameter("colour", Vector3(0.024, 0.105, 0.125))
			um.set_shader_parameter("roughness", 0.06)
			um.set_shader_parameter("fountain_local", true)
			um.set_shader_parameter("wk_fountain", Vector4(0.0, 0.0, 1.0, 0.0))
			um.set_shader_parameter("wk_fountain_k", Vector4(3.2, 1.15, 1.8 / maxf(bowl_r, 0.35), 0.0))
			upper_mi.material_override = um
			holder.add_child(upper_mi)

		if not has_jet:
			root.add_child(holder)
			continue

		# 2. Plunge Foam Ring on Basin Surface (core/water water_plunge.gdshader)
		var splash_r := clampf(maxf(bowl_r * 1.28, r * 0.56), 0.32, r * 0.88)
		if sh_plunge != null:
			var plunge_mi := MeshInstance3D.new()
			plunge_mi.name = "PlungeFoam"
			plunge_mi.position = Vector3(0.0, 0.012, 0.0)
			plunge_mi.mesh = _build_basin_disc(splash_r, 20, splash_r * 2.0, splash_r * 2.0, "circle")
			plunge_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			plunge_mi.visibility_range_end = cull_dist * 1.25
			plunge_mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			var pm := ShaderMaterial.new()
			pm.shader = sh_plunge
			pm.set_shader_parameter("plunge_local", true)
			pm.set_shader_parameter("wk_plunge", Vector4(0.0, 0.0, splash_r * 0.72, 0.0))
			pm.set_shader_parameter("wk_plunge_k", Vector2(1.0 / clampf(splash_r * 0.32, 0.18, 0.65), 0.75))
			pm.set_shader_parameter("plunge_fade", Vector3(0.0, 0.0, splash_r))
			plunge_mi.material_override = pm
			holder.add_child(plunge_mi)

		# 3. Animated Parabolic Fountain Plume + Overflow Veil (fountain_jet.gdshader)
		if sh_jet != null:
			var rel_spout_y := maxf(0.08, spout_y - basin_y)
			var rel_bowl_y := bowl_y - basin_y
			var jet_mi := MeshInstance3D.new()
			jet_mi.name = "WaterPlume"
			jet_mi.mesh = _build_plume_mesh(rel_spout_y, jet_h, r, bowl_r, rel_bowl_y)
			jet_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			jet_mi.visibility_range_end = cull_dist * 1.35
			jet_mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			var jm := ShaderMaterial.new()
			jm.shader = sh_jet
			jm.set_shader_parameter("flow_rate", clampf(1.15 + 0.25 * sqrt(jet_h), 1.0, 2.2))
			jm.set_shader_parameter("flutter_amp", clampf(0.009 * sqrt(r), 0.006, 0.024))
			jet_mi.material_override = jm
			holder.add_child(jet_mi)

		# 4. GPUParticles3D Ballistic Spray & Splash Droplets
		var gp := GPUParticles3D.new()
		gp.name = "SprayParticles"
		var rel_nozzle := maxf(0.10, spout_y - basin_y)
		var crest_h := maxf(0.45, jet_h * 0.68)
		gp.position = Vector3(0.0, rel_nozzle, 0.0)
		gp.amount = clampi(int(round(26.0 + r * 12.0)), 28, 72)
		var v_up := sqrt(2.0 * 9.8 * crest_h)
		var t_flight := (v_up + sqrt(maxf(0.0, v_up * v_up + 2.0 * 9.8 * rel_nozzle))) / 9.8
		gp.lifetime = clampf(t_flight * 0.96, 0.55, 2.1)
		gp.explosiveness = 0.0
		gp.randomness = 0.35
		gp.fixed_fps = 30
		gp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		gp.visibility_range_end = cull_dist
		gp.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		gp.visibility_aabb = AABB(Vector3(-r - 1.0, -rel_nozzle - 0.5, -r - 1.0), Vector3((r + 1.0) * 2.0, rel_nozzle + crest_h + 2.0, (r + 1.0) * 2.0))

		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
		pmat.emission_sphere_radius = clampf(r * 0.04, 0.03, 0.12)
		pmat.direction = Vector3(0.0, 1.0, 0.0)
		pmat.spread = 16.5
		pmat.initial_velocity_min = v_up * 0.84
		pmat.initial_velocity_max = v_up * 1.04
		pmat.gravity = Vector3(0.0, -9.8, 0.0)
		pmat.damping_min = 0.35
		pmat.damping_max = 0.75
		pmat.scale_min = clampf(0.65 * sqrt(r * 0.6), 0.55, 1.45)
		pmat.scale_max = clampf(1.25 * sqrt(r * 0.6), 0.90, 2.10)

		var grad := Gradient.new()
		grad.offsets = PackedFloat32Array([0.0, 0.25, 0.78, 1.0])
		grad.colors = PackedColorArray([
			Color(0.88, 0.96, 1.0, 0.72),
			Color(0.95, 0.99, 1.0, 0.86),
			Color(0.90, 0.97, 1.0, 0.55),
			Color(0.85, 0.95, 1.0, 0.0),
		])
		var gtex := GradientTexture1D.new()
		gtex.gradient = grad
		pmat.color_ramp = gtex
		gp.process_material = pmat
		gp.draw_pass_1 = _particle_quad
		holder.add_child(gp)

		root.add_child(holder)

	return root


static func _build_basin_disc(r: float, sides: int, w_rect: float, d_rect: float, shape_str: String) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	if shape_str == "rect":
		var hw := w_rect * 0.5
		var hd := d_rect * 0.5
		var nx := clampi(int(ceil(w_rect / 0.55)), 4, 24)
		var nz := clampi(int(ceil(d_rect / 0.55)), 4, 24)
		for iz in range(nz):
			var z0 := lerpf(-hd, hd, float(iz) / float(nz))
			var z1 := lerpf(-hd, hd, float(iz + 1) / float(nz))
			for ix in range(nx):
				var x0 := lerpf(-hw, hw, float(ix) / float(nx))
				var x1 := lerpf(-hw, hw, float(ix + 1) / float(nx))
				st.set_uv(Vector2(float(ix) / float(nx), float(iz) / float(nz)))
				st.add_vertex(Vector3(x0, 0.0, z0))
				st.set_uv(Vector2(float(ix + 1) / float(nx), float(iz) / float(nz)))
				st.add_vertex(Vector3(x1, 0.0, z0))
				st.set_uv(Vector2(float(ix + 1) / float(nx), float(iz + 1) / float(nz)))
				st.add_vertex(Vector3(x1, 0.0, z1))

				st.set_uv(Vector2(float(ix) / float(nx), float(iz) / float(nz)))
				st.add_vertex(Vector3(x0, 0.0, z0))
				st.set_uv(Vector2(float(ix + 1) / float(nx), float(iz + 1) / float(nz)))
				st.add_vertex(Vector3(x1, 0.0, z1))
				st.set_uv(Vector2(float(ix) / float(nx), float(iz + 1) / float(nz)))
				st.add_vertex(Vector3(x0, 0.0, z1))
		return st.commit()

	var n_seg := maxi(8, sides)
	var rot_off := PI / 8.0 if n_seg == 8 else 0.0
	var rings := 3
	for ir in range(rings):
		var r0 := r * float(ir) / float(rings)
		var r1 := r * float(ir + 1) / float(rings)
		for iseg in range(n_seg):
			var a0 := TAU * float(iseg) / float(n_seg) + rot_off
			var a1 := TAU * float(iseg + 1) / float(n_seg) + rot_off
			var p00 := Vector3(cos(a0) * r0, 0.0, sin(a0) * r0)
			var p10 := Vector3(cos(a1) * r0, 0.0, sin(a1) * r0)
			var p11 := Vector3(cos(a1) * r1, 0.0, sin(a1) * r1)
			var p01 := Vector3(cos(a0) * r1, 0.0, sin(a0) * r1)
			if ir == 0:
				st.set_uv(Vector2(0.5, 0.5))
				st.add_vertex(Vector3.ZERO)
				st.set_uv(Vector2(0.5 + 0.5 * p11.x / r, 0.5 + 0.5 * p11.z / r))
				st.add_vertex(p11)
				st.set_uv(Vector2(0.5 + 0.5 * p01.x / r, 0.5 + 0.5 * p01.z / r))
				st.add_vertex(p01)
			else:
				st.set_uv(Vector2(0.5 + 0.5 * p00.x / r, 0.5 + 0.5 * p00.z / r))
				st.add_vertex(p00)
				st.set_uv(Vector2(0.5 + 0.5 * p10.x / r, 0.5 + 0.5 * p10.z / r))
				st.add_vertex(p10)
				st.set_uv(Vector2(0.5 + 0.5 * p11.x / r, 0.5 + 0.5 * p11.z / r))
				st.add_vertex(p11)

				st.set_uv(Vector2(0.5 + 0.5 * p00.x / r, 0.5 + 0.5 * p00.z / r))
				st.add_vertex(p00)
				st.set_uv(Vector2(0.5 + 0.5 * p11.x / r, 0.5 + 0.5 * p11.z / r))
				st.add_vertex(p11)
				st.set_uv(Vector2(0.5 + 0.5 * p01.x / r, 0.5 + 0.5 * p01.z / r))
				st.add_vertex(p01)
	return st.commit()


static func _add_revolved_sheet(st: SurfaceTool, prof: Array, n_seg: int) -> void:
	# prof = Array of [radius, y, v_coord, aeration, weight]
	var m := prof.size()
	if m < 2:
		return
	for j in range(m - 1):
		var p0: Array = prof[j]
		var p1: Array = prof[j + 1]
		var r0 := float(p0[0])
		var y0 := float(p0[1])
		var v0 := float(p0[2])
		var c0 := Color(1.0, float(p0[3]), float(p0[4]), 1.0)
		var r1 := float(p1[0])
		var y1 := float(p1[1])
		var v1 := float(p1[2])
		var c1 := Color(1.0, float(p1[3]), float(p1[4]), 1.0)
		var dr := r1 - r0
		var dy := y1 - y0
		var t_len := maxf(1.0e-4, sqrt(dr * dr + dy * dy))
		# Outward normal of revolved profile (r(s), y(s)): (-dy, dr) normalized when falling/expanding
		var nr := -dy / t_len
		var ny := dr / t_len
		if nr < 0.0 and absf(dy) > 1.0e-4:
			nr = -nr
			ny = -ny
		for i in range(n_seg):
			var u0 := float(i) / float(n_seg)
			var u1 := float(i + 1) / float(n_seg)
			var a0 := u0 * TAU
			var a1 := u1 * TAU
			var ca0 := cos(a0)
			var sa0 := sin(a0)
			var ca1 := cos(a1)
			var sa1 := sin(a1)

			var v00 := Vector3(ca0 * r0, y0, sa0 * r0)
			var v10 := Vector3(ca1 * r0, y0, sa1 * r0)
			var v11 := Vector3(ca1 * r1, y1, sa1 * r1)
			var v01 := Vector3(ca0 * r1, y1, sa0 * r1)
			var n0 := Vector3(ca0 * nr, ny, sa0 * nr).normalized()
			var n1 := Vector3(ca1 * nr, ny, sa1 * nr).normalized()

			st.set_color(c0); st.set_normal(n0); st.set_uv(Vector2(u0, v0)); st.add_vertex(v00)
			st.set_color(c0); st.set_normal(n1); st.set_uv(Vector2(u1, v0)); st.add_vertex(v10)
			st.set_color(c1); st.set_normal(n1); st.set_uv(Vector2(u1, v1)); st.add_vertex(v11)

			st.set_color(c0); st.set_normal(n0); st.set_uv(Vector2(u0, v0)); st.add_vertex(v00)
			st.set_color(c1); st.set_normal(n1); st.set_uv(Vector2(u1, v1)); st.add_vertex(v11)
			st.set_color(c1); st.set_normal(n0); st.set_uv(Vector2(u0, v1)); st.add_vertex(v01)


static func _build_plume_mesh(spout_y: float, jet_h: float, basin_r: float, bowl_r: float, bowl_y: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_seg := 22

	# A. Central Rising Frothy Jet Spire (spout_y -> crest_y)
	var crest_y := spout_y + maxf(0.45, jet_h * 0.72)
	var foot_target_y := maxf(0.0, bowl_y) if (bowl_r > 0.18 and bowl_y > 0.15) else 0.0
	var noz_r := clampf(basin_r * 0.032, 0.035, 0.095)
	var spire_prof := []
	var n_up := 7
	for k in range(n_up + 1):
		var f := float(k) / float(n_up)
		var y := lerpf(spout_y - 0.04, crest_y, f)
		var rad := lerpf(noz_r, noz_r * 2.15, pow(f, 0.75)) * (1.0 - 0.25 * pow(f, 3.0))
		spire_prof.append([rad, y, f * 0.45, lerpf(0.75, 1.0, f), lerpf(0.95, 0.82, f)])
	_add_revolved_sheet(st, spire_prof, 16)

	# B. Parabolic Falling Water Bell / Plume from Crest down to Upper Bowl (or Basin)
	var land_r := clampf(bowl_r * 0.72 if (bowl_r > 0.18 and bowl_y > 0.15) else basin_r * 0.44, noz_r * 3.2, basin_r * 0.78)
	var bell_prof := []
	var n_arc := 10
	for k in range(n_arc + 1):
		var t := float(k) / float(n_arc)
		var rad := lerpf(noz_r * 1.45, land_r, t)
		# True ballistic parabola y(t) = crest_y - drop * t^2 with slight initial upward lip
		var rise_lip := 0.06 * sin(t * PI) * (1.0 - t)
		var y := crest_y + rise_lip - (crest_y - foot_target_y) * (t * t)
		var aer := clampf(0.85 - 0.55 * sin(t * PI) + 0.55 * pow(t, 2.2), 0.2, 1.0)
		var wt := lerpf(0.82, 0.58, t)
		bell_prof.append([rad, y, 0.20 + t * 0.80, aer, wt])
	_add_revolved_sheet(st, bell_prof, n_seg)

	# C. Upper-Bowl Rim Overflow Curtain (when 2-tier fountain has an upper bowl!)
	if bowl_r > 0.18 and bowl_y > 0.20:
		var veil_prof := []
		var n_veil := 9
		var rim_r := bowl_r * 0.96
		var veil_land_r := clampf(rim_r + 0.24 * sqrt(maxf(0.1, bowl_y)), rim_r + 0.08, basin_r * 0.82)
		for k in range(n_veil + 1):
			var t := float(k) / float(n_veil)
			var rad := lerpf(rim_r, veil_land_r, pow(t, 0.85))
			var y := bowl_y - bowl_y * (t * t)
			var aer := clampf(0.22 + 0.68 * pow(t, 1.6), 0.15, 0.95)
			var wt := lerpf(0.76, 0.52, t)
			veil_prof.append([rad, y, t, aer, wt])
		_add_revolved_sheet(st, veil_prof, n_seg)

	return st.commit()
