shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FOUNDERS' WEBS (ls_z_chapels.gd): red lime, burnished, between eight gilt ribs. Grains of leaf fall down each of them out of the eye, thick at first, then one here and one there:
// each is as large as a barleycorn. Backs have leaned on it as high as a shoulder, and over the lamps it has begun to go dark. Reckoned from where a place is.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mid = vec3(-16.0, 31.0, 66.0);      // the socket, in the world
uniform float tile = 2.4;
uniform vec3 tint = vec3(1.0);
uniform float sat = 0.8;
uniform float nscale = 0.5;
uniform vec3 gold = vec3(0.86, 0.56, 0.22);
uniform float grains = 1.0;
uniform float top = 7.5;
uniform float spring = 3.0;
varying vec3 wp;
varying vec3 wn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - mid;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 q = wp / tile;
	vec3 a = texture(alb, q.zy).rgb * w.x + texture(alb, q.xz).rgb * w.y + texture(alb, q.xy).rgb * w.z;
	float r0 = texture(rgh, q.zy).r * w.x + texture(rgh, q.xz).r * w.y + texture(rgh, q.xy).r * w.z;
	vec2 bx = texture(nrm, q.zy).xy * 2.0 - 1.0;
	vec2 by = texture(nrm, q.xz).xy * 2.0 - 1.0;
	vec2 bz = texture(nrm, q.xy).xy * 2.0 - 1.0;
	vec3 bend = vec3(0.0, bx.y, bx.x) * w.x + vec3(by.x, 0.0, by.y) * w.y + vec3(bz.x, bz.y, 0.0) * w.z;
	vec3 N = normalize(n + bend * nscale * vec3(1.0, -1.0, 1.0));
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	a = mix(vec3(l), a, sat) * tint;
	a *= 0.80 + 0.40 * vn(wp.xz * 0.6 + wp.y * 0.7) * vn(wp.zy * 0.33 + 3.0) * 1.6;
	float ro = clamp(r0 * 0.75 + 0.12, 0.2, 1.0);
	float r = length(wp.xz);
	float az = atan(wp.x, -wp.z) / 6.2831853 * 8.0;           // which web, and where across it
	float across = fract(az) - 0.5;
	// as high as a shoulder
	float sh = smoothstep(1.62, 1.15, wp.y) * smoothstep(0.35, 0.8, wp.y) * (0.5 + 0.5 * vn(vec2(az * 9.0, wp.y * 2.0)));
	a *= 1.0 - 0.30 * sh;
	ro = mix(ro, 0.36, sh * 0.8);
	// what the lamps have done: a tongue of soot up the middle of each
	float so = smoothstep(0.30, 0.0, abs(across + 0.05 * sin(wp.y * 1.7 + floor(az)))) * smoothstep(2.4, 4.6, wp.y) * (0.35 + 0.65 * vn(vec2(az * 11.0, wp.y * 0.9)));
	a *= 1.0 - 0.38 * so;
	// the grains
	float g = 0.0;
	if (grains > 0.0 && wp.y > spring + 0.1) {
		float t = clamp((top - wp.y) / (top - spring), 0.0, 1.0);          // 0 at the eye
		float s = sqrt(t);                                                  // about even steps along the web
		for (int j = 0; j < 2; j++) {
			float rings = j == 0 ? 74.0 : 47.0;
			float i = floor(s * rings);
			float rr = 0.62 + 6.2 * (i + 0.5) / rings;
			float k = floor(6.2831853 * rr / (j == 0 ? 0.085 : 0.13) / 8.0) * 8.0;
			float c = az / 8.0 * k + 0.5 * mod(i, 2.0);
			vec2 id = vec2(floor(mod(c, k)) + 211.0 * float(j), i);
			vec2 f = vec2(fract(c) - 0.5 + (h1(id + 7.0) - 0.5) * 0.6, fract(s * rings) - 0.5 + (h1(id + 19.0) - 0.5) * 0.6);
			vec2 m = f * vec2(6.2831853 * r / k, 6.6 / rings);
			float d = length(m);
			float pw = fwidth(wp.x) + fwidth(wp.y) + fwidth(wp.z);
			float R = 0.0125 * (0.7 + 0.6 * h1(id + 3.0));
			float here = step(h1(id), pow(1.0 - s, 1.7) * 0.95 + 0.015) * (1.0 - smoothstep(0.42, 0.5, abs(across)));
			g = max(g, here * (1.0 - smoothstep(R - pw * 0.5, R + pw * 0.5, d)) * clamp(R / pw, 0.15, 1.0));
		}
	}
	g *= grains;
	ALBEDO = mix(a, gold, g);
	METALLIC = 0.35 * g;
	ROUGHNESS = mix(ro, 0.34, g);
	SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
