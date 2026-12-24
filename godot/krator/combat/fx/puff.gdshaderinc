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
varying float v_wall;     // kind 4: INSTANCE_CUSTOM.w, 1 for a wildfire wall's tongues (they merge into one sheet)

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
	v_wall = INSTANCE_CUSTOM.w;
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
	} else if (kind == 4) {
		// a wildfire's licks (krator/fire/kfire_fx.gd): three narrow tongues side by side on the quad, each its own height
		// and sway, hard-edged and torn, hottest at the root; drawn mixed, so they stay orange against a bright sky (one
		// soft additive ellipse the size of the quad read as a pale pink column, crater camp 2026-12-16)
		float h = 1.0 - UV.y;
		float x = UV.x * 3.0;
		float lane0 = floor(x);
		float nn = fbm(vec2(UV.x * 4.0 + v_seed * 5.0, h * 3.0 - TIME * 3.0));
		// (rotated, so value noise's square grid does not show as steps in the torn tips)
		float tear = fbm(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * vec2(UV.x * 9.0 + v_seed * 13.0, h * 7.0 - TIME * 5.5));
		// the root: a ragged soft base, never a line along the ground: its edge wanders along the quad and with time
		float rb = 0.02 + 0.16 * fbm(vec2(UV.x * 5.0 + v_seed * 11.0, TIME * 0.7));
		float root = smoothstep(rb, rb + 0.14, h + (nn - 0.5) * 0.1);
		// a wall's licks are wider than their lanes: each pixel takes the strongest of its own lane's and its neighbours'
		int reach = v_wall > 0.5 ? 1 : 0;
		alpha = 0.0;
		col = vec3(0.0);
		float wsum = 0.0;
		for (int k = -reach; k <= reach; k++) {
			float lane = lane0 + float(k);
			if (lane < 0.0 || lane > 2.0) {
				continue;
			}
			float fx = (x - lane - 0.5) * 2.0;
			float ls = h21(vec2(lane + 0.5, v_seed * 31.0 + 0.5));
			float top = (mix(0.4, 0.75, v_wall) + mix(0.6, 0.25, v_wall) * ls) * (0.75 + 0.25 * sin(a * 6.28318 + ls * 6.0));
			float sway = (vnoise(vec2(lane * 3.1 + v_seed * 9.0, h * 2.0 - TIME * 1.7)) - 0.5) * 1.1 * h;
			// the lick's width up its height: full at the root, a slight belly, thinning to nothing at its top
			float t = clamp(h / max(top, 0.05), 0.0, 1.0);
			float hw = mix(0.62, 1.0, v_wall) * pow(1.0 - t, 0.6) * (0.7 + 0.3 * smoothstep(0.0, 0.3, t));
			// torn: the coarse noise bends the edge, the fine one breaks the upper half into tongues and wisps
			float edge = hw - abs(fx - sway) - (nn - 0.5) * (0.4 + 0.9 * t);
			// (nothing above the tongue's top: the edge noise would otherwise leave fragments floating over it)
			// each lick starts at its own height above the quad's foot
			float lb = 0.1 * h21(vec2(lane + 7.5, v_seed * 17.0));
			float body = smoothstep(0.0, 0.1, edge) * root * smoothstep(lb, lb + 0.1, h) * smoothstep(1.12, 0.95, h / max(top, 0.05));
			body *= smoothstep(t * 0.75 - 0.12, t * 0.75 + 0.12, tear + 0.2);
			// the core: hotter where the tongue is thick and low; streaks rise through it so it is not one flat colour
			float core = smoothstep(0.25, 0.75, edge / max(hw, 0.05)) * (1.0 - t);
			float streak = fbm(vec2(fx * 2.0 + lane * 7.0 + v_seed * 3.0, h * 5.0 - TIME * 4.0));
			float heat = clamp(t * 0.85 + (1.0 - clamp(edge * 3.0, 0.0, 1.0)) * 0.3 - core * 0.35 + (streak - 0.5) * 0.3, 0.0, 1.0);
			// the cool red tips thin out: a flame's top is translucent
			float al = body * (1.0 - 0.75 * smoothstep(0.45, 1.0, heat));
			// (colours blended by strength, not taken from the strongest: a hard switch showed as steps)
			col += ramp(heat) * energy * (1.0 + 0.6 * (1.0 - t)) * (0.75 + 0.5 * streak) * al;
			wsum += al;
			alpha = max(alpha, al);
		}
		// never a straight cut at the quad's sides or top
		col /= max(wsum, 0.0001);
		// (the fades are bent by noise and wide, so no straight line shows where two quads overlap)
		float ux = UV.x + (nn - 0.5) * 0.22;
		alpha *= smoothstep(0.0, 0.2, ux) * smoothstep(1.0, 0.8, ux) * smoothstep(1.0, 0.75, h + (tear - 0.5) * 0.25) * strength;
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
