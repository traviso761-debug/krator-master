class_name KStalkerSandFx
extends Node3D
## Phased sand-ambush visual effects for `KCombatStalker` (`res://krator/fx/stalker_sand_fx.gd`).
## Synchronized beat-for-beat to the 5-beat `ambush_rise` clip (`1.10 s`) in `stalker_rigs.glb`:
##   - BURIED (`enter_buried`): low wind-rippled desert sand mound concealing the folded chassis
##     (leaving the +0.08 m dorsal sensor fin / harpoon tip proud) plus subtle intermittent dry-sand
##     trickle ("the sand moves where there is no wind").
##   - Beat 1 (`0.00..0.14 s`, seismic tell): mound shudders, radial stress cracks open, crimson
##     sensor light ignites beneath the sand, fine grit spouts along the fracture.
##   - Beat 2 (`0.14..0.44 s`, breach): upward desert-sand geyser, tumbling sand-crust clods flung
##     radially outward, low dust skirt rolling out to ~3.2 m, mound collapses into a scoured crater rim.
##   - Beat 3 (`0.34..0.92 s`, vault flare): fine dry sand cascades off the elevated white carapace
##     and scythe blades / harpoon barrels as the machine shakes clean mid-air.
##   - Beat 4 (`0.68..0.74 s`, foot-plant): staggered L/R ground dust puffs at the planted 3-clawed feet.
##   - Post-rise: crater rim lingers for `crater_hold_s` and fades smoothly without leaving clutter.
##
## Usage:
##   var sfx := KStalkerSandFx.new()
##   stalker.add_child(sfx)
##   sfx.setup(Color(0.76, 0.64, 0.46))
##   sfx.enter_buried()
##   sfx.trigger_rise()
##   sfx.step_rise(phase_elapsed, dt)

const MOUND_SHADER_CODE := """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 sand_color : source_color = vec3(0.76, 0.64, 0.46);
uniform float collapse = 0.0;        // 0.0 = concealed dome mound, 1.0 = erupted crater rim
uniform float crack_amount = 0.0;    // 0.0..1.0 radial fracture darkening during seismic tell
uniform float quake_amp = 0.0;       // vertex shudder amplitude in metres
uniform float quake_phase = 0.0;     // high-frequency shudder phase
uniform float fade = 1.0;            // 1.0 visible -> 0.0 faded crater rim

varying float v_rad;
varying vec2 v_local_xz;
varying float v_rim_factor;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.53);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float mound_height(vec2 xz) {
	float r = clamp(length(xz) / 1.15, 0.0, 1.0);
	float ang = atan(xz.y, xz.x);
	float rough_h = (vnoise(xz * 2.6 + vec2(3.1, 1.7)) - 0.5) * 0.035;
	float ripple = sin(xz.x * 13.0 + xz.y * 5.0) * 0.006 * (1.0 - r);
	float dome = pow(max(0.0, 1.0 - r * r), 1.65) * 0.145 + rough_h * (1.0 - r) + ripple;
	float pit = -0.055 * exp(-pow(r / 0.36, 2.0));
	float rim_bump = exp(-pow((r - 0.68) / 0.21, 2.0)) * (0.085 + 0.025 * sin(ang * 5.0 + 1.1));
	float crater = (pit + rim_bump) * (1.0 - smoothstep(0.88, 1.0, r));
	float h = mix(dome, crater, clamp(collapse, 0.0, 1.0));
	float shake = sin(quake_phase + xz.x * 11.0 + xz.y * 9.0) * quake_amp * (1.0 - r);
	return h + shake - (1.0 - fade) * 0.05;
}

void vertex() {
	v_local_xz = VERTEX.xz;
	float r = clamp(length(VERTEX.xz) / 1.15, 0.0, 1.0);
	v_rad = r;
	float ang = atan(VERTEX.z, VERTEX.x);
	float rim_bump = exp(-pow((r - 0.68) / 0.21, 2.0)) * (0.085 + 0.025 * sin(ang * 5.0 + 1.1));

	float h = mound_height(VERTEX.xz);
	float eps = 0.04;
	float hx = mound_height(VERTEX.xz + vec2(eps, 0.0));
	float hz = mound_height(VERTEX.xz + vec2(0.0, eps));
	VERTEX.y = h;
	NORMAL = normalize(vec3(h - hx, eps, h - hz));
	v_rim_factor = rim_bump / 0.11;
}

void fragment() {
	float r = v_rad;
	float grain = vnoise(v_local_xz * 32.0) * 0.55 + vnoise(v_local_xz * 78.0 + 4.3) * 0.45;
	float ripple = 0.5 + 0.5 * sin(v_local_xz.x * 16.0 + v_local_xz.y * 6.0 + grain * 1.4);

	// Radial fracture cracks opening from the center during Beat 1 seismic tell
	float ang = atan(v_local_xz.y, v_local_xz.x);
	float spokes = abs(sin(ang * 3.5 + vnoise(v_local_xz * 4.0) * 1.3));
	float crack_line = (1.0 - smoothstep(0.0, 0.14 * crack_amount, spokes)) * smoothstep(0.82, 0.12, r) * crack_amount;

	// Darkened damp/disturbed inner pit sand after eruption
	float pit_dark = exp(-pow(r / 0.48, 2.0)) * collapse * 0.34;
	vec3 col = sand_color * (0.88 + 0.18 * grain + 0.06 * ripple);
	col = mix(col, sand_color * 0.42, clamp(pit_dark + crack_line * 0.65, 0.0, 0.78));
	// Sunlit bright dry crest on displaced crater rim
	col = mix(col, sand_color * 1.12, clamp(v_rim_factor * collapse * 0.35, 0.0, 0.35));

	// Soft feather at outer boundary so the mound blends into terrain without a hard ring
	float edge_alpha = (1.0 - smoothstep(0.76, 1.0, r)) * fade;
	if (edge_alpha < 0.01) {
		discard;
	}
	ALBEDO = col;
	ROUGHNESS = clamp(0.86 + (0.5 - grain) * 0.12, 0.72, 0.98);
	METALLIC = 0.0;
	ALPHA = edge_alpha;
}
"""

static var _mound_shader: Shader = null
static var _mound_mesh: ArrayMesh = null
static var _clod_mesh: ArrayMesh = null

@export var sand_color: Color = Color(0.76, 0.64, 0.46)
@export var crater_hold_s: float = 14.0
@export var crater_fade_s: float = 4.0

var _mound: MeshInstance3D = null
var _mound_mat: ShaderMaterial = null
var _tell_trickle: CPUParticles3D = null
var _geyser: CPUParticles3D = null
var _clods: CPUParticles3D = null
var _skirt: CPUParticles3D = null
var _shed: CPUParticles3D = null
var _foot_l: CPUParticles3D = null
var _foot_r: CPUParticles3D = null
var _tornado_dust: CPUParticles3D = null
var _sensor_light: OmniLight3D = null

var _built := false
var _buried_t := 0.0
var _rise_t := -1.0
var _post_rise_t := -1.0
var _did_geyser := false
var _did_clods := false
var _did_skirt := false
var _did_foot_l := false
var _did_foot_r := false
var _shed_active := false


static func _get_mound_shader() -> Shader:
	if _mound_shader == null:
		_mound_shader = Shader.new()
		_mound_shader.code = MOUND_SHADER_CODE
	return _mound_shader


static func _get_mound_mesh() -> ArrayMesh:
	if _mound_mesh != null:
		return _mound_mesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_ang := 28
	var n_rad := 10
	var max_r := 1.15
	# Center vertex (index 0)
	st.set_uv(Vector2(0.5, 0.5))
	st.set_normal(Vector3.UP)
	st.add_vertex(Vector3.ZERO)
	for ri in range(1, n_rad + 1):
		var frac := float(ri) / float(n_rad)
		var r := max_r * frac
		for ai in range(n_ang):
			var ang := TAU * float(ai) / float(n_ang)
			var x := cos(ang) * r
			var z := sin(ang) * r
			st.set_uv(Vector2(0.5 + 0.5 * x / max_r, 0.5 + 0.5 * z / max_r))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(x, 0.0, z))
	# Inner triangle fan (Godot CW front-face when viewed from +Y down)
	for ai in range(n_ang):
		var a1 := 1 + ai
		var a2 := 1 + ((ai + 1) % n_ang)
		st.add_index(0)
		st.add_index(a1)
		st.add_index(a2)
	# Concentric rings (Godot CW front-face when viewed from +Y down)
	for ri in range(1, n_rad):
		var row0 := 1 + (ri - 1) * n_ang
		var row1 := 1 + ri * n_ang
		for ai in range(n_ang):
			var next_a := (ai + 1) % n_ang
			var i00 := row0 + ai
			var i01 := row0 + next_a
			var i10 := row1 + ai
			var i11 := row1 + next_a
			st.add_index(i00)
			st.add_index(i10)
			st.add_index(i11)
			st.add_index(i00)
			st.add_index(i11)
			st.add_index(i01)
	st.generate_normals()
	_mound_mesh = st.commit()
	return _mound_mesh


static func _get_clod_mesh() -> ArrayMesh:
	if _clod_mesh != null:
		return _clod_mesh
	# Irregular faceted octahedron sand-crust chunk (~5 cm), Godot CW outward winding
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var v := [
		Vector3(0.0, 0.028, 0.0),
		Vector3(0.036, 0.004, 0.012),
		Vector3(-0.008, -0.002, 0.034),
		Vector3(-0.034, 0.006, -0.006),
		Vector3(0.010, -0.004, -0.032),
		Vector3(0.0, -0.024, 0.0),
	]
	var faces := [
		[0, 1, 2], [0, 2, 3], [0, 3, 4], [0, 4, 1],
		[5, 2, 1], [5, 3, 2], [5, 4, 3], [5, 1, 4],
	]
	for f: Array in faces:
		var p0: Vector3 = v[int(f[0])]
		var p1: Vector3 = v[int(f[1])]
		var p2: Vector3 = v[int(f[2])]
		var n := (p2 - p0).cross(p1 - p0).normalized()
		for p: Vector3 in [p0, p1, p2]:
			st.set_normal(n)
			st.add_vertex(p)
	_clod_mesh = st.commit()
	return _clod_mesh


func setup(p_sand_color: Color = Color(0.76, 0.64, 0.46)) -> KStalkerSandFx:
	sand_color = p_sand_color
	name = "StalkerSandFx"
	if not KFxSwitch.on("stalker_ambush_fx"):
		return self
	if _built:
		_apply_sand_color()
		return self
	_built = true

	# 1. Contoured desert sand mound (collapses into crater rim on breach)
	_mound = MeshInstance3D.new()
	_mound.name = "SandMound"
	_mound.mesh = _get_mound_mesh()
	_mound_mat = ShaderMaterial.new()
	_mound_mat.shader = _get_mound_shader()
	_mound_mat.set_shader_parameter("sand_color", sand_color)
	_mound_mat.set_shader_parameter("collapse", 0.0)
	_mound_mat.set_shader_parameter("crack_amount", 0.0)
	_mound_mat.set_shader_parameter("quake_amp", 0.0)
	_mound_mat.set_shader_parameter("fade", 1.0)
	_mound.material_override = _mound_mat
	_mound.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_mound)

	# 2. Subtle dry-sand trickle while buried ("the sand moves where there is no wind")
	var c_dark := sand_color.darkened(0.18)
	var c_light := sand_color.lightened(0.16)
	_tell_trickle = KCombatFx.puff({
		"kind": 1,
		"c": [sand_color, Color(sand_color, 0.36), c_light],
		"amount": 10,
		"life": 1.15,
		"speed": 0.42,
		"up": -1.4,
		"size": Vector2(0.24, 0.24),
		"box": Vector3(0.42, 0.04, 0.42),
		"at": Vector3(0.0, 0.12, 0.0),
		"spread": 75.0,
		"damping": 0.8,
		"grow": 1.4,
		"mix": true,
	})
	_tell_trickle.name = "BuriedTellTrickle"
	_tell_trickle.emitting = false
	add_child(_tell_trickle)

	# 3. Beat 2 explosive sand geyser (upward billowing sand fountain arching back to earth)
	_geyser = KCombatFx.puff({
		"kind": 1,
		"c": [c_dark, Color(sand_color, 0.78), c_light],
		"amount": 64,
		"life": 1.35,
		"speed": 6.8,
		"up": -11.5,
		"size": Vector2(0.72, 0.72),
		"box": Vector3(0.55, 0.08, 0.55),
		"at": Vector3(0.0, 0.10, 0.0),
		"spread": 36.0,
		"damping": 1.4,
		"grow": 2.35,
		"mix": true,
	})
	_geyser.name = "SandGeyser"
	_geyser.one_shot = true
	_geyser.explosiveness = 0.82
	_geyser.emitting = false
	add_child(_geyser)

	# 4. Beat 2 tumbling sand-crust clods flung radially outward by bursting limbs/blades
	_clods = CPUParticles3D.new()
	_clods.name = "SandClods"
	_clods.amount = 42
	_clods.lifetime = 1.05
	_clods.one_shot = true
	_clods.explosiveness = 0.88
	_clods.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_clods.emission_box_extents = Vector3(0.52, 0.06, 0.52)
	_clods.direction = Vector3(0.0, 1.0, 0.0)
	_clods.spread = 48.0
	_clods.initial_velocity_min = 3.2
	_clods.initial_velocity_max = 6.6
	_clods.gravity = Vector3(0.0, -14.5, 0.0)
	_clods.angular_velocity_min = -420.0
	_clods.angular_velocity_max = 420.0
	_clods.scale_amount_min = 0.65
	_clods.scale_amount_max = 1.75
	_clods.position = Vector3(0.0, 0.12, 0.0)
	var clod_m := _get_clod_mesh().duplicate() as ArrayMesh
	var clod_mat := StandardMaterial3D.new()
	clod_mat.albedo_color = sand_color.darkened(0.08)
	clod_mat.roughness = 0.94
	clod_mat.metallic = 0.0
	clod_m.surface_set_material(0, clod_mat)
	_clods.mesh = clod_m
	_clods.emitting = false
	add_child(_clods)

	# 5. Beat 2 low radial dust skirt rolling outward along the ground
	_skirt = KCombatFx.puff({
		"kind": 1,
		"c": [sand_color, Color(sand_color, 0.66), c_light],
		"amount": 44,
		"life": 2.2,
		"speed": 4.4,
		"up": 0.25,
		"size": Vector2(1.05, 1.05),
		"box": Vector3(0.45, 0.05, 0.45),
		"at": Vector3(0.0, 0.18, 0.0),
		"spread": 180.0,
		"damping": 2.8,
		"grow": 2.4,
		"mix": true,
	})
	_skirt.name = "SandSkirt"
	_skirt.direction = Vector3(1.0, 0.08, 0.0)
	_skirt.flatness = 0.90
	_skirt.one_shot = true
	_skirt.explosiveness = 0.88
	_skirt.emitting = false
	add_child(_skirt)

	# 6. Beat 3 chassis sand-shedding cascade (fine grit streaming off raised enamel shells & blades)
	_shed = KCombatFx.puff({
		"kind": 1,
		"c": [sand_color, Color(sand_color, 0.50), c_light],
		"amount": 38,
		"life": 0.72,
		"speed": 1.15,
		"up": -7.8,
		"size": Vector2(0.34, 0.34),
		"box": Vector3(0.58, 0.42, 0.42),
		"at": Vector3(0.0, 1.38, 0.05),
		"spread": 115.0,
		"damping": 0.4,
		"grow": 1.65,
		"mix": true,
	})
	_shed.name = "ChassisSandShed"
	_shed.emitting = false
	add_child(_shed)

	# 7. Beat 4 twin staggered foot-plant dust puffs at x = +/-0.26 m
	_foot_l = _make_foot_puff("FootPlantDustL", Vector3(0.26, 0.06, 0.04), sand_color, c_light)
	_foot_r = _make_foot_puff("FootPlantDustR", Vector3(-0.26, 0.06, 0.04), sand_color, c_light)
	add_child(_foot_l)
	add_child(_foot_r)

	# 7b. Blade Tornado swirling ground dust vortex (kicked up during high-RPM hip-hinge spin)
	_tornado_dust = KCombatFx.puff({
		"kind": 1,
		"c": [sand_color, Color(sand_color, 0.62), c_light],
		"amount": 52,
		"life": 0.95,
		"speed": 3.4,
		"up": 0.95,
		"size": Vector2(0.76, 0.76),
		"box": Vector3(0.95, 0.14, 0.95),
		"at": Vector3(0.0, 0.22, 0.0),
		"spread": 180.0,
		"damping": 2.2,
		"grow": 2.1,
		"mix": true,
	})
	_tornado_dust.name = "BladeTornadoVortexDust"
	_tornado_dust.direction = Vector3(1.0, 0.25, 0.0)
	_tornado_dust.flatness = 0.72
	_tornado_dust.emitting = false
	add_child(_tornado_dust)

	# 8. Crimson cyclops sensor wake-up flare light
	_sensor_light = OmniLight3D.new()
	_sensor_light.name = "AmbushSensorFlare"
	_sensor_light.light_color = Color(1.0, 0.24, 0.14)
	_sensor_light.omni_range = 3.2
	_sensor_light.light_energy = 0.0
	_sensor_light.position = Vector3(0.0, 0.22, 0.18)
	add_child(_sensor_light)

	return self


static func _make_foot_puff(p_name: String, at: Vector3, c_main: Color, c_light: Color) -> CPUParticles3D:
	var p := KCombatFx.puff({
		"kind": 1,
		"c": [c_main, Color(c_main, 0.58), c_light],
		"amount": 16,
		"life": 0.95,
		"speed": 2.1,
		"up": 0.2,
		"size": Vector2(0.46, 0.46),
		"box": Vector3(0.10, 0.03, 0.14),
		"at": at,
		"spread": 180.0,
		"damping": 3.4,
		"grow": 1.9,
		"mix": true,
	})
	p.name = p_name
	p.direction = Vector3(1.0, 0.12, 0.0)
	p.flatness = 0.88
	p.one_shot = true
	p.explosiveness = 0.92
	p.emitting = false
	return p


func _apply_sand_color() -> void:
	if _mound_mat != null:
		_mound_mat.set_shader_parameter("sand_color", sand_color)
	if _clods != null and _clods.mesh != null and _clods.mesh.surface_get_material(0) is StandardMaterial3D:
		(_clods.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = sand_color.darkened(0.08)


func enter_buried() -> void:
	if not _built:
		setup(sand_color)
	if not _built:
		return
	_buried_t = 0.0
	_rise_t = -1.0
	_post_rise_t = -1.0
	_did_geyser = false
	_did_clods = false
	_did_skirt = false
	_did_foot_l = false
	_did_foot_r = false
	_shed_active = false
	if _mound != null:
		_mound.top_level = false
		_mound.transform = Transform3D.IDENTITY
		_mound.visible = true
	for p: CPUParticles3D in [_geyser, _clods, _skirt]:
		if p != null:
			p.top_level = false
	if _mound_mat != null:
		_mound_mat.set_shader_parameter("collapse", 0.0)
		_mound_mat.set_shader_parameter("crack_amount", 0.0)
		_mound_mat.set_shader_parameter("quake_amp", 0.0)
		_mound_mat.set_shader_parameter("fade", 1.0)
	if _tell_trickle != null:
		_tell_trickle.emitting = true
	if _shed != null:
		_shed.emitting = false
	if _sensor_light != null:
		_sensor_light.light_energy = 0.0


func _pin_to_ambush_spot(n: Node3D, local_offset: Vector3 = Vector3.ZERO) -> void:
	if n == null or not is_inside_tree():
		return
	var xf := global_transform
	xf.origin = global_transform * local_offset
	n.top_level = true
	n.global_transform = xf


func trigger_rise() -> void:
	if not _built:
		setup(sand_color)
	if not _built:
		return
	_rise_t = 0.0
	_post_rise_t = -1.0
	_did_geyser = false
	_did_clods = false
	_did_skirt = false
	_did_foot_l = false
	_did_foot_r = false
	_shed_active = false
	if _mound != null:
		_mound.visible = true
		_pin_to_ambush_spot(_mound)
	if _tell_trickle != null:
		_tell_trickle.emitting = true


func step_buried(dt: float) -> void:
	if not _built:
		return
	_buried_t += maxf(dt, 0.0)
	# Subtle periodic micro-heave while buried ("the sand moves where there is no wind")
	var pulse := maxf(0.0, sin(_buried_t * 1.45) - 0.55) * 2.2
	if _mound_mat != null:
		_mound_mat.set_shader_parameter("quake_amp", 0.004 * pulse)
		_mound_mat.set_shader_parameter("quake_phase", _buried_t * 6.0)
	if _tell_trickle != null:
		_tell_trickle.emitting = pulse > 0.15


func step_rise(elapsed_s: float, dt: float) -> void:
	if not _built:
		return
	_rise_t = elapsed_s
	var t := clampf(elapsed_s, 0.0, 1.5)

	# Beat 1 (0.00..0.14 s): Seismic shudder & radial sand-crust fractures
	var crack_u := clampf(t / 0.14, 0.0, 1.0)
	var quake_env := clampf(t / 0.04, 0.0, 1.0) * (1.0 - clampf((t - 0.13) / 0.14, 0.0, 1.0))
	# Beat 2 (0.13..0.38 s): Mound rapidly collapses into a pushed-out crater rim
	var collapse_u := clampf((t - 0.13) / 0.26, 0.0, 1.0)
	collapse_u = collapse_u * collapse_u * (3.0 - 2.0 * collapse_u)

	if _mound_mat != null:
		_mound_mat.set_shader_parameter("crack_amount", crack_u * (1.0 - collapse_u * 0.5))
		_mound_mat.set_shader_parameter("quake_amp", 0.022 * quake_env)
		_mound_mat.set_shader_parameter("quake_phase", t * 68.0)
		_mound_mat.set_shader_parameter("collapse", collapse_u)
		_mound_mat.set_shader_parameter("fade", 1.0)

	# Beat 2 fire one-shots right as the carapace breaches the sand surface
	if not _did_geyser and t >= 0.12:
		_did_geyser = true
		if _tell_trickle != null:
			_tell_trickle.emitting = false
		if _geyser != null:
			_pin_to_ambush_spot(_geyser, Vector3(0.0, 0.10, 0.0))
			_geyser.restart()
			_geyser.emitting = true
	if not _did_clods and t >= 0.14:
		_did_clods = true
		if _clods != null:
			_pin_to_ambush_spot(_clods, Vector3(0.0, 0.12, 0.0))
			_clods.restart()
			_clods.emitting = true
	if not _did_skirt and t >= 0.16:
		_did_skirt = true
		if _skirt != null:
			_pin_to_ambush_spot(_skirt, Vector3(0.0, 0.18, 0.0))
			_skirt.restart()
			_skirt.emitting = true

	# Beat 3 (0.34..0.90 s): Continuous dry sand shedding off raised enamel carapace & blades
	var want_shed := t >= 0.34 and t <= 0.90
	if want_shed != _shed_active:
		_shed_active = want_shed
		if _shed != null:
			_shed.emitting = want_shed

	# Beat 4 (0.68 s Left, 0.72 s Right): Staggered digitigrade foot-plant dust puffs
	if not _did_foot_l and t >= 0.68:
		_did_foot_l = true
		if _foot_l != null:
			_foot_l.restart()
			_foot_l.emitting = true
	if not _did_foot_r and t >= 0.72:
		_did_foot_r = true
		if _foot_r != null:
			_foot_r.restart()
			_foot_r.emitting = true

	# Crimson sensor eye ignition light rising with the head then settling
	if _sensor_light != null:
		var flare := exp(-pow((t - 0.28) / 0.22, 2.0)) * 2.2
		_sensor_light.light_energy = flare
		_sensor_light.position.y = lerpf(0.18, 1.48, clampf((t - 0.12) / 0.36, 0.0, 1.0))

	if t >= 1.10 and _post_rise_t < 0.0:
		_post_rise_t = 0.0
	if _post_rise_t >= 0.0:
		step_post_rise(dt)


func step_bury(elapsed_s: float, _dt: float) -> void:
	if not _built:
		return
	var u := clampf(elapsed_s / 1.30, 0.0, 1.0)
	if _mound != null:
		_mound.top_level = false
		_mound.transform = Transform3D.IDENTITY
		_mound.visible = true
	if _mound_mat != null:
		_mound_mat.set_shader_parameter("collapse", 1.0 - u)
		_mound_mat.set_shader_parameter("crack_amount", 0.35 * sin(PI * u))
		_mound_mat.set_shader_parameter("quake_amp", 0.012 * sin(PI * u))
		_mound_mat.set_shader_parameter("quake_phase", elapsed_s * 34.0)
		_mound_mat.set_shader_parameter("fade", clampf(u * 2.2, 0.0, 1.0))
	if _tell_trickle != null:
		_tell_trickle.emitting = u > 0.15 and u < 0.92


func step_post_rise(dt: float) -> void:
	if not _built:
		return
	if _shed_active and _shed != null:
		_shed_active = false
		_shed.emitting = false
	if _sensor_light != null and _sensor_light.light_energy > 0.0:
		_sensor_light.light_energy = maxf(0.0, _sensor_light.light_energy - dt * 5.0)
	if _post_rise_t < 0.0:
		_post_rise_t = 0.0
	_post_rise_t += maxf(dt, 0.0)
	var ft := _post_rise_t - crater_hold_s
	if ft > 0.0:
		var fade_v := 1.0 - clampf(ft / maxf(crater_fade_s, 0.01), 0.0, 1.0)
		if _mound_mat != null:
			_mound_mat.set_shader_parameter("fade", fade_v)
		if fade_v <= 0.005 and _mound != null:
			_mound.visible = false


func step_tornado(elapsed_s: float) -> void:
	if not _built:
		return
	var spinning := elapsed_s >= 0.24 and elapsed_s <= 1.48
	if _tornado_dust != null:
		_tornado_dust.emitting = spinning
	if _sensor_light != null:
		var glow := clampf(sin(PI * clampf((elapsed_s - 0.22) / 1.28, 0.0, 1.0)), 0.0, 1.0)
		_sensor_light.light_energy = 1.8 * glow
		_sensor_light.position = Vector3(0.0, 1.38, 0.0)


func stop_tornado() -> void:
	if _tornado_dust != null:
		_tornado_dust.emitting = false
	if _sensor_light != null:
		_sensor_light.light_energy = 0.0
