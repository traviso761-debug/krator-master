shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled, diffuse_lambert_wrap, specular_disabled;
// STEAM over a bowl, a kettle, a pot (ls_z_table.gd, ls_z_kitchen.gd, ls_z_cells.gd): a card that stands upright and turns to whoever looks, and on it a thread that rises, winds and
// comes apart. It has the light of the room and none of its own, and lets go of itself where it meets something, or somebody's face.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 tint = vec3(0.92, 0.92, 0.90);
uniform float dens = 0.34;
uniform float speed = 0.34;        // how many of its own heights it rises in a second
uniform float broad = 0.30;        // how much of the card it fills at its head
uniform float foot = 0.10;         // ... and at its foot
uniform float fine = 1.0;
uniform float glow = 0.0;          // by lamplight, from beneath
uniform vec3 glow_col = vec3(1.0, 0.55, 0.24);
varying float ph;

void vertex() {
	ph = fract(dot(MODEL_MATRIX[3].xyz, vec3(0.37, 0.11, 0.53)) * 1.618) * 37.0;
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 o = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 to = normalize(-o);
	up = normalize(up + 0.35 * normalize(up - to * dot(up, to) + vec3(0.0, 1e-4, 0.0)));
	vec3 right = normalize(cross(up, to));
	float sx = length(MODEL_MATRIX[0].xyz);
	float sy = length(MODEL_MATRIX[1].xyz);
	vec3 p = o + right * VERTEX.x * sx + up * VERTEX.y * sy;
	NORMAL = normalize(up * 0.6 + to);
	VERTEX = p;
	POSITION = PROJECTION_MATRIX * vec4(p, 1.0);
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
	return mix(mix(h2(i), h2(i + ivec2(1, 0)), f.x), mix(h2(i + ivec2(0, 1)), h2(i + ivec2(1, 1)), f.x), f.y);
}

void fragment() {
	float y = clamp(1.0 - UV.y, 0.0, 1.0);
	float x = UV.x - 0.5;
	float t = mod(TIME, 1024.0) * speed;
	// it winds: slowly at the foot, broadly at the head
	x += (vn(vec2(ph, y * 1.7 - t * 0.9)) - 0.5) * 0.42 * y + (vn(vec2(ph + 9.0, y * 4.1 - t * 1.4)) - 0.5) * 0.16 * y;
	float w = mix(foot, broad, pow(y, 0.7));
	float b = 1.0 - smoothstep(0.15 * w, w, abs(x));
	float n = vn(vec2(x * 5.0 * fine + ph, y * 3.2 * fine - t * 1.7)) * 0.60 + vn(vec2(x * 12.0 * fine - ph, y * 7.0 * fine - t * 2.6)) * 0.40;
	float a = b * smoothstep(0.30, 0.80, n + 0.24 * (1.0 - y)) * smoothstep(0.0, 0.07, y) * (1.0 - smoothstep(0.42, 1.0, y));
	a *= 1.0 - smoothstep(0.38, 0.5, abs(UV.x - 0.5));
	float raw = texture(depth_tex, SCREEN_UV).r;
	vec4 q = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw, 1.0);
	float behind = -(q.z / q.w) + VERTEX.z;
	a *= smoothstep(0.0, 0.22, behind) * smoothstep(0.25, 1.1, -VERTEX.z);
	ALBEDO = tint;
	EMISSION = glow_col * glow * (1.0 - 0.6 * y);
	ROUGHNESS = 1.0;
	ALPHA = clamp(a * dens, 0.0, 1.0);
}
