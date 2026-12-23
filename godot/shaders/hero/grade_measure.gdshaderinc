#[compute]
#version 450
// The grade, first pass: the frame's light at an eighth of its size (log luminance), and its weighted sum for exposure.
// Read as text and compiled by krator/hero/hero_grade.gd; it is a .gdshaderinc so it needs no import and exports as it is.
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(set = 0, binding = 0) uniform sampler2D src;
layout(r16f, set = 0, binding = 1) uniform restrict writeonly image2D dst;
layout(set = 0, binding = 2, std430) restrict buffer Meter { int sum; int weight; float exposure; float pad; } meter;
layout(push_constant, std430) uniform Params { vec2 full; vec2 small; } p;

void main() {
	ivec2 c = ivec2(gl_GlobalInvocationID.xy);
	if (any(greaterThanEqual(c, ivec2(p.small)))) return;
	float s = 0.0;
	for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) {
		vec2 uv = (vec2(c) * 8.0 + vec2(x, y) * 2.0 + 1.0) / p.full;
		vec3 q = min(textureLod(src, uv, 0.0).rgb, vec3(12.0));
		s += log2(max(dot(q, vec3(0.2126, 0.7152, 0.0722)), 0.0005));
	}
	s /= 16.0;
	imageStore(dst, c, vec4(s));
	// the ground in the middle counts most, the sky least
	vec2 u = (vec2(c) + 0.5) / p.small;
	float w = exp(-dot((u - vec2(0.5, 0.62)) * vec2(1.5, 2.1), (u - vec2(0.5, 0.62)) * vec2(1.5, 2.1)) * 1.6);
	atomicAdd(meter.sum, int(s * w * 64.0));
	atomicAdd(meter.weight, int(w * 64.0));
}
