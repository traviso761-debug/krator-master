// Godot 4.7 Forward+ Translucent Shell, Volumetric Smoke & 3D Aura Shader for Extraplanar Entities (`75-extraplanar.js` twin).
// Paired with `kchar_extraplanar_opaque.gdshader` so opaque/erosion surfaces write crisp depth while translucent shells,
// smoke plumes, backdrop halos, and 3D-orbiting particle clouds composite with zero sorting artifacts:
//   mode 2  (`fresnel_ghost`):         translucent crystal/astral shell with dispersion caustics, Clearcoat & constellations
//   mode 6  (`smoke_emitter`):         GPU-billboarded multi-puff FBM volumetric chimney/abyssal smoke & glowing embers
//   mode 7  (`neutrino_phase`):        3-flavor quantum oscillation shell, Cherenkov ionization streaks & phase tunneling
//   mode 8  (`light_array`):           counter-rotating 24-node interferometer halo & Cherenkov light-lances
//   mode 9  (`rainbow_aura`):          stained-glass rainbow dispersion corona (sub 0) + 3D diamond prism shards (sub 1)
//   mode 10 (`seraph_glyphs`):         solar-gold corona (sub 0) + 36 orbiting Enochian/Ophanim sacred sigils (sub 1)
//   mode 11 (`shifting_masks`):        16 orbiting expression-morphing Noh / Oni / Third-Eye Oracle apparition masks
//   mode 12 (`gravity_lens`):          Schwarzschild warped star-grid moat (sub 0), Doppler Einstein ring (sub 1), core micro-lens (sub 2)
//   mode 13 (`chrono_trail`):          chronometric golden-to-cyan Fresnel holographic time-echo clone
//   mode 14 (`brimstone_aura`):        crimson-soot shroud (sub 0), roaring hellfire tongues & cinders (sub 1), ground magma ring (sub 2)
//   mode 15 (`vox_shimmer`):           phase-interference mirage veil (sub 0) + twinkling prismatic refraction glints (sub 1)
//   mode 16 (`obscuring_fog`):         dark graveyard miasma carpet (sub 0) + billowing charcoal-violet fog clouds (sub 1)
//   mode 17 (`shadow_swarm`):          ink-shadow monolith shroud (sub 0) + 44 swirling winged crow silhouettes & ink shards (sub 1)
//   mode 18 (`white_tendril_flame`):   sinuous kalligraphic white-silver flame tendrils (sub 0) + starlit cobalt pool (sub 1)
//   mode 19 (`spiky_dark_array`):      crimson dread backlight (sub 0), 3-tier hooked black urchin spikes (sub 1), shadow wisps (sub 2)
//   mode 20 (`dmt_chrysanthemum`):     Kitaoka counter-phased rainbow petal pinwheel (sub 0) + kaleidoscope iris motes (sub 1)
//   mode 21 (`op_art_starburst`):      monochrome Chebyshev starburst lattice (sub 0) + floating ink-vinyl target discs (sub 1)
//   mode 22 (`hyperspace_tunnel`):     3D Chebyshev perspective corridor (sub 0) + gold-sapphire starburst mandalas (sub 1)
//   mode 23 (`op_art_wave_star`):      gold/magenta hyperbolic 6-star illusion (sub 0) + dripping molten-gold/magenta tears (sub 1)
//   mode 25 (`iridescent_polychrome`): 12-petal mother-of-pearl lotus caustics (sub 0) + hollow spectral soap-bubble orbs (sub 1)
//   mode 26 (`tolling_sonic_halo`):    bell-centered acoustic shockwaves & mist rainbow (sub 0) + scattering dark birds (sub 1)
//   mode 27 (`hologram_fracture`):     translucent master 4D Schlegel hypercube behind shoulders
//   mode 28 (`twin_wormholes`):        twin swirling golden-violet event-horizon shoulder portals + upper horizon star-bridge
//   mode 29 (`ascendant_light_veil`):  backlit sweeping gossamer wing-veil filaments & ascendant light column
//   mode 30 (`solar_corona`):          eclipse head diamond-ring corona (sub 0), 10-arch body corona (sub 1), 3D flare arcs (sub 2), ground ring (sub 3)
//   mode 34 (`chrono_gears`):          trailing golden-cyan clockwork escapement gears & ticks
shader_type spatial;
render_mode cull_disabled, depth_draw_never, blend_mix;

#include "res://krator/character/kchar_push.gdshaderinc"

uniform sampler2D tex : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform int kx_mode = 2;
uniform float kx_sub_mode = 0.0;
uniform int kx_billboard = 0;       // 0=3D mesh, 1=view-aligned disc, 2=ground XZ plane, 3=3D particle cloud
uniform int kx_cloud_motion = 0;    // 0=smoke_emitter, 1=orbit_ring, 2=radial_plume, 3=linear_stream
uniform float kx_no_push = 0.0;

uniform float kx_time = 0.0;
uniform float kx_power_use = 0.0;
uniform float kx_phase_fade = 1.0;

// Linear RGB colors
uniform vec3 kx_col_a = vec3(0.05, 0.08, 0.16);
uniform vec3 kx_col_b = vec3(0.42, 0.95, 1.0);
uniform vec3 kx_col_c = vec3(0.72, 0.52, 1.0);
uniform vec3 kx_col_d = vec3(1.0, 0.72, 0.29);

uniform float kx_scale = 1.0;
uniform vec2 kx_quad_aspect = vec2(1.0, 1.0);
uniform float kx_z_off = -0.14;
uniform float kx_v0 = 0.0;
uniform float kx_v1 = 1.0;

uniform float kx_opacity = 0.62;
uniform float kx_power = 2.2;
uniform float kx_gain = 1.65;
uniform float kx_prism = 0.0;
uniform float kx_constellation = 0.0;
uniform float kx_swirl = 0.0;

// Smoke & particle cloud dynamics
uniform float kx_rate = 0.36;
uniform float kx_size0 = 0.10;
uniform float kx_size1 = 0.32;
uniform vec3 kx_drift = vec3(0.24, 0.54, -0.06);
uniform float kx_spread = 0.06;
uniform float kx_climb = 0.25;
uniform float kx_rot_speed = 0.0;
uniform float kx_tilt_amp = 0.0;

varying vec3 v_kx_fig;
varying vec2 v_uv_b;
varying float v_age;
varying float v_seed;
varying float v_fade;
varying float v_extra;
varying float v_sgn;
varying float v_floor_fade;
varying float v_w4;
varying float v_hue;

float kx_hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float kx_noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(kx_hash12(i), kx_hash12(i + vec2(1.0, 0.0)), f.x),
		mix(kx_hash12(i + vec2(0.0, 1.0)), kx_hash12(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float kx_fbm2(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	mat2 rot = mat2(vec2(0.80, 0.60), vec2(-0.60, 0.80));
	for (int i = 0; i < 4; i++) {
		v += a * kx_noise2(p);
		p = rot * p * 2.03 + vec2(17.1, 31.7);
		a *= 0.5;
	}
	return v;
}

float kx_star_layer(vec2 p, float scale, float density, float t) {
	vec2 gv = fract(p * scale) - 0.5;
	vec2 id = floor(p * scale);
	float h = kx_hash12(id);
	if (h < 1.0 - density) {
		return 0.0;
	}
	vec2 off = vec2(fract(h * 19.31), fract(h * 47.73)) - 0.5;
	float d = length(gv - off * 0.68);
	float tw = 0.68 + 0.32 * sin(t * (2.2 + 4.0 * fract(h * 11.7)) + h * 62.8);
	return exp(-d * 26.0) * tw;
}

vec3 kx_spectrum(float h) {
	return clamp(0.54 + 0.46 * cos(6.2831853 * (h + vec3(0.0, 0.33333, 0.66667))), 0.0, 1.0);
}

float kx_seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a, ba = b - a;
	float h = clamp(dot(pa, ba) / max(dot(ba, ba), 1e-5), 0.0, 1.0);
	return length(pa - ba * h);
}

float kx_ring(vec2 p, float r) {
	return abs(length(p) - r);
}

// All 8Sacred Enochian / Ophanim Celestial Glyphs from `75-extraplanar.js`
float kx_sacred_glyph(vec2 p, float gid) {
	float d = 10.0;
	vec2 ap = vec2(abs(p.x), p.y);
	int g = int(mod(floor(gid + 0.5), 8.0));
	if (g == 0) {
		float lid = abs(abs(p.y) - max(0.0, 0.28 - p.x * p.x * 1.15));
		d = min(lid, min(kx_ring(p, 0.14), length(p) - 0.045));
		d = min(d, min(kx_seg(ap, vec2(0.32, 0.06), vec2(0.68, 0.24)), kx_seg(ap, vec2(0.30, -0.05), vec2(0.64, -0.18))));
	} else if (g == 1) {
		for (int k = 0; k < 2; k++) {
			float s = k == 0 ? 1.0 : -1.0;
			vec2 v0 = vec2(0.0, 0.56 * s), v1 = vec2(0.485, -0.28 * s), v2 = vec2(-0.485, -0.28 * s);
			d = min(d, min(kx_seg(p, v0, v1), min(kx_seg(p, v1, v2), kx_seg(p, v2, v0))));
		}
		d = min(d, kx_ring(p, 0.62));
	} else if (g == 2) {
		d = min(kx_ring(p, 0.56), kx_ring(p, 0.32));
		d = min(d, min(kx_seg(p, vec2(-0.66, 0.0), vec2(0.66, 0.0)), kx_seg(p, vec2(0.0, -0.66), vec2(0.0, 0.66))));
		d = min(d, abs(abs(p.x) + abs(p.y) - 0.22));
	} else if (g == 3) {
		d = min(kx_seg(p, vec2(0.0, -0.64), vec2(0.0, 0.64)), min(kx_ring(p - vec2(0.0, 0.22), 0.26), kx_ring(ap - vec2(0.22, -0.14), 0.24)));
	} else if (g == 4) {
		d = min(kx_seg(p, vec2(-0.36, -0.56), vec2(-0.36, 0.52)), kx_seg(p, vec2(-0.36, 0.52), vec2(0.38, 0.52)));
		d = min(d, min(kx_seg(p, vec2(0.38, 0.52), vec2(-0.12, 0.02)), kx_seg(p, vec2(-0.12, 0.02), vec2(0.42, -0.54))));
		d = min(d, length(p - vec2(0.24, 0.16)) - 0.055);
	} else if (g == 5) {
		d = abs(max(abs(p.x), abs(p.y)) - 0.42);
		d = min(d, min(abs((abs(p.x) + abs(p.y)) * 0.7071 - 0.42), kx_ring(p, 0.16)));
	} else if (g == 6) {
		d = min(kx_ring(p - vec2(0.0, -0.06), 0.46), kx_ring(p - vec2(0.0, 0.12), 0.36));
		d = min(d, min(kx_seg(p, vec2(0.0, -0.58), vec2(0.0, 0.62)), kx_seg(ap, vec2(0.0, 0.42), vec2(0.26, 0.20))));
	} else {
		d = min(kx_ring(vec2(p.x * 1.45, p.y * 0.82), 0.56), kx_seg(p, vec2(-0.22, 0.32), vec2(0.22, 0.32)));
		d = min(d, min(kx_seg(p, vec2(0.0, 0.32), vec2(0.0, -0.04)), kx_ring(p - vec2(0.0, -0.26), 0.14)));
	}
	return smoothstep(0.052, 0.012, d) + exp(-max(d, 0.0) * 8.5) * 0.58;
}

float kx_urchin_tier(float ang, float r, float count, float seed_off, float r_min, float r_span, float base_w) {
	float u = (ang + 3.14159265) / 6.2831853 * count;
	float id = floor(u);
	float h = kx_hash12(vec2(mod(id, count), seed_off));
	float h2 = kx_hash12(vec2(mod(id, count), seed_off + 5.3));
	float max_r = r_min + r_span * pow(h, 0.65);
	if (r > max_r) {
		return 0.0;
	}
	float bend = (h2 - 0.5) * 0.24 * (r * r);
	float sec = abs(fract(u + bend) - 0.5) * 2.0;
	float t = clamp((r - 0.08) / max(max_r - 0.08, 0.05), 0.0, 1.0);
	float w = max(0.035, base_w * pow(1.0 - t, 1.35));
	return smoothstep(w, w * 0.18, sec);
}

float kx_head_prom_arch(vec2 p, float a0, float span, float h_max, float t, float ph, float turb) {
	float c = cos(a0), s = sin(a0);
	vec2 q = mat2(vec2(c, s), vec2(-s, c)) * p;
	if (q.x < 0.16) { return 0.0; }
	float u = clamp(q.y / max(span, 0.02), -1.2, 1.2);
	if (abs(u) > 1.05) { return 0.0; }
	float r_target = 0.206 + (h_max + 0.035 * (turb - 0.5)) * max(0.0, 1.0 - u * u);
	float d = abs(length(q) - r_target);
	float flow = 0.62 + 0.38 * sin(u * 8.5 - t * 4.2 + ph + turb * 3.0);
	return exp(-d * (48.0 + 26.0 * abs(u))) * (1.0 - smoothstep(0.84, 1.05, abs(u))) * flow;
}

float kx_body_prom_loop(vec2 p, vec2 root, vec2 out_dir, float span_y, float arch_out, float t, float ph, float turb) {
	vec2 tang = vec2(-out_dir.y, out_dir.x);
	vec2 rel = p - root;
	float u = dot(rel, tang) / max(span_y, 0.03);
	float h = dot(rel, out_dir);
	if (abs(u) > 1.08 || h < -0.02) { return 0.0; }
	float want_h = (arch_out + 0.045 * (turb - 0.5)) * max(0.0, 1.0 - u * u);
	float d = abs(h - want_h);
	float surge = 0.58 + 0.42 * sin(u * 8.5 - t * 4.4 + ph + turb * 3.5);
	return exp(-d * (34.0 + 28.0 * abs(u))) * (1.0 - smoothstep(0.82, 1.08, abs(u))) * surge;
}

vec3 kx_proj_4d_tr(vec4 v, float t, vec4 ib, out float w_out) {
	float a_xw = t * ib.x + ib.y;
	float a_zw = t * (ib.x * 0.68) + ib.y * 1.73;
	float a_yw = sin(t * 0.52 + ib.y) * 0.58;
	float c1 = cos(a_xw), s1 = sin(a_xw);
	v.xw = mat2(vec2(c1, -s1), vec2(s1, c1)) * v.xw;
	float c2 = cos(a_zw), s2 = sin(a_zw);
	v.zw = mat2(vec2(c2, -s2), vec2(s2, c2)) * v.zw;
	float c3 = cos(a_yw), s3 = sin(a_yw);
	v.yw = mat2(vec2(c3, -s3), vec2(s3, c3)) * v.yw;
	float r_y = t * 0.36 * (ib.z >= 0.0 ? 1.0 : -1.0) + ib.w * 6.2831853;
	float r_x = 0.44 + 0.24 * sin(t * 0.43 + ib.y);
	float cy = cos(r_y), sy = sin(r_y), cx = cos(r_x), sx = sin(r_x);
	v.xz = mat2(vec2(cy, -sy), vec2(sy, cy)) * v.xz;
	v.yz = mat2(vec2(cx, -sx), vec2(sx, cx)) * v.yz;
	w_out = v.w;
	return v.xyz * (1.58 / (2.58 - v.w));
}

void vertex() {
	v_uv_b = UV;
	v_age = 0.0;
	v_seed = 0.0;
	v_fade = 1.0;
	v_extra = 0.0;
	v_sgn = 1.0;
	v_floor_fade = 1.0;
	v_w4 = 0.0;
	v_hue = 0.0;

	if (kx_mode == 27 && kx_billboard == 0) {
		// Backdrop translucent master 4D Schlegel Tesseract
		vec4 ib = vec4(UV.x, UV.y, UV2.x, UV2.y);
		float w_a = 0.0, w_b = 0.0, w_mid = 0.0;
		vec3 p_a = kx_proj_4d_tr(CUSTOM0, kx_time, ib, w_a);
		vec3 local_pos = vec3(0.0);
		vec3 local_nrm = vec3(0.0, 1.0, 0.0);
		if (CUSTOM2.w > 0.0) {
			vec3 p_b = kx_proj_4d_tr(CUSTOM1, kx_time, ib, w_b);
			w_mid = mix(w_a, w_b, CUSTOM2.x);
			float persp_r = CUSTOM2.w * (1.58 / (2.58 - w_mid));
			vec3 seg = p_b - p_a;
			float seg_l = length(seg);
			vec3 t_ax = seg_l > 1e-5 ? (seg / seg_l) : vec3(0.0, 1.0, 0.0);
			vec3 up_r = abs(t_ax.y) < 0.88 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0);
			vec3 n_ax = normalize(cross(up_r, t_ax));
			vec3 b_ax = cross(t_ax, n_ax);
			local_nrm = normalize(n_ax * CUSTOM2.y + b_ax * CUSTOM2.z);
			local_pos = (mix(p_a, p_b, CUSTOM2.x) + local_nrm * persp_r) * CUSTOM3.w;
		} else {
			w_mid = w_a;
			float persp_r = (-CUSTOM2.w) * (1.58 / (2.58 - w_a));
			local_nrm = normalize(CUSTOM2.xyz);
			local_pos = (p_a + local_nrm * persp_r) * CUSTOM3.w;
		}
		VERTEX = vec3(0.0, CUSTOM3.z, kx_z_off) + local_pos;
		NORMAL = local_nrm;
		v_w4 = w_mid;
		v_hue = fract(ib.w + kx_time * 0.09);
		v_kx_fig = VERTEX;
	} else if (kx_billboard == 1) {
		// View-aligned single backdrop halo / lens disc
		vec2 uv_n = vec2(UV.x, clamp((UV.y - kx_v0) / max(kx_v1 - kx_v0, 1e-4), 0.0, 1.0));
		v_uv_b = uv_n;
		float dyn_sc = kx_scale;
		if (kx_mode == 12) {
			float pwr = clamp(kx_power_use, 0.0, 1.5);
			dyn_sc = kx_sub_mode > 1.5 ? (0.28 + 0.16 * pwr) : kx_scale * (0.94 + 0.56 * pwr);
		}
		vec2 off2 = (uv_n - 0.5) * 2.0 * kx_quad_aspect * dyn_sc;
		vec3 cam_r = normalize(INV_VIEW_MATRIX[0].xyz);
		vec3 cam_u = normalize(INV_VIEW_MATRIX[1].xyz);
		vec3 cam_b = normalize(INV_VIEW_MATRIX[2].xyz);
		float fig_sc = max(length(MODEL_MATRIX[0].xyz), 0.01);
		vec3 c_world = MODEL_MATRIX[3].xyz;
		vec3 w_pos = c_world + (cam_r * off2.x + cam_u * off2.y + cam_b * kx_z_off) * fig_sc;
		v_floor_fade = smoothstep(0.02, 0.28, w_pos.y);
		mat4 inv_m = inverse(MODEL_MATRIX);
		VERTEX = (inv_m * vec4(w_pos, 1.0)).xyz;
		NORMAL = normalize((inv_m * vec4(cam_b, 0.0)).xyz);
		v_kx_fig = VERTEX;
	} else if (kx_billboard == 2) {
		// Flat ground-ring / miasma carpet XZ plane
		v_uv_b = UV;
		v_kx_fig = VERTEX;
	} else if (kx_billboard == 3) {
		// 3D Multi-Quad Billboard Particle Cloud (`CUSTOM0` = a0, `CUSTOM1` = a1)
		vec4 a0 = CUSTOM0;
		vec4 a1 = CUSTOM1;
		vec3 c_pos = vec3(0.0);
		vec2 corner = vec2(0.0);

		if (kx_cloud_motion == 0) {
			// Volumetric chimney / abyssal smoke emitter (`mode 6`)
			float age = fract(a0.x + kx_time * kx_rate);
			float seed = a0.y;
			float ang0 = seed * 6.2831853;
			float turb = age * kx_spread;
			c_pos = kx_drift * pow(age, 1.12);
			c_pos.x += cos(ang0 + age * 5.2 - kx_time * 1.9) * turb + sin(age * 8.4 - kx_time * 2.5 + seed * 9.0) * turb * 0.65;
			c_pos.z += sin(ang0 + age * 4.8 - kx_time * 1.7) * turb * 0.85;
			c_pos.y += sin(seed * 19.0 + kx_time * 2.1) * 0.012 * age;
			float sz = mix(kx_size0, kx_size1, pow(age, 0.78)) * a0.z;
			float rot = ang0 + a0.w * age * 2.2;
			vec2 c = (UV - 0.5) * sz;
			corner = mat2(vec2(cos(rot), sin(rot)), vec2(-sin(rot), cos(rot))) * c;
			v_age = age;
			v_seed = seed;
			v_sgn = a0.w;
			v_fade = smoothstep(0.0, 0.12, age) * (1.0 - smoothstep(0.48, 1.0, age));
		} else if (kx_cloud_motion == 1) {
			// 3D Orbiting / Bobbing Halo Ring Cloud (`seraph_glyphs`, `shifting_masks`, `rainbow_aura` shards, motes, discs, bubbles)
			float seed = a1.x;
			float l_rate = a1.y;
			float orb_spd = a1.z;
			v_extra = a1.w;
			v_seed = seed;
			float phase = l_rate > 0.001 ? fract(seed + kx_time * l_rate) : 0.5;
			v_age = phase;
			v_fade = l_rate > 0.001 ? (smoothstep(0.0, 0.25, phase) * (1.0 - smoothstep(0.62, 1.0, phase))) : 1.0;
			float ang = a0.x + kx_time * orb_spd;
			float rad = a0.y * (1.0 + 0.10 * sin(kx_time * 1.7 + a0.x));
			float bob = sin(kx_time * 1.75 + seed * 6.2831853) * 0.055;
			float y_dr = l_rate > 0.001 ? (phase - 0.5) * kx_climb : 0.0;
			c_pos = vec3(cos(ang) * rad, a0.z + bob + y_dr, sin(ang) * rad);
			float rot = kx_rot_speed * kx_time * (orb_spd >= 0.0 ? 1.0 : -1.0) + sin(kx_time * 1.4 + seed * 12.0) * kx_tilt_amp;
			vec2 c = (UV - 0.5) * 2.0 * a0.w * kx_quad_aspect;
			corner = mat2(vec2(cos(rot), sin(rot)), vec2(-sin(rot), cos(rot))) * c;
			v_hue = fract(seed + kx_time * 0.22 + phase * 0.25);
		} else if (kx_cloud_motion == 2) {
			// Radial Rising / Outward-Expanding Plume Cloud (`brimstone`, `fog`, `crows`, `white_flame`, `urchin_wisps`, `tears`, `birds`, `solar_sparks`)
			float seed = a1.x;
			float rate = a1.y;
			float dir_s = a1.z;
			v_extra = a1.w;
			v_seed = seed;
			v_sgn = dir_s;
			float age = fract(seed + kx_time * rate);
			v_age = age;
			v_fade = smoothstep(0.0, 0.16, age) * (1.0 - smoothstep(0.56, 1.0, age));
			float ang = a0.x + age * kx_swirl * dir_s;
			float r_out = a0.y + age * kx_spread;
			float y_mov = (kx_mode == 23 ? (v_extra > 0.5 ? 1.0 : -1.0) : 1.0) * age * kx_climb;
			c_pos = vec3(cos(ang) * r_out, a0.z + y_mov, sin(ang) * r_out);
			float rot = kx_rot_speed * kx_time * dir_s + sin(kx_time * 2.0 + seed * 6.283) * kx_tilt_amp;
			float age_sc = kx_mode == 16 ? (0.85 + 0.45 * age) : (1.06 - 0.30 * age);
			vec2 c = (UV - 0.5) * 2.0 * a0.w * kx_quad_aspect * age_sc;
			corner = mat2(vec2(cos(rot), sin(rot)), vec2(-sin(rot), cos(rot))) * c;
		} else {
			// Linear Drift / Twinkle Cloud (`vox_shimmer` glints, `chrono_gears`)
			float seed = a1.x;
			float rate = a1.y;
			float dir_s = a1.z;
			v_extra = a1.w;
			v_seed = seed;
			v_sgn = dir_s;
			float age = fract(seed + kx_time * rate);
			v_age = age;
			if (kx_mode == 15) {
				float tw = pow(0.5 + 0.5 * sin(kx_time * rate * 2.8 + seed * 18.0), 3.0);
				v_fade = tw;
				c_pos = a0.xyz + vec3(sin(kx_time * 2.2 + seed * 9.0) * 0.04, cos(kx_time * 1.7 + seed * 7.0) * 0.04, 0.0);
				corner = (UV - 0.5) * 2.0 * kx_quad_aspect * a0.w * (0.65 + 0.55 * tw);
				v_hue = fract(a1.w + kx_time * 0.18);
			} else {
				v_fade = smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.48, 1.0, age));
				c_pos = a0.xyz + kx_drift * age + vec3(sin(age * 4.0 + seed * 6.283) * 0.08, 0.0, 0.0);
				float rot = kx_time * 2.4 * dir_s + seed * 6.283;
				vec2 c = (UV - 0.5) * 2.0 * a0.w * (1.05 - 0.40 * age);
				corner = mat2(vec2(cos(rot), sin(rot)), vec2(-sin(rot), cos(rot))) * c;
			}
		}

		vec3 cam_r = normalize(INV_VIEW_MATRIX[0].xyz);
		vec3 cam_u = normalize(INV_VIEW_MATRIX[1].xyz);
		vec3 cam_b = normalize(INV_VIEW_MATRIX[2].xyz);
		float fig_sc = max(length(MODEL_MATRIX[0].xyz), 0.01);
		vec3 c_world = (MODEL_MATRIX * vec4(c_pos, 1.0)).xyz;
		vec3 w_pos = c_world + (cam_r * corner.x + cam_u * corner.y + cam_b * kx_z_off) * fig_sc;
		mat4 inv_m = inverse(MODEL_MATRIX);
		VERTEX = (inv_m * vec4(w_pos, 1.0)).xyz;
		NORMAL = normalize((inv_m * vec4(cam_b, 0.0)).xyz);
		v_kx_fig = c_pos;
	} else {
		// 3D Skinned or Kinetic Translucent Mesh (`mode 2, 7, 13`)
		if (kx_no_push < 0.5) {
			kc_push(VERTEX, NORMAL, CUSTOM1.x, CUSTOM1.y);
		}
		v_kx_fig = VERTEX;
	}
}

void fragment() {
	vec3 base_tex = texture(tex, UV).rgb;
	vec3 n_f = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	if (!FRONT_FACING && kx_billboard == 0) {
		n_f = -n_f;
		NORMAL = n_f;
	}
	float ndv = clamp(abs(dot(n_f, normalize(VIEW))), 0.0, 1.0);
	float ph_mul = clamp(kx_phase_fade, 0.05, 1.0);

	if (kx_mode == 2) {
		// Translucent Crystal / Astral Fresnel Shell (`fresnel_ghost`)
		float fres = pow(1.0 - ndv, kx_power);
		float shimmer = 0.86 + 0.14 * sin(kx_time * 2.8 + v_kx_fig.y * 14.0 + v_kx_fig.x * 9.0);
		vec3 rim_c = kx_col_b;
		if (kx_prism > 0.01) {
			vec3 spec = 0.5 + 0.5 * cos(ndv * 6.8 + v_kx_fig.y * 16.0 - kx_time * 1.45 + vec3(0.0, 2.094, 4.188));
			rim_c = mix(rim_c, mix(kx_col_b, kx_col_c, spec.r) * (0.78 + 0.72 * spec), kx_prism);
		}
		vec3 body_c = mix(base_tex * 0.45, kx_col_a, 0.72);
		vec3 extra_em = vec3(0.0);
		if (kx_constellation > 1.5) {
			float tex_lum = max(base_tex.r, max(base_tex.g, base_tex.b));
			body_c = mix(mix(base_tex * 0.85, kx_col_a, 0.55), vec3(0.92, 0.95, 1.0), smoothstep(0.26, 0.62, tex_lum));
		}
		if (kx_constellation > 0.01) {
			vec2 cp = vec2(atan(v_kx_fig.x, v_kx_fig.z) * 2.4, v_kx_fig.y * 7.5);
			float line_m = 1.0 - smoothstep(0.030, 0.088, abs(sin(cp.x * 3.0 + kx_fbm2(cp * 1.4) * 4.2)));
			float stars = kx_star_layer(cp, 3.2, 0.28, kx_time);
			extra_em = (kx_col_c * line_m * 0.65 + kx_col_b * stars * 1.55) * min(kx_constellation, 1.0);
		}
		ALBEDO = body_c;
		ROUGHNESS = 0.16;
		METALLIC = 0.15;
		CLEARCOAT = kx_prism > 0.2 ? 0.82 : 0.45;
		CLEARCOAT_ROUGHNESS = 0.08;
		EMISSION = rim_c * fres * kx_gain * shimmer + extra_em;
		ALPHA = clamp(mix(kx_opacity, min(0.99, kx_opacity + 0.52), fres), 0.08, 0.99) * ph_mul;

	} else if (kx_mode == 6) {
		// Volumetric Multi-Puff Chimney / Abyssal Smoke Plume (`smoke_emitter`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0 || v_fade < 0.005) { discard; }
		vec2 base_np = p * 1.75 + vec2(v_seed * 13.7, v_seed * 29.1 - kx_time * 0.42 * v_sgn);
		vec2 warp = vec2(kx_fbm2(base_np * 1.35), kx_fbm2(base_np * 1.35 + vec2(5.2, 1.3))) - 0.5;
		float n = kx_fbm2(base_np * 2.35 + warp * 1.55);
		float n2 = kx_fbm2(base_np * 3.8 - vec2(kx_time * 0.32, v_age * 2.2));
		float billow = smoothstep(0.96, 0.16, r + (n - 0.5) * 0.78 + (n2 - 0.5) * 0.34);
		float cinder = kx_star_layer(p * 0.45 + vec2(v_seed * 7.1, -v_age * 0.8), 9.0, 0.18, kx_time * 2.4)
			* (1.0 - smoothstep(0.55, 0.98, r)) * (1.0 - v_age * 0.6);
		float a = clamp(billow * v_fade * kx_opacity * 0.76 + cinder * 0.55, 0.0, 0.95);
		if (a < 0.008) { discard; }
		vec3 soot = mix(kx_col_a, kx_col_b, smoothstep(0.32, 0.95, v_age) * (0.38 + 0.62 * (1.0 - n)));
		float ember = (1.0 - smoothstep(0.0, 0.34, v_age)) * (1.0 - smoothstep(0.0, 0.68, r)) * smoothstep(0.42, 0.80, n2);
		vec3 col = soot + kx_col_c * (ember * 1.85 + cinder * 1.55 * (1.0 - v_age)) / max(a, 0.12);
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = a;

	} else if (kx_mode == 7) {
		// Quantum Flavor-Oscillating Neutrino Phantom Phase-Shell (`neutrino_phase`)
		float fres = pow(1.0 - ndv, kx_power);
		float az = atan(v_kx_fig.x, v_kx_fig.z);
		float w_e  = 0.5 + 0.5 * sin(v_kx_fig.y * 14.0 - kx_time * 3.8 + az * 2.0);
		float w_mu = 0.5 + 0.5 * sin(v_kx_fig.y * 19.5 - kx_time * 5.1 - az * 3.0 + 2.094);
		float w_ta = 0.5 + 0.5 * sin(v_kx_fig.y * 11.0 + kx_time * 2.9 + kx_fbm2(vec2(az * 2.2, v_kx_fig.y * 5.5 - kx_time * 0.9)) * 4.2);
		vec3 flavor_c = normalize(vec3(0.001) + kx_col_b * (0.45 + w_e) + kx_col_c * (0.35 + w_mu) + kx_col_d * (0.35 * w_ta * w_ta)) * (0.85 + 0.55 * w_e);
		vec2 trk_uv = vec2(az * 7.64, v_kx_fig.y * 3.4 - kx_time * 3.6);
		float trk_h = kx_hash12(vec2(floor(trk_uv.x), floor(trk_uv.y)));
		float trk_x = abs(fract(trk_uv.x) - (0.2 + 0.6 * fract(trk_h * 17.3)));
		float trk_y = smoothstep(0.95, 0.15, fract(trk_uv.y + fract(trk_h * 31.7)));
		float streak = trk_h > 0.58 ? exp(-trk_x * 36.0) * trk_y : 0.0;
		float v_spark = kx_star_layer(vec2(az * 2.2, v_kx_fig.y * 6.0 - kx_time * 0.5), 4.0, 0.30, kx_time * 3.2);
		float tunnel = 0.72 + 0.28 * sin(v_kx_fig.y * 24.0 - kx_time * 6.2 + kx_noise2(vec2(az * 3.0, kx_time * 1.8)) * 3.5);
		ALBEDO = mix(base_tex * 0.30, kx_col_a, 0.76) + flavor_c * 0.28;
		ROUGHNESS = 0.14;
		CLEARCOAT = 0.65;
		EMISSION = mix(kx_col_b, flavor_c, 0.38) * fres * kx_gain * (0.88 + 0.22 * w_e) + kx_col_b * (streak * 1.85 + v_spark * 1.55);
		ALPHA = clamp(mix(kx_opacity * tunnel, min(0.98, kx_opacity + 0.54), fres) + streak * 0.35, 0.12, 0.98);

	} else if (kx_mode == 8) {
		// Counter-Rotating Photonic Interferometer Light Array (`light_array`, `blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0 || r < 0.24) { discard; }
		float ang = atan(p.y, p.x);
		float spin = abs(kx_swirl) > 0.001 ? kx_swirl : 1.0;
		float pulse = 0.5 + 0.5 * sin(kx_time * 3.4 + spin * 1.1);
		float r_b = r / (0.955 + 0.045 * pulse);
		float a1 = ang - kx_time * 0.72 * spin;
		float idx1 = floor(a1 * 24.0 / 6.2831853);
		float sec1 = (fract(a1 * 24.0 / 6.2831853 + 0.5) - 0.5) * (6.2831853 / 24.0) * r_b;
		float d_bead1 = length(vec2(sec1, r_b - 0.50));
		float wv1 = 0.35 + 0.65 * pow(0.5 + 0.5 * sin(idx1 * 0.7854 - kx_time * 5.4), 2.0);
		float beads1 = (exp(-d_bead1 * 105.0) * 2.0 + exp(-d_bead1 * 28.0) * 0.42) * wv1;

		float a2 = ang + kx_time * 0.52 * spin;
		float arcs = exp(-abs(r_b - 0.63) * 115.0) * smoothstep(0.05, 0.28, sin(a2 * 8.0)) * (0.75 + 0.45 * pulse);
		float ticks = exp(-abs(r_b - 0.58) * 85.0) * pow(max(0.0, cos(a2 * 48.0)), 20.0) * (0.55 + 0.45 * pulse);

		float a3 = ang - kx_time * 0.42 * spin;
		float idx3 = floor(a3 * 16.0 / 6.2831853);
		float sec3 = (fract(a3 * 16.0 / 6.2831853 + 0.5) - 0.5) * (6.2831853 / 16.0) * r_b;
		float d_bead3 = length(vec2(sec3, r_b - 0.76));
		float wv3 = 0.40 + 0.60 * pow(0.5 + 0.5 * cos(idx3 * 1.178 - kx_time * 4.2), 2.0);
		float beads3 = (exp(-d_bead3 * 95.0) * 1.65 + exp(-d_bead3 * 26.0) * 0.38) * wv3;
		float rim_wave = exp(-abs(r_b - (0.76 + 0.016 * sin(ang * 8.0 + kx_time * 4.0 * spin))) * 110.0) * (0.45 + 0.40 * sin(ang * 4.0 - kx_time * 3.6));

		float len_mod = 0.84 + 0.11 * sin(a3 * 4.0 + kx_time * 4.4);
		float fine_rays = exp(-abs(sin(a3 * 16.0)) * 46.0 * r_b) * smoothstep(0.44, 0.54, r_b) * (1.0 - smoothstep(len_mod - 0.14, len_mod, r_b)) * (0.55 + 0.45 * wv3);
		float main_rays = exp(-abs(sin(a2 * 4.0)) * 62.0 * r_b) * smoothstep(0.40, 0.52, r_b) * (1.0 - smoothstep(0.82, 0.97, r_b)) * (0.65 + 0.55 * pulse);
		float edge_fade = smoothstep(0.26, 0.42, r) * (1.0 - smoothstep(0.88, 0.99, r));
		float soft_halo = exp(-pow((r_b - 0.63) * 6.5, 2.0)) * 0.14 * (0.7 + 0.3 * pulse);

		vec3 col = (kx_col_b * (arcs * 1.1 + ticks * 0.9 + fine_rays + soft_halo)
			+ kx_col_c * (rim_wave + soft_halo * 0.85)
			+ kx_col_d * (beads3 * 0.55)
			+ kx_col_a * (beads1 + beads3 * 0.8 + main_rays)) * edge_fade * (kx_gain * 0.72);
		if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;

	} else if (kx_mode == 9) {
		// Prism Matriarch Rainbow Dispersion Corona (sub 0) + 28 Orbiting Diamond Prism Shards (sub 1) (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		vec3 col = vec3(0.0);
		if (kx_sub_mode < 0.5) {
			p.y *= 0.84;
			float r = length(p);
			if (r > 1.0) { discard; }
			float ang = atan(p.y, p.x);
			float n = kx_fbm2(p * 2.6 + vec2(kx_time * 0.22, -kx_time * 0.34));
			float hue = fract(ang / 6.2831853 - kx_time * 0.20 + r * 0.75 + (n - 0.5) * 0.35);
			vec3 spec1 = kx_spectrum(hue);
			vec3 spec2 = kx_spectrum(hue + 0.18);
			float rays = pow(0.5 + 0.5 * sin(ang * 14.0 - kx_time * 1.35 + n * 3.2), 3.0) * smoothstep(0.18, 0.44, r) * (1.0 - smoothstep(0.55, 0.98, r));
			float rings = exp(-abs(r - 0.46 - 0.04 * sin(kx_time * 2.2 + ang * 3.0)) * 24.0) * 0.52
				+ exp(-abs(r - 0.68 + 0.03 * cos(kx_time * 1.8 - ang * 4.0)) * 18.0) * 0.40;
			float veil = smoothstep(0.12, 0.38, r) * pow(max(0.0, 1.0 - r), 1.65) * (0.52 + 0.48 * n);
			col = (spec1 * (veil * 0.68 + rays * 0.88) + spec2 * rings + vec3(1.0, 0.98, 0.95) * (rays * 0.20)) * (kx_gain * 0.78);
		} else {
			float d = abs(p.x) * 1.35 + abs(p.y) * 0.85;
			float diamond = smoothstep(0.95, 0.08, d);
			float core = exp(-length(p) * 5.0);
			vec3 spec = kx_spectrum(v_hue + p.y * 0.25);
			col = (spec * diamond * 0.68 + vec3(1.0) * core * 0.38) * sin(v_age * 3.14159265) * 0.95;
		}
		if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;

	} else if (kx_mode == 10) {
		// Ophanim Seraph Solar-Gold Halo (sub 0) + 36 Orbiting Sacred Glyphs (sub 1) (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		vec3 col = vec3(0.0);
		if (kx_sub_mode < 0.5) {
			float ang = atan(p.y, p.x);
			float pulse = 0.86 + 0.14 * sin(kx_time * 2.4);
			float corona = smoothstep(0.24, 0.46, r) * pow(max(0.0, 1.0 - r), 2.1) * pulse;
			float ring1 = exp(-abs(r - 0.56) * 62.0) * (0.45 + 0.55 * smoothstep(0.1, 0.6, sin(ang * 12.0 + kx_time * 0.9)));
			float ring2 = exp(-abs(r - 0.78) * 70.0) * (0.40 + 0.60 * smoothstep(0.1, 0.6, cos(ang * 18.0 - kx_time * 0.7)));
			float rays = pow(0.5 + 0.5 * cos(ang * 8.0 - kx_time * 0.5), 7.0) * smoothstep(0.32, 0.50, r) * (1.0 - smoothstep(0.66, 0.98, r));
			col = (vec3(1.0, 0.72, 0.12) * (corona * 0.40 + rays * 0.44) + vec3(1.0, 0.93, 0.62) * (ring1 * 0.68 + ring2 * 0.55)) * kx_gain;
		} else {
			if (v_fade < 0.01) { discard; }
			float g = kx_sacred_glyph(p, v_extra);
			float soft_halo = exp(-r * 3.8) * 0.045;
			col = (mix(vec3(1.0, 0.72, 0.10), vec3(1.0, 0.94, 0.70), clamp(g * 0.65, 0.0, 1.0)) * g + vec3(1.0, 0.72, 0.10) * soft_halo) * v_fade * 1.15;
		}
		if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;

	} else if (kx_mode == 11) {
		// Chorus of Seven Masks: 16 Orbiting Expression-Morphing Noh / Oni / Oracle Apparition Masks (`blend_mix`)
		if (v_fade < 0.01) { discard; }
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float taper = 1.0 + 0.28 * (-p.y) + 0.14 * max(0.0, -p.y);
		vec2 mp = vec2(p.x * taper * 1.18, p.y * 0.96);
		float r2 = dot(mp, mp);
		float morph_t = 0.5 + 0.5 * sin(kx_time * 0.95 + v_seed * 18.85);
		float morph_u = 0.5 + 0.5 * cos(kx_time * 0.67 + v_seed * 9.42);
		vec2 hp = vec2(abs(p.x) - 0.44 - (p.y - 0.55) * 0.35, p.y - 0.68);
		float horn = (p.y > 0.45 && p.y < 0.95) ? smoothstep(0.11 * (1.0 - (p.y - 0.45) * 1.6), 0.02, abs(hp.x)) * morph_t : 0.0;
		float silhouette = clamp(smoothstep(0.84, 0.70, r2) + horn, 0.0, 1.0);
		if (silhouette < 0.01) { discard; }
		vec3 nrm = normalize(vec3(mp.x * 1.25, mp.y * 0.85, sqrt(max(0.06, 0.86 - r2))));
		float rim = pow(1.0 - nrm.z, 1.75);
		vec2 ep = vec2(abs(p.x) - 0.28, p.y - 0.12);
		float eye_slit = smoothstep(0.065, 0.020, abs(ep.y - ep.x * mix(-0.32, 0.45, morph_t))) * smoothstep(0.19, 0.11, abs(ep.x));
		float third_eye = smoothstep(0.09, 0.03, length(vec2(p.x * 1.6, p.y - 0.36))) * morph_u;
		float tear = (1.0 - morph_t) * smoothstep(0.028, 0.008, abs(abs(p.x) - 0.27)) * smoothstep(0.10, -0.02, p.y) * smoothstep(-0.42, -0.15, p.y);
		float smile_c = mix(-0.22, 0.28, morph_t) * (p.x * p.x * 6.0);
		float mouth = smoothstep(0.065 + 0.035 * morph_t, 0.022, abs(p.y + 0.34 - smile_c)) * smoothstep(0.28, 0.16, abs(p.x));
		float fangs = morph_t * mouth * step(0.55, sin(p.x * 46.0));
		vec3 base_tint = v_extra < 0.5 ? vec3(0.82, 0.90, 1.0) : (v_extra < 1.5 ? vec3(0.45, 0.96, 0.86) : vec3(1.0, 0.38, 0.48));
		vec3 glow_col  = v_extra < 0.5 ? vec3(0.42, 0.86, 1.0) : (v_extra < 1.5 ? vec3(0.30, 1.0, 0.78) : vec3(1.0, 0.22, 0.36));
		float nose = exp(-pow(p.x * 7.5, 2.0)) * smoothstep(-0.26, 0.12, p.y) * (1.0 - smoothstep(0.18, 0.42, p.y));
		float brow = exp(-pow((p.y - 0.24 - abs(p.x) * mix(-0.18, 0.22, morph_t)) * 10.0, 2.0)) * smoothstep(0.56, 0.14, abs(p.x));
		float wisp = kx_fbm2(p * 2.8 + vec2(v_seed * 7.0, -kx_time * 0.5));
		float relief = clamp(0.36 + 0.54 * nrm.z + 0.28 * nose + 0.20 * brow - 0.18 * smoothstep(0.12, 0.0, abs(p.y + 0.06)), 0.12, 1.35);
		vec3 col = base_tint * (relief + 0.42 * rim) * (0.82 + 0.26 * wisp);
		float sockets = clamp(eye_slit + mouth - fangs, 0.0, 1.0);
		col = mix(col, glow_col * 2.10, clamp(eye_slit * 0.90 + third_eye + tear * 0.92 + rim * 0.52, 0.0, 1.0));
		col = mix(col, vec3(0.03, 0.015, 0.06), mouth * 0.78 * (1.0 - fangs));
		col += vec3(1.0, 0.96, 0.90) * (fangs * 0.92 + nose * 0.18);
		float a = silhouette * v_fade * clamp(0.42 + 0.34 * rim + 0.24 * sockets + 0.18 * third_eye, 0.0, 0.84);
		if (a < 0.008) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = a;

	} else if (kx_mode == 12) {
		// Schwarzschild Gravitational Lens: sub 0 = dark metric star-grid moat (`blend_mix`), sub 1 = Doppler Einstein ring (`blend_add`), sub 2 = core micro-lens (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		float pwr = clamp(kx_power_use, 0.0, 1.5);
		if (kx_sub_mode < 0.5) {
			float rs = 0.22 + 0.14 * pwr;
			float defl = (rs * rs) / max(r * r, 0.035);
			float sw_a = (0.38 + 0.88 * pwr) / max(r, 0.18);
			vec2 p_lens = mat2(vec2(cos(sw_a), sin(sw_a)), vec2(-sin(sw_a), cos(sw_a))) * (p * (1.0 - defl));
			vec2 gp = p_lens * (5.8 + 2.2 * pwr);
			float grid = ((1.0 - smoothstep(0.02, 0.085, abs(fract(gp.x) - 0.5))) + (1.0 - smoothstep(0.02, 0.085, abs(fract(gp.y) - 0.5))))
				* smoothstep(0.20, 0.44, r) * (1.0 - smoothstep(0.72, 0.98, r)) * (0.32 + 0.58 * pwr);
			float stars = kx_star_layer(p_lens + vec2(kx_time * 0.03, -kx_time * 0.02), 8.5, 0.36, kx_time * 2.0)
				* smoothstep(0.22, 0.44, r) * (1.0 - smoothstep(0.78, 0.99, r));
			float moat = smoothstep(0.14, 0.34, r) * (1.0 - smoothstep(0.46, 0.76, r));
			float a = clamp(moat * (0.46 + 0.34 * pwr) + (grid * 0.38 + stars * 0.58) * (0.65 + 0.40 * pwr), 0.0, 0.85) * v_floor_fade;
			if (a < 0.006) { discard; }
			vec3 col = (vec3(0.008, 0.004, 0.024) * moat + kx_col_b * grid + vec3(0.94, 0.97, 1.0) * stars * 1.75) / max(a, 0.15);
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = a;
		} else if (kx_sub_mode < 1.5) {
			float ang = atan(p.y, p.x);
			float disp = 0.012 + 0.028 * pwr;
			float r_e = 0.47 + 0.03 * sin(ang * 2.0 - kx_time * (1.8 + 3.2 * pwr));
			float doppler = 0.68 + 0.32 * sin(ang - kx_time * (1.5 + 2.5 * pwr));
			vec3 einstein = vec3(
				exp(-abs(r - (r_e + disp)) * (44.0 - 12.0 * pwr)) * 0.95,
				exp(-abs(r - r_e) * (54.0 - 16.0 * pwr)) * 0.88,
				exp(-abs(r - (r_e - disp)) * (48.0 - 14.0 * pwr)) * 1.25
			) * doppler;
			float spiral = sin(ang * 3.0 + 7.5 / max(r, 0.22) + kx_time * (2.2 + 4.5 * pwr));
			float arcs = pow(max(0.0, spiral * 0.5 + 0.5), 5.0) * smoothstep(0.24, 0.44, r) * (1.0 - smoothstep(0.58, 0.96, r));
			float g_wave = pwr * exp(-abs(r - fract(kx_time * 1.35) * 0.95) * 32.0) * smoothstep(0.22, 0.40, r) * (1.0 - smoothstep(0.82, 0.99, r));
			vec3 col = (einstein * 0.95 + kx_col_c * arcs * (0.55 + 0.80 * pwr) + kx_col_d * g_wave * 1.4) * (0.78 + 1.65 * pwr);
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		} else {
			float ang = atan(p.y, p.x);
			float ring = exp(-abs(r - 0.42) * 52.0) * (0.72 + 0.28 * sin(ang * 2.0 - kx_time * 4.2));
			float jet = exp(-abs(p.y) * 24.0) * smoothstep(0.18, 0.42, abs(p.x)) * (1.0 - smoothstep(0.55, 0.98, abs(p.x)));
			vec3 col = (vec3(1.0, 0.94, 0.80) * ring * 0.95 + kx_col_c * (ring * 0.55 + jet * 0.72)) * (0.72 + 1.15 * pwr);
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		}

	} else if (kx_mode == 13) {
		// Chronometric Golden-to-Cyan Fresnel Time-Echo Clone (`chrono_trail`)
		float fres = pow(1.0 - ndv, 1.48);
		vec3 tint = mix(vec3(1.0, 0.80, 0.34), vec3(0.28, 0.86, 1.0), clamp(kx_prism, 0.0, 1.0));
		ALBEDO = vec3(0.0);
		ROUGHNESS = 0.25;
		METALLIC = 0.85;
		EMISSION = tint * (0.42 + 1.38 * fres) * kx_gain;
		ALPHA = clamp(kx_opacity * (0.45 + 0.90 * fres), 0.04, 0.82);

	} else if (kx_mode == 14) {
		// Ashen Calamity Brimstone Aura: sub 0 = soot shroud (`blend_mix`), sub 1 = roaring hellfire & cinders (`blend_add`), sub 2 = ground magma ring (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (kx_sub_mode < 0.5) {
			float r = length(p);
			if (r > 1.0 || v_fade < 0.005) { discard; }
			float n = kx_fbm2(p * 2.4 + vec2(v_seed * 11.0, -kx_time * 0.9));
			float billow = smoothstep(0.95, 0.20, r + (n - 0.5) * 0.65);
			float a = clamp(billow * v_fade * 0.48, 0.0, 0.55);
			if (a < 0.008) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = mix(vec3(0.42, 0.03, 0.02), vec3(0.08, 0.025, 0.025), smoothstep(0.2, 0.85, v_age));
			ALPHA = a;
		} else if (kx_sub_mode < 1.5) {
			vec3 col = vec3(0.0);
			if (v_extra > 0.5) {
				float d = length(vec2(p.x * 2.2, p.y));
				float spark = exp(-d * 4.2) * v_fade;
				col = mix(vec3(0.95, 0.03, 0.02), vec3(1.0, 0.30, 0.06), exp(-d * 6.0)) * spark * 2.0;
			} else {
				p.x *= 1.25 + 0.55 * (p.y * 0.5 + 0.5);
				float r = length(p);
				if (r > 1.0) { discard; }
				float n = kx_fbm2(vec2(p.x * 2.5 + v_seed * 9.0, p.y * 2.2 - kx_time * 2.8));
				float tongue = smoothstep(0.92, 0.12, r + (n - 0.5) * 0.72) * v_fade;
				col = mix(vec3(0.76, 0.01, 0.02), mix(vec3(1.0, 0.06, 0.02), vec3(1.0, 0.26, 0.05), clamp(tongue * 0.85, 0.0, 1.0)), clamp(tongue * 1.15, 0.0, 1.0)) * tongue * 1.05;
			}
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		} else {
			float r = length(p);
			if (r > 1.0) { discard; }
			float n1 = kx_fbm2(p * 3.8 + vec2(kx_time * 0.18, -kx_time * 0.14));
			float cracks = exp(-abs(n1 - 0.50) * 28.0) * smoothstep(0.08, 0.25, r) * (1.0 - smoothstep(0.65, 0.98, r));
			float rim = exp(-abs(r - 0.72) * 22.0) * 0.45;
			float pulse = 0.80 + 0.20 * sin(kx_time * 3.2 - r * 5.0);
			vec3 col = (vec3(0.95, 0.03, 0.02) * (cracks * 1.25 + rim) + vec3(1.0, 0.22, 0.04) * pow(cracks, 2.0) * 1.1) * pulse;
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		}

	} else if (kx_mode == 15) {
		// Vox Solus Mirage Veil (sub 0) + Twinkling Phase-Refraction Glints (sub 1) (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float boost = 0.36 + 1.15 * (1.0 - ph_mul);
		vec3 col = vec3(0.0);
		if (kx_sub_mode < 0.5) {
			p.x *= 1.55;
			float r = length(p);
			if (r > 1.0) { discard; }
			float n = kx_fbm2(vec2(p.x * 3.2, p.y * 4.5 - kx_time * 1.8));
			float scan = pow(0.5 + 0.5 * sin(p.y * 46.0 - kx_time * 11.0 + n * 5.0), 2.6);
			float streaks = pow(0.5 + 0.5 * sin(p.x * 22.0 + n * 6.0), 4.4) * exp(-abs(p.x) * 2.8);
			float mirage = exp(-r * r * 3.2) * (0.28 * scan + 0.46 * streaks) * (1.0 - smoothstep(0.54, 0.96, r));
			col = mix(vec3(0.52, 0.92, 1.0), kx_spectrum(fract(p.y * 0.85 - kx_time * 0.35 + n * 0.5)), 0.58) * mirage * boost;
		} else {
			float flare = exp(-abs(p.x) * 9.5) * exp(-abs(p.y) * 2.8) + exp(-abs(p.y) * 11.0) * exp(-abs(p.x) * 3.2);
			col = mix(kx_spectrum(v_hue), vec3(1.0), 0.45) * flare * v_fade * boost * 0.90;
		}
		if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;

	} else if (kx_mode == 16) {
		// Censer Revenant Obscuring Dark Miasma Carpet (sub 0) + Billowing Graveyard Fog Clouds (sub 1) (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		if (kx_sub_mode < 0.5) {
			float n1 = kx_fbm2(p * 2.6 + vec2(kx_time * 0.14, -kx_time * 0.11));
			float n2 = kx_fbm2(p * 4.8 - vec2(kx_time * 0.09, kx_time * 0.13));
			float dens = smoothstep(1.0, 0.15, r + (n1 - 0.5) * 0.48) * (0.65 + 0.35 * n2);
			float a = clamp(dens * 0.78, 0.0, 0.82);
			if (a < 0.006) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = mix(vec3(0.018, 0.016, 0.028), vec3(0.075, 0.068, 0.115), n2 * 0.65);
			ALPHA = a;
		} else {
			float n = kx_fbm2(p * 2.2 + vec2(v_seed * 13.0 + kx_time * 0.22, -kx_time * 0.18));
			float billow = smoothstep(0.96, 0.18, r + (n - 0.5) * 0.62);
			float a = clamp(billow * v_fade * (v_extra > 0.5 ? 0.62 : 0.48), 0.0, 0.68);
			if (a < 0.006) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = mix(vec3(0.022, 0.020, 0.032), vec3(0.095, 0.088, 0.145), clamp((1.0 - billow) * 0.85 + n * 0.25, 0.0, 1.0));
			ALPHA = a;
		}

	} else if (kx_mode == 17) {
		// Ocular Umbra Ink-Shadow Shroud (sub 0) + 44 Swirling Winged Crow Silhouettes & Ink Shards (sub 1) (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (kx_sub_mode < 0.5) {
			float r = length(vec2(p.x * 1.28, p.y * 1.08));
			if (r > 1.0) { discard; }
			float ang = atan(p.y, p.x);
			float tendrils = pow(0.5 + 0.5 * sin(ang * 19.0 + kx_fbm2(p * 3.6 - kx_time * 0.7) * 5.2), 2.4) * (1.0 - smoothstep(0.68, 0.98, r));
			float splatter = kx_star_layer(p * 0.75 + vec2(0.0, -kx_time * 0.08), 16.0, 0.45, kx_time * 1.8);
			float shroud = smoothstep(0.95, 0.22, r - tendrils * 0.22) + splatter * smoothstep(0.95, 0.40, r) * 0.65;
			float a = clamp(shroud * 0.86, 0.0, 0.90) * (1.0 - smoothstep(0.84, 1.0, r));
			if (a < 0.008) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = vec3(0.005, 0.004, 0.008);
			ALPHA = a;
		} else {
			float mask = 0.0;
			if (v_extra > 0.5) {
				float flap = sin(kx_time * 9.5 + v_seed * 25.0);
				float ax = abs(p.x);
				float wing_y = 0.28 * flap * ax - 0.22 * ax * ax;
				float wing = smoothstep(0.22 * (1.0 - 0.75 * ax), 0.02, abs(p.y - wing_y)) * (1.0 - smoothstep(0.85, 1.0, ax));
				float body = smoothstep(0.18, 0.04, length(vec2(p.x * 2.2, p.y * 0.9)));
				mask = max(wing, body);
			} else {
				mask = smoothstep(0.55, 0.10, abs(p.x) * 1.8 + abs(p.y) * 0.85);
			}
			float a = clamp(mask * v_fade * 0.90, 0.0, 0.92);
			if (a < 0.01) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = vec3(0.006, 0.005, 0.010);
			ALPHA = a;
		}

	} else if (kx_mode == 18) {
		// Astral Pyre Kalligraphic White-Silver Flame Tendrils (sub 0) + Starlit Cobalt Pool (sub 1) (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		vec3 col = vec3(0.0);
		if (kx_sub_mode < 0.5) {
			if (v_extra > 0.5) {
				float d = length(vec2(p.x * 1.8, p.y));
				col = mix(vec3(0.65, 0.80, 1.0), vec3(1.0), exp(-d * 6.0)) * exp(-d * 4.8) * v_fade * 1.5 * kx_gain;
			} else {
				float u_up = p.y * 0.5 + 0.5;
				float curl = sin(u_up * 5.8 - kx_time * 2.8 + v_seed * 6.283) * 0.48 * u_up * v_sgn;
				float taper = max(0.035, 0.19 * (1.0 - 0.78 * u_up * u_up));
				float dx = abs(p.x - curl) / taper;
				float n = kx_fbm2(vec2(p.x * 2.8 + v_seed * 7.0, p.y * 2.6 - kx_time * 2.4));
				float wisp = smoothstep(1.05, 0.12, dx + (n - 0.5) * 0.42) * smoothstep(-1.0, -0.55, p.y) * (1.0 - smoothstep(0.65, 1.0, p.y)) * v_fade;
				col = mix(vec3(0.68, 0.78, 0.98), vec3(1.0), clamp(wisp * 1.4, 0.0, 1.0)) * wisp * kx_gain;
			}
		} else {
			float r = length(p);
			if (r > 1.0) { discard; }
			float n = kx_fbm2(p * 3.4 + vec2(kx_time * 0.12, -kx_time * 0.16));
			float pool = smoothstep(0.96, 0.18, r + (n - 0.5) * 0.45);
			float stars = kx_star_layer(p + vec2(kx_time * 0.02, 0.0), 10.0, 0.35, kx_time * 2.0) * pool;
			col = vec3(0.14, 0.34, 0.98) * pool * 0.58 + vec3(0.95, 0.98, 1.0) * (pow(pool, 2.4) * 0.48 + stars * 1.25);
		}
		if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;

	} else if (kx_mode == 19) {
		// Nightmare Urchin: sub 0 = crimson dread backlight, sub 1 = 3-tier hooked black urchin spikes, sub 2 = writhing shadow wisps (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (kx_sub_mode < 0.5) {
			float r = length(p);
			if (r > 1.0) { discard; }
			float ang = atan(p.y, p.x);
			float n = kx_fbm2(p * 3.2 - vec2(0.0, kx_time * 0.35));
			float rings = 0.65 + 0.35 * sin(r * 22.0 - kx_time * 1.8 + n * 4.2);
			float dark_vig = smoothstep(1.0, 0.22, r + (n - 0.5) * 0.22) * rings;
			float red_rays = 0.55 + 0.45 * pow(0.5 + 0.5 * sin(ang * 13.0 + n * 4.5 - kx_time * 0.9), 2.0);
			float red_glow = exp(-max(0.0, r - 0.16) * 3.8) * (1.0 - smoothstep(0.62, 0.96, r)) * red_rays;
			float pulse = 0.84 + 0.16 * sin(kx_time * 2.9);
			float a = clamp(dark_vig * 0.72 + red_glow * 0.42, 0.0, 0.88);
			if (a < 0.008) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = mix(vec3(0.012, 0.004, 0.008), vec3(0.68, 0.055, 0.095) * pulse, clamp(red_glow * 1.15, 0.0, 0.82));
			ALPHA = a;
		} else if (kx_sub_mode < 1.5) {
			float r = length(p);
			if (r > 1.0) { discard; }
			float ang = atan(p.y, p.x);
			float tremor = sin(kx_time * 11.0 + sin(ang * 9.0) * 4.0) * 0.006 + sin(kx_time * 1.4) * 0.02;
			float fuzz = kx_fbm2(vec2(ang * 5.0, r * 8.0 - kx_time * 0.8));
			float inner_core = smoothstep(0.24 + 0.05 * fuzz, 0.12, r);
			float s1 = kx_urchin_tier(ang + tremor, r, 26.0, 3.7, 0.54, 0.44, 0.68);
			float s2 = kx_urchin_tier(ang - tremor * 0.8 + 0.075, r, 42.0, 11.3, 0.36, 0.42, 0.56);
			float s3 = kx_urchin_tier(ang + 0.03, r, 68.0, 23.9, 0.22, 0.24, 0.62);
			float mask = max(inner_core, max(s1, max(s2, s3)));
			float a = clamp(mask * 0.98, 0.0, 0.99);
			if (a < 0.01) { discard; }
			float root_bleed = max(s1, s2) * exp(-max(0.0, r - 0.17) * 11.0) * (1.0 - inner_core);
			ALBEDO = vec3(0.0);
			EMISSION = mix(vec3(0.003, 0.002, 0.005), vec3(0.75, 0.08, 0.12), root_bleed * 0.45);
			ALPHA = a;
		} else {
			float curl = sin(p.y * 3.8 + kx_time * 2.6 + v_seed * 6.283) * 0.35 * v_sgn;
			float d = abs(p.x - curl) / max(0.06, 0.28 * (1.0 - abs(p.y) * 0.8));
			float wisp = smoothstep(1.0, 0.15, d) * (1.0 - smoothstep(0.65, 1.0, abs(p.y))) * v_fade;
			float a = clamp(wisp * 0.78, 0.0, 0.82);
			if (a < 0.01) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = vec3(0.006, 0.003, 0.006);
			ALPHA = a;
		}

	} else if (kx_mode == 20) {
		// Chrysanthemum Godhead: sub 0 = Kitaoka counter-phased rainbow pinwheel (`blend_mix`), sub 1 = kaleidoscope iris motes (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (kx_sub_mode < 0.5) {
			float r = length(p);
			if (r > 1.0) { discard; }
			float ang = atan(p.y, p.x);
			float r_sc = r * 13.5 - kx_time * 0.45;
			float shell = floor(r_sc);
			float f_sh = fract(r_sc);
			float alt = mod(shell, 2.0) > 0.5 ? 1.0 : -1.0;
			float u_ang = (ang / 6.2831853) * 28.0 + alt * (0.28 * sin(f_sh * 3.14159265) + kx_time * 0.22);
			float petal_shape = sin(fract(u_ang) * 3.14159265) * sin(f_sh * 3.14159265);
			float vein = smoothstep(0.02, 0.22, petal_shape);
			float hi_lobe = smoothstep(0.68, 0.96, petal_shape);
			float hue = fract(shell * 0.14 + fract(fract(u_ang) + f_sh * 0.5 * alt) * 0.85 - kx_time * 0.16);
			vec3 col = mix(vec3(0.02, 0.01, 0.05), mix(kx_spectrum(hue) * 1.12, vec3(1.0, 0.99, 0.92), hi_lobe * 0.45), vein);
			float vig = smoothstep(0.08, 0.24, r) * pow(max(0.0, 1.0 - smoothstep(0.24, 1.0, r)), 1.35);
			float a = clamp(vig * (0.08 + 0.25 * vein), 0.0, 0.34);
			if (a < 0.005) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = a;
		} else {
			float d = length(vec2(p.x * 0.85, p.y * 1.45));
			if (d > 1.0) { discard; }
			float iris = exp(-abs(d - 0.42) * 14.0) + exp(-d * 6.5);
			vec3 col = kx_spectrum(v_hue + d * 0.5) * iris * 0.50;
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		}

	} else if (kx_mode == 21) {
		// Monochrome Ink Oculist: sub 0 = Chebyshev starburst lattice, sub 1 = grooved ink-vinyl target discs (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		if (kx_sub_mode < 0.5) {
			vec2 gp = p * 2.35;
			vec2 cid = floor(gp + 0.5);
			vec2 gv = fract(gp + 0.5) - 0.5;
			float cheb = max(abs(gv.x), abs(gv.y)) * 2.0;
			float par = mod(cid.x + cid.y, 2.0) > 0.5 ? 1.0 : -1.0;
			float bw = smoothstep(-0.16, 0.16, cos(atan(gv.y, gv.x) * 14.0 + kx_time * 0.95 * par + cheb * 2.1 * par));
			float crest = max(bw, smoothstep(0.93, 0.99, cheb));
			vec3 col = mix(vec3(0.018, 0.016, 0.022), vec3(0.96, 0.95, 0.92), crest);
			float vig = smoothstep(0.08, 0.24, r) * pow(max(0.0, 1.0 - smoothstep(0.24, 1.0, r)), 1.40);
			float a = clamp(vig * (0.09 + 0.21 * crest), 0.0, 0.32);
			if (a < 0.005) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = a;
		} else {
			float grooves = smoothstep(0.85, 0.98, sin(r * 28.0 + v_seed * 12.0));
			vec3 col = mix(vec3(0.025, 0.022, 0.030), vec3(0.94, 0.92, 0.88), grooves * 0.75);
			if (v_extra > 1.5) {
				vec3 c_ring = v_seed > 0.5 ? vec3(0.96, 0.22, 0.62) : vec3(0.95, 0.42, 0.18);
				col = mix(col, c_ring, smoothstep(0.24, 0.34, r) * (1.0 - smoothstep(0.62, 0.72, r)) * 0.90);
			}
			float a = smoothstep(1.0, 0.86, r) * 0.52;
			if (a < 0.006) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = a;
		}

	} else if (kx_mode == 22) {
		// Hyperspace Hierophant: sub 0 = 3D Chebyshev perspective corridor (`blend_mix`), sub 1 = gold-sapphire mandalas (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		if (kx_sub_mode < 0.5) {
			vec2 bp = vec2(p.x * 1.06, p.y * 0.94);
			float box_d = max(abs(bp.x), abs(bp.y));
			float z_dep = 0.34 / max(box_d, 0.028) - kx_time * 0.72;
			float wall_u = abs(bp.x) > abs(bp.y) ? (bp.y / max(abs(bp.x), 0.028)) : (bp.x / max(abs(bp.y), 0.028));
			vec2 p_uv = vec2(fract(wall_u * 1.5 + 0.5) - 0.5, fract(z_dep) - 0.5) * 2.0;
			float hex_d = max(abs(p_uv.x) * 0.866 + abs(p_uv.y) * 0.5, abs(p_uv.y));
			float ridge = max(smoothstep(-0.15, 0.25, sin(hex_d * 22.0 - kx_time * 2.6)), smoothstep(0.86, 0.98, max(abs(p_uv.x), abs(p_uv.y))));
			float fog_d = exp(-0.14 / max(box_d, 0.02));
			float inf_c = exp(-box_d * 11.0);
			vec3 col = mix(vec3(0.015, 0.012, 0.025), kx_spectrum(fract(hex_d * 1.35 + floor(z_dep) * 0.19 - wall_u * 0.25 - kx_time * 0.14)) * 1.12, ridge) * fog_d;
			col = mix(col, vec3(0.25, 0.92, 1.0) * 1.18, clamp(inf_c * 1.15, 0.0, 1.0));
			float vig = pow(max(0.0, 1.0 - smoothstep(0.22, 1.0, r)), 1.32);
			float a = clamp(vig * (0.06 + 0.22 * ridge * fog_d + 0.16 * inf_c), 0.0, 0.34);
			if (a < 0.005) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = a;
		} else {
			float a_rot = atan(p.y, p.x) + kx_time * 1.2 + v_seed * 6.283;
			float fil = exp(-r * 5.2) * (0.7 + 0.5 * cos(a_rot * 8.0)) + pow(0.5 + 0.5 * cos(a_rot * 16.0), 6.0) * exp(-r * 3.0);
			vec3 col = mix(vec3(0.22, 0.62, 1.0), vec3(1.0, 0.78, 0.28), exp(-r * 3.5)) * fil * 0.48;
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		}

	} else if (kx_mode == 23) {
		// Weeping Oracle: sub 0 = 6-star warped-stripe illusion (`blend_mix`), sub 1 = dripping molten-gold & magenta tears (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (kx_sub_mode < 0.5) {
			float r = length(p);
			if (r > 1.0) { discard; }
			float ang = atan(p.y, p.x);
			float star_w = r * (1.0 - 0.32 * cos(ang * 6.0) * smoothstep(0.04, 0.55, r));
			float stripe = smoothstep(-0.16, 0.16, sin((star_w * 24.0 - kx_time * 2.1) * 3.14159265));
			float mag_mix = 0.25 * pow(0.5 + 0.5 * sin(ang * 3.0 - kx_time * 0.8), 3.0) * smoothstep(0.35, 0.85, r);
			vec3 lit = mix(vec3(1.0, 0.76, 0.18), vec3(1.0, 0.12, 0.74), mag_mix) * (0.78 + 0.32 * sin(ang * 6.0 + 1.1)) * 1.08;
			vec3 col = mix(vec3(0.012, 0.008, 0.018), lit, stripe);
			float vig = smoothstep(0.06, 0.22, r) * pow(max(0.0, 1.0 - smoothstep(0.24, 1.0, r)), 1.38);
			float a = clamp(vig * (0.06 + 0.23 * stripe), 0.0, 0.31);
			if (a < 0.005) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = a;
		} else {
			float d = length(vec2(p.x * 1.8, p.y * (p.y > 0.0 ? 1.4 : 0.85)));
			float drop = exp(-d * 4.4) * v_fade;
			vec3 col = (v_extra > 0.5 ? vec3(1.0, 0.14, 0.78) : vec3(1.0, 0.82, 0.22)) * drop * 0.82;
			if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		}

	} else if (kx_mode == 25) {
		// Compound-Eye Lotus Deva: sub 0 = 12-petal soap-film caustics, sub 1 = hollow spectral soap-bubble orbs (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		vec3 col = vec3(0.0);
		if (kx_sub_mode < 0.5) {
			float ang = atan(p.y, p.x);
			float pet1 = abs(cos(ang * 6.0 + kx_time * 0.28 + r * 2.4));
			float pet2 = abs(sin(ang * 12.0 - kx_time * 0.22 - r * 3.1));
			float lc = r + 0.12 * pet1 - 0.06 * pet2;
			float caus = pow(0.5 + 0.5 * sin(lc * 20.0 - kx_time * 1.65), 3.0);
			float cusp = exp(-abs(fract(lc * 5.0 - kx_time * 0.35) - 0.5) * 14.0);
			vec3 pearl = mix(kx_spectrum(fract(lc * 1.15 + ang * 0.15915 - kx_time * 0.12 + 0.18 * pet1)), vec3(0.92, 0.97, 1.0), 0.26);
			float vig = smoothstep(0.06, 0.24, r) * pow(max(0.0, 1.0 - smoothstep(0.20, 1.0, r)), 1.45);
			col = pearl * ((caus * 0.30 + cusp * 0.26 + exp(-r * 3.2) * 0.18) * vig * 0.92);
		} else {
			float rim = pow(smoothstep(0.35, 0.98, r), 2.4) * (1.0 - smoothstep(0.96, 1.0, r));
			float glint = exp(-length(p - vec2(-0.34, 0.36)) * 9.5) * 0.65;
			col = kx_spectrum(v_hue + r * 0.65 + p.y * 0.25) * (0.06 + rim * 0.52) + vec3(0.95, 0.98, 1.0) * glint * 0.48;
		}
		if (max(col.r, max(col.g, col.b)) < 0.003) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;

	} else if (kx_mode == 26) {
		// Vesper Carillon: sub 0 = bell-centered acoustic shockwaves & rainbow mist (`blend_add`), sub 1 = scattering dark birds (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (kx_sub_mode < 0.5) {
			float r = length(p);
			if (r > 1.0) { discard; }
			float br = length(p - vec2(0.0, 0.22));
			float tc = fract(kx_time * 0.52);
			float tc2 = fract(tc + 0.5);
			float sh1 = exp(-abs(br - tc * 0.92) * 26.0) * (1.0 - tc);
			float sh2 = exp(-abs(br - tc2 * 0.92) * 26.0) * (1.0 - tc2);
			float standing = pow(0.5 + 0.5 * cos(br * 28.0 - kx_time * 5.2), 6.0) * exp(-br * 2.8) * 0.32;
			vec3 bow = kx_spectrum(clamp((r - 0.64) * 5.5, 0.0, 1.0)) * exp(-pow((r - 0.72) * 8.5, 2.0)) * 0.14;
			vec3 col = (vec3(1.0, 0.88, 0.58) * (sh1 * 0.38 + sh2 * 0.28 + standing * 0.65 + exp(-br * 2.8) * 0.10) + bow) * (1.0 - smoothstep(0.80, 1.0, r));
			if (max(col.r, max(col.g, col.b)) < 0.003) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = 1.0;
		} else {
			float flap = sin(kx_time * 9.5 + v_seed * 20.0);
			float wing_y = abs(p.x) * (0.45 + 0.35 * flap) - 0.12;
			float d = abs(p.y - wing_y) + smoothstep(0.75, 1.0, abs(p.x));
			float a = smoothstep(0.24, 0.05, d) * (1.0 - smoothstep(0.85, 1.0, abs(p.x))) * v_fade * 0.58;
			if (a < 0.008) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = vec3(0.05, 0.05, 0.045);
			ALPHA = a;
		}

	} else if (kx_mode == 27) {
		// Backdrop Translucent Master 4D Schlegel Tesseract (`hologram_fracture`)
		float spec = pow(ndv, 3.0) * 0.55;
		vec3 c = mix(vec3(0.32, 0.64, 1.0), vec3(0.68, 0.45, 1.0), 0.5 + 0.5 * sin(v_w4 * 1.8 + v_hue * 6.283)) + vec3(spec);
		ALBEDO = c * 0.35;
		EMISSION = c * 0.78;
		ALPHA = 0.34;

	} else if (kx_mode == 28) {
		// Chained Wormhole Titan: Twin Swirling Golden-Violet Event-Horizon Portals + Star-Bridge (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		if (length(p) > 1.0) { discard; }
		vec3 col_sum = vec3(0.0);
		float a_sum = 0.0;
		for (int side = 0; side < 2; side++) {
			float dir = side == 0 ? 1.0 : -1.0;
			vec2 q = p - vec2(side == 0 ? -0.46 : 0.46, 0.16);
			vec2 eq = vec2(q.x * 1.38, q.y * 0.92);
			float d = length(eq);
			float ang = atan(eq.y, eq.x);
			float swirl = sin(ang * 4.0 - d * 18.0 * dir + kx_time * 2.8 * dir);
			float ring = exp(-pow((d - 0.30) * 8.5, 2.0)) * (0.75 + 0.35 * swirl);
			float inner_sp = exp(-pow((d - 0.19) * 11.0, 2.0)) * (0.5 + 0.5 * cos(ang * 3.0 - d * 24.0 * dir + kx_time * 3.4 * dir));
			float core_dark = smoothstep(0.24, 0.06, d);
			float fade_w = 1.0 - smoothstep(0.42, 0.56, d);
			col_sum += (vec3(1.0, 0.78, 0.30) * ring * 0.85 + vec3(0.56, 0.22, 0.98) * inner_sp * 0.72 + vec3(1.0, 0.90, 0.65) * exp(-d * 20.0) * 0.58) * fade_w;
			a_sum += clamp(ring * 0.42 + inner_sp * 0.28 + core_dark * 0.46, 0.0, 0.52) * fade_w;
		}
		float bridge = exp(-abs(p.y - 0.40 - p.x * 0.10) * 32.0) * exp(-abs(p.x) * 1.8) * 0.34;
		col_sum += vec3(1.0, 0.92, 0.78) * bridge;
		float a = clamp(a_sum + bridge * 0.45, 0.0, 0.56);
		if (a < 0.005) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col_sum / max(a, 0.14);
		ALPHA = a;

	} else if (kx_mode == 29) {
		// Alabaster Eidolon: Backlit Gossamer Wing-Veil Filaments & Ascendant Column (`blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		float n = kx_fbm2(vec2(p.x * 2.8, p.y * 2.0 - kx_time * 0.35));
		float arch = exp(-abs(p.y + 0.15 + abs(p.x) * 0.55 - 0.28 * n) * 5.2) * smoothstep(0.05, 0.35, abs(p.x));
		float column = exp(-abs(p.x) * 6.5) * exp(-abs(p.y + 0.15) * 1.8) * (0.65 + 0.35 * n);
		float threads = exp(-abs(length(vec2(p.x * 1.15, p.y + 0.18)) - 0.68) * 28.0) * 0.42;
		float g = (arch * 0.42 + column * 0.38 + threads) * (1.0 - smoothstep(0.68, 1.0, r));
		if (g < 0.003) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = vec3(1.0, 0.96, 0.88) * g * 0.78;
		ALPHA = 1.0;

	} else if (kx_mode == 30) {
		// Solar Eclipse Colossus: sub 0 = Head Diamond-Ring Corona, sub 1 = 10-Arch Body Corona, sub 2 = 3D Flare Arcs, sub 3 = Ground Ring (`blend_mix`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		if (kx_sub_mode < 0.5) {
			if (r < 0.175) { discard; }
			float ang = atan(p.y, p.x);
			float n1 = kx_fbm2(vec2(ang * 4.5, r * 6.5 - kx_time * 1.45));
			float n2 = kx_fbm2(vec2(ang * 9.0 + 3.1, r * 10.0 - kx_time * 2.1));
			float sky_dim = exp(-max(0.0, r - 0.20) * 3.6) * (1.0 - smoothstep(0.68, 0.98, r)) * 0.38;
			float chromo = exp(-abs(r - 0.208) * 48.0) * (0.88 + 0.32 * n1);
			float diamond = exp(-pow((r - 0.208) * 42.0, 2.0)) * pow(max(0.0, cos(ang - kx_time * 0.28 - 0.65)), 26.0) * 1.35;
			float st_mod = 0.52 + 0.48 * pow(0.5 + 0.5 * cos(ang * 7.0 + sin(ang * 3.0) * 1.4 + n1 * 1.6), 2.4);
			float k_cor = exp(-max(0.0, r - 0.206) * (3.8 - 1.35 * st_mod)) * st_mod * (0.68 + 0.32 * sin(ang * 36.0 + n2 * 3.2)) * smoothstep(0.19, 0.212, r);
			float loops = 0.0;
			for (int i = 0; i < 7; i++) {
				float fi = float(i);
				float a_l = fi * 0.8976 + 0.22 * sin(kx_time * 0.45 + fi * 2.1);
				float h_l = 0.11 + 0.13 * (0.5 + 0.5 * sin(kx_time * 0.85 + fi * 1.7));
				loops += kx_head_prom_arch(p, a_l, 0.11 + 0.03 * mod(fi, 2.0), h_l, kx_time, fi * 1.9, n2);
			}
			float vig = 1.0 - smoothstep(0.74, 1.0, r);
			float fire_m = clamp((chromo * 1.02 + k_cor * 0.68 + diamond + loops * 1.12) * vig, 0.0, 1.0);
			float a = clamp(max(sky_dim * vig, fire_m * 0.90), 0.0, 0.94);
			if (a < 0.006) { discard; }
			vec3 c_fire = mix(vec3(0.98, 0.34, 0.04), vec3(1.0, 0.84, 0.28), clamp(k_cor * 0.9 + chromo * 0.7, 0.0, 1.0));
			c_fire = mix(c_fire, vec3(1.0, 0.98, 0.86), clamp(chromo * 0.75 + diamond, 0.0, 1.0));
			vec3 c_prom = mix(vec3(0.96, 0.20, 0.04), vec3(1.0, 0.86, 0.34), clamp(loops * 0.85, 0.0, 1.0));
			vec3 col = mix(vec3(0.06, 0.03, 0.01), mix(c_fire, c_prom, clamp(loops / max(fire_m, 0.05), 0.0, 0.75)), clamp(fire_m * 1.25, 0.0, 1.0));
			ALBEDO = vec3(0.0);
			EMISSION = col * 1.15;
			ALPHA = a;
		} else if (kx_sub_mode < 1.5) {
			float y_cl = clamp(p.y + 0.05, -0.46, 0.36);
			float sh_w = 0.21 + 0.07 * smoothstep(-0.10, 0.28, p.y);
			vec2 d_vec = vec2(max(0.0, abs(p.x) - sh_w * 0.66), p.y + 0.05 - y_cl);
			float d_body = length(vec2(d_vec.x * 1.38, d_vec.y * 1.15));
			float ang = atan(p.y + 0.02, p.x);
			float n1 = kx_fbm2(vec2(ang * 4.2, d_body * 6.8 - kx_time * 1.55));
			float n2 = kx_fbm2(vec2(p.x * 5.2, p.y * 4.8 - kx_time * 1.85));
			float moat = exp(-max(0.0, d_body - 0.04) * 3.8) * (1.0 - smoothstep(0.58, 0.92, d_body)) * 0.28;
			float sheath = exp(-max(0.0, d_body - 0.02) * 6.8) * (0.76 + 0.44 * n1);
			float tongues = smoothstep(0.46, 0.05, d_body + (n1 - 0.5) * 0.32 + (n2 - 0.5) * 0.18) * 0.48;
			float prom = 0.0;
			for (int i = 0; i < 10; i++) {
				float fi = float(i);
				float side = mod(fi, 2.0) < 0.5 ? -1.0 : 1.0;
				float row = floor(fi * 0.5);
				float ry = -0.36 + row * 0.185 + 0.03 * sin(kx_time * 0.9 + fi);
				float rx = side * (0.16 + 0.07 * smoothstep(-0.15, 0.28, ry));
				vec2 o_dir = normalize(vec2(side * 0.94, 0.18 + 0.14 * (row - 2.0)));
				float a_out = 0.15 + 0.14 * (0.5 + 0.5 * sin(kx_time * 0.82 + fi * 1.9));
				prom += kx_body_prom_loop(p, vec2(rx, ry), o_dir, 0.12 + 0.025 * mod(row, 2.0), a_out, kx_time, fi * 2.1, n2);
			}
			float vig = 1.0 - smoothstep(0.74, 1.0, r);
			float fire_m = clamp((sheath * 0.65 + tongues * 0.48 + prom * 1.12) * vig, 0.0, 1.0);
			float a = clamp(max(moat * vig, fire_m * 0.82), 0.0, 0.88);
			if (a < 0.006) { discard; }
			vec3 c_sh = mix(vec3(0.96, 0.34, 0.04), vec3(1.0, 0.86, 0.32), clamp(sheath * 0.85, 0.0, 1.0));
			vec3 c_lp = mix(vec3(0.98, 0.22, 0.03), vec3(1.0, 0.92, 0.48), clamp(prom * 0.85, 0.0, 1.0));
			vec3 col = mix(vec3(0.08, 0.03, 0.01), mix(c_sh, c_lp, clamp(prom / max(fire_m, 0.05), 0.0, 0.80)), clamp(fire_m * 1.25, 0.0, 1.0));
			ALBEDO = vec3(0.0);
			EMISSION = col * 1.10;
			ALPHA = a;
		} else if (kx_sub_mode < 2.5) {
			float g = 0.0;
			vec3 col = vec3(0.0);
			if (v_extra > 0.5) {
				float d = abs(p.x - (0.55 * (1.0 - p.y * p.y) - 0.15));
				float knot = 0.65 + 0.35 * sin(p.y * 6.5 - kx_time * 4.5 + v_seed * 12.0);
				g = exp(-d * 10.5) * (1.0 - smoothstep(0.75, 1.0, abs(p.y))) * knot * v_fade * 0.78;
				col = mix(vec3(0.98, 0.28, 0.04), vec3(1.0, 0.88, 0.38), clamp(g * 1.4, 0.0, 1.0));
			} else {
				g = exp(-length(vec2(p.x * 0.75, p.y * 1.65)) * 4.2) * v_fade * 0.82;
				col = vec3(1.0, 0.78, 0.24);
			}
			if (g < 0.006) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = col;
			ALPHA = clamp(g, 0.0, 0.92);
		} else {
			float ang = atan(p.y, p.x);
			float n = kx_fbm2(vec2(ang * 4.0, r * 5.0 - kx_time * 1.2));
			float ring = exp(-pow((r - 0.50) * 7.5, 2.0)) * (0.65 + 0.45 * n) + exp(-r * 3.8) * 0.18;
			float a = clamp(ring * (1.0 - smoothstep(0.75, 1.0, r)) * 0.62, 0.0, 0.72);
			if (a < 0.006) { discard; }
			ALBEDO = vec3(0.0);
			EMISSION = mix(vec3(0.96, 0.36, 0.04), vec3(1.0, 0.86, 0.36), clamp(ring, 0.0, 1.0));
			ALPHA = a;
		}

	} else if (kx_mode == 34) {
		// Trailing Golden/Cyan Clockwork Escapement Gears (`chrono_gears`, `blend_add`)
		vec2 p = (v_uv_b - 0.5) * 2.0;
		float r = length(p);
		if (r > 1.0) { discard; }
		float ang = atan(p.y, p.x);
		float teeth = step(0.2, cos(ang * 12.0)) * smoothstep(0.68, 0.74, r) * (1.0 - smoothstep(0.88, 0.96, r));
		float rim = exp(-abs(r - 0.68) * 32.0) + exp(-abs(r - 0.22) * 36.0);
		float spokes = exp(-abs(sin(ang * 3.0)) * 28.0 * r) * smoothstep(0.20, 0.26, r) * (1.0 - smoothstep(0.64, 0.70, r));
		float g = clamp(teeth + rim * 0.85 + spokes * 0.75, 0.0, 1.4);
		vec3 col = mix(vec3(1.0, 0.80, 0.28), vec3(0.35, 0.88, 1.0), v_age * 0.65) * g * v_fade * 1.15;
		if (max(col.r, max(col.g, col.b)) < 0.004) { discard; }
		ALBEDO = vec3(0.0);
		EMISSION = col;
		ALPHA = 1.0;
	}
}
