shader_type spatial;
render_mode cull_back;
// WHAT A LENS IN THE ROOF THROWS ON A WHITE TABLE: the picture is light, not paint, so it goes out with the day, and a hand held over the table has it on its back.
uniform sampler2D view : source_color, filter_linear, repeat_disable, hint_default_black;
uniform float energy = 1.0;
uniform float r = 1.06;
uniform vec3 white = vec3(0.80, 0.78, 0.73);
uniform float heading = 0.0;           // (the picture goes round when the glass is turned)
varying vec2 at;

void vertex() {
	at = VERTEX.xz;
}

void fragment() {
	vec2 q = at / r;
	float l = length(q);
	float c = cos(heading);
	float s = sin(heading);
	vec2 u = vec2(c * q.x - s * q.y, s * q.x + c * q.y);
	// (a lens is sharp in the middle)
	float blur = l * l * 2.2;
	vec3 p = vec3(0.0);
	for (int i = 0; i < 6; i++) {
		float a = float(i) * 1.0472;
		p += texture(view, u * 0.5 + 0.5 + vec2(cos(a), sin(a)) * blur * 0.0018).rgb;
	}
	p /= 6.0;
	float rim = 1.0 - smoothstep(0.965, 0.995, l);
	ALBEDO = white;
	ROUGHNESS = 0.92;
	SPECULAR = 0.15;
	EMISSION = p * white * energy * rim * mix(1.0, 0.62, l * l);
}
