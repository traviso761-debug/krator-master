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
| Heat haze over a fire | `heat_haze.gdshader` | QZVFX Fire Volumetric 1.1.0 (`fire/fire_volumetric/core/heat_haze.gdshader`), the zip in the owner's Downloads | QZForge | **CC0 1.0** | No licence in the zip; the store page (the Godot VFX Vault, read 2026-12-15) gives CC0 for every pack. The node (`heat_haze.gd`) and the noise are Krator's. |
| Sword slashes, hits, blade auras and trails | `godot/addons/slash_vfx/` (**not in this repo**: a private submodule mounted at that fixed path, or a git-ignored local copy), used through `slash_fx.gd` | "Sword Slashes & Elemental Weapons VFX for Godot 4", `SwordSlashVFX_Godot4.zip`, the owner's purchase (Downloads, 2026-12-15) | not named in the zip | **its own licence** (`addons/slash_vfx/LICENSE.txt`): use and change it in any number of projects, sold ones too; **never resell, share or redistribute** it, alone or inside another asset pack, template or tool | **Game only: keep `addons/slash_vfx` out of every Krator asset pack and out of any public source.** No credit required. The demo, `project.godot` and the `.uid` files were left out. `slash_fx.gd` (Krator's adapter) is Krator's own. |
| Rain splash crowns | `rain_splash.gdshader` | QZVFX Weather 1.1.0 (`weather_smooth/core/weather_splash.gdshader`) | QZForge | **CC0 1.0** | As the weather cover. The node (`rain_splash.gd`) is Krator's. |
| Volumetric fires (candle, torch, campfire, brazier, bonfire, wall, pillar, flame jets, fireballs) and real explosions (molotov, napalm, fuel tank, thermobaric and more) | `godot/addons/QZVFX/fire/`, `godot/addons/QZVFX/explosion/` (vendored as shipped) | QZVFX Fire Volumetric 1.1.0 and QZVFX Explosions Real, the zips in the owner's Downloads | QZForge | **CC0 1.0** | As the heat haze. Left out: the fire pack's `showcase/` (a 7 MB demo character), the `.uid` and `.import` files. Free to ship in asset packs. |
| Statuses, forms, portals, ice spells and weapon enchants | `godot/addons/QZVFX/character_fx/`, `portal/`, `ice/`, `weapon_status/` (vendored as shipped) | QZVFX Character FX, Portal, Ice Magic and Weapon Status 1.1.0, the zips in the owner's Downloads | QZForge | **CC0 1.0** | As the heat haze. Left out: showcase and demo scenes, the `.uid` and `.import` files. Free to ship in asset packs. |
| Burning (char front, cracks, embers) | `burn.gdshader` | https://godotshaders.com/shader/burning-shader-char-spreading-across-any-mesh-with-embers/ (read 2026-12-17) | gennai (https://gennai.itch.io), 2026 | **MIT** | The copyright and permission notice are in the shader's header. Krator added the mesh's own texture and centre; `burn_fx.gd` is Krator's. |
| Dissolve with a glowing edge | `dissolve.gdshader` | https://godotshaders.com/shader/dissolve-shader-with-glowing-edge/ (read 2026-12-17) | gennai, 2026 | **MIT** | As above; the page says the code was written with an AI assistant's help. `dissolve.gd` is Krator's. |
| Energy shield with hit ripples | `shield.gdshader` | https://godotshaders.com/shader/energy-shield-with-hit-ripples-hex-grid-no-textures/ (read 2026-12-17) | Pixel Dreamer Studio, 2026 | **MIT** | Unchanged; `shield.gd` is the page's hit helper made a class. |
| Steam plume | `steam_plume.gdshader` | https://godotshaders.com/shader/sauna-steam-procedural-rising-steam-plume/ (read 2026-12-17); https://github.com/divelux/godot-sauna-shaders | DIVELUX Inc. (page by Vasyl Korobkin), 2026 | **MIT** | Ported from a canvas_item shader to a spatial one (camera-facing quad, lit, depth fade); the noise and shape are the page's. `steam_plume.gd` is Krator's. |
| Muzzle flashes (short, muzzle, big and wide flashes, six variants each) and four lens flares | `godot/addons/binbun_vfx/` (vendored; paths moved from `res://assets/BinbunVFX/`, the two scripts' global `class_name`s removed), used through `KCombatFx.muzzle` | Binbun's "Muzzle Flash VFX" (`MuzzleFlashVFX.zip`) and its supporter extra "ExtraTexturesForSupporters" (`SupporterExtraTextures.zip`, the flares), the owner's downloads (2026-12-20); https://binbun3d.itch.io/muzzle-flash-vfx | Binbun (binbun3d) | **CC0 1.0** | No licence file in either zip; the store page (read 2026-12-20) says the pack may be used in personal, educational and commercial projects with no attribution required (CC0), and its sidebar gives "Creative Commons Zero v1.0 Universal". The supporter textures are unlocked by paying at least $0.60 on the same page. Left out: the Material Maker sources (`.ptex`), unused textures, the `.uid` and `.import` files. Free to ship in asset packs. |

The four pages link paid packs by the same authors; those are advertisements, not licence terms, and nothing of them is taken.
## The other packs in Downloads (2026-12-15)

Inside the zips, only the QZVFX packs `water3d`, `weather`, `skies` and `grass` state a licence: CC0. The moon image in
`skies` is MIT, from Sky3D. goCloth is a paid licence that allows compiled distribution only.

The store pages were checked on 2026-12-15:

- **All 24 QZVFX packs are CC0.** They are QZForge's packs on itch.io, all sold together in the
  [Godot VFX Vault](https://qzforge.itch.io/the-all-in-one-godot-vfx-vault). The Vault page sets the asset licence to
  "Creative Commons Zero v1.0 Universal" for every pack in it: "Use it in personal, educational and commercial projects
  without crediting anyone (CC0)". The Vault page and the two single-pack pages read
  ([explosions](https://qzforge.itch.io/godot-3d-explosions-vfx-pack), [portals](https://qzforge.itch.io/godot-3d-portals-vfx-pack))
  also say "No generative AI was used". No pack is listed under a different licence.
  - Their code and textures may be ported into Krator and its sellable asset packs, like the weather cover.
  - The sources a pack credits keep their own licences. The PSX pack's texel snap comes from tentabrobpy (CC0), and the
    character in the volumetric fire pack is Quaternius's (CC0).
- **EffectBlocks v4 and PolyBlocks EffectBlocks PixelRenderer v2 are Bukkbeek's, not CC0.** Their
  [store page](https://bukkbeek.itch.io/effectblocks) says "For use in commercial and non-commercial projects" and "Do not
  resell or redistribute as-is or modified".
  - They may be used in the game itself.
  - They must not go into Krator's asset packs, and they must not be published as source: a public repository or a
    shared `.tscn` would count as redistribution.
  - The author removed a plasma shader from the pack "due to copyright", because it was copied from godotshaders.com.
    Before any EffectBlocks shader is taken, check it against godotshaders.com.
  - Keep any EffectBlocks code in its own folder, named as theirs, so it can be removed before any public release.

## The aurora: not taken from the page (owner to decide)

The godotshaders.com "Aurora sky shader" (BluePhoenix1, 2026-07-04) is marked CC0, but its header says it is converted
from the Shadertoy shader https://www.shadertoy.com/view/XtGGRt ("Auroras" by nimitz), and its functions (`tri`, `tri2`,
`trinoise2d`, the marching loop) are that shader's. Shadertoy shaders are CC BY-NC-SA 3.0 unless their author says
otherwise, and nimitz's shaders carry that licence in their own headers. A conversion cannot make it CC0, so the code
is very likely under a non-commercial, share-alike licence.

So none of its code is used. `aurora.gdshaderinc` is an independent aurora (layered curtains on wandering lines, rays
stacked from an along-curtain noise, night-gated by the sky model's sun), written 2026-12-15 for Krator. If the owner wants
the page's look exactly, that needs nimitz's permission, or a ruling that Krator stays non-commercial.
