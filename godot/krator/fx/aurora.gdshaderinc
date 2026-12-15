// An aurora over Krator's shared sky: curtains of light with vertical rays, green at the foot and red-violet above,
// drifting slowly. Night only (it fades in as the sun goes under the horizon). KAurora (aurora.gd) splices this into a
// copy of shaders/sky.gdshader at run time, so the sky model, clouds and dust stay exactly as they are; the aurora is
// added in the sky's display colour before the sky decodes to linear.
//
// Written for Krator (2026-12-15); not a port. The godotshaders.com "Aurora sky shader" (BluePhoenix1) is marked CC0
// but is a conversion of nimitz's Shadertoy "Auroras" (XtGGRt), whose own licence is CC BY-NC-SA 3.0, so none of its
// code is used here (godot/krator/fx/LICENSES.md).
//
// Model: the ray is cut by aurora_layers thin layers between the curtain's foot and top (as if 100-300 km up); in
// each layer the curtain is a band round a wandering line on that layer's plane, its brightness along the line
// streaked by the rays (a function of the along-line coordinate only, so the streaks stack into vertical rays).

uniform float aurora_strength : hint_range(0.0, 4.0) = 1.0;
uniform vec3 aurora_low : source_color = vec3(0.20, 1.00, 0.45);
uniform vec3 aurora_high : source_color = vec3(0.75, 0.20, 0.85);
uniform float aurora_speed = 1.0;
// Where the curtains hang, as a bearing (radians, 0 = north, -z) and how far off overhead (plane units).
uniform float aurora_bearing = 0.0;
uniform float aurora_offset = 1.4;
// Curtain size on the sky: higher = more, narrower folds.
uniform float aurora_fold = 1.0;
// 0 = shown by day too (a test), 1 = night only.
uniform float aurora_night_only : hint_range(0.0, 1.0) = 1.0;

// how many layers each sky pixel adds up: 20 is the look in the shots (+0.3 to 0.9 ms on an RTX 5060 at 1600 x 900);
// 8 costs about 40 % of that and reads as softer, coarser rays
uniform int aurora_layers : hint_range(4, 32) = 20;

float nk_aur_h(float x) {
	return fract(sin(x * 127.1 + 311.7) * 43758.5453);
}

float nk_aur_n(float x) {
	float i = floor(x);
	float f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(nk_aur_h(i), nk_aur_h(i + 1.0), f);
}

float nk_aur_fbm(float x) {
	return nk_aur_n(x) * 0.55 + nk_aur_n(x * 2.13 + 4.1) * 0.28 + nk_aur_n(x * 4.37 + 9.7) * 0.17;
}

vec3 kfx_aurora(vec3 c, vec3 eyedir) {
	if (aurora_strength <= 0.0) {
		return c;
	}
	vec3 d = normalize(eyedir);
	if (d.y < 0.01) {
		return c;
	}
	float night = mix(1.0, smoothstep(0.04, -0.14, uSunDir.y), aurora_night_only);
	if (night <= 0.0) {
		return c;
	}
	float T = TIME * 0.02 * aurora_speed;
	float cb = cos(aurora_bearing);
	float sb = sin(aurora_bearing);
	vec3 acc = vec3(0.0);
	float jit = fract(sin(dot(d.xz, vec2(12.9898, 78.233))) * 43758.5453);
	for (int i = 0; i < aurora_layers; i++) {
		float f = (float(i) + jit) / float(aurora_layers);
		float h = mix(1.0, 3.0, f);
		vec2 p = d.xz * (h / (d.y + 0.08));
		// into the curtain's frame: x along the curtain, y across it (+y toward the bearing)
		vec2 q = vec2(p.x * cb + p.y * sb, -(-p.x * sb + p.y * cb));
		q *= aurora_fold;
		// the curtain's line: a slow fold plus a fast ripple, both drifting
		float line = (nk_aur_fbm(q.x * 0.18 + T * 2.0) - 0.5) * 3.2 + sin(q.x * 0.35 + T * 5.0) * 0.4 + aurora_offset;
		float acr = q.y - line;
		// a thin sheet: a sharp lower hem (the side toward the viewer's horizon) and a softer back, like a hanging drape
		float band = acr < 0.0 ? exp(-acr * acr * 40.0) : exp(-acr * 9.0);
		// the rays: brightness along the line only, so it stacks up the layers into vertical streaks
		float rays = pow(nk_aur_n(q.x * 13.0 + line * 2.3 + T * 9.0), 2.0) * 0.9 + pow(nk_aur_n(q.x * 41.0 - T * 14.0), 4.0) * 0.9 + 0.1;
		// a second, fainter curtain behind
		float acr2 = q.y - line * 0.8 - 1.9;
		float band2 = (acr2 < 0.0 ? exp(-acr2 * acr2 * 30.0) : exp(-acr2 * 7.0)) * 0.4;
		float hfoot = smoothstep(0.0, 0.08, f);
		float hfade = exp(-f * 2.6);
		vec3 col = mix(aurora_low, aurora_high, smoothstep(0.25, 0.95, f));
		acc += col * (band + band2) * rays * hfoot * hfade;
	}
	acc *= 1.0 / float(aurora_layers);
	acc *= smoothstep(0.01, 0.16, d.y);
	return c + acc * aurora_strength * night * 2.4;
}
