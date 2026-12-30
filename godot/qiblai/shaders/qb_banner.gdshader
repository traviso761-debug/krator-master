shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// QIBLAI ORDER BANNERS: woven brocade/silk hanging banners waving softly in the wind, with gilt hem and optional Order device.
// UV.y = 0 at top bar, 1 at bottom hem. UV.x = fract(UV.x) 0..1 across width.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 primary = vec3(0.65, 0.08, 0.10);
uniform vec3 border_col = vec3(0.85, 0.62, 0.14);
uniform vec3 band_col = vec3(0.22, 0.06, 0.08);
uniform vec3 device_col = vec3(0.12, 0.32, 0.65);
uniform int device_kind = 0;  // 0: 8-spoked wheel emblem, 1: History Monks blue square-in-white, 2: White Lily diamond-petal
uniform float sway = 0.28;
varying vec2 buv;
varying float v_fold;

void vertex() {
	buv = UV;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float hang = smoothstep(0.04, 0.96, buv.y);
	float ph = w.x * 0.22 + w.z * 0.19 + TIME * 1.85;
	// Supple 3D wind-rippled silk billow + lateral flutter (kills flat cardboard look!)
	float wave = sin(ph + buv.y * 4.8) * 0.62 + 0.38 * sin(ph * 1.9 - buv.x * 3.8 + buv.y * 7.2);
	float lat = cos(ph * 1.3 + buv.y * 3.5) * 0.09 * hang;
	VERTEX += NORMAL * ((wave * 0.45 + 0.45) * (sway * 0.55) * hang) + vec3(lat, 0.0, 0.0);
	v_fold = cos(ph + buv.y * 4.8) * 0.5 + 0.5 * cos(buv.x * 9.42 + buv.y * 3.2);
}

void fragment() {
	vec2 u = buv;
	// Graceful swallowtail / pointed temple pennant hem cutout (breaks razor-sharp rectangular board silhouette!)
	float hem_cut = 0.98 - 0.11 * (1.0 - abs(u.x - 0.5) * 2.0);
	if (u.y > hem_cut) discard;
	vec3 tex = texture(alb, u * vec2(2.0, 4.0)).rgb;
	float l = dot(tex, vec3(0.2126, 0.7152, 0.0722));
	float drape_shade = 0.86 + 0.24 * v_fold;
	vec3 col = primary * (0.68 + 0.64 * l) * drape_shade;

	// Side gilt borders & bottom dark hem band
	float edge_x = min(u.x, 1.0 - u.x);
	if (edge_x < 0.085) {
		col = border_col * (0.75 + 0.45 * l);
	} else if (edge_x < 0.115) {
		col = band_col * (0.75 + 0.45 * l);
	}
	if (u.y > 0.84) {
		col = band_col * (0.75 + 0.45 * l);
	} else if (u.y > 0.80) {
		col = border_col * (0.75 + 0.45 * l);
	} else if (u.y < 0.06) {
		col = border_col * (0.75 + 0.45 * l);
	}

	// Centered device (upper-mid field, y around 0.38)
	vec2 d = vec2((u.x - 0.5) * 1.0, (u.y - 0.38) * 2.1);
	float r = length(d);
	if (device_kind == 1) {
		// History Monks (Order of Longsong): canonical cobalt square framed in white + golden Broken Wheel emblem at heart!
		float m = max(abs(d.x), abs(d.y));
		if (m < 0.28 && m >= 0.225) {
			col = vec3(0.92, 0.90, 0.84) * (0.8 + 0.35 * l);
		} else if (m < 0.225) {
			col = device_col * (0.75 + 0.45 * l);
			float ang_h = atan(-d.y, d.x);
			float unbr_h = 1.0 - step(0.40, ang_h) * step(ang_h, 1.15);
			float rim_h = step(0.115, r) * step(r, 0.155) * unbr_h;
			float hub_h = step(r, 0.040);
			float sp_h = step(abs(sin(ang_h * 4.0)), 0.12) * step(0.03, r) * step(r, 0.138);
			if (max(max(rim_h, hub_h), sp_h) > 0.5) col = border_col * 1.15;
		}
	} else if (device_kind == 2) {
		// White Lily: jade medallion with 3 stylized golden lily petals
		if (r < 0.26) {
			col = vec3(0.14, 0.38, 0.24) * (0.78 + 0.4 * l);
			if (r > 0.225) col = border_col;
			float stem = step(abs(d.x), 0.018) * step(0.0, d.y) * step(d.y, 0.16);
			float p0 = step(length((d - vec2(0.0, -0.07)) * vec2(2.2, 1.0)), 0.11);
			float p1 = step(length((d - vec2(-0.08, -0.02)) * vec2(1.4, 1.6)), 0.09);
			float p2 = step(length((d - vec2(0.08, -0.02)) * vec2(1.4, 1.6)), 0.09);
			if (max(max(stem, p0), max(p1, p2)) > 0.5) col = border_col * 1.15;
		}
	} else {
		// Canonical Eight-Spoked BROKEN Wheel of the Decree (8 crisp internal spokes + iconic fractured upper-right rim gap!)
		float ang = atan(-d.y, d.x);
		float unbroken = 1.0 - step(0.40, ang) * step(ang, 1.12);
		float rim = step(0.18, r) * step(r, 0.235) * unbroken;
		float hub = step(r, 0.056);
		float sp = step(abs(sin(ang * 4.0)), 0.095) * step(0.04, r) * step(r, 0.205);
		if (max(max(rim, hub), sp) > 0.5) {
			col = border_col * 1.12;
		}
	}

	// Authentic woven silk brocade reflectance (physically plausible at night — kills self-lit bright yellow banner look in `19`/`26`!)
	ALBEDO = col * 0.62;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	NORMAL_MAP = texture(nrm, u * vec2(2.0, 4.0)).rgb;
	NORMAL_MAP_DEPTH = 0.48;
	ROUGHNESS = 0.86;
	SPECULAR = 0.08;
}
