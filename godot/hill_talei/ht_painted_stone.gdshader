// Hill Talei whitewashed drystone with asymmetric hand-painted pre-Indo-European & Megalith-inspired linear murals.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray mural_array : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mural_layers = 8.0;
uniform sampler2DArray hero_array : filter_linear_mipmap_anisotropic, repeat_disable;
uniform float hero_layers = 4.0;

uniform vec2 tile_m = vec2(2.0, 2.0);
uniform vec2 pattern_tile_m = vec2(5.2, 5.0);
uniform vec3 wash_col = vec3(0.85, 0.82, 0.76);
uniform vec3 stone_tint = vec3(0.76, 0.74, 0.72);
uniform vec3 paint_col = vec3(0.02, 0.34, 0.31);
uniform vec3 third_col = vec3(0.68, 0.38, 0.045);
uniform vec3 accent_col = vec3(0.028, 0.033, 0.040);
uniform float paint_strength = 0.96;
uniform float normal_scale = 0.55;
uniform float macro_var = 0.08;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;
varying vec3 v_wn;
varying vec2 v_ioff;
varying vec2 v_hero_uv;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 sample_mural(vec2 puv, vec2 region_seed) {
	vec2 tid = floor(puv);
	float layer = floor(hash21(tid + region_seed) * max(mural_layers, 1.0));
	layer = clamp(layer, 0.0, max(mural_layers - 1.0, 0.0));
	float flip = step(0.5, hash21(tid + region_seed + vec2(17.3, 9.1)));
	vec2 fuv = fract(puv);
	fuv.x = mix(fuv.x, 1.0 - fuv.x, flip);
	return textureGrad(mural_array, vec3(fuv, layer), dFdx(puv), dFdy(puv)).rgb;
}

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_ioff = vec2(dot(MODEL_MATRIX[3].xz, vec2(0.618, 0.382)), dot(MODEL_MATRIX[3].xz, vec2(0.382, 0.854)));
	v_hero_uv = UV;
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 an = abs(ln);
	vec3 bw = an * an;
	bw = bw * bw;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_t = 1.0 / max(tile_m, vec2(0.05));
	vec2 uv_x = vec2(v_pm.z + v_ioff.x, -v_wp.y) * inv_t;
	vec2 uv_y = (v_pm.xz + v_ioff) * inv_t;
	vec2 uv_z = vec2(v_pm.x + v_ioff.y, -v_wp.y) * inv_t;

	vec3 stone = (texture(albedo_tex, uv_x).rgb * bw.x
	            + texture(albedo_tex, uv_y).rgb * bw.y
	            + texture(albedo_tex, uv_z).rgb * bw.z) * stone_tint;
	float rgh = texture(rough_tex, uv_x).r * bw.x
	          + texture(rough_tex, uv_y).r * bw.y
	          + texture(rough_tex, uv_z).r * bw.z;

	// Warm lime-whitewash over coursed rubble masonry (subtler mortar shadow + lime trowel mottle)
	float dlum = dot(stone, vec3(0.299, 0.587, 0.114));
	float mottle = 0.94 + 0.10 * vnoise(v_wp.xz * 0.65 + vec2(v_wp.y * 0.55));
	float mac = 1.0 + (vnoise(v_wp.xz * 0.22 + vec2(v_wp.y * 0.19)) - 0.5) * (macro_var * 2.0);
	float crevice = smoothstep(0.06, 0.24, dlum);
	vec3 plaster = wash_col * mix(0.84, 1.04, smoothstep(0.06, 0.78, dlum)) * mottle * mac;
	plaster = mix(stone * 1.15, plaster, mix(0.55, 0.98, crevice));

	// Undistorted wall-tangent planar UV projection so Wang-tile spiderweb strands connect across every bay and turn around corners
	vec2 n2 = length(v_wn.xz) > 0.01 ? normalize(v_wn.xz) : vec2(1.0, 0.0);
	vec2 t2 = vec2(-n2.y, n2.x);
	vec2 puv = vec2(dot(v_wp.xz, t2), -v_wp.y) / max(pattern_tile_m, vec2(0.1));
	vec2 wall_seed = vec2(floor(dot(v_wp.xz, n2) * 0.5 + 0.5), floor(atan(n2.y, n2.x) * 3.0));
	vec3 pat = sample_mural(puv, wall_seed + vec2(3.1, 7.7));

	// Per-face monumental hero Megalith circle (~2x regular diameter) + Mandelbrot bulb cascade with alpha knockout
	vec2 h_local = v_hero_uv - vec2(100.0, 100.0);
	vec2 huv = h_local * 0.21875 + vec2(0.5);
	vec2 h_dx = dFdx(huv);
	vec2 h_dy = dFdy(huv);
	if (abs(h_local.x) < 2.26 && abs(h_local.y) < 2.26) {
		float h_layer = floor(hash21(wall_seed + vec2(19.3, 41.7)) * max(hero_layers, 1.0));
		h_layer = clamp(h_layer, 0.0, max(hero_layers - 1.0, 0.0));
		vec4 h_sample = textureGrad(hero_array, vec3(huv, h_layer), h_dx, h_dy);
		float in_box = step(0.008, huv.x) * step(huv.x, 0.992) * step(0.008, huv.y) * step(huv.y, 0.992);
		vec3 h_pat = h_sample.rgb * in_box;
		float h_mask = h_sample.a * in_box;
		pat = max(pat * (1.0 - h_mask), h_pat);
	}

	vec3 wwn = abs(normalize(v_wn));
	float c_mask = smoothstep(0.16, 0.54, pat.r);
	float t_mask = smoothstep(0.16, 0.54, pat.g);
	float d_mask = smoothstep(0.16, 0.54, pat.b);
	float halo_m = smoothstep(0.02, 0.28, max(pat.r, max(pat.g, pat.b)));
	float wall_only = 1.0 - smoothstep(0.35, 0.65, wwn.y);
	float mortar_break = smoothstep(0.02, 0.11, dlum);
	float weather = mix(0.88, 1.0, vnoise(v_wp.xz * 0.50 + vec2(v_wp.y * 0.40)));
	float ink_c = clamp(c_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.96);
	float ink_t = clamp(t_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.96);
	float ink_d = clamp(d_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.96);

	vec3 soft_wash = mix(plaster, mix(plaster, paint_col, 0.14), halo_m * wall_only * 0.36);
	vec3 painted = mix(soft_wash, paint_col * mix(0.86, 1.08, dlum), ink_c);
	painted = mix(painted, third_col * mix(0.86, 1.08, dlum), ink_t);
	ALBEDO = mix(painted, accent_col * mix(0.85, 1.05, dlum), ink_d);
	METALLIC = 0.0;
	SPECULAR = 0.35;
	ROUGHNESS = clamp(mix(0.88, 0.78, max(max(ink_c, ink_t), ink_d)) + (rgh - 0.5) * 0.12, 0.12, 0.98);

	vec2 nx = (texture(normal_tex, uv_x).rg * 2.0 - 1.0) * normal_scale;
	vec2 ny = (texture(normal_tex, uv_y).rg * 2.0 - 1.0) * normal_scale;
	vec2 nz = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * normal_scale;
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * m_rot * dp_loc) * 0.42);
}
