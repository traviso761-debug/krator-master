// Catch & Bowl regional lakes, river mouths & highland cirque tarns (`krator/catch_bowl.gd` + `krator/catch_bowl_coast.gd`).
//   - Paired with `KCOAST` (`core/coast/30-core-coast.js` twin): samples float16 `cb_coast_tex` via C2 cubic B-spline
//     plus shared sub-kilometre C2 quintic FBM (`380 m`, `115 m`, `28 m`, `7.5 m`) so coastlines are 100% organic and
//     free of 2 km 90-degree corners from 20 km overlooks right down to 1 m walking height!
//   - Bowl Great Salt Lake (~ -1,158 m): hypersaline turquoise-jade & mineral-ochre shoals, deep cobalt-sapphire basin,
//     crystalline white halite swash rim on arid salt shores, and dark wet sediment margin along Mantis's monsoon shore.
//   - Highland Cirque Tarns & Lake Vapora: clear alpine sapphire-emerald water with gentle hydrothermal sheen on Vapora.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_schlick_ggx;

#include "res://shaders/kcolour.gdshaderinc"
#include "res://shaders/lib/breakup.gdshaderinc"

uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform sampler2D cb_climate_tex : filter_linear, repeat_disable;
uniform sampler2D cb_coast_tex : filter_nearest, repeat_disable;
uniform bool has_cb_maps = false;
uniform bool has_coast_tex = false;
uniform vec2 cb_world_span = vec2(1282000.0, 1056000.0);
uniform vec2 cb_grid_dims = vec2(642.0, 529.0);
uniform vec2 cb_coast_dims = vec2(1283.0, 1057.0);
uniform vec3 sun_dir = vec3(0.51, 0.56, 0.65);
uniform vec2 wind_dir = vec2(0.80, -0.60);
// water below this world y takes the Catch Bowl's salt-lake palette (its Great Salt Lake lies under -350 m); a host whose
// low lakes are fresh moves it out of reach (the Xanadu sphere: Lake Erehwon lies near -500 m and read as green brine)
uniform float salt_below_y = -350.0;
// the maps are in the mesh's own frame: a host that draws it shifted (a floating origin: the Xanadu sphere in game mode,
// drawn at -origin) turns this on, and the camera is taken back into that frame by the model's origin; off, the world is it
uniform bool cb_frame_from_model = false;

varying vec3 v_wpos;
varying vec3 v_cam_rel;
varying float v_bed_depth;
varying float v_c_vert;

const mat2 W_R1 = mat2(vec2(0.80, -0.60), vec2(0.60, 0.80));
const mat2 W_R2 = mat2(vec2(0.5547002, 0.8320503), vec2(-0.8320503, 0.5547002));
const mat2 W_R3 = mat2(vec2(-0.28, 0.96), vec2(-0.96, -0.28));

vec3 w_safe_n(vec3 v, vec3 fb) {
	float l2 = dot(v, v);
	return l2 > 1e-8 ? v * inversesqrt(l2) : fb;
}

float w_km_q2(vec2 xz, mat2 rot, float scale_m, float seed) {
	vec2 p = (rot * xz) / max(scale_m, 1e-3);
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	vec2 iw = mod(i, 4096.0);
	vec2 iw1 = mod(i + 1.0, 4096.0);
	float a = km_h(vec3(iw, seed));
	float b = km_h(vec3(iw1.x, iw.y, seed));
	float c = km_h(vec3(iw.x, iw1.y, seed));
	float d = km_h(vec3(iw1, seed));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// Manual 4x4 texelFetch float16 C2 cubic B-spline on `cb_coast_tex` (zero 8-bit GL_LINEAR sub-texel stair-steps!)
vec4 sample_coast_bspline(vec2 wp_xz) {
	vec2 g = clamp(wp_xz / max(cb_world_span, vec2(1.0)), vec2(0.0), vec2(1.0)) * (cb_coast_dims - 1.0);
	vec2 i = floor(g);
	vec2 f = g - i;
	vec2 f2 = f * f;
	vec2 f3 = f2 * f;
	vec4 wx = vec4(
		(1.0 - 3.0 * f.x + 3.0 * f2.x - f3.x) / 6.0,
		(4.0 - 6.0 * f2.x + 3.0 * f3.x) / 6.0,
		(1.0 + 3.0 * f.x + 3.0 * f2.x - 3.0 * f3.x) / 6.0,
		f3.x / 6.0
	);
	vec4 wz = vec4(
		(1.0 - 3.0 * f.y + 3.0 * f2.y - f3.y) / 6.0,
		(4.0 - 6.0 * f2.y + 3.0 * f3.y) / 6.0,
		(1.0 + 3.0 * f.y + 3.0 * f2.y - 3.0 * f3.y) / 6.0,
		f3.y / 6.0
	);
	ivec2 base = ivec2(i) - ivec2(1);
	ivec2 max_c = ivec2(cb_coast_dims) - ivec2(1);
	vec4 sum = vec4(0.0);
	for (int dz = 0; dz < 4; dz++) {
		int zz = clamp(base.y + dz, 0, max_c.y);
		vec4 row = texelFetch(cb_coast_tex, ivec2(clamp(base.x, 0, max_c.x), zz), 0) * wx.x
			+ texelFetch(cb_coast_tex, ivec2(clamp(base.x + 1, 0, max_c.x), zz), 0) * wx.y
			+ texelFetch(cb_coast_tex, ivec2(clamp(base.x + 2, 0, max_c.x), zz), 0) * wx.z
			+ texelFetch(cb_coast_tex, ivec2(clamp(base.x + 3, 0, max_c.x), zz), 0) * wx.w;
		sum += row * wz[dz];
	}
	return sum;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wpos = wp;
	v_cam_rel = wp - CAMERA_POSITION_WORLD;
	v_bed_depth = UV.x;
	v_c_vert = -UV.y;
	// Subtle camera-facing lift proportional to distance prevents far-horizon depth fighting at 20..200 km
	float d_cam = length(v_cam_rel);
	if (d_cam > 25.0) {
		vec3 lift_dir = -v_cam_rel / d_cam;
		float lift_m = clamp((d_cam - 25.0) * 0.00085, 0.0, 4.5);
		VERTEX += (inverse(MODEL_MATRIX) * vec4(lift_dir * lift_m, 0.0)).xyz;
	}
}

float scene_linear_depth(vec2 suv, mat4 inv_proj) {
	float d = texture(depth_tex, suv).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(suv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(suv * 2.0 - 1.0, d);
#endif
	vec4 vp = inv_proj * vec4(ndc, 1.0);
	return -vp.z / max(abs(vp.w), 1e-6);
}

void fragment() {
	float dist = length(v_cam_rel);
	vec2 cam_xz = cb_frame_from_model ? CAMERA_POSITION_WORLD.xz - MODEL_MATRIX[3].xz : CAMERA_POSITION_WORLD.xz;
	vec2 near_org = floor(cam_xz / 8192.0) * 8192.0;
	vec2 np = (cam_xz - near_org) + v_cam_rel.xz;
	vec2 wp_exact = near_org + np;

	float rain_mm = 60.0;
	if (has_cb_maps) {
		vec2 g = clamp(wp_exact / max(cb_world_span, vec2(1.0)), vec2(0.0), vec2(1.0));
		vec2 uv_c = (g * (cb_grid_dims - 1.0) + 0.5) / cb_grid_dims;
		vec4 cm = texture(cb_climate_tex, uv_c);
		rain_mm = cm.r * 2000.0;
	}

	// Evaluate exact KCOAST shoreline contour `c_m` (< 0 inside water, > 0 on land; `water_in = -c_m` metres into lake!)
	float c_m = v_c_vert;
	float rock_w = 0.0;
	float marsh_w = 0.5;
	if (has_coast_tex) {
		vec4 cf = sample_coast_bspline(wp_exact);
		c_m = cf.r;
		rock_w = clamp(cf.b, 0.0, 1.0);
		marsh_w = clamp(cf.a, 0.0, 1.0);
		if (abs(c_m) < 2600.0) {
			float amp = mix(72.0, 26.0, rock_w) * (1.0 + 0.45 * marsh_w);
			float n1 = w_km_q2(wp_exact, W_R1, 380.0, 83.0) - 0.5;
			float n2 = w_km_q2(wp_exact, W_R2, 115.0, 89.0) - 0.5;
			float micro_fade = 1.0 - smoothstep(1200.0, 9500.0, dist);
			float n3 = (w_km_q2(np, W_R3, 28.0, 97.0) - 0.5) * 9.5 * micro_fade;
			float n4 = (w_km_q2(np, W_R1, 7.2, 103.0) - 0.5) * 2.1 * (1.0 - smoothstep(140.0, 850.0, dist));
			c_m += (n1 * 0.72 + n2 * 0.28) * 2.0 * amp + n3 + n4;
		}
	}

	float water_in_m = -c_m;   // > 0 inside water, < 0 on dry shore
	if (water_in_m <= -0.15) {
		discard;
	}

	// Optical water thickness against opaque shaped coastal terrain
	float z_scene = scene_linear_depth(SCREEN_UV, INV_PROJECTION_MATRIX);
	float z_frag = -VERTEX.z;
	float dz = max(0.0, z_scene - z_frag);
	float shore_slope_est = mix(mix(0.032, 0.014, marsh_w), 0.22, rock_w);
	float coast_depth = max(0.0, water_in_m * shore_slope_est);
	float eff_depth = max(max(v_bed_depth, 0.0) * 0.55 + dz * 0.30, coast_depth * 0.85);

	// Sub-metre anti-aliased swash edge: crisp from 20 km yet silky smooth at 1 m AGL!
	float aa_m = clamp(dist * 0.0022, 0.35, 38.0);
	float alpha_shore = smoothstep(-0.10, aa_m, water_in_m) * smoothstep(0.02, clamp(aa_m * 0.35, 0.22, 3.5), dz + coast_depth + 0.15);
	if (alpha_shore <= 0.004) {
		discard;
	}

	bool is_hypersaline = v_wpos.y < salt_below_y;
	float wet_monsoon = smoothstep(760.0, 1180.0, rain_mm);
	float deep_t = clamp(eff_depth / (is_hypersaline ? 135.0 : 48.0), 0.0, 1.0);
	float shoal_t = clamp(eff_depth / (is_hypersaline ? 18.0 : 9.5), 0.0, 1.0);

	vec3 c_srgb;
	if (is_hypersaline) {
		// Bowl Great Salt Lake: crystalline halite collar -> vivid turquoise-jade & rose-amber brine -> deep cobalt-sapphire
		vec3 c_rim    = mix(vec3(0.91, 0.90, 0.86), vec3(0.24, 0.35, 0.25), wet_monsoon);
		vec3 c_shall  = mix(vec3(0.22, 0.67, 0.66), vec3(0.14, 0.46, 0.40), wet_monsoon * 0.75);
		vec3 c_mid    = vec3(0.07, 0.41, 0.55);
		vec3 c_deep   = vec3(0.025, 0.17, 0.35);
		float swirl = w_km_q2(wp_exact, W_R1, 2400.0, 31.0) * 0.65 + w_km_q2(wp_exact, W_R2, 680.0, 43.0) * 0.35;
		c_shall = mix(c_shall, vec3(0.58, 0.54, 0.44), smoothstep(0.56, 0.86, swirl) * (1.0 - wet_monsoon) * 0.42);
		c_srgb = mix(c_shall, c_mid, shoal_t);
		c_srgb = mix(c_srgb, c_deep, deep_t);
		float salt_swash = (1.0 - smoothstep(0.5, mix(52.0, 14.0, rock_w), water_in_m));
		c_srgb = mix(c_srgb, c_rim, salt_swash * mix(0.84, 0.38, wet_monsoon));
	} else {
		// Highland glacial cirque tarns (Godsgate Tarns ~4,188 m) & geothermal Lake Vapora (+1,910 m)
		bool is_vapora = (v_wpos.y > 1750.0 && v_wpos.y < 2150.0 && wp_exact.x > 880000.0);
		vec3 c_rim   = is_vapora ? vec3(0.32, 0.64, 0.62) : vec3(0.20, 0.55, 0.62);
		vec3 c_shoal = is_vapora ? vec3(0.11, 0.46, 0.52) : vec3(0.08, 0.38, 0.54);
		vec3 c_deep  = vec3(0.03, 0.16, 0.34);
		c_srgb = mix(c_rim, c_shoal, shoal_t);
		c_srgb = mix(c_srgb, c_deep, deep_t);
	}

	// Multi-scale wind wavelets + gentle shore swash ripples (evaluated on sub-mm `np`)
	float wave_near = 1.0 - smoothstep(500.0, 18000.0, dist);
	vec3 wn = vec3(0.0, 1.0, 0.0);
	if (wave_near > 0.005) {
		float t_w = TIME * 0.42;
		vec2 w = w_safe_n(vec3(wind_dir.x, 0.0, wind_dir.y), vec3(0.8, 0.0, -0.6)).xz;
		vec2 p1 = (W_R1 * np) / 16.0 + w * t_w;
		vec2 p2 = (W_R2 * np) / 48.0 - w * (t_w * 0.58);
		float wx = (km_n(vec3(p1 + vec2(0.35, 0.0), 11.0)) - km_n(vec3(p1 - vec2(0.35, 0.0), 11.0))) * 0.55
			+ (km_n(vec3(p2 + vec2(0.35, 0.0), 23.0)) - km_n(vec3(p2 - vec2(0.35, 0.0), 23.0))) * 0.35;
		float wz = (km_n(vec3(p1 + vec2(0.0, 0.35), 11.0)) - km_n(vec3(p1 - vec2(0.0, 0.35), 11.0))) * 0.55
			+ (km_n(vec3(p2 + vec2(0.0, 0.35), 23.0)) - km_n(vec3(p2 - vec2(0.0, 0.35), 23.0))) * 0.35;
		wn = w_safe_n(vec3(-wx * 0.20 * wave_near, 1.0, -wz * 0.20 * wave_near), vec3(0.0, 1.0, 0.0));
	}

	vec3 V_world = w_safe_n(-v_cam_rel, vec3(0.0, 1.0, 0.0));
	float ndv = clamp(dot(wn, V_world), 0.0, 1.0);
	float om = 1.0 - ndv;
	float om2 = om * om;
	float fresnel = 0.04 + 0.96 * (om2 * om2 * om);

	vec3 col = k_s2l(max(c_srgb, vec3(0.0)));
	vec3 sky_tint = k_s2l(is_hypersaline ? vec3(0.54, 0.68, 0.78) : vec3(0.46, 0.62, 0.76));
	col = mix(col, sky_tint, clamp(fresnel * 0.60, 0.0, 0.66));

	// Firefly-clamped solar specular glint path across the brine
	vec3 L_world = w_safe_n(sun_dir, vec3(0.0, 1.0, 0.0));
	vec3 H_world = w_safe_n(L_world + V_world, vec3(0.0, 1.0, 0.0));
	float sun_up = smoothstep(0.02, 0.18, L_world.y);
	float ndh = clamp(dot(wn, H_world), 0.0, 1.0);
	float spec_glint = clamp(pow(max(ndh, 1e-4), 140.0) * 1.15 * sun_up, 0.0, 1.8);
	col = clamp(col + vec3(1.0, 0.93, 0.80) * spec_glint, vec3(0.0), vec3(4.0));

	ALBEDO = k_albedo(col);
	NORMAL = w_safe_n((VIEW_MATRIX * vec4(wn, 0.0)).xyz, vec3(0.0, 0.0, 1.0));
	ROUGHNESS = is_hypersaline ? 0.10 : 0.08;
	METALLIC = 0.06;
	SPECULAR = 0.68;
	ALPHA = clamp(alpha_shore * mix(0.84, 0.98, max(shoal_t, fresnel)), 0.0, 0.99);
}
