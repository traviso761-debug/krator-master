shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert, specular_disabled, shadows_disabled;
// CARP, seen from above through the water (cd_life.gd). The waters here are drawn as surfaces (cd_still, cd_water), so a fish lies in the surface and is only drawn where it would be seen:
// moved by the bend of the light, darkened by what stands over it, and gone where the water gives back the sky. UV: across (-1..1) and along (0 its nose, 1 the end of its tail).
// COLOR.r: its coat, of seven. INSTANCE_CUSTOM: four numbers of its own, 0..1.
uniform vec2 half_ = vec2(2.0, 2.0);            // the pool: half its sides ...
uniform vec2 ring = vec2(0.0, 0.0);             // ... or, if ring.y > 0, between these two radii
uniform vec2 size = vec2(0.30, 0.62);
uniform vec3 water = vec3(0.62, 0.86, 0.80);    // what of the light comes through a hand of it, there and back
uniform float deep = 0.16;                      // how far down they go
uniform float pace = 0.17;                      // metres a second, when it goes at all
varying vec2 at;
varying vec4 own;
varying float coat;
varying float down;
varying vec3 wp;

float h1(vec2 p) { vec3 q = fract(vec3(mod(p, 4096.0).xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}
vec2 way(float t, vec4 o) {
	t = t * (0.70 + 0.55 * o.w) + 3.0 * sin(t * 0.17 + o.z * 50.0);      // (it hangs, and goes on)
	if (ring.y > 0.0) {
		float a = o.x * TAU + (o.y > 0.35 ? 1.0 : -1.0) * (t * pace / (ring.x + ring.y) * 2.0 + 0.40 * sin(t * 0.061 + o.z * 20.0));
		float r = mix(ring.x, ring.y, 0.5 + 0.34 * sin(t * 0.083 + o.z * 40.0) + 0.16 * sin(t * 0.19 + o.x * 60.0));
		return vec2(cos(a), sin(a)) * r;
	}
	vec2 f = t * pace / max(half_, vec2(0.3));
	return half_ * vec2(0.66 * sin(f.x + o.x * TAU) + 0.34 * sin(f.x * 2.3 + o.z * 30.0), 0.66 * sin(f.y * 0.8 + o.y * TAU) + 0.34 * sin(f.y * 1.9 + o.w * 30.0));
}
void vertex() {
	own = INSTANCE_CUSTOM;
	coat = floor(COLOR.r * 7.0);
	at = UV;
	float t = TIME + own.z * 500.0;
	vec2 p = way(t, own);
	vec2 d0 = p - way(t - 0.5, own);
	vec2 d1 = way(t + 0.5, own) - p;
	float turn = own.y * TAU;
	vec2 f = normalize(d1 + vec2(cos(turn), sin(turn)) * 1e-4);
	float quick = length(d1) * 2.0;
	float bend = clamp((d0.x * d1.y - d0.y * d1.x) / max(length(d0) * length(d1), 1e-5), -0.8, 0.8);
	float L = mix(size.x, size.y, own.w * own.w);
	float s = UV.y;
	float side = bend * 0.55 * s * abs(s - 0.25) + (0.018 + 0.16 * min(quick, 0.4)) * s * s * sin(s * 5.0 - t * (2.6 + 9.0 * quick) + own.x * 40.0);
	vec2 rt = vec2(-f.y, f.x);
	vec2 q = p + (rt * (VERTEX.x + side) - f * VERTEX.z) * L;
	down = deep * (0.18 + 0.82 * (0.5 + 0.5 * sin(t * 0.11 + own.x * 30.0)));
	vec3 w = (MODEL_MATRIX * vec4(q.x, 0.0, q.y, 1.0)).xyz;
	vec3 r = refract(normalize(w - CAMERA_POSITION_WORLD), vec3(0.0, 1.0, 0.0), 0.75);
	q -= r.xz / max(-r.y, 0.35) * down;
	VERTEX = vec3(q.x, 0.004, q.y);
	NORMAL = vec3(0.0, 1.0, 0.0);
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float s = at.y, x = at.x * 0.24;      // (in lengths of the fish)
	float soft_ = max(fwidth(x), fwidth(s)) + 0.004 + 0.035 * down;
	float half_w = 0.094 * pow(max(sin(PI * pow(clamp(s, 0.0, 1.0), 0.62)), 0.0), 0.72);
	half_w = max(half_w, step(0.02, s) * (0.007 + 0.010 * smoothstep(0.88, 0.97, s)));
	float body = smoothstep(soft_, -soft_, abs(x) - half_w) * step(0.0, s) * step(s, 1.0);
	// its fins: two before, laid back and going a little, and two small ones
	float fin = 0.0;
	for (int j = 0; j < 2; j++) {
		vec2 r = j == 0 ? vec2(0.075, 0.27) : vec2(0.055, 0.56);
		vec2 q = vec2(abs(x), s) - r;
		float a = (j == 0 ? 0.85 : 1.05) + 0.16 * sin(TIME * 2.3 + own.x * 40.0 + sign(x) * 0.7);
		q = vec2(q.x * cos(a) + q.y * sin(a) * -1.0, q.x * sin(a) + q.y * cos(a));      // along the fin is +y
		vec2 e = j == 0 ? vec2(0.034, 0.080) : vec2(0.020, 0.045);
		q.y -= e.y * 0.7;
		fin = max(fin, smoothstep(1.0 + soft_ * 12.0, 1.0 - soft_ * 12.0, length(q / e)) * (0.45 + 0.25 * sin(q.x * 420.0)));
	}
	vec3 c = vec3(0.80, 0.75, 0.66);
	float blot = vn(vec2(x * 7.0 + own.x * 90.0, s * 4.6 + own.z * 70.0)) + 0.18 * vn(vec2(x * 30.0, s * 22.0) + own.xy * 50.0);
	if (coat < 0.5) { c = mix(c, vec3(0.56, 0.060, 0.014), smoothstep(0.55, 0.60, blot) * smoothstep(0.02, 0.05, s) * (1.0 - smoothstep(0.90, 0.95, s))); }
	else if (coat < 1.5) { c = vec3(0.62, 0.32, 0.045); }
	else if (coat < 2.5) { c = vec3(0.60, 0.125, 0.016); }
	else if (coat < 3.5) { c = vec3(0.74, 0.72, 0.66); }
	else if (coat < 4.5) { c = mix(vec3(0.085, 0.14, 0.19), vec3(0.50, 0.12, 0.025), smoothstep(0.45, 0.95, abs(x) / max(half_w, 0.01))); }
	else if (coat < 5.5) { c = mix(vec3(0.016, 0.014, 0.014), vec3(0.62, 0.30, 0.05), smoothstep(0.62, 0.68, blot)); }
	else { c = vec3(0.075, 0.056, 0.022); }
	// scales, in a net; the ridge of the back; the head smooth; two dark points on either side of it are its nostrils' and eyes' place, and too small to be seen from a man's height
	vec2 g = vec2(x * 46.0, s * 30.0);
	g.x += 0.5 * mod(floor(g.y), 2.0);
	float net = smoothstep(0.30, 0.55, length(fract(g) - 0.5));
	float fine = 1.0 - smoothstep(0.25, 0.8, max(fwidth(s) * 30.0, fwidth(x) * 46.0));
	c *= 1.0 - 0.34 * net * fine * smoothstep(0.20, 0.27, s);
	c *= 0.72 + 0.28 * (1.0 - pow(min(abs(x) / max(half_w, 0.01), 1.0), 2.0));      // (it is round)
	c = mix(c, c * 0.62, smoothstep(0.012, 0.004, abs(x)) * smoothstep(0.34, 0.40, s) * (1.0 - smoothstep(0.66, 0.74, s)));
	float whole = max(body, fin * 0.55);
	c = mix(c * 0.9 + 0.05, c, body);
	float up = clamp(dot(normalize(CAMERA_POSITION_WORLD - wp), vec3(0.0, 1.0, 0.0)), 0.0, 1.0);
	float back = 0.02 + 0.98 * pow(1.0 - up, 5.0);
	ALBEDO = c * pow(water, vec3(0.6 + down / 0.16));
	ALPHA = whole * (1.0 - back) * mix(0.96, 0.62, smoothstep(0.0, 0.30, down));
}
