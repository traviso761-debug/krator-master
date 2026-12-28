shader_type spatial;
// WHERE A THING STANDS ON THE FLOOR it is dark, whatever the lamps do: laid as one soft patch under each (cd_contact.gd). It only takes light away: it is multiplied with what is there
render_mode blend_mul, unshaded, depth_draw_never, shadows_disabled, fog_disabled, cull_back;

uniform vec3 deep = vec3(0.10, 0.085, 0.08);      // the light that is left where it is darkest
uniform float far = 46.0;
varying vec2 at;
varying flat vec4 box;      // half as wide, half as deep, how far beyond it the dark reaches, how dark (less than nothing: it is round)

void vertex() {
	box = INSTANCE_CUSTOM;
	at = VERTEX.xz * (box.xy + box.z);
}

void fragment() {
	vec2 q = abs(at) - box.xy;
	float d = box.w < 0.0 ? length(at) - box.x : length(max(q, 0.0)) + min(max(q.x, q.y), 0.0);
	float f = 1.0 - clamp(d / box.z, 0.0, 1.0);
	f = f * f * abs(box.w);
	f *= smoothstep(far, far * 0.6, -VERTEX.z);
	ALBEDO = mix(vec3(1.0), deep, f);
}
