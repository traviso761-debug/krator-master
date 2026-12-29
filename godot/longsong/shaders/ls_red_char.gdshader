shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WOOD THAT HAS BEEN IN A FIRE (ls_z_red.gd): black, and cracked across its length into scales like a lizard's, each of them a little higher in the middle, with the grey silk that
// char has where light goes along it. UV in metres, x along the timber. Where `deep` is less than one it is only scorched, and the wood shows brown in the cracks.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 scale = vec2(15.0, 26.0);    // scales to the metre, along and across
uniform float deep = 1.0;
uniform vec3 brown = vec3(0.115, 0.062, 0.034);
uniform float ash = 0.35;
varying vec3 wp;
varying vec3 wn;

vec2 h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i).x, h2(i + vec2(1.0, 0.0)).x, f.x), mix(h2(i + vec2(0.0, 1.0)).x, h2(i + vec2(1.0, 1.0)).x, f.x), f.y);
}
// how far from the nearest crack, and which scale this is
vec3 cells(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float a = 9.0;
	float b = 9.0;
	vec2 id = i;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y));
		vec2 o = 0.5 + (h2(i + g) - 0.5) * vec2(0.72, 0.62);
		vec2 d = g + o - f;
		float l = max(abs(d.x) * 0.92 + abs(d.y) * 0.25, abs(d.y));
		if (l < a) { b = a; a = l; id = i + g; } else if (l < b) { b = l; }
	}
	return vec3(b - a, id);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec2 u = UV + (vec2(vn(UV * 5.0), vn(UV * 5.0 + 9.0)) - 0.5) * 0.05;
	vec2 p = u * scale;
	float e = 0.10;
	vec3 c0 = cells(p);
	float hx = cells(p + vec2(e, 0.0)).x - cells(p - vec2(e, 0.0)).x;
	float hy = cells(p + vec2(0.0, e)).x - cells(p - vec2(0.0, e)).x;
	float k = smoothstep(0.02, 0.32, c0.x);
	float far = clamp(length(fwidth(UV)) * scale.y * 1.2, 0.0, 1.0);
	float own = h2(c0.yz).x;
	vec3 wood = texture(alb, UV.yx * vec2(1.2, 0.7)).rgb * brown * 5.0;
	vec3 c = mix(wood * 0.5, vec3(0.0085, 0.0082, 0.0086) * (0.7 + 0.8 * own), mix(k, 0.8, far) * deep + (1.0 - deep) * 0.25);
	c *= mix(mix(0.30, 1.0, k), 0.8, far);
	float up = clamp(normalize(wn).y, 0.0, 1.0);
	c = mix(c, vec3(0.23, 0.22, 0.21), ash * up * smoothstep(0.42, 0.85, vn(wp.xz * 9.0) * 0.6 + vn(wp.xz * 31.0 + wp.y * 9.0) * 0.4));
	ALBEDO = c;
	ROUGHNESS = mix(0.46, 0.75, own) ;
	SPECULAR = 0.55;
	vec2 g = -vec2(hx, hy) * mix(1.15, 0.2, far) * deep;
	NORMAL = normalize(NORMAL + TANGENT * g.x + BINORMAL * g.y);
	AO = mix(mix(0.35, 1.0, k), 0.85, far);
}
