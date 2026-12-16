# Asset-pack plans (2026-12-15)

Plans for five packs, after `HANDOFF-ASSET-PACKS-2026-12-15.md` and `ASSET-PACK-NOTES.md`. Each pack **polishes,
remixes and adds to what the repo holds**: nothing here starts from an empty file. Every pack is pared of Krator
(names, lore, glyph signage, sigils) and cut into pieces someone else's game can use. Section 1 is what all five share
and is built once. The pack names are working names.

## 1. What all five share

### 1.1 Three engines

| Layer | Form | Godot | Unity | Unreal |
|---|---|---|---|---|
| Meshes, textures, clips | glTF 2.0 with a shared `Textures/` folder, and FBX written by headless Blender | reads glTF | reads FBX (or glTF by package) | reads FBX |
| Collision | box and hull nodes in the file, named for each importer | `-colonly` | generated from the same nodes by the importer script | `UCX_` |
| LODs | two reduced copies a piece, in the file | by suffix | LOD Group by suffix | by suffix |
| Scenes | **one instance list a scene** (piece id, position, rotation, scale, lights, cameras) as JSON | a loader script | an editor script that builds a prefab | a Python editor script that builds a level |
| Sim, player, mount | data as JSON, a small runtime an engine | GDScript | C# | Blueprint-callable C++ or plain Blueprint |
| Shaders | standard PBR everywhere; three optional ones (wind, glow pulse, weathering) | `.gdshader` | Shader Graph | Material functions |

The content and the data are written once. Per engine there is a loader, the optional shaders, and (packs 4 and 5) a
runtime. **Godot first; the others follow** (owner, 2026-12-15): a pack ships when its Godot package passes, and the
Unity and Unreal packages come as updates, Unity before Unreal.

Nobody has opened a pack in Unity or Unreal on this machine. Each needs an install and a scripted import test
(headless: Unity's batch mode, Unreal's commandlet) before a pack claims it. Until then the claim is "FBX and glTF
with collision and LODs", which is what the eight bought packs claim.

### 1.2 The pipeline (built with pack 1, reused by the rest)

Each step is an idea from `ASSET-PACK-NOTES.md`, with its number there.

1. `packs/<pack>/registry.json`: the binding list. Per piece: the pack's name for it, the Krator source it comes from,
   class, triangle and material budgets, grade, what was changed (idea 14). A status command lists what is missing.
2. `tools/pack/export.py`: from the registry to glTF, with `extras.lib` resolved to real maps, UVs in metres written
   as `KHR_texture_transform`, textures shared in one folder (ideas 7, 8).
3. Collision and LODs written into the file (idea 6).
4. FBX through headless Blender, from the glTF, so the two cannot differ.
5. `tools/glb_lint.py`: every exported file read back (idea 1). Plus the pivot and footprint check (3), the coplanar
   audit (4) and the material lint (15).
6. `manifest.json`, `animation_index.json`, `scene_stats.json` (ideas 2, 5), and a guide generated from them (11, 19).
7. The scrub: a rename table (Krator name to pack name) applied at export, and a check that no exported name, texture
   name or node carries a Krator word. Glyph signage and sigils are removed or replaced by plain marks in the source
   asset, not painted over.
8. Marketing from the manifest: a sheet a category, a technical sheet, an animated preview, a cover.

Where it lives: `packs/` and `tools/pack/` in this repo; exported packs go outside it. Core never references `packs/`
(a rule for `tools/check_insulation.py`).

### 1.3 Town Lite: the simplified sim

Spun off `claude/town-audit-adapters-c95cc8` (8 commits ahead of this branch's base, 240 behind it). That branch has
the pieces as plain data and pure rules, none touching a node:

| Taken | From | What it gives |
|---|---|---|
| shifts, sleeping hours, days off, a 24-hour schedule by role | `godot/krator/sim/town/ktown_rota.gd` | where each citizen should be, by the hour |
| need meters (eat, drink, sleep, company, wash) rising by the hour and filled by acts | `ktown_needs.gd` | "take care of themselves" |
| the one mover and the walking pace | `godot/krator/kmover.gd`, `game_pace.gd` | going back and forth |

Left out: the goods books, bounded stores, the governor, spoilage, money, trade, unrest, meetings, crises. A Town Lite
citizen has a home, a job at a place with a number of slots, places that fill each need, and a schedule. Meals are
"at a place for a time", not food taken from a store.

- **Data**: `places.json` (id, kind, position, slots, the anchor each slot stands or sits at), `people.json` (id, home,
  job, role, look), `roles.json` (schedule, need rates). A buyer edits these or writes their own.
- **Runtime**: one small module an engine, the same rules. Walking uses the engine's own navigation.
- **Proof**: one seed gives one day's log (who was where each hour) in every engine, compared as the hash baseline
  compares pages. That is the conformance test for the Unity and Unreal ports.
- It is a fork with its upstream recorded, as vendored fragments are: `packs/town-lite/UPSTREAM.md` names the commit
  each file came from, and a drift report replaces a silent re-sync.
- Citizens are `core/charactermodels` figures on the CC0 clips only (section 1.4).

Packs 4 and 5 ship it. Pack 2 may (a camp's day).

### 1.4 Licence gates (settle before any pack is listed)

| Thing | State | For the packs |
|---|---|---|
| Bodies (MPFB2, MakeHuman) | CC0 | fine |
| Hair and beards | 38 items CC-BY 4.0 | credit them, or use the CC0 ones only |
| Clips: Quaternius UAL 1 and 2, KayKit, Mesh2Motion | CC0 | Town Lite's clip set comes from these |
| Clips: CMU mocap (36 files) | resale forbidden | never in a pack |
| Clips, fauna models, 145 of 587 hand props, 79 texture sets from Meshy or Tripo | the owner is on the paid tier of both (2026-12-15) | fine: they may go in a pack |
| Texture library | about 90% generated | itch's AI disclosure on every pack |
| Audio | 489 of 1,216 clips not re-sharable | no audio in packs; a trailer's music is synthesised |
| Provenance of each pack piece | not recorded per piece | the registry's `source` and `made_with` fields, checked at export |

## 2. Pack 1: trade goods ("Cargo and Commodities")

**From the repo.** The 266 GLBs of `godot/data/props/trade/` with 1K PBR embedded, and `cargo_amounts.json`. They are
the closest thing to store-ready. About 60 carry a Krator place or people as the file's first word (`jimjam`, `xau`,
`kimr`, `talovolci`, `ord`, `dalab`, `crown`), and more inside the name (`valgevask`, `hookfleet`).

**What sets it apart.** Every prop knows what it holds: the good, its kilograms, its volume, its bulk density
(`godot/krator/CARGO.md`). None of the eight bought packs has that. The manifest carries it, so a buyer's inventory or
trading system can read a crate's contents from data. The `__heap`, `__piece`, `__base` and `__bin` variants become
documented fill levels and stack pieces.

**Polish.** Rename by the table; group into about ten categories (grain and food, drink, textiles, metals and ore,
timber and stone, dyes and spice, luxury, machine parts and salvage, containers, bulk heaps); find and remove stamped
glyphs on textures; share textures between files; one box a prop; one LOD.

**Add.** Empty and open states of the main containers (crate, barrel, amphora, sack, chest), loaded pallets and
stacks as prefabs, three scenes from instance lists: a warehouse, a dockside, a market row.

**Engines.** Static props: the whole of section 1.1's first four rows and nothing else. This is the pilot that proves
the pipeline.

**Done when.** 266 or more pieces pass the lint in glTF and FBX, the manifest lists a good and a mass for each, the
three scenes load in Godot and Unity from their lists, no exported name carries a Krator word.

**Started 2026-12-15** (`tools/pack/README.md`, `packs/cargo/pieces.json`). The first export is 175 props in 242
files, 178 MB, every file read back by `tools/glb_lint.py` with no error. What it found:

- **24 sources are held.** The names were the small part of the scrub: 20 props have a plaque, stamp, tag or label in
  Krator script or with a Krator name **painted into the texture**, which no name check finds. They were found by
  reading contact sheets of the base colour images. Each is released by rebuilding it from its builder with a plain
  plaque. The other four are not cargo (the game's emblem kit, a relic's two LODs, a Longsong prop).
- **14 more are exported with a drawn mark and no writing** (linked rings, a wheel, an arc over a pentagon). Whether
  those stay as makers' marks is the owner's call (`marks` in the binding list). Only each prop's first material was
  read on the sheets; the second materials are still to read.
- **What a prop holds**: 173 of the 175 carry a capacity in kilograms and cubic metres, 22 of them as stacks with
  their pieces and slots and 2 as a bin and a heap. Only 44 name the good they were made for; the manifest says so.
- **Textures are not shared.** Each prop has its own baked atlas (1,152 distinct images in 1,426), so a shared texture
  folder would save about a seventh, not the four fifths the bought packs waste.
- 66 images are not powers of two (768 x 512 and the like): a warning, to settle before Unity.
- Five props have more than four materials (up to eight): the budget's warning.
- **Godot 4.7.2 loads all 242 files** and each agrees with its manifest (root, triangles, size, the three texture
  slots, sockets): 0 failed, headless, so nothing was looked at (`tools/pack/README.md`, "What Godot does").
- Not yet: FBX, collision meshes, LODs, the three scenes, renders.
- **Every export writes a private fingerprint registry** (`packs/cargo/fingerprints-0.1.0.json`,
  `tools/pack/fingerprint.py`): the marks that prove a file found elsewhere is one of the pack's, after renaming and
  re-export. `tools/pack/README.md` has what it survives and what it measured. The other packs get one the same way;
  Town Lite's signature is its tuned tables and its day log (to do with the sim).

## 3. Pack 2: caravan and camp ("Caravans and Camps")

**From the repo.**
- `kits/tents`: 25 culture-neutral tent forms in 11 dresses, 39 manifest pieces, with interiors
  (`kits/interiors/sets/tents.js`).
- `godot/data/vehicles/carts-sleds.glb`, and the war-camp stations in `godot/data/stations/war_camps/` (field
  kitchen, forge wain, triage table, muster post, map table, ballista windlass), the expedition camp brazier, the
  travel trunk.
- `core/camp`: the census and the ring and horseshoe pitch, as plain records.
- Pack beasts from the fauna rigs (camel, horse, yak), if section 1.4 allows each.

**Polish.** The tents are vertex colour only: give them cloth, felt, hide and canvas from the library, and rename the
dresses for what they are (steppe felt, desert wool, army canvas, silk pavilion, scrap, hide), not for whose they
are. Bake the Godot-driven stations to clips (note idea 9): flaps, flags, the fire's flicker on a bone, cart wheels.

**Add.**
- **A camp from a number.** `core/camp`'s pitch as a pack feature: give a head count and a layout (ring, horseshoe,
  rows, a halt along a road) and get an instance list. It is data in and data out, so it runs in all three engines.
- Camp clutter: bedrolls, cook sets, water skins, picket lines, pack saddles, a loaded and an empty state for each cart
  (loads drawn from pack 1's pieces, baked).
- Four scenes: a caravan halt at a well, a mercenary camp, a nomad ring camp, an expedition base.
- Optional: a camp's day on Town Lite (wake, cook, tend beasts, stand watch, sleep).

**Done when.** A camp for 12, 40 and 120 people generates, loads and passes the overlap audit in Godot and Unity;
every tent has an interior or a closed flap; every animated piece plays from its file with no script.

**Started 2026-12-15: the carriers** (owner: "include wagons and pack animals the trade goods can easily load on
to"; `packs/caravan/pieces.json`, `tools/pack/export_rigs.py`, `tools/pack/README.md`). Working title of the half
that exists: "Caravans and Pack Trains". The camp half was started the same day (owner: "Build the camp side now"),
below the carriers' list. The first export is 54 files, 92 MB, read back by the lint with no error:

- **13 animals**, rigged, with their clips (walk, trot, idle, graze; the camels couch and rise): donkey, mule, hill
  mule, horse, pony, bactrian camel, dromedary, yak, water buffalo, llama, goat, sheep, herding dog. They come from
  `godot/data/vehicles/fauna_rigged.glb`, one file an animal.
- **35 harnessed animals**, each a file of the animal with one harness: 26 as the game drew them (pannier boxes,
  water jars, salt baskets, waterskins full and empty, pack loads, tent loads, draught harness, riding saddles, a
  plough yoke, milk churns) and **9 empty pack saddles that take the cargo pack's goods**. Only two empty saddles
  existed (the hill mule's pannier saddle, the dromedary's pack frame), so the hill mule's is refitted to seven more
  animals by the exporter. That is the one place the pack's vertices are not the game's.
- **16 vehicles**: a covered wagon, a flat dray and a sledge with open beds; a cask dray (its casks are part of its
  body), a canopy carriage and a bowtop living wagon without. And **ten carts and sledges baked from the game's plain
  carts** (`carts-sleds.glb`, which the game shades at run time from the material library): an open and a hooded
  four-wheel wagon, a farm cart and a hooded cart, a hand cart, a plank cart, a camel cart, a felt-hooded supply
  cart and two hand sledges. Their textures are baked from the library sets the game uses (512 px, albedo, normal,
  ORM), their wheels cut out by shape, their drawn loads taken off. Wheels are nodes that turn about their own origin.
- **22 carriers have 40 load beds**: a socket at the bed's floor and, in the manifest, its size and the mass it
  takes. A pack saddle has three, its two sides (`Socket_Load_Left`, `Socket_Load_Right`, where its drawn pannier
  boxes were) and its top; the rule fills the sides in turn first, so a load cut by mass stays even. The rule is the
  game's (`CARGO.md`), written into the pack's README. `LOADS.md` counts every one of pack 1's 173 props on every
  carrier: 3,106 of 3,806 pairs fit, every prop fits at least one carrier. The masses are the game's `pack_kg`; the
  llama's, the pony's, the three wagons' and the ten baked carts' are set for the pack and marked for review.
- **Every image is a power of two and every normal-mapped mesh has tangents** (`tools/pack/finish.py`, both packs):
  the lint's 115 warnings on pack 2 are 4, each a baked cart with 5 or 6 materials over the budget of 4.
- **18 sources are held**: the game's own beast, three wild animals, a second herding dog, two boats, a raft and a
  gun, the court and war dress of one house, a ritual dress, two more dresses of the living wagon, and four loads
  drawn onto vehicles (the cargo pack's goods go on those beds instead).
- **Writing in an atlas again**: the sledge's shared atlas had a sign plate with two English slogans and a tally
  chart. They are painted flat on export (`redact`). Five more pieces carry a drawn mark with no writing (`marks`).
- **Godot 4.7.2 loads all 54 files** and each agrees with its manifest (bones, clips by name and length, parts,
  wheel pivots, sockets, load beds): 0 failed, headless, so no clip was watched and no load seen in the engine. The
  first run failed 23 files: the game's rigs list some sockets as skin joints, which Godot makes bones; the exporter
  now takes them out of the skin (`tools/pack/README.md`, "What Godot does").

What is weak, and the owner's to weigh:

- **The animals are the game's low-poly rigs** (3,000 to 15,000 triangles with a harness, thin legs, plain heads):
  below pack 1's baked props and below what the listing photographs of bought packs show. They read at caravan
  distance, not in a close shot.
  Making them better means new models (Meshy, the owner's paid tier, under `godot/CLAUDE.md`'s sign-off), rigged to
  the same bone names so the harnesses and beds carry over.
- The harnesses the game drew full (26) are whole-file states, not goods from pack 1: a buyer cannot unload them. The
  9 empty saddles are the ones to sell as loadable; the 26 could be cut to the few that show something the goods
  cannot (water jars, waterskins, milk churns, the plough yoke).
- **The baked carts are flat-shaded and plain**: the game's carts are low-poly boxes and the bake keeps their shape;
  the library's grain gives the wood and felt their surface, not their form. Their hitches are placed by rule (the
  front of the body) and their bed masses set for the pack: both to review. The camel cart, felt cart and sledges
  carry 5 or 6 materials, over the budget of 4.
- **The llama's side beds are 24 cm wide**, narrower than most goods, so most of a llama's load goes on top.
- Fixed in the weak-areas pass (2026-12-15): beds on ten more vehicles (were three), side loads that fill (were
  fixed baskets), images in powers of two and tangents on every normal-mapped mesh (were 115 warnings).

**The camp half (2026-12-15).** 101 files, 228 MB, 0 lint errors with it:

- **37 tents, shelters and struck tents** from the tents kit (`kits/tents`, through its Godot export): ridge, bell,
  cone and black tents, yurts and marquees in three sizes, wedge tents, flies, an awning, round-end tents, a wagon
  tent, a privacy screen, two goat-hair tents, seven dressed tents (a bone-frame hide tent, a gilded marquee, a scrap
  tarp tent, a striped pavilion, a painted bell tent, a rug-hung tent, a patched ridge tent) and three struck tents
  packed for a pony, a camel and a yak. Each is textured from the kit's own maps with its vertex colours kept (glTF
  multiplies them in, as the game's shader does), furnished inside, with its camp gear beside it. 28 list their
  interior's box, 31 doors are sockets, hearths and hung lamps too. Their names are by look: no people's name ships.
- **A camp from a number**: `Tools/camp_layout.py` (the pack's own, standard library only; its rule is core/camp's
  ring and horseshoe pitch restated, with army rows and a road halt added). Four styles (army, steppe, desert,
  expedition), four formations; 48 camps for 12, 40 and 120 heads ship in `Camps/`, each with 0 overlaps, and
  Godot places every one from its own reading of the files (`check_pack.gd`).
- Held: the kit's two whole camps (one mesh each, 100,000 and 38,000 triangles): the layouts place tents instead.

**The camp half's open issues, worked the same day** ("Caravans and Camps" now; 142 files, 309 MB, 709,552
triangles, 0 lint errors, 7 warnings):

- **Camp gear, 41 pieces of its own** from the catalog props: bedrolls (single, quilted, a row of camp beds, a pelt
  mat), fires and cooking (a campfire, two fire pits, a coffee hearth, a roasting spit, a cauldron, a kettle on a
  tripod, a cook pot, a stew pot, pots in a net), water (skins full and empty, a skin stand, a hide bucket, a well
  head), tack (saddle racks for horse and camel, a trestle, saddlebags, a hitching rail, a hay rack), light (two
  braziers, a floor lantern, a hanging lantern, a lantern pole) and stores (a woodpile, a rug roll, a travel chest, a
  bench, two tables, a map table, an armour stand, a churn on a tripod). Rope coils, hay bales and a manger were left
  out: single blocks, or not reading as what they are. The tents still carry their own gear merged in.
- **Door flaps**: every enclosed tent has a canvas flap at each doorway, propped open as an awning at rest, with the
  clips `flap_close` and `flap_open` in the file (an animated piece that plays with no script).
- **The camp rule in GDScript and C#** (`Tools/camp_layout.gd`, `Tools/CampLayout.cs`, C# 5 and System only) beside
  the Python, reading the styles from `Camps/styles.json`, which a buyer can edit. The C# was built with the compiler
  Windows ships and lays all 48 camps out to the millimetre.
- **The four scenes** (`Scenes/`): a caravan halt at a well (desert, 126 pieces), a mercenary camp (army rows, 119),
  a nomad ring camp (steppe, 134), an expedition base (12 heads, 67): tents, gear by role at every door, seats close
  about each fire with the working gear outside them, side fires with their own seats, beasts tethered at rails (one
  for three beasts) with hay and water at the line's ends and the tack beside the shelter, a herd, wagons, point
  lights at every hearth, lamp and fire, and three cameras (eye level, wide, overview), each kept 1.5 m or more from
  every piece; 0 overlaps. The first shots in Godot showed half of each eye-level frame bare ground, sparse gear and
  the mercenary camp's picket line 50 m off: the camp rule centred a rows camp's outer arcs on the hearth at its
  head (fixed in all three ports; `test_camp.py` now holds latrines and pickets within 25 m of a tent).
- The lint now fails a material with a colour image and no normal or ORM image (Godot's check caught three tents
  whose kit families are colour-only; the baker now takes the library's maps for them, as the game does).

Still to do: the camps and scenes checked in Unity (no Unity on this machine), a loaded and an empty state of each
cart baked with pack 1's goods (the rule and `LOADS.md` ship; the meshes do not), a fresh export of the tents kit
(the one used is of 12-08; one dress was added on 12-14), the scenes' gear set inside the tents rather than only
about them. The tents and the gear are the game's low-poly shapes, like the carts.

## 4. Pack 3: the Rift as a fungal, glowing forest ("Mycelia", a flora and biome pack)

**From the repo.** `biomes/rift` is 38 plants on six stations (highland, jungle, maze, plateau, savannah, the full
page), several already strange enough to keep (lantern tree, candle stalk, anemone stalk, prism bush, parasol tree,
cloud bell palm). `core/biome/33-core-fungoid.js` is the shared fungoid module, and 311 census entries across the
biomes are fungal, mossy or glowing (the Throne has 37, the Loom Chasms 10). The Rift's maze and plateau give the
ground: canyon walls in strata.

**Remix.** A standalone scene and biome of its own, the size of the original Rift station, its base code cloned off
`biomes/rift` (owner, 2026-12-15): a new `biomes/<name>` beside the Rift, which stays as it is. One station, not six.
About 60 species in families: cap trees in three sizes, shelf fungi for trunks and cliff faces, stalk lanterns,
puffballs, coral and antler forms, hanging threads, ground mats and glow moss, spore vents, glow pools. Half are the
Rift's and other biomes' plants re-proportioned and re-lit; half are new on the fungoid module.

**Add.** Modular canyon walls and ground tiles; a glow mask a species; night lighting presets an engine; fireflies and
spores as particle settings, not models.

**The gate, before anything else.** The hand-off's open check: export five species and one station to glTF and look
at them in Godot's standard material, with no Krator shader. Wind and the iridescent bark are ours; a pack carries
them as an optional shader an engine, driven by vertex colour, and must look right without it.

**Engines.** Emission is standard glTF. The glow's pulse and the wind are the two optional shaders of section 1.1.
Trees get the two LODs and an impostor (`core/biome/34-core-impostor.js`).

**Done when.** Sixty species pass the lint, each with a glow mask and LODs; four scenes (a night grove, a canyon
floor, a canopy of caps, a glow pool) hold 60 frames a second on the Arc lane in Godot; the same scenes load in Unity.

**No licence problem**: no characters, clips or audio. The cleanest pack after pack 1, and the first of a flora series.

## 5. Pack 4: the hero scene, one great tree ("Skyroost")

**From the repo.** Mav's Refuge in Godot (`godot/mavs_refuge/`: the arch builder, layout, the giant trees, interiors,
the sim layer, the nomad camp), `kits/beast-riders` (78 pieces, among them the rookery tower, the raptor stable and
the great byre), the capstan rig, `world_walk.gd`'s third-person view, and `KMount` (a rider seated on a fauna rig, on
the ground).

**Remix.** One colossal tree in place of a grove: buttress roots, four or five tiers of limbs, the Refuge's houses,
platforms, stairs and rope bridges wound round the trunk, the capstan lift from the ground, and the rookery at the
crown with launch spars. About 40 citizens on Town Lite: roost keepers, riggers, cooks, a smith, children.

**Add.**
- A third-person player with a follow camera, taken from `world_walk.gd` and cut free of the game.
- **Flight.** Mount at the rookery, take off, flap, glide, bank, dive, land on a marked perch or the ground. `KMount`
  seats the rider; the flight model, its camera and the clips (perch idle, take-off, flap, glide, bank left and right,
  dive, land) are new.
- A setting that survives being seen from the air: the tree on a mesa or above a sea of fog, with a drawn far field.
- Flight-safe collision on the whole tree, and LODs that hold from 500 m.

**Engines.** This is the one pack whose value is in code. Plan it as two products:
1. **The scene and its pieces** for all three engines, with Town Lite.
2. **The playable demo in Godot**, packaged by `tools/package_itch_demo.py` as a free download. It is the pack's
   trailer, and the best advertisement for the other four.
The flight controller goes to Unity after the Godot one is settled, and to Unreal last.

**Risks.** The mount: no pterosaur file was found by name in the Godot data. Girder's roost bay perches them, so one
may sit inside a fauna pack; no flight clips were found, and a fauna model's licence follows section 1.4. Wing
skinning. The canopy's draw cost.

**Done when.** A player walks from the roots to the crown, mounts, flies a lap and lands, at 60 frames a second on the
Arc lane; 40 citizens keep a day; the static scene loads in Unity with collision.

## 6. Pack 5: the Southeast Asian settlement and building kit ("Suvarna")

**From the repo**, as the owner says, enough for the scene already:

| Kit | Pieces | What it brings |
|---|---|---|
| Islanders | 211 | houses on piles, saddle roofs with horned ridges, spire roofs over thatch, harbour and palace pieces |
| Xanadu and its sets | 169, plus gardens 73, citadel 24, temples 7, the lake houses | houses in poor, middle and rich, garden and water tiles, rills, modular temples and halls, walls and gates |
| Ria | 76 | palaces, scripture pavilions (mondops), pantheons, wharves, bazaars, glazed masonry |
| Eternian | 108 | the canal city, scholar-official courts, towers, tiered roofs, and `core/modhouse` records |
| `kits/ringsea`, `kits/crops`, `kits/transit` | | boats, rice and its fields, canal locks and quays |

**Remix, in three tiers and four grades.**
- **Royal**, after Thai court architecture: stacked, overlapping gable roofs with swept finials and carved
  bargeboards, gilt gables, a throne hall, open pavilions, spired pavilions, bell-shaped and corn-cob towers, a walled
  compound. Sources: Ria's palaces and mondops, Xanadu's citadel and garden tiles, Eternian's tiered roofs.
- **Temple**, after Angkor: sandstone on laterite, five towers on a stepped base, galleries under corbel vaults, a
  causeway with serpent balustrades, gate towers, libraries, a moat and a reservoir. Sources: Xanadu's modular
  temples, Ria's pantheons and masonry. All designs original and generic: no copy of a real monument.
- **Town and village**: teak houses on stilts, shop rows, bamboo and thatch houses, rice barns, floating houses, a
  floating market, spirit houses, bridges, paddies on terraces. Sources: the Islanders, Xanadu's three housing grades.
- Grades run poor, middle, rich, noble on the same slots, named in every piece (note idea 18).

**Modular for someone else's game.** A `core/modhouse` spec for the style: stilts or plinth, wall panels, verandah,
roof tiers, gable boards, finials. Each part exports as a snap piece on a grid, and each recipe as an assembled
building. That answers the hand-off's gap ("our buildings are whole pieces, not modules") for this kit, and the buyer
gets both.

**Add.** The roof system above all: the multi-tier swept roof is the look, and no kit has it as parts. Carved
bargeboards and finials, relief friezes, guardian figures, the serpent balustrade, glazed roof tile in two colours.
Textures the library may lack go to `core/materials/PROMPTS-NEEDED.md` with prompts (sandstone relief, laterite,
glazed tile, gilt lacquer, teak, woven bamboo, nipa thatch) after a search of the library for sets to reuse.

**Town Lite.** Farmers to the paddies, vendors by boat to the market, the monks' dawn round, a court day in the
compound. Citizens need clothes for the setting: wrap skirts, shoulder cloths, court dress, robes, from the
`core/charactermodels` garment tools.

**Four scenes.** The royal compound, the temple mountain, a canal market town, a paddy village.

**Two stations with a script (owner, 2026-12-15).** Each is a small scene that plays by itself, as the game's hero
stations do, and ships with its script as data (who, where, when, which clip) so the three engines run the same one.
- **The floating market.** Vendor boats moored and under way on a canal, stalls on the banks and the piers, goods from
  pack 1 in the boats. The script: boats arrive at dawn and tie up, buyers walk the bank and the piers, stop, haggle
  and carry something away, a cook boat serves, boats leave by noon. It is Town Lite with a timetable for boats added,
  not a trading sim: nothing is priced and no stock is counted.
- **The muay thai arena and the martial arts school.** A raised ring under a roof with a crowd, a band's corner and a
  shrine; beside it a training hall and yard with bags, pads, a weapons rack and a teacher's dais. The script: the
  pre-fight ritual dance, three rounds with clinch, knee, elbow and kick exchanges, a knockdown and a count, the
  crowd's reactions; in the school, a class drilling in rows and two pairs sparring. From the repo: the karate mocap
  and the combat clips (the raids and ability-bar work), `core/charactermodels` fighters and garments. New: muay thai
  clips (the ritual dance, clinch work, the round kick and its check), the ring's dress, shorts, arm bands and head
  band. Clips that are CMU mocap stay out (section 1.4); what the karate set came from is to be checked first.

**Done when.** The modhouse spec builds every grade; each part snaps and passes the pivot and coplanar checks; the
four scenes and the two stations load from lists in Godot; 80 citizens keep a day in the market town; the market's
morning and the fight each play from start to end with no hand on them.

**Sacred imagery is in** (owner, 2026-12-15): shrines, spirit houses, guardian figures, the ring's shrine and the
pre-fight ritual. The designs are original; no copy of a real monument or a real image.

## 7. Order

| Step | What | Why here |
|---|---|---|
| 1 | The pipeline with pack 1 | smallest content risk; everything else reuses it |
| 2 | Pack 2, and Town Lite begun in parallel off the audit-adapters branch | reuses pack 1's pieces; adds clips and the camp generator |
| 3 | Pack 3's export gate, then pack 3 | independent of the rest; can run in its own session from step 1 |
| 4 | Pack 5 | Town Lite's first full host; the most content already in hand |
| 5 | Pack 4 | the most new code; wants Town Lite and the pipeline settled |

Unity import tests begin at step 1 and Unreal's at step 2, so that no pack is finished before its engines are tried.

## 8. The owner's decisions

Answered on 2026-12-15:

1. Meshy and Tripo: the owner is on the paid tier of both, so what they made may be sold.
2. The fungal forest is a standalone scene and biome the size of the original Rift station, cloned off the Rift's code.
3. Godot first; Unity and Unreal follow.
4. Sacred imagery is fine.
5. "They can remix with credit." Read here as both: the culture kits may be remixed into packs, and a buyer may remix
   a pack if they credit it. The second half is a licence term and wants the owner's wording before a listing.

Still open: the pack names, and the licence text.
