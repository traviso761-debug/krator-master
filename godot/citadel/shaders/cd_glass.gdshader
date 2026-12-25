shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// STAINED GLASS as one face of it is seen: what comes through it (`day`: the light on its other side, colour times strength, set by the hour in
// cd_mats.gd `hour`), its leads black in front of it. By itself it lights nothing: the lamp that stands for the sun behind it has the same picture.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(1.0);
uniform bool metres = false;
uniform vec3 day = vec3(1.0);
uniform float deep = 1.35;              // how strong the glass is: its colour to this power
uniform float lead = 0.035;
uniform vec3 tint = vec3(1.0);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void fragment() {
	vec2 uv = metres ? UV / size : vec2(fract(UV.x), UV.y);
	vec2 gx = metres ? dFdx(UV) / size : dFdx(UV);
	vec2 gy = metres ? dFdy(UV) / size : dFdy(UV);
	vec3 c = textureGrad(alb, uv, gx, gy).rgb * tint;
	float l = max(c.r, max(c.g, c.b));
	float glass = smoothstep(lead * 0.5, lead * 1.6, l);
	vec2 p = uv * size * 14.0;
	vec2 g = vec2(vn(p + vec2(0.1, 0.0)) - vn(p - vec2(0.1, 0.0)), vn(p + vec2(0.0, 0.1)) - vn(p - vec2(0.0, 0.1)));
	EMISSION = pow(c, vec3(deep)) * day * glass * (0.86 + 0.28 * vn(p * 0.6));
	ALBEDO = mix(vec3(0.02), c * 0.10, glass);
	METALLIC = 0.0;
	ROUGHNESS = mix(0.55, 0.08, glass);
	NORMAL_MAP = vec3(0.5 + g * 0.18 * glass, 1.0);
	SPECULAR = 0.5;
}
