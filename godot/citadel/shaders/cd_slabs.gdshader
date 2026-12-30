shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A POLISHED FLOOR AS IT IS LAID: the stone sawn into slabs (key "laid.<stone>", cd_mats.gd `spec`; UV in metres). A floor whose veins run fourteen metres without a joint is a
// photograph of a floor. Every slab comes from another place of the block, some end for end, some across; no two are quite of one tone, and no two lie quite level, so that a
// window's reflection breaks where they meet. The joints are a hair wide and full of dust, dark in a pale stone and pale in a black one; an edge is chipped here and there; and
// where people walk the polish has gone in patches.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(0.62, 1.16);
uniform float tile = 2.4;
uniform vec3 tint = vec3(1.0);
uniform float mean_l = 0.5;
uniform vec3 mean_c = vec3(0.5);
uniform float sat = 1.0;
uniform float calm = 0.0;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float rough_min = 0.12;
uniform float nscale = 0.2;
uniform float spec = 0.5;
uniform float vary = 0.13;
uniform float lie = 0.0075;            // radians, about
uniform float joint = 0.0026;
uniform float across = 0.22;           // so many slabs lie with their grain across

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = UV + 400.0;
	vec2 gx = dFdx(UV);
	vec2 gy = dFdy(UV);
	float px = max(length(gx), length(gy)) + 1e-5;
	float row = floor(p.x / size.x);
	float y = p.y / size.y + 0.5 * mod(row, 2.0) + (h1(vec2(row, 3.0)) - 0.5) * 0.18;
	vec2 id = vec2(row, floor(y));
	vec2 f = vec2(p.x / size.x - row, y - id.y);
	float h = h1(id + 7.0);
	float g = h1(id + 19.0);
	vec2 flip = vec2(h < 0.5 ? 1.0 : -1.0, fract(h * 7.0) < 0.5 ? 1.0 : -1.0);
	bool turned = fract(h * 13.0) < across;
	vec2 q = (f - 0.5) * size * flip;
	vec2 ax = gx * flip;
	vec2 ay = gy * flip;
	if (turned) {
		q = q.yx;
		ax = ax.yx;
		ay = ay.yx;
	}
	vec2 uv = q / tile + vec2(h1(id + 31.0), h1(id + 43.0));
	ax /= tile;
	ay /= tile;
	vec3 a = textureGrad(alb, uv, ax, ay).rgb;
	vec3 n = textureGrad(nrm, uv, ax, ay).rgb * 2.0 - 1.0;
	float r = textureGrad(rgh, uv, ax, ay).r;
	n.xy = (turned ? n.yx : n.xy) * flip;
	a = mix(a, mean_c, calm);
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	a = mix(vec3(l), a, sat) * tint;
	a *= (1.0 + (g - 0.5) * 2.0 * vary) * mix(vec3(1.025, 1.0, 0.965), vec3(0.98, 1.0, 1.03), h1(id + 57.0));
	// the joints, and the chips along them
	vec2 s = min(f, 1.0 - f) * size;
	float d = min(s.x, s.y);
	float chip = smoothstep(0.66, 0.90, n2(p * 5.0)) * n2(p * 41.0 + 3.0) * 0.0085;
	float w = joint * 0.5 + chip;
	float j = (1.0 - smoothstep(w, w + max(px, 0.0006), d)) * clamp(2.0 * w / px, 0.0, 1.0);
	vec3 dust = mix(vec3(0.034, 0.029, 0.023), a, 0.12);
	a = mix(a, dust, 0.86 * j);
	// the polish: gone in patches where it is walked on, and dusty beside the joints
	float worn = smoothstep(0.38, 0.72, n2(p * 0.55) * 0.65 + n2(p * 1.9 + 11.0) * 0.35);
	float ro = max(r * rough_mul + rough_add, rough_min) * (0.88 + 0.30 * g) + 0.15 * worn * (0.55 + 0.9 * n2(p * 9.0)) + 0.05 * smoothstep(0.05, 0.0, d);
	ro = mix(ro, 0.85, j);
	ALBEDO = a;
	ROUGHNESS = clamp(ro, 0.08, 1.0);
	SPECULAR = spec * (1.0 - 0.7 * j);
	vec2 tl = (vec2(h1(id + 71.0), h1(id + 83.0)) - 0.5) * 2.0 * lie;
	vec2 e = (step(f, vec2(0.5)) * 2.0 - 1.0) * (1.0 - smoothstep(vec2(0.0), vec2(0.004), s)) * 0.10 * clamp(0.004 / px, 0.0, 1.0);      // (the arris is not sharp)
	NORMAL_MAP = vec3(n.xy * nscale + tl - e, 1.0) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
}
