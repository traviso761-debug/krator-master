shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// A LEAF OF LIGHT (ls_z_stacks.gd, the lower floor). What a slit a hand wide lets out of the shaft, seen in the air: a sheet as thin as the slit where it begins and three hands
// at the wall. One sees next to nothing of it from the side and a great deal along it, since that is how much lit air one looks through. UV: metres out from the shaft's
// middle, metres up.
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 col = vec3(0.92, 0.95, 1.0);
uniform float energy = 1.0;              // the day's
uniform float k = 0.024;                 // light a metre of it sends one's way, at the slit
uniform float dust = 0.6;
varying vec3 wp;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	float what = floor(UV.x / 100.0 + 0.001);                        // 0: all of it; 1 to 3: what goes under the slats, whose edge is at 8.7, 12.7 or 13.8; 4: what goes over them
	float r = UV.x - 100.0 * what;
	float wide = 0.17 * r / 5.3;                                     // how thick the sheet is here
	float fall = pow(5.3 / r, 2.0);                                  // and how far its light has had to spread
	float along = 1.0 / max(abs(dot(normalize(NORMAL), VIEW)), 0.085);
	vec3 q = wp * 0.55 + vec3(0.0, -TIME * 0.035, TIME * 0.018);
	float d = 0.55 * vn(q) + 0.30 * vn(q * 2.3 + 7.0) + 0.15 * vn(q * 5.1 + 3.0);
	float air = mix(1.0, smoothstep(0.22, 0.80, d) * 1.7, dust);
	float z = texture(depth_tex, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, z, 1.0);
	float behind = VERTEX.z - v.z / v.w;                             // how much air there is before the next solid thing
	float soft = smoothstep(0.0, 0.25, behind);
	float near = smoothstep(0.15, 1.6, -VERTEX.z);                   // one walks through it, and does not run into it
	float lip = what < 1.5 ? 8.7 : (what < 2.5 ? 12.7 : 13.8);
	float edge = smoothstep(0.0, 0.40, UV.y - (4.7 - 0.77 * r)) * smoothstep(0.0, 0.55, 4.7 + 0.18 * r - UV.y);      // no edge of it is a line
	if (what > 0.5 && what < 3.5) { edge *= smoothstep(0.0, 0.10 + 0.30 * smoothstep(lip, lip + 4.0, r), 4.7 - 1.1 / lip * r - UV.y); }
	edge *= smoothstep(15.5, 13.5, r);
	ALBEDO = col * energy * k * 5.3 * wide * fall * along * air * soft * near * edge;
}
