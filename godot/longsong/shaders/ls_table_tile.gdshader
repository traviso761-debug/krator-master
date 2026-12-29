shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A VAULT OF THIN TILE (ls_z_table.gd): the webs of the Refectory are three skins of it, a hand thick, and what one sees is the undermost: tiles twice as long as
// broad, laid herringbone, each pressed up by a palm and held there until it held itself. So no two lie quite in one plane, and a low sun shows it.
// UV in metres (sanctum/sn_kit.gd). The pattern is worked out here: its joints stay as thin as they are at an arm's length, and from across the hall they go into its mean.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;       // the skin of one tile
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float b = 0.15;                    // a tile's short side
uniform float turn = 0.7853982;
uniform float tile = 1.3;
uniform float mean_l = 0.30;
uniform vec3 pale = vec3(0.723, 0.491, 0.262);
uniform vec3 deep = vec3(0.552, 0.287, 0.112);
uniform vec3 burnt = vec3(0.262, 0.112, 0.045);
uniform vec3 joint = vec3(0.745, 0.617, 0.413);
uniform float jw = 0.011;
uniform float lift = 0.030;                // how far out of true a tile may lie
uniform float smoke = 0.35;
uniform vec4 soot = vec4(0.0, 1.0, 0.0, 0.0);      // over a fire: from this height in the world to that one it goes black, by so much
varying float wy;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	float cs = cos(turn);
	float sn = sin(turn);
	mat2 rot = mat2(vec2(cs, sn), vec2(-sn, cs));
	vec2 m = rot * UV;
	vec2 dx = dFdx(m);
	vec2 dy = dFdy(m);
	float px = max(max(length(dx), length(dy)), 1e-5);
	vec2 q = m / b;
	vec2 c = floor(q);
	vec2 f = q - c;
	float k = mod(c.x - c.y, 4.0);
	bool lying = k < 1.5;
	float on = lying ? k : (k < 2.5 ? 1.0 : 0.0);
	vec2 l = lying ? vec2(f.x + on, f.y) : vec2(f.y + on, f.x);      // (along it 0..2, across it 0..1)
	vec2 id = lying ? vec2(c.x - on, c.y) : vec2(c.x + 0.5, c.y - on);
	float r1 = h1(id);
	float r2 = h1(id + 17.3);
	float r3 = h1(id * 1.7 + 5.1);
	vec2 e = vec2(1.0 - abs(l.x - 1.0), 0.5 - abs(l.y - 0.5)) * b;
	float d = min(e.x, e.y);
	vec2 dir = e.x < e.y ? vec2(sign(l.x - 1.0), 0.0) : vec2(0.0, sign(l.y - 0.5));
	dir = lying ? dir : dir.yx;
	float hw = jw * 0.5;
	float w = max(hw, px * 0.6);
	float far = smoothstep(b * 0.35, b * 1.6, px);
	float jn = (1.0 - smoothstep(w - px * 0.5, w + px * 0.5 + 0.0015, d)) * (hw / w) * (1.0 - far);
	float cover = 1.0 - (1.0 - jw / b) * (1.0 - 0.5 * jw / b);
	jn = mix(jn, cover, far);
	// one tile's own skin, from a place of its own on the scan
	vec2 s = (l * b + vec2(r1, r2) * 7.0) / tile;
	vec2 gx = (lying ? dx : dx.yx) / tile;
	vec2 gy = (lying ? dy : dy.yx) / tile;
	float g = dot(textureGrad(alb, s, gx, gy).rgb, vec3(0.3333)) / mean_l;
	vec3 t = mix(pale, deep, smoothstep(0.12, 0.88, r1));
	t = mix(t, burnt, smoothstep(0.90, 1.0, r2) * 0.75);
	t *= mix(0.86, 1.12, r3);
	vec3 avg = mix(pale, deep, 0.5) * 0.965;
	t = mix(t, avg, smoothstep(b * 0.5, b * 2.0, px) * 0.8);
	vec3 a = t * mix(1.0, g, 0.55);
	a = mix(a, joint * mix(0.82, 1.0, vn(UV * 9.0)), jn);
	float sm = vn(UV * 0.33) * 0.55 + vn(UV * 1.3 + 7.0) * 0.30 + vn(UV * 5.0) * 0.15;
	a *= 1.0 - smoke * smoothstep(0.42, 0.85, sm);
	a *= 1.0 - soot.z * smoothstep(soot.x, soot.y, wy + (sm - 0.5) * 3.2 + (vn(vec2(UV.x * 2.6, UV.y * 0.22)) - 0.5) * 2.4);
	// how it lies: each a little out of true, its edges rubbed
	float near = 1.0 - smoothstep(0.004, 0.030, px);
	vec2 n = (vec2(r2, r3) - 0.5) * 2.0 * lift * (1.0 - smoothstep(b * 0.3, b * 1.2, px));
	n += dir * smoothstep(hw + 0.009, hw, d) * 0.55 * near * (1.0 - jn);
	vec3 tn = textureGrad(nrm, s, gx, gy).xyz * 2.0 - 1.0;
	n += tn.xy * 0.35 * near * (1.0 - jn);
	n = transpose(rot) * n;
	vec3 N = normalize(NORMAL);
	vec3 p1 = dFdx(VERTEX);
	vec3 p2 = dFdy(VERTEX);
	vec2 u1 = dFdx(UV);
	vec2 u2 = dFdy(UV);
	vec3 c1 = cross(p2, N);
	vec3 c2 = cross(N, p1);
	vec3 T = c1 * u1.x + c2 * u2.x;
	vec3 B = c1 * u1.y + c2 * u2.y;
	float dt = dot(p1, c1);
	float inv = sign(dt) * inversesqrt(max(max(dot(T, T), dot(B, B)), 1e-20));
	NORMAL = normalize(N + (T * n.x + B * n.y) * inv);
	ALBEDO = a;
	ROUGHNESS = mix(clamp(textureGrad(rgh, s, gx, gy).r * 0.55 + mix(0.12, 0.42, r3), 0.28, 0.95), 0.92, jn);
	SPECULAR = 0.42;
}
