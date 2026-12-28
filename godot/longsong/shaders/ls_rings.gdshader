shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A FLOOR LAID IN RINGS round a middle (world x, z): courses of one stone, each as deep as a row of cushions; `spokes` ways of a second, paler stone that run through them
// from the hub to the wall, and an edge of the same. Every slab is its own piece of the stone. The hub is laid in wedges, the same on both sides (on the one side they are
// a stair: ls_z_assembly.gd). Where soles have gone for eight hundred years (up the ways, round the hub, along the wall) the stone is paler and smoother.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh2 : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 mid = vec2(0.0, 92.0);
uniform float tile = 2.2;
uniform float r0 = 4.42;                 // the hub's edge
uniform float course = 1.13;
uniform float slab = 1.35;
uniform float spokes = 8.0;
uniform float way = 0.75;                // half as wide as a way is
uniform float r1 = 15.29;                // the outermost course ends, and the edge begins
uniform vec2 wedge = vec2(29.5, 7.5625); // the hub's: from which azimuth, how wide (degrees)
uniform float joint = 0.010;
uniform vec3 joint_col = vec3(0.42, 0.28, 0.10);
uniform float brass = 1.0;
uniform vec3 tint = vec3(1.0);
uniform vec3 tint2 = vec3(1.0);
uniform vec2 rough = vec2(0.55, 0.05);    // times, and more: the rows' stone
uniform vec2 rough2 = vec2(0.6, 0.10);    // the ways'
uniform float vary = 0.16;
uniform float worn = 0.6;
uniform vec3 track = vec3(15.8, 0.36, 1.0);     // a way worn round the middle: how far out, how wide, how deep
uniform vec3 track2 = vec3(0.0, 0.3, 0.0);      // ... and another
varying vec3 wp;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 m = wp.xz - mid;
	vec2 dx = dFdx(m) / tile;
	vec2 dy = dFdy(m) / tile;
	float w = max(length(vec2(dFdx(m.x), dFdy(m.x))), length(vec2(dFdx(m.y), dFdy(m.y)))) + 1e-5;
	float r = length(m);
	float az = atan(m.x, -m.y);                       // from north, eastward
	float one = 6.2831853 / spokes;
	float nr = floor(az / one + 0.5);
	float d = az - nr * one;
	float s = r * sin(abs(d));                         // how far from the middle of the nearest way
	float sel;                                         // 1: the paler stone
	vec2 id;
	float edge;
	float metal = 0.0;                                 // is its joint of brass
	if (r < r0) {                                      // the hub
		sel = 1.0;
		float a = abs(degrees(az));
		float g;
		if (a > wedge.x && a < 180.0 - wedge.x) {
			g = (a - wedge.x) / wedge.y;
			metal = 1.0;
		} else {
			g = (a < 90.0 ? degrees(az) : degrees(az) - 180.0) / (wedge.x / 1.5) + 40.5;
		}
		float e = min(fract(g), 1.0 - fract(g)) * radians(metal > 0.5 ? wedge.y : wedge.x / 1.5) * r;
		id = vec2(floor(g) + 60.0 * sign(az) + 200.0 * step(90.0, a), 3.0);
		edge = min(e, r0 - r);
		metal = edge < r0 - r ? metal : 1.0;
		if (a > wedge.x - 0.4 && a < 180.0 - wedge.x + 0.4) { metal = 1.0; }
	} else if (r > r1) {                               // the edge, by the wall
		sel = 1.0;
		float n = 64.0;
		float g = az / 6.2831853 * n;
		id = vec2(floor(g), 91.0);
		edge = min(min(fract(g), 1.0 - fract(g)) * 6.2831853 / n * r, r - r1);
	} else if (s < way) {                              // a way
		sel = 1.0;
		float g = (r * cos(d) - r0) / course;
		id = vec2(floor(g), 40.0 + nr);
		edge = min(min(fract(g), 1.0 - fract(g)) * course, way - s);
		metal = way - s < min(fract(g), 1.0 - fract(g)) * course ? 1.0 : 0.0;
	} else {                                           // a row
		sel = 0.0;
		float g = (r - r0) / course;
		float c = floor(g);
		float rm = r0 + (c + 0.5) * course;
		float arc = one - 2.0 * asin(clamp(way / rm, 0.0, 1.0));
		float n = max(1.0, floor(arc * rm / slab + 0.5));
		float q = (d > 0.0 ? d : d + one) - asin(clamp(way / r, 0.0, 1.0));
		float t = q / max(one - 2.0 * asin(clamp(way / r, 0.0, 1.0)), 1e-4) * n;
		id = vec2(floor(t) + 31.0 * (nr + step(0.0, d)), c);
		edge = min(min(fract(g), 1.0 - fract(g)) * course, min(min(fract(t), 1.0 - fract(t)) * arc * r / n, s - way));
		metal = s - way < 0.02 ? 1.0 : 0.0;
	}
	float h = h1(id + 3.7);
	float a = floor(h * 4.0) * 1.5707963 + az * step(0.5, 1.0 - sel) * 0.0;
	mat2 R = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 off = vec2(h1(id + 11.0), h1(id + 23.0));
	vec2 uv = R * (m / tile) + off;
	vec2 gx = R * dx;
	vec2 gy = R * dy;
	vec3 c = sel > 0.5 ? textureGrad(alb2, uv, gx, gy).rgb * tint2 : textureGrad(alb, uv, gx, gy).rgb * tint;
	float ro = sel > 0.5 ? textureGrad(rgh2, uv, gx, gy).r * rough2.x + rough2.y : textureGrad(rgh, uv, gx, gy).r * rough.x + rough.y;
	c *= 1.0 + (h1(id + 41.0) - 0.5) * 2.0 * vary;
	// where one walks
	float rag = 0.7 + 0.6 * vn(m * 1.3) * vn(m * 0.4 + 7.0);
	float wk = max(exp(-pow((r - 2.95) / 1.05, 2.0)) * step(r, r0), max(exp(-pow(s / 0.42, 2.0)) * step(r0, r), max(exp(-pow((r - track.x) / track.y, 2.0)) * track.z, exp(-pow((r - track2.x) / track2.y, 2.0)) * track2.z))) * rag * worn;
	c = mix(c, mix(c, vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), 0.3) * 1.45 + 0.006, clamp(wk, 0.0, 1.0));
	ro *= 1.0 - 0.38 * clamp(wk, 0.0, 1.0);
	float jw = metal > 0.5 ? joint * 1.8 : joint;
	float ln = (1.0 - smoothstep(jw * 0.5, jw * 0.5 + w, edge)) * clamp(jw / w, 0.0, 1.0);
	ALBEDO = mix(c, metal > 0.5 ? joint_col : c * 0.25, ln);
	METALLIC = brass * metal * ln;
	ROUGHNESS = clamp(mix(ro, metal > 0.5 ? 0.28 : 0.8, ln), 0.05, 1.0);
	SPECULAR = 0.5;
}
