shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BLACK WATER THAT IS A MIRROR (bn_glass.gd, hang(): one pane that lies on its back). What stands beyond it stands in it again, head down; and it is quite still, but round whatever
// stands in it, where it breathes a finger's breadth up and down and sends out small rings, and where a drop falls. With no camera under it (on 0: from afar, or --fx-off=bn_glass)
// it is the Sanctum's still water (sn_water.gdshader), whose words it takes: deep, rough, drop.
// UV: metres in the plane (x, and north). seen: that camera's picture (linear, no tone mapping); rect: which piece of the plane it shows (x0, y0, x1, y1)

uniform sampler2D seen : repeat_disable, filter_linear;
uniform vec4 rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform float on = 1.0;
uniform float reach = 9.0;                      // how far off most of what it shows stands from where one sees it: a ripple moves the near less than the far
uniform vec3 deep = vec3(0.0035, 0.0030, 0.0032);
uniform float rough = 0.018;
uniform float least = 0.10;                     // how much it gives back when one looks straight down
uniform float swell = 0.0022;                   // it is not glass
uniform vec4 drop = vec4(0.0);                  // the world's x and z of a drip, how far its rings run, how high
uniform vec4 stone[14];                         // what stands in it: the world's x and z, half how wide it is each way (the last one 0: it is round)
uniform int stones = 0;
uniform float lap = 0.050;
varying vec3 wp;

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

vec2 h2(vec2 p) { p = mod(p, 4096.0); vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy) * 2.0 - 1.0; }
float gn(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}
float field(vec2 p) {
	float t = TIME * 0.035;
	return gn(p * 0.8 + vec2(t * 3.0, t * 1.7)) + 0.5 * gn(p.yx * 1.9 - vec2(t * 2.0, -t * 4.0));
}

void fragment() {
	vec2 p = wp.xz;
	float e = 0.04;
	float h = field(p);
	vec2 g = vec2(field(p + vec2(e, 0.0)) - h, field(p + vec2(0.0, e)) - h) / e * mix(0.022, swell, on);
	if (drop.w > 0.0) {
		vec2 d = p - drop.xy;
		float r = length(d);
		float t = fract(TIME * 0.37) * 6.0;
		g += normalize(d + 1e-4) * sin((r - t * 1.4) * 9.0) * exp(-abs(r - t * 1.4) * 1.6) * exp(-t * 0.5) * smoothstep(drop.z, 0.0, r) * drop.w;
	}
	// the rings of what stands in it: along the way out of a box with round corners, two trains of them that hardly ever agree
	float px = length(vec2(length(dFdx(p)), length(dFdy(p))));
	for (int j = 0; j < stones; j++) {
		vec2 d = p - stone[j].xy;
		bool box = stone[j].w > 0.0;
		float rr = box ? min(stone[j].z, stone[j].w) * 0.55 : stone[j].z;
		vec2 q = max(abs(d) - ((box ? stone[j].zw : stone[j].zz) - rr), 0.0) + 1e-5;
		float s = length(q) - rr;
		if (s < 0.75) {
			vec2 o = normalize(q) * sign(d);
			float a = float(j) * 2.4;
			float w = sin(s * 52.0 - TIME * 2.1 + a) + 0.6 * sin(s * 37.0 - TIME * 1.7 - a);
			g += o * w * lap * exp(-max(s, 0.0) * 5.5) * (0.65 + 0.35 * sin(TIME * 0.5 + a)) * clamp(0.05 / max(px, 1e-4), 0.0, 1.0);
		}
	}
	vec3 v = normalize(wp - CAMERA_POSITION_WORLD);
	vec3 n = normalize(vec3(-g.x, 1.0, -g.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = deep;
	METALLIC = 0.0;
	// where the tilted water sends the glance: to a place on that ray, and that place as the camera under the water sees it
	vec3 r = reflect(v, n);
	r = normalize(vec3(r.x, max(r.y, 0.02), r.z));
	vec3 q = wp + r * reach;
	vec3 under = vec3(CAMERA_POSITION_WORLD.x, 2.0 * wp.y - CAMERA_POSITION_WORLD.y, CAMERA_POSITION_WORLD.z);
	float t = (wp.y - under.y) / max(q.y - under.y, 1e-4);
	vec2 at = UV + vec2(1.0, -1.0) * (mix(under.xz, q.xz, t) - wp.xz);
	vec2 u = vec2((rect.z - at.x) / (rect.z - rect.x), (rect.w - at.y) / (rect.w - rect.y));
	vec3 c = min(textureLod(seen, u, 0.0).rgb, vec3(12.0));
	float f = least + (1.0 - least) * pow(1.0 - clamp(-v.y, 0.0, 1.0), 5.0);
	EMISSION = c * f * on;
	SPECULAR = mix(0.6, 0.0, on);
	ROUGHNESS = mix(rough, 0.9, on);
}
