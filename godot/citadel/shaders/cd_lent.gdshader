shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE ROBES THAT ARE LENT (cd_ushers.gd): silk damask on a rod, high up under a roof of glass. The day comes down through it: most where it is thin (the ground of the
// pattern), less where it is thick (the figure), and less the further down the robe one looks. Each swings on its rod by itself, a finger's breadth at the hem.
// VERTEX: the rod at y 0, the robe under it. UV in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform vec3 tint = vec3(0.5);
uniform float keep = 0.0;           // how much of the picture's own colours (a warp that was tied and dyed)
uniform float tile = 0.86;
uniform float thru = 0.55;          // how much of a lamp behind it comes through
uniform float glow = 0.075;         // ... and of the day over it
uniform vec3 day = vec3(1.0);
uniform float swing = 0.012;
uniform float rough = 0.52;
varying flat float own;
varying float down;
varying vec3 pos;
varying float front;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	own = h1(floor(MODEL_MATRIX[3].xz * 7.0 + 0.5));
	down = max(-VERTEX.y, 0.0);
	pos = VERTEX;
	front = NORMAL.z;
	float d = down * down * swing;
	VERTEX.z += d * sin(TIME * (0.46 + 0.22 * own) + own * 41.0);
	VERTEX.x += d * 0.45 * sin(TIME * (0.33 + 0.19 * own) + own * 17.0);
}

void fragment() {
	vec2 uv = UV / tile + own * vec2(0.37, 0.61);
	vec3 a = texture(alb, uv).rgb;
	float l = dot(a, vec3(0.3333)) / max(mean_l, 0.02);
	float fig = smoothstep(0.80, 1.22, l);
	vec3 c = mix(tint * mix(0.80, 1.20, fig), a * 0.92, keep) * (0.88 + 0.24 * own);
	vec3 dye = mix(tint, a, keep);
	// under a light that comes straight down a fold shows only by what stands in it: how far this point lies behind or before the cloth's middle (cd_ushers.gd robe())
	float t = clamp(down / 1.70, 0.0, 1.0);
	float cc = pow(clamp(abs(pos.x) / mix(0.205, 0.400, pow(t, 0.80)), 0.0, 1.0), 1.3889);
	float mid = mix(0.020, 0.105, pow(t, 0.9)) * pow(max(1.0 - cc * cc, 0.0001), 0.40);
	float out_ = front > 0.0 ? pos.z - mid : -(pos.z + mid);
	float shade = mix(1.0, mix(0.34, 1.10, smoothstep(-0.060, 0.040, out_)), smoothstep(0.16, 0.60, t) * step(abs(pos.x), 0.44));
	// (and the fine ones, that run from the shoulder and the armpit and lose themselves)
	float fine = sin(pos.x * 53.0 + own * 23.0 + 1.7 * sin(pos.y * 3.1 + own * 9.0)) * 0.6 + sin(pos.x * 91.0 - own * 31.0 + 1.1 * sin(pos.y * 4.7)) * 0.4;
	shade *= 1.0 - 0.17 * smoothstep(0.0, -0.9, fine) * smoothstep(0.02, 0.35, down) * (1.0 - smoothstep(4.0, 11.0, -VERTEX.z));
	c *= shade;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.45;
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.5);
	vec3 th = dye * dye * 0.35 + dye * 0.75;
	float thin = mix(mix(1.0, 0.52, fig), 0.75, keep);
	float fall = exp(-down * 0.85);
	ALBEDO = c * (1.0 + 0.6 * rim);
	ROUGHNESS = mix(rough + 0.12, rough - 0.10, fig);
	SPECULAR = 0.34;
	BACKLIGHT = th * thru * thin * shade;
	EMISSION = th * day * glow * thin * fall * shade;
	AO = shade;
	AO_LIGHT_AFFECT = 0.35;
}
