// Loose pebbles round the camera: one instance a pebble, drawn where the maps say the ground is stony or trodden.
// COLOR: a number per shape's face, for a broken look.
shader_type spatial;
render_mode cull_back, skip_vertex_transform, specular_disabled;

#include "ground_light.gdshaderinc"
#include "ground_maps.gdshaderinc"
#include "rock_strata.gdshaderinc"

uniform vec3 eye_pos;
uniform float reach = 9.0;
varying vec3 v_w;
varying vec3 v_n;
varying vec3 v_l;
varying flat vec2 v_h;
varying float v_y;

void vertex() {
	vec2 r = MODEL_MATRIX[3].xz;
	ivec2 q = ivec2(floor(r * 128.0));
	vec2 h = hl_hash2(q), h2 = hl_hash2(q + 917);
	float k = hg_core(r);
	float path = hg_cover(r, k, 0.0), bare = hg_cover(r, k, 1.0), stone = hg_cover(r, k, 4.0), slab = hg_cover(r, k, 9.0), crack = hg_cover(r, k, 10.0), lip = hg_cover(r, k, 7.0);
	// the middle of the tread is swept; they gather at its edges and in the joints
	float edge = path * (1.0 - path) * 4.0;
	float many = max(max(0.30 * path + 0.75 * edge, bare * 0.8), max(stone * 0.9, slab * (0.12 + 0.8 * crack)));
	float on = step(h.x, many * 0.95) * step(0.52, lip) * (1.0 - smoothstep(reach * 0.65, reach, distance(r, eye_pos.xz) * (0.85 + 0.3 * h.y)));
	float size = 0.009 + 0.052 * h2.x * h2.x * h2.x * h2.x + 0.012 * h2.y;
	mat3 m = mat3(MODEL_MATRIX);
	vec3 l = VERTEX * vec3(1.0, 0.62 + 0.3 * h2.y, 0.75 + 0.3 * h.y) * size * on;
	vec3 w = m * l;
	float y = hg_height(r);
	v_l = l;
	v_y = w.y / max(size, 1e-4);
	v_w = vec3(r.x, y, r.y) + w + vec3(0.0, size * 0.22, 0.0);
	v_n = normalize(m * (NORMAL * vec3(1.0, 1.3, 1.2)));
	v_h = h2;
	VERTEX = (VIEW_MATRIX * vec4(v_w, 1.0)).xyz;
	NORMAL = (VIEW_MATRIX * vec4(v_n, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(v_n);
	vec4 g = texture(rock_c, vec3(v_l.xy * 5.0 + v_l.zz * 3.0 + v_h * 7.0, 1.0));
	vec3 c = mix(rk_mid, rk_pale, smoothstep(0.35, 0.8, v_h.x));
	c = mix(c, rk_dark, step(0.80, v_h.y) * 0.8);
	c = mix(c, rk_pink, step(0.62, v_h.y) * step(v_h.y, 0.80) * 0.7);
	c *= 0.45 + 0.55 * dot(g.rgb, vec3(0.333)) / 0.28;
	float low = smoothstep(-0.25, 0.45, v_y);
	c = mix(c * vec3(0.72, 0.62, 0.52), c, low);
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.0;
	float s = mix(0.35, 0.95, low) * clamp(0.62 + 0.4 * n.y, 0.0, 1.0);
	IRRADIANCE = vec4(hl_shade(n, s, 0.16), 1.0);
	FOG = hl_haze(v_w, CAMERA_POSITION_WORLD);
}

void light() {
	DIFFUSE_LIGHT += clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION * LIGHT_COLOR / PI;
}
