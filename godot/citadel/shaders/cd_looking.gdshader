shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled, depth_draw_opaque, cull_back;
// A LOOKING GLASS ONE CAN STAND BEFORE (cd_twin.gd glass()): `twin` is the room as a second eye sees it that stands as far behind the glass as one's own stands before it, and it
// ends just where the glass does. Old glass, silvered by hand: a little dark, a little green, not quite flat, and gone in spots along the edge where the damp has been at the silver.
// UV: the whole glass, its foot at 1 (u may carry a whole number in front). size: in metres.
uniform sampler2D twin : repeat_disable, filter_linear;
uniform vec2 size = vec2(1.5, 2.0);
uniform vec3 tint = vec3(0.80, 0.855, 0.82);

vec2 h2(vec2 q) { q = mod(q, 4096.0); vec3 a = fract(vec3(q.xyx) * vec3(0.1031, 0.1030, 0.0973)); a += dot(a, a.yzx + 33.33); return fract((a.xx + a.yz) * a.zy) * 2.0 - 1.0; }
float gn(vec2 q) {
	vec2 i = floor(q), f = fract(q);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(dot(h2(i), f), dot(h2(i + vec2(1, 0)), f - vec2(1, 0)), u.x), mix(dot(h2(i + vec2(0, 1)), f - vec2(0, 1)), dot(h2(i + vec2(1, 1)), f - vec2(1, 1)), u.x), u.y);
}

void fragment() {
	vec2 uv = vec2(fract(UV.x), UV.y);
	vec2 p = uv * size;
	vec2 bend = vec2(gn(p * vec2(1.6, 1.1) + 3.0), gn(p * vec2(1.2, 1.9) + 19.0)) * 0.0035;
	vec2 at = clamp(vec2(1.0 - uv.x, uv.y) + bend, vec2(0.002), vec2(0.998));
	vec3 c = min(texture(twin, at).rgb, vec3(6.0));
	vec2 far = 0.010 / size;
	vec3 soft = (texture(twin, clamp(at + far, 0.002, 0.998)).rgb + texture(twin, clamp(at - far, 0.002, 0.998)).rgb + texture(twin, clamp(at + vec2(far.x, -far.y), 0.002, 0.998)).rgb + texture(twin, clamp(at + vec2(-far.x, far.y), 0.002, 0.998)).rgb) * 0.25;
	float edge = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y));
	float px = fwidth(p.x) + fwidth(p.y);
	float n = gn(p * 21.0) * 0.6 + gn(p * 47.0 + 7.0) * 0.4 * (1.0 - smoothstep(0.004, 0.012, px));
	float low = smoothstep(0.55, 1.0, uv.y) * 0.05;                 // (more of it towards the foot)
	float gone = smoothstep(-0.02 - px * 6.0, 0.05 + px * 6.0, n * 0.55 + 0.17 - edge / (0.055 + low));
	float veil = exp(-edge * 11.0) * 0.30;
	vec3 d = min(soft, vec3(3.0));
	c = mix(c * tint, d * vec3(0.42, 0.40, 0.34), veil);
	ALBEDO = mix(c, d * vec3(0.105, 0.088, 0.066), gone);
}
