shader_type spatial;
render_mode unshaded, blend_add, cull_front, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled, ambient_light_disabled;
// A RAINBOW, WHERE THERE IS SPRAY AND THE SUN IS BEHIND ONE. A ball of drops: each line of sight through it asks how much of it there is, and what angle it
// makes with the sun: at forty-two degrees from the point opposite the sun each drop sends back its colour. So it goes with whoever looks, as they do.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 sun = vec3(0.0, 0.5, -0.86);      // to it, in the world
uniform vec3 light = vec3(1.0);
uniform vec3 half_ = vec3(6.0);                // the ball's half axes
uniform float k = 0.5;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
float bump(float x, float c, float w) { float d = (x - c) / w; return exp(-d * d); }
void fragment() {
	vec3 eye = CAMERA_POSITION_WORLD;
	vec3 d = normalize(wp - eye);
	vec3 o = (eye - MODEL_MATRIX[3].xyz) / half_;
	vec3 r = d / half_;
	float A = dot(r, r), B = dot(o, r), C = dot(o, o) - 1.0;
	float D = B * B - A * C;
	vec3 c = vec3(0.0);
	if (D > 0.0) {
		D = sqrt(D);
		vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(depth_tex, SCREEN_UV).r, 1.0);
		vec3 at = (INV_VIEW_MATRIX * vec4(v.xyz / v.w, 1.0)).xyz;
		float t0 = max(0.0, (-B - D) / A), t1 = min((-B + D) / A, dot(at - eye, d));
		if (t1 > t0) {
			// (thick in the middle: what the line passes through, weighed by how near the ball's heart it goes)
			float mid = clamp(-B / A, t0, t1);
			vec3 q = o + r * mid;
			float body = (t1 - t0) * length(r) * 0.5 * pow(max(0.0, 1.0 - dot(q, q)), 1.2);
			float a = degrees(acos(clamp(dot(d, -normalize(sun)), -1.0, 1.0)));
			float s = (a - 40.4) / 2.2;      // violet within, red without
			vec3 one = vec3(bump(s, 0.90, 0.24) + 0.35 * bump(s, 0.02, 0.16), bump(s, 0.52, 0.24), bump(s, 0.18, 0.22));
			float u = 1.0 - (a - 50.3) / 3.4;      // and the second, the other way about, a third as strong
			one += 0.30 * vec3(bump(u, 0.90, 0.24) + 0.35 * bump(u, 0.02, 0.16), bump(u, 0.52, 0.24), bump(u, 0.18, 0.22));
			one += 0.10 * smoothstep(41.0, 30.0, a);
			c = one * body;
		}
	}
	ALBEDO = c * light * k;
}
