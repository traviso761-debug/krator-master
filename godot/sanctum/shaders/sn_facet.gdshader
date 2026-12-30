shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE CONE OVER THE WELL: mirror, and on the side toward the choir twenty-four spots where the thrown suns land, each with its glare.
// away: the azimuth of the choir's middle in the crown's own axes; k: how much is thrown.
uniform float away = 1.0471976;
uniform float k = 1.0;
uniform float r0 = 7.6;
uniform vec3 sun = vec3(1.0, 0.86, 0.62);
varying vec3 op;
void vertex() { op = VERTEX; }
void fragment() {
	float r = length(op.xz);
	float a = atan(op.z, op.x) - away;
	a = mod(a + 3.14159265, 6.2831853) - 3.14159265;
	float q = (a + 1.4398966) / 0.13089969;
	float n = clamp(floor(q + 0.5), 0.0, 23.0);
	float da = (q - n) * 0.13089969 * r;
	float back = mod(n, 2.0);
	float dr = (r - r0 - back * 0.9) * 1.25;
	float d2 = da * da + dr * dr;
	float hot = exp(-d2 / 0.13) * 9.0 + exp(-d2 / 0.9) * 0.9;
	float side = smoothstep(1.75, 1.35, abs(a));
	float wash = side * exp(-(r - r0) * (r - r0) / (3.4 * 3.4)) * 0.30;
	ALBEDO = vec3(0.90, 0.92, 0.94);
	METALLIC = 1.0;
	ROUGHNESS = 0.07;
	EMISSION = sun * k * (hot + wash);
}
