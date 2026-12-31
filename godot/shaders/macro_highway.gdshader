// Open-world 3-tier modern highway & Ex-Ancient surface road shader (`godot/shaders/macro_highway.gdshader`).
// UV.x spans [-1.44, +1.44] across the cross-section ([-0.82, +0.82] crowned carriageway, 0.82..0.98 kerb/verge,
// 0.98..1.44 feathered embankment shoulder); UV.y is cumulative arc distance along the road.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

#include "res://shaders/kcolour.gdshaderinc"

uniform vec3 road_colour = vec3(0.49, 0.45, 0.38);
uniform vec3 kerb_colour = vec3(0.57, 0.54, 0.48);
uniform vec3 shoulder_colour = vec3(0.37, 0.33, 0.27);
uniform float roughness_val = 0.78;
uniform float stone_courses = 1.0; // 1.0 = dressed stone paving & masonry kerbs (Tier 1), 2.0 = Ancient slabs, 0.0 = gravel/track

float mh_hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float mh_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(mh_hash(i), mh_hash(i + vec2(1.0, 0.0)), f.x),
		mix(mh_hash(i + vec2(0.0, 1.0)), mh_hash(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

void fragment() {
	float ax = abs(UV.x);
	float grit = mh_noise(vec2(UV.x * 7.0, UV.y * 2.2)) * 0.62 + mh_noise(vec2(UV.x * 22.0, UV.y * 7.5)) * 0.38;
	float rut = exp(-pow((ax - 0.38) / 0.16, 2.0));
	float kerb_band = smoothstep(0.76, 0.82, ax) * (1.0 - smoothstep(0.96, 1.03, ax));
	float sh = smoothstep(0.96, 1.40, ax);

	vec3 base = mix(road_colour, shoulder_colour, sh);
	float rough = clamp(roughness_val + 0.08 * sh - 0.06 * rut, 0.48, 0.98);

	if (stone_courses > 0.5) {
		// Staggered ashlar / basalt paving blocks on carriageway + longitudinal kerb blocks
		float row_freq = (stone_courses > 1.5) ? 1.8 : 4.2;
		float col_freq = (stone_courses > 1.5) ? 3.2 : 7.5;
		float row_id = floor(UV.y * row_freq);
		float stag = mod(row_id, 2.0) * 0.5;
		vec2 cell_uv = vec2(UV.x * col_freq + stag, UV.y * row_freq);
		vec2 cid = floor(cell_uv);
		vec2 cf = fract(cell_uv);
		float joint = (1.0 - smoothstep(0.0, 0.085, min(min(cf.x, 1.0 - cf.x), min(cf.y, 1.0 - cf.y))));
		float block_var = (mh_hash(cid) - 0.5) * 0.16;

		float k_joint = 1.0 - smoothstep(0.0, 0.07, min(fract(UV.y * 2.4), 1.0 - fract(UV.y * 2.4)));
		float k_var = (mh_hash(vec2(floor(UV.y * 2.4), sign(UV.x))) - 0.5) * 0.12;

		vec3 paved = road_colour * (1.0 + block_var) * (1.0 - 0.24 * joint);
		vec3 kerb = kerb_colour * (1.0 + k_var) * (1.0 - 0.26 * k_joint);
		vec3 core = mix(paved, kerb, kerb_band);
		base = mix(core, shoulder_colour, sh);
		rough = clamp(rough - 0.05 * kerb_band + 0.12 * joint * (1.0 - sh), 0.45, 0.98);
	}

	base *= 0.91 + 0.17 * grit - 0.06 * rut * (1.0 - sh);
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	ALBEDO = k_albedo(base);
	ROUGHNESS = rough;
	METALLIC = 0.0;
	ALPHA = 1.0 - smoothstep(1.06, 1.44, ax);
}
