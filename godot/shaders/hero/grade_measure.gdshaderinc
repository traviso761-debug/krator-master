#[compute]
#version 450
// The grade, first pass: the frame's light at an eighth of its size (log luminance), its weighted sum for exposure, and how
// much of the frame stands at each brightness, a quarter of a stop a bin from 2^-10 up, without the sky (nor the sun in it). And
// how much of the land, weighed as the exposure is, stands in the sun: is as bright as `lit_at` (log2).
// Read as text and compiled by krator/hero/hero_grade.gd; it is a .gdshaderinc so it needs no import and exports as it is.
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(set = 0, binding = 0) uniform sampler2D src;
layout(r16f, set = 0, binding = 1) uniform restrict writeonly image2D dst;
layout(set = 0, binding = 2, std430) restrict buffer Meter { int sum; int weight; float exposure; float held; float mean; float bright; float seen; float sunny; int bins[64]; int lit; int land; } meter;
layout(set = 0, binding = 3) uniform sampler2D depth_tex;
layout(push_constant, std430) uniform Params { vec2 full; vec2 small; float lit_at; float pad0; float pad1; float pad2; } p;

void main() {
	ivec2 c = ivec2(gl_GlobalInvocationID.xy);
	if (any(greaterThanEqual(c, ivec2(p.small)))) return;
	float s = 0.0, part[4] = float[](0.0, 0.0, 0.0, 0.0);
	for (int y = 0; y < 4; y++) for (int x = 0; x < 4; x++) {
		vec2 uv = (vec2(c) * 8.0 + vec2(x, y) * 2.0 + 1.0) / p.full;
		float l = log2(max(dot(min(textureLod(src, uv, 0.0).rgb, vec3(12.0)), vec3(0.2126, 0.7152, 0.0722)), 0.0005));
		s += l;
		part[(y / 2) * 2 + x / 2] += l * 0.25;
	}
	s /= 16.0;
	float land = 0.0, lit = 0.0;
	for (int k = 0; k < 4; k++) {
		vec2 uv = (vec2(c) * 8.0 + vec2(k % 2, k / 2) * 4.0 + 2.0) / p.full;
		if (textureLod(depth_tex, uv, 0.0).r > 0.0) {
			atomicAdd(meter.bins[clamp(int((part[k] + 10.0) * 4.0), 0, 63)], 1);
			land += 0.25;
			lit += 0.25 * smoothstep(-0.45, 0.45, part[k] - p.lit_at);
		}
	}
	imageStore(dst, c, vec4(s));
	// the ground in the middle counts most, the sky least
	vec2 u = (vec2(c) + 0.5) / p.small;
	float w = exp(-dot((u - vec2(0.5, 0.62)) * vec2(1.5, 2.1), (u - vec2(0.5, 0.62)) * vec2(1.5, 2.1)) * 1.6);
	atomicAdd(meter.sum, int(s * w * 64.0));
	atomicAdd(meter.weight, int(w * 64.0));
	atomicAdd(meter.land, int(land * w * 256.0));
	atomicAdd(meter.lit, int(lit * w * 256.0));
}
