// THE OUTLINE OF A THING ONE CAN TOUCH (krator/interact/khighlight.gd): shared by its passes.
// 1. khl_fill writes where the thing is into the stencil, with the faintest wash of its colour; 2. khl_line draws the same shape again, its skin
// pushed out by so many PIXELS however far off it is, wherever the stencil does not say that the thing itself is there: once in its colour, and
// once more dark and a little wider, so that the line can be read on pale stone too. 3. khl_dusk then darkens whatever none of them has marked: the
// world goes a step darker, and the things stay in their own light. All of them ask the depth buffer: what stands behind a wall has no outline.
// Each marks a pixel once, however many of its triangles lie over one another there, so that a heap of paper is washed no deeper than a wall.
// The largest thing goes first with all its passes and the smallest last (khighlight.gd, rank_of): a cup on a table keeps the whole of its line.
// A shader that poses its vertices (a figure's) includes this and calls khl_hull at the end of its own vertex().
instance uniform vec4 tint : source_color, instance_index(0) = vec4(1.0);     // a: how far this one has come out
instance uniform float boost : instance_index(1) = 0.0;                       // 1: the one the key would act on now
uniform float fade = 1.0;                // 0 .. 1: how far the key is down
uniform float gain = 1.0;                // 1 / the camera's exposure: an outline is as bright in a dark room as on a roof at noon
uniform float width = 3.5;               // px at 1080 lines, near by
uniform float under = 0.0;               // 1: the dark one that lies under the line
uniform vec2 near_far = vec2(7.0, 48.0); // full strength up to here; at its faintest from there on
uniform float faint = 0.45;
uniform float wash = 0.02;               // of its colour, over the thing itself (light, not paint: 0.1 is already a coat of it in a dark room)
uniform float veil = 0.0;                // how much darker the world is by now: a thing that is only coming out is still half in it
uniform float lift = 0.012;              // metres toward the eye: a thing's own surface does not hide its outline

float khl_strength(float d) {
	return mix(mix(1.0, faint, smoothstep(near_far.x, near_far.y, d)), 1.0, boost);
}

// p, n in view space. px: how far out
vec4 khl_hull(mat4 proj, vec3 p, vec3 n, float px, vec2 view) {
	float d = length(p);
	vec4 c = proj * vec4(p * (1.0 - min(0.4, lift * (1.0 + 0.12 * d) / max(d, 0.05))), 1.0);
	vec4 a = proj * vec4(p, 1.0);
	c.xy = a.xy * (c.w / a.w);           // (nearer, but not larger)
	vec2 o = (proj * vec4(n, 0.0)).xy * vec2(view.x / view.y, 1.0);
	float l = length(o);
	if (l > 1e-5) {
		c.xy += o / l * vec2(view.y / view.x, 1.0) * (2.0 * px / view.y) * c.w;
	}
	return c;
}

float khl_px(float d, vec2 view) {
	return max((width * (1.0 + 0.45 * boost) * mix(0.55, 1.0, khl_strength(d)) + under * 1.7) * view.y / 1080.0, 1.0 + under);
}

vec4 khl_colour(float d) {
	return vec4(mix(tint.rgb * gain, vec3(0.004) * gain, under), clamp(fade * tint.a * khl_strength(d) * mix(1.0, 0.55, under), 0.0, 1.0));
}

// over the thing itself
vec4 khl_over(float d) {
	vec4 c = khl_colour(d);
	float w = c.a * wash * (1.0 + 2.0 * boost);
	float a = 1.0 - (1.0 - veil * (1.0 - clamp(tint.a, 0.0, 1.0))) * (1.0 - w);
	return vec4(c.rgb * w / max(a, 1e-4), a);
}
