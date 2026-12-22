# Third-party notices (Godot side)

Code and ideas taken from other projects into `godot/`, with their licences. Assets (models, textures, sounds) bought or
downloaded are listed with the assets themselves (`godot/assets/third-party/`), not here.

## Ideas only (no code copied)

These projects were read (2026-12-17, the add-on evaluation) and the ideas below were written again in Krator's own code. No
code, shader or asset of theirs is in the repository. They are listed as a courtesy.

| Project | Licence | Idea | Where in Krator |
|---|---|---|---|
| SunshineClouds2 2.7, (c) 2025 David House (github.com/Bonkahe/SunshineClouds2) | MIT | temporal accumulation of the cloud march; clouds composited against the scene's depth | `krator/sky_screen_clouds.gd`, `shaders/sky_clouds_ta.gdshader`, `shaders/sky_clouds_front.gdshader` |
| godot-road-generator 0.9.5, (c) 2024 Moo-Ack! Productions | MIT | the intersection n-gon; lanes as paths agents follow; flattening the terrain under roads | `krator/kways.gd`, `esper/es_town.gd` `_junction_patch`, `krator/kroad_grade.gd` |
| Terrain3D 1.1.0, (c) 2023-2026 Cory Petkovsek, Roope Palmroos and contributors | MIT | a control map: the ground's material choice baked per texel and read once | see `HANDOFF-OPEN-WORLD-PERF-2026-12-14.md`, 2026-12-17 control-map section |
| COGITO 1.2.0, (c) 2023 Phazorknight (github.com/Phazorknight/Cogito) | MIT | one interaction contract (an interactable component, one picker on the player); locks with keys and a lockpick model; readables; carry and throw; loot tables; actions gated on an attribute; an action map with gamepad prompts; a quest runtime | `krator/interact/` (`kinteract.gd`, `kinteractable.gd`, `klock.gd`, `kloot.gd`, `kcarry.gd`, `kinput.gd`), `krator/quest/kquest_run.gd`. No Cogito asset (its Quaternius models, its sounds, its icons) was taken |

## Code derived from other projects

Formulas and constants carried into Krator's own code from the projects below. Each licence asks that its notice go with
substantial copies, so it is given in full.

### Sierra Water (Rehan), MIT

Read 2026-12-21 at commit 263fa89 (`https://git.patch.gg/rehan/sierra-water.git`, shown at
https://patch.gg/rehan/sierra-water); evaluated in `godot/ADDON-EVAL-SIERRA-WATER.md`. Written again for Godot (its code is
Three.js GLSL and JavaScript); what came across:

| What | From (Sierra's file) | Where in Krator |
|---|---|---|
| Water's unpolarised dielectric Fresnel (n = 1.333) | `src/optics.js` `filmFresnel` | `shaders/lib/water_sierra.gdshaderinc` `ws_fresnel` |
| The glitter lobe's widening with distance (alpha .028 over 8-50 m) and its 1.21:1 stretch along the wind | `src/optics.js` `directSun` | `ws_glint_rough`, water_still / water_flow `glint_k` |
| The two-band lake spectrum: band peaks, spreads and RMS slopes, the k^-4 tail with its low-k cutoff and taper, capillary dispersion | `src/spectrum.js` `waveBands`, `waveSeeds`, `dispersion` | `tools/bake_lake_waves.py` (its output `shaders/tex/lake_waves*.png`) |
| Caustics as the inverse Jacobian of the refracted sun's map, regularised | `src/caustics.js` `bedFocus` | `ws_caustic` |
| The reflection's footprint blur (a mip from the ray's spread) | `src/optics.js` `riverMirror` | `ws_ssr` |
| The forward-scattering air near the ground: the two-scale height profile (.64 exp2(-.089h) + .36 exp2(-.55h)) with its slow undulation, and a sharper forward lobe at a low sun (2026-12-22) | `src/aerial.js` | `shaders/air_ground_fog.gdshader`, `xanadu/xa_look.gd` `_shafts` |
| Two layers blended by the difference of their luminance (2026-12-22) | `src/landscape.js` (the pebble blend) | `esper/es_ground.gdshader` `lum_blend` |
| Foliage at distance: the mip bias from -0.26 to +0.19 over 33-120 m and the far crown's dimmed direct light (2026-12-22) | `src/forest.js` | `shaders/foliage.gdshader` `fol_dist_k` |
| Contact shade under rocks (the idea: Sierra bakes a horizon AO; Krator draws an analytic ellipsoid occlusion per instance) (2026-12-22) | `tools/rock-shade.mjs` | `shaders/rock_contact_ao.gdshader`, `krator/rock_contact_ao.gd` |
| The foam lace: seeded noise back-traced through a stack of vortex stream functions (sizes, steps and step lengths), its edges, strands and flecks (2026-12-22) | `tools/foam_field.py` | `tools/bake_foam_lace.py` (its output `shaders/tex/foam_lace.png`, Krator's own bake from seeded noise), water_flow `lace_k` |

No Sierra art or data texture (its foliage atlas, foam field, contact maps; CC BY 4.0) and no Poly Haven map is in the
repository. If one is ever taken, credit it as "Sierra Water by Rehan", linking the block and CC BY 4.0, with the changes noted.

```
MIT License

Copyright (c) 2026 Rehan and Sierra Water contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

### Swash (Zicore), MIT

Read 2026-12-22 at commit 339d120 (https://github.com/Zicore/swash); evaluated in `godot/ADDON-EVAL-SWASH.md`. Written
again for Godot (its code is TypeScript and WGSL); what came across:

| What | From (Swash's file) | Where in Krator |
|---|---|---|
| The adaptive resolution's rules: half-second median windows, the GPU load against the budget, CPU-bound frames left alone, three steps of 3/4 the pixels, a predicted load before a step up, patience that doubles and halves, a hold after a change | `src/app/resolution.ts` | `krator/res_governor.gd`, `tests/look/res_governor_test.gd` |
| A foam texture equalised so a threshold is an area covered; fine foam's albedo about 0.66 | `docs/notes` (the foam notes), `src/shaders/foam.wgsl` | `tools/bake_foam_lace.py`, water_flow's lace branch (`lace_k`) |

```
MIT License

Copyright (c) 2026 Zicore

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
