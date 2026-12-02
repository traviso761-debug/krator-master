// Krator Ancient Megalith shader: dark cyclopean stone fused with oxidized bronze / verdigris circuit inlays
// and rare faint glowing trace lines. Used across Krator; concentrated in the Hill Talei upland.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D inlay_tex : filter_linear_mipmap_anisotropic, repeat_enable;

uniform vec2 rock_tile_m = vec2(2.6, 2.6);
uniform vec2 inlay_tile_m = vec2(4.4, 4.4);
uniform vec3 stone_tint = vec3(0.20, 0.21, 0.23);
uniform vec3 metal_bronze = vec3(0.24, 0.19, 0.11);
uniform vec3 metal_verdigris = vec3(0.05, 0.23, 0.19);
uniform vec3 glow_col = vec3(0.18, 0.90, 0.84);
uniform float glow_strength = 0.0;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec3 v_ln;
varying vec3 v_pm;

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
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 an = abs(ln);
	vec3 bw = an * an;
	bw = bw * bw;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_r = 1.0 / max(rock_tile_m, vec2(0.1));
	vec2 uv_x = vec2(v_wp.z, -v_wp.y) * inv_r;
	vec2 uv_y = v_wp.xz * inv_r;
	vec2 uv_z = vec2(v_wp.x, -v_wp.y) * inv_r;

	vec3 rcol = (texture(rock_albedo, uv_x).rgb * bw.x
	           + texture(rock_albedo, uv_y).rgb * bw.y
	           + texture(rock_albedo, uv_z).rgb * bw.z) * stone_tint;

	vec2 inv_i = 1.0 / max(inlay_tile_m, vec2(0.1));
	vec2 in_x = vec2(v_wp.z, -v_wp.y) * inv_i;
	vec2 in_y = v_wp.xz * inv_i;
	vec2 in_z = vec2(v_wp.x, -v_wp.y) * inv_i;
	vec2 inlay = texture(inlay_tex, in_x).rg * bw.x
	           + texture(inlay_tex, in_y).rg * bw.y
	           + texture(inlay_tex, in_z).rg * bw.z;

	float metal_m = smoothstep(0.25, 0.72, inlay.r);
	float trace_m = smoothstep(0.30, 0.80, inlay.g);
	float patina = vnoise(v_wp.xz * 0.35 + vec2(v_wp.y * 0.28));
	vec3 mcol = mix(metal_bronze, metal_verdigris, smoothstep(0.28, 0.72, patina));

	// Lichen/moss weathering on top shelves of ancient stone
	float up = smoothstep(0.55, 0.88, normalize(v_wn).y);
	float moss = up * smoothstep(0.45, 0.78, vnoise(v_wp.xz * 0.9)) * 0.55;
	vec3 col = mix(rcol, vec3(0.08, 0.13, 0.05), moss);

	ALBEDO = mix(col, mcol, metal_m * (1.0 - moss * 0.5));
	METALLIC = mix(0.08, 0.76, metal_m);
	ROUGHNESS = mix(0.84, 0.34, metal_m);
	SPECULAR = mix(0.42, 0.65, metal_m);

	if (glow_strength > 0.001) {
		float phase = (v_wp.x + v_wp.z) * 0.05;
		float pulse = 0.50 + 0.50 * sin(TIME * 0.7 + phase);
		EMISSION = glow_col * trace_m * glow_strength * (0.45 + 0.55 * pulse * pulse);
	}

	vec2 nx = (texture(rock_normal, uv_x).rg * 2.0 - 1.0);
	vec2 ny = (texture(rock_normal, uv_y).rg * 2.0 - 1.0);
	vec2 nz = (texture(rock_normal, uv_z).rg * 2.0 - 1.0);
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	NORMAL = normalize(NORMAL + (mat3(VIEW_MATRIX) * m_rot * dp_loc) * 0.65);
}
