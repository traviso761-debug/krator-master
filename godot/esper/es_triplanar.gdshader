// Esper's world-metre triplanar PBR (godot/CLAUDE.md rule 4: 1:1 world-metre masonry, linear colours under AgX): the wall's
// mudbrick, the footings' banco, the scaffold's timber, the streets' packed earth, the field soil and the tanks, from
// core/materials/library sets (albedo, normal, roughness). Triplanar weights are products (no pow on zero, pitfalls 14);
// normals blended "whiteout" per axis and handed over in view space (the procedural meshes carry no tangents).
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;

#include "res://shaders/lib/lampglow.gdshaderinc"   // the street lamps' map at night (krator/lamp_glow.gd)

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile_m = 1.92;          // world metres a texture repeat
uniform vec3 tint = vec3(1.0);        // linear multiplier (burnt soil, soot, wet earth)
uniform float tint_k = 0.0;           // how much of tint (0 none .. 1 full)
uniform float normal_k = 1.0;
uniform float rough_bias = 0.0;
uniform float soot_top = 0.0;         // >0: blacken toward the top of the mesh (the fired range): metres over model y = 0
uniform float soot_h = 1.0;
uniform float metallic_k = 0.0;       // >0: a metal (gilt, copper): opt-in, the Oidong kit's finials and prayer wheels

varying vec3 v_w;
varying vec3 v_n;
varying float v_y;

void vertex() {
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_y = VERTEX.y;
}

void fragment() {
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 1024.0) * 1024.0;
	vec3 p = (v_w - vec3(cam_tile.x, 0.0, cam_tile.y)) / tile_m;
	vec3 an = abs(v_n);
	vec3 w = an * an;
	w = w * w;
	w /= max(w.x + w.y + w.z, 1e-5);
	vec2 ux = p.zy;
	vec2 uy = p.xz;
	vec2 uz = p.xy;
	vec3 a = texture(albedo_tex, ux).rgb * w.x + texture(albedo_tex, uy).rgb * w.y + texture(albedo_tex, uz).rgb * w.z;
	float r = texture(rough_tex, ux).r * w.x + texture(rough_tex, uy).r * w.y + texture(rough_tex, uz).r * w.z;
	vec3 tx = texture(normal_tex, ux).rgb * 2.0 - 1.0;
	vec3 ty = texture(normal_tex, uy).rgb * 2.0 - 1.0;
	vec3 tz = texture(normal_tex, uz).rgb * 2.0 - 1.0;
	tx.xy *= normal_k; ty.xy *= normal_k; tz.xy *= normal_k;
	// whiteout: each axis's tangent normal swizzled into world space round that axis
	vec3 nx = vec3(0.0, tx.y, tx.x) * sign(v_n.x);
	vec3 ny = vec3(ty.x, 0.0, ty.y) * sign(v_n.y);
	vec3 nz = vec3(tz.x, tz.y, 0.0) * sign(v_n.z);
	vec3 nw = normalize(v_n + nx * w.x + ny * w.y + nz * w.z);
	a = mix(a, a * tint, tint_k);
	if (soot_top > 0.0) {
		float s = smoothstep(soot_top - soot_h, soot_top, v_y);
		a *= mix(1.0, 0.18, s);
	}
	ALBEDO = a;
	ROUGHNESS = clamp(r + rough_bias, 0.05, 1.0);
	METALLIC = metallic_k;
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	// the street lamps' glow (off by day and where no town has a lamp map)
	EMISSION = lamp_glow(v_w, v_n, a);
}
