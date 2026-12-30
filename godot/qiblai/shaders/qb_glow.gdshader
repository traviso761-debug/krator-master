shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// QIBLAI ELECTRIFIED GLASS, WINDOWS & FIRE EMBER:
// Realistic frosted alabaster/amber glass by day; varied warm architectural window occupancy & glow at night.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 day_albedo = vec3(0.16, 0.17, 0.19);
uniform vec3 night_albedo = vec3(-1.0, -1.0, -1.0);
uniform vec3 glow_col = vec3(1.0, 0.68, 0.34);
uniform float day_energy = 0.08;
uniform float night_energy = 3.8;
uniform float night_mix = 0.0;
uniform float tile = 1.0;
uniform float rim = 0.65;
uniform float flick = 0.0;
uniform float vary_world = 0.0;
varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float h31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.333));
	float fr = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.75);
	float fl = 1.0 + flick * (0.08 * sin(TIME * 8.3 + wpos.x * 2.7) + 0.06 * sin(TIME * 5.7 + wpos.z * 2.3));
	float e = mix(day_energy, night_energy, night_mix);
	vec3 gc = glow_col;
	if (vary_world > 0.5) {
		// Authentic lived-in per-window occupancy, interior room parallax, hanging lamp gradient & curtain drapery (`04`, `19`, `24`, `26`, `30`)!
		vec3 cell = floor(wpos / vec3(2.2, 2.2, 2.2));
		float h_occ = h31(cell);
		float h_hue = h31(cell + vec3(19.7, 7.3, 11.1));
		float h_curt = h31(cell + vec3(5.3, 29.1, 3.7));
		// ~26% dark sleeping rooms, ~24% dim oil-lamp amber, ~34% warm gold, ~16% bright hearth/study!
		float occ = h_occ < 0.26 ? 0.015 : (h_occ < 0.50 ? 0.34 : (h_occ < 0.84 ? 0.72 + 0.34 * h_hue : 1.24));
		e *= mix(1.0, occ, night_mix);
		vec3 warm_a = vec3(1.0, 0.44, 0.13);
		vec3 warm_b = vec3(1.0, 0.80, 0.46);
		gc = mix(warm_a, warm_b, h_hue) * (glow_col / max(max(glow_col.r, max(glow_col.g, glow_col.b)), 0.01));
		// Interior depth parallax: darkened upper soffit shadow, warm inner room floor bounce, draped curtain folds & wood sash bar shadow!
		float vy = fract(wpos.y * 0.64);
		float vx = fract((wpos.x + wpos.z) * 0.72);
		float ceiling_sh = smoothstep(0.96, 0.68, vy) * smoothstep(0.02, 0.22, vy);
		float lamp_core = 0.72 + 0.52 * exp(-((vx - 0.5) * (vx - 0.5) * 9.0 + (vy - 0.58) * (vy - 0.58) * 7.0));
		float drape = mix(1.0, 0.36 + 0.64 * smoothstep(0.14, 0.38, abs(vx - 0.5)) * (0.85 + 0.15 * sin(vx * 36.0)), step(0.38, h_curt));
		e *= mix(1.0, (0.42 + 0.58 * ceiling_sh) * lamp_core * drape, night_mix);
	}
	vec3 base_alb = (night_albedo.x >= 0.0) ? mix(day_albedo, night_albedo, night_mix) : day_albedo;
	ALBEDO = mix(base_alb * (0.72 + 0.56 * l), t * 0.38, clamp(e * 0.22, 0.0, 1.0));
	EMISSION = gc * e * fl * mix(rim, 1.0, fr) * mix(0.74, 1.16, l);
	// Crisp reflective architectural leaded glass by day; low specular on interior night panes (`qb.win.in`) killing bulb smear in `21`!
	ROUGHNESS = (night_albedo.x >= 0.0) ? mix(0.32, 0.48, night_mix) : mix(0.14, 0.38, clamp(e * 0.22, 0.0, 1.0));
	SPECULAR = (night_albedo.x >= 0.0) ? 0.08 : mix(0.56, 0.32, night_mix);
}
