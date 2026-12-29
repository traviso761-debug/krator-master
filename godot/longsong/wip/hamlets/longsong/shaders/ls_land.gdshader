shader_type spatial;
render_mode diffuse_burley;
// THE VALLEY'S GROUND: meadow, bare earth, granite and snow, one shader laid on by the world's own axes, from the turf at one's feet to peaks at forty kilometres. What is where
// comes from the slope and from what ls_out.gd wrote into the corners: COLOR r bare (path, shore, talus), g snow, b how well it grows, a how open it lies; UV x how much of it is
// tilled, UV y how wet. Three sheets one over another: at arm's length, at a stone's throw, and for what is far; each gone before one could count how often it comes again.

uniform sampler2D grass_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grass_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D turf_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bare_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bare_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wide_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wide_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_a : source_color, filter_linear_mipmap, repeat_enable;
uniform vec3 grass_m = vec3(0.107, 0.252, 0.021);      // what the sheets are on the whole (linear): they are laid on as light and dark of the valley's own colours
uniform vec3 turf_m = vec3(0.17, 0.162, 0.09);
uniform vec3 green = vec3(0.070, 0.115, 0.028);
uniform vec3 straw = vec3(0.205, 0.190, 0.072);
uniform vec3 earth = vec3(0.115, 0.082, 0.056);
uniform vec3 rock_t = vec3(0.74, 0.725, 0.70);
uniform vec3 wide_t = vec3(0.60, 0.60, 0.62);
uniform float still = 0.0;                             // 1: it lies under a town (no grass between houses)
uniform vec3 room = vec3(0.0, 0.0, -1.0);              // a hamlet that has ground of its own (its middle, how far round it): this sheet lies under that
uniform sampler2D paint : filter_linear_mipmap_anisotropic, repeat_disable, hint_default_black;      // ... and what has been trodden (r), wetted (g) and tilled (b) on that
uniform vec3 paint_box = vec3(0.0);                    // where the picture's north-west corner lies, and one over how wide it is (0: none)
varying vec3 wp;
varying vec3 wn;

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (room.z > 0.0 && UV2.x < 0.5 && distance(wp.xz, room.xy) < room.z) {
		VERTEX.y -= 140.0;
	}
	wn = normalize(MODEL_NORMAL_MATRIX * NORMAL);
}

float h21(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = p - i;
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h21(i), h21(i + vec2(1.0, 0.0)), f.x), mix(h21(i + vec2(0.0, 1.0)), h21(i + vec2(1.0, 1.0)), f.x), f.y);
}

float h11(float x) {
	x = fract(x * 0.1031);
	x *= x + 33.33;
	x *= x + x;
	return fract(x);
}

// one set of joints: planes that lie a measure apart on the whole and never evenly. x: how near to the line (most lines hardly open), y: which slab one is in, z: on which side of the line
vec3 joint(float q, float w) {
	float i = floor(q);
	float g = q - i - 0.10 - 0.80 * h11(i);
	float e = g < 0.0 ? -1.0 : 1.0;
	float b = e < 0.0 ? q - (i - 1.0) - 0.10 - 0.80 * h11(i - 1.0) : (i + 1.0) + 0.10 + 0.80 * h11(i + 1.0) - q;
	bool own = abs(g) < b;
	float open = smoothstep(0.30, 0.95, h11((own ? i : i + e) * 1.7 + 0.31));
	return vec3((1.0 - smoothstep(0.0, w, own ? abs(g) : b)) * mix(0.10, 1.0, open), i + step(0.0, g), own ? e : -e);
}

// granite comes apart in blocks: beds that lie nearly flat, two sets of cracks that stand upright and do not go through from one bed to the next.
// t: how thick a bed is; px: what one dot of the picture covers. Gives the shade of it, and which way its edges are broken
float blocks(vec3 p, float t, float px, float steep, inout vec3 bump, float k) {
	float wx = vn(p.zy / (2.9 * t)) - 0.5;
	float wy = vn(p.xz / (5.1 * t) + 9.0) + 0.35 * vn(p.xz / (1.3 * t) + 2.0) - 0.67;
	float wz = vn(p.xy / (2.7 * t) + 4.0) - 0.5;
	float w = max(0.045, 1.2 * px / t);
	k *= min(1.0, 0.075 / w);
	vec3 a = joint((p.y + 0.09 * p.x - 0.05 * p.z + 1.1 * t * wy) / t, w);
	float o = h11(a.y + 17.0);
	float r = 0.7 + 1.1 * h11(a.y * 1.3 + 3.0);
	vec3 b = joint((0.87 * p.x + 0.49 * p.z + 0.9 * t * wx) / (1.9 * t * r) + o * 7.0, w * 0.55 / r);
	vec3 c = joint((-0.42 * p.x + 0.91 * p.z + 0.9 * t * wz) / (2.6 * t * r) + o * 5.0, w * 0.42 / r);
	float torn = smoothstep(0.30, 0.62, vn(p.xz / (1.1 * t) + p.y / t));      // (a crack is not open all along)
	a.x *= steep * mix(0.35, 1.0, torn);
	b.x *= torn;
	c.x *= 1.0 - 0.8 * torn;
	bump += (vec3(0.0, a.z, 0.0) * a.x + vec3(0.87, 0.0, 0.49) * b.x * b.z + vec3(-0.42, 0.0, 0.91) * c.x * c.z) * 0.85 * k;
	float id = h21(vec2(a.y + 3.0 * b.y, c.y * 5.0 + b.y));
	bump += (vec3(h11(id * 91.0), h11(id * 53.0), h11(id * 37.0)) - 0.5) * 0.34 * k * mix(0.35, 1.0, steep);
	return mix(1.0, mix(1.0, 0.36, max(a.x, max(b.x, c.x))) * mix(0.86, 1.13, id), k);
}

// what stands up: two sheets, one along x and one along z
void upright(sampler2D sa, sampler2D sn, vec3 p, vec3 n, float t, float k, out vec3 col, out vec3 bump) {
	float a = abs(n.x);
	float b = abs(n.z);
	float wx = smoothstep(0.35, 0.65, a / max(a + b, 1e-4));
	vec3 c = vec3(0.0);
	vec3 m = vec3(0.0);
	if (wx > 0.01) {
		vec2 uv = vec2(p.z, -p.y) / t;
		vec3 q = texture(sn, uv).xyz * 2.0 - 1.0;
		c += texture(sa, uv).rgb * wx;
		m += vec3(0.0, q.y, q.x) * wx;
	}
	if (wx < 0.99) {
		vec2 uv = vec2(p.x, -p.y) / t + 0.37;
		vec3 q = texture(sn, uv).xyz * 2.0 - 1.0;
		c += texture(sa, uv).rgb * (1.0 - wx);
		m += vec3(q.x, q.y, 0.0) * (1.0 - wx);
	}
	col = c;
	bump = m * k;
}

void rock(vec3 p, vec3 n, float d, float big, out vec3 col, out vec3 bump) {
	float lies = smoothstep(0.62, 0.80, n.y);
	float near = 1.0 - smoothstep(38.0, 190.0, d);
	float mid = 1.0 - smoothstep(500.0, 3200.0, d);
	float fold = 9.0 * (vn(p.xz / 47.0 + 1.0) - 0.5) + 3.0 * (vn(p.xz / 14.0) - 0.5);
	vec3 c = vec3(0.0);
	vec3 b = vec3(0.0);
	vec3 c1;
	vec3 b1;
	if (mid < 1.0) {      // a mountain: sheets of six hundred metres, and what is worn into them
		vec2 off = vec2(vn(p.xz / 5100.0 + 3.0), vn(p.zx / 4300.0 + 8.0)) * 900.0;
		upright(wide_a, wide_n, p + vec3(off.x, 0.09 * p.x + 260.0 * (vn(p.xz / 2700.0) - 0.5), off.y), n, 940.0, 0.85, c, b);
		upright(rock_a, rock_n, p + vec3(0.0, off.x, 0.0), n, 260.0, 0.6, c1, b1);
		c = mix(c, c1, 0.42);
		b += b1 * 0.7;
		c = mix(vec3(dot(c, vec3(0.333))), c, 0.40) * wide_t * mix(0.74, 1.20, vn(p.xz / 1900.0 + 5.0));
	}
	if (mid > 0.0) {
		vec3 c2;
		vec3 b2;
		upright(rock_a, rock_n, p + vec3(0.0, fold, 0.0), n, 37.0, 0.75, c2, b2);
		if (lies > 0.0) {
			vec3 q = texture(rock_n, p.xz / 31.0).xyz * 2.0 - 1.0;
			c2 = mix(c2, texture(rock_a, p.xz / 31.0).rgb, lies);
			b2 = mix(b2, vec3(q.x, 0.0, -q.y) * 0.7, lies);
		}
		if (near > 0.0) {
			upright(rock_a, rock_n, p + vec3(0.0, 0.16 * fold, 0.0), n, 4.3, 1.0, c1, b1);
			if (lies > 0.0) {
				vec3 q = texture(rock_n, p.xz / 3.9).xyz * 2.0 - 1.0;
				c1 = mix(c1, texture(rock_a, p.xz / 3.9).rgb, lies);
				b1 = mix(b1, vec3(q.x, 0.0, -q.y), lies);
			}
			c1 *= mix(0.62, 1.42, clamp(dot(c2, vec3(1.0)) * 0.72, 0.0, 1.0));
			c2 = mix(c2, c1, near);
			b2 = b2 * mix(1.0, 0.55, near) + b1 * near;
		}
		// blocks: small ones near by, and great ones as far as one can tell them apart
		float px = d * 0.0012;
		float up = smoothstep(0.95, 0.70, n.y);
		float kn = 1.0 - smoothstep(60.0, 170.0, d);
		if (kn > 0.0) {
			c2 *= blocks(p, 2.1, px, up, b2, kn);
		}
		c2 *= blocks(p + 31.0, 8.7, px, up, b2, 1.0);
		c2 = mix(vec3(dot(c2, vec3(0.30, 0.50, 0.20))), c2, 0.46) * rock_t * mix(0.72, 1.14, big);
		c = mix(c, c2, mid);
		b = mix(b, b2, mid);
	}
	col = c;
	bump = b;
}

void fragment() {
	float d = length(VERTEX);
	float near = 1.0 - smoothstep(16.0, 90.0, d);
	float mid = 1.0 - smoothstep(400.0, 2600.0, d);
	vec3 n = normalize(wn);
	float big = vn(wp.xz / 41.0) * 0.55 + vn(wp.xz / 13.0 + 7.0) * 0.45;
	float vast = vn(wp.xz / 310.0 + 3.0) * 0.6 + vn(wp.xz / 97.0) * 0.4;
	float huge = vn(wp.xz / 2100.0 + 13.0) * 0.6 + vn(wp.xz / 740.0 + 2.0) * 0.4;
	float steep = 1.0 - n.y;
	float grows = COLOR.b;
	float bare = COLOR.r;
	float wet = UV.y;
	float till = UV.x;
	if (paint_box.z > 0.0) {
		vec3 q = texture(paint, (wp.xz - paint_box.xy) * paint_box.z).rgb;
		float e = (vn(wp.xz / 0.47) * 0.45 + vn(wp.xz / 1.55 + 11.0) * 0.55 - 0.5) * 0.56;      // (nobody walks along a line)
		q = smoothstep(vec3(0.32), vec3(0.64), q + e * step(vec3(0.02), q));
		bare = max(bare, q.r);
		wet = max(wet, q.g);
		till = max(till, q.b);
	}
	float wr = smoothstep(0.20, 0.36, steep + (big - 0.5) * 0.18 * mid + (1.0 - grows) * 0.34);
	float wb = (1.0 - wr) * clamp(max(bare, smoothstep(0.10, 0.24, steep + (big - 0.5) * 0.14 * mid) * 0.65), 0.0, 1.0);
	float wg = max(0.0, 1.0 - wr - wb);
	vec3 col = vec3(0.0);
	vec3 bump = vec3(0.0);
	float rough = 0.94;

	if (wg > 0.01) {
		// meadow: green where it is low and wet, straw on the swells; the same two sheets everywhere, never at the same measure
		float dry = clamp(mix(0.42, vast, 0.75) * 0.62 + big * 0.24 * mid + huge * 0.36 - 0.10 - wet * 0.5 + steep * 0.9, 0.0, 1.0);
		vec3 tone = mix(green, straw, smoothstep(0.22, 0.86, dry));
		vec3 c = texture(grass_a, wp.xz / 23.0).rgb / grass_m * 0.5 + texture(turf_a, wp.xz / 61.0 + 0.3).rgb / turf_m * 0.5;
		c = mix(vec3(1.0), vec3(dot(c, vec3(0.30, 0.50, 0.20))), 0.55 * mid);
		if (near > 0.0) {
			float tw = smoothstep(0.42, 0.66, big * 0.6 + dry * 0.5);
			vec2 u1 = wp.xz / 1.7;
			vec2 u2 = mat2(vec2(0.777, 0.629), vec2(-0.629, 0.777)) * wp.xz / 2.9 + 0.31;
			float alt = smoothstep(0.38, 0.62, vn(wp.xz / 1.35 + 21.0) * 0.6 + vn(wp.xz / 4.7 + 5.0) * 0.4);      // (never the same sheet for long: nobody can count it)
			vec3 g1 = mix(texture(grass_a, u1).rgb, texture(grass_a, u2).rgb, alt) / grass_m;
			vec3 g2 = mix(texture(turf_a, u1 * 0.9).rgb, texture(turf_a, u2 * 1.1).rgb, alt) / turf_m;
			vec3 f = mix(mix(vec3(dot(g1, vec3(0.3, 0.5, 0.2))), g1, 0.22), mix(vec3(dot(g2, vec3(0.333))), g2, 0.65), tw);
			vec3 q = mix(texture(grass_n, u1).xyz, texture(turf_n, u1 * 0.9).xyz, tw) * 2.0 - 1.0;
			float tuft = vn(wp.xz / 0.62) * 0.5 + vn(wp.xz / 1.9 + 3.0) * 0.5;
			f = mix(vec3(1.0), f, 0.62) * mix(0.66, 1.30, tuft);
			c = mix(c, f * mix(0.80, 1.20, big), near);
			bump += vec3(q.x, 0.0, -q.y) * 0.7 * near * wg;
		}
		vec3 m = tone * c;
		// fields: strips, each its own, with a bank between
		if (till > 0.01) {
			vec2 cell = floor(wp.xz / 210.0 + 0.5 * vec2(vn(wp.xz / 340.0), vn(wp.zx / 290.0 + 4.0)));
			float a = 0.5 * floor(h21(cell + 0.5) * 6.0);
			vec2 u = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * wp.xz;
			vec2 s = vec2(u.x / 17.0, u.y / (52.0 + 40.0 * h21(vec2(floor(u.x / 17.0), 3.0))));
			vec2 id = floor(s);
			vec2 f = fract(s);
			float bank = 1.0 - smoothstep(0.02, 0.07, min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y) * 3.0));
			float h = h21(id + cell * 7.0);
			vec3 crop = h < 0.30 ? earth * 1.15 : (h < 0.62 ? vec3(0.085, 0.165, 0.030) : (h < 0.84 ? vec3(0.130, 0.170, 0.045) : vec3(0.215, 0.180, 0.075)));
			float row = 0.86 + 0.28 * smoothstep(0.2, 0.8, abs(fract(u.x / 0.85) - 0.5) * 2.0);
			crop *= mix(1.0, row, near) * (0.86 + 0.28 * big);
			crop = mix(crop, tone * 1.1, bank);
			m = mix(m, crop, smoothstep(0.30, 0.55, till + (vast - 0.5) * 0.5));
		}
		m *= mix(1.0, 0.62, wet * (1.0 - till));
		col += m * wg;
		rough = mix(rough, 0.80, wet);
	}
	if (wb > 0.01) {
		vec3 c = mix(earth * 1.55, texture(bare_a, wp.xz / 9.0).rgb, 0.42);
		if (near > 0.0) {
			vec3 q = texture(bare_n, wp.xz / 1.5).xyz * 2.0 - 1.0;
			vec3 f = texture(bare_a, wp.xz / 1.5).rgb;
			c = mix(c, mix(f, vec3(dot(f, vec3(0.333))) * vec3(1.16, 1.0, 0.82), 0.6) * mix(0.72, 1.12, big), near);
			bump += vec3(q.x, 0.0, -q.y) * 0.9 * near * wb;
		}
		c *= mix(1.0, 0.45, wet);
		col += c * wb;
		rough = mix(rough, 0.55, wb * wet);
	}
	if (wr > 0.01) {
		vec3 c;
		vec3 b;
		rock(wp, n, d, big, c, b);
		// lichen where it lies, black where water runs down it
		float run = smoothstep(0.60, 0.86, vn(vec2(dot(wp.xz, vec2(0.83, 0.56)) / 2.3, wp.y / 31.0)) * 0.7 + 0.3 * vn(wp.xz / 5.0)) * smoothstep(0.35, 0.6, steep) * mid;
		c = mix(c, c * vec3(0.34, 0.35, 0.37), 0.75 * run);
		c = mix(c, c * vec3(0.92, 0.98, 0.70), smoothstep(0.5, 0.75, big) * smoothstep(0.6, 0.85, n.y) * mid * 0.8);
		col += c * wr;
		bump += b * wr;
		rough = mix(rough, 0.82, wr);
	}
	// snow lies where it can: on a mountain not on its ribs, and its foot is ragged
	float jag = mix((huge - 0.5) * 0.9, (vast - 0.5) * 0.8, mid);
	float sn = smoothstep(0.40, 0.62, COLOR.g + jag * 0.55) * smoothstep(0.66, 0.40, steep + (vast - 0.5) * 0.12);
	if (sn > 0.0 && mid < 1.0) {
		vec2 dn = normalize(wn.xz + 1e-4);                                       // (the way it falls)
		vec2 e = wp.xz + 260.0 * (vec2(vn(wp.xz / 900.0), vn(wp.zx / 800.0 + 4.0)) - 0.5);
		float ra = 0.50 * abs(vn(e / 610.0) - 0.5) + 0.30 * abs(vn(e / 270.0 + 7.0) - 0.5) + 0.20 * abs(vn(e / 121.0 + 3.0) - 0.5);
		float rb = 0.50 * abs(vn((e + dn * 40.0) / 610.0) - 0.5) + 0.30 * abs(vn((e + dn * 40.0) / 270.0 + 7.0) - 0.5) + 0.20 * abs(vn((e + dn * 40.0) / 121.0 + 3.0) - 0.5);
		float bare = smoothstep(0.115, 0.045, ra - (steep - 0.12) * 0.34 - (1.0 - COLOR.g) * 0.05) * smoothstep(0.03, 0.12, steep);
		sn *= 1.0 - 0.94 * bare * (1.0 - mid);
		bump += vec3(dn.x, 0.0, dn.y) * (ra - rb) * 9.0 * (1.0 - mid);
	}
	if (sn > 0.0) {
		col = mix(col, texture(snow_a, wp.xz / mix(420.0, 7.0, near)).rgb * vec3(0.86, 0.90, 0.97), sn);
		bump *= 1.0 - 0.55 * sn;
		rough = mix(rough, 0.72, sn);
	}
	n = normalize(n + bump * mix(0.9, 1.0, near));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ALBEDO = col * mix(0.55, 1.0, COLOR.a);
	AO = mix(0.5, 1.0, COLOR.a);
	AO_LIGHT_AFFECT = 0.0;
	ROUGHNESS = rough;
	SPECULAR = 0.18;
}
