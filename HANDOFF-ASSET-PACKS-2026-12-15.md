# Handoff: asset packs for itch.io (2026-12-15)

For a local session on the owner's machine. A cloud session did the research below and could not
reach the three kits the owner downloaded, so the inspection is yours.

## What the owner asked for

1. Look at what Sandial sells on itch.io (five pack pages, links at the end) and plan a new
   asset and scene pack built from this repo's material that is **decidedly not Krator**: no Krator
   names, lore, glyph signage or sigils. Fantasy or sci-fi preferred; historical angles welcome.
2. Later: "flora sets could be another niche", and "could we sell some of these on itch.io".
3. Latest, and your first job: the owner bought three Sandial kits (Aurelia, the Rome pack; a dungeon
   kit; a cyberpunk kit) for inspection. In the owner's words: "don't steal the code, but if they
   give you any ideas on how to improve krator build quality, take notes".

Nothing in the repo was changed by the cloud session except this file.

## Your first job: inspect the three kits

Ask the owner where the archives are. The dungeon kit is probably "Duskvault Depths" and the
cyberpunk kit "Meridian-9 Cyberpunk City" (both on Sandial's profile); confirm from the archive names.

Rules:

- Keep the archives and anything extracted from them **outside the repo**. Never commit any of it.
- Extract each archive into its own new, empty directory. They are untrusted downloads.
- **Read the Python generation scripts; do not run them**, and do not copy code, meshes, textures
  or atlases into Krator or into any pack. Sandial's licence forbids redistributing the raw files
  or using them in a competing pack. Studying structure and conventions is fine.
- Write what you learn as notes in your own words: `ASSET-PACK-NOTES.md` at the repo root, with a
  section "Ideas for Krator build quality". Each idea names the Krator file or tool it would touch.

What to look at, in order of value:

1. **Packaging**: folder layout, file naming, what `catalog_manifest.json`, `animation_index.json`
   and `scene_stats.json` record per asset, and what `README_USER_GUIDE.md` tells a buyer to do per
   engine. This becomes the spec for our own packs.
2. **How the scripts are organised** (not their code): one script per category or per asset, how
   shared materials and atlases are declared, how a scene is assembled from the catalog, how the
   exports and contact sheets are produced, and what audits run (the pages claim a coplanar
   z-fighting audit with 0 flagged assets).
3. **Mesh conventions**: pivots (pages say bottom-centre, local min z = 0), the 4 m snap grid and
   whether neighbours really tile, the `UCX_` convex collision hulls and how many per asset, UV
   layout against the 256-512 px tileable textures, the vertex-colour AO ("Prelight", `COLOR_0`).
4. **Import behaviour**: load a few GLBs in Godot 4.7.2 and check clips, collisions and materials
   work with no manual steps. That is the bar a Krator pack must clear in Godot, Unity and Unreal.
5. **Quality up close**: a walk at eye level through one scene prefab. Thumbnails hide seams, UV
   stretch and scale errors.
6. **Marketing assets**: how the contact sheets, the technical sheet and the animated preview are
   made, since we would need the same set.

Likely places an idea lands in Krator (check before proposing: some may exist already):

- a per-piece manifest written at export (tris, footprint, clips, materials) beside `kits/kits-manifest.json`;
- collision hulls and LODs baked at export instead of only at Godot runtime;
- a pivot and footprint convention check on kit pieces;
- a z-fighting audit across every kit (`kits/mechs` already has one);
- scene statistics (placed objects per scene) from core/tags.

## What the cloud session found

Counts marked [C] were counted from files or manifests by a read-only sub-agent; [R] are claims in
a README or page. None of it was verified a second time.

### Sandial's formula

- Five packs in the last month (Aurelmont about 29 days ago, Jinlan 26, Atlantis 14, Ixtalum 6,
  Aurelia 4); about 33 products on the profile. Each ships its Blender Python generation scripts.
- Per pack: 150-600 low-poly pieces in 12-21 categories on a 4 m grid, 256-512 px tileable textures
  plus a few 1024-1536 px art atlases, baked vertex AO, `UCX_` hulls, 5-9 pre-assembled scenes of
  hundreds to thousands of placed objects, FBX + GLB + a master `.blend`, JSON manifests.
- Animation is loop clips on props only (doors, chests, flames, banners, carts): 20-150 animated
  assets a pack, 24 fps.
- Price: $5 minimum against a $10-20 list price, apparently always on sale; a 22-pack bundle at $76.
- No ratings, comments or sales figures are visible on any of the five pages: **demand is unknown**.
- What he does not have: characters, rigged creatures or machines beyond a few blocky animals,
  LODs, textures above 512 px, or any theme outside the obvious ones.
- Most packs carry itch's "AI Assisted" disclosure (graphics, sometimes code); Jinlan is tagged no AI.

### What this repo holds

| What | Count | Export state today |
|---|---|---|
| Flora | 1,850 species over 79 biomes [C/R] (`biomes/botany_census.json`); 120 Godot-native [C] | **not checked** whether the rest look right outside our shaders |
| Trade goods | 266 GLBs [C] (`godot/data/props/trade/`) | self-contained, 1K PBR embedded: closest to store-ready |
| Godot-native props and garments | about 1,000 entries [C, approximate] (`godot/tools/godot_native_garments/`) | same format |
| Animated stations and rigs | about 300 GLBs [C] | Godot-driven (`hero_station_rig.gd`) |
| Tents | 25 neutral forms x 11 dresses [R]; 39 manifest pieces [C] | vertex colour only |
| Mechs | 31 skinned walkers, leg IK, idle/walk/attack clips [R] | `vehicles_pack.py`, textures beside the GLB |
| Vessels, vehicles | 41-51 vessels, 15-23 vehicles (docs disagree) | same |
| Building kits | 104 kits, 3,743 pieces [C] (`kits/kits-manifest.json`) | vertex colour only; strongly Krator-coded |
| Furniture | about 3,900 registered pieces [C]; about 400 culture-neutral | vertex colour only |
| Fauna | 456 species [C]; JS fauna is rigid-part, not skinned; about 12 skinned Godot collections | mixed |

The catalog count is an open discrepancy: CLAUDE.md says 1,883, the catalog README 1,642, its INDEX
1,674, and a registry count with every culture file loaded gave 3,912 (it includes generated tier
and role pieces).

### Gaps between that and a sellable pack

- `tools/kit_pack.py --export-glb` writes vertex-coloured meshes whose PBR sets are **referenced**
  through `materials[i].extras.lib`, and only `godot/krator/kit_pbr_hydrator.gd` rebinds them. In
  any other engine a kit piece arrives untextured.
- glTF binary is the only format. No FBX or OBJ exporter exists.
- No collision meshes and no LOD copies are written: both are generated at Godot runtime.
- Our buildings are whole pieces, not snap-grid modules. We would sell prefab buildings and props,
  not a modular kit like his.
- The binaries are Git LFS pointers in a fresh checkout: `git lfs pull` (or `--include`) first.
- The repo has no top-level LICENSE. A pack needs its own licence and credits file.

### Licence cleanup (do this before anything is sold)

- **AI disclosure**: about 90% of the texture library is AI-generated (1,446 of 1,689 sets marked
  generated for the project, plus 79 Meshy sets [C]). itch.io requires disclosure.
- **CMU mocap** (`core/charactermodels/donors/anims/cmu`, 36 GLBs): terms forbid resale even
  converted. Strip from any pack.
- **Audio**: 489 of 1,216 clips are royalty-free with no re-sharing (Pixabay, Adobe, Sonniss and
  others; `core/audio/data/licenses.json`). Leave audio out of packs.
- **Meshy and Tripo output**: fauna models, 145 of 587 hand props, about 120 clips, about 79
  texture sets. Resale depends on the owner's plan tier and their terms. **Ask the owner.**
- 38 CC-BY 4.0 hair and beard items need credit (`core/charactermodels/CREDITS.md`).
- 18 texture sets have no licence field in `meta.json`.
- `kits/arcoforte` and `kits/cascade` cite Paolo Soleri's plates as reference: keep them out.
- No Mixamo clips are in the repo (only `mixamorig:` bone-name handling).

### Candidate packs, in the order proposed

1. **Caravan and trade goods (pilot)**: the 266 trade props, `kits/tents`, carts and sleds, the
   neutral containers and supplies. Generic fantasy, no Krator identity, least export risk.
2. **Flora sets (a series)**: biome-coherent sets with a bundle over the top. The owner's idea.
   itch's alien-flora packs found by search are small low-poly sets at $0-8. No character, clip or
   audio licence problem. **Open check**: export a few biomes' plants and see whether they hold up
   without our shaders (wind, the iridescent bark material).
3. **Walkers and salvage (flagship)**: the mechs, the vehicles in four ruin states,
   `kits/ancient-transit`, `kits/post-apoc`, scrap furniture. The mech listings found on itch were
   mostly free or pay-what-you-want singles.
4. **Fleet and harbour**: `kits/ringsea` and `kits/port`.
5. **Historical-adjacent kits (later, if at all)**: Islanders (Sumba-style), Xanadu (Tibetan-style),
   pueblo and cliff kits, Yuni (Sahel-style). Search found no Sahelian or Tibetan packs. They are
   fantasy blends with Krator signage and are the game's own look, so they fit "not Krator" worst.

Pricing was a guess ($8-15 for smaller, distinct packs, not his $5 for 350 pieces): there is no
sales data behind it.

### One-time pipeline work

1. Pull the LFS binaries a pack needs.
2. Bake the library textures into the kit GLBs (resolve `extras.lib` to embedded maps).
3. FBX through headless Blender.
4. Collision hulls and LODs at export.
5. Scrub Krator names and glyph signage.
6. Pack licence and credits.
7. Diorama scenes, contact sheets, an animated preview.

`tools/package_itch_demo.py` already packages an itch Windows demo of Skywatch and Oidong.

## Open decisions (the owner's)

- Which pack proves the pipeline first: the caravan pack (recommended) or a flora export test.
  Asked twice, not answered yet.
- The Meshy and Tripo plan tier, which decides whether those models, clips and textures can be sold.
- Whether the culture kits may be sold at all, or stay the game's own.

## Rules that still apply

- Branch sessions run the lints, not the full `test_all.py` (CLAUDE.md). Commit with
  `python3 tools/commit.py -F msg.txt`.
- Godot is the canonical Krator. Do not republish the Krator Worlds gallery.
- No pull request unless the owner asks.

## Sources

- https://sandial.itch.io/ixtalum-ancient-maya-mega-pack
- https://sandial.itch.io/aurelia-ancient-rome-mega-pack
- https://sandial.itch.io/jinlan-ancient-china-mega-pack
- https://sandial.itch.io/sunken-atlantis-mega-modular-pack
- https://sandial.itch.io/aurelmont-kingdom-realm-modular-3d-pack
- https://sandial.itch.io (the profile: every other pack and price)
