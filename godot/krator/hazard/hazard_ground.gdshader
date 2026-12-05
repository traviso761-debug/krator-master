// A hazard's ground (khazard_look.gd): the surface a record of a kind leaves on its footprint, in world metres.
//   look 0 molten   lava: a dark crust broken by glowing cracks that crawl, the cracks brightest where `heat` is high
//   look 1 embers   burning ground: char with ember spots that pulse
//   look 2 frost    rime: a pale crystalline film
//   look 3 stain    a tinted wet sheen (acid, poison, a gas pooled low)
// Mixed over the ground, its edge feathered by the footprint's own falloff (UV from the mesh: 0 at the core .. 1 at the
// rim, in UV.x).
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled;

uniform int look = 0;
uniform float heat = 1.0;           // the record's k now (a cycle's)
uniform vec4 tint : source_color = vec4(1.0, 0.4, 0.08, 1.0);

varying vec3 v_world;
varying float v_rim;

void vertex() {
	v_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_rim = UV.x;
}

float h21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	float a = 0.5;
	float s = 0.0;
	for (int i = 0; i < 5; i++) {
		s += a * vn(p);
		p = p * 2.03 + vec2(1.7, -2.3);
		a *= 0.5;
	}
	return s;
}

// distance to the nearest cell edge of a jittered grid: the crust's cracks
float cracks(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = vec2(h21(i + g), h21(i + g + 19.7));
			o = 0.5 + 0.45 * sin(TIME * 0.15 + 6.2831 * o);
			float d = length(g + o - f);
			if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) { d2 = d; }
		}
	}
	return d2 - d1;
}

void fragment() {
	vec2 w = v_world.xz;
	float edge = smoothstep(1.0, 0.82, v_rim);
	vec3 col;
	vec3 emit = vec3(0.0);
	float alpha = edge;
	float rough = 0.9;
	if (look == 0) {
		float c = cracks(w * 0.9 + fbm(w * 0.4) * 1.5);
		float glow = smoothstep(0.16, 0.0, c) * (0.6 + 0.4 * fbm(w * 1.3 + TIME * 0.2));
		float pool = smoothstep(0.55, 0.85, fbm(w * 0.35 - TIME * 0.03));          // open melt between the plates
		glow = max(glow, pool * 0.85);
		col = mix(vec3(0.05, 0.035, 0.03), vec3(0.12, 0.06, 0.04), fbm(w * 2.0));
		emit = mix(vec3(0.9, 0.12, 0.01), vec3(1.6, 0.8, 0.2), glow) * glow * (2.2 * heat + 0.3);
		rough = 0.8;
	} else if (look == 1) {
		// (domain-warped, so the embers lie in veins and drifts rather than the noise's square cells)
		vec2 ww = w * 2.2 + vec2(fbm(w * 0.7 + 3.1), fbm(w * 0.7 - 5.7)) * 2.4;
		float spots = smoothstep(0.6, 0.82, fbm(ww + vec2(0.0, TIME * 0.05)));
		col = mix(vec3(0.04, 0.035, 0.03), vec3(0.11, 0.09, 0.07), fbm(w * 4.0));
		emit = tint.rgb * spots * (0.6 + 0.4 * sin(TIME * 3.0 + w.x * 2.0)) * 2.4 * heat;
		// (a burn's edge is wide and ragged, never the footprint's ring)
		alpha = smoothstep(1.0, 0.45, v_rim + (fbm(w * 0.9 + 7.3) - 0.5) * 0.3) * 0.85;
	} else if (look == 2) {
		// rime: blue-white, glittering, plain on pale ground too
		float x = fbm(w * 6.0);
		float glint = step(0.93, h21(floor(w * 18.0) + floor(TIME * 2.0)));
		col = mix(vec3(0.55, 0.72, 0.9), vec3(0.9, 0.96, 1.0), x);
		emit = vec3(0.25, 0.45, 0.7) * (0.35 + 0.65 * x) + vec3(0.9, 0.95, 1.0) * glint * 1.5;
		alpha *= 0.75 + 0.2 * x;
		rough = 0.2;
	} else {
		col = tint.rgb * (0.55 + 0.3 * fbm(w * 3.0));
		alpha *= 0.45 * heat + 0.15;
		rough = 0.15;
	}
	ALBEDO = col;
	EMISSION = emit;
	ROUGHNESS = rough;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
