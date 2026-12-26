#[compute]
#version 450
// The grade's exposure: one step a frame toward what the meter read, and how far that is held down so that the brightest
// hundredth of what is not sky stays under the shoulder of the tone curve; then the meter is cleared.
layout(local_size_x = 1, local_size_y = 1, local_size_z = 1) in;
layout(set = 0, binding = 0, std430) restrict buffer Meter { int sum; int weight; float exposure; float held; float mean; float bright; float seen; float sunny; int bins[64]; int lit; int land; } meter;
layout(push_constant, std430) uniform Params {
	float rate; float key; float lo; float hi;
	float adapt; float expose; float guard; float limit;
	float blocks; float share; float lit_most; float pad1;
} p;

void main() {
	float a = exp2(float(meter.sum) / max(float(meter.weight), 1.0));
	// where what one looks at stands in the sun, the frame is exposed for the sun, however dark the rest of it: the more of the land is sunlit, the
	// nearer the top comes to what a meadow in the sun wants (`lit_most`). Dark trees over half the frame had made pale mint of the turf before them
	meter.sunny = float(meter.lit) / max(float(meter.land), 1.0);
	float hi = mix(p.hi, clamp(p.lit_most, p.lo, p.hi), smoothstep(0.12, 0.45, meter.sunny));
	float want = clamp(p.key / max(a, 0.001), p.lo, hi);
	meter.exposure = meter.exposure <= 0.0 ? want : mix(meter.exposure, want, p.rate);

	int n = 0;
	for (int i = 0; i < 64; i++) n += meter.bins[i];
	float left = float(n) * p.share, top = -10.0;
	for (int i = 63; i >= 0; i--) {
		float b = float(meter.bins[i]);
		if (b >= left) { top = (float(i) + 1.0 - left / max(b, 1.0)) * 0.25 - 10.0; break; }
		left -= b;
	}
	for (int i = 0; i < 64; i++) meter.bins[i] = 0;
	meter.mean = a;
	meter.bright = exp2(top);
	meter.seen = float(n) / max(p.blocks * 4.0, 1.0);
	// how far over the limit it would stand at this exposure; the bend toward the limit starts a little below it
	float r = min(mix(1.0, meter.exposure, p.adapt) * p.expose * meter.bright / p.limit, 64.0), q = r * r;
	q *= q;
	float hold = mix(1.0, pow(1.0 + q * q, -0.125), p.guard * smoothstep(0.004, 0.02, meter.seen));
	meter.held = meter.held <= 0.0 ? hold : mix(meter.held, hold, p.rate);
	meter.sum = 0;
	meter.weight = 0;
	meter.lit = 0;
	meter.land = 0;
}
