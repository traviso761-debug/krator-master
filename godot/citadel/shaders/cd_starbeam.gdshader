shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, ambient_light_disabled;
// THE BEAMS UNDER A DOME OF GLASS STARS. One quad for every star, stretched each frame from the glass to where its light lands (the floor, or one of the room's
// walls), as the sun stands; `own`: the short breath of light that every star gives by itself, straight in. VERTEX: the star; NORMAL: the way into the room;
// UV: across -1..1, along 0..1; UV2: its radius, its seed; COLOR: its glass. In the zone's own axes.
uniform vec3 to = vec3(0.0, 1.0, 0.0);
uniform vec3 col = vec3(0.0);
uniform float energy = 0.10;
uniform float floor_y = 0.0;
uniform vec2 mid = vec2(0.0);
uniform float ap = 8.0;
uniform int sides = 8;
uniform float turn = 0.0;
uniform float own = 0.0;
uniform vec4 goal = vec4(0.0);       // xyz: where they all go, whatever the sun does (each comes down a funnel, and the funnels are aimed); w: how wide they are there (0: they follow the sun)
uniform vec2 half_ = vec2(0.0);      // (a room with four corners: cd_starspot.gdshader)
varying vec4 tint;
varying vec2 seed;

float land(vec3 p, vec3 d) {
	float t = d.y < -0.01 ? (floor_y - p.y) / d.y : 60.0;
	if (half_.x > 0.0) {
		vec2 q = p.xz - mid;
		if (abs(d.x) > 0.001) { t = min(t, (half_.x - q.x * sign(d.x)) / abs(d.x)); }
		if (abs(d.z) > 0.001) { t = min(t, (half_.y - q.y * sign(d.z)) / abs(d.z)); }
	}
	for (int j = 0; j < (half_.x > 0.0 ? 0 : sides); j++) {
		float a = turn + float(j) * 6.2831853 / float(sides);
		vec2 n = vec2(cos(a), sin(a));
		float v = dot(d.xz, n);
		if (v > 0.001) { t = min(t, (ap - dot(p.xz - mid, n)) / v); }
	}
	return max(t, 0.0);
}
void vertex() {
	bool one = goal.w > 0.0;
	vec3 d = own > 0.5 ? NORMAL : (one ? normalize(goal.xyz - VERTEX) : -to);
	float square = own > 0.5 || one ? 1.0 : smoothstep(0.05, 0.40, dot(d, NORMAL)) * step(0.03, to.y);
	float l = own > 0.5 ? 1.2 + UV2.x * 5.0 : (one ? distance(goal.xyz, VERTEX) : land(VERTEX, d));
	vec3 p = VERTEX + d * l * UV.y;
	vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 side = normalize(cross(d, normalize(p - eye)) + vec3(1e-5));
	float wide = UV2.x * (own > 0.5 ? 0.9 + 1.1 * UV.y : 0.9 + 0.35 * UV.y);
	if (one) {      // whoever stands where they meet sees the eyes, and no beam at all
		wide = mix(UV2.x, goal.w, UV.y);
		square = smoothstep(1.3, 3.4, distance(eye, goal.xyz + vec3(0.0, 1.2, 0.0)));
		wide *= step(0.001, square);
	}
	VERTEX = p + side * UV.x * wide;
	tint = vec4(COLOR.rgb, square);
	seed = vec2(UV2.y * 17.0, UV.y * l);
}
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float x = UV.x;
	float a = max(1.0 - x * x, 0.0);
	a *= sqrt(a);
	float along = own > 0.5 ? (1.0 - UV.y) * (1.0 - UV.y) : goal.w > 0.0 ? smoothstep(0.0, 0.02, UV.y) * (1.0 - smoothstep(0.90, 1.0, UV.y)) * mix(1.0, 0.62, UV.y) : mix(1.0, 0.40, UV.y) * smoothstep(0.0, 0.015, UV.y);
	float steam = 0.55 + 0.75 * vn(vec2(seed.x + x * 0.35, seed.y * 0.9 + TIME * 0.10)) * (0.6 + 0.8 * vn(vec2(seed.x + 9.0, seed.y * 0.35 - TIME * 0.05)));
	ALBEDO = tint.rgb * col * energy * a * along * tint.a * steam;
}
