shader_type spatial;
render_mode cull_back, unshaded;
// A LENS OF THE ANCIENTS' RING, lit from behind: its colour is deep at the edge and hot in the middle, and there are rings in it.
uniform vec3 hue = vec3(1.0, 0.1, 0.05);
uniform float on = 1.0;
uniform float wide = 0.345;
uniform float three = 0.0;             // 1: the ninth, which is not round: a prism, as clear as water until it is lit, and at its edges are the other eight
varying vec3 at;

void vertex() {
	at = VERTEX;
}

vec3 bow(float x) { return clamp(abs(fract(x + vec3(0.0, 0.667, 0.333)) * 6.0 - 3.0) - 1.0, 0.0, 1.0); }

void fragment() {
	if (three > 0.5) {
		float g = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
		float e = smoothstep(0.075, 0.150, length(at.xy));
		float bands = bow(g * 1.2 + at.z * 1.7).x;
		vec3 c3 = bow(g * 1.2 + at.z * 1.7 + 0.1);
		ALBEDO = mix(vec3(0.030, 0.034, 0.038) + vec3(0.16) * pow(g, 3.0) + c3 * c3 * 0.05 * e, mix(vec3(1.0, 0.98, 0.95) * 2.1, c3 * c3 * 1.2 + 0.15, 0.65 * e * (0.4 + 0.6 * bands)), on);
	} else {
	float r = clamp(length(at.xy) / wide, 0.0, 1.0);
	float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float rings = 0.5 + 0.5 * cos(r * r * 74.0);
	float core = exp(-r * r * 26.0);
	vec3 c = hue * mix(0.50, 1.10, f) * mix(0.72, 1.0, rings) * (1.0 - 0.45 * smoothstep(0.80, 1.0, r));
	c += mix(hue, vec3(1.0), 0.55) * core * 3.0 * f;
	ALBEDO = c * on + vec3(0.010) * (1.0 - on);
	}
}
