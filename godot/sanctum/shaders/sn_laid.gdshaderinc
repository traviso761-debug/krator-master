// THE MARBLE ASHLAR, LAID AS A MASON LAYS IT. The scan (stone.marble.ashlar) is four courses of two blocks, and in every block the
// vein runs the same way: over a wall that is a hatch, and from forty metres it is rain. So each block of the wall takes its picture
// from another block of the scan, turned over or not, end for end or not; and the joints, which the scan lacks at its own edges, are
// drawn here, as thin as they come at any distance.
// uv: in tiles, as the scan's own. at: where to read (with textureGrad and uv's own derivatives); turned: which way the block lies,
// x and y, 1 or -1 (the normal map's x and y take it); own: the block's own number, 0..1; joint: how much of this pixel is joint
const vec4 LAID_B[8] = {
	vec4(0.2546, 0.7672, 0.0, 0.2544), vec4(0.7672, 1.2546, 0.0, 0.2544), vec4(0.0, 0.5117, 0.2544, 0.5103), vec4(0.5117, 1.0, 0.2544, 0.5103),
	vec4(0.2546, 0.7678, 0.5103, 0.7661), vec4(0.7678, 1.2546, 0.5103, 0.7661), vec4(0.0, 0.5103, 0.7661, 1.0), vec4(0.5103, 1.0, 0.7661, 1.0)
};

void laid(vec2 uv, vec2 gx, vec2 gy, out vec2 at, out vec2 turned, out float own, out float joint) {
	float row = floor(uv.y * 4.0);
	float x = uv.x * 2.0 + 0.5 * mod(row, 2.0);
	float col = floor(x);
	vec2 p = vec2(x - col, uv.y * 4.0 - row);
	uvec2 q = uvec2(ivec2(int(col), int(row)) + 65536) * uvec2(1597334673u, 3812015801u);
	uint n = (q.x ^ q.y) * 1597334673u;
	n ^= n >> 15u;
	n *= 2246822519u;
	n ^= n >> 13u;
	own = float(n >> 12u) / 1048575.0;
	turned = vec2((n & 1u) == 0u ? 1.0 : -1.0, (n & 2u) == 0u ? 1.0 : -1.0);
	vec4 b = LAID_B[int((n >> 2u) & 7u)];
	vec2 s = 0.5 + (p - 0.5) * turned * vec2(0.970, 0.940);
	at = vec2(mix(b.x, b.y, s.x), mix(b.z, b.w, s.y));
	vec2 f = max(abs(gx) + abs(gy), vec2(0.0004));
	vec2 d = min(p, 1.0 - p) * vec2(0.5, 0.25);
	const float w = 0.0021;
	vec2 j = (1.0 - smoothstep(vec2(w), vec2(w) + max(f, vec2(0.0012)), d)) * min(vec2(1.0), 2.0 * w / f);
	joint = max(j.x, j.y);
}
