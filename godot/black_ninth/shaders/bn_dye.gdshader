shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// DYE: a vat full of it, seen over its rim (kind 0; UV in metres from the vat's middle), or a runnel of it in a floor (kind 1; UV.x metres along it, the way it
// runs, UV.y 0..1 across). It is as full of colour as cloth is, and it shines: a skin lies on it, thickest at the rim, and rafts of the skin go round against the
// hand; now and then something drips into it from what hangs above.
uniform vec3 dye = vec3(0.30, 0.01, 0.01);
uniform vec3 skin = vec3(0.45, 0.20, 0.18);
uniform int kind = 0;
uniform float r = 1.3;
uniform float turn = 0.045;             // radians a second
uniform float drop = 3.1;               // seconds between two drops; 0: none
uniform float scum = 0.30;
uniform float rough = 0.05;
uniform float speed = 0.35;             // metres a second (a runnel)
instance uniform float stir = 0.0;      // something has just been put into it
varying vec3 ax;
varying vec3 az;
varying flat float own;

float h1(vec2 p) { p = mod(p, 1024.0); return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float vn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}
float fb(vec2 p) { return 0.52 * vn(p) + 0.27 * vn(p * 2.03 + 7.1) + 0.14 * vn(p * 4.1 + 3.3) + 0.07 * vn(p * 8.3 + 1.7); }

void vertex() {
	ax = normalize((MODEL_MATRIX * vec4(1, 0, 0, 0)).xyz);
	az = normalize((MODEL_MATRIX * vec4(0, 0, 1, 0)).xyz);
	vec3 w = (MODEL_MATRIX * vec4(0, 0, 0, 1)).xyz;
	own = fract(w.x * 0.137 + w.z * 0.271);
}

void fragment() {
	vec2 g = vec2(0.0);
	float s = 0.0;
	float v = 0.0;
	if (kind == 0) {
		float d = length(UV);
		float t = -TIME * turn * (1.0 + 2.0 * stir) + 2.1 * (1.0 - d / r) + own * 6.0;
		vec2 q = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t))) * UV;
		v = fb(q * 2.1 + 1.7 * vec2(fb(q * 1.3 + own * 9.0), fb(q * 1.3 + 4.7)));
		float edge = r - 0.02 - 0.13 * v;
		s = smoothstep(edge - 0.05, edge + 0.03, d);
		s = max(s, scum * smoothstep(0.54, 0.62, v) * (1.0 - smoothstep(0.62, 0.74, v)));
		for (int i = 0; i < 2; i++) {
			float ph = drop > 0.0 ? fract(TIME / (drop * 2.0) + float(i) * 0.5 + own) * drop * 2.0 : 9.0;
			vec2 c = vec2(0.22 + 0.24 * float(i), 0.0);
			float n = floor(TIME / max(drop * 2.0, 0.1) + float(i) * 0.5 + own);
			float an = h1(vec2(n, float(i) + 3.0)) * 6.283;
			c = vec2(cos(an), sin(an)) * (0.12 + 0.46 * h1(vec2(n, 8.0)));
			float rr = length(UV - c);
			float w = sin((rr - ph * 0.30) * 52.0) * exp(-pow((rr - ph * 0.30) * 6.5, 2.0)) * exp(-ph * 0.9);
			g += (UV - c) / max(rr, 0.01) * w * 0.34;
		}
		if (stir > 0.0) {
			g += UV / max(d, 0.05) * sin(d * 21.0 - TIME * 7.0) * 0.22 * stir;
			s *= 1.0 - 0.8 * stir;
		}
		g += 0.05 * (vec2(vn(q * 3.0 + 11.0), vn(q * 3.0 + 17.0)) - 0.5);
	} else {
		float x = UV.x - TIME * speed;
		v = fb(vec2(x * 5.0, UV.y * 1.6));
		s = scum * smoothstep(0.55, 0.72, v);
		s = max(s, 0.7 * smoothstep(0.36, 0.5, abs(UV.y - 0.5)));
		g = 0.10 * vec2(vn(vec2(x * 14.0, UV.y * 3.0)) - 0.5, 0.5 - vn(vec2(x * 14.0 + 5.0, UV.y * 3.0)));
	}
	vec3 up = normalize(cross(az, ax));
	NORMAL = normalize((VIEW_MATRIX * vec4(up - ax * g.x - az * g.y, 0.0)).xyz);
	ALBEDO = mix(dye * (0.62 + 0.76 * v), skin * (0.75 + 0.5 * v), s);
	ROUGHNESS = mix(rough, 0.62, s);
	SPECULAR = 0.5;
	METALLIC = 0.0;
}
