shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, specular_schlick_ggx;
// Skyroost's river (and the plunge pool): a flowing surface with two scrolling noise normals along UV.y (metres
// downstream), depth-tinted from the screen depth, foam at the shores and, for the pool, round the falls' strike.

uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform vec3 shallow : source_color = vec3(0.32, 0.46, 0.40);
uniform vec3 deep : source_color = vec3(0.05, 0.13, 0.14);
uniform float flow_speed = 1.4;     // m/s
uniform vec2 pool_centre = vec2(0.0);
uniform float pool_foam = 0.0;

varying vec3 w_pos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), u.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), u.x), u.y);
}
float fbm(vec2 p) {
	float a = 0.5;
	float s = 0.0;
	for (int k = 0; k < 4; k++) { s += a * vnoise(p); p = p * 2.07 + 11.0; a *= 0.5; }
	return s;
}

void vertex() {
	w_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float t = TIME;
	// flow coordinates: across (m) and along (m), the pool uses world xz with a radial outflow
	vec2 fc;
	if (pool_foam > 0.5) {
		vec2 d = w_pos.xz - pool_centre;
		float r = length(d);
		fc = vec2(atan(d.y, d.x) * 6.0, r - t * 1.2);
	} else {
		fc = vec2(UV.x * 24.0, UV.y - t * flow_speed);
	}
	float e = 0.15;
	vec2 p1 = fc * vec2(0.35, 0.22);
	vec2 p2 = fc * vec2(0.9, 0.6) + vec2(5.0, -t * 0.4);
	float h0 = fbm(p1) + 0.5 * fbm(p2);
	float hx = fbm(p1 + vec2(e, 0)) + 0.5 * fbm(p2 + vec2(e, 0));
	float hz = fbm(p1 + vec2(0, e)) + 0.5 * fbm(p2 + vec2(0, e));
	vec3 wn = normalize(vec3((h0 - hx) * 1.6, 1.0, (h0 - hz) * 1.6));
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);

	// depth below the surface along the view ray (screen depth)
	float zd = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, zd, 1.0);
	vec4 vp = INV_PROJECTION_MATRIX * ndc;
	vp.xyz /= vp.w;
	float thick = clamp(length(vp.xyz) - length(VERTEX), 0.0, 40.0);
	float dk = 1.0 - exp(-thick * 0.45);
	vec3 col = mix(shallow, deep, dk);
	// (no screen-texture refraction: its mip levels showed as blocks on the moving surface)

	// foam: shallow edges, riffles, and the pool's strike
	float foam = smoothstep(0.55, 0.0, thick) * (0.5 + 0.5 * fbm(fc * 1.3));
	foam += smoothstep(0.78, 1.05, h0) * 0.18;
	if (pool_foam > 0.5) {
		float r = length(w_pos.xz - pool_centre);
		foam += smoothstep(14.0, 2.0, r) * (0.55 + 0.45 * fbm(vec2(atan(w_pos.z - pool_centre.y, w_pos.x - pool_centre.x) * 5.0, r * 0.5 - t * 2.0)));
	}
	foam = clamp(foam, 0.0, 1.0);
	ALBEDO = mix(col, vec3(0.86, 0.9, 0.9), foam);
	ROUGHNESS = mix(0.06, 0.8, foam);
	SPECULAR = 0.5;
	ALPHA = clamp(0.88 + dk * 0.12 + foam, 0.0, 1.0) * smoothstep(0.0, 0.08, thick + foam);
}
