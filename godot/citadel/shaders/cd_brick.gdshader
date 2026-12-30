shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BRICK, AND GLAZED HEADERS LAID INTO IT, which is how Samarkand writes on a wall: nothing is painted on, the pattern is the masonry. `pat` has one texel to a header
// (tools/make_bricks.py): its colour is the glaze, a = 1 glazed, a = 0.25 a plain brick set proud of the rest, 0 plain. Near by one sees each brick, its firing, its joint
// and which glazes the frost has had; far off the wall is one colour with a figure in it.
// UV in metres (sn_kit.gd).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // burnt clay: only its grain is used
uniform sampler2D pat : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float cell = 0.0667;                    // a header with its joint
uniform float tile = 1.7;
uniform float mean_l = 0.5;
uniform vec3 clay = vec3(0.42, 0.27, 0.165);    // linear: as most came out of the kiln
uniform vec3 clay2 = vec3(0.33, 0.165, 0.10);   // ... and those that lay nearer the fire
uniform vec3 lime = vec3(0.36, 0.30, 0.23);     // the joint
uniform float gone = 0.045;                     // how many glazes have fallen
uniform float pour = 0.7;                       // rain and dust
uniform vec3 silt = vec3(0.30, 0.20, 0.13);
uniform float bevel = 0.8;
uniform float sunk = 0.0;                       // 1: a figure without glaze; its red says which bricks are laid back into the wall
varying float side;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	side = 1.0 - smoothstep(0.35, 0.8, abs(NORMAL.y));
}

void fragment() {
	vec2 cells = vec2(textureSize(pat, 0));
	vec2 p = UV / cell;
	vec2 gx = dFdx(p);
	vec2 gy = dFdy(p);
	float px = max(length(gx), length(gy));
	float near = 1.0 - smoothstep(0.40, 1.25, px);
	float l = dot(texture(alb, UV / tile).rgb, L) / mean_l;
	float slow = clamp((dot(textureLod(alb, UV / tile * 0.093 + 0.31, 3.2).rgb, L) / mean_l - 1.0) * 2.6 + (dot(textureLod(alb, UV.yx / tile * 0.031 + 0.67, 3.6).rgb, L) / mean_l - 1.0) * 2.4, -0.8, 0.8);

	vec4 far = textureGrad(pat, p / cells, gx / cells, gy / cells);
	float fa = smoothstep(0.25, 1.0, far.a);
	vec3 c = mix(mix(clay, clay2, 0.36) * 0.93, far.rgb / max(far.a, 0.05), fa);
	c *= 1.0 - 0.52 * sunk * far.r;
	float r = mix(0.82, 0.34, fa);
	vec3 n = vec3(0.5, 0.5, 1.0);
	float joint = 0.0;
	if (near > 0.0) {
		vec2 id = floor(p);
		vec2 f = p - id;
		vec4 g = textureLod(pat, (id + 0.5) / cells, 0.0);
		bool gl = g.a > 0.6;
		bool in_ = sunk > 0.5 && g.r > 0.5 && !gl;
		bool up = g.a > 0.12 && !gl;
		float off = 2.0 * mod(id.y, 2.0);
		vec2 who = gl || up ? id : vec2(floor((id.x + off) * 0.25) + 0.5, id.y);
		float lx = gl || up ? f.x : p.x + off - 4.0 * floor((p.x + off) * 0.25);
		float wide = gl || up ? 1.0 : 4.0;
		vec2 e = vec2(min(lx, wide - lx), min(f.y, 1.0 - f.y));
		float jw = gl ? 0.065 : 0.10;
		joint = 1.0 - min(smoothstep(jw - px * 0.7, jw + px * 0.7 + 0.03, e.x), smoothstep(jw - px * 0.7, jw + px * 0.7 + 0.03, e.y));
		who = mod(who, 1024.0);
		float a = h1(who + 3.7);
		float b = h1(who.yx + 17.3);
		vec3 k = mix(clay, clay2, clamp(a * 1.25 - 0.12 + slow * 0.4, 0.0, 1.0)) * (0.78 + 0.44 * b) * mix(1.0, clamp(l, 0.4, 1.6), 0.8);
		k *= b > 0.965 ? 0.52 : 1.0;      // (one that lay in the fire itself)
		float rr = 0.86;
		if (gl) {
			float lost = step(1.0 - gone * (1.0 + slow), a) + (1.0 - step(0.30, l * (0.75 + min(e.x, e.y))));
			k = mix(g.rgb * (0.74 + 0.52 * b) * mix(1.0, clamp(l, 0.6, 1.4), 0.35), k * 1.08, clamp(lost, 0.0, 1.0));
			rr = mix(0.16 + 0.20 * a, 0.9, clamp(lost, 0.0, 1.0));
		}
		vec2 lean = vec2(h1(who + 41.0), h1(who + 77.0)) - 0.5;
		vec2 edge = vec2(smoothstep(jw + 0.17, jw - 0.02, wide - lx) - smoothstep(jw + 0.17, jw - 0.02, lx), smoothstep(jw + 0.17, jw - 0.02, 1.0 - f.y) - smoothstep(jw + 0.17, jw - 0.02, f.y));
		vec2 m = edge * (up ? 0.42 : 0.24) * bevel + lean * (gl ? 0.13 : 0.06);
		n.xy += vec2(m.x, -m.y) * near;
		k = mix(k, lime * (0.8 + 0.3 * l), joint);
		if (up) { k *= 1.07; }
		if (in_) {      // (what stands before it shades it from above)
			float under = textureLod(pat, (id + vec2(0.5, -0.5)) / cells, 0.0).a;
			k *= 0.46 - (under > 0.12 ? 0.20 * (1.0 - f.y) : 0.0);
		}
		c = mix(c, k, near);
		r = mix(r, mix(rr, 0.95, joint), near);
	}
	c *= 1.0 + slow * 0.30;
	if (pour > 0.0) {
		float run = dot(textureLod(alb, vec2(UV.x * 0.31 + 0.13, UV.y * 0.021), 1.6).rgb, L) / mean_l;
		float fine = dot(textureLod(alb, vec2(UV.x * 1.3, UV.y * 0.05 + 0.4), 1.0).rgb, L) / mean_l;
		float wet = smoothstep(0.98, 0.70, run * 0.6 + fine * 0.4 + slow * 0.25) * side * pour;
		c = mix(c, c * silt * 2.2 + silt * 0.05, wet * 0.62);
		c = mix(c, vec3(dot(c, L)) * 1.10 + 0.012, 0.16 * pour * clamp(0.5 - slow, 0.0, 1.0));
		r = mix(r, 0.95, wet * 0.5);
	}
	ALBEDO = c;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = r;
	SPECULAR = mix(0.30, 0.55, fa);
}
