shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// THE GARDEN'S LEAVES, on cards (the library's card.* sets: one plant, or a sheet of nine; the whole part of UV.x says which). As the Sanctum's
// (sanctum/shaders/sn_leaf.gdshader), and three things more: `dye` and `pull` bring any plant's green to the storey's own; so much light goes through a
// leaf (`back`) that a lamp set among them is seen in all of them; and they can lie down: `lie` is where they were touched (x, z in the world), how far
// the fright has got, and how low they go.
#define SMOOTH 1
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 grid = vec2(3.0, 3.0);
uniform vec3 tint = vec3(1.0);
uniform float sat = 1.0;
uniform vec3 dye = vec3(0.34, 1.24, 0.26);
uniform float pull = 0.55;
uniform float pin = 0.0;
uniform float sway = 0.02;
uniform float back = 2.0;
uniform float cut = 0.36;
uniform vec4 lie = vec4(0.0);

float h1(float n) { return fract(sin(n * 12.9898 + 4.1) * 43758.5453); }

// (the clock, asked for through a function. The engine holds a lamp's shadow until something in its light changes, and takes a thing for changed in every frame as
// soon as its shader reads TIME inside vertex() itself: every lamp in reach of one leaf then draws its whole shadow again, sixty times a second, and that of a room
// next door as well. Asked for like this, the leaf moves and its shadow stays where it was: a centimetre, which nobody has ever seen)
float clock() { return TIME; }

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (lie.w > 0.0) {
		float f = lie.w * smoothstep(lie.z, lie.z - 0.6, distance(w.xz, lie.xy));
		VERTEX.y *= mix(1.0, 0.20, f);
		VERTEX.xz *= 1.0 + 0.30 * f;
	}
	float k = pin > 1.5 ? UV.y * UV.y : (pin > 0.5 ? (1.0 - UV.y) : 1.0);
	float ph = w.x * 0.7 + w.z * 0.9 + w.y * 0.35;
	float t = clock();
	VERTEX += vec3(sin(t * 0.8 + ph), 0.35 * sin(t * 1.3 + ph * 1.7), cos(t * 0.7 + ph * 1.3)) * sway * k;
}

void fragment() {
	float id = floor(UV.x);
	vec2 u = vec2(clamp(fract(UV.x), 0.012, 0.988), clamp(UV.y, 0.012, 0.988));
	vec2 c = floor(vec2(h1(id) * grid.x, h1(id + 17.0) * grid.y));
	vec2 gx = dFdx(vec2(UV.x, UV.y)) / grid;
	vec2 gy = dFdy(vec2(UV.x, UV.y)) / grid;
	float far = max(length(gx), length(gy)) * 1024.0;
	float hold = min(1.0, 14.0 / max(far, 1e-3));
	vec4 t = textureGrad(alb, (c + u) / grid, gx * hold, gy * hold);
	float l = dot(t.rgb, vec3(0.2126, 0.7152, 0.0722));
	vec3 own = mix(vec3(l), t.rgb, sat);
	ALBEDO = mix(own, dye * l, pull) * tint * (0.70 + 0.60 * h1(id + 5.0));
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
	BACKLIGHT = ALBEDO * back;
	ROUGHNESS = 0.55;
	SPECULAR = 0.30;
#if SMOOTH == 1
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = max(cut - 0.25, 0.02);
	ALPHA_ANTIALIASING_EDGE = 0.25;
	ALPHA_TEXTURE_COORDINATE = UV / grid * vec2(textureSize(alb, 0)) * hold;
#else
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = cut;
#endif
}
