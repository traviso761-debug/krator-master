shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE VAULT of the Hall of the Decree between its ribs: lime, a little smoked toward the crown, and on it lines of soot-black that follow the ribs inward, one
// inside the other, until there is no room for another. The ribs go in plan from springing to springing, one bay on or two, either way (cd_z_decree.gd
// _vault draws them by the same rule); how far a point is from the nearest of them is measured on the vault, not on the plan, so a line is as wide
// at the foot as at the crown.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.6;
uniform vec3 tint = vec3(0.80, 0.775, 0.72);
uniform float half_ = 9.65;
uniform float bay = 8.8;
uniform float start = -22.0;
uniform float gap = 0.24;
uniform float wide = 0.017;
uniform vec3 pen = vec3(0.060, 0.052, 0.046);
varying vec3 at;
varying vec3 up;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
float n2(vec2 p) { vec2 i = floor(p); vec2 f = p - i; f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h1(i), h1(i + vec2(1, 0)), f.x), mix(h1(i + vec2(0, 1)), h1(i + vec2(1, 1)), f.x), f.y); }

void vertex() { at = VERTEX; up = NORMAL; }

void fragment() {
	float cy = max(abs(normalize(up).y), 0.06);
	vec3 gx = dFdx(at);
	vec3 gy = dFdy(at);
	float d = 1e3;
	float px = 1.0;      // (how much farther from the rib the next pixel is: along a line hardly at all)
	for (int i = 0; i < 4; i++) {
		float m = i == 0 ? -2.0 : (i == 1 ? -1.0 : (i == 2 ? 1.0 : 2.0));
		float ph = (at.z - start) / bay - m * (at.x + half_) / (2.0 * half_);
		vec2 way = vec2(-m / (2.0 * half_), 1.0 / bay);
		float g = length(vec2(way.x * cy, way.y));
		float q = abs(ph - floor(ph + 0.5)) / g;
		if (q < d) {
			d = q;
			px = length(vec2(dot(gx.xz, way), dot(gy.xz, way))) / g + 1e-5;
		}
	}
	float e = d - 0.20;      // (from the rib's edge)
	float n = max(floor(e / gap + 0.5), 1.0);
	float wd = wide * (1.0 + 0.5 * step(n, 1.0));
	float ln = clamp((wd * 0.5 - abs(e - n * gap)) / px + 0.5, 0.0, min(1.0, wd / px));
	ln = mix(ln, wide / gap, smoothstep(0.45, 1.0, px / gap)) * step(0.0, e);
	vec2 uv = at.xz / 2.8;
	vec3 t = texture(alb, uv).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float cloud = 0.90 + 0.20 * n2(at.xz * 0.55) * (0.6 + 0.8 * n2(at.xz * 2.3 + 5.0));
	float smoke = 0.24 * smoothstep(17.5, 24.0, at.y) * (0.7 + 0.6 * n2(at.xz * 0.8 + 21.0));
	vec3 c = tint * mix(1.0, l, 0.5) * cloud * mix(vec3(1.0), vec3(0.62, 0.52, 0.40), smoke);
	c = mix(c, pen * (0.8 + 0.4 * n2(at.xz * 3.1)), ln * 0.92);
	ALBEDO = c;
	ROUGHNESS = 0.80;
	SPECULAR = 0.3;
	NORMAL_MAP = texture(nrm, uv).xyz;
	NORMAL_MAP_DEPTH = 0.18;
}
