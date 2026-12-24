shader_type spatial;
render_mode cull_back, diffuse_lambert_wrap, specular_schlick_ggx;
// SUDS: bubbles of every size packed together, white, and on each a thin rainbow that goes round with the eye.
varying vec3 lp;
varying vec3 ln_;
void vertex() { lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; ln_ = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); }
vec3 h3(vec3 p) { p = mod(p, 1024.0); p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.xxy + p.yxx) * p.zyx); }
// the nearest bubble: the way out from its middle, and how far
vec4 cell(vec3 p) {
	vec3 i = floor(p - 0.5);
	float best = 9.0;
	vec3 way = vec3(0.0);
	for (int x = 0; x < 2; x++) for (int y = 0; y < 2; y++) for (int z = 0; z < 2; z++) {
		vec3 q = i + vec3(float(x), float(y), float(z));
		vec3 d = p - (q + 0.5 + (h3(q) - 0.5) * 0.7);
		float l = dot(d, d);
		if (l < best) { best = l; way = d; }
	}
	return vec4(way, sqrt(best));
}
void fragment() {
	float far = clamp(length(VERTEX) / 14.0, 0.0, 1.0);
	vec4 a = cell(lp * 15.0);
	vec4 b = cell(lp * 41.0 + 7.0);
	vec4 c = mod(floor(a.x * 2.0), 2.0) < 0.5 && a.w > 0.42 ? b : a;
	vec3 n = normalize(ln_ + 0.85 * (1.0 - far) * normalize(c.xyz + 1e-4) * smoothstep(0.0, 0.5, c.w));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float edge = smoothstep(0.36, 0.60, c.w);
	float f = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 film = 0.5 + 0.5 * cos(6.2831853 * (f * 1.3 + a.w * 0.9 + vec3(0.0, 0.33, 0.67)));
	ALBEDO = mix(vec3(0.84, 0.87, 0.90), vec3(0.50, 0.56, 0.64), edge * 0.55 * (1.0 - far)) * mix(vec3(1.0), film * 1.35 + 0.1, 0.30 * (1.0 - far));
	ROUGHNESS = 0.22;
	SPECULAR = 0.6;
	BACKLIGHT = vec3(0.25);
}
