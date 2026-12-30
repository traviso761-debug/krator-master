shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE WALL OF HANDS in the Under-Way (cd_z_way.gd): whoever starts work in the palace lays a hand on the lime on the first day, and somebody blows colour round
// it through a reed. A hand is therefore the place where nothing was blown, and what is seen in it is whoever was there before. Seven coats lie on one another,
// the oldest undermost; in each every cell of a slanting net holds one hand or none (tools/make_fine.py `hands`: a sheet of distances, 0.8 mm a step).
// UV: metres along the wall from the kitchens' end, and minus the height over the floor.
uniform sampler2D pat : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // lime
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 2.4;
uniform vec3 lime = vec3(0.47, 0.425, 0.345);
uniform float until = 152.0;               // how far they have got
uniform float side = 0.0;                  // (the other wall has other hands)
uniform vec4 mine[8];                      // hands laid on just now: where along, how high, seconds ago (-1: none), which hand
uniform float top = 2.35;                  // where the soot begins
uniform vec2 from = vec2(119.0, -1.0);     // UV.x to metres from the kitchens' end: that end, and which way it runs
varying vec2 at;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);
// soot; the red earth of the fuel court; the yellow of the river bank; lime; what is left in the dyers' madder vat; and in the blue one
const vec3 PIG[6] = {vec3(0.024, 0.021, 0.020), vec3(0.185, 0.044, 0.020), vec3(0.330, 0.170, 0.040), vec3(0.62, 0.575, 0.49), vec3(0.170, 0.022, 0.034), vec3(0.022, 0.058, 0.165)};
// ... and how much of the wall each of them has had, one after the other
const float HAD[6] = {0.12, 0.46, 0.66, 0.78, 0.89, 1.0};

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

// how far p (metres, from the wrist, the fingers up) is from hand n; and whether the sheet has it at all
float hand(vec2 p, float n, vec2 gx, vec2 gy) {
	vec2 cell = vec2(0.240, 0.320);
	vec2 q = vec2(p.x + 0.120, 0.2775 - p.y);
	vec2 e = clamp(q, vec2(0.002), cell - vec2(0.002));
	float out_ = length(q - e);
	vec2 uv = (vec2(mod(n, 8.0), floor(n / 8.0)) + e / cell) / vec2(8.0, 4.0);
	float d = (textureGrad(pat, uv, gx / cell / vec2(8.0, 4.0), gy / cell / vec2(8.0, 4.0)).r * 255.0 - 128.0) * 0.0008;
	return d + out_;
}

void vertex() { at = vec2(from.x + from.y * UV.x, -UV.y); }

void fragment() {
	vec2 gx = dFdx(at);
	vec2 gy = dFdy(at);
	float px = max(length(gx), length(gy)) + 1e-5;
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float slow = n2(at * 0.9 + 40.0 * side) * 0.6 + n2(at * 3.7) * 0.4;
	float grain = n2(at * 260.0) * 0.6 + n2(at * 610.0) * 0.4;
	float fine = mix(grain, 0.5, smoothstep(0.0015, 0.005, px));
	vec3 c = lime * mix(1.0, l, 0.7) * (0.82 + 0.36 * slow);
	float wet = 0.0;
	for (int k = 0; k < 7; k++) {
		float fk = float(k);
		// each coat has its own net, a little turned
		float a = 0.10 * sin(fk * 2.4 + side * 1.7);
		mat2 M = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
		vec2 net = vec2(0.335, 0.375) * (1.0 + 0.05 * sin(fk * 3.1));
		vec2 q = M * at + vec2(fk * 3.71 + side * 11.3, fk * 1.93);
		float col = floor(q.x / net.x);
		q.y += net.y * h1(vec2(col, fk + 3.0));
		vec2 id = vec2(col, floor(q.y / net.y));
		vec2 key = id + vec2(fk * 57.0, fk * 113.0 + side * 31.0);
		vec2 mid = (id + 0.5) * net;
		float R = h1(key + 0.7);
		// where on the wall that is: they crowd at the height of the shoulder, a few are low; at the far end the last coats are still thin
		vec2 w = transpose(M) * (vec2(mid.x, mid.y - net.y * h1(vec2(col, fk + 3.0))) - vec2(fk * 3.71 + side * 11.3, fk * 1.93));
		float share = 0.94 * exp(-pow((w.y - 1.42) / 0.62, 2.0)) + 0.10 * exp(-pow((w.y - 0.62) / 0.2, 2.0));
		share *= smoothstep(until + 0.4, until - 9.0 - fk * 5.0, w.x) * (0.70 + 0.45 * n2(vec2(w.x * 0.31, fk * 7.0)));
		if (R > share) {
			continue;
		}
		float n = floor(h1(key + 5.1) * 29.999);
		float t = (h1(key + 9.3) - 0.5) * 0.85;
		vec2 p = q - mid - vec2((h1(key + 12.0) - 0.5) * 0.05, -0.085 + (h1(key + 14.0) - 0.5) * 0.05);
		mat2 T = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t)));
		vec2 hp = T * (p - vec2(0.0, 0.085)) + vec2(0.0, 0.085);
		float d = hand(hp, n, T * M * gx, T * M * gy);
		// blown in puffs, and nobody's breath goes round a hand evenly: some fingers have had more of it than others. Down the arm it gives out
		vec2 dir = normalize(hp - vec2(0.0, 0.065) + vec2(1e-4));
		float puff = n2(dir * 1.9 + key * 0.37 + 20.0);
		float reach = (0.018 + 0.074 * puff) * (0.75 + 0.5 * h1(key + 17.0));
		float blow = smoothstep(reach, -0.004, d + (n2(at * 31.0 + key) - 0.5) * 0.026);      // (the breath thins outward, in drops)
		blow *= mix(0.62, 1.0, puff) * smoothstep(-0.040, 0.026, hp.y + 0.022 * (n2(at * 42.0 + key) - 0.5));
		blow *= mix(1.0, smoothstep(0.30, 0.62, fine + 0.55 * blow), 0.85);
		float free = clamp(0.5 - d / max(px, 0.0009), 0.0, 1.0);
		// whole stretches of the wall are of one year's colour: what there was to be had
		float year = clamp(0.5 + 1.9 * (n2(vec2(w.x * 0.062 + 3.0 + fk * 5.3, 1.0 + side + fk * 2.0)) - 0.5), 0.0, 0.9999);
		float hue = fract(year + 0.26 * (h1(key + 21.0) - 0.5) + 1.0);
		int j = 5;
		for (int i = 4; i >= 0; i--) {
			j = hue < HAD[i] ? i : j;
		}
		float full = (0.62 + 0.38 * h1(key + 25.0)) * mix(0.62, 1.0, fk / 6.0) * (0.75 + 0.4 * l * 0.6);
		c = mix(c, PIG[j] * mix(0.8, 1.2, slow) * mix(1.0, l, 0.4), clamp(blow * full, 0.0, 0.96) * (1.0 - free));
	}
	for (int k = 0; k < 8; k++) {      // whoever came last
		if (mine[k].z < 0.0) {
			continue;
		}
		vec2 p = at - mine[k].xy + vec2(0.0, 0.085);
		float t = 0.16 * sin(mine[k].x * 7.0);
		mat2 T = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t)));
		vec2 hp = T * (p - vec2(0.0, 0.085)) + vec2(0.0, 0.085);
		float d = hand(hp, mine[k].w, T * gx, T * gy);
		float come = smoothstep(0.0, 1.7, mine[k].z);
		float blow = smoothstep((0.030 + 0.056 * n2(normalize(hp - vec2(0.0, 0.065) + vec2(1e-4)) * 1.9 + mine[k].x)) * come + 0.001, -0.004, d + (n2(at * 31.0 + 3.0) - 0.5) * 0.026);
		blow *= smoothstep(-0.040, 0.026, hp.y + 0.022 * (n2(at * 42.0) - 0.5));
		blow *= mix(1.0, smoothstep(0.30, 0.62, fine + 0.55 * blow), 0.6);
		float free = clamp(0.5 - d / max(px, 0.0009), 0.0, 1.0);
		float m = clamp(blow * 0.95, 0.0, 1.0) * (1.0 - free) * come;
		c = mix(c, PIG[1] * 0.8, m);
		wet = max(wet, m * exp(-mine[k].z / 240.0));
	}
	// a shoulder's height of wear where the trays go by, damp at the foot, soot under the crown
	float rub = smoothstep(0.22, 0.0, abs(at.y - 1.02 - 0.05 * n2(at * vec2(0.7, 3.0)))) * (0.35 + 0.65 * n2(at * vec2(2.3, 19.0)));
	c = mix(c, vec3(dot(c, L)) * vec3(1.02, 0.95, 0.83) * 0.92, rub * 0.42);
	float damp = smoothstep(0.55 * (0.5 + slow), 0.0, at.y);
	c *= mix(vec3(1.0), vec3(0.34, 0.30, 0.24), damp * 0.8);
	c *= mix(1.0, 0.10 + 0.25 * slow, smoothstep(top - 0.55, top + 0.45, at.y + 0.30 * (slow - 0.5)));
	ALBEDO = c;
	ROUGHNESS = mix(0.86 - 0.10 * rub, 0.30, wet);
	SPECULAR = mix(0.22, 0.5, wet);
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.75;
}
