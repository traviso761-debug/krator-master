shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// STONE LAID IN STONE: a mask's red, green and blue are three stones let into a fourth, a thread of brass where two meet. The mask is a little
// blurred and its edge is found again here, so a line is sharp at any distance. UV 0..1 over the picture, or metres (it repeats every `size`).
uniform sampler2D mask : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb0 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D alb3 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh0 : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(4.0);
uniform bool metres = false;
uniform vec4 tile = vec4(2.4);
uniform vec3 t0 = vec3(1.0);
uniform vec3 t1 = vec3(1.0);
uniform vec3 t2 = vec3(1.0);
uniform vec3 t3 = vec3(1.0);
uniform vec4 rough = vec4(0.18, 0.12, 0.14, 0.16);
uniform float slab = 1.1;               // the ground's slabs (0: none)
uniform float brass = 0.008;            // the thread, metres
uniform float vary = 0.10;
uniform float worn = 0.0;               // how dull a floor many have walked on has grown
uniform float calm = 0.35;
uniform vec3 mean0 = vec3(0.8);
uniform float same = 0.0;               // 1: the green stone is the ground's own, sawn into the same slabs, in another colour (t2)
uniform float lie = 0.0;                // no two slabs lie quite level
uniform float spec = 0.5;

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

void fragment() {
	vec2 uv = metres ? UV / size : vec2(fract(UV.x), UV.y);
	vec2 gx = metres ? dFdx(UV) / size : dFdx(UV);
	vec2 gy = metres ? dFdy(UV) / size : dFdy(UV);
	vec2 p = uv * size;
	float px = max(length(gx * size), length(gy * size)) + 1e-5;
	vec3 m = textureGrad(mask, uv, gx, gy).rgb;
	vec3 gm = max(sqrt(dFdx(m) * dFdx(m) + dFdy(m) * dFdy(m)), vec3(0.06));
	vec3 k = smoothstep(0.0, 1.0, clamp((m - 0.5) / gm * 0.55 + 0.5, 0.0, 1.0));
	k = mix(k, m, smoothstep(0.008, 0.045, px));      // (far off or at grazing angles a mask stays its smooth mip average instead of stepping)
	vec3 d = abs(m - 0.5) / gm * px;
	float e = min(d.r, min(d.g, d.b));
	float ln = (1.0 - smoothstep(brass * 0.5, brass * 0.5 + px * 1.25, e)) * clamp(brass / max(px, brass), 0.0, 1.0) * (1.0 - smoothstep(0.014, 0.050, px));
	vec2 id = slab > 0.0 ? floor(p / slab) : vec2(0.0);
	float h = h1(id + 5.0);
	float a = floor(h * 4.0) * 1.5707963;
	mat2 R = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a)));
	vec2 off = vec2(h1(id + 11.0), h1(id + 23.0));
	vec2 q0 = R * p / tile.x + off;
	vec3 c0 = mix(textureGrad(alb0, q0, R * gx * size / tile.x, R * gy * size / tile.x).rgb, mean0, calm) * t0 * (1.0 + (h - 0.5) * 2.0 * vary);
	vec3 c = c0;
	float ro = rough.x * (0.7 + 0.6 * textureGrad(rgh0, q0, gx * size / tile.x, gy * size / tile.x).r);
	c = mix(c, texture(alb1, p / tile.y).rgb * t1, k.r);
	c = mix(c, same > 0.5 ? c0 / t0 * t2 : texture(alb2, p / tile.z).rgb * t2, k.g);
	c = mix(c, texture(alb3, p / tile.w).rgb * t3, k.b);
	ro = mix(mix(mix(ro, rough.y, k.r), rough.z, k.g), rough.w, k.b);
	if (slab > 0.0) {
		vec2 f = fract(p / slab);
		vec2 s = min(f, 1.0 - f) * slab;
		float j = (1.0 - smoothstep(0.002, 0.002 + px, min(s.x, s.y))) * clamp(0.004 / px, 0.0, 1.0) * (1.0 - max(k.r, max(same > 0.5 ? 0.0 : k.g, k.b)));
		c *= 1.0 - 0.55 * j;
		ro += 0.3 * j;
		NORMAL = normalize(NORMAL + (TANGENT * (h1(id + 31.0) - 0.5) + BINORMAL * (h1(id + 47.0) - 0.5)) * lie * (1.0 - max(k.r, k.b)));
	}
	ALBEDO = mix(c, vec3(0.62, 0.40, 0.13), ln);
	METALLIC = ln;
	ROUGHNESS = clamp(mix(ro, 0.3, ln) + worn, 0.05, 1.0);
	SPECULAR = spec;
}
