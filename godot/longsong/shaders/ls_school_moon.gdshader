shader_type spatial;
render_mode blend_add, unshaded, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
// WHAT THE DROP DOES TO THE LIGHT (ls_z_school.gd). The blade goes on past it and lies as a line on the wall over the door; and the water in it, which is a lens, throws a round of its
// own there: no larger than a coin when the hour begins, and at the end wider than the door. When the drop falls there is the line. UV: metres from where the drop's shadow falls
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(1.0, 0.95, 0.86);
uniform float grow = 0.5;                // how much of the hour has gone
uniform float up = 1.0;
uniform float shake = 0.0;
uniform float top = 0.10;                // the line: how far it goes up and down from there, and half its width
uniform float foot = -0.82;
uniform float wide = 0.062;

void fragment() {
	vec2 p = UV;
	vec3 lime = texture(alb, UV / 1.6).rgb;
	float size = 0.012 + 0.030 * pow(grow, 0.333);          // the drop's own shadow in the line
	float line = (1.0 - smoothstep(wide * 0.75, wide * 1.15, abs(p.x))) * smoothstep(foot - 0.02, foot + 0.02, p.y) * (1.0 - smoothstep(top - 0.02, top + 0.02, p.y));
	float drop = 1.0 - smoothstep(size * 0.8, size * 1.5, length(vec2(p.x, p.y * 0.8)));
	line *= 1.0 - drop * 0.9;
	// the round
	float big = 0.05 + 1.46 * pow(grow, 0.72);
	float r = length(p) / big;
	float ang = atan(p.y, p.x);
	r *= 1.0 + 0.010 * sin(ang * 3.0 + TIME * 0.31) + (0.006 + shake * 0.03) * sin(ang * 5.0 - TIME * 0.47);
	float rim = exp(-pow((r - 0.93) / 0.045, 2.0)) * 0.85 + exp(-pow((r - 0.70) / 0.10, 2.0)) * 0.22;
	float disc = (1.0 - smoothstep(0.94, 1.02, r)) * (0.34 + 0.30 * r * r);
	float mote = 0.5 + 0.5 * sin(r * 21.0 - TIME * 0.10);
	disc *= 0.90 + 0.10 * mote;
	float thin = 0.24 + 0.76 * exp(-grow * 1.5);           // (the same light, over more wall)
	float glow = exp(-r * r * 0.55) * 0.07 * (1.0 - smoothstep(1.1, 1.6, length(p)));
	vec3 round_ = mix(tint, tint * vec3(1.06, 0.93, 0.76), smoothstep(0.80, 1.0, r)) * ((disc + rim) * thin * smoothstep(0.0, 0.02, grow) + glow);
	// upside down in the middle of it, the slot
	vec2 q = p / big;
	float slot = (1.0 - smoothstep(0.028, 0.05, abs(q.x))) * (1.0 - smoothstep(0.16, 0.20, abs(q.y)));
	round_ += tint * slot * 0.45 * thin;
	ALBEDO = lime * (tint * line * 1.25 + round_ * 1.55) * up;
}
