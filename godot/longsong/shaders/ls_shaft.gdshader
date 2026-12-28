shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PAINTED SHAFT: a whole trunk in old red lacquer, and round it, at the heights its builder names, bands out of the Order's column paint. Everything goes by
// the shaft's own axis (y up along it, its foot at 0), so a shaft that leans is painted like one that stands. Where hands reach it is rubbed to the wood.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;       // the lacquer
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_enable;       // the column paint
uniform sampler2D wood : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // under it
uniform vec4 band[6];         // from, to (metres up the shaft), and from, to in the picture
uniform int bands = 0;
uniform vec2 slice = vec2(0.4330, 0.5900);      // the piece of the picture that is one shaft, seen from in front
uniform float rounds = 4.0;                      // how often it goes round, every second one turned over
uniform vec3 tint = vec3(1.0);
uniform float tile = 1.6;
uniform float noblue = 1.0;
uniform float rough_mul = 0.7;
uniform float rough_add = 0.05;
uniform float r0 = 0.3;                          // the shaft's radius (metres), for the grain
uniform vec2 hands = vec2(0.9, 1.6);             // where people touch it
uniform float hands_k = 0.6;
uniform float smoke = 0.0;                       // how dark it has gone toward the top
varying vec3 op;
varying flat float own;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	op = VERTEX;
	vec3 w = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	own = fract(sin(dot(floor(w.xz * 3.0 + 0.5), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	float a = atan(op.z, op.x) / 6.2831853 + 0.5;
	vec2 m = vec2(a * 6.2831853 * r0, -op.y);
	vec2 uv = vec2(m.y, m.x + own * 3.0) / tile + own * 7.0;       // (its grain runs up it)
	vec2 gx = vec2(-dFdx(op.y), 0.0) / tile;                       // (the seam at the back: the gradients are asked of the height alone)
	vec2 gy = vec2(-dFdy(op.y), 0.0) / tile;
	gx.y = length(vec2(dFdx(op.x), dFdx(op.z))) / tile;
	gy.y = length(vec2(dFdy(op.x), dFdy(op.z))) / tile;
	vec3 c = textureGrad(alb, uv, gx, gy).rgb * tint * mix(0.80, 1.18, vn(vec2(own * 90.0, op.y * 0.6)));
	float r = textureGrad(rgh, uv, gx, gy).r * rough_mul + rough_add;
	float gold = 0.0;
	for (int i = 0; i < bands; i++) {
		vec4 b = band[i];
		if (op.y > b.x && op.y < b.y) {
			float t = a * rounds;
			float q = abs(fract(t * 0.5) * 2.0 - 1.0);
			vec2 p = vec2(mix(slice.x, slice.y, q), mix(b.w, b.z, (op.y - b.x) / (b.y - b.x)));
			vec2 s = vec2((slice.y - slice.x) * rounds / (6.2831853 * r0), (b.w - b.z) / (b.y - b.x));
			vec3 k = textureGrad(pic, p, vec2(length(vec2(dFdx(op.x), dFdx(op.z))) * s.x, dFdx(op.y) * s.y), vec2(length(vec2(dFdy(op.x), dFdy(op.z))) * s.x, dFdy(op.y) * s.y)).rgb;
			float l = dot(k, vec3(0.2126, 0.7152, 0.0722));
			float bl = smoothstep(0.0, 0.10, k.b - max(k.r, k.g * 1.05)) * noblue;
			k = mix(k, vec3(0.13, 0.50, 0.32) * (l * 1.5 + 0.006), bl);
			gold = smoothstep(0.05, 0.22, min(k.r, k.g) - k.b) * smoothstep(0.06, 0.22, k.r) * smoothstep(0.42, 0.60, k.g / max(k.r, 1e-3));
			c = k * mix(vec3(1.0), tint, 0.4);
			r = mix(0.62, 0.36, gold);
		}
	}
	// (paint goes from the raised grain first, in long flakes, and where it has gone the wood is dark with hands)
	float rub = smoothstep(hands.x - 0.45, hands.x + 0.1, op.y) * (1.0 - smoothstep(hands.y, hands.y + 0.5, op.y));
	float fl = vn(vec2(m.x * 9.0 + own * 50.0, op.y * 1.7)) * 0.55 + vn(vec2(m.x * 34.0 + own * 90.0, op.y * 5.0)) * 0.45;
	float w = smoothstep(0.0, 0.07, rub * 0.72 - fl) * hands_k;
	vec3 wd = textureGrad(wood, uv.yx * vec2(1.0, 0.8), gx.yx, gy.yx).rgb;
	c = mix(c, c * 0.62, smoothstep(-0.16, 0.0, rub * 0.72 - fl) * (1.0 - w) * hands_k * 0.6);
	c = mix(c, wd * vec3(0.62, 0.42, 0.28), w);
	r = mix(r, 0.34, w);
	c *= 1.0 - smoke * smoothstep(4.0, 13.0, op.y) * 0.55;
	ALBEDO = c;
	METALLIC = gold * 0.75 * (1.0 - w);
	ROUGHNESS = clamp(r, 0.12, 1.0);
	SPECULAR = 0.5;
	NORMAL_MAP = textureGrad(nrm, uv, gx, gy).rgb;
	NORMAL_MAP_DEPTH = 0.22;
}
