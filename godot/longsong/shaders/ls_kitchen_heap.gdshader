shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// BARLEY, LYING (ls_z_kitchen.gd): what stands open in the sacks and in the sieve. Seen from the door it is a colour; bend over it, and it is grains, each as it fell:
// seven millimetres long, with a furrow down the one side. Drawn in the house's own measure, so that no two sacks have the same.
uniform vec3 pale : source_color = vec3(0.93, 0.80, 0.55);
uniform vec3 brown : source_color = vec3(0.60, 0.42, 0.22);
uniform float cell = 0.0062;
varying vec3 at;
varying vec3 up;

vec4 h4(vec2 p) {
	vec4 q = vec4(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)), dot(p, vec2(419.2, 371.9)), dot(p, vec2(97.3, 157.9)));
	return fract(sin(mod(q, 6283.1853)) * 43758.5453);
}

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	float far = length(VERTEX);
	float near = 1.0 - smoothstep(1.2, 3.8, far);
	vec3 mean = mix(brown, pale, 0.60) * 0.86;
	vec3 c = mean;
	vec3 n = normalize(up);
	float deep = 1.0;
	if (near > 0.0) {
		float top = -1.0;
		vec3 best = brown * 0.46;
		vec2 tilt = vec2(0.0);
		for (int l = 0; l < 2; l++) {
			vec2 p = at.xz / cell + vec2(float(l) * 0.5, float(l) * 17.37);
			vec2 g = floor(p);
			for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
				vec2 o = g + vec2(float(i), float(j));
				vec4 h = h4(o + float(l) * 41.0);
				vec2 d = p - o - 0.15 - 0.7 * h.xy;
				float a = h.z * 6.2831853;
				vec2 e = vec2(d.x * cos(a) + d.y * sin(a), d.y * cos(a) - d.x * sin(a));      // along the grain, and across it
				vec2 s = e / vec2(0.60, 0.27 * (1.0 - 0.35 * abs(e.x)));
				float k = dot(s, s);
				if (k < 1.0) {
					float z = h.w * 0.7 + float(l) * 0.35 + 0.45 * sqrt(1.0 - k);
					if (z > top) {
						top = z;
						best = mix(brown, pale, clamp(0.35 + 0.75 * h.w + 0.25 * (h.x - 0.5), 0.0, 1.0));
						best *= 1.0 - 0.30 * smoothstep(0.075, 0.0, abs(e.y)) * step(0.35, h.y);
						best *= 0.74 + 0.26 * smoothstep(0.0, 0.9, z);
						vec2 q = vec2(s.x * 0.45, s.y);
						tilt = vec2(q.x * cos(a) - q.y * sin(a), q.x * sin(a) + q.y * cos(a));
					}
				}
			}
		}
		deep = mix(1.0, clamp(0.55 + 0.45 * top, 0.4, 1.0), near);
		c = mix(mean, best, near);
		n = normalize(n + vec3(tilt.x, 0.0, tilt.y) * 0.70 * near);
	}
	ALBEDO = c;
	AO = deep;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = 0.62;
	SPECULAR = 0.35;
}
