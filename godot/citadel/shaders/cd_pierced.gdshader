shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// A GLOBE OF PIERCED BRASS WITH A FLAME IN IT. UV: how far round (0..1), and the latitude (-0.5 the lowest point, 0.5 the highest). Rows of stars with eight points cut through
// the sheet, and small round holes between them. Through a hole one looks at the flame only if one looks through the middle of the globe; past it one sees the far wall, dimly
// lit. The sheet has a thickness, and its cut edge is bright.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mean_l = 0.4;
uniform vec3 tint = vec3(0.60, 0.38, 0.14);
uniform vec3 glow = vec3(1.0, 0.58, 0.24);
uniform float energy = 2.6;
uniform float metal = 1.0;            // (0: the skin of a gourd)
uniform vec2 cells = vec2(20.0, 10.0);

float star(vec2 p, float r) {      // < 0 inside: two squares, one turned
	p = abs(p);
	return min(max(p.x, p.y) * 1.41421, p.x + p.y) - r;
}

// the sheet at angle a, latitude l (radians): x < 0 in a hole; y: from the nearest star's edge
vec2 sheet(vec2 q) {
	float dl = PI / cells.y;
	float row = floor(q.y / dl);
	float mid = (row + 0.5) * dl;
	float da = TAU / cells.x;
	float w = cos(mid - PI * 0.5) * da;      // how wide a cell is at this latitude
	float s = mod(row, 2.0) * 0.5;
	vec2 c = vec2((fract(q.x / da + s) - 0.5) * w, q.y - mid);
	float r = min(0.112, w * 0.36);
	float a = star(c, r);
	vec2 e = vec2((fract(q.x / da + s + 0.5) - 0.5) * w, c.y);
	float b = length(e) - min(0.030, w * 0.10);
	float f = length(vec2(e.x, abs(c.y) - dl * 0.36)) - min(0.018, w * 0.06);
	return vec2(min(a, min(b, f)), a);
}

void fragment() {
	vec2 q = vec2(UV.x * TAU, (UV.y + 0.5) * PI);
	float fr = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float px = max(fwidth(q.y), 0.0005);
	vec2 o = sheet(q);
	vec3 v = vec3(dot(VIEW, TANGENT), dot(VIEW, BINORMAL), max(fr, 0.15));
	vec2 back = sheet(q - v.xy / v.z * 0.045 * vec2(1.0 / max(0.2, sin(q.y)), 1.0));
	float hole = smoothstep(px, -px, o.x);
	float deep = smoothstep(px, -px, back.x);
	float far = smoothstep(0.05, 0.16, px);      // from afar: so much of the sheet is gone
	float open = mix(hole * deep, 0.20, far);
	float edge = mix(hole * (1.0 - deep), 0.06, far);
	float sn = sqrt(max(0.0, 1.0 - fr * fr));
	float hot = exp(-sn * sn / 0.030);
	float warm = exp(-sn * sn / 0.30);
	float fl = 1.0 + 0.05 * sin(TIME * 8.7 + NODE_POSITION_WORLD.x * 3.0) + 0.04 * sin(TIME * 5.1 + NODE_POSITION_WORLD.z * 2.0);
	vec2 m = vec2(q.x, q.y) * 0.35;
	vec3 t = texture(alb, m).rgb;
	float l = dot(t, vec3(0.2126, 0.7152, 0.0722)) / mean_l;
	float line = smoothstep(0.012 + px, 0.012, abs(o.y - 0.045)) * (1.0 - far);      // a line cut round every star, and dirt in it
	vec3 brass = tint * mix(1.0, l, 0.5) * (1.0 - 0.55 * line);
	float shut = 1.0 - clamp(open + edge, 0.0, 1.0);
	ALBEDO = brass * shut + brass * edge * 0.8;
	EMISSION = glow * energy * fl * (open * (0.035 + 0.22 * warm + 3.2 * hot) + edge * (0.10 + 0.5 * warm));
	METALLIC = shut * metal;
	ROUGHNESS = mix(0.36, 0.60, line);
	NORMAL_MAP = texture(nrm, m).rgb;
	NORMAL_MAP_DEPTH = 0.25;
	SPECULAR = 0.5;
}
