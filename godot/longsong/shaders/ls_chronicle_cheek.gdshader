shader_type spatial;
render_mode cull_back;
// THE CHEEK OF THE REEL (the Chronicle Hall): wood that was covered by the paper wound against it, and came to the air as the paper went. At the rim it is as dark as the
// beams; every hundred years there is a ring; and near the axle, where there was still paper until lately, it is as pale as on the day it was turned.
// UV: metres along a radius (y: from the rim inward, negative: sanctum/sn_kit.gd, `lathe` of a flat ring that begins at `R`).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 mean_c = vec3(0.4);
uniform float R = 1.45;
uniform float full = 1.30;           // what it held when it was full
uniform float core = 0.10;
uniform vec3 pale = vec3(0.66, 0.50, 0.32);
uniform vec3 dark = vec3(0.070, 0.036, 0.022);
varying vec3 lp;

void vertex() {
	lp = VERTEX;
}

void fragment() {
	float r = R + UV.y;
	// (so many years ago was the paper as thick as this: a roll loses the same area every year)
	float gone = clamp((full * full - r * r) / (full * full - core * core), 0.0, 1.0);
	float cent = gone * 8.0;
	float step_ = floor(cent) / 8.0 + 0.035 * fract(cent);
	vec3 t = texture(alb, lp.yz / 1.5 + 0.2).rgb / mean_c;
	float l = clamp(dot(t, vec3(0.3333)), 0.3, 1.9);
	vec3 c = mix(dark, pale, pow(step_, 1.35)) * mix(1.0, l, 0.7);
	float w = fwidth(cent) + 1e-5;
	float e = min(fract(cent), 1.0 - fract(cent)) / w;
	c *= 1.0 - 0.45 * (1.0 - smoothstep(0.4, 1.4, e)) * step(0.02, gone) * step(gone, 0.99);
	ALBEDO = c;
	ROUGHNESS = clamp(texture(rgh, lp.yz / 1.5 + 0.2).r * mix(0.55, 0.95, step_) + 0.05, 0.2, 1.0);
	SPECULAR = 0.35;
}
