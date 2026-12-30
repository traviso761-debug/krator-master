shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// LIME WITH A DRAWING SCRATCHED INTO IT (tools/make_graff.py): a coat dark with charcoal or with cobalt (`under`), a white one over it a couple of millimetres thick, and the white cut away again
// in lines while it was wet. From across the Chasm the lines run together into a tone that is a shadow; at arm's length there is nothing there but scratches.
// UV: 0..1 over the whole picture, or in metres (`metres`: it repeats every `size`).
uniform sampler2D pat : filter_linear_mipmap_anisotropic, repeat_enable;      // 1: the white coat is still there
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // lime: its grain, and everything slow
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(2.46, 1.64);
uniform bool metres = false;
uniform vec2 off = vec2(0.0);                  // (metres: where a joint lies)
uniform float tile = 2.6;
uniform float mean_l = 0.5;
uniform vec3 over = vec3(0.60, 0.555, 0.475);  // linear
uniform vec3 under = vec3(0.034, 0.032, 0.033);
uniform float gone = 0.55;                     // how much of the white the frost has had
uniform float bloom = 0.10;                    // how far lime has crept over the black again
uniform float pour = 0.8;                      // rain and dust
uniform vec3 silt = vec3(0.27, 0.215, 0.16);
uniform float hand = 0.0035;                   // how far the hand strays from the ruler, in metres
varying float side;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	side = 1.0 - smoothstep(0.35, 0.8, abs(NORMAL.y));
}

void fragment() {
	vec2 m = metres ? UV + off : UV * size;
	vec2 uv = m / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float c1 = dot(textureLod(alb, uv * 0.117 + 0.31, 3.2).rgb, L) / mean_l - 1.0;
	float c2 = dot(textureLod(alb, uv.yx * 0.041 + 0.67, 3.6).rgb, L) / mean_l - 1.0;
	float slow = clamp(c1 * 2.6 + c2 * 2.2, -0.8, 0.8);
	vec2 stray = vec2(dot(textureLod(alb, uv * 0.61 + 0.2, 4.5).rgb, L), dot(textureLod(alb, uv.yx * 0.57 + 0.7, 4.5).rgb, L)) / mean_l - 1.0;
	vec2 ts = vec2(textureSize(pat, 0));
	vec2 q = (m + stray * hand * 9.0) / size;
	vec2 gx = dFdx(m) / size;
	vec2 gy = dFdy(m) / size;
	float foot = max(length(gx * ts), length(gy * ts));                    // texels to a pixel
	float raw = textureGrad(pat, q, gx, gy).r;
	float w = clamp(foot * 0.5, 0.12, 0.5);                                 // (cut with a nail: sharper than the picture of it)
	float on = mix(smoothstep(0.5 - w, 0.5 + w, raw + 0.10 * (l - 1.0)), raw, smoothstep(0.7, 1.5, foot));
	// what the frost has had: along the lines first, in patches
	float lost = smoothstep(1.16, 1.52, l * (1.0 + 0.10 * raw) + slow * 0.62) * gone;
	on *= 1.0 - lost;
	vec3 lime = over * mix(1.0, clamp(l, 0.45, 1.5), 0.75) * (1.0 + 0.22 * slow);
	vec3 coal = mix(under * (0.75 + 0.5 * l), over * 0.42, bloom * clamp(0.9 + slow * 1.4, 0.0, 2.0) * clamp(l, 0.4, 1.6));
	vec3 c = mix(coal, lime, on);
	float r = mix(0.90, 0.78, on);
	float run = dot(textureLod(alb, vec2(uv.x * 0.83 + 0.13, uv.y * 0.052), 1.6).rgb, L) / mean_l;
	float fine = dot(textureLod(alb, vec2(uv.x * 2.9, uv.y * 0.11 + 0.4), 1.0).rgb, L) / mean_l;
	float wet = smoothstep(0.96, 0.66, run * 0.6 + fine * 0.4 + slow * 0.25) * side * pour;
	c = mix(c, c * silt * 2.4 + silt * 0.045, wet * 0.62);
	// the step at the edge of a scratch
	vec2 e = 1.0 / ts;
	vec2 g = vec2(textureGrad(pat, q + vec2(e.x, 0.0), gx, gy).r - textureGrad(pat, q - vec2(e.x, 0.0), gx, gy).r, textureGrad(pat, q + vec2(0.0, e.y), gx, gy).r - textureGrad(pat, q - vec2(0.0, e.y), gx, gy).r);
	vec3 n = texture(nrm, uv).rgb;
	n.xy = clamp(0.5 + (n.xy - 0.5) * 0.7 + vec2(-g.x, g.y) * 0.17 * (1.0 - smoothstep(0.8, 2.2, foot)), 0.0, 1.0);
	ALBEDO = c;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = r;
	SPECULAR = 0.25;
}
