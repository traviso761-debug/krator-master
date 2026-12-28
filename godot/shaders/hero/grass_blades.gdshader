// The rim's grass. One instance is one cell of the land (ground_scatter): level 0 and up are the tussocks (gr_tuft), level -1
// and down the short growth between them (gr_sward). Where, how tall and of what kind comes from the baked maps in the
// vertex stage, so a handful of tiles moved round the camera covers the whole land. Every blade is then bent, turned, cut
// short, laid over or broken by its own number, so no two tussocks are alike though they share a mesh.
// VERTEX: the blade's midline from its foot, at height 1, the wind blowing along +x; NORMAL: the way across the blade; UV:
// half its width (signed, metres), the place up it; UV2: its foot; COLOR: its number, 1 on a seed head (0.5 its stalk), how
// limp it is, how far out in the tussock it grows.
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "ground_sward.gdshaderinc"
#include "ground_scatter.gdshaderinc"

uniform vec3 eye_pos;
uniform float px_angle = 0.0013;                 // radians a pixel covers at the middle of the frame
uniform vec2 wind = vec2(0.80, -0.35);           // the way it blows, metres a second in the noise
uniform float gust = 0.45;
uniform vec4 walker = vec4(0.0, -10000.0, 0.0, 0.42);    // feet, and how far from them the blades are pushed aside
instance uniform vec2 reach = vec2(-1.0, 9.0);   // metres from the eye this level is drawn over
instance uniform float level = 0.0;
instance uniform float last = 0.0;               // 1 on the level past which there are no more blades

varying vec3 v_w;
varying vec3 v_n;
varying vec3 v_c;
varying vec4 v_k;        // open to the sky, sun reaching it past the others, light it lets through, the gleam along it

void vertex() {
	vec2 cc = MODEL_MATRIX[3].xz;
	bool fill = level < -0.5;
	float cs = fill ? GR_FILL : GR_CELL, k = hg_core(cc), id = COLOR.r, at = UV.y;
	ivec2 c = ivec2(floor(cc / cs));
	vec2 toe; float H, num, tall, th, many;
	if (fill) {
		vec2 a = hl_hash2(c + 517), f = a.y > 0.5 ? UV2.yx : UV2;
		num = a.x;
		f *= vec2(fract(a.x * 5.3) > 0.5 ? 1.0 : -1.0, fract(a.y * 7.1) > 0.5 ? 1.0 : -1.0);
		toe = (vec2(c) + 0.5 + f) * GR_FILL;
		tall = hg_cover(toe, k, 2.0);
		th = gr_thick(toe);
		vec2 sw = gr_sward(tall, th, hg_cover(toe, k, 0.0), hg_cover(toe, k, 1.0), hg_cover(toe, k, 9.0), hg_cover(toe, k, 4.0), (hg_cover(toe, k, 7.0) - 0.5) * 16.0);
		H = sw.x; many = sw.y;
	} else {
		tall = hg_cover(cc, k, 2.0);
		th = gr_thick(cc);
		vec4 t = gr_tuft(c, tall, th);
		toe = t.xy; H = t.z; num = t.w;
		many = clamp(0.34 + 2.0 * H, 0.0, 1.0);             // a tussock keeps as many of its blades as its size asks
	}
	float head = step(0.75, COLOR.g), stalk = step(0.25, COLOR.g);
	float b1 = fract(id * 43.17 + num * 17.71), b2 = fract(b1 * 91.7 + id * 3.3);
	// the blades thin out toward the next level, which has two in five of them, and each grows broader for it
	float d = distance(toe, eye_pos.xz) * (0.94 + 0.12 * (fill ? id : num));
	float s = clamp((d - max(reach.x, 0.0)) / max(reach.y - max(reach.x, 0.0), 0.1), 0.0, 1.0);
	many *= last > 0.5 ? 1.0 - smoothstep(0.35, 1.0, s) : mix(1.0, 0.42, s);
	float own = 1.0 - smoothstep(many, many + 0.10, b2 * 1.08);
	if (stalk > 0.5) own = 1.0;
	H *= step(0.505, hg_cover(toe, k, 7.0)) * step(reach.x, d) * step(d, reach.y);
	if (last > 0.5) H *= 1.0 - smoothstep(0.62, 1.0, s);
	float dry = hg_cover(toe, k, 3.0);
	vec4 dr = gr_drift(toe, dry);
	// only tall, dry grass sets seed
	float seed = smoothstep(0.25, 0.60, dr.x + 0.5 * (fract(num * 3.3) - 0.5)) * smoothstep(0.15, 0.26, H);
	if (H * own < 0.010 || (stalk > 0.5 && seed < b1)) {
		VERTEX = vec3(0.0); NORMAL = vec3(0.0, 1.0, 0.0);
		v_w = vec3(0.0); v_n = vec3(0.0, 1.0, 0.0); v_c = vec3(0.0); v_k = vec4(0.0);
	} else {
		vec3 lie = gr_lie(toe, wind);
		// its frame: x downwind, more or less
		float t0 = (num - 0.5) * (fill ? 1.2 : 2.6), t1 = t0 + (b1 - 0.5) * 1.3, mir = fract(num * 3.9) > 0.5 ? 1.0 : -1.0;
		vec2 e0 = vec2(lie.x * cos(t0) - lie.y * sin(t0), lie.x * sin(t0) + lie.y * cos(t0));
		vec2 e1 = vec2(lie.x * cos(t1) - lie.y * sin(t1), lie.x * sin(t1) + lie.y * cos(t1));
		vec3 v = VERTEX * mix(0.60, 1.16, stalk > 0.5 ? 0.8 : fract(b2 * 13.7)) * own, a = NORMAL;
		v.z *= mir; a.z *= mir;
		vec3 r = vec3(e1.x * v.x - e1.y * v.z, v.y, e1.y * v.x + e1.x * v.z), sd = vec3(e1.x * a.x - e1.y * a.z, a.y, e1.y * a.x + e1.x * a.z);
		vec2 foot = fill ? vec2(0.0) : (e0 * UV2.x + vec2(-e0.y, e0.x) * UV2.y * mir) * H;
		// wind: what has bent it for good, a gust front walking over the field, and a shiver of its own; some have fallen
		vec2 wp = toe * 0.045 - wind * TIME * 0.115;
		float gu = hl_vnoise(wp) * 0.65 + hl_vnoise(wp * 2.9 + 4.0) * 0.35;
		float over = (0.10 + 0.42 * fract(num * 6.7) + 0.95 * lie.z + gust * gu * gu) * (0.55 + 0.90 * COLOR.b);
		if (stalk < 0.5 && b2 > 0.94) over += 0.9;
		float phi = over * (0.35 + 0.65 * at) + 0.045 * at * sin(TIME * (2.3 + 2.0 * id) + id * 40.0 + toe.x * 0.7);
		float al = dot(r.xz, lie.xy), R = length(vec2(al, r.y)), a0 = atan(al, r.y + 1e-5);
		float a1 = a0 + phi * clamp(1.0 - max(a0, 0.0) / 1.5, 0.0, 1.0);
		r.xz += lie.xy * (R * sin(a1) - al);
		r.y = R * cos(a1);
		// and some are broken: past the kink they hang to the ground
		if (stalk < 0.5 && b1 > 0.95) r.y *= 1.0 - smoothstep(0.45, 1.0, at);
		vec3 p = vec3(foot.x, 0.0, foot.y) + r * H;
		// it stands on the slope, not in it
		if (abs(level) < 2.5) {
			vec3 gn = hg_normal(toe, 0.3);
			p.y -= dot(gn.xz, p.xz) / max(gn.y, 0.3);
		}
		// whoever walks through it
		vec2 aside = toe + p.xz - walker.xz;
		float land = hg_height(toe), push = smoothstep(walker.w, walker.w * 0.25, length(aside)) * smoothstep(0.7, 0.2, abs(land - walker.y)) * at;
		p.xz += normalize(aside + 1e-4) * push * 0.18;
		p.y *= 1.0 - 0.65 * push;
		vec3 wpos = vec3(toe.x, land, toe.y) + p, eye = eye_pos - wpos;
		float dist = length(eye); eye /= dist;
		// a blade thinner than a pixel is drawn as a thread that faces the eye
		vec3 along = normalize(r + vec3(0.0, 0.04, 0.0));
		float hw = abs(UV.x) * mix(1.0, 1.5, s), px = dist * px_angle;
		vec3 across = normalize(cross(along, eye) + vec3(1e-5));
		across *= sign(dot(across, sd) + 1e-4);
		sd = normalize(mix(sd, across, smoothstep(1.4, 0.5, hw / px)));
		wpos += sd * sign(UV.x) * max(hw, px * (0.32 + 0.05 * abs(level)) * step(1e-5, hw));
		v_w = wpos;
		// the light on it: a blade turns its own way, but a tussock is round and is lit as one
		vec3 bn = normalize(cross(along, sd));
		bn *= sign(dot(bn, eye) + 1e-4);
		vec3 q = p / H;
		vec3 mid = vec3(lie.x, 0.0, lie.y) * 0.34 * min(over, 1.2), en = normalize(vec3(q.x - mid.x, (q.y - 0.22) * 0.9 + 0.18, q.z - mid.z));
		v_n = normalize(mix(bn, fill ? vec3(0.0, 1.0, 0.0) : en, fill ? 0.30 : clamp(0.42 + 0.012 * dist, 0.42, 0.80)) + vec3(0.0, 0.22, 0.0));
		float sun, open;
		if (fill) {
			// a low sun reaches only the tops: it has crossed the more blades the deeper it comes, and the tussocks before them
			sun = exp(-max(1.0 - q.y, 0.0) * H * 7.5) * mix(1.0, 0.55, smoothstep(0.15, 0.70, tall * mix(0.45, 1.5, th)));
			open = mix(0.42, 1.0, smoothstep(0.0, 0.75, q.y));
		} else {
			// the sun's way out through the tussock, a flattened ball of blades
			vec3 rad = vec3(0.62, 0.56, 0.62), e = (q - mid - vec3(0.0, 0.36 - 0.12 * min(over, 1.0), 0.0)) / rad, l = hl_sun / rad;
			float A = dot(l, l), B = dot(e, l), C = dot(e, e) - 1.0, D = B * B - A * C;
			sun = 1.0;
			if (D > 0.0) {
				float far_ = (-B + sqrt(D)) / A, near_ = max((-B - sqrt(D)) / A, 0.0);
				sun = exp(-max(far_ - near_, 0.0) * (level < 0.5 ? 1.0 : 1.5) * (0.5 + 0.5 * many));
			}
			// in a thick field only the upper half stands in a low sun
			sun *= mix(1.0, smoothstep(-0.20, 0.55, q.y), smoothstep(0.30, 0.75, tall) * (level < 0.5 ? 0.40 : 0.70));
			open = mix(0.26, 1.0, smoothstep(0.02, 0.80, q.y + 0.42 * length(q.xz)));
		}
		// straw and green in one tussock: the old blades hang outside, the new stand in the middle and dry from the tip
		float straw = clamp(0.12 + 0.86 * dr.x + 0.40 * (fract(num * 9.1) - 0.5) + 0.42 * (COLOR.a - 0.45), 0.04, 0.96);
		float old = smoothstep(straw + 0.10, straw - 0.10, fract(id * 3.7 + num));
		vec3 green = mix(gr_sage, gr_green, clamp(dr.y * 0.8 + 0.5 * fract(id * 5.3), 0.0, 1.0)) * (0.80 + 0.45 * fract(id * 11.9));
		vec3 pale = mix(gr_straw, gr_rust, clamp(dr.z * 0.5 + 0.35 * step(0.82, fract(id * 7.7)), 0.0, 0.8)) * (0.72 + 0.50 * fract(id * 13.3));
		green = mix(green, pale, smoothstep(0.55, 1.05, at + 0.25 * (fract(id * 17.0) - 0.5)) * 0.65);
		vec3 col = mix(green, pale, old);
		col = mix(col, gr_seed * (0.80 + 0.3 * id), head);
		col *= (0.84 + 0.32 * dr.w) * (0.88 + 0.24 * fract(num * 23.1));
		col = mix(col * vec3(0.72, 0.66, 0.56), col, smoothstep(0.0, 0.35, at));
		v_c = col * mix(0.62, 1.0, open);
		// a dry blade is glossy along its length
		vec3 hv = normalize(hl_sun + eye);
		float g = dot(along, hv);
		g = 1.0 - g * g; g *= g; g *= g; g *= g;
		v_k = vec4(open, sun, mix(0.55, 1.0, old) * (0.75 + 0.5 * at), g * g * smoothstep(0.1, 0.5, at) * mix(0.4, 1.0, old));
		VERTEX = (VIEW_MATRIX * vec4(wpos, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
	}
}

void fragment() {
	vec3 n = normalize(v_n);
	float open = clamp(v_k.x, 0.0, 1.0);           // read outside a blade thinner than a pixel, a varying runs away
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = clamp(v_c, vec3(0.0), vec3(1.0));
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	IRRADIANCE = vec4(hl_shade(n, open, 0.20 * (0.4 + 0.6 * open)), 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float d = clamp(nl * 0.80 + 0.20, 0.0, 1.0);
	// a dry blade is a thin window: it glows with the sun behind it
	float b = max(dot(-VIEW, LIGHT), 0.0);
	float thru = clamp(v_k.z, 0.0, 1.3) * (0.30 * clamp(-nl * 0.8 + 0.35, 0.0, 1.0) + 1.05 * b * b * b * b);
	DIFFUSE_LIGHT += (vec3(d) + vec3(1.0, 0.88, 0.60) * thru + 0.55 * clamp(v_k.w, 0.0, 1.0)) * clamp(v_k.y, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
}
