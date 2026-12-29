shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, diffuse_lambert_wrap, specular_schlick_ggx;
// WATER THAT FALLS IN A SHEET (ls_z_cells.gd: the runnel's end, a pail turned over). Streaks that run down it, faster the farther; thin at its edges, torn at its foot.
// UV in metres, v upward from its lip.
uniform float speed = 1.5;
uniform vec3 tint = vec3(0.66, 0.74, 0.74);
uniform float dens = 0.62;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float down = max(0.0, -UV.y);
	float t = sqrt(2.0 * down / 9.81 + 0.02);      // (how long it has been falling: streaks stretch)
	vec2 q = vec2(UV.x, (t * 3.1 - TIME) * speed);
	float a = vn(vec2(q.x * 46.0, q.y * 5.0)) * 0.55 + vn(vec2(q.x * 110.0 + 7.0, q.y * 11.0)) * 0.45;
	float b = vn(vec2(q.x * 20.0 + 31.0, q.y * 3.0));
	float torn = smoothstep(0.0, 1.0, down * 1.1);
	float w = mix(0.55 + 0.45 * a, smoothstep(0.35, 0.75, a), torn);
	ALBEDO = tint;
	ALPHA = clamp(dens * w * (0.45 + 0.75 * b), 0.0, 1.0);
	NORMAL = normalize(NORMAL + (TANGENT * (a - 0.5) * 1.2));
	ROUGHNESS = 0.16;
	SPECULAR = 0.6;
}
