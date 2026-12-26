shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// GLASS WITH A SMALL FLAME BEHIND IT, let into a wall where a shape has been cut out of it. UV in metres: across from the middle of the glass, and down from its foot (so up is minus).
// It is deep in its colour and hot only where the flame stands. It was blown by mouth: it has seeds in it, and long streaks, and its face is not quite even.
uniform vec3 glow = vec3(1.0, 0.36, 0.05);
uniform vec3 hot = vec3(1.0, 0.60, 0.26);
uniform float energy = 0.9;
uniform float reach = 0.30;         // how far about the flame its light goes, metres
uniform float left = 0.045;         // the share that gets everywhere
uniform float up = 0.20;            // how high over the foot the flame stands
instance uniform float dim = 1.0;

float hash(vec2 p) {
	p = mod(p, 4096.0);
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 w = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), w.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), w.x), w.y);
}

float face(vec2 p) {
	return vn(p * vec2(13.0, 5.0)) + 0.5 * vn(p * vec2(31.0, 12.0) + 7.0);
}

void fragment() {
	vec2 p = vec2(UV.x, -UV.y);
	float px = max(fwidth(p.x), fwidth(p.y)) + 1e-5;
	vec2 own = p + floor(vec2(NODE_POSITION_WORLD.x, NODE_POSITION_WORLD.z)) * 0.37 + glow.xy * 11.0;
	float sway = 0.004 * sin(TIME * 2.3 + glow.x * 9.0) + 0.003 * sin(TIME * 5.1 + glow.y * 7.0);
	float streak = vn(vec2(own.x * 21.0 + 2.4 * vn(own * vec2(3.0, 1.1)), own.y * 1.7));
	float fine = vn(vec2(own.x * 64.0, own.y * 4.2 + 9.0));
	vec2 d = (p - vec2(sway, up)) * vec2(1.15, p.y > up ? 0.84 : 1.55);
	float halo = exp(-dot(d, d) / (reach * reach));
	vec2 f = (p - vec2(sway, up - 0.02)) * vec2(2.3, 1.0);
	float flame = exp(-dot(f, f) / 0.0032);
	float body = (left + halo) * (0.66 + 0.52 * streak + 0.18 * (fine - 0.5));
	// seeds: air that stayed in
	vec2 g = own * 52.0;
	vec2 c = floor(g);
	float r = 0.10 + 0.20 * hash(c + 5.1);
	float away = length(g - c - 0.25 - 0.5 * vec2(hash(c), hash(c + 17.3)));
	float there = step(0.66, hash(c + 31.7)) * (1.0 - smoothstep(0.0010, 0.0036, px));
	body *= 1.0 - 0.55 * there * smoothstep(r * 0.5, r * 0.85, away) * (1.0 - smoothstep(r * 0.95, r * 1.2, away));
	body += 0.45 * halo * there * (1.0 - smoothstep(0.0, r * 0.55, away));
	EMISSION = (glow * body + mix(glow, hot, 0.5) * flame * 1.3) * energy * dim;
	ALBEDO = glow * 0.03;
	ROUGHNESS = 0.09;
	SPECULAR = 0.5;
	float e = 0.006;
	vec2 tilt = vec2(face(own + vec2(e, 0.0)) - face(own - vec2(e, 0.0)), face(own + vec2(0.0, e)) - face(own - vec2(0.0, e)));
	NORMAL = normalize(NORMAL + (TANGENT * tilt.x + BINORMAL * tilt.y) * 0.55 * (1.0 - smoothstep(0.004, 0.02, px)));
}
