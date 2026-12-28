# Third-party packs: what Krator takes, and why

The owner's packs of 2026-12-15, read piece by piece against what Krator already draws, to pick what we can pull out,
retexture from our material library and bevel, rather than import everything. **First slice imported; the rest waits
for the owner's word on these picks and the shots** (`shots/`, `README.md`).

How a taken piece is drawn: `krator/kthirdparty.gd` (`piece(set, id)`, `decal(name)`), driven by `pieces.json`. A
Quaternius piece keeps its mesh and collision; its trim-sheet look is replaced by a library set (box-projected UVs in
metres, so the set's real tile size holds) and the crease-UV2 edge bevel the kit packs already use (`KratorKmat.beveled`).
Test: `tests/third_party/third_party_import_test.gd`; shots: `tests/third_party/third_party_shots.gd`.

| Pack | Licence | Size | Taken in slice 1 | Verdict |
|---|---|---|---|---|
| Mega City Decal Pack (Rabbit Hole Studio) | use and modify, **no redistribution** | 720 MB, 527 decals | 132 decals, 44 designs (188 MB) | the most useful pack: realistic, real-sized, fits Krator's library look |
| Medieval Village MegaKit (Quaternius) | CC0 | 676 MB, ~300 pieces | 10 pieces | props and fittings yes; its house shells no |
| Modular SciFi MegaKit (Quaternius) | CC0 | 899 MB, ~280 pieces, 5 aliens | 10 pieces | props for Ancient interiors yes; the wall kit later, maybe; aliens no |
| Easy Enemy Pack (Quaternius, Jan 2019) | CC0 (quaternius.com, checked) | 3 MB, 5 animals | all 6 files | rat, snake, frog fill gaps in the fauna kits; spider and wasp duplicate ours |

---

## 1. Mega City Decal Pack

Scan-composited PBR decals at real sizes (most ~570 px/m), each design in up to three wear states (new, worn, heavy), with
Godot 4 Decal scenes. Krator has only five procedural decal kinds (`krator/kdecals.gd`: rut, puddle, worn patch, soot,
leak, 128 px maps made at start); this pack is a large step in realism and matches the library's scan look.

**Hard rule that cuts it down: no English in the world** (`godot/CLAUDE.md` 4). Everything with Latin text, numbers or
modern brands is out.

| Group (pack) | Designs | Take? | Where in Krator | Why |
|---|---|---|---|---|
| Wall Decay | 22 (66 decals) | **all taken** | Xanadu town walls (plaster, render, brick under peeling plaster); Voth and the Vothic cities; Theodiga's and the scrap towns' walls; Ancient ruins (rust streaks, structural cracks, efflorescence) | rising damp, soot, sill drips, peeling plaster over brick are exactly what `kdecals.gd` approximates; fits every culture |
| Asphalt Damage | 9 of 20 | **taken**: cracks (alligator, hairline, long, star), gravel patch, potholes (single, cluster, mud), mud tyre tracks | Ancient guideways and roads (`concrete.guideway`), Theodiga's and the scrap towns' streets, Iziz's paved roads; mud tracks on cart roads | the rest (sealed cracks, rectangular asphalt patches, trench seams, kerb grime, dry and wet tyre treads) read as a modern council road |
| Sidewalk Grime | 7 of 12 | **taken**: concrete crack, leaf pile, leaf scatter, mud splash, cracked paver, root heave, rust ring | any paved court, lane or yard; leaves under the lake towns' trees; root heave beside street trees | left: coffee, juice, chewing gum, chalk hopscotch, paper litter (modern, and the paper carries print) |
| Utility Covers | 6 of 13 | **taken**: drain channel, kerb drain, round and square manholes, tree grate, valve cover (checked: no cast lettering) | Ancient and Iziz streets, Theodiga's dam town, scrap towns; Xanadu's rills could use the drain channel | left: the five spray-paint utility marks (letters) and the telecom/utility covers (modern) |
| Road Markings | 43 | **no** (later, maybe 3) | worn lane lines and the hatched box might suit an Ancient guideway ruin | text, numbers, parking, bus and EV symbols are English or modern |
| Road Studs | 7 | no | | modern highway furniture |
| Posters and Flyers | 21 | no | | English print |
| Graffiti | 9 | no (ask) | Theodiga's scrap streets could take the *buffed-over* and *drips* designs if the owner wants graffiti; the tags are Latin letters | |
| Shop and Street Signs | 32 | **no** | | English signage; Krator's signs are its own scripts (`lore/tongues-of-krator.html`) |

How to use one: `KThirdParty.decal("Decal_Wall_RisingDamp_02")` (a Decal at its real size; a wall decal projects along its
-Z onto a wall facing +Z, a ground decal down), or drag `licensed/city-decals/<group>/*.tscn` into a scene. Index: `licensed/city-decals/INDEX.md`.
**A trial (2026-12-15):** `xanadu_lake_town.tscn -- --decals` ages a lake town's houses (`xanadu/xa_lake_decals.gd`): rising
damp and moss at a wall's foot, stains and cracks higher, mud and leaves at the door side, each wall decal seated by a ray on
the town's colliders; seeded per lot; off by default.
Next step if the owner agrees: let `kdecals.gd` draw these maps for its marks (soot -> ExhaustSoot, leak -> SillDrip /
WaterStain, rut -> TyreTracksMud, worn -> MudSplash, puddle stays procedural) and give the kit packs' houses a decal pass
seated on their drawn walls (the shot's method: a ray against the house's own triangles).

**Licence**: kept out of anything public (`licensed/city-decals/LICENSES.md`): it lives in the private submodule `licensed/` (README.md, "Licensed packs").

## 2. Medieval Village MegaKit (Quaternius)

A complete modular European village: plaster, brick and timber wall panels on a 2 m grid, roofs (flat and round tiles,
modular and fixed sizes), overhangs, floors, stairs, doors, windows and shutters, balconies, and a few props. Stylised:
its textures are trim sheets with painted wear, and its forms are chunky and slightly bent.

| Pieces | Take? | Where | Why |
|---|---|---|---|
| Props: wagon, crate, wooden fences, ornamental iron fence, chimney, timber support | **taken** (wagon, crate, 2 fences, iron fence, chimney) | the Highlands' Rustic villages, `core/hamlet` farming and resource villages, Voth's yards; the wagon as a parked farm cart | Krator's own carts are richer (`core/cargo`), but a parked wagon, a fence run and a chimney are cheap dressing every village lacks |
| Exterior stairs, simple balcony, shutters, doors | **taken** (straight stair, simple balcony, wide open shutters, round door 2) | trial pieces for the Highlands Republican and Rustic houses and the modular houses (`core/modhouse`) | fittings, not shells: they sit on our own walls |
| Wall panels, corners, floors, overhangs | no | | Krator's houses are built per culture by its own kits (Highlands, Iziz Vernacular, Xanadu...), with interiors, doors cut and records; a second, generic European house system would clash with all of them |
| Roofs (tiles, modular, towers, dormers, spikes) | no (maybe later) | | the modular round-tile roof could serve `core/modhouse`, but our roofs are drawn from records |
| Vines (9) | no | | Krator's flora come from the biome kits |
| Windows with glass, roof windows | later | `core/modhouse` window parts | needs our glass |

Retexture map (`pieces.json`): `MI_WoodTrim` -> `wood.timber`, `MI_WoodTrim_Wear` -> `wood.weathered_brown_planks`,
`MI_MetalOrnaments` -> `metal.iron`, `MI_RockTrim` -> `stone.cut`, `MI_Brick` -> `brick.red`. Bevel 2 cm.

## 3. Modular SciFi MegaKit (Quaternius)

A modular space-station kit: walls in eight styles on a 4 m module with matching tops, bottoms and corners, platforms,
ramps, stairs and rails, door frames and doors, 15 columns, ~45 props (terminals, barrels, crates, pipes, vents, fans,
lights, pods, a teleporter) and 39 decal meshes (letters and stripes). Five rigged aliens. Trim-sheet textured.

| Pieces | Take? | Where | Why |
|---|---|---|---|
| Props: computer, access point, large barrel, crate, pod, big vent, thick pipe, floor light | **taken** | Ancient interiors: the Ancient ships' rooms (`kits/ancients-interiors`), the metropolis towers' audited rooms (`kits/metropolis`), the Pile, Hub stations; scrap towns as salvage | clean white-and-dark machinery reads as Ancient once on `metal.ancient.white` / `metal.ancient` |
| Columns (pipes column taken), door frames (square frame taken) | **taken** (2) | Ancient halls and corridors | fittings |
| Wall, top and bottom modules (117) | **later, ask** | could clad Ancient interiors where `kits/ancients` has no room kit | a second Ancient wall language; Krator's Ancient look is its own (ribbed white metal, `KTRANSIT`) |
| Platforms, ramps, stairs, rails | later | Ancient catwalks | |
| Decal meshes (letters, numbers, logos, warning stripes) | **no** | | Latin letters; and they are meshes, not decals |
| Aliens (5) | **no** | | not Krator creatures; the fauna kits are the bestiary |
| The pack's custom shaders (Godot project `addons/quaternius`) | no | | we draw with the library shader |

Retexture map: `MI_Trim_01` -> `metal.ancient.white`, `MI_Trim_02` -> `metal.ancient`, `MI_Trim_02_Rails` ->
`metal.steel.brushed`, `MI_PaddedWall` -> `plastic.moulded`, `M_Black` -> `metal.titanium` tinted dark. Screens, lights
and glass keep the pack's flat emissive and glass materials. Bevel 1.2 cm.

## 4. Easy Enemy Pack (Quaternius, January 2019)

Five low-poly animated animals (frog, rat, snake and an angry snake, spider, wasp), FBX with their clips, flat vertex
colours. Licence CC0, confirmed on quaternius.com (the zip has no licence file).

| Animal | Take? | Krator has | Where |
|---|---|---|---|
| Rat | **taken** | no rodent in `kits/fauna/models` | ambient vermin in every town: granaries, kitchens, sewers, the scrap towns |
| Snake (+ angry) | **taken** | no snake | ambient fauna in the deserts, jungle and the Labyrinth; the angry clip as a threat |
| Frog | **taken** | no amphibian (only the `skin.amphibian.warty_toad` texture) | ponds, the lake towns' shores, rills |
| Spider | imported, probably not used | `spider` (and the arachnoid biome) | ours are richer |
| Wasp | imported, probably not used | `hornet` | ours |

**The shot (2026-12-15) shows they are cartoons**: big round eyes, a grinning pastel snake, flat vertex colours (materials named by colour: Green, Grey, Pink, DarkGreen). A library skin will not hide that: retexturing is dropped. The rat and the frog may pass as small, distant ambient animals; the snakes should not be used. Owner's call; a better source (or the fauna kits' own pipeline) is the real fix for rats, snakes and frogs.

## 5. Rocks and cliffs (the second drop, 2026-12-15)

The open world's rock is drawn from the scale model and the biome stations' own strata; these meshes are set dressing
on that ground (boulders, outcrops, scree piles, a hero cliff where a station has none), never a stand-in for a
station's builder (`godot/CLAUDE.md` rule 8). Every one is redressed in the material library through one surface,
`licensed/rocks/rock_triplanar.gdshader` (`KTP.rock(set, id, look)`): a primary library rock and an optional secondary
(moss, snow, sand, lichen) laid by height and slope on the up-facing parts, in world metres. Looks are in
`pieces.json` `rock_looks`.

| Pack | Licence | What is in it | Taken | Verdict |
|---|---|---|---|---|
| Godot Cliffs & Rocks Asset Pack 1 (Kasper Arnklit Frandsen, v1.03 HD) | royalty free; no resale, redistribution or repackaging; open-source use only with credit | 8 cliffs, 6 boulders, 4 rocks, 2 piles (80-2.8k tris), one baked normal + occlusion/curvature atlas (4K), 7 triplanar detail sets, its shader | all 20 meshes (`rocks.glb`, 2 MB) and the baked atlas (31 MB); not its 7 detail sets (the library replaces them); its shader rewritten for the library (credited in the file) | **Yes, the best fit.** Real cliff silhouettes with baked detail; the library sets ride on top |
| PSX Rocks (Gravy Assets) | games use; no resale or redistribution | 100 PS1 rocks, 40-320 tris, 128-256 px maps | 15 (a spread over pebble, boulder, slab, cliff and hero shapes); maps dropped | **Yes, retextured and bevelled.** Facets welded smooth (`smooth_and_bevel_rock_mesh`), arrises bevelled by the crease UV2 |
| Dark Isles Cliff & Rock Formations | commercial royalty free; no redistribution; **#NoAI: no AI/ML training** | 16 stylised modules in metres, 4 skins at 2K | 5 modules (wall, ledge, pillar, crag, bastion); skins dropped | **Trial only.** Stylised; redressed in the library they may pass. The #NoAI clause bars training, not use; the owner should say whether an AI-assisted pipeline is acceptable to them |
| 3DT Rocks and Cliffs (3D Tudor; 445 MB GLB, 438 MB .blend, 430 MB moss maps) | `START HERE.txt`: one purchasing creator, unlimited finished projects; no redistribution or resale of the source assets | 16 realistic cliffs, each with a moss variant, per-mesh 2-4K PBR | none yet | **Licence now clear; the strongest realistic cliffs.** Next slice: two or three cliffs with their own baked maps under the library detail, once the owner has seen the first rock shots (each file is large: extract per mesh) |
| `Rocks.zip` | unknown source and licence | one FBX and a colour atlas | none | **Ask the owner** |
| Free Desert Mountain low-poly (craftpix) | craftpix licence (https://craftpix.net/file-licenses/) | 20 low-poly FBX | none | Later: far-field desert buttes if the scale model's ground lacks them |

Fit: boulders and piles go where the biome kits' `gather`/scree tags put stone; cliffs only where a station has no
strata of its own. A rock never stands on a cliff face (no trees on cliffs applies to boulders too) and is seated on
the drawn ground by its lowest points.

**Placed in the open world** (phases A-E of the rock placement research; `godot/krator/rocks/README.md`): a station's
own landform pass can draw its boulders on these meshes (`KRATOR_KTP_ROCKS=1`, off by default); between the stations,
`krock_stream.gd` scatters them by the ground's roles (talus under faces, riverbed bars, erratics, tors and outcrops
baked from several meshes), mirrored, scaled, tilted and buried per instance, tinted by the bake's own rock colour.
`rocks/rocks.json` holds the classes, palettes, looks and recipes. The meshes and the shader are in the private
submodule `licensed/rocks/` (README.md, "Licensed packs"): without it nothing is scattered. Dark Isles stays out of the palettes until the
#NoAI question is answered; the formations are baked in memory only (the Godot pack forbids repackaging).

## 6. VFX and other Godot addons (the second drop)

**The FX session ([godot-fx-shaders-cracks](#local_3a04d7dd-81b7-4315-953b-abcf332f18d5)) owns shaders**; this
session took none of these. What each is, so that session can choose:

| Pack | Licence | What | Note |
|---|---|---|---|
| QZVFX, 26 zips (fire particles, sprites, volumetric; explosions; ice; lightning; poison; portal; projectile; melee; movement; muzzle flash; loot; blood; weapon status; character fx; psx; grass; water3d; weather; skies) | **no licence file** in any zip (READMEs only); likely an itch.io purchase | Godot 4.6 addons under `addons/QZVFX/<name>`: scenes, scripts, shaders | Weather (rain, snow, fog, dust, ash, embers, wet-ground and snow-cover surfaces, a `struck` signal for thunder) is the strongest candidate beside our KLightning; fire/volumetric beside KRayFire. Skies: 7 Poly Haven HDRIs (CC0) we do not need (the standard skybox rule). Two copies of `fire_sprites` are byte-identical |
| EffectBlocks v4, PolyBlocks EffectBlocks PixelRenderer v2 | no licence file | stylised/pixel effect scenes | Stylised; probably not Krator's look |
| goCloth (SpringAutumn Pavilion) | EULA (per-user licence) | GPU XPBD cloth on compute shaders | For the character session (capes, banners) to weigh against its own cloth chains, not this one |
| EverythingLibrary Animals 002 | no licence file | one FBX + .blend | Not opened; the fauna session's call |

## 7. The third drop (props, furniture, weapons; 2026-12-15)

Krator already draws these classes itself: `kits/catalog` holds the goods (generic goods, food and drink per culture)
and the arms kit's racks and stands, made per culture, and `core/charactermodels` draws the held arms. A pack piece is
taken only where it fills a gap the catalog has, and only in the library's materials.

| Pack | Licence | What | Verdict |
|---|---|---|---|
| Avramania Food & Market, Premium (84) | buyer and team, royalty free; **not in a public repository**; **no AI training**; no claiming authorship | low-poly market goods (produce, bread, dairy, meat, drink, tableware, coins, potions, scales, price board), 1 m units, flat shaded off one 256 px palette | **Not yet.** Flat palette colours clash with the library surfaces, and the catalog covers most of it. Worth a trial only for goods the catalog lacks, retextured by palette cell (a cell -> a library set, as `pieces.json` maps materials). Any taken good gets its density and `cargo_amounts.json` entry (CARGO.md). Skip `price_board` (it may carry lettering), `map`, `scroll`, `book` |
| Avramania Weapons & Shields, Premium (73) and Free (19, a subset of Premium) | the same | medieval arms: swords, axes, polearms, bows, crossbows, shields, quivers, racks; and fantasy pieces (demon, dragon, mana, rune, crystal swords; orb, wand) | **Mostly no.** The arms kit and charactermodels' held arms cover these per culture; fantasy pieces don't fit Krator. Possible reference for silhouettes only. The Free zip duplicates the Premium one |
| `Godot_4.zip` (furniture: beds, benches, cabinets, chairs, desks, shelves, stools, tables, a crib, a pool chair; one glTF, a tiled-wood PBR set) | **no licence file, no author** | 53 pieces as Godot scenes | **Ask the owner for the source.** Modern Western furniture; the catalog's per-culture pieces are the rule for interiors |
| `Weapon Pack.zip` (16 firearms FBX: pistols, rifles, shotguns, machine guns, sniper) and `DunkelBlau Weapons Pack ExportVersion.blend` | **no licence file** | modern firearms | **Ask the owner for the source**, and whether any culture carries guns like these (post-apoc, Republic) before anything is taken |

## 8. The fourth drop (sci-fi cave, jungle vines, Duskvault; 2026-12-15)

Surveyed from the zips' listings and readmes only: the disk was at 2.2 GB free, so nothing was extracted.

| Pack | Licence | What | Verdict |
|---|---|---|---|
| Si-Fi Environment Source A, B, C (2.2 GB together) | **no licence file** in any of the three zips | 19 film-grade pieces, one FBX each at 37-55 MB (sculpt-density meshes) with 4 maps each, 10-41 MB PNGs, specular workflow (albedo, ambient, normal, specular). A: barricade, battery station, cargo crate, energy siphon, floor plate, gas canister. **B, the "sci-fi cave"**: a cave wall segment, a cave ceiling vent, rock pillars with metal bands (horizontal, vertical), an industrial support arch, three junction walls (cables, heavy bracket, pipes). C: industrial desk, work light, metal box, pipe and cable bundle, rock corner | **Strong fit for the Ancients' tunnels and the open world's caverns** (`core/world` WTUBES on KCAVERN, the Pile, Ancient interiors): rock grown through Ancient machinery is the Ancients' look. Needs per-piece work: decimate to game density with a normal bake (Blender), and its spec maps redone as roughness, or dressed in `metal.ancient` / the new greys and library rock by `rock_triplanar`. **Ask the owner for the source and licence first** (a `Commercial Licence.txt` in the downloads is 3D Tudor's, written for Jungle Vines) |
| Jungle Vines (3D Tudor) | 3D Tudor commercial: one creator, finished projects; no redistribution of the source | a Blender Geometry Nodes vine generator (two .blend versions, Blender 4 and 5.1) and its bark and leaf textures | **Yes, as a generator, not as meshes.** Bake a set of vine strands and curtains in Blender (headless, from our own script), export glTF, dress them in the library's bark and leaf sets, and hang them in the jungle biomes and on Hook's and the isle demo's ruins. The open world's rule holds: a vine hangs from geometry that is there at both ends. **Done otherwise (2026-12-17):** the generator's technique ported to GDScript instead of baking in Blender (`krator/vines/kvines.gd`, `KVines`: strands grown over a surface and snapped to it step by step, festoons and drops drooped by bezier handles, leaf cards along them), drawn in the pack's own leaf atlas and bark strips (`licensed/tudor-jungle-vines/`); trial in Mav's Refuge behind `KRATOR_VINES=tudor` |
| Duskvault Depths dungeon pack (Sandial) | royalty free; ship inside a project; **no redistribution** of the raw files; credit appreciated | 347 closed game meshes, 307k tris, 115 animated (198 loop clips), 8 assembled dioramas; walls, corridors, doors, portcullises, traps, cells, crypts, a mine with rails and carts, sewers, caves (walls, columns, stalactites, stalagmites, crystals, hanging roots). Retro pixel-art textures (16 texels a metre, nearest sampling, prelight baked into vertex colours) | **The meshes, yes; the look, no.** Its pixel textures and baked shading clash with Krator; its stone blocks, cave pieces and mine pieces in metres are good shapes for the library surfaces (as the PSX rocks were). Fantasy pieces (arcane portal, lava throne, Ember Warden emblems) are out. First trial: the cave set (20 pieces) and the mine shaft (14) under `rock_triplanar` and the library's stone |

Also new in the downloads and not surveyed here (not asked): `maya-sacred-metropolis-fbx-glb.zip` (305 MB) and
`AncientRome_FBX_GLB.zip` (321 MB): real-world cultures' buildings; Krator's cultures are its own, so these could serve as parts at most.

**The sci-fi cave's source** (owner, 2026-12-15): `alvens.itch.io/sci-fi-cave-environment`, by Alvens, sold on itch.io
from $9.99. The page states **no licence** (only the tag "no generative AI was used"); its listing describes volcanic cave
walls, grid industrial pieces, arches and props as FBX with PBR PNGs (base colour, normal, metallic, roughness, emissive).
Bought on itch, it falls under the seller's terms, which say nothing more. Its maps in the download are spec workflow, not
the page's PBR; the page's may be a newer version.

**Ruled (owner, 2026-12-16):** the pack sells its source `for developers who need to customize assets or adapt them for
other pipelines'', which the owner reads as leave to modify it for the game. Taken privately like the other unlicensed
packs: source B, the cave, all eight pieces (`licensed/scifi-cave/`, set `scifi-cave`: scaled to metres, decimated from 50k
faces to 12k, its spec maps made glTF's). Sources A and C not yet.

## 9. Egypt City harbour (3D Tudor; the fifth drop, 2026-12-15): taken

`HarbourStructurePack.zip` is the Unreal project (`.uasset` only): unusable. `Blender AssetRef.zip` holds the Blender
asset library (`Harbor Asset Library.blend`, 413 MB, Blender 5.1, opened by 4.5): 216 objects in 22 catalogs (walls 29,
docks 24, roofs 21, wall supports 18, stairs 13, columns 12, balconies, wall posts, arches, boats, canopies, doors,
windows, tunnels, props) on 20 atlas materials, 2K maps packed in the file. Licence: 3D Tudor's (`START HERE (1).txt`),
one creator, finished projects, no redistribution.

**Taken: 191 pieces** (`licensed/tudor-egypt-harbour/`, in the private submodule; set `egypt-harbour` in `pieces.json`), exported one glTF each by a headless
Blender script (autoexec off), its maps tidied (`tools/tidy_gltf_set.py`): opaque or cut-out by the real alpha (the
pack marks every atlas BLEND), emission dropped, 172 MB in all. **Kept in their own maps, not the library's**: the pieces
are atlas-mapped (every face its own patch of a 2K sheet), so a library surface cannot follow their carved trim the way
it can a Quaternius box; their sandstone, plaster, cedar and sailcloth fit Xanadu's south, the Ring Sea's harbours and
Hook already. Collision per mesh (trimesh, both faces), as the openings would close a hull.

**Placed (2026-12-15):** the Xanadu lake towns' piers (`xanadu/xa_lake_harbour.gd`, called by `xanadu_lake_town.gd`), laid
out as the kit's shop picture lays them: a stone landing block on the beach, a timber pier on its legs running out from it
square to the shore (entrance, walkways), a T at its head (a cross course, an arm each side reaching over the water only) and
the pier's end, small boats moored off the arms and along the walk. The deck stands 1 m over the lake; a course stands only
where its legs (2.84 m) reach the lakebed, so deeper water ends the pier and nothing floats; a short pier is a plain stage
with no T. Each is beside a waterfront quay, 7 m clear of the vessels' loop and 1.5 m of every lot, so a town whose loop runs
past its quay (the mouth, Alph's head) or whose shore is taken has none. `tests/xanadu_lake/lake_harbour_test.gd` audits it
(landing on land, legs on the bed, deck height, head in water, route, boats afloat; each with a negative). The kit's crane is
not used: it hangs from a beam.
Left out: the flags and the dock sign (emblems and lettering), the large naval ship (90k triangles), and the round
platforms and artillery, whose atlas carries **real Egyptian hieroglyphs**: Krator writes its own scripts (the `Additional`
sheet is used by nothing taken). Each piece's size, triangles and catalog: `licensed/tudor-egypt-harbour/pieces_index.json`.

Its pieces are on the Blender grid (walls 2, 3, 4 m; docks 3x2, 4x2; columns 3, 4 m), so they snap as a kit.

## 10. Building & Placement Kit (BennyTheHeal; the fifth drop): vendored

`building-placement-kit-godot-full.zip`: **MIT** code (`addons/building_kit/LICENSE.txt`, `LICENSE-KIT.txt`), a
Godot 4.5 editor plugin: grid and socket snapping, rules (bounds, overlap, slope, support, stability, surface, zone,
limit, nearby), costs and refunds, blueprints, undo and save, a 2D and a 3D build system, a HUD; 81 headless tests, of which the 72 vendored here pass on 4.7.2 (the 9 cost tests need its inventory addon).
Its demo's art is AI-made (`demo/LICENSE_ART.txt`) and its sister `addons/inventory_kit` (12.7 MB, mostly art) is not
taken: Krator has its own inventory (`krator/items`), and a `PKCost` of our own will pay from it.

Vendored: `godot/addons/building_kit/` (code, sounds, translations) and `godot/tests/building_kit/` without
`test_cost.gd` (it needs the inventory kit). All class names are `PK*`: no clash with Krator's. The plugin is **not
enabled** in `project.godot` (its classes register on import; the editor dock is not needed to build).

**How it fits Krator:** the player's settlements are `openworld/outposts` (`KOUTPOST`): records with `ps-` ids edited by
an op log that is the player's save. The kit becomes the **hand** of that, not a second store: its preview, snapping and
rules place a piece, and on commit the result is written as a `KOUTPOST` op (its own save format is not used). Its rules
map onto ours: `PKSlopeRule` and `PKSurfaceRule` onto the ground's `height_at`, `PKOverlapRule` onto core/tags'
footprints, `PKSupportRule` and `PKStabilityRule` onto the CLAUDE.md rule that what stands up has supports. Catalog
pieces: the harbour above, the medieval kit, Krator's own kit packs.

**Wired (2026-12-15):** `krator/outposts/kpk_outpost.gd` (`KPkOutpost`, its `README.md`) is that hand: `PIECE_ADD` /
`PIECE_MOVE` / `PIECE_REMOVE` ops in the settlement's log (the houses' `oplog`), a save rebuilt by replaying them,
a bill in kg of one good from the store, the rules above (claim, house lots, docks on water). `modhouse_builder.tscn`'s
pieces mode (B) runs it with the kit's HUD and ghosts; `tests/outposts/kpk_outpost_test.gd` checks it, each check with its
negative. Not yet in the open world's player settlements.

## 11. The sixth drop (docks, sci-fi, tech, tavern; 2026-12-16)

| Pack | Licence | What | Taken | Where in Krator |
|---|---|---|---|---|
| Wooden Docks (Loafbrr, itch.io and OpenGameArt) | **CC0** (both listings; the author confirms in the comments) | 142 modular pieces: deck tiles and frames, finger piers, posts, bollards, boats, stairs, walls, roofs, props | 136 (public: `loafbrr-docks/`, set `docks`, retextured from the library) | `krator/docks/kdocks.gd` (`KDocks`): Erehwon City's timber port in the open world (wharf rows on frames down to the lakebed, finger piers on piles, moored boats, bollards and stacked stores; audited: nothing floating, off the land or on a lot, the boat route kept clear) |
| Marshwater Dock Builder | use in games; no standalone redistribution | 12 floating-marina pieces on a 1 m grid, steel lamps, rubber fenders | none | a modern marina: not Erewhon's look |
| Orbital Salvage Dock v2 (Cozy Ronin) | use and modify; never resell or redistribute on their own | 30 industrial pieces: decks, bulkheads, airlock, truss, cargo, engine, console | all 30 (`licensed/orbital-salvage/`, set `salvage`, retextured: enamel, graphite, steel, safety yellow, rubber) | Ancient service bays, the scrap towns' salvage yards |
| PSX Tech v1.2.3 (Pizza Doggy) | any game, edit freely; no redistribution or packs | 63 low-poly electrical props on PS1 atlases | 62 (`licensed/psx-tech/`, set `psx`, own maps) | Ancient and Republic machine rooms, the scrap towns. **Its atlases carried English** (fuse labels, a gauge's units, panel labels, a slogan) and a glyph strip with a hooked cross: painted out (`licensed/psx-tech/tools/clean_atlas.py`) before the maps went into the GLBs |
| soiTavern (SOI's Medieval Interior Asset Pack) | no licence file; the author says free for any purpose; "no generative AI was used": kept private | 84 FBX (props and their collision meshes), 2K Unity maps | 47 props (`licensed/soi-tavern/`, set `tavern`, own maps at 1K) | taverns, kitchens and halls: tables, benches, stools, cupboards, the fireplace and firepit, cauldron, lamps, candles, food, cups, bottles, rugs |
| SwordSlashVFX | | | none | the shader session made its own |

The fish and the fish rack of the docks set are left out (their map is the pack's own). Marshwater, if ever wanted, goes
in `licensed/`.

## 12. The seventh drop (desert rock, metals; 2026-12-16)

| Pack | Licence | What | Taken | Where in Krator |
|---|---|---|---|---|
| Desert Canyon Kit v1.1 (MCreative) | games use, modify; **no redistribution, no NFTs, no AI training** | 24 red-rock pieces in metres: 80 m cliff walls and floors that chain, bends of 22.5 degrees, narrows, side canyon, box end, arch, hoodoos, needle, scree, boulders, buttes and a mesa; baked strata atlases | all 24 (`licensed/desert-canyon/`, set `canyon`, own maps, colour maps recompressed to JPEG; the boulders and the scree's rocks bevelled 6-8 cm in the mesh by `tools/bevel_glb.py`) | the red deserts' canyons and the badlands; the buttes and mesa as far skyline. A trial: the open world's deserts still draw from the scale model, so a canyon run goes where the ground already holds a canyon, seated on `height_at` |
| Desert stones, low poly (craftpix.net) | craftpix file licence: use in projects; no resale or redistribution | 36 low-poly stones (big, mid, small), one colour atlas | all 36 (`licensed/rocks/desert-stones/`, rock set `desert-stones`, the library's rock looks, an 18 cm crease bevel: low-poly facets otherwise break hard) | the rock scatter of the deserts and dry hills, under `red_sandstone` or `sandstone_sand` |
| FTP - Stylized Metal Panels (JulioVII, juliovii.itch.io) | **CC BY 4.0** (the owner, 2026-12-16): credit JulioVII | 9 tiling 4K metal sets (corrugated, beams, plates, grates, vents, ornate), with Substance sources | all 9, as **public library sets** `metal.stylized.*` at 1K (`core/materials/PLAN.md`; the credit in `core/materials/CREDITS.md`) | scrap towns, machine rooms, Ancient works. Hand-painted, so they suit a scrap or machine surface, not a photographic one; the grates' opacity is not taken (they draw solid) |

## 13. The eighth drop (Rome, the Maya, a moon court; 2026-12-16)

| Pack | Licence | Taken | Set |
|---|---|---|---|
| Aurelia: Ancient Rome Mega Pack (Sandial, itch.io) | royalty-free, modify and ship in games; no redistribution (the store page: the zips carry no licence) | the 159 individual GLBs | `rome` |
| Maya Sacred Metropolis (V2KID) | use and modify in games; no redistribution of the files | the 38 GLBs | `maya` |
| Amber Stillness: Moon Court (Cozy Ronin) | use and modify; no redistribution, original or modified | the 50 GLBs | `amber-court` |

All three bake their material maps into every GLB, the same map many times (Maya: 280 MB of images for 38 pieces).
`tools/glb_share_images.py` moved each distinct image once into the pack's `textures/` (colour maps JPEG q90, normal
maps PNG) and pointed the GLBs at them: Rome 260 MB to 32 MB, Maya 286 MB to 13 MB, the court 33 MB to 8 MB. All are
`own_maps` sets with trimesh collision; Rome's doors, gates and machines keep their hinge clips (not yet played). Each
folder's `LICENSES.md` has the terms; the Gallery's Third-party Packs register shows every set.
## 14. The ninth drop (four Sandial packs; 2026-12-19)

| Pack | Licence | Taken | Set |
|---|---|---|---|
| Kingdom Realm (Sandial) | royalty-free in games, modify and ship; no resale or redistribution, alone or in another pack | the 359 individual GLBs (129 rigged, with loop clips) | `kingdom` |
| Abyss Deco (Sandial) | none in the zip: the store's (as Kingdom Realm) | the 304 GLBs | `abyss` |
| Steampunk City (Sandial) | a placeholder in the zip: the store's | the 344 GLBs (151 rigged) | `steampunk` |
| Sunken Atlantis (Sandial) | none in the zip: the store's | the 598 GLBs | `atlantis` |

Not taken: `gdTree3D` (the owner, 2026-12-19: skip it). Same maker and layout as Aurelia Rome: one GLB per asset on a
4 m grid, pivot at the bottom centre, 256-512 px seamless maps, prelight baked into COLOR_0. The maps were shared out
(`tools/glb_share_images.py`: 1,433 MB of GLBs to 229 MB and 10 MB of maps); in doing so the tool was found to save a
palette image with transparency (Kingdom's and Steampunk's stencil atlases) as an opaque JPEG: fixed, it now reads
`info["transparency"]`. Rome, Maya and the court were shared before the fix and lost nothing: Maya's and the court's
original GLBs hold no transparent image, and Rome's one blended material is its water, transparent by factor.

**No English in the world.** All four carry 3 x 3 sign, poster, label and scrawl atlases full of English shop names,
posters and painted words (267 pieces use one). The pieces are kept; in our copy of each atlas the lettered cells are
repainted as blank boards (the cell's own colour inside its frame, a little noise; the scrawl and stencil atlases'
cells made clear). Emblems, pictures, gauges and numerals are kept. Each folder's `LICENSES.md` lists the cells.
Left: the spine titles on Kingdom's bookshelf cell, too small to read in the world.
Not in a texture: 23 pieces model their words as raised letters (Steampunk's gilt shop and station names, PAWNBROKER, BANK, BRASSMOOR, the kiosks' NEWS, TICKETS, TELEGRAPH; Abyss's PHOTOS, TICKETS, TRAM, MERIDIAN), found from the packs' build scripts. They are listed under each set's `lettered` in `pieces.json`, kept out of the props index, and a placer leaves them out of the world; stripping the letters (a re-export with the packs' sign-text helpers stubbed) is left for later. Steampunk's and Atlantis's GLBs
each carry Blender's start-up cube in a second, unused scene; Godot imports only the default scene (the import test finds no grey surface in either set).

For furnishing, `props_rules.json` gives each set its style and venues and keeps out the decals, whole buildings,
landmarks, livestock, horror dressing, sea life and reef, building fabric and the blanked signs and posters. The index now holds 867 pieces (588 from these four), in five new categories beside the old: workshop (crafts and labs), farm, treasure, music, medical. Atlantis's glowing reef and orbs (Glow_) are left out of the index: Krator's lore has no bioluminescence in its towns.

Tests: `third_party_import_test.gd` PASS (all 1,605 pieces load with their own maps and collision; Kingdom's 129 and Steampunk's 151 rigs keep their clips); `props_index_test.gd` PASS (867 resolve).

## 15. Poly Haven rocks (CC0; 2026-12-21)

Six scanned rocks from Poly Haven for the ten Ancient sites' quality pass (the owner: "we may want to pull in 3rd party rock
assets"): a cliff and a rock face for the snow sites' massifs, two boulders, a stone set and a mossy set for the rocks strewn
round each site. CC0, so public (`polyhaven-rocks/`, not `licensed/`); 1k maps, about 28 MB. Read at run time by
`krator/rocks/kph_rocks.gd` (`KPHRocks`) on `kph_rock.gdshader` (the scan's maps, a tint, snow on what faces up, dust in the
hollows). The licensed rock packs stay with the open-world scatter; these are for stations a public checkout must draw.

## Beside the new shader FX (`godot/krator/fx`, branch `claude/fx-shaders`, 5613c757b, not yet run or merged)

The FX session's five effects overlap this intake in two places; the split:

| FX | Overlaps | Who does what |
|---|---|---|
| Ground crack (`KGroundCrack.spawn`: a spreading impact decal; `ground_crack_overlay`: cracked ground and lakebeds as a terrain 
ext_pass`) | the decal pack's asphalt and concrete cracks, cracked pavers | **events and terrain are the FX's**: an impact, a quake, a drying lakebed, cracked earth over a whole field. **Built surfaces are the decals'**: a cracked paving slab, a pothole, a wall's structural crack, placed once and seated on the drawn mesh. Do not spray scan crack decals over open ground, and do not use the overlay on a street or wall |
| Raymarched fire (`KRayFire`) | the medieval chimney and wagon, Wall Decay's ExhaustSoot | the fire burns in a hearth, forge or brazier; the soot decal marks the wall above it (the pair `kdecals.gd` already wants: soot over a chimney) |
| Parallax ice, lightning, aurora | none | |

Nothing here depends on the FX branch; once it is merged and seen working, the decal pass on the kit houses can take a
fire's place from the same records (a flue in the kit's `lighting.flues`) for its soot.

## Not taken from any pack (and why, in one line)

- The Unity and Unreal projects, Blender sources and duplicate FBX/OBJ exports: we use each pack's Godot glTF only.
- The Quaternius trim-sheet maps: the pieces are retextured from our library, so the maps would be dead weight.
- The decal pack's own Godot scenes: they point at `res://CityDecalPack`; ours are written from its manifest.
