shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BOARDS THAT HAVE BEEN PAINTED, a span broad and as long as a tree gave, and where people go the paint has gone: down to the wood, first along the edges of the boards, last beside the walls.
// UV in metres; the boards run along v (`along`) or along u. `way`: the stretches that are walked, (x, z) to (x, z) in the zone's own metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform float tile = 1.5;                   // (the picture's grain runs along its v)
uniform float broad = 0.27;
uniform float longest = 3.9;
uniform vec3 coat : source_color = vec3(0.2, 0.32, 0.54);
uniform vec3 wood : source_color = vec3(0.56, 0.49, 0.40);
uniform float sat = 0.45;
uniform float nscale = 0.35;
uniform float worn = 0.24;                  // how much of it has gone where nobody goes
uniform float wide = 0.46;                  // half as broad as a way
uniform bool along = true;
uniform vec4 way[14];
uniform int ways = 0;
varying vec3 p0;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);
void vertex() { p0 = VERTEX; }
float h1(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
void fragment() {
	vec2 q = along ? UV : UV.yx;            // (y along the boards)
	vec2 gx = dFdx(q), gy = dFdy(q);
	float px = max(length(gx), length(gy));
	float i = floor(q.x / broad);
	float fx = q.x - i * broad;
	float s = q.y / longest + h1(vec2(i, 7.0)) * 5.0;
	float j = floor(s);
	float fy = (s - j) * longest;
	vec2 id = vec2(i, j);
	float ex = min(fx, broad - fx);
	float ey = min(fy, longest - fy);
	float e = min(ex, ey);
	vec2 uv = q / tile + vec2(h1(id + 3.0), h1(id + 19.0)) * 7.0;
	vec3 c = textureGrad(alb, uv, gx / tile, gy / tile).rgb;
	float l = dot(c, L) / mean_l;
	float one = 0.80 + 0.40 * h1(id + 41.0);            // (no two of them from one tree)
	vec3 bare = mix(vec3(l), c / mean_l, sat) * wood * one * mix(vec3(1.0), vec3(1.05, 0.98, 0.90), h1(id + 57.0));
	float d = 1e3;
	for (int n = 0; n < ways; n++) {
		vec2 a = way[n].xy, b = way[n].zw - way[n].xy;
		vec2 r = p0.xz - a;
		d = min(d, length(r - b * clamp(dot(r, b) / max(1e-4, dot(b, b)), 0.0, 1.0)));
	}
	float foot = exp(-pow(d / wide, 2.0));
	float n = 0.46 * vn(q * vec2(2.3, 0.8) + id * 3.7) + 0.32 * mix(vn(q * vec2(11.0, 2.7) + 9.0), 0.5, smoothstep(0.25, 0.9, px * 11.0)) + 0.22 * mix(vn(q * vec2(74.0, 7.0) + 21.0), 0.5, smoothstep(0.20, 0.8, px * 74.0));      // (longer along the grain than across; what is finer than a point of the picture is left out)
	float edge = exp(-e / 0.014);
	float gone = foot * 0.80 + (n - 0.5) * 1.05 + (l - 1.0) * 0.22 + edge * 0.17 + worn - 0.30 + (one - 1.0) * 0.35;
	float soft = 0.06 + clamp(px * 1.6, 0.0, 0.12);
	float bared = smoothstep(0.38 - soft, 0.38 + soft, gone);
	float thin = smoothstep(-0.05, 0.38, gone);
	vec3 paint = coat * (0.74 + 0.28 * clamp(l, 0.0, 1.6)) * (0.90 + 0.20 * vn(q * vec2(31.0, 1.1) + id)) * mix(1.0, one, 0.35);
	vec3 col = mix(mix(paint, paint * 0.62 + bare * 0.34, thin * 0.5), bare, bared) * mix(1.0, 0.92, foot * bared);
	float joint = (1.0 - smoothstep(0.0012, 0.0036 + px, e)) * min(1.0, 0.0085 / (px + 0.0085) * 1.4);
	float nail = 0.0;
	{
		vec2 at = vec2(abs(fx - broad * 0.5) - broad * 0.30, ey - 0.045);
		nail = (1.0 - smoothstep(0.0035, 0.0055 + px * 0.5, length(at))) * min(1.0, 0.006 / (px + 0.004));
	}
	col *= mix(1.0, 0.16, joint);
	col = mix(col, vec3(0.05, 0.045, 0.04), nail * 0.8);
	ALBEDO = col;
	ROUGHNESS = mix(mix(0.46, 0.60, bared), 0.9, joint);
	SPECULAR = 0.36;
	vec3 nm = textureGrad(nrm, uv, gx / tile, gy / tile).rgb * 2.0 - 1.0;
	nm.xy *= nscale * mix(0.55, 1.0, bared);
	float round_ = exp(-ex / 0.007) * 0.30 * min(1.0, 0.010 / (px + 0.002));
	nm.x += (fx < broad * 0.5 ? -1.0 : 1.0) * round_;
	if (!along) { nm.xy = nm.yx; }
	NORMAL_MAP = vec3(clamp(nm.xy * 0.5 + 0.5, 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	AO = 1.0 - 0.5 * joint;
}
