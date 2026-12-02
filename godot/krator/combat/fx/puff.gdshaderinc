// A fight's particles (krator/combat/kcombat_fx.gd): one camera-facing puff per CPUParticles3D particle, shaped and
// coloured by its own age (INSTANCE_CUSTOM.y, 0 born .. 1 dead, as CPUParticles3D writes it) instead of vertex colour.
// (A mixed particle drawn by vertex colour came out as one opaque black disc on Forward+; this keeps every value ours.)
//   kind 0 flame   a tongue: hot white-yellow at birth, orange, red, gone; narrower at the top, torn by noise
//   kind 1 smoke   a billow: grows, thins, its edge broken by noise; lit a little from above
//   kind 2 spark   a hard bright point that cools
//   kind 3 mote    a soft glowing dot (frost, poison, radiation, a phase's shimmer)
uniform int kind = 0;
uniform vec4 c_birth : source_color = vec4(1.0, 0.95, 0.7, 1.0);
uniform vec4 c_mid : source_color = vec4(1.0, 0.45, 0.08, 1.0);
uniform vec4 c_death : source_color = vec4(0.5, 0.06, 0.02, 1.0);
uniform float strength = 1.0;     // the effect's level (kcombat_fx sets it per body)
uniform float energy = 1.6;       // how far past 1 the hot colours go (they read as light)

varying float v_life;
varying float v_seed;

void vertex() {
	// as BaseMaterial3D's BILLBOARD_PARTICLES writes it: face the camera, keep the particle's spin and scale
	mat4 mw = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	mw = mw * mat4(vec4(cos(INSTANCE_CUSTOM.x), -sin(INSTANCE_CUSTOM.x), 0.0, 0.0), vec4(sin(INSTANCE_CUSTOM.x), cos(INSTANCE_CUSTOM.x), 0.0, 0.0),
		vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * mw;
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
		vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
	v_life = clamp(INSTANCE_CUSTOM.y, 0.0, 1.0);
	v_seed = fract(float(INSTANCE_ID) * 0.6180339 + INSTANCE_CUSTOM.z);
}

float h21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
	return 0.55 * vnoise(p) + 0.28 * vnoise(p * 2.1 + 3.7) + 0.17 * vnoise(p * 4.3 - 1.9);
}

vec3 ramp(float a) {
	return a < 0.5 ? mix(c_birth.rgb, c_mid.rgb, a * 2.0) : mix(c_mid.rgb, c_death.rgb, a * 2.0 - 2.0 * 0.5);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float a = v_life;
	vec2 np = UV * 3.0 + vec2(v_seed * 17.0, v_seed * 7.0 - TIME * (kind == 0 ? 2.2 : 0.35));
	float n = fbm(np);
	vec3 col;
	float alpha;
	if (kind == 0) {
		// a tongue: wider at the root, pinched toward the tip, torn more as it ages
		float w = mix(1.0, 0.35, clamp(q.y * 0.5 + 0.5, 0.0, 1.0));
		float d = length(vec2(q.x / max(w, 0.05), q.y));
		float body = smoothstep(1.0, 0.25, d + (n - 0.5) * (0.6 + a));
		// hottest in the tongue's heart, cooler at its torn edge
		float core = smoothstep(0.9, 0.1, d);
		col = ramp(clamp(a + (1.0 - core) * 0.35, 0.0, 1.0)) * energy * (0.7 + 0.6 * core);
		alpha = body * (1.0 - a * a) * strength * 0.85;
	} else if (kind == 1) {
		float d = length(q);
		float body = smoothstep(1.0, 0.15, d + (n - 0.5) * 0.7);
		float lit = 0.75 + 0.35 * (0.5 - q.y * 0.5);   // a little lighter on top
		col = mix(c_birth.rgb, c_death.rgb, a) * lit;
		alpha = body * c_mid.a * smoothstep(0.0, 0.12, a) * (1.0 - a) * strength;
	} else if (kind == 2) {
		float d = length(q);
		col = ramp(a) * energy * 1.5;
		alpha = smoothstep(1.0, 0.0, d) * (1.0 - a) * strength;
	} else {
		float d = length(q);
		col = mix(c_birth.rgb, c_mid.rgb, a) * energy;
		alpha = smoothstep(1.0, 0.0, d) * (0.6 + 0.4 * n) * sin(a * 3.14159) * strength;
	}
	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 1.0);
}
