// Krator Hykkousoi Lagoon, Rimstone Terrace & Split-Window Sea Shader (Godot 4.7.2 Forward+)
// Renders clear tropical reef turquoise water with Beer-Lambert depth absorption (pale aqua shallows -> luminous turquoise -> deep pelagic teal),
// dual-scale capillary wave normals, shoreline & host-collar contact foam, and an optional aquarium cross-section cut plane
// for half-above / half-underwater architectural reef views.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;

uniform vec3 shallow_col = vec3(0.18, 0.72, 0.68);
uniform vec3 mid_col = vec3(0.025, 0.32, 0.36);
uniform vec3 deep_col = vec3(0.006, 0.085, 0.15);
uniform vec3 foam_col = vec3(0.92, 0.96, 0.95);

uniform float absorb_rate = 0.22;
uniform float foam_depth_m = 0.42;
uniform float wave_amp = 0.045;
uniform float wave_rough = 0.055;
uniform float cut_z_enable = 0.0;
uniform float cut_z_max = 9999.0;

varying vec3 v_wp;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float wave_h(vec2 p, float t) {
	float h = 0.0;
	h += 0.50 * vnoise2(p * 0.45 + vec2(t * 0.32, -t * 0.21));
	h += 0.30 * vnoise2(p * 1.15 + vec2(-t * 0.41, t * 0.35));
	h += 0.20 * vnoise2(p * 2.75 + vec2(t * 0.55, t * 0.48));
	return h;
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float ripple = (wave_h(wp.xz, TIME) - 0.5) * 2.0 * wave_amp;
	VERTEX.y += ripple;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (cut_z_enable > 0.5 && v_wp.z > cut_z_max) {
		discard;
	}

	// Wave normal via finite differences
	float e = 0.14;
	float h0 = wave_h(v_wp.xz, TIME);
	float hx = wave_h(v_wp.xz + vec2(e, 0.0), TIME);
	float hz = wave_h(v_wp.xz + vec2(0.0, e), TIME);
	vec3 wn = normalize(vec3((h0 - hx) * 0.42, 1.0, (h0 - hz) * 0.42));
	vec3 vn = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	if (!FRONT_FACING) {
		vn = -vn;
	}
	NORMAL = vn;

	// Reconstruct underwater scene depth (Reversed-Z safe via INV_PROJECTION_MATRIX)
	float raw_d = textureLod(depth_tex, SCREEN_UV, 0.0).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	float bg_view_z = -upos.z / max(abs(upos.w), 1e-6);
	float surf_view_z = -VERTEX.z;
	float water_d = max(0.0, bg_view_z - surf_view_z);
	// Vertical water depth at this point (surface height minus the floor's world height). water_d above is the
	// thickness along the view ray, which grows and shrinks as the camera tilts: foam keyed to it spread across the
	// sea-level shoals whenever the camera moved. Foam and the soft shore edge use this camera-independent depth
	vec3 bg_vpos = upos.xyz / (abs(upos.w) > 1e-6 ? upos.w : 1e-6);
	float bg_wy = (INV_VIEW_MATRIX * vec4(bg_vpos, 1.0)).y;
	float depth_v = (raw_d <= 0.0) ? 1e3 : max(0.0, v_wp.y - bg_wy);

	// Refracted screen sample with NaN/Inf sanitization (pitfalls.md §14)
	vec2 refr_off = vn.xy * clamp(water_d * 0.012, 0.0, 0.025);
	float refr_raw_d = textureLod(depth_tex, clamp(SCREEN_UV + refr_off, vec2(0.001), vec2(0.999)), 0.0).r;
	vec4 rpos = INV_PROJECTION_MATRIX * vec4((SCREEN_UV + refr_off) * 2.0 - 1.0, refr_raw_d, 1.0);
	float refr_z = -rpos.z / max(abs(rpos.w), 1e-6);
	vec2 suv = (refr_z > surf_view_z) ? clamp(SCREEN_UV + refr_off, vec2(0.001), vec2(0.999)) : SCREEN_UV;
	if (refr_z > surf_view_z) {
		water_d = max(0.0, refr_z - surf_view_z);
	}

	vec3 bg_col = textureLod(screen_tex, suv, 0.0).rgb;
	if (any(isnan(bg_col)) || any(isinf(bg_col))) {
		bg_col = mid_col;
	}
	bg_col = clamp(bg_col, vec3(0.0), vec3(6.0));

	// Beer-Lambert bathymetric turquoise color absorption
	float t_mid = clamp(1.0 - exp(-water_d * absorb_rate), 0.0, 1.0);
	float t_deep = clamp(1.0 - exp(-water_d * absorb_rate * 0.28), 0.0, 1.0);
	vec3 body_col = mix(shallow_col, mid_col, smoothstep(0.0, 0.65, t_mid));
	body_col = mix(body_col, deep_col, smoothstep(0.25, 0.95, t_deep));

	vec3 trans = exp(-water_d * vec3(0.46, 0.11, 0.13));
	vec3 refracted = bg_col * trans + body_col * (vec3(1.0) - trans);

	// Pure-multiplication 5th-power Schlick Fresnel
	float ndv = clamp(dot(vn, VIEW), 0.0, 1.0);
	float om = 1.0 - ndv;
	float om2 = om * om;
	float fresnel = 0.025 + 0.975 * (om2 * om2 * om);

	// Laced organic foam along shallow rims, reef crests, and host tidelines
	// the fine octave (6.2 /m) is faded to its mean once a pixel spans more than ~a tenth of a metre, so distant foam
	// doesn't break into sparkling speckle
	float px_m = length(fwidth(v_wp.xz));
	float fine_k = 1.0 - smoothstep(0.08, 0.30, px_m);
	float f_noise = vnoise2(v_wp.xz * 2.4 + vec2(TIME * 0.18, -TIME * 0.14)) * 0.55
	              + mix(0.5, vnoise2(v_wp.xz * 6.2 - vec2(TIME * 0.25, TIME * 0.20)), fine_k) * 0.45;
	float shore_foam = (1.0 - smoothstep(0.04, foam_depth_m, depth_v)) * smoothstep(0.28, 0.66, f_noise + (1.0 - depth_v / max(foam_depth_m, 0.05)) * 0.45);

	ALBEDO = mix(mix(refracted, body_col * 0.55, fresnel * 0.65), foam_col, shore_foam);
	ROUGHNESS = mix(wave_rough, 0.72, shore_foam);
	METALLIC = 0.0;
	SPECULAR = mix(0.88, 0.25, shore_foam);
	// soft shore edge: where the floor comes within a few cm of the surface (the sea-level shoals) the sheet fades out,
	// so its +-wave_amp ripple no longer z-fights the floor in a flickering band. The fade widens with distance (~1 m at
	// 500 m): far off, a sandbar's metre-scale relief crossing sea level is smaller than a pixel and would alias into
	// sand/water speckle that crawled as the camera moved
	float edge_k = smoothstep(0.0, 0.12 + 0.0018 * surf_view_z, depth_v);
	ALPHA = clamp(mix(0.86 + 0.13 * fresnel, 0.98, max(t_mid, shore_foam)), 0.0, 1.0) * edge_k;
}
