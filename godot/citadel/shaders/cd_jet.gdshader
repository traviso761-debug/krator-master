// WATER IN THE AIR. UV.x runs round a thread, UV.y along its way in equal times: what left together stays together, and a thread is drawn out and comes
// apart as it falls, as water does. COLOR: r how long a drop is in the air (of 4 s), g how white it is, b how much of it there is, a which thread
// it is (1: no thread but a sheet). Off switch cd_jet: the shared rig's shader.
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, diffuse_lambert_wrap;

#include "res://shaders/kcolour.gdshaderinc"

uniform vec3 water_tint = vec3(0.30, 0.42, 0.45);
uniform vec3 foam_tint = vec3(0.82, 0.87, 0.89);
uniform float opacity = 0.88;
uniform float flow_rate = 1.0;            // (the old rig's; water falls at one speed only)
uniform float flutter_amp = 0.012;        // how far a thread strays, in metres after half a second
uniform float beads = 24.0;               // a second

varying float air;
varying float much;
varying float aloft;
varying float who;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

float vn(vec2 p, float per) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float x0 = mod(i.x, per);
	float x1 = mod(i.x + 1.0, per);
	float y0 = mod(i.y, 4096.0);
	float y1 = mod(i.y + 1.0, 4096.0);
	return mix(mix(h1(vec2(x0, y0)), h1(vec2(x1, y0)), f.x), mix(h1(vec2(x0, y1)), h1(vec2(x1, y1)), f.x), f.y);
}

void vertex() {
	air = COLOR.g;
	much = COLOR.b;
	aloft = COLOR.r * 4.0;
	who = COLOR.a;
	float t = UV.y * aloft;
	float ph = TIME - t + who * 31.0;
	vec3 d = vec3(sin(ph * 5.3) + 0.6 * sin(ph * 12.1 + 1.0), 0.0, cos(ph * 4.7 + 2.0) + 0.6 * sin(ph * 10.3));
	VERTEX += d * flutter_amp * min(t * 1.2, 2.0);
}

void fragment() {
	bool sheet = who > 0.97;
	if (!sheet && !FRONT_FACING) {
		discard;
	}
	float t = UV.y * aloft;
	float ph = TIME - t + who * 31.0;
	float open = smoothstep(0.10, 0.95, t);
	float a = vn(vec2(UV.x * 5.0, ph * beads), sheet ? 4096.0 : 5.0);
	float b = vn(vec2(UV.x * 10.0, ph * beads * 2.3 + 7.0), sheet ? 4096.0 : 10.0);
	float k = 0.62 * a + 0.38 * b;
	float far = smoothstep(0.35, 1.5, fwidth(t) * beads);
	float whole = mix(1.0, mix(smoothstep(0.38, 0.64, k), 0.46, far), open);
	float white = clamp(air * (0.55 + 0.7 * k) + 0.35 * open, 0.0, 1.0);
	float ndv = clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	float rim = pow(1.0 - ndv, 2.0);
	float soft = sheet ? 0.72 + 0.28 * rim : smoothstep(0.05, 0.75, ndv);
	ALBEDO = k_albedo(mix(water_tint, foam_tint, white));
	EMISSION = ALBEDO * 0.05 * white;
	ALPHA = clamp(opacity * much * whole * mix(0.34 + 0.50 * rim, soft, white), 0.0, 0.96);
	ROUGHNESS = mix(0.07, 0.50, white);
	SPECULAR = 0.5;
}
