shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// WHAT HAS BEEN CUT OUT OF ONE PIECE (tools/make_carved.py, cd_thrones.gd). Where a thing has its picture's place, these have something else: UV.x, how open the point lies (0 at the
// bottom of a cut, 1 on an edge); UV.y, which of two stuffs it is of. The picture is laid on from three sides, in the piece's own metres, its grain along y (or along x: `lies`).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform vec3 tint : source_color = vec3(0.5);
uniform vec3 low : source_color = vec3(0.12);           // what has gathered in the cuts
uniform vec3 rub : source_color = vec3(0.6);            // what comes out where hands have been
uniform vec3 other : source_color = vec3(0.6);          // the second stuff
uniform float sat = 0.5;
uniform float sat2 = 0.5;                               // of the picture's own colour, in the second stuff
uniform float tile = 0.8;
uniform float nscale = 0.6;
uniform float deep = 0.62;                              // below this it is `low`
uniform float edge = 0.86;                              // above this it is `rub`
uniform float worn = 0.8;
uniform float metal = 0.0;
uniform float rough = 0.6;
uniform float rough2 = 0.6;
uniform float spec = 0.4;
uniform float strong = 0.8;                             // how much of the picture's light and dark
uniform bool lies = false;
uniform float hewn = 0.0;                               // the second stuff is the first one's inside: the picture drawn out into a grain, and no bark on it
varying vec3 at;
varying vec3 nl;
varying vec3 ax;
varying vec3 ay;
varying vec3 az;
const vec3 L = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	at = VERTEX;
	nl = NORMAL;
	ax = (MODELVIEW_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xyz;
	ay = (MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz;
	az = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 1.0, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(nl);
	vec3 w = pow(abs(n), vec3(5.0));
	w /= w.x + w.y + w.z;
	vec3 p = at / tile;
	vec2 a = lies ? p.yz : p.zy, b = lies ? p.zx : p.xz, d = lies ? p.yx : p.xy;
	vec3 c = texture(alb, a).rgb * w.x + texture(alb, b + 0.37).rgb * w.y + texture(alb, d + 0.71).rgb * w.z;
	vec3 tx = texture(nrm, a).xyz * 2.0 - 1.0;
	vec3 ty = texture(nrm, b + 0.37).xyz * 2.0 - 1.0;
	vec3 tz = texture(nrm, d + 0.71).xyz * 2.0 - 1.0;
	float l = dot(c, L) / mean_l;
	vec3 hue = mix(vec3(1.0), c / max(dot(c, L), 1e-3) * dot(vec3(1.0), L), sat);
	float lum = mix(1.0, clamp(l, 0.15, 2.0), strong);
	float slow = dot(textureLod(alb, p.xy * 0.17 + p.z * 0.13, 4.0).rgb, L) / mean_l - 1.0;
	float open = UV.x;
	float two = smoothstep(0.35, 0.65, UV.y);
	vec2 bite = vec2(0.0);
	vec3 one = tint * hue * lum * (1.0 + 0.5 * slow);
	vec3 sec = other * mix(vec3(1.0), c / max(dot(c, L), 1e-3) * dot(vec3(1.0), L), sat2) * lum * (1.0 + 0.5 * slow);
	if (hewn > 0.5) {
		vec3 q = vec3(at.x * 3.1, at.y * 0.16, at.z * 3.1);
		vec3 g = texture(alb, lies ? vec2(at.z * 3.1, at.x * 0.16) : q.zy).rgb * w.x + texture(alb, lies ? vec2(at.z * 3.1, at.x * 0.16) : at.xz * 1.3).rgb * w.y + texture(alb, lies ? vec2(at.y * 3.1, at.x * 0.16) : q.xy).rgb * w.z;
		float gl = clamp(dot(g, L) / mean_l, 0.3, 1.7);
		sec = other * mix(1.0, gl, 0.55) * (1.0 + 0.35 * slow);
		// what an adze leaves: shallow bites, each with an edge above
		vec2 h = vec2(at.x * w.z + at.z * (w.x + w.y), at.y * (w.x + w.z) + at.x * w.y) / vec2(0.075, 0.11);
		h.x += 0.5 * mod(floor(h.y), 2.0) + 0.23 * sin(floor(h.y) * 4.7);
		vec2 q2 = fract(h) - 0.5;
		bite = q2 * vec2(0.20, 0.34);
		sec *= 0.80 + 0.32 * smoothstep(-0.5, 0.42, q2.y) - 0.18 * smoothstep(0.40, 0.5, max(abs(q2.x), abs(q2.y)));
	}
	vec3 col = mix(one, sec, two);
	float cut = 1.0 - smoothstep(deep - 0.22, deep + 0.10, open);
	col = mix(col, low * mix(1.0, lum, 0.5), cut * 0.85);
	float hand = smoothstep(edge - 0.05, edge + 0.07, open + 0.05 * (l - 1.0) + 0.10 * slow) * worn * (1.0 - two);
	col = mix(col, rub * hue * lum, hand);
	ALBEDO = col;
	vec3 t = vec3(0.0, tx.y, tx.x) * w.x + vec3(ty.x, 0.0, ty.y) * w.y + vec3(tz.x, tz.y, 0.0) * w.z;
	if (lies) { t = vec3(0.0, tx.x, tx.y) * w.x + vec3(ty.y, 0.0, ty.x) * w.y + vec3(tz.y, tz.x, 0.0) * w.z; }
	n = normalize(n + t * nscale * (1.0 - hewn * 0.9 * two) + (vec3(bite.x, bite.y, 0.0) * w.z + vec3(0.0, bite.y, bite.x) * w.x + vec3(bite.y, 0.0, bite.x) * w.y) * two);
	NORMAL = normalize(normalize(ax) * n.x + normalize(ay) * n.y + normalize(az) * n.z);
	METALLIC = metal * (1.0 - two) * (1.0 - hand * 0.9) * (1.0 - cut * 0.55);
	ROUGHNESS = clamp(mix(mix(rough, rough2, two), 0.75, cut * 0.7) + 0.10 * (1.0 - lum), 0.05, 1.0);
	SPECULAR = spec;
	AO = mix(0.30, 1.0, smoothstep(0.15, 0.85, open));
	AO_LIGHT_AFFECT = 0.35;
}
