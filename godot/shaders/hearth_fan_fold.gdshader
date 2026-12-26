shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

// Dynamic GPU Hinged Thermosynthetic Radiator & Still-Sail Shader (`godot/shaders/hearth_fan_fold.gdshader`).
//
// Vertex Encoding:
//   - `UV2.x`: Hinge Y coordinate in model space (`hinge_p.y`).
//   - `UV2.y`: Distance in meters along blade axis from hinge (`s_m = v * len_f`, `<= 0` on static stalk/foot).
//   - `COLOR.rgb`: Dorsal (`side == 0`) silver+green or matte-black (`side == 1`) linear vertex tint.
//   - `COLOR.a`: Encoded blade azimuth (`fposmod(az, TAU) / TAU` in `0..1`).

uniform int mode = 0; // 0 = Hearth Tree, 1 = Still Tree
uniform float work_k : hint_range(0.0, 1.0) = 0.0;   // 1 = open (night / eclipse), 0 = folded day spindle
uniform float flinch_k : hint_range(0.0, 1.0) = 0.0; // 1 = folded during geyser warning/eruption (mode == 1)
uniform float sail_yaw = 0.0;                        // Wind/sun-edge rotation angle (mode == 1)
uniform float rest_tilt = 0.75;                      // Mesh rest-pose blade angle from +Y (radians)
uniform float open_tilt = 1.36;                      // Open angle from +Y (radians; ~78 deg flat to zenith, ~86 deg Cold Hearth rosette)
uniform float shut_tilt = 0.11;                      // Folded spindle angle from +Y (radians)
uniform float wind_amp = 0.010;
uniform vec3 sun_dir = vec3(0.45, 0.78, 0.43);
uniform sampler2D skin_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D skin_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_skin_tex = false;
uniform bool has_skin_nrm = false;
// 1: far off, where a rib is no wider than a pixel, a folded spindle takes the even tone of its silver ribs, green troughs and black gaps together
// (drawn one by one there, each pixel was either white or black, another one every step); 0: as it was (--old-spindles)
uniform float far_even : hint_range(0.0, 1.0) = 1.0;

varying float v_is_dorsal;
varying vec3 v_col;

vec3 rot_axis(vec3 v, vec3 k, float a) {
	float c = cos(a);
	float s = sin(a);
	return v * c + cross(k, v) * s + k * dot(k, v) * (1.0 - c);
}

void vertex() {
	v_col = COLOR.rgb;
	float s_m = UV2.y;
	float lum0 = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
	v_is_dorsal = (mode == 0 && lum0 > 0.14) ? 1.0 : 0.0;

	if (s_m > 0.0005) {
		float hinge_y = UV2.x;
		float az = COLOR.a * 6.2831853;
		vec3 radial = vec3(cos(az), 0.0, sin(az));
		vec3 lat = vec3(-sin(az), 0.0, cos(az));

		// Exact 3D hinge pivot on the blade's lateral hinge line (locks onto both single-stalk & multi-pipe crowns!)
		float r_hinge = dot(VERTEX.xz, radial.xz) - s_m * sin(rest_tilt);
		vec3 pivot = vec3(radial.x * r_hinge, hinge_y, radial.z * r_hinge) + lat * dot(VERTEX.xz, lat.xz);

		float target_tilt = (mode == 0)
			? mix(shut_tilt, open_tilt, clamp(work_k, 0.0, 1.0))
			: mix(1.14, 0.14, clamp(flinch_k, 0.0, 1.0));
		// Right-hand rule: `cross(lat, radial) == +Y`, so positive angle around `lat` pitches UP toward `+Y` (smaller tilt),
		// and negative angle (`rest_tilt - target_tilt`) pitches OUTWARD away from `+Y` (larger tilt / open flat crown).
		float d_tilt = rest_tilt - target_tilt;

		vec3 rel = rot_axis(VERTEX - pivot, lat, d_tilt);
		// Coherent per-crown slow breathing sway (zero opposing per-blade rim flapping or sawing!)
		float ph = dot(MODEL_MATRIX[3].xyz, vec3(0.17, 0.09, 0.23));
		float open_amt = (mode == 0) ? work_k : (1.0 - flinch_k);
		float flex = clamp(s_m * 0.35, 0.0, 1.2);
		rel += vec3(sin(TIME * 1.15 + ph), 0.20 * cos(TIME * 1.45 + ph), cos(TIME * 1.05 + ph * 1.2)) * (wind_amp * flex * (0.20 + 0.80 * open_amt));

		vec3 out_p = pivot + rel;
		vec3 out_n = rot_axis(NORMAL, lat, d_tilt);

		if (mode == 1) {
			out_p = rot_axis(out_p, vec3(0.0, 1.0, 0.0), sail_yaw);
			out_n = rot_axis(out_n, vec3(0.0, 1.0, 0.0), sail_yaw);
		}
		VERTEX = out_p;
		NORMAL = normalize(out_n);
	}
}

void fragment() {
	// (the pixel's own size here, in metres; the ribs stand some 10 to 20 cm apart)
	float px_m = -VERTEX.z * 2.0 / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	float even = mode == 0 ? far_even * smoothstep(0.025, 0.11, px_m) : 0.0;
	const vec3 SPINDLE = vec3(0.36, 0.41, 0.385);
	vec3 tx = has_skin_tex ? texture(skin_tex, UV).rgb : vec3(0.72);
	float tx_detail = mix(0.84, 1.18, dot(tx, vec3(0.3333)));
	// (a rib narrower than a pixel is shaded at the pixel's middle, which lies outside it, and there the colour between silver and trough runs on past
	// both, below nothing: the far spindles were speckled black and bright green)
	vec3 v_c = clamp(v_col, vec3(0.03), vec3(0.95));
	vec3 col = v_c * tx_detail;

	if (mode == 0 && v_is_dorsal > 0.5) {
		// Silvered mirror outer spindle skin (`0xcfd4dc`) + green photosynthetic partner in sunward troughs (`0x253828`):
		// strictly zero rainbow iridescence, zero emission!
		float green_mask = clamp((v_c.g - v_c.r) * 4.5, 0.0, 1.0);
		ALBEDO = mix(col, SPINDLE, even);
		METALLIC = mix(mix(0.44, 0.04, green_mask), 0.18, even);
		ROUGHNESS = mix(mix(0.28, 0.78, green_mask), 0.60, even);
		SPECULAR = mix(mix(0.54, 0.15, green_mask), 0.30, even);
	} else {
		// Matte radiator-black inner membrane (~4.5% linear charcoal, zero glow, zero iridescence)
		// (open to the night sky it is black; folded, it is seen only between the ribs)
		ALBEDO = mix(clamp(col, vec3(0.030), vec3(0.13)), SPINDLE, even * (1.0 - clamp(work_k, 0.0, 1.0)));
		METALLIC = 0.0;
		ROUGHNESS = 0.86;
		SPECULAR = 0.10;
	}
	EMISSION = vec3(0.0);
	if (has_skin_nrm) {
		NORMAL_MAP = texture(skin_nrm, UV).rgb;
		NORMAL_MAP_DEPTH = 0.85 * (1.0 - even);
	}
}
