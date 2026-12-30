shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// TROUT in a brook as deep as a hand (cd_z_kitchen.gd): they stand against the stream, and now and then one drops back a little and comes up again. Nose at -z.
varying float own;
varying vec3 at;

float h1(float n) { return fract(sin(mod(n, 4096.0) * 12.9898 + 4.1) * 43758.5453); }
void vertex() {
	own = h1(float(INSTANCE_ID % 4096) + 3.0);
	at = VERTEX;
	float t = mod(TIME, 1024.0) * (0.8 + 0.4 * own) + own * 50.0;
	float w = clamp((VERTEX.z + 0.05) / 0.17, 0.0, 1.0);
	VERTEX.x += sin(t * 6.5 - VERTEX.z * 24.0) * 0.016 * w * w + 0.010 * sin(t * 0.9);
	VERTEX.z += 0.11 * sin(t * 0.21) + 0.05 * sin(t * 0.53 + 2.0);
}
void fragment() {
	float up = smoothstep(-0.008, 0.024, at.y);
	float spot = fract(sin(dot(floor(at.xz * vec2(150.0, 95.0)), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 c = mix(vec3(0.16, 0.145, 0.10), vec3(0.020, 0.022, 0.014), up);
	ALBEDO = mix(c, vec3(0.006, 0.006, 0.005), step(0.86, spot) * 0.8);
	ROUGHNESS = 0.22;
	SPECULAR = 0.55;
}
