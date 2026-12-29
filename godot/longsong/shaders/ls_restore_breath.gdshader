shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, shadows_disabled, specular_disabled, diffuse_lambert_wrap, ambient_light_disabled;
// ONE'S BREATH IN THE COLD ROOM (ls_z_restore.gd): a puff that turns to whoever looks, grows and is gone.
uniform float a = 0.0;
uniform float t = 0.0;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }

void vertex() {
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * s, INV_VIEW_MATRIX[1] * s, INV_VIEW_MATRIX[2] * s, MODEL_MATRIX[3]);
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	vec2 p = UV - 0.5;
	vec2 w = vec2(vn(p * 5.0 + t * 0.7), vn(p.yx * 5.0 + 9.0 - t * 0.5)) - 0.5;
	float r = length(p + w * 0.20) * 2.0;
	float d = exp(-r * r * 4.5) * (0.45 + 0.9 * vn(p * 7.0 + w * 2.0 + t * 0.3));
	ALBEDO = vec3(0.82, 0.88, 0.90);
	EMISSION = vec3(0.020, 0.024, 0.025);
	NORMAL = vec3(0.0, 0.0, 1.0);
	ALPHA = clamp(a * d, 0.0, 1.0) * smoothstep(1.0, 0.80, length(p) * 2.0);
}
