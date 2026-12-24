// Ice with fake depth on a flat mesh: frozen water, ice sheets, a glacier's snout pool. The surface layer is laid over
// an "under" layer offset along the view ray, so bubbles and cracks seem to sit inside the ice.
// Adapted from "Parallax Ice | Depth effect" by NekotoArts, CC0 1.0
// (https://godotshaders.com/shader/parallax-ice-for-fake-depth-to-plane-meshes/), with u/lexpartizan's overlay blend.
// Krator's changes: ported to Godot 4 (source_color, INV_VIEW_MATRIX, MODEL_MATRIX, NORMAL_MAP); the view ray taken in
// the plane's own space (the original took world .xz, so a rotated or tilted plane slid the wrong way); world-metre
// UVs (uv_m) so one material tiles across a lake; a second, deeper under layer and a depth tint; procedural defaults
// from KParallaxIce (parallax_ice.gd) when no textures are given.
shader_type spatial;

group_uniforms textures;
// The surface: frost and scratches (ambientCG Ice003 colour in the original).
uniform sampler2D over_texture : source_color, filter_linear_mipmap, repeat_enable;
// What sits inside the ice: bubbles, cracks (ambientCG Ice002 displacement in the original).
uniform sampler2D under_texture : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D surface_normalmap : hint_normal, filter_linear_mipmap, repeat_enable;

group_uniforms look;
uniform vec4 top_color : source_color = vec4(0.80, 0.93, 0.98, 1.0);
// 1 = the overlay blend's full colour (pool-cyan with the library's ice under AgX), lower = paler, whiter ice
uniform float saturation : hint_range(0.0, 1.0) = 0.5;
// The colour the deep layer fades to.
uniform vec4 deep_color : source_color = vec4(0.10, 0.32, 0.42, 1.0);
// How far below the surface the under layer seems to sit (UV units per unit of view slant).
uniform float depth = 0.1;
// A second under layer at depth * deep_ratio, fainter (0 = off).
uniform float deep_layer : hint_range(0.0, 1.0) = 0.5;
uniform float deep_ratio = 2.6;
uniform float normal_depth = 1.0;
uniform float roughness : hint_range(0.0, 1.0) = 0.05;
uniform float metallic : hint_range(0.0, 1.0) = 0.35;
uniform float specular : hint_range(0.0, 1.0) = 0.6;
// How much the surface normal bends the view ray.
uniform float refractive_index = 0.1;
// Metres per UV tile (0 = the mesh's own UV).
uniform float uv_m = 4.0;

float kfx_overlay_f(float base, float blend) {
	float b = step(base, 0.5);
	return (2.0 * base * blend) * b + (1.0 - 2.0 * (1.0 - base) * (1.0 - blend)) * (1.0 - b);
}

vec3 kfx_overlay(vec3 base, vec3 blend) {
	return vec3(kfx_overlay_f(base.r, blend.r), kfx_overlay_f(base.g, blend.g), kfx_overlay_f(base.b, blend.b));
}

varying vec3 cam_local;
varying vec3 pos_local;
varying vec2 wuv;

void vertex() {
	// the camera in the mesh's own space: the parallax runs in the plane's own x/z whatever its turn or tilt
	cam_local = (inverse(MODEL_MATRIX) * vec4((INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz, 1.0)).xyz;
	pos_local = VERTEX;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wuv = uv_m > 0.0 ? wp.xz / uv_m : UV;
}

void fragment() {
	vec2 uv = wuv;
	vec3 nm = texture(surface_normalmap, uv).xyz;
	vec3 n = nm * 2.0 - 1.0;
	NORMAL_MAP = nm;
	NORMAL_MAP_DEPTH = normal_depth;
	vec3 v = normalize(pos_local - cam_local);
	// the ray's slant through the ice: a grazing look slides the under layer further
	vec3 rd = normalize(v - vec3(n.x, 0.0, n.y) * refractive_index);
	vec2 slide = rd.xz / max(abs(rd.y), 0.15);
	vec3 over_color = texture(over_texture, uv).rgb;
	vec3 color = kfx_overlay(over_color, top_color.rgb);
	vec3 under1 = texture(under_texture, uv + slide * depth + n.xy * 0.02).rgb;
	vec3 under2 = texture(under_texture, uv * 0.73 + 0.31 + slide * depth * deep_ratio).rgb;
	vec3 under = mix(under1, mix(under1, deep_color.rgb + under2 * 0.6, 0.5), deep_layer);
	vec3 a = kfx_overlay(color, under);
	ALBEDO = mix(vec3(dot(a, vec3(0.3, 0.59, 0.11))), a, saturation);
	ROUGHNESS = roughness;
	METALLIC = metallic;
	SPECULAR = specular;
}
