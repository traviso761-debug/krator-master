shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE HIDE OF A LARGE BEAST (2026-12-28, cd_beast.gd). Where a thing has its picture's place, these have something else: UV.x, how open the point lies (0 at the bottom of a
// fold, 1 on a ridge); UV.y, what it is of: 0 hide, 1 horn, -1 bare and wet, as round the eye and the nose. The picture itself is laid on from three sides, in the piece's own metres.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.3;
uniform vec3 tint = vec3(0.20, 0.155, 0.115);
uniform vec3 horn = vec3(0.225, 0.160, 0.098);
uniform vec3 bare = vec3(0.140, 0.082, 0.066);
uniform vec3 dirt = vec3(0.030, 0.021, 0.015);
uniform vec3 dust = vec3(0.330, 0.285, 0.225);
uniform float tile = 0.46;
uniform float nscale = 1.1;
uniform float wet = 0.0;
varying vec3 at;
varying vec3 nl;
varying vec3 ax;
varying vec3 ay;
varying vec3 az;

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
	vec3 c = texture(alb, p.zy).rgb * w.x + texture(alb, p.xz + 0.37).rgb * w.y + texture(alb, p.xy + 0.71).rgb * w.z;
	vec3 tx = texture(nrm, p.zy).xyz * 2.0 - 1.0;
	vec3 ty = texture(nrm, p.xz + 0.37).xyz * 2.0 - 1.0;
	vec3 tz = texture(nrm, p.xy + 0.71).xyz * 2.0 - 1.0;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float slow = dot(textureLod(alb, p.xy * 0.21 + p.z * 0.17, 3.0).rgb, vec3(0.2126, 0.7152, 0.0722)) / mean_l - 1.0;
	float open = UV.x;
	float hoof = smoothstep(0.30, 0.70, UV.y);
	float raw = smoothstep(0.10, 0.95, -UV.y);
	vec3 h = tint * mix(1.0, clamp(l, 0.25, 1.9), 0.85) * (1.0 + 0.55 * slow);
	vec3 o = horn * mix(1.0, clamp(l, 0.3, 1.8), 0.60) * (1.0 + 0.8 * slow);
	h = mix(h, bare * clamp(0.55 + 0.45 * l, 0.4, 1.4), raw * (0.75 + 0.25 * smoothstep(-0.1, 0.2, slow)));
	c = mix(h, o, hoof);
	float deep = smoothstep(0.86, 0.38, open);
	c = mix(c, dirt, deep * mix(0.86, 0.75, hoof));
	c = mix(c, dust * clamp(0.6 + 0.4 * l, 0.4, 1.3), smoothstep(0.93, 1.0, open) * smoothstep(0.1, 0.9, n.y * 0.5 + 0.5) * 0.34 * (1.0 - raw) * (1.0 - wet));      // (what stands out has the road on it)
	c *= mix(1.0, 0.46, wet);
	ALBEDO = c;
	vec3 t = vec3(0.0, tx.y, tx.x) * w.x + vec3(ty.x, 0.0, ty.y) * w.y + vec3(tz.x, tz.y, 0.0) * w.z;
	n = normalize(n + t * nscale * mix(1.0, 0.45, hoof));
	NORMAL = normalize(normalize(ax) * n.x + normalize(ay) * n.y + normalize(az) * n.z);
	ROUGHNESS = mix(mix(mix(0.82, 0.58, hoof), 0.46, raw), 0.26, wet * 0.8);
	SPECULAR = mix(0.28, 0.5, max(raw, wet));
	AO = mix(0.35, 1.0, smoothstep(0.2, 0.9, open));
	AO_LIGHT_AFFECT = 0.35;
}
