shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE EYES of the nightmare urchin: black glass with a pinpoint in it that is always on you.
uniform vec3 look = vec3(0.0, 0.0, 1.0);      // which way they look, in the eye's own axes
uniform float pin = 0.120;                    // the pinpoint, radians
uniform float glow = 1.0;
uniform vec3 hot = vec3(1.0, 0.80, 0.80);
uniform vec3 halo = vec3(1.0, 0.045, 0.050);
uniform float take = 1.0;                     // (how much of the light round it one sees in it: nearly none. It is a hole with a pin in it)
varying vec3 n;

void vertex() {
	n = normalize(NORMAL);
}

void fragment() {
	float a = acos(clamp(dot(normalize(n), normalize(look)), -1.0, 1.0));
	float p = 1.0 - smoothstep(pin * 0.80, pin, a);
	float h = exp(-max(0.0, a - pin) / (pin * 0.75)) * (1.0 - p);
	ALBEDO = vec3(0.0012, 0.0008, 0.0010);
	ROUGHNESS = 0.16;
	SPECULAR = 0.14 * take * take;
	EMISSION = (hot * p * 3.4 + halo * h * 0.42) * glow;
}
