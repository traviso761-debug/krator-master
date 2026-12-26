// STANDING ROCK in the rock stream (krator/rocks/krock_crag.gd, the class "crag"): the hero slice's scans in the biome's own rock, let into the
// ground: soil and shade at the foot, beds, lichen, moss in the hollows where the land is green and dust on the tops where it is dry.
//   COLOR.rgb the rock's colour (linear), COLOR.a the ground's height where it stands; INSTANCE_CUSTOM.xy the ground's fall there (metres a
//   metre along x and z), .z its soil's colour, .w its own number and how green the place is, each packed (krock_crag pack_rgb)
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform;      // (a joint in a scan is open: what is seen through it is rock, not nothing)

#include "res://shaders/lib/klight.gdshaderinc"

uniform sampler2D scan_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the piece's own picture, a its relief
uniform sampler2D scan_n : filter_linear_mipmap_anisotropic, repeat_enable;                    // its bumps, a its hollows' shade
uniform float tall = 1.0;                       // the piece's height unscaled, metres
uniform sampler2DArray soil_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable; // the soils' pictures (krator/biome_soils.gd bs_c, bs_n)
uniform sampler2DArray soil_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform int grain_at = -1;                      // the one of them that is this rock's grain, granite: for what is nearer than the scan was taken, and
                                                // for the sides no scan shows. (A loose stone's own picture did for it once. That is a sheet of ten
                                                // stones and not a tile: laid on again and again it drew rows of dark bricks on the rock.) -1: none
uniform int wall_at = -1;                       // the one that is a whole wall of these scans (tools/hero_ground/bake_wide.py), -1: none

const float WALL_M = 27.0;                      // metres a tile of it is laid at on a piece of the scan's own size

varying vec3 v_w;
varying vec3 v_n;
varying flat vec3 v_rock;
varying flat vec3 v_dust;
varying flat vec3 v_id;          // its number, how green its place is, metres of its foot that take soil and shade
varying float v_over;            // metres over the turf
varying vec3 v_r;                // the place from the piece's own, as the world lies
varying flat float v_size;       // how large it stands beside its scan
varying flat float v_lee;        // the sun the slope it stands on leaves it
varying flat float v_hand;       // -1 where the piece is its own mirror image: its fronts are wound the other way
varying float v_edge;            // how near the edge of the scan: 1 on it, 0 from a tenth of the piece on (tools/hero_ground/bake_crags.py)

void vertex() {
	mat3 m = mat3(MODEL_MATRIX);
	vec3 at = MODEL_MATRIX[3].xyz;
	vec3 s = vec3(dot(m[0], m[0]), dot(m[1], m[1]), dot(m[2], m[2]));      // (its three axes stand square to each other)
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = normalize(m * (NORMAL / s));
	v_r = v_w - at;
	v_size = sqrt(s.y);
	v_hand = sign(dot(cross(m[0], m[1]), m[2]));
	v_lee = klight_lee(INSTANCE_CUSTOM.xy);
	v_edge = CUSTOM0.x;
	v_rock = COLOR.rgb;
	v_over = v_w.y - COLOR.a - dot(INSTANCE_CUSTOM.xy, v_w.xz - at.xz);
	vec3 q = floor(mod(vec3(INSTANCE_CUSTOM.z, INSTANCE_CUSTOM.z / 256.0, INSTANCE_CUSTOM.z / 65536.0), 256.0)) / 255.0;
	v_dust = q * q;
	v_id = vec3((mod(INSTANCE_CUSTOM.w, 256.0) + 0.5) / 256.0, floor(INSTANCE_CUSTOM.w / 256.0) / 255.0, clamp(0.20 * tall * sqrt(s.y), 0.05, 0.55));
	VERTEX = (VIEW_MATRIX * vec4(v_w, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
}

float cr_h(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float cr_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(cr_h(i), cr_h(i + vec2(1.0, 0.0)), f.x), mix(cr_h(i + vec2(0.0, 1.0)), cr_h(i + vec2(1.0, 1.0)), f.x), f.y);
}

// the rock's grain from one side: xy how it leans, z its light, 1 on the whole, w how open it lies. Read at two places that drift into each other every
// tile or two: a crack that comes again every metre and a half is a wallpaper on a face of fifteen
vec4 cr_grain(vec2 uv, vec2 gx, vec2 gy) {
	float k = 6.0 * cr_vn(uv * 0.43 + 11.0);
	float f = smoothstep(0.35, 0.65, fract(k));
	vec4 s = vec4(0.0);
	for (int n = 0; n < 2; n++) {
		float much = n == 0 ? 1.0 - f : f;
		if (much > 0.0) {
			vec3 at = vec3(uv + sin(vec2(3.0, 7.0) * (floor(k) + float(n))), float(grain_at));
			vec4 a = textureGrad(soil_n, at, gx, gy);
			s += much * vec4(a.xy * 2.0 - 1.0, dot(textureGrad(soil_c, at, gx, gy).rgb, vec3(0.333)) / 0.41, a.a);
		}
	}
	return s;
}

// laid on from three sides, `size` metres a tile: how light, and in dn how it bends the face, in low how open it lies
float cr_tri(vec3 p, vec3 g, float size, vec3 dx, vec3 dy, out vec3 dn, out float low) {
	low = 1.0;
	dn = vec3(0.0);
	if (grain_at < 0) {
		return 1.0;
	}
	vec3 w = max(abs(g) - 0.25, 0.0);
	w /= max(w.x + w.y + w.z, 1e-4);
	p /= size;
	dx /= size;
	dy /= size;
	float t = 0.0;
	low = 0.0;
	if (w.x > 0.01) {
		vec4 a = w.x * cr_grain(p.zy, dx.zy, dy.zy);
		t += a.z;
		dn += vec3(0.0, a.y, a.x);
		low += a.w;
	}
	if (w.y > 0.01) {
		vec4 a = w.y * cr_grain(p.xz, dx.xz, dy.xz);
		t += a.z;
		dn += vec3(a.x, 0.0, a.y);
		low += a.w;
	}
	if (w.z > 0.01) {
		vec4 a = w.z * cr_grain(p.xy, dx.xy, dy.xy);
		t += a.z;
		dn += vec3(a.x, a.y, 0.0);
		low += a.w;
	}
	return t;
}

// THE SIDES NO SCAN SHOWS, two thirds of a cliff or a face, for it was taken from in front: there the piece is closed with a few smooth faces. They wear
// what the land's own cliffs wear (lib/biome_soils.gdshaderinc bs_face), the wall of scans from the side they look to, so ledges, joints and clefts go
// round the crag. xyz: how it leans, as the world lies; w: its light, 1 on the whole
vec4 cr_wall(vec3 p, vec3 g, float size, vec3 dx, vec3 dy) {
	vec3 w = max(abs(g) - vec3(0.20, 0.45, 0.20), 0.0);
	w /= max(length(w), 1e-4);
	vec3 lean = vec3(0.0);
	vec2 rest = vec2(0.0);
	for (int k = 0; k < 3; k++) {
		float much = k == 0 ? w.x : (k == 1 ? w.z : w.y);
		if (much < 0.02) {
			continue;
		}
		vec2 uv = (k == 0 ? vec2(p.z, -p.y) : (k == 1 ? vec2(p.x, -p.y) : p.zx)) / size;
		vec2 gx = (k == 0 ? vec2(dx.z, -dx.y) : (k == 1 ? vec2(dx.x, -dx.y) : dx.zx)) / size;
		vec2 gy = (k == 0 ? vec2(dy.z, -dy.y) : (k == 1 ? vec2(dy.x, -dy.y) : dy.zx)) / size;
		vec4 a = (textureGrad(soil_n, vec3(uv, float(wall_at)), gx, gy) - vec4(0.5, 0.5, 0.5, 0.568)) * much;
		lean += 2.0 * (k == 0 ? vec3(0.0, a.y, a.x) : (k == 1 ? vec3(a.x, a.y, 0.0) : vec3(-a.y, 0.0, a.x)));
		rest += a.zw;
	}
	return vec4(lean, clamp(1.0 + 0.95 * rest.y, 0.30, 1.35) * (1.0 + 1.5 * rest.x));
}

void fragment() {
	float dist = distance(v_w, CAMERA_POSITION_WORLD);
	k_sun_shade = klight_sun(v_w) * mix(1.0, v_lee, smoothstep(200.0, 320.0, dist));      // (nearer than that the sun's shadow map has it)
	vec3 n = normalize(v_n) * (FRONT_FACING ? v_hand : -v_hand);
	vec3 dxw = dFdx(v_w);
	vec3 dyw = dFdy(v_w);
	vec2 du = dFdx(UV);
	vec2 dv = dFdy(UV);
	// which way the face really looks: a rounded normal would lay a picture on it from the wrong side
	vec3 g = cross(dyw, dxw);
	g *= sign(dot(g, n) + 1e-9);
	g = normalize(n * 0.22 + g / max(length(g), 1e-12));
	// (as the world lies, like the way the face looks. The place in the piece's own frame did for it once: on a piece turned a quarter round the grain
	// was then laid on from the end of the face, a smear from one edge to the other)
	vec3 at = v_r + v_id.x * vec3(37.0, 11.0, 53.0);
	vec4 sc = vec4(0.0);
	float ls = 0.0;
	float ao = 0.0;
	vec3 wn = n;
	float side = UV.x > 1.5 ? 1.0 : 0.0;
	if (side < 1.0) {
		sc = textureGrad(scan_c, UV, du, dv);
		vec4 sn = textureGrad(scan_n, UV, du, dv);
		ls = dot(sc.rgb, vec3(0.333)) / 0.29;
		// (a third of two of the sheets is what the scan never saw, an underside or the bottom of a cleft, and its bake wrote "no light" there: in the
		// shade a boulder standing a little askew had a hole of pure black in it)
		ao = max(sn.a, 0.25);
		// the scan's own frame, from the way its picture lies on the surface
		vec3 pa = cross(dyw, n);
		vec3 pb = cross(n, dxw);
		float det = dot(dxw, pa);
		vec3 T = (pa * du.x + pb * dv.x) * sign(det);
		vec3 B = (pa * du.y + pb * dv.y) * sign(det);
		float inv = 1.0 / sqrt(max(max(dot(T, T), dot(B, B)), 1.0e-20));
		vec2 t = (sn.xy * 2.0 - 1.0) * 1.15;
		wn = normalize(n + (T * t.x - B * t.y) * inv);
		// (towards its edge the scan's picture goes over into the sides', the low places first)
		side = grain_at < 0 ? 0.0 : smoothstep(0.30, 0.90, v_edge + 0.5 * (0.5 - sc.a));
	}
	if (side > 0.0) {
		vec3 dn;
		float low;
		float t = cr_tri(at, g, 2.6, dxw, dyw, dn, low);
		float hold = 0.5;
		vec3 b = normalize(mix(n, g, 0.6) + dn * 1.2);
		if (wall_at >= 0) {
			vec4 w = cr_wall(at, g, WALL_M * v_size, dxw, dyw);
			b = normalize(mix(n, g, 0.35) + dn * 0.8 + 1.15 * w.xyz);
			t *= w.w;
			hold = clamp(0.5 * w.w, 0.0, 1.0);
			low *= min(w.w, 1.0);
		}
		sc = mix(sc, vec4(v_rock * t, hold), side);
		ls = mix(ls, t, side);
		ao = mix(ao, low, side);
		wn = normalize(mix(wn, b, side));
	}
	// its own colour, a little of the scan's, and beds of it lighter and darker
	vec3 c = v_rock * (0.35 + 0.65 * ls);
	c = mix(c, sc.rgb * (dot(c, vec3(0.333)) / max(dot(sc.rgb, vec3(0.333)), 0.02)), 0.28);
	float f = at.y + 0.16 * at.x - 0.09 * at.z;
	float bed = 0.6 * cr_vn(vec2(f * 1.15, 3.0)) + 0.4 * cr_vn(vec2(f * 3.3, 17.0));
	c *= mix(0.78, 1.20, smoothstep(0.30, 0.70, bed));
	// (the scans of single stones show few joints of their own, and a smooth one three metres long was a sawn log: theirs are the granite's too, twice as
	// large and seen from farther off)
	bool stone = tall < 2.0;
	float close = 1.0 - (stone ? smoothstep(20.0, 75.0, dist) : smoothstep(6.0, 22.0, dist));
	if (close > 0.01) {
		vec3 dn;
		float low;
		float t = cr_tri(at + 5.0, g, stone ? 3.3 : 1.6, dxw, dyw, dn, low);
		c *= mix(1.0, 0.35 + 0.65 * t, (stone ? 0.95 : 0.55) * close);
		wn = normalize(wn + dn * (stone ? 1.15 : 0.65) * close);
		ao *= mix(1.0, low, (stone ? 0.9 : 0.6) * close);
	}
	float lm = 0.55 * cr_vn(at.xy * 1.3 + at.z * 0.8) + 0.30 * cr_vn(at.zy * 2.9 + 7.0) + 0.15 * cr_vn(at.xy * 6.1 + at.z * 3.0);
	float up = clamp(wn.y * 0.75 + 0.35, 0.0, 1.0);
	float li = smoothstep(0.55, 0.66, lm + 0.12 * up + 0.10 * (sc.a - 0.5));
	c = mix(c, vec3(0.42, 0.42, 0.33) * (0.40 + 0.75 * ls), li * (0.16 + 0.42 * v_id.y));
	float hold = smoothstep(0.50, 0.86, wn.y);
	c = mix(c, v_dust * (0.45 + 0.65 * ls), hold * smoothstep(0.32, 0.62, 0.5 * cr_vn(at.xz * 2.3) + 0.5 * (1.0 - sc.a)) * mix(0.62, 0.25, v_id.y));
	float ms = smoothstep(0.50, 0.72, (1.0 - ao) * 0.50 + (1.0 - sc.a) * 0.30 + 0.45 * cr_vn(at.xz * 1.9 + 9.0) * up) * smoothstep(0.10, 0.60, wn.y) * smoothstep(0.12, 0.60, v_id.y);
	c = mix(c, vec3(0.060, 0.074, 0.022) * (0.55 + 0.60 * ls), ms * 0.85);
	// the foot: soil over it, and little of the sky's light
	float foot = v_id.z;
	float dirt = 1.0 - smoothstep(0.0, foot, v_over + foot * (0.6 * (sc.a - 0.5) + 0.9 * (lm - 0.5)));
	c = mix(c, v_dust * (0.40 + 0.45 * ls), dirt * 0.66);
	float gone = mix(0.42, 1.0, smoothstep(-0.02, foot * 1.5, v_over));
	ALBEDO = clamp(c, vec3(0.012), vec3(0.85)) * mix(1.0, gone, 0.50);
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ROUGHNESS = 0.90;
	SPECULAR = 0.28;
	k_specular = SPECULAR;
	AO = ao * gone * mix(0.72, 1.0, smoothstep(0.0, foot * 3.0, v_over));
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
