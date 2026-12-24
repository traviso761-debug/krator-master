// A raymarched volume fire on one camera-facing quad: camp fires, braziers, burning wrecks, a wildfire's tongues up
// close. KRayFire (spatial_fire.gd) builds the quad, the 3D noise and the light.
// Adapted from "Spatial Fire Raymarched v2.0" by Dari0us, CC0 1.0
// (https://godotshaders.com/shader/spatial-fire-raymarched/, https://github.com/Dari0us/Godot-Spatial-Fire-Raymarched).
// Krator's changes: the jittered path now takes the step size it counts its steps by (the original redeclared
// `step_size` inside an if block, so the extra grazing-angle steps marched past the box's far side and were wasted);
// the camera from INV_VIEW_MATRIX; the billboard ignores the node's turn (the box is in world axes, so a turned node
// had turned its window off the box); `intensity` (0..1) for catching and dying; the two march loops folded into one,
// capped at 24 steps as the uniform's hint says. Size the fire with fire_width/fire_height (KRayFire.size), not the
// node's scale: the volume is in world metres. Unchanged otherwise.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_opaque;

group_uniforms quality_and_performance;
uniform int raymarch_steps : hint_range(2, 24) = 6;
uniform bool sample_jitter = true;
/// Disables jittering and the grazing-angle extra steps, for a faster march.
uniform bool potato_mode = false;

group_uniforms general_parameters;
uniform sampler3D sample_noise : repeat_enable, filter_linear;
uniform bool billboard = true;
uniform float billboard_z_offset = 0.675;
uniform sampler2D depth_texture : hint_depth_texture;
uniform float proximity_fade_distance = 0.375;
uniform float time_scale = 0.027;
uniform float noise_scale = 0.45;
uniform float noise_threshold = 0.43;

group_uniforms shape_composition;
uniform float fire_height = 2.45;
uniform float fire_width = 2.25;
uniform vec3 box_center = vec3(0.0, 0.0, 0.0);
uniform vec3 box_rotation = vec3(0.0);
uniform float taper_factor = 0.425;
uniform float wobble_strength = 2.0;
uniform float wobble_speed = 6.0;
uniform float wobble_noise_frequency : hint_range(0.1, 10.0) = 0.125;
uniform float sharpness_cutoff : hint_range(0.0, 20.0) = 4.5;

group_uniforms visual_composition;
// (the page's 12.5 and 16 blow out to white under Krator's AgX tonemap; tuned down here)
uniform float emission_strength = 2.6;
uniform float core_glow_multiplier : hint_range(0.0, 20.0) = 4.0;
uniform vec3 color_core = vec3(1.0, 0.9, 0.5);
uniform vec3 color_mid = vec3(1.0, 0.625, 0.0);
uniform vec3 color_outer = vec3(0.8, 0.01, 0.0);
uniform vec3 color_smoke = vec3(-0.067, -0.067, -0.067);
// 0 = out, 1 = full: scales the density (a fire catching or dying down).
uniform float intensity : hint_range(0.0, 1.0) = 1.0;

group_uniforms experimental;
uniform float jitter_multiplier : hint_range(0.0, 20.0) = 1.0;

varying vec3 world_position;
varying vec3 world_camera;

vec3 get_box_center(vec3 npw) {
	vec3 offset = vec3(0.0, fire_height * 0.5, 0.0);
	return box_center + npw + offset;
}

float get_animated_time() {
	return -TIME * time_scale;
}

mat3 rotation_matrix(vec3 angles) {
	float cx = cos(angles.x), sx = sin(angles.x);
	float cy = cos(angles.y), sy = sin(angles.y);
	float cz = cos(angles.z), sz = sin(angles.z);
	vec3 row0 = vec3(cy * cz, -cy * sz, sy);
	vec3 row1 = vec3(cx * sz + sx * sy * cz, cx * cz - sx * sy * sz, -sx * cy);
	vec3 row2 = vec3(sx * sz - cx * sy * cz, sx * cz + cx * sy * sz, cx * cy);
	return mat3(row0, row1, row2);
}

float get_noise_value(vec3 p_coord, float scale_factor, float time_offset_z) {
	vec3 tex_coords = p_coord * scale_factor + vec3(0.0, time_offset_z, 0.0);
	return texture(sample_noise, fract(tex_coords)).r;
}

float sdf_box(vec3 p, vec3 b) {
	vec3 q = abs(p) - b;
	return length(max(vec3(0.0), q)) + min(0.0, max(q.x, max(q.y, q.z)));
}

vec3 get_per_sample_wobble(vec3 p, float strength, float noise_freq, float speed) {
	float time_val = get_animated_time();
	float wx = get_noise_value(p + vec3(100.0, 0.0, 0.0), noise_freq, time_val * speed);
	float wy = get_noise_value(p + vec3(0.0, 200.0, 0.0), noise_freq, time_val * speed * 1.2);
	float wz = get_noise_value(p + vec3(0.0, 0.0, 300.0), noise_freq, time_val * speed * 0.8);
	return vec3(wx - 0.5, wy - 0.5, wz - 0.5) * strength;
}

float fire_sdf(vec3 p, vec3 npw) {
	vec3 local_p = p - get_box_center(npw);
	local_p = transpose(rotation_matrix(box_rotation)) * local_p;
	vec3 box_size = vec3(fire_width, fire_height, fire_width);
	float normalized_height = (local_p.y + box_size.y * 0.5) / box_size.y;
	float current_taper = max(0.01, 1.0 - normalized_height * taper_factor);
	vec3 tapered_local_p = local_p;
	tapered_local_p.xz /= current_taper;
	vec3 wob = get_per_sample_wobble(local_p, wobble_strength, wobble_noise_frequency, wobble_speed);
	float dist = sdf_box(tapered_local_p, box_size * 0.5);
	float distortion = get_noise_value(local_p + wob, noise_scale * 0.5, get_animated_time() * 20.0) * 0.3;
	return dist + distortion;
}

void vertex() {
	if (billboard) {
		mat3 cam_rotation = mat3(MAIN_CAM_INV_VIEW_MATRIX[0].xyz, MAIN_CAM_INV_VIEW_MATRIX[1].xyz, MAIN_CAM_INV_VIEW_MATRIX[2].xyz);
		// (the quad keeps the node's scale but not its turn: the volume is the box, the quad only a window onto it)
		mat3 inv_model_rot = transpose(mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz)));
		VERTEX = inv_model_rot * (cam_rotation * VERTEX);
		NORMAL = inv_model_rot * (cam_rotation * NORMAL);
		float post_offset = CAMERA_DIRECTION_WORLD.y + billboard_z_offset;
		VERTEX += inv_model_rot * MAIN_CAM_INV_VIEW_MATRIX[2].xyz * post_offset;
	}
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_camera = INV_VIEW_MATRIX[3].xyz;
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.3, 0.7));
	p = p * dot(p, p.yzx + 19.19);
	return fract((p.x + p.y) * p.z);
}

// one sample of the volume: rgb the colour, a the density
vec4 fire_sample(vec3 pos, vec3 box_size, vec3 node_p) {
	vec3 ctr = get_box_center(node_p);
	mat3 rinv = transpose(rotation_matrix(box_rotation));
	float sdf_dist = fire_sdf(pos, node_p);
	vec3 wob = get_per_sample_wobble(pos, wobble_strength * 0.7, wobble_noise_frequency * 1.1, wobble_speed * 0.9);
	float nv = get_noise_value(pos + wob, noise_scale * 0.7, get_animated_time() * 30.0);
	vec3 local_fire_pos = rinv * (pos - ctr);
	float density = 0.0;
	if (sdf_dist < 0.0) {
		float noise_shaping = 1.0 - smoothstep(noise_threshold * 0.8, noise_threshold * 1.2, nv);
		density = clamp(smoothstep(0.0, sharpness_cutoff, -sdf_dist * 0.5 + noise_shaping), 0.0, 1.0);
		float height_alpha = pow(smoothstep(0.5, 1.0, (local_fire_pos.y + box_size.y * 0.5) / box_size.y), 0.333);
		density *= (1.0 - height_alpha);
		density *= smoothstep(0.7, 0.0, length(local_fire_pos.xz) / (box_size.x * 0.5));
	}
	density *= intensity;
	vec3 c = mix(color_outer, color_mid, nv);
	c = mix(c, color_core, smoothstep(0.7, 1.0, density * core_glow_multiplier));
	float height_factor = (local_fire_pos.y + box_size.y * 0.5) / box_size.y;
	c = mix(c, color_smoke, smoothstep(0.6, 1.0, height_factor * (1.0 - density)));
	return vec4(c, density);
}

void fragment() {
	if (noise_threshold <= 0.001 || intensity <= 0.001) {
		discard;
	}
	vec3 ray_origin = world_camera;
	vec3 ray_direction = normalize(world_position - world_camera);
	vec3 fire_world_center = get_box_center(NODE_POSITION_WORLD);
	vec3 box_size = vec3(fire_width, fire_height, fire_width);
	float max_dim = max(box_size.x, max(box_size.y, box_size.z));
	vec3 half_ext = vec3(max_dim);
	vec3 box_min_world = fire_world_center - half_ext * 0.5;
	vec3 box_max_world = fire_world_center + half_ext * 0.5;
	float t_enter = 0.0;
	float t_exit = length(fire_world_center - ray_origin) + length(half_ext);
	vec3 inv_rd = 1.0 / ray_direction;
	vec3 t0 = (box_min_world - ray_origin) * inv_rd;
	vec3 t1 = (box_max_world - ray_origin) * inv_rd;
	vec3 ts = min(t0, t1);
	vec3 tl = max(t0, t1);
	t_enter = max(t_enter, max(ts.x, max(ts.y, ts.z)));
	t_exit = min(t_exit, min(tl.x, min(tl.y, tl.z)));
	if (t_enter >= t_exit) {
		discard;
	}
	t_enter = max(0.0, t_enter);
	float total_distance = t_enter;
	float march_range = t_exit - t_enter;
	if (march_range <= 0.0001) {
		discard;
	}
	bool potato = (raymarch_steps < 4 && !sample_jitter) || potato_mode;
	int steps = raymarch_steps;
	if (!potato) {
		// grazing rays cross more of the box: up to 2.5x the steps
		float angle_factor = clamp(1.0 - abs(ray_direction.y), 0.0, 1.0);
		steps = clamp(int(float(raymarch_steps) * mix(1.0, 2.5, angle_factor)), raymarch_steps, 24);
	}
	float step_size = march_range / float(steps);
	vec3 final_color = vec3(0.0);
	float current_alpha = 0.0;
	for (int i = 0; i < 24; i++) {
		if (i >= steps || total_distance >= t_exit) {
			break;
		}
		vec3 pos = ray_origin + ray_direction * total_distance;
		if (!potato && sample_jitter) {
			vec3 hash_input = pos * 1.25 + ray_direction * 33.333 + vec3(TIME * 33.333);
			float jitter = (hash(hash_input) - 0.5) * step_size;
			float jitter_scale = clamp(pow(float(raymarch_steps), 0.125), 0.75, 1.5);
			pos += ray_direction * (jitter / jitter_scale * jitter_multiplier);
		}
		vec4 s = fire_sample(pos, box_size, NODE_POSITION_WORLD);
		float alpha_step = 1.0 - exp(-s.a * step_size * 25.0);
		final_color += s.rgb * alpha_step * (1.0 - current_alpha);
		current_alpha += alpha_step * (1.0 - current_alpha);
		if (current_alpha > 0.99) {
			break;
		}
		total_distance += step_size;
	}
	ALPHA = clamp(current_alpha, 0.0, 1.0);
	float d = textureLod(depth_texture, SCREEN_UV, 0.0).r;
	vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	vp.xyz /= vp.w;
	ALPHA *= clamp(1.0 - smoothstep(vp.z + proximity_fade_distance, vp.z, VERTEX.z), 0.0, 1.0);
	ALBEDO = final_color * emission_strength;
	EMISSION = ALBEDO;
}
