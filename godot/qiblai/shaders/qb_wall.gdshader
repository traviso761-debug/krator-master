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

	// Rich aged hand-troweled Himalayan lime-plaster patina with world-space mottled weathering (ZERO flat plastic CGI paint in `23`/`25`/`24`/`03`/`12`–`17`!)
	float w_pat = dot(textureLod(alb, wpos.xz * 0.032 + vec2(wpos.y * 0.045, 0.21), 2.4).rgb, LUMA) / max(mean_l, 0.05) - 1.0;
	vec3 c = tint * mix(1.0, clamp(l, 0.58, 1.36), brush * 1.32) * (1.0 + slow * cloud * 0.96 + w_pat * 0.24);
	vec3 older = mix(below, tint * 1.18 + vec3(0.03), 0.48);
	c = mix(c, older * clamp(0.70 + 0.30 * l, 0.60, 1.12), thin * max(flake, 0.20));

	float r = texture(rgh, uv).r;
	// Hand-troweled Himalayan lime-plaster weathering: eave-drip vertical rain streaks + mineral age variation + strong ground-splash patina!
	if (pour > 0.0) {
		float run = dot(textureLod(alb, vec2(uv.x * 0.85 + 0.13, uv.y * 0.042), 1.4).rgb, LUMA) / max(mean_l, 0.05);
		float fine = dot(textureLod(alb, vec2(uv.x * 2.8, uv.y * 0.08 + 0.4), 1.0).rgb, LUMA) / max(mean_l, 0.05);
		float wet = smoothstep(1.06, 0.50, run * 0.58 + fine * 0.42 + slow * 0.26) * side * min(pour * 2.15, 0.72);
		c = mix(c, c * silt * 1.55 + silt * 0.022, wet * 0.72);
		r = mix(r, 0.99, wet * 0.62);
	}
	// Realistic ground-splash capillary damp & cornice drip age shading grounding every masonry base!
	float h_rel = mod(wpos.y + 1898.4, 8.6);
	float base_ao = smoothstep(2.6, 0.0, h_rel) * side * (pour > 0.0 ? 0.44 : 0.18);
	float top_ao = smoothstep(6.6, 8.6, h_rel) * side * (pour > 0.0 ? 0.28 : 0.12);
	c = mix(c, c * vec3(0.56, 0.51, 0.43), base_ao);
	c = mix(c, c * vec3(0.72, 0.68, 0.62), top_ao);
	// Micro-grain plaster roughness breakup so sun & lamplight catch authentic hand-troweled undulations!
	float micro_r = (l - 1.0) * 0.28 - slow * 0.16 + base_ao * 0.34;

	ALBEDO = c;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale * 2.25;
	ROUGHNESS = clamp(r * rough_mul + rough_add + thin * flake * 0.28 + micro_r, (pour <= 0.0 ? 0.92 : max(rough_min, 0.80)), 0.99);
	SPECULAR = (pour <= 0.0) ? 0.04 : min(spec, 0.09);
}
