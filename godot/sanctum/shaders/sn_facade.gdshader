shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE STAR FROM OUTSIDE: ash-white stone, a rib every bay, a string course every storey, a balcony every six, and in each great bay
// a lancet eleven metres wide of black glass: three hundred of them on the building, one in seventeen lit. UV in metres; its lower
// parts go into the cloud.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform float cloud_y = 70.0;
uniform float cloud_k = 30.0;
uniform vec3 cloud_c = vec3(0.86, 0.88, 0.90);
uniform float lit = 0.06;
uniform vec3 glow = vec3(1.0, 0.70, 0.38);
uniform float bay = 24.5;
uniform float win = 5.5;              // the lancet's half width; 0: none
uniform float rib = 4.9;
uniform float gold = 0.0;
uniform float tall = 0.0;              // a tower: its lights are strips the height of a storey, a green bronze panel between
varying vec3 wp;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float lancet(vec2 p, float hw, float foot, float spring, float top) {      // < 0 inside: a stepped pointed head
	float d = max(abs(p.x) - hw, foot - p.y);
	float t = clamp((p.y - spring) / (top - spring), 0.0, 1.0);
	float s = floor(t * 6.0) / 6.0;
	return max(d, max(abs(p.x) - hw * sqrt(max(0.0, 1.0 - s * s)), p.y - top));
}
void fragment() {
	vec2 m = vec2(UV.x, wp.y);
	float w = fwidth(m.x) + fwidth(m.y) + 1e-4;
	vec3 st = mix(texture(alb, m / 7.0).rgb, texture(alb, m / 41.0 + 0.3).rgb, 0.5) * tint;
	vec3 n = vec3(0.0, 0.0, 1.0);
	float far = smoothstep(1.2, 0.2, w);
	// ribs and courses
	float rx = (fract(m.x / rib) - 0.5) * rib;
	float rd = abs(rx) - 0.55;
	float on = 1.0 - smoothstep(-w, w, rd);
	n.x += (smoothstep(0.35, 0.0, abs(rd)) * sign(rx)) * 0.7 * far;
	st *= mix(0.80, 1.05, on);
	float sy = fract(m.y / 5.0) * 5.0;
	st *= mix(1.0, 0.72, (1.0 - smoothstep(0.0, 0.28 + w, sy)) * (1.0 - on * 0.5));
	float big = fract((m.y - 15.0) / 30.0) * 30.0;
	float bal = 1.0 - smoothstep(1.4 - w, 1.4 + w, big);
	st = mix(st, tint * vec3(0.80, 0.77, 0.70), bal * 0.8);
	st *= mix(1.0, 0.5, (1.0 - smoothstep(0.0, 1.6, 30.0 - big)));
	// small lights between the ribs, two a storey
	vec2 sc = vec2(m.x / rib, m.y / 5.0);
	vec2 si = floor(sc);
	vec2 sp = vec2(abs(rx) - rib * 0.27, sy - 2.5);
	float sm = max(abs(sp.x) - mix(0.42, 0.66, tall), abs(sp.y) - mix(1.35, 1.95, tall));
	st = mix(st, vec3(0.07, 0.12, 0.10), tall * (1.0 - smoothstep(-w, w, abs(sp.x) - 0.66)));
	float so = 1.0 - smoothstep(-w, w, sm);
	float slit = step(h2(si + vec2(sign(rx) * 0.3, 3.0)), lit);
	vec3 e = glow * slit * so * 0.7 * far;
	float glass = so;
	// the great lancets
	if (win > 0.0) {
		float bi = floor(m.x / bay);
		float lv = floor((m.y - 15.0) / 30.0);
		vec2 p = vec2((fract(m.x / bay) - 0.5) * bay, m.y - 15.0 - lv * 30.0);
		float d = lancet(p, win, 4.0, 14.0, 26.0);
		float d2 = lancet(p, win - 1.2, 5.0, 14.0, 24.6);
		float rev = 1.0 - smoothstep(-w, w, d);
		float g2 = 1.0 - smoothstep(-w, w, d2);
		st = mix(st, tint * vec3(0.86, 0.82, 0.74) * 0.75, rev);
		e *= 1.0 - rev;
		glass = mix(glass, 0.0, rev);
		n.x = mix(n.x, -sign(p.x) * 0.55 * (1.0 - g2), rev);
		float tr = 1.0 - smoothstep(0.12, 0.12 + w, min(abs(fract(p.x / 1.43 + 0.5) - 0.5) * 1.43, abs(fract(p.y / 2.6) - 0.5) * 2.6));
		glass = max(glass, g2 * (1.0 - tr));
		st = mix(st, vec3(0.30, 0.20, 0.08), g2 * tr);
		float on2 = step(h2(vec2(bi, lv) + 7.7), lit);
		e += glow * on2 * g2 * (1.0 - tr) * (0.35 + 0.65 * h2(floor(p / vec2(1.43, 2.6)) + bi)) * 0.8;
	}
	float c = smoothstep(cloud_k, 0.0, wp.y - cloud_y);
	c = c * c * (3.0 - 2.0 * c);
	ALBEDO = mix(mix(mix(st, vec3(0.62, 0.42, 0.14), gold), vec3(0.010, 0.014, 0.018), glass), cloud_c, c);
	ROUGHNESS = mix(mix(0.85, 0.08, glass), 1.0, c);
	METALLIC = gold * (1.0 - glass) * (1.0 - c) * 0.9;
	SPECULAR = mix(0.4, 0.8, glass) * (1.0 - c);
	NORMAL_MAP = vec3(n.xy * 0.5 * (1.0 - c) + 0.5, 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	EMISSION = e * (1.0 - c);
}
