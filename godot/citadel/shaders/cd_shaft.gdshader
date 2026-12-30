shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, ambient_light_disabled;
// COLOURED LIGHT IN THE AIR: what the sun throws through a stained window, seen from the side. Along each line of sight through the room the shader asks,
// step by step, which piece of glass the light at that point has come through.
uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform mat4 to_win;            // from the box to the window's axes
uniform vec2 half_size = vec2(1.0);
uniform bool round_ = false;
uniform vec3 sun = vec3(0.0, 0.5, -0.86);      // to the sun, in the window's axes (z into the room)
uniform vec3 lo;
uniform vec3 hi;
uniform vec3 col = vec3(1.0);
uniform float k = 0.010;
uniform float dust = 0.55;
uniform float fuzz = 0.016;     // the half light along its sides: so many metres of it for every metre the beam has come (the sun is a disc and no point)
varying vec3 op;

void vertex() { op = VERTEX; }
float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void fragment() {
	mat4 inv = inverse(MODEL_MATRIX);
	vec3 eye = (inv * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 d = normalize(op - eye);
	vec3 a = (lo - eye) / d, b = (hi - eye) / d;
	vec3 mn = min(a, b), mx = max(a, b);
	float t0 = max(0.0, max(mn.x, max(mn.y, mn.z))), t1 = min(mx.x, min(mx.y, mx.z));
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
	vec3 at = (inv * INV_VIEW_MATRIX * vec4(q.xyz / q.w, 1.0)).xyz;
	t1 = min(t1, dot(at - eye, d));
	// only the part of the line that lies in the beam: between the two planes through the window's sides, and the two through its head and sill
	vec3 e = (to_win * vec4(eye, 1.0)).xyz;
	vec3 r = (to_win * vec4(d, 0.0)).xyz;
	vec2 sl = sun.xy / sun.z;
	vec2 pe = e.xy - sl * e.z, pr = r.xy - sl * r.z;      // (the point's place on the glass, along the line of sight)
	for (int i = 0; i < 2; i++) {
		float hs = half_size[i];
		if (abs(pr[i]) < 1e-5) { if (abs(pe[i]) > hs) t1 = -1.0; }
		else { float u = (-hs - pe[i]) / pr[i], v = (hs - pe[i]) / pr[i]; t0 = max(t0, min(u, v)); t1 = min(t1, max(u, v)); }
	}
	if (round_) {
		float A = dot(pr, pr), B = dot(pe, pr), C = dot(pe, pe) - half_size.x * half_size.x;
		float D = B * B - A * C;
		if (A < 1e-9) { if (C > 0.0) t1 = -1.0; }
		else if (D <= 0.0) t1 = -1.0;
		else { D = sqrt(D); t0 = max(t0, (-B - D) / A); t1 = min(t1, (-B + D) / A); }
	}
	if (abs(r.z) > 1e-5) { float u = -e.z / r.z; if (r.z > 0.0) t0 = max(t0, u); else t1 = min(t1, u); }      // (and only what is on this side of the glass)
	else if (e.z < 0.0) t1 = -1.0;
	vec3 sum = vec3(0.0);
	if (t1 > t0) {
		const int N = 16;
		float st = (t1 - t0) / float(N);
		float jitter = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		// (each step reads the picture as blurred as the step is long: no grain, no bands)
		vec2 px = abs(pr) * st / (2.0 * half_size) * vec2(textureSize(pic, 0));
		float lod = clamp(log2(max(max(px.x, px.y), 1.0)) + 0.6, 3.0, 8.0);
		for (int i = 0; i < N; i++) {
			float t = t0 + (float(i) + jitter) * st;
			vec2 p = pe + pr * t;
			vec3 c = textureLod(pic, vec2(0.5 + 0.5 * p.x / half_size.x, 0.5 - 0.5 * p.y / half_size.y), lod).rgb;
			vec3 w = eye + d * t;
			float half_light = 2.0 * (0.04 + fuzz * max(0.0, e.z + r.z * t));
			vec2 in_ = half_size - abs(p);
			c *= round_ ? smoothstep(0.0, half_light, half_size.x - length(p)) : smoothstep(0.0, half_light, in_.x) * smoothstep(0.0, half_light, in_.y);
			sum += c * (1.0 - dust + dust * 2.0 * vn(w * 0.55 + vec3(TIME * 0.03, -TIME * 0.02, TIME * 0.025)));
		}
		sum *= st * 1.18;
		float fw = dot(normalize(r), normalize(sun));
		sum *= 0.6 + 0.8 * pow(max(0.0, 0.5 + 0.5 * fw), 3.0);      // (dust throws light forward: brighter when one looks toward the window)
	}
	ALBEDO = sum * col * k;
}
