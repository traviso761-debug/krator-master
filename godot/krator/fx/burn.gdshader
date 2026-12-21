shader_type spatial;
// MIT License. Copyright (c) 2026 gennai (https://gennai.itch.io)
// Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated
// documentation files (the "Software"), to deal in the Software without restriction, including without limitation the
// rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit
// persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and
// this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS
// PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
// MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
// HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
// ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
//
// Burning: a char front creeps over any mesh, leaving black crumbling char, glowing cracks and drifting embers.
// From https://godotshaders.com/shader/burning-shader-char-spreading-across-any-mesh-with-embers/ (MIT).
// Krator's changes (marked "Krator"): the mesh's own albedo texture (base_tex, use_base_tex), its centre (origin_y, so
// a mesh need not be centred on its origin), and auto_loop off by default (KBurnFx drives `progress`).
render_mode cull_back, depth_draw_opaque;

uniform vec4 base_color : source_color = vec4(0.45, 0.28, 0.15, 1.0);
uniform vec4 char_color : source_color = vec4(0.03, 0.025, 0.022, 1.0);
uniform vec4 ash_color : source_color = vec4(0.32, 0.31, 0.3, 1.0);
uniform vec4 fire_color : source_color = vec4(1.0, 0.28, 0.03, 1.0);
uniform vec4 hot_color : source_color = vec4(1.0, 0.85, 0.35, 1.0);
uniform bool auto_loop = false;
uniform float progress : hint_range(0.0, 1.0) = 0.5;
uniform float loop_max : hint_range(0.0, 1.0) = 0.7;
uniform float cycle_length = 3.0;
uniform float object_height = 2.0;
uniform float noise_scale = 3.0;
uniform float seed = 1.7;
uniform float edge_width : hint_range(0.01, 0.4) = 0.12;
uniform float crumble : hint_range(0.0, 0.5) = 0.07;
uniform float crack_glow : hint_range(0.0, 4.0) = 1.1;
uniform float ember_density : hint_range(0.0, 1.0) = 0.22;
uniform float ember_scale = 18.0;
uniform int ember_pulses = 3;
uniform float emission_energy = 2.4;
// Krator: the mesh's own surface under the burn, and where its middle is (local y)
uniform bool use_base_tex = false;
uniform sampler2D base_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 base_uv_scale = vec3(1.0, 1.0, 1.0);
uniform float origin_y = 0.0;

varying vec3 opos;

float gs_h31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}
float gs_noise(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(mix(gs_h31(i), gs_h31(i + vec3(1, 0, 0)), f.x), mix(gs_h31(i + vec3(0, 1, 0)), gs_h31(i + vec3(1, 1, 0)), f.x), f.y);
	float b = mix(mix(gs_h31(i + vec3(0, 0, 1)), gs_h31(i + vec3(1, 0, 1)), f.x), mix(gs_h31(i + vec3(0, 1, 1)), gs_h31(i + vec3(1, 1, 1)), f.x), f.y);
	return mix(a, b, f.z);
}
float gs_fbm(vec3 p) {
	return (gs_noise(p) * 0.5 + gs_noise(p * 2.03 + 7.1) * 0.3 + gs_noise(p * 4.1 + 13.7) * 0.2);
}

float burn_field(vec3 p) {
	float h = clamp((p.y - origin_y) / object_height + 0.5, 0.0, 1.0);
	return h * 0.45 + gs_fbm(p * noise_scale + seed) * 0.55;
}
float burn_threshold() {
	float pp = progress;
	if (auto_loop) {
		float ph = fract(TIME / cycle_length);
		float tri = 1.0 - abs(2.0 * ph - 1.0);
		pp = smoothstep(0.08, 0.92, tri) * loop_max;
	}
	return mix(-0.12, 1.15, pp);
}

void vertex() {
	opos = VERTEX;
	float b = burn_threshold() - burn_field(VERTEX);
	float ero = smoothstep(0.02, 0.35, b);
	float n2 = gs_noise(VERTEX * 9.0 + seed);
	VERTEX -= NORMAL * crumble * ero * (0.4 + 0.6 * n2);
	VERTEX -= NORMAL * crumble * 0.8 * smoothstep(0.4, 0.7, b) * n2;
}

void fragment() {
	float b = burn_threshold() - burn_field(opos);
	float n = gs_fbm(opos * 14.0 + seed);
	float w = TAU * TIME / cycle_length;
	vec3 base = base_color.rgb;
	if (use_base_tex) {
		base *= texture(base_tex, UV * base_uv_scale.xy).rgb;
	}
	vec3 col = base * (0.8 + 0.4 * gs_noise(opos * 20.0));
	// browning just ahead of the front
	col = mix(col, base * 0.3, smoothstep(-0.25, 0.0, b) * 0.8);
	// char, then grey ash
	vec3 ch = mix(char_color.rgb * (0.6 + 1.2 * n), ash_color.rgb * (0.6 + 0.8 * n), smoothstep(0.45, 0.8, b));
	col = mix(col, ch, smoothstep(0.0, 0.1, b));
	float rough = mix(0.65, 0.95, smoothstep(0.0, 0.1, b));
	// glowing front
	float fr = 1.0 - smoothstep(0.0, edge_width, abs(b - edge_width * 0.35));
	float flick = 0.7 + 0.6 * gs_noise(opos * 9.0 + vec3(cos(w), sin(w), 0.0) * 1.5);
	vec3 em = mix(fire_color.rgb, hot_color.rgb, fr * fr) * fr * flick;
	// glowing cracks inside the char
	float rid = 1.0 - abs(2.0 * gs_fbm(opos * 7.0 + seed * 3.1) - 1.0);
	float crack = smoothstep(0.93, 0.985, rid) * smoothstep(0.06, 0.2, b) * (1.0 - smoothstep(0.35, 0.65, b));
	em += fire_color.rgb * crack * crack_glow * flick;
	// embers
	vec3 g = opos * ember_scale;
	vec3 id = floor(g);
	float hh = gs_h31(id + seed);
	vec3 off = (vec3(gs_h31(id + 3.1), gs_h31(id + 5.7), gs_h31(id + 8.3)) - 0.5) * 0.5;
	float dd = length(fract(g) - 0.5 - off);
	float dotm = (1.0 - smoothstep(0.08, 0.2, dd)) * step(1.0 - ember_density, hh);
	float alive = 0.5 + 0.5 * sin(TAU * (TIME / cycle_length * float(ember_pulses) + hh * 7.0));
	float zone = smoothstep(0.08, 0.18, b) * (1.0 - smoothstep(0.55, 0.85, b));
	em += hot_color.rgb * dotm * alive * zone * 1.2;
	ALBEDO = col;
	ROUGHNESS = rough;
	EMISSION = em * emission_energy;
}
