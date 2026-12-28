# KLPLANT: L-system plants on the Realistic Tree shader (Godot-only, 2026-12-15)

A rule-driven grower for plants, written in GDScript for Godot 4.7.2: no three.js twin (the HTML pages are retired). It
makes round, tapered branch tubes and leaf cards, either as a plant of its own (a bush first) or grafted onto a tree the
biome kits already draw (twig sprays off the kits' rod boughs).

| File | What |
|---|---|
| `lplant.gd` | the grower: a stochastic, parametric L-system (rules as text, arguments as Godot `Expression`s), the turtle, the pipe-model radii, the mesh (tubes and cards) and its LODs |
| `lplant_presets.gd` | the species as rule tables: `bush`, `twigs` |
| `lplant_lib.gd` | a preset baked once into K variants (cached), and the Realistic Tree material for one |
| `lplant_field.gd` | the placer: a preset's variants scattered by cell hashes on a ground, MultiMeshes in tiles with LOD ranges |
| `lplant_graft.gd` | twig sprays on a host tree's wood; `graft_protos` adds them to xa_flora's prototypes as one more part |
| `lplant_demo.tscn` | the test scene: the four variants at each LOD and a field, on a plain ground |
| `../../shaders/realistic_tree.gdshader` | the CC0 Realistic Tree shader (DeepCanionStudio, godotshaders.com), ported; its header lists every change |
| `../../tests/lplant/lplant_test.gd` | the headless test: determinism, budgets, bounded time, what the shader reads, the graft, the placer |
| `../../tests/lplant/lplant_shots.gd` | the RTX shots in the open world (`--mode=bush|graft|both|info`; `--drawn` loads the world's own plants) |

## The notation

A preset is an axiom and rules, in the bracketed L-system notation with parameters:

```
"A(l,o)": [
    {"if": "o < 3", "p": 0.5,  "then": "F(l) [ &(rr(32,58,1)) A(l*0.8, o+1) ] /(rr(125,150,3)) A(l*0.9, o)"},
    {"if": "o < 3", "p": 0.25, "then": "F(l) [ +(rr(16,30,6)) A(l*0.86, o+1) ] [ -(rr(16,30,8)) A(l*0.86, o+1) ]"},
    ...]
```

- A successor's arguments are expressions on the module's parameters, `g` (the generation), and `rnd(k)` / `rr(a, b, k)`:
  a unit value, and one in [a, b), from core/rand's integer hash (`tests/rand/krand.gd`) of (the variant's seed, the
  generation, the module's index in the string, k). Among a symbol's rules, those whose `if` holds are chosen by weight `p`
  on the same hash. No draw depends on how many came before it, so a variant is the same on every machine, in any build order.
- The turtle: `F(l)` a branch segment of l metres, `f(l)` a move, `+ -` yaw, `& ^` pitch, `/ \` roll (degrees), `[ ]` a
  child branch, `L(s)` a leaf card of s metres, `$` rolls the turtle level. Other letters are apices that draw nothing;
  the preset's `end` rules turn them into leaves once growth stops. `tropism` and `tropism_e` bend every F.
- A variant's seed is `hash(child(world seed, preset name), v)`; a field's plant is hashed from (world seed, preset, cell,
  salt), never from a draw order.

## The mesh

- **Round, continuous wood.** Each branch is one tube swept along its points: rings on parallel-transported frames,
  shared between segments, so a bough is round and unbroken, not a stack of planks. Ring sides by radius (`LODS`, up to 22 at LOD 0, 18 at LOD 1, 8 at LOD 2).
  A child branch starts sunk into its parent along its own heading; a tip closes to a fine point.
- **The trunk's foot** (2026-12-26, `_foot`, `FOOT`; `--old-trunks`): over the last few of its own radii a trunk spreads into four to six roots of uneven size, by the preset's
  `flare`, and it goes on nine tenths of its radius under the ground, for a tree on a slope; higher up it is a little out of round. Until then a trunk had five
  sides at the most in the world (a near tree is drawn from LOD 1), and a metre-thick one ten steps off was a board standing on the turf. Not a leaf moved for it.
- **The fork** (2026-12-26, `wood`, `fork_r`; `--old-trunks`): a bole that ends in two boughs or more keeps its girth up to there, and each bough starts inside it, its outer side
  flush with the bole's wall, goes up beside it for a little and leaves on its own line from where that has come as far out; a leader, which hardly leans, goes up the middle.
  Until then the bole was thinned to seven tenths there and every bough began at the one point it ended in: an hourglass, once the trunk was round. `lplant_test` cuts five kinds
  level at twenty heights and asks how narrow they get.
- **Bodies** (2026-12-26, `body`): a branch with a cross-section of its own (`#(flat, ribs, deep, turn)`) is not a tube but a skin: a cactus's pad, a barrel's flutes, a winged stem. With
  the preset's `own_r` its radii are the rules' own, in metres (`!(r)`), and it ends in a dome. **Straps and flowers** (`L` modes 6 and 7, `_laid_leaf`): a long leaf in several
  segments that springs out along its heading and bends over by its own weight, and a shallow cup that faces along it.
- **Taper by the pipe model.** At every point r = r_tip x n^(1/e), n the tips at or beyond it (e = 2.3): a stem thickens
  toward the root crown as it gathers its twigs.
- **Leaves.** Each `L` is a V-folded card (4 triangles) whose axis is the twig's heading lifted toward the light and out
  of the crown, rolled at random round it, its normal half the card's and half the crown's sphere (so the crown shades
  as a mass).
- **LODs** (`KLPlant.LODS`): LOD 1 drops wood under 6.5 mm and keeps 45 % of the cards (each grown by 1/sqrt(share), so
  the cover holds); LOD 2 keeps wood over 14 mm and 16 % of the cards. The placer draws LOD 0 to 14 m, LOD 1 to 40 m,
  LOD 2 to 120 m; only LOD 0 casts shadows.
- **Bounds.** At most `max_gen` rewrites and `max_modules` modules (rewriting stops at the cap and keeps the last whole
  generation). The test holds the triangles and the build time to a budget.

## What the shader reads, and the generator writes

`realistic_tree.gdshader` is one material for wood and leaves:

- COLOR exactly (1, 0, 0) is wood. On a leaf R = 0, G its wind and back-scattering weight (0.55 to 1 by its order), B its
  atlas cell / 8 (the library's cards are 3 x 3 sheets of sprigs).
- UV.y rises up the mesh: along a branch in metres over the bark's tile (continuing its parent's at the fork), from 0 at a
  card's base to 1 at its tip (the small wind is weighted by it, so a card's base stays on its twig).
- Alpha scissor 0.4, cull disabled. `distance_from_center_factor` (no default on the page) and `leaf_center_position` are set
  per variant to its crown's reach and centre.

## The light on a crown (2026-12-25, the owner: "the medium distance plants here seem too pastel-colored and contrast with the darker foreground green")

`shaders/lib/crown_light.gdshaderinc` is one law for the grown trees (`realistic_tree.gdshader`) and for the flat cards they turn into past
320 m (`tree_card.gdshader`). A crown is a body of leaves of one thickness: a light thins on its way in, so the side toward it is bright, the
heart dim and the far side dark; a leaf is bright face on and glows in its own deeper colour with the light behind it; the sky's light thins
toward the heart. `KLPlantLib.crown_half` gives each crown its own proportions (a column, a parasol), `CROWN_THICK` its thickness.
The page's leaf light is kept in its terms (the edge and back scattering, the light gradient) rather than replaced by `klight_std`; the sun
takes the clouds' and the ranges' shade through `lib/klight`, as the kit's foliage does.

What was wrong with it as it stood, all of it still drawn by `--old-crown-light`:

- The page SET the leaf's light (`DIFFUSE_LIGHT = ...`), and an engine calls light() once a lamp, so only the last lamp counted. The sky keeps
  the giant's lamp in the scene at no strength all day, after the sun: **every leaf of every grown tree stood in the sky's shade alone by
  day**. A shader's light() must add (`tests/lplant/lplant_test.gd` reads both shaders for it).
- Its light gradient ("dark inside the crown") was read the wrong way round, and the 1 / PI of the engine's lamps was left out.
- The cards were lit as one smooth surface, with a guessed darker leaf colour.

See it without the open world: `tests/lplant/crown_studio.gd` (one species under the open world's own sky and grade: as it was, as it is, and the
same leaves in the kit's shader) and `tests/lplant/far_card_look.gd` (each species beside its card under seven lights, the mean colours
measured; both need a renderer).

## Textures

Leaves: `card.sprig.boxleaf` for the bush and the twigs (2026-12-23; `tint` in the preset colours it), the first leaf card
with a normal and a translucency map of its own: `lplant_lib.gd` reads both when a set has them, and `scatter` tints the back
light. Every other leaf card still lights flat, its back light the card itself. Wood: `bark.smooth`.

## A whole tree: the haze blossom (a trial against the kit's)

`KLPresets.hazeblossom()` grows Xanadu's haze blossom (`biomes/xanadu/src/50-biome-xanadu-species.js`, habit 'umbrella':
8 to 14 m, crownR 6 to 9 m, five to eight boughs, plum-brown bark, pale blossom) whole by the method: a trunk flared at
the root (`flare`, 1.5) forks at about 2.6 m into six boughs and a leader, each bough leaning 50 to 64 deg; boughs fork
two or three ways for three orders, then break into twigs ending in `card.blossom` sprigs (`leaf_cell_list`: its six
spreading cells; the last row is racemes). Bark `bark.cherry`, tinted plum. One variant: 10.2 m tall, 16.4 m across,
10,429 modules, 1,854 branches, 1,830 cards, [23196, 12196, 7064] triangles, about 150 ms.

The blossom needs the preset's own shader values (`"shader"`, applied by `KLPlantLib.material`): the page's leaf light is
tuned for a green leaf lit from behind, and `card.blossom` is beige (its shown pixels about 0.44/0.35/0.24 linear), so
at tint 1 the crown read olive-grey. `leaf_tint` (1.45, 1.5, 1.58: above 1 on purpose) and `scattering_exposure` 2.8
bring it to a pale white-green. A truly white blossom card would need less of this (PROMPTS-NEEDED.md is the place).

`lplant_shots.gd --mode=tree` (with `--drawn`) stands the kit's `tallhazeblossom` hero (left) beside it (right) 62 m
ahead of the meadow spot and takes `tree_pair`, `tree_lplant`, `tree_kit` and `tree_under`. It is not placed in the
biome: that waits on the owner's word on the shots.

## Every Xanadu tree (`lplant_xanadu.gd`; `KLPresets.by_name("xa.<key>")`)

The 23 branching species of `biomes/xanadu` grown from their own records by five habit grammars (spread, stems, weep,
cone, column; the file's header). Each variant's height is drawn in the species' band and its crown trimmed to the
species' radius (`fit_h`, `fit_r`: a length scale, then a plan scale within 0.55 to 1.25), its bole solved to the
species' rb (`r_root`), and its far LODs drop wood by the tree's size (`lod_r_k`). Colour: the tint is the species'
mean leaf colour over the card's measured mean (both linear), with a neutral per-plant gradient, so the card keeps its
detail and takes the species' colour. Not ported, staying the kit's: the lotus trumpet, serpent stalk, breaker crown, hive
lily (no fork draws them). The palms, the tree ferns, the frills, the cacti, the desert rose and the violet plantain are grown since 2026-12-26 ("The big plants" below).

Measured (variant 0, LOD0/1/2 triangles): from 5.5k (cacao) to 75k (the 27 m chestnut-leaved oak), 400 to 5,300 cards,
40 to 900 ms; `lplant_test.gd` holds every species in its band, near its radius, under [120000, 45000, 15000].

`lplant_shots.gd --mode=lineup` (with `--drawn`) sets each species' pair (KLPLANT left, the kit's right) on a row of flat
studio discs 400 m over the meadow, every node placed before the first shot: a tree mesh added, hidden or moved after
the shots begin did not draw in the open world (a plain box did; not chased further).

What the lineup showed (2026-12-15): the method wins on form for the broadleaves (agate tree, ginkgo, chestnut-leaved
and veil oaks, wingnut, ring beech, lantern tree, ironwood, cushion tree: real forks and taper where the kit has a
stick and blobs). In that first pass the kit kept the species' signatures the grammars did not draw (the second pass,
below, adds them): the cloud pine's pads, the frost
willow's hanging curtains, wisteria's racemes, the beard tree's beards, the whorl olive's bottle bole, the braided
cloud tree's cloud. Sparse cards (`card.orchard.small`, `card.blossom`) leave the whorl olive, haze blossom and braided
cloud tree thin at distance. Nothing is placed in the biome.

### The signatures (2026-12-15, second pass)

The species the kit drew better got their signature from a few turtle words and a card mode, not a new grower:
`!(k)` widens a branch from that point on (the whorl olive's bottle bole, the beard tree's squat one), `~(a)` turns
the turtle round the world's up (the braided cloud tree's three stems on a helix: tilt t and turn 2t put each on a
circle of r0 = d sin t / 2 sin t), `$(1)` levels the heading, and `L(s, m)` gives a card's mode (1 hangs, 2 lies flat,
3 points any way out of a puff). In the grammar (`lplant_xanadu.gd`, `_spread`): strands of hanging cards that bend
down a segment at a time under a negative `Q` (`strands` from the twig tips: the frost willow's curtains, wisteria's
racemes on its raceme cells; `beards` from the boughs: the beard tree), pads of flat cards in two rings and a crown at
each bough's end (`pads`: the cloud pine), extra cards at a tip (`puff`). The lineup (`--only=<keys>` shoots a few)
shows each reading as its kind.

The frost willow's ribbons (third pass): card mode 4 is a ribbon, ONE card stretched down the whole curtain (its length a
share of the species' height in metres, clamped off the ground; `ribbon_w` its width), hanging flat, facing out of the
crown, unrolled, from a short arch of strand. Its art is the kit's own hanging-frond sheet
(`biomes/xanadu/tex/willow.albedo.webp`, an LFS file: `git lfs pull --include=` it in a fresh worktree): a preset may
name a kit's sheet by its path from the repo's root (`lplant_lib._leaf_tex`), since `card.willow.woolly` is upright
sprigs. That sheet draws its frond stem-up, so the species sets `hang` (the material's `leaf_flip_v` off: the wind still
lifts a card by its tip), and `lum` lifts its tint toward the kit's white. Twig orders cut to one, so about a hundred
ribbons hang under a few hundred crown fronds: 6.5k to 14k triangles at LOD0 (by variant), where the curtains of small cards cost 72k.

**Which end of a leaf's picture its stem is at** (2026-12-26): most library cards have it at the bottom of each cell, and a card is hung by
its bottom. Seven have it at the top (`STEM_ON_TOP` in `lplant_xanadu.gd`: spruce, larch, southern beech, giant bamboo, silver birch,
the lobelia larch, the samara maple). A species that wears one gets `leaf_flip_v` off by itself, in every region (`lplant_oidong.gd` asks the
same list; a species' own `hang` still decides). Before that their sprays hung by the tips, the cut end in the air. Look at a new card before
it is used; `--old-sprays` reads them all as before.

**The ranges' three conifers** (2026-12-26): `agatepine` (habit `pine`: whorls of long boughs that turn up at the ends, bare below), `mistspruce`
(`spire`: a narrow cone of boughs that hang and lift again, their side sprays rolled so none lies flat as a blade) and `krummholz` (`krumm`: a mat low to the ground, its longest
boughs away from the wind, three short leaders in the middle). The swirlbark ribbonpine (`swirlpine`) wears needles of its own colour since then: `card.pine`'s are green with orange twigs, and
tinted to gold every spray had a bright yellow outline (`tools/bake_plant_sheets.py ribbonpine`; the old ones with `--old-conifers`). The kit's builder (`godot/xanadu/xa_station_flora.gd`) hangs three to five
cards two to three metres long on a bough; `--old-conifers` keeps it. They need no new library: `KLPlantSwap` runs after its cache at every start.

**The big plants** (2026-12-26, `FAT` and `_fat` in `lplant_xanadu.gd`; `--old-succulents`): the bottle palm, dragon fruit, prickly pear, desert rose, silver fan palm, cloud
tree-fern, ember palm, violet plantain, traveller's palm, barrel frill and chasm frill. All stem, or a few great leaves on a fat one: the kit drew them as smooth cones,
square beams, faceted lumps and flat blades, and beside a path they were the crudest things in sight. Same designs and heights, grown with bodies, straps and flowers out of eight
pictures (`godot/data/xanadu-trees/tex/`, cut from the project's own cards by `godot/tools/bake_plant_sheets.py`; run `tools/lplant_leaf_cuts.py` after it). `H` is the height the world
draws them at (`KLPlantSwap` scales a variant by its top; what is under the ground does not count), `wood` beside it how high the stem ends, under a palm's leaves, and `fit_r` is left out: a plant with its own girth is not to be squeezed.
From 1,630 (violet plantain) to 5,220 triangles (dragon fruit) in the near stage, 460 (silver fan) to 1,450 (prickly pear) in the middle one.

The kit's barks and fuller crowns (fourth pass): every species the kit dresses with one of its own barks takes the same map
(`KBARK` in `lplant_xanadu.gd`, after `xa_flora.gd`'s look pass: bark0 the whorl stripes, bark1 the agate, bark2 mottled,
bark3 rufous fibre, bark5 smooth; `biomes/xanadu/tex/bark*.albedo.webp`, LFS), with the library set the kit takes for its
relief. `lplant_lib._leaf_tex` loads a map by path with a contrast (`bark_con`, spread about the mean, so the tint still
lands): the whorl's stripes x1.5 to 1.7. The agate is untinted (it is painted in its own colours), and a kit-barked trunk is
lifted x1.7 and its tint made half again as saturated, as the kit's bark shader draws it brighter than the Realistic Tree trunk (the owner, 2026-12-16: "a little washed out"; every pattern's contrast then x1.3 more, the agate's colours x1.35 in its map, its lift only x1.15). Cacao, the arch hornbeam and the
silver scrub keep library barks (the kit gives them none). The thin crowns were cards too small for their trees: the
braided cloud tree's cards x1.9 (lk 2.1), the whorl olive's x1.5 with two puffs a tip, the haze blossom's sprays 1.5 to
2.1 m with a third card and a puff at each tip.
The agate tree (fifth pass) now stands as the kit's: a clear banded bole of about half its height (bole 6), a vase of rising
boughs (lean 16 to 30 deg), a compact crown of larger cards, its bark bands a metre and more (`btile` 3.2 m).

**Kept as the kit's (the owner, 2026-12-16):** the dawn redwood: `KEEP_KIT` in `lplant_xanadu.gd`, `keeps_kit(key)`.

## Grafting onto the current trees

`lplant_graft.gd` draws points on a host prototype's wood (the bark shader's parts), weighted by area, by height (upper
wood first) and by reach from the trunk (outer boughs first), and sets a spray from six baked `twigs` templates at each,
its base sunk 3 cm into the wood. All sprays are one mesh in the host's model space, appended to the prototype as one more
part, so the existing tile pools draw it with the tree's own transforms (no new placement, one more draw a tile). The
large wind is off on grafts (the host's wood stands still). In the open world it is off unless asked:

```
$env:KRATOR_LPLANT_GRAFT = "<species>,<species>"   # xa_flora.gd grafts those species' hero and mid prototypes at load ("*": every species)
```

## Use

```gdscript
var lib := preload("res://krator/lplant/lplant_lib.gd").variants("bush", world_seed, 4)    # baked once, cached
var f: Node3D = preload("res://krator/lplant/lplant_field.gd").new()
f.setup("bush", world_seed, centre_xz, 40.0, func(x, z): return ground_y(x, z), func(x, z): return kept_out(x, z))
add_child(f)
f.rebuild()
```

## Tests and proof

```
& <godot> --headless --path godot --script res://tests/lplant/lplant_test.gd
python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/lplant/lplant_shots.gd -- --drawn --mode=both --out=<dir>
python tools/harness.py lock --lane rtx -- <godot> --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --lplant --only=door_transition --out=<dir>
```

## Measured (2026-12-15)

Headless (`lplant_test.gd`, 24 checks, all pass): the bush is about 11,600 modules, 2,130 branches and 2,070 cards, 2.4 m
tall with a crown 1.1 m round, its stems 36 mm at the root crown to 3.5 mm at the tips. Four variants, triangles at LOD
0 / 1 / 2: 15.3k to 21.2k / 6.3k to 8.1k / 1.7k to 2.5k (budget 32k / 12k / 4k); a variant builds in at most 225 ms (budget
2.5 s). A graft of 40 sprays on an 8 m host is 6.7k triangles in under 90 ms. In the open world (RTX), four variants bake in about
0.5 s and a 40 m field is about 190 plants in 15 tiles (150 MultiMesh nodes). Grafting every species of the open world at
once (`*`, for the shots only) took 3 to 5 s; it grafted some prototypes more than once (a prototype listed twice, or
adopted twice), which `graft_protos` now skips. A real deployment grafts the few species it suits: a 9.5 m tallhazeblossom
takes 96 sprays, about 8,100 triangles.

The perf gate (RTX 5060, `xanadu_open_perf.gd -- --drawn --lplant --only=door_transition,meadow`) passes 6 of 6 at
50 fps. At the meadow (open country, the world's own trees and sward round it) a 40 m field of 185 bushes holds 54.4 /
53.7 / 52.7 fps at 12:00 / 16:20 / 22:00 (p50; gpu 14.2 to 14.7 ms); the gate's notes record the meadow alone at 65 to 69
fps, so the field costs about 3 to 4 ms of GPU: thin margin. A wider deployment wants a lower density, LOD 0 nearer than
14 m, or LOD 0 without shadows. The door_transition stop placed no bushes: in this worktree the town table has no drawn
point for Erehwon, so the stop falls back to the scene origin, on the lake bed (below the lake's level, where the field
keeps out); it held 75 to 100 fps.

Vertex colours are stored at 8 bits a channel, so a card's cell comes back as cell / 8 within 1/255; the shader rounds it.

### What the shots show

- `bush_near`, `bush_field`: the bush at the meadow (the perf gate's open-country stop), among the world's own trees and sward.
- `graft_tree`, `graft_close`: a tallhazeblossom set twice in the open, without its sprays (left) and with them (right).
  The sprays read only up close: the library's `card.orchard.small` sprig fills little of its cell, so its leaves are small
  and pale against the kit's blossom cards. A denser sprig card (PROMPTS-NEEDED section 106) is what the graft waits on.

Not wired into biome placement yet: the owner looks at the shots first (2026-12-15).

The flame cypress, reworked (the owner, 2026-12-16: the kit's lathe column "reads as a flat surface"): its own habit`flame` (`_flame` in `lplant_xanadu.gd`): foliage to the foot on a short bole, a leader winding a slow helix, three steep sprays a node in dense fans, their reach a flame's profile (widest a quarter up, tapering to a point). 21 m, 35k triangles, about 4k cards.

In Xanadu, behind a switch (the owner, 2026-12-16): `KRATOR_LPLANT_TREES=*` (or `<species>,...`) swaps every prototype of a species KLPLANT grows for one of its three baked variants, scaled to the prototype's own height so the kit's placement stands unchanged (`lplant_swap.gd`; hero prototypes LOD 0, mid LOD 1; the dawn redwood stays the kit's). Its cost: 168 prototypes of 21 species, 3.2 M triangles, 12 to 21 s on the main thread while the library loads (a worker bake is the next step before it goes on by default). Shots: `lplant_shots.gd --mode=wired`; `--mode=protos --only=<pkey,...>` stands any of the kit's prototypes on the studio row.

## On by default in Xanadu, baked off the main thread, cached on disk (2026-12-17)

The swap (`lplant_swap.gd`: `plan`, `bake`, `adopt`) runs on xa_flora's library worker, so the main thread never waits on
it. `KRATOR_LPLANT_TREES=0` keeps the kit's trees; `<species>,...` swaps only those. The prototypes it replaces are set aside
while the library's fix-up passes run, so the passes do not polish meshes that are thrown away. That took the softening pass
from 19.5 s to 6.4 s and the crown pass from 15.3 s to 5.7 s. A near tree takes LOD 1 and a mid tree LOD 2: LOD 0 near drew
3.2 M triangles, the kit 0.28 M; now 1.27 M.

`KLPlantLib.variants` keeps every baked variant in `user://lplant_cache/` (`.res` meshes, crown centre and reach in their
meta). The key is the preset itself plus the source of `lplant.gd`, `lplant_presets.gd`, `lplant_xanadu.gd` and
`lplant_lib.gd`, so any change to them bakes again. `KRATOR_LPLANT_CACHE=0` turns it off. On Xanadu the trees take 19.9 s
cold and 4.1 s warm (63 variant sets read back).

The flora library's own cache (branch `claude/unruffled-booth-fbf168`) will sit before the swap, which then runs every
launch on the loaded prototypes; the set-aside step goes when the two branches meet.

## Weather wind and frost (2026-12-17)

`realistic_tree.gdshader` takes the weather's wind as `foliage.gdshader` and `bark.gdshader` already did: crowns lean down
`atm_wind` and sway harder as it rises (KRATOR 9). All three shaders wear frost on upper sides through
`shaders/lib/frost.gdshaderinc`. It lies above `atm_snowline` (xa_flora sets it from the climate's `snowline_m`, the line the
ground's snow uses, and resets it on exit) and wherever `atm_snow` says. `krator/atmos.gd` builds `atm_snow` from the
weather's falling snow and thaws it slowly; `Atmos.snow_hold` holds a value (`lplant_shots.gd --snow=1`, `--gale=4`).

Frost reads as snow, not a grey cast: it settles crisply on faces turned up (a hand-wide hash breaks it into patches), and
`realistic_tree`'s light() lights a frosted texel as a plain lambert surface instead of the leaf's translucency.

## The far tier: impostors, and leaves that keep their cut-out (2026-12-17, from CosmoTreeGen; the cards' own light 2026-12-25)

Past `IMP_R` (320 m) a swapped mid tree draws as an octahedral impostor of its variant: two triangles where the mesh had
thousands. The baker is `krator/kimpostor.gd`'s (its `trees` mode), in software, so it runs on the library's worker with the swap; CosmoTreeGen
(MIT, CosmonautFrog) bakes on the GPU through a SubViewport, which a worker cannot. `lplant_swap.gd` splits a variant's
coarsest LOD into wood (the bark's albedo through its own UVs) and leaves (UVs moved into their atlas cell), each in the tint its shader
gives it, and bakes an 8x8 grid of 48 px views: the root of the true colour, and the form (which way the leaf or limb faces, whether it is leaf
or wood, how deep it lies). `tree_card.gdshader` lights that by the tree's own law with the tree's own settings (`IMP_COPY`), so a tree keeps its
colour, tint, size, snow and cloud shade when it changes at 320 m: the mean colours of Xanadu's 27 species are within an eighth of their
meshes' over seven lights, two fifths at worst in one of them (`tests/lplant/far_card_look.gd`).

The atlases are kept in `user://lplant_cache/` beside the meshes (`<key>_v<i>_card8_48_c<IMP_VER_TREE>_<pictures>.*`): the last part is eight letters of
the content of the pictures the card was painted from. A card painted while a picture was still an LFS pointer came out white and was kept for
good (the pale "medium distance plants" in a fresh checkout); such a card is no longer kept. Raise `IMP_VER_TREE` when the bake changes. Each mid
prototype gets a twin keyed `...|3` with the bounds scaled by its own `s`; `xa_flora._compute` sends a tree past `IMP_R` to its twin's tile
(`Swap.far_key`). `KRATOR_LPLANT_IMPOSTORS=0` draws the mesh at every range. `octahedral_impostor.gdshader` stays the world stream's.

**Leaves that keep their cover.** `realistic_tree`'s leaves cap their mip level (KRATOR 11, Cosmo's leaves shader), and since 2026-12-25 the alpha is
cut at another height in the picture's smaller sizes (KRATOR 15, `leaf_cut_far`): `leaf_cuts.json`, measured by
`godot/tools/lplant_leaf_cuts.py` on each picture so that its cover at every size is what it is at full size. With one threshold for all of them
Xanadu's wisteria (cut at 0.82) lost three fifths of its blossom between 40 and 330 m and turned into a bare purple tree in front of its blooming card.
**A new leaf picture: run the tool** (`--check` says whether the table is the pictures', LFS pointers included; the test names what is missing).

## Oidong Valley / High Rift and Opal Valley (2026-12-19, behind switches)

Godot-only KLPLANT ports for **Oidong Valley / High Rift** (`lplant_oidong.gd`, prefix `"oi."`, switch `KRATOR_LPLANT_OIDONG`)
and **Opal Valley** (`lplant_opal.gd`, prefix `"op."`, switch `KRATOR_LPLANT_OPAL`). **Both switches are OFF by default**
pending owner review of the RTX renders. Xanadu's disk cache keys (`_src_hash` in `lplant_lib.gd`) and existing `kfruit.gd`
integration are untouched; `"oi."` / `"op."` presets append `_ns_hash` from their own module source.

### Infrastructure changes
- `godot/shaders/realistic_tree.gdshader`: added `leaf_uv_mode` (`0` standard, `1` left-stem `vec2(UV.y, UV.x)` for 1x1
  cards, `2` `card.leaf.photonic` 3-rosette UV rects) and grazing Fresnel iridescence (`leaf_irid`, `trunk_irid`) applied
  before `FROST_C` with zero `EMISSION` (strict Zero-Bioluminescence Law).
- `lplant_presets.gd`: routes `"oi.<key>[@<stage>]"` and `"op.<key>[@<stage>]"`.
- `lplant_swap.gd`: generalised `keys_for`, `plan`, `bake`, `adopt`, and `swap_protos` for namespaces (`"xa."`, `"oi."`,
  `"op."`) and 5-stage tiers (`STAGE_TIERS`: `seedling`/`sapling` take LOD 0 so thin stems are never dropped; hero/`|2`/`|h`
  take LOD 1; mid/`|1`/`*_mid` take LOD 2), plus worker-safe `nacre_caps` hook for `op.nacrepagoda`'s pleated `shell.nacre`
  lathe parasol domes (upgraded to iridescent `KratorBiome.BARK` by `OvOpalFlora.dress_materials`).
- Scene hooks: `ov_flora.gd` (guarded by `kit in ["oidong", "highrift"]`), `oh_flora.gd` (`allow_lplant = true`,
  `xa_oh.gd` passes `false`), `ov_station_look.gd`, and `xa_flora.gd` (worker `plan`/`bake`, main-thread `adopt` for Opal
  before `_dress_lib()`; worker `adopt` inside `_oh_task` for Oidong/High Rift so `_merge_oh()` stays **0.11 ms**).

### Growth stages (from rules, not uniform scale)
All 5 ecological stages (`seedling`, `sapling`, `juvenile`, `mature`, `veteran`) vary generation count, boughs/whorls/culms,
bole flare, crown width, leaf size, and veteran deadwood leaders (`jin`). `lplant_test.gd` verifies strict monotonic height
and branch counts plus `uniq_norm = 5/5` distinct vertex-normalized signatures (negative check: a 0.5x scaled copy collides).

| Preset | Stage Heights (m) | Branch Counts | Uniq Norm |
|---|---|---|---|
| `oi.cedar` | `[4.3, 9.9, 16.7, 34.0, 36.7]` | `[422, 842, 1367, 1892, 1894]` | 5/5 |
| `oi.cherry` | `[2.2, 4.3, 6.2, 12.9, 13.6]` | `[3, 25, 239, 792, 880]` | 5/5 |
| `oi.bamboo` | `[3.5, 7.2, 10.6, 16.9, 23.1]` | `[33, 97, 169, 289, 361]` | 5/5 |
| `op.opalbark_hero` | `[1.9, 4.4, 7.6, 11.7, 14.3]` | `[3, 31, 273, 758, 894]` | 5/5 |
| `op.prismkrummholz` | `[0.9, 1.6, 2.8, 4.3, 5.2]` | `[37, 164, 201, 255, 276]` | 5/5 |
| `op.nacrepagoda` | `[2.1, 4.1, 6.6, 10.1, 12.0]` | `[317, 644, 887, 1025, 1547]` | 5/5 |

### Per-species metrics (`lplant_test.gd`, variant 0, seed 7)

#### Oidong Valley & High Rift (`oi.*`, 23 grown; 21 swapped, 2 in `KEEP_KIT`)
| Species | H band (m) | H (m) | crownR band | crownR | Tris [LOD0, LOD1, LOD2] | Cards | ms | Status |
|---|---|---|---|---|---|---|---|---|
| `bamboo` | 10.0-20.0 | 16.9 | 1.5-3.0 | 3.4 | `[3888, 1724, 1360]` | 280 | 17 | Swapped |
| `bellpod` | 4.0-8.0 | 5.7 | 3.0-5.0 | 3.8 | `[2624, 1820, 856]` | 155 | 11 | `KEEP_KIT` |
| `bodhi` | 14.0-26.0 | 15.2 | 9.0-15.0 | 10.3 | `[17226, 5316, 1916]` | 1313 | 72 | Swapped |
| `camphor` | 12.0-22.0 | 16.9 | 7.0-12.0 | 10.9 | `[14152, 6788, 1864]` | 1276 | 66 | Swapped |
| `cedar` | 18.0-34.0 | 34.0 | 3.0-5.5 | 5.7 | `[18122, 7290, 2978]` | 1892 | 106 | Swapped |
| `chalice` | 16.0-30.0 | 29.6 | 6.0-11.0 | 10.8 | `[5164, 1208, 538]` | 482 | 21 | `KEEP_KIT` |
| `cherry` | 6.0-12.0 | 12.9 | 4.0-7.0 | 6.8 | `[14628, 7016, 3656]` | 1635 | 72 | Swapped |
| `cloudpad` | 5.0-9.0 | 6.4 | 2.2-3.6 | 3.4 | `[4114, 3050, 490]` | 392 | 19 | Swapped |
| `cloudpine` | 6.0-14.0 | 9.4 | 4.0-7.0 | 6.0 | `[4744, 1160, 572]` | 448 | 20 | Swapped |
| `ginkgo` | 16.0-30.0 | 19.4 | 6.0-10.0 | 8.7 | `[21544, 7840, 2176]` | 1530 | 98 | Swapped |
| `hazeblossom` | 7.0-13.0 | 8.8 | 6.0-9.0 | 8.1 | `[14108, 6828, 3576]` | 1575 | 72 | Swapped |
| `jade_bamboo` | 7.0-11.5 | 10.3 | 1.5-2.8 | 3.5 | `[2730, 1426, 998]` | 189 | 13 | Swapped (`oh_flora`) |
| `lattice` | 13.0-19.0 | 16.4 | 9.0-13.0 | 11.5 | `[11688, 3038, 1574]` | 1036 | 46 | Swapped |
| `maple` | 5.0-10.0 | 6.6 | 4.0-7.0 | 5.0 | `[9210, 5518, 2510]` | 630 | 43 | Swapped |
| `marblebirch` | 18.0-34.0 | 23.3 | 5.0-9.0 | 10.1 | `[17954, 6818, 1670]` | 1628 | 82 | Swapped |
| `mossball` | 7.0-13.0 | 9.0 | 3.5-6.0 | 3.7 | `[9006, 4046, 1590]` | 1380 | 54 | Swapped |
| `pagodafir` | 14.0-28.0 | 20.3 | 4.0-7.0 | 5.4 | `[2710, 730, 250]` | 242 | 12 | Swapped |
| `rift_larch` | 8.5-14.0 | 12.6 | 2.2-3.8 | 4.0 | `[12258, 7054, 3818]` | 1472 | 80 | Swapped (`oh_flora`) |
| `shangri_cherry` | 6.0-9.5 | 8.2 | 3.2-5.2 | 5.3 | `[14060, 8016, 3548]` | 1575 | 70 | Swapped (`oh_flora`) |
| `stupa` | 20.0-36.0 | 25.4 | 2.6-4.4 | 4.6 | `[878, 356, 168]` | 137 | 5 | Swapped |
| `temple_cedar` | 10.0-16.5 | 14.8 | 2.6-4.2 | 3.4 | `[12258, 7102, 2290]` | 1472 | 76 | Swapped (`oh_flora`) |
| `topiary` | 6.0-12.0 | 12.6 | 5.0-8.0 | 7.4 | `[22760, 11512, 5980]` | 2728 | 116 | Swapped |
| `wisteria` | 6.0-11.0 | 10.0 | 6.0-9.0 | 8.7 | `[30536, 20244, 8216]` | 2482 | 152 | Swapped |

#### Opal Valley (`op.*`, 3 branching natives)
| Species | H band (m) | H (m) | crownR band | crownR | Tris [LOD0, LOD1, LOD2] | Cards | ms | Status |
|---|---|---|---|---|---|---|---|---|
| `nacrepagoda` | 7.6-11.2 | 10.1 | 2.4-3.8 | 3.6 | `[10178, 4476, 2268]` | 1109 | 54 | Swapped (+ `shell.nacre` caps) |
| `opalbark_hero` | 8.6-12.4 | 11.7 | 3.8-5.6 | 5.3 | `[12362, 6046, 3262]` | 1144 | 58 | Swapped (`leaf_uv_mode = 2`) |
| `prismkrummholz` | 3.2-4.8 | 4.3 | 2.4-3.8 | 3.4 | `[4114, 3134, 2614]` | 392 | 20 | Swapped |

### Placed prototype totals & timings vs old libraries (default ON, owner ruling 2026-12-20)
- Both switches default **ON** (`!= "0"`):
  - `KRATOR_LPLANT_OIDONG` (14 active KLPLANT species: `cedar`, `temple_cedar`, `cherry`, `shangri_cherry`, `bamboo`, `jade_bamboo`, `camphor`, `ginkgo`, `hazeblossom`, `lattice`, `maple`, `rift_larch`, `wisteria`, `marblebirch`; 9 in `KEEP_KIT`: `bellpod`, `bodhi`, `chalice`, `cloudpad`, `cloudpine`, `mossball`, `pagodafir`, `stupa`, `topiary`).
  - `KRATOR_LPLANT_OPAL` (2 active KLPLANT species dressed with warm ironstone `rock.opal.matrix` boulder-opal bark: `prismkrummholz`, `opalbark_hero`; `nacrepagoda` in `KEEP_KIT` alongside non-ported `sintercandelabra` and `cryospire`).
- `ov_flora` (`oidong.tscn` / `oidong_test.gd`, default ON): **72 prototypes of 9 species**, **378,488 triangles** vs kit's **252,410 triangles** (`529-615 ms` warm headless, `2,067 ms` RTX).
- `ov_station_look` (`biome_testbed.tscn --biome=opalvalley`, default ON): **18 prototypes of 2 species**, **47,722 triangles** vs old **6,604 triangles** (`1,115 ms` RTX).
- `xa_flora` Opal (`xanadu_opal_test.gd`, default ON): **18 prototypes of 2 species**, **47,722 triangles** vs old **6,604 triangles** (`534-702 ms` warm on worker, **7 far impostors**).
- `xa_flora` Oidong/High Rift (`xanadu_oh_flora_test.gd`, default ON): **20 prototypes of 4 species**, **77,896 triangles** vs old **12,416 triangles** (`921 ms` warm on worker, `_merge_oh` **0.15-0.50 ms** on main thread).

### Non-ported species & `KEEP_KIT` decisions
- **Not ported (non-branching forms kept on kit / `oh_flora.gd` / `ov_opal_flora.gd`)**:
  - `giantlotus` (floating water pads + giant blooms)
  - `lotustrumpet` (ribbed unbranched succulent trumpet arms, matching Xanadu)
  - `opal_cane` (unbranched hydrothermal silica chimneys with terminal plumes)
  - `cold_hearth_spindle` (limpet-foot geothermal heat-pipe radiator rosette)
  - `sintercandelabra` (fluted hydrothermal mineral organ-columns + water-catching lathe chalices)
  - `cryospire` (unbranched subnival translucent hyalite bract obelisk)
- **Kept on original kits (`KEEP_KIT`, owner ruling 2026-12-20)**:
  - `lplant_oidong.gd` (9): `bellpod`, `bodhi`, `chalice`, `cloudpad`, `cloudpine`, `mossball`, `pagodafir`, `stupa`, `topiary`
  - `lplant_opal.gd` (1): `nacrepagoda`

### Visual polish & verification notes
- All 4 headless gates pass 100%: `lplant_test.gd` (59/59, including wildflower palette & spatial tests), `oidong_test.gd` (101/101), `xanadu_opal_test.gd` (18/18), `xanadu_oh_flora_test.gd` (17/17).
- Lowered `card.blossom` alpha scissor (`0.80` -> `0.50`) and switched `cherry`/`shangri_cherry` to `card.blossom.cherry` (`leaf_uv_mode = 1`).
- Matched `prismkrummholz` and `opalbark_hero` bark to `rock.opal.matrix`'s warm rusty-cinnamon Queensland ironstone boulder-opal hue (`bark_tint_lin = Color(0.76, 0.58, 0.50)`, `bark_con = 1.68`, `bark_sat = 1.32`); relaxed `opalbark_hero` `flare` (`1.68` -> `1.32`), `bottle`, and raised `bole` (`2.6` -> `3.8 m`) to expose the primary fork cleanly without ankle pinch.
- Balanced `marblebirch` (`bark_tint_lin = Color(1.02, 0.96, 0.94)`, `bark_con = 1.75`, `bark_sat = 1.35`, removed `ambient_k = 0.45`) so it reads slightly richer than the original without darkening to grey.
- RTX Vulkan Forward+ lineups (`lineup_op`, `lineup_oi`), `oidong.tscn`, `biome_testbed.tscn` (`oidong` & `opalvalley`), and `xanadu_open.tscn` (`oh_frame: oidong/valley` & Opal `middlebed`, default env) all visually inspected.

## Surveyed Biomes Wave (2026-12-20, behind switches — OFF by default)

Godot-only KLPLANT ports across the 11 surveyed biomes (31 woody species × 5 rule-grown stages via `KLOidong.stage_record` + `build_from_record`). **All 7 new namespaces default to OFF** pending owner review of side-by-side RTX lineup and in-biome shots; existing default-ON `xa.`, `oi.`, and `op.` switches and `KEEP_KIT` rulings are unchanged.

### Environment switches
- Umbrella: `KRATOR_LPLANT_SURVEY=*` (enables all 7 namespaces) or comma-separated namespace / `ns.key` tokens (e.g. `lb,ctb` or `lb.steppe_larch`).
- Per-namespace overrides (setting `0`/`off`/`none` disables even when `KRATOR_LPLANT_SURVEY=*`):
  - `KRATOR_LPLANT_LABYRINTH` (`lb.`, 4 species) — `godot/krator/lplant/lplant_labyrinth.gd`
  - `KRATOR_LPLANT_CTB` (`ctb.`, 9 species) — `godot/krator/lplant/lplant_ctb.gd`
  - `KRATOR_LPLANT_ARIDEAST` (`ae.`, 8 species) — `godot/krator/lplant/lplant_arideast.gd`
  - `KRATOR_LPLANT_RIFT` (`rf.`, 2 species) — `godot/krator/lplant/lplant_rift.gd`
  - `KRATOR_LPLANT_RIFTRIM` (`rr.`, 4 species) — `godot/krator/lplant/lplant_riftrim.gd`
  - `KRATOR_LPLANT_TB` (`tb.`, 1 species) — `godot/krator/lplant/lplant_tectonic.gd`
  - `KRATOR_LPLANT_FIREBLISS` (`fb.`, 3 species) — `godot/krator/lplant/lplant_firebliss.gd`

### Core hooks added
- `godot/shaders/realistic_tree.gdshader` (**KRATOR 13** `trunk_lower_band`, default `.w = 0.0` off): model-space lower-bole band tint/roughness transition used for `fb.silica_snag`'s chalk-white opaline sinter "bobbysock" collar (`1.45 m`, bleached silver-grey driftwood upper limbs). `rr.dalab_cork_cedar` uses uniform warm cinnamon-terracotta cork bark (`bark.cork`) per owner ruling (2026-12-20).
- `godot/krator/lplant/lplant.gd`: `browse_y` megafauna browse line (shears foliage cleanly above `4.35 m` on mature/veteran Labyrinth trees including card-drop overhang, keeping lower browsed branch stubs intact; also exposes `ctb.bowl_dragons_blood`'s V-candelabra skeleton), `no_leaves` (leafless pipe-model deadwood snags with intact LODs for `ctb.catch_dead_poplar` and `fb.silica_snag`), and crotch-tip ring retention (`has_end_child` keeps the bole top un-pinched at `0.96x` where primary boughs fork out). Complete no-op when unset.
- `godot/krator/lplant/lplant_oidong.gd`: added 49 measured linear RGB `MEAN` entries for new library bark/card/rock sets, `bottle` root-flare clamp (`flare_over`), and forwarding for `browse_y`, `no_leaves`, `fruit`, `trunk_lower_band`, and `lower_band_harvest`.
- `godot/krator/lplant/lplant_lib.gd`: per-namespace `_ns_hash` entries in `NS_FILES` so surveyed modules invalidate only their own disk cache keys.
- `godot/krator/lplant/lplant_swap.gd`: `SURVEY_NS_ENV`, `wanted(ns)`, and `swap_stage_meshes(flat_protos, spec, ns, seed, keep_extra_surfaces)` for Format-B `<species>:<stage> -> ArrayMesh` flora tables (retaining `ae.bowl_nebkha_tamarisk`'s wind-rippled `nebkha_sand` surface 0 with `y_lift: 0.48`).
- `godot/tectonic_basin/tb_region_look.gd`: disabled `MultiMesh.use_colors` when surface 0 uses `realistic_tree.gdshader` so instance tints never corrupt wood `COLOR.r` or leaf atlas cell `COLOR.b`.
- `godot/mountain_volcano_glacier/mvg_region_look.gd`: hides replaced legacy HTML tree buckets/items and scatters 5-stage `fb.*` cohorts on `vale`, `east`, `glen`, and `glass` (`mons` stays treeless above timberline).

### Surveyed species (31 grown × 5 stages, `lplant_test.gd` 67/67 PASS)
- **`lb.` (4, `browse_y = 4.35 m`)**: `steppe_larch` (15.2 m, `[14898, 5730, 2314]`), `silver_birch` (14.3 m), `steppe_poplar` (16.1 m), `gallery_willow` (8.9 m).
- **`ctb.` (9 grown; 8 swapped, 1 in `KEEP_KIT` — Catch / SE Outer Wall / Stalker Gate / Bowl)**: `catch_euphrates_poplar` (12.4 m), `catch_dead_poplar` (9.8 m, leafless snag), `catch_tamarisk_nebkha` (4.3 m), `catch_saxaul_shrub` (3.4 m), `twins_agate_krummholz` (3.4 m, `rock.opal.matrix`), `wall_pass_furlarch` (8.7 m), `bowl_frankincense_thorn` (5.7 m), `bowl_bottle_tree` (`KEEP_KIT`, original ceramic-vase mesh kept per owner ruling 2026-12-20), `bowl_dragons_blood` (Socotra umbrella silhouette via `umbrella: true` + `browse_y`).
- **`ae.` (8, SE Desert / E Badlands)**: `sedesert_cottonwood_acacia` (11.2 m), `mantis_aerial_fig` (20.5 m), `bowl_nebkha_tamarisk` (4.2 m, keeps `nebkha_sand` dome), `ebad_twisted_juniper` (6.4 m), `ebad_pinyon_pine` (8.3 m, 3D cone sprays), `ebad_canyon_maple_cottonwood` (13.4 m), `ebad_ponderosa_aspen` (19.9 m, 3D cone sprays), `ebad_bristlecone_krummholz` (5.0 m).
- **`rf.` (2, Rift Horst Guild B)**: `cloud_beard_lantern` (13.8 m, `bark.juniper` + `KFruit` amber lantern pods), `horst_table_pine` (9.1 m, `bark.juniper`).
- **`rr.` (4, Rift Rim)**: `lobe_larch` (11.9 m), `dalab_cork_cedar` (12.6 m, uniform warm cinnamon-terracotta `bark.cork`), `rim_beard_araucaria` (17.8 m, 3D cone whorls), `black_krummholz_pine` (3.5 m).
- **`tb.` (1, SE Basin Trio)**: `yuni_homestead_tree` (8.0 m + `KFruit` golden apricots).
- **`fb.` (3, Firebliss)**: `blisspine` (10.7 m, 3D cone sprays), `kanuka` (3.5 m), `silica_snag` (8.5 m, bleached driftwood leafless snag + subtle white sinter foot).

### Non-ported species (kept on existing procedural/shader builders)
- **God's Hearth (0/4)**: all kept original.
- **Labyrinth**: `steppe_pillow_shrub`, `steppe_melon_vine`, `tarn_lily`, `tarn_reed`.
- **Catch / Wall / Bowl**: `twins_pocket_hearth`, `bowl_wadi_palm`, plus 6 sedge/reed/bunchgrass/halophyte tufts.
- **SE Desert / E Badlands / East Abyss**: `sedesert_cardon_candelabra`, `sedesert_boojum_ocotillo`, `sedesert_welwitschia`, `bowl_brinelamp`, `ebad_cholla_yucca`, `ebad_sage_rabbitbrush`, `ebad_maidenhair_hanging_garden`, `ebad_fireweed_lupine`, `ebad_alpine_cushion`, and all `eastabyss` Carboniferous flora.
- **Rift**: Guild A (`spore_lace_pagoda`, `guyed_funnel_palm`, `pleated_frill_spire`, `steppe_signal_acacia`), `glass_comb_frill`, `mantle_hood_palm`, and 6 understory species.
- **Rift Rim**: `frost_frill`, `mist_frill`, `bell_fir`, `lantern_lobelia`, `rimroot_pagoda`, and 7 understory species.
- **SE Basin Trio**: all 9 endemic xeno organs (`woolly_siphon`, `cable_anchor_rosette`, `cable_epiphyte_cluster`, `slot_shade_drape`, `brine_stromatolite`, `fumarole_broodcone`, `wax_cistern_bellows`, `frost_wax_wirebush`, `slab_sturzstrom_xeno`) + 4 herbaceous Yuni crops.
- **Firebliss**: `blisstreefern`, `pandan`, `glasscane`, `steamcomb`, and subalpine/fumarolic cushion & herb species.

### Verification (2026-12-20)
- `lplant_test.gd`: **67/67 PASS** (including all 31 surveyed species, 9 surveyed 5-stage `uniq_norm=5/5` progressions, `browse_y`, `no_leaves`, `trunk_lower_band`, default-OFF switches, and `swap_stage_meshes` + `nebkha_sand` retention).
- Regression gates (`--drawn --no-grass`): `xanadu_twins_test.gd` **18/18**, `xanadu_opal_test.gd` **18/18**, `xanadu_oh_flora_test.gd` **17/17**.
- RTX Vulkan Forward+ side-by-side studio lineups (`lplant_shots.gd --mode=lineup --ns=lb,ctb,ae,rf,rr,tb,fb`) and 16 `biome_testbed.tscn` station hero shots with `KRATOR_LPLANT_SURVEY=*` visually inspected.

## Several lights on a leaf (2026-12-23)

`realistic_tree.gdshader`'s `light()` runs once for each light. The page's code assigned `DIFFUSE_LIGHT`, so the last light
replaced the others: beside a lamp or a fire the leaves showed square patches (the light's cluster tiles, lit past its
range), and by day `KratorSky`'s idle `shine` light (energy 0) wiped the sun off every leaf. Each light now adds its share;
only a directional light has a floor under its shadow. The species' tints were judged without the sun, so the sky gives a
leaf a share of it: `KratorSky.leaf_sun` (0.12; 0 is the look before, 1 the full sun), through the global `atm_leaf_sun`,
which is 1 at night and in a scene with no `KratorSky`. Check: `tests/lplant/tree_light_shots.gd` (GPU, not headless).
