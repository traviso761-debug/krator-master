// Stylised meadow wildflowers (godot/shaders/wildflower.gdshader; drawn by krator/wildflowers/wildflowers.gd)
// The owner's reference (2026-12-16): flat, saturated flower heads on thin stems standing out of the grass in drifts:
// yellow and white daisies, red poppies, magenta spikes. No texture: every head is drawn in the fragment shader.
//   mesh COLOR.r: the part (0 stem, 0.5 a head's disc, 1 a spike's crossed cards)
//   mesh COLOR.g: the vertex's share of the plant's height (0 root .. 1 top): the wind bends by its square
//   UV:           a head's disc, or a spike's card (y 0 at the spike's foot .. 1 at its tip)
//   INSTANCE_CUSTOM.rgb: the flower's colour (linear)
//   INSTANCE_CUSTOM.a:   floor: the head's form (0 daisy, 1 poppy, 2 star, 3 spike); fract: the wind phase and variant
shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

global uniform vec2 atm_wind;
global uniform float atm_gust_amp;
global uniform float atm_time;
global uniform vec3 atm_sun_dir;

uniform vec3 stream_origin = vec3(0.0);
uniform float fade_start = 34.0;
uniform float fade_end = 46.0;
uniform vec3 stem_col : source_color = vec3(0.18, 0.52, 0.12);
uniform vec3 eye_daisy : source_color = vec3(0.98, 0.72, 0.10);
uniform vec3 eye_poppy : source_color = vec3(0.08, 0.06, 0.05);
uniform vec3 eye_pastel_daisy : source_color = vec3(0.98, 0.88, 0.54);
uniform vec3 eye_pastel_poppy : source_color = vec3(0.42, 0.28, 0.34);
uniform vec3 eye_opal_daisy : source_color = vec3(0.98, 0.86, 0.58);
uniform vec3 eye_opal_poppy : source_color = vec3(0.10, 0.20, 0.28);
uniform float sway_k = 1.0;
uniform float hue_drift = 0.0;         // psychedelic carpets: a slow turn of each petal's hue in time and across the ground (0 off)
uniform float irid = 0.0;              // iridescent flowers (the prism gum's sheen): each petal turns toward a second colour with the
                                       // angle to the sun, in thin-film bands across the petal and a slow shimmer (0 off, 1 full)
uniform float face_eye = 0.7;        // how far a head turns from the sky toward the eye

varying float v_part;
varying float v_h;
varying vec3 v_col;
varying float v_form;
varying float v_style;
varying float v_var;
varying vec2 v_reg;

void vertex() {
	v_part = COLOR.r;
	v_h = COLOR.g;
	v_col = INSTANCE_CUSTOM.rgb;
	float code = floor(INSTANCE_CUSTOM.a + 0.001);
	v_style = floor(code * 0.25 + 0.001);
	v_form = code - v_style * 4.0;
	v_var = fract(INSTANCE_CUSTOM.a);

	vec3 cam_w = INV_VIEW_MATRIX[3].xyz;
	vec3 base_w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float cam_d = length(base_w - cam_w);
	float jit = (fract(v_var * 17.31) - 0.5) * 8.0;
	float keep = 1.0 - smoothstep(fade_start + jit, fade_end + jit, cam_d);
	// a head turns most of the way to the eye (a painted flower shows its face, never its edge): its disc is rebuilt in
	// world space round its centre, on a plane whose normal lies between the sky and the eye
	if (v_part > 0.25 && v_part < 0.75) {
		vec3 c_w = (MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 1.0)).xyz;
		vec3 to_eye = normalize(cam_w - c_w);
		vec3 n = normalize(mix(vec3(0.0, 1.0, 0.0), to_eye, face_eye));
		vec3 t1 = cross(vec3(0.0, 1.0, 0.0), n);
		t1 = length(t1) > 1e-3 ? normalize(t1) : vec3(1.0, 0.0, 0.0);
		vec3 t2 = cross(n, t1);
		vec2 p = UV * 2.0 - 1.0;
		float hr = length(MODEL_MATRIX[0].xyz);
		// a little toward the eye, so the stem's tip stays behind the flower's face
		vec3 w = c_w + to_eye * hr * 0.35 + (t1 * p.x + t2 * p.y) * hr;
		VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	}
	VERTEX *= keep;

	// the sward's travelling wave, quadratic in height: the root stays put, the head nods
	vec3 reg = MODEL_MATRIX[3].xyz + stream_origin;
	v_reg = reg.xz;
	vec2 wdir = length(atm_wind) > 1e-3 ? normalize(atm_wind) : vec2(0.85, 0.35);
	float ph = v_var * 6.2831853;
	float wave = dot(reg.xz, wdir) * 0.11 - atm_time * 0.62 + ph;
	float gust = 0.55 + 0.45 * sin(dot(reg.xz, wdir) * 0.032 - atm_time * 0.28);
	float sway = (sin(wave) * 0.09 + 0.03 * sin(wave * 1.7 + ph)) * (0.6 + 0.55 * atm_gust_amp * gust) * sway_k;
	float bend = v_h * v_h * sway * keep;
	// the wind in the instance's own frame (its yaw turns the mesh)
	vec3 wl = (inverse(mat3(MODEL_MATRIX)) * vec3(wdir.x, 0.0, wdir.y));
	VERTEX.xz += normalize(wl.xz + vec2(1e-5)) * bend * length(MODEL_MATRIX[1].xyz);
	VERTEX.y -= abs(bend) * 0.25 * v_h;

	// lit as a whole bloom, not card by card: every part takes the sky's normal (a soft, even, painted light)
	NORMAL = normalize(inverse(mat3(MODEL_MATRIX)) * vec3(0.0, 1.0, 0.0));
}

// a hue turn by angle a (radians) in YIQ: the luma stays, the colour wheels round
vec3 hue_turn(vec3 c, float a) {
	mat3 to_yiq = mat3(vec3(0.299, 0.596, 0.211), vec3(0.587, -0.274, -0.523), vec3(0.114, -0.322, 0.312));
	mat3 to_rgb = mat3(vec3(1.0, 1.0, 1.0), vec3(0.956, -0.272, -1.106), vec3(0.621, -0.647, 1.703));
	vec3 yiq = to_yiq * c;
	float cs = cos(a);
	float sn = sin(a);
	yiq.yz = vec2(yiq.y * cs - yiq.z * sn, yiq.y * sn + yiq.z * cs);
	return max(to_rgb * yiq, vec3(0.0));
}
float petals(vec2 p, float n, float round_k, float rot) {
	float r = length(p);
	float a = atan(p.y, p.x) + rot;
	float c = abs(cos(a * n * 0.5));
	float edge = mix(0.38, 1.0, pow(c, round_k));
	return r / edge;
}

void fragment() {
	vec3 col = stem_col;
	float shade = 1.0;
	if (v_part < 0.25) {
		// a stem: darker at its foot, in the grass
		col = stem_col * mix(0.55, 1.05, v_h);
	} else if (v_part < 0.75) {
		vec2 p = UV * 2.0 - 1.0;
		float r = length(p);
		float rot = v_var * 6.2831853;
		float d;
		vec3 eye;
		float eye_r;
		bool is_pastel = v_style > 0.5 && v_style < 1.5;
		bool is_opal = v_style > 1.5;
		if (v_form < 0.5) {
			// a daisy: many narrow petals, a gold eye
			d = petals(p, 13.0 + floor(v_var * 5.0), 0.9, rot);
			eye = is_opal ? eye_opal_daisy : (is_pastel ? eye_pastel_daisy : eye_daisy);
			eye_r = 0.26;
		} else if (v_form < 1.5) {
			// a poppy: four or five broad cupped petals, a dark eye
			d = petals(p, 4.0 + step(0.5, fract(v_var * 3.7)), 0.25, rot);
			d = mix(d, r, 0.35);
			eye = is_opal ? eye_opal_poppy : (is_pastel ? eye_pastel_poppy : eye_poppy);
			eye_r = 0.17;
		} else {
			// a star (buttercup, cinquefoil): five rounded petals, a deeper eye of its own colour
			d = petals(p, 5.0, 0.45, rot);
			if (is_pastel) {
				eye = mix(v_col * vec3(0.96, 0.80, 0.56), eye_pastel_daisy, 0.30);
			} else if (is_opal) {
				eye = mix(v_col * vec3(1.04, 0.74, 0.44), vec3(0.96, 0.58, 0.28), 0.35);
			} else {
				eye = v_col * vec3(1.0, 0.62, 0.2);
			}
			eye_r = 0.22;
		}
		if (d > 1.0) {
			discard;
		}
		// a painted petal: lighter at its tip, a thin darker seam toward the eye
		float throat_lo = is_pastel ? 0.86 : 0.78;
		float tip_hi = is_pastel ? 1.06 : 1.08;
		col = v_col * mix(throat_lo, tip_hi, smoothstep(eye_r, 0.95, r));
		if (r < eye_r) {
			col = eye * mix(0.75, 1.0, smoothstep(0.0, eye_r, r));
		}
	} else {
		// a spike (lupine, foxglove, fireweed): florets stacked up a tapering card, paler toward the tip
		float y = UV.y;
		float x = UV.x * 2.0 - 1.0;
		float w = mix(0.95, 0.18, pow(y, 0.85));
		float rows = 11.0;
		float ry = y * rows;
		float row = floor(ry);
		float fy = fract(ry) - 0.5;
		float off = mod(row, 2.0) * 0.5;
		float fx = fract((x / max(w, 0.05)) * 1.5 + off) - 0.5;
		float blob = length(vec2(fx * 1.3, fy * 1.05));
		if (abs(x) > w || blob > 0.5) {
			discard;
		}
		col = v_col * mix(0.72, 1.15, y) * mix(1.0, 0.82, smoothstep(0.25, 0.5, blob));
	}
	if (hue_drift > 0.0 && v_part > 0.25) {
		// a slow swell across the ground and in time: a carpet's colours breathe, never flicker
		float w = sin(atm_time * 0.12 + dot(v_reg, vec2(0.031, 0.023))) + 0.5 * sin(atm_time * 0.07 - dot(v_reg, vec2(0.017, -0.029)));
		col = hue_turn(col, hue_drift * 6.2831853 * w);
	}
	float sheen = 0.0;
	float eff_irid = (v_style > 1.5) ? 1.0 : ((v_style > 0.5) ? 0.0 : irid);
	if (eff_irid > 0.0 && v_part > 0.25) {
		// the prism gum's two colours (foliage.gdshaderinc fol_irid), on a flower: the second is the petal's own hue turned a
		// third to a half of the wheel (each flower its own turn); the mix follows the eye's angle to the sun, bands across the
		// petal like a thin film's (from the eye's elevation, so they slide as the walker moves) and a slow shimmer
		vec3 sun_v = normalize((VIEW_MATRIX * vec4(normalize(atm_sun_dir + vec3(0.0, 1e-4, 0.0)), 0.0)).xyz);
		vec3 view_w = (INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz;
		float sf = dot(VIEW, sun_v) * 0.5 + 0.5;
		float rr = v_part < 0.75 ? length(UV * 2.0 - 1.0) : UV.y;
		float film = sin(rr * 7.0 + view_w.y * 9.0 + v_var * 6.2831853 + atm_time * 0.6 + dot(v_reg, vec2(0.21, 0.17)));
		float k = smoothstep(0.15, 0.85, 0.55 * sf + 0.45 * (film * 0.5 + 0.5));
		// the turn either way round the wheel, whichever lands further from green (a green petal vanishes into the sward)
		float turn = 6.2831853 * (0.33 + 0.2 * fract(v_var * 7.31));
		vec3 ca = hue_turn(col, turn);
		vec3 cb = hue_turn(col, -turn);
		vec3 c2 = (ca.g - max(ca.r, ca.b)) < (cb.g - max(cb.r, cb.b)) ? ca : cb;
		if (v_style > 1.5) {
			// Opal Valley play-of-colour (surface albedo only, zero emission): smooth opaline nacre cycle
			// across milky cyan-aqua, amethyst-violet, rose-nacre, and warm fire-opal peach-gold
			float ph = fract((film * 0.22 + sf * 0.35 + v_var * 1.37 + atm_time * 0.04));
			vec3 c_aqua = vec3(0.38, 0.84, 0.94);
			vec3 c_viol = vec3(0.68, 0.48, 0.96);
			vec3 c_rose = vec3(0.96, 0.62, 0.80);
			vec3 c_fire = vec3(0.98, 0.60, 0.32);
			vec3 op_t = ph < 0.25 ? mix(c_aqua, c_viol, ph * 4.0)
				: (ph < 0.5 ? mix(c_viol, c_rose, (ph - 0.25) * 4.0)
				: (ph < 0.75 ? mix(c_rose, c_fire, (ph - 0.5) * 4.0)
				: mix(c_fire, c_aqua, (ph - 0.75) * 4.0)));
			float peak = max(max(col.r, col.g), max(col.b, 0.01));
			c2 = mix(c2, op_t * peak, 0.62);
		}
		// and never green at all: its green held under its strongest other channel
		c2.g = min(c2.g, max(c2.r, c2.b) * 0.92);
		col = mix(col, c2, k * eff_irid);
		sheen = eff_irid * (1.0 - abs(film)) * 0.5;
	}
	ALBEDO = col;
	ROUGHNESS = mix(0.85, 0.35, sheen);
	SPECULAR = 0.45 * sheen;
	BACKLIGHT = col * 0.35;
}
