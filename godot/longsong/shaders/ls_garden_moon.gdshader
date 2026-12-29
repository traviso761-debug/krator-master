shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ONE OF THE NINE (ls_z_garden.gd): cast glass as thick as a hand, in lead, eight bars and two rings of it (ls_z_readers.gd has the same from below). By day it is dark, with
// the sky in it; at night there is a room under it in which people are reading. Sand lies along the rim, more of it on one side.
// The room's probe has the sky's colours, but it is too coarse for the giant: whether that stands in the glass, from here, is worked out (atmos_sky.gdshaderinc draws it above:
// a ball fifteen degrees in radius, lit by the same sun; and before the sun, in the Dark, a ring of fire).
uniform vec3 org = vec3(0.0);
uniform float up = 0.0;                  // what comes up through it: 0 by day, 1 at night
uniform sampler2D sand : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_s = vec3(0.5);
uniform vec3 tint_s = vec3(0.560, 0.505, 0.420);
uniform vec3 glass_ = vec3(0.040, 0.056, 0.055);
uniform vec3 giant = vec3(0.351, 0.438, -0.828);
uniform vec3 sun = vec3(-0.2, 0.47, -0.86);
uniform float hid = 0.0;                 // how much of the sun is behind it
varying vec3 lp;
const vec2 GRID = vec2(10.0, 6.6);

void vertex() {
	lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
}

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float cast_(vec2 p) { return vn(p * 3.1) * 0.6 + vn(p * 7.7 + 5.0) * 0.28 + vn(p * 19.0) * 0.12; }

void fragment() {
	vec2 i = clamp(round(lp.xz / GRID), vec2(-1.0), vec2(1.0));
	vec2 q = lp.xz - i * GRID;
	float r = length(q);
	float th = atan(q.y, q.x);
	float w = max(length(dFdx(q)), length(dFdy(q))) + 1e-5;
	// the lead
	float a = (fract(th / 0.78539816 + 0.5) - 0.5) * 0.78539816 * r;
	float bar = r > 0.30 ? abs(a) - 0.0085 : 9.0;
	float ring = min(abs(r - 0.30), abs(r - 0.82)) - 0.0095;
	float e = min(min(bar, ring), 1.232 - r);
	float lead = 1.0 - smoothstep(-w * 0.6, w * 0.6, e);
	// which piece of it this is
	float seg = floor(th / 0.78539816 + (r > 0.30 ? 0.0 : 9.0));
	float band = r < 0.30 ? 0.0 : (r < 0.82 ? 1.0 : 2.0);
	vec2 id = vec2(seg + band * 17.0, i.x * 7.0 + i.y * 3.0);
	if (band < 0.5) { id.x = 71.0; }
	float h = h1(id);
	vec2 off = vec2(h, h1(id + 5.0)) * 40.0;
	const float D = 0.012;
	float c0 = cast_(q + off);
	vec2 sl = vec2(cast_(q + off + vec2(D, 0.0)) - c0, cast_(q + off + vec2(0.0, D)) - c0) / D * 0.0032;
	sl += (vec2(h1(id + 9.0), h1(id + 13.0)) - 0.5) * 0.016;
	vec3 c = glass_ * mix(0.80, 1.22, h) * mix(0.90, 1.12, c0);
	c = mix(c, c * vec3(1.05, 0.98, 0.84), h1(id + 21.0));
	// blisters, that the caster let stay
	vec2 bc = floor(q * 26.0 + off);
	vec2 bf = fract(q * 26.0 + off) - 0.5 - (vec2(h1(bc), h1(bc + 3.0)) - 0.5) * 0.6;
	float bl = step(0.90, h1(bc + 7.0)) * smoothstep(0.16, 0.05, length(bf)) * smoothstep(0.012, 0.004, w);
	c *= 1.0 + 0.35 * bl;
	float ro = 0.045 + 0.055 * vn(q * 5.0 + 3.0);
	// the sand that has come over the rim: thickest away from the wind, which is from the valley
	float lee = 0.5 + 0.5 * dot(q / max(r, 1e-3), normalize(vec2(0.35, 1.0)));
	float dr = smoothstep(1.24 - 0.10 - 0.30 * lee * lee, 1.25, r + (vn(q * 6.0 + i * 5.0) - 0.5) * 0.16 + (vn(q * 28.0) - 0.5) * 0.05);
	float gr = h1(floor(q * 520.0));
	float sa = smoothstep(0.35, 0.75, dr + (gr - 0.5) * 0.45 * smoothstep(0.004, 0.001, w));
	sa = max(sa, 0.85 * step(0.9925, gr) * smoothstep(0.003, 0.001, w));
	vec3 cs = mix(vec3(1.0), texture(sand, lp.xz / 1.35).rgb / mean_s, 0.42) * tint_s;
	c = mix(c, vec3(0.045, 0.046, 0.048), lead);
	ro = mix(ro, 0.55, lead);
	// they are stepped on by whoever rakes
	float dust = 0.07 * smoothstep(0.35, 0.85, vn(q * 2.1 + 17.0));
	c = mix(c, cs, max(sa, dust * (1.0 - lead)));
	ro = mix(ro, 0.95, sa);
	ro = mix(ro, ro + 0.22, dust);
	vec2 n2 = sl * (1.0 - sa) * (1.0 - lead);
	ALBEDO = c;
	ROUGHNESS = clamp(ro, 0.05, 1.0);
	SPECULAR = mix(0.5, 0.15, sa);
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-n2.x, 1.0, -n2.y)), 0.0)).xyz);
	// the lamps down there: thirty-six at night. Under one of the nine there is one that is never put out
	float one = (i.x > 0.5 && i.y < -0.5) ? 1.0 : 0.0;
	float lamp = max(up, one * 0.16);
	vec2 lc = (vec2(h1(i + 41.0), h1(i + 43.0)) - 0.5) * 0.9;
	float gl = 0.55 + 0.75 * exp(-dot(q - lc, q - lc) / 0.42);
	vec3 am = mix(vec3(1.0, 0.56, 0.22), vec3(1.0, 0.70, 0.38), c0) * mix(0.72, 1.2, h);
	EMISSION = am * gl * lamp * 0.62 * (1.0 - lead) * (1.0 - 0.92 * sa) * (1.0 - 0.5 * bl);
	// what hangs over the valley, in the glass
	vec3 wn = normalize(vec3(-n2.x * 0.55, 1.0, -n2.y * 0.55));
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 d = reflect(-v, wn);
	float b = dot(d, giant);
	float gh = b * b - 0.9330127;
	if (b > 0.9 && gh > 0.0) {
		vec3 gn = normalize((d * (b - sqrt(gh)) - giant) / 0.2588190);
		float ndv = clamp(-dot(gn, d), 0.0, 1.0);
		float day = smoothstep(-0.10, 0.14, dot(gn, sun));
		float belt = sin(gn.y * 10.0 + 0.8 * gn.x);
		vec3 gc = mix(vec3(0.10, 0.30, 0.52), vec3(0.58, 0.74, 0.86), 0.5 + 0.5 * belt) * pow(max(ndv, 0.0015), 0.35) * 1.15 * day;
		vec3 off_ = gn - giant * dot(gn, giant);
		vec3 so = sun - giant * dot(sun, giant);
		float sk = length(so) > 1e-4 ? 0.5 + 0.5 * dot(normalize(off_ + 1e-5), normalize(so)) : 1.0;
		gc += vec3(1.0, 0.70, 0.42) * pow(1.0 - ndv, 6.0) * hid * (0.6 + 1.6 * sk * sk);
		float fr = 0.08 + 0.92 * pow(1.0 - clamp(dot(v, wn), 0.0, 1.0), 5.0);
		EMISSION += gc * fr * smoothstep(0.0, 0.004, gh) * (1.0 - sa) * (1.0 - lead);
	}
}
