shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A BOTTLE WITH A LAMP BEHIND IT, and the sheet of milky glass between the lamp and the bottle. What is in the bottle is thickest in its middle: there it has its full colour, and it
// goes black at the rim, where the glass turns the light aside. `stuff`: what is left of white light after a finger's breadth of it (linear).
uniform vec3 stuff = vec3(0.10, 0.55, 0.22);
uniform float energy = 1.0;
uniform float cloudy = 0.0;         // it has turned: nothing goes through it, it only shines a little
uniform float panel = 0.0;          // 1: the milky sheet. UV in metres: along it, and down from its foot (up is minus)
uniform vec2 apart = vec2(0.71, 0.95);      // the lamps behind it: from one to the next, and from row to row
varying flat float id;

float hash(vec2 p) {
	p = mod(p, 4096.0);
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	vec2 w = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), w.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), w.x), w.y);
}

void vertex() {
	vec3 w = MODEL_MATRIX[3].xyz;
	id = hash(floor(vec2(float(INSTANCE_ID % 4096), dot(w, vec3(7.0, 13.0, 5.0)))));
}

void fragment() {
	if (panel > 0.5) {
		vec2 p = vec2(UV.x, -UV.y);
		vec2 q = vec2(mod(p.x, apart.x) - apart.x * 0.5, mod(p.y - 0.12, apart.y) - apart.y * 0.36);
		vec2 n = vec2(floor(p.x / apart.x), floor((p.y - 0.12) / apart.y));
		float each = 0.80 + 0.35 * hash(n + 3.0);
		float near = exp(-dot(q, q) / 0.034) * each;
		float wide = exp(-dot(q, q) / 0.20) * each;
		float milk = 0.90 + 0.16 * (vn(p * vec2(9.0, 5.0)) - 0.5) + 0.10 * (vn(p * 31.0) - 0.5);
		float lead = smoothstep(0.004, 0.009, min(abs(mod(p.x + 0.177, 0.355) - 0.1775), 1.0));
		float l = (0.15 + 0.50 * wide + 0.62 * near) * milk;
		EMISSION = mix(vec3(1.0, 0.62, 0.30), vec3(1.0, 0.84, 0.60), clamp(near * 1.3 + 0.25, 0.0, 1.0)) * l * energy * mix(0.05, 1.0, lead);
		ALBEDO = vec3(0.30, 0.28, 0.25);
		ROUGHNESS = 0.30;
		SPECULAR = 0.3;
	} else {
		float nv = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
		vec3 t = pow(max(stuff, vec3(1e-4)), vec3(0.30 + 1.30 * nv));
		float rim = smoothstep(0.03, 0.52, nv);
		float mid = 0.70 + 0.55 * exp(-pow((nv - 0.90) / 0.16, 2.0));
		vec3 through = t * rim * mid * (0.62 + 0.62 * id);
		vec3 turned = vec3(0.20, 0.175, 0.13) * (0.35 + 0.65 * nv) * (0.75 + 0.5 * vn(UV * 60.0));
		EMISSION = mix(through, turned * 0.45, cloudy) * energy;
		ALBEDO = mix(vec3(0.015), vec3(0.42, 0.38, 0.30), cloudy);
		ROUGHNESS = 0.06;
		SPECULAR = 0.55;
	}
}
