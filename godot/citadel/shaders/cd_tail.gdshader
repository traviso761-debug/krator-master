shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PEACOCK'S TAIL, a wall and a ceiling wide (cd_harem_valide.gd): painted on polished lime in ground stones, glimmer and gold, feather over feather. Every feather
// starts from one point low on the north wall and ends in an eye; where the wall ends the tail goes on over the ceiling, as if the corner were not there. The nearest rank
// lies on top. What colour a barb is depends on where one stands, as it does on the bird. The eyes themselves are glass, and are built (`Tail.eyes` knows the same places).
// In the zone's own axes: VERTEX must be the zone's, so draw it in z.k.
uniform vec3 from = vec3(-1.0, 2.4, 13.6);      // where they start: x, y on the wall, and the wall's z
uniform float top = 10.0;                       // where the wall ends
uniform float r0 = 4.7;                         // the first rank's eyes, and from rank to rank
uniform float dr = 1.95;
uniform float arc = 1.85;                       // from eye to eye along a rank
uniform float wide = 1.66;                      // how far round it goes on either side (radians)
uniform float near = 0.0;                       // nothing nearer than this
varying vec2 at;

void vertex() {
	at = NORMAL.y < -0.5 ? vec2(VERTEX.x, top + VERTEX.z - from.z) : VERTEX.xy;
	at -= from.xy;
}
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
void fragment() {
	float R = length(at);
	float a = atan(at.x, at.y);
	float face = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float px = length(fwidth(at));
	vec3 c = vec3(0.004, 0.030, 0.042);
	float metal = 0.0, rough = 0.34, shaft = 0.0;
	bool done = false;
	for (int j = 0; j < 11 && !done; j++) {
		float re = r0 + dr * float(j);
		if (R > re + 1.05) { continue; }
		float da = arc / re;
		float off = (j & 1) == 1 ? 0.5 : 0.0;
		float i = round(a / da - off) + off;
		if (abs(i * da) > wide) { continue; }
		vec2 d = vec2(sin(i * da), cos(i * da));
		float s = dot(at, d);
		float t = dot(at, vec2(d.y, -d.x));
		float v = s - re;
		float w = v > 0.0 ? 0.80 * sqrt(max(0.0, 1.0 - v * v / 0.98)) : mix(0.10, 0.80, smoothstep(-3.0, -0.10, v)) ;
		if (abs(t) < w && s > near) {
			done = true;
			float e = abs(t) / max(w, 1e-3);
			float barb = (s - abs(t) * 1.25) * 15.0 + h1(vec2(float(j), i)) * 7.0;
			float line = mix(0.5, abs(fract(barb) * 2.0 - 1.0), clamp(1.3 - px * 34.0, 0.0, 1.0));
			// (what a barb throws back goes from green to blue to bronze as one walks by, and never jumps)
			float k = 0.5 - 0.5 * cos(6.2831853 * (0.42 * (1.0 - face) + 0.055 * v + 0.12 * e + 0.05 * h1(vec2(floor(barb), i * 3.1)) + 0.09 * float(j & 3)));
			vec3 green = mix(vec3(0.0045, 0.060, 0.036), vec3(0.042, 0.088, 0.016), smoothstep(0.10, 0.60, k));
			green = mix(green, vec3(0.105, 0.066, 0.020), smoothstep(0.66, 1.0, k) * 0.8);
			vec3 blue = mix(vec3(0.003, 0.062, 0.088), vec3(0.004, 0.022, 0.110), smoothstep(0.2, 0.8, k));
			c = mix(green, blue, smoothstep(1.25, 0.70, length(vec2(t * 1.15, v))));
			c *= mix(0.42, 1.18, line) * mix(1.0, 0.55, smoothstep(0.72, 1.0, e));
			metal = 0.55 * line; rough = mix(0.46, 0.26, line);
			shaft = smoothstep(0.026 + px, 0.026 - px, abs(t)) * step(v, -0.5);
			float rim = smoothstep(0.93 - px * 2.0, 0.97, e) * step(-1.8, v);
			c = mix(c, vec3(0.47, 0.31, 0.105), max(shaft, rim * 0.35));
			metal = mix(metal, 1.0, max(shaft, rim * 0.5)); rough = mix(rough, 0.28, shaft);
		}
	}
	ALBEDO = c;
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = 0.5;
}
