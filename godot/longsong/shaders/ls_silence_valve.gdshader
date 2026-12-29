shader_type spatial;
render_mode cull_back, blend_mix, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;
// A VALVE (the Radio Room): a bulb with something red-hot standing in it. What is inside is reckoned from where one stands, along the line of sight through the part's own axes
// (y up, its foot at 0), so that the sheath turns, and shows and hides its glow, as one walks past. The silver at the crown is what keeps the vacuum.
uniform vec3 hot = vec3(1.0, 0.40, 0.10);
uniform vec3 haze = vec3(0.0);          // (some have a vapour in them, and that is what is blue in this room)
uniform float energy = 5.0;
uniform float r = 0.06;
uniform float h = 0.26;
instance uniform float dim = 1.0;
varying vec3 lp;
varying vec3 ce;
varying float own;

void vertex() {
	lp = VERTEX;
	ce = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
	own = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec3 d = normalize(lp - ce);
	float a = max(dot(d.xz, d.xz), 1e-5);
	float b = dot(lp.xz, d.xz);
	float near = -b / a;                                    // where it comes closest to the axis
	vec3 q = lp + d * near;
	float off = length(q.xz);
	// the sheath
	float rp = 0.50 * r;
	float disc = b * b - a * (dot(lp.xz, lp.xz) - rp * rp);
	float sheath = 0.0;
	float slit = 0.0;
	float shade = 0.0;
	if (disc > 0.0) {
		float t = (-b - sqrt(disc)) / a;
		vec3 s = lp + d * t;
		float v = s.y / h;
		if (t > 0.0 && v > 0.24 && v < 0.64) {
			float an = atan(s.x, s.z) / 6.2831853 + own;
			float f = abs(fract(an * 2.0) - 0.5);           // two seams that stand open
			slit = smoothstep(0.075, 0.045, f);
			float fin = abs(fract(an * 8.0) - 0.5) * 2.0;
			sheath = 1.0;
			shade = mix(0.45, 1.0, fin) * mix(0.35, 1.0, clamp(-dot(normalize(vec3(s.x, 0.0, s.z)), d), 0.0, 1.0));
		}
	}
	float y = q.y / h;
	float span = smoothstep(0.12, 0.17, y) * (1.0 - smoothstep(0.70, 0.76, y));
	float wire = exp(-pow(off / (0.085 * r), 2.0)) * span * step(0.0, near);
	float halo = exp(-off / (0.42 * r)) * smoothstep(0.02, 0.2, y) * (1.0 - smoothstep(0.66, 0.95, y)) * step(0.0, near);
	float mica = 0.0;
	for (int j = 0; j < 2; j++) {
		float t = ((j == 0 ? 0.68 : 0.20) * h - lp.y) / (abs(d.y) < 1e-4 ? 1e-4 : d.y);
		vec3 s = lp + d * t;
		mica = max(mica, step(0.0, t) * step(length(s.xz), 0.70 * r) * 0.5);
	}
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rim = pow(1.0 - ndv, 3.0);
	float silver = smoothstep(0.80, 0.90, lp.y / h);
	float chord = clamp(-2.0 * b / a / r, 0.0, 2.0) * smoothstep(0.05, 0.2, lp.y / h) * (1.0 - smoothstep(0.70, 0.86, lp.y / h));
	float live = dim * (0.94 + 0.06 * sin(TIME * (3.0 + own * 4.0) + own * 40.0));
	wire *= 1.0 - sheath * (1.0 - slit);
	vec3 e = hot * energy * live * (wire * 1.6 + sheath * slit * 0.7 + halo * 0.10 + mica * 0.03) + haze * live * chord;
	ALBEDO = mix(mix(vec3(0.05), vec3(0.16, 0.15, 0.14) * shade, sheath), vec3(0.42, 0.42, 0.44), silver);
	METALLIC = silver;
	ROUGHNESS = mix(0.06, 0.18, silver);
	SPECULAR = 0.6;
	EMISSION = e * (1.0 - silver);
	ALPHA = clamp(0.05 + sheath * 0.92 + mica * 0.5 + rim * 0.5 + silver + dot(e, vec3(0.4)), 0.0, 1.0);
}
