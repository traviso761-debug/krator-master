shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI BOTANICAL CARDS (Static SnKit + GPU-Instanced MultiMesh):
// Smooth alpha-antialiased 3x3 leaf/blossom/lotus/cypress cards with per-instance botanical color variation & gentle wind sway.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 grid = vec2(3.0, 3.0);
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.06;
uniform float pin = 1.0;
uniform float sway = 0.022;
uniform float back = 0.42;
uniform float cut = 0.36;
uniform float night_mix = 0.0;
uniform float night_dim = 0.18;
varying vec3 v_inst_col;
varying float v_inst_seed;

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float k = pin > 1.5 ? UV.y * UV.y : (pin > 0.5 ? (1.0 - UV.y) : 1.0);
	float ph = w.x * 0.45 + w.z * 0.55 + w.y * 0.28;
	VERTEX += vec3(sin(TIME * 1.1 + ph), 0.22 * sin(TIME * 1.6 + ph * 1.3), cos(TIME * 0.9 + ph * 1.15)) * sway * k;
	// Support MultiMesh per-instance COLOR (defaults to white (1,1,1) when not using instance colors!)
	v_inst_col = COLOR.rgb;
	v_inst_seed = fract(sin(dot(floor((MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xz * 0.5), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float id = floor(UV.x) + floor(v_inst_seed * 9.0);
	vec2 u = vec2(clamp(fract(UV.x), 0.014, 0.986), clamp(UV.y, 0.014, 0.986));
	bool is_atlas = (grid.x > 1.5 || grid.y > 1.5);
	vec2 c = is_atlas ? floor(vec2(h1(id) * grid.x, h1(id + 17.0) * grid.y)) : vec2(0.0);
	// For 1x1 full sprig cards (cherry/violet/broadleaf), mirror half of cards horizontally for lush organic silhouette variety & ZERO cropped floating petals!
	vec2 su = (!is_atlas && h1(id + 11.0) > 0.5) ? vec2(1.0 - u.x, u.y) : u;
	vec2 gx = dFdx(vec2(UV.x, UV.y)) / grid;
	vec2 gy = dFdy(vec2(UV.x, UV.y)) / grid;
	float far = max(length(gx), length(gy)) * 1024.0;
	float hold = min(1.0, 14.0 / max(far, 1e-3));
	vec4 t = textureGrad(alb, (c + su) / grid, gx * hold, gy * hold);
	// Soft feathered botanical edge breakup for 3x3 atlas tiles (1x1 branch sprigs already have clean natural organic silhouettes!)
	float rd = length((u - vec2(0.5)) * vec2(2.02, 1.98));
	float leaf_n = 0.12 * sin(u.x * 26.0 + id) * cos(u.y * 24.0 - id * 1.7);
	float edge_round = is_atlas ? (1.0 - smoothstep(0.62 + leaf_n, 1.02 + leaf_n, rd)) : 1.0;
	float l = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 col = mix(vec3(l), t.rgb, sat) * tint * v_inst_col * (0.82 + 0.32 * h1(id + 5.0));
	// Suppress botanical translucency & overly bright floral night pop cleanly under moonlight (`14` lotus blooms!)
	ALBEDO = col * mix(1.0, 1.0 - night_dim, night_mix);
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	BACKLIGHT = col * back * (1.0 - night_mix * 0.90);
	ROUGHNESS = 0.94;
	SPECULAR = 0.03;
	ALPHA = t.a * mix(1.0, edge_round, 0.88);
	ALPHA_SCISSOR_THRESHOLD = is_atlas ? max(cut - 0.14, 0.18) : 0.38;
	ALPHA_ANTIALIASING_EDGE = 0.36;
	ALPHA_TEXTURE_COORDINATE = UV / grid * vec2(textureSize(alb, 0)) * hold;
}
