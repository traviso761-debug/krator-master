shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// NUMBER 19 (ls_z_hours.gd): one of the Ancients'. A dark slab, and in it six rows of eight lights, on and off: a number, and every eighth of a second one less. The lights at the end
// of the last row are never still; those of the first two have not changed in the time the house has had it. UV 0..1 over its face, v down.
uniform vec3 glow = vec3(0.50, 1.0, 0.78);
uniform float energy = 1.5;
uniform vec3 stone = vec3(0.012, 0.014, 0.015);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void fragment() {
	vec2 g = (UV - vec2(0.17, 0.12)) / vec2(0.66, 0.34) * vec2(8.0, 6.0);
	vec2 i = floor(g);
	vec2 f = fract(g) - 0.5;
	float e = 0.0;
	float pit = 0.0;
	if (i.x >= 0.0 && i.x < 8.0 && i.y >= 0.0 && i.y < 6.0) {
		float bit = (5.0 - i.y) * 8.0 + (7.0 - i.x);
		float d = length(f * vec2(1.0, 0.82));
		float w = fwidth(d) + 1e-4;
		pit = 1.0 - smoothstep(0.30, 0.30 + w, d);
		float on;
		if (bit < 14.0) {
			on = 1.0 - mod(floor(TIME * 8.0 / exp2(bit)), 2.0);
		} else {
			on = step(0.5, h1(vec2(bit, 4.0)));
		}
		on *= step(bit, 44.5);      // (the first three have burnt out, or have been counted)
		e = pit * on * mix(0.55, 1.0, 1.0 - smoothstep(0.0, 0.30, d));
	}
	ALBEDO = mix(stone, stone * 0.3, pit);
	EMISSION = glow * energy * e;
	ROUGHNESS = mix(0.16, 0.45, pit);
	SPECULAR = 0.6;
}
