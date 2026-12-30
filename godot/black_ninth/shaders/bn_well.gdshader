shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE BLACK WATER UNDER THE TEMPLE: the Sanctum's still water (sanctum/shaders/sn_water.gdshader: opaque, so that the screen's reflections are drawn in it), and
// two things more. A hole in the roof is mirrored in it wherever one stands, off the screen or not, because it is worked out and not looked up: a square of light
// on black water. And a film of dust lies on it in patches, thickest under the hole, which is what takes the light that falls through.
uniform vec3 deep = vec3(0.0024, 0.0024, 0.0030);
uniform float rough = 0.022;
uniform float ripple = 0.020;
uniform float scale = 0.55;
uniform float flow = 0.030;
uniform vec4 drop = vec4(0.0, 0.0, 0.0, 0.0);   // world x, z of what falls, its reach, its strength
uniform vec4 fell = vec4(0.0, 0.0, 0.0, -1.0);  // world x, z of who fell in; how strong; how many seconds ago (less than nothing: nobody)
uniform vec4 hole = vec4(0.0);                  // world x0, x1, z0, z1
uniform float hole_y = 0.0;
uniform vec3 hole_col = vec3(1.0, 0.03, 0.012);
uniform float hole_k = 0.0;
uniform vec4 lit = vec4(0.0);                   // where the light that falls through it lies on the water: world x, z of the middle, half its width, half its depth
uniform float lit_k = 0.0;
uniform vec4 film = vec4(0.0, 0.0, 3.0, 0.5);   // world x, z, how far, how thick
uniform vec3 dust = vec3(0.115, 0.105, 0.095);
uniform vec4 stair = vec4(0.0);                 // the steps that go on under it: world x0, x1; z of the edge of the last dry one (they go down toward -z); how deep a tread is
uniform vec2 stair_d = vec2(0.10, 0.15);        // how far under it lies the first of them, and how much lower each is than the one before
uniform vec4 stair_by = vec4(0.0, 1.8, 0.0, 5.0);    // the lamp that stands beside them: where, and how far it reaches
uniform vec3 stair_col = vec3(0.200, 0.132, 0.070);   // the stone in that lamp's light, a metre from it
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float field(vec2 p) {
	float t = TIME * flow;
	return gn(p * scale + vec2(t * 3.0, t * 1.7)) + 0.5 * gn(p.yx * scale * 2.3 - vec2(t * 2.0, -t * 4.0)) + 0.22 * gn(p * scale * 5.1 + vec2(-t * 6.0, t * 5.0));
}
vec2 rings(vec2 p, vec2 c, float reach, float k, float t, float fade) {
	vec2 d = p - c;
	float r = length(d);
	float w = sin((r - t * 1.4) * 9.0) * exp(-abs(r - t * 1.4) * 1.6) * exp(-t * fade) * smoothstep(reach, 0.0, r);
	return normalize(d + 1e-4) * w * k;
}

void fragment() {
	vec2 p = wp.xz;
	float e = 0.05;
	float h = field(p);
	vec2 g = vec2(field(p + vec2(e, 0.0)) - h, field(p + vec2(0.0, e)) - h) / e * ripple;
	if (drop.w > 0.0) {
		g += rings(p, drop.xy, drop.z, drop.w, fract(TIME * 0.9) * 2.2, 0.8);
	}
	if (fell.w >= 0.0) {
		g += rings(p, fell.xy, 16.0, fell.z, fell.w, 0.35) + 0.6 * rings(p, fell.xy, 12.0, fell.z, max(0.0, fell.w - 0.7), 0.45);
	}
	float far = clamp(length(CAMERA_POSITION_WORLD - wp) / 60.0, 0.0, 1.0);
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y) * vec3(1.0 - 0.6 * far, 1.0, 1.0 - 0.6 * far));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	// the dust: rafts of it, drawn out along the slow drift
	vec2 q = p * vec2(0.9, 1.25) + 0.8 * vec2(gn(p * 0.4 + 3.0), gn(p * 0.4 + 9.0)) + vec2(TIME * 0.006, 0.0);
	float raft = 0.5 + 0.5 * gn(q * 1.1) + 0.30 * gn(q * 3.1) + 0.16 * gn(q * 7.7);
	float near = exp(-dot(p - film.xy, p - film.xy) / (film.z * film.z));
	float d = smoothstep(0.62 - 0.34 * near, 0.80 - 0.20 * near, raft) * film.w * mix(0.35, 1.0, near);
	d *= 0.75 + 0.5 * gn(p * 23.0);
	d = clamp(d, 0.0, 0.85);
	ALBEDO = mix(deep, dust, d);
	ROUGHNESS = mix(rough, 0.6, d);
	SPECULAR = 0.6;
	METALLIC = 0.0;
	vec3 v = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 r = reflect(v, n);
	EMISSION = vec3(0.0);
	if (stair.w > 0.0 && wp.z < stair.z + 0.05 && wp.z > stair.z - 5.0 * stair.w - 1.0) {
		vec3 b = refract(v, n, 0.75);      // (there is no light under it but what comes down through it: so each is a third darker than the last, and the fifth is not there)
		float down = max(-b.y, 0.12);
		float edge = stair.z;
		for (int i = 0; i < 5; i++) {
			float dd = stair_d.x + stair_d.y * float(i);
			vec2 at = wp.xz + b.xz * (dd / down);
			float lip = edge - stair.w;
			if (at.y > lip) {
				if (at.x > stair.x && at.x < stair.y) {
					float on = at.y - lip;
					float u = (at.x - stair.x) / 1.4286 + 0.37 * float(i);
					float joint = min(fract(u), 1.0 - fract(u)) * 1.4286;
					float k = 0.78 + 0.55 * gn(at * 2.1 + 7.0) + 0.35 * gn(at * 8.7);
					k *= mix(0.35, 1.0, smoothstep(0.003, 0.016, joint));
					k *= at.y > edge ? 0.42 : mix(0.50, 1.0, smoothstep(0.0, 0.17, edge - at.y));      // (its riser, for whoever looks up at it from the water; or the tread, darker at the back)
					k *= 1.0 + 0.8 * exp(-(on - 0.022) * (on - 0.022) / (0.024 * 0.024));      // (and worn pale where they stand)
					vec3 up = stair_by.xyz - vec3(at.x, wp.y - dd, at.y);
					float away = length(up);
					float to = 1.0 - pow(min(away / stair_by.w, 1.0), 4.0);
					k *= 0.085 + to * to / away * up.y / away;
					float c = clamp(dot(-v, n), 0.0, 1.0);
					EMISSION += stair_col * k * exp(-1.5 * dd * (1.0 + 1.0 / down)) * (0.90 - 0.90 * pow(1.0 - c, 5.0)) * (1.0 - d);
				}
				break;
			}
			edge = lip;
		}
	}
	if (hole_k > 0.0 && r.y > 0.02) {
		vec2 at = wp.xz + r.xz * (hole_y - wp.y) / r.y;
		float s = 0.05 + 0.02 * length(CAMERA_POSITION_WORLD - wp);
		float in_x = smoothstep(hole.x - s, hole.x + s, at.x) * (1.0 - smoothstep(hole.y - s, hole.y + s, at.x));
		float in_z = smoothstep(hole.z - s, hole.z + s, at.y) * (1.0 - smoothstep(hole.w - s, hole.w + s, at.y));
		float c = clamp(dot(-v, n), 0.0, 1.0);
		float f = 0.10 + 0.90 * pow(1.0 - c, 5.0);
		EMISSION += hole_col * hole_k * in_x * in_z * f * (1.0 - 0.8 * d);
	}
	if (lit_k > 0.0) {      // what lies on the water there is as fine as breath on a mirror, and there is no bottom under it
		vec2 at = abs(p + g * 0.6 - lit.xy) - lit.zw;
		float soft = 0.17;
		float sq = (1.0 - smoothstep(-soft, soft, at.x)) * (1.0 - smoothstep(-soft, soft, at.y));
		float web = smoothstep(0.30, 0.72, 0.5 + 0.55 * gn(q * 2.1 + 5.0) + 0.30 * gn(q * 5.3) + 0.16 * gn(q * 13.0));
		EMISSION += hole_col * lit_k * sq * (0.10 + (0.25 + 1.6 * d) * web) * (1.0 + 0.5 * gn(p * 31.0));
	}
}
