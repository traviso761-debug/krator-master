shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, depth_prepass_alpha;
// OPENWORK: a screen cut from one flat plate (UV in metres). kind 0: the Sultan's eight-pointed star and cross, a square turned on a square;
// 1: lozenges in stepped squares, as the cholets have them; 2: an upright grille with rings; 3: rays and rings round the plate's middle (a moon
// gate's; `mid` is that middle, in UV); 4: a plain square net (rope, iron). Its bars are drawn round, so that a lamp behind it finds their edges.
// From so far off that a bar is less than a pixel it closes to the tone it is seen as, and nothing crawls.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.4;
uniform vec3 tint = vec3(1.0);
uniform int kind = 0;
uniform float cell = 0.24;
uniform float bar = 0.014;                // half a bar's width
uniform vec2 mid = vec2(0.0);
uniform float metal = 0.0;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float spec = 0.5;
uniform vec2 shut = vec2(0.30, 1.0);      // closing begins when a pixel is this share of a cell, and is done at that
uniform float veil = 0.55;                // how much of what is behind is hidden when it has closed

float sq(vec2 p, float r) { vec2 d = abs(p) - r; return max(d.x, d.y); }

float figure(vec2 uv) {
	if (kind == 0) {
		vec2 p = (fract(uv / cell) - 0.5) * cell;
		float a = sq(p, cell * 0.345);
		vec2 r = vec2(p.x + p.y, p.y - p.x) * 0.70710678;
		float b = sq(r, cell * 0.345);
		float star = min(a, b);
		float d = abs(star) - bar;
		vec2 c = abs(p) - cell * 0.5;                                 // the arms that tie one star to the next
		d = min(d, max(min(abs(p.x), abs(p.y)) - bar, -star));
		d = min(d, abs(max(sq(p, cell * 0.13), sq(r, cell * 0.13))) - bar * 0.7);
		d = min(d, max(min(abs(r.x), abs(r.y)) - bar * 0.7, max(star, -max(sq(p, cell * 0.13), sq(r, cell * 0.13)))));
		return d;
	}
	if (kind == 1) {
		vec2 p = abs((fract(uv / cell) - 0.5) * cell);
		float s = cell / 12.0;
		vec2 q = floor(p / s + 0.5);                                   // steps
		float d = 1e3;
		for (int k = 0; k < 2; k++) {
			float lim = k == 0 ? 5.0 : 2.0;
			for (int j = 0; j <= int(lim); j++) {
				float x = s * float(j);
				float y = s * (lim - float(j));
				d = min(d, max(abs(p.x - x - (j < int(lim) ? s * 0.5 : 0.0)) - (j < int(lim) ? s * 0.5 + bar : bar), abs(p.y - y) - bar));
				d = min(d, max(abs(p.x - x - s) - bar, abs(p.y - y + s * 0.5) - s * 0.5 - bar));
			}
		}
		d = min(d, max(abs(p.x - cell * 0.5) - bar, -1.0));
		d = min(d, abs(p.y - cell * 0.5) - bar);
		return d;
	}
	if (kind == 2) {
		vec2 p = vec2((fract(uv.x / cell) - 0.5) * cell, (fract(uv.y / (cell * 4.0)) - 0.5) * cell * 4.0);
		float d = abs(abs(p.x) - cell * 0.5) - bar;
		d = min(d, abs(length(p) - cell * 0.40) - bar * 0.8);
		d = min(d, abs(abs(p.y) - cell * 2.0) - bar * 1.6);
		return d;
	}
	if (kind == 3) {
		vec2 p = uv - mid;
		float r = length(p);
		float a = atan(p.y, p.x);
		float n = 32.0;
		float sec = 6.2831853 / n;
		float d = abs(fract(r / cell + 0.5) - 0.5) * cell - bar;
		float turn = floor(r / cell) * 0.5;
		float aa = (fract(a / sec + turn) - 0.5) * sec;
		d = min(d, max(abs(aa) * r - bar, 0.12 - r));
		return d;
	}
	vec2 p = (fract(uv / cell) - 0.5) * cell;
	return min(abs(p.x), abs(p.y)) - bar;
}

void fragment() {
	float w = max(fwidth(UV.x), fwidth(UV.y));
	float d = figure(UV);
	float far = smoothstep(shut.x, shut.y, w / cell);
	ALPHA = mix(smoothstep(0.6 * w, -0.6 * w, d), veil, far);
	vec3 a = texture(alb, UV / tile).rgb;
	ALBEDO = a * tint * mix(1.0, 0.6, far);
	float e = max(0.003, w * 0.5);
	vec2 g = vec2(figure(UV + vec2(e, 0.0)) - d, figure(UV + vec2(0.0, e)) - d) / e;
	NORMAL_MAP = vec3(0.5 + 0.5 * vec2(g.x, -g.y) * smoothstep(-bar, 0.0, d) * (1.0 - far) * 0.8, 1.0);
	ROUGHNESS = clamp(texture(rgh, UV / tile).r * rough_mul + rough_add, 0.05, 1.0);
	METALLIC = metal;
	SPECULAR = spec;
}
