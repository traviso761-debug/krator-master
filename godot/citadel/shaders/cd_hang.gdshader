shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// CLOTH: a picture woven or painted, or a stuff by the metre. It hangs in shallow folds and stirs a little (more at its foot; `sway` 0: a carpet, a
// cushion). UV 0..1 over the picture, v from its head; or metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D weave : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(2.0, 3.0);
uniform bool metres = false;
uniform float sway = 0.03;
uniform float rate = 1.0;
uniform float travel = 0.0;
uniform float fold = 0.25;
uniform float folds = 2.2;              // a metre
uniform vec3 tint = vec3(1.0);
uniform float sat = 0.92;
uniform float rough = 0.86;
uniform float sheen = 0.35;             // silk: how much it lights up seen edge on
uniform float gold = 1.0;               // whether the art's gold is gold thread
uniform float wtile = 0.35;
uniform float thru = 0.18;              // a cloth that moves: how much light comes through it
uniform bool lets = false;              // ... and one that does not, all the same (linen on a rod)
uniform float neg = 0.0;                // 1: the picture in the negative (the second consort has what the first has)
const vec3 GOLD = vec3(0.694, 0.376, 0.0144);

void vertex() {
	if (sway > 0.0) {
		vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
		if (travel > 0.0) {
			float v = clamp(UV.y, 0.0, 1.0);
			float amp = sway * (0.14 * v + 0.86 * v * v);
			float ph = float(int(floor(UV.x))) * 2.39996 + w.x * 1.7 + w.y * 2.3 + w.z * 1.3;
			float gust = 0.76 + 0.24 * sin(TIME * 1.05 + ph * 0.43);
			float w1 = sin(TIME * rate - v * travel + ph);
			float w2 = sin(TIME * (rate * 1.85) - v * (travel * 1.55) + ph * 1.63 + 1.1);
			float w3 = cos(TIME * (rate * 1.33) - v * (travel * 1.25) + ph * 2.17);
			vec3 up_ax = vec3(0.0, 1.0, 0.0);
			vec3 side_ax = normalize(vec3(NORMAL.x, 0.0, NORMAL.z) + vec3(1e-4, 0.0, 1e-4));
			VERTEX += up_ax * ((w1 + 0.36 * w2) * amp * gust) + side_ax * (w3 * amp * 0.48 * gust);
		} else {
			float k = metres ? 0.5 : UV.y * UV.y;
			VERTEX += NORMAL * (sin(TIME * 0.6 * rate + w.x * 0.9 + w.z * 0.7 + w.y * 0.5) + 0.4 * sin(TIME * 1.3 * rate + w.y * 1.7 + w.x)) * sway * k;
		}
	}
}

void fragment() {
	vec2 uv = metres ? UV / size : vec2(fract(UV.x), UV.y);
	vec2 gx = metres ? dFdx(UV) / size : dFdx(UV);
	vec2 gy = metres ? dFdy(UV) / size : dFdy(UV);
	vec2 p = uv * size;
	vec3 c = textureGrad(alb, uv, gx, gy).rgb;
	float g = gold * (1.0 - neg) * (1.0 - smoothstep(0.08, 0.20, distance(c, GOLD)));
	c = mix(c, pow(vec3(1.0) - pow(clamp(c, 0.0, 1.0), vec3(1.0 / 2.2)), vec3(2.2)), neg);
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	float t = texture(weave, p / wtile).r;
	vec3 q = mix(vec3(l), c, sat) * tint * (0.72 + 0.5 * t);
	float f = cos(p.x * folds * 6.2832 + 1.3 * sin(p.x * 1.7)) * fold;
	vec3 nm = texture(nrm, metres ? UV / size : p / wtile).rgb;
	NORMAL_MAP = vec3(clamp(nm.xy + vec2(f * 0.5, 0.0), 0.0, 1.0), nm.z);
	NORMAL_MAP_DEPTH = 0.8;
	float rim = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.0);
	ALBEDO = mix(q * (1.0 + sheen * rim * 1.6), vec3(0.72, 0.46, 0.13), g);
	METALLIC = g * 0.7;
	ROUGHNESS = mix(rough, 0.42, g);
	SPECULAR = 0.25;
	BACKLIGHT = sway > 0.0 || lets ? q * thru : vec3(0.0);
	if (!FRONT_FACING) { NORMAL = -NORMAL; }
}
