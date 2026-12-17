// Mycelia's ground (godot/mycelia/my_ground.gd): the banded rock on the canyon walls, projected from the side so its
// strata run level, and the mycelium over the flats, projected from above; both times the mesh's vertex colour.
// No normal maps: the mesh carries no tangents for a projected image. World-metre scales, matte (godot/CLAUDE.md 4; the biomes reference, 13).
shader_type spatial;
render_mode cull_back;

uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D flat_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D gold_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float gold_m = 4.0;   // metres one gold mycelium image covers
uniform float rock_m = 9.0;   // metres one rock image covers
uniform float flat_m = 3.5;   // metres one mycelium image covers

varying vec3 w_pos;
varying vec3 w_nrm;

// value noise with the C2 quintic fade (godot/CLAUDE.md 9), for the gold mycelium's patches (20 to 60 m across)
float hash21(vec2 p) {
	p = mod(p, 4096.0);
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x), mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 bw = pow(abs(w_nrm), vec3(4.0));
	bw /= max(1e-4, bw.x + bw.y + bw.z);
	vec2 ux = w_pos.zy / rock_m;
	vec2 uz = w_pos.xy / rock_m;
	vec2 uy = w_pos.xz / rock_m;
	vec3 rock = texture(rock_alb, ux).rgb * bw.x + texture(rock_alb, uz).rgb * bw.z + texture(rock_alb, uy).rgb * bw.y;
	vec2 uf = w_pos.xz / flat_m;
	vec3 flat_c = texture(flat_alb, uf).rgb;
	// the mycelium image's strands are bright on dark soil: softened toward its own mean so the ground reads as one surface
	flat_c = mix(vec3(dot(flat_c, vec3(0.333))), flat_c, 0.7) * 0.55 + 0.3 * vec3(0.55, 0.52, 0.48);
	float patch = vnoise(w_pos.xz / 38.0) * 0.65 + vnoise(w_pos.xz / 11.0) * 0.35;
	vec3 gold_c = texture(gold_alb, w_pos.xz / gold_m).rgb;
	gold_c = mix(vec3(dot(gold_c, vec3(0.333))), gold_c, 0.75) * 0.7 + 0.12 * vec3(0.5, 0.45, 0.3);
	flat_c = mix(flat_c, gold_c, smoothstep(0.55, 0.7, patch));
	float w_flat = smoothstep(0.62, 0.86, w_nrm.y);
	ALBEDO = mix(rock, flat_c, w_flat) * COLOR.rgb;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
	METALLIC = 0.0;
}
