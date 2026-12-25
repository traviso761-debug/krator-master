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
uniform float ragged = 1.0;         // each patch's outline its own, its dots off their rows (0: discs in rows, --flower-rows)
uniform float hue_drift = 0.0;      // the psychedelic carpets' breathing (as wildflower.gdshader)
uniform vec3 stream_origin = vec3(0.0);
uniform bool debug_solid = false;  // KRATOR_WF_FAR_DEBUG: every patch solid magenta

varying vec3 v_wp;
varying vec3 v_col;
varying float v_den;
varying float v_opal;
varying flat vec2 v_id;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_col = INSTANCE_CUSTOM.rgb;
	v_opal = INSTANCE_CUSTOM.a < 0.0 ? 1.0 : 0.0;
	v_den = abs(INSTANCE_CUSTOM.a);
	v_id = mod((MODEL_MATRIX[3].xz + stream_origin.xz) * 0.37, 64.0);      // (by its place: the same when the ring is laid again)
	NORMAL = vec3(0.0, 1.0, 0.0);
}

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

// three draws of a cell. The cells are wrapped first: h21 above runs out of digits some kilometres from the land's middle, where every
// cell then drew alike and the far drifts stood as whole discs
vec3 rnd3(vec2 c) {
	vec3 p = fract(vec3(mod(c, 2048.0).xyx) * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.xxy + p.yzz) * p.zyx);
}

float vn2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(rnd3(i).x, rnd3(i + vec2(1.0, 0.0)).x, f.x), mix(rnd3(i + vec2(0.0, 1.0)).x, rnd3(i + vec2(1.0, 1.0)).x, f.x), f.y);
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
	vec2 q = UV * 2.0 - 1.0;
	vec3 g = v_wp + stream_origin;
	float ign = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
	// LEGIBLE AT RANGE (the owner, 2026-12-17: "legible flower patches at this distance"): a stipple that thins a drift
	// three times over reads past 150 m as a tan haze. With distance the dots swell to fill their cells, the chance a cell
	// flowers rises and the pixel screen-door lets go, so a far drift is a solid sheet of its colour with a ragged edge
	// (only a dense drift: the thin scatter between drifts stays a stipple, or every far slope would be carpeted)
	float far_k = smoothstep(90.0, 220.0, cam_d) * smoothstep(0.45, 0.8, v_den);
	float edge;                          // the patch's own edge, soft and ragged, so patches merge into a drift and never show a square
	float blot;                          // ragged drifts: a coarse noise of the ground thins the patch in blotches, so its edge is never a disc's
	float cov;
	float r;                             // the stipple: a flower per cell of the ground, a round dot with grass between, its chance the
	float dotd;                          // drift's density; the dot grows with distance, so a far flower stays a pixel or two wide and never
	float tone;                          // shimmers away
	if (ragged > 0.5) {
		float arm = 0.62 * (vn2(q * 1.9 + v_id) - 0.5) + 0.34 * (vn2(q * 4.7 + v_id.yx + 9.0) - 0.5);
		edge = (1.0 - smoothstep(0.52, 0.80, length(q) + arm)) * (1.0 - smoothstep(0.88, 1.0, max(abs(q.x), abs(q.y))));
		if (!debug_solid && edge * k <= 0.0) {
			discard;
		}
		blot = 0.5 + 1.5 * (vn2(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * g.xz / 1.7) - 0.5);
		cov = v_den * edge * k * smoothstep(mix(0.08, -0.25, far_k), mix(0.45, 0.3, far_k), blot);
		// a cell's size goes up by whole doublings (a pixel's own draw parts the two sizes where they meet), so the dots lie still on
		// the ground as the eye comes on; and each dot lies anywhere in its cell, looked for in the four cells round the pixel
		float up = floor(log2(max(1.0, cam_d / 70.0)) + 0.5 + 0.4 * (fract(ign * 7.31) - 0.5));
		vec2 gc = g.xz / (dot_m * exp2(up));
		vec2 c0 = floor(gc - 0.5);
		float chance = cov * mix(1.15, 2.4, far_k);
		r = 1.0;
		dotd = 9.0;
		tone = 0.5;
		for (int i = 0; i < 4; i++) {
			vec2 c = c0 + vec2(float(i & 1), float(i >> 1));
			vec3 w = rnd3(c + up * 57.0);
			float d = length(gc - c - 0.5 - (w.xy - 0.5) * 0.9);
			if (w.z <= chance && d < dotd) {
				dotd = d;
				r = w.z;
				tone = fract(w.x * 7.13 + w.y * 3.71);
			}
		}
	} else {
		edge = 1.0 - smoothstep(0.55, 1.0, length(q) + 0.18 * (h21(floor(v_wp.xz * 1.3) + 3.1) - 0.5));
		blot = h21(floor(g.xz / 1.9)) * 0.6 + h21(floor(g.xz / 0.9) + 7.3) * 0.4;
		cov = v_den * edge * k * smoothstep(mix(0.08, -0.25, far_k), mix(0.45, 0.3, far_k), blot);
		vec2 gc = g.xz / (dot_m * max(1.0, cam_d / 70.0));
		vec2 cell = floor(gc);
		r = h21(cell);
		vec2 jit = vec2(h21(cell + 3.7), h21(cell + 9.1)) - 0.5;
		dotd = length(fract(gc) - 0.5 - jit * 0.3);
		tone = h21(cell + 17.7);
	}
	// screen-door against the pixel too, so a far drift fades as a texture, never a sheet
	if (!debug_solid && (r > cov * mix(1.15, 2.4, far_k) || dotd > mix(0.42, 0.75, far_k) || ign > clamp(cov * mix(3.0, 5.0, far_k), 0.0, 1.0))) {
		discard;
	}
	vec3 col = v_col * mix(0.78, 1.12, tone);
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
