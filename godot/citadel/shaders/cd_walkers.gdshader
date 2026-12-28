shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;
// WHO GOES IN AND WHO GOES OUT: painted on the white lime of the gate's two towers (cd_z_gate.gd `_procession`), one behind the other on one line that winds round all four walls up to
// the stars. One earth to a person, rubbed on thin where the cloth is pale and thick in its folds, so that the lime does the rest; and which earth it is goes with the height. They are
// the people from the great stairs (data/art/rl_makers: slopes and heights in one sheet, their dyes in the other).
// UV.x = 2 * which figure + 0.5 + how far across its field, UV.y = 0 at the field's top, 1 at its foot (the line that is walked on lies just over it).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D form : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D dye : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float mean_l = 0.6;
uniform vec2 grid = vec2(9.0, 4.0);
uniform vec3 wash[8];                          // the earths, from the floor up
uniform float low = 2.4;
uniform float high = 18.6;
uniform vec2 field = vec2(0.655, 0.80);        // a figure's field, in metres
varying vec3 at;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	p += 300.0;
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

void vertex() { at = VERTEX; }

void fragment() {
	float id = floor(UV.x * 0.5);
	float bare = step(99.5, id);                    // whoever is not in yet: an outline, and the lime within it
	vec2 p = vec2(UV.x - id * 2.0 - 0.5, UV.y);
	vec2 q = vec2(at.x + at.z, at.y);
	const float FEET = 0.955;                       // (they stand so far down their field; under it is the line, and what grows along it)
	vec2 g = vec2(p.x, p.y / FEET);
	id -= 100.0 * bare;
	vec2 uv = (vec2(mod(id, grid.x), floor(id / grid.x + 0.001)) + clamp(g, vec2(0.004), vec2(0.996))) / grid;
	vec3 f = texture(form, uv).rgb;
	float body = smoothstep(0.02, 0.09, f.b) * step(g.y, 1.0);
	float steep = length(f.rg * 2.0 - 1.0);
	float lum = dot(texture(dye, uv).rgb, vec3(0.2126, 0.7152, 0.0722));
	float px = max(fwidth(p.x), fwidth(p.y));
	float near = 1.0 - smoothstep(0.004, 0.016, px);
	float line = smoothstep(0.62, 0.95, steep) * mix(0.45, 1.0, near);
	float thick = clamp(0.98 - 0.90 * sqrt(clamp(lum * 1.7, 0.0, 1.0)), 0.16, 0.95);      // (a white apron is hardly painted at all)
	thick = max(thick, line);
	float a = body * mix(0.62, 1.0, thick);
	float rim = smoothstep(0.015, 0.05, f.b) * (1.0 - smoothstep(0.07, 0.16, f.b)) * step(g.y, 1.0);
	a = mix(a, max(rim * 0.92, line * body * 0.50), bare);
	thick = mix(thick, 0.9, bare);
	// the line they walk on, drawn with a loaded brush; and a stalk here and there beside it
	float wob = 0.0022 * sin(q.x * 9.0) + 0.0014 * sin(q.x * 23.0 + 2.0);
	float d = abs((p.y - 0.972 - wob) * field.y);
	float road = 1.0 - smoothstep(0.0024, 0.0040 + px * field.y, d);
	float s = p.x * 26.0;
	float sid = floor(s) + id * 31.0 + floor(q.y * 3.0) * 7.0;
	float tall = 0.012 + 0.050 * h1(vec2(sid, 5.0));
	float lean = (h1(vec2(sid, 9.0)) - 0.5) * 0.9;
	float y = (0.972 - p.y) / tall;
	float grass = step(0.80, h1(vec2(sid, 1.0))) * step(0.0, y) * step(y, 1.0) * (1.0 - smoothstep(0.03, 0.09, abs(fract(s) - 0.5 - lean * y * 0.6) + 0.05 * y)) * near;
	a = max(a, max(road, grass) * 0.86);
	thick = mix(thick, 0.8, max(road, grass) * (1.0 - body));
	float t = clamp((at.y - low) / (high - low), 0.0, 1.0) * 7.0;
	int i = int(min(floor(t), 6.0));
	vec3 earth = mix(wash[i], wash[i + 1], t - float(i));
	float brush = 0.5 * n2(q * vec2(38.0, 9.0)) + 0.5 * n2(q * vec2(90.0, 23.0) + 7.0);
	vec3 c = earth * mix(1.30, 0.80, thick) * mix(0.90, 1.10, brush);
	float lap = clamp(dot(texture(alb, q / 2.3).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.4, 1.5);
	float flake = 0.50 * n2(q * 2.1 + 60.0) + 0.32 * n2(q * 8.0 + 8.0) + 0.18 * n2(q * 33.0 + 2.0);
	float gone = smoothstep(0.73, 0.76, flake) * 0.8;
	ALBEDO = c * mix(0.85, 1.08, lap);
	ALPHA = a * mix(0.80, 1.0, brush) * (1.0 - gone);
	METALLIC = 0.0;
	ROUGHNESS = 0.80;
	SPECULAR = 0.25;
	NORMAL_MAP = texture(nrm, q / 2.3).xyz;
	NORMAL_MAP_DEPTH = 0.4;
}
