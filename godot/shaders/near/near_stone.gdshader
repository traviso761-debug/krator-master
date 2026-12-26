// THE NEAR GROUND's loose stones (krator/near_ground.gd): scanned shapes cut small (data/hero/ground/rocks.bin, the hero slice's), one
// instance a cell of the land. lib/near_ground ng_stone says whether a stone lies in the cell, where and how large, by how stony the soil
// there is; the ground under it has the same stone's shade and foot (near_shade). It is the biome's own rubble, now and then a piece of one of
// its beds, and it wears the dust of the soil it lies in, a third to two thirds sunk.
shader_type spatial;
render_mode cull_back, skip_vertex_transform;

#include "res://shaders/lib/klight.gdshaderinc"
#include "res://shaders/lib/near_ground.gdshaderinc"
#include "res://shaders/lib/loose_stone.gdshaderinc"

uniform sampler2D bs_map_id : filter_nearest, repeat_disable;      // the biomes' map and their table (krator/biome_soils.gd)
uniform sampler2D bs_rules : filter_nearest, repeat_disable;
uniform sampler2DArray bs_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // the soils' and the rocks' pictures
uniform sampler2DArray bs_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float grain = 0.0;               // 1: near by a stone has its own rock's grain (0: the scan alone, --smooth-stones)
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
varying vec3 v_r;                        // the place from the stone's own middle
varying flat vec2 v_grain;               // its rock among the pictures, and how many tiles of it a metre takes

const float GRAIN_FAR = 14.0;            // metres from the eye it has faded by: there the scan's own picture is as sharp as the screen

void vertex() {
	int o = int(octave + 0.5);
	ivec2 c = ivec2(floor((MODEL_MATRIX[3].xz + ng_shift) / ng_cell(o)));
	float many = textureLod(ng_wide, (vec2(c) + 0.5) * ng_cell(o) / NG_WIDE, 0.0).b;
	vec4 q = ng_stone(c, o, many);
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
		v_r = vec3(0.0);
		v_grain = vec2(0.0);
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
		float proud = mix(-0.10, 0.22, f3) + 0.20 * clamp(abs(many) - 1.0, 0.0, 1.0);      // (in a heap they lie on each other)
		v_low = (v.y + proud * size) / size;
		vec3 lie = vec3(at.x, y + ng_relief(s, at, d), at.y);
		v_w = lie + v + up * proud * size;
		v_r = v + vec3(f1, f2, f3) * 7.0;
		v_n = normalize(m * (NORMAL / wide));
		v_sun = textureLod(ng_wide_shade, s / NG_WIDE, 0.0).b;
		// the biome whose ground this is, and one of its rock's beds, by their shares
		vec2 id = textureLod(bs_map_id, (at + noise_off - bs_box.xy) * bs_box.zw, 0.0).rg * 255.0;
		vec4 pr = texelFetch(bs_rules, ivec2(0, bs_pairs + int(id.x + 0.5)), 0);
		int row = int((id.y < 128.0 ? pr.x : pr.y) + 0.5);
		vec4 upto = texelFetch(bs_rules, ivec2(39, row), 0);
		float lot = fract(q.w * 3.71);
		// (one of the biome's two rocks, its beds and joints small as they are in a broken piece: a tile of 40 cm on a cobble, of a metre on a boulder)
		v_grain = vec2(texelFetch(bs_rules, ivec2(fract(q.w * 47.9) < 0.72 ? 18 : 21, row), 0).x + 0.5, 1.0 / mix(0.40, 1.0, smoothstep(0.08, 0.45, size)));
		v_rock = mix(texelFetch(bs_rules, ivec2(13, row), 0).rgb, texelFetch(bs_rules, ivec2(14, row), 0).rgb, 0.15 + 0.85 * fract(q.w * 31.7));
		if (fract(q.w * 61.3) < 0.46) {      // (it broke off the crags one sees: with a quarter from the beds, all the rest was the red of the scree)
			v_rock = texelFetch(bs_rules, ivec2(27 + (lot < upto.x ? 0 : (lot < upto.y ? 1 : (lot < upto.z ? 2 : 3))), row), 0).rgb;
		}
		// (what it lies in: the biome's floor on the level, its slope and its scree as the land steepens)
		vec4 lim = texelFetch(bs_rules, ivec2(31, row), 0);
		v_dust = mix(texelFetch(bs_rules, ivec2(41, row), 0).rgb, texelFetch(bs_rules, ivec2(44, row), 0).rgb, smoothstep(lim.x, lim.y, n.y));
		v_dust = mix(v_dust, texelFetch(bs_rules, ivec2(45, row), 0).rgb, smoothstep(lim.z, lim.w, n.y));
		if (many < 0.0) {      // (by a trail: feet have kicked these out of it, so they are its own gravel's, in its own dust)
			v_rock = mix(v_rock, mix(texelFetch(bs_rules, ivec2(49, row), 0).rgb, texelFetch(bs_rules, ivec2(50, row), 0).rgb, 0.35 + 0.65 * f3), 0.62);
			v_dust = texelFetch(bs_rules, ivec2(57, row), 0).rgb;
		}
		VERTEX = (VIEW_MATRIX * vec4(v_w, 1.0)).xyz;
		NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
	}
}

// the rock's own grain, laid on from the sides the face looks to. xyz: how it leans, as the world lies; w: its light, 1 on the whole
vec4 stone_grain(vec3 g) {
	vec3 w = max(abs(g) - 0.40, 0.0);
	w /= max(w.x + w.y + w.z, 1.0e-4);
	vec3 p = v_r * v_grain.y;
	vec3 dx = dFdx(p);
	vec3 dy = dFdy(p);
	vec4 s = vec4(0.0);
	for (int k = 0; k < 3; k++) {
		float much = k == 0 ? w.x : (k == 1 ? w.y : w.z);
		if (much < 0.02) {
			continue;
		}
		vec3 at = vec3(k == 0 ? p.zy : (k == 1 ? p.xz : p.xy), floor(v_grain.x));
		vec2 gx = k == 0 ? dx.zy : (k == 1 ? dx.xz : dx.xy);
		vec2 gy = k == 0 ? dy.zy : (k == 1 ? dy.xz : dy.xy);
		vec2 a = textureGrad(bs_n, at, gx, gy).xy * 2.0 - 1.0;
		float l = dot(textureGrad(bs_c, at, gx, gy).rgb, vec3(0.333)) / 0.42;
		s += much * vec4(k == 0 ? vec3(0.0, a.y, a.x) : (k == 1 ? vec3(a.x, 0.0, a.y) : vec3(a.x, a.y, 0.0)), l);
	}
	return s;
}

void fragment() {
	k_sun_shade = v_sun;
	vec3 n = normalize(v_n);
	float open;
	vec3 c = loose_stone(v_w, UV, v_rock, v_dust, v_id, v_low, n, open);
	float near = grain * (1.0 - smoothstep(0.5 * GRAIN_FAR, GRAIN_FAR, length(VERTEX)));
	if (near > 0.0) {
		vec4 s = stone_grain(normalize(v_n));
		n = normalize(n + 1.1 * near * s.xyz);
		c *= mix(1.0, clamp(s.w, 0.25, 1.8), 0.75 * near);
	}
	ALBEDO = c;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 0.90;
	SPECULAR = 0.30;
	k_specular = SPECULAR;
	AO = open;
}

void light() {
	klight_std(NORMAL, LIGHT, VIEW, LIGHT_COLOR, klight_att(ATTENUATION, LIGHT_IS_DIRECTIONAL, LIGHT, VIEW_MATRIX, k_sun_shade),
		ROUGHNESS, METALLIC, SPECULAR_AMOUNT, k_specular, ALBEDO, BACKLIGHT, DIFFUSE_LIGHT, SPECULAR_LIGHT);
}
