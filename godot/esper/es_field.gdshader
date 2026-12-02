// Esper's garden plots (godot/esper/es_town.gd build_gardens): irrigated soil from the library (earth.floor.packed) with the
// crop drawn as rows in the plot's own frame (UV: metres along its width and depth): lucerne for the fodder plots, grain
// greening to gold, and under the date palms a thin weedy cover between the basins. A burnt plot is charred black with ash.
// CUSTOM0.x: the crop (0 dates, 1 fodder, 2 grain, 3 burnt). Linear colours (AgX).
shader_type spatial;
render_mode blend_mix, cull_back, depth_draw_opaque;

uniform sampler2D soil_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float soil_tile = 2.2;
uniform vec3 wet_soil = vec3(0.38, 0.27, 0.18);
uniform vec3 lucerne = vec3(0.10, 0.20, 0.035);
uniform vec3 grain = vec3(0.30, 0.30, 0.08);
uniform vec3 weeds = vec3(0.16, 0.19, 0.06);
uniform vec3 char_c = vec3(0.025, 0.021, 0.018);
uniform float row_m = 0.9;

varying vec2 v_uv;
varying float v_crop;
varying vec3 v_w;

void vertex() {
	v_uv = UV;
	v_crop = CUSTOM0.x;
	v_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float h21(vec2 p) {
	uvec2 q = uvec2(ivec2(floor(p)));
	uint h = q.x * 73856093u ^ q.y * 19349663u;
	h = (h ^ (h >> 13u)) * 1274126177u;
	return float((h ^ (h >> 16u)) & 65535u) / 65535.0;
}

void fragment() {
	vec2 cam_tile = floor(INV_VIEW_MATRIX[3].xz / 1024.0) * 1024.0;
	vec2 wp = (v_w.xz - cam_tile) / soil_tile;
	vec3 soil = texture(soil_albedo, wp).rgb;
	vec3 tn = texture(soil_normal, wp).rgb * 2.0 - 1.0;
	vec3 base = soil * wet_soil * 2.2;
	float row = 0.5 + 0.5 * cos(v_uv.x / row_m * 6.2831853);
	float patchy = h21(v_uv * vec2(0.6, 0.25)) * 0.5 + h21(v_uv * 0.12 + 7.0) * 0.5;
	float eye_d = length(v_w - INV_VIEW_MATRIX[3].xyz);
	float rows_k = 1.0 - smoothstep(60.0, 260.0, eye_d);   // far off, the rows blend into the crop's mean
	int crop = int(v_crop + 0.5);
	vec3 col = base;
	float rough = 0.9;
	if (crop == 1) {
		float cover = mix(0.78, smoothstep(0.25, 0.9, row) * 0.85 + 0.15, rows_k) * (0.75 + 0.35 * patchy);
		col = mix(base, lucerne * (0.85 + 0.3 * patchy), clamp(cover, 0.0, 1.0));
		rough = 0.82;
	} else if (crop == 2) {
		float cover = mix(0.7, smoothstep(0.35, 0.95, row) * 0.8 + 0.2, rows_k) * (0.8 + 0.3 * patchy);
		col = mix(base, grain * (0.85 + 0.35 * patchy), clamp(cover, 0.0, 1.0));
		rough = 0.85;
	} else if (crop == 0) {
		float cover = smoothstep(0.45, 0.85, patchy) * 0.55;
		col = mix(base, weeds, cover);
	} else {
		float ash = smoothstep(0.55, 0.9, patchy);
		col = mix(char_c, vec3(0.16, 0.15, 0.14), ash * 0.6) * (0.7 + 0.6 * soil.r);
		rough = 0.95;
	}
	ALBEDO = col;
	ROUGHNESS = rough;
	vec3 nw = normalize(vec3(tn.x * 0.4, 1.0, tn.y * 0.4));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
}
