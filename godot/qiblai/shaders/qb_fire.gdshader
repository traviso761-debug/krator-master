shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, unshaded;
// QIBLAI VOLUMETRIC CURLING FLAME & INCENSE SMOKE (`godot/qiblai/shaders/qb_fire.gdshader`).
// Translucent layered curling flame tongues & rising soft incense wisps (ZERO opaque origami cones!).
// NOTE: SnKit.panel() encodes UV.x = pid + [0..1] (per-panel ID in integer part!) and UV.y = 1 at base -> 0 at tip!
uniform float is_smoke = 0.0;
uniform float speed = 3.2;
uniform float intensity = 3.2;
uniform vec3 core_col = vec3(1.0, 0.96, 0.78);
uniform vec3 mid_col = vec3(1.0, 0.48, 0.08);
uniform vec3 tip_col = vec3(0.84, 0.14, 0.02);
varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Gentle upward curl & wind sway toward the tip (`1.0 - UV.y` is 0 at base -> 1 at tip in SnKit.panel!)
	float h = clamp(1.0 - UV.y, 0.0, 1.0);
	float pid = floor(UV.x);
	float ph = TIME * speed + wpos.x * 2.3 + wpos.z * 1.9 + pid * 1.7;
	float sway = sin(ph + h * 4.8) * (is_smoke > 0.5 ? 0.18 : 0.06) * h * h;
	float sway2 = cos(ph * 0.73 + h * 3.6) * (is_smoke > 0.5 ? 0.14 : 0.045) * h * h;
	VERTEX.x += sway;
	VERTEX.z += sway2;
}

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x),
		mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x),
		f.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.54;
	for (int i = 0; i < 4; i++) {
		v += a * vn(p);
		p = p * 2.08 + vec2(13.7, 7.3);
		a *= 0.48;
	}
	return v;
}

void fragment() {
	float pid = floor(UV.x);
	vec2 uv = vec2(fract(UV.x), clamp(1.0 - UV.y, 0.0, 1.0));
	float seed = fract(sin(dot(floor(wpos.xz * 2.0) + vec2(pid * 3.1, pid * 1.7), vec2(12.9898, 78.233))) * 43758.5453);
	float t = TIME * speed + seed * 17.0;
	float cx = (uv.x - 0.5) * 2.0;

	float view_fade = smoothstep(0.18, 0.62, abs(dot(normalize(NORMAL), normalize(VIEW))));

	if (is_smoke > 0.5) {
		// Ultra-soft billowing curling incense smoke + rising golden ember motes (`08`, `09`, `26`, `34`)!
		float spine = sin(uv.y * 5.2 - t * 0.55 + seed * 6.28) * 0.28 * pow(uv.y, 0.8);
		float wisp_n = fbm(vec2((uv.x - spine) * 3.6 + seed * 3.0, uv.y * 2.8 - t * 0.52));
		float w_allow = mix(0.20, 0.50, pow(uv.y, 0.72));
		float rad_d = abs(cx - spine) / max(w_allow, 0.08);
		float radial = pow(clamp(1.0 - rad_d, 0.0, 1.0), 2.5) * smoothstep(0.86, 0.42, abs(cx));
		float vfade = smoothstep(0.04, 0.28, uv.y) * pow(1.0 - smoothstep(0.28, 0.94, uv.y), 1.6);
		float a = clamp(radial * vfade * smoothstep(0.28, 0.78, wisp_n) * view_fade * 0.34, 0.0, 0.34);
		// Tiny glowing amber ember sparks drifting upward in the thermal plume
		vec2 sp_cell = vec2(uv.x * 9.0 + sin(uv.y * 6.0 - t * 0.7) * 0.6, uv.y * 12.0 - t * 1.6);
		float sp_id = h21(floor(sp_cell) + vec2(seed * 19.0, pid * 7.0));
		float sp_d = length(fract(sp_cell) - vec2(0.5));
		float spark = step(0.86, sp_id) * smoothstep(0.18, 0.03, sp_d) * smoothstep(0.0, 0.15, uv.y) * smoothstep(0.88, 0.22, uv.y) * smoothstep(0.70, 0.15, abs(cx));
		float out_a = clamp(a + spark * 0.85, 0.0, 0.92);
		if (out_a < 0.01) discard;
		ALBEDO = mix(mix(vec3(0.42, 0.36, 0.32), vec3(0.60, 0.58, 0.56), uv.y), vec3(3.2, 1.65, 0.38), clamp(spark * 1.4, 0.0, 1.0));
		ALPHA = out_a;
	} else {
		// Soft rounded-base volumetric licking fire tongues (ZERO sharp V-notched flat card intersections in `07`/`08`/`09`!)
		float n1 = fbm(vec2(uv.x * 3.4 + seed * 5.0, uv.y * 2.8 - t * 1.20));
		float n2 = vn(vec2(uv.x * 7.2 - seed * 3.0, uv.y * 5.6 - t * 1.95));
		float warp_x = cx + (n1 - 0.5) * (0.36 + 0.54 * uv.y);
		// Rounded bulb base widening gently above ember bed before tapering organically to licking tongues!
		float base_bulb = smoothstep(0.0, 0.24, uv.y) * (0.65 + 0.35 * sin(min(uv.y * 4.2, 1.5708)));
		float width_prof = mix(0.76, 0.10, pow(uv.y, 0.72)) * (0.82 + 0.34 * n2) * smoothstep(0.0, 0.18, uv.y + 0.04);
		float dist = abs(warp_x) / max(width_prof, 0.05);
		float shape = (1.0 - smoothstep(0.22, 1.0, dist)) * base_bulb * (1.0 - smoothstep(0.50, 0.96, uv.y + (n1 - 0.46) * 0.44));
		float alpha = clamp(shape * mix(0.42, 1.38, view_fade), 0.0, 0.94);
		if (alpha < 0.03) discard;
		float heat = clamp((1.0 - uv.y * 0.86) * (1.0 - dist * 0.52) + (n2 - 0.5) * 0.18, 0.0, 1.0);
		vec3 col = mix(tip_col, mid_col, smoothstep(0.12, 0.56, heat));
		col = mix(col, core_col, smoothstep(0.58, 0.94, heat));
		ALBEDO = col * (intensity * mix(0.62, 1.28, heat));
		ALPHA = alpha;
	}
}
