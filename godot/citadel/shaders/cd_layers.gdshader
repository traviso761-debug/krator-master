shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE VALLEY OF THE ALPH, BUILT UP OUT OF BOARDS as thick as a finger, each sawn along one level and laid on the one before; every fifth is of a darker wood. The mesh is the
// smooth land; the steps are made here: how wide a board shows is what the slope leaves it, its sawn edge stands upright, and there is a shadow at its foot.
// `stain`: the boards have been tinted like the sheets on the walls, green in the bottom of the valley and brown above, thin enough for the grain; from `snow` upward they are limed.
// The part's own axes, y up. Where the land is cut off the boards show from the side, one line over the other.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.5;
uniform float tile = 0.8;
uniform vec3 tint = vec3(0.40, 0.33, 0.24);
uniform vec3 other = vec3(0.13, 0.088, 0.056);
uniform float board = 0.012;
uniform float edge = 0.0016;           // how much of the slope a sawn edge takes
uniform float rough = 0.56;
uniform float stain = 0.0;
uniform float low = 0.92;              // where the tints begin ...
uniform float snow = 9.0;              // ... and where the lime does
uniform vec3 wash[6];
varying vec3 p;
varying vec3 n;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);
float h1(float q) { q = fract(q * 0.1031); q *= q + 33.33; q *= q + q; return fract(q); }
void vertex() {
	p = VERTEX;
	n = NORMAL;
}
void fragment() {
	vec3 N = normalize(n);
	float k = p.y / board;
	float fw = fwidth(k);
	float i = floor(k);
	float f = fract(k);
	float slope = length(N.xz) / max(N.y, 0.05);
	float run = board / max(slope, 1e-4);                                             // how wide this board shows
	float share = clamp(edge / run, 0.0, 0.7);
	float far = smoothstep(0.5, 1.4, fw);
	float riser = (1.0 - smoothstep(share - fw * 0.5, share + fw * 0.5, f)) * step(1e-4, share);
	float foot = smoothstep(1.0 - clamp(0.006 / run, 0.0, 0.75) - fw * 0.5, 1.0, f);
	float upright = 1.0 - smoothstep(0.25, 0.45, N.y);
	float a = h1(i + 71.0);
	float s = sin((a - 0.5) * 0.5);
	float co = cos((a - 0.5) * 0.5);
	vec2 q = mix(vec2(p.z, p.x), vec2(p.x + p.z, p.y * 0.35), upright);
	vec2 uv = (mat2(vec2(co, s), vec2(-s, co)) * q) / tile + vec2(a * 7.3, h1(i + 13.0) * 5.1);
	float l = dot(textureGrad(alb, uv, dFdx(q) / tile, dFdy(q) / tile).rgb, L) / mean_l;
	float walnut = 1.0 - step(0.5, mod(i, 5.0));
	vec3 one = mix(tint, other, walnut) * mix(0.84, 1.14, h1(i * 1.7 + 5.0)) * mix(1.0, clamp(l, 0.4, 1.6), 0.75);
	vec3 mean = mix(tint, other, 0.2);
	vec3 c = mix(one, mean, far);
	if (stain > 0.0) {
		float q6 = clamp((i * board - low) / (snow - low), 0.0, 1.0) * 5.0;
		vec3 t = mix(wash[int(q6)], wash[min(int(q6) + 1, 5)], smoothstep(0.25, 0.75, fract(q6)));
		float over = step(snow, i * board);
		vec3 lime = vec3(0.60, 0.57, 0.49) * mix(1.0, clamp(l, 0.5, 1.4), 0.35);
		c = mix(c, t * mix(1.0, clamp(l, 0.4, 1.6), 0.55) * mix(0.86, 1.12, h1(i * 1.7 + 5.0)), stain * (1.0 - upright) * (1.0 - 0.5 * riser) * (1.0 - over));
		c = mix(c, lime, over * (1.0 - upright));
	}
	c *= 1.0 - 0.55 * foot * (1.0 - far) * (1.0 - upright);
	c *= 1.0 - 0.30 * riser * (1.0 - far);
	float joint = 1.0 - smoothstep(0.05, 0.05 + 0.10 + fw, min(f, 1.0 - f));
	c *= 1.0 - 0.60 * joint * upright * (1.0 - far);
	vec3 side = normalize(vec3(N.x, 0.0, N.z) + vec3(1e-5, 0.0, 0.0));
	vec3 m = normalize(mix(vec3(0.0, 1.0, 0.0), side, riser));
	m = normalize(mix(m, N, max(far, upright)));
	NORMAL = normalize((VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * m, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = rough + 0.10 * (1.0 - l) * (1.0 - far);
	SPECULAR = 0.35;
	AO = mix(1.0, 1.0 - 0.35 * foot, 1.0 - far);
}
