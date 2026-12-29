shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// A MOON (ls_z_readers.gd): a disc of frosted glass in the floor of the Garden of Days, seen from under it. Eight bars and two rings of lead; at its rim some of the garden's sand, which
// is swept off and comes back; and now and then whoever rakes up there, of whom one sees the soles, a hem, and what the rake does
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 org = vec3(0.0);
uniform vec3 sky = vec3(0.83, 0.92, 1.0);
uniform float energy = 2.3;
uniform float up = 1.0;                  // how much day there is
uniform vec4 who = vec4(99.0, 99.0, 0.0, 0.0);      // x, z, which way (radians), how far (metres walked)
varying vec3 lp;

const vec2 STEP = vec2(10.0, 6.6);
const float R = 1.25;

float h11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float seg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

float ell(vec2 p, vec2 r) {              // about how far outside an ellipse
	float k = length(p / r);
	return (k - 1.0) * min(r.x, r.y);
}

void vertex() {
	lp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz - org;
}

float raker(vec2 q) {
	vec2 p = q - who.xy;
	if (dot(p, p) > 9.0) {
		return 0.0;
	}
	float s = sin(who.z);
	float c = cos(who.z);
	p = vec2(p.x * c - p.y * s, p.x * s + p.y * c);      // (now +y is the way they go)
	float ph = who.w * PI / 0.52;
	float st = sin(ph);
	float k = 0.0;
	for (float e = -1.0; e < 2.0; e += 2.0) {
		float lift = clamp(cos(ph) * e, 0.0, 1.0);
		vec2 f = p - vec2(0.105 * e, 0.24 * st * e);
		float sole = min(ell(f - vec2(0.0, 0.055), vec2(0.050, 0.075)), ell(f + vec2(0.0, 0.065), vec2(0.036, 0.055)));
		sole = min(sole, seg(f, vec2(0.0, -0.05), vec2(0.0, 0.05)) - 0.030);
		k = max(k, (1.0 - smoothstep(-0.006, 0.010 + lift * 0.05, sole)) * mix(0.86, 0.30, lift));
	}
	k = max(k, (1.0 - smoothstep(-0.20, 0.20, ell(p, vec2(0.33, 0.27)))) * 0.52);       // the hem
	k = max(k, (1.0 - smoothstep(-0.10, 0.42, ell(p - vec2(0.0, 0.10), vec2(0.30, 0.22)))) * 0.34);      // and all that is above it
	vec2 head = vec2(0.08, -1.30 - 0.10 * sin(ph * 0.5));
	float sh = seg(p, vec2(0.16, 0.12), head);
	float far = clamp((p.y - head.y) / 1.4, 0.0, 1.0);
	k = max(k, (1.0 - smoothstep(0.008, 0.026 + far * 0.10, sh)) * mix(0.80, 0.26, far));
	vec2 b = p - head;
	k = max(k, (1.0 - smoothstep(0.012, 0.024, seg(b, vec2(-0.36, 0.0), vec2(0.36, 0.0)))) * 0.84);
	float tooth = abs(fract(b.x / 0.09) - 0.5) * 0.09;
	if (abs(b.x) < 0.37 && b.y < 0.0 && b.y > -0.055) {
		k = max(k, (1.0 - smoothstep(0.010, 0.018, 0.045 - tooth)) * 0.84);
	}
	return k;
}

void fragment() {
	vec2 q = lp.xz;
	vec2 c = clamp(round(q / STEP), vec2(-1.0), vec2(1.0)) * STEP;
	vec2 d = q - c;
	float r = length(d);
	float th = atan(d.y, d.x) / TAU + 0.5;
	float no = c.x * 0.37 + c.y * 1.91;
	float pw = max(length(fwidth(lp)), 1e-4);
	float ray = abs(fract(th * 8.0 + 0.5) - 0.5) / 8.0 * TAU * r;
	float came = min(r > 0.30 ? ray : 9.0, min(abs(r - 0.30), abs(r - 0.82)));
	float lead = (1.0 - smoothstep(0.009, 0.013 + pw, came)) * clamp(1.3 - pw / 0.03, 0.25, 1.0);
	float pane = h11(floor(th * 8.0) + 9.0 * step(0.82, r) + 21.0 * step(0.30, r) + no * 7.0);
	float g = dot(texture(alb, d * 0.55 + no).rgb, vec3(0.333));
	float w = dot(texture(alb, d * 0.17 + no * 2.0).rgb, vec3(0.333));
	// the sand along the rim: a drift on the side the wind leaves it
	float side = 0.5 + 0.5 * cos((th + h11(no + 3.0)) * TAU);
	float line = R - 0.03 - (0.06 + 0.17 * side * side) * (0.55 + 0.9 * (g - 0.3)) - 0.05 * sin(th * 37.0 + no) * side;
	float sand = smoothstep(line - 0.012, line + 0.05, r) * 0.80;
	float who_k = up > 0.05 ? raker(q) : 0.0;
	float day = (mix(0.94, 1.05, pane)) * mix(0.90, 1.12, g) * mix(0.92, 1.08, w) * mix(1.0, 0.74, smoothstep(0.35, 1.25, r));
	vec3 light = sky * energy * up * day;
	light *= mix(vec3(1.0), vec3(0.30, 0.22, 0.13), sand);
	light *= 1.0 - who_k * 0.86;
	light *= 1.0 - lead * 0.93;
	ALBEDO = mix(vec3(0.30, 0.33, 0.34), vec3(0.05), lead) * mix(1.0, 0.6, sand);
	EMISSION = light;
	ROUGHNESS = mix(0.42, 0.7, lead);
	SPECULAR = 0.4;
}
