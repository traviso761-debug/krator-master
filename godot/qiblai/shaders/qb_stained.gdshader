shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI PRISMATIC STAINED GLASS (`qb_stained.gdshader` — Pass 5 direction-aware cathedral glass).
// Sun-drenched jewel transmission by day; at night, OUTWARD-facing facets glow like a radiant prism beacon
// across Kora Square (`02`, `04`) while INWARD-facing facets inside the Council Chamber (`06`) settle to
// realistic deep moody moonlit/candlelit stained glass (ZERO midday noon-brightness bug at midnight!).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(2.4, 2.4);
uniform bool metres = true;
uniform vec3 tint = vec3(1.0);
uniform float power_k = 1.24;
uniform float lead_cut = 0.055;
uniform float day_glow = 1.55;
uniform float night_glow = 1.65;
uniform float night_mix = 0.0;
varying vec3 v_wpos;
varying vec3 v_wnorm;

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnorm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float h1(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 uv = metres ? (UV / tile_m) : vec2(fract(UV.x), UV.y);
	vec3 raw = texture(alb, uv).rgb * tint;
	float l = max(raw.r, max(raw.g, raw.b));
	float glass = smoothstep(lead_cut * 0.5, lead_cut * 1.8, l);
	vec2 p = uv * tile_m * 11.0;
	vec2 g = vec2(
		vn(p + vec2(0.12, 0.0)) - vn(p - vec2(0.12, 0.0)),
		vn(p + vec2(0.0, 0.12)) - vn(p - vec2(0.0, 0.12))
	);
	float sparkle = 0.86 + 0.24 * vn(p * 0.55);

	// Detect exterior view vs interior Council Chamber view (camera outside drum vs inside drum!)
	float cam_r = length(CAMERA_POSITION_WORLD.xz);
	float is_exterior = smoothstep(17.5, 24.0, cam_r);
	// Outward face glows warmly from sanctuary fires/lamps at night (`04`, `02`); inward face (`06`) settles to realistic subtle sapphire planet-backlight through dark leaded glass!
	vec3 jewel_day = pow(max(raw, vec3(0.001)), vec3(power_k));
	vec3 jewel_night_ext = pow(max(raw, vec3(0.001)), vec3(power_k * 1.15)) * vec3(1.18, 0.94, 0.74);
	vec3 jewel_night_int = pow(max(raw, vec3(0.001)), vec3(power_k * 1.35)) * vec3(0.46, 0.58, 0.88);
	vec3 jewel_night = mix(jewel_night_int, jewel_night_ext, is_exterior);
	vec3 jewel = mix(jewel_day, jewel_night, night_mix);

	float n_energy = mix(0.15, night_glow, is_exterior);
	float energy = mix(day_glow, n_energy, night_mix);
	ALBEDO = mix(vec3(0.014, 0.012, 0.012), raw * mix(0.26, mix(0.06, 0.14, is_exterior), night_mix), glass);
	EMISSION = jewel * energy * glass * sparkle;
	METALLIC = mix(0.52, 0.0, glass);
	ROUGHNESS = mix(0.52, 0.28, glass);
	NORMAL_MAP = vec3(0.5 + g * 0.18 * glass, 1.0);
	SPECULAR = 0.10;
}
