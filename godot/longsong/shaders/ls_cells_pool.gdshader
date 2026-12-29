shader_type spatial;
render_mode cull_back, depth_draw_never, diffuse_burley, specular_schlick_ggx;
// CLEAR WATER OVER TILES (ls_z_cells.gd: the hot pool, the runnel, the ditch). What lies under it is seen through it, bent by the ripples and bluer the deeper it lies;
// what stands over it is seen in it. It gives no light of its own.
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform sampler2D dep : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 soak = vec3(1.55, 0.34, 0.26);      // what a metre of it takes away
uniform vec3 milk = vec3(0.030, 0.060, 0.062);   // what hangs in it
uniform float thick = 0.30;                      // ... how much of that a metre has
uniform float ripple = 0.020;
uniform float scale = 1.5;
uniform vec2 run_ = vec2(0.0);                   // where it is going, m/s
uniform float rough = 0.05;
varying vec3 wp;

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float field(vec2 p) {
	p -= run_ * TIME;
	float t = TIME * 0.10;
	return gn(p * scale + vec2(t * 3.0, t * 1.7)) + 0.5 * gn(p.yx * scale * 2.3 - vec2(t * 2.0, -t * 4.0)) + 0.22 * gn(p * scale * 5.1 + vec2(-t * 6.0, t * 5.0));
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float behind(vec2 uv, mat4 inv) {      // how far away (metres, along the view) what stands there is
	vec4 q = inv * vec4(uv * 2.0 - 1.0, texture(dep, uv).r, 1.0);
	return -q.z / q.w;
}

void fragment() {
	vec2 p = wp.xz;
	float e = 0.04;
	float h = field(p);
	vec2 g = vec2(field(p + vec2(e, 0.0)) - h, field(p + vec2(0.0, e)) - h) / e * ripple;
	float far = clamp(length(CAMERA_POSITION_WORLD - wp) / 40.0, 0.0, 1.0);
	g *= 1.0 - 0.6 * far;
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float here = -VERTEX.z;
	vec2 uv = SCREEN_UV + (VIEW_MATRIX * vec4(-g.x, 0.0, -g.y, 0.0)).xy * 0.55 / max(here, 0.6);
	float d = behind(uv, INV_PROJECTION_MATRIX);
	if (d < here) {      // (something that stands in front of it is not in it)
		uv = SCREEN_UV;
		d = behind(uv, INV_PROJECTION_MATRIX);
	}
	float way = max(0.0, d - here) * length(VERTEX) / max(here, 1e-3);
	vec3 thru = exp(-soak * way);
	float fr = 0.02 + 0.98 * pow(1.0 - clamp(dot(normalize(VIEW), NORMAL), 0.0, 1.0), 5.0);
	EMISSION = texture(scr, uv).rgb * thru * (1.0 - fr) * mix(1.0, 0.94, clamp(way * 20.0, 0.0, 1.0));
	ALBEDO = milk * (1.0 - exp(-thick * 6.0 * way));
	ROUGHNESS = rough;
	SPECULAR = 0.5;
	METALLIC = 0.0;
}
