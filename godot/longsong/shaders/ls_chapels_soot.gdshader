shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT A THOUSAND LAMPS HAVE DONE (ls_z_chapels.gd): a stone, and the soot on it: brown where it is thin, then black, then so thick that it has a nap like velvet and light goes along
// it and not into it. `at`, `way`: where it begins, and which way it thickens (the world's). Drops of butter have run down it and shine.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.4;
uniform vec3 tint = vec3(1.0);
uniform float sat = 0.7;
uniform float nscale = 0.7;
uniform vec3 at = vec3(0.0, 31.0, 59.0);
uniform vec3 way = vec3(0.0, 0.25, 0.0);
uniform float least = 0.0;
uniform float most = 1.0;
uniform vec3 brown = vec3(0.085, 0.045, 0.022);
uniform vec3 black = vec3(0.0085, 0.0072, 0.0066);
uniform float drips = 0.0;
uniform float greasy = 0.0;               // rubbed and buttered by hands, as high as hands go over `floor_y`
uniform float floor_y = 31.0;
uniform vec4 swept = vec4(0.0);           // (x, z, how far out, how much): round here somebody has wiped it, once
uniform vec4 row = vec4(0.0);             // a row of flames that stand before it: about (x, z), the first one's azimuth, and from one to the next (degrees; 0: none)
uniform int row_n = 0;
uniform float row_y = 32.0;               // how high they burn
uniform int row_out = 0;                  // which of them have gone out (bits): theirs is older, and has been dusted
varying vec3 wp;
varying vec3 wn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(wn);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 q = wp / tile;
	vec3 a = texture(alb, q.zy).rgb * w.x + texture(alb, q.xz).rgb * w.y + texture(alb, q.xy).rgb * w.z;
	float r0 = texture(rgh, q.zy).r * w.x + texture(rgh, q.xz).r * w.y + texture(rgh, q.xy).r * w.z;
	vec2 bx = texture(nrm, q.zy).xy * 2.0 - 1.0;
	vec2 by = texture(nrm, q.xz).xy * 2.0 - 1.0;
	vec2 bz = texture(nrm, q.xy).xy * 2.0 - 1.0;
	vec3 bend = vec3(0.0, bx.y, bx.x) * w.x + vec3(by.x, 0.0, by.y) * w.y + vec3(bz.x, bz.y, 0.0) * w.z;
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	a = mix(vec3(l), a, sat) * tint;
	float cl = vn(wp.xz * 0.8 + wp.y * 0.6) * 0.6 + vn(wp.zy * 2.3 + wp.x) * 0.3 + vn(wp.xy * 7.0 + wp.z * 5.0) * 0.1;
	float s = clamp(dot(wp - at, way) + (cl - 0.5) * 0.55, 0.0, 1.0);
	s = mix(least, most, smoothstep(0.0, 1.0, s));
	if (swept.w > 0.0) {
		float d = length(wp.xz - swept.xy);
		s *= 1.0 - swept.w * smoothstep(swept.z, swept.z * 0.86, d) * (0.75 + 0.25 * vn(wp.xz * 9.0));
	}
	if (row.w != 0.0) {
		float x = (mod(degrees(atan(wp.x - row.x, -(wp.z - row.y))) + 360.0, 360.0) - row.z) / row.w;
		float id = clamp(floor(x + 0.5), 0.0, float(row_n - 1));
		float h = wp.y - row_y;
		float old = float((row_out >> int(id)) & 1);
		float d = abs(x - id + 0.10 * sin(h * 11.0 + id * 2.7) * h * 2.0);
		float tongue = smoothstep(0.17 + 0.30 * h, 0.02, d) * smoothstep(-0.02, 0.10, h) * (1.0 - 0.45 * h);
		s = max(s, tongue * mix(0.86, 0.34, old) * (0.75 + 0.5 * vn(vec2(x * 9.0, wp.y * 7.0))));
	}
	vec3 c = mix(a, a * brown * 5.0 + brown * 0.35, smoothstep(0.0, 0.42, s));
	c = mix(c, black, smoothstep(0.30, 0.92, s));
	float ro = mix(clamp(r0 * 0.8 + 0.15, 0.2, 1.0), 1.0, smoothstep(0.1, 0.7, s));
	vec3 N = normalize(n + bend * nscale * mix(1.0, 0.25, s) * vec3(1.0, -1.0, 1.0));
	// drops that ran, and set
	if (drips > 0.0 && abs(n.y) < 0.6) {
		float u = (abs(n.x) > abs(n.z) ? wp.z : wp.x) * 5.5;
		float id = floor(u);
		float len = 0.25 + 1.3 * h1(vec2(id, 3.0));
		float up = fract(wp.y * 0.41 + h1(vec2(id, 9.0)));
		float x = abs(fract(u) - 0.5 + 0.12 * sin(wp.y * 9.0 + id));
		float d = (1.0 - smoothstep(0.05, 0.16, x)) * smoothstep(1.0 - len * 0.5, 1.0 - len * 0.42, up) * step(h1(vec2(id, 21.0)), 0.55) * drips;
		c = mix(c, vec3(0.42, 0.27, 0.10) * 0.55, d * 0.7);
		ro = mix(ro, 0.22, d);
	}
	float hd = greasy * smoothstep(1.75, 1.3, wp.y - floor_y) * smoothstep(0.6, 0.95, wp.y - floor_y) * (0.4 + 0.6 * vn(vec2(wp.x + wp.z, wp.y) * 2.7));
	c = mix(c, c * 0.72 + vec3(0.012, 0.008, 0.004), hd);
	ro = mix(ro, 0.26, hd * 0.85);
	ALBEDO = c;
	ROUGHNESS = ro;
	SPECULAR = mix(0.4, 0.15, s);
	RIM = 0.55 * smoothstep(0.55, 1.0, s);          // (the nap)
	RIM_TINT = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
