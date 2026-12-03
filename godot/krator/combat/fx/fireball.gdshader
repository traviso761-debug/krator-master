// A blast's fireball (kcombat_fx.gd blast): a sphere swollen into billows by noise along its normal, burning white at
// the core and orange to soot at its edge, cooling as `heat` falls 1 -> 0 (white, yellow, orange, red, then soot), and
// fading out with `fade`. Mixed, not added, so the soot reads dark against a bright floor.
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

uniform float heat = 1.0;
uniform float fade = 1.0;
uniform float billow = 0.42;        // how far the noise swells the surface, as a share of the radius
uniform vec4 tint : source_color = vec4(1.0, 0.45, 0.1, 1.0);   // the load's colour (fire's orange, frost's blue)
uniform float seed = 0.0;

varying vec3 v_obj;

float h31(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float n3(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h31(i), h31(i + vec3(1, 0, 0)), f.x), mix(h31(i + vec3(0, 1, 0)), h31(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h31(i + vec3(0, 0, 1)), h31(i + vec3(1, 0, 1)), f.x), mix(h31(i + vec3(0, 1, 1)), h31(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float fbm3(vec3 p) {
	return 0.5 * n3(p) + 0.27 * n3(p * 2.03 + 1.7) + 0.15 * n3(p * 4.1 - 2.3) + 0.08 * n3(p * 8.3 + 5.1);
}

void vertex() {
	vec3 p = VERTEX * 2.2 + vec3(seed, seed * 1.7, -seed) + vec3(0.0, -TIME * 0.6, 0.0);
	float n = fbm3(p);
	VERTEX += NORMAL * (n - 0.35) * billow * (1.0 + 0.6 * (1.0 - heat));
	v_obj = VERTEX;
}

void fragment() {
	float fres = clamp(dot(NORMAL, VIEW), 0.0, 1.0);            // 1 facing us (the core), 0 at the rim
	float n = fbm3(v_obj * 3.0 + vec3(seed) + vec3(0.0, -TIME * 1.2, 0.0));
	// how hot this spot is: the core and the young blast hottest, the rim and the noise's hollows cooler
	float t = clamp(heat * (0.25 + 0.95 * fres) + (n - 0.5) * 1.1 - (1.0 - heat) * 0.25, 0.0, 1.2);
	vec3 soot = vec3(0.09, 0.075, 0.065);
	vec3 col = t < 0.35 ? mix(soot, tint.rgb * 0.7, t / 0.35)
		: t < 0.75 ? mix(tint.rgb * 0.7, tint.rgb * 1.6, (t - 0.35) / 0.4)
		: mix(tint.rgb * 1.6, vec3(2.4, 2.2, 1.8), clamp((t - 0.75) / 0.45, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(fade * smoothstep(0.0, 0.45, fres) * (0.55 + 0.6 * n), 0.0, 1.0);
}
