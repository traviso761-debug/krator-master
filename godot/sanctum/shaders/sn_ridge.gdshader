shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_disabled, fog_disabled, shadows_disabled;
// THE MOUNTAINS THAT STAND OUT OF THE CLOUD, five and nine kilometres off: rock under snow by its slope, sunk in the air by its
// distance (its own haze, the building's rooms having none), its foot lost in the cloud.
uniform vec3 rock = vec3(0.070, 0.075, 0.090);
uniform vec3 snow = vec3(0.72, 0.76, 0.82);
uniform vec3 air = vec3(0.36, 0.52, 0.74);
uniform float reach = 7000.0;
uniform float sea = 58.0;
varying vec3 wp;
varying vec3 wn;
float h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float vn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = NORMAL; }
void fragment() {
	float n = vn(wp.xz * 0.02 + wp.y * 0.013) * 0.6 + vn(wp.xz * 0.06 + wp.y * 0.05) * 0.4;
	float s = smoothstep(0.42, 0.62, normalize(wn).y + (n - 0.5) * 0.55 + (wp.y - sea - 260.0) * 0.0006);
	float d = length(wp - CAMERA_POSITION_WORLD);
	float a = 1.0 - exp(-d / reach);
	float foot = 1.0 - smoothstep(0.0, 150.0, wp.y - sea);
	ALBEDO = mix(rock, snow, s) * (1.0 - a);
	EMISSION = air * a * 0.85 + vec3(0.72, 0.80, 0.90) * foot * 0.45;
	ROUGHNESS = 1.0;
}
