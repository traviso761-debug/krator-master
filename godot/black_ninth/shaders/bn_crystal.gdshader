shader_type spatial;
render_mode cull_back, unshaded;
// THE NINTH LENS, by daylight (bn_z_s9.gd, _prism; the same bar as bn_ancient.gd's prism_mesh, its long axis along its own z, one edge up). Clear glass has no look of its
// own: it is what one sees through it and in it. So each ray is followed: in at the face that is seen, round the inside for as long as it is thrown back, and out, and
// there it is asked what stands in that direction: the sky, the sun, the pavilion's black columns and blue roof, the floor. Red, green and blue go in by different angles,
// more than glass would have it, and that is where the colours at its edges come from.
uniform float inr = 0.0865;                       // from its middle to a face
uniform float half_l = 0.50;
uniform vec3 sun = vec3(0.98, 0.08, -0.11);       // where that is, and its colour (none: vec3(0))
uniform vec3 sun_col = vec3(1.0, 0.55, 0.28);
uniform vec3 low = vec3(0.60, 0.42, 0.32);        // the sky at the rim, and overhead
uniform vec3 high = vec3(0.10, 0.17, 0.30);
uniform vec3 floor_col = vec3(0.085, 0.080, 0.095);
uniform vec3 roof_col = vec3(0.065, 0.095, 0.180);
uniform vec3 ior = vec3(1.44, 1.52, 1.62);
varying vec3 at;
varying mat3 out_of;                              // from its own axes to the world's

void vertex() {
	at = VERTEX;
	out_of = mat3(MODEL_MATRIX);
}

vec3 world(vec3 d) {
	d = normalize(out_of * d);
	vec3 c = mix(low, high, pow(clamp(d.y * 1.6, 0.0, 1.0), 0.6));
	float s = max(dot(d, normalize(sun)), 0.0);
	c += sun_col * (pow(s, 600.0) * 26.0 + pow(s, 24.0) * 0.55);
	float az = atan(d.z, d.x);
	float post = smoothstep(0.955, 0.985, cos((az - 0.3926991) * 8.0));      // the eight columns, black, a hair of gilt
	c = mix(c, vec3(0.010, 0.009, 0.010) + vec3(0.30, 0.17, 0.05) * smoothstep(0.90, 0.955, cos((az - 0.3926991) * 8.0)) * (1.0 - post), post);
	c = mix(c, roof_col + vec3(0.42, 0.26, 0.08) * smoothstep(0.985, 0.995, cos((az - 0.3926991) * 8.0)), smoothstep(0.60, 0.64, d.y));
	return mix(floor_col, c, smoothstep(-0.10, -0.06, d.y));
}

// out of the bar from a point p on or in it, along d; n: how much slower light is in it
vec3 through(vec3 p, vec3 d, float n) {
	vec3 side[3] = { vec3(-0.8660254, 0.5, 0.0), vec3(0.8660254, 0.5, 0.0), vec3(0.0, -1.0, 0.0) };
	float left = 1.0;
	for (int b = 0; b < 7; b++) {
		float t = 1e3;
		vec3 m = vec3(0.0, 0.0, 1.0);
		for (int i = 0; i < 3; i++) {
			float k = dot(d, side[i]);
			if (k > 1e-5) {
				float s = (inr - dot(p, side[i])) / k;
				if (s < t) { t = s; m = side[i]; }
			}
		}
		if (abs(d.z) > 1e-5) {
			float s = (half_l * sign(d.z) - p.z) / d.z;
			if (s < t) { t = s; m = vec3(0.0, 0.0, sign(d.z)); }
		}
		p += d * max(t, 0.0);
		vec3 e = refract(d, -m, n);
		if (dot(e, e) > 0.1) { return world(e) * left; }
		d = reflect(d, m);
		left *= 0.97;
	}
	return world(d) * left * 0.6;
}

void fragment() {
	vec3 n = vec3(0.0);
	// (the face, by where the point lies: a bar has only five)
	float a0 = dot(at, vec3(-0.8660254, 0.5, 0.0));
	float a1 = dot(at, vec3(0.8660254, 0.5, 0.0));
	float a2 = -at.y;
	float a3 = abs(at.z) - half_l + inr;
	float top = max(max(a0, a1), max(a2, a3));
	n = a3 >= top - 1e-4 ? vec3(0.0, 0.0, sign(at.z)) : (a0 >= top - 1e-4 ? vec3(-0.8660254, 0.5, 0.0) : (a1 >= top - 1e-4 ? vec3(0.8660254, 0.5, 0.0) : vec3(0.0, -1.0, 0.0)));
	vec3 eye = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	vec3 d = normalize(at - eye);
	vec3 c;
	for (int i = 0; i < 3; i++) { c[i] = through(at, refract(d, n, 1.0 / ior[i]), ior[i])[i]; }
	float f = 0.043 + 0.957 * pow(1.0 - clamp(-dot(d, n), 0.0, 1.0), 5.0);
	c = mix(c, world(reflect(d, n)), f);
	// internal sunlight transmission and subtle glass body glow (so the crystal reads as bright glass, not a dark prism)
	float sun_face = pow(clamp(dot(n, normalize(sun)) * 0.5 + 0.5, 0.0, 1.0), 1.6);
	c += sun_col * (0.26 + 0.24 * sun_face) + low * 0.20 + vec3(0.06, 0.07, 0.09);
	// its edges are ground: a delicate line of light along each
	float second = -1e3;
	for (int i = 0; i < 4; i++) {
		float v = i == 0 ? a0 : (i == 1 ? a1 : (i == 2 ? a2 : a3));
		if (v < top - 1e-4) { second = max(second, v); }
	}
	float edge = top - second;
	float w = max(0.0045, fwidth(edge));
	c += (low * 0.45 + sun_col * 0.28 + vec3(0.04)) * smoothstep(w * 2.2, w * 0.4, edge);
	ALBEDO = c;
}
