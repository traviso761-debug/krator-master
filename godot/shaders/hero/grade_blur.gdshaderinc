#[compute]
#version 450
// The grade, second pass, run along x and then y: the local light, blurred without crossing a strong edge (so a dark cliff
// against the sky gets no halo).
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(r16f, set = 0, binding = 0) uniform restrict readonly image2D src;
layout(r16f, set = 0, binding = 1) uniform restrict writeonly image2D dst;
layout(push_constant, std430) uniform Params { ivec2 small; ivec2 dir; } p;

void main() {
	ivec2 c = ivec2(gl_GlobalInvocationID.xy);
	if (any(greaterThanEqual(c, p.small))) return;
	float m = imageLoad(src, c).r, s = m, w = 1.0;
	for (int i = 1; i <= 12; i++) {
		float g = exp(-float(i * i) / 72.0);
		for (int k = -1; k <= 1; k += 2) {
			float q = imageLoad(src, clamp(c + p.dir * i * k, ivec2(0), p.small - 1)).r;
			float e = q - m;
			float a = g * exp(-e * e * 0.42);
			s += q * a; w += a;
		}
	}
	imageStore(dst, c, vec4(s / w));
}
