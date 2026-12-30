shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WOOL, KNOT BY KNOT (tools/make_garden_carpet.py draws the picture: a point of it is a knot; cd_tile_hall.gd). Near by every knot is seen, a little lighter or darker than the one beside it;
// from further off they run together. The pile lies one way: looked at against it the carpet is darker than with it. Where people go it is trodden thin, and the cotton shows.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec4 lies = vec4(-16.8, -8.8, 15.0, 13.8);      // where the picture lies (the zone's metres): its corner, and its breadth and depth
uniform vec2 knots = vec2(3000.0, 2760.0);
uniform float strong = 1.0;
uniform vec2 nap = vec2(-1.0, 0.0);                     // which way the pile lies
uniform vec4 way[12];
uniform int ways = 0;
uniform float worn = 1.0;
varying vec3 at;
varying vec3 wp;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	at = VERTEX;
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

vec3 h3(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yxz + 33.33); return fract((a.xxy + a.yzz) * a.zyx); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h3(i).x, h3(i + vec2(1, 0)).x, u.x), mix(h3(i + vec2(0, 1)).x, h3(i + vec2(1, 1)).x, u.x), u.y);
}

void fragment() {
	vec2 uv = (at.xz - lies.xy) / lies.zw;
	vec2 p = uv * knots;
	vec2 w = max(fwidth(p), vec2(1e-4));
	float px = max(w.x, w.y);
	vec2 seam = floor(p + 0.5);
	vec2 q = seam + clamp((p - seam) / min(w, vec2(1.0)), -0.5, 0.5);
	// a dot of the picture lies long and narrow on a floor: it is filled in steps along its length, or it would be read as wide as it is long
	vec2 ex = dFdx(uv), ey = dFdy(uv);
	float lx = length(ex * knots), ly = length(ey * knots);
	vec2 far = lx > ly ? ex : ey;
	vec2 wide = lx > ly ? ey : ex;
	int steps = int(clamp(ceil(max(lx, ly) / max(1e-4, min(lx, ly))), 1.0, 10.0));
	vec3 c = vec3(0.0);
	for (int n = 0; n < steps; n++)
		c += textureGrad(alb, q / knots + far * ((float(n) + 0.5) / float(steps) - 0.5), far / float(steps), wide).rgb;
	c *= strong / float(steps);
	vec2 i = floor(p);
	vec2 f = p - i - 0.5;
	float near = 1.0 - smoothstep(0.30, 1.10, px);
	vec3 r = h3(i);
	c *= 1.0 + near * (0.20 * (r.x - 0.5) + 0.16 * (0.18 - dot(f, f) * 1.4));
	c *= 0.93 + 0.14 * vn(at.xz * 1.7) + 0.05 * (vn(at.xz * 9.0) - 0.5);
	// trodden
	float d = 1e3;
	for (int n = 0; n < ways; n++) {
		vec2 a = way[n].xy, b = way[n].zw - way[n].xy;
		vec2 e = at.xz - a;
		d = min(d, length(e - b * clamp(dot(e, b) / max(1e-4, dot(b, b)), 0.0, 1.0)));
	}
	float trod = worn * exp(-pow((d + 0.30 * (vn(at.xz * 2.1 + 7.0) - 0.5)) / 0.36, 2.0));
	float thin = trod * smoothstep(0.62, 0.95, vn(at.xz * 3.3 + 3.0) * 0.72 + vn(at.xz * 17.0) * 0.28 + 0.10 * trod);
	c = mix(c, mix(c, vec3(dot(c, L)), 0.25) * 1.12 + 0.012, trod * 0.55);
	c = mix(c, vec3(0.20, 0.155, 0.105), thin * 0.34 * (0.7 + 0.6 * fract(i.y * 0.5) * near));      // (one row of knots goes before the next)
	// the lie of the pile
	vec3 v = CAMERA_POSITION_WORLD - wp;
	float flatly = length(v.xz) / max(1e-3, length(v));
	float against = dot(v.xz / max(1e-3, length(v.xz)), nap) * flatly;
	c *= 1.0 + 0.20 * against * (1.0 - 0.6 * trod);
	ALBEDO = c;
	vec3 N = normalize(vec3(f.x * 0.55 * near + (r.y - 0.5) * 0.16 * near, 1.0, f.y * 0.55 * near + (r.z - 0.5) * 0.16 * near));
	NORMAL = normalize((VIEW_MATRIX * vec4(MODEL_NORMAL_MATRIX * N, 0.0)).xyz);
	ROUGHNESS = 0.96;
	SPECULAR = 0.10;
}
