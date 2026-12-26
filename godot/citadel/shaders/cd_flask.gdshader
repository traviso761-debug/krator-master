shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT ONE SEES THROUGH A SHAPE CUT OUT OF THIN PLASTER: a hand behind it the wall, laid with old leaf, and the light of a small lamp that stands on the sill below, out of
// sight. So every shape is bright at its foot and dark in its neck. UV in metres: across from the middle of the shape, and down from its foot (up is minus).
uniform vec3 glow = vec3(1.0, 0.40, 0.075);
uniform vec3 hot = vec3(1.0, 0.70, 0.34);
uniform float energy = 0.9;
uniform float reach = 0.44;         // how far up from the lamp its light goes, metres
uniform float left = 0.012;         // the share that gets everywhere
uniform float up = -0.05;           // how high over the foot the flame stands (under it: hidden by the sill)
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

void fragment() {
	vec2 p = vec2(UV.x, -UV.y);
	float px = max(fwidth(p.x), fwidth(p.y)) + 1e-5;
	vec2 own = p + floor(vec2(NODE_POSITION_WORLD.x, NODE_POSITION_WORLD.z)) * 0.37;
	float sway = 0.010 * sin(TIME * 2.3 + own.x * 0.7) + 0.006 * sin(TIME * 5.1 + own.y * 0.9);
	vec2 d = (p - vec2(sway, up)) * vec2(1.25, 0.86);
	float halo = exp(-dot(d, d) / (reach * reach));
	// the leaf: squares of nine centimetres, each laid a little over the last, no two alike; rubbed through here and there to the red ground
	vec2 g = own / 0.09 + 0.10 * vec2(vn(own * 7.0), vn(own * 7.0 + 31.0));
	vec2 c = floor(g);
	vec2 f = g - c;
	float leaf = 0.74 + 0.40 * hash(c + 3.0);
	float lap = (1.0 - smoothstep(0.0, 0.07 + px * 11.0, f.x) + 1.0 - smoothstep(0.0, 0.07 + px * 11.0, f.y)) * (1.0 - smoothstep(0.004, 0.014, px));
	float bare = smoothstep(0.60, 0.74, vn(own * 9.0 + 5.0) * 0.6 + vn(own * 26.0) * 0.4);
	vec3 col = mix(glow, hot, clamp(halo * 1.25 - 0.45, 0.0, 1.0)) * (leaf + 0.16 * lap);
	col = mix(col, vec3(0.62, 0.115, 0.045) * (0.8 + 0.4 * leaf), bare * 0.62);
	// soot over the lamp
	float soot = 0.55 * smoothstep(0.22, 0.02, abs(p.x + 0.03 * sin(p.y * 9.0))) * smoothstep(0.10, 0.62, p.y);
	EMISSION = col * (left + halo) * (1.0 - soot) * energy * dim;
	ALBEDO = vec3(0.10, 0.055, 0.018) * leaf;
	ROUGHNESS = 0.62;
	SPECULAR = 0.25;
}
