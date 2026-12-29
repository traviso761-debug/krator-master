shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE FOUNDERS' STONE (ls_z_chapels.gd): white alabaster that lets some of the light into itself. What burns at its foot goes a hand's breadth up inside it, and what burns in its
// waist goes out into the stone about the hollow; its veins are where the light does not go. Heights are the stone's own (y 0: the floor it stands on)
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.7;
uniform vec3 tint = vec3(1.0);
uniform float calm = 0.45;               // how much of its marking is taken out
uniform vec3 foot = vec3(1.0, 0.60, 0.28);
uniform vec3 heart = vec3(1.0, 0.66, 0.34);
uniform vec2 low = vec2(0.42, 0.50);     // from the foot: how strong, how many metres up
uniform vec3 mid = vec3(0.55, 1.78, 0.34);      // about the hollow: how strong, where, how far to either side
uniform float dusty = 0.0;               // marble dust that nobody has blown off: what faces up is matt and whiter
varying vec3 lp;
varying vec3 ln;
varying float own;

void vertex() {
	lp = VERTEX;
	ln = NORMAL;
	own = fract(dot(MODEL_MATRIX[3].xz, vec2(0.371, 0.713)));
}

void fragment() {
	vec3 w = abs(normalize(ln));
	w = pow(w, vec3(4.0));
	w /= w.x + w.y + w.z;
	vec3 q = lp / tile + own * vec3(3.1, 5.7, 1.9);
	vec3 a = texture(alb, q.zy).rgb * w.x + texture(alb, q.xz).rgb * w.y + texture(alb, q.xy + 0.37).rgb * w.z;
	float l = dot(a, vec3(0.2126, 0.7152, 0.0722));
	float vein = smoothstep(0.30, 0.78, l);
	a = mix(a, vec3(0.80, 0.77, 0.72), calm) * tint;
	float fl = 1.0 + 0.045 * sin(TIME * 5.3 + own * 40.0) + 0.035 * sin(TIME * 8.9 + own * 17.0) + 0.05 * sin(TIME * 1.3 + own * 9.0);
	float thin = pow(clamp(dot(NORMAL, VIEW), 0.0, 1.0), 0.7);      // (one looks into it where it is seen square on)
	float d = (lp.y - mid.y) / mid.z;
	vec3 e = foot * low.x * exp(-max(lp.y - 0.16, 0.0) / low.y) + heart * mid.x * exp(-d * d);
	float up = smoothstep(0.35, 0.85, ln.y) * dusty;
	ALBEDO = mix(a * mix(0.86, 1.0, vein), vec3(0.86, 0.85, 0.83), up);
	EMISSION = e * mix(0.45, 1.0, vein) * mix(0.55, 1.0, thin) * fl;
	ROUGHNESS = mix(clamp(texture(rgh, lp.xy / tile).r * 0.55 + 0.10, 0.12, 0.7), 0.95, up);
	SPECULAR = 0.5;
	RIM = 0.10;
	RIM_TINT = 0.4;
}
