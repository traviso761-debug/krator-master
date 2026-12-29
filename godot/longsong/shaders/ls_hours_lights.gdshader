shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE ROOF OF THE HALL OF HOURS (ls_z_hours.gd) IS NUMBER 24: as many rounds of oiled paper, one inside the other, as a day has hours. By day the day stands behind all of them. After
// dark somebody goes up behind it with a taper, and lights one more whenever it strikes.
// UV.x: which round (its whole part) and how far across the pane; UV.y: from its corner (0) to the beam the next round lies on (1). Drawn flat, looking down.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float lit = 10.0;                                   // how many rounds have a flame behind them, and how much of the next
uniform float day = 1.0;
uniform float sun_k = 1.0;                                  // is the sun on the roof
uniform vec3 mid = vec3(0.0, 76.0, 129.0);
uniform vec3 to_sun = vec3(0.0, 0.5, -0.86);
uniform vec3 sky = vec3(0.74, 0.86, 1.0);
uniform vec3 sun_c = vec3(1.0, 0.86, 0.62);
uniform vec3 flame = vec3(1.0, 0.50, 0.17);
uniform float e_day = 0.95;
uniform float e_lamp = 1.35;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void fragment() {
	float k = floor(UV.x + 1e-4);
	vec2 u = vec2(UV.x - k, UV.y);
	vec2 d = wp.xz - mid.xz;
	float pane = floor(atan(d.y, d.x) / 0.7853982 + 8.0 + 0.25 * mod(k, 2.0));
	float own = h1(vec2(k + 3.0, pane));
	vec3 t = texture(alb, wp.xz * 1.1 + own * 7.0).rgb;
	float l = clamp(dot(t, vec3(0.3333)) * 1.5, 0.0, 1.3);
	// the paper is not all of one making, and two sheets lie over each other where they are pasted
	float seam = 1.0 - 0.30 * (1.0 - smoothstep(0.0, 0.035, abs(fract(u.y * 2.0 + own * 0.3) - 0.5) - 0.02)) * step(k, 9.0);
	float skin = mix(0.80, 1.08, own) * mix(0.72, 1.10, l) * seam;
	// the day: more of it on the side the sun is on
	float side = 0.5 + 0.5 * dot(normalize(d + vec2(1e-4)), normalize(to_sun.xz + vec2(1e-4)));
	vec3 g = (sky * 0.62 + sun_c * sun_k * (0.18 + 0.85 * side * side)) * e_day * day;
	// a flame, behind the middle of it
	float on = clamp(lit - k, 0.0, 1.0);
	float f = 1.0 + 0.05 * sin(TIME * (6.0 + own * 5.0) + own * 40.0) + 0.04 * sin(TIME * 3.1 + own * 17.0);
	vec2 q = (u - vec2(0.5, 0.60)) * vec2(1.0, 1.25);
	g += flame * e_lamp * on * f * mix(0.24, 1.25, exp(-dot(q, q) * 7.0)) * (1.0 - 0.72 * day);
	ALBEDO = vec3(0.50, 0.41, 0.27) * (0.5 + 0.5 * l);
	EMISSION = g * skin;
	ROUGHNESS = 0.75;
	SPECULAR = 0.25;
}
