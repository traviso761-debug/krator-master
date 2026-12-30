shader_type spatial;
render_mode cull_back, diffuse_burley, specular_disabled;
// A COCOON AS LONG AS A FOREARM, WITH A LAMP IN IT (cd_mulberry.gd): silk laid to and fro in long loops, thin where the light is and thick towards the tip. It hangs from its own thread, and
// all of it, thread and body, goes with whatever air there is. UV: round it in metres, and down it from 0 to 1; the piece's origin is where the thread is tied on.
uniform float shine = 1.0;
uniform float eve = 1.0;                    // how dark it is out of doors
uniform float inside = 0.0;                 // 1: one looks in by the hole
uniform float thread = 0.0;                 // 1: the thread it hangs by
varying vec3 at;
varying flat float one;
varying flat float two;
float h1(float x) { return fract(sin(x * 12.9898) * 43758.5453); }

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	float id = floor(o.x * 31.0) + floor(o.z * 47.0) * 1.7 + floor(o.y * 23.0) * 2.3;
	one = h1(mod(id, 997.0));
	two = h1(mod(id, 991.0) + 5.0);
	at = VERTEX;
	float w = mix(1.35, 2.6, two);
	VERTEX.x -= VERTEX.y * 0.0085 * (sin(TIME * w + one * 40.0) + 0.5 * sin(TIME * 0.37 + two * 9.0));
	VERTEX.z -= VERTEX.y * 0.0070 * (cos(TIME * w * 0.94 + one * 23.0) + 0.5 * sin(TIME * 0.29 + one * 9.0));
}

float strand(vec2 q, float a, float f, float px) {
	vec2 d = vec2(cos(a), sin(a));
	float x = dot(q, d) * f + 0.55 * sin(dot(q, vec2(-d.y, d.x)) * f * 0.11 + a * 7.0);
	float s = abs(fract(x) - 0.5) * 2.0;
	return mix(s * s, 0.33, smoothstep(0.35, 1.1, px * f));
}

void fragment() {
	vec2 q = vec2(UV.x, UV.y * 0.36);
	float px = max(length(dFdx(q)), length(dFdy(q)));
	vec3 silk = mix(mix(vec3(0.36, 0.27, 0.165), vec3(0.40, 0.24, 0.085), smoothstep(0.35, 0.65, one)), vec3(0.25, 0.26, 0.14), smoothstep(0.80, 0.86, one));      // (wild silk: tan, amber, a few still green)
	if (thread > 0.5) {
		ALBEDO = silk * 0.8;
		ROUGHNESS = 0.7;
	} else {
		float s = 0.0;
		s += strand(q, 0.45, 210.0, px) * 0.30;
		s += strand(q, -0.50, 185.0, px) * 0.30;
		s += strand(q, 1.05, 95.0, px) * 0.22;
		s += strand(q, -1.15, 120.0, px) * 0.18;
		float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.0);
		float t = UV.y;                                   // (0 at the tip, 1 at the hole)
		float lamp = exp(-pow((t - 0.66) / 0.24, 2.0)) * 0.80 + 0.20;
		float flick = 1.0 + 0.05 * sin(TIME * (7.0 + 3.0 * two) + one * 30.0) + 0.035 * sin(TIME * 17.0 + two * 50.0);
		ALBEDO = silk * mix(0.62, 1.0, s) * (0.9 + 0.25 * rim);
		vec3 warm = mix(vec3(1.0, 0.66, 0.30), vec3(1.0, 0.74, 0.42), lamp);
		EMISSION = warm * mix(vec3(1.0), silk * 2.5, 0.60) * mix(0.55, 1.15, s) * lamp * (1.0 - 0.42 * rim) * flick * shine * mix(0.05, 1.0, eve) * mix(1.0, 2.2, inside);
		ROUGHNESS = 0.82;
	}
}
