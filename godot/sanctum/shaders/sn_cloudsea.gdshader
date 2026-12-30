shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled;
// THE CLOUD SEA: a winter inversion lying over the city and lapping at the building: billows that drift, lit on their crests,
// blue in their hollows, cut thin where the walls stand in it.
uniform float amp = 20.0;
uniform float scale = 0.0042;
uniform vec3 shade = vec3(0.42, 0.52, 0.66);
uniform vec3 crest = vec3(0.98, 0.97, 0.95);
uniform float speed = 0.012;
varying vec3 wp;
varying float hh;

vec2 g2(vec2 p) { p = mod(p, 289.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float n2(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(g2(i), f), dot(g2(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0)), u.x), mix(dot(g2(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0)), dot(g2(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0)), u.x), u.y);
}
float bil(vec2 p) { return 1.0 - abs(n2(p)) * 2.2; }
float sea(vec2 p, float lod) {
	float t = TIME * speed;
	p += vec2(n2(p * 0.6 + t * 0.7), n2(p * 0.6 + 7.3 - t * 0.5)) * 0.7;
	float h = 0.55 * bil(p + t) + 0.26 * bil(p * 2.3 - t * 1.4 + 3.1) ;
	if (lod > 0.3) h += 0.13 * bil(p * 5.1 + t * 2.2);
	if (lod > 0.6) h += 0.065 * bil(p * 11.3 - t * 3.0);
	return h;
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	hh = sea(wp.xz * scale, 0.0);
	VERTEX.y += (hh - 0.45) * amp;
	wp.y += (hh - 0.45) * amp;
}
void fragment() {
	float dist = length(wp - CAMERA_POSITION_WORLD);
	float lod = smoothstep(3500.0, 300.0, dist);
	float e = max(2.0, dist * 0.006);
	vec2 p = wp.xz;
	float a = sea(p * scale, lod);
	float b = sea((p + vec2(e, 0.0)) * scale, lod);
	float c = sea((p + vec2(0.0, e)) * scale, lod);
	vec3 n = normalize(vec3((a - b) * amp * 1.6 / e, 1.0, (a - c) * amp * 1.6 / e));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	float k = smoothstep(0.25, 0.95, a);
	ALBEDO = mix(shade, crest, k);
	EMISSION = shade * 0.10 * (1.0 - k);
	ROUGHNESS = 1.0;
	AO = mix(0.55, 1.0, k);
	AO_LIGHT_AFFECT = 0.35;
	BACKLIGHT = vec3(0.35);
}
