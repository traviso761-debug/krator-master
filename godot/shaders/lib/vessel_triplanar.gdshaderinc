// A craft's PBR (godot/CLAUDE.md rule 4: library sets at metre scale, linear tints under AgX): the object-space twin of
// esper/es_triplanar.gdshader. A boat moves, so its paint and planking are sampled in the mesh's own frame (world-space
// triplanar would swim along the hull as it sails). Triplanar weights are products, never pow (pitfalls 14); the normal
// map blended "whiteout" per axis in object space and handed over in view space (the procedural meshes carry no tangents).
// Included by vessel_triplanar.gdshader (cull_back: hulls, posts, the drive) and vessel_triplanar_2s.gdshader
// (cull_disabled: the canopy's cloth, ribbons and valances, one sheet seen from both sides).

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile_m = 1.6;           // metres a texture repeat
uniform vec3 tint = vec3(1.0);        // linear multiplier (the paint)
uniform float tint_k = 0.0;           // how much of tint (0 none .. 1 full)
uniform float normal_k = 1.0;
uniform float rough_bias = 0.0;
uniform float metallic_k = 0.0;       // >0: a metal (gilt, bronze, the engine)
uniform float grain_z = 0.0;          // 1: stretch the side and top projections along z (planking runs fore and aft)

varying vec3 v_o;
varying vec3 v_on;

void vertex() {
	v_o = VERTEX;
	v_on = normalize(NORMAL);
}

void fragment() {
	vec3 p = v_o / tile_m;
	p.z *= mix(1.0, 0.35, grain_z);
	vec3 an = abs(v_on);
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
	vec3 nx = vec3(0.0, tx.y, tx.x) * sign(v_on.x);
	vec3 ny = vec3(ty.x, 0.0, ty.y) * sign(v_on.y);
	vec3 nz = vec3(tz.x, tz.y, 0.0) * sign(v_on.z);
	vec3 no = normalize(v_on + nx * w.x + ny * w.y + nz * w.z);
	a = mix(a, a * tint, tint_k);
	ALBEDO = a;
	ROUGHNESS = clamp(r + rough_bias, 0.05, 1.0);
	METALLIC = metallic_k;
	vec3 nv = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(no, 0.0)).xyz);
	NORMAL = FRONT_FACING ? nv : -nv;
}
