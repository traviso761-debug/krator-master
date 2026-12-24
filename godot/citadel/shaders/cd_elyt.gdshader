shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A BEETLE'S WING CASE, as somebody has it who never saw one near: violet where one looks straight at it, green and then gold where it turns away, in it the rows
// of fine pits. UV in metres; the rows run along v.
uniform vec3 body = vec3(0.115, 0.018, 0.230);
uniform float rows_ = 26.0;      // to the metre
uniform float pit = 0.55;
varying vec3 at;
void vertex() { at = VERTEX; }
void fragment() {
	vec2 q = vec2(UV.x * rows_, UV.y * rows_ * 1.5);
	vec2 c = fract(q) - 0.5;
	float far = clamp(1.0 - length(fwidth(q)) * 1.2, 0.0, 1.0);
	float d = smoothstep(0.34, 0.12, length(c * vec2(1.0, 0.75))) * pit * far;
	float line = smoothstep(0.5, 0.40, abs(c.x)) ;
	float f = 1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	vec3 col = mix(body, vec3(0.030, 0.150, 0.170), smoothstep(0.30, 0.66, f));
	col = mix(col, vec3(0.120, 0.260, 0.045), smoothstep(0.58, 0.86, f));
	col = mix(col, vec3(0.420, 0.230, 0.030), smoothstep(0.82, 0.98, f));
	ALBEDO = col * (1.9 - 1.2 * d) * mix(1.0, 0.75 + 0.25 * line, far);
	METALLIC = 0.62;
	ROUGHNESS = mix(0.20, 0.42, d);
	SPECULAR = 0.7;
}
