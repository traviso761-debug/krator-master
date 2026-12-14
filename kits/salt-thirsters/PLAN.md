# kits/salt-thirsters: plan (2026-12-14)

The Salt-Thirsters (`BF-05`, *Dust-Cloaks*, boss "Dry-Tongue") of `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`
section 2: ruined caravaneers and Solta salt-pan debtors who rob for water, grain and salt before silver. This kit draws
their HQ, a 60-150 outlaw camp fitted into a collapsed Ancient storm culvert on the salt lake's south shore between
Mantis and Solta, and their sub-camps of 12-30.

The proposal doc (https://claude.ai/artifact/CtBRzExozHCQYpBy8uNFXG) holds the full design and the open questions. This
file is the plan of record; nothing is built until the owner says go.

**The owner's answers (2026-12-14):** move the HQ farther from Mantis but close enough to raid caravans (section 1);
Dry-Tongue's mark is a cracked waterskin; every other default in the doc agreed. What is still marked *(guess)* is a
measure the build may tune.

## 0. As built (2026-12-14, the owner: "go ahead and commence build")

| Step | State |
|---|---|
| S0 | done: `core/camp/52-camp-outlaw-hq.js` taken from BF-06's branch (cherry-pick of ce48dbb55), not copied |
| S1 | done: `src/88p-sth-mod-record.js` (`STHMOD`), `tests/test-sth.js` 33 checks |
| S2 | done on vertex colours: toolkit `40`, drawer and defs `88r` (7 defs `sth-<site>-<standing>`), sheet `89`, `verify.py --assert` (30 shacks, every planned door cut with a leaf, the open-door negative). **Owed:** `materials.json` and the pack (KNOWN_ISSUES.md) |
| S3 | done in part: `88q` (`STHFIX`, 13 pieces) and `88s` (defs `sthf-<piece>`); the court has a planned room; `tools/asbuilt` clean (0 findings, budget in `tools/asbuilt/budgets.json`, nightly row in `tools/test_all.py`); failing shacks watched by `core/ruins`. **Owed:** the culvert's wet and shattered states; rooms for the other chambers; the HQ composed on one page |
| S4 | done in part: `core/camp/outlaws/54-camp-salt-thirsters.js`: rows `saltthirster_solta` and `saltthirster_road`, `KCAMP.saltThirsters.hq` (each chamber allotted exactly its slot's need, so the shell layout puts every slot where the plan draws it: 1,600 draws over four stages), `.sub`; `test-camp-salt-thirsters.js` 17 checks. **Changed:** the store holds 120 days, not 180: `KCAMP.outlawHQ` counts the store's water on its floor, and at 180 days a surge (150) overflows the north barrel and the jars outrun the dry store's floor. **Owed:** the struck-camp row; laying the camps at their Catch-Bowl pins with lookouts on the road |
| S5 | not started (Godot pack) |

## 1. Where

| Camp | Where | People | Prey |
|---|---|---|---|
| HQ, the culvert | a wash in the scarp above the salt lake's south shore, about (1149,1142): 84 km ENE of Mantis, 43 km WNW of Solta, 22 km N of Yuni's highway and out of its sight | 60-150 | the Mantis-Solta leg of Yuni's highway |
| Sub: Solta's debtors | broken ground S and SW of the Solta works (1169,1150) | 12-30 | the Train's salt carriers |
| Sub: the highway | Talia-Mantis-Verge | 12-30 | Izani and Yuni trains |
| Buds (up to 4 subs in all) | set by `SIM.outlaws` | 12-30 | |

The scope's pin (east of Mantis, 1113,1164) is in the Bowl's one wet pocket (Am, 1,553 mm), so the HQ moved to the dry
shore in the middle of the leg it robs: hot steppe (BSh), 439 mm, mean 29 °C, warm month 38 °C, record 44 °C, -1,147 m,
slope 38 m/km (a dissected scarp: washes to hide in). 22 km is a night's ride to the road and back before the heat.
Measured on the 2 km scale model (`openworld/catch-bowl/tools/site_survey.py`'s loader; Yuni's highway is net51 route
`yuni.mantis`); the exact cell is `KCAMP.outlawHQ`'s and `KCAMP.lookout`'s to pick once the region is cut.

## 2. The culvert (the HQ's shell)

- Three barrels 5 m wide, 4 m high, 120 m long, 0.6 m Ancient concrete walls *(guess)*; two roof sections fallen in
  (about 250 m² lost). About 1,500 m² under roof: a full 150 at about 6 m² a sleeper, with stores and cages.
- The breaks are the light and the smoke vents: the forge under the west one, Dry-Tongue's court under the east one.
  Fallen slabs seated on their lowest points and watched by `core/ruins`.
- The north barrel is dammed at its downstream end (salvage slabs and silt): a 30 m length 2 m deep holds about 300 m³,
  filled when the scarp's wash runs in the rains. About 0.7 m³ a day for 100 people, more with the beasts: most of a dry season. The sluice wheel
  stands by the boss's seat.
- `season: wet | dry`: in the rains flash floods run down the south barrels and the band lives on the embankment; in the dry months
  it moves into the barrels. One record, two states.
- No black voids: each barrel mouth is closed by a slab wall with a real door; the barrels are lit by the breaks, lamps
  and the forge.

## 3. Materials

No library gap. The kit reads the Iziz Vernacular's packs in place: the main pack (`concrete.ancient`,
`cloth.canvas.striped`, `wood.weathered_brown_planks`) and the desert pack (`kits/iziz-vernacular/desert/`, key
`iziz-desert`: `dzMud`, `dzBrick`, `dzKershef`, `dzPalm`, `dzPalmwood`, `dzReed`). A small pack of its own (about 8
sets): `concrete.lining.spalled`, `metal.metal_grate_rusty`, `metal.rust.heavy`, `bark.poplar.euphrates`,
`cloth.goathair.saha`, `cloth.weave.burlap`, `metal.corrugated.rusty`, `bone.skull` / `bone.horn`. Kershef at the Solta
sub and the HQ's shore-side walls (at 439 mm it stands; `kits/iziz-vernacular/PLAN-DESERT.md` keeps it off Mantis's
monsoon lots), never at the highway sub.

## 4. The shared HQ base

The five bandit kits share `core/camp/PLAN-OUTLAW-HQ.md` (branch `claude/project-thread-z373z2`). Whichever kit builds
first writes `core/camp/52-camp-outlaw-hq.js` to it. This kit calls `KCAMP.outlawHQ` with `site.form: 'shell'` and the
culvert's barrels as `o.shell` bays. Its prefix is `sth_` (`st_` is the Stalkers' in `kits/mechs`).

## 5. The HQ's pieces (`STHFIX`, defs `sthf-<piece>`)

| Slot | Piece | Where |
|---|---|---|
| `boss` | Dry-Tongue's court: salt-block seat on a slab dais, the sluice wheel, canvas canopy, his cracked waterskin hung over it | middle barrel, east break |
| `store` | the cistern and its dam, grain jars in a mud bay, salt sacks on slab pallets (each drawn with `instantiate_cargo`) | north barrel |
| `vault` | a small loot chest in a grille cage by the boss | middle barrel |
| `cages` | rebar-and-grating cages, a guard bench | south barrel |
| `fence` | the dry market: a canvas stall, scales, goods laid out | outside the west mouth |
| `forge` | field forge, quench trough, rebar stock (hazard: beds kept the gap east of it) | south barrel, west break |
| `beds` | `STHMOD` `bay` quarters; embankment shacks in the wet season | barrels, embankment |
| `mounts` | brush-and-wreck pen for donkeys and a few camels, trough from the cistern | the embankment's lee |
| `lookouts` | brush hides from `KCAMP.lookout` | embankment crest, the rise |
| `gate` | the east mouth walled with slabs, plank door, grille wicket | east mouth |
| `tribute` | the drop cairn: stone heap, a cracked waterskin on a pole, where paid-off barrels are left | by the highway, 1-2 km off |

## 6. The dwellings (`STHMOD` on `core/modhouse`)

Modelled on `IZDMOD` (`kits/iziz-vernacular/extra/88s`). Standing replaces wealth: `raider`, `sworn`, `court`.

| Frame | Cells | Where |
|---|---|---|
| `bay` | 1-2 cells partitioned inside a barrel (sack, mud or slab walls; the shell's walls and roof) | HQ, dry season |
| `leanto` | 1 cell against the culvert or embankment | HQ, subs |
| `cartshack` | 1-2 cells under a wrecked cart bed on mud and sack walls | HQ embankment, highway sub |
| `tentshack` | a patched caravan tent on a low rubble or sack wall (`kits/tents` desert dress for the cloth) | HQ embankment, highway sub |
| `sackhut` | 1-2 cells of kershef and salt-sack walls, frond roof | Solta sub only |

Slots: wall body (`sack`, `mud`, `slab`, `rubble`, `kershef`, `canvas`), door (`curtain`, `cartboard`, `grille`,
`slabdoor`, `hide`), window (`vent` with a flap, `shutter`, `grille`, `blank`), roof (`shell`, `frond`, `canvas`,
`cartbed`, `sheet`), annex (`waterjars`, `grainjar`, `saltsacks`, `oven`, `saddlerack`, `drying`), dress (`cloak`,
`tongue` (Dry-Tongue's mark: a cracked waterskin), `seal`, `skins`, `skull`, `patch`).

Rules: every opening has a door, curtain, shutter, grille or flap; `sackhut` only at Solta, kershef at Solta and the culvert; scrap sheet on
no more than one shack in 6 *(guess)*; a `bay` sits in a dry barrel cell and never blocks the passage, the cistern stair
or a cage door; a store holds only what its containers hold. Axes: `site` (`culvert`, `highway`, `solta`), `season`,
`wear` (`sound`, `patched`, `failing`).

## 7. Sub-camps

`KCAMP.CULTURES` rows with `band: [12, 30]`, pitched by `KCAMP.outlawCamp`: `saltthirster_solta` (sackhuts, lean-tos,
water jars, salt-sack store, drop cairn, donkey line), `saltthirster_road` (cartshacks, tentshacks, a wagon-wreck
barricade, drop cairn, camel line; the bud default), `saltthirster_struck` (what a cleared sub leaves for 30-60 days).

## 8. Steps

| Step | What | Check |
|---|---|---|
| S0 | the shared base: **built by BF-06** (`core/camp/52-camp-outlaw-hq.js`, PR 38, branch `claude/project-thread-mycddp`); this kit only overrides its TUNE values: the `store` sized for a dry season (water about 180 days, not the default 14; the cistern's 300 m³), the vault small. No second copy | the base's test; the kit's own test of its overrides |
| S1 | `STHMOD` record and test: frames, menus, rules, edits, signature | `node kits/salt-thirsters/tests/test-sth.js` |
| S2 | parts, drawer, sheet; `materials.json` and the small pack | `verify.py --assert`, one shot a frame |
| S3 | `STHFIX`: the culvert in both seasons and shattered, cistern, court, cages, market, forge, pen, gate, hides, cairn; interiors, as-built review | `verify.py --assert`, `core/ruins`, `tools/asbuilt`, zero black voids |
| S4 | camp rows: the HQ on `KCAMP.outlawHQ` (`shell`), the three sub rows; laid at their Catch-Bowl pins | node tests; lookouts see the road unseen |
| S5 | Godot pack (`kit_pack.py` or the captured-bundle route) and a look in Godot | `kmod_kits_test`, Godot shots |

## Core adoption

`core/modhouse`, `core/camp`, `core/rand`, `core/tags`, `core/door`, `core/ruins`, `core/walk`, `core/materials`,
`kits/interiors`, `kits/tents`; nothing copied in. Not bundled into the biome or Catch-Bowl pages.
