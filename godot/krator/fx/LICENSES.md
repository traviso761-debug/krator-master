# Licences of the effects in `godot/krator/fx/`

Read from each page on 2026-12-15 (the page states the licence of its code; godotshaders.com's default is CC0 unless the
author picks another).

| Effect | Files | Source | Author | Licence | Notes |
|---|---|---|---|---|---|
| Ground crack | `crack.gdshaderinc`, `ground_crack.gdshader`, `ground_crack_overlay.gdshader` | https://godotshaders.com/shader/ground-crack-shader-spreading-decal/ | gennai (https://gennai.itch.io), 2026-11-27 | **MIT** | Keep the copyright and permission notice (it is in `crack.gdshaderinc`, which both shaders include). MIT allows commercial use. |
| Parallax ice | `parallax_ice.gdshader` | https://godotshaders.com/shader/parallax-ice-for-fake-depth-to-plane-meshes/ | NekotoArts, 2021 (updated 2026-11-06) | **CC0 1.0** | The overlay blend is u/lexpartizan's, posted in the same code. The page recommends ambientCG Ice003/Ice002 textures (CC0); not used yet (README, "Textures owed"). |
| Raymarched fire | `spatial_fire.gdshader` | https://godotshaders.com/shader/spatial-fire-raymarched/ | Dari0us, 2025-08-03 (v2.0) | **CC0 1.0** | Example project: https://github.com/Dari0us/Godot-Spatial-Fire-Raymarched |
| 3D lightning | `lightning.gdshader` | https://godotshaders.com/shader/3d-lightning-shader/ | Loop_Box, 2026-05-01 | **CC0 1.0** | The page says it is a 3D version of FencerDevLog's 2D lightning shader. |
| Aurora | `aurora.gdshaderinc` | **written for Krator**, not a port | | Krator's own | See below. |
| Weather cover (wet, rain puddles and rings, snow, sand, ash, frost) | `weather_cover.gdshader`, `weather_shelter.gdshaderinc` | QZVFX Weather 1.1.0 (`weather_smooth/core/weather_cover.gdshader`, `weather_shelter.gdshaderinc`), the zip in the owner's Downloads | QZVFX | **CC0 1.0** | The pack's README: "CC0: use it in personal, educational and commercial projects without credit." Only the two shaders are taken; the textures and the node (`weather_cover.gd`) are Krator's. |

## The other packs in Downloads (2026-12-15)

Of the QZVFX packs only `water3d`, `weather` and `skies` state a licence (CC0; `skies`' moon image is MIT from Sky3D).
The other 21 QZVFX packs (fire, explosions, ice, lightning, portal, character, blood, grass, psx and the rest), EffectBlocks v4
and PolyBlocks carry no licence in the zip: their code is not used here until their store pages are checked. goCloth is
a paid licence that allows compiled distribution only.

## The aurora: not taken from the page (owner to decide)

The godotshaders.com "Aurora sky shader" (BluePhoenix1, 2026-07-04) is marked CC0, but its header says it is converted
from the Shadertoy shader https://www.shadertoy.com/view/XtGGRt ("Auroras" by nimitz), and its functions (`tri`, `tri2`,
`trinoise2d`, the marching loop) are that shader's. Shadertoy shaders are CC BY-NC-SA 3.0 unless their author says
otherwise, and nimitz's shaders carry that licence in their own headers. A conversion cannot make it CC0, so the code
is very likely under a non-commercial, share-alike licence.

So none of its code is used. `aurora.gdshaderinc` is an independent aurora (layered curtains on wandering lines, rays
stacked from an along-curtain noise, night-gated by the sky model's sun), written 2026-12-15 for Krator. If the owner wants
the page's look exactly, that needs nimitz's permission, or a ruling that Krator stays non-commercial.
