// A LINE OF THE SONG (cd_kit.song): the letters of data/song.png raised a little, gilt or glazed, on a ground of glaze or stone, and behind them a scroll that runs through the whole band.
// UV is the sheet's; a line stands a whole number of sheets to the left of its place there (eight at least), a stretch without letters far to the right, each so that the scroll runs on
// from what is beside it. What lies nearer is no part of a band and has no scroll.
uniform sampler2D ink : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D ground : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 sheet = vec2(3960.0, 2664.0);
uniform float row = 133.2;
uniform float high = 0.5;               // how high the band is, metres
uniform float tile = 1.4;
uniform vec3 tint = vec3(0.05, 0.12, 0.42);
uniform vec3 letter = vec3(0.80, 0.52, 0.16);
uniform float letter_metal = 1.0;
uniform float ground_metal = 0.0;
uniform float rough = 0.22;
uniform float rise = 1.6;
uniform float edge = 0.0;               // a gilt line along the band's head and foot (its share of the height)
uniform sampler2D scroll : filter_linear_mipmap_anisotropic, repeat_enable;      // (tools/make_vine.py: four band heights long; red: stems and leaves, green: flowers)
uniform float vines = 0.0;
uniform vec3 vine : source_color = vec3(0.1);
uniform vec3 bud : source_color = vec3(0.6);
const float ROUND = 4.05;               // (cd_kit.gd VINE)

float at(vec2 u, vec2 gx, vec2 gy) { return textureGrad(ink, vec2(u.x < 1.0 ? fract(u.x) : 2.0, u.y), gx, gy).r; }

void fragment() {
	vec2 e = vec2(1.5) / sheet;
	vec2 gx = dFdx(UV);
	vec2 gy = dFdy(UV);
	float a = at(UV, gx, gy);
	float w = max(fwidth(UV.x) * sheet.x, 1.0);
	vec4 n = vec4(at(UV + vec2(e.x, 0.0), gx, gy), at(UV - vec2(e.x, 0.0), gx, gy), at(UV + vec2(0.0, e.y), gx, gy), at(UV - vec2(0.0, e.y), gx, gy));
	vec2 g = vec2(n.x - n.y, n.z - n.w) * 1.4;
	float v = fract(UV.y * sheet.y / row);
	float b = edge > 0.0 ? 1.0 - smoothstep(0.0, 0.02, abs(abs(v - 0.5) - (0.5 - edge * 0.5)) - edge * 0.12) : 0.0;
	vec2 m = UV * sheet / row * high;
	vec3 t = texture(ground, m / tile).rgb * tint * 1.6;
	bool band = vines > 0.0 && UV.y > 0.0 && UV.y < 1.0 && (UV.x < -7.0 || UV.x > 60.0);
	float k = max(smoothstep(0.30, 0.55, band ? max(a, max(max(n.x, n.y), max(n.z, n.w))) : a), b);      // (before a scroll the letters are written with a broader pen)
	if (band) {
		vec2 r = sheet / row / vec2(ROUND, 1.0);
		vec2 s = textureGrad(scroll, vec2(UV.x * r.x, v), gx * r, gy * r).rg;
		vec2 far = vec2(11.0 / sheet.x, 0.0);
		float near = at(UV, gx + far, gy + far.yx * sheet.x / sheet.y);      // (and leaves the ground clear round them)
		s *= vines * (1.0 - 0.92 * clamp(near / 0.24, 0.0, 1.0));
		t = mix(mix(t, vine, s.r), bud, s.g);
	}
#ifdef BARE
	k = 1.0;
#endif
	ALBEDO = mix(t, letter, k);
	METALLIC = mix(ground_metal, letter_metal, k);
	ROUGHNESS = mix(rough, 0.30, k);
	NORMAL_MAP = vec3(clamp(0.5 - g * rise * 0.5 / max(1.0, w * 0.5), 0.0, 1.0), 1.0);
	NORMAL_MAP_DEPTH = 1.0;
	SPECULAR = 0.5;
#ifdef BARE
	ALPHA = clamp((a - 0.42) / max(fwidth(a), 0.02) + 0.5, 0.0, 1.0);
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ALPHA_ANTIALIASING_EDGE = 0.3;
	ALPHA_TEXTURE_COORDINATE = UV * sheet;
#endif
}
