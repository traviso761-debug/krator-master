shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FLOOR OF THE HALL OF HOURS (ls_z_hours.gd): boards that run round the middle as the beams do overhead. UV in metres, x along the board, y across it. In them one track, `ring`,
// trodden by everybody who has ever gone round with the slow lamp: there the wax is off, the soft of the wood is gone and its knots stand up. `worn`: the ways to it from the doors,
// a line of points in the world: x, z, how deep (less than 0: as deep, and the line ends here), half its width.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.4);
uniform vec4 ring = vec4(0.0, 129.0, 2.9, 0.42);      // (its middle in the world, how far out, half its width)
uniform vec4 worn[24];
uniform int worn_n = 0;
uniform vec3 stain = vec3(0.165, 0.098, 0.057);
uniform vec3 bare = vec3(0.370, 0.285, 0.195);
uniform float bw = 0.235;
uniform float tile = 1.7;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

float deep(vec2 m) {
	float r = length(m - ring.xy);
	float k = 1.0 - smoothstep(0.25, 1.0, abs(r - ring.z) / ring.w);
	for (int i = 0; i < worn_n - 1; i++) {
		if (worn[i].z < 0.0) { continue; }
		vec2 a = worn[i].xy;
		vec2 d = worn[i + 1].xy - a;
		float t = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		float w = mix(worn[i].w, worn[i + 1].w, t);
		float q = clamp(1.0 - length(m - a - d * t) / w, 0.0, 1.0);
		q = q * q * (3.0 - 2.0 * q) * mix(abs(worn[i].z), abs(worn[i + 1].z), t);
		k = k + q - k * q;
	}
	return k;
}

void fragment() {
	float j = floor(UV.y / bw);
	float along = UV.x + h1(vec2(j, 3.0)) * 7.0;
	float len = 2.6 + 1.2 * h1(vec2(j, 9.0));
	float e = floor(along / len);
	float own = h1(vec2(j, e));
	float across = UV.y - j * bw;
	vec2 uv = vec2(across, along) / tile + vec2(own * 5.3, own * 3.1);
	vec2 dx = vec2(dFdx(UV.y), dFdx(UV.x)) / tile;
	vec2 dy = vec2(dFdy(UV.y), dFdy(UV.x)) / tile;
	vec3 a = textureGrad(alb, uv, dx, dy).rgb / mean_c;
	float l = dot(a, vec3(0.3333));
	float px = fwidth(UV.y) + 1e-5;
	float py = fwidth(UV.x) + 1e-5;
	float d = deep(wp.xz);
	float rag = (vn(wp.xz * 2.3) - 0.5) * 0.35 + (vn(vec2(along * 3.0, across * 26.0 + j * 5.0)) - 0.5) * 0.45;      // (it wears along the grain)
	d = clamp(d + rag * smoothstep(0.0, 0.3, d) * (1.0 - 0.5 * d), 0.0, 1.0);
	float knot = 1.0 - smoothstep(0.45, 0.80, l);                                                                      // (a knot stays as it was)
	vec3 c = stain * mix(vec3(l), a, 0.55) * mix(0.74, 1.22, own);
	c = mix(c, bare * mix(vec3(l), a, 0.35) * mix(0.90, 1.08, own), d * mix(0.92, 0.30, knot));
	float gap = min(across, bw - across);
	float ends = min(fract(along / len), 1.0 - fract(along / len)) * len;
	float seam = max((1.0 - smoothstep(0.0016, 0.0016 + px, gap)) * clamp(0.0045 / px, 0.0, 1.0), (1.0 - smoothstep(0.0016, 0.0016 + py, ends)) * clamp(0.0045 / py, 0.0, 1.0));
	// two pegs at either end of a board
	vec2 pg = vec2(ends - 0.055, abs(across - bw * 0.5) - bw * 0.27);
	float peg = 1.0 - smoothstep(0.0095, 0.0095 + max(px, py), length(pg));
	c = mix(c, c * 0.55 + vec3(0.02, 0.012, 0.007), peg * 0.7);
	c *= 1.0 - 0.80 * seam;
	ALBEDO = c;
	vec3 n = textureGrad(nrm, uv, dx, dy).xyz;
	n.xy = (n.yx - 0.5) * vec2(1.0, -1.0) * mix(0.30, 1.35, d) + 0.5;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.0;
	float r = textureGrad(rgh, uv, dx, dy).r;
	ROUGHNESS = clamp(mix(0.24 + 0.30 * r, 0.62 + 0.25 * r, d) + 0.3 * seam, 0.05, 1.0);
	SPECULAR = mix(0.48, 0.30, d);
	AO = 1.0 - 0.5 * seam;
}
