// Snow lying on plants and roofs above the ground's snow line (SHADER-PARITY.md, snow; the pages' ATMOS.snowOn,
// core/atmos/fx/89-atmos-fx-snowcover.js). es_ground whitens the ground above its snow_line; the open world copies that line
// into the globals k_snow_line / k_snow_soft (xanadu_open.gd ground_look), so a crown, a trunk or a roof above it carries
// snow on its up-facing side, its edge wavering as the ground's does. 99999 (every other scene): none.
//   ALBEDO = mix(ALBEDO, KSNOW_COLOR, ksnow(world_pos, world_normal_y, cover));
#ifndef K_SNOW_INC
#define K_SNOW_INC

global uniform float k_snow_line;
global uniform float k_snow_soft;

const vec3 KSNOW_COLOR = vec3(0.80, 0.82, 0.88);   // linear: es_ground's snow_color

// how much snow lies here: above the line (its edge broken by two slow waves, a snow_soft each way), on a face turned up,
// times cover (a crown's leaves hold less than a roof)
float ksnow(vec3 wp, float up, float cover) {
	if (k_snow_line > 90000.0) return 0.0;
	float soft = max(k_snow_soft, 1.0);
	float wob = (sin(wp.x * 0.0113 + sin(wp.z * 0.0071) * 2.0) + sin(wp.z * 0.0097 + 1.7)) * 0.5 * soft;
	float above = smoothstep(k_snow_line - soft, k_snow_line + soft, wp.y + wob);
	return above * smoothstep(0.25, 0.85, up) * cover;
}

#endif
