// A LINE OF THE SONG (cd_kit.song): the letters of data/song.png raised a little, gilt or glazed, on a ground of glaze or stone. UV is the sheet's.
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

float at(vec2 u) { return texture(ink, u).r; }

void fragment() {
	vec2 e = vec2(2.2) / sheet;
	float a = at(UV);
	float w = max(fwidth(UV.x) * sheet.x, 1.0);
	vec2 g = vec2(at(UV + vec2(e.x, 0.0)) - at(UV - vec2(e.x, 0.0)), at(UV + vec2(0.0, e.y)) - at(UV - vec2(0.0, e.y)));
	float v = fract(UV.y * sheet.y / row);
	float b = edge > 0.0 ? 1.0 - smoothstep(0.0, 0.02, abs(abs(v - 0.5) - (0.5 - edge * 0.5)) - edge * 0.12) : 0.0;
	float k = max(smoothstep(0.30, 0.55, a), b);
	vec2 m = UV * sheet / row * high;
	vec3 t = texture(ground, m / tile).rgb;
#ifdef BARE
	k = 1.0;
#endif
	ALBEDO = mix(t * tint * 1.6, letter, k);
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
