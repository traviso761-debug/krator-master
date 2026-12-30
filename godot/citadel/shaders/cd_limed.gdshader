shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// LIME BRUSHED ON A TRUNK, against the sun and the ants (cd_plants.gd `_limed`): thick in the furrows and worn off the ridges, ending where the brush ended, and splashed with earth at the
// foot. Metres, in the tree's own axes.
uniform sampler2D bark : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 wood = vec3(0.95, 0.75, 0.52);      // what the bark's picture is multiplied by, as on the rest of the trunk
uniform float high = 0.92;
varying vec3 lp;
varying flat float own;

float h1(vec3 p) { p = fract(mod(p, 4096.0) * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float n3(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h1(i), h1(i + vec3(1, 0, 0)), f.x), mix(h1(i + vec3(0, 1, 0)), h1(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h1(i + vec3(0, 0, 1)), h1(i + vec3(1, 0, 1)), f.x), mix(h1(i + vec3(0, 1, 1)), h1(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	lp = VERTEX;
	own = fract(dot(MODEL_MATRIX[3].xz, vec2(3.17, 5.31)));
}

void fragment() {
	vec3 q = lp + 20.0 + own * 7.0;
	float stroke = n3(q * vec3(62.0, 5.0, 62.0)) * 0.62 + n3(q * vec3(130.0, 15.0, 130.0)) * 0.38;
	float slow = n3(q * vec3(17.0, 0.7, 17.0));
	float top = high + 0.17 * (slow - 0.5) + 0.12 * (stroke - 0.5);
	float on = smoothstep(-0.014, 0.020, top - lp.y);
	float worn = n3(q * vec3(23.0, 8.0, 23.0)) * 0.52 + stroke * 0.48 + 0.14 * smoothstep(0.40, 0.0, lp.y);
	on *= 1.0 - 0.88 * smoothstep(0.60, 0.72, worn);
	vec3 b = texture(bark, vec2((lp.x - lp.z) * 1.7, -lp.y * 1.1)).rgb * wood;
	vec3 lime = vec3(0.600, 0.570, 0.505) * mix(0.74, 1.06, stroke) * mix(0.88, 1.04, slow);
	float foot = smoothstep(0.34, 0.02, lp.y + 0.22 * (slow - 0.5) + 0.12 * (stroke - 0.5));
	lime = mix(lime, lime * vec3(0.80, 0.90, 0.62), 0.55 * smoothstep(0.62, 0.20, lp.y) * smoothstep(0.42, 0.64, n3(q * 9.0)));
	lime = mix(lime, vec3(0.205, 0.148, 0.088), foot * 0.74);
	ALBEDO = mix(b, lime, on);
	ROUGHNESS = 0.94;
	SPECULAR = 0.16;
}
