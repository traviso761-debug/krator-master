shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE FLOOR OF THE WORKSHOPS' TABLE (ls_z_restore.gd): what could not be mended, laid in lime round the hearth. Ten years make a ring; a thread of brass every hundred; the eightieth ring
// is not closed yet, and past it lies plain lime to the corners. VERTEX: the zone's own metres. Every ten years have a green, a brown or a white they broke most of, so that from afar it is
// the end of a felled tree, and from close by it is crockery.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the lime
uniform sampler2D glz : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // a glaze, for its clouds
uniform vec2 mid = vec2(22.3, 9.8);
uniform float r0 = 1.10;
uniform float wide = 0.075;
uniform float rings = 80.0;
uniform vec2 open_ = vec2(0.436, 2.007);      // from here to here (radians, from north, clockwise) the last ring is still to be laid
varying vec2 at;

float h1(float n) { return fract(sin(n * 12.9898 + 1.7) * 43758.5453); }
vec3 h3(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yxz + 33.33); return fract((q.xxy + q.yzz) * q.zyx); }

const vec3 GLAZE[8] = vec3[8](vec3(0.470, 0.590, 0.500), vec3(0.235, 0.370, 0.300), vec3(0.150, 0.072, 0.038), vec3(0.720, 0.705, 0.650),
	vec3(0.520, 0.335, 0.215), vec3(0.500, 0.365, 0.150), vec3(0.052, 0.050, 0.050), vec3(0.700, 0.700, 0.680));

float many(float k) { return floor(6.28318 * (r0 + wide * (k + 0.5)) / (0.062 + 0.050 * h1(k * 3.1))); }
float gaps(float k) { return 0.03 + 0.30 * pow(h1(k * 7.7), 2.0); }
int first(float k) { return int(h1(k * 1.37) * 4.999); }
int second(float k) { return int(h1(k * 2.71 + 5.0) * 7.999); }
bool laid(float k, float a) { return k >= 0.0 && k < rings && !(k > rings - 1.5 && a > open_.x && a < open_.y); }

void vertex() { at = VERTEX.xz - mid; }

void fragment() {
	float r = length(at);
	float a = atan(at.x, -at.y);
	a += a < 0.0 ? 6.28318 : 0.0;
	float k0 = floor((r - r0) / wide);
	float fw = max(length(dFdx(at)), length(dFdy(at)));
	vec3 lime = texture(alb, at * 0.42).rgb;
	float ll = dot(lime, vec3(0.3333));
	lime = vec3(0.60, 0.565, 0.500) * mix(0.80, 1.14, smoothstep(0.45, 0.95, ll));
	vec3 col = lime * (1.0 - 0.10 * smoothstep(0.55, 0.9, texture(glz, at * 0.13).g));
	float rough = 0.82;
	float metal = 0.0;
	vec3 n = vec3(0.0, 1.0, 0.0);
	float near = 1.0 - smoothstep(0.012, 0.034, fw);
	if (laid(k0, a)) {
		// what the ring is from afar
		vec3 all = vec3(0.40, 0.36, 0.30);
		vec3 far = mix(GLAZE[first(k0)] * 0.62 + GLAZE[second(k0)] * 0.20 + all * 0.18, lime, 0.16 + gaps(k0));
		vec3 one = lime;
		if (near > 0.0) {
			// the sherds: nearest of the sites in this ring, the one before and the one after
			float best = 1e9;
			vec2 mr = vec2(0.0);
			vec2 id = vec2(0.0);
			vec2 sites[9];
			for (int i = -1; i <= 1; i++) {
				float k = k0 + float(i);
				float m = many(max(k, 0.0));
				float j0 = floor(a / 6.28318 * m);
				for (int j = -1; j <= 1; j++) {
					float jj = mod(j0 + float(j) + m, m);
					vec3 h = h3(vec2(k * 1.31 + 7.0, jj * 1.17 + 3.0));
					float as = 6.28318 * (j0 + float(j) + 0.5 + 0.78 * (h.x - 0.5)) / m;
					float rs = r0 + wide * (k + 0.5 + 0.62 * (h.y - 0.5));
					vec2 d = vec2((as - a) * r, rs - r);
					sites[(i + 1) * 3 + j + 1] = d;
					float dd = dot(d, d);
					if (dd < best) { best = dd; mr = d; id = vec2(k, jj); }
				}
			}
			float edge = 1e9;
			for (int i = 0; i < 9; i++) {
				vec2 d = sites[i] - mr;
				float l = length(d);
				if (l > 1e-4) { edge = min(edge, dot(0.5 * (sites[i] + mr), d / l)); }
			}
			vec3 h = h3(id * 1.7 + 11.0);
			vec3 g = h3(id * 2.3 + 29.0);
			if (h.x > gaps(id.x) && laid(id.x, a)) {
				int w = h.y < 0.62 ? first(id.x) : h.y < 0.82 ? second(id.x) : int(g.x * 7.999);
				vec3 c = GLAZE[w];
				vec3 cl = texture(glz, mr * 1.7 + g.xy * 3.0).rgb;
				c *= 0.72 + 0.42 * g.y + 0.35 * (dot(cl, vec3(0.3333)) - 0.45);
				// a line of whatever was painted on it
				float t = 6.28318 * g.z;
				float q = dot(mr, vec2(cos(t), sin(t))) + 0.012 * (g.x - 0.5) + 2.2 * dot(mr, mr);
				float soft = max(fw, 0.0006);
				float line = 1.0 - smoothstep(0.0016, 0.0016 + soft * 1.5, abs(q));
				line = max(line, (1.0 - smoothstep(0.0030, 0.0030 + soft * 1.5, abs(q - 0.0095))) * step(0.5, h.z));
				vec3 ink = w == 7 ? vec3(0.105, 0.165, 0.350) : w == 3 ? vec3(0.170, 0.110, 0.070) : c * 0.55;
				c = mix(c, ink, line * (w == 7 ? 0.92 : step(0.55, g.x) * 0.80));
				float gap = 0.0030 + 0.0030 * g.y;
				float in_ = smoothstep(gap - soft, gap + soft, edge);
				float rim = smoothstep(gap, gap + 0.007, edge);
				one = mix(lime * 0.72, c * mix(0.62, 1.0, rim), in_);
				bool raw = w == 4;
				rough = mix(rough, raw ? 0.74 : 0.17 + 0.16 * g.z, in_ * near);
				n = normalize(vec3((g.x - 0.5) * 0.10, 1.0, (g.y - 0.5) * 0.10) * vec3(in_, 1.0, in_));
				n.xz += (1.0 - rim) * in_ * 0.22 * normalize(mr + 1e-5);
			} else {
				rough = 0.86;
			}
		}
		col = mix(far, one, near);
		rough = mix(0.42, rough, near);
	}
	// where the last ring will go: a line of charcoal, drawn with a cord
	if (a > open_.x && a < open_.y) {
		float o = abs(r - r0 - wide * rings);
		col = mix(col, vec3(0.055, 0.050, 0.046), 0.80 * (1.0 - smoothstep(0.0022, 0.0022 + max(fw, 0.0008), o)) * min(1.0, 0.0044 / max(fw, 0.0008)));
	}
	// a hundred years, and a thread of brass
	float c10 = (r - r0) / (wide * 10.0);
	float b = abs(c10 - round(c10)) * wide * 10.0;
	if (round(c10) > 0.5 && round(c10) < rings * 0.1 + 0.5 && !(round(c10) > rings * 0.1 - 0.5 && a > open_.x && a < open_.y)) {
		float w = max(0.0036, fw * 0.55);
		float f = (1.0 - smoothstep(w, w + max(fw, 0.0008), b)) * 0.0036 / w;
		col = mix(col, vec3(0.62, 0.43, 0.18), f);
		metal = f * 0.85;
		rough = mix(rough, 0.30, f);
		n = mix(n, vec3(0.0, 1.0, 0.0), f);
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.5;
	vec3 wn = normalize(n);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(wn, 0.0)).xyz);
}
