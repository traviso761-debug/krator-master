shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A BOTTLE WITH A LAMP BEHIND IT, and the sheet of milky glass between the lamp and the bottle. A full bottle is a lens: what one sees in it is the sheet itself, lamps, leads and all,
// small and the wrong way round, through a colour that is deepest in the middle and goes black at the rim, where the glass turns the light aside. `stuff`: what is left of white light
// after a finger's breadth of it (linear).
uniform vec3 stuff = vec3(0.10, 0.55, 0.22);
uniform float energy = 1.0;
uniform float cloudy = 0.0;         // it has turned: nothing goes through it, it only shines a little
uniform float cool = 0.0;           // 1: the sheet is ice, which keeps the red of the lamps to itself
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

uniform float lumps = 0.0;          // m: something lies in it, fruit of this size
varying vec2 at;                    // where it stands before the sheet, along it and up

void vertex() {
	vec3 w = MODEL_MATRIX[3].xyz;
	id = hash(floor(vec2(float(INSTANCE_ID % 4096), dot(w, vec3(7.0, 13.0, 5.0)))));
	vec3 p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	at = vec2(p.x + p.z, p.y);
}

// the sheet at a place, along it and up: rgb its light, a the lead (0 on it)
vec4 sheet(vec2 p) {
	vec2 q = vec2(mod(p.x, apart.x) - apart.x * 0.5, mod(p.y - 0.12, apart.y) - apart.y * 0.36);
	vec2 n = vec2(floor(p.x / apart.x), floor((p.y - 0.12) / apart.y));
	float each = 0.80 + 0.35 * hash(n + 3.0);
	float near = exp(-dot(q, q) / 0.034) * each;
	float wide = exp(-dot(q, q) / 0.20) * each;
	float milk = 0.90 + 0.16 * (vn(p * vec2(9.0, 5.0)) - 0.5) + 0.10 * (vn(p * 31.0) - 0.5);
	float lead = smoothstep(0.004, 0.009, min(abs(mod(p.x + 0.177, 0.355) - 0.1775), 1.0));
	float l = (0.15 + 0.50 * wide + 0.62 * near) * milk;
	vec3 warm = mix(vec3(1.0, 0.62, 0.30), vec3(1.0, 0.84, 0.60), clamp(near * 1.3 + 0.25, 0.0, 1.0));
	vec3 cold = mix(vec3(0.10, 0.40, 0.62), vec3(0.62, 0.88, 0.94), clamp(near * 1.2 + 0.10, 0.0, 1.0));
	return vec4(mix(warm, cold, cool) * l, lead);
}

void fragment() {
	if (panel > 0.5) {
		vec4 s = sheet(vec2(UV.x, -UV.y));
		EMISSION = s.rgb * energy * mix(mix(0.05, 0.55, cool), 1.0, s.a);
		ALBEDO = vec3(0.30, 0.28, 0.25);
		ROUGHNESS = 0.30;
		SPECULAR = 0.3;
	} else {
		vec3 N = normalize(NORMAL);
		float nv = clamp(dot(N, normalize(VIEW)), 0.0, 1.0);
		vec4 s = sheet(at - vec2(N.x * 0.62, N.y * 0.44));      // (a bottle a hand and a half across, a hand before it: three leads and a lamp or two get into it)
		float deep = 0.22 + 1.45 * nv;
		float lie = 1.0;
		if (lumps > 0.0) {      // fruit against the glass, one behind the other as they have sunk: each lets the more light through the nearer its rim
			vec2 p = vec2(at.x, at.y) / lumps + 0.20 * vec2(vn(at * 26.0), vn(at * 26.0 + 9.0));
			vec2 i = floor(p);
			float top = 0.0;
			float which = 0.0;
			vec2 n = vec2(1.0, 0.0);
			for (int y = -1; y <= 1; y++) {
				for (int x = -1; x <= 1; x++) {
					vec2 g = i + vec2(float(x), float(y));
					vec2 c = g + 0.5 + 0.30 * (vec2(hash(g), hash(g + 7.3)) * 2.0 - 1.0) + vec2(0.25 * mod(g.y, 2.0), 0.0);
					float R = 0.66 + 0.12 * hash(g + 3.1);
					vec2 o = (p - c) * vec2(1.0, 1.0 + 0.16 * hash(g + 5.7)) / R;
					float d = dot(o, o);
					float high = d < 1.0 ? sqrt(1.0 - d) + 0.75 * hash(g + 11.7) + 0.02 : 0.0;
					if (high > top) {
						top = high;
						which = hash(g + 11.7);
						n = o;
					}
				}
			}
			float thick = top > 0.0 ? sqrt(max(0.0, 1.0 - dot(n, n))) : 0.0;
			float pit = which > 0.45 ? smoothstep(0.36, 0.16, length(n * vec2(1.0, 0.74) + 0.18 * (which - 0.7))) : 0.0;      // (some lie with the hollow outward where the stone was)
			lie = mix(1.12, 0.74 + 0.30 * which, smoothstep(0.0, 0.42, thick)) * (1.0 - 0.26 * pit) * (1.0 - 0.18 * n.y * thick);
			deep *= 0.60 + 0.62 * thick;
			s.rgb = mix(s.rgb, vec3(dot(s.rgb, vec3(0.45))) * vec3(1.0, 0.86, 0.68), 0.70);
			s.a = mix(1.0, s.a, 0.25);
		}
		vec3 t = pow(max(stuff, vec3(1e-4)), vec3(deep));
		float rim = smoothstep(0.02, 0.50, nv);
		vec3 through = t * s.rgb * mix(0.16, 1.0, s.a) * rim * lie * 1.75;
		vec3 turned = vec3(0.20, 0.175, 0.13) * (0.35 + 0.65 * nv) * (0.75 + 0.5 * vn(UV * 60.0));
		EMISSION = mix(through, turned * 0.45, cloudy) * energy;
		ALBEDO = mix(vec3(0.015), vec3(0.42, 0.38, 0.30), cloudy);
		ROUGHNESS = 0.06;
		SPECULAR = 0.55;
	}
}
