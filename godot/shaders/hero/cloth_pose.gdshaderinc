#[compute]
#version 450
// The points of the hero's clothes, once a frame (krator/hero/hero_weave.gd): first each woven point (its average and its shapes by
// their amounts, carried by its six bones), then a point in the middle of every edge, laid on the curve its two ends describe
// (the edge of a PN triangle: Vlachos and others 2001). Depth, shadow and colour passes all read what is written here.
layout(local_size_x = 64) in;
layout(set = 0, binding = 0, std430) restrict readonly buffer Mean { vec4 mean_[]; };     // three a point: place and openness; one tangent and the other, each with half the squeeze
layout(set = 0, binding = 1, std430) restrict readonly buffer Shapes { uint half_[]; };   // a point, a shape, the same three, as half floats
layout(set = 0, binding = 2, std430) restrict readonly buffer Skins { vec4 skin_[]; };    // three a point: bones 0-3; bones 4, 5 and weights 0, 1; weights 2-5
layout(set = 0, binding = 3, std430) restrict readonly buffer Edges { uvec2 edge_[]; };
layout(set = 0, binding = 4, std430) restrict readonly buffer Frame { vec4 rows[66]; vec4 amt[24]; vec4 tail[8]; };
layout(set = 0, binding = 5, rgba32f) uniform restrict image2D posed;                     // two texels a point: place and openness; normal (octahedral) and squeeze
layout(push_constant, std430) uniform Params { uint points; uint edges; uint shapes; uint wide; uint stage; uint kind; float size; uint fitted; };
layout(set = 0, binding = 6, std430) restrict readonly buffer Fit { vec4 fit_[]; };       // three a point: the map that lays the rest shape on another body (krator/hero/hero_fit.gd)

ivec2 at(uint i) { return ivec2(int(i % wide), int(i / wide) * 2); }
vec2 pack(vec3 n) { n /= abs(n.x) + abs(n.y) + abs(n.z) + 1e-12; return n.z >= 0.0 ? n.xy : (1.0 - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0); }
vec3 unpack(vec2 e) { vec3 n = vec3(e, 1.0 - abs(e.x) - abs(e.y)); if (n.z < 0.0) { n.xy = (1.0 - abs(n.yx)) * vec2(n.x >= 0.0 ? 1.0 : -1.0, n.y >= 0.0 ? 1.0 : -1.0); } return normalize(n); }
vec4 halves(uint o) { return vec4(unpackHalf2x16(half_[o]), unpackHalf2x16(half_[o + 1u])); }

void woven(uint i) {
	vec4 p = mean_[i * 3u], a = mean_[i * 3u + 1u], b = mean_[i * 3u + 2u]; float rest = p.y; vec2 fall = vec2(a.y, b.y); uint o = i * shapes * 6u;
	for (uint k = 0u; k < shapes; k++, o += 6u) { float t = amt[k >> 2u][k & 3u]; p += halves(o) * t; a += halves(o + 2u) * t; b += halves(o + 4u) * t; }
	if (kind == 3u && tail[0].x > 0.0) {            // the scarf's loose end ripples in the air that goes by, more toward its hem: a wave that runs down it, side to side and up and down
		float s = clamp((tail[1].x - rest) * tail[1].y, 0.0, 1.2), q = sqrt(s), u = tail[0].z * s - tail[0].w, w = tail[1].z * s - tail[1].w;
		vec3 across = vec3(tail[0].x, 0.0, 0.0), flap = tail[2].xyz * tail[0].y; p.xyz += (across * sin(u) + flap * sin(w)) * s * q;
		vec3 d = (across * (1.5 * q * sin(u) + s * q * tail[0].z * cos(u)) + flap * (1.5 * q * sin(w) + s * q * tail[1].z * cos(w))) * -tail[1].y; a.xyz += d * fall.x; b.xyz += d * fall.y;
	}
	if (fitted != 0u) {                             // the shape and its folds, cut and hung on him, on the body that wears them now
		vec4 fx = fit_[i * 3u], fy = fit_[i * 3u + 1u], fz = fit_[i * 3u + 2u], h = vec4(p.xyz, 1.0); p.xyz = vec3(dot(fx, h), dot(fy, h), dot(fz, h));
		a.xyz = vec3(dot(fx.xyz, a.xyz), dot(fy.xyz, a.xyz), dot(fz.xyz, a.xyz)); b.xyz = vec3(dot(fx.xyz, b.xyz), dot(fy.xyz, b.xyz), dot(fz.xyz, b.xyz));
	}
	vec4 j = skin_[i * 3u], u = skin_[i * 3u + 1u], v = skin_[i * 3u + 2u]; vec4 r0 = vec4(0.0), r1 = vec4(0.0), r2 = vec4(0.0);
	int J[6] = int[](int(j.x), int(j.y), int(j.z), int(j.w), int(u.x), int(u.y)); float W[6] = float[](u.z, u.w, v.x, v.y, v.z, v.w);
	for (int k = 0; k < 6; k++) { int c = J[k] * 3; r0 += rows[c] * W[k]; r1 += rows[c + 1] * W[k]; r2 += rows[c + 2] * W[k]; }
	vec4 h = vec4(p.xyz, 1.0); vec3 x = vec3(dot(r0, h), dot(r1, h), dot(r2, h));
	vec3 n = normalize(cross(vec3(dot(r0.xyz, a.xyz), dot(r1.xyz, a.xyz), dot(r2.xyz, a.xyz)), vec3(dot(r0.xyz, b.xyz), dot(r1.xyz, b.xyz), dot(r2.xyz, b.xyz))) + vec3(0.0, 1e-9, 0.0));
	if (kind == 1u) { x -= n * 0.013 * size * smoothstep(0.52, 0.68, rest); }      // trousers, drawn in where the tunica hides them
	imageStore(posed, at(i), vec4(x, p.w)); imageStore(posed, at(i) + ivec2(0, 1), vec4(pack(n), a.w, b.w));
}

void between(uint i) {
	uvec2 e = edge_[i]; vec4 pa = imageLoad(posed, at(e.x)), pb = imageLoad(posed, at(e.y)), qa = imageLoad(posed, at(e.x) + ivec2(0, 1)), qb = imageLoad(posed, at(e.y) + ivec2(0, 1));
	vec3 na = unpack(qa.xy), nb = unpack(qb.xy), d = pb.xyz - pa.xyz; float l = length(d) + 1e-9;
	vec3 lift = (dot(d, nb) * nb - dot(d, na) * na) * 0.125; lift *= min(1.0, 0.16 * l / (length(lift) + 1e-9));
	vec3 n = normalize(na + nb);                    // not the curve's own normal: that turns the ends' small errors round, and a low sun shows them as a grid the size of the mesh
	uint o = points + i; imageStore(posed, at(o), vec4((pa.xyz + pb.xyz) * 0.5 + lift, (pa.w + pb.w) * 0.5)); imageStore(posed, at(o) + ivec2(0, 1), vec4(pack(n), (qa.zw + qb.zw) * 0.5));
}

void main() {
	uint i = gl_GlobalInvocationID.x;
	if (stage == 0u) { if (i < points) { woven(i); } } else if (i < edges) { between(i); }
}
