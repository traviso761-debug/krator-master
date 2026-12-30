shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI MINERAL LIMEWASH & PLASTER: rich ground earth/mineral pigment over real stucco/plaster texture,
// with subtle lime clouds, weathered undercoat flake, and vertical rain streaks (never flat or plastic).
// UV in metres (SnKit).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.8;
uniform vec3 tint = vec3(0.85, 0.80, 0.70);
uniform float mean_l = 0.5;
uniform vec3 below = vec3(0.56, 0.48, 0.36);
uniform float flake = 0.32;
uniform float cloud = 0.46;
uniform float brush = 0.65;
uniform float pour = 0.38;
uniform vec3 silt = vec3(0.28, 0.22, 0.16);
uniform float nscale = 0.48;
uniform float rough_mul = 0.95;
uniform float rough_add = 0.08;
uniform float rough_min = 0.36;
uniform float spec = 0.28;
varying float side;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	side = 1.0 - smoothstep(0.35, 0.82, abs(NORMAL.y));
}

void fragment() {
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, LUMA) / max(mean_l, 0.05);
	float c1 = dot(textureLod(alb, uv * 0.13 + vec2(0.31, 0.17), 3.0).rgb, LUMA) / max(mean_l, 0.05) - 1.0;
	float c2 = dot(textureLod(alb, uv.yx * 0.047 + vec2(0.67, 0.41), 3.5).rgb, LUMA) / max(mean_l, 0.05) - 1.0;
	float slow = clamp(c1 * 2.1 + c2 * 1.9, -0.65, 0.65);
	float thin = smoothstep(1.14, 1.78, l + slow * 0.5);

	vec3 c = tint * mix(1.0, clamp(l, 0.42, 1.55), brush) * (1.0 + slow * cloud * (slow > 0.0 ? 0.65 : 0.55));
	vec3 older = mix(below, tint * 1.32 + vec3(0.03), 0.55);
	c = mix(c, older * clamp(0.66 + 0.34 * l, 0.6, 1.1), thin * flake);

	float r = texture(rgh, uv).r;
	if (pour > 0.0) {
		float run = dot(textureLod(alb, vec2(uv.x * 0.85 + 0.13, uv.y * 0.055), 1.6).rgb, LUMA) / max(mean_l, 0.05);
		float fine = dot(textureLod(alb, vec2(uv.x * 2.8, uv.y * 0.12 + 0.4), 1.0).rgb, LUMA) / max(mean_l, 0.05);
		float wet = smoothstep(0.95, 0.62, run * 0.6 + fine * 0.4 + slow * 0.22) * side * pour;
		c = mix(c, c * silt * 2.1 + silt * 0.04, wet * 0.62);
		r = mix(r, 0.96, wet * 0.45);
	}
	ALBEDO = c;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
	ROUGHNESS = clamp(r * rough_mul + rough_add + thin * flake * 0.25 - slow * 0.08, rough_min, 1.0);
	SPECULAR = spec;
}
