shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// ONE LONG FEATHER (cd_thrones.gd feather()). UV.x from edge to edge, -1 to 1, and four times over which feather it is; UV.y from the hand to the tip.
uniform vec3 hue : source_color = vec3(0.05, 0.30, 0.16);          // seen from in front
uniform vec3 turn : source_color = vec3(0.06, 0.14, 0.42);         // seen along it
uniform vec3 end_ : source_color = vec3(0.75, 0.70, 0.60);
uniform vec3 shaft : source_color = vec3(0.62, 0.55, 0.42);
uniform float long_ = 18.0;                                        // how often its half breadth goes into its length
uniform float bars = 0.0;                                          // how many dark bars
uniform float tip = 0.0;                                           // how much of it at the end is of the other colour
uniform float gloss = 0.7;
uniform float loose = 0.5;                                         // how far its barbs have let go of one another
float h1(vec2 q) { vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float n1(float x, float k) { float i = floor(x), f = x - i; f = f * f * (3.0 - 2.0 * f); return mix(h1(vec2(i, k)), h1(vec2(i + 1.0, k)), f); }
void fragment() {
	float id = floor((UV.x + 2.0) * 0.25);
	float x = UV.x - 4.0 * id;
	float u = abs(x), v = UV.y;
	float side = sign(x) * 3.0 + id * 7.0 + 11.0;
	float s = v * long_ - u * 1.35;                 // (along a barb it is the same)
	// where barbs have let go of one another
	float open_ = 0.0;
	for (int i = 0; i < 7; i++) {
		float at = (h1(vec2(side, float(i) + 0.5)) * 0.86 + 0.10) * long_;
		float from = 1.0 - loose * (0.35 + 0.65 * h1(vec2(side, float(i) + 7.0)));
		open_ = max(open_, (1.0 - smoothstep(0.0, 1.0, abs(s - at) / max(0.10 * (u - from) / max(1.0 - from, 0.05), 1e-3))) * step(from, u));
	}
	float edge = 0.90 + 0.10 * n1(s * 2.6, side) - 0.05 * n1(s * 11.0, side + 1.0);
	if (open_ > 0.4 || u > edge) { discard; }
	float clump = n1(s * 1.7, side + 2.0) * 0.6 + n1(s * 5.3, side + 3.0) * 0.4;
	float px = fwidth(s);
	float barb = mix(0.5 + 0.5 * sin(s * 60.0), 0.5, smoothstep(0.012, 0.05, px));
	vec3 n = normalize(NORMAL);
	vec3 t = normalize(TANGENT);
	vec3 across = normalize(cross(n, t));
	n = normalize(n + across * ((barb - 0.5) * 0.25 + (clump - 0.5) * 0.55) + t * (clump - 0.5) * 0.30);
	NORMAL = n;
	float f = clamp(abs(dot(n, normalize(VIEW))), 0.0, 1.0);
	vec3 c = mix(turn, hue, smoothstep(0.35, 0.92, f + 0.10 * (h1(vec2(id, 3.0)) - 0.5)));
	c *= 0.45 + 0.95 * clump * (0.75 + 0.5 * barb);
	c *= mix(0.55, 1.0, smoothstep(0.02, 0.30, v));
	if (bars > 0.0) {
		float b = sin(v * bars * 6.2831853 + (h1(vec2(id, 9.0)) - 0.5) * 2.0 + 0.6 * u);
		c = mix(c, end_ * (0.75 + 0.4 * clump), smoothstep(0.35, 0.55, b) * smoothstep(0.05, 0.14, v));
	}
	c = mix(c, end_ * (0.75 + 0.4 * clump), smoothstep(1.0 - tip, 1.0 - tip + 0.02, v + 0.03 * u) * step(0.001, tip));
	float w = 0.055 * (1.10 - v);
	float quill = 1.0 - smoothstep(w, w + 0.02 + fwidth(x), u);
	c = mix(c, shaft, quill * 0.85);
	ALBEDO = c;
	ROUGHNESS = mix(0.60, 0.36, gloss);
	SPECULAR = 0.25 + 0.35 * gloss;
	BACKLIGHT = c * 0.30;
}
