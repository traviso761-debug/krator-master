// The rim's height and cover maps (tools/hero_ground/bake_maps.py) read the same way by the ground, the grass and
// hero_ground.gd: a core window of 0.25 m round the path laid over a window of 1 m.
uniform sampler2D h_core : filter_linear, repeat_disable;
uniform sampler2D h_outer : filter_linear, repeat_disable;
uniform vec4 core_win = vec4(-192.0, -544.0, 320.0, 768.0);     // x0, z0 of the first post; width, depth in metres
uniform vec4 outer_win = vec4(-512.0, -1536.0, 1536.0, 2048.0);
uniform vec4 core_y = vec4(0.0, 64.0, 0.25, 0.0);               // height at 0, metres to 1, metres between posts
uniform vec4 outer_y = vec4(0.0, 128.0, 1.0, 0.0);
// layers: 0 path, 1 bare earth, 2 grass height, 3 dryness, 4 stones, 5 moss, 6 contact with rock, 7 metres to the lip, 8 sky
uniform sampler2DArray cover_core : filter_linear, repeat_disable;
uniform sampler2DArray cover_outer : filter_linear, repeat_disable;

float hg_core(vec2 p) {
	vec2 a = p - core_win.xy, b = core_win.zw - a;
	return smoothstep(2.0, 18.0, min(min(a.x, a.y), min(b.x, b.y)));
}
vec2 hg_uv(vec2 p, vec4 w, float st) { return (p - w.xy + 0.5 * st) / w.zw; }
float hg_height(vec2 p) {
	float k = hg_core(p);
	float y = 0.0;
	if (k < 1.0) y = textureLod(h_outer, hg_uv(p, outer_win, outer_y.z), 0.0).r * outer_y.y + outer_y.x;
	if (k > 0.0) y = mix(y, textureLod(h_core, hg_uv(p, core_win, core_y.z), 0.0).r * core_y.y + core_y.x, k);
	return y;
}
// the ground's normal, read over s metres
vec3 hg_normal(vec2 p, float s) {
	float x = hg_height(p - vec2(s, 0.0)) - hg_height(p + vec2(s, 0.0));
	float z = hg_height(p - vec2(0.0, s)) - hg_height(p + vec2(0.0, s));
	return normalize(vec3(x, 2.0 * s, z));
}
float hg_cover(vec2 p, float k, float layer) {
	float v = 0.0;
	if (k < 1.0) v = textureLod(cover_outer, vec3(hg_uv(p, outer_win, outer_y.z), layer), 0.0).r;
	if (k > 0.0) v = mix(v, textureLod(cover_core, vec3(hg_uv(p, core_win, core_y.z), layer), 0.0).r, k);
	return v;
}
