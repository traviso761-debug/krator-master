// what the nightmare urchin's shaders share (nightmare_urchin.gd): noise, the wrinkled hide, and how its thorns make way for its face.
// Everything is in the creature's own axes, its middle at the origin, its ball `R` in radius.

float nu_h1(float n) { return fract(sin(n * 127.1) * 43758.5453); }
float nu_h3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yzx + 33.33); return fract((p.x + p.y) * p.z); }
float nu_vn(vec3 p) {
	vec3 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(mix(nu_h3(i), nu_h3(i + vec3(1, 0, 0)), f.x), mix(nu_h3(i + vec3(0, 1, 0)), nu_h3(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(nu_h3(i + vec3(0, 0, 1)), nu_h3(i + vec3(1, 0, 1)), f.x), mix(nu_h3(i + vec3(0, 1, 1)), nu_h3(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// a direction on the ball, pushed out from under the face: `fd` its middle, `fu` its up, `fw` its half height and half width in radians (0: no face).
// `ruff` comes back 1 at the face's edge and 0 where nothing was pushed; `away` is the way it was pushed
vec3 nu_part(vec3 d, vec3 fd, vec3 fu, vec2 fw, out float ruff, out vec3 away) {
	ruff = 0.0;
	away = vec3(0.0);
	if (fw.x <= 0.0) {
		return d;
	}
	float c = clamp(dot(d, fd), -1.0, 1.0);
	float a = acos(c);
	vec3 g = d - fd * c;
	float gl = length(g);
	g = gl > 1e-4 ? g / gl : normalize(cross(fd, fu));
	float up = dot(g, fu);
	float ed = 1.0 / sqrt(up * up / (fw.x * fw.x) + (1.0 - up * up) / (fw.y * fw.y));      // the face's edge that way
	float far = min(ed * 1.75, 2.75);
	away = g;
	if (a >= far) {
		return d;
	}
	float u = a / far;
	float b = mix(ed, far, pow(u, 1.55));
	ruff = 1.0 - smoothstep(ed, far, b);
	return cos(b) * fd + sin(b) * g;
}

// the hide laid on by three axes
vec3 nu_tri(sampler2D s, vec3 p, vec3 b) {
	return texture(s, p.zy).rgb * b.x + texture(s, p.xz).rgb * b.y + texture(s, p.xy).rgb * b.z;
}
