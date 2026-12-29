shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT IS LEFT OF THE CARPET (ls_z_keepers.gd): four metres broad, and as high as nobody has yet undone it. The figure is counted in knots, each a square of its own; the edge is where
// one stopped last night. (No blue: what was blue in the drawing was dyed with walnut.) UV 0..1 over the whole panel, the foot at 1; the panel's own number is in front of the point.
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D wool : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(4.0, 1.53);
uniform float edge = 1.405;                   // over the panel's foot
uniform vec2 knot = vec2(0.0125, 0.0112);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n1(float x) { float i = floor(x); float f = x - i; f = f * f * (3.0 - 2.0 * f); return mix(h1(vec2(i, 9.0)), h1(vec2(i + 1.0, 9.0)), f); }

void fragment() {
	vec2 m = vec2(fract(UV.x) * size.x, (1.0 - UV.y) * size.y);
	float px = max(length(vec2(dFdx(m.x), dFdy(m.x))), length(vec2(dFdx(m.y), dFdy(m.y))));
	vec2 id = floor(m / knot);
	vec2 f = m / knot - id - 0.5;
	float top = edge + 0.055 * sin(id.x * knot.x * 2.1 + 2.0) + 0.035 * (n1(id.x * 0.11) - 0.5) + 0.020 * (h1(vec2(id.x, 2.0)) - 0.5);
	if (id.y * knot.y > top) { discard; }
	float near = 1.0 - smoothstep(0.0025, 0.0075, px);
	vec2 at = mix(m, (id + 0.5) * knot, near);
	vec3 c = texture(pic, vec2(at.x / size.x, 1.0 - at.y / size.x)).rgb;
	float blue = smoothstep(-0.015, 0.05, c.b - c.r);
	c = mix(c, vec3(0.060, 0.042, 0.030), blue);
	float g = dot(c, vec3(0.3, 0.55, 0.15));
	c = mix(vec3(g), c, 0.80) * vec3(1.12, 1.0, 0.95);
	float v = h1(id + 0.5);
	c *= mix(0.80, 1.18, v);
	c *= mix(1.0, 0.55 + 0.75 * (1.0 - dot(f, f) * 2.0), near * 0.8);
	c *= texture(wool, m / 0.35).rgb * 1.7 + 0.35;
	float fresh = smoothstep(0.10, 0.0, top - m.y);      // (where it was last touched it stands up)
	c = mix(c, c * 1.5 + 0.010, fresh);
	ALBEDO = c;
	NORMAL_MAP = vec3(0.5 + f.x * 0.55 * near + (v - 0.5) * 0.3, 0.5 - f.y * 0.55 * near + (h1(id + 7.1) - 0.5) * 0.3, 1.0);
	NORMAL_MAP_DEPTH = 0.6;
	ROUGHNESS = 0.95;
	SPECULAR = 0.12;
	BACKLIGHT = c * 0.22;
}
