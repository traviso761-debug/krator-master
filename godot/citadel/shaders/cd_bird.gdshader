shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// BIRDS ON THE WING (cd_life.gd): swallows, that beat and glide and lean into their turns, and storks, that hardly beat at all. One of 1 (half its span) with its beak at -z.
// UV.x: how far out along the wing (0 the body). UV.y: which of its four colours. INSTANCE_CUSTOM: four numbers of its own, 0..1.
uniform vec3 wide = vec3(30.0, 5.0, 24.0);      // half of the room they fly in
uniform float pace = 9.5;                       // metres a second
uniform float size = 0.17;
uniform float rate = 36.0;                      // of the wings' beat, radians a second
uniform float beats = 0.75;                     // how far they go
uniform float glide = 0.45;                     // the share of its time that it does not beat
uniform float round_ = 0.0;                     // 1: it goes round and round, on the warm air
uniform float night = 0.0;                      // 1: it is also about when the sun is gone
uniform vec3 col0 : source_color;
uniform vec3 col1 : source_color;
uniform vec3 col2 : source_color;
uniform vec3 col3 : source_color;
global uniform vec3 cd_sun;
varying flat vec3 col;

vec3 way(float t, vec4 o) {
	vec2 R = vec2(0.80 * max(wide.x, wide.z));
	if (round_ < 0.5) {      // (loops, longer the way the place is long)
		R = vec2(0.60 * min(wide.x, wide.z) * (0.75 + 0.35 * o.x));
		R = min(wide.xz, wide.x > wide.z ? R * vec2(2.4, 1.0) : R * vec2(1.0, 2.4));
	}
	float a = t * pace * 2.0 / (R.x + R.y) + o.z * TAU;
	if (round_ > 0.5) {
		float r = 0.62 + 0.24 * sin(a * 0.23 + o.x * 9.0);
		return vec3(cos(a) * wide.x * r + 0.22 * wide.x * sin(a * 0.071), wide.y * sin(a * 0.13 + o.y * 9.0), sin(a) * wide.z * r + 0.22 * wide.z * cos(a * 0.093));
	}
	// (it goes round in loops, now this way about and now nearly straight, and the loops go up and down the place)
	float s = o.y > 0.5 ? 1.0 : -1.0;
	float b = s * (a + 0.60 * sin(0.37 * a + o.x * 40.0) + 0.30 * sin(0.61 * a + o.w * 60.0));
	vec2 room = max(wide.xz - R, vec2(0.0));
	vec2 mid = room * vec2(sin(t * 2.2 / max(room.x, 3.0) + o.x * 50.0), sin(t * 1.7 / max(room.y, 3.0) + o.w * 50.0));
	return vec3(mid.x + cos(b) * R.x, wide.y * (0.60 * sin(0.53 * a + o.w * 30.0) + 0.40 * sin(1.27 * a + o.x * 50.0)), mid.y + sin(b) * R.y);
}
void vertex() {
	vec4 o = INSTANCE_CUSTOM;
	float t = TIME + o.w * 700.0;
	vec3 p = way(t, o);
	vec3 q = way(t + 0.12, o);
	vec3 r = way(t + 0.24, o);
	vec3 f = normalize(q - p);
	vec2 a0 = normalize((q - p).xz), a1 = normalize((r - q).xz);
	float turn = asin(clamp(a0.x * a1.y - a0.y * a1.x, -1.0, 1.0)) / 0.12;
	float lean = atan(length(q - p) / 0.12 * turn / 9.8);
	float go = smoothstep(glide - 0.55, glide + 0.15, 0.5 + 0.5 * sin(t * (0.9 + 0.7 * o.x) + o.y * 30.0));
	float s = UV.x;
	float al = go * beats * sin(t * rate - s * 0.9) * (0.45 + 0.55 * s) + 0.10 * (1.0 - s * 1.6);
	vec3 v = VERTEX;
	if (s > 0.0) {
		float e = sign(v.x) , w = abs(v.x);
		v = vec3(e * w * cos(al), v.y + w * sin(al), v.z + 0.16 * s * (1.0 - go));
	}
	vec3 side = normalize(cross(f, vec3(0.0, 1.0, 0.0)));
	vec3 up = normalize(cross(side, f));
	vec3 rt = side * cos(lean) - up * sin(lean);
	vec3 u = up * cos(lean) + side * sin(lean);
	float there = max(night, smoothstep(0.01, 0.08, max(cd_sun.r, cd_sun.g)));
	VERTEX = p + (rt * v.x + u * v.y - f * v.z) * size * there * (0.92 + 0.16 * o.x);
	NORMAL = normalize(rt * NORMAL.x + u * NORMAL.y - f * NORMAL.z);
	col = UV.y < 0.5 ? col0 : UV.y < 1.5 ? col1 : UV.y < 2.5 ? col2 : col3;
}
void fragment() {
	ALBEDO = col;
	ROUGHNESS = 0.5;
	SPECULAR = 0.3;
}
