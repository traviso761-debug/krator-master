shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// GREEN FLESH: a pitcher, a trumpet, a stalk, the rim of a pad; so thin that a lamp behind it, or in it, shows its veins. UV as the kit lays it: metres on
// what is turned (x round it, y down from 0), 0..1 on what is laid as a cloth; `gap` and `at` are in the same measure.
uniform vec3 skin = vec3(0.060, 0.170, 0.040);
uniform vec3 vein = vec3(0.016, 0.050, 0.012);
uniform float gap = 0.012;              // from one vein to the next
uniform float net = 0.6;                // the small ones between them
uniform vec3 pane = vec3(0.0);          // pale windows in it, as a cobra lily has: how pale
uniform vec3 at = vec3(0.0, 1.0, 0.02); // ... from this far along it to that, and their size
uniform vec3 ink = vec3(0.0);           // it darkens toward this end: from, to, how much
uniform float back = 2.4;
uniform vec3 glow = vec3(0.42, 1.0, 0.14);
uniform float energy = 0.0;             // a small flame in it
uniform vec2 lamp = vec2(0.2, 0.12);    // ... how far along, and how far it is felt
uniform float rough = 0.36;
uniform float flick = 1.0;
instance uniform float dim = 1.0;
varying flat float own;

float h2(vec2 p) {
	p = fract(p * vec2(127.13, 311.71));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1.0, 0.0)), f.x), mix(h2(i + vec2(0.0, 1.0)), h2(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	own = w.x * 3.1 + w.z * 2.3 + float(INSTANCE_ID) * 1.7;
}

void fragment() {
	vec2 u = vec2(UV.x, abs(UV.y));
	float w = fwidth(u.x / gap) + 1e-4;
	float wob = 0.30 * (vn(vec2(u.x / gap * 0.6, u.y / gap * 0.22)) - 0.5);
	float v = abs(fract(u.x / gap + wob) - 0.5);
	float line = smoothstep(0.36, 0.48, v);
	float cr = abs(vn(vec2(u.x / gap * 1.15, u.y / gap * 0.8)) * 2.0 - 1.0);
	line = max(line, net * 0.7 * smoothstep(0.24, 0.05, cr));
	line = mix(0.25, line, clamp(0.5 / w, 0.0, 1.0));
	vec3 c = mix(skin, vein, line);
	float s = 0.0;
	if (pane.g > 0.0) {
		vec2 g = u / at.z;
		vec2 i = floor(g);
		vec2 f = fract(g) - 0.5 - (vec2(h2(i + 7.0), h2(i + 13.0)) - 0.5) * 0.45;
		s = smoothstep(0.36, 0.22, length(f) / (0.55 + 0.6 * h2(i))) * smoothstep(at.x, at.x + at.z * 2.0, u.y) * smoothstep(at.y, at.y - at.z * 2.0, u.y);
		s *= clamp(0.35 * at.z / max(fwidth(u.x), 1e-5), 0.0, 1.0);
		c = mix(c, pane, s);
	}
	if (ink.z > 0.0) {
		c *= 1.0 - ink.z * smoothstep(ink.x, ink.y, u.y);
	}
	float n = 0.82 + 0.36 * vn(u / gap * 0.13);
	ALBEDO = c * n;
	BACKLIGHT = c * n * back;
	float d = (u.y - lamp.x) / max(lamp.y, 1e-3);
	float fl = 1.0 + flick * (0.05 * sin(TIME * 8.3 + own) + 0.05 * sin(TIME * 4.7 + own * 1.3));
	float fr = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 0.5);
	EMISSION = glow * energy * dim * fl * exp(-d * d) * mix(1.0, 0.30, line) * mix(0.5, 1.0, fr) * (1.0 + 1.5 * s);
	ROUGHNESS = rough;
	SPECULAR = 0.45;
}
