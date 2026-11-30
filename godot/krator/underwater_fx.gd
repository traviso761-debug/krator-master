# Full-screen 3D underwater optical post-process (Beer-Lambert absorption, turquoise scattering,
# 3D world-space projected sun caustics, subtle wave refraction, and partial-submergence meniscus).
class_name KratorUnderwaterFx
extends MeshInstance3D

const SHADER_CODE := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_test_disabled, depth_draw_never, fog_disabled;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform float water_local_y = -1e9;
uniform float submerge = 0.0;
uniform float wave_t = 0.0;
uniform float sun_day = 1.0;
uniform vec2 world_xz_ofs = vec2(0.0);

float uw_hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float uw_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(uw_hash(i), uw_hash(i + vec2(1.0, 0.0)), f.x),
		mix(uw_hash(i + vec2(0.0, 1.0)), uw_hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float uw_caustics(vec2 xz, float t) {
	vec2 uv1 = xz * 0.42 + vec2(t * 0.32, -t * 0.24);
	vec2 uv2 = xz * 0.61 + vec2(-t * 0.27, t * 0.36);
	float n1 = abs(uw_noise(uv1) * 2.0 - 1.0);
	float n2 = abs(uw_noise(uv2 + vec2(3.7, 9.1)) * 2.0 - 1.0);
	float c1 = pow(1.0 - clamp(n1, 0.0, 1.0), 4.5);
	float c2 = pow(1.0 - clamp(n2, 0.0, 1.0), 4.5);
	return clamp((c1 + c2) * 0.72, 0.0, 1.4);
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	if (submerge <= 0.001) {
		discard;
	}
	vec2 suv = SCREEN_UV;
	vec3 cam_pos = INV_VIEW_MATRIX[3].xyz;
	vec4 near_v = INV_PROJECTION_MATRIX * vec4(suv * 2.0 - 1.0, 1.0, 1.0);
	near_v.xyz /= max(1e-5, near_v.w);
	vec3 ray_w = normalize((INV_VIEW_MATRIX * vec4(near_v.xyz, 0.0)).xyz);

	// Meniscus wave height at the lens (~0.28 m in front of eye) so half-submerged cameras show a living waterline!
	vec2 lens_xz = cam_pos.xz + world_xz_ofs + ray_w.xz * 0.28;
	float wave_h = 0.022 * sin(lens_xz.x * 3.2 + wave_t * 2.4) + 0.015 * cos(lens_xz.y * 4.1 - wave_t * 1.9);
	float lens_y = cam_pos.y + ray_w.y * 0.28;
	float under_k = smoothstep(0.035, -0.025, lens_y - (water_local_y + wave_h));
	if (submerge >= 0.96) {
		under_k = 1.0;
	}
	float meniscus = exp(-pow((lens_y - (water_local_y + wave_h)) / 0.014, 2.0)) * step(0.02, submerge) * step(submerge, 0.98);
	if (under_k <= 0.002 && meniscus <= 0.01) {
		discard;
	}

	// Subtle underwater fluid wave refraction
	vec2 wob = vec2(
		sin(suv.y * 16.0 + wave_t * 2.1) + 0.5 * cos(suv.x * 23.0 - wave_t * 1.6),
		cos(suv.x * 14.0 - wave_t * 1.8) + 0.5 * sin(suv.y * 21.0 + wave_t * 2.3)
	) * (0.0028 * under_k);
	vec2 ruv = clamp(suv + wob, vec2(0.002), vec2(0.998));

	float raw_d = texture(depth_tex, ruv).r;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(ruv * 2.0 - 1.0, raw_d, 1.0);
	vp.xyz /= max(1e-6, vp.w);
	float dist = length(vp.xyz);
	bool is_sky = raw_d <= 1e-6 || dist > 1800.0;
	vec3 wp = (INV_VIEW_MATRIX * vec4(vp.xyz, 1.0)).xyz;

	// If looking up through the water surface at sky/mountains above water, limit underwater path length to surface crossing!
	float uw_dist = dist;
	if (wp.y > water_local_y + 0.05 && ray_w.y > 0.01) {
		float to_surf = max(0.0, (water_local_y - cam_pos.y) / ray_w.y);
		uw_dist = min(uw_dist, to_surf);
	} else if (is_sky) {
		uw_dist = ray_w.y > 0.02 ? min(28.0, max(0.4, (water_local_y - cam_pos.y) / ray_w.y)) : 38.0;
	}
	uw_dist = clamp(uw_dist, 0.0, 48.0);

	vec3 scene_col = textureLod(screen_tex, ruv, clamp(uw_dist * 0.045, 0.0, 1.6) * under_k).rgb;

	// Projected 3D sun caustics on submerged riverbed, boulders & bridge piers
	if (!is_sky && wp.y < water_local_y - 0.03) {
		float sub_d = clamp(water_local_y - wp.y, 0.0, 14.0);
		float caust = uw_caustics(wp.xz + world_xz_ofs + vec2(wp.y * 0.28, -wp.y * 0.18), wave_t);
		float fade_c = smoothstep(0.04, 0.45, sub_d) * (1.0 - smoothstep(7.0, 16.0, sub_d)) * (1.0 - smoothstep(14.0, 34.0, uw_dist));
		scene_col *= 1.0 + caust * fade_c * (0.48 * sun_day) * under_k;
	}

	// Beer-Lambert red-first spectral absorption + depth-graded glacial turquoise-cobalt in-scattering
	vec3 sigma_abs = vec3(0.24, 0.082, 0.052);
	vec3 trans = exp(-sigma_abs * uw_dist);
	float fog_k = 1.0 - exp(-0.072 * uw_dist);
	float up_glow = smoothstep(-0.45, 0.75, ray_w.y);
	float day_lum = mix(0.06, 1.0, sun_day);
	vec3 deep_scatter = vec3(0.010, 0.058, 0.088) * day_lum;
	vec3 shallow_scatter = vec3(0.045, 0.215, 0.255) * day_lum;
	vec3 scatter_col = mix(deep_scatter, shallow_scatter, up_glow);

	vec3 uw_col = scene_col * mix(vec3(1.0), vec3(0.68, 0.94, 1.02), 0.55) * trans + scatter_col * fog_k;
	// Subtle edge vignette underwater
	float vig = 1.0 - 0.16 * dot(suv - vec2(0.5), suv - vec2(0.5)) * 2.2 * under_k;
	uw_col *= vig;

	vec3 final_col = mix(scene_col, uw_col, under_k);
	final_col += vec3(0.24, 0.42, 0.48) * day_lum * meniscus;

	ALBEDO = final_col;
}
"""

var _mat: ShaderMaterial
var current_submerge := 0.0


func _init() -> void:
	name = "UnderwaterFx"
	var qm := QuadMesh.new()
	qm.size = Vector2(2.0, 2.0)
	qm.flip_faces = true
	mesh = qm
	extra_cull_margin = 16384.0
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	gi_mode = GeometryInstance3D.GI_MODE_DISABLED

	var sh := Shader.new()
	sh.code = SHADER_CODE
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_mat.render_priority = 120
	material_override = _mat
	visible = false


func update_state(cam_local_y: float, water_local_y: float, wave_t: float, sun_day: float, world_xz_ofs := Vector2.ZERO) -> void:
	if not is_finite(water_local_y):
		current_submerge = 0.0
		visible = false
		return
	var depth := water_local_y - cam_local_y
	current_submerge = clampf((depth + 0.14) / 0.28, 0.0, 1.0)
	if current_submerge <= 0.002:
		visible = false
		return
	visible = true
	_mat.set_shader_parameter("water_local_y", water_local_y)
	_mat.set_shader_parameter("submerge", current_submerge)
	_mat.set_shader_parameter("wave_t", wave_t)
	_mat.set_shader_parameter("sun_day", clampf(sun_day, 0.0, 1.2))
	_mat.set_shader_parameter("world_xz_ofs", world_xz_ofs)
