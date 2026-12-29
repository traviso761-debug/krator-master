shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// WHAT COMES DOWN FROM THE APRICOT (ls_z_debate.gd): each petal lets go somewhere in the crown, turns over and over, goes with whatever air there is, lies a while, and is another.
// INSTANCE_CUSTOM: when it lets go, how long it is on its way, which one it is, and whether it waits for somebody to clap (those hang on until `clap`, seconds of `now`).
uniform vec3 tint = vec3(0.86, 0.74, 0.72);
uniform float now = 0.0;
uniform float clap = -100.0;
uniform float still = 0.0;              // the hours when no air moves
varying float seen;

float h(float x) { return fract(sin(x * 78.233 + 1.7) * 4373.13); }

void vertex() {
	vec4 q = INSTANCE_CUSTOM;
	bool waits = q.a > 0.5;
	float life = 4.2 + 3.0 * q.g;       // down
	float lie = waits ? 5.0 : 9.0;      // and there
	float t;
	if (waits) {
		t = now - clap - q.r * 0.7;
	} else {
		t = mod(now + q.r * (life + lie) * 3.0, (life + lie) * 1.6);
	}
	float n = floor((now + q.r * (life + lie) * 3.0) / ((life + lie) * 1.6)) + q.b * 91.0;
	if (waits) { n = q.b * 57.0; }
	float a = 6.2831853 * h(n);
	float rr = 2.7 * sqrt(h(n + 3.1));
	vec3 from = vec3(cos(a) * rr, 2.3 + 1.9 * h(n + 7.7), sin(a) * rr);
	float u = clamp(t / life, 0.0, 1.0);
	float drift = 1.9 * (1.0 - 0.8 * still) + (waits ? 1.3 : 0.0);
	vec3 to = vec3(from.x + drift * (0.4 + h(n + 1.3)), 0.012, from.z - drift * 0.55 * (h(n + 5.1) - 0.15));
	vec3 c = mix(from, to, u);
	c.y = mix(from.y, 0.012, u * u * 0.35 + u * 0.65);
	float s = 1.0 - smoothstep(0.86, 1.0, u);
	c.x += s * 0.26 * sin(t * 2.3 + n) * u * 2.0;
	c.z += s * 0.22 * sin(t * 1.9 + n * 1.7) * u * 2.0;
	c.y += s * 0.05 * sin(t * 4.6 + n);
	float gone = t < 0.0 || t > life + lie ? 0.0 : smoothstep(0.0, 0.25, t) * (1.0 - smoothstep(life + lie - 0.8, life + lie, t));
	vec3 ax = normalize(vec3(h(n + 2.0) - 0.5, 0.35, h(n + 4.0) - 0.5));
	float an = s * (t * (3.0 + 3.0 * h(n + 9.0)) + n) + (1.0 - s) * n;
	float tip = s * 1.2;
	vec3 v = VERTEX * gone;
	// about its own upright, and rocking while it falls
	v = vec3(v.x * cos(an) - v.z * sin(an), v.y, v.x * sin(an) + v.z * cos(an));
	float rk = tip * sin(t * 3.7 + n);
	v = v * cos(rk) + cross(ax, v) * sin(rk) + ax * dot(ax, v) * (1.0 - cos(rk));
	VERTEX = c + v;
	NORMAL = normalize(vec3(sin(rk) * 0.5, 1.0, 0.2));
	seen = gone;
}

void fragment() {
	if (seen < 0.02) { discard; }
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q * vec2(1.0, 0.84) + vec2(0.0, 0.10 * q.x * q.x));
	if (r > 0.96) { discard; }
	ALBEDO = tint * mix(1.0, 0.82, smoothstep(0.1, 0.9, r)) * (0.9 + 0.1 * q.y);
	ROUGHNESS = 0.75;
	SPECULAR = 0.2;
	BACKLIGHT = tint * 0.35;
}
