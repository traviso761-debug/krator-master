shader_type spatial;
render_mode cull_back, depth_draw_always, diffuse_burley, specular_schlick_ggx, shadows_disabled;
// WATER STANDING IN A TALL GLASS. A round column of water is a lens: what is behind it is seen turned left for right, small and drawn in.
// So the ray is bent as it goes in and again as it comes out, and the picture behind is read where it then points. On its way each metre
// of green water eats most of the red and a third of the rest, so the middle is deep and the edges are pale; what light falls in from
// above is given back by the water, less the farther down; the surface throws a slow net of light on the far glass; a few bubbles climb.
// Unit height in the mesh: the node's scale is the depth of the water, and everything here is in the world's metres.
uniform sampler2D scr : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D dep : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 eat = vec3(2.1, 0.50, 0.85);       // what a metre of it takes out of the light
uniform vec3 milk = vec3(0.020, 0.300, 0.190);  // what it gives back
uniform float sun = 1.0;
uniform float radius = 0.588;
varying vec3 wp;
varying float foot;
varying float surf;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	foot = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).y;
	surf = (MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 1.0)).y;
}
float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float net(vec2 p) {
	float t = TIME * 0.22;
	float v = gn(p * vec2(3.4, 0.9) + vec2(t, t * 0.6)) + 0.55 * gn(p * vec2(7.1, 1.7) - vec2(t * 1.3, -t * 0.8));
	return pow(clamp(1.0 - abs(v) * 2.4, 0.0, 1.0), 3.0);
}

void fragment() {
	vec3 wd = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec2 ax = NODE_POSITION_WORLD.xz;
	ALBEDO = vec3(0.0);
	ROUGHNESS = 0.04;
	SPECULAR = 0.25;
	if (nw.y > 0.5) {      // seen from a gallery: the surface, and the depth under it
		vec2 p = wp.xz;
		float h = gn(p * 5.0 + TIME * 0.21) + 0.5 * gn(p.yx * 11.0 - TIME * 0.33);
		vec2 g = vec2(gn((p + vec2(0.02, 0.0)) * 5.0 + TIME * 0.21) - gn(p * 5.0 + TIME * 0.21), gn((p + vec2(0.0, 0.02)) * 5.0 + TIME * 0.21) - gn(p * 5.0 + TIME * 0.21));
		NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(-g.x * 1.4, 1.0, -g.y * 1.4)), 0.0)).xyz);
		EMISSION = milk * sun * (0.62 + 0.25 * h) * mix(1.0, 1.7, smoothstep(0.75, 1.0, length(p - ax) / radius));
	} else {
		vec3 n = normalize(vec3(wp.x - ax.x, 0.0, wp.z - ax.y));
		vec3 d1 = refract(wd, n, 1.0 / 1.33);
		float hl = max(length(d1.xz), 1e-3);
		float path = 2.0 * radius * max(-dot(n.xz, d1.xz) / hl, 0.0) / hl;
		float up = d1.y > 1e-4 ? (surf - wp.y) / d1.y : 1e3;
		float dn = d1.y < -1e-4 ? (foot - wp.y) / d1.y : 1e3;
		float cut = max(min(up, dn), 0.0);      // (at an antialiased edge a varying lies outside its triangle: above the surface the way to it was negative, and the water gave red instead of eating it)
		vec3 x = wp + d1 * min(path, cut);
		vec3 back;
		if (path < cut) {
			vec3 n2 = -normalize(vec3(x.x - ax.x, 0.0, x.z - ax.y));
			vec3 d2 = refract(d1, n2, 1.33);
			vec4 c = PROJECTION_MATRIX * VIEW_MATRIX * vec4(x + d2 * 26.0, 1.0);
			vec2 uv = clamp(c.xy / max(c.w, 1e-3) * 0.5 + 0.5, vec2(0.002), vec2(0.998));
			vec4 q = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, textureLod(dep, uv, 0.0).r, 1.0);
			float there = -q.z / q.w;
			back = textureLod(scr, there < -VERTEX.z ? SCREEN_UV : uv, 1.2).rgb;      // (what stands in front of the glass is not behind it)
		} else {
			back = up < dn ? milk * sun * (0.9 + 0.8 * net(x.xz * 0.7)) : vec3(0.10, 0.065, 0.025);
			path = cut;
		}
		float ym = wp.y + d1.y * path * 0.5;
		vec3 give = milk * sun * exp(-(surf - ym) * 0.42) * (1.0 - exp(-path * 1.5));
		float a1 = atan(x.z - ax.y, x.x - ax.x) * radius;
		give += milk * sun * 1.1 * net(vec2(a1, x.y)) * exp(-(surf - x.y) * 0.75) * exp(-path * 0.5);
		// bubbles, a string of them here and there
		vec2 cell = vec2(0.23, 0.62);
		vec2 q0 = vec2(atan(n.z, n.x) * radius, wp.y - TIME * 0.17);
		vec2 id = floor(q0 / cell);
		float hb = h1(id + 5.0);
		if (hb > 0.66) {
			vec2 c = (id + vec2(0.5 + 0.22 * sin(wp.y * 6.0 + hb * 40.0), 0.15 + 0.7 * h1(id + 17.0))) * cell;
			float r = 0.0035 + 0.0045 * h1(id + 31.0);
			float w = max(fwidth(q0.y), 1e-5);
			give += vec3(0.5, 0.9, 0.75) * smoothstep(r + w, r - w, length(q0 - c)) * clamp(r / w, 0.0, 1.0) * 0.5;
		}
		float men = smoothstep(0.020, 0.006, surf - wp.y);
		EMISSION = back * exp(-eat * path) + give + milk * sun * men * 1.4;
	}
}
