// A garment as kchar_push.gdshaderinc moves it (the twin of pushOut in core/charactermodels/src/50-figure.js): the
// garment's own look (albedo texture and colour, alpha cutoff, normal map, roughness, metallic, plus Godot-native
// per-pixel ORM [R=AO, G=Roughness, B=Metallic] and emissive maps from kchar_figure.gd _garment) and the push after skinning.
shader_type spatial;
render_mode cull_disabled;

uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 albedo : source_color = vec4(1.0);
uniform float alpha_cut = 0.0;
uniform sampler2D ntex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float nscale = 0.0;
uniform float rough = 0.85;
uniform float metal = 0.0;
uniform bool has_orm = false;
uniform sampler2D orm_tex : filter_linear_mipmap, repeat_enable;
uniform float ao_strength = 0.85;
uniform bool has_emissive = false;
uniform sampler2D etex : source_color, hint_default_black, filter_linear_mipmap, repeat_enable;
uniform vec3 emissive_col = vec3(0.0);
#include "res://krator/character/kchar_push.gdshaderinc"

void vertex() {
	kc_push(VERTEX, NORMAL, CUSTOM1.x, CUSTOM1.y);
}

void fragment() {
	// Screen-space micro-bevel: round off sharp polygon creases on procedural garments & trims
	vec3 dnx = dFdx(NORMAL);
	vec3 dny = dFdy(NORMAL);
	float edge_curv = clamp(length(dnx) + length(dny), 0.0, 1.0);
	NORMAL = normalize(NORMAL - 0.16 * (dnx + dny));

	vec4 c = texture(tex, UV) * albedo;
	ALBEDO = c.rgb;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = alpha_cut;
	NORMAL_MAP = texture(ntex, UV).rgb;
	NORMAL_MAP_DEPTH = nscale;
	if (has_orm) {
		vec3 orm = texture(orm_tex, UV).rgb;
		AO = mix(1.0, orm.r, ao_strength);
		AO_LIGHT_AFFECT = 0.62;
		float p_rough = orm.g * rough;
		float p_metal = clamp(orm.b * metal, 0.0, 1.0);
		ROUGHNESS = clamp(p_rough + edge_curv * mix(0.14, 0.04, p_metal), 0.06, 1.0);
		METALLIC = p_metal;
		float cloth_w = 1.0 - p_metal;
		RIM = cloth_w * mix(0.14, 0.34, smoothstep(0.05, 0.32, edge_curv) * smoothstep(0.45, 0.90, p_rough));
		RIM_TINT = 0.72;
		SPECULAR = mix(0.45, 0.68, smoothstep(0.65, 0.18, p_rough));
	} else {
		ROUGHNESS = clamp(rough + edge_curv * 0.16, 0.08, 1.0);
		METALLIC = metal;
		RIM = mix(0.12, 0.28, smoothstep(0.05, 0.32, edge_curv));
		RIM_TINT = 0.68;
	}
	if (has_emissive) {
		EMISSION = texture(etex, UV).rgb * emissive_col;
	}
	// a back face drawn BACK_DEPTH further from the eye: where the cloth folds over itself its inside lay at the
	// outside's depth and showed through it in patches (BACK_DEPTH in 50-figure.js); an inside nothing covers still shows
	vec4 bc = PROJECTION_MATRIX * vec4(VERTEX.xy, VERTEX.z - BACK_DEPTH, 1.0);
	DEPTH = FRONT_FACING ? FRAGCOORD.z : bc.z / bc.w;
}
