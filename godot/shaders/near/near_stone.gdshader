// THE NEAR GROUND's loose stones (krator/near_ground.gd): scanned shapes cut small (data/hero/ground/rocks.bin, the hero slice's), one
// instance a cell of the land. lib/near_ground ng_stone says whether a stone lies in the cell, where and how large, by how stony the soil
// there is; the ground under it has the same stone's shade and foot (near_shade). It is the biome's own rubble, now and then a piece of one of
// its beds, and it wears the dust of the soil it lies in, a third to two thirds sunk.
shader_type spatial;
render_mode cull_back, skip_vertex_transform;

#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/near_ground.gdshaderinc"

uniform sampler2D scan_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D scan_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bs_map_id : filter_nearest, repeat_disable;      // the biomes' map and their table (krator/biome_soils.gd)
uniform sampler2D bs_rules : filter_nearest, repeat_disable;
uniform vec4 bs_box = vec4(0.0, 0.0, 1.0, 1.0);
uniform int bs_pairs = 0;
uniform vec2 noise_off = vec2(0.0);      // the local frame's zero in the scene's
uniform vec3 ng_eye = vec3(0.0);
instance uniform float octave = 0.0;
instance uniform vec3 reach = vec3(-1.0, 9.0, 1.0);      // metres from the eye this shape is drawn from and to; 1: it dwindles before that, for nothing comes after it

varying vec3 v_w;
varying vec3 v_n;
varying flat vec3 v_rock;
varying flat vec3 v_dust;
varying flat float v_id;
varying float v_low;
varying flat float v_sun;

void vertex() {
	int o = int(octave + 0.5);
	ivec2 c = ivec2(floor((MODEL_MATRIX[3].xz + ng_shift) / ng_cell(o)));
	vec4 q = ng_stone(c, o, textureLod(ng_wide, (vec2(c) + 0.5) * ng_cell(o) / NG_WIDE, 0.0).b);
	vec2 s = (vec2(c) + q.xy) * ng_cell(o);
	vec3 n;
	float leave;
	vec4 k;
	float y = ng_land(s, n, leave, k);
	vec2 at = s - ng_shift;
	float d = distance(vec3(at.x, y, at.y), ng_eye);
	float e = d * (0.92 + 0.16 * q.w);      // (one shape hands over to the next at each stone's own distance)
	float size = q.z * step(reach.x, e) * step(e, reach.y) * (1.0 - reach.z * smoothstep(0.62 * reach.y, reach.y, e)) * (1.0 - smoothstep(0.80 * ng_reach.y, 0.95 * ng_reach.y + 1.0e-3, d)) * ng_reach.z;
	v_id = q.w;
	v_low = 1.0;
	v_sun = 1.0;
	v_rock = vec3(0.0);
	v_dust = vec3(0.0);
	if (size < 0.003) {
		VERTEX = vec3(0.0);
		NORMAL = vec3(0.0, 1.0, 0.0);
		v_w = vec3(0.0);
		v_n = NORMAL;
	} else {
		float f1 = fract(q.w * 5.31);
		float f2 = fract(q.w * 9.77);
		float f3 = fract(q.w * 23.1);
		float a = q.w * 43.98;
		vec3 wide = vec3(0.92 + 0.30 * f1, 0.52 + 0.36 * f2, 0.74 + 0.24 * f3);
		vec3 up = normalize(n + vec3(f1 - 0.5, 0.0, f2 - 0.5) * 0.40);
		vec3 x = normalize(cross(up, vec3(-sin(a), 0.0, cos(a))));
		mat3 m = mat3(x, up, cross(x, up));
		vec3 v = m * (VERTEX * wide * size);
		v_low = (v.y + mix(-0.10, 0.22, f3) * size) / size;
		vec3 lie = vec3(at.x, y + ng_relief(s, at, d), at.y);
		v_w = lie + v + up * mix(-0.10, 0.22, f3) * size;
		v_n = normalize(m * (NORMAL / wide));
		v_sun = textureLod(ng_wide_shade, s / NG_WIDE, 0.0).b;
		// the biome whose ground this is, and one of its rock's beds, by their shares
		vec2 id = textureLod(bs_map_id, (at + noise_off - bs_box.xy) * bs_box.zw, 0.0).rg * 255.0;
		vec4 pr = texelFetch(bs_rules, ivec2(0, bs_pairs + int(id.x + 0.5)), 0);
		int row = int((id.y < 128.0 ? pr.x : pr.y) + 0.5);
		vec4 upto = texelFetch(bs_rules, ivec2(39, row), 0);
		float lot = fract(q.w * 3.71);
		v_rock = mix(texelFetch(bs_rules, ivec2(13, row), 0).rgb, texelFetch(bs_rules, ivec2(14, row), 0).rgb, 0.15 + 0.85 * fract(q.w * 31.7));
		if (fract(q.w * 61.3) < 0.28) {
			v_rock = texelFetch(bs_rules, ivec2(27 + (lot < upto.x ? 0 : (lot < upto.y ? 1 : (lot < upto.z ? 2 : 3))), row), 0).rgb;
		}
		// (what it lies in: the biome's floor on the level, its slope and its scree as the land steepens)
		vec4 lim = texelFetch(bs_rules, ivec2(31, row), 0);
		v_dust = mix(texelFetch(bs_rules, ivec2(41, row), 0).rgb, texelFetch(bs_rules, ivec2(44, row), 0).rgb, smoothstep(lim.x, lim.y, n.y));
		v_dust = mix(v_dust, texelFetch(bs_rules, ivec2(45, row), 0).rgb, smoothstep(lim.z, lim.w, n.y));
		VERTEX = (VIEW_MATRIX * vec4(v_w, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
	}
}

void fragment() {
	k_sun_shade = v_sun;
	vec3 n = normalize(v_n);
	vec4 sc = texture(scan_c, UV);
	vec4 sn = texture(scan_n, UV);
	// (the shapes carry no tangents: the picture's own way round, from the pixel's neighbours)
	vec3 dxw = dFdx(v_w);
	vec3 dyw = dFdy(v_w);
	vec2 du = dFdx(UV);
	vec2 dv = dFdy(UV);
	vec3 pa = cross(dyw, n);
	vec3 pb = cross(n, dxw);
	float det = dot(dxw, pa);
	vec3 T = (pa * du.x + pb * dv.x) * sign(det);
	vec3 B = (pa * du.y + pb * dv.y) * sign(det);
	float inv = 1.0 / sqrt(max(max(dot(T, T), dot(B, B)), 1.0e-20));
	vec2 t = sn.xy * 2.0 - 1.0;
	vec3 nw = normalize(n + (T * t.x - B * t.y) * inv);
	float tone = dot(sc.rgb, vec3(0.333)) / 0.29;
	float up = clamp(nw.y, 0.0, 1.0);
	float low = smoothstep(-0.05, 0.50, v_low);
	vec3 c = v_rock * (0.80 + 0.45 * fract(v_id * 17.3));
	c = mix(c, v_dust, 0.30 + 0.25 * up * up + 0.25 * (1.0 - low));      // (dust on top, and more of it at the foot)
	c *= 0.40 + 0.60 * tone;
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	ALBEDO = c * mix(0.62, 1.0, low);
	ROUGHNESS = 0.90;
	SPECULAR = 0.30;
	k_specular = SPECULAR;
	AO = mix(0.35, 1.0, low) * sn.a;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
