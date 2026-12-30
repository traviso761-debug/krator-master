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

	if (is_smoke > 0.5) {
		// Soft curling translucent incense / fire smoke plume rising gracefully
		float wisp_n = fbm(vec2(uv.x * 2.8 + sin(uv.y * 4.2 - t * 0.45) * 0.36 + seed * 3.0, uv.y * 2.4 - t * 0.42));
		float radial = 1.0 - smoothstep(0.14, 0.96, abs(cx) / mix(0.42, 1.0, uv.y));
		float vfade = smoothstep(0.0, 0.18, uv.y) * (1.0 - smoothstep(0.52, 1.0, uv.y));
		float a = clamp(radial * vfade * smoothstep(0.24, 0.76, wisp_n) * 0.38, 0.0, 0.44);
		if (a < 0.015) discard;
		ALBEDO = mix(vec3(0.46, 0.42, 0.38), vec3(0.72, 0.70, 0.68), uv.y);
		ALPHA = a;
	} else {
		// Organic licking flame silhouette carved by rising turbulent FBM noise!
		float n1 = fbm(vec2(uv.x * 3.2 + seed * 5.0, uv.y * 2.6 - t * 1.15));
		float n2 = vn(vec2(uv.x * 6.8 - seed * 3.0, uv.y * 5.4 - t * 1.85));
		float warp_x = cx + (n1 - 0.5) * (0.42 + 0.52 * uv.y);
		// Teardrop flame width tapers organically from ember bed to licking tip
		float width_prof = mix(0.92, 0.14, pow(uv.y, 0.78)) * (0.82 + 0.34 * n2);
		float dist = abs(warp_x) / max(width_prof, 0.05);
		float shape = (1.0 - smoothstep(0.28, 1.04, dist)) * smoothstep(0.0, 0.08, uv.y) * (1.0 - smoothstep(0.56, 1.0, uv.y + (n1 - 0.46) * 0.42));
		float alpha = clamp(shape * 1.45, 0.0, 0.96);
		if (alpha < 0.03) discard;
		float heat = clamp((1.0 - uv.y * 0.84) * (1.0 - dist * 0.48) + (n2 - 0.5) * 0.18, 0.0, 1.0);
		vec3 col = mix(tip_col, mid_col, smoothstep(0.10, 0.54, heat));
		col = mix(col, core_col, smoothstep(0.56, 0.92, heat));
		ALBEDO = col * (intensity * mix(0.68, 1.32, heat));
		ALPHA = alpha;
	}
}
