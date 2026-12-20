# Hand-off to Gemini: tree fruit and hanging pods (2026-12-19)

The owner's brief: work on tree fruit and pods, which are low in detail today, with an eye to a graphical update of the
**hanging** fruit and pods. This note is what you need to start: where fruit comes from, what is wrong with it, what to
build, and the rules of this repo.

## 1. The rules you work under

- **Godot 4.7.2 only.** The HTML builds are retired (owner, 2026-12-15): no HTML twins. You may read `biomes/*/src` and
  `core/biome` to learn what a kit draws, but do the new work in `godot/`. Godot-only methods are fine.
- Read `godot/CLAUDE.md` (the invariants) and `.agents/skills/godot-worldbuilding/references/biomes-flora-and-atmosphere.md`
  before you start. One invariant matters here: cauliflorous pods sit welded `+0.06..0.10 m` *inside* the limb or bole
  they grow from, and multi-part trees hide atomically, so a pod never floats off a hidden trunk.
- **Every Godot run, headless too, goes through the GPU lock:**
  `python tools/harness.py lock --lane auto -- <godot> --headless --path godot --script res://tests/...` for tests,
  `--lane rtx` and no `--headless` for shots. Never judge a look from a headless run: render it and look at the PNG.
- Commit with `python tools/commit.py -F msg.txt` (LF, no BOM). Never `git add -A`, a bare `git stash`, or a `.uid` or
  `.import` file. Never push. Use PowerShell for shell work.
- **Bring shots to the owner before you wire a new look across every biome.** Build it in new files, try it on one or
  two species behind an environment switch, show before/after shots, then roll it out.
- If a fruit needs a texture the library lacks, ask the owner for it with a paste-ready prompt
  (`core/materials/PROMPTS-NEEDED.md`); do not paper over the gap.

## 2. Where fruit and pods come from today

There are three sources.

**A. The biome kits' exports (most fruit in the world).** Each biome kit (`biomes/<kit>/src/50-*-species.js`,
`55-*-trees.js`) defines its fruit items and places them on its trees with `BIO.put`; the export carries them into Godot as
parts of the tree prototypes, and `godot/krator/biome_import.gd` builds their materials. The geometry is the HTML era's
and low:
- `BIO.geo.pod` (`core/biome/30-core-foliage.js:269`): a **6x4-segment sphere** stretched 1.75 tall on a 3-sided open
  cylinder stalk. Its ribs are faked in vertex colour (`sin(angle * 5)`), not in the shape. Material: a leaf material with
  a sway weighted by `-position.y`. Used for cacao pods, the lantern tree's lanterns and many kits' "hanging pods".
- Xanadu's `G.ball` (`biomes/xanadu/src/50-biome-xanadu-species.js:485`): a **20-triangle icosahedron**, the
  "fruit and berries" for arbutus, opuntia and violet plantain (a plantain hand is a ball). Flat white solid material,
  tinted per instance.
- Xanadu's `G.pitayafruit` (7x5 sphere with flame scales in vertex colour), `G.whorlolive` (5x3 sphere plus a 5-sided
  band), `G.lotuspod`, and the wingnut's catkin.
- Each kit's own pods in its trees file (Eastern Abyss scalefruit on the boles, nhighlands' glowing bulbs and pods,
  hyperjungle and rift hanging pods...). `biomes/FRUIT.md` lists every fruit each kit draws, its species and its catalog
  key: start there.
- Two materials matter in `biome_import.gd`: kind `"hang"` (line ~523, nhighlands' bulbs and pods, mode 5 in
  `shaders/bark.gdshader`: a sway on the thread and a night glow), and the leaf material the pods use.
- `godot/biome_testbed.gd:4010-4035` hides detached mid-air `eastabyss/pod`, `rift/pod` and "Hanging pods" across the
  biomes (`_suppress_broken_cross_biome_export_flora`): where a pod's tree is hidden, its pods must go too.
- `godot/xanadu/xa_flora.gd:1796` filters "small untextured fruit/berry/pod solids" out of the wood sampling on the
  fruiting species (sp_idx 5, 13, 14, 15, 17, 21, 22, 24, 32, 35).

**B. Godot-native builders.** A few stations draw their own: `godot/mavs_refuge/mr_terrain_trees.gd` (the baobab's hanging
golden-orange pods: `treePodGeo`, a slender stalk and a ribbed gourd, line ~2098, as a MultiMesh at line ~1763),
`godot/korona/kr_flora.gd` (the storm-pod shrub's ribbed seed pods, line ~656; berries at ~415).

**C. KLPLANT (the L-system trees, `godot/krator/lplant/`).** Since 2026-12-17 Xanadu draws 23 species with KLPLANT
instead of the kit's trees (`lplant_swap.gd`, on by default; `KRATOR_LPLANT_TREES=0` turns it off). **KLPLANT draws no
fruit.** Five of those species bore fruit in the kit: `whorlolive`, `wingnut`, `cacao`, `lanterntree`, `arbutus`. The
swap replaces the kit prototype's parts with KLPLANT's meshes, so their fruit is very likely gone in Xanadu now (check:
render a cacao and a lantern tree with the swap on and off). Restoring it is the first job (section 4, step 1).

## 3. What is wrong with it

- **Silhouette:** 20 to 36 triangles a fruit, faceted at any distance closer than about 15 m. A hanging pod reads as a
  grey lozenge on a thread.
- **No attachment:** the stalk is a 3-sided open tube 1.2 cm thick with no peduncle swelling, no calyx, no knot where it
  meets the twig; on kit trees the pod's top is placed near a branch, not on it.
- **Shading:** flat vertex colour. No gloss on a ripe skin, no light through a thin one (lanterns, berries), no bloom
  (plums, grapes), no ribs, scales or hairs in the normals, no ripening spread across a bunch.
- **Motion:** pods sway with a weight on height (`-position.y`), not as a pendulum about their stalk's attach point, so a
  long pod bends like a leaf instead of swinging.
- **LOD:** there is none for fruit; the same mesh is drawn at every range, so it costs triangles far off and looks crude
  close up.

## 4. What to build

A Godot-native fruit module, new files in `godot/krator/fruit/` (for example `kfruit.gd` and `kfruit.gdshader`), with
tests in `godot/tests/fruit/`.

1. **Fruit on KLPLANT trees first.** KLPLANT's species presets (`lplant_xanadu.gd`) gain a `fruit` entry (form, size,
   colours, how many, where: twig tips, under the crown, on the bole for cauliflory). The generator already knows its twig
   ends and stem centrelines: emit attach points (position, the twig's direction, the stem's radius) and hang fruit from
   them, stalk welded into the twig. Bake them with the tree's variants, so they are disk-cached with the meshes
   (`KLPlantLib.DISK_DIR`). The five species above get their fruit back.
2. **A small set of forms, each parametric:**
   - ribbed pod and gourd (cacao, baobab);
   - teardrop and lantern, a papery shell with a berry inside (lantern tree);
   - berry and bunch, many small spheres on a branched stalk (arbutus, grapes);
   - drupe with bloom (olive, plum);
   - catkin chain (wingnut);
   - hand of fingers (plantain, banana);
   - scaled cone (pine, cycad, scalefruit).
   Each has a real stalk: a tapered curve with a swelling where it joins, a calyx or cap, and its own droop under gravity.
   Ribs and scales are in the geometry at the hero LOD and in the normal map below it.
3. **LOD tiers:** hero (within about 25 m: full shape, 150 to 400 triangles), mid (a low hull with the normal map), far (no
   mesh: the colour folds into the crown, or the tree's impostor bake carries it). Match KLPLANT's LOD switch.
4. **A fruit shader:** skin gloss by ripeness, backlight through thin skins (lanterns, berries, grapes), a dust bloom
   term, ripening colour along a bunch and across a tree (unripe green to ripe), a pendulum sway about the stalk's attach
   point that follows the weather wind (`atm_*` globals; the trees' own wind is in `realistic_tree.gdshader`), and frost
   from `shaders/lib/frost.gdshaderinc` (whiter on upward faces).
5. **Then the kit trees' fruit.** Replace the export's `pod` and `ball` items with the new forms by item key on import
   (`biome_import.gd`), per kit, so every biome inherits the upgrade without its trees changing. Keep the colours each kit
   gives its fruit, and keep `biomes/FRUIT.md`'s catalog keys: the harvest tags and the catalog pieces
   (`kits/catalog/krator-master-furniture-generic-fruit.js`) name these fruit.

## 5. How to check it

- A test per form: triangle budgets per LOD, the stalk's top within 2 cm of its attach point, no fruit inside a trunk
  or below the ground, a pod's top welded `0.06..0.10 m` into a bole for cauliflory, every fruiting species in
  `biomes/FRUIT.md` drawn (as the kits' "fruit tagged, catalogued and drawn" probe does), and the negatives (a fruit moved
  off its twig fails).
- Shots on the RTX lane, before and after, with the swap on: Xanadu's `tests/lplant/lplant_shots.gd` (`--drawn
  --mode=wired`) for a wide view, plus close views of a cacao, a lantern tree and an arbutus at 3 m, 10 m and 30 m, at
  noon and backlit at dusk. Send them to the owner before rolling the import replacement out.
- Report the frame cost: fruit count and triangles with the switch on and off.

## 6. Pointers

- `godot/krator/lplant/README.md`: KLPLANT, the swap, its caches, the far-tier impostors.
- `godot/krator/lplant/lplant_xanadu.gd`: the 23 Xanadu species presets.
- `biomes/FRUIT.md`: every fruit each kit draws and its catalog key.
- `core/biome/30-core-foliage.js:269` (`BIO.geo.pod`), `core/biome/33-core-fungoid.js` (`pod`, `pods`: a teardrop
  generator with a hang option, a better shape than `BIO.geo.pod`, worth porting).
- `godot/krator/biome_import.gd` (materials by kind), `godot/shaders/bark.gdshader` (mode 5, `hang`).
- `godot/mavs_refuge/mr_terrain_trees.gd` (the baobab's ribbed pods: the best hanging pod in Godot today).
