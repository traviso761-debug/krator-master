shader_type spatial;
// WATER THROWN UP BY A SPOUT, OR LET FALL FROM A LIP: every card of the MultiMesh is one drop on its own parabola, drawn as long as an eye
// keeps it. It is lit by the room and shines with nothing of its own: a jet drawn as one bright sheet was a glowing blob from ten metres.
// INSTANCE_CUSTOM: where in its flight it starts, its direction (turns), its share of the height, its share of the width.
render_mode blend_mix, cull_disabled, depth_draw_never, skip_vertex_transform, diffuse_lambert_wrap, specular_schlick_ggx;

uniform float up = 2.3;            // m/s at the spout
uniform float across = 0.5;        // m/s outward
uniform float r0 = 0.0;            // how far from the middle they start
uniform float land = -0.12;        // where they fall to, from there
uniform float turn = 1.0;          // 0: always from the same place on the lip
uniform float size = 0.0075;
uniform vec3 tint = vec3(0.62, 0.70, 0.72);
uniform float dens = 0.62;

void vertex() {
	vec4 h = INSTANCE_CUSTOM;
	float vu = up * mix(0.70, 1.0, h.z);
	float vo = across * h.w;
	float T = (vu + sqrt(vu * vu - 19.62 * land)) / 9.81;
	float n = TIME / T + h.x;
	float t = fract(n) * T;
	float a = h.y * TAU + turn * floor(n) * 2.39996;
	vec3 o = vec3(cos(a), 0.0, sin(a));
	vec3 p = o * (r0 + vo * t) + vec3(0.0, vu * t - 4.905 * t * t, 0.0);
	vec3 v = o * vo + vec3(0.0, vu - 9.81 * t, 0.0);
	vec3 pv = (MODELVIEW_MATRIX * vec4(p, 1.0)).xyz;
	vec2 vv = (mat3(MODELVIEW_MATRIX) * v).xy;
	float s = length(vv);
	vec2 d = s > 1e-3 ? vv / s : vec2(0.0, 1.0);
	float r = size * mix(0.65, 1.15, fract(h.z * 7.3));
	pv.xy += vec2(-d.y, d.x) * VERTEX.x * 2.0 * r + d * VERTEX.y * 2.0 * (r + s * 0.011);
	VERTEX = pv;
	NORMAL = normalize(vec3(0.0, 0.35, 1.0));
	COLOR.a = smoothstep(0.0, 0.03, t) * smoothstep(T, T - 0.03, t);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float d = dot(q, q);
	ALBEDO = tint;
	ALPHA = dens * COLOR.a * smoothstep(1.0, 0.25, d);
	ROUGHNESS = 0.18;
	SPECULAR = 0.6;
}
