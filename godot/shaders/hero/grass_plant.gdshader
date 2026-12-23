// Leaves, needles and petals (tools/hero_ground/bake_plants.py). Each is a midline with a half width to either side, kept at
// least about a pixel wide. A tree's foliage is many tufts (tufts = 1; INSTANCE_CUSTOM: sky seen, a number of its own, the
// way out of its pad in the tuft's own frame); a small plant is one instance (its number, sky seen).
// UV: half width (signed), place along; CUSTOM0: across the leaf, how far it moves; COLOR: its colour, light in the clump.
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform, specular_disabled;

#include "ground_light.gdshaderinc"

uniform float tufts = 0.0;
uniform vec3 eye_pos;
uniform float px_angle = 0.0013;
uniform vec2 wind = vec2(0.80, -0.35);
uniform float gust = 0.55;
uniform float thru = 0.5;                        // how much light a leaf lets through
instance uniform float swell = 1.0;              // coarser levels draw fewer, larger tufts

varying vec3 v_w;
varying vec3 v_n;
varying vec4 v_c;

vec3 oct(vec2 e) {
	vec3 n = vec3(e.x, 1.0 - abs(e.x) - abs(e.y), e.y);
	if (n.y < 0.0) n.xz = (1.0 - abs(n.zx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.z >= 0.0 ? 1.0 : -1.0);
	return normalize(n);
}

void vertex() {
	mat3 m = mat3(MODEL_MATRIX);
	float size = length(m[0]);
	vec3 o = MODEL_MATRIX[3].xyz;
	vec3 w = o + m * VERTEX * swell;
	vec3 s = normalize(m * (CUSTOM0.xyz * 2.0 - 1.004));
	float id = mix(INSTANCE_CUSTOM.x, INSTANCE_CUSTOM.y, tufts), sky = mix(INSTANCE_CUSTOM.y, INSTANCE_CUSTOM.x, tufts);
	vec3 n = normalize(m * NORMAL);
	if (tufts > 0.5) n = normalize(mix(n, normalize(m * oct(INSTANCE_CUSTOM.zw)), 0.72));
	// wind: the same front that crosses the grass, and each leaf's own shiver
	float gu = hl_vnoise(w.xz * 0.045 - wind * TIME * 0.115);
	float move = CUSTOM0.w * (tufts > 0.5 ? 0.5 : 1.0);
	float sway = (0.03 + 0.16 * gust * gu * gu) * (tufts > 0.5 ? 0.10 : 0.22) + 0.006 * sin(TIME * (2.1 + 2.5 * id) + id * 40.0 + dot(w, vec3(0.9, 0.7, 1.3)));
	w.xz += normalize(wind) * sway * move * max(size, 0.4);
	float dist = distance(w, eye_pos), hw = abs(UV.x) * size * swell, least = dist * px_angle * 0.24;
	w += s * sign(UV.x) * max(hw, least);
	v_w = w;
	v_n = n;
	vec3 c = pow(COLOR.rgb, vec3(2.2)) * (0.84 + 0.32 * id);
	v_c = vec4(c, COLOR.a * mix(0.25, 1.0, sky));
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_n);
	vec4 c = clamp(v_c, 0.0, 1.0);                 // read outside a leaf thinner than a pixel, a varying runs away
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = c.rgb * mix(0.55, 1.0, c.a);
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	IRRADIANCE = vec4(hl_shade(n, c.a, 0.20 * (1.0 - 0.6 * c.a)), 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
}

void light() {
	float nl = dot(NORMAL, LIGHT);
	float d = clamp((nl + 0.30) / 1.30, 0.0, 1.0);
	float b = max(dot(-VIEW, LIGHT), 0.0);
	float t = thru * (0.30 * clamp(-nl * 0.8 + 0.3, 0.0, 1.0) + 0.9 * b * b * b * b);
	DIFFUSE_LIGHT += (vec3(d) + vec3(1.0, 1.02, 0.62) * t) * ATTENUATION * LIGHT_COLOR / PI;
}
