shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled, fog_disabled;
// A BLOCK OF LAKE ICE AND SOMETHING IN IT: one of its faces (cd_z_ice.gd `_sawn`: how large it is stands in the whole numbers of its UV, in centimetres). What is behind is seen through it: bent
// where the face is not flat, and most where it turns over at the edges; bluer for the way through; and all run together wherever the ice is milky. The veins are a photograph's (library:
// ice.clear), seen at two depths, so that they slide over each other as one goes by. Along its edges it has sweated and frozen again: rime, torn as the veins run.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D face : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D face_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metres = 1.5;                                   // the picture's width
uniform vec3 through : source_color = vec3(0.86, 0.955, 0.985);      // what a hand's breadth of it leaves of white
uniform vec3 milk : source_color = vec3(0.88, 0.95, 0.98);
uniform float veins = 1.0;
varying flat vec4 who;                                        // how wide, how high; two numbers of its own
varying vec2 p;                                               // metres from the corner at the lower left

float h1(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), u.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), u.x), u.y);
}

void vertex() {
	vec2 s = floor(UV) * 0.01;
	p = vec2(UV.x - floor(UV.x) - 0.001, 0.999 - UV.y + floor(UV.y)) / 0.998 * s;
	vec3 corner = VERTEX - TANGENT * p.x - cross(NORMAL, TANGENT) * p.y;      // (the same at all four)
	vec2 c = floor(vec2(dot(corner, vec3(3.17, 11.3, 3.71)), dot(corner, vec3(3.97, 7.7, -3.13))) + 0.137) + 700.0;
	who = vec4(s, h1(c), h1(c.yx + 41.0));
}

void fragment() {
	vec2 s = who.xy;
	vec3 az = normalize(NORMAL), ax = normalize(TANGENT), ay = cross(az, ax);
	vec2 e2 = max(min(p, s - p), vec2(0.0));
	float e = min(e2.x, e2.y);
	vec2 side = vec2(p.x < s.x * 0.5 ? -1.0 : 1.0, p.y < s.y * 0.5 ? -1.0 : 1.0);
	vec3 V = vec3(dot(VIEW, ax), dot(VIEW, ay), max(0.25, dot(VIEW, az)));
	vec2 slope = V.xy / V.z;
	vec2 way = vec2(who.z > 0.5 ? -1.0 : 1.0, 1.0);
	vec2 shift = who.zw * vec2(7.3, 5.9);
	vec2 gx = dFdx(p) / metres, gy = dFdy(p) / metres;
	vec3 t0 = textureGrad(face, (p - slope * 0.05) / metres * way + shift, gx, gy).rgb;
	vec3 t1 = textureGrad(face, (p - slope * 0.27).yx / metres * 1.2 + shift.yx + 0.37, gx * 1.2, gy * 1.2).rgb;
	float inner = smoothstep(0.02, 0.30, e);
	float v0 = smoothstep(0.10, 0.66, t0.r) * mix(0.90, 0.10 + 0.30 * who.w, inner);
	float v1 = smoothstep(0.16, 0.74, t1.r) * mix(0.70, 0.08 + 0.26 * who.z, inner);
	float rime = 1.0 - smoothstep(0.003, 0.016 + 0.090 * smoothstep(0.04, 0.60, t0.r) + 0.012 * vn(p * 60.0), e);
	float m = clamp(1.0 - (1.0 - v0 * veins) * (1.0 - v1 * veins * 0.8), 0.0, 1.0);
	// how the face lies: turned over at its edges, uneven as whatever has begun to melt
	vec2 over = side * pow(clamp(1.0 - e2 / 0.045, vec2(0.0), vec2(1.0)), vec2(2.0));
	vec2 wave = vec2(vn(p * vec2(4.1, 1.7) + who.z * 40.0), vn(p * vec2(3.3, 2.1) + who.w * 40.0 + 9.0)) - 0.5;
	vec2 nm = textureGrad(face_n, p / metres * way + shift, gx, gy).xy * 2.0 - 1.0;
	vec2 b = over * 0.95 + wave * 0.42 + nm * vec2(way.x, 1.0) * 0.16;
	float d = max(0.35, -VERTEX.z);
	vec3 dv = -(ax * b.x + ay * b.y) * 0.085;                  // (a third of a metre of it, and a ray turned by a quarter of the slope)
	vec2 f = abs(vec2(PROJECTION_MATRIX[0][0], PROJECTION_MATRIX[1][1])) * 0.5 / d;
	vec2 du = clamp(dv.xy * vec2(1.0, -1.0) * f, vec2(-0.06), vec2(0.06));
	float lod = log2(1.0 + (0.0016 + 0.032 * m + 0.050 * rime) * f.y * VIEWPORT_SIZE.y);
	vec3 seen;
	seen.r = textureLod(screen, SCREEN_UV + du * 0.90, lod).r;
	seen.g = textureLod(screen, SCREEN_UV + du, lod).g;
	seen.b = textureLod(screen, SCREEN_UV + du * 1.10, lod).b;
	vec3 spread = textureLod(screen, SCREEN_UV + du * 0.5, min(lod + 2.6, 7.0)).rgb;      // (the light that comes through milk is all of what is behind it at once)
	seen *= pow(through, vec3(min(6.0, 3.4 / V.z)));
	float w = clamp(m * 0.80 + rime * 0.92, 0.0, 0.97);
	EMISSION = mix(seen, spread * milk * mix(1.02, 1.30, rime), w);
	ALBEDO = milk * clamp(0.10 * m + 0.62 * rime, 0.0, 1.0);
	ROUGHNESS = mix(0.07, 0.62, clamp(rime + 0.25 * m, 0.0, 1.0));
	SPECULAR = 0.34;
	NORMAL = normalize(az + (ax * b.x + ay * b.y) * 0.8);
	ALPHA = 1.0;
}
