// WATER IN THE AIR. UV.x runs round a thread, UV.y along its way in equal times: what left together stays together, and a thread is drawn out and comes
// apart as it falls, as water does. COLOR: r how long a drop is in the air (of 4 s), g how white it is, b how much of it there is, a which thread
// it is (1: no thread but a sheet; 0.98: a drop; 0.965: white water lying on a pool). Off switch cd_jet: the shared rig's shader.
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
varying vec3 at;
varying float veil;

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

// a drop: NORMAL is the way it was thrown, COLOR.r how fast (of 16 m/s), COLOR.g how big (of 2 cm), COLOR.b how far one throw differs from the next, UV the corner of its face, UV2 when
// it starts and how long it is under way.
// It is drawn as long as it moves in a sixtieth of a second, and never thinner than a dot of the picture (then paler: `air`)
void vertex() {
	air = COLOR.g;
	much = COLOR.b;
	aloft = COLOR.r * 4.0;
	who = COLOR.a;
	at = VERTEX;
	veil = UV2.x;
	if (who > 0.972 && who < 0.99) {
		float turn = TIME / UV2.y + UV2.x;
		float nr = floor(turn);
		float t = (turn - nr) * UV2.y;
		vec3 r = vec3(h1(vec2(nr, UV2.x * 91.7)), h1(vec2(nr + 7.3, UV2.x * 57.1)), h1(vec2(nr + 3.1, UV2.x * 23.9)));
		float fast = COLOR.r * 16.0;
		vec3 w = NORMAL * fast * vec3(1.0, 1.0 - 1.2 * much * r.y, 1.0) + vec3(r.x - 0.5, 0.0, r.z - 0.5) * much * fast;
		vec3 p = VERTEX + vec3(r.z - 0.5, 0.0, r.x - 0.5) * 0.14 * much + w * t - vec3(0.0, 4.9 * t * t, 0.0);
		vec3 go = w - vec3(0.0, 9.8 * t, 0.0);
		vec3 look = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz - p;
		float off = max(length(look), 0.05);
		float pace = max(length(go), 0.02);
		vec3 along = go / pace;
		vec3 side = cross(along, look / off);
		side = length(side) > 0.02 ? normalize(side) : vec3(1.0, 0.0, 0.0);
		float size = COLOR.g * 0.02;
		float drawn = max(size, off * 0.00065);
		VERTEX = p + side * UV.x * drawn + along * UV.y * (drawn + pace * 0.0075);
		NORMAL = normalize(look / off + vec3(0.0, 0.9, 0.0));      // (light goes through a drop: it is as bright from behind)
		air = size / drawn;
	} else {
	float t = UV.y * aloft;
	float ph = TIME - t + who * 31.0;
	vec3 d = vec3(sin(ph * 5.3) + 0.6 * sin(ph * 12.1 + 1.0), 0.0, cos(ph * 4.7 + 2.0) + 0.6 * sin(ph * 10.3));
	VERTEX += d * flutter_amp * min(t * 1.2, 2.0);
	}
}

// how far it is to the middle of the nearest bubble
float bubble(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d = 1.0;
	for (int y = -1; y < 2; y++) {
		for (int x = -1; x < 2; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = 0.5 + 0.40 * sin(TIME * 1.7 + 6.2832 * vec2(h1(i + g), h1(i + g + 57.0)));
			d = min(d, length(g + o - f));
		}
	}
	return d;
}

// white water on a pool: close where the fall comes down (off, UV.x: how far from there; way, UV2: how far it is to the end of the line, and how far the white reaches), farther out patches that open into lace; it boils, it does not drift
void boiling(float off, vec2 way, out float there, out float shade) {
	float reach = max(way.y, 0.04);
	float near = clamp(1.0 - abs(off) / (off < 0.0 ? 0.35 * reach : reach), 0.0, 1.0);
	vec2 p = at.xz;
	float f = 4.2 / pow(clamp(reach, 0.10, 2.5), 0.62);
	float a = vn(p * f + vec2(0.61, -0.83) * TIME, 4096.0);
	float b = vn(p.yx * f * 2.3 + vec2(-1.35, 0.96) * TIME + 11.0, 4096.0);
	float c = vn(p * f * 5.9 + vec2(1.76, 1.10) * TIME + 5.0, 4096.0);
	float k = 0.42 * a + 0.33 * b + 0.25 * c;
	float fine = 1.0 - smoothstep(0.0025, 0.0075, max(length(dFdx(p)), length(dFdy(p))));
	float d = near * air;
	there = smoothstep(0.80 - 0.80 * d, 0.92 - 0.52 * d, k);
	there *= smoothstep(0.0, 0.12, way.x + 0.12 * (a - 0.5));
	shade = 0.84 + 0.26 * c;
	if (fine > 0.0) {
		float g = smoothstep(0.16, 0.52, bubble(p * 48.0));
		there *= mix(1.0, mix(0.52 + 0.48 * g, 1.0, d * d), fine);
		shade *= mix(1.0, 0.80 + 0.26 * g, fine);
	}
}

// a sheet: whole and clear where it leaves the lip; as it gathers speed it is drawn out into strands of every breadth, with holes between them that widen, and its sides fray
void torn(float x, float side, float t, float ph, float rim, out float there, out float white, out float shade) {
	float px = fwidth(x);
	float wx = x + 0.10 * t * (vn(vec2(x * 2.3, ph * 3.0), 4096.0) - 0.5);
	float s0 = mix(vn(vec2(wx * 2.1 + 21.0, ph * 2.6), 4096.0), 0.5, smoothstep(0.20, 0.60, px));
	float s1 = mix(vn(vec2(wx * 7.0, ph * 5.0), 4096.0), 0.5, smoothstep(0.05, 0.16, px));
	float s2 = mix(vn(vec2(wx * 19.0 + 3.0, ph * 11.0), 4096.0), 0.5, smoothstep(0.02, 0.06, px));
	float s3 = mix(vn(vec2(wx * 53.0 + 9.0, ph * 26.0), 4096.0), 0.5, smoothstep(0.007, 0.022, px));
	float k = 0.20 * s0 + 0.35 * s1 + 0.26 * s2 + 0.19 * s3;
	k = 0.5 + (k - 0.5) * (1.15 + 1.6 * smoothstep(0.03, 0.14, px));      // (from afar only the broad strands are left: they must do for all)
	float open = smoothstep(0.04, 0.70, t);
	float edge = mix(-0.15, 0.50, open);
	there = smoothstep(edge - 0.08, edge + 0.10, k);
	there *= smoothstep(0.0, 0.02 + 0.07 * open, side - 0.09 * open * vn(vec2(ph * 9.0, floor(x) * 7.0 + 0.5), 4096.0));
	white = clamp(smoothstep(0.03, 0.55, t) * (0.40 + 1.1 * (0.5 * s2 + 0.5 * s3)) + 0.55 * smoothstep(0.62, 0.86, s3) * smoothstep(0.0, 0.10, t), 0.0, 1.0);
	shade = 0.66 + 0.52 * (0.40 * s3 + 0.35 * s2 + 0.25 * s1);
}

void fragment() {
	bool sheet = who > 0.99;
	bool drop = !sheet && who > 0.972;
	bool pool = !sheet && !drop && who > 0.957;
	if (!sheet && !drop && !FRONT_FACING) {
		discard;
	}
	float there = 1.0;
	float light = 1.0;
	if (pool) {
		boiling(UV.x, UV2, there, light);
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
	float shade = 1.0;
	float clear = 0.20 + 0.62 * rim;
	if (sheet) {
		torn(UV2.y, UV2.x, t, ph, rim, whole, white, shade);
		white = max(white, air * 0.35);
		clear = 0.20 + 0.45 * rim;
	} else if (!pool && !drop) {      // (a rope of water: dark at its edges, where one looks along its skin; and its skin is never smooth)
		shade = mix(1.0, 0.55, rim * (1.0 - white));
		NORMAL = normalize(NORMAL + 0.75 * vec3(vn(vec2(UV.x * 5.0, ph * 34.0 + 3.0), 5.0) - 0.5, vn(vec2(UV.x * 5.0, ph * 47.0 + 19.0), 5.0) - 0.5, 0.0));
		whole *= mix(1.0, smoothstep(6.0, 24.0, length(VERTEX)), veil);
	}
	ALBEDO = k_albedo(mix(water_tint, foam_tint, white) * shade);
	EMISSION = ALBEDO * 0.05 * white;
	ALPHA = clamp(opacity * much * whole * mix(clear, soft, white), 0.0, 0.96);
	ROUGHNESS = mix(0.07, 0.50, white);
	SPECULAR = 0.5;
	if (pool) {
		ALBEDO = k_albedo(foam_tint * light);
		EMISSION = vec3(0.0);
		ALPHA = clamp(there * much * 0.95, 0.0, 0.95);
		ROUGHNESS = 0.6;
		SPECULAR = 0.25;
	} else if (drop) {
		ALBEDO = k_albedo(foam_tint);
		EMISSION = ALBEDO * 0.05;
		ALPHA = (1.0 - smoothstep(0.30, 1.0, length(UV))) * 0.85 * air;
		ROUGHNESS = 0.25;
	}
}
