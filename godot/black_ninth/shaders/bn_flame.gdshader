// A FLAME: a card that turns to whoever looks at it, and on it a fire that has an inside: red and thin at its edges and its tips, yellow where it is thick, and hardly
// there at the wick. The same shader burns on a butter lamp (wild 0: a drop that leans and gutters) and in a basket (wild 1: tongues that tear off).
// It adds its light to what is behind it, so it has no outline; nothing of it is thrown into the shadow maps.
shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, depth_draw_never, shadows_disabled;

// (light, not paint: what is hot is ten times as strong as its edge. With all of it about 1 the picture's tone curve made parchment of it)
uniform vec3 core = vec3(1.9, 1.18, 0.40);
uniform vec3 mid = vec3(0.80, 0.24, 0.018);
uniform vec3 edge = vec3(0.24, 0.022, 0.001);
uniform float energy = 1.0;
uniform float wild : hint_range(0.0, 1.0) = 0.0;
uniform float tongues = 1.0;      // how many across it: of a broad fire
uniform float speed = 1.0;
varying float ph;

void vertex() {
	ph = float(INSTANCE_ID) * 1.6180339 + dot(MODEL_MATRIX[3].xyz, vec3(0.37, 0.11, 0.53));
	// upright in the world and turned to the eye; seen from high above it leans back a little, or it would be a line
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 o = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 to = normalize(-o);
	up = normalize(up + 0.45 * normalize(up - to * dot(up, to) + vec3(0.0, 1e-4, 0.0)));
	vec3 right = normalize(cross(up, to));
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	POSITION = PROJECTION_MATRIX * vec4(o + right * VERTEX.x * sx + up * VERTEX.y * sy, 1.0);
}

float h2(ivec2 p) {
	uint h = uint(p.x * 73856093) ^ uint(p.y * 19349663);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777215.0;
}

float vn(vec2 p) {
	ivec2 i = ivec2(floor(p));
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h2(i), h2(i + ivec2(1, 0)), f.x), mix(h2(i + ivec2(0, 1)), h2(i + ivec2(1, 1)), f.x), f.y) - 0.5;
}

void fragment() {
	float y = clamp(1.0 - UV.y, 0.0, 1.0);
	float x = (UV.x - 0.5) * 2.0;
	float t = mod(TIME * speed, 512.0) + ph * 5.0;
	// it leans, all of it, and comes back; the higher the more
	x += (sin(t * 1.9) * 0.6 + sin(t * 4.3 + 1.7) * 0.3 + sin(t * 9.7) * 0.1) * mix(0.16, 0.10, wild) * y * y;
	// what rises in it: large and slow, small and quick
	float n1 = vn(vec2(x * 1.5 * tongues + ph * 3.1, y * 1.9 - t * 1.5));
	float n2 = vn(vec2(x * 3.4 * tongues - ph * 1.7, y * 3.7 - t * 2.9));
	float n3 = vn(vec2(x * 7.6 * tongues + 5.3, y * 7.5 - t * 5.2));
	x += (n1 * 0.55 + n2 * 0.30) * wild * smoothstep(0.05, 0.9, y);
	// a drop: round at its foot, broadest at a fifth of its height, and drawn out to a point
	float w = 1.62 * pow(max(y, 0.0) + 0.004, 0.46) * pow(max(1.0 - y, 0.0), mix(1.05, 0.72, wild)) * mix(0.62, 0.86, wild);
	float r = x / max(w, 0.015);
	float f = 1.0 - r * r - mix(0.10, 0.55, wild) * y * y;
	f += (n1 * 1.5 + n2 * 0.95 + n3 * 0.45) * mix(0.10 * y, 0.25 + 1.15 * y, wild);
	float a = smoothstep(0.0, mix(0.42, 0.55, wild), f) * smoothstep(0.0, mix(0.05, 0.26, wild), y) * (1.0 - smoothstep(0.90, 1.0, y)) * (1.0 - smoothstep(0.86, 1.0, abs(UV.x - 0.5) * 2.0));
	float heat = clamp(f * mix(1.05, 0.95, wild) - 0.30 * y * wild, 0.0, 1.0) * a;
	heat *= mix(1.0, 0.55, smoothstep(0.30, 0.95, y));      // (its tip is only orange)
	vec3 c = mix(edge, mid, smoothstep(0.03, 0.40, heat));
	c = mix(c, core, pow(smoothstep(mix(0.44, 0.34, wild), mix(1.0, 0.92, wild), heat), 1.6));
	// at the wick it is clear, and a little blue
	c = mix(vec3(0.035, 0.055, 0.22), c, smoothstep(0.02, mix(0.24, 0.10, wild), y));
	ALBEDO = c * energy;
	ALPHA = a * mix(0.35, 1.0, smoothstep(0.0, 0.55, heat));
	FOG = vec4(0.0);
}
