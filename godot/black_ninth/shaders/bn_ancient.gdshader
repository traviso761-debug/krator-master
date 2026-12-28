shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT THE ANCIENTS MADE THINGS OF: bone white, without a joint, a little translucent. A light inside it is seen through it: round each of the ring's
// sockets the stuff glows in the socket's colour.
//   ring: `lamp` are the sockets' lamps in the ring's own axes (xyz) and how strong each is (w)
uniform vec3 bone = vec3(0.60, 0.565, 0.50);
uniform float rough = 0.34;
uniform vec4 lamp[9];
uniform vec3 hue[9];
uniform int count = 0;
uniform float deep = 0.42;            // how far light goes in it, metres
uniform float self_ = 0.010;          // it is never quite dark
uniform vec4 stain = vec4(0.0, -100.0, 0.0, 0.0);      // below y the black has touched it: over so many metres, so black
varying vec3 at;
varying vec3 an;

float h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(h3(i), h3(i + vec3(1, 0, 0)), f.x), mix(h3(i + vec3(0, 1, 0)), h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(h3(i + vec3(0, 0, 1)), h3(i + vec3(1, 0, 1)), f.x), mix(h3(i + vec3(0, 1, 1)), h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	at = VERTEX;
	an = NORMAL;
}

void fragment() {
	// (one sees into it: faint clouds, a hand deep)
	float cl = vn(at * 1.7) * 0.6 + vn(at * 5.1 + 7.0) * 0.4;
	vec3 c = bone * (0.90 + 0.16 * cl);
	vec3 in_ = vec3(0.0);
	for (int j = 0; j < count; j++) {
		vec3 d = lamp[j].xyz - at;
		float l = length(d);
		in_ += hue[j] * lamp[j].w * exp(-max(0.0, l - 0.34) / deep) * (0.72 + 0.28 * cl);
	}
	if (stain.y > -90.0) {
		float k = smoothstep(stain.x + stain.y, stain.x, at.y + (vn(at * 3.0) - 0.5) * stain.y * 0.9 + (vn(vec3(at.x * 9.0, at.y * 0.8, at.z * 9.0)) - 0.5) * stain.y * 0.7);
		c = mix(c, vec3(0.004), k * stain.w);
	}
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = c;
	ROUGHNESS = rough + 0.08 * cl;
	SPECULAR = 0.5;
	EMISSION = in_ * (0.55 + 0.45 * f) + bone * self_ * (0.5 + f);
}
