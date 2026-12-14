// Swirling 3D Helical Sand / Salt Devil Vortex Funnel Shader (`godot/shaders/sand_devil_funnel.gdshader`).
// Renders an S-curved, wind-leaning convective dust/sand/halite devil with:
//   - Pinned ground contact (`h_frac == 0.0` has zero XZ displacement so the vortex foot stays locked to `terrain_h`)
//   - 3-octave upward-spiraling helical FBM dust bands (`angle * 3.0 - h * 9.5 - TIME * spin_speed`)
//   - Dense basal scouring saltation collar + soft Fresnel limb dissolution (zero hard cylinder edges)
//   - Henyey-Greenstein Mie forward sun scatter strictly multiplied by `day_insol` (`0.0` at night -> strictly ZERO night glow!)
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform vec4 dust_color : source_color = vec4(0.80, 0.63, 0.45, 0.42);
uniform vec3 sun_dir = vec3(-0.45, 0.55, -0.70);
uniform vec2 wind_lean = vec2(2.6, 1.4);
uniform float funnel_height = 34.0;
uniform float spin_speed = 4.2;
uniform float day_insol = 1.0;     // 0.0 at dusk/night -> complete shutoff, zero unlit night silhouette!
uniform float phase_seed = 0.0;

varying float v_hfrac;
varying vec3 v_local_p;

float sd_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float sd_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(sd_hash(i), sd_hash(i + vec2(1.0, 0.0)), u.x),
		mix(sd_hash(i + vec2(0.0, 1.0)), sd_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void vertex() {
	float hf = clamp(VERTEX.y / max(funnel_height, 1.0), 0.0, 1.0);
	v_hfrac = hf;
	// Convective S-curve lean + live meandering vortex sway, strictly 0 at ground foot (hf == 0)!
	float bend = pow(hf, 1.35);
	float sway_t = TIME * 1.35 + phase_seed * 6.28318;
	vec2 sway = vec2(
		sin(hf * 4.4 - sway_t) * 1.35 + cos(hf * 2.1 + sway_t * 0.6) * 0.75,
		cos(hf * 4.1 - sway_t * 0.9) * 1.25
	) * smoothstep(0.04, 0.55, hf);
	VERTEX.xz += wind_lean * bend + sway;
	v_local_p = VERTEX;
}

void fragment() {
	if (day_insol <= 0.01) {
		ALBEDO = vec3(0.0);
		ALPHA = 0.0;
	} else {
		float hf = clamp(v_hfrac, 0.0, 1.0);
		// View-angle limb fade so the cylindrical/conical wall dissolves smoothly at grazing edges
		vec3 n_view = normalize(NORMAL);
		vec3 v_dir = normalize(VIEW);
		float ndv = abs(dot(n_view, v_dir));
		float limb_soft = pow(clamp(ndv, 0.0, 1.0), 1.38);

		// Helical upward-spiraling vortex bands
		float ang = atan(v_local_p.z, v_local_p.x); // -PI..PI
		float u_ang = ang / 6.2831853 + 0.5;
		float t = TIME * spin_speed + phase_seed * 11.0;
		vec2 h_uv1 = vec2(u_ang * 3.0 - hf * 3.2 - t * 0.28, hf * 5.5 - t * 0.42);
		vec2 h_uv2 = vec2(u_ang * 6.0 + hf * 4.6 - t * 0.46, hf * 11.0 - t * 0.75);
		// Wrap angular seam cleanly via sin/cos harmonic + noise
		float band_h = 0.5 + 0.5 * sin(ang * 3.0 - hf * 15.0 - t * 1.85 + sd_noise(h_uv1) * 2.6);
		float turb = 0.58 * sd_noise(h_uv1 * 2.2) + 0.42 * sd_noise(h_uv2 * 1.9);
		float spiral = clamp(0.46 * band_h + 0.54 * turb, 0.0, 1.0);

		// Vertical density profile: dense scouring basal saltation collar (0..0.18), structured column, wispy frayed top (0.70..1.0)
		float base_in = smoothstep(0.0, 0.055, hf);
		float base_collar = (1.0 - smoothstep(0.02, 0.22, hf)) * 0.55;
		float top_fade = 1.0 - smoothstep(0.62, 0.98, hf + (turb - 0.5) * 0.22);
		float density = (0.42 + 0.72 * spiral + base_collar) * base_in * top_fade * limb_soft;

		// Near-camera soft fade so walking straight through a devil never hard-clips
		float cam_d = length(VERTEX);
		float near_fade = smoothstep(1.8, 7.5, cam_d);

		// Pure sunlight + Henyey-Greenstein Mie forward scatter (clamped below HDR firefly threshold!)
		vec3 w_view_to_frag = normalize((INV_VIEW_MATRIX * vec4(-v_dir, 0.0)).xyz);
		vec3 s_norm = normalize(sun_dir);
		float cos_th = clamp(dot(w_view_to_frag, s_norm), -1.0, 1.0);
		float g = 0.66;
		float g2 = g * g;
		float mie = (1.0 - g2) / (4.0 * 3.14159 * pow(max(1.0 + g2 - 2.0 * g * cos_th, 0.04), 1.5));
		float shade_grad = mix(0.76, 1.08, hf) * (0.82 + 0.26 * band_h);
		vec3 lit = dust_color.rgb * shade_grad * (0.72 + 0.34 * day_insol) + dust_color.rgb * min(mie * 0.42, 0.38) * day_insol;

		ALBEDO = clamp(lit * day_insol, vec3(0.0), vec3(0.86));
		ALPHA = clamp(density * dust_color.a * near_fade * day_insol, 0.0, 0.54);
	}
}
