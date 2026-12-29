shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// SAND IN A TRAY (ls_z_school.gd): what somebody has written in it with a finger, or what is left of that when it has been shaken once, or nothing. UV in metres from the
// tray's middle; which of the three it is goes by where the tray stands
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint = vec3(0.60, 0.44, 0.27);
uniform float mean_l = 0.5;
varying flat float who;

float h1(float a, float b) {
	uvec2 q = uvec2(ivec2(int(a), int(b)) + 4096) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	return float(n) / 4294967295.0;
}

float ground(vec2 p, float w) {
	float kind = h1(w, 1.0);
	float h = 0.0;
	if (kind < 0.62) {
		float big = kind < 0.25 ? 0.26 : 0.15;
		float adv = big * 1.12;
		vec2 q = vec2(p.x + 0.33, p.y + (big > 0.2 ? 0.13 : 0.165));
		vec2 c = floor(q / vec2(adv, big * 1.10));
		float cols = floor(0.66 / adv);
		float rows = big > 0.2 ? 1.0 : 2.0;
		if (c.x >= 0.0 && c.y >= 0.0 && c.x < cols - (c.y > 0.0 ? 1.0 : 0.0) && c.y < rows) {
			vec2 f = (q - c * vec2(adv, big * 1.10)) / big;
			if (f.x > 0.0 && f.x < 1.0 && f.y > 0.0 && f.y < 1.0) {
				int id = int(h1(c.x + w * 3.0, c.y + 20.0) * 63.99);
				vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + f * 52.0) / 512.0;
				float s = textureLod(signs, at, 2.4).r;
				h = -smoothstep(0.12, 0.62, s) * 0.0034 + smoothstep(0.03, 0.18, s) * (1.0 - smoothstep(0.18, 0.40, s)) * 0.0014;
				h *= kind > 0.48 ? 0.35 : 1.0;                 // (shaken, once)
			}
		}
	}
	h += 0.0011 * sin(p.x * 95.0 + 3.0 * sin(p.y * 21.0 + w)) * step(0.48, kind);
	return h;
}

void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	who = floor(mod(o.x * 7.0 + o.z * 31.0, 997.0));
}

void fragment() {
	vec2 p = UV;
	float e = 0.0032;
	float h0 = ground(p, who);
	float hx = ground(p + vec2(e, 0.0), who);
	float hy = ground(p + vec2(0.0, e), who);
	vec2 g = vec2(hx - h0, hy - h0) / e;
	vec3 t = texture(alb, p / 0.55 + who * 0.37).rgb;
	float l = dot(t, vec3(0.333)) / max(mean_l, 0.02);
	vec3 n = normalize(vec3(-g.x, -g.y, 1.0));
	NORMAL = normalize(TANGENT * n.x + BINORMAL * n.y * -1.0 + NORMAL * n.z);
	ALBEDO = tint * mix(0.75, 1.15, clamp(l * 0.6, 0.0, 1.0)) * (1.0 + 60.0 * h0);
	ROUGHNESS = 0.92;
	SPECULAR = 0.25;
}
