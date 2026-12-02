// The shader library: hook 'atmos-cloudshade' (godot/README.md, "The shader library"; krator/khooks.gd). The twin of the
// KHOOK layer 'atmos-cloudshade-<porosity>' (core/atmos/host/89-atmos-h-skyhost.js ATMOS.cloudShade; on every lit material
// the biome core makes since V8, 2026-11-24, through BIO.cloudShade in core/biome/30-core-foliage.js): the sky's clouds
// shade each directional light along its own direction, and the rain darkens the surface by its porosity. The maths is
// shaders/atmos_cloudshade.gdshaderinc (generated from ATMOS.cloudShadeGLSL() by godot/tools/atmos_sky.js), on the
// atmosphere's global uniforms; a shader takes it as
//   ATTENUATION *= atmCloudShade((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, normalize((INV_VIEW_MATRIX * vec4(LIGHT, 0.0)).xyz));
// in light(). terrain.gdshader and (through lib/khorizon) grass_sward.gdshader draw it today; foliage, bark and the library
// surface do not yet (GODOT-PLAN.md Phase 3, "owed"), nor the rain's darkening by porosity (the export keeps the porosity
// in the material record's hookLayers).
#ifndef K_ATMOS_CLOUDSHADE
#define K_ATMOS_CLOUDSHADE
#include "res://shaders/atmos_cloudshade.gdshaderinc"
#endif
