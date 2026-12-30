shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI MINERAL LIMEWASH & PLASTER (`qb_wall.gdshader` — Pass 4 refined mineral discipline).
// Subtle handcrafted limewash plaster with soft patina, micro-grain, and gentle wall-base & drip weathering
// (ZERO loud blotchy sponge-paint noise!).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 3.2;
uniform vec3 tint = vec3(0.85, 0.80, 0.70);
uniform float mean_l = 0.5;
uniform vec3 below = vec3(0.58, 0.52, 0.44);
uniform float flake = 0.14;
uniform float cloud = 0.22;
uniform float brush = 0.34;
uniform float pour = 0.20;
uniform vec3 silt = vec3(0.32, 0.27, 0.21);
uniform float nscale = 0.38;
uniform float rough_mul = 0.96;
uniform float rough_add = 0.12;
uniform float rough_min = 0.58;
uniform float spec = 0.18;
varying float side;
varying vec3 wpos;

const vec3 LUMA = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	side = 1.0 - smoothstep(0.35, 0.82, abs(NORMAL.y));
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, LUMA) / max(mean_l, 0.05);
	float c1 = dot(textureLod(alb, uv * 0.11 + vec2(0.31, 0.17), 3.2).rgb, LUMA) / max(mean_l, 0.05) - 1.0;
	float c2 = dot(textureLod(alb, uv.yx * 0.041 + vec2(0.67, 0.41), 3.6).rgb, LUMA) / max(mean_l, 0.05) - 1.0;
	float slow = clamp(c1 * 1.45 + c2 * 1.35, -0.45, 0.45);
	float thin = smoothstep(1.22, 1.85, l + slow * 0.38);

	// Refined limewash tone (calm mineral cohesion — no patchy camouflage blotches!)
	vec3 c = tint * mix(1.0, clamp(l, 0.68, 1.28), brush) * (1.0 + slow * cloud * 0.52);
	vec3 older = mix(below, tint * 1.18 + vec3(0.03), 0.62);
	c = mix(c, older * clamp(0.76 + 0.24 * l, 0.68, 1.08), thin * flake);

	float r = texture(rgh, uv).r;
	if (pour > 0.0) {
		float run = dot(textureLod(alb, vec2(uv.x * 0.85 + 0.13, uv.y * 0.055), 1.8).rgb, LUMA) / max(mean_l, 0.05);
		float fine = dot(textureLod(alb, vec2(uv.x * 2.4, uv.y * 0.10 + 0.4), 1.2).rgb, LUMA) / max(mean_l, 0.05);
		float wet = smoothstep(0.96, 0.62, run * 0.6 + fine * 0.4 + slow * 0.18) * side * pour;
		c = mix(c, c * silt * 1.9 + silt * 0.04, wet * 0.42);
		r = mix(r, 0.96, wet * 0.35);
	}
	// Subtle grounded contact-dirt & moisture patina along low wall courses (y near precinct/kora plinth!)
	float base_ao = smoothstep(1.25, 0.0, fract(max(UV.y, 0.0) * 0.12) * 8.33) * side * 0.10;
	c *= (1.0 - base_ao);

	ALBEDO = c;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
	ROUGHNESS = clamp(r * rough_mul + rough_add + thin * flake * 0.18 - slow * 0.05, rough_min, 1.0);
	SPECULAR = spec;
}
