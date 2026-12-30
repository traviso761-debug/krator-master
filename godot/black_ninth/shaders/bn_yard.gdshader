shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE PAVING OF THE TWO COURTS, on an evening after the year's first snow. UV is metres in the zone's axes (x east, y south). Rough flags, fitted to one another
// as they came out of the quarry; down the middle of the lower court an avenue of dressed ones between two pale lines and two gutters; the upper court is
// dressed throughout. What lies on them: snow where the wind puts it and nobody goes, trodden where somebody does; water where a flag has sunk; and `bits`:
// the larches' needles where the old man has swept them, or straw about the stable's door.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_n : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tread : source_color, filter_linear_mipmap_anisotropic, repeat_enable;      // snow that has been walked on
uniform sampler2D bits : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(1.0);
uniform vec3 pale = vec3(1.0);          // the lines beside the avenue
uniform vec3 bits_c = vec3(0.60, 0.33, 0.06);
uniform float bits_mean = 0.2;
uniform float bits_tile = 1.3;
uniform float flag = 1.10;              // a rough flag, across
uniform vec2 slab = vec2(1.55, 0.95);   // a dressed one
uniform float tile = 2.2;
uniform float dressed = 0.0;            // 1: all of it is
uniform vec4 lane = vec4(3.0, 13.0, 60.0, 1.0);      // the avenue: half its width; from and to (z); is there one
uniform vec4 way[16];                   // where people go: from (x, z) to (x, z)
uniform float wide[16];
uniform int ways = 0;
uniform vec4 drift[16];                 // where the snow lies: middle (x, z), half sizes
uniform int drifts = 0;
uniform vec4 heap[6];                   // bits that lie about: middle (x, z), how far, how thick
uniform int heaps = 0;
uniform vec4 arc = vec4(0.0);           // what the broom has pushed together: the middle it was swept from (x, z), how far off it lies, half its width
uniform vec4 arc_to = vec4(0.0, 1.0, 1.0, 1.0);      // the way it lies (x, z), half its angle, how thick
uniform vec4 ring = vec4(0.0);          // the wheel in the ground: middle (x, z), its radius, 1: is there one (no slab's joint runs into it)
uniform float powder = 0.34;
uniform float pools = 0.30;
uniform float wet = 0.35;
uniform vec4 pool[6];                   // where water stands whatever the flags do: middle (x, z), half sizes
uniform int pooled = 0;
// WHAT STANDS OVER THE WATER. The engine mirrors the sky, and what happens to be on the screen; between black walls that was a pale sky that nobody there can see.
uniform vec4 walls = vec4(0.0);         // the yard's box: half its width, its north wall and its south wall (z), 1: is there one
uniform vec4 tops = vec4(8.0, 8.0, 8.0, 0.030);      // how high: north, south, the two sides; and how black
uniform vec4 west = vec4(0.0);          // what stands on its west side, if that is no black wall: its colour as lit, 1: is there something
uniform vec4 pane[16];                  // what is lit in that wall: its middle (z), half its width, from and to (y)
uniform vec3 pane_c[16];
uniform int panes = 0;
uniform vec4 tower = vec4(0.0);         // behind the north wall: its z, half its width, its height
uniform vec4 cloth[16];                 // wet cloth on its lines: from x, to x, z
uniform vec3 cloth_c[16];
uniform int cloths = 0;
uniform vec4 fire[4];                   // a flame in a bowl on legs: its foot (x, y, z), how high it burns
uniform int fires = 0;
uniform float lum = 0.05;               // how bright something white is out here at this hour (bn_land.gd air)

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
vec2 h2(vec2 p) { vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973)); q += dot(q, q.yzx + 33.33); return fract((q.xx + q.yz) * q.zy); }
float vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(h1(i), h1(i + vec2(1.0, 0.0)), f.x), mix(h1(i + vec2(0.0, 1.0)), h1(i + vec2(1.0, 1.0)), f.x), f.y);
}

// flags as they came: each point belongs to the nearest of a jittered lot; e: how far to the joint; g: the way there
void flags(vec2 m, out vec2 id, out float e, out vec2 g) {
	vec2 p = m / flag;
	vec2 i = floor(p);
	vec2 f = p - i;
	float best = 9.0;
	vec2 at = vec2(0.0);
	vec2 ib = vec2(0.0);
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 c = vec2(float(x), float(y));
			vec2 r = c + 0.5 + 0.82 * (h2(i + c) - 0.5) - f;
			float d = dot(r, r);
			if (d < best) { best = d; at = r; ib = c; }
		}
	}
	id = i + ib;
	e = 9.0;
	g = vec2(1.0, 0.0);
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			vec2 c = ib + vec2(float(x), float(y));
			vec2 r = c + 0.5 + 0.82 * (h2(i + c) - 0.5) - f;
			vec2 q = r - at;
			float l = dot(q, q);
			if (l > 1e-4) {
				q /= sqrt(l);
				float d = dot(0.5 * (at + r), q);
				if (d < e) { e = d; g = q; }
			}
		}
	}
	e *= flag;
}

// slabs in courses: no two courses equally deep, no two slabs equally long
void slabs(vec2 m, vec2 s, out vec2 id, out float e, out vec2 g) {
	float r = floor(m.y / s.y);
	float y0 = (r + 0.34 * (h1(vec2(r, 7.0)) - 0.5)) * s.y;
	float y1 = (r + 1.0 + 0.34 * (h1(vec2(r + 1.0, 7.0)) - 0.5)) * s.y;
	if (m.y < y0) { r -= 1.0; y1 = y0; y0 = (r + 0.34 * (h1(vec2(r, 7.0)) - 0.5)) * s.y; }
	else if (m.y > y1) { r += 1.0; y0 = y1; y1 = (r + 1.0 + 0.34 * (h1(vec2(r + 1.0, 7.0)) - 0.5)) * s.y; }
	float t = m.x / s.x + h1(vec2(r, 3.0));
	float c = floor(t);
	float x0 = c + 0.5 * (h1(vec2(c, r + 0.5)) - 0.5);
	float x1 = c + 1.0 + 0.5 * (h1(vec2(c + 1.0, r + 0.5)) - 0.5);
	if (t < x0) { c -= 1.0; x1 = x0; x0 = c + 0.5 * (h1(vec2(c, r + 0.5)) - 0.5); }
	else if (t > x1) { c += 1.0; x0 = x1; x1 = c + 1.0 + 0.5 * (h1(vec2(c + 1.0, r + 0.5)) - 0.5); }
	id = vec2(c, r) + 71.0;
	float a = (t - x0) * s.x;
	float b = (x1 - t) * s.x;
	float u = m.y - y0;
	float d = y1 - m.y;
	e = min(min(a, b), min(u, d));
	g = e == a ? vec2(-1.0, 0.0) : (e == b ? vec2(1.0, 0.0) : (e == u ? vec2(0.0, -1.0) : vec2(0.0, 1.0)));
}

// a ray from the water: what it meets in the yard, and whether it meets anything
vec4 over(vec2 p, vec3 r) {
	vec4 o = vec4(0.0);
	float best = 1e6;
	if (walls.w > 0.5) {
		if (tower.z > 0.0 && r.z < -1e-3) {
			float t = (tower.x - p.y) / r.z;
			float y = r.y * t;
			float half_w = tower.y * (1.0 - 0.30 * clamp(y / tower.z, 0.0, 1.0));
			o = vec4(vec3(1.3, 1.1, 1.0) * tops.w * lum, smoothstep(half_w + 0.3, half_w - 0.3, abs(p.x + r.x * t)) * smoothstep(tower.z + 0.5, tower.z - 0.5, y));
		}
		float tx = abs(r.x) > 1e-4 ? ((r.x > 0.0 ? walls.x : -walls.x) - p.x) / r.x : 1e6;
		float tz = abs(r.z) > 1e-4 ? ((r.z < 0.0 ? walls.y : walls.z) - p.y) / r.z : 1e6;
		best = min(tx, tz);
		float top = tx < tz ? tops.z : (r.z < 0.0 ? tops.x : tops.y);
		float y = r.y * best;
		float a = smoothstep(top + 0.12, top - 0.12, y);
		vec3 c = mix(vec3(1.0, 0.95, 0.92) * tops.w, vec3(0.085, 0.017, 0.013), smoothstep(top - 1.05, top - 0.95, y) * step(y, top));      // (its band of twigs)
		c *= lum;
		if (west.w > 0.5 && tx < tz && r.x < 0.0) {
			c = west.rgb * mix(1.0, 0.35, smoothstep(3.0, 9.0, y));
		}
		if (panes > 0 && tx < tz && r.x < 0.0) {
			float zz = p.y + r.z * best;
			for (int i = 0; i < panes; i++) {
				vec2 q = vec2(abs(zz - pane[i].x) - pane[i].y, abs(y - 0.5 * (pane[i].z + pane[i].w)) - 0.5 * (pane[i].w - pane[i].z));
				c = mix(c, pane_c[i], smoothstep(0.05, -0.05, max(q.x, q.y)));
			}
		}
		o = mix(o, vec4(c, 1.0), a);
	}
	for (int i = 0; i < cloths; i++) {
		float t = (cloth[i].z - p.y) / r.z;
		if (t > 0.0 && t < best) {
			vec2 q = vec2(p.x + r.x * t, r.y * t);
			float a = smoothstep(-0.03, 0.03, q.x - cloth[i].x) * smoothstep(-0.03, 0.03, cloth[i].y - q.x) * smoothstep(0.82, 0.90, q.y) * smoothstep(2.93, 2.87, q.y);
			if (a > 0.0) {
				float down = clamp((2.9 - q.y) / 2.05, 0.0, 1.0);
				o = mix(o, vec4(cloth_c[i] * lum * mix(1.15, 0.12, smoothstep(0.55, 1.0, down)), 1.0), a);
				best = mix(best, t, step(0.5, a));
			}
		}
	}
	for (int i = 0; i < fires; i++) {
		float t = dot(fire[i].xz - p, r.xz) / max(dot(r.xz, r.xz), 1e-5);
		if (t > 0.0 && t < best) {
			float x = length(p + r.xz * t - fire[i].xz) / fire[i].w;
			float y = (r.y * t - fire[i].y) / fire[i].w;
			o = mix(o, vec4(0.004, 0.003, 0.003, 1.0), step(-0.45, y) * step(y, 0.05) * smoothstep(0.80, 0.68, x));      // (the bowl)
			o = mix(o, vec4(vec3(3.2, 1.20, 0.22) * mix(1.25, 0.45, y), 1.0), step(0.0, y) * smoothstep(1.0, 0.5, x / max(0.50 * (1.0 - y * y), 0.02)));
		}
	}
	return o;
}

void fragment() {
	vec2 m = UV;
	vec2 dx = dFdx(UV);
	vec2 dy = dFdy(UV);
	float w = max(fwidth(UV.x), fwidth(UV.y)) + 1e-5;
	float near = clamp(0.030 / w, 0.0, 1.0);
	// which stone, and how far to its joint
	vec2 id;
	float e;
	vec2 g;
	float ax = abs(m.x);
	bool in_lane = lane.w > 0.5 && ax < lane.x && m.y > lane.y && m.y < lane.z;
	float line = 0.0;      // the pale line beside it
	float gut = 0.0;       // the gutter beside that
	if (lane.w > 0.5 && m.y > lane.y && m.y < lane.z) {
		line = step(lane.x, ax) * step(ax, lane.x + 0.24);
		gut = step(lane.x + 0.24, ax) * step(ax, lane.x + 0.52);
	}
	float smooth_k = 0.0;
	if (line > 0.5) {
		float c = floor(m.y / 1.4);
		float f = fract(m.y / 1.4) * 1.4;
		id = vec2(c, sign(m.x) * 5.0 + 300.0);
		float a = min(f, 1.4 - f);
		float b = min(ax - lane.x, lane.x + 0.24 - ax);
		e = min(a, b);
		g = e == a ? vec2(0.0, f < 0.7 ? -1.0 : 1.0) : vec2(sign(m.x) * (ax - lane.x < 0.12 ? -1.0 : 1.0), 0.0);
		smooth_k = 1.0;
	} else if (in_lane || dressed > 0.5) {
		slabs(m, slab, id, e, g);
		smooth_k = 1.0;
	} else {
		flags(m, id, e, g);
	}
	float h = h1(id + 3.7);
	float an = floor(h * 4.0) * 1.5707963 + (smooth_k > 0.5 ? 0.0 : 0.6 * h1(id + 9.1));
	mat2 R = mat2(vec2(cos(an), sin(an)), vec2(-sin(an), cos(an)));
	vec2 off = h2(id + 11.0);
	vec2 uv = R * (m / tile) + off;
	vec3 c = textureGrad(alb, uv, R * dx / tile, R * dy / tile).rgb;
	vec3 t = textureGrad(nrm, uv, R * dx / tile, R * dy / tile).rgb * 2.0 - 1.0;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(vec3(l), c, 0.5) * (line > 0.5 ? pale : tint);
	c *= 1.0 + 0.62 * (h1(id + 41.0) - 0.5);
	c *= 0.82 + 0.36 * vn(m * 0.11 + 5.0);
	vec2 sl = (vec2(t.x, -t.y) * R) * mix(0.75, 0.30, smooth_k);      // (back into the zone's axes)
	sl += (h2(id + 23.0) - 0.5) * mix(0.075, 0.035, smooth_k);      // no two lie quite level: this is what breaks a lantern's light from flag to flag
	float bev = (1.0 - smoothstep(0.0, mix(0.060, 0.020, smooth_k), e)) * near;
	sl += g * bev * mix(0.75, 0.50, smooth_k);
	float jw = mix(0.020, 0.009, smooth_k);
	float jn = (1.0 - smoothstep(jw, jw + max(w, 0.006), e)) * clamp(2.0 * jw / w, 0.0, 1.0);
	c = mix(c, vec3(0.010, 0.009, 0.009), jn);
	if (ring.w > 0.5) {      // (round the wheel the slabs are cut to it)
		float q = abs(length(m - ring.xy) - ring.z);
		c = mix(c, vec3(0.010, 0.009, 0.009), 1.0 - smoothstep(0.012, 0.012 + w, q));
	}
	// who goes where
	float wk = 0.0;
	for (int i = 0; i < ways; i++) {
		vec2 a = way[i].xy;
		vec2 d = way[i].zw - a;
		float s = clamp(dot(m - a, d) / max(dot(d, d), 1e-4), 0.0, 1.0);
		wk = max(wk, 1.0 - length(m - a - d * s) / wide[i]);
	}
	if (lane.w > 0.5 && m.y > lane.y && m.y < lane.z) {
		wk = max(wk, 1.0 - smoothstep(lane.x * 0.72, lane.x + 0.75, ax));
	}
	float n1 = vn(m * 0.31 + 3.0);
	float n2 = vn(m * 1.7 + 9.0);
	float n3 = vn(m * 7.3 + 1.0);
	float trod = smoothstep(-0.05, 0.42, wk + (n2 - 0.5) * 0.35);
	c = mix(c, c * 1.35 + 0.006, trod * 0.45);
	// water: where a flag has sunk, in the gutters, on what is dressed only a film
	// (it does not end with a flag, but runs out over the next: cut off along the joints it was a piece of glass laid on them)
	float low = n1 * 0.46 + vn(m * 0.83 + 21.0) * 0.30 + (h1(id + 57.0) - 0.5) * mix(0.12, 0.26, smooth_k) + jn * 0.07;
	float dd = low + 0.05 * trod - mix(0.80, 0.24, pools);
	float stood = -1.0;
	for (int i = 0; i < pooled; i++) {
		float r = length((m - pool[i].xy) / pool[i].zw);
		stood = max(stood, (1.0 - r) * min(pool[i].z, pool[i].w) * 0.35);
	}
	for (int i = 0; i < cloths; i++) {      // (what has run out of the cloths, and has not frozen yet)
		vec2 hw = vec2(max(0.5 * (cloth[i].y - cloth[i].x), 0.01), 0.42);
		stood = max(stood, (1.0 - length((m - vec2(0.5 * (cloth[i].x + cloth[i].y), cloth[i].z + 0.10)) / hw)) * 0.147);
	}
	dd = max(dd, stood + 0.10 * (n2 - 0.5) + 0.03 * (n3 - 0.5) - 0.02);
	dd += 0.05 * (l - 0.10) * near;      // (and what stands up in a stone stands out of it)
	float moist = smoothstep(-0.085, -0.005, dd);
	float film = smoothstep(0.0, 0.028, dd);
	film = max(film, gut * smoothstep(0.30, 0.42, n1 * 0.6 + 0.35));
	moist = max(moist, film);
	float damp = clamp(wet + 0.4 * trod + moist, 0.0, 1.0);
	c *= mix(1.0, 0.62, damp);
	c = mix(c, c * 0.50, moist);
	c = mix(c, c * 0.70, film);
	float ro = mix(mix(0.86, 0.62, smooth_k), mix(0.52, 0.34, smooth_k), damp) + 0.10 * (n3 - 0.5);
	ro = mix(ro, 0.24, moist * 0.6);
	ro = mix(ro, 0.035, film);
	sl *= 1.0 - 0.93 * film;
	sl += film * 0.006 * vec2(sin(m.x * 23.0 + TIME * 1.3 + n2 * 9.0), sin(m.y * 19.0 - TIME * 1.1 + n1 * 9.0));
	// bits
	float bk = 0.0;
	for (int i = 0; i < heaps; i++) {
		float d = length(m - heap[i].xy) / heap[i].z;
		bk = max(bk, heap[i].w * smoothstep(1.0, 0.15, d + 0.45 * (n2 - 0.5)));
	}
	float swept = 0.0;
	if (arc.w > 0.0) {
		vec2 d = m - arc.xy;
		float r = length(d);
		float al = acos(clamp(dot(d / max(r, 1e-3), normalize(arc_to.xy)), -1.0, 1.0));
		float along = smoothstep(arc_to.z, arc_to.z * 0.72, al + 0.10 * (n2 - 0.5));
		float side = (r - arc.z + 0.25 * (n1 - 0.5)) / arc.w;
		bk = max(bk, arc_to.w * along * smoothstep(1.0, 0.45, abs(side)));
		swept = along * smoothstep(arc.w * 0.6, -0.4, r - arc.z) * smoothstep(0.6, 1.6, r);
		// (behind it the broom's own lines)
		float ln = 0.5 + 0.5 * sin(r * 38.0 + 3.0 * vn(vec2(al * 5.0, r * 1.5)));
		c = mix(c, c * 1.45 + 0.010, swept * 0.5 * smoothstep(0.60, 0.95, ln) * clamp(0.05 / w, 0.0, 1.0));
	}
	bk *= 1.0 - 0.5 * trod;
	vec3 bt = texture(bits, m / bits_tile).rgb;
	float bl = dot(bt, vec3(0.3333)) / bits_mean;
	float bc = smoothstep(1.0 - bk, 1.12 - bk, bl * 0.42 + 0.30 * n3 + 0.05) * step(0.001, bk);
	// snow
	float q = 0.0;
	// (heaps the wind has made: long ovals with a torn edge. As boxes with soft corners they were sheets of paper to whoever looked down from the crown, from where the
	// grain that frays them close by is too fine to see)
	vec2 mw = m + 1.7 * (vec2(vn(m * 0.47 + 31.0), vn(m * 0.47 + 57.0)) - 0.5) + 0.7 * (vec2(vn(m * 1.9 + 13.0), vn(m * 1.9 + 71.0)) - 0.5);
	for (int i = 0; i < drifts; i++) {
		vec2 hw = drift[i].zw + 0.75;
		q = max(q, smoothstep(0.6, -1.1, (length((mw - drift[i].xy) / hw) - 1.0) * min(hw.x, hw.y)));
	}
	float dust = powder * (0.55 + 1.1 * smoothstep(0.35, 0.72, n1 * 0.62 + n2 * 0.38));
	dust += 0.24 * powder / 0.34 * (1.0 - smoothstep(0.0, 0.075, e)) * near * step(0.001, powder);      // (it stays longest in the joints)
	q = max(q * 1.05, dust) + (n2 - 0.5) * 0.22 + (n3 - 0.5) * 0.20;
	// (where water stands it is thin; but it lies over the joints, and does not end with a slab)
	float sunk = smoothstep(-0.06, 0.16, n1 * 0.46 + vn(m * 0.83 + 21.0) * 0.30 - mix(0.80, 0.24, pools));
	q -= 0.62 * trod + 0.45 * swept + 0.40 * sunk + 0.20 * film + 0.30 * gut + 1.1 * smoothstep(-0.12, 0.04, stood);
	// (it thins out in grains, and where it is thinnest it is wet and grey. With a clean edge it was paper)
	vec3 sg = texture(snow, m / 0.83 + 0.37).rgb;
	q += 1.4 * (sg.g - textureLod(snow, m / 0.83, 9.0).g) * near + 0.10 * (vn(m * 19.0) - 0.5) * near;
	float slush = smoothstep(0.20, 0.42, q);
	float cover = smoothstep(0.40, 0.58, q);
	vec3 tr = texture(tread, m / 2.6 + 0.2 * h2(floor(m / 9.0))).rgb;
	float print = smoothstep(0.10, 0.42, tr.g);
	cover *= mix(1.0, print, smoothstep(-0.55, 0.05, wk) * near);
	vec3 sn = texture(snow, m / 2.6).rgb * vec3(0.90, 0.87, 0.86);
	slush *= mix(1.0, print, smoothstep(-0.55, 0.05, wk) * near);
	c = mix(c, vec3(0.105, 0.108, 0.112), 0.55 * slush);
	ro = mix(ro, 0.30, 0.7 * slush);
	vec3 st = texture(snow_n, m / 2.6).rgb * 2.0 - 1.0;
	vec3 out_c = mix(c, bt / bits_mean * bits_c, bc);
	ro = mix(ro, 0.85, bc);
	sl = mix(sl, vec2(n3 - 0.5, n2 - 0.5) * 0.5, bc);
	out_c = mix(out_c, sn, cover);
	ro = mix(ro, 0.80, cover);
	sl = mix(sl, vec2(st.x, -st.y) * 0.45, cover);
	ALBEDO = out_c;
	ROUGHNESS = clamp(ro, 0.03, 1.0);
	SPECULAR = mix(0.5, 0.25, max(cover, bc));
	METALLIC = 0.0;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(sl.x, 1.0, sl.y)), 0.0)).xyz);
	float mir = max(film, 0.8 * moist) * (1.0 - cover) * (1.0 - bc);
	if (mir > 0.01 && (walls.w > 0.5 || cloths > 0)) {
		vec3 r = (INV_VIEW_MATRIX * vec4(reflect(normalize(VERTEX), NORMAL), 0.0)).xyz;
		r.y = max(r.y, 0.004);
		vec4 o = over(m, r);
		RADIANCE = vec4(o.rgb, o.a * mir);
	}
}
