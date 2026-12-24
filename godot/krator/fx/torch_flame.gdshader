// Lightweight animated billboard fire shader for MultiMeshInstance3D wall torches and sconces.
// Uses exact integer-hash 2D value noise (no fract(sin(...)) seams), cylindrical Y-axis billboarding,
// per-instance phase variation from INSTANCE_ID, blackbody thermal gradient tuned for AgX, and zero fog.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform float emission_strength : hint_range(0.5, 6.0) = 2.4;
uniform float speed : hint_range(0.5, 8.0) = 3.2;
uniform float sway_amount : hint_range(0.0, 0.25) = 0.08;
uniform vec3 color_core = vec3(1.0, 0.94, 0.65);
uniform vec3 color_mid = vec3(1.0, 0.48, 0.05);
uniform vec3 color_outer = vec3(0.72, 0.07, 0.01);

varying float v_phase;

void vertex() {
	v_phase = float(INSTANCE_ID) * 1.6180339;
	// Slight animated draft sway weighted toward the flame tip (UV.y = 0 at top of QuadMesh).
	float tip = clamp(1.0 - UV.y, 0.0, 1.0);
	float sway = sin(TIME * 4.7 + v_phase * 2.3) * 0.65 + sin(TIME * 9.1 + v_phase) * 0.35;
	vec3 lv = VERTEX;
	lv.x += sway * sway_amount * tip * tip;

	// Cylindrical Y-axis billboard preserving upright height & scale from MODEL_MATRIX.
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	float sz = length(MODEL_MATRIX[2].xyz);
	vec3 right_view = vec3(1.0, 0.0, 0.0) * sx;
	vec3 up_view = vec3(0.0, 1.0, 0.0) * sy;
	vec3 fwd_view = vec3(0.0, 0.0, 1.0) * sz;
	vec3 origin_view = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	POSITION = PROJECTION_MATRIX * vec4(origin_view + right_view * lv.x + up_view * lv.y + fwd_view * lv.z, 1.0);
}

float hash2i(vec2 p) {
	ivec2 ip = ivec2(floor(p));
	uint h = uint(ip.x * 73856093) ^ uint(ip.y * 19349663);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash2i(i);
	float b = hash2i(i + vec2(1.0, 0.0));
	float c = hash2i(i + vec2(0.0, 1.0));
	float d = hash2i(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.55;
	for (int i = 0; i < 3; i++) {
		v += amp * vnoise(p);
		p = p * 2.13 + vec2(17.1, 31.7);
		amp *= 0.48;
	}
	return v;
}

void fragment() {
	// y = 0 at wick/base, y = 1 at tip; x centered at 0 in [-1, 1].
	float y = clamp(1.0 - UV.y, 0.0, 1.0);
	float x = (UV.x - 0.5) * 2.0;

	float t = TIME * speed + v_phase * 5.0;
	float n1 = fbm(vec2(x * 2.2 + v_phase * 3.1, y * 2.8 - t));
	float n2 = fbm(vec2(x * 4.1 - v_phase * 1.7, y * 5.2 - t * 1.55));
	float turb = (n1 * 0.65 + n2 * 0.35) - 0.5;

	// Tapered teardrop width envelope: fuller near base, flickering tongues tapering sharply to tip.
	float base_bulge = sin(pow(y, 0.52) * 3.14159265);
	float taper = mix(0.62, 0.06, smoothstep(0.18, 0.96, y)) * mix(0.75, 1.0, smoothstep(0.0, 0.14, y));
	float x_warp = x + turb * mix(0.28, 0.95, y);
	float d = abs(x_warp) / max(taper * (0.65 + 0.55 * base_bulge), 0.02);

	// Licking side tongues & eroded top wisps.
	float flame_shape = 1.0 - smoothstep(0.22, 1.0, d + y * 0.42 - n1 * 0.52);
	float base_fade = smoothstep(0.0, 0.08, y);
	float top_fade = 1.0 - smoothstep(0.72, 1.0, y - n2 * 0.16);
	float density = clamp(flame_shape * base_fade * top_fade * 1.45, 0.0, 1.0);

	// Detached rising ember sparks near upper tip.
	float spark_n = vnoise(vec2(x * 7.5 + v_phase * 4.0, y * 9.0 - t * 2.3));
	float sparks = smoothstep(0.86, 0.96, spark_n) * smoothstep(0.45, 0.85, y) * (1.0 - smoothstep(0.88, 1.0, y)) * (1.0 - smoothstep(0.35, 0.88, abs(x)));

	float heat = clamp(density * (1.15 - y * 0.72) + n2 * 0.18 * density, 0.0, 1.0);
	vec3 col = mix(color_outer, color_mid, smoothstep(0.16, 0.58, heat));
	col = mix(col, color_core, smoothstep(0.58, 0.92, heat));
	col = mix(col, color_core * 1.15, sparks * 0.85);

	float alpha = clamp(max(density, sparks * 0.9), 0.0, 1.0);
	if (alpha < 0.02) {
		discard;
	}
	ALBEDO = col * emission_strength;
	EMISSION = ALBEDO;
	ALPHA = alpha;
	FOG = vec4(0.0);
}
