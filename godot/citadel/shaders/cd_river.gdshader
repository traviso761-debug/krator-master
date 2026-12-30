shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FLOOR of the Hall of the Decree: black marble and in it seventy-two strings of white that run from the throne to the door and part round the place
// where somebody stands: the lines of a stream that goes round a stone (psi = x (1 - a2/r2), at equal steps of psi, so they crowd where the water would
// hurry). Every sixth is brass. Worked out from the zone's own x and z, so a line is as sharp under the foot as from the gallery.
uniform sampler2D alb0 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh0 : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean0 = vec3(0.03);
uniform vec2 stone = vec2(0.0, 7.0);
uniform float a = 2.2;
uniform float first = 0.24;
uniform float gap = 0.265;
uniform float count = 36.0;
uniform float wide = 0.016;
uniform vec2 ends = vec2(-21.30, 13.3);
uniform float side = 9.95;                 // (beyond it are the piers and the aisles)
uniform vec3 t0 = vec3(1.6, 1.6, 1.7);
uniform vec3 t1 = vec3(0.86, 0.83, 0.77);
uniform float slab = 1.1;
uniform float calm = 0.35;
varying vec2 at;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { at = VERTEX.xz; }

void fragment() {
	vec2 p = at;
	vec2 gx = dFdx(p);
	vec2 gy = dFdy(p);
	float px = max(length(gx), length(gy)) + 1e-5;
	// the slabs
	vec2 id = floor(p / slab);
	float h = h1(id + 45.0);
	float an = floor(h * 4.0) * 1.5707963;
	mat2 R = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an)));
	vec2 off = vec2(h1(id + 51.0), h1(id + 63.0));
	vec2 q0 = R * p / 2.4 + off;
	vec3 c = mix(textureGrad(alb0, q0, R * gx / 2.4, R * gy / 2.4).rgb, mean0, calm) * t0 * (1.0 + (h - 0.5) * 0.20);
	float ro = 0.205 * (0.7 + 0.6 * textureGrad(rgh0, q0, gx / 2.4, gy / 2.4).r) * (0.86 + 0.30 * h1(id + 19.0));
	vec2 q = p - stone;
	float r2 = max(dot(q, q), 1e-3);
	float a2 = a * a;
	bool in_ = r2 < a2;
	vec2 f = fract(p / slab);
	vec2 s = min(f, 1.0 - f) * slab;
	float chip = smoothstep(0.66, 0.90, n2(p * 5.0)) * n2(p * 41.0 + 3.0) * 0.006;
	float j = in_ ? 0.0 : (1.0 - smoothstep(0.0016 + chip, 0.0016 + chip + max(px, 0.0006), min(s.x, s.y))) * clamp((0.0032 + 2.0 * chip) / px, 0.0, 1.0);
	c = mix(c, vec3(0.064, 0.057, 0.048), 0.80 * j);      // (in a black floor the dust in the joints is pale)
	ro = mix(ro, 0.80, j);
	// where they walk: on both banks, and round the stone
	float psi = q.x * (1.0 - a2 / r2);
	float way = exp(-pow((abs(psi) - 0.95) / 0.55, 2.0)) * (in_ ? 0.0 : 1.0) + (in_ ? 0.55 * smoothstep(0.35, 1.0, sqrt(r2) / a) : 0.0);
	ro += 0.17 * way * (0.35 + 0.9 * n2(p * 1.3)) * (0.6 + 0.8 * n2(p * 7.0 + 9.0));
	// the strings
	float k = 0.0;
	float br = 0.0;
	if (!in_ && abs(p.x) < side) {
		vec2 g = vec2(1.0 - a2 / r2 + 2.0 * q.x * q.x * a2 / (r2 * r2), 2.0 * q.x * q.y * a2 / (r2 * r2));
		float sp = max(length(g), 0.03);
		float w = length(vec2(dot(g, gx), dot(g, gy))) / sp + 1e-5;
		float n = clamp(floor((abs(psi) - first) / gap + 0.5), 1.0, count);
		float d = abs(abs(psi) - first - n * gap) / sp;
		float room = gap / sp;
		k = clamp((wide * 0.5 - d) / w + 0.5, 0.0, min(1.0, wide / w));
		k = mix(k, wide / room, smoothstep(0.35, 0.8, w / room)) * step(first, abs(psi));
		k *= clamp((p.y - ends.x) / px + 0.5, 0.0, 1.0) * clamp((ends.y - p.y) / px + 0.5, 0.0, 1.0);
		br = mod(n, 6.0) < 0.5 ? 1.0 : 0.0;
		// the two bars they are strung between, at the door and at the throne's step
		float bar = clamp((0.021 - abs(p.y - ends.x)) / px + 0.5, 0.0, min(1.0, 0.042 / px));
		br = max(br, step(0.01, bar));
		k = max(k, bar);
	} else if (!in_ && abs(p.x) > 12.5) {      // (the aisles have one line on either hand)
		float d = min(abs(abs(p.x) - 12.98), abs(abs(p.x) - 14.92));
		k = clamp((wide * 0.5 - d) / px + 0.5, 0.0, min(1.0, wide / px)) * step(abs(p.y), 21.4);
	}
	vec3 white = texture(alb1, p.yx / vec2(1.7, 1.3)).rgb * t1;
	c = mix(c, white, k * (1.0 - br));
	c = mix(c, vec3(0.62, 0.40, 0.13), k * br);
	ALBEDO = c;
	METALLIC = k * br;
	ROUGHNESS = clamp(mix(ro, 0.24, k), 0.10, 1.0);
	SPECULAR = 0.5 * (1.0 - 0.7 * j);
	vec2 tl = in_ ? vec2(0.0) : (vec2(h1(id + 71.0), h1(id + 83.0)) - 0.5) * 0.013;      // (no two slabs lie quite level: what is mirrored breaks where they meet)
	NORMAL_MAP = vec3(tl, 1.0) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
