shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_burley, specular_schlick_ggx;
// BUTTERFLIES (cd_life.gd). Each has a flower for a home, where its instance stands: it sits there with its wings going slowly, sets off, goes about over the bed, and comes back.
// UV: the wing's picture (x from the body to the tip); UV.x < 0: the body. COLOR.r: which of the six. INSTANCE_CUSTOM: four numbers of its own, 0..1.
uniform sampler2D wings : source_color, filter_linear_mipmap;
uniform vec3 wide = vec3(2.4, 1.1, 2.4);      // how far it goes from home, and how high over it
uniform vec2 size = vec2(0.040, 0.066);       // the least and the greatest length of a wing
global uniform vec3 cd_sun;                   // the sun's light as it lies on the grounds (0 at night, when there are none about)
varying float body;
varying flat float which;

vec3 way(float t, vec4 o) {
	float per = 15.0 + 13.0 * o.x;
	float f = fract(t / per + o.y);
	float air = smoothstep(0.0, 0.10, f) * (1.0 - smoothstep(0.60, 0.74, f));
	float a = t * (0.75 + 0.45 * o.z) + o.x * 40.0;
	vec3 p = vec3(sin(a * 0.71) + 0.5 * sin(a * 1.73 + 1.0), 0.0, cos(a * 0.57 + o.w * 9.0) + 0.5 * cos(a * 1.39 + 2.0)) * 0.66;
	p.y = 0.35 + 0.35 * sin(a * 0.83 + 3.0) + 0.30 * sin(a * 1.51 + o.z * 9.0);
	vec3 shake = vec3(sin(a * 6.1 + o.y * 20.0), 1.3 * sin(a * 8.3 + 1.0), cos(a * 7.1)) * 0.055;
	return air * (p * wide + shake);
}
void vertex() {
	vec4 o = INSTANCE_CUSTOM;
	which = floor(COLOR.r * 6.0);
	body = step(UV.x, -0.5);
	float t = TIME + o.w * 300.0;
	vec3 p = way(t, o);
	vec3 d = way(t + 0.09, o) - p;
	float go = smoothstep(0.004, 0.030, length(d));
	float turn = o.z * TAU;
	vec2 f = normalize(d.xz * 40.0 * go + vec2(sin(turn), cos(turn)) * 0.25);
	float beat = sin(t * mix(58.0, 40.0, o.w) + o.x * 30.0);
	float slow = 0.80 + 0.62 * sin(t * (0.9 + 0.8 * o.z) + o.y * 30.0);
	float a = mix(slow, 0.35 + 0.95 * beat, go);      // (how far its wings are up)
	float L = mix(size.x, size.y, o.w * o.w) * smoothstep(0.02, 0.12, max(cd_sun.r, cd_sun.g));
	vec3 v = VERTEX;
	vec3 n = vec3(0.0, 1.0, 0.0);
	if (body < 0.5) {
		float s = sign(v.x);
		n = vec3(-s * sin(a), cos(a), 0.0);
		v = vec3(v.x * cos(a), abs(v.x) * sin(a), v.z);
	} else {
		n = NORMAL;
	}
	v.y -= 0.05 * beat * go;
	v *= L;
	vec3 fw = vec3(f.x, 0.0, f.y);
	vec3 rt = vec3(-f.y, 0.0, f.x);
	VERTEX = p + rt * v.x + vec3(0.0, v.y, 0.0) - fw * v.z;
	NORMAL = normalize(rt * n.x + vec3(0.0, n.y, 0.0) - fw * n.z);
}
void fragment() {
	vec2 q = clamp(UV, vec2(0.012), vec2(0.988));
	float n = floor(which + 0.5);
	vec4 c = texture(wings, (vec2(n - 3.0 * step(2.5, n), step(2.5, n)) + q) / vec2(3.0, 2.0));
	ALPHA = mix(c.a, 1.0, body);
	ALPHA_SCISSOR_THRESHOLD = 0.45;
	vec3 a = c.rgb;
	if (!FRONT_FACING) {
		a = mix(vec3(dot(a, vec3(0.3, 0.6, 0.1))) * vec3(0.75, 0.58, 0.40), a, which < 0.5 ? 0.06 : 0.55);      // (from below a morpho is brown: it goes out and comes on again as it flies)
	}
	ALBEDO = mix(a, vec3(0.020, 0.015, 0.012), body);
	BACKLIGHT = a * 0.35 * (1.0 - body);
	ROUGHNESS = 0.55;
	SPECULAR = 0.25;
}
