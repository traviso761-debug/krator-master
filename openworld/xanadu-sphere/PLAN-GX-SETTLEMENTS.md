# Greater Xanadu: the unbuilt settlements of the Bowl, the SE outer wall and the Stalker Range (plan, 2026-12-21)

Session 3 of the owner's Greater Xanadu wave (after main `f81b284ef`). Session 1 extends the sphere over the Bowl, the SE
wall and the Stalker Range (`claude/gx-bowl-se-*`, its pins in `PLAN-SE-EXPANSION.md`); session 2 places the settlements
already built (Mount Esper, Mantis, Hub 01, the Ranger HQ, Solta, the bandit camps, the trail stations). This session plans
and builds the ones with **no build yet**, in Godot only, with **no sim layer** (the owner: the settlements' sim is a later
pass).

## 1. What the map, the lore and the plans put in the region (survey, 2026-12-21)

Every scale-model pin (`tools/scale-model/model/src/60-settlements.js`, the edits merged) in px 940-1520, 1000-1470, and
what stands for it today:

| Pin | Id | px | Who, size | Plan | Godot today | This session |
|---|---|---|---|---|---|---|
| **Eidolon** | `skz25tuq0w` | 1016,1058 | Iziz garrison, Forgemasters depot and caravan town round Arckibuz refurbished (d=3); **10,000** (the tune's, owner 2026-11-29) + 6,000 ring | `settlements/eidolon/PLAN.md`; `openworld/catch-bowl/PLAN-BLUEPRINTS.md` section 6 | `arckibuz.glb` alone (`krator/catch_bowl_arcologies.gd`), labelled "Arcbeam" | **built** |
| **Jabal** | `sa5o6dvjdv` | 1225,1149 | the Jabal Sheikhdom's seat, the Bowl Dasri, the Train of Jabal; **15,000** + 9,500 ring | `PLAN-BLUEPRINTS.md` section 2, `PLAN-SITES.md` section 3 | a 60 m stand-in compound (`krator/catch_bowl_network.gd`) | **built** (`settlements/jabal/PLAN.md`) |
| **Ruinsgate** (was Parabola) | `scyeauyek7` | 970,1186 | Iziz inhabited ruin: divers, the post, the water board; **450** | `kits/ancients/targets/parabola/NOTES.md`, `PLAN-BLUEPRINTS.md` section 7; the name from `openworld/LEY-LINES-SCOPE.md` | `parabola.glb` on the host ground | **built** (`settlements/ruinsgate/PLAN.md`) |
| W5, the Winda Riba oasis | `sq11desertw5` | 1172,1042 | a Dasri oasis village in Iziz land (owner 2026-11-15); ~450 (draft "Wadi Winda") | `PROPOSAL-JABAL-EAST-NOMADS.md` (draft) | none | **built** (`settlements/wadi-winda/PLAN.md`) |
| Upsprings | `supspring1` | 1280,1106 | Yuni spring village and caravan muster where Yuni Valley meets the Stalker Range; 380 | `openworld/PLAN-YUNI-SITES.md` | none | **built** (`settlements/upsprings/PLAN.md`) |
| Downback | `sdownback1` | 1250,1065 | Yuni relay village on the Yuni-Locus highway; 420 | `openworld/PLAN-YUNI-SITES.md` | none | not taken (the owner, 2026-12-21): Yuni Valley, not the Bowl |
| Esper, Mantis, Solta | | | built (`godot/esper`, `godot/mantis`, `godot/solta`) | | | session 2 places them |
| Ranger HQ, Hub 01 | `sz85a8i5js`, `sodpa02bfv` | | the Ranger HQ a compound stand-in; Hub 01 a marker by design | | | session 2 |
| Bab al-Hawa (Godsgate) | `sbabalhawa01` | 1027,1258 | the vent-shaft caravanserai: a station, "not a village" by design | `biomes/seouterwall/PLAN.md` 3.3 | built (`catch_twins_bowl`) | none |
| The Catch's oases (Kolli, Arfwai, Bitta), Salt al-Ban, the Stalker wayhouses, BF-05/06/07's camps | | | trail stations and camps | `catch-bowl/PLAN-SITES.md`, `PLAN-RAIDS.md`, `stalker-tune.js` | stations and stand-ins | session 2 |

**The SE outer wall has no village** (`biomes/seouterwall/PLAN.md`): its Amber-Sinter Tarn winter camp, the Jade-Karst Polje
and the Copper-Vein Tarn are camps and finds, not settlements. **The Stalker Range's one habitable place is the Ranger HQ.**
So the unbuilt settlements of the expanded region are Eidolon, Jabal and Ruinsgate, plus W5 on the Bowl's north edge and
Upsprings and Downback in the Yuni Valley.

## 2. How each is built (the common part)

The Bowl's native pipeline, as Esper, Solta and Mantis (`settlements/solta/PLAN.md` section 3): **data once, Godot builds
and runs.**

1. **Ground**: `settlements/<site>/tools/bake_ground.py` (Esper's helpers imported, not copied) writes
   `godot/data/<site>/ground.json` and its near (4 m) and mid (32 m) grids from the scale model, with the site's own
   earthworks (Eidolon's pit and trench, Jabal's levee and rise pad, Ruinsgate's bench).
2. **Layout**: `settlements/<site>/src/40-*.js` on `core/city` (`KCITY.create`, `rand: 'krand'`, `core/space` for every
   query) in node, baked by `bake_<site>.js` to `godot/data/<site>/<site>-laid.json`; tested in node
   (`test-*.js`, `tools/ktest.js`).
3. **Kits**: the packed `.glb`s (`tools/kit_pack.py --export-glb ... --only <keys>`, git-ignored subset packs in
   `godot/data/<site>/kits/`).
4. **Scene**: `godot/<site>.tscn` and `godot/<site>.gd` extending `esper.gd` (Solta's shape), its own modules in
   `godot/<site>/`. Ruins on KRUBBLE; no sim.
5. **Test**: `godot/tests/<site>_test.gd` (headless, Solta's harness shape), and **one GPU shot batch** per site
   (`--shot-batch`, RTX lane, priority).
6. **Placement** in the sphere (`godot/xanadu_open.gd`'s town table, `openworld/xanadu-sphere/tools/bake_town_table.py`)
   once session 1's region exists: each site's frame offset from its pin is recorded in its `ground.json` (`px`, the
   origin's offset), which is what the mount needs.

## 3. The owner's questions (asked 2026-12-21) and answers

Asked in one batch; the answers are written into each plan.

1. **Ruinsgate's form** (`settlements/ruinsgate/PLAN.md` section 1).
2. **Jabal's walls, gates, mosque and levee**: the Dasri kit has none of them (`settlements/jabal/PLAN.md` section 6).
3. **Eidolon's census split and its gates turned to the roads** (`settlements/eidolon/PLAN.md` section 8).
4. **Which of W5, Upsprings and Downback** this session also takes on.

**The owner's answers, 2026-12-21:**

1. Ruinsgate is **a severed Arckibuz** (reading A); the Parabola dish is retired to an unplaced kit target.
2. Jabal's walls, gates, mosque and levee are **native Godot in the Dasri dress**.
3. Eidolon: **both accepted** (10,000 with the Sealed Wing and the faubourg; the gates turned to the roads).
4. **W5 and Upsprings** are built too (`settlements/wadi-winda/PLAN.md`, `settlements/upsprings/PLAN.md`); Downback is
   left to the Yuni Valley's work.
