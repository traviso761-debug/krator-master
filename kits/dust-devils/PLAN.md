# kits/dust-devils: the Dust-Devils' camp kit (BF-12): the plan (2026-12-14)

**Status: DD0-DD4 built 2026-12-14; DD5 (the sim) paused.** Travis, 2026-12-14: "scope a group of dasri bandits in the desert
between Verge and Eidolon, leaning into the Apache side of their cultural milieu", and "these new bandits would tie into the
bandit raid mission in esper". The proposal doc is https://claude.ai/artifact/ShsMEY349h7uXFwkhgxNSv ; Travis took every default
("good"), then "commence builds but pause at sim level" (07:57). The faction's row is `BF-12` in
`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 2. It rests on the Bowl / Free Dasri split, `lore/PLAN-DASRI-SPLIT.md`.

## 0. As built (2026-12-14)

- **DD0** `src/30-ddv-record.js` (`DDVFIX`, `[G data]`): 14 pieces with rooms and openings (every opening has a closer), the two
  sites, `hq()` on `core/camp/52` (`KCAMP.outlawHQ`, canyon form, followers 30%), `plan()`, `overlaps`, `tinajaHolds`.
  `tests/test-ddv.js` 16 checks (10,000 HQs over both seasons and every stage).
- **DD1** `src/40`, `src/45`: the pieces `ddv-<id>` standing and shattered (seeds 9620-9633), doors cut into `KDOORCUT.dustdevil`,
  shattered ones watched by core/ruins; textures from the library (`materials.json`, 20 families).
- **DD2** `src/88t-ddv-camp.js`: `KCAMP.CULTURES.dust_devils` registered from the kit (as Tin-Skulls does; kits/tents untouched),
  sub-camps of 12-30 drawn with the kit's pieces. **Deviation:** no `free-dasri` tent dress in kits/tents yet (KNOWN_ISSUES).
- **DD3** `src/88h-ddv-hq.js`: `ddv-hq-summer` (the Crow's Table) and `ddv-hq-winter` (the Thorn), seeds 9634-9635.
- **DD4** interiors on `kits/interiors` (chain nomad, dasri, generic); `tools/asbuilt` run, `asbuilt/REVIEW.md`, ASBUILT_NIGHTLY row,
  budgets all 0 on the gated counts.
- **Deviations:** the grass is a stand-in thatch (`core/materials/PROMPTS-NEEDED.md` 101); the HQ canyons are tor lines on the sheet.

## 1. The faction in brief

- **The Dust-Devils** (*Dast' Difał* in Free Dasri), about 100 at the HQ when established: a Free Dasri local group
  that left the council's grazing compacts and raids the Empire's VIIIb-N highway oases. They call the settled Bowl Dasri
  *Ts'aaft'í*, the soft ones.
- **Boss: Old Woman Crow** (*Uułd Wumą K'raa*), head of the household group the camp is built round; keeps captives,
  stores and the peace with Shade's brokers. **War leader: Laughs-at-Walls** (*Laafs-at'-Wawłz*), her son, named for
  riding through Esper's half-built wall.
- **The taking and the paying back:** raids for goods avoid killing; a death among them owes a blood raid on the town
  that did it (a new outcome for Esper's sim after `broken`).
- **Appetite:** horses and mules, then guns, powder and iron, then cloth, grain and sugar. Captives ransomed, or the
  young and unclaimed raised as members; never sold. **Spare:** the Train of Jabal (grass-silver), wells, Shade's trains.
- **Mounts:** horses to raid (1.5 a rider), camels to carry. **Sign:** the horns in red ochre over an open red hand.
- `orderliness` about 0.38 on the VIIIb-N corridor (guess).

## 2. The ground (scale model 5.1: `h.png`, `p.png`, `tm.png`; `openworld/network-proposal/net51.json`)

| Camp | Map px | Ground | Notes |
|---|---|---|---|
| Summer HQ, the Crow's Table (*K'raa T'aabał*) | about 1199, 995 | sky island 1,800-2,300 m over 1,000-1,500 m desert; summit 1,100-2,000 mm, plain about 280 mm; 13-15 °C | 68 km from W8, about 110 km from W6, 165 km from Verge, 100 km from the nearest road |
| Winter HQ, the Thorn (*Thurn*) | about 1103, 1061 | dry range, 1,950 m, 140 mm, 14 °C | 22 km off the Eidolon-Yuni trunk, 140 km from Esper, 49 km from Uintarfera (Hill Talei) |
| Sub: the Bani Qaht | 12 km NE of Esper | Esper's baked hills | moved from BF-05; 48 people, a client band over the 30 cap |
| Sub: the Blaca crossing | near W4 (1184, 935) | Rrivar Blaca's desert reach | the Talia-Upper Verge highway |
| Sub: the Loña reach | W6 (1240, 960) to Upper Verge | lower Bruk Loña | the last leg into Verge |
| Sub (surge): the trunk | about 1154, 1064 | the Eidolon-Yuni trunk near W5 | Izani and Yuni trains |

Exact cells are picked by `KCAMP.outlawHQ` and `KCAMP.lookout` once the region is cut; probe ground, Köppen and rain
again then (`tools/scale-model/README.md`).

## 3. Core adoption

| Need | Module |
|---|---|
| the pieces | `core/engine` (`defBuilding`, merged geometry), the Tents kit's forms and the Desert Nomads' black tent read in place |
| the HQ programme | `core/camp` `KCAMP.outlawHQ` (`52-camp-outlaw-hq.js`, built by BF-06, PR 38; contract `core/camp/PLAN-OUTLAW-HQ.md`, PR 35) on the `canyon` form, with a kit-side `season` choosing the site |
| sub-camps | `KCAMP.outlawCamp`, `KCAMP.lookout`, a `KCAMP.CULTURES.dust_devils` row (band 12-30) |
| tents dress | a `free-dasri` dress in `kits/tents/src/41-tn-dress.js` |
| placement and draws | `core/rand` (`KRAND`) keyed by slot id; `core/tags` before drawing; `core/space` |
| doors | `core/door` leaves, counted in `globalThis.KDOORCUT` |
| ruins (shattered stage) | `core/ruins` (`KRUINS.watch`) |
| cargo | `KratorItemCatalog.instantiate_cargo` and the CARGO rule (`godot/krator/CARGO.md`) |
| interiors | `kits/interiors` (a set `dustdevils`), `tools/asbuilt` |
| textures | `core/materials` through `kits/dust-devils/materials.json`, `tools/textures/pack.py`; the Iziz desert pack read in place |
| names | `core/names` record `dasri_free` (from the split) |

No camera, probe, PRNG, noise, sky or harness is written for the kit (`tools/check_core_use.py`). Start `build.py` and
`verify.py` from `tools/new_build/` and list the page under each check in `tools/checks_optin.json`.

## 4. The kit

Prefix `ddv_` (`dd_` is the Double Delta biome's). Pieces: `ddv_wickiup` (beds), `ddv_blacktent` (boss),
`ddv_ramada` (kit slot `ddv_shade`), `ddv_shelter` (vault: a walled granite overhang), `ddv_lodge` (cages: a guarded
wickiup with a pole lattice), `ddv_breastwork` (gate, lookouts: dry stone between tors), `ddv_tinaja` (store: rock-pool
cistern), `ddv_roastpit` (agave pit, fire hazard), `ddv_remuda` (mounts), `ddv_forge` (forge, hazard), `ddv_trade`
(fence), `ddv_handrock` (tribute: the painted rock), `ddv_sweat`, `ddv_dance`. Census override: followers about 30%,
mounts 1.5 a rider. Stages `foothold`, `established`, `surge`, `shattered`; seasons `summer` (Crow's Table), `winter`
(the Thorn).

**Openings (Travis, 2026-12-10: no black void doors or windows):** every door is a hung hide, a tied-back flap on a lit,
furnished inside, or a `core/door` leaf; smoke holes carry hide flaps. A plain rule function fails a record with an
opening and no closer; `verify.py --assert` checks it on the page.

**Materials:** `rock.granite.tor`, `rock.danxia.handstencils`, `bark.juniper`, `bark.mesquite`, `card.grass.thatch`,
`card.grass.dry`, `leather.buckskin`, `hide.panels.sewn`, `cloth.hide.canopy`, `cloth.goathair.saha`,
`cloth.canvas.tent`, `bone.horn`, `ash.hearth`, `cloth.wool`; the Iziz desert pack's `dzMud`, `dzReed`, `dzPalmwood`
in place. Optional gap: bundled bear-grass thatch (prompt to `core/materials/PROMPTS-NEEDED.md` at DD2).

## 5. Steps

Each step ends with its node test, its page rebuilt and `verify.py --assert` passing on what it reaches
(`tools/reach.py`), `check_port`, `check_insulation`, `check_encoding`, `check_core_use`, and `port_baseline.py`.

- **DD0, the record.** Take `core/camp/52-camp-outlaw-hq.js` (PR 38) as is; override its TUNE in the kit. `src/30-ddv-record.js`
  (`[G data]`): the pieces as records, the season axis, the opening rule; `tests/test-ddv.js` on `tools/ktest.js` over
  10,000 seeds (every slot filled, no opening without a closer, a `T.neg` fault and fix per rule).
- **DD1, the drawer and page.** The pieces on `core/engine`; `materials.json`, `tex/`; `build.py` writing
  `dist/dust-devils.html` (every piece by stage and season) with `build_sources.report()`; `verify.py --assert`.
- **DD2, dress and sub-camps.** The `free-dasri` dress in `kits/tents` (rebuild and verify the tents page and its
  baseline entry); `KCAMP.CULTURES.dust_devils`; the shattered stage watched by `core/ruins`; the thatch prompt.
- **DD3, the HQ.** `KCAMP.outlawHQ` on the `canyon` form at both sites, on ground cut from the model, as page targets.
- **DD4, interiors.** The `dustdevils` set in `kits/interiors/sets/`, every door cut, `tools/asbuilt` on the page,
  `kits/dust-devils/asbuilt/REVIEW.md`, an `ASBUILT_NIGHTLY` row and its counts in `tools/asbuilt/budgets.json`.
- **DD5, Esper and the sim.** The Bani Qaht to BF-12 in `core/region/data/bowl-tune.js` and `test-bowl.js`; the
  pay-back raid kind and outcome in `godot/esper/es_sim_layer.gd` and the Esper Godot tests; Kamal's role in
  `es_heroes.gd`; the raiders' wardrobe on the Dasri `dune_raider` and `horse_outrider` tiers. The BF-12 template in
  `core/simulation/77-sim-6-outlaws.js` reaches 208 pages: it goes to TODO.md's all-builds ride-along, and Esper reads a
  kit-side table until then. A Godot pack row (`tools/kit_pack.py`) so Esper and the region host can draw the camps.

## 6. Open questions

In the proposal doc (21, each with a default): the Bowl/Free line, names, the tongue's rules, deed-names, map names,
timing of shared files, the faction's name and leader, the paying back, captives, the Train's grass-silver, two HQs,
re-homing the Bani Qaht, their size, the player's roads, mounts, kit home, the sacred-dancer tier, the thatch gap.
