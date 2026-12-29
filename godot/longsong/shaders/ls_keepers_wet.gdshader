shader_type spatial;
render_mode blend_mix, depth_draw_never, diffuse_burley;
// WHERE SOMEBODY HAS STOOD WHO CAME OUT OF THE WATER (ls_z_keepers.gd): the floor under it darker, and a film on it that takes the lamps. It dries from the edge.
// UV.x: 0 in the middle, 1 at the edge. UV.y: how much is left of it (1: this minute).
uniform float dark = 0.66;

float h21(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 p = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xz;
	float n = 0.55 * vn(p * 13.0) + 0.30 * vn(p * 34.0 + 7.0) + 0.15 * vn(p * 90.0 + 3.0);
	float a = smoothstep(1.0, 0.66, UV.x + (n - 0.5) * 0.62);
	float film = smoothstep(0.35, 0.75, a * (0.55 + 0.75 * n));
	ALBEDO = vec3(0.020, 0.016, 0.011);
	ALPHA = a * dark * mix(0.45, 1.0, UV.y) * mix(0.82, 1.0, n);
	ROUGHNESS = mix(0.55, 0.12, film * UV.y);
	SPECULAR = mix(0.3, 0.6, film);
}
