shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE HILL ITSELF: the granite gneiss the lower glass is hollowed out of, laid on by the three axes of the world and broken up by a second, larger sample. Wet where
// water comes down it, paler where it was cut with a drill, worn where it is walked on. (After black_ninth/shaders/bn_rock.gdshader.)
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 3.2;
uniform vec3 tint = vec3(1.0);
uniform float nscale = 1.0;
uniform float wet = 0.35;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float worn = 0.0;
uniform float sat = 1.0;
uniform float beds = 0.0;                // how much one bed of it differs from the next: broad, and never level for long
uniform vec3 vein = vec3(0.60, 0.56, 0.50);
uniform float vein_k = 0.0;              // quartz, in sheets
varying vec3 wp;
varying vec3 wn;

float h1(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
vec3 tri(sampler2D s, vec3 p, vec3 b, float t) {
	return texture(s, vec2(p.z, -p.y) / t).rgb * b.x + texture(s, p.xz / t).rgb * b.y + texture(s, vec2(p.x, -p.y) / t).rgb * b.z;
}
void fragment() {
	vec3 n0 = normalize(wn);
	vec3 b = pow(abs(n0), vec3(5.0));
	b /= b.x + b.y + b.z;
	vec3 q = wp + vec3(0.0, 0.35 * sin(wp.x * 0.21 + wp.z * 0.17), 0.0);
	float big = vn(wp * 0.11);
	float mid = vn(wp * 0.53 + 7.0);
	vec3 a = mix(tri(alb, q, b, tile), tri(alb, q * 0.37 + 11.3, b, tile), smoothstep(0.35, 0.65, mid));
	a *= mix(0.62, 1.42, big) * mix(0.85, 1.15, mid);
	float r = texture(rgh, vec2(q.x + q.z, -q.y) / tile).r;
	vec3 nx = texture(nrm, vec2(q.z, -q.y) / tile).rgb * 2.0 - 1.0;
	vec3 ny = texture(nrm, q.xz / tile).rgb * 2.0 - 1.0;
	vec3 nz = texture(nrm, vec2(q.x, -q.y) / tile).rgb * 2.0 - 1.0;
	vec3 wn2 = normalize(n0 + nscale * (vec3(0.0, nx.y, nx.x) * b.x + vec3(ny.x, 0.0, ny.y) * b.y + vec3(nz.x, nz.y, 0.0) * b.z));
	a = mix(vec3(dot(a, vec3(0.299, 0.587, 0.114))), a, sat);
	if (beds > 0.0) {
		float y = wp.y + 5.0 * (vn(vec3(wp.x, 0.0, wp.z) / 23.0) - 0.5) + 1.2 * mid + 0.22 * wp.x;
		float bd = vn(vec3(wp.x * 0.03, y * 0.62, wp.z * 0.03)) * 0.65 + vn(vec3(wp.x * 0.06, y * 1.9, wp.z * 0.06) + 9.0) * 0.35;
		a *= mix(1.0, mix(0.42, 1.55, bd), beds);
	}
	vec3 c = a * tint;
	float ro = r * rough_mul + rough_add;
	if (vein_k > 0.0) {                    // quartz: it fills cracks, and cracks are sheets; two sets of them, and most of either is empty
		float w1 = dot(wp, vec3(0.42, 0.86, 0.28)) + 2.6 * vn(wp * 0.13) + 0.34 * vn(wp * 0.9) + 0.05 * vn(wp * 5.0);
		float w2 = dot(wp, vec3(-0.71, 0.33, 0.62)) + 2.2 * vn(wp * 0.11 + 40.0) + 0.30 * vn(wp * 1.1 + 9.0);
		float d1 = abs(fract(w1 / 5.3) - 0.5) * 5.3;
		float d2 = abs(fract(w2 / 8.9) - 0.5) * 8.9;
		float t1 = 0.045 * smoothstep(0.45, 0.80, vn(wp * vec3(0.31, 0.45, 0.31) + 31.0)) * (0.5 + vn(wp * 2.3));
		float t2 = 0.022 * smoothstep(0.50, 0.85, vn(wp * vec3(0.37, 0.29, 0.37) + 77.0)) * (0.5 + vn(wp * 3.1));
		float px = max(length(fwidth(wp)), 0.0005);
		float k = max(clamp((t1 - d1) / px + 0.5, 0.0, 1.0) * step(0.004, t1), clamp((t2 - d2) / px + 0.5, 0.0, 1.0) * step(0.004, t2));
		c = mix(c, vein * tint, k * vein_k);
		ro = mix(ro, 0.35, k * vein_k);
	}
	float s = smoothstep(0.56, 0.80, vn(vec3(wp.x * 0.9, wp.y * 0.09, wp.z * 0.9) + 3.0)) * (1.0 - smoothstep(0.2, 0.7, abs(n0.y)));
	float wk = clamp(s * wet, 0.0, 1.0);
	c *= mix(1.0, 0.42, wk);
	ro = mix(ro, 0.16, wk);
	if (worn > 0.0) {
		float k = smoothstep(0.7, 0.95, n0.y) * worn;
		c = mix(c, c * 1.5 + 0.012, k);
		ro = mix(ro, 0.42, k * 0.6);
	}
	ALBEDO = c;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn2, 0.0)).xyz);
	ROUGHNESS = clamp(ro, 0.06, 1.0);
	SPECULAR = 0.45;
}
