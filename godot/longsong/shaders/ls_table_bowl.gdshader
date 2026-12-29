shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// WHAT IS IN A BOWL (ls_z_table.gd). Tea first, then barley, then whatever the day is: at a sitting everybody has got to somewhere else. Butter tea with its eyes; a lump of
// barley, kneaded in the bowl; and soup, with what was cut on the bench in the kitchen. Which, and how it lies, comes from where the bowl stands.
uniform float kind = -1.0;         // 0 tea, 1 barley in it, 2 soup; less than nothing: by the place
uniform float r0 = 0.069;
uniform vec3 tea : source_color = vec3(0.80, 0.61, 0.42);
uniform vec3 tead : source_color = vec3(0.62, 0.42, 0.25);
uniform vec3 broth : source_color = vec3(0.74, 0.50, 0.22);
uniform vec3 brothd : source_color = vec3(0.50, 0.29, 0.11);
uniform vec3 noodle : source_color = vec3(0.90, 0.78, 0.54);
uniform vec3 green : source_color = vec3(0.27, 0.42, 0.12);
uniform vec3 barley : source_color = vec3(0.76, 0.60, 0.40);
varying vec2 p;
varying flat vec3 seed;            // (flat: interpolated, its last digits would differ from pixel to pixel, and the hash makes sand of that)
varying flat vec3 ax;
varying flat vec3 az;

float h1(float x) { return fract(sin(x * 91.3458) * 47453.5453); }

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	seed = fract(sin(vec3(dot(o.xz, vec2(12.9898, 78.233)), dot(o.xz, vec2(39.346, 11.135)), dot(o.xz, vec2(73.156, 52.235)))) * 43758.5453);
	p = VERTEX.xz / r0;
	ax = normalize((MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz);
	az = normalize((MODEL_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz);
}

void fragment() {
	float k = kind > -0.5 ? kind : (seed.x < 0.36 ? 0.0 : (seed.x < 0.60 ? 1.0 : 2.0));
	float r = length(p);
	float s = seed.y * 57.0;
	float swirl = 0.5 + 0.5 * sin(p.x * 3.1 + s + 1.7 * sin(p.y * 2.3 + s * 0.7));
	vec3 c = k < 1.5 ? mix(tead, tea, 0.55 + 0.35 * swirl) : mix(brothd, broth, 0.35 + 0.50 * swirl);
	float rough = 0.08;
	float shine = 0.5;
	vec2 n = vec2(0.0);
	for (int i = 0; i < 11; i++) {      // the eyes: butter, or fat
		float f = float(i) + s;
		float a = h1(f) * 6.2831853;
		vec2 q = vec2(cos(a), sin(a)) * sqrt(h1(f + 0.37)) * 0.88;
		float w = mix(0.030, 0.105, h1(f + 0.71) * h1(f + 0.11));
		float d = length(p - q);
		c = mix(c, mix(c, vec3(1.0, 0.80, 0.38), 0.42), smoothstep(w, w * 0.80, d) * (1.0 - 0.45 * smoothstep(w * 0.75, w * 0.35, d)));
	}
	if (k > 0.5 && k < 1.5) {      // barley, kneaded with three fingers: they can be seen
		for (int i = 0; i < 3; i++) {
			float f = float(i) * 3.0 + s;
			float a = h1(f + 0.5) * 0.9 + float(i) * 2.1 + s;
			vec2 q = p - vec2(cos(a), sin(a)) * mix(0.12, 0.34, h1(f + 0.2));
			float w = mix(0.36, 0.50, h1(f + 0.9));
			float d = length(q) / w;
			if (d < 1.0) {
				n = q / w * 0.85;
				c = barley * mix(0.86, 1.05, h1(floor(p.x * 30.0) + 57.0 * floor(p.y * 30.0))) * mix(0.55, 1.0, sqrt(1.0 - d * d));
				rough = 0.75;
				shine = 0.25;
			}
		}
	} else if (k > 1.5) {
		float top = mix(0.10, 1.25, smoothstep(0.42, 0.90, r));      // (they lie in a heap, and go under toward the edge)
		for (int i = 0; i < 12; i++) {
			float f = float(i) * 1.7 + s;
			vec2 q = p - (vec2(h1(f), h1(f + 0.31)) * 1.5 - 0.75);
			float R = mix(0.26, 1.05, h1(f + 0.63));
			float l = length(q);
			float d = (l - R) / 0.052;
			if (abs(d) < 1.0) {
				float z = 0.45 * sqrt(1.0 - d * d) + 0.65 * h1(f + 0.87);
				if (z > top) {
					top = z;
					n = q / max(l, 1e-3) * d * 0.85;
					c = noodle * mix(0.55, 1.0, clamp(z, 0.0, 1.0));
					rough = 0.32;
				}
			}
		}
		for (int i = 0; i < 9; i++) {      // green, cut
			float f = float(i) * 2.3 + s + 9.0;
			float a = h1(f) * 6.2831853;
			vec2 q = p - vec2(cos(a), sin(a)) * sqrt(h1(f + 0.4)) * 0.78;
			float b = h1(f + 0.8) * 6.2831853;
			q = vec2(q.x * cos(b) + q.y * sin(b), q.y * cos(b) - q.x * sin(b)) / vec2(0.150, 0.052 + 0.030 * h1(f + 0.6));
			if (max(abs(q.x), abs(q.y)) < 1.0) {
				c = green * mix(0.70, 1.30, h1(f + 0.1)) * (1.0 - 0.25 * step(0.86, abs(q.y)));
				n = vec2(0.10, 0.18) * q;
				rough = 0.38;
			}
		}
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	SPECULAR = shine;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(ax * n.x + vec3(0.0, 1.0, 0.0) + az * n.y), 0.0)).xyz);
}
