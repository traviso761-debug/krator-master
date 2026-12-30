shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT SOMEBODY HAS SCRATCHED INTO A WALL with a spoon, in the house's script: a card a few millimetres before the plaster, of which only the scratches are there.
// So many lines of the Song in a large hand, each as long as it is (len, 0..1 of the card). A scratch has a dark bottom and one side turned to the lamp: it is a
// height, and from a lamp on the floor under it each stands out
uniform sampler2D ink : filter_linear_mipmap_anisotropic, repeat_enable, hint_default_black;
uniform vec2 size = vec2(1.0, 0.6);
uniform float lines = 6.0;
uniform float seed = 0.0;
uniform float len[8];
uniform vec3 col = vec3(0.040, 0.034, 0.029);       // what has settled in it
uniform vec3 lip = vec3(0.54, 0.49, 0.40);          // the plaster under the wash, where it broke
uniform float deep = 1.0;

float h1(float x) { return fract(sin(x * 12.9898) * 43758.5453); }

float written(vec2 uv, vec2 gx, vec2 gy) {
	if (uv.x < 0.0 || uv.x > 1.0 || uv.y < 0.0 || uv.y > 1.0) return 0.0;
	float l = floor(uv.y * lines);
	float v = fract(uv.y * lines);
	// (nobody writes along a ruler on a wall: a line climbs a little)
	v += (uv.x - 0.3) * 0.16 * (h1(l * 2.9 + seed) - 0.3);
	if (v < 0.10 || v > 0.90) return 0.0;
	float lh = size.y / lines;
	float su = size.x / (lh * 0.80 * 16.0);
	int i = int(l);
	if (i > 7 || uv.x > len[i]) return 0.0;
	float row = floor(h1(l * 3.3 + seed) * 8.0);
	float u = h1(l * 5.7 + seed) + uv.x * su;
	return textureGrad(ink, vec2(u, (row + clamp((v - 0.10) / 0.80, 0.02, 0.98)) / 8.0), gx * vec2(su, 0.0) + vec2(0.0, gx.y * lines / 0.80 / 8.0), gy * vec2(su, 0.0) + vec2(0.0, gy.y * lines / 0.80 / 8.0)).r;
}

void fragment() {
	vec2 uv = vec2(fract(UV.x), UV.y);
	vec2 gx = dFdx(uv);
	vec2 gy = dFdy(uv);
	float w = written(uv, gx, gy);
	vec2 e = vec2(0.0022) / size;
	float wx = written(uv + vec2(e.x, 0.0), gx, gy);
	float wy = written(uv + vec2(0.0, e.y), gx, gy);
	float far = smoothstep(0.03, 0.10, fwidth(uv.y) * lines);
	float k = mix(smoothstep(0.24, 0.62, w), min(w * 1.8, 1.0), far);
	float rim = max(smoothstep(0.06, 0.30, w), max(smoothstep(0.06, 0.30, wx), smoothstep(0.06, 0.30, wy))) * (1.0 - k);
	ALBEDO = mix(lip, col, k);
	ALPHA = clamp(k * 0.94 + rim * 0.55 * (1.0 - far), 0.0, 1.0);
	NORMAL_MAP = normalize(vec3((wx - w) * 1.4 * deep, -(wy - w) * 1.4 * deep, 1.0)) * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = 0.92;
	SPECULAR = 0.2;
}
