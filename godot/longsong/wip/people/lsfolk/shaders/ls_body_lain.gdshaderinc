// HOW THE CLOTH LIES: recorded by a simulation, taken back off the bones, and kept as an average and a few shapes a movement (tools/folk/bake.py)
uniform highp sampler2D mean : filter_nearest, repeat_disable;       // two lines a movement: place and openness; the way it looks (folded into two numbers), how the weave is squeezed
uniform sampler2D shape : filter_nearest, repeat_disable;            // two lines a shape: place; the way it looks, openness
uniform int cut_at = 44;             // where this cut's record begins in a row of `moves`
uniform int most = 16;               // how many of the shapes are read at this distance
uniform int bends = 16;              // ... and of how many the way the cloth looks
uniform float span = 4.0;

// sq: how hard the weave is squeezed, along twice the angle; how much of the light the folds let in
void lain(int pt, float row, out vec3 p, out vec3 n, out vec3 sq) {
	int r = int(row);
	float f = row - float(r);
	vec4 h = texelFetch(moves, ivec2(cut_at, r), 0);
	int ml = int(h.x + 0.5);
	int sl = int(h.y + 0.5);
	int k = min(int(h.z + 0.5), most);
	vec4 a = texelFetch(mean, ivec2(pt, ml), 0);
	vec4 b = texelFetch(mean, ivec2(pt, ml + 1), 0);
	p = (a.xyz - 0.5) * span;
	vec2 e = b.xy * 2.0 - 1.0;
	n = vec3(e, 1.0 - abs(e.x) - abs(e.y));
	if (n.z < 0.0) {
		n.xy = (1.0 - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0);
	}
	n = normalize(n);
	sq = vec3(b.zw * 2.0 - 1.0, a.w);
	vec4 w = vec4(0.0);
	for (int i = 0; i < k; i++) {
		if ((i & 1) == 0) {
			w = mix(texelFetch(moves, ivec2(cut_at + 1 + i / 2, r), 0), texelFetch(moves, ivec2(cut_at + 1 + i / 2, r + 1), 0), f);
		}
		vec2 m = (i & 1) == 0 ? w.xy : w.zw;
		p += (texelFetch(shape, ivec2(pt, sl + 2 * i), 0).xyz * 255.0 - 128.0) / 127.0 * m.x;
		if (i < bends) {
			vec4 t = (texelFetch(shape, ivec2(pt, sl + 2 * i + 1), 0) * 255.0 - 128.0) / 127.0;
			n += t.xyz * m.y;
			sq.z += t.w * m.y;
		}
	}
}

void lain_now(int pt, float row, float was, float left, out vec3 p, out vec3 n, out vec3 sq) {
	lain(pt, row, p, n, sq);
	if (left > 0.0) {
		vec3 p1;
		vec3 n1;
		vec3 s1;
		lain(pt, was, p1, n1, s1);
		p = mix(p, p1, left);
		n = mix(n, n1, left);
		sq = mix(sq, s1, left);
	}
}
