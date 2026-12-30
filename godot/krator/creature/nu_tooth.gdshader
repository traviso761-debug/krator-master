shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE TEETH of the nightmare urchin: glass needles that are lit from inside at their edges.
//   colour    red: along it, root to tip; green: its own; blue: how far back in the mouth it stands
//   custom0   as in the hide
uniform float R = 1.0;
uniform float t = 0.0;
uniform float gape = 0.0;
uniform float grin = 0.0;
uniform float glow = 1.0;
uniform vec3 core = vec3(0.42, 0.006, 0.008);
uniform vec3 rim = vec3(1.0, 0.085, 0.070);
uniform float take = 1.0;
varying vec3 what;

vec3 turnx(vec3 p, float a) { float c = cos(a), s = sin(a); return vec3(p.x, c * p.y - s * p.z, s * p.y + c * p.z); }

void vertex() {
	what = COLOR.rgb;
	vec4 w = CUSTOM0;
	float a = w.x > 0.0 ? w.x * gape * 0.44 : w.x * gape * 0.20;
	VERTEX = turnx(VERTEX, a);
	NORMAL = turnx(NORMAL, a);
	VERTEX.y += w.w * grin * 0.10 * R;
}

void fragment() {
	float nv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float f = pow(1.0 - nv, 1.5);
	vec3 is_ = clamp(what, 0.0, 1.0);      // (beside its triangle, where the shader is asked too, the corners say more than they can mean)
	float back = is_.b;
	float up = smoothstep(0.02, 0.45, is_.r);
	float beat = 0.88 + 0.12 * sin(t * 1.3 + is_.g * 6.0);
	ALBEDO = mix(vec3(0.050, 0.003, 0.004), vec3(0.16, 0.030, 0.028), is_.r) * (1.0 - 0.7 * back);
	ROUGHNESS = 0.12 + 0.10 * is_.g;
	SPECULAR = 0.55 * take;
	ALBEDO *= take;
	EMISSION = (core * mix(0.02, 0.36, up) + rim * f * mix(0.10, 0.85, up) + rim * 0.30 * smoothstep(0.70, 1.0, is_.r)) * glow * beat * mix(1.0, 0.14, back);
}
