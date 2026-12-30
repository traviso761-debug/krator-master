shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE MAKERS ALONG THE GREAT STAIRS (cd_relief.gd): a wall of red sandstone, and in it, cut back two fingers deep, a band that climbs with the steps, and in the band the people who built
// the house and keep it, a figure to every second tread. The band was painted: blue behind them, and every coat in its own colour. A hundred and ninety years of rain have left the colour
// where the rain does not get to, along the outlines and in the folds; and sleeves have polished what sticks out.
// UV.x = 2 * which figure + 0.5 + how far across its field (0 downhill, 1 uphill), UV.y = 0 at the band's upper edge, 1 where the figure stands. The sheets are made by tools/make_relief.py.
// With `rise` 0 the band is level: a register, as on the stairs' outer walls, where the nine companies come. Then UV.y + 8: it ends here on the left; + 16: on the right; + 32: on the left, `crop` metres in.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D form : filter_linear_mipmap_anisotropic, repeat_disable;      // slope across, slope up, height (of 5 cm)
uniform sampler2D dye : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float mean_l = 0.5;
uniform float tile = 2.4;
uniform vec3 tint = vec3(0.33, 0.13, 0.09);
uniform vec3 blue = vec3(0.012, 0.085, 0.215);
uniform vec2 grid = vec2(9.0, 4.0);
uniform vec2 field = vec2(0.66667, 0.81481);      // a figure's field, in metres
uniform float rise = 0.33333;                     // the next field, uphill, lies so much higher
uniform float face = 0.030;                       // how deep the band is cut
uniform float paint = 0.92;
uniform float lucky = 18.0;                       // the one everybody touches in passing
uniform vec2 lucky_at = vec2(0.36, 0.62);         // ... and where
uniform float crop = 0.28;
uniform float keeps = 0.585;                      // the more, the more of the paint is left
uniform vec3 hand = vec3(0.0, 0.0, 0.0);              // from what height to what height everybody who goes by has a hand or a shoulder on it, and how much of the paint that has cost
uniform float bare = -1.0;                        // this field was dressed off after it was painted: fresh stone, and paint only close round what was left standing
varying vec3 at;
varying vec3 along;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y);
}

// how far into the band a point lies (metres; the band's edges go up in steps, as the stairs do); m: across the field from its lower end, up from the figure's feet
float within(vec2 m, float ends) {
	float d = min(m.y, field.y - m.y);
	if (d <= 0.0) return d;
	if (m.y < rise) d = min(d, field.x - m.x);
	if (m.y > field.y - rise) d = min(d, m.x);
	if (mod(ends, 2.0) > 0.5) d = min(d, m.x);
	if (mod(floor(ends * 0.5), 2.0) > 0.5) d = min(d, field.x - m.x);
	if (ends > 3.5) d = min(d, m.x - crop);
	return d;
}
float cut(vec2 m, float ends) { return face * (1.0 - smoothstep(-0.001, 0.013, within(m, ends))); }

void vertex() {
	at = VERTEX;
	along = cross(vec3(0.0, 1.0, 0.0), NORMAL);
}

void fragment() {
	float id = floor(UV.x * 0.5);
	float ends = max(floor((UV.y + 2.0) / 8.0), 0.0);
	vec2 p = vec2(UV.x - id * 2.0 - 0.5, UV.y - ends * 8.0);
	vec2 m = vec2(p.x, 1.0 - p.y) * field;
	// which way is across and which is up, as the figure looks (on one side of the stairs the sheet lies mirrored)
	vec3 dx = dFdx(VERTEX);
	vec3 dy = dFdy(VERTEX);
	vec2 ux = dFdx(m);
	vec2 uy = dFdy(m);
	float det = ux.x * uy.y - ux.y * uy.x;
	det = abs(det) < 1e-12 ? 1e-12 : det;
	vec3 T = normalize((dx * uy.y - dy * ux.y) / det);
	vec3 B = normalize((dy * ux.x - dx * uy.x) / det);
	float px = max(length(ux), length(uy)) + 1e-6;
	// the figure
	float in_ = step(0.0, p.y) * step(p.y, 1.0);
	vec2 uv = (vec2(mod(id, grid.x), floor(id / grid.x)) + clamp(p, vec2(0.004), vec2(0.996))) / grid;
	vec3 f = texture(form, uv).rgb;
	float low = texture(form, uv, 3.2).b;
	vec3 fn = vec3(f.rg * 2.0 - 1.0, 0.0);
	fn.z = sqrt(max(1.0 - dot(fn.xy, fn.xy), 0.13));
	vec2 slope = fn.xy / fn.z * in_ * clamp(0.0065 / px, 0.35, 1.0);
	float h = f.b * in_;
	float body = smoothstep(0.03, 0.12, h);
	float hollow = clamp((low * in_ - h) * 7.0, 0.0, 1.0);
	// the band's edges
	const float e = 0.002;
	float inside = within(m, ends);
	float c0 = cut(m, ends);
	vec2 edge = vec2(cut(m + vec2(e, 0), ends) - c0, cut(m + vec2(0, e), ends) - c0) / -e;
	slope += edge * clamp(0.006 / px, 0.0, 1.0);
	float band = smoothstep(0.002, 0.010, inside);
	// the stone, in courses, and the figures are cut across the joints
	vec3 N = NORMAL;
	vec2 q = vec2(dot(at, along), -at.y);      // (as the plain wall beside it: cd_kit.gd face)
	vec3 s = texture(alb, q / tile).rgb;
	float l = clamp(dot(s, vec3(0.2126, 0.7152, 0.0722)) / mean_l, 0.0, 1.7);
	float wet = n2(q * vec2(1.4, 0.5) + 7.0);
	vec3 stone = tint * mix(0.62, 1.0, l * 0.62 + 0.30 * n2(q * 3.0)) * mix(0.86, 1.12, wet) * 1.18;
	stone = mix(stone, stone * vec3(1.10, 1.02, 0.90), n2(q * 0.6 + 31.0));
	// what is left of the paint
	float l2 = dot(texture(alb, q.yx / (tile * 0.41) + 0.31).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l;      // (it comes off in flakes, as the stone's own grain lets go of it)
	float patch = 0.40 * n2(q * vec2(2.7, 1.6) + id * 3.0) + 0.18 * n2(mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)) * q * 7.0 + 9.0) + 0.24 * clamp(0.5 + (l - 1.0) * 1.5, 0.0, 1.0) + 0.18 * clamp(0.5 + (l2 - 1.0) * 1.5, 0.0, 1.0);
	float under = clamp(low * in_ * 3.0, 0.0, 1.0);      // (beside a figure the ground is sheltered by it)
	float left_ = id == bare ? smoothstep(0.32, 0.58, under) : 1.0;
	float sky = band * (1.0 - body) * smoothstep(keeps + 0.022, keeps - 0.022, patch - 0.16 * under - 0.10 * (1.0 - smoothstep(0.0, 0.05, inside))) * paint * left_;
	stone *= mix(vec3(1.22, 1.20, 1.18), vec3(1.0), left_);
	vec3 d = texture(dye, uv).rgb;
	float g = dot(d, vec3(0.2126, 0.7152, 0.0722));
	d = max(mix(vec3(g), d, 1.25), vec3(0.0));
	float coat = body * in_ * smoothstep(0.10, 0.30, h) * smoothstep(keeps + 0.07, keeps - 0.03, patch - 0.30 * hollow) * paint;
	vec3 c = mix(stone, blue * mix(0.70, 1.25, clamp(patch * 1.4 - 0.2, 0.0, 1.0)) * mix(0.86, 1.10, l * 0.5), sky);
	c = mix(c, d * mix(0.80, 1.15, patch), coat);
	// dirt lies in what is deep, and what sticks out is pale and smooth
	float deep = max(hollow, band * (1.0 - body) * (1.0 - smoothstep(0.0, 0.045, inside) * (1.0 - 0.75 * under)));
	c *= 1.0 - 0.50 * deep;
	c *= 1.0 - 0.42 * band * (1.0 - body) * under;
	c *= 1.0 + 0.34 * clamp(slope.y, -1.0, 1.0);      // (most of its light it has from the sky, also in the shade: what looks up is pale, what looks down dark)
	float proud = body * smoothstep(0.62, 0.90, h) * (1.0 - hollow);
	c = mix(c, stone * 1.22, proud * 0.50);
	float rubbed = id == lucky ? smoothstep(0.085, 0.035, distance(m, lucky_at)) * body : 0.0;
	float by = hand.z * smoothstep(hand.x - 0.10, hand.x + 0.07, at.y) * smoothstep(hand.y + 0.11, hand.y - 0.08, at.y) * mix(0.55, 1.0, smoothstep(0.30, 0.62, n2(q * vec2(1.1, 0.5) + 51.0)));
	by *= smoothstep(0.10, 0.42, by * 0.55 + 0.45 * patch + 0.35 * body * h);
	c = mix(c, stone * vec3(1.02, 0.96, 0.90), by * band * mix(0.55, 1.0, body) * (1.0 - 0.6 * hollow));
	rubbed = max(rubbed, by * body * smoothstep(0.25, 0.75, h) * 0.85);
	c = mix(c, stone * vec3(0.80, 0.72, 0.66), rubbed);
	ALBEDO = c;
	ROUGHNESS = mix(mix(0.86, 0.62, proud), 0.26, rubbed);
	SPECULAR = mix(0.22, 0.5, rubbed);
	METALLIC = 0.0;
	vec3 up = normalize((VIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	vec3 side = normalize(cross(up, N));
	vec2 g2 = (texture(nrm, q / tile).xy * 2.0 - 1.0) * mix(0.55, 0.20, max(proud, rubbed));
	NORMAL = normalize(N + (T * slope.x + B * slope.y) * 0.95 + side * g2.x - up * g2.y);
}
