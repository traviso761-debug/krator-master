shader_type spatial;
// Skyroost's ground. Rock by slope, sampled triplanar so steep faces never stretch. Below that: grass (two sets
// broken up by a world noise), with earth, river sand and tilled fields laid by the layout's masks in COLOR.r/g/b.
// Matte throughout: roughness at least 0.84.

uniform sampler2D t_grass : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_grass2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_grass2_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_dirt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_dirt_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_sand : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_sand_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_field : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_field_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_rock : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_rock_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_rock2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_rock2_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

uniform float grass_scale = 0.16;    // repeats a metre (a 6 m tile)
uniform float rock_scale = 0.05;     // a 20 m tile on the faces
uniform float far_scale = 0.012;     // a second, larger grass tile mixed in to kill the repeat at distance
uniform int debug_view = 0;          // 1: the albedo unlit, 2: the world normal, 3: the masks

varying vec3 w_pos;
varying vec3 w_nrm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float a = 0.5;
	float s = 0.0;
	for (int k = 0; k < 4; k++) { s += a * vnoise(p); p = p * 2.03 + 17.0; a *= 0.5; }
	return s;
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w_nrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// triplanar albedo and a tangent-space normal turned into a world-space one (the "whiteout" blend)
vec3 tri_alb(sampler2D t, vec3 p, vec3 w) {
	return texture(t, p.zy).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z;
}
vec3 tri_nrm(sampler2D t, vec3 p, vec3 w, vec3 n) {
	vec3 tx = texture(t, p.zy).rgb * 2.0 - 1.0;
	vec3 ty = texture(t, p.xz).rgb * 2.0 - 1.0;
	vec3 tz = texture(t, p.xy).rgb * 2.0 - 1.0;
	tx = vec3(tx.xy + n.zy, abs(tx.z) * n.x);
	ty = vec3(ty.xy + n.xz, abs(ty.z) * n.y);
	tz = vec3(tz.xy + n.xy, abs(tz.z) * n.z);
	return normalize(tx.zyx * w.x + ty.xzy * w.y + tz.xyz * w.z);
}

void fragment() {
	vec3 n = normalize(w_nrm);
	float slope = 1.0 - n.y;                        // 0 flat .. 1 vertical
	float brk = fbm(w_pos.xz * 0.02);
	float brk2 = fbm(w_pos.xz * 0.11 + 3.0);
	// rock where steep, earlier on the ring's high ground
	float hi = smoothstep(120.0, 360.0, w_pos.y);
	float rock_k = smoothstep(0.30 - hi * 0.16, 0.48 - hi * 0.18, slope + (brk - 0.5) * 0.16);

	vec2 uv = w_pos.xz * grass_scale;
	vec3 g1 = texture(t_grass, uv).rgb;
	vec3 g2 = texture(t_grass2, uv * 0.8 + 0.37).rgb;
	vec3 gfar = texture(t_grass, w_pos.xz * far_scale).rgb;
	float gmix = smoothstep(0.35, 0.65, brk);
	vec3 grass = mix(g1, g2, gmix);
	grass = mix(grass, grass * (gfar / max(vec3(0.05), vec3(dot(gfar, vec3(0.333))))) * 0.95, 0.35);
	vec3 gn = mix(texture(t_grass_n, uv).rgb, texture(t_grass2_n, uv * 0.8 + 0.37).rgb, gmix);
	// sunnier, drier grass on the higher pastures
	grass *= mix(vec3(1.0), vec3(1.08, 1.02, 0.86), hi);

	vec3 alb = grass;
	vec3 tn = gn;
	// the masks: earth on the trodden pads, sand on the river's banks and bed, tilled earth in the fields
	float trod = smoothstep(0.2, 0.8, COLOR.g + (brk2 - 0.5) * 0.5);
	alb = mix(alb, texture(t_dirt, uv * 0.9).rgb, trod);
	tn = mix(tn, texture(t_dirt_n, uv * 0.9).rgb, trod);
	float field = smoothstep(0.3, 0.7, COLOR.b);
	alb = mix(alb, texture(t_field, uv * 0.7).rgb, field);
	tn = mix(tn, texture(t_field_n, uv * 0.7).rgb, field);
	float bank = smoothstep(0.15, 0.7, COLOR.r + (brk2 - 0.5) * 0.3);
	alb = mix(alb, texture(t_sand, uv * 0.5).rgb, bank);
	tn = mix(tn, texture(t_sand_n, uv * 0.5).rgb, bank);
	// wet darkening just above the water
	alb *= mix(1.0, 0.72, smoothstep(0.75, 1.0, COLOR.r));

	// the rock, triplanar, two sets broken by noise
	vec3 tw = pow(abs(n), vec3(4.0));
	tw /= (tw.x + tw.y + tw.z);
	vec3 rp = w_pos * rock_scale;
	float rmix = smoothstep(0.4, 0.6, fbm(w_pos.xz * 0.006 + w_pos.y * 0.01));
	vec3 rock = mix(tri_alb(t_rock, rp, tw), tri_alb(t_rock2, rp * 1.3, tw), rmix * 0.6);
	// macro variation, so the ring's faces are not one tile repeated: broad light and dark masses, and darker rain
	// streaks running down the steepest faces
	float macro = fbm(w_pos.xz * 0.004 + vec2(w_pos.y * 0.003, 0.0));
	rock *= mix(0.72, 1.18, macro);
	float streak = fbm(vec2(dot(w_pos.xz, vec2(0.7071)) * 0.09, w_pos.y * 0.004));
	rock *= mix(1.0, mix(0.78, 1.0, streak), smoothstep(0.55, 0.85, slope));
	rock = mix(rock, rock * vec3(1.05, 0.98, 0.9), smoothstep(0.3, 0.7, fbm(w_pos.xz * 0.002 + 7.0)));
	vec3 rock_wn = normalize(mix(tri_nrm(t_rock_n, rp, tw, n), tri_nrm(t_rock2_n, rp * 1.3, tw, n), rmix));

	// flat-ground normal map (planar on xz): a world-space normal from the tangent-space map
	vec3 ftn = tn * 2.0 - 1.0;
	vec3 flat_wn = normalize(vec3(ftn.x, ftn.z, ftn.y) * vec3(0.8, 1.0, 0.8) + n * 0.6);
	vec3 wn = normalize(mix(flat_wn, rock_wn, rock_k));
	alb = mix(alb, rock, rock_k);

	ALBEDO = alb;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ROUGHNESS = mix(0.9, 0.86, rock_k);
	SPECULAR = 0.25;
	if (debug_view == 1) { ALBEDO = vec3(0.0); EMISSION = alb; }
	else if (debug_view == 2) { ALBEDO = vec3(0.0); EMISSION = wn * 0.5 + 0.5; }
	else if (debug_view == 3) { ALBEDO = vec3(0.0); EMISSION = COLOR.rgb; }
	else if (debug_view == 4) { ALBEDO = vec3(0.5); }
	else if (debug_view == 5) { NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz); }
}
