shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE BLACK BANNER: velvet, a gold closed-eyed face in a stepped frame, a green hem; it moves a little, more at its foot.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(2.4, 9.0);
uniform float sway = 0.12;
uniform vec3 cloth = vec3(0.012, 0.012, 0.014);
uniform vec3 gold = vec3(0.62, 0.42, 0.13);
uniform vec3 green = vec3(0.045, 0.16, 0.08);

void vertex() {
	float k = UV.y * UV.y;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.z += sin(TIME * 0.7 + w.x * 0.8 + w.z * 0.6 + UV.y * 3.0) * sway * k + sin(TIME * 1.3 + UV.y * 7.0 + w.x) * sway * 0.25 * k;
}
float box(vec2 p, vec2 b) { vec2 d = abs(p) - b; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0); }
float ell(vec2 p, vec2 r) { float k = length(p / r); return (k - 1.0) * min(r.x, r.y); }

void fragment() {
	vec2 p = vec2((UV.x - 0.5) * size.x, (0.5 - UV.y) * size.y);
	float hw = size.x * 0.5;
	vec2 c = p - vec2(0.0, size.y * 0.16);
	float u = hw * 0.62;
	vec2 q = vec2(abs(c.x), c.y) / u;
	float w = fwidth(p.x) + 1e-4;
	float fa = ell(q - vec2(0.0, 0.0), vec2(0.62, 0.92)) * u;
	float ln = abs(fa) - 0.022 * u;                                                     // the face's outline
	float eye = max(abs(length((q - vec2(0.27, 0.42)) * vec2(1.0, 1.0)) - 0.34) - 0.022, q.y - 0.17) * u;        // a lid, shut, level
	eye = max(eye, (abs(q.x - 0.27) - 0.2) * u);
	float brow = box(q - vec2(0.27, 0.34), vec2(0.21, 0.022)) * u;
	float nose = min(box(q - vec2(0.045, 0.03), vec2(0.018, 0.30)), box(q - vec2(0.05, -0.27), vec2(0.075, 0.018))) * u;
	float lip = min(box(q - vec2(0.0, -0.50), vec2(0.17, 0.02)), box(q - vec2(0.0, -0.58), vec2(0.10, 0.018))) * u;
	float crown = min(box(q - vec2(0.0, 1.06), vec2(0.56, 0.05)), min(box(q - vec2(0.0, 1.20), vec2(0.40, 0.05)), box(q - vec2(0.0, 1.34), vec2(0.22, 0.05)))) * u;
	float d = min(min(min(ln, eye), min(brow, nose)), min(lip, crown));
	float fr = hw - abs(p.x);
	float stripe = min(abs(fr - 0.10 * hw * 2.0) - 0.008 * size.x, 1e3);
	float g = 1.0 - smoothstep(-w, w, min(d, stripe));
	float hem = smoothstep(-size.y * 0.5 + size.y * 0.105 + w, -size.y * 0.5 + size.y * 0.105, p.y);
	float step_l = 1.0 - smoothstep(0.0, w * 1.5, abs(p.y + size.y * 0.5 - size.y * 0.105) - 0.02);
	float lines = step(0.5, fract((p.y + size.y * 0.5) / 0.16)) * hem;
	vec3 t = texture(alb, UV * size / 1.2).rgb;
	float l = dot(t, vec3(0.333));
	vec3 col = mix(cloth * (0.5 + 1.4 * l), green * (0.5 + 1.4 * l), hem);
	g = max(g, max(step_l, lines * 0.0));
	ALBEDO = mix(col, gold * (0.7 + 0.6 * l), g);
	METALLIC = g * 0.85;
	ROUGHNESS = mix(0.92, 0.42, g);
	NORMAL_MAP = texture(nrm, UV * size / 1.2).rgb;
	NORMAL_MAP_DEPTH = 0.5;
	SPECULAR = 0.35;
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
