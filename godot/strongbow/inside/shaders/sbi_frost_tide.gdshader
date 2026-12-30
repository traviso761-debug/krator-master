shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
// HALL OF THE DEVICE FLOOR: honed travertine/marble stone slabs + 9 chalk tally rings + 10th unmarked ring
// + hour-driven crystalline frost tide that creeps out at night and retreats to the vessel's foot by noon —
// and never melts inside `frost_min_r`. All math clamped so MSAA never produces NaN/white suns.

uniform sampler2D alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap, repeat_enable;

uniform vec3 centre = vec3(0.0, 0.0, 33.5);       // vessel foot in zone-local metres
uniform float frost_r = 2.0;                       // current frost tide radius (m): ~1.65 noon .. ~4.6 night
uniform float frost_min_r = 1.55;                  // un-thawing core radius right around the vessel's plinth
uniform float tile = 2.4;
uniform vec2 slab = vec2(1.4, 1.4);
uniform float tenth_ring = 0.0;                    // 1.0 once the 10th mirror is mounted (no mark added, frost stays!)

varying vec3 lp;

float h21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), u.x),
	           mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	lp = VERTEX;
}

void fragment() {
	vec2 q = lp.xz - centre.xz;
	float r = length(q);
	float ang = atan(q.y, q.x);

	// Honed travertine stone slabs with subtle joint lines and per-slab variation
	vec2 cell = floor(lp.xz / slab);
	vec2 fuv = fract(lp.xz / slab);
	float jx = min(fuv.x, 1.0 - fuv.x) * slab.x;
	float jz = min(fuv.y, 1.0 - fuv.y) * slab.y;
	float joint = 1.0 - smoothstep(0.005, 0.015, min(jx, jz));
	float vary = 0.90 + 0.16 * h21(cell);

	vec2 uv = lp.xz / tile;
	vec3 stone = texture(alb, uv).rgb * vec3(0.92, 0.88, 0.80) * vary;
	stone = mix(stone, stone * 0.35, joint);
	float sr = clamp(texture(rgh, uv).r * 0.65 + 0.24, 0.28, 0.92);

	// Nine chalk rings (r = 1.90 .. 4.30 m, 0.30 m apart) with 9 tally strokes + 10th unmarked ring at 4.60 m
	float chalk = 0.0;
	for (int k = 0; k < 10; k++) {
		float rk = 1.90 + float(k) * 0.30;
		float d = abs(r - rk);
		float n_ch = n2(lp.xz * 7.5 + float(k) * 3.1);
		float line_w = (k == 9) ? 0.018 : 0.022;
		float ring_k = (1.0 - smoothstep(line_w * 0.35, line_w, d)) * smoothstep(0.28, 0.72, n_ch);
		// Faint broken ring on #10 (unmarked — awaiting the tenth spring)
		if (k == 9) {
			ring_k *= 0.58 * smoothstep(-0.2, 0.4, sin(ang * 14.0));
		} else {
			// Single tally stroke on south-west face for each of the 9 springs
			float a_mark = -0.7 + float(k) * 0.16;
			float da = abs(atan(sin(ang - a_mark), cos(ang - a_mark)));
			float tick = (1.0 - smoothstep(0.008, 0.016, da * max(rk, 0.5))) * (1.0 - smoothstep(0.05, 0.11, abs(r - rk)));
			ring_k = max(ring_k, tick * 0.85);
		}
		chalk = max(chalk, ring_k * 0.55);
	}
	stone = mix(stone, vec3(0.92, 0.90, 0.84), chalk * 0.92);
	sr = mix(sr, 0.94, chalk);

	// Hour-driven crystalline frost tide (matte icy blue-silver rime that preserves stone joints & never blooms into a white pancake!)
	float fn1 = n2(lp.xz * 2.2) * 0.34 + n2(lp.xz * 6.8) * 0.14;
	float edge_r = max(frost_r, frost_min_r) + (fn1 - 0.24) * 0.55;
	float frost_mask = 1.0 - smoothstep(edge_r - 0.38, edge_r + 0.12, r);
	float core_frost = 1.0 - smoothstep(frost_min_r - 0.15, frost_min_r + 0.25, r);
	float frost = clamp(max(frost_mask * 0.72, core_frost * 0.85), 0.0, 0.88);
	// Dry damp-dust halo just outside the retreating frost margin (dusty drain stays dry!)
	float damp = smoothstep(edge_r - 0.05, edge_r + 0.12, r) * (1.0 - smoothstep(edge_r + 0.12, edge_r + 0.55, r)) * 0.26;

	float sparkle = smoothstep(0.84, 0.98, n2(lp.xz * 26.0)) * frost;
	vec3 frost_col = mix(vec3(0.58, 0.68, 0.76), vec3(0.76, 0.84, 0.90), core_frost * 0.45 + sparkle * 0.35);

	ALBEDO = mix(stone * (1.0 - damp * 0.38), frost_col * (0.86 + 0.14 * (1.0 - joint)), frost);
	ROUGHNESS = mix(mix(sr, 0.55, damp), mix(0.48, 0.24, sparkle), frost);
	METALLIC = 0.0;
	SPECULAR = mix(0.32, 0.48, frost);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.26, 0.18, frost);
}
