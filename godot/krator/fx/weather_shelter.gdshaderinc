// Shelters for the weather cover (weather_cover.gdshader): boxes under which nothing the weather leaves shows (a room,
// a cave mouth, a cart's bed). From QZVFX Weather 1.1.0 (weather_smooth/core/weather_shelter.gdshaderinc), CC0
// (godot/krator/fx/LICENSES.md). KWeatherCover.set_shelters() fills the arrays: four vectors a box that turn a world
// point into the box's own -1..1 space, at most 8 boxes.

uniform vec3 shelter[32];
uniform int shelter_count = 0;
uniform float shelter_soft[8];

// 1 in the open, 0 inside a shelter, easing across the soft edge at its sides. `ragged` (about -0.5..0.5) wobbles the edge.
float open_sky(vec3 p, float ragged) {
	float open = 1.0;
	for (int i = 0; i < shelter_count; i++) {
		int k = i * 4;
		vec3 at = shelter[k] * p.x + shelter[k + 1] * p.y + shelter[k + 2] * p.z + shelter[k + 3];
		if (abs(at.y) < 1.0) {
			vec2 per_meter = vec2(length(vec3(shelter[k].x, shelter[k + 1].x, shelter[k + 2].x)),
					length(vec3(shelter[k].z, shelter[k + 1].z, shelter[k + 2].z)));
			vec2 past = (abs(at.xz) - 1.0) / per_meter;
			float away = length(max(past, vec2(0.0))) + min(max(past.x, past.y), 0.0);
			float soft_edge = shelter_soft[i] + 0.001;
			open = min(open, smoothstep(-0.35 * soft_edge, soft_edge, away + ragged * soft_edge));
		}
	}
	return open;
}
