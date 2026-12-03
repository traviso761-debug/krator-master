// Longsong Monastery — Cataclysm Cham Ritual Brazier Flame & Ember Shader (Acts I–V).
// Parameterized by `act_color` so `ov_monastery_cham.gd` can shift the sacred lotus fire
// through the five acts of the Cataclysm masked dance while retaining a white-hot core
// and smoldering juniper-resin embers at the bowl base.
// Mesh contract: UV.x = [0..1] around circumference/ribbon, UV.y = 0.0 at ember bed -> 1.0 at flame tip.
shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix, shadows_disabled;

#include "res://shaders/kcolour.gdshaderinc"

uniform vec3 act_color = vec3(1.0, 0.52, 0.12);
uniform vec3 ember_color = vec3(0.92, 0.24, 0.05);
uniform float flame_intensity : hint_range(0.2, 8.0) = 2.65;
uniform float flame_speed : hint_range(0.1, 4.0) = 1.35;
uniform float sway_amp : hint_range(0.0, 0.5) = 0.085;
uniform float opacity : hint_range(0.0, 1.0) = 0.92;

float ls_hash(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float ls_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = ls_hash(i);
	float b = ls_hash(i + vec2(1.0, 0.0));
	float c = ls_hash(i + vec2(0.0, 1.0));
	float d = ls_hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float ls_fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.52;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += amp * ls_noise(p);
		p = rot * p * 2.07 + vec2(11.3, 7.1);
		amp *= 0.50;
	}
	return v;
}

void vertex() {
	// Zero displacement at UV.y = 0 so the flame base stays seated inside the bronze lotus bowl
	float h = clamp(UV.y, 0.0, 1.0);
	float env = smoothstep(0.0, 0.22, h) * (0.45 + 0.75 * h);
	float t = TIME * flame_speed;
	float az = UV.x * 6.2831853;
	float sway_x = sin(t * 2.7 - h * 5.2 + cos(az) * 1.4) + 0.45 * cos(t * 4.3 - h * 8.5 + az);
	float sway_z = cos(t * 2.3 - h * 4.8 + sin(az) * 1.4) + 0.45 * sin(t * 3.9 - h * 7.9 - az);
	float lick = (sin(t * 6.1 - h * 9.5 + az * 3.0) * 0.5 + 0.5) * sway_amp * 0.45 * env;
	VERTEX.xz += vec2(sway_x, sway_z) * sway_amp * env;
	VERTEX += NORMAL * lick;
}

void fragment() {
	float h = clamp(UV.y, 0.0, 1.0);
	float t = TIME * flame_speed;

	// Periodic angular coordinate so cylindrical shells have zero UV seam at UV.x = 0/1
	float az = UV.x * 6.2831853;
	vec2 ring_uv = vec2(cos(az), sin(az));

	vec2 q1 = vec2(ring_uv.x * 1.8 + ring_uv.y * 1.2, h * 3.2 - t * 1.45);
	vec2 q2 = vec2(ring_uv.y * 3.1 - ring_uv.x * 2.4, h * 6.0 - t * 2.35);
	float n1 = ls_fbm(q1);
	float n2 = ls_fbm(q2 + vec2(n1 * 1.35, -t * 0.55));
	float turb = 0.58 * n1 + 0.42 * n2;

	// Eight lotus-petal flame tongues around the brazier rim
	float crown = 0.5 + 0.5 * cos(az * 8.0 + (n1 - 0.5) * 2.4 - t * 0.8);
	float height_budget = mix(0.68, 1.02, 0.55 * turb + 0.45 * crown);
	float tongue_mask = smoothstep(height_budget, height_budget - 0.34, h);
	float base_hold = smoothstep(0.0, 0.07, h);

	// Rising incandescent sparks in upper flame column
	vec2 spark_cell = vec2(UV.x * 22.0 + sin(h * 6.0 + t) * 0.6, h * 16.0 - t * 3.8);
	float spark_raw = ls_noise(spark_cell);
	float sparks = smoothstep(0.86, 0.97, spark_raw) * smoothstep(0.18, 0.55, h) * smoothstep(0.98, 0.50, h);

	vec3 vn = normalize(NORMAL);
	if (!FRONT_FACING) {
		vn = -vn;
	}
	NORMAL = vn;
	float ndv = clamp(abs(dot(vn, VIEW)), 0.0, 1.0);
	float edge_soft = mix(0.42, 1.0, pow(ndv, 0.65));

	float core_heat = clamp((1.0 - h * 0.82) * (0.45 + 0.75 * turb) * tongue_mask, 0.0, 1.0);
	vec3 act_lin = max(act_color, vec3(0.02));
	vec3 hot_heart = mix(act_lin * 1.65 + vec3(0.55, 0.48, 0.36), vec3(1.0, 0.97, 0.88), smoothstep(0.55, 0.95, core_heat));
	vec3 mid_flame = mix(ember_color, act_lin, smoothstep(0.06, 0.42, core_heat + 0.22 * (1.0 - h)));
	vec3 flame_rgb = mix(mid_flame, hot_heart, smoothstep(0.44, 0.88, core_heat));
	flame_rgb += (act_lin + vec3(0.45, 0.35, 0.20)) * sparks * 1.8;

	// Glowing ember-bed rim right at the bowl base (h < 0.14)
	float ember_bed = smoothstep(0.18, 0.0, h) * (0.55 + 0.45 * sin(t * 3.1 + n2 * 6.28));
	flame_rgb = mix(flame_rgb, mix(ember_color, act_lin, 0.45) * 1.35, ember_bed * 0.65);

	float alpha = clamp((tongue_mask * base_hold * (0.42 + 0.72 * turb) * edge_soft + sparks * 0.75 + ember_bed * 0.55) * opacity, 0.0, 0.98);

	ALBEDO = k_albedo(flame_rgb * 0.35);
	EMISSION = k_albedo(flame_rgb * flame_intensity * (0.65 + 0.55 * core_heat + 0.45 * sparks));
	ROUGHNESS = 0.85;
	METALLIC = 0.0;
	SPECULAR = 0.05;
	ALPHA = alpha;
}
