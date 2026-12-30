shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// A PIERCED SCREEN on one plate. pat: 0 eight-pointed stars and crosses, 1 six-pointed stars and hexagons, 2 the stepped cross, 3 wheels.
// UV in metres, or 0..1 over a panel of `size`. Its bars are drawn round; where one would be thinner than a pixel it closes to its own tone.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.6;
uniform vec3 tint = vec3(1.0);
uniform int pat = 0;
uniform float cell = 0.24;
uniform float bar = 0.028;
uniform vec2 size = vec2(0.0);
uniform float rough = 0.5;
uniform float metal = 0.0;
uniform float open = 1.0;
uniform float rimw = 0.03;

float bx(vec2 p, vec2 h) { vec2 d = abs(p) - h; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0); }
float fig(vec2 p, float bw) {
	float d = 1e3;
	if (pat == 0) {
		vec2 q = (fract(p / cell) - 0.5) * cell;
		float a = cell * 0.354;
		vec2 r = vec2(q.x + q.y, q.x - q.y) * 0.70711;
		d = abs(min(bx(q, vec2(a)), bx(r, vec2(a))));
		d = min(d, abs(length(q) - cell * 0.13));
	} else if (pat == 1) {
		for (int j = 0; j < 3; j++) {
			float t = float(j) * 1.0471976;
			float s = dot(p, vec2(cos(t), sin(t))) / cell;
			d = min(d, abs(abs(fract(s) - 0.5) - 0.25) * cell);
		}
	} else if (pat == 2) {
		vec2 q = (fract(p / cell) - 0.5) * cell;
		float u = cell / 7.0;
		d = abs(min(min(bx(q, vec2(3.0 * u, u)), bx(q, vec2(u, 3.0 * u))), bx(q, vec2(2.0 * u))));
		d = min(d, abs(bx(q, vec2(u * 0.9))));
		d = min(d, min(max(abs(q.x), 3.0 * u - abs(q.y)), max(abs(q.y), 3.0 * u - abs(q.x))));
	} else {
		vec2 q = (fract(p / cell) - 0.5) * cell;
		float l = length(q);
		d = min(abs(l - cell * 0.5), abs(l - cell * 0.16));
		float a = atan(q.y, q.x) / 0.7853982;
		float s = abs(fract(a + 0.5) - 0.5) * 0.7853982 * l;
		d = min(d, max(s, max(l - cell * 0.5, cell * 0.16 - l)));
	}
	return d - bw * 0.5;
}

void fragment() {
	bool pan = size.x > 0.0;
	vec2 p = pan ? vec2(fract(UV.x), UV.y) * size : UV;
	vec2 dd = pan ? vec2(length(vec2(dFdx(UV.x), dFdy(UV.x))), length(vec2(dFdx(UV.y), dFdy(UV.y)))) * size : fwidth(UV);
	float w_min = min(dd.x, dd.y);
	float w_iso = mix(w_min, sqrt(max(dd.x * dd.y, 1e-10)), 0.55);
	float w = min(max(dd.x, dd.y), max(w_iso * 2.2, 1e-5));
	float bw = max(bar, 1.15 * w_iso);          // (seen obliquely its bars follow the finer axis instead of closing into a solid white board)
	float d = fig(p, bw);
	if (pan) {
		vec2 e = min(p, size - p);
		d = min(d, min(e.x, e.y) - rimw);
	}
	float dist_far = smoothstep(cell * 0.28, cell * 0.52, w_iso);
	float far = max(1.0 - open, dist_far);
	ALPHA = max(smoothstep(0.5 * w, -0.5 * w, d), far);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALBEDO = texture(alb, p / tile).rgb * tint * mix(1.0, 0.42, dist_far) * mix(1.0, 0.72, 1.0 - open);
	float q = bar * 0.12;
	vec2 g = vec2(fig(p + vec2(q, 0.0), bw) - fig(p - vec2(q, 0.0), bw), fig(p + vec2(0.0, q), bw) - fig(p - vec2(0.0, q), bw)) / (2.0 * q);
	NORMAL_MAP = vec3(0.5 + 0.5 * vec2(g.x, g.y) * smoothstep(-bar * 0.45, 0.0, d) * (1.0 - far) * 0.75, 1.0);
	ROUGHNESS = rough;
	METALLIC = metal;
	SPECULAR = 0.45;
}
