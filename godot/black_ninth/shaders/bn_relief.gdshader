shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// THE COUNTRY ON THE SHADOW ABBOT'S TABLE (bn_z_s9.gd, tools/make_table.py): lime over birch, and on it four sands, laid by hand, a grain at a time, as his old Order lays
// them: ochre in the low country, ash above it, black on the heights, chalk for the snow; and black again wherever it is too steep for sand to lie. Each ends where the next
// begins, as sand does that was poured out of a horn. UV.x: how high a place lies (0 to 1); UV.y: how deep in a hollow (0 a crest, 1 a gully).
uniform vec3 sand : source_color = vec3(0.788, 0.627, 0.384);
uniform vec3 ash : source_color = vec3(0.560, 0.535, 0.500);
uniform vec3 coal : source_color = vec3(0.270, 0.245, 0.235);
uniform vec3 chalk : source_color = vec3(0.890, 0.868, 0.815);
uniform vec3 ends = vec3(0.154, 0.272, 0.444);      // where one stops and the next begins
uniform float steep_from = 0.30;
uniform float steep_to = 0.42;
varying vec3 p;
varying vec3 up;

float h1(vec2 q) {
	uvec2 u = uvec2(ivec2(q)) * uvec2(1597334677u, 3812015801u);
	return float((u.x ^ u.y) * 1597334677u) * (1.0 / 4294967295.0);
}

float noise(vec2 q) {
	vec2 i = floor(q);
	vec2 f = q - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y) * 2.0 - 1.0;
}

void vertex() {
	p = VERTEX;
	up = NORMAL;
}

void fragment() {
	vec2 q = p.xz + vec2(40.0);
	float t = UV.x + 0.026 * noise(q / 0.110) + 0.013 * noise(q / 0.038) + 0.004 * noise(q / 0.011);
	float w = max(0.0035, fwidth(t) * 0.7);
	vec3 c = mix(sand, ash, smoothstep(ends.x - w, ends.x + w, t));
	c = mix(c, coal, smoothstep(ends.y - w, ends.y + w, t));
	c = mix(c, chalk, smoothstep(ends.z - w, ends.z + w, t));
	float tilt = 1.0 - normalize(up).y + 0.05 * noise(q / 0.017);
	c = mix(c, coal, smoothstep(steep_from, steep_to, tilt) * 0.86);
	// a hand does not pour evenly; and each grain is a grain, for whoever puts his nose to it
	c *= 1.0 + 0.07 * noise(q / 0.021) + 0.05 * noise(q / 0.0052);
	float near = clamp(1.4 - max(fwidth(q.x), fwidth(q.y)) / 0.0010, 0.0, 1.0);
	c *= 1.0 + near * 0.45 * (h1(floor(q / 0.0012)) - 0.5);
	c *= clamp(1.24 - 0.72 * UV.y, 0.42, 1.0);
	ALBEDO = c;
	ROUGHNESS = 0.93;
	SPECULAR = 0.22;
	AO = clamp(1.30 - 0.80 * UV.y, 0.35, 1.0);
	AO_LIGHT_AFFECT = 0.25;
}
