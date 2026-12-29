shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled;
// THE PLANE THAT READS: a sheet of cold light stretched in a frame of the old fabric, brightest where it leaves the frame; a line that goes down it,
// and at the height of a face the two shut lids it wants to be shown. k: how bright (the reader's tick sets it). The one transparent thing in the
// Throat; additive, so it needs no sorting. (It had a grid in it from edge to edge, and people took it for a fault of their eyes, or the program's)
uniform float k = 0.1;
uniform vec2 size = vec2(2.84, 3.9);
uniform vec2 lids = vec2(1.42, 1.60);      // where the lids are: the middle between them, metres from the left and from the foot

float arc(vec2 p, vec2 c, float r, float a) {      // a line hung between two points: a lid, shut
	vec2 d = p - c;
	float y = d.y + r * (1.0 - pow(abs(d.x) / a, 2.0));
	return exp(-y * y / (0.012 * 0.012)) * smoothstep(a, a - 0.02, abs(d.x));
}

void fragment() {
	vec2 u = vec2(fract(UV.x), UV.y);
	vec2 p = vec2(u.x, 1.0 - u.y) * size;
	float rim = max(min(min(p.x, size.x - p.x), size.y - p.y), 0.0);      // (never under 0: with several samples a pixel it is asked for points beside its triangle too)
	float glow = 0.9 * exp(-rim * 9.0) + 0.16 * exp(-rim * 1.6);
	float at = fract(TIME * 0.16);
	float below = (1.0 - at) * (size.y + 0.8) - p.y;                     // how far under the line this is
	float run = exp(-below * below / (0.014 * 0.014)) + 0.22 * exp(min(below, 0.0) * 3.2) * step(below, 0.0);
	float thread = 0.75 + 0.25 * sin(p.y * 210.0) * (1.0 - smoothstep(0.004, 0.012, fwidth(p.y)));      // (fine lines across it, near to)
	float eyes = arc(p, lids + vec2(-0.17, 0.0), 0.035, 0.115) + arc(p, lids + vec2(0.17, 0.0), 0.035, 0.115);
	ALBEDO = vec3(0.05, 0.62, 0.80) * ((glow + 0.055) * thread + 0.8 * run + 1.5 * eyes) * k;
}
