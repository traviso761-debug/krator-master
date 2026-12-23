shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled, depth_draw_opaque;
// The wildflowers' far field (krator/wildflowers, the owner 2026-12-17: "an LOD effect for the flower patches so they are
// visible on the landscape at a distance"): past the near ring each drift or carpet is a few flat patches lying on the
// ground, drawn as a stipple of the patch's own colour (the drift's flowers, mixed), dense where the drift is dense, so the
// colour reads on a far slope as a meadow in flower does. Screen-door, never blended (no sorting with the sward).
//   INSTANCE_CUSTOM.rgb: the patch's colour (linear); .a: its density (0..1)
//   UV: the patch's quad (0..1), centred

global uniform float atm_time;

uniform float in_start = 40.0;      // fades in where the near ring fades out
uniform float in_end = 56.0;
uniform float out_start = 320.0;    // and out at the far field's rim
uniform float out_end = 400.0;
uniform float dot_m = 0.42;         // a stipple cell's size on the ground (m): a flower's spacing, seen from afar
uniform float hue_drift = 0.0;      // the psychedelic carpets' breathing (as wildflower.gdshader)
uniform vec3 stream_origin = vec3(0.0);
uniform bool debug_solid = false;  // KRATOR_WF_FAR_DEBUG: every patch solid magenta

varying vec3 v_wp;
varying vec3 v_col;
varying float v_den;
varying float v_opal;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_col = INSTANCE_CUSTOM.rgb;
	v_opal = INSTANCE_CUSTOM.a < 0.0 ? 1.0 : 0.0;
	v_den = abs(INSTANCE_CUSTOM.a);
	NORMAL = vec3(0.0, 1.0, 0.0);
}

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

// smooth value noise on the hash (quintic), so the drift's thinning has no cell's square in it (the far field showed
// its 1.9 m and 0.9 m hash cells as hard rectangles at range, 2026-12-22)
float vn21(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = h21(i);
	float b = h21(i + vec2(1.0, 0.0));
	float c = h21(i + vec2(0.0, 1.0));
	float d = h21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

vec3 hue_turn(vec3 c, float a) {
	mat3 to_yiq = mat3(vec3(0.299, 0.596, 0.211), vec3(0.587, -0.274, -0.523), vec3(0.114, -0.322, 0.312));
	mat3 to_rgb = mat3(vec3(1.0, 1.0, 1.0), vec3(0.956, -0.272, -1.106), vec3(0.621, -0.647, 1.703));
	vec3 yiq = to_yiq * c;
	float cs = cos(a);
	float sn = sin(a);
	yiq.yz = vec2(yiq.y * cs - yiq.z * sn, yiq.y * sn + yiq.z * cs);
	return max(to_rgb * yiq, vec3(0.0));
}

void fragment() {
	float cam_d = distance(v_wp, CAMERA_POSITION_WORLD);
	float k = smoothstep(in_start, in_end, cam_d) * (1.0 - smoothstep(out_start, out_end, cam_d));
	// the patch's own edge, soft and ragged, so patches merge into a drift and never show a square
	vec2 q = UV * 2.0 - 1.0;
	// at range a dense drift is a solid sheet (far_k below): its rim then takes lobes a third of the patch wide, so a far
	// patch is an irregular drift, never a foreshortened disc's crisp dash (2026-12-22)
	float far_e = smoothstep(90.0, 220.0, cam_d) * smoothstep(0.45, 0.8, v_den);
	float rim_n = mix(vn21(v_wp.xz * 1.3 + 3.1) - 0.5, 0.65 * (vn21(v_wp.xz * 0.33 + 11.7) - 0.5) + 0.35 * (vn21(v_wp.xz * 1.3 + 3.1) - 0.5), far_e);
	float edge = 1.0 - smoothstep(mix(0.55, 0.25, far_e), 1.0, length(q) + mix(0.3, 1.1, far_e) * rim_n);
	// the stipple: a flower per cell of the ground, its chance the drift's density
	vec3 g = v_wp + stream_origin;
	// ragged drifts: a coarse noise of the ground thins the patch in blotches, so its edge is never a disc's
	float blot = vn21(g.xz / 1.9) * 0.6 + vn21(g.xz / 0.9 + 7.3) * 0.4;
	// LEGIBLE AT RANGE (the owner, 2026-12-17: "legible flower patches at this distance"): a stipple that thins a drift
	// three times over reads past 150 m as a tan haze. With distance the dots swell to fill their cells, the chance a cell
	// flowers rises and the pixel screen-door lets go, so a far drift is a solid sheet of its colour with a ragged edge
	// (only a dense drift: the thin scatter between drifts stays a stipple, or every far slope would be carpeted)
	float far_k = smoothstep(90.0, 220.0, cam_d) * smoothstep(0.45, 0.8, v_den);
	// the stipple: a flower per cell of the ground, a round dot with grass between, its chance the drift's density
	// the dot grows with distance, so a far flower stays a pixel or two wide and never shimmers away
	vec2 gc = g.xz / (dot_m * max(1.0, cam_d / 70.0));
	vec2 cell = floor(gc);
	float r = h21(cell);
	vec2 jit = vec2(h21(cell + 3.7), h21(cell + 9.1)) - 0.5;
	float dotd = length(fract(gc) - 0.5 - jit * 0.3);
	float cov = v_den * edge * k * smoothstep(mix(0.08, -0.25, far_k), mix(0.45, 0.3, far_k), blot);
	// screen-door against the pixel too, so a far drift fades as a texture, never a sheet
	float ign = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	if (!debug_solid && (r > cov * mix(1.15, 2.4, far_k) || dotd > mix(0.42, 0.75, far_k) || ign > clamp(cov * mix(3.0, 5.0, far_k), 0.0, 1.0))) {
		discard;
	}
	vec3 col = v_col * mix(0.78, 1.12, h21(cell + 17.7));
	// and its colour held against the haze: saturation spread about its own grey as it recedes
	float lum = dot(col, vec3(0.2126, 0.7152, 0.0722));
	col = max(vec3(0.0), mix(vec3(lum), col, 1.0 + 0.45 * far_k));
	if (hue_drift > 0.0) {
		float w = sin(atm_time * 0.12 + dot(g.xz, vec2(0.031, 0.023))) + 0.5 * sin(atm_time * 0.07 - dot(g.xz, vec2(0.017, -0.029)));
		col = hue_turn(col, hue_drift * 6.2831853 * w);
	}
	if (v_opal > 0.5) {
		// Opal Valley far patches: gentle view-angle thin-film shift across nacre cyan-aqua, rose, and lavender (albedo only)
		vec3 vdir = normalize(v_wp - CAMERA_POSITION_WORLD);
		float sft = 0.55 * sin(dot(vdir, vec3(0.6, 0.5, 0.6)) * 5.0 + dot(g.xz, vec2(0.05, 0.04)));
		vec3 oc = hue_turn(col, sft);
		oc.g = min(oc.g, max(oc.r, oc.b) * 0.94);
		col = mix(col, oc, 0.35);
	}
	ALBEDO = col;
	ROUGHNESS = 0.9;
	BACKLIGHT = col * 0.25;
	if (debug_solid) {
		ALBEDO = vec3(1.0, 0.0, 1.0);
		BACKLIGHT = vec3(0.0);
	}
}
