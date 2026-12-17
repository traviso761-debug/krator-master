// Steam plume: steam rising from hot stones, a bath, a pot, a vent.
// MIT License, (c) 2026 DIVELUX Inc. https://github.com/divelux/godot-sauna-shaders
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
// From "Sauna Steam: procedural rising steam plume" (https://godotshaders.com/shader/sauna-steam-procedural-rising-steam-plume/,
// MIT), a canvas_item shader, ported to a spatial one by Krator: it draws on a QuadMesh that turns about its own up axis
// to face the camera (a fixed-y billboard), lit by the scene (so a plume at night is not a white glow), soft where it
// meets the ground (depth fade). The noise, the plume's shape and its motion are the page's, unchanged; `aspect_ratio`
// is the quad's width / height (KSteamPlume sets it). Every uniform keeps the page's name and meaning.
//
// How it works (the page's own notes)
//   1. Every pixel gets a "height above the stones" (0 at the stones, 1 at the top of the plume) and a horizontal
//      distance from the plume axis.
//   2. A domain-warped FBM noise field (value noise, 5 octaves) scrolls upward with TIME.
//   3. The plume gets wider and thinner with height (`spread`, `dissipation`), sways and leans with `sway` / `wind`,
//      and fades out at the top.
//   4. Optional pulses (`puff_rate`) make it look like water was ladled onto the stones, and `glow_color` tints the
//      base warm.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, specular_disabled, shadows_disabled;

group_uniforms Look;
// Steam colour; alpha scales the overall opacity.
uniform vec4 steam_color : source_color = vec4(0.96, 0.95, 0.93, 1.0);
// Warm tint near the stones (alpha = strength). Set alpha to 0 to disable.
uniform vec4 glow_color : source_color = vec4(1.0, 0.62, 0.35, 0.35);
// Overall amount of steam, 0 = none, 1 = thick.
uniform float density : hint_range(0.0, 1.0, 0.01) = 0.6;
// Edge softness of the swirls. Low = wispy, high = soft and milky.
uniform float softness : hint_range(0.05, 1.0, 0.01) = 0.3;

group_uniforms Motion;
uniform float rise_speed : hint_range(0.0, 3.0, 0.01) = 0.55;
uniform float turbulence : hint_range(0.0, 2.0, 0.01) = 0.85;
uniform float sway : hint_range(0.0, 0.5, 0.005) = 0.08;
// Constant sideways drift, e.g. a draught from the door (negative = left).
uniform float wind : hint_range(-1.0, 1.0, 0.01) = 0.0;
// Pulses per second of extra steam ("water on the stones"). 0 = steady.
uniform float puff_rate : hint_range(0.0, 2.0, 0.01) = 0.25;

group_uniforms Shape;
// Where the steam starts, in the quad's UV (0,0 top-left; 1,1 bottom-right).
uniform vec2 source_position = vec2(0.5, 0.88);
uniform float source_width : hint_range(0.01, 1.0, 0.005) = 0.16;
uniform float spread : hint_range(0.0, 2.0, 0.01) = 0.4;
uniform float plume_height : hint_range(0.1, 1.5, 0.01) = 0.85;
uniform float dissipation : hint_range(0.0, 1.0, 0.01) = 0.6;
uniform float noise_scale : hint_range(0.5, 12.0, 0.1) = 3.2;
// Width / height of the quad, so swirls stay round.
uniform float aspect_ratio = 0.5;
uniform float seed = 0.0;

group_uniforms Krator;
// Metres over which the steam fades where it meets what is behind it (0 = off).
uniform float soft_m : hint_range(0.0, 2.0, 0.01) = 0.35;
// How much the scene's light colours the steam (0 = flat steam_color, the page's look).
uniform float lit : hint_range(0.0, 1.0, 0.01) = 1.0;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest;

// --- noise --------------------------------------------------------------
float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	const mat2 rot = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	float sum = 0.0;
	float amp = 0.5;
	for (int i = 0; i < 5; i++) {
		sum += amp * value_noise(p);
		p = rot * p * 2.03 + vec2(17.1, 9.2);
		amp *= 0.5;
	}
	return sum / 0.96875;
}

void vertex() {
	// Krator: turn about the node's own up axis to face the camera, keeping its scale
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(vec4(normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz)), 0.0), vec4(0.0, 1.0, 0.0, 0.0), vec4(normalize(cross(INV_VIEW_MATRIX[0].xyz, vec3(0.0, 1.0, 0.0))), 0.0), MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0), vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0), vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_NORMAL_MATRIX = mat3(MODELVIEW_MATRIX);
}

void fragment() {
	float aspect = aspect_ratio;
	float t = TIME;

	float h = (source_position.y - UV.y) / plume_height;
	float hc = clamp(h, 0.0, 1.0);

	float x = (UV.x - source_position.x) * aspect;
	x -= sway * sin(hc * 3.4 - t * 0.6 + seed) * hc;
	x -= wind * hc * hc * 0.6;

	vec2 q = vec2(x, hc * plume_height) * noise_scale;
	q.y -= t * rise_speed * noise_scale * 0.35;
	q += seed * vec2(13.7, 7.3);
	vec2 warp = vec2(fbm(q + vec2(0.0, t * 0.15)), fbm(q + vec2(5.2, 1.3) - vec2(t * 0.1, 0.0)));
	float n = fbm(q + turbulence * (warp - 0.5) * 2.0);

	float width = source_width + spread * hc;
	float across = exp(-pow(x / max(width, 1e-4), 2.0) * 1.3);
	float along = smoothstep(-0.02, 0.10, h) * (1.0 - smoothstep(0.55, 1.0, h));

	float puff = 0.0;
	if (puff_rate > 0.0) {
		float phase = fract(hc * 1.3 - t * puff_rate);
		puff = smoothstep(0.0, 0.2, phase) * (1.0 - smoothstep(0.2, 0.85, phase));
	}

	float envelope = across * along;
	float lo = mix(0.62, 0.22, density)
			- 0.12 * (1.0 - hc)
			- 0.12 * puff
			+ dissipation * 0.3 * hc;
	float alpha = smoothstep(lo, lo + softness, n) * envelope;
	alpha *= mix(0.5, 0.95, density);
	alpha *= 0.55 + 0.45 * fbm(q * 2.3 + warp * 3.0 - vec2(0.0, t * rise_speed));

	vec3 col = steam_color.rgb;
	float glow = glow_color.a * (1.0 - smoothstep(0.0, 0.35, hc));
	col = mix(col, col * glow_color.rgb, glow);

	// Krator: never a hard edge where the plume outgrows its quad (the page's rect is the whole screen)
	alpha *= smoothstep(0.0, 0.18, UV.x) * (1.0 - smoothstep(0.82, 1.0, UV.x)) * smoothstep(0.0, 0.16, UV.y);
	// Krator: soft where it meets the ground or a wall behind it
	if (soft_m > 0.0) {
		float zd = texture(depth_tex, SCREEN_UV).r;
		vec4 vp = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, zd, 1.0);
		float scene_z = -vp.z / vp.w;
		alpha *= clamp((scene_z + VERTEX.z) / soft_m, 0.0, 1.0);
	}

	ALBEDO = col;
	ALPHA = clamp(alpha, 0.0, 1.0) * steam_color.a;
	// a little light through the steam from behind; with lit = 0 the steam keeps the page's flat colour
	BACKLIGHT = col * 0.6 * lit;
	EMISSION = col * (1.0 - lit) * 0.6;
	ROUGHNESS = 1.0;
	NORMAL = mix(NORMAL, vec3(0.0, 0.0, 1.0), 0.5);
}
