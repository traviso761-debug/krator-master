shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE BEDCHAMBER'S WALLS (ls_z_abbot.gd): painted once from the floor to the vault, by somebody great, and let fade. The blue went first, then the green; what is left is the red
// earth of the first drawing and here and there a cloud. Behind the head of a bed that is not there any more nobody saw it, so nothing happened to it: there it is as it was.
// Each wall takes a piece of the one picture: `win` u0, v0, u1, v1 (v from the head down; u0 > u1: turned about). `o`: the zone's origin; `room`: x0, z0, x1, z1; `high`.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D pic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 mean_c = vec3(0.6);
uniform vec3 lime = vec3(0.74, 0.68, 0.57);
uniform vec3 o = vec3(0.0, 67.0, 134.0);
uniform vec4 room = vec4(-12.0, -2.0, -1.4, 8.0);
uniform float high = 4.7;
uniform vec4 win_n = vec4(0.0, 0.0, 0.62, 1.0);
uniform vec4 win_s = vec4(0.36, 0.02, 1.0, 1.0);
uniform vec4 win_w = vec4(0.27, 0.0, 0.94, 1.0);
uniform vec4 win_e = vec4(0.70, 0.02, 0.05, 1.0);
uniform vec4 bed = vec4(3.0, 1.72, 1.55, 1.05);      // on the west wall: where along it (z), half its width, how high at its corners, and its crest over that
uniform float ghost = 0.62;
uniform vec3 post = vec3(-6.7, 0.17, 3.0);
varying vec3 wp;
varying vec3 wn;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}
float lum(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - o;
	wn = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(wn);
	bool ew = abs(n.x) > abs(n.z);
	float s = ew ? wp.z : wp.x;
	vec4 win = ew ? (n.x > 0.0 ? win_w : win_e) : (n.z > 0.0 ? win_n : win_s);
	float s0 = ew ? room.y : room.x;
	float s1 = ew ? room.w : room.z;
	float t = (s - s0) / (s1 - s0);
	if (ew ? n.x > 0.0 : n.z < 0.0) { t = 1.0 - t; }      // (left is left for whoever stands before it)
	vec2 m = vec2(s, wp.y);
	vec2 q = m / 2.6;
	vec3 a = texture(alb, q).rgb / mean_c;
	vec3 nt = texture(nrm, q).rgb * 2.0 - 1.0;
	float w = max(fwidth(m.x), fwidth(m.y)) + 1e-5;
	vec3 c = mix(vec3(1.0), a, 0.45) * lime;
	float big = vn(m * 0.55 + 3.0) * 0.55 + vn(m * 1.7 + 8.0) * 0.30 + vn(m * 5.1) * 0.15;
	c *= mix(0.86, 1.07, big);
	// the picture
	vec2 uv = vec2(mix(win.x, win.z, t), mix(win.w, win.y, clamp(wp.y / high, 0.0, 1.0)));
	vec2 gx = dFdx(uv);
	vec2 gy = dFdy(uv);
	vec3 p = textureGrad(pic, uv, gx, gy).rgb;
	// its first drawing: red earth, drawn with a brush as thick as a finger
	vec2 px = vec2(1.0 / 2048.0, 1.0 / 683.0) * 1.7;
	float lod = max(log2(max(length(gx * vec2(2048.0, 683.0)), length(gy * vec2(2048.0, 683.0)))), 1.4);
	float ex = lum(textureLod(pic, uv + vec2(px.x, 0.0), lod).rgb) - lum(textureLod(pic, uv - vec2(px.x, 0.0), lod).rgb);
	float ey = lum(textureLod(pic, uv + vec2(0.0, px.y), lod).rgb) - lum(textureLod(pic, uv - vec2(0.0, px.y), lod).rgb);
	float line = smoothstep(0.035, 0.16, length(vec2(ex, ey)));
	// what is left of its colours: how blue a place was, it is as bare now
	float mx = max(p.r, max(p.g, p.b));
	float mn = min(p.r, min(p.g, p.b));
	float cold = clamp((p.b - p.r) * 3.0 + 0.25, 0.0, 1.0);
	float warm = clamp((p.r - p.b) * 2.2, 0.0, 1.0);
	float l = lum(p);
	vec3 pale = c * mix(vec3(1.0), clamp(p / max(l, 0.04), vec3(0.45), vec3(1.7)), 0.50) * mix(0.72, 1.05, smoothstep(0.02, 0.45, l));
	vec3 grey = c * mix(vec3(0.70, 0.735, 0.74), vec3(0.98), smoothstep(0.02, 0.30, l));
	vec3 g = mix(pale, grey, cold);
	// where it holds and where it does not: by the metre, by the hand, worse at the foot and wherever anybody goes by
	float keep = smoothstep(0.20, 0.72, vn(m * 0.42 + 17.0) * 0.55 + vn(m * 1.25 + 31.0) * 0.45);
	keep *= smoothstep(0.10, 1.35, wp.y + 0.55 * (vn(vec2(s * 0.8, 2.0)) - 0.5));
	keep *= mix(1.0, 0.72, smoothstep(high - 0.9, high, wp.y));
	float flake = smoothstep(0.47, 0.60, vn(m * 7.3 + 5.0) * 0.6 + vn(m * 23.0) * 0.4 + 0.34 * (keep - 0.62));
	float k = ghost * (0.30 + 0.70 * keep) * mix(0.35, 1.0, flake);
	vec3 col = mix(c, g, k);
	col = mix(col, col * vec3(0.60, 0.34, 0.25), line * k * mix(0.55, 0.95, warm) * (0.55 + 0.45 * vn(m * 31.0)));
	float rough = 0.86;
	// behind the bed
	if (ew && n.x > 0.0) {
		float d = s - bed.x;
		float half_w = bed.y - 0.10 * smoothstep(0.7, 0.0, wp.y);      // (its posts stood out over its sides)
		float crest = bed.z + bed.w * max(0.0, 1.0 - pow(abs(d) / (bed.y * 0.72), 2.0));
		float shoulder = bed.z - 0.16 * smoothstep(bed.y - 0.34, bed.y - 0.22, abs(d));
		float top = abs(d) < bed.y * 0.72 ? crest : shoulder;
		float rag = 0.006 * (vn(m * 40.0) - 0.5);
		float in_ = min(half_w - abs(d), top - wp.y) + rag;
		float fresh = smoothstep(0.0, 0.012 + w, in_);
		// dust that went down behind it lies along its edge, and where its head touched the wall there are two dents
		float rim = exp(-abs(in_) * 26.0) * (1.0 - fresh);
		vec3 f = p;
		float fl = lum(f);
		f = mix(vec3(fl), f, 0.92);
		f = mix(f, vec3(fl) * vec3(0.46, 0.62, 0.72), clamp((p.b - p.r) * 2.0, 0.0, 1.0) * 0.55);      // (azurite, two hundred years old)
		// the fine net of cracks that a good ground gets
		float cr = min(abs(vn(m * 34.0) - 0.5), abs(vn(m * 21.0 + 5.0) - 0.5));
		f *= 1.0 - 0.38 * (1.0 - smoothstep(0.0, 0.030, cr)) * smoothstep(0.004, 0.001, w);
		float dent = 0.0;
		for (int e = 0; e < 2; e++) {
			vec2 dd = m - vec2(bed.x + (e == 0 ? -1.0 : 1.0) * (bed.y - 0.22), 1.16);
			dent = max(dent, 1.0 - smoothstep(0.020, 0.038, length(dd * vec2(1.0, 0.7)) + 0.012 * (vn(m * 50.0) - 0.5)));
		}
		f = mix(f, lime * 1.05, dent);
		col = mix(col * (1.0 - 0.35 * rim), f * 1.02, fresh);
		rough = mix(rough, 0.62, fresh);
	}
	// the foot: brooms
	col *= mix(0.74, 1.0, smoothstep(0.02, 0.22, wp.y + 0.05 * (vn(vec2(s * 3.0, 1.0)) - 0.5)));
	ALBEDO = col;
	ROUGHNESS = rough;
	SPECULAR = 0.28;
	vec3 tx = ew ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 N = normalize(n + (tx * nt.x + vec3(0.0, 1.0, 0.0) * -nt.y) * 0.16 + tx * (vn(m * 2.2) - 0.5) * 0.05 + vec3(0.0, 1.0, 0.0) * (vn(m * 2.2 + 30.0) - 0.5) * 0.05);
	NORMAL = normalize((VIEW_MATRIX * vec4(N, 0.0)).xyz);
}
