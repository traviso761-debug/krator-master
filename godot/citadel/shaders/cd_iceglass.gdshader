shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// A PANE OF CLEAR ICE one looks into: nearly nothing in the middle, white at its edges and along two or three cracks. UV 0..1 over the pane; size in metres.
uniform vec2 size = vec2(0.9, 1.1);
uniform vec3 tint : source_color = vec3(0.80, 0.94, 1.0);
uniform vec4 pond = vec4(0.0);      // a frozen pond instead: its middle in the mesh's own metres, its radius
varying vec3 wp;
varying vec3 lp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lp = VERTEX; }
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
float cracks(vec2 p) {
	vec2 b = floor(p), f = fract(p);
	float d1 = 9.0, d2 = 9.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 g = vec2(float(i), float(j));
		vec2 r = g + h2(b + g) - f;
		float d = dot(r, r);
		if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
	}
	return sqrt(d2) - sqrt(d1);
}
void fragment() {
	vec2 p = UV * size;
	vec2 q = vec2(wp.x + wp.z, wp.y);
	vec2 e = min(p, size - p);
	float rim = 1.0 - smoothstep(0.0, 0.13, min(e.x, e.y) + 0.05 * (h2(floor(q * 23.0)).x - 0.5));
	float cr = 1.0 - smoothstep(0.0, 0.028, cracks(q * 1.15));
	float veil = 0.5 + 0.5 * sin(q.x * 5.0 + sin(q.y * 7.0) * 1.3);
	if (pond.w > 0.0) {
		q = lp.xz * 0.42;
		rim = smoothstep(pond.w - 0.75, pond.w, length(lp.xz - pond.xz) + 0.35 * (h2(floor(lp.xz * 31.0)).x - 0.5));
		cr = (1.0 - smoothstep(0.0, 0.016, cracks(q))) * 0.8;
		veil = 0.15;
	}
	ALBEDO = tint * (0.55 + 0.35 * rim);
	ALPHA = clamp(0.07 + 0.10 * veil + 0.72 * rim * rim + 0.38 * cr, 0.0, 0.92);
	ROUGHNESS = mix(0.05, 0.5, rim);
	SPECULAR = 0.35;
}
