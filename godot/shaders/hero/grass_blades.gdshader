// The rim's grass, in tussocks. One instance is one cell of the land (ground_scatter gr_tuft): whether a tussock stands
// there, how tall and of what kind comes from the baked maps in the vertex stage, so a handful of tiles moved round the
// camera covers the whole land. level -1 is the short growth and fallen straw between them.
// VERTEX: the blade's midline in the tussock's own measure (its height 1); NORMAL: the way across the blade; UV: half width
// (signed, metres), place up the blade; UV2: the blade's foot; COLOR: the blade's own number, 1 on a seed head (0.5 its
// stalk), how far it may lean, how far out in the tussock it grows.
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "ground_sward.gdshaderinc"
#include "ground_scatter.gdshaderinc"

uniform vec3 eye_pos;
uniform float px_angle = 0.0013;                 // radians a pixel covers at the middle of the frame
uniform vec2 wind = vec2(0.80, -0.35);           // the way it blows, metres a second in the noise
uniform float gust = 0.55;
uniform vec4 walker = vec4(0.0, -10000.0, 0.0, 0.42);    // feet, and how far from them the blades are pushed aside
instance uniform vec2 reach = vec2(-1.0, 9.0);   // metres from the eye this level is drawn over
instance uniform float level = 0.0;

varying vec3 v_w;
varying vec3 v_n;
varying vec3 v_c;
varying vec3 v_k;        // place up the blade, sun reaching it past the rest of its tussock, light it lets through

void vertex() {
	vec2 r = MODEL_MATRIX[3].xz;
	bool fill = level < -0.5;
	float cs = fill ? GR_FILL : GR_CELL;
	ivec2 c = ivec2(floor(r / cs));
	float k = hg_core(r);
	float g = hg_cover(r, k, 2.0), lip = hg_cover(r, k, 7.0);
	vec4 t;
	if (fill) {
		vec2 a = hl_hash2(c + 517), b = hl_hash2(c + ivec2(77, 1999));
		float path = hg_cover(r, k, 0.0);
		t = vec4((vec2(c) + 0.5 + (a - 0.5) * 0.95) * cs, (0.030 + 0.052 * b.x + 0.09 * g * b.x) * step(b.y, 0.30 + 2.2 * g - 1.3 * path), fract(a.x * 31.7 + b.x));
	} else {
		t = gr_tuft(c, g);
	}
	vec3 toe = vec3(t.x, 0.0, t.y);
	float d = distance(t.xy, eye_pos.xz) * (0.94 + 0.12 * t.w);
	float H = t.z * step(0.505, lip) * step(reach.x, d) * step(d, reach.y);
	if (level > 3.5) H *= 1.0 - smoothstep(reach.y * 0.62, reach.y, d);
	if (level < -1.5) H *= 1.0 - smoothstep(reach.y * 0.55, reach.y, d);
	// a tussock keeps as many of its blades as its size asks
	float full = fill ? 1.0 : clamp(0.42 + 1.9 * H, 0.0, 1.0);
	if (H < 0.012 || (level < 0.5 && fract(COLOR.r * 7.31 + t.w) > full && COLOR.g < 0.25)) {
		VERTEX = vec3(0.0); NORMAL = vec3(0.0, 1.0, 0.0);
		v_w = vec3(0.0); v_n = vec3(0.0, 1.0, 0.0); v_c = vec3(0.0); v_k = vec3(0.0);
	} else {
		float dry = hg_cover(r, k, 3.0);
		vec4 dr = gr_drift(t.xy, dry);
		toe.y = hg_height(t.xy);
		float turn = t.w * 6.2832, cw = cos(turn), sw = sin(turn), wide = 0.86 + 0.42 * fract(t.w * 5.7);
		mat3 m = mat3(vec3(cw, 0.0, -sw), vec3(0.0, 1.0, 0.0), vec3(sw, 0.0, cw));
		vec3 v = m * (VERTEX * vec3(wide, 1.0, wide)), s = m * NORMAL, ft = m * vec3(UV2.x * wide, 0.0, UV2.y * wide);
		float head = step(0.75, COLOR.g), stalk = step(0.25, COLOR.g), at = UV.y;
		vec3 p = v * H;
		// only tall, dry grass sets seed; elsewhere the stalk folds away into the tussock
		float seed = smoothstep(0.30, 0.62, dr.x + 0.5 * (fract(t.w * 3.3) - 0.5)) * smoothstep(0.15, 0.26, H);
		if (stalk > 0.5) p *= vec3(1.0, seed, 1.0);
		// it stands on the slope, not in it
		if (level < 0.5) {
			vec3 gn = hg_normal(t.xy, 0.3);
			p.y -= dot(gn.xz, p.xz) / max(gn.y, 0.3);
		}
		// wind: a gust front walks over the field, and every blade shivers a little on its own
		vec2 wp = t.xy * 0.045 - wind * TIME * 0.115;
		float gu = hl_vnoise(wp) * 0.65 + hl_vnoise(wp * 2.9 + 4.0) * 0.35;
		float sway = (0.06 + 0.30 * fract(t.w * 6.7) + gust * gu * gu) * (0.70 + 0.6 * COLOR.b) + 0.05 * sin(TIME * (2.3 + 2.0 * COLOR.r) + COLOR.r * 40.0 + t.x * 0.7);
		float lean = sway * at * at * H * (0.7 + 0.8 * stalk);
		p.xz += normalize(wind) * lean;
		p.y -= 0.42 * lean * sway * at;
		// whoever walks through it
		vec2 aside = t.xy + p.xz - walker.xz;
		float push = smoothstep(walker.w, walker.w * 0.25, length(aside)) * smoothstep(0.7, 0.2, abs(toe.y - walker.y)) * at;
		p.xz += normalize(aside + 1e-4) * push * 0.18;
		p.y *= 1.0 - 0.65 * push;
		vec3 wpos = toe + p;
		float dist = distance(wpos, eye_pos);
		float hw = abs(UV.x), least = dist * px_angle * (0.42 + 0.06 * max(level, 0.0));
		wpos += s * sign(UV.x) * max(hw, least * step(1e-5, hw));
		v_w = wpos;
		// the light on it: a blade turns its own way, but a tussock is round and is lit as one
		vec3 along = normalize(vec3(v.x - ft.x, max(v.y, 0.1), v.z - ft.z) + vec3(wind.x, 0.0, wind.y) * sway * 0.5);
		vec3 bn = normalize(cross(along, s));
		bn *= sign(dot(bn, eye_pos - wpos) + 1e-4);
		vec3 q = p / H;
		vec3 en = normalize(vec3(q.x, (q.y - 0.22) * 0.9 + 0.18, q.z));
		v_n = normalize(mix(bn, en, fill ? 0.35 : clamp(0.50 + 0.012 * dist, 0.5, 0.85)) + vec3(0.0, 0.22, 0.0));
		// the sun's way out through the tussock, a flattened ball of blades
		float sun = 1.0;
		if (!fill) {
			vec3 rad = vec3(0.62 * wide, 0.58, 0.62 * wide), e = (q - vec3(0.0, 0.36, 0.0)) / rad, l = hl_sun / rad;
			float A = dot(l, l), B = dot(e, l), C = dot(e, e) - 1.0, D = B * B - A * C;
			if (D > 0.0) {
				float far_ = (-B + sqrt(D)) / A, near_ = max((-B - sqrt(D)) / A, 0.0);
				sun = exp(-max(far_ - near_, 0.0) * (level < 0.5 ? 1.15 : 1.9) * (0.6 + 0.4 * full));
			}
			// in a thick field only the upper half stands in a low sun
			sun *= mix(1.0, smoothstep(-0.15, 0.62, q.y), smoothstep(0.30, 0.75, g) * (level < 0.5 ? 0.45 : 0.85));
		}
		else sun = mix(1.0, 0.30, smoothstep(0.10, 0.55, g));     // the short growth stands in the tussocks' shade
		// straw and green in one tussock: the old blades hang outside, the new stand in the middle and dry from the tip
		float id = COLOR.r, straw = clamp(0.10 + 0.86 * dr.x + 0.34 * (fract(t.w * 9.1) - 0.5) + 0.42 * (COLOR.a - 0.45), 0.04, 0.96);
		float old = smoothstep(straw + 0.10, straw - 0.10, fract(id * 3.7));
		vec3 green = mix(gr_sage, gr_green, clamp(dr.y * 0.8 + 0.5 * fract(id * 5.3), 0.0, 1.0)) * (0.80 + 0.45 * fract(id * 11.9));
		vec3 pale = mix(gr_straw, gr_rust, clamp(dr.z * 0.5 + 0.35 * step(0.82, fract(id * 7.7)), 0.0, 0.8)) * (0.72 + 0.50 * fract(id * 13.3));
		green = mix(green, pale, smoothstep(0.55, 1.05, at + 0.25 * (fract(id * 17.0) - 0.5)) * 0.65);
		vec3 col = mix(green, pale, old);
		col = mix(col, gr_seed * (0.85 + 0.3 * id), head);
		col *= 0.84 + 0.32 * dr.w;
		col = mix(col * vec3(0.72, 0.66, 0.56), col, smoothstep(0.0, 0.35, at));
		// deep in the tussock and low on the blade the sky hardly comes
		float open = fill ? mix(0.55, 1.0, at) : mix(0.20, 1.0, smoothstep(0.02, 0.80, q.y + 0.42 * length(q.xz)));
		v_c = col * mix(0.62, 1.0, open);
		v_k = vec3(open, sun, mix(0.55, 1.0, old) * (0.75 + 0.5 * at));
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
	DIFFUSE_LIGHT += (vec3(d) + vec3(1.0, 0.88, 0.60) * thru) * clamp(v_k.y, 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
}
