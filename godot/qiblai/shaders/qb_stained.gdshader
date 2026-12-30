shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI PRISMATIC STAINED GLASS (`qb_stained.gdshader` — Pass 4 jewel-lantern upgrade).
// Sun-drenched jewel transmission by day; rich warm cathedral-jewel lantern glow at night from BOTH inside & outside!
// Low specular so moonlight NEVER draws a harsh white glare cross across the glass (`06`).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(2.4, 2.4);
uniform bool metres = true;
uniform vec3 tint = vec3(1.0);
uniform float power_k = 1.24;
uniform float lead_cut = 0.055;
uniform float day_glow = 1.55;
uniform float night_glow = 1.85;
uniform float night_mix = 0.0;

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
	// Warm amber-gold cathedral candlelight transmission at night so the lantern drum glows richly from outside (`04`, `02`) & inside (`06`)!
	vec3 jewel_day = pow(max(raw, vec3(0.001)), vec3(power_k));
	vec3 jewel_night = pow(max(raw, vec3(0.001)), vec3(power_k * 1.18)) * vec3(1.16, 0.96, 0.82);
	vec3 jewel = mix(jewel_day, jewel_night, night_mix);
	float energy = mix(day_glow, night_glow, night_mix);
	ALBEDO = mix(vec3(0.020, 0.018, 0.016), raw * mix(0.22, 0.08, night_mix), glass);
	EMISSION = jewel * energy * glass * sparkle;
	METALLIC = mix(0.55, 0.0, glass);
	ROUGHNESS = mix(0.52, 0.34, glass);
	NORMAL_MAP = vec3(0.5 + g * 0.18 * glass, 1.0);
	SPECULAR = 0.12;
}
