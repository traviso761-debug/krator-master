shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, diffuse_burley;
// THE GLASS BEFORE THE SEALED LIBRARY (ls_z_keepers.gd). Old glass, thick, a little green at the edges and nowhere quite flat: what shines in the room shines in it, and one has to
// come close to see what is behind. UV in metres.
uniform vec3 tint = vec3(0.004, 0.007, 0.006);
uniform float thick = 0.26;
uniform float bend = 0.030;
uniform float glint = 1.9;                   // how bright a lamp stands in it, at the most

varying vec3 plain;

float h21(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h21(i), h21(i + vec2(1, 0)), f.x), mix(h21(i + vec2(0, 1)), h21(i + vec2(1, 1)), f.x), f.y); }
float h(vec2 p) { return vn(p * vec2(1.7, 3.1)) + 0.4 * vn(p * vec2(5.0, 7.3) + 3.0); }

void fragment() {
	float pane = floor(UV.x / 1.16 + 0.5);
	vec2 p = UV + pane * 3.7;
	float e = 0.02;
	float c = h(p);
	vec2 g = vec2(h(p + vec2(e, 0.0)) - c, h(p + vec2(0.0, e)) - c) / e * bend + (vec2(h21(vec2(pane, 1.0)), h21(vec2(pane, 2.0))) - 0.5) * 0.02;
	vec3 n = normalize(NORMAL + TANGENT * g.x + BINORMAL * g.y);
	plain = normalize(mix(FRONT_FACING ? NORMAL : -NORMAL, FRONT_FACING ? n : -n, 0.45));
	NORMAL = FRONT_FACING ? n : -n;
	float f = pow(1.0 - clamp(abs(dot(normalize(VIEW), NORMAL)), 0.0, 1.0), 5.0);
	ALBEDO = tint;
	ALPHA = mix(thick, 0.92, f);
	ROUGHNESS = 0.045;
	SPECULAR = 0.75;
}

// (a lamp in it is a stroke of light, as high as the lamp, and no brighter than its paper. The engine's own point of it burned a hole into the picture)
void light() {
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 h = normalize(LIGHT + VIEW);
	float x = dot(h, normalize(cross(plain, up)));
	float y = dot(h, up) - dot(plain, up);
	float s = exp(-(x * x * 4200.0 + y * y * 240.0));
	SPECULAR_LIGHT += LIGHT_COLOR / max(max(LIGHT_COLOR.r, LIGHT_COLOR.g), max(LIGHT_COLOR.b, 1e-4)) * min(s * ATTENUATION * 40.0, 1.0) * s * glint;
}
