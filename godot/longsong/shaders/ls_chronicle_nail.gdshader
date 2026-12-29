shader_type spatial;
render_mode cull_back;
// THE NAILS IN THE COUNCIL'S FLOOR (chronicle). Each belongs to a day of the year, and is rubbed up on that day by whoever comes by: this spring's shine, the more the nearer they are to
// today, and the ones that are still to come have had a year to go brown in. So one sees from the door how far the year has got.
// A nail is a panel (sanctum/sn_kit.gd: u's whole part is its number), and they are laid in four rows: where the light went out and where it came back, in spring; the same in autumn.
//   base    the first nail's number
//   first   the first day of spring's rows, and of autumn's, counted from the day the game begins
//   count   how many days a row has, in spring and in autumn
//   done    the last day whose nail has been rubbed: of those where the light went out, and of those where it came back
uniform float base = 0.0;
uniform vec2 first = vec2(-41.0, 142.0);
uniform vec2 count = vec2(77.0, 77.0);
uniform vec2 done = vec2(-1.0, -1.0);
uniform vec3 brown = vec3(0.105, 0.056, 0.026);
uniform vec3 gold = vec3(0.90, 0.62, 0.26);

void fragment() {
	float id = floor(UV.x);
	vec2 p = (vec2(UV.x - id, UV.y) - 0.5) * vec2(2.0, -2.0);
	float px = 2.0 * max(fwidth(UV.x), fwidth(UV.y));
	float r = length(p);
	if (r > 1.0 + 0.30 * px) { discard; }
	float n = id - base;
	bool autumn = n > 2.0 * count.x - 0.5;
	if (autumn) { n -= 2.0 * count.x; }
	float c = autumn ? count.y : count.x;
	float row = floor((n + 0.25) / c);
	float day = (autumn ? first.y : first.x) + n - row * c;
	float age = mod((row < 0.5 ? done.x : done.y) - day + 0.25, 365.0);
	float b = exp(-age / 34.0);
	float near = clamp(1.3 - px, 0.0, 1.0);      // (from far off it is a dot, and has no shape)
	float q = min(r, 1.0) * 0.80 * near;
	NORMAL = normalize((TANGENT * p.x + BINORMAL * p.y) * 0.80 * near + NORMAL * sqrt(max(1.0 - q * q, 0.05)));
	ALBEDO = mix(brown, gold, b) * (1.0 - 0.8 * near * smoothstep(0.78, 0.97, r));
	METALLIC = mix(0.30, 0.66, b);
	ROUGHNESS = mix(0.58, 0.19, b);
	SPECULAR = 0.5;
}
