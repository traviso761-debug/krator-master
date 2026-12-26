// Dreamlike drifting blossom petals & sunlit golden/opalescent pollen motes for Xanadu (godot/xanadu/xa_dream_air.gd).
// Zero CPU per-frame particle simulation: 220 tiny 3D instances wrap seamlessly inside a 34x16x34 m box riding
// CAMERA_POSITION_WORLD, drifting along Atmos `atm_wind` and catching warm sun backlight.
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, specular_disabled, shadows_disabled, skip_vertex_transform;

#include "res://shaders/atmos.gdshaderinc"
#include "res://shaders/kcolour.gdshaderinc"

uniform vec3 box_ext = vec3(14.0, 6.0, 14.0);
uniform float opaline_mode = 0.0;
uniform vec2 mote_r = vec2(0.024, 0.048);     // a mote's radius, metres, the least and the most
uniform vec2 petal_r = vec2(0.050, 0.088);    // half a petal's length

varying float v_kind;      // 0 = glowing pollen/dew mote, 1 = curved silk blossom petal
varying float v_fade;
varying vec3 v_tint;
varying vec2 v_uv;
varying vec3 v_wn;

vec3 dm_hash3(float s) {
	return fract(sin(vec3(s * 12.9898, s * 78.233 + 17.1, s * 39.425 + 43.7)) * 43758.5453);
}

void vertex() {
	float id = float(INSTANCE_ID) + 1.0;
	vec3 h0 = dm_hash3(id);
	vec3 h1 = dm_hash3(id + 317.0);
	v_kind = step(0.52, h0.x);     // ~52% sunlit golden/opalescent pollen motes, ~48% drifting silk blossom petals
	vec2 w = length(atm_wind) > 1e-3 ? atm_wind : vec2(0.80, 0.35);
	float t = atm_time;

	// Drift velocity: wind advection + gentle fall on petals / slow thermal float on pollen motes
	vec3 vel = vec3(w.x * 1.15, mix(0.06, -0.34, v_kind), w.y * 1.15) * mix(0.65, 1.35, h0.y);
	vec3 span = box_ext * 2.0;
	vec3 base_p = h1 * span + vel * t;
	// 3D sinusoidal breeze eddy
	float ph = h0.z * 6.2831853;
	base_p += vec3(
		sin(t * 0.75 + ph) * 0.85,
		sin(t * 0.58 + ph * 1.3) * 0.52,
		cos(t * 0.68 + ph * 0.9) * 0.85
	);

	// Seamless world-space wrap-around centred 7.5 m ahead of the camera view frustum (world positions never swim on pan!)
	vec3 cam_fwd = -INV_VIEW_MATRIX[2].xyz;
	vec3 cam_anchor = CAMERA_POSITION_WORLD + vec3(cam_fwd.x, 0.0, cam_fwd.z) * 7.5 + vec3(0.0, 0.9, 0.0);
	vec3 rel = fract((base_p - cam_anchor) / span + vec3(0.5)) * span - box_ext;
	vec3 center_w = cam_anchor + rel;
	float dist = length(center_w - CAMERA_POSITION_WORLD);

	// Smooth near-lens & outer-box fade so motes never pop or clip the eye
	float box_edge = max(max(abs(rel.x) / box_ext.x, abs(rel.y) / box_ext.y), abs(rel.z) / box_ext.z);
	v_fade = smoothstep(1.6, 3.8, dist) * (1.0 - smoothstep(0.70, 0.98, box_edge));

	// Palette: warm golden/opalescent pollen motes & silk petals (Xanadu), or peacock-cyan / amethyst / fire-opal silica prism-motes & nacre scales (Opal Valley)
	if (opaline_mode > 0.5) {
		if (v_kind < 0.5) {
			v_tint = mix(vec3(0.44, 1.14, 1.22), vec3(1.18, 0.76, 0.36), smoothstep(0.20, 0.50, h0.x));
		} else {
			float pk_o = fract(h0.y * 3.7 + h1.x);
			vec3 o_cyan = vec3(0.54, 1.12, 1.16);
			vec3 o_violet = vec3(0.84, 0.56, 1.24);
			vec3 o_fire = vec3(1.22, 0.64, 0.38);
			v_tint = pk_o < 0.42 ? o_cyan : (pk_o < 0.74 ? o_violet : o_fire);
		}
	} else if (v_kind < 0.5) {
		v_tint = mix(vec3(1.22, 0.94, 0.44), vec3(0.72, 0.98, 1.12), smoothstep(0.25, 0.50, h0.x));
	} else {
		float pk = fract(h0.y * 3.7 + h1.x);
		vec3 p_rose = vec3(1.12, 0.42, 0.68);
		vec3 p_gold = vec3(1.18, 0.80, 0.26);
		vec3 p_lilac = vec3(0.76, 0.50, 1.14);
		v_tint = pk < 0.40 ? p_rose : (pk < 0.72 ? p_gold : p_lilac);
	}

	v_uv = UV;
	vec3 wp;
	if (v_kind < 0.5) {
		// Camera-facing soft glowing pollen mote (radius 2.4..4.8 cm)
		float r_mote = mix(mote_r.x, mote_r.y, h1.y) * v_fade;
		vec3 cam_r = INV_VIEW_MATRIX[0].xyz;
		vec3 cam_u = INV_VIEW_MATRIX[1].xyz;
		wp = center_w + (cam_r * VERTEX.x + cam_u * VERTEX.y) * r_mote;
		v_wn = normalize(CAMERA_POSITION_WORLD - center_w);
	} else {
		// Tumbling 3D curved silk blossom petal (5.0..8.8 cm)
		float sz = mix(petal_r.x, petal_r.y, h1.z) * (0.35 + 0.65 * v_fade);
		float a1 = t * mix(1.2, 2.4, h0.y) + ph;
		float a2 = t * mix(0.9, 1.8, h1.x) + ph * 1.7;
		vec3 p_loc = vec3(VERTEX.x * 0.72, VERTEX.y, VERTEX.z * 0.24) * sz;
		float c1 = cos(a1), s1 = sin(a1);
		float c2 = cos(a2), s2 = sin(a2);
		vec3 r1 = vec3(p_loc.x * c1 - p_loc.z * s1, p_loc.y, p_loc.x * s1 + p_loc.z * c1);
		vec3 r2 = vec3(r1.x, r1.y * c2 - r1.z * s2, r1.y * s2 + r1.z * c2);
		vec3 n1 = vec3(-s1, 0.0, c1);
		v_wn = normalize(vec3(n1.x, n1.y * c2 - n1.z * s2, n1.y * s2 + n1.z * c2));
		wp = center_w + r2;
	}
	if (v_fade <= 0.002) {
		wp = CAMERA_POSITION_WORLD;
	}
	VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	NORMAL = normalize((VIEW_MATRIX * vec4(v_wn, 0.0)).xyz);
}

void fragment() {
	if (v_fade <= 0.004) {
		discard;
	}
	vec2 p = v_uv * 2.0 - 1.0;
	vec3 sdir = length(atm_sun_dir) > 1e-4 ? normalize(atm_sun_dir) : vec3(0.0, 1.0, 0.0);
	float day_k = clamp(sdir.y * 3.0 + 0.20, 0.08, 1.0);
	float alpha;
	vec3 col_lin;
	vec3 em_lin;
	if (v_kind < 0.5) {
		float r2 = dot(p, p);
		alpha = pow(clamp(1.0 - r2, 0.0, 1.0), 2.2) * 0.62 * v_fade * day_k;
		col_lin = v_tint * 0.45;
		em_lin = v_tint * (1.35 * day_k);
	} else {
		// Tapered teardrop blossom petal silhouette
		vec2 q = vec2(p.x * (1.28 - 0.32 * p.y), p.y);
		float d = length(q);
		alpha = (1.0 - smoothstep(0.68, 0.98, d)) * 0.88 * v_fade;
		float sun_hit = 0.55 + 0.45 * abs(dot(v_wn, sdir));
		col_lin = v_tint * (0.42 * sun_hit * day_k);
		em_lin = v_tint * (0.34 * day_k);
	}
	if (alpha <= 0.01) {
		discard;
	}
	ALBEDO = k_albedo(col_lin);
	EMISSION = em_lin;
	ROUGHNESS = 0.45;
	ALPHA = alpha;
}
