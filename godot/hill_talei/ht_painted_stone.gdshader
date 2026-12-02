// Hill Talei painted stone masonry (pre-Indo-European & Megalith-inspired linear patterns over world-metre drystone PBR).
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pattern_tex : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 tile_m = vec2(2.0, 2.0);
uniform vec2 pattern_tile_m = vec2(5.4, 4.8);
uniform vec3 stone_tint = vec3(0.76, 0.74, 0.72);
uniform vec3 paint_col = vec3(0.05, 0.68, 0.60);
uniform float paint_strength = 1.0;
uniform float normal_scale = 1.0;
uniform float macro_var = 0.10;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;
varying vec3 v_wn;
varying vec2 v_ioff;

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

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_ioff = vec2(dot(MODEL_MATRIX[3].xz, vec2(0.618, 0.382)), dot(MODEL_MATRIX[3].xz, vec2(0.382, 0.854)));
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

	// Triplanar paint lines along vertical masonry faces
	vec2 pt_inv = 1.0 / max(pattern_tile_m, vec2(0.1));
	vec2 puv_x = vec2(v_wp.z + v_ioff.x * 0.5, -v_wp.y) * pt_inv;
	vec2 puv_z = vec2(v_wp.x + v_ioff.y * 0.5, -v_wp.y) * pt_inv;
	vec3 wwn = abs(normalize(v_wn));
	float px_w = wwn.x / max(wwn.x + wwn.z, 1e-4);
	float pz_w = wwn.z / max(wwn.x + wwn.z, 1e-4);
	vec2 pat = texture(pattern_tex, puv_x).rg * px_w + texture(pattern_tex, puv_z).rg * pz_w;
	float p_mask = smoothstep(0.24, 0.62, pat.r);
	float halo_m = smoothstep(0.15, 0.68, pat.g);

	float wall_only = 1.0 - smoothstep(0.35, 0.65, wwn.y);
	float stone_lum = dot(stone, vec3(0.299, 0.587, 0.114));
	float mortar_break = smoothstep(0.02, 0.10, stone_lum);
	float weather = mix(0.92, 1.0, vnoise(v_wp.xz * 0.45 + vec2(v_wp.y * 0.35)));
	float ink = clamp(p_mask * wall_only * mortar_break * weather * paint_strength, 0.0, 0.98);

	float mac = 1.0 + (vnoise(v_wp.xz * 0.22 + vec2(v_wp.y * 0.19)) - 0.5) * (macro_var * 2.0);
	vec3 base_stone = stone * mac * mix(1.0, 0.74, halo_m * wall_only);
	ALBEDO = mix(base_stone, paint_col * mix(0.92, 1.10, stone_lum), ink);
	METALLIC = 0.0;
	SPECULAR = 0.40;
	ROUGHNESS = clamp(mix(rgh + 0.08, 0.86, ink * 0.6), 0.10, 0.98);

	vec2 nx = (texture(normal_tex, uv_x).rg * 2.0 - 1.0) * normal_scale;
	vec2 ny = (texture(normal_tex, uv_y).rg * 2.0 - 1.0) * normal_scale;
	vec2 nz = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * normal_scale;
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * m_rot * dp_loc) * 0.55);
}
