shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A PICTURE IN TILE OR IN PAINT (godot/citadel/tools/art.js). tess: the size of its tesserae in metres (each has one colour, its own tilt and its own
// firing; far off they run together into the picture); 0: painted on plaster. One colour of the art is GOLD and shines as metal.
// UV: 0..1 over the whole picture (sn_kit.panel, cd_kit.plate with `pic`), or in metres (`metres`: it repeats every `size`).
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;      // the ground it is on: its unevenness
uniform vec2 size = vec2(4.0);
uniform bool metres = false;
uniform float tess = 0.0;
uniform float sat = 0.88;
uniform vec3 tint = vec3(0.92);
uniform float rough = 0.55;
uniform float age = 0.25;
uniform float glow = 0.0;
uniform vec3 metal = vec3(1.15, 1.25, 2.2);      // (what GOLD is multiplied by: gilding; or bronze)
const vec3 GOLD = vec3(0.694, 0.376, 0.0144);

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void fragment() {
	vec2 uv = metres ? UV / size : vec2(fract(UV.x), UV.y);
	vec2 gx = metres ? dFdx(UV) / size : dFdx(UV);
	vec2 gy = metres ? dFdy(UV) / size : dFdy(UV);
	vec2 p = uv * size;
	float px = max(length(gx * size), length(gy * size));
	vec3 c = textureGrad(alb, uv, gx, gy).rgb;
	float r = rough;
	vec3 n = vec3(0.5, 0.5, 1.0);
	float grout = 0.0;
	float one = 0.5;
	if (tess > 0.0) {
		float near = 1.0 - smoothstep(0.35, 1.0, px / tess);
		vec2 q = p / tess;
		q.x += 0.5 * mod(floor(q.y), 2.0);
		vec2 id = floor(q);
		vec2 f = fract(q);
		vec2 mid = (id + 0.5 - vec2(0.5 * mod(id.y, 2.0), 0.0)) * tess / size;
		vec3 c1 = textureGrad(alb, mid, vec2(0.0), vec2(0.0)).rgb;
		one = h1(mod(id, 512.0));
		c = mix(c, c1 * (0.80 + 0.40 * one), near);
		vec2 e = min(f, 1.0 - f);
		grout = (1.0 - smoothstep(0.04, 0.10, min(e.x, e.y))) * near;
		n.xy += (vec2(h1(id + 3.0), h1(id + 9.0)) - 0.5) * 0.16 * near;
		r = mix(0.30, 0.16 + 0.14 * one, near);
	}
	float g = 1.0 - smoothstep(0.10, 0.24, distance(c, GOLD * (tess > 0.0 ? 0.80 + 0.40 * one : 1.0)));
	float gr = texture(grain, p / 2.4).r;
	float slow = textureLod(grain, p * 0.021 + 0.37, 5.0).r;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(vec3(l), c, sat) * tint * mix(1.0, clamp(0.55 + 0.9 * gr * slow * 2.0, 0.6, 1.25), age);
	ALBEDO = mix(mix(c, GOLD * metal, g), vec3(0.10, 0.09, 0.08), grout);
	METALLIC = g * (1.0 - grout);
	ROUGHNESS = mix(mix(r, 0.30, g), 0.9, grout) + (tess > 0.0 ? 0.0 : 0.15 * (gr - 0.5));
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 1.0;
	SPECULAR = tess > 0.0 ? 0.6 : 0.3;
	EMISSION = ALBEDO * glow;
}
