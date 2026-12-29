shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// BARLEY IN HOT SAND (ls_z_kitchen.gd): every card of the MultiMesh is one grain. It lies; it jumps, turns over in the air, and lies somewhere else; and the hotter
// one's hand has made it (`stir`), the more of them are off the ground at once.
// INSTANCE_CUSTOM: when it jumps, where it lies (turns), how far out, how high.
uniform float r0 = 0.62;           // the pan
uniform float high = 0.17;
uniform float stir = 0.0;          // 0: as it goes on by itself; 1: somebody is near
uniform float hot = 1.0;           // 0: the fire is out, and they lie
uniform vec3 raw : source_color = vec3(0.72, 0.55, 0.33);
uniform vec3 done : source_color = vec3(0.95, 0.88, 0.72);
varying float lit;

float h1(float x) { return fract(sin(x * 91.3458) * 47453.5453); }

void vertex() {
	vec4 h = INSTANCE_CUSTOM;
	float per = mix(2.6, 0.9, stir) * mix(0.7, 1.3, h1(h.x * 3.7));
	float u = TIME / per + h.x * 17.0;
	float n = floor(u);
	float f = fract(u);
	float air = 0.30 / per;                     // (three tenths of a second off the sand)
	float t = h1(h.y * 5.3 + h.z) < hot ? clamp(f / air, 0.0, 1.0) : 1.0;
	n *= step(h1(h.y * 5.3 + h.z), hot);
	float a0 = h.y * 6.2831853 + h1(n + h.x) * 0.5;
	float a1 = h.y * 6.2831853 + h1(n + 1.0 + h.x) * 0.5;
	float q0 = sqrt(fract(h.z + 0.13 * h1(n * 1.7 + h.y)));
	float q1 = sqrt(fract(h.z + 0.13 * h1((n + 1.0) * 1.7 + h.y)));
	vec2 p0 = vec2(cos(a0), sin(a0)) * q0 * r0;
	vec2 p1 = vec2(cos(a1), sin(a1)) * q1 * r0;
	vec2 p = mix(p0, p1, t);
	float up = 4.0 * t * (1.0 - t) * high * mix(0.35, 1.0, h.w) * mix(0.7, 1.3, stir);
	float spin = (t < 1.0 ? t * 9.0 : 0.0) + h.x * 40.0;
	vec3 v = vec3(VERTEX.x * 0.0095, 0.0, VERTEX.y * 0.0050);
	v = vec3(v.x * cos(spin) - v.z * sin(spin), v.x * sin(t * 6.2831853) * step(t, 0.999), v.x * sin(spin) + v.z * cos(spin));
	VERTEX = vec3(p.x, up + 0.004 + 0.012 * (1.0 - q0) * (1.0 - t), p.y) + v;
	NORMAL = normalize(vec3(0.25 * cos(spin), 1.0, 0.25 * sin(spin)));
	lit = h1(n + h.y * 31.0);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	if (dot(q * vec2(1.0, 1.0), q) > 1.0) discard;
	ALBEDO = mix(raw, done, smoothstep(0.35, 0.8, lit)) * (1.0 - 0.45 * smoothstep(0.12, 0.0, abs(q.y)));
	ROUGHNESS = 0.6;
}
