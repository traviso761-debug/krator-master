shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix, shadows_disabled, specular_disabled, diffuse_lambert;
// THE THREADS OF THOSE WHO SLEEP IN THE HOUSE (PLAN.md, section 10): black, taut, two or three millimetres thick, one piece of each to an instance (its y goes along it, 0
// to 1; a ribbon that always faces one, never thinner than a pixel but then so much fainter). What a black thread shows is the light that lies along it.
//   custom   x, y: which part of its own thread this piece is (0 at the sleeper, 1 at the thing); z: which finger holds its end (1..5; 0: a comb does); w: how
//            much of it hangs when nothing pulls
//   colour   r: the thread's own number; g, b: where its loose end comes to lie
uniform float t = 0.0;
uniform float thick = 0.0026;
uniform vec3 tip[6];                   // the fingertips, in the world
uniform float slack = 0.0;
uniform float shake = 0.0;             // all of them at once
uniform vec4 plucked = vec4(-1.0, 0.0, 0.0, 0.0);      // one that has been touched: its number, how long ago
uniform float dreams = 1.0;            // how many of the sleepers are at it
uniform vec3 silver = vec3(0.62, 0.70, 0.92);
uniform float white = 0.0;             // one that is white, and has nothing to do with the others
varying float side;
varying float along;
varying float cover;
varying flat float own;
varying vec3 T;
varying float whole;

float h(float x) { return fract(sin(x * 127.1 + 3.7) * 4375.5453); }

void vertex() {
	own = COLOR.r;
	vec3 a = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 b = (MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 1.0)).xyz;
	int f = int(INSTANCE_CUSTOM.z + 0.5);
	float loose = slack;
	if (f > 0) {
		vec3 e = tip[f];
		vec3 down = a + vec3((COLOR.g - 0.5) * 1.5, -min(length(e - a), 2.2 + 1.2 * COLOR.b), (COLOR.b - 0.5) * 1.5);
		b = mix(e, down, smoothstep(0.0, 1.0, slack));
	}
	float y = VERTEX.y;
	float L = length(b - a);
	vec3 d = (b - a) / max(L, 1e-4);
	vec3 s1 = normalize(cross(d, abs(d.y) < 0.95 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
	vec3 s2 = cross(d, s1);
	vec3 p = mix(a, b, y);
	float bow = 4.0 * y * (1.0 - y);
	p.y -= bow * L * (0.0012 + loose * 0.16 * INSTANCE_CUSTOM.w);
	whole = mix(INSTANCE_CUSTOM.x, INSTANCE_CUSTOM.y, y);
	// now and then one of them trembles, and what makes it tremble goes along it
	float beat = t * 0.030 + own * 17.0;
	float go = fract(beat);
	float is = step(1.0 - 0.16 * dreams, h(floor(beat) + own * 91.0)) * (1.0 - slack);
	float at = go * 3.4;
	float near = is * exp(-(whole - at) * (whole - at) / (0.026 * 0.026)) * step(at, 1.1);
	float tail = is * step(whole, at) * exp(-(at - whole) * 7.0) * step(at, 1.9);
	float am = 0.004 * near + 0.0022 * tail + 0.0030 * shake;
	if (abs(own - plucked.x) < 0.0005) {
		am += 0.016 * exp(-plucked.y * 1.5);
		float pa = plucked.y * 0.55;
		near += exp(-(whole - pa) * (whole - pa) / (0.045 * 0.045)) * 1.4;
	}
	p += (s1 * sin(t * 61.0 + own * 40.0) + s2 * cos(t * 53.0 + own * 70.0)) * am * bow;
	vec3 v = (VIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec3 dv = normalize(mat3(VIEW_MATRIX) * (d + vec3(0.0, -4.0 * (1.0 - 2.0 * y) * loose * 0.16 * INSTANCE_CUSTOM.w, 0.0)));
	vec3 s = cross(dv, normalize(v));
	s = length(s) > 1e-4 ? normalize(s) : vec3(1.0, 0.0, 0.0);
	float px = -v.z * 2.0 / (abs(PROJECTION_MATRIX[1][1]) * VIEWPORT_SIZE.y);      // (it is below 0 here: the picture's y goes down)
	float w = max(thick * 0.5, px * 0.62);
	cover = clamp(thick * 0.5 / w, 0.32, 1.0);
	side = VERTEX.x;
	along = y * L;
	v += s * VERTEX.x * w;
	T = dv;
	COLOR.a = near;
	NORMAL = normalize(cross(s, dv));
	POSITION = PROJECTION_MATRIX * vec4(v, 1.0);
	VERTEX = v;
}

void fragment() {
	ALBEDO = vec3(0.70, 0.69, 0.66) * white;
	float k = COLOR.a;
	// (a black line, and where a dream goes by a silver one)
	EMISSION = silver * k * 0.55;
	ALPHA = clamp(cover * (1.0 - 0.5 * side * side) * 1.25 + k * 0.8 * (1.0 - side * side), 0.0, 1.0);
	ROUGHNESS = 0.35;
}

void light() {
	// hair's own light (Kajiya and Kay): bright where the line lies across the way halfway between lamp and eye
	vec3 H = normalize(LIGHT + VIEW);
	float th = dot(normalize(T), H);
	float s = pow(sqrt(max(0.0, 1.0 - th * th)), 140.0);
	vec3 L = LIGHT_COLOR * ATTENUATION;
	L /= 1.0 + 2.6 * max(L.r, max(L.g, L.b));      // (they pass within a hand of the lamps: black thread, all the same)
	SPECULAR_LIGHT += L * s * (1.0 - white);
	float tl = dot(normalize(T), LIGHT);
	DIFFUSE_LIGHT += L * white * sqrt(max(0.0, 1.0 - tl * tl)) * 0.5;
}
