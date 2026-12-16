shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, vertex_lighting, diffuse_lambert_wrap, specular_disabled, shadows_disabled;
// The crown a drop throws up where it lands, with a few droplets flying out. The particle sits at its foot.
// From QZVFX Weather 1.1.0 (weather_smooth/core/weather_splash.gdshader, CC0, QZForge). Krator's changes: Forward+ only;
// the slot random is a hash of the instance (no white-noise texture); `col_yellow` is `col_lit`; the shelter test is
// weather_shelter.gdshaderinc's, as the weather cover's. The particle's life is COLOR.r (a black-to-red ramp).

#include "weather_shelter.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform float opacity : hint_range(0.0, 1.0) = 0.7;
uniform float glow : hint_range(0.0, 4.0) = 0.35;
uniform vec3 col_core : source_color = vec3(0.9, 0.95, 1.0);
uniform vec3 col_lit : source_color = vec3(0.68, 0.76, 0.88);
// how much of the rain is showing (KRainSplash.shown): splashes thin out with it
uniform float shown : hint_range(0.0, 1.0) = 1.0;

varying float life;
varying float seed;
varying float near;

float hash(float n) {
	return fract(sin(n * 12.9898 + 4.1414) * 43758.5453);
}

float soft(vec2 suv, float vz, mat4 ip, float dist) {
	float zs = texture(depth_tex, suv).r;
	if (zs <= 0.00001) {
		return 1.0;
	}
	vec4 sv = ip * vec4(suv * 2.0 - 1.0, zs, 1.0);
	return clamp((-sv.z / sv.w + vz) / dist, 0.0, 1.0);
}

// 1 while this particle is part of the current amount, 0 when thinned out or under a shelter
float showing(float s, vec3 at) {
	return step(0.5, open_sky(at, 0.0)) * clamp((shown * 1.05 - s) * 20.0, 0.0, 1.0);
}

void vertex() {
	MODELVIEW_NORMAL_MATRIX = mat3(VIEW_MATRIX);
	NORMAL = vec3(0.0, 1.0, 0.0);
	life = COLOR.r;
	seed = hash(float(INSTANCE_ID) + 0.37);
	vec3 center = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 side = cross(vec3(0.0, 1.0, 0.0), CAMERA_POSITION_WORLD - center);
	side /= max(length(side), 0.001);
	near = smoothstep(0.4, 1.5, length(CAMERA_POSITION_WORLD - center)) * showing(seed, center);
	vec3 world = center + (side * VERTEX.x * size + vec3(0.0, (VERTEX.y + 0.5) * size * 0.7, 0.0)) * step(0.001, showing(seed, center));
	MODELVIEW_MATRIX = VIEW_MATRIX;
	VERTEX = world;
}

void fragment() {
	float x = UV.x * 2.0 - 1.0;
	float y = 1.0 - UV.y;
	float spread = 0.25 + 0.55 * sqrt(life);
	float rise = sin(min(life * 1.4, 1.0) * PI) * 0.55;
	float e = abs(x) / spread;
	float n = texture(noise_tex, vec2(x * 0.9 + seed * 5.0, seed)).b;
	float edge = rise * (0.35 + n) * (0.45 + 0.55 * smoothstep(0.2, 0.9, e));
	float rim = 1.0 - smoothstep(0.02, 0.13, abs(y - edge * 0.8));
	float crown = rim * (1.0 - smoothstep(0.75, 1.0, e)) * smoothstep(0.2, 0.8, e) * 0.7;
	float drops = 0.0;
	for (int i = 0; i < 3; i++) {
		float k = fract(seed * (13.7 + float(i) * 5.1));
		vec2 at = vec2((float(i) - 1.0) * 0.7 * life * (0.6 + k), life * (2.2 + k) - life * life * 2.8);
		vec2 d = vec2(x, y) - at;
		drops = max(drops, 1.0 - smoothstep(0.015, 0.05, length(d * vec2(1.0, 0.7))));
	}
	vec3 c = mix(col_lit, col_core, y * 1.6 + drops);
	ALBEDO = c;
	EMISSION = c * glow;
	ALPHA = clamp(crown + drops, 0.0, 1.0) * opacity * near * (1.0 - smoothstep(0.25, 1.0, life)) * soft(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX, 0.06);
}
