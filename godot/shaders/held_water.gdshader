// Refractive crystal-clear held water shader for Longsong's Room of Slow Water (and held water features).
// Renders sculpted 3D teardrops, splash crowns, and concentric ripple surfaces with screen-space refraction,
// Schlick Fresnel grazing reflections, sharp dual specular glints, and subtle relic time-field shimmer.
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, specular_schlick_ggx;

uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec3 shallow_tint = vec3(0.76, 0.93, 0.98);
uniform vec3 deep_tint = vec3(0.10, 0.34, 0.44);
uniform float refraction_strength = 0.055;
uniform float roughness_val = 0.025;
uniform float time_scale = 0.14;

varying vec3 v_world_pos;
varying vec3 v_world_nrm;
varying vec2 v_rip_uv;

void vertex() {
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_world_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_rip_uv = UV;
}

void fragment() {
	// Ultra-subtle micro-shimmer in the relic's slowed-time field (1e-4 .. slow pulse)
	float t = TIME * time_scale;
	vec3 wn = normalize(v_world_nrm);
	// Exact per-pixel analytic concentric ripple normal refinement on the horizontal basin surface (UV encoded as 100 + local xz)
	if (v_rip_uv.x > 50.0) {
		vec2 d_xz = v_rip_uv - vec2(100.0);
		float r2 = length(d_xz);
		if (r2 > 1e-4) {
			float env = exp(-r2 * 1.45);
			float dhdr = env * (
				-0.015 * 17.5 * sin(r2 * 17.5 - t * 1.35)
				- 0.0036 * 35.0 * sin(r2 * 35.0 - t * 2.10)
				- 1.45 * (0.015 * cos(r2 * 17.5 - t * 1.35) + 0.0036 * cos(r2 * 35.0 - t * 2.10))
			);
			vec2 dir = d_xz / r2;
			wn = normalize(vec3(-dhdr * dir.x, 1.0, -dhdr * dir.y));
		} else {
			wn = vec3(0.0, 1.0, 0.0);
		}
	}
	vec2 micro = vec2(
		sin(v_world_pos.y * 38.0 + v_world_pos.x * 19.0 + t * 2.1),
		cos(v_world_pos.y * 34.0 + v_world_pos.z * 21.0 - t * 1.7)
	) * 0.016;
	wn = normalize(wn + vec3(micro.x, 0.0, micro.y));
	vec3 vn = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	NORMAL = vn;

	float ndv = clamp(dot(vn, VIEW), 0.0, 1.0);
	// Schlick Fresnel for water IOR 1.333 (F0 = 0.02)
	float fresnel = 0.02 + 0.98 * pow(1.0 - ndv, 5.0);

	// Curvature / thickness proxy: grazing edges of droplets refract more strongly and catch caustic rim light
	float edge = 1.0 - ndv;
	vec2 refr_ofs = vn.xy * refraction_strength * (0.45 + 0.85 * edge);
	vec2 refr_uv = clamp(SCREEN_UV + refr_ofs, vec2(0.002), vec2(0.998));

	// Depth check so foreground geometry in front of the droplet never bleeds into refraction
	float raw_d = texture(depth_tex, refr_uv).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(refr_uv * 2.0 - 1.0, raw_d, 1.0);
	float scene_z = -upos.z / max(1e-5, upos.w);
	float frag_z = -VERTEX.z;
	if (scene_z < frag_z - 0.02) {
		refr_uv = SCREEN_UV;
		raw_d = texture(depth_tex, SCREEN_UV).r;
		upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
		scene_z = -upos.z / max(1e-5, upos.w);
	}

	float thickness = clamp(scene_z - frag_z, 0.02, 1.2);
	vec3 bg = textureLod(screen_tex, refr_uv, 0.35).rgb;
	vec3 absorb = exp(-vec3(0.85, 0.24, 0.14) * thickness * 1.35);
	vec3 body = bg * absorb * mix(shallow_tint, vec3(1.0), 0.45);
	body = mix(body, deep_tint, clamp(thickness * 0.28, 0.0, 0.35));

	// Warm overhead / lamp specular glint + crisp sky-blue Fresnel rim so droplets read unmistakably even in soft room light
	vec3 up_view = normalize((VIEW_MATRIX * vec4(0.18, 0.94, 0.28, 0.0)).xyz);
	vec3 h_vec = normalize(up_view + VIEW);
	float glint1 = pow(clamp(dot(vn, h_vec), 0.0, 1.0), 96.0) * 1.15;
	vec3 side_view = normalize((VIEW_MATRIX * vec4(-0.55, 0.62, -0.56, 0.0)).xyz);
	float glint2 = pow(clamp(dot(vn, normalize(side_view + VIEW)), 0.0, 1.0), 48.0) * 0.42;
	float caustic_focus = pow(ndv, 4.0) * 0.08;

	vec3 rim_sky = vec3(0.72, 0.88, 0.96);
	ALBEDO = mix(body + vec3(caustic_focus), rim_sky, fresnel * 0.72);
	EMISSION = vec3(0.95, 0.98, 1.0) * (glint1 + glint2) + vec3(0.06, 0.16, 0.22) * fresnel;
	ROUGHNESS = roughness_val;
	METALLIC = 0.04;
	SPECULAR = 0.85;
	ALPHA = clamp(0.88 + 0.12 * fresnel, 0.0, 1.0);
}
