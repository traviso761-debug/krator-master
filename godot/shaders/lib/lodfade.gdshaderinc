// The shader library: hook 'lodfade' (godot/README.md, "The shader library"; krator/khooks.gd). The twin of the KHOOK
// layer 'lodfade' (core/biome/20-core-kit.js BIO.lodFade, BIO.LODFADE_GLSL: a chunked item's or bucket's rows dithered out
// over the last fraction of their range and collapsed past it). Godot already draws it, outside this table: lib/lod.gdshaderinc's
// klod() (included by foliage.gdshader and bark.gdshader, its instance uniforms set per chunk node by KratorWorld._lod_rows
// from the export's lod.ranges, lod.fade and lod.loose) and GeometryInstance3D.visibility_range_fade_mode on the nodes
// (krator/biome_import.gd). lod.gdshaderinc has no include guard and declares instance uniforms, so it is not pulled in
// here: this include is deliberately empty, and a record naming the layer resolves without a second copy of klod.
// Owed (GODOT-PLAN.md Phase 3): the library surface (library_body.gdshaderinc) takes no klod yet, so a library-shaded
// record with this layer draws to its node's visibility range without the dither.
#ifndef K_LODFADE
#define K_LODFADE
#endif
