#[compute]
#version 450
// The grade's exposure: one step a frame toward what the meter read, then the meter is cleared.
layout(local_size_x = 1, local_size_y = 1, local_size_z = 1) in;
layout(set = 0, binding = 0, std430) restrict buffer Meter { int sum; int weight; float exposure; float pad; } meter;
layout(push_constant, std430) uniform Params { float rate; float key; float lo; float hi; } p;

void main() {
	float a = exp2(float(meter.sum) / max(float(meter.weight), 1.0));
	float want = clamp(p.key / max(a, 0.001), p.lo, p.hi);
	meter.exposure = meter.exposure <= 0.0 ? want : mix(meter.exposure, want, p.rate);
	meter.sum = 0;
	meter.weight = 0;
}
