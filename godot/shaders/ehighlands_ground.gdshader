// Dedicated Eastern Highlands plateau ground shader (`godot/krator/ehighlands_world.gd`).
// Renders 4 PBR ground layers (`0=puna`, `1=turf`, `2=ignimbrite`, `3=scree` from `ground_layers/ehighlands`)
// blended by elevation, slope, rainfall, temperature, and `e highlands` polygon mask (`inside_mask`).
shader_type spatial;

uniform sampler2DArray gl_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2DArray gl_nr : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_layers = false;
uniform float tile_m[4];

uniform sampler2D eh_height_tex : filter_nearest, repeat_disable;
uniform sampler2D eh_climate_tex : filter_linear, repeat_disable;
uniform bool has_eh_maps = false;
uniform vec2 eh_world_span = vec2(550000.0, 828000.0);
uniform vec2 eh_grid_dims = vec2(276.0, 415.0);

varying vec3 v_world_pos;

float eh_fetch_h(vec2 ij) {
	ivec2 c = clamp(ivec2(ij), ivec2(0), ivec2(eh_grid_dims) - ivec2(1));
	return texelFetch(eh_height_tex, c, 0).r;
}

float eh_sample_h(vec2 grid_p) {
	vec2 f = floor(grid_p);
	vec2 t = clamp(grid_p - f, vec2(0.0), vec2(1.0));
	vec2 s = t * t * (3.0 - 2.0 * t);
	float h00 = eh_fetch_h(f);
	float h10 = eh_fetch_h(f + vec2(1.0, 0.0));
	float h01 = eh_fetch_h(f + vec2(0.0, 1.0));
	float h11 = eh_fetch_h(f + vec2(1.0, 1.0));
	return mix(mix(h00, h10, s.x), mix(h01, h11, s.x), s.y);
}

vec3 eh_layer_albedo(int idx, vec2 xz, float cam_dist) {
	if (!has_layers) {
		return vec3(0.42, 0.36, 0.25);
	}
	float tm = max(tile_m[idx], 0.5);
	vec2 uv_close = xz / tm;
	vec2 uv_macro = vec2(xz.x * 0.8 + xz.y * 0.6, -xz.x * 0.6 + xz.y * 0.8) / (tm * 42.0);
	vec3 c_close = texture(gl_albedo, vec3(uv_close, float(idx))).rgb;
	vec3 c_macro = texture(gl_albedo, vec3(uv_macro, float(idx))).rgb;
	float far_w = smoothstep(80.0, 2200.0, cam_dist);
	return mix(c_close, c_macro, far_w * 0.85);
}

float eh_layer_rough(int idx, vec2 xz, float cam_dist) {
	if (!has_layers) {
		return 0.88;
	}
	float tm = max(tile_m[idx], 0.5);
	vec2 uv_close = xz / tm;
	vec2 uv_macro = vec2(xz.x * 0.8 + xz.y * 0.6, -xz.x * 0.6 + xz.y * 0.8) / (tm * 42.0);
	float r_close = texture(gl_nr, vec3(uv_close, float(idx))).a;
	float r_macro = texture(gl_nr, vec3(uv_macro, float(idx))).a;
	float far_w = smoothstep(80.0, 2200.0, cam_dist);
	return clamp(mix(r_close, r_macro, far_w * 0.85), 0.35, 0.98);
}

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = clamp(v_world_pos.xz / max(eh_world_span, vec2(1.0)), vec2(0.0), vec2(1.0));
	vec3 w_n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	float y = v_world_pos.y;

	if (has_eh_maps) {
		vec2 cell_m = eh_world_span / max(eh_grid_dims - vec2(1.0), vec2(1.0));
		vec2 gp = uv * (eh_grid_dims - vec2(1.0));
		float step_px = 0.45;
		float hx0 = eh_sample_h(gp - vec2(step_px, 0.0));
		float hx1 = eh_sample_h(gp + vec2(step_px, 0.0));
		float hz0 = eh_sample_h(gp - vec2(0.0, step_px));
		float hz1 = eh_sample_h(gp + vec2(0.0, step_px));
		float dx = (hx1 - hx0) / (2.0 * step_px * cell_m.x);
		float dz = (hz1 - hz0) / (2.0 * step_px * cell_m.y);
		w_n = normalize(vec3(-dx, 1.0, -dz));
		NORMAL = normalize((VIEW_MATRIX * vec4(w_n, 0.0)).xyz);
	}

	float slope = clamp(1.0 - w_n.y, 0.0, 1.0);
	vec4 clim = has_eh_maps ? texture(eh_climate_tex, uv) : vec4(0.20, 0.38, 1.0, 0.0);
	float rain_n = clim.r;
	float temp_c = clim.g * 255.0 - 90.0;
	float inside_m = clim.b;
	float water_m = clim.a;

	vec3 cam_pos = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cam_dist = length(v_world_pos - cam_pos);
	float cam_alt = max(0.0, cam_pos.y - y);

	vec3 c_puna = eh_layer_albedo(0, v_world_pos.xz, cam_dist);
	vec3 c_turf = eh_layer_albedo(1, v_world_pos.xz, cam_dist);
	vec3 c_ign = eh_layer_albedo(2, v_world_pos.xz, cam_dist);
	vec3 c_scree = eh_layer_albedo(3, v_world_pos.xz, cam_dist);

	float r_puna = eh_layer_rough(0, v_world_pos.xz, cam_dist);
	float r_turf = eh_layer_rough(1, v_world_pos.xz, cam_dist);
	float r_ign = eh_layer_rough(2, v_world_pos.xz, cam_dist);
	float r_scree = eh_layer_rough(3, v_world_pos.xz, cam_dist);

	// 1. Base highlands steppe (golden ichu puna) vs wet bofedal/cloud-saddle turf
	float wet_turf = clamp(smoothstep(0.18, 0.48, rain_n) * 0.65 + smoothstep(0.02, 0.25, water_m) * 0.85, 0.0, 1.0);
	float cloud_w = smoothstep(2850.0, 1400.0, y) * smoothstep(0.18, 0.40, rain_n);
	vec3 turf_col = mix(c_turf, c_turf * vec3(0.58, 0.72, 0.50), cloud_w);
	vec3 col = mix(c_puna * vec3(1.06, 0.98, 0.84), turf_col, clamp(wet_turf + cloud_w * 0.85, 0.0, 1.0));
	float rough = mix(r_puna, r_turf, clamp(wet_turf + cloud_w, 0.0, 1.0));

	// 2. High volcanic scree above 3,900 m
	float scree_w = smoothstep(3850.0, 4650.0, y) * (1.0 - cloud_w * 0.7);
	col = mix(col, c_scree, scree_w);
	rough = mix(rough, r_scree, scree_w);

	// 3. Exposed ignimbrite / basalt cliff bands on steep slopes & deep gorges
	float cliff_w = smoothstep(0.14, 0.34, slope);
	col = mix(col, c_ign * vec3(0.86, 0.82, 0.78), cliff_w);
	rough = mix(rough, r_ign, cliff_w);

	// 4. Glacial snowpack on high peaks (> 4,800 m or < -7 C) on gentle-moderate faces
	float snow_t = max(smoothstep(4750.0, 5450.0, y), smoothstep(-5.0, -10.5, temp_c) * smoothstep(2600.0, 3800.0, y));
	float snow_w = clamp(snow_t * (1.0 - smoothstep(0.28, 0.55, slope)), 0.0, 0.96);
	col = mix(col, vec3(0.84, 0.88, 0.93), snow_w);
	rough = mix(rough, 0.58, snow_w);

	// 5. Polygon mask: subtly dim/cool outside `e highlands` and trace warm-ochre boundary band at aerial views
	float inside_tone = mix(0.74, 1.0, smoothstep(0.25, 0.75, inside_m));
	col *= inside_tone;
	float aerial_w = smoothstep(14000.0, 32000.0, cam_alt);
	float border_band = smoothstep(0.24, 0.04, abs(inside_m - 0.5)) * aerial_w;
	col = mix(col, vec3(0.86, 0.62, 0.24), border_band * 0.55);

	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = 0.0;
	SPECULAR = 0.32;
}
