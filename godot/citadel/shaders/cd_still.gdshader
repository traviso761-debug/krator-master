shader_type spatial;
render_mode blend_mix, cull_back, unshaded, fog_disabled, depth_draw_opaque, shadows_disabled;
// BLACK WATER THAT NOTHING MOVES. What stands over it is drawn again under it (cd_zone.gd `mirrored`), and this lets that be seen: hardly, straight down;
// nearly whole along the surface. The rings are of what falls in: a drop now and then anywhere, and at `fall` (x, z in the zone's metres, strength)
// a river. UV: the plan's metres.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 deep = vec3(0.0012, 0.0024, 0.0028);
uniform vec3 fall = vec3(0.0, -21.0, 1.0);
uniform float seen = 0.16;
uniform float drops = 1.0;              // 0: nothing falls into it from anywhere
uniform vec4 drop = vec4(0.0);          // one that falls always in the same place: x, z, how many seconds apart, how hard (cd_onedrop.gdshader)
uniform float drop_fall = 0.662;        // ... and how long it is in the air
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 slope(vec2 p) {
	vec2 g = vec2(0.0);
	// the river coming down
	vec2 d = p - fall.xy;
	float r = max(length(d), 0.3);
	float a = fall.z * (0.030 / (1.0 + r * 0.55));
	g += d / r * a * (cos(r * 7.0 - TIME * 6.2) + 0.6 * cos(r * 11.7 - TIME * 9.1 + sin(atan(d.y, d.x) * 3.0)));
	// a drop: one place in every four metres, every so often
	for (int k = 0; k < 2; k++) {
		vec2 s = p / 4.6 + float(k) * 0.5;
		vec2 id = floor(s);
		float per = 5.0 + 6.0 * h1(id + 7.0 + float(k) * 31.0);
		float t = fract(TIME / per + h1(id + float(k) * 13.0)) * per;
		vec2 c = (id + 0.5 + 0.12 * (vec2(h1(id + 1.7), h1(id + 5.1)) - 0.5) - float(k) * 0.5) * 4.6;
		vec2 e = p - c;
		float q = length(e) + 1e-4;
		float w = q - 0.42 * t;
		g += e / q * drops * 0.05 * exp(-w * w * 60.0) * sin(w * 42.0) * exp(-t * 0.75) * smoothstep(2.2, 1.6, q);
	}
	if (drop.w > 0.0) {
		vec2 e = p - drop.xy;
		float q = length(e) + 1e-4;
		float t = mod(TIME - drop_fall, drop.z);
		for (int k = 0; k < 2; k++) {      // (it runs out, and comes back from the rim)
			float w = q - 0.30 * t + float(k) * 0.05;
			g += e / q * drop.w * 0.05 * exp(-w * w * 420.0) * sin(w * 95.0 + float(k)) * exp(-t * 1.1);
			g += e / q * drop.w * 0.016 * sin(q * 60.0 - t * 14.0 + float(k) * 2.0) * exp(-t * 0.9);
		}
	}
	// and it is never quite level
	g += 0.0022 * vec2(sin(p.x * 1.1 + p.y * 0.7 + TIME * 0.5), cos(p.y * 1.3 - p.x * 0.6 + TIME * 0.4));
	return g;
}
void fragment() {
	vec2 g = slope(UV);
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	float c = clamp(v.y, 0.0, 1.0);
	float dist = length(CAMERA_POSITION_WORLD - wp);
	vec4 a = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp, 1.0);
	vec4 b = PROJECTION_MATRIX * VIEW_MATRIX * vec4(wp + vec3(g.x, 0.0, g.y) * (1.2 + 0.25 * dist), 1.0);
	vec2 o = (b.xy / b.w - a.xy / a.w) * 0.5;
	float fr = seen + (1.0 - seen) * pow(1.0 - c, 2.6);
	ALBEDO = textureLod(screen, SCREEN_UV + o, 0.0).rgb * fr * 0.92 + deep;
}
