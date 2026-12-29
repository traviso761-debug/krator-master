shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A CHAIN (ls_z_deep.gd): two ribbons crossed; on each every second link lies open and the ones between stand on edge. UV.y metres along it. UV.x: 0..1 across, + 2 on the second
// ribbon, + 4 for each eighth of how much hands have polished it: dull where it is stapled, bright where it is let out.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float link = 0.034;               // a link's length
uniform float wide = 0.022;               // the ribbon's breadth, which is a link's
uniform float wire = 0.0052;
uniform vec3 dull = vec3(0.100, 0.082, 0.066);
uniform vec3 bright = vec3(0.62, 0.52, 0.38);

float bar(float x, float h, float w) { return (clamp(x + w * 0.5, -h, h) - clamp(x - w * 0.5, -h, h)) / w; }
float stad(vec2 p, float hl, float hw) { p = abs(p); p.y = max(p.y - (hl - hw), 0.0); return length(p) - hw; }

void fragment() {
	float level = floor(UV.x / 4.0) / 8.0;
	float u = mod(UV.x, 4.0);
	float second = step(1.5, u);
	float x = (u - 2.0 * second - 0.5) * wide;
	float each = link - wire * 1.7;                  // from a link's middle to the next one's
	float y = UV.y / each + second;
	float px = max(max(fwidth(UV.y), fwidth(UV.x) * wide), 1e-5);
	float k = floor(y * 0.5 + 0.5) * 2.0;         // the nearest that lies open
	vec2 p = vec2(x, (y - k) * each);
	float d = abs(stad(p, link * 0.5 - wire * 0.5, wide * 0.5 - wire * 0.5)) - wire * 0.5;
	float k1 = floor(y * 0.5) * 2.0 + 1.0;        // ... and that stands on edge
	vec2 p1 = vec2(x, (y - k1) * each);
	float d1 = stad(p1, link * 0.5, wire * 0.5);
	float dd = min(d, d1);
	float near = 1.0 - smoothstep(link * 0.16, link * 0.42, px);
	float far = step(abs(x), max(wide * 0.20, px * 0.5));
	ALPHA = mix(far, clamp(0.5 - dd / px, 0.0, 1.0), near);
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 t = texture(alb, UV.yx * vec2(1.7, 0.05)).rgb;
	float l = dot(t, vec3(0.3, 0.55, 0.15));
	ALBEDO = mix(dull * (0.6 + 1.4 * l), bright * (0.8 + 0.5 * l), level);
	METALLIC = mix(0.55, 0.95, level);
	ROUGHNESS = mix(0.62, 0.26, level);
	float side = clamp(-dd / (wire * 0.5), 0.0, 1.0);
	NORMAL = normalize(NORMAL + TANGENT * (d < d1 ? sign(x) : 0.0) * (1.0 - side) * 0.7 * near);
	SPECULAR = 0.5;
}
