shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;
// THE CITADEL'S PAINT. A colour here is a ground stone in lime, put on by somebody on a ladder, coat over coat: it lies in clouds, thick and dark in one place, thin and
// pale in the next, and where hands and weather get at it the coat below shows. Out of doors (`pour`; cd_mats.gd `weathered`) the rain has drawn it down the wall and
// left the dust of the last ledge behind. The same for polished lime and for lacquer, which wear in their own ways.
// UV in metres (sn_kit.gd). Everything slow is read off the picture itself, large and blurred.
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float tile = 2.4;
uniform vec3 tint = vec3(0.5);                 // linear: the pigment
uniform float mean_l = 0.5;                    // the picture's own mean
uniform vec3 below = vec3(0.50, 0.41, 0.30);   // the coat under it
uniform float flake = 0.45;                    // how readily that shows
uniform float cloud = 0.6;                     // how far the pigment varies
uniform float brush = 0.8;                     // how much of the picture's own drawing is left
uniform float pour = 0.0;
uniform vec3 silt = vec3(0.27, 0.21, 0.155);
uniform float nscale = 0.5;
uniform float rough_mul = 1.0;
uniform float rough_add = 0.0;
uniform float rough_min = 0.2;
uniform float spec = 0.35;
uniform vec3 smoke = vec3(0.0);                // lamps burn under it: from this height (the zone's metres) it is brown, from that it is black; how much
uniform float arm = 0.0;                       // ... and somebody scrubs it as high as they reach: so far apart are the places they stood in (metres)
uniform vec3 rub = vec3(0.0);                  // large animals lean on it and scrape along: from this height to that one, and how much of the paint is gone
uniform float hand = 0.0;                      // so high (metres) people go along it with a hand: there it is darker, and smooth
uniform vec4 lift = vec4(0.0);                 // painted from a scaffold, plank by plank, each time with more lime in the pot: the lowest lift ends at x (the zone's metres), the others are y high, z of them in all; w: how far a brush strays where two meet
uniform vec3 pale = vec3(0.6);                 // ... and this is the topmost
varying float side;
varying float tall;
varying float along;

const vec3 L = vec3(0.2126, 0.7152, 0.0722);

void vertex() {
	side = 1.0 - smoothstep(0.35, 0.8, abs(NORMAL.y));
	tall = VERTEX.y;
	along = VERTEX.x + VERTEX.z;
}

vec3 pot(float n) {
	float r = fract(sin(n * 12.9898 + 4.1) * 43758.5453) - 0.5;
	float t = clamp((n + r * 0.55 * step(0.5, n) * step(n, lift.z - 1.5)) / max(1.0, lift.z - 1.0), 0.0, 1.0);
	return exp(mix(log(tint + 1e-4), log(pale), t));
}

void fragment() {
	vec2 uv = UV / tile;
	float l = dot(texture(alb, uv).rgb, L) / mean_l;
	float c1 = dot(textureLod(alb, uv * 0.117 + 0.31, 3.2).rgb, L) / mean_l - 1.0;
	float c2 = dot(textureLod(alb, uv.yx * 0.041 + 0.67, 3.6).rgb, L) / mean_l - 1.0;
	float slow = clamp(c1 * 2.6 + c2 * 2.2, -0.75, 0.75);
	float thin = smoothstep(1.10, 1.75, l + slow * 0.55);
	vec3 dye = tint;
	float twice = 0.0;
	float ran = 0.0;
	if (lift.z > 0.5) {
		float stray = lift.w * (sin(along * 0.83 + 0.6) * sin(along * 0.31 + 2.0) + 0.5 * sin(along * 5.3) * sin(along * 1.9 + 1.0) + 1.1 * (l - 1.0) + 2.0 * c1);
		float e = clamp((tall + stray - lift.x) / lift.y + 1.0, 0.0, lift.z - 0.001);
		float n = floor(e);
		float f = (e - n) * lift.y;
		float soft = max(fwidth(tall) * 1.2, 0.006);
		dye = mix(pot(max(0.0, n - 1.0)), pot(n), n > 0.5 ? smoothstep(0.0, soft, f) : 1.0);
		twice = n > 0.5 ? exp(-f / 0.055) * (1.0 - smoothstep(0.05, 0.4, soft)) : 0.0;      // (where the upper coat goes over the lower one's edge it lies double)
		float d = lift.y - f;
		float drip = dot(textureLod(alb, vec2(along * 0.37, n * 0.37 + 0.13), 3.0).rgb, L) / mean_l - 1.0;
		ran = n < lift.z - 1.5 ? smoothstep(0.02, 0.20, drip) * (1.0 - smoothstep(0.0, 0.10 + 3.2 * max(drip, 0.0), d)) : 0.0;
		dye = mix(dye, pot(min(n + 1.0, lift.z - 1.0)), ran * 0.55);
		dye *= 1.0 - 0.20 * twice;
	}
	vec3 c = dye * mix(1.0, clamp(l, 0.35, 1.7), brush) * (1.0 + slow * cloud * (slow > 0.0 ? 0.85 : 0.70));
	vec3 older = mix(below, dye * 1.45 + vec3(0.035), 0.55);      // (last year's coat, mostly: the sun has had it, but it was the same colour)
	c = mix(c, older * clamp(0.62 + 0.38 * l, 0.6, 1.1), thin * flake);
	float r = texture(rgh, uv).r;
	if (pour > 0.0) {
		float run = dot(textureLod(alb, vec2(uv.x * 0.83 + 0.13, uv.y * 0.052), 1.6).rgb, L) / mean_l;
		float fine = dot(textureLod(alb, vec2(uv.x * 2.9, uv.y * 0.11 + 0.4), 1.0).rgb, L) / mean_l;
		float wet = smoothstep(0.96, 0.66, run * 0.6 + fine * 0.4 + slow * 0.25) * side * pour;
		c = mix(c, c * silt * 2.2 + silt * 0.05, wet * 0.75);
		c = mix(c, vec3(dot(c, L)) * 1.12, 0.06 * pour * clamp(0.5 + slow, 0.0, 1.0));      // (and the sun has had the rest)
		r = mix(r, 1.0, wet * 0.5);
	}
	if (smoke.z > 0.0) {
		float tongue = dot(textureLod(alb, vec2(uv.x * 1.3 + 0.2, uv.y * 0.10), 1.0).rgb, L) / mean_l - 1.0;
		float high = tall;
		if (arm > 0.0) {
			// (as far as an arm reaches, whoever is scrubbing: no two stand alike, no two are of a height, and nobody rubs a line)
			float u = along / arm + 0.22 * sin(along * 1.31) + 0.13 * sin(along * 2.87 + 1.0) + slow * 0.35;
			float f = fract(u) - 0.5;
			float r = fract(sin(mod(floor(u), 4096.0) * 12.9898 + 1.7) * 43758.5453);
			high += arm * arm * f * f * 0.34 + 0.17 * r * (1.0 - 4.0 * f * f) + slow * 0.10;
		}
		float s = clamp((high - smoke.x) / (smoke.y - smoke.x) + slow * 0.16 + tongue * 0.22, 0.0, 1.0) * smoke.z;
		c *= mix(vec3(1.0), vec3(0.42, 0.285, 0.175), smoothstep(0.0, 0.55, s));
		c = mix(c, vec3(0.0110, 0.0088, 0.0068) * (0.75 + 0.5 * l), smoothstep(0.28, 1.0, s));
		r = mix(r, 0.60, s);
	}
	if (rub.z > 0.0) {
		float b = smoothstep(rub.x - 0.10, rub.x + 0.30, tall + slow * 0.22) * (1.0 - smoothstep(rub.y - 0.45, rub.y + 0.08, tall + slow * 0.30));
		float line = dot(textureLod(alb, vec2(uv.x * 0.11 + 0.2, uv.y * 1.7), 0.5).rgb, L) / mean_l * 0.6 + dot(textureLod(alb, vec2(uv.x * 0.31, uv.y * 4.1 + 0.4), 0.5).rgb, L) / mean_l * 0.4;
		float gone = smoothstep(1.18, 0.74, line - slow * 0.25 + 0.50 * (1.0 - b)) * smoothstep(0.02, 0.35, b);
		c = mix(c, below * clamp(0.55 + 0.45 * l, 0.4, 1.3) * (0.80 + 0.40 * line * 0.5), gone * rub.z);
		c *= 1.0 - 0.22 * b * rub.z;
		r = mix(r, 0.46, b * 0.7 * rub.z);
	}
	if (hand > 0.0) {
		float d = (-UV.y - hand - 0.045 * sin(UV.x * 0.9 + 1.0) - slow * 0.07) / 0.060;
		float b = exp(-0.5 * d * d) * side * smoothstep(-0.45, 0.55, c1 * 3.0 + 0.40 * sin(UV.x * 1.3) + 0.15 * sin(UV.x * 3.7)) * clamp(0.55 + 0.45 * l, 0.0, 1.2);
		c *= mix(vec3(1.0), vec3(0.50, 0.42, 0.33), b * 0.50);
		r = mix(r, 0.40, b * 0.7);
	}
	ALBEDO = c;
	NORMAL_MAP = texture(nrm, uv).rgb;
	NORMAL_MAP_DEPTH = nscale;
	ROUGHNESS = clamp(r * rough_mul + rough_add + thin * flake * 0.35 - slow * 0.10, rough_min, 1.0);
	SPECULAR = spec;
}
