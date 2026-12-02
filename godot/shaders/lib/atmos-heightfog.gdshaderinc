// The shader library: hook 'atmos-heightfog' (godot/README.md, "The shader library"; krator/khooks.gd). The twin of the
// KHOOK layer 'atmos-heightfog' (core/atmos/host/89-atmos-j-heightfog.js ATMOS.heightFog: the air's fog thinning with
// height above a reference, its sun lobe, the valley mist), which three.js must splice into every lit material's fog
// chunk. In Godot the fog is the renderer's, not the material's: the Environment's height fog and volumetric fog and the
// air's mist (krator/kair.gd, shaders/air_mist.gdshader) reach every surface with no code in its shader. So this include
// is deliberately empty: a record naming the layer resolves, and nothing is added per material. Owed (GODOT-PLAN.md
// Phase 3): the page's fog settings (falloff, reference, sun and sky shares) carried to KAir from the export's atmos
// section, so the two fogs match by number rather than by eye.
#ifndef K_ATMOS_HEIGHTFOG
#define K_ATMOS_HEIGHTFOG
#endif
