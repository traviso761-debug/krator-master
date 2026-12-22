// THE AIR NEAR THE GROUND (Sierra Water's aerial.js, MIT; godot/THIRD_PARTY_NOTICES.md), for the volumetric fog: a
// world-wide FogVolume whose density follows Sierra's two-scale profile over the ground under the eye,
//   0.64 * exp2(-0.089 h) + 0.36 * exp2(-0.55 h)   (h: metres over floor_y, wavering 0.65 m with a slow undulation),
// so the veil is thickest between the trunks and the low ground, where the sun's shafts show. It is integrated in the
// engine's froxels, which read the sun's shadow map: the shafts are shadowed, not a glow laid over the frame.
// xanadu/xa_look.gd frame() sets the amounts each frame (dens_a, dens_b: 1/m at the floor; 0 is off).
shader_type fog;

uniform float dens_a = 0.0;   // the 11 m layer (exp2 scale 1/0.089)
uniform float dens_b = 0.0;   // the 1.8 m layer (exp2 scale 1/0.55)
uniform float floor_y = 0.0;  // the ground under the eye, this scene's y
uniform vec3 tint : source_color = vec3(1.0);

void fog() {
	vec3 p = WORLD_POSITION;
	float und = sin(0.187 * p.x + 0.054 * p.z - 0.212 * TIME) + 0.55 * sin(0.33 * p.z - 0.12 * p.x + 0.18 * TIME);
	float h = max(p.y - floor_y - 0.65 * und, 0.0);
	DENSITY = dens_a * exp2(-0.089 * h) + dens_b * exp2(-0.55 * h);
	ALBEDO = tint;
}
