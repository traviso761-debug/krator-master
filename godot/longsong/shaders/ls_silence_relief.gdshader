shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE CRATER, SAWN OUT OF BOARDS (the Map Room): one board to every height, walnut under the seas and pale lime wood on the summits, each laid across the one below it.
// Its edges are cut, and darker; whatever stands low by the water has the water's light on it. World metres; `foot`: the table's top.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.4);
uniform float foot = 58.56;
uniform float ply = 0.026;
uniform float sea = 58.69;
uniform float top = 0.95;               // how high the highest is, over the foot
uniform vec3 glow = vec3(0.10, 0.62, 0.66);
instance uniform float dim = 1.0;
varying vec3 wp;
varying vec3 wn;

float h1(float n) { return fract(sin(n * 12.9898) * 43758.5453); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
	bool flat_ = wn.y > 0.5;
	float lay = floor((wp.y - foot) / ply + (flat_ ? -0.5 : 0.0) + 0.02);
	float a = mod(lay, 2.0) * 1.5707963 + (h1(lay) - 0.5) * 0.5;
	vec2 p = flat_ ? mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * wp.xz : vec2(wp.x + wp.z, wp.y * 6.0);
	vec2 uv = p * vec2(0.62, 0.62) + vec2(h1(lay + 3.0), h1(lay + 7.0)) * 5.0;
	vec3 t = texture(alb, uv).rgb / mean_c;
	float l = clamp(dot(t, vec3(0.2126, 0.7152, 0.0722)) * 0.5, 0.0, 1.2);
	float y = clamp((lay * ply) / top, 0.0, 1.0);
	vec3 c = mix(vec3(0.075, 0.040, 0.022), vec3(0.245, 0.128, 0.062), smoothstep(0.02, 0.26, y));
	c = mix(c, vec3(0.480, 0.300, 0.160), smoothstep(0.22, 0.55, y));
	c = mix(c, vec3(0.760, 0.640, 0.470), smoothstep(0.50, 0.95, y));
	c *= mix(0.62, 1.24, l) * (0.90 + 0.20 * h1(lay + 11.0));
	float up = max(wp.y - sea, 0.0);
	if (!flat_) {
		c *= 0.60;
		EMISSION = glow * dim * 0.30 * exp(-up / 0.034);
	} else {
		EMISSION = glow * dim * 0.035 * exp(-up / 0.040);
	}
	ALBEDO = c;
	ROUGHNESS = mix(0.62, 0.42, y);
	SPECULAR = 0.32;
}
