shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// SOMEBODY: a robe that hangs, breathes, bows and walks, and what is worn on it. One mesh a dress; the figures of a crowd differ by
// INSTANCE_CUSTOM (x: how much one walks, y: where in the stride, radians, z: how deep the bow, w: 1 sat, -1 knelt) and by COLOR,
// whose alpha is the mesh's own: what the folds keep from the light.
// CUSTOM0 / CUSTOM2 the place and the normal of the same thread on one who sits, CUSTOM1 / CUSTOM3 on one who kneels. A mesh or an
// instance without them stands still, which is what a figure does that is only built (sn_parts.gd folk()).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 0.5;
uniform vec3 tint = vec3(1.0);
uniform float fuzz = 0.5;
uniform float sat = 0.4;
uniform float hem = 0.012;
uniform float metal = 0.0;
uniform float rough = 0.9;
uniform float depth = 0.18;
varying vec4 tone;

vec2 turn(vec2 q, float a) {
	float c = cos(a);
	float s = sin(a);
	return vec2(c * q.x - s * q.y, s * q.x + c * q.y);
}

void vertex() {
	float walk = INSTANCE_CUSTOM.x;
	float stride = INSTANCE_CUSTOM.y;
	float bow = INSTANCE_CUSTOM.z;
	float sit = max(INSTANCE_CUSTOM.w, 0.0);
	float kneel = max(-INSTANCE_CUSTOM.w, 0.0);
	vec3 o = MODEL_MATRIX[3].xyz;
	float ph = o.x * 1.7 + o.z * 2.3;
	if (walk > 0.001) {
		ph = 0.0;
	}
	float h0 = VERTEX.y;
	float x0 = VERTEX.x;
	vec3 v = VERTEX;
	vec3 n = NORMAL;
	if (sit > 0.0) {
		// down and back onto the seat: the knees go first, the back after them
		float k = smoothstep(0.0, 1.0, clamp(sit * 1.25 - 0.25 * smoothstep(0.2, 1.4, h0), 0.0, 1.0));
		v = mix(v, CUSTOM0.xyz, k);
		n = mix(n, CUSTOM2.xyz, k);
	}
	if (kneel > 0.0) {
		float k = smoothstep(0.0, 1.0, kneel);
		v = mix(v, CUSTOM1.xyz, k);
		n = mix(n, CUSTOM3.xyz, k);
	}
	// the walk: a knee pushes the front of the robe, the other leg lets it fall back; the shoulders answer the hips
	float low = smoothstep(0.98, 0.05, h0) * walk;
	float side = clamp(x0 / 0.17, -1.0, 1.0);
	float leg = sin(stride) * side;
	v.z += low * (leg * 0.155 - 0.035);
	v.y += low * 0.030 * max(0.0, leg) * smoothstep(-0.1, 0.25, v.z);
	v.x *= 1.0 - 0.10 * low * (1.0 - abs(sin(stride)));
	float tw = walk * 0.075 * sin(stride) * smoothstep(0.85, 1.25, h0);
	v.zx = turn(v.zx, -tw);
	n.zx = turn(n.zx, -tw);
	v.x += walk * 0.014 * cos(stride);
	v.y += walk * (0.016 * abs(cos(stride)) - 0.012);
	// the bow: the back from the hips, the neck after it
	float hip = mix(mix(0.95, 0.54, sit), 0.24, kneel);
	float lean = bow * 0.62 * smoothstep(hip - 0.04, hip + 0.40, v.y) + walk * 0.045 * smoothstep(0.2, 1.4, h0);
	vec2 q = turn(vec2(v.y - hip, v.z), lean);
	v.y = hip + q.x;
	v.z = q.y;
	n.yz = turn(n.yz, lean);
	// it hangs, and there is somebody breathing in it
	float hang = clamp(1.0 - h0, 0.0, 1.0);
	v.xz += vec2(sin(TIME * 0.9 + ph + VERTEX.z * 5.0), cos(TIME * 0.7 + ph * 1.3 + x0 * 5.0)) * hem * hang * hang * (1.0 + walk);
	v.xz += vec2(sin(TIME * 0.33 + ph), cos(TIME * 0.27 + ph)) * 0.006 * h0 * (1.0 - walk);
	v.z += 0.004 * sin(TIME * 1.35 + ph) * smoothstep(1.05, 1.3, h0) * smoothstep(1.5, 1.35, h0);
	VERTEX = v;
	NORMAL = normalize(n);
	tone = COLOR;
}

void fragment() {
	vec3 t = texture(alb, UV / tile).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722));
	float lit = FRONT_FACING ? tone.a : 0.12;
	ALBEDO = mix(vec3(l), t, sat) * tint * tone.rgb * mix(0.30, 1.0, lit);
	AO = lit;
	AO_LIGHT_AFFECT = 0.35;
	NORMAL_MAP = texture(nrm, UV / tile).rgb;
	NORMAL_MAP_DEPTH = depth;
	METALLIC = metal;
	ROUGHNESS = rough;
	SPECULAR = mix(0.2, 0.5, step(rough, 0.5));
	RIM = fuzz;
	RIM_TINT = 0.6;
}
