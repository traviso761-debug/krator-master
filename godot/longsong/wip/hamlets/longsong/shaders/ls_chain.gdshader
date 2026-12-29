shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A CHAIN FROM AFAR: a rod with a chain's light and dark along it, which draws itself to nothing where the links themselves are drawn (nearer than `near`).
// UV.y: metres along it. `r`: how thick the rod is as it was laid.
uniform float near = 37.0;
uniform float r = 0.040;
uniform float link = 0.26;
uniform vec3 tone = vec3(0.060, 0.052, 0.046);

void vertex() {
	vec3 mid = VERTEX - NORMAL * r;
	float d = distance((MODEL_MATRIX * vec4(mid, 1.0)).xyz, CAMERA_POSITION_WORLD);
	VERTEX = mid + NORMAL * r * smoothstep(near - 2.0, near + 2.0, d);
}

void fragment() {
	float t = fract(UV.y / link) * 2.0 - 1.0;
	float w = fwidth(UV.y / link);
	float k = mix(0.55 + 0.75 * smoothstep(0.95, 0.35, abs(t)), 0.95, clamp(w * 2.0, 0.0, 1.0));
	ALBEDO = tone * k;
	METALLIC = 0.35;
	ROUGHNESS = 0.62;
}
