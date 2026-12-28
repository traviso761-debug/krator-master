shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE PIERS OF THE LOWER GLASS (ls_z_glass.gd): dressed granite, and the bells. One stroke to a bell, five to a day, ninety-one days to a line, four lines to a year, and
// a pier to a century. Seven are full; the eighth has three years left. From across the hall it is a grey wall ruled in courses; one sees what the courses are at about
// four metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 3.0;
uniform vec3 tint = vec3(0.70, 0.69, 0.68);
uniform vec2 axis = vec2(0.0, 92.0);       // the wheel's
uniform float base = -62.0;                // the floor
uniform float R = 26.0;
uniform vec2 field = vec2(5.55, 0.0);      // half as wide as what is written on
uniform vec2 rise = vec2(0.62, 14.0);      // from where up, and how far a century goes
uniform float years = 797.0;               // full years cut
uniform float quarter = 0.0;               // ... quarters of the next
uniform float strokes = 0.0;               // ... and strokes of the next line
varying vec3 wp;

float h1(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float sg(vec2 p, vec2 a, vec2 b) { vec2 d = b - a; return length(p - a - d * clamp(dot(p - a, d) / dot(d, d), 0.0, 1.0)); }

void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }

void fragment() {
	vec2 q = wp.xz - axis;
	float az = atan(q.x, -q.y);
	az += az < 0.0 ? 6.2831853 : 0.0;
	vec2 m = vec2(az * R, wp.y - base);
	vec2 dx = dFdx(m);
	vec2 dy = dFdy(m);
	dx.x -= abs(dx.x) > R ? sign(dx.x) * 6.2831853 * R : 0.0;
	dy.x -= abs(dy.x) > R ? sign(dy.x) * 6.2831853 * R : 0.0;
	float px = max(length(vec2(dx.x, dy.x)), 1e-5);
	float py = max(length(vec2(dx.y, dy.y)), 1e-5);
	vec3 a = textureGrad(alb, m / tile, dx / tile, dy / tile).rgb;
	vec3 n = textureGrad(nrm, m / tile, dx / tile, dy / tile).xyz * 2.0 - 1.0;
	float ro = textureGrad(rgh, m / tile, dx / tile, dy / tile).r;
	vec3 c = a * tint;
	float bay = 6.2831853 / 8.0;
	float pier = floor(az / bay);
	float x = (az - (pier + 0.5) * bay) * R;
	float W = field.x * 2.0;
	float day = W / 91.0;
	float year = rise.y / 105.4;                 // (a hundred of them, and the gaps between ten and ten)
	float up = m.y - rise.x;
	float ten = floor(up / (year * 10.6));
	float in_ten = up - ten * year * 10.6;
	float yr = floor(in_ten / year);
	float cut = 0.0;
	vec2 tilt = vec2(0.0);
	float fresh = 0.0;
	if (abs(x) < field.x && up > 0.0 && ten < 10.0 && yr < 10.0) {
		float lh = year * 0.225;                   // a line, and four to a year
		float in_y = in_ten - yr * year;
		float ln = floor(in_y / lh);
		float no = pier * 100.0 + ten * 10.0 + yr;   // the year it is
		float fx = (x + field.x) / day;
		float d = floor(fx);
		float done = no < years ? 1.0 : (no > years ? 0.0 : (ln < quarter ? 1.0 : (ln > quarter ? 0.0 : step((d + 0.5) * 5.0, strokes))));
		if (ln < 4.0 && done > 0.5) {
			vec2 p = vec2((fx - d) * day, in_y - ln * lh);
			float hh = lh * 0.80;
			float j = h1(vec2(d, no * 4.0 + ln)) - 0.5;
			float w = 0.0021;
			float g = 1.0;
			float s0 = day * 0.145;
			for (int i = 0; i < 4; i++) {
				float jj = h1(vec2(d + float(i) * 0.37, no + ln * 0.21)) - 0.5;
				float xx = s0 + (float(i) + 0.32) * day * 0.185 + jj * 0.0018;
				g = min(g, sg(p, vec2(xx + jj * 0.0016, hh * 0.07 + jj * 0.0016), vec2(xx - jj * 0.0016, hh * 0.93)));
			}
			g = min(g, sg(p, vec2(day * 0.09, hh * (0.24 + 0.1 * j)), vec2(day * 0.86, hh * (0.74 - 0.1 * j))));
			float near = 1.0 - smoothstep(0.0016, 0.006, max(px, py));
			float one = 1.0 - smoothstep(w - px, w + px, g);
			// further off a day is a dark hand's breadth; further still a line is a line
			float line = smoothstep(0.0, py + 0.002, p.y) * (1.0 - smoothstep(hh - py, hh + 0.001, p.y));
			float far = 0.62 * mix(line, 0.62, smoothstep(0.014, 0.040, py));
			cut = mix(far, one, near);
			fresh = no >= 700.0 ? 1.0 : 0.0;
			tilt = vec2(0.0, 0.35 * near * (1.0 - smoothstep(0.0, w * 2.0, g)) * sign(p.y - hh * 0.5));
		}
	}
	// (the first century has gone black; what was cut lately is still pale at the bottom)
	float age = 1.0 - (pier + 0.5) / 8.0;
	c *= mix(1.0, 0.80, age * smoothstep(0.0, 3.0, up));
	c *= mix(1.0, mix(0.34, 0.20, age), cut);
	vec3 T = normalize((VIEW_MATRIX * vec4(cos(az), 0.0, sin(az), 0.0)).xyz);
	vec3 B = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec2 nn = n.xy * 0.6 + tilt;
	NORMAL = normalize(NORMAL - T * nn.x + B * nn.y);
	ALBEDO = c;
	ROUGHNESS = clamp(ro * 0.8 + 0.12, 0.2, 1.0);
	SPECULAR = 0.4;
}
