// Chain-link mesh for the Thunderdome's cage (the post-apoc kit's TEX.chain: alpha diamonds, cut out, double-sided).
// The pack carries the cage's chain surface without its canvas texture, so it drew as solid grey sheet; this draws the
// diamonds in place. The pattern is laid in world metres: round the cage's wall by arc length (the cage is centred on
// the origin), on its roof by x and z, on what stands edge-on to the middle (an open gate's leaf) by its own length. Far
// off the mesh is drawn at its true density (an ordered screen dither) instead of vanishing, shimmering or filling in.
shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 wire_colour : source_color = vec4(0.66, 0.66, 0.64, 1.0);
uniform vec4 rust_colour : source_color = vec4(0.42, 0.30, 0.22, 1.0);
uniform float pitch = 0.22;        // the diamonds' spacing along each wire's run (m)
uniform float wire = 0.012;        // half a wire's width (m)
uniform float metal = 0.55;
uniform float rough = 0.55;

varying vec3 wpos;
varying vec3 wnrm;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// distance (m) from the point to the nearest wire of one family
float wire_d(float s) {
	float f = fract(s / pitch);
	return min(f, 1.0 - f) * pitch * 0.70710678;
}

void fragment() {
	vec2 uv;
	if (abs(wnrm.y) > 0.6) {
		uv = wpos.xz;
	} else if (abs(dot(normalize(wpos.xz), wnrm.xz)) < 0.5) {
		uv = vec2(dot(wpos.xz, vec2(-wnrm.z, wnrm.x)), wpos.y);
	} else {
		uv = vec2(atan(wpos.z, wpos.x) * length(wpos.xz), wpos.y);
	}
	float s1 = uv.x + uv.y;
	float s2 = uv.x - uv.y;
	float d = min(wire_d(s1), wire_d(s2));
	float fw = max(fwidth(s1), fwidth(s2)) * 0.70710678;
	// near: the wire's own edge, antialiased over a pixel; far (diamonds a few pixels across or less): the mesh's real
	// share of the surface (two families of wires, each 2 x wire wide every pitch x 0.707), dithered on the screen, so
	// the cage reads as a fine see-through screen far off instead of a white sheet
	float a_near = clamp((wire - d) / max(fw, 1e-5) + 0.5, 0.0, 1.0);
	float share = clamp(2.0 * (2.0 * wire) / (pitch * 0.70710678), 0.0, 1.0);
	float k = smoothstep(0.12, 0.35, fw / pitch);
	float a = mix(a_near, share, k);
	// an ordered 4 x 4 dither on the screen (a world-anchored hash stays as fixed speckle that TAA cannot average):
	// a pixel keeps the wire when its coverage beats the pixel's threshold, so a far cage is a regular fine screen
	ivec2 q = ivec2(FRAGCOORD.xy) & ivec2(3);
	const float BAYER[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	float th = (BAYER[q.y * 4 + q.x] + 0.5) / 16.0;
	if (a < th) {
		discard;
	}
	float r = smoothstep(0.55, 1.0, hash(floor(uv * 1.7)));
	ALBEDO = mix(wire_colour.rgb, rust_colour.rgb, r * 0.55);
	METALLIC = metal * (1.0 - r * 0.6);
	ROUGHNESS = mix(rough, 0.85, r);
}
