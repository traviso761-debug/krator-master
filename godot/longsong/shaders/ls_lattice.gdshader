shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx, depth_prepass_alpha;
// OPENWORK cut from one flat plate (UV in metres; `mid`: its origin). kind 0: the Order's own, wheels of eight laid edge to edge with an hourglass in every gap between
// four of them; 1: hourglasses in rows, foot to head; 2: an upright grille with a ring at every height; 3: rays and rings round the plate's middle (a round window's);
// 4: a plain net. From so far off that a bar is less than a pixel it closes to the tone it is seen as, and nothing crawls.
// (The closing and the drawn roundness after black_ninth/shaders/bn_lattice.gdshader.)
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.4;
uniform vec3 tint = vec3(1.0);
uniform int kind = 0;
uniform float cell = 0.5;
uniform float bar = 0.016;                // half a bar's width
uniform vec2 mid = vec2(0.0);
uniform float metal = 0.0;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float spec = 0.5;
uniform float rays = 32.0;
uniform vec2 shut = vec2(0.30, 1.0);      // closing begins when a pixel is this share of a cell, and is done at that
uniform float veil = 0.55;                // how much of what is behind is hidden when it has closed

float spokes(vec2 p, float n) {          // how far a point is from the nearest of n lines through the middle
	float a = atan(p.y, p.x);
	float s = 6.2831853 / n;
	float q = (fract(a / s + 0.5) - 0.5) * s;
	return abs(sin(q)) * length(p);
}

float figure(vec2 uv) {
	uv -= mid;
	if (kind == 0) {
		vec2 p = (fract(uv / cell + 0.5) - 0.5) * cell;
		float r = length(p);
		float d = abs(r - (cell * 0.5 - bar)) - bar;                        // the rim, touching its neighbours'
		d = min(d, abs(r - cell * 0.135) - bar * 0.8);                       // the hub
		d = min(d, max(spokes(p, 8.0) - bar * 0.75, max(r - cell * 0.5, cell * 0.135 - r)));
		vec2 q = (fract(uv / cell) - 0.5) * cell;                            // between four wheels: two triangles, point to point
		float g = max(abs(q.x) - abs(q.y) * 0.95 - bar * 0.9, abs(q.y) - cell * 0.13);
		d = min(d, max(g, cell * 0.5 - bar - length(abs(q) - cell * 0.5)));
		return d;
	}
	if (kind == 1) {
		vec2 c = vec2(cell, cell * 1.7);
		vec2 u = uv;
		u.y += mod(floor(u.x / c.x + 0.5), 2.0) * c.y * 0.5;
		vec2 p = (fract(u / c + 0.5) - 0.5) * c;
		float t = abs(p.y) / (c.y * 0.5);
		float w = c.x * 0.5 * (0.10 + 0.90 * t * t);                         // two parabolas, neck to neck
		float sl = c.x * 0.9 * t / (c.y * 0.5);
		float d = abs(abs(p.x) - w) / sqrt(1.0 + sl * sl) - bar;
		d = min(d, abs(abs(p.y) - c.y * 0.5) - bar);
		return d;
	}
	if (kind == 2) {
		vec2 p = vec2((fract(uv.x / cell + 0.5) - 0.5) * cell, (fract(uv.y / (cell * 4.0) + 0.5) - 0.5) * cell * 4.0);
		float d = abs(abs(p.x) - cell * 0.5) - bar;
		d = min(d, abs(length(p) - cell * 0.40) - bar * 0.8);
		d = min(d, abs(abs(p.y) - cell * 2.0) - bar * 1.6);
		return d;
	}
	if (kind == 3) {
		float r = length(uv);
		float d = abs(fract(r / cell + 0.5) - 0.5) * cell - bar;
		float turn = mod(floor(r / cell + 0.5), 2.0) * 0.0;
		float a = atan(uv.y, uv.x);
		float sec = 6.2831853 / rays;
		float aa = (fract(a / sec + turn + 0.5) - 0.5) * sec;
		d = min(d, max(abs(sin(aa)) * r - bar, cell * 0.9 - r));
		d = min(d, max(spokes(uv, 8.0) - bar * 1.6, r - 1e3));
		return d;
	}
	vec2 p = (fract(uv / cell + 0.5) - 0.5) * cell;
	return min(cell * 0.5 - abs(p.x), cell * 0.5 - abs(p.y)) - bar;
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
