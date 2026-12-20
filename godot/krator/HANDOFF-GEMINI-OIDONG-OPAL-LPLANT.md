# Hand-off to Gemini: Oidong's and Opal Valley's flora on KLPLANT (2026-12-19)

The owner's brief: revamp the flora of Oidong and Opal Valley on the L-system tree system (KLPLANT), as Xanadu's trees
were revamped on 2026-12-15 to 17. This note says what draws those trees today, what KLPLANT gives, how Xanadu was moved
onto it, and the order to do it in. A companion note on fruit and pods is `HANDOFF-GEMINI-FRUIT-AND-PODS.md` in this
folder; the fruit module it plans should hang its fruit on the trees you grow here.

## 1. The rules you work under

- **Godot 4.7.2 only.** The HTML builds are retired (owner, 2026-12-15). Read `biomes/*/src` to learn a species' record,
  but do the work in `godot/`.
- Read `godot/CLAUDE.md` first, and `.agents/skills/godot-worldbuilding/references/biomes-flora-and-atmosphere.md`. Two
  invariants bite here: a biome in the open world runs **its station's own builder** (rule 8: Opal Valley and Oidong in
  the Xanadu sphere take the stations' flora, not a stand-in), and multi-part trees hide atomically.
- **Every Godot run, headless too, goes through the GPU lock:** `python tools/harness.py lock --lane auto -- <godot>
  --headless --path godot --script res://tests/...` for tests; `--lane rtx` and no `--headless` for shots. Judge looks
  only from rendered PNGs.
- Commit with `python tools/commit.py -F msg.txt` (LF, no BOM). Never `git add -A`, a bare `git stash`, a `.uid` or
  `.import` file. Never push. PowerShell for shell work.
- **Shots to the owner before wiring a species into placement widely.** Build behind an environment switch, compare
  side by side, and wait for the owner's word. The owner has already ruled once that a kit tree beat its KLPLANT twin
  (the dawn redwood, `KEEP_KIT` in `lplant_xanadu.gd`): expect species-by-species rulings.
- A texture the library lacks: ask the owner with a paste-ready prompt (`core/materials/PROMPTS-NEEDED.md`).

## 2. What draws these trees today

Four separate flora systems are involved. Read each file's header before you touch it.

| Where | File | What it draws |
|---|---|---|
| Oidong Valley station (`oidong.tscn`, `oidong.gd`) | `godot/oidong/ov_flora.gd` | The HTML-era flora library exported to `godot/data/world-oidong-highrift/flora` (`protos.json` and a glb), scattered by belts: water's edge (bell-pod willow, jade bamboo, lotus), floor (cherry, haze blossom, wisteria, paper maple, camphor, sacred fig, boxwood), foothills (marble birch, maple, camphor, lattice and chalice trees, moss-ball trees, cloud pine), conifers (temple cedar, pagoda fir, stupa tree), alpine cushions. Hamlet plantings via `PLANT` (orchards, shade trees, conifers). Lattice: 12 m tree cells to 1.5 km, hero within 260 m. |
| Oidong and the High Rift as a region, and in the Xanadu sphere | `godot/oidong_highrift/oh_flora.gd` (your own five-stage flora), placed by `oh_region_look.gd` and, in the sphere, by `godot/xanadu/xa_oh.gd` and `xa_flora.gd` | Six woody species in five stages (seedling to veteran by `STAGE_SCALE`): `rift_larch`, `shangri_cherry`, `jade_bamboo`, `temple_cedar`, `opal_cane`, `cold_hearth_spindle`; four understory species. Hand-built limbs and bough rosettes of library cards. |
| Opal Valley station | `godot/opalvalley/ov_opal_flora.gd` (also your five-stage flora), placed by `ov_station_look.gd` (`_populate_opal_flora`) | Five trees in five stages: `opalbark_hero`, `nacrepagoda`, `sintercandelabra`, `cryospire`, `prismkrummholz`; three ground species. Opaline library sets (`bark.prismgum`, `card.leaf.photonic`, `shell.nacre`...). |
| Opal Valley in the Xanadu sphere | `godot/xanadu/xa_opal.gd` (`build_protos`, the mask, the five stations' pools), placed by `xa_flora.gd` (~2908-2960) | The same five natives (72% of the trees inside the valley's polygon; the rest Xanadu's kin), dressed by `OvOpalFlora.dress_materials`. |

Xanadu's own trees are already KLPLANT (`godot/krator/lplant/lplant_swap.gd`, on by default in `xa_flora.gd`).

## 3. What KLPLANT is, and how Xanadu was moved onto it

Read `godot/krator/lplant/README.md` whole: it is the manual and the record of every decision. In short:

- `lplant.gd` grows a plant from a parametric, stochastic L-system (rules as text, arguments as Godot `Expression`s,
  every random draw a core/rand hash of the variant's seed, never a draw order): round tapered tubes by the pipe model,
  V-folded leaf cards, three LODs. It is drawn by one material, `shaders/realistic_tree.gdshader` (COLOR (1, 0, 0) is
  wood; a leaf's B its atlas cell). That shader now has weather wind and frost.
- `lplant_xanadu.gd` holds the 23 Xanadu species as **records fed to five habit grammars** (`spread`, `stems`, `weep`,
  `cone`, `column`): height band, crown radius, bole radius, boughs, leaf and bark colours, card, bark set, and the
  shape numbers (lean, bole, forks, twigs, droop, leaf size). Signatures come from a few turtle words and card modes
  (README, "The signatures"): `!(k)` widens a bole, `~(a)` turns round world up (helix stems), hanging strands and
  ribbons (willow curtains, wisteria racemes, beards), flat pads (cloud pine), puffs. **Add a species as a record, not a
  new grower**; add a habit only when no habit's numbers can reach the form.
- Colour: a card's tint is the species' mean leaf colour over the card's measured mean (`MEAN` in `lplant_xanadu.gd`,
  both linear), so a card keeps its detail and takes the species' colour.
- `lplant_lib.gd`: `variants(preset_name, world_seed, k, lods)` bakes K variants once (memory and disk cache,
  `user://lplant_cache/`), `material(pr, centre, radius)`.
- `lplant_presets.gd` `by_name(n)`: `"xa.<key>"` goes to `lplant_xanadu.gd`. You will add your own prefixes.
- `lplant_swap.gd`: `plan` (main thread, reads the prototypes) -> `bake` (worker-safe, the meshes, the far-tier
  impostors) -> `adopt` (main thread, materials and parts). It replaces a placer prototype's parts with KLPLANT's mesh,
  scaled to the prototype's height, so the placer, its lattices and its tiles are untouched. It runs on `xa_flora`'s
  library worker. Past 320 m a mid tree draws as an octahedral impostor (`IMP_R`).
- Tests: `godot/tests/lplant/lplant_test.gd` (determinism, budgets per species and LOD, the swap, the cache, impostors).
  Shots: `godot/tests/lplant/lplant_shots.gd` (`--mode=lineup --only=<keys>` stands KLPLANT and the old tree side by side
  on studio discs; `--drawn --mode=wired` shows the swap in the open world).

## 4. The work, in order

1. **Generalise the swap, do not fork it.** `lplant_swap.gd` is Xanadu-bound in three places: the `"xa."` prefix
   (`bake`, `adopt`, `_bake_impostor`), `keys_for` reading `KLX`, and `plan` knowing only the tiers `hero` and `mid`
   (pkeys ending `|2` and `|1`). Give it a preset namespace (`"xa."`, `"oi."`, `"op."`) and a tier list, so a five-stage
   library (`pick_stage_key` in `ov_opal_flora.gd`; `xa_oh.gd` builds per stage) swaps each stage. Keep Xanadu's
   behaviour byte-for-byte: `lplant_test.gd` must still pass 47 of 47, and Xanadu's cache keys must not change.
2. **Stages from growth, not from scale.** The five-stage libraries scale one mesh (`STAGE_SCALE`). In KLPLANT a stage
   is the same rules grown fewer generations, with a younger record (fewer boughs, no bole flare, a narrower crown, card
   size held): a sapling then has a sapling's form, not a shrunken veteran's. A veteran may add a broken leader, deadwood
   (`jin`) and a heavier bole flare.
3. **Oidong first** (`lplant_oidong.gd`, prefix `"oi."`). Where Oidong grows a Xanadu species (cherry, haze blossom,
   wisteria, ginkgo, cloud pine...), reuse the `"xa."` record with Oidong's colours rather than copying it. New records
   for the valley's own: temple cedar and pagoda fir (`cone`, tiered), the stupa tree, marble birch, paper maple,
   camphor, the lattice and chalice trees, moss-ball trees, the bell-pod willow (`weep`, strands), the sacred fig
   (`stems`, aerial roots as beards), jade bamboo (a culm habit may be needed: no fork). Then your `oh_flora.gd` woody
   species, which are the same valley's: `rift_larch`, `shangri_cherry`, `temple_cedar` as KLPLANT records; keep
   `opal_cane` and `cold_hearth_spindle` yours if no habit reaches them, and say so in the file's header.
   Wire it into `ov_flora.gd` (the station) and `xa_oh.gd` / `xa_flora.gd` (the sphere) behind `KRATOR_LPLANT_OIDONG`.
4. **Opal Valley second** (`lplant_opal.gd`, prefix `"op."`). The natives are alien, so expect to keep some:
   - `prismkrummholz`: a strong fit (a wind-sheared `spread` with tropism, S-curved bole, `jin` spires, flat `pads`);
   - `opalbark_hero`: a fit (`spread`, fluted bole by `!(k)`, photonic cards);
   - `nacrepagoda`: tiered parasol domes, likely `cone` with `pads`, the nacre shells as a card mode or kept as your
     lathe shells grafted on (`lplant_graft.gd` adds parts to a host);
   - `sintercandelabra`, `cryospire`: columns and obelisks, not branching trees. Keep them yours unless a habit grows
     them well, and record the decision.
   The opaline material dressing (`dress_materials`) does not apply to `realistic_tree.gdshader`: carry the
   iridescence over as a shader variant or per-species `"shader"` values (the haze blossom's `leaf_tint` and
   `scattering_exposure` show how), and keep the opal bark sets as the trees' bark maps (`lplant_lib._leaf_tex` loads a
   map by library id or repo path, with contrast and saturation).
   Wire it into `ov_station_look.gd` and `xa_opal.gd` behind `KRATOR_LPLANT_OPAL`.
5. **Measure.** Per species and LOD: triangles, cards, bake ms, and the placed totals against the old library's (the
   swap's stats line in `xa_flora` prints them for Xanadu: 1.27 M triangles for 168 prototypes, against the kit's 0.16 M,
   after the LOD and impostor work). The station scenes have tighter frame budgets than the sphere: check both.

## 5. How to check it

- `lplant_test.gd` extended: every new species in its height band and near its crown radius, under the triangle
  budgets [120000, 45000, 15000], deterministic across two builds, its stages ordered (a sapling smaller than a mature
  tree, fewer branches), the swap's namespace and tiers (with a negative: a key from another namespace is not swapped).
- The lineup shots per species (KLPLANT left, the old tree right), then the stations in place: Oidong's valley floor and
  foothills from the monastery road, the conifer belt, Opal Valley's five stations (glacier to rift mouth), and both in
  the Xanadu sphere. Noon and dusk; one with `--snow=1` (frost on the crowns).
- Report what you kept as the old builder's and why, species by species.

## 6. Pointers

- `godot/krator/lplant/README.md`, `lplant_xanadu.gd` (records and habits), `lplant_swap.gd`, `lplant_lib.gd`,
  `lplant_presets.gd` (`by_name`), `lplant_graft.gd`.
- `godot/oidong/ov_flora.gd`, `godot/oidong.gd` (the station; the monastery's tree clear zone, the hamlets' keep-out).
- `godot/oidong_highrift/oh_flora.gd`, `oh_region_look.gd`, `godot/xanadu/xa_oh.gd`, `xa_oh_sites.gd`.
- `godot/opalvalley/ov_opal_flora.gd`, `ov_station_look.gd`, `godot/xanadu/xa_opal.gd`, `xa_opal_sites.gd`,
  `biomes/opalvalley/PLAN.md`.
- `godot/xanadu/xa_flora.gd`: the sphere's placer; the swap's hook (~line 80-120), the Oidong/High Rift prototypes it
  drops (~129) and adds (~201), Opal's placement (~2908).
- Tests: `godot/tests/oidong_test.gd`, `godot/tests/xanadu_opal_test.gd`, `godot/tests/lplant/`.
