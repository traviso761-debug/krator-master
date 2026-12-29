shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// ONE FIELD OF THE SKY, DRAWN EVERY NIGHT (the Observatory, ls_z_hours.gd). `eye` 0: the drawings, one to a night, ink on paper; `eye` 1: the same field as it stands in the glass, or by
// day whatever the glass has been turned to (`view`). In every one of them the same points stand where they stood; one does not.
// UV.x: which night (its whole part: 0 is the last) and how far across; UV.y down it, 0..1.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D signs : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D view : source_color, filter_linear_mipmap;
uniform int eye = 0;
uniform float day = 0.0;
uniform float bright = 1.0;
uniform float cells = 6.0;
uniform vec4 way = vec4(0.62, 0.40, -0.0335, 0.0125);      // where the one stands on the last night, and how far it has come from night to night

float h1(vec2 p) { vec3 q = fract(vec3(p.xyx) * 0.1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }

float sign_at(int id, vec2 q, vec2 gx, vec2 gy) {
	if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { return 0.0; }
	id = id == 3 ? 14 : id;
	vec2 at = (vec2(float(id % 8), float(id / 8)) * 64.0 + 6.0 + q * 52.0) / 512.0;
	return textureGrad(signs, at, gx * 52.0 / 512.0, gy * 52.0 / 512.0).r;
}

void fragment() {
	float id = floor(UV.x + 1e-4);
	vec2 u = vec2(UV.x - id, UV.y);
	vec2 gx = dFdx(UV);
	vec2 gy = dFdy(UV);
	float px = max(length(gx), length(gy));
	vec2 c = eye == 1 ? u : (u - vec2(0.5, 0.455)) / 0.86 + 0.5;      // (on the paper the field is a circle with a margin, and room under it for a word)
	float s = eye == 1 ? 1.0 : 1.0 / 0.86;
	float r = length(c - 0.5) * 2.0;
	vec2 g = c * cells;
	vec2 gi = floor(g);
	float dots = 0.0;
	float soft = 0.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 q = gi + vec2(float(x), float(y));
			float a = h1(q + 11.0);
			if (a < 0.30) { continue; }
			vec2 at = (q + vec2(0.12) + 0.76 * vec2(h1(q + 23.0), h1(q + 37.0))) / cells;
			float mag = pow(h1(q + 51.0), 2.4);
			float d = length(c - at);
			float wob = eye == 1 ? 1.0 + 0.22 * sin(TIME * (7.0 + 9.0 * a) + a * 60.0) : 1.0;      // (they twinkle. The one does not)
			float R = mix(0.0032, 0.0105, mag);
			dots = max(dots, (1.0 - smoothstep(R, R + px * s, d)) * wob);
			soft += exp(-d * d / (R * R * 1.6)) * (0.20 + 1.1 * mag) * wob;
		}
	}
	vec2 one = way.xy - way.zw * id;
	float d1 = length(c - one);
	float ring = 1.0 - smoothstep(0.0030, 0.0030 + px * s, abs(d1 - 0.034));
	if (eye == 1) {
		vec3 v = texture(view, vec2(u.x, u.y)).rgb;
		vec3 night = vec3(0.0010, 0.0014, 0.0026) + vec3(0.86, 0.92, 1.0) * soft * 0.55 + vec3(1.0, 0.80, 0.52) * exp(-d1 * d1 / 0.00007) * 1.5;
		vec3 o = mix(night, v, day) * bright * (1.0 - smoothstep(0.93, 1.0, r));
		ALBEDO = vec3(0.0);
		EMISSION = o;
		ROUGHNESS = 1.0;
		SPECULAR = 0.0;
	} else {
		vec3 t = texture(alb, u * 0.6 + vec2(h1(vec2(id, 1.0)), h1(vec2(id, 2.0)))).rgb;
		vec3 p = vec3(0.66, 0.59, 0.46) * mix(0.74, 1.10, dot(t, vec3(0.3333))) * mix(1.0, 0.80, clamp(id / 30.0, 0.0, 1.0));      // (the older the browner)
		float ink = r < 1.0 ? dots : 0.0;
		ink = max(ink, (1.0 - smoothstep(0.0035, 0.0035 + px, abs(r - 1.0) * 0.43)) * 0.7);
		ink = max(ink, r < 1.0 ? 1.0 - smoothstep(0.0075, 0.0075 + px * s, d1) : 0.0);
		float h = 0.030;
		vec2 w = (u - vec2(0.10, 0.925)) / h;
		float n = floor(w.x / 1.05);
		if (n >= 0.0 && n < 5.0 + floor(h1(vec2(id, 5.0)) * 9.0)) { ink = max(ink, 0.85 * sign_at(int(h1(vec2(n, id + 9.0)) * 40.0), vec2(w.x / 1.05 - n, w.y), gx / h, gy / h)); }
		p = mix(p, vec3(0.045, 0.034, 0.030), clamp(ink, 0.0, 1.0) * 0.9);
		p = mix(p, vec3(0.36, 0.035, 0.018), (r < 1.0 ? ring : 0.0) * 0.9);      // (somebody has gone over them with red afterwards)
		ALBEDO = p;
		ROUGHNESS = 0.85;
		SPECULAR = 0.2;
	}
}
