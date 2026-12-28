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
uniform vec2 half_ = vec2(0.0);      // a room with four corners: half its width and its depth (then `ap`, `sides` and `turn` are not read)
uniform vec3 tent = vec3(0.0);       // where something stands in its way: x, z and how wide
uniform int kind = 0;                // 0: a star; 1: the eye of a peacock's feather, in its own colours; 2: a hole somebody has bitten; 3: a plain round one
varying vec4 tint;
varying vec2 q;
varying float pen;                   // how soft its edge is, in its own radii: the sun is no point, and the further its light has come the wider it has spread
const float ROOM = 1.6;              // (the quad is so much larger than what it shows)

void vertex() {
	vec3 d = -to;
	float square = smoothstep(0.05, 0.40, dot(d, NORMAL)) * step(0.03, to.y);
	float t = d.y < -0.01 ? (floor_y - VERTEX.y) / d.y : 60.0;
	vec3 n = vec3(0.0, 1.0, 0.0);
	if (half_.x > 0.0) {
		for (int j = 0; j < 4; j++) {
			vec2 m = j == 0 ? vec2(1.0, 0.0) : j == 1 ? vec2(-1.0, 0.0) : j == 2 ? vec2(0.0, 1.0) : vec2(0.0, -1.0);
			float v = dot(d.xz, m);
			if (v > 0.001) {
				float s = ((j < 2 ? half_.x : half_.y) - dot(VERTEX.xz - mid, m)) / v;
				if (s < t) { t = s; n = -vec3(m.x, 0.0, m.y); }
			}
		}
	}
	for (int j = 0; j < (half_.x > 0.0 ? 0 : sides); j++) {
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
	q = vec2(UV.x, UV.y * 2.0 - 1.0) * ROOM;
	pen = clamp(0.0115 * t / (UV2.x * 1.35), 0.24, 0.62);
	VERTEX = p + (u * q.y / c + w * q.x) * UV2.x * 1.35;
	tint = vec4(COLOR.rgb, square * sqrt(c) * (tent.z > 0.0 ? smoothstep(tent.z - 0.2, tent.z + 0.3, distance(p.xz, tent.xy)) : 1.0));
}
void fragment() {
	float a = atan(q.y, q.x);
	float r = length(q);
	if (kind == 1) {
		vec2 h = vec2(abs(q.x), q.y + 0.06);
		float core = length(vec2(h.x, h.y - 0.22 * sqrt(h.x)));      // (a heart)
		vec3 c = mix(vec3(0.10, 0.62, 0.04), vec3(0.0), smoothstep(0.74, 0.98, r));
		c = mix(vec3(1.0, 0.42, 0.05), c, smoothstep(0.60, 0.72, r));
		c = mix(vec3(0.0, 0.62, 0.70), c, smoothstep(0.44, 0.52, r));
		c = mix(vec3(0.05, 0.10, 0.95), c, smoothstep(0.25, 0.33, core));
		ALBEDO = c * col * energy * tint.a;
	} else if (kind == 2) {
		float e = 0.80 + 0.045 * abs(sin(a * 7.0)) + 0.03 * sin(a * 3.0 + 1.0);
		ALBEDO = tint.rgb * col * energy * tint.a * smoothstep(e, e - 0.05, r);
	} else if (kind == 3) {
		ALBEDO = tint.rgb * col * energy * tint.a * (1.0 - smoothstep(0.70 - pen, 0.70 + pen, r));
	} else {
	float e = mix(0.52, 0.96, pow(abs(cos(a * 4.0)), 3.0));
	ALBEDO = tint.rgb * col * energy * tint.a * (1.0 - smoothstep(e - pen, e + pen, r)) * (0.75 + 0.35 * smoothstep(0.5, 0.0, r));
	}
}
