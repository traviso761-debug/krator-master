// THE RAIN SHAFTS (core/atmos/wx/89-atmos-wx-host.js, "THE SHAFTS", PRESETS.wxshafts): one open cylinder per precipitating
// weather cell, from the cloud base to the ground, soft, streaked, leaning down the wind; virga (rain that dries before the
// ground) fades out over its lower part. Drawn by krator/weather_volumes.gd as a MultiMesh: each instance's transform is the
// shaft (origin at mid height, scale r, top - base, r), its custom data (k, virga, snow, top - base).
// The page's numbers: segs 20, alpha .62, grey .62, snow .86, lean .35, streaks 46, fall .012, base .12, virga [.3, .72].
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled;

global uniform float atm_time;
global uniform vec2 atm_wind;
global uniform float atm_light;

uniform float alpha = 0.62;
uniform float grey = 0.62;
uniform float snow_grey = 0.86;
uniform float lean = 0.35;
uniform float streaks = 46.0;
uniform float fall = 0.012;
uniform float base_fade = 0.12;
uniform vec2 virga = vec2(0.3, 0.72);
uniform vec3 fog_tint = vec3(0.7);   // the host's fog colour (the page mixes the shaft toward fogColor * 0.7 by 0.45)
uniform float fog_mix = 0.45;

varying float v_k;
varying float v_edge;
varying float v_near;
varying vec2 v_kind;
varying float v_y;
varying float v_u;

float sh_h(float x) {
	uint h = uint(int(floor(x)) + 1000000) * 2654435761u;
	h ^= h >> 15u;
	h *= 2246822519u;
	h ^= h >> 13u;
	return float(h & 65535u) / 65535.0;
}

void vertex() {
	float py = VERTEX.y + 0.5;                       // 0 at the ground, 1 at the cloud base
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float hgt = INSTANCE_CUSTOM.w;
	vec2 wd = atm_wind / max(length(atm_wind), 1e-3);
	vec2 l = wd * (1.0 - py) * hgt * lean;
	w.xz += l;
	vec3 centre = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float r = length(MODEL_MATRIX[0].xyz);
	vec3 cam = (INV_VIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec3 V = normalize(cam - w);
	v_edge = abs(dot(normalize(vec3(VERTEX.x, 0.0, VERTEX.z)), V));
	v_u = UV.x;
	v_y = py;
	v_k = INSTANCE_CUSTOM.x;
	v_kind = INSTANCE_CUSTOM.yz;
	float top = centre.y + 0.5 * hgt;
	v_near = (length(cam.xz - centre.xz) - r) * (1.0 - smoothstep(top - 150.0, top + 50.0, cam.y));   // above the base the cloud hides it
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}

void fragment() {
	float u = v_u * streaks;
	float fu = fract(u);
	float s0 = sh_h(u);
	float s1 = sh_h(u + 1.0);
	float streak = mix(s0, s1, fu * fu * (3.0 - 2.0 * fu));
	float fl = fract(v_y * 5.0 + atm_time * fall + s0 * 7.0);
	streak = 0.55 + 0.45 * streak * (0.75 + 0.25 * smoothstep(0.0, 0.6, fl) * smoothstep(1.0, 0.6, fl));
	float a = v_k * pow(v_edge, 1.3) * streak * smoothstep(0.0, base_fade, 1.0 - v_y);
	a *= v_kind.x > 0.5 ? smoothstep(virga.x, virga.y, v_y) : smoothstep(0.0, 0.04, v_y);
	a *= smoothstep(0.0, 600.0, v_near);
	if (a < 0.003) {
		discard;
	}
	vec3 c = mix(vec3(grey), vec3(snow_grey), v_kind.y) * (0.25 + 0.75 * atm_light);
	c = mix(c, fog_tint * 0.7, fog_mix);
	ALBEDO = c;
	ALPHA = a * alpha;
}
