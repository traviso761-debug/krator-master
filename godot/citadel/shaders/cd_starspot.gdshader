shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled, ambient_light_disabled;
// WHERE THE STARS' BEAMS LAND (cd_starbeam.gdshader draws the beams, from the same quads): a star of light on the floor or on the wall it meets, drawn out as the
// light falls, going round the room as the sun does.
uniform vec3 to = vec3(0.0, 1.0, 0.0);
uniform vec3 col = vec3(0.0);
uniform float energy = 0.5;
uniform float floor_y = 0.0;
uniform vec2 mid = vec2(0.0);
uniform float ap = 8.0;
uniform int sides = 8;
uniform float turn = 0.0;
varying vec4 tint;
varying vec2 q;

void vertex() {
	vec3 d = -to;
	float square = smoothstep(0.05, 0.40, dot(d, NORMAL)) * step(0.03, to.y);
	float t = d.y < -0.01 ? (floor_y - VERTEX.y) / d.y : 60.0;
	vec3 n = vec3(0.0, 1.0, 0.0);
	for (int j = 0; j < sides; j++) {
		float a = turn + float(j) * 6.2831853 / float(sides);
		vec2 m = vec2(cos(a), sin(a));
		float v = dot(d.xz, m);
		if (v > 0.001) {
			float s = (ap - dot(VERTEX.xz - mid, m)) / v;
			if (s < t) { t = s; n = -vec3(m.x, 0.0, m.y); }
		}
	}
	vec3 p = VERTEX + d * t + n * 0.014;
	float c = max(-dot(d, n), 0.22);
	vec3 u = d - n * dot(d, n);
	u = length(u) > 0.02 ? normalize(u) : vec3(1.0, 0.0, 0.0);
	vec3 w = cross(n, u);
	q = vec2(UV.x, UV.y * 2.0 - 1.0);
	VERTEX = p + (u * q.y / c + w * q.x) * UV2.x * 1.35;
	tint = vec4(COLOR.rgb, square * sqrt(c));
}
void fragment() {
	float a = atan(q.y, q.x);
	float r = length(q);
	float e = mix(0.52, 0.96, pow(abs(cos(a * 4.0)), 3.0));
	ALBEDO = tint.rgb * col * energy * tint.a * smoothstep(e, e - 0.26, r) * (0.75 + 0.35 * smoothstep(0.5, 0.0, r));
}
