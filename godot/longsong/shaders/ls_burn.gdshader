shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE GLYPHS OF THE GREAT WHEEL (ls_z_glass.gd): sixteen signs cut a hand deep into a drum of cast bronze seven metres across, and what burns in them.
// The burning does not turn with the wheel. It stands where the wheel looks at a niche: a glyph flares as it comes round to face one, and cools as it goes on to the
// next. Seven niches. At the eighth, in the north, they go out, one after another, and come on again behind it.
// The signs are worked out here and not drawn on anything, so their edges are sharp from an arm's length and from across the hall.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.2;
uniform vec3 tint = vec3(0.60, 0.44, 0.28);
uniform float R = 7.2;
uniform vec4 row[8];            // a band: from, to (its own height), how many signs go round it, how much of its cell a sign takes
uniform int rows = 0;
uniform float deep = 0.07;
uniform float energy = 3.2;
uniform float least = 0.10;     // what is left of the fire between two niches
uniform float north = 0.0;      // ... and before the eighth
varying vec3 lp;
varying vec3 from_axis;

float sg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }
float bx(vec2 p, vec2 h) { vec2 q = abs(p) - h; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0); }
vec2 petal(vec2 p, float n) { float a = atan(p.x, p.y); float w = 6.2831853 / n; a = mod(a + w * 0.5, w) - w * 0.5; return length(p) * vec2(abs(sin(a)), cos(a)); }
float h1(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

// how far p is from the cut (below 0: in it). The sixteen of ls_parts.gd SIGNS, in a cell one wide
float glyph(int i, vec2 p) {
	vec2 a = vec2(abs(p.x), p.y);
	if (i == 0) { float r = length(p); return min(r - 0.075, min(abs(r - 0.20) - 0.035, abs(r - 0.345) - 0.035)); }
	if (i == 1) { float r = (abs(p.x) + abs(p.y)) * 0.7071; return min(r - 0.075, min(abs(r - 0.165) - 0.030, abs(r - 0.270) - 0.034)); }
	if (i == 2) { return min(bx(p - vec2(0.0, -0.27), vec2(0.36, 0.055)), min(bx(p - vec2(0.0, 0.0), vec2(0.24, 0.055)), bx(p - vec2(0.0, 0.27), vec2(0.12, 0.055)))); }
	if (i == 3) { return min(length(p - vec2(0.0, 0.25)) - 0.10, min(sg(p, vec2(0.0, 0.08), vec2(0.0, -0.34)) - 0.042, sg(a, vec2(0.0, 0.01), vec2(0.25, 0.01)) - 0.042)); }
	if (i == 4) { float y = p.y - 0.055 * sin(p.x * 15.0); float c = clamp(floor(y / 0.21 + 0.5), -1.0, 1.0); return max(abs(y - c * 0.21) * 0.82 - 0.037, abs(p.x) - 0.36); }
	if (i == 5) { float r = length(p); vec2 q = petal(p, 8.0); return min(abs(r - 0.335) - 0.040, min(r - 0.085, max(q.x - 0.024, r - 0.335))); }
	if (i == 6) { vec2 q = abs(p); return min(max((q.x - q.y * 0.80 - 0.018) * 0.78, q.y - 0.29), bx(vec2(p.x, q.y - 0.345), vec2(0.30, 0.030))); }
	if (i == 7) { return min(min(sg(p, vec2(-0.36, -0.27), vec2(-0.09, 0.30)), sg(p, vec2(-0.09, 0.30), vec2(0.07, -0.02))), min(min(sg(p, vec2(0.07, -0.02), vec2(0.16, 0.12)), sg(p, vec2(0.16, 0.12), vec2(0.36, -0.27))), sg(p, vec2(-0.36, -0.27), vec2(0.36, -0.27)))) - 0.038; }
	if (i == 8) { float d = sg(p, vec2(0.0, -0.37), vec2(0.0, 0.30)) - 0.026; float c = clamp(floor((a.y - a.x * 0.8 + 0.09) / 0.135 + 0.5), 0.0, 3.0); vec2 b = vec2(0.045, -0.09 + c * 0.135 + 0.02); return min(d, sg(a, b, b + vec2(0.10, 0.10)) - 0.040); }
	if (i == 9) { vec2 q = petal(p, 8.0); return min(length(p) - 0.155, sg(q, vec2(0.0, 0.245), vec2(0.0, 0.365)) - 0.032); }
	if (i == 10) { return min(min(sg(p, vec2(-0.33, -0.32), vec2(-0.33, 0.20)), sg(p, vec2(-0.33, 0.20), vec2(0.0, 0.20))), min(min(sg(p, vec2(0.0, 0.20), vec2(0.0, -0.20)), sg(p, vec2(0.0, -0.20), vec2(0.33, -0.20))), sg(p, vec2(0.33, -0.20), vec2(0.33, 0.32)))) - 0.040; }
	if (i == 11) { vec2 r = vec2(p.x + p.y, p.y - p.x) * 0.7071; return max(min(bx(p, vec2(0.235)), bx(r, vec2(0.235))), 0.095 - length(p)); }
	if (i == 12) { return min(min(sg(a, vec2(0.0, 0.35), vec2(0.36, 0.06)), sg(a, vec2(0.27, 0.06), vec2(0.27, -0.33))) - 0.036, min(sg(a, vec2(0.0, -0.33), vec2(0.27, -0.33)) - 0.036, bx(p - vec2(0.0, -0.17), vec2(0.060, 0.13)))); }
	if (i == 13) { return min(abs(length(p - vec2(-0.045, -0.045)) - 0.27) - 0.040, min(length(p - vec2(0.27, 0.27)) - 0.085, max(abs(p.y + 0.045 - 0.10 * p.x) - 0.026, length(p - vec2(-0.045, -0.045)) - 0.27))); }
	if (i == 14) { float v = max(length(p - vec2(0.17, 0.0)), length(p + vec2(0.17, 0.0))) - 0.375; return min(abs(v + 0.036) - 0.036, max(length(p * vec2(1.0, 0.7)) - 0.055, -0.4)); }
	float s = 0.66 * p.x * p.x / 0.0841;
	float g = abs(p.y - 0.33 + s) / sqrt(1.0 + pow(1.32 * p.x / 0.0841, 2.0)) - 0.040;
	return min(max(g, -0.36 - p.y), min(sg(a, vec2(0.20, -0.33), vec2(0.38, -0.33)) - 0.038, length(p - vec2(0.0, -0.12)) - 0.060));
}

vec3 ember(float h) {
	return mix(vec3(0.42, 0.050, 0.004), vec3(1.0, 0.34, 0.062), smoothstep(0.0, 0.50, h)) * mix(0.22, 1.0, h) + vec3(0.40, 0.46, 0.22) * smoothstep(0.55, 1.1, h);
}

void vertex() {
	lp = VERTEX;
	from_axis = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz;
}

void fragment() {
	float ang = atan(lp.x, -lp.z);
	vec2 m = vec2(ang * R, lp.y);
	vec2 dx = dFdx(m);
	vec2 dy = dFdy(m);
	dx.x -= abs(dx.x) > R ? sign(dx.x) * 6.2831853 * R : 0.0;      // (round the back the angle jumps)
	dy.x -= abs(dy.x) > R ? sign(dy.x) * 6.2831853 * R : 0.0;
	float px = max(length(dx) + length(dy), 1e-4) * 0.5;
	vec3 T = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(cos(ang), 0.0, sin(ang), 0.0)).xyz);
	vec3 N = normalize(NORMAL);
	vec3 B = normalize(cross(N, T));
	B *= sign(dot(B, (VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz) + 1e-4);
	vec3 a = textureGrad(alb, m / tile, dx / tile, dy / tile).rgb;
	vec3 n = textureGrad(nrm, m / tile, dx / tile, dy / tile).xyz * 2.0 - 1.0;
	float r = textureGrad(rgh, m / tile, dx / tile, dy / tile).r;
	float worn = 0.5 + 0.5 * sin(m.x * 0.37 + sin(lp.y * 1.3) * 1.7);
	vec3 c = a * tint * mix(0.75, 1.15, worn);
	float ro = clamp(r * 0.75 + 0.18, 0.12, 1.0);
	vec2 nn = n.xy * 0.55;
	vec3 em = vec3(0.0);
	float metal = 0.85;
	float az = atan(from_axis.x, -from_axis.z) * 57.29578;
	float q8 = az / 45.0;
	float near = floor(q8 + 0.5);
	float dz = (q8 - near) * 45.0;
	float peak = dz < 0.0 ? exp(-pow(dz / 6.5, 2.0)) : exp(-dz / 11.0);      // (lit quickly; cools slowly: the wheel turns that way)
	bool is_n = abs(near) < 0.5;
	float heat = (least + (1.0 - least) * (is_n ? 0.0 : peak)) * mix(north, 1.0, smoothstep(10.0, 27.0, abs(az)));
	for (int j = 0; j < rows; j++) {
		if (lp.y <= row[j].x || lp.y >= row[j].y) {
			continue;
		}
		float cw = 6.2831853 * R / row[j].z;
		float x = m.x / cw;
		float ix = mod(floor(x), row[j].z);
		vec2 p = vec2((fract(x) - 0.5) * cw, lp.y - 0.5 * (row[j].x + row[j].y));
		float s = min(cw, row[j].y - row[j].x) * row[j].w;
		int id = int(mod(ix * 7.0 + float(j) * 5.0, 16.0));
		float d = glyph(id, p / s) * s;
		// down in the cut: where this line of sight meets its floor
		vec3 vt = vec3(dot(VIEW, T), dot(VIEW, B), max(dot(VIEW, N), 0.12));
		float dp = min(deep, s * 0.09);
		float f = glyph(id, (p - vt.xy / vt.z * dp) / s) * s;
		float in_ = 1.0 - smoothstep(-px, px, d);
		float bed = 1.0 - smoothstep(-px, px, f);
		float own = heat * (0.86 + 0.14 * sin(TIME * (0.7 + h1(vec2(ix, float(j)))) + 6.28 * h1(vec2(float(j), ix))));
		vec3 e = ember(own) * energy * (0.35 + 0.65 * smoothstep(0.0, -0.05 * s, f));
		vec3 wall = ember(own * 0.6) * energy * 0.22;
		em = mix(vec3(0.0), mix(wall, e, bed), in_) + ember(own) * energy * 0.050 * exp(-max(d, 0.0) / (0.05 * s)) * (1.0 - in_);
		float eps = 0.006 * s + px * 0.5;
		vec2 g = vec2(glyph(id, (p + vec2(eps, 0.0)) / s) - glyph(id, (p - vec2(eps, 0.0)) / s), glyph(id, (p + vec2(0.0, eps)) / s) - glyph(id, (p - vec2(0.0, eps)) / s)) * s / (2.0 * eps);
		float lip = (1.0 - smoothstep(0.004, 0.030, abs(d - 0.010))) * (1.0 - in_) * (1.0 - smoothstep(0.02, 0.08, px));
		nn += -g * lip * 0.9;
		c = mix(c * (1.0 + 0.5 * lip), vec3(0.012, 0.009, 0.007), in_);
		metal *= 1.0 - in_;
		ro = mix(ro - lip * 0.12, 0.85, in_);
	}
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = clamp(ro, 0.1, 1.0);
	NORMAL = normalize(N + T * nn.x + B * nn.y);
	EMISSION = em;
}
