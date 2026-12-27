#[compute]
#version 450
// The grade, last pass, on the frame's own light before the tone curve: exposure, local contrast, a white balance each for
// near sun, near shade and distance, a film toe, a little less colour at either end, vignette and grain.
layout(local_size_x = 8, local_size_y = 8, local_size_z = 1) in;
layout(rgba16f, set = 0, binding = 0) uniform restrict image2D col;
layout(set = 0, binding = 1) uniform sampler2D depth_tex;
layout(set = 0, binding = 2) uniform sampler2D local_tex;
layout(set = 0, binding = 3, std430) restrict buffer Meter { int sum; int weight; float exposure; float held; float mean; float bright; float seen; float sunny; int bins[64]; int lit; int land; } meter;
layout(push_constant, std430) uniform Params {
	vec2 full; float near; float far;
	float amount; float expose; float local; float grain;
	float vignette; float toe; float seed; float adapt;
	vec4 wb;           // how strong each balance is: near sun, near shade, far; saturation
	vec4 more;         // contrast about middle grey; how firmly what is bright is burnt in, from what light on, and how much firmer for each stop the frame is opened by
} p;

float h12(vec2 q) { vec3 a = fract(vec3(q.xyx) * 0.1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }

void main() {
	ivec2 c = ivec2(gl_GlobalInvocationID.xy), size = ivec2(p.full);
	// (the last column takes the one before it: at 1920 and 960 pixels across, not at 1280 or 1600, the engine's SSAO and SSIL get it
	// wrong, a line some 14 of 255 too dark down the edge of the frame)
	if (c.x >= size.x - 1 || c.y >= size.y) return;
	vec2 uv = (vec2(c) + 0.5) / p.full;
	vec4 q = imageLoad(col, c);
	vec3 x = max(q.rgb, vec3(0.0)), x0 = x;
	float d = textureLod(depth_tex, uv, 0.0).r;
	bool sky = d <= 0.0;
	float dist = sky ? p.far : p.near * p.far / (d * (p.far - p.near) + p.near);
	const vec3 L = vec3(0.2126, 0.7152, 0.0722);

	float e = mix(1.0, meter.exposure, p.adapt) * p.expose * meter.held;
	x *= e;
	// local tone: a dark part of the frame comes up, a bright one down, and the detail within each keeps its contrast
	float la = exp2(textureLod(local_tex, uv, 0.0).r) * e;
	float l = max(dot(x, L), 1e-4);
	float g = clamp(pow(max(la, 0.004) / 0.30, -p.local), 0.66, 1.60);
	if (sky) g = mix(1.0, g, 0.6);
	// burning in, as a printer does it: seen from a mountain's shade, where the meter opens the frame, a slope in the sun beyond comes down by itself,
	// smoothly and with all that is drawn on it (the light round a place is what is read, not the place), instead of the whole frame being held down for it
	// (and the firmer, the farther the frame is opened: out of a dark wood white crowns in the sun were flat white, a green slope cream)
	else if (p.more.y > 0.0) g *= pow(1.0 + pow(la / max(p.more.z, 1e-3), 2.0), -p.more.y * (1.0 + p.more.w * max(log2(max(e, 1e-3)), 0.0)));
	x *= g;
	x *= clamp(pow(l / max(la, 0.004), 0.10), 0.80, 1.22);
	l = max(dot(x, L), 1e-4);

	// white balance by where the light comes from
	float lit = smoothstep(0.10, 0.55, l);
	float away = 1.0 - exp(-max(dist - 60.0, 0.0) / 2600.0);
	vec3 sun = mix(vec3(1.0), vec3(1.030, 1.0, 0.955), p.wb.x), shade = mix(vec3(1.0), vec3(0.955, 1.0, 1.085), p.wb.y);
	vec3 off = mix(vec3(1.0), mix(vec3(0.985, 1.0, 1.03), vec3(0.92, 1.0, 1.11), away), p.wb.z);
	vec3 w = mix(mix(shade, sun, lit), off, sky ? 0.35 : smoothstep(0.02, 0.5, away));
	x *= w / dot(w, L);

	// colour: held back in the deepest shade and in the brightest light
	float sat = mix(0.84, 1.10, smoothstep(0.015, 0.16, l)) * mix(1.0, 0.82, smoothstep(0.7, 3.0, l)) * p.wb.w;
	x = max(mix(vec3(l), x, sat), vec3(0.0));
	x *= pow(max(dot(x, L), 1e-4) / 0.18, p.more.x - 1.0);
	// the toe: true darks without crushing what stands in them
	vec3 t = mix(x, vec3(l), 0.6);
	x *= pow(min(t / 0.20 + 1e-4, vec3(1.0)), vec3(p.toe));

	vec2 r = (uv - 0.5) * vec2(min(p.full.x / p.full.y / 1.5, 1.2), 1.0);
	x *= 1.0 - p.vignette * pow(dot(r, r) / 0.55, 1.3);
	float n = h12(vec2(c) + p.seed * 61.7) + h12(vec2(c) * 1.31 + p.seed * 17.3 + 9.0) - 1.0;
	x *= 1.0 + n * p.grain * mix(1.6, 0.6, smoothstep(0.02, 0.5, l));
	q.rgb = mix(x0, x, p.amount);
	imageStore(col, c, q);
	if (c.x == size.x - 2) imageStore(col, c + ivec2(1, 0), q);
}
