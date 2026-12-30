shader_type spatial;
// A looking-glass (bn_glass.gd): what a second camera behind the wall sees through the frustum that is cut to it, laid back on the pane the wrong way round.
// UV: metres in the plane of the glasses. seen: that camera's picture (linear, no tone mapping); rect: which piece of the plane it shows (x0, y0, x1, y1).
// Old glass: hardly flat, a green in the silver, and the silver gone in places.
render_mode cull_back;

uniform sampler2D seen : repeat_disable, filter_linear;
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform float on = 1.0;
uniform vec3 tint = vec3(0.70, 0.80, 0.78);
uniform float bend = 0.010;
uniform float age = 0.5;

// how much of the silver one sees through: 0 a glass, 1 a window with somebody behind it
instance uniform float gone = 0.0;

float hash(vec2 p) {
	uvec2 q = uvec2(ivec2(p) + ivec2(4096)) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	return float(n) * (1.0 / float(0xffffffffu));
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = UV;
	vec2 w = (vec2(noise(p * 2.3), noise(p * 2.3 + 17.0)) - 0.5) * bend * 2.0;
	vec2 u = vec2((rect.z - p.x - w.x) / (rect.z - rect.x), (rect.w - p.y - w.y) / (rect.w - rect.y));
	vec3 c = textureLod(seen, u, 0.0).rgb;
	float spots = noise(p * 9.0) * 0.55 + noise(p * 23.0) * 0.30 + noise(p * 61.0) * 0.15;
	float worn = smoothstep(0.72 - 0.16 * age, 0.86 - 0.10 * age, spots);
	c *= tint * (1.0 - 0.75 * worn);
	ALBEDO = vec3(0.010, 0.014, 0.014) + vec3(0.03, 0.035, 0.033) * worn;
	ROUGHNESS = mix(0.10, 0.55, worn);
	SPECULAR = 0.10;
	EMISSION = min(c, vec3(12.0)) * on * (1.0 - 0.85 * gone);
}
