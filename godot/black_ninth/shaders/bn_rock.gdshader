shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE ROCK OF THE DRY HOLLOW: a flow-banded basalt laid on by the three axes of the world, broken up by a second sample, with wet streaks where
// water comes out of it, rime on what looks up, and black smoke over the places where people have kept fires (`soot`: a place and its reach).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // what lies on ledges
uniform float tile = 3.2;
uniform float tile2 = 2.6;
uniform vec3 tint = vec3(1.0);
uniform vec3 tint2 = vec3(1.0);
uniform float nscale = 1.0;
uniform float wet = 0.35;
uniform float rime = 0.0;                // how much lies on what looks up
uniform vec2 rime_from = vec2(0.55, 0.86);
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform vec4 soot = vec4(0.0);
uniform float worn = 0.0;                // trodden: paler and smoother on what looks up
uniform float sat = 1.0;
uniform vec2 course = vec2(0.0);         // steps and courses cut out of it: how high each is, and where the lowest begins (each is another piece of the rock)
uniform float beds = 0.0;                // how much one bed of it differs from the next: broad, and never level for long
varying vec3 wp;
varying vec3 wn;

float h1(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
vec3 tri(sampler2D s, vec3 p, vec3 b, float t) {
	return texture(s, p.zy / t).rgb * b.x + texture(s, p.xz / t).rgb * b.y + texture(s, vec2(p.x, -p.y) / t).rgb * b.z;
}
void fragment() {
	vec3 n0 = normalize(wn);
	vec3 b = pow(abs(n0), vec3(5.0));
	b /= b.x + b.y + b.z;
	vec3 q = wp + vec3(0.0, 0.35 * sin(wp.x * 0.21 + wp.z * 0.17), 0.0);
	if (course.x > 0.0) {
		float c0 = floor((wp.y - course.y) / course.x - 0.10);
		q += vec3(h1(vec3(c0, 3.0, 1.0)), h1(vec3(c0, 5.0, 2.0)), h1(vec3(c0, 7.0, 4.0))) * tile;
	}
	float big = vn(wp * 0.11);
	float mid = vn(wp * 0.53 + 7.0);
	vec3 a = mix(tri(alb, q, b, tile), tri(alb, q.zyx * 0.37 + 11.3, b.zyx, tile), smoothstep(0.35, 0.65, mid));
	a *= mix(0.62, 1.42, big) * mix(0.85, 1.15, mid);
	float r = texture(rgh, vec2(q.x + q.z, -q.y) / tile).r;
	vec3 nx = texture(nrm, vec2(q.z, q.y) / tile).rgb * 2.0 - 1.0;
	vec3 ny = texture(nrm, q.xz / tile).rgb * 2.0 - 1.0;
	vec3 nz = texture(nrm, vec2(q.x, -q.y) / tile).rgb * 2.0 - 1.0;
	vec3 wn2 = normalize(n0 + nscale * (vec3(0.0, nx.y, nx.x) * b.x + vec3(ny.x, 0.0, ny.y) * b.y + vec3(nz.x, nz.y, 0.0) * b.z));
	a = mix(vec3(dot(a, vec3(0.299, 0.587, 0.114))), a, sat);
	if (beds > 0.0) {
		float y = wp.y + 5.0 * (vn(vec3(wp.x, 0.0, wp.z) / 23.0) - 0.5) + 1.2 * mid;
		float bd = vn(vec3(wp.x * 0.03, y * 0.62, wp.z * 0.03)) * 0.65 + vn(vec3(wp.x * 0.06, y * 1.9, wp.z * 0.06) + 9.0) * 0.35;
		a *= mix(1.0, mix(0.42, 1.55, bd), beds);
	}
	vec3 c = a * tint;
	float ro = r * rough_mul + rough_add;
	// seeps: long and thin down the face
	float s = smoothstep(0.56, 0.80, vn(vec3(wp.x * 0.9, wp.y * 0.09, wp.z * 0.9) + 3.0)) * (1.0 - smoothstep(0.2, 0.7, abs(n0.y)));
	float wk = clamp(s * wet, 0.0, 1.0);
	c *= mix(1.0, 0.42, wk);
	ro = mix(ro, 0.16, wk);
	float up = wn2.y * 0.6 + n0.y * 0.4;
	if (worn > 0.0) {
		float k = smoothstep(0.7, 0.95, n0.y) * worn;
		c = mix(c, c * 1.5 + 0.012, k);
		ro = mix(ro, 0.45, k * 0.6);
	}
	if (rime > 0.0) {
		float lie = smoothstep(rime_from.x, rime_from.y, up + (vn(wp * 1.7) - 0.5) * 0.34 + (vn(wp * 6.1) - 0.5) * 0.12);
		vec3 sn = texture(alb2, q.xz / tile2).rgb * tint2;
		c = mix(c, sn, lie * rime);
		ro = mix(ro, 0.85, lie * rime);
		wn2 = normalize(mix(wn2, n0, lie * rime * 0.7));
	}
	if (soot.w > 0.0) {
		float k = exp(-pow(length((wp - soot.xyz) * vec3(1.0, 0.45, 1.0)) / soot.w, 2.0));
		c = mix(c, c * 0.12, k);
	}
	ALBEDO = c;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn2, 0.0)).xyz);
	ROUGHNESS = clamp(ro, 0.06, 1.0);
	SPECULAR = 0.45;
}
