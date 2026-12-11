shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_disabled, specular_schlick_ggx;

// 55 C Sulphurous Geothermal Cavern Water Table Shader (`godot/shaders/sulphur_thermal_water.gdshader`)
// C2-quintic Perlin ripples (zero C1 cubic waffle grids!) + milky celadon-gypsum mineral suspension
// + localized warm orange-amber thermal feeder-well underglow (`0` global night glow!).

uniform vec3 shallow_col : source_color = vec3(0.56, 0.66, 0.58);
uniform vec3 deep_col : source_color = vec3(0.20, 0.31, 0.28);
uniform vec3 feeder_glow_col : source_color = vec3(0.98, 0.52, 0.22);
uniform vec3 feeder_well_0 = vec3(-514.03, -69.0, -367.83);
uniform vec3 feeder_well_1 = vec3(-652.0, -69.0, -360.0);
uniform float feeder_glow_radius = 18.0;
uniform float feeder_glow_energy : hint_range(0.0, 1.5) = 0.42;

varying vec3 v_wpos;

float c2_fade(float t) {
	return t * t * t * (t * (t * 6.0 - 15.0) + 10.0);
}

vec2 grad2(vec2 i) {
	vec2 q = mod(i, 4096.0);
	float a = fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453) * 6.2831853;
	return vec2(cos(a), sin(a));
}

float perlin2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = vec2(c2_fade(f.x), c2_fade(f.y));
	float n00 = dot(grad2(i), f);
	float n10 = dot(grad2(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));
	float n01 = dot(grad2(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));
	float n11 = dot(grad2(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));
	return mix(mix(n00, n10, u.x), mix(n01, n11, u.x), u.y);
}

float water_h_rip(vec2 xz, float t) {
	vec2 p = mod(xz, 4096.0);
	float h = 0.55 * perlin2(p * 0.42 + vec2(t * 0.22, -t * 0.17));
	h += 0.30 * perlin2(p * 1.15 + vec2(-t * 0.31, t * 0.26));
	h += 0.15 * perlin2(p * 2.75 + vec2(t * 0.45, t * 0.38));
	return h;
}

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME;
	float e = 0.09;
	float h0 = water_h_rip(v_wpos.xz, t);
	float hx = water_h_rip(v_wpos.xz + vec2(e, 0.0), t);
	float hz = water_h_rip(v_wpos.xz + vec2(0.0, e), t);
	vec3 wn = normalize(vec3(-(hx - h0) * 0.26, 1.0, -(hz - h0) * 0.26));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);

	float mineral_swirl = 0.5 + 0.5 * perlin2(mod(v_wpos.xz, 4096.0) * 0.075 + vec2(t * 0.02));
	float ndotv = clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	float fres = pow(1.0 - ndotv, 4.0);

	float d0 = length(v_wpos.xz - feeder_well_0.xz);
	float d1 = length(v_wpos.xz - feeder_well_1.xz);
	float well_k = max(1.0 - smoothstep(1.5, feeder_glow_radius, d0), 1.0 - smoothstep(1.5, feeder_glow_radius, d1));

	vec3 base_c = mix(deep_col, shallow_col, clamp(0.32 + 0.55 * mineral_swirl + 0.25 * well_k, 0.0, 1.0));
	ALBEDO = mix(base_c, shallow_col * 1.25, fres * 0.38);
	ROUGHNESS = 0.13 + 0.06 * mineral_swirl;
	METALLIC = 0.04;
	SPECULAR = 0.58;
	EMISSION = feeder_glow_col * (well_k * well_k * feeder_glow_energy);
	ALPHA = 0.94;
}
