// The land beyond: the rift's floor stepping down to Xanadu's lake, the plateau behind, the ranges. COLOR: sky seen, how
// green, water, sunlit land faced. CUSTOM0: the horizon at four bearings. Within the 25 km that water has cut
// (tools/hero_ground/bake_rift.py) the maps carry all of it finer: hard beds stand out as pale cliffs, soft ones lie in
// aprons under them, woods follow the streams, and mist lies along the lowest ground.
shader_type spatial;
render_mode cull_back;

#include "ground_light.gdshaderinc"
#include "rock_strata.gdshaderinc"
#include "ground_sward.gdshaderinc"

uniform vec3 fr_wood : source_color = vec3(0.27, 0.31, 0.22);
uniform vec3 fr_field : source_color = vec3(0.52, 0.52, 0.37);
uniform vec3 fr_dry : source_color = vec3(0.68, 0.60, 0.44);
uniform vec3 fr_water : source_color = vec3(0.10, 0.16, 0.19);
uniform sampler2D rf_n : filter_linear_mipmap_anisotropic, repeat_disable;     // slope, sky seen, metres over the nearest stream / 255
uniform sampler2D rf_h : filter_linear_mipmap_anisotropic, repeat_disable;     // the horizon at four bearings
uniform sampler2D rf_w : filter_linear_mipmap_anisotropic, repeat_disable;     // streams, shore, water coming by, how hard the bed is
uniform vec4 rf_win = vec4(0.0);                                              // corner and size, metres
uniform float mist = 0.60;
uniform float far_face = 0.45;                                               // sun taken off those cliffs
varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_hor;
varying float v_sun;
varying float v_wat;

// ---- the rift's trees, seen from the rim. Each is a round crown standing over the ground in a square of its own; the squares
// that a look passes over on its way down to a point (or a ray of the low sun) are asked for theirs, so crowns stand up
// from the land and throw long shadows without a mesh
const float FR_TREE = 15.0;
// a: the point asked, metres of it over the ground; way: how the look or the ray travels. Gives the share covered, the crown's
// normal, its number and where on the ray it is met
float fr_crowns(vec2 a, float up, vec2 lean, vec3 way, float dens, int steps, float pw, out vec3 cn, out float id, out float at) {
	vec2 back = -way.xz / max(length(way.xz), 1e-4), last = vec2(1e9);
	float cov = 0.0;
	cn = vec3(0.0, 1.0, 0.0); id = 0.0; at = 1e9;
	for (int k = 0; k < steps; k++) {
		vec2 cell = floor(a / FR_TREE + back * float(k) * 0.62);
		if (cell == last) continue;
		last = cell;
		vec2 h = hl_hash2(ivec2(cell)), j = hl_hash2(ivec2(cell) + ivec2(4711, 313));
		float grow = smoothstep(0.0, 0.14, dens - j.x);              // where they thin out they are smaller
		if (grow <= 0.0) continue;
		float r = mix(2.4, 6.4, j.y * j.y) * mix(0.5, 1.0, grow);
		vec2 g = (cell + mix(vec2(r / FR_TREE), vec2(1.0 - r / FR_TREE), h)) * FR_TREE - a;
		vec3 w = vec3(g.x, r * 1.10 - up - dot(lean, g), g.y);
		float t = dot(w, way), q = dot(w, w) - t * t;
		float c = clamp((r - sqrt(max(q, 0.0))) / pw + 0.5, 0.0, 1.0);
		if (c <= 0.0 || t > 0.0) continue;
		float s = sqrt(max(r * r - q, 0.0));
		if (t - s < at) { at = t - s; cn = (way * (t - s) - w) / r; id = j.y; }
		cov = max(cov, c);
	}
	return cov;
}

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = NORMAL;
	v_hor = CUSTOM0;
}

void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 n = normalize(v_n);
	vec2 p = v_w.xz;
	float dist = distance(v_w, eye);
	float px = max(length(dFdx(p)), length(dFdy(p)));
	vec2 ru = (p - rf_win.xy) / max(rf_win.zw, vec2(1.0)), re = min(ru, 1.0 - ru);
	float in_ = rf_win.z > 1.0 ? smoothstep(0.0, 0.05, min(min(ru.x, re.y), re.x * 40.0)) : 0.0;
	// seen from above, the maps say nothing of a cliff's face: where the rim's own cliffs stand (the rift's lie west of them),
	// the mesh does. Such a face is one row of triangles between the turf at its edge and the scree at its foot, whose posts are
	// lit as those are: how steep it is and which way it looks, the triangle tells
	float head = 0.16 * max(abs(p.y + 2450.0) - 5050.0, 0.0);          // how far out the rim's heads may stand, north and south
	float mine = smoothstep(-1500.0 - head, -900.0 - head, p.x);
	vec3 gn = cross(dFdy(v_w), dFdx(v_w));
	gn *= sign(dot(gn, eye - v_w)) / max(length(gn), 1e-6);
	float sheer = smoothstep(0.36, 0.60, 1.0 - abs(gn.y)) * mine;
	float cliff = max(smoothstep(0.36, 0.60, 1.0 - n.y) * mine, sheer);
	n = normalize(mix(n, normalize(mix(gn, vec3(-0.90, 0.40, 0.0), 0.5)), sheer));
	in_ *= (1.0 - cliff) * (1.0 - smoothstep(-560.0, -400.0, v_w.y) * step(1.0, head) * mine);
	vec4 tn = vec4(0.5, 0.5, 1.0, 1.0), th = vec4(0.0), tw = vec4(0.0);
	vec4 col = clamp(COLOR, vec4(0.0), vec4(1.0));
	float sky = col.r, hand = 200.0;
	if (in_ > 0.0) {
		tn = texture(rf_n, ru); th = texture(rf_h, ru); tw = texture(rf_w, ru);
		vec2 q = tn.xy * 2.0 - 1.0; float qq = dot(q, q);
		vec3 nm = vec3(2.0 * q.x, 1.0 - qq, 2.0 * q.y) / (1.0 + qq);
		in_ *= mix(1.0, smoothstep(0.90, 0.98, dot(n, nm)), mine * step(1.0, head));      // the scree under the heads is not in them
		n = normalize(mix(n, nm, in_));
		sky = mix(sky, tn.z, in_);
		hand = mix(200.0, tn.w * 255.0, in_);
	}
	v_sun = hl_far_sun(mix(v_hor, th, in_)) * hl_cloud_shade(p, dist);
	// the bays of the nearer heads look straight into the low sun; rock so far off is half in the shade of its own clefts
	v_sun *= 1.0 - far_face * cliff * smoothstep(6500.0, 9000.0, dist) * (1.0 - smoothstep(15000.0, 24000.0, dist));
	float a = hl_fbm(p * 0.0011 + 3.0, 4), b = hl_fbm(p * 0.006 + 9.0, 3);
	float k1 = 1.0 - smoothstep(20.0, 90.0, px), k2 = 1.0 - smoothstep(4.0, 18.0, px);
	float steep = 1.0 - n.y;
	vec2 pq = mix(p, vec2(p.x * 0.6 + p.y * 0.8, v_w.y * 2.2), step(0.5, cliff));
	float d = mix(0.5, hl_vnoise(pq * 0.031), k1), e = mix(0.5, hl_vnoise(pq * 0.14 + 5.0), k2);
	// green where water gathers and on slopes that turn from the sun; the open benches dry to straw
	float damp = exp(-hand / 34.0) * in_;
	float green = clamp(col.g * 0.8 + 0.35 * (a - 0.5) - steep * 0.5 + 0.25 * (sky - 0.8) + 0.34 * damp + 0.16 * n.x, 0.0, 1.0);
	vec3 c = mix(fr_dry, fr_field, smoothstep(0.25, 0.55, green + 0.3 * (b - 0.5)));
	float wood = smoothstep(0.50, 0.62, green + 0.45 * (b - 0.5) + 0.30 * (d - 0.5)) * (1.0 - smoothstep(0.16, 0.30, steep));
	wood *= mix(0.35, 1.0, in_);                                          // up on the plateau scrub stands in straw, not woods
	vec3 look = (v_w - eye) / max(dist, 1.0);
	float pw = max(min(length(dFdx(p)), length(dFdy(p))), 0.05);
	float tk = in_ * (1.0 - smoothstep(2.4, 5.6, pw)) * smoothstep(0.05, 0.13, -look.y);
	c = mix(c, fr_wood * (0.55 + 0.9 * e), wood * (1.0 - 0.45 * tk));
	c *= 0.66 + 0.40 * d + 0.32 * e;
	float rock = smoothstep(0.14, 0.30, steep + 0.10 * (d - 0.5) + 0.05 * (e - 0.5));
	vec4 band = rk_bands(v_w, v_w.y + 0.21 * v_w.z - 0.12 * v_w.x, max(px, 1.0));
	vec3 bed = band.rgb;
	if (in_ > 0.0) {
		// thin beds along the height, pale where hard, earthy where soft
		float t = v_w.y - 0.052 * p.x + 0.014 * p.y;
		float l1 = hl_vnoise(vec2(t * 0.045, a * 3.0)), l2 = mix(0.5, hl_vnoise(vec2(t * 0.16 + 9.0, b * 3.0)), k1);
		vec3 soft = mix(rk_ochre * 0.86, rk_mid, l1);
		vec3 hard = mix(rk_mid, rk_pale, 0.35 + 0.65 * l2);
		vec3 r2 = mix(soft, hard, smoothstep(0.25, 0.65, tw.a)) * (0.80 + 0.40 * l2);
		bed = mix(bed, r2, in_ * 0.85);
	}
	c = mix(c, bed * (0.65 + 0.6 * d), rock);
	vec3 rib = vec3(0.0);
	if (cliff > 0.0) {
		// the wall's stone as rock_wall.gdshader has it from kilometres off: beds along the height, buttresses and clefts down it
		float along = p.x + p.y, py = max(abs(dFdx(v_w.y)), abs(dFdy(v_w.y)));
		float f1 = 1.0 - smoothstep(12.0, 45.0, py), f2 = 1.0 - smoothstep(3.0, 11.0, py);
		float l1 = mix(0.5, hl_vnoise(vec2(v_w.y * 0.024 + 0.5 * b, along * 0.0016)), f1);
		float l2 = mix(0.5, hl_vnoise(vec2(v_w.y * 0.095 + 9.0, along * 0.0040)), f2);
		vec2 q = p + v_w.y * vec2(0.13, 0.08) + 26.0 * (l1 - 0.5), x = vec2(1.0, 0.0);
		float s1 = 1.0 - smoothstep(22.0, 75.0, px), s2 = 1.0 - smoothstep(6.0, 24.0, px);
		float c1 = hl_vnoise(q * 0.0095), c2 = hl_vnoise(q * 0.034 + 3.0);
		vec2 g1 = vec2(hl_vnoise((q + 24.0 * x) * 0.0095), hl_vnoise((q + 24.0 * x.yx) * 0.0095)) - c1;
		vec2 g2 = vec2(hl_vnoise((q + 7.0 * x) * 0.034 + 3.0), hl_vnoise((q + 7.0 * x.yx) * 0.034 + 3.0)) - c2;
		vec2 gr = 3.4 * s1 * g1 + 2.0 * s2 * g2;
		rib = cliff * vec3(gr.x, -0.55 * (hl_vnoise(vec2((v_w.y - 5.0) * 0.095 + 9.0, along * 0.0040)) - hl_vnoise(vec2((v_w.y + 5.0) * 0.095 + 9.0, along * 0.0040))) * f2, gr.y);
		vec3 stone = vec3(0.225, 0.200, 0.172) * (0.75 + 0.25 * dot(band.rgb, vec3(0.333)) / 0.30);
		c = mix(c, stone * (0.40 + 0.38 * l1 + 0.30 * l2 + 0.30 * mix(0.5, c1, s1) + 0.22 * mix(0.5, c2, s2)), cliff);
	}
	// a stream's own gravel, then the water in it
	float bank = smoothstep(0.30, 0.46, tw.r) * in_;
	c = mix(c, vec3(0.50, 0.47, 0.40), bank * 0.6);
	vec3 wn = n;
	vec2 g = vec2(hl_vnoise((p + vec2(6.0, 0.0)) * 0.031) - hl_vnoise((p - vec2(6.0, 0.0)) * 0.031), hl_vnoise((p + vec2(0.0, 6.0)) * 0.031) - hl_vnoise((p - vec2(0.0, 6.0)) * 0.031));
	wn = normalize(wn - vec3(g.x, 0.0, g.y) * (0.5 + 1.2 * wood) * k1 * (1.0 - cliff) - rib);
	// a stream a pixel wide from here must cover its share of the pixel, or it runs across the land in steps
	float ws = min(fwidth(tw.r) * 0.6, 0.45);
	float stream = smoothstep(0.50 - ws, 0.58 + ws, tw.r) * in_;
	v_wat = max(smoothstep(0.45, 0.55, col.b), stream);
	c = mix(c, fr_water, v_wat);
	if (v_wat > 0.0) {
		vec2 q = p * 0.004 + TIME * vec2(0.012, 0.004);
		vec3 rip = normalize(vec3((hl_vnoise(q * 3.1) - 0.5) * 0.10, 1.0, (hl_vnoise(q * 3.7 + 9.0) - 0.5) * 0.10));
		wn = normalize(mix(wn, rip, v_wat));
	}
	float dens = clamp(0.90 * wood + 0.16 * smoothstep(0.30, 0.55, green) + 0.05 * smoothstep(0.35, 0.6, b), 0.0, 0.90) * (1.0 - smoothstep(0.10, 0.24, steep)) * (1.0 - bank) * (1.0 - v_wat);
	if (tk > 0.01 && steep < 0.24 && v_wat < 0.5) {
		vec2 lean = n.xz / max(n.y, 0.3);
		vec2 o = p + 15.0 * (vec2(hl_vnoise(p * 0.012 + 3.0), hl_vnoise(p * 0.012 + 47.0)) - 0.5);          // so the squares make no rows
		vec3 cn, x1; float id, at, x2, x3;
		float crown = fr_crowns(o, 0.0, lean, look, dens, 10, pw, cn, id, at) * tk;
		vec3 foot = vec3(o.x, 0.0, o.y) + (crown > 0.0 ? look * at : vec3(0.0));
		float dark = fr_crowns(foot.xz, max(foot.y, 0.0) + (crown > 0.0 ? dot(lean, foot.xz - o) : 0.0), lean, -hl_sun, dens, 7, 1.5 + pw, x1, x2, x3) * tk;
		v_sun *= 1.0 - 0.88 * dark * mix(1.0, 0.75, crown);
		vec3 leaf = mix(fr_wood * 0.62, fr_wood * vec3(1.25, 1.22, 0.92), id);
		leaf = mix(leaf, vec3(0.40, 0.34, 0.17), step(0.93, id));
		// scrub between them: the same, a third of the size
		float bk = tk * (1.0 - smoothstep(0.9, 2.1, pw)) * (1.0 - crown);
		if (bk > 0.01) {
			vec3 bn;
			float bush = fr_crowns(o * 2.9 + 71.0, 0.0, lean, look, 0.10 + 0.42 * smoothstep(0.42, 0.62, hl_vnoise(p * 0.017) * 0.6 + 0.4 * e + 0.25 * green), 6, pw * 2.9, bn, x2, x3) * bk;
			c = mix(c, mix(fr_wood * 0.8, fr_field * 0.62, x2), bush);
			wn = normalize(mix(wn, bn, bush));
			sky *= 1.0 - 0.35 * bush * (1.0 - clamp(bn.y, 0.0, 1.0));
		}
		c = mix(c, leaf, crown);
		wn = normalize(mix(wn, cn, crown));
		sky *= mix(1.0, 0.35 + 0.65 * clamp(cn.y * 0.6 + 0.5, 0.0, 1.0), crown) * (1.0 - 0.25 * dark * (1.0 - crown));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	vec3 amb = hl_shade(wn, sky, col.a * 1.3);
	IRRADIANCE = vec4(amb, 1.0);
	if (v_wat > 0.0) {
		vec3 v = normalize(v_w - eye);
		vec3 r = reflect(v, wn); r.y = abs(r.y);
		float fr = 0.02 + 0.98 * pow(1.0 - max(dot(-v, wn), 0.0), 5.0);
		vec3 skyc = hl_shade(r, 1.0, 0.0);
		float gl = pow(max(dot(normalize(r * vec3(1.0, 0.6, 1.0)), normalize(hl_sun * vec3(1.0, 0.6, 1.0))), 0.0), 90.0);
		// white water and reeds break a stream's glitter; the lake's lies whole
		float glit = mix(2.2, 0.55 * smoothstep(0.25, 0.75, hl_vnoise(p * 0.021) * 0.6 + 0.4 * b), clamp(stream * 1.5, 0.0, 1.0) * (1.0 - smoothstep(0.45, 0.55, col.b)));
		EMISSION = (skyc * fr + hl_sun_col * gl * glit * v_sun) * v_wat;
	}
	vec4 air = hl_haze(v_w, eye);
	float low = mist * hl_air.w * exp(-hand / 46.0) * in_ * smoothstep(1500.0, 5200.0, dist) * smoothstep(0.25, 0.7, a + 0.25);
	FOG = vec4(mix(air.rgb, air.rgb * 1.06 + hl_air_sun * 0.05, low), 1.0 - (1.0 - air.a) * (1.0 - low));
}

void light() {
	float nl = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += nl * (LIGHT_IS_DIRECTIONAL ? v_sun : 1.0) * mix(1.0, ATTENUATION, 0.0) * LIGHT_COLOR / PI * (1.0 - v_wat);
}
