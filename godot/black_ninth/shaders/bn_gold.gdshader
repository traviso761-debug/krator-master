shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A CEILING OF BEATEN GOLD, and a small lamp a hand below it in the middle of every square. Eighty lamps are too many for an engine and nothing for a
// ceiling: each point of it works out what the nine nearest do to it, on every dent, and the room's own lamps stand for what comes down again.
// World axes: lamps at first + n * grid (x, z) at the height `lampy`; none of them inside `none` (x0, z0, x1, z1).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 1.3;
uniform vec3 tint = vec3(1.0, 0.76, 0.40);
uniform vec3 glow = vec3(1.0, 0.76, 0.44);
uniform float energy = 0.42;
uniform vec2 grid = vec2(2.04);
uniform vec2 first = vec2(0.0);
uniform float lampy = 0.0;
uniform vec4 none = vec4(0.0);
uniform float dent = 0.7;
varying vec3 wp;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 ng = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 uv = abs(ng.y) > 0.5 ? wp.xz / tile : UV / tile;
	vec3 t = texture(alb, uv).rgb;
	float l0 = dot(t, vec3(0.3333));
	t = mix(vec3(l0), t, 0.6) * tint;
	vec2 b = (texture(nrm, uv).xy * 2.0 - 1.0) * dent;
	vec3 n = normalize(ng + (abs(ng.y) > 0.5 ? vec3(b.x, 0.0, b.y) : vec3(b.x * ng.z, b.y, b.x * ng.x)));
	vec3 v = normalize(CAMERA_POSITION_WORLD - wp);
	vec2 c = floor((wp.xz - first) / grid + 0.5);
	float d = 0.0;
	float s = 0.0;
	for (int i = -1; i <= 1; i++) {
		for (int j = -1; j <= 1; j++) {
			vec2 q = first + (c + vec2(float(i), float(j))) * grid;
			if (q.x > none.x && q.x < none.z && q.y > none.y && q.y < none.w) {
				continue;
			}
			vec3 l = vec3(q.x - wp.x, lampy - wp.y, q.y - wp.z);
			float d2 = dot(l, l) + 0.03;
			l *= inversesqrt(d2);
			float h = fract(sin(dot(c + vec2(float(i), float(j)), vec2(12.99, 78.23))) * 437.5);
			float f = 1.0 + 0.07 * sin(TIME * (5.0 + 4.0 * h) + h * 40.0) + 0.05 * sin(TIME * 2.3 + h * 17.0);
			float nl = max(dot(n, l), 0.0) / d2 * f;
			d += nl;
			s += pow(max(dot(n, normalize(l + v)), 0.0), 46.0) * nl;
		}
	}
	ALBEDO = t * 0.30;
	METALLIC = 0.55;
	ROUGHNESS = clamp(texture(rgh, uv).r * 0.7 + 0.12, 0.2, 0.8);
	EMISSION = glow * energy * t * (d * 0.62 + s * 1.5);
}
