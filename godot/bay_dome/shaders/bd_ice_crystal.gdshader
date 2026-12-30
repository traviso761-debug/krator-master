shader_type spatial;
render_mode blend_mix, cull_back, diffuse_burley, specular_schlick_ggx;
// Translucent crystalline blue-white glacier ice blocks for the Royal Feast Servery drip-troughs!

uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 core_col = vec3(0.42, 0.84, 0.98);
uniform vec3 edge_col = vec3(0.88, 0.97, 1.0);
uniform float tile_m = 0.85;

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 an = abs(wnrm);
	vec2 wuv = (an.y > 0.7) ? wpos.xz : ((an.x > an.z) ? wpos.zy : wpos.xy);
	vec2 uv = wuv / tile_m;

	vec3 n = texture(nrm_tex, uv).rgb;
	float r = texture(rgh_tex, uv).r;

	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float fres = pow(1.0 - ndv, 2.4);

	// Subtle internal frozen fracture veins
	float frac_v = abs(sin(wpos.x * 16.0 + sin(wpos.z * 14.0 + wpos.y * 12.0)));
	float sparkle = smoothstep(0.92, 0.99, 1.0 - frac_v);

	vec3 col = mix(core_col, edge_col, fres * 0.78 + sparkle * 0.35);
	ALBEDO = col;
	ALPHA = clamp(0.58 + fres * 0.32 + sparkle * 0.14, 0.50, 0.94);
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.45;
	ROUGHNESS = clamp(r * 0.24 + 0.04, 0.04, 0.26);
	METALLIC = 0.02;
	SPECULAR = 0.92;
	// Crisp icy glacier-blue internal light scatter so carved crystal ice blocks glow cold against warm copper lamps!
	EMISSION = vec3(0.10, 0.26, 0.38) * (0.48 + fres * 0.72);
}
