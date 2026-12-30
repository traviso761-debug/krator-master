shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// Multi-layer triplanar PBR Bay Islet & Lake Erehwon Caldera terrain shader.
// Blends real library PBR basalt strata on steep faces, dark wet volcanic shoreline rock near Y = 0..+1.8 m,
// lush textured sub-tropical island verdure on gentle benches, warm terracotta earth on ridges,
// and sky-coupled aerial-perspective depth haze on distant caldera hills (ZERO night fog wash!).

uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D wet_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wet_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D grass_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D soil_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D soil_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float night_w = 0.0;
uniform float water_y = 0.0;

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

vec3 tri_sample(sampler2D t, vec3 p, vec3 w, float scale) {
	return texture(t, p.zy * scale).rgb * w.x
		+ texture(t, p.xz * scale).rgb * w.y
		+ texture(t, p.xy * scale).rgb * w.z;
}

void fragment() {
	vec3 n_abs = abs(wnrm);
	vec3 tw = pow(n_abs, vec3(4.0));
	tw /= max(tw.x + tw.y + tw.z, 0.0001);

	float dist = length(wpos.xz);
	float far_w = smoothstep(140.0, 420.0, dist);
	// Coarser tiling on far caldera mountains prevents shimmer & reveals monumental geological strata!
	float rock_sc = mix(0.16, 0.022, far_w);
	float grass_sc = mix(0.22, 0.032, far_w);
	float soil_sc = mix(0.20, 0.028, far_w);

	vec3 r_alb = tri_sample(rock_alb, wpos, tw, rock_sc);
	vec3 r_nrm = tri_sample(rock_nrm, wpos, tw, rock_sc);
	float r_rgh = tri_sample(rock_rgh, wpos, tw, rock_sc).r;

	vec3 w_alb = tri_sample(wet_alb, wpos, tw, rock_sc * 1.15);
	vec3 w_nrm = tri_sample(wet_nrm, wpos, tw, rock_sc * 1.15);

	vec3 g_alb = tri_sample(grass_alb, wpos, tw, grass_sc);
	vec3 g_nrm = tri_sample(grass_nrm, wpos, tw, grass_sc);
	float g_rgh = tri_sample(grass_rgh, wpos, tw, grass_sc).r;

	vec3 s_alb = tri_sample(soil_alb, wpos, tw, soil_sc);
	vec3 s_nrm = tri_sample(soil_nrm, wpos, tw, soil_sc);

	// Multi-scale organic variation noise (breaks up any uniform flat olive appearance!)
	float n_med = vnoise(wpos.xz * 0.065);
	float n_big = vnoise(wpos.xz * 0.015 + vec2(4.2, 8.7));
	float strata = sin(wpos.y * 2.1 + n_med * 3.2) * 0.5 + 0.5;

	// Natural basalt cliff strata darkening & subtle mineral warm-grey richness
	r_alb *= mix(vec3(0.46, 0.48, 0.52), vec3(0.74, 0.72, 0.68), strata * 0.65 + n_big * 0.35);
	// Lush sub-tropical Xanadui verdant island turf (varied deep emerald to warm sunlit moss-olive)
	g_alb *= mix(vec3(0.54, 0.72, 0.44), vec3(0.84, 0.90, 0.62), n_med * 0.6 + n_big * 0.4);
	// Warm terracotta-ochre coastal earth & caldera scree
	s_alb *= vec3(0.86, 0.74, 0.60);
	// Dark wet volcanic shoreline rock band along Lake Erehwon waterline (Y = -1.2..+1.8 m)
	w_alb *= vec3(0.32, 0.36, 0.38);

	// Slope-driven blending: steep faces expose crisp basalt rock strata; ledges carry soil & lush grass
	float slope = 1.0 - clamp(wnrm.y, 0.0, 1.0);
	float soil_w = smoothstep(0.08, 0.28, slope + (n_med - 0.5) * 0.16) * (1.0 - smoothstep(0.28, 0.48, slope));
	float rock_w = smoothstep(0.18, 0.42, slope + (n_med - 0.5) * 0.14);
	// Far caldera upper crags show dramatic exposed basalt rock cliffs
	rock_w = clamp(rock_w + far_w * smoothstep(35.0, 130.0, wpos.y) * 0.55, 0.0, 1.0);

	// Wet dark volcanic shore band right above Lake Erehwon surface (Y = -1.5..+1.75 m)
	float h_above = wpos.y - water_y;
	float wet_w = (1.0 - smoothstep(0.4, 2.05, h_above)) * (1.0 - far_w * 0.45);
	float splash_w = 1.0 - smoothstep(-0.2, 0.95, h_above);

	vec3 alb = mix(g_alb, s_alb, soil_w * 0.78);
	vec3 nrm = mix(g_nrm, s_nrm, soil_w * 0.78);
	float rgh = mix(clamp(g_rgh * 0.95 + 0.12, 0.80, 0.98), 0.88, soil_w * 0.78);

	alb = mix(alb, r_alb, rock_w);
	nrm = mix(nrm, r_nrm, rock_w);
	rgh = mix(rgh, clamp(r_rgh * 0.85 + 0.15, 0.58, 0.92), rock_w);

	alb = mix(alb, w_alb, wet_w);
	nrm = mix(nrm, w_nrm, wet_w);
	rgh = mix(rgh, mix(0.48, 0.22, splash_w), wet_w);

	// Sky-coupled aerial perspective on distant Lake Erehwon caldera peaks (cool crisp blue mist by day, crisp dark indigo at night!)
	float aerial = smoothstep(300.0, 960.0, dist) * 0.58;
	vec3 haze_day = vec3(0.46, 0.58, 0.72);
	vec3 haze_night = vec3(0.025, 0.042, 0.082);
	alb = mix(alb, mix(haze_day, haze_night, night_w), aerial);

	ALBEDO = alb;
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = mix(0.85, 0.55, far_w);
	ROUGHNESS = rgh;
	METALLIC = 0.0;
	SPECULAR = mix(0.22, 0.58, splash_w);
}
