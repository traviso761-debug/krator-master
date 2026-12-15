# Full-screen 3D underwater optical post-process (Beer-Lambert wavelength absorption, basin-specific
# shallow/deep scattering, 3D world-space projected sun caustics, subtle wave refraction, partial-submergence
# meniscus, C2-quintic noise, chemocline veil tinting, and 3D breathable air-pocket sphere/bell cutouts).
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

uniform vec3 sigma_abs_u = vec3(0.24, 0.082, 0.052);
uniform vec3 shallow_scatter_u = vec3(0.045, 0.215, 0.255);
uniform vec3 deep_scatter_u = vec3(0.010, 0.058, 0.088);
uniform vec3 filter_tint_u = vec3(0.68, 0.94, 1.02);
uniform float fog_rate_u = 0.072;
uniform float max_uw_dist_u = 48.0;
uniform float caustic_max_d_u = 18.0;
uniform vec3 veil_tint_u = vec3(0.72, 0.54, 0.60);
uniform float veil_band_u = 0.0;

uniform int air_pocket_count = 0;
uniform vec4 air_pockets[8]; // xyz = world center, w = radius (m)

float uw_hash(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	return fract(sin(dot(pm, vec2(127.1, 311.7))) * 43758.5453123);
}

float uw_noise(vec2 p) {
	vec2 pm = mod(p, 4096.0);
	vec2 i = floor(pm);
	vec2 f = fract(pm);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(
		mix(uw_hash(i), uw_hash(i + vec2(1.0, 0.0)), u.x),
		mix(uw_hash(i + vec2(0.0, 1.0)), uw_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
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

float air_pocket_path_inside(vec3 ro, vec3 rd, float max_d) {
	float cut = 0.0;
	for (int i = 0; i < 8; i++) {
		if (i >= air_pocket_count) {
			break;
		}
		vec3 c = air_pockets[i].xyz;
		float r = air_pockets[i].w;
		if (r <= 0.05) {
			continue;
		}
		vec3 oc = ro - c;
		float b = dot(oc, rd);
		float c2 = dot(oc, oc) - r * r;
		float disc = b * b - c2;
		if (disc > 0.0) {
			float sq = sqrt(disc);
			float t0 = max(0.0, -b - sq);
			float t1 = min(max_d, -b + sq);
			if (t1 > t0) {
				cut += (t1 - t0);
			}
		}
	}
	return min(cut, max_d);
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

	// Check if camera lens sits inside a breathable air pocket (Diving Bell, Spider-Silk Air-Bell, or Submersible Cockpit)
	bool lens_in_air = false;
	vec3 lens_p = cam_pos + ray_w * 0.28;
	for (int i = 0; i < 8; i++) {
		if (i >= air_pocket_count) {
			break;
		}
		if (length(lens_p - air_pockets[i].xyz) < air_pockets[i].w) {
			lens_in_air = true;
		}
	}

	vec2 lens_xz = cam_pos.xz + world_xz_ofs + ray_w.xz * 0.28;
	float wave_h = 0.022 * sin(lens_xz.x * 3.2 + wave_t * 2.4) + 0.015 * cos(lens_xz.y * 4.1 - wave_t * 1.9);
	float lens_y = lens_p.y;
	float under_k = smoothstep(0.035, -0.025, lens_y - (water_local_y + wave_h));
	if (submerge >= 0.96) {
		under_k = 1.0;
	}
	float meniscus = exp(-pow((lens_y - (water_local_y + wave_h)) / 0.014, 2.0)) * step(0.02, submerge) * step(submerge, 0.98);
	if (under_k <= 0.002 && meniscus <= 0.01) {
		discard;
	}

	float wob_scale = lens_in_air ? 0.0004 : 0.0024;
	vec2 wob = vec2(
		sin(suv.y * 16.0 + wave_t * 2.1) + 0.5 * cos(suv.x * 23.0 - wave_t * 1.6),
		cos(suv.x * 14.0 - wave_t * 1.8) + 0.5 * sin(suv.y * 21.0 + wave_t * 2.3)
	) * (wob_scale * under_k);
	vec2 ruv = clamp(suv + wob, vec2(0.002), vec2(0.998));

	float raw_d = texture(depth_tex, ruv).r;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(ruv * 2.0 - 1.0, raw_d, 1.0);
	vp.xyz /= max(1e-6, vp.w);
	float dist = length(vp.xyz);
	bool is_sky = raw_d <= 1e-6 || dist > 2600.0;
	vec3 wp = (INV_VIEW_MATRIX * vec4(vp.xyz, 1.0)).xyz;

	float uw_dist = dist;
	if (wp.y > water_local_y + 0.05 && ray_w.y > 0.01) {
		float to_surf = max(0.0, (water_local_y - cam_pos.y) / ray_w.y);
		uw_dist = min(uw_dist, to_surf);
	} else if (is_sky) {
		uw_dist = ray_w.y > 0.02 ? min(max_uw_dist_u * 0.72, max(0.4, (water_local_y - cam_pos.y) / ray_w.y)) : max_uw_dist_u * 0.88;
	}
	// Subtract dry air path inside breathable air-bell / diving-bell / submersible cockpit spheres!
	if (air_pocket_count > 0) {
		uw_dist = max(0.0, uw_dist - air_pocket_path_inside(cam_pos, ray_w, uw_dist));
	}
	uw_dist = clamp(uw_dist, 0.0, max_uw_dist_u);

	vec3 scene_col = textureLod(screen_tex, ruv, clamp(uw_dist * 0.032, 0.0, 1.4) * under_k).rgb;

	if (!is_sky && caustic_max_d_u > 0.5 && wp.y < water_local_y - 0.03) {
		float sub_d = water_local_y - wp.y;
		if (sub_d < caustic_max_d_u) {
			float caust = uw_caustics(wp.xz + world_xz_ofs + vec2(wp.y * 0.28, -wp.y * 0.18), wave_t);
			float fade_c = smoothstep(0.04, 0.45, sub_d) * (1.0 - smoothstep(caustic_max_d_u * 0.45, caustic_max_d_u, sub_d)) * (1.0 - smoothstep(18.0, 46.0, uw_dist));
			scene_col *= 1.0 + caust * fade_c * (0.46 * sun_day) * under_k;
		}
	}

	vec3 trans = exp(-sigma_abs_u * uw_dist);
	float fog_k = 1.0 - exp(-fog_rate_u * (1.0 + veil_band_u * 2.2) * uw_dist);
	float up_glow = smoothstep(-0.45, 0.75, ray_w.y);
	// Strictly zero nocturnal self-emission: night ambient scatter drops cleanly with sun_day (`0.0` in abyssal dark!)
	float day_lum = clamp(sun_day, 0.0, 1.2);
	vec3 scatter_col = mix(deep_scatter_u, shallow_scatter_u, up_glow) * day_lum;
	if (veil_band_u > 0.01) {
		scatter_col = mix(scatter_col, veil_tint_u * (0.04 + 0.22 * day_lum), clamp(veil_band_u * 0.85, 0.0, 0.9));
	}

	vec3 uw_col = scene_col * mix(vec3(1.0), filter_tint_u, clamp(uw_dist * 0.04, 0.0, 0.58)) * trans + scatter_col * fog_k;
	float vig = 1.0 - 0.14 * dot(suv - vec2(0.5), suv - vec2(0.5)) * 2.1 * under_k * (lens_in_air ? 0.25 : 1.0);
	uw_col *= vig;

	vec3 final_col = mix(scene_col, uw_col, under_k);
	final_col += shallow_scatter_u * 1.8 * day_lum * meniscus;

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
	# Render immediately after the opaque pass (-120) so transparent meshes (chemoclines, silk air-bells,
	# selenite megacrystals, frost brinicles, and hydrothermal GPUParticles3D plumes at priority >= 0) draw on top!
	_mat.render_priority = -120
	material_override = _mat
	visible = false


func reset_defaults() -> void:
	if _mat == null:
		return
	_mat.set_shader_parameter("sigma_abs_u", Vector3(0.24, 0.082, 0.052))
	_mat.set_shader_parameter("shallow_scatter_u", Vector3(0.045, 0.215, 0.255))
	_mat.set_shader_parameter("deep_scatter_u", Vector3(0.010, 0.058, 0.088))
	_mat.set_shader_parameter("filter_tint_u", Vector3(0.68, 0.94, 1.02))
	_mat.set_shader_parameter("fog_rate_u", 0.072)
	_mat.set_shader_parameter("max_uw_dist_u", 48.0)
	_mat.set_shader_parameter("caustic_max_d_u", 18.0)
	_mat.set_shader_parameter("veil_band_u", 0.0)
	_mat.set_shader_parameter("air_pocket_count", 0)


func configure_column(col: Dictionary, air_pockets: Array = []) -> void:
	if _mat == null:
		return
	var sig: Vector3 = col.get("sigma_abs", Vector3(0.22, 0.068, 0.048))
	var secchi := maxf(8.0, float(col.get("secchi_m", 28.0)))
	# Scale post-process optical thickness inversely with basin Secchi clarity so 65 m Baikal & 58 m Karst throw clear beams!
	var opt_scale := clampf(26.0 / secchi, 0.36, 1.45)
	_mat.set_shader_parameter("sigma_abs_u", sig * (0.42 * opt_scale))
	_mat.set_shader_parameter("shallow_scatter_u", col.get("scatter_shallow", Vector3(0.04, 0.20, 0.24)))
	_mat.set_shader_parameter("deep_scatter_u", col.get("scatter_deep", Vector3(0.008, 0.05, 0.08)))
	var ft := Vector3(1.08 - sig.x * 1.4, 1.04 - sig.y * 0.9, 1.06 - sig.z * 0.8)
	_mat.set_shader_parameter("filter_tint_u", Vector3(clampf(ft.x, 0.45, 1.12), clampf(ft.y, 0.45, 1.12), clampf(ft.z, 0.45, 1.12)))
	_mat.set_shader_parameter("fog_rate_u", clampf(0.052 * opt_scale, 0.016, 0.095))
	_mat.set_shader_parameter("max_uw_dist_u", clampf(secchi * 1.95, 38.0, 128.0))
	var roof_mode := str(col.get("roofed", "open"))
	_mat.set_shader_parameter("caustic_max_d_u", 26.0 if roof_mode == "open" else 0.0)
	_mat.set_shader_parameter("veil_tint_u", col.get("chemocline_tint", Vector3(0.72, 0.54, 0.60)))
	_mat.set_shader_parameter("veil_band_u", float(col.get("veil_band_k", 0.0)))

	var packed := PackedVector4Array()
	var n_ap := mini(8, air_pockets.size())
	for i: int in range(8):
		if i < n_ap and air_pockets[i] is Vector4:
			packed.append(air_pockets[i])
		else:
			packed.append(Vector4.ZERO)
	_mat.set_shader_parameter("air_pocket_count", n_ap)
	_mat.set_shader_parameter("air_pockets", packed)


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
