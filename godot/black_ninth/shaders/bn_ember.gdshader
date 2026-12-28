// COALS: lumps with a crust of ash, each at its own heat, and in the cracks between them the fire, which breathes.
// Laid by the place itself (metres in the part's or the zone's own axes), so that it is the same on a bowl, a grate and a trough, whatever their UVs are.
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform float cell = 0.052;        // a coal, across
uniform float energy = 1.0;
uniform float ash = 0.45;          // how much of it is grey already
uniform float breath = 1.0;
instance uniform float dim = 1.0;
varying vec3 pp;
varying vec3 pn;

void vertex() {
	pp = VERTEX;
	pn = NORMAL;
}

vec3 h3(ivec3 p) {
	uint h = uint(p.x * 73856093) ^ uint(p.y * 19349663) ^ uint(p.z * 83492791);
	h = (h ^ (h >> 13u)) * 1274126177u;
	uint a = h ^ (h >> 16u);
	uint b = (a * 2654435769u) ^ (a >> 11u);
	uint c = (b * 2246822519u) ^ (b >> 15u);
	return vec3(float(a & 65535u), float(b & 65535u), float(c & 65535u)) / 65535.0;
}

float vn(vec2 p, int s) {
	ivec2 i = ivec2(floor(p));
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h3(ivec3(i, s)).x, h3(ivec3(i + ivec2(1, 0), s)).x, f.x), mix(h3(ivec3(i + ivec2(0, 1), s)).x, h3(ivec3(i + ivec2(1, 1), s)).x, f.x), f.y);
}

void fragment() {
	// the plane it lies in most nearly
	vec3 an = abs(pn);
	int side = an.y > max(an.x, an.z) * 0.7 ? 0 : (an.x > an.z ? 1 : 2);
	vec2 q = side == 0 ? pp.xz : (side == 1 ? pp.zy : pp.xy);
	vec2 p = q / cell;
	p += (vec2(vn(p * 1.3, 7), vn(p * 1.3 + 9.1, 8)) - 0.5) * 0.7;
	ivec2 i = ivec2(floor(p));
	vec2 f = fract(p);
	// the nearest lump and how far the crack beside it is
	float d1 = 9.0;
	float d2 = 9.0;
	vec3 who = vec3(0.0);
	vec2 to = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec3 r = h3(ivec3(i + ivec2(x, y), side));
			vec2 v = vec2(float(x), float(y)) + 0.15 + 0.7 * r.xy - f;
			float d = length(v);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				who = r;
				to = v;
			} else {
				d2 = min(d2, d);
			}
		}
	}
	float gap = d2 - d1;
	float t = mod(TIME, 512.0) * breath;
	float own = 0.5 + 0.5 * sin(t * (0.35 + 0.6 * who.y) + who.x * 6.2832);      // (each in its own time)
	float draught = vn(q * 5.0 + vec2(t * 0.35, -t * 0.22), 21);                      // (and what the air does over all of them)
	float hot = clamp(0.10 + 0.60 * who.z * who.z + 0.30 * own * draught + 0.55 * (draught - 0.5), 0.0, 1.0);
	float skin = vn(p * 4.1, 33) * 0.6 + vn(p * 9.7, 34) * 0.4;
	float crack = 1.0 - smoothstep(0.0, 0.10 + 0.16 * draught, gap + (skin - 0.5) * 0.10);
	float through = smoothstep(0.50, 0.95, hot + (skin - 0.5) * 0.9) * (1.0 - smoothstep(0.25, 0.75, d1));      // it glows through its crust, here and there
	float e = clamp(max(crack * (0.30 + 0.70 * hot), through * 0.70), 0.0, 1.0);
	vec3 fire = mix(vec3(0.50, 0.010, 0.0), vec3(1.0, 0.115, 0.003), smoothstep(0.08, 0.60, e));
	fire = mix(fire, vec3(1.0, 0.26, 0.02), smoothstep(0.70, 1.0, e));
	EMISSION = fire * (e * e * 0.80 + e * 0.05) * energy * dim;
	// a grey bloom of ash on what stands highest and burns least
	float grey = ash * smoothstep(0.35, 0.80, skin + 0.45 * (0.6 - d1)) * (1.0 - through) * (0.4 + 0.9 * who.y);
	ALBEDO = mix(vec3(0.010, 0.0085, 0.008), vec3(0.23, 0.215, 0.20), clamp(grey, 0.0, 1.0)) * (0.35 + 0.65 * smoothstep(0.0, 0.25, gap));
	ROUGHNESS = 0.96;
	SPECULAR = 0.12;
	// each stands up a little
	vec3 bend = side == 0 ? vec3(-to.x, 0.0, -to.y) : (side == 1 ? vec3(0.0, -to.y, -to.x) : vec3(-to.x, -to.y, 0.0));
	NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * bend, 0.0)).xyz * 1.3 * smoothstep(0.05, 0.6, d1) + (VIEW_MATRIX * vec4(vec3(skin - 0.5, 0.0, vn(p * 9.7 + 3.3, 35) - 0.5), 0.0)).xyz * 0.5);
}
