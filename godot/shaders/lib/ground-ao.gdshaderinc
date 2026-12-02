// The shader library: hook 'ground-ao' (godot/README.md, "The shader library"; krator/khooks.gd). The twin of the biome
// core's M4 grounding (core/biome/30-core-foliage.js BIO._groundHook, GRAPHICS-TERRAIN-PROPOSAL section 6, 2026-11-23):
// an instanced rock, rod or log rooted on the ground carries aGrY, the drawn ground's height under it (+10000; 0 means
// none), and its vertices darken by their world height over it, BIO.GROUND_AO.lo (.72) at the ground to 1 at .h (.35 m).
// It is a hook in the material's own slot, not a KHOOK layer; core/biome/42-core-export.js names it by its mark
// (userData.grHook). No Godot shader draws it yet: the export does not carry aGrY per instance (GODOT-PLAN.md Phase 3,
// "owed"). This include holds the term as a pure function, for the shader that takes it once the attribute travels.
#ifndef K_GROUND_AO
#define K_GROUND_AO

// the albedo's factor at height h (m) over the ground under the instance (three: diffuseColor.rgb *= mix(lo, 1.0,
// smoothstep(0.0, hh, vGr)); vGr 1000 where the instance has no ground height): lo at the ground, 1 at hh metres and above
float ground_ao(float h, float lo, float hh) {
	return mix(lo, 1.0, smoothstep(0.0, hh, h));
}
#endif
