shader_type spatial;
render_mode cull_back;
// EIGHT HUNDRED YEARS OF CLAY (the Chronicle Hall). One tube to a year, fired in the year it is for: the first are as black as the smoke of the lamps they were read by,
// the last are still the colour of the pit. Which year one is, is told by where it lies: a century to a pier, the piers in pairs from the north (the east one first),
// ten rows of ten, from the floor up. `at`: the hall's own middle in the world. `body`: what they are bedded in, which has the pier's own age.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.4);
uniform vec3 at = vec3(0.0, 49.0, 134.0);
uniform float first_z = -7.2;
uniform float pitch = 5.2;
uniform float tile = 0.9;
uniform float nscale = 0.5;
uniform bool body = false;
uniform float dark = 1.0;
varying float year;
varying float own;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	vec3 o = (body ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : MODEL_MATRIX[3].xyz) - at;
	float c = 2.0 * floor((o.z - first_z) / pitch + 0.5) + (o.x < 0.0 ? 1.0 : 0.0);
	year = clamp((c + clamp((o.y - 0.5) / 2.2, 0.0, 0.99)) / 8.0, 0.0, 1.0);
	own = body ? 0.5 : h1(floor(o.xy * 41.0) + floor(o.z * 3.0));
}

void fragment() {
	vec2 uv = UV / tile + (body ? vec2(0.0) : vec2(own * 7.3, own * 3.1));
	vec3 t = texture(alb, uv).rgb / mean_c;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722));
	float y = clamp(year + (own - 0.5) * 0.16, 0.0, 1.0);
	vec3 c = mix(vec3(0.040, 0.028, 0.022), vec3(0.205, 0.092, 0.050), smoothstep(0.0, 0.55, y));
	c = mix(c, vec3(0.560, 0.335, 0.205), smoothstep(0.45, 1.0, y));
	c *= mix(0.80, 1.22, own) * mix(0.55, 1.25, clamp(l * 0.5, 0.0, 1.0)) * dark;
	ALBEDO = c;
	ROUGHNESS = clamp(texture(rgh, uv).r * mix(0.62, 1.05, y) + 0.04, 0.2, 1.0);
	SPECULAR = mix(0.45, 0.25, y);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
}
