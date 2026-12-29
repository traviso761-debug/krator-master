shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, shadows_disabled;
// THE GREAT LENS (ls_z_restore.gd): what stands behind it, the other way up. A lens of `focal` metres shows whoever is `dist` off a picture drawn out by 1 - dist / focal:
// close to, larger than life and upright; from the bench, on its head; from the door, small, and the whole room in it. Out to `clear_r` it is polished; from there to the rim it
// is still ground, and lets in the day and nothing else. Its axis is its own z, its middle its own nought.
uniform sampler2D screen : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform float focal = 1.5;
uniform float clear_r = 0.62;
uniform float full_r = 0.75;
uniform vec3 body = vec3(0.90, 1.0, 0.95);
uniform vec3 ground = vec3(0.62, 0.68, 0.66);
varying vec3 lp;
varying flat vec4 mid;
varying flat float dist;

float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void vertex() {
	lp = VERTEX;
	vec4 v = MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0);
	mid = PROJECTION_MATRIX * v;
	dist = length(v.xyz);
}

vec3 seen(vec2 uv, float lod) {
	vec2 e = smoothstep(vec2(0.0), vec2(0.02), uv) * smoothstep(vec2(0.0), vec2(0.02), 1.0 - uv);
	return textureLod(screen, clamp(uv, vec2(0.003), vec2(0.997)), lod).rgb * mix(0.55, 1.0, e.x * e.y);
}

void fragment() {
	vec2 c = mid.xy / max(mid.w, 0.01) * 0.5 + 0.5;
	float r = length(lp.xy);
	float t = r / full_r;
	float pw = clamp(1.0 - dist / focal, -3.0, 1.0);
	pw = abs(pw) < 0.10 ? (pw < 0.0 ? -0.10 : 0.10) : pw;
	pw *= 1.0 + 0.10 * t * t;
	vec2 to = SCREEN_UV - c;
	// nine rings are left to do, each a finger broad
	float w = fwidth(r) + 1e-4;
	float rough = smoothstep(clear_r - w, clear_r + w, r);
	float ring = (r - clear_r) / (full_r - clear_r) * 9.0;
	float line = rough * (1.0 - smoothstep(0.03, 0.03 + w * 70.0, abs(fract(ring) - 0.5) * 2.0));
	float lod = mix(0.4, 5.0, rough);
	vec2 rub = rough * (vec2(h2(floor(FRAGCOORD.xy * 0.5)), h2(floor(FRAGCOORD.yx * 0.5) + 7.0)) - 0.5) * 0.02;
	vec3 s = vec3(seen(c + to * pw * 1.010 + rub, lod).r, seen(c + to * pw + rub, lod).g, seen(c + to * pw * 0.990 + rub, lod).b);
	float edge = smoothstep(0.80, 1.0, t);
	float fr = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 4.0);
	ALBEDO = mix(vec3(0.004, 0.006, 0.005), ground * (0.80 + 0.12 * rough), rough * 0.62);
	EMISSION = s * mix(body, vec3(0.62, 0.80, 0.72), edge * 0.5) * mix(1.0, 0.42, rough) * (1.0 - 0.5 * fr) * (1.0 - 0.35 * line);
	ROUGHNESS = mix(0.03, 0.62, rough);
	SPECULAR = mix(0.55, 0.35, rough);
	METALLIC = 0.0;
	ALPHA = 1.0;
}
