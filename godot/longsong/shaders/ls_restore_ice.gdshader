shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// BLOCKS OF LAKE ICE WITH THE DAY BEHIND THEM (ls_z_restore.gd). UV: metres along the wall and up it. Clear at the heart of a block, white and full of threads of air toward its
// edges; here and there something that was in the lake that winter.
uniform vec2 block = vec2(0.92, 0.46);
uniform float energy = 1.0;
uniform vec3 glow = vec3(0.60, 0.90, 0.94);

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { return 0.55 * vn(p) + 0.28 * vn(p * 2.1 + 3.7) + 0.17 * vn(p * 4.3 + 9.1); }

// (a leaf: longer than it is broad, and lying as it fell)
mat2 rotq(float a) { float t = a * 40.0; float c = cos(t); float n = sin(t); return mat2(vec2(c, n * 2.6), vec2(-n, c * 2.6)); }

void fragment() {
	vec2 p = UV;
	p.y = -p.y;
	float row = floor(p.y / block.y);
	p.x += mod(row, 2.0) * block.x * 0.5 + (h2(vec2(row, 3.0)) - 0.5) * 0.14;
	vec2 id = vec2(floor(p.x / block.x), row);
	vec2 q = p - id * block;
	vec2 e = min(q, block - q);
	float edge = min(e.x, e.y);
	float own = h2(id + 11.0);
	vec2 v = p + (vec2(vn(p * 3.0 + own * 9.0), vn(p.yx * 3.0 + 5.0)) - 0.5) * 0.24;
	float cloud = fb(v * vec2(2.6, 5.2) + own * 31.0);
	float air = smoothstep(0.72, 0.95, vn(vec2(p.x * 60.0, p.y * 7.0) + own * 17.0)) * smoothstep(0.35, 0.75, cloud);
	float crack = 1.0 - smoothstep(0.0, 0.035, abs(fb(v * 1.9 + own * 13.0) - 0.5));
	float white = clamp(smoothstep(0.16, 0.0, edge) * 0.75 + smoothstep(0.42, 0.85, cloud) * 0.55 + air * 0.5 + crack * 0.35 * smoothstep(0.4, 0.7, own), 0.0, 1.0);
	float joint = smoothstep(0.006, 0.020, edge);
	float leafy = own > 0.86 ? smoothstep(0.075, 0.055, length((q - block * 0.5) * rotq(own))) : 0.0;
	vec3 clear_ = vec3(0.10, 0.155, 0.150);
	vec3 milk = vec3(0.60, 0.67, 0.67);
	ALBEDO = mix(clear_, milk, white) * mix(0.35, 1.0, joint);
	float through = mix(1.0, 0.42, white) * (0.72 + 0.5 * own) * mix(0.18, 1.0, joint);
	EMISSION = glow * energy * through * (1.0 - 0.85 * leafy) * (0.80 + 0.35 * vn(p * 0.9 + 2.0));
	ROUGHNESS = mix(0.08, 0.38, white);
	SPECULAR = 0.35;
	NORMAL = normalize(NORMAL + (TANGENT * (vn(p * 9.0) - 0.5) + BINORMAL * (vn(p * 9.0 + 40.0) - 0.5)) * 0.10);
}
