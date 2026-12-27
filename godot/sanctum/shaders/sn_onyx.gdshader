shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// BACKLIT ONYX (or alabaster): slabs laid in mirrored pairs, lit from behind by lamps whose pools show through the stone, and a
// shadow thrown on it by whoever sits in front of the lamp. panel() gives UV 0..1; size is the panel in metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(24.0, 18.0);
uniform vec2 slab = vec2(3.0, 3.0);
uniform float tile = 4.2;
uniform vec3 glow = vec3(1.0, 0.56, 0.20);
uniform float energy = 2.2;
uniform float dark = 0.12;              // the glow far from a lamp
uniform vec4 lamp = vec4(0.0, 5.0, 7.0, 1.0);   // where the lamp stands behind (x, up from the foot), its reach, its share
uniform float thick = 1.5;              // how strongly the figure of the stone shows
uniform int figure = 0;                 // 1: the giant on the screen. 2: the gilded sleeper that hangs before the stone in the House, seen from the Well. 3: a chair, and nobody in it
uniform float fig_h = 15.0;             // the giant's height; or how far above the panel's foot the middle of the sleeper's face is
uniform float talk = 0.0;
uniform float skin = 0.42;              // how much of its own colour the room's light picks out on it (little: the shadow stays dark)
uniform float front = 0.0;              // 1: the side the lamp is on. The same shadow there, thrown on the stone's face and not seen through it
uniform float carry = 0.10;             // ... and how much of the light the stone itself carries sideways into that shadow
uniform float foot = 0.0;               // ... and how much more of it lies along its foot, thrown up there by the boards the lamp shines on
uniform float nod = 0.0;                // how far the doll before the lamp bows toward the stone, in radians ...
uniform float mag = 3.25;               // ... and its height over its distance from the lamp: a bow of a hand's breadth takes metres off the giant

float box(vec2 p, vec2 b, float r) { vec2 d = abs(p) - b + r; return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0) - r; }
float ell(vec2 p, vec2 r) { float k = length(p / r); return (k - 1.0) * min(r.x, r.y); }
float smin(float a, float b, float k) { float h = clamp(0.5 + 0.5 * (b - a) / k, 0.0, 1.0); return mix(b, a, h) - k * h * (1.0 - h); }

// a seated figure in a high collar and a stepped crown, one unit tall, its feet at 0 (x mirrored): head and shoulders over a
// narrow throne, so that what one sees from the door is a person, enormous, and not furniture
float giant(vec2 p) {
	float x = abs(p.x);
	vec2 q = vec2(x, p.y);
	float d = ell(q - vec2(0.0, 0.700), vec2(0.082, 0.112));                                  // the face
	d = min(d, box(q - vec2(0.0, 0.822), vec2(0.092, 0.030), 0.003));                         // the crown's three steps
	d = min(d, box(q - vec2(0.0, 0.876), vec2(0.066, 0.030), 0.003));
	d = min(d, box(q - vec2(0.0, 0.940), vec2(0.036, 0.042), 0.003));
	d = min(d, box(q - vec2(0.0, 0.990), vec2(0.010, 0.030), 0.002));
	d = min(d, box(q - vec2(0.108, 0.725), vec2(0.016, 0.105), 0.005));                       // the lappets, clear of the face
	d = min(d, box(q - vec2(0.096, 0.826), vec2(0.028, 0.012), 0.003));
	d = smin(d, box(q - vec2(0.0, 0.575), vec2(0.046, 0.05), 0.01), 0.02);                    // the neck in its collar
	d = min(d, box(q - vec2(0.0, 0.548), vec2(0.088, 0.018), 0.004));
	d = smin(d, ell(q - vec2(0.135, 0.455), vec2(0.125, 0.075)), 0.045);                      // the shoulders
	d = smin(d, box(q - vec2(0.0, 0.33), vec2(0.150, 0.17), 0.04), 0.05);                     // the body
	d = smin(d, box(q - vec2(0.232, 0.345), vec2(0.040, 0.125), 0.03), 0.03);                 // the arms, down to the throne's
	d = min(d, box(q - vec2(0.262, 0.105), vec2(0.040, 0.118), 0.003));                       // the throne's two arms
	d = min(d, box(q - vec2(0.262, 0.236), vec2(0.052, 0.016), 0.003));
	d = min(d, box(q - vec2(0.0, 0.085), vec2(0.190, 0.13), 0.02));                           // the knees and the skirt
	return d;
}

// the giant's chair without the giant (`empty_chair` in sn_parts.gd), and on its seat a bird folded out of paper
float chair(vec2 p) {
	vec2 q = vec2(abs(p.x), p.y);
	float d = box(q - vec2(0.0, 0.078), vec2(0.190, 0.090), 0.004);
	d = min(d, box(q - vec2(0.262, 0.105), vec2(0.040, 0.118), 0.003));
	d = min(d, box(q - vec2(0.262, 0.236), vec2(0.052, 0.016), 0.003));
	d = min(d, box(q - vec2(0.170, 0.430), vec2(0.014, 0.270), 0.002));
	d = min(d, box(q - vec2(0.0, 0.375), vec2(0.170, 0.010), 0.001));
	d = min(d, box(vec2(abs(mod(q.x + 0.0215, 0.043) - 0.0215), q.y) - vec2(0.0, 0.530), vec2(0.0055, 0.150), 0.001) + (q.x > 0.150 ? 1.0 : 0.0));
	d = min(d, box(q - vec2(0.0, 0.696), vec2(0.200, 0.018), 0.002));
	d = min(d, box(q - vec2(0.0, 0.732), vec2(0.152, 0.018), 0.002));
	d = min(d, box(q - vec2(0.0, 0.768), vec2(0.098, 0.018), 0.002));
	d = min(d, box(q - vec2(0.0, 0.804), vec2(0.046, 0.018), 0.002));
	d = min(d, box(q - vec2(0.0, 0.838), vec2(0.009, 0.018), 0.001));
	// (the bird a third larger than life: it sits at the front of the seat, nearer the stone than the lamp's own height would have it)
	vec2 b = (q - vec2(0.0, 0.168)) / 1.3;
	float w = max(max(abs(b.y - 0.012 - b.x * 0.66) - 0.012 + b.x * 0.10, b.x - 0.058), -b.y);
	d = min(d, 1.3 * min(w, ell(b - vec2(0.0, 0.012), vec2(0.014, 0.014))));
	d = min(d, 1.3 * box(b - vec2(0.0, 0.030), vec2(0.0035, 0.016), 0.001));
	return d;
}

// the sleeper as its shadow falls through the stone, in metres about the middle of the face, measure for measure what `_face` in
// sn_z_house.gd builds: the face, the crown's four steps, the lappets, the collar
float sleeper(vec2 p) {
	vec2 q = vec2(abs(p.x), p.y);
	float k = pow(q.x / 2.236, 2.3) + pow(abs(q.y + 0.05) / 3.38, 2.6);      // (`outline` in sn_face.gd)
	float d = (pow(k, 0.41) - 1.0) * 2.2;
	d = min(d, box(q - vec2(0.0, 3.37), vec2(2.42, 0.32), 0.02));
	d = min(d, box(q - vec2(0.0, 3.98), vec2(1.90, 0.31), 0.02));
	d = min(d, box(q - vec2(0.0, 4.59), vec2(1.30, 0.32), 0.02));
	d = min(d, box(q - vec2(0.0, 5.37), vec2(0.62, 0.49), 0.02));
	d = min(d, box(q - vec2(2.62, -0.32), vec2(0.28, 3.22), 0.02));
	d = min(d, box(q - vec2(0.0, -3.46), vec2(2.50, 0.16), 0.02));
	return d;
}

void fragment() {
	vec2 p = vec2((fract(UV.x) - 0.5) * size.x, (1.0 - UV.y) * size.y);
	vec2 g = vec2(p.x / slab.x + 100.0, p.y / slab.y);
	vec2 id = floor(g);
	vec2 f = fract(g);
	if (mod(id.x, 2.0) > 0.5) f.x = 1.0 - f.x;
	if (mod(id.y, 2.0) > 0.5) f.y = 1.0 - f.y;
	vec2 pair = floor(id * 0.5);
	vec2 uv = (f * slab + pair * vec2(1.73, 2.31)) / tile;
	vec2 dx = dFdx(p) / tile;
	vec2 dy = dFdy(p) / tile;
	vec3 t = textureGrad(alb, uv, dx, dy).rgb;
	float l = dot(t, vec3(0.3, 0.6, 0.1));
	vec3 through = pow(max(t, vec3(0.0)), vec3(thick)) * 1.9;
	float d = length((p - lamp.xy) * vec2(1.0, 0.85)) / lamp.z;
	float pool = 1.0 / (1.0 + d * d);
	pool *= pool;
	float br = 1.0 + 0.035 * sin(TIME * 1.7) + 0.02 * sin(TIME * 4.3 + 1.0);
	float lit = dark + lamp.w * pool * br;
	float shade = 1.0;
	if (figure == 1 || figure == 3) {
		vec2 q = p / fig_h;
		if (figure == 1) {
		q.x -= (sin(TIME * 0.31) * 0.006 + sin(TIME * 0.83) * 0.002) * smoothstep(0.1, 0.9, q.y);
		q.y -= (sin(TIME * 0.9) * 0.0016 + talk * sin(TIME * 7.0) * 0.004) * smoothstep(0.3, 0.8, q.y);
		}
		if (nod > 0.0) {      // (the shadow of a figure that leans away from the lamp, worked back to the figure)
			float y = q.y / max(0.2, cos(nod) - q.y * mag * sin(nod));
			q = vec2(q.x * (1.0 + y * mag * sin(nod)), y);
		}
		float s = figure == 3 ? chair(q) : giant(q);
		float pen = mix(0.006, figure == 3 ? 0.011 : 0.02, clamp(q.y, 0.0, 1.0));
		s = smoothstep(-pen, pen, s);
		float c = min(1.0, carry + foot * exp(-p.y * 0.55));
		lit *= mix(mix(0.03, c, front), 1.0, s);
		shade = mix(1.0, mix(c, 1.0, s), front);
	}
	if (figure == 2) {
		lit *= mix(0.05, 1.0, smoothstep(-0.05, 0.13, sleeper(p - vec2(0.0, fig_h))));
	}
	vec2 e = min(fract(g), 1.0 - fract(g)) * slab;
	float w = fwidth(p.x) + fwidth(p.y) + 1e-5;
	float seam = (1.0 - smoothstep(0.012, 0.012 + w, min(e.x, e.y))) * clamp(0.03 / w, 0.0, 1.0);
	ALBEDO = t * skin * shade * (1.0 - seam * 0.7);
	EMISSION = through * glow * lit * energy * (1.0 - seam * 0.85);
	ROUGHNESS = clamp(texture(rgh, uv).r * 0.5, 0.08, 0.6);
	SPECULAR = 0.5;
}
