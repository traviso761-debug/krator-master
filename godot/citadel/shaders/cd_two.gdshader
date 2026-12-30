shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// TWO IN THE AFTERNOON OF THE FIRST DAY OF THE YEAR (cd_z_vizier.gd, the court of one tree). An orchard was drawn for this court and never planted; its shadows had been paid
// for, and were painted. The lime is blue. Where the sun would not have reached at that hour there is a second wash of it, darker, up to a line a ruler has drawn; where it would, there are the shadows of
// trees (tools/make_fine.py `orchard`) that do not stand there. Once a year, for a few minutes, everything agrees.
// Lime, as in cd_wall.gdshader. VERTEX is in the axes of whatever zone it is drawn in; the house stands `at` there. UV in metres.
uniform sampler2D pat : filter_linear_mipmap_anisotropic, repeat_enable;      // white: in shadow. 32 x 5.5 m
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.6;
uniform float mean_l = 0.5;
uniform vec3 tint = vec3(0.60, 0.555, 0.46);          // linear: the lime
uniform vec3 shade = vec3(0.385, 0.405, 0.455);       // what is left of it in the painted shade
uniform vec3 at = vec3(0.0);
uniform vec3 to = vec3(-0.5, 0.4399, -0.7459);        // to the sun of that hour
uniform vec4 walls = vec4(-4.6, 7.9, -35.0, 5.4);     // what stands in its way: the west wing (x, how high), the north wall (z, how high)
uniform float from = 36.85;                           // the picture's metre at z 0 of the east wall and x 0 of the south wall
varying vec3 p;
varying vec3 nn;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	p = VERTEX - at;
	nn = NORMAL;
}

void fragment() {
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float c1 = dot(textureLod(alb, uv * 0.117 + 0.31, 3.2).rgb, L) / mean_l - 1.0;
	float c2 = dot(textureLod(alb, uv.yx * 0.041 + 0.67, 3.6).rgb, L) / mean_l - 1.0;
	float slow = clamp(c1 * 2.6 + c2 * 2.2, -0.75, 0.75);
	// what the painter had been told
	float s = 1.0;
	bool east = abs(nn.x) > 0.5;
	float u = east ? p.z + from : from - p.x;
	vec2 q = vec2(u / 32.0, 1.0 - p.y / 5.5);
	vec2 gx = vec2((east ? dFdx(p.z) : -dFdx(p.x)) / 32.0, -dFdx(p.y) / 5.5);
	vec2 gy = vec2((east ? dFdy(p.z) : -dFdy(p.x)) / 32.0, -dFdy(p.y) / 5.5);
	if (dot(nn, to) > 0.05) {
		float tw = (p.x - walls.x) / -to.x, tn = (p.z - walls.z) / -to.z;
		float hw = p.y + to.y * tw - walls.y, hn = p.y + to.y * tn - walls.w;
		float px = length(vec2(fwidth(p.y), fwidth(p.x) + fwidth(p.z)));
		float a = max(0.007 + 0.0016 * tw, px * 0.6), b = max(0.007 + 0.0016 * tn, px * 0.6);
		s = 1.0 - min(smoothstep(-a, a, hw), smoothstep(-b, b, hn));
		s = max(s, textureGrad(pat, q, gx, gy).r * step(p.y, 5.45));
	}
	// ... a thin wash over old lime, laid on with a broad brush: here it has pooled, there it has come away with the coat
	float wash = clamp(0.93 + 0.10 * slow + 0.10 * (l - 1.0), 0.0, 1.0);
	float gone = smoothstep(1.18, 1.66, l + slow * 0.60) * 0.62;
	float low = smoothstep(0.55, 0.0, p.y);
	gone = max(gone, low * smoothstep(0.92, 1.35, l + slow * 0.5) * 0.75);
	s *= wash * (1.0 - gone);
	vec3 c = tint * mix(1.0, clamp(l, 0.40, 1.6), 0.38) * (1.0 + 0.20 * slow);
	c *= mix(vec3(1.0), shade * (0.95 + 0.12 * slow), s);
	// rain, dust, and the damp from the slabs
	float run = dot(textureLod(alb, vec2(uv.x * 0.83 + 0.13, uv.y * 0.052), 1.6).rgb, L) / mean_l;
	float fine = dot(textureLod(alb, vec2(uv.x * 2.9, uv.y * 0.11 + 0.4), 1.0).rgb, L) / mean_l;
	float wet = smoothstep(0.96, 0.66, run * 0.6 + fine * 0.4 + slow * 0.25) * 0.55;
	const vec3 silt = vec3(0.27, 0.215, 0.16);
	c = mix(c, c * silt * 2.4 + silt * 0.045, wet * 0.60);
	c = mix(c, c * vec3(0.66, 0.63, 0.56), low * low * 0.7);
	ALBEDO = c;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = 0.55;
	ROUGHNESS = 0.92;
	SPECULAR = 0.22;
}
