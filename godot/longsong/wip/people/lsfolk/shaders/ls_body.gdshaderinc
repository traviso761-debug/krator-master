// HOW SOMEBODY OF LONGSONG STANDS (ls_bodies.gd draws them; tools/folk made the pictures). `moves`, a row a moment, twenty a second: 22 joints of two texels (how it
// is turned; where it is, less a metre), then for each cut of clothes nine: which average, which shapes, how many, and their amounts.
// A figure is an instance of a MultiMesh and moves by itself: nothing has to be sent for one who goes on with what he does.
//   INSTANCE_CUSTOM   the first row; the rows after it (nought: led from outside, a row at a time; below nought: once through, and there it stays); when it began; who (and a quarter: asleep)
//   the instance's COLOR   the row one comes from, when one left it, how long one takes over that; how tall (for what hangs to the ground)
uniform highp sampler2D moves : filter_nearest, repeat_disable;
uniform highp sampler2D people : filter_nearest, repeat_disable;      // a row a person: what is worn in every slot, its dye and its stuff
uniform float clock = 0.0;
uniform vec3 bind[22];

float row_of(vec4 c) {
	if (c.y == 0.0) {
		return c.x;
	}
	float t = (clock - c.z) * 20.0;
	return c.x + (c.y > 0.0 ? mod(t, c.y) : clamp(t, 0.0, -c.y));
}

float left_of(vec4 c) {
	return c.z > 0.0 ? 1.0 - smoothstep(0.0, 1.0, (clock - c.y) / c.z) : 0.0;
}

vec3 turn(vec4 q, vec3 v) {
	return v + 2.0 * cross(q.xyz, cross(q.xyz, v) + q.w * v);
}

void joint(int j, float row, out vec4 q, out vec3 o) {
	int r = int(row);
	float f = row - float(r);
	q = normalize(mix(texelFetch(moves, ivec2(j * 2, r), 0), texelFetch(moves, ivec2(j * 2, r + 1), 0), f));
	o = mix(texelFetch(moves, ivec2(j * 2 + 1, r), 0).xyz, texelFetch(moves, ivec2(j * 2 + 1, r + 1), 0).xyz, f);
}

// a point of the pose the skeleton was bound in, taken to where its joints are now
void carried(inout vec3 at, inout vec3 nm, vec4 c0, vec4 c1, float row, float was, float left) {
	ivec4 b = ivec4(c0 * 255.0 + 0.5);
	vec3 p = vec3(0.0);
	vec3 n = vec3(0.0);
	for (int i = 0; i < 4; i++) {
		if (c1[i] < 0.002) {
			continue;
		}
		vec4 q;
		vec3 o;
		joint(b[i], row, q, o);
		if (left > 0.0) {
			vec4 q1;
			vec3 o1;
			joint(b[i], was, q1, o1);
			q = normalize(mix(q, dot(q, q1) < 0.0 ? -q1 : q1, left));
			o = mix(o, o1, left);
		}
		p += (turn(q, at - bind[b[i]]) + o) * c1[i];
		n += turn(q, nm) * c1[i];
	}
	at = p + vec3(0.0, 1.0, 0.0);
	nm = normalize(n + vec3(0.0, 1e-5, 0.0));      // (a normal of no length would be a hole in the picture, and the glow makes a sun of a hole)
}
