shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI PRISMATIC STAINED GLASS: leaded glass with jewel transmission by day and electrified sacred glow by night.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(2.4, 2.4);
uniform bool metres = true;
uniform vec3 tint = vec3(1.0);
uniform float power_k = 1.18;
uniform float lead_cut = 0.045;
uniform float day_glow = 1.1;
uniform float night_glow = 2.8;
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
	float sparkle = 0.84 + 0.30 * vn(p * 0.55);
	float energy = mix(day_glow, night_glow, night_mix);
	vec3 jewel = pow(max(raw, vec3(0.001)), vec3(power_k));
	ALBEDO = mix(vec3(0.025, 0.022, 0.020), raw * 0.24, glass);
	EMISSION = jewel * energy * glass * sparkle;
	METALLIC = mix(0.65, 0.0, glass);
	ROUGHNESS = mix(0.45, 0.08, glass);
	NORMAL_MAP = vec3(0.5 + g * 0.22 * glass, 1.0);
	SPECULAR = 0.6;
}
