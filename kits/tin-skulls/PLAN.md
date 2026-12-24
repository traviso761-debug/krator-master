# kits/tin-skulls: plan (built 2026-12-14, steps T1-T5; T6 owed)

The Tin-Skulls (BF-07, `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 2), boss "Unit Zero-Nine": scavengers
who rivet Stalker scrap-plates to their heads and smear themselves in machine-wax, believing Hub 01's mechs take them
for machines. The proposal doc holds the full design and the open questions:
https://claude.ai/artifact/2bRZ1JaGtgm2NsJqmLGfkh (2026-12-14). The owner said "commence build" on 2026-12-14 (after PR 38
built the shared outlaw HQ); section 0 says what was built and where it differs from the plan below.

## 0. As built (2026-12-14)

The page: `python3 tools/build.py kits/tin-skulls` writes `dist/tin-skulls.html`; `python3 verify.py dist/tin-skulls.html
--assert [--interiors]` passes (25 shanties, 9 band pieces, 6 wreck pieces, every planned door cut, every ruin seated);
`tools/asbuilt` (adapter `tin-skulls`) has every gated count at 0 (`asbuilt/REVIEW.md`). Tests: `node tests/test-tsmod.js`,
`node tests/test-tsfix.js`, `node tests/test-tscrash.js`.

| Fragment | Tag | What |
|---|---|---|
| `26k-kit.js`, `39j-ts-ix.js` | data | the kit, its palette (tinting the library sets, `materials.json` -> `tex/`), the furniture chain `scrap, post-apoc, nomad, generic` (the tag culture `tinskull` is in `core/tags/52-core-tags-vocab.js` since 2026-12-14) |
| `40-ts-kit.js` | draw | the toolkit: walls with door gaps, vaults and gables, slabs in any plane, leaves, covers, stencils, plates, drifts |
| `88p-ts-mod-record.js` | G data | `TSMOD`, the shanties on core/modhouse |
| `88q-ts-fixed-record.js` | G data | `TSFIX`: the Launch's numbers, the trail, the site, the HQ segment and its bays, the band's pieces, `hq()` |
| `88r-ts-mod-houses.js` | draw | the shanties' drawer; defs `ts-<site>-<rank>` (seeds 9571-9579; frame and state are build options) |
| `88s-ts-fixed.js` | draw | the wreck (`tsw-*`, seeds 9580-9585) and the band's pieces (`tsf-*`, 9560-9568) |
| `88t-ts-camp.js` | G data | `KCAMP.CULTURES.tinskull` and `TSCAMP.subCamp` (the sand beds) |
| `88u-ts-crash-record.js` | G data | `TSCRASH`: the Launch's crash and its wreckage field, every part placed once; sets `TSFIX.TRAIL` (section 0a) |
| `89-rows.js`, `91z-ts-world.js` | data | the sheet's rows; core/ruins watches the wreck and the shattered shanties |

Where it differs from the plan:
- **The wreck is drawn in this kit, not in `kits/ancients` (T3a).** `TSFIX.LAUNCH` copies `87-launch.js`'s numbers as data,
  so no Ancients page changes and no Ancients seed block is claimed. The body's radius is linear between its ends.
- **The HQ segment's bays** are 8 m rooms either side of a 3.2 m gangway (not 12 m: the larger rooms read as sparse to the
  furnisher). The gangway is ten passage rooms (kind `court`, not furnished), one a bay, joined through the hatch in each
  slab's arch out to the mouth. The cages' bay is three cells. The vault is a `store` room (the catalog has no strongroom
  pieces for this culture's chain).
- **The programme's post-pass** (`TSFIX.hq`): one slot a bay; the gate moved to a mouth bay (swapping with its occupant when
  both are taken); the fence and the tribute at the engines.
- **The engine block's skirt** is tilted 0.3 rad, not 0.95: upended with the plug to the sky and the rim in the sand. Its def's
  height (200 m) runs from the buried rim to the bells.
- **The sub-camp row** lives in this kit (88t), registered when core/camp is on the page, so `kits/tents` is untouched; the
  `tinskull` tent dress was not made (the sub-camps draw TSMOD shanties).
- **Not done:** T6 (the Godot capture: `tools/modhouse/kit_capture.js` is on PR 34's branch, not on main); the scope docs'
  "near Stair" (`core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md`, `openworld/catch-bowl/PLAN-RAIDS.md`) not yet corrected;
  the oasis is not yet a record on the scale model; textures are in (31 library families, 2026-12-14; two stand-ins, `KNOWN_ISSUES.md`).

## 0a. The crash and the wreckage field (TSCRASH, 88u; the owner, 2026-12-14)

The ask: "model a launch arcology crash-landing and design a wreckage field based on its trajectory that accounts for all
parts of its structure ... sections of the curved hull plates being an overhang that keeps homes underneath cooler ... the
cockpit/bridge toward one end of the field and the engines to be at the other". The plan in a picture: `FIELD-PLAN.svg`
(`node tools/field_plan.js`).

- **The inventory.** `TSCRASH.PARTS` takes `87-launch.js`'s numbers: the skirt, the plug, the seven bells, 256 hull plates
  (16 bays round x 16 bands of 32 m), 16 stringer runs, 69 floors, 6 terraces, the shroud's four panels, the bridge, the
  pilot mast. Masses from areal densities (`RHO`); 1.79 Mt. Every part is placed exactly once (`TSCRASH.audit()`): in a
  piece on the field, or in the dust share of the body pieces (3%).
- **The crash** (the owner, 2026-12-14: "nose first from orbit ... at an oblique angle"; the numbers are the model's). In from
  orbit nose first on a shallow slant: 280 m/s at the ground on an 8 degree path. In the last of the entry the air tore off
  what stood out of the stack, the six terraces and two of the shroud's four panels: they lie 0.3-2.5 km short of the impact.
  The nose struck first and dug an oblique gouge (272 m across, 534 m long, 14 m deep; 1.2 kt), the shroud crushed back
  into its far wall and the top of the body (above 540) accordioned against it. The stack broke at its joints (140, 200,
  260, 410, 470, 540) and pivoted on over the buried nose: each section was stopped the less the further it was from the
  nose (`release`), then hopped and slid on its friction (`mu`). The engine block, the far end of the stack and the
  heaviest thing in it, ploughed furthest.
- **The bridge** is not in `87-launch.js`. Placed in the shroud's barrel (y 610-655), it lies in the nose in the gouge, by
  the spring, its viewports round the barrel and its torn aft end closed by the bulkhead. The pilot mast is bent under it.
- **The HQ segment** (y 260-410) lands at about 2.7 km, keeping 88% of its skin; the other rings shed half.
- **The engines** end the field at 5.9 km: the skirt dug in, the plug and bells to the sky (`tsw-engines`), where the
  Declaration Post stands, 6 km from the water.
- **Shed hull panels** (53): one or two bays of one band, lying as a vault on their edges, a lean on a debris ridge (3-8 m)
  or flat. 21 of them clear 3 m over at least 6 m of shade: overhangs, room for about 276 households. One is drawn,
  `tsw-overhang` (two bays at r 113, 86 m chord, 7.8 m under the crown): 13 shanties back to back under it, doors to the
  open ends, a shared hearth at one end (`TSFIX.overhang()`; each roof clears the skin by 0.6 m).

## Core adoption

`core/engine` (read in place, the page and its host), `core/modhouse` (TSMOD), `core/rand` (KRAND: every draw seeded by a
hash, `stream` for the wreck's scatter), `core/tags` (every def's tags; the `tinskull` culture), `core/door` (every leaf
through `svLeaf`), `core/walk` (floors; yard props under `svNoWalk`), `core/furnish` and `kits/interiors` (the rooms),
`core/ruins` (KRUINS watches the wreck and the shattered), `core/space` and `core/camp` (KCAMP.outlawHQ lays the HQ;
KCAMP.outlawCamp the sub-camps), `core/atmos` (the placeholder sky). No PRNG, noise, sky or harness of its own.
`tools/check_core_use.py`: nothing new.

## Shape

- Folder `kits/tin-skulls`, culture `tinskull`, prefix `ts`, on `core/engine` (as `kits/archmen`, `kits/islanders`).
- **HQ** (60-150): **a crashed Launch arcology** (the owner, 2026-12-14: "make the fuselage be a crashed Launch
  arcology smeared across the landscape ... near an oasis that's far off the main caravan trail"; this replaces the
  scope's buried fuselage near Stair). The vehicle-city of `kits/ancients/src/87-launch.js` (body 512 m tall, r 117-58 m,
  storeys on 7.4 m, six terraces, a payload shroud) came in nose first from orbit at a slant (section 0a, which
  supersedes the engine-first sketch first written here) and broke up along a ~6 km trail, half buried by dunes: the
  terraces the air tore off short of the impact, the gouge (the nose with the bridge in it, the spring at its floor: the
  oasis), the crumpled top of the body, **the HQ segment** (about 2.7 km: a ~150 m body section on its side, sand filling it
  to a level floor, the storey slabs standing on edge as 7.4 m bays; the band uses the bays at the torn end), the rings,
  and the engine block at 6 km, its bells to the sky.
- **Site** (default): the Catch floor east of the crossing, 40-80 km off it, short of the Stalker Peaks' foothills; the
  pixel set on the scale model at T5. A sixth oasis, off the crossing, so the lore's five on the crossing stand.
  *Proposed*: the crash made it, the nose punching through the lake-bed clay into the aquifer the interior
  hills dam. Still out of the Stalker Range and the Godsgate saddle (`openworld/catch-bowl/PLAN-RAIDS.md` R4).
  `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` and `PLAN-RAIDS.md` still say "near Stair": correct them at T5.
- **Shanties**: `TSMOD` on `core/modhouse`, inside the bays and outside.
- **Fixed pieces**: the wreck is the Ancients kit's (`launch-crash`, T3a); the band's own pieces are `TSFIX`
  (`tsf-<piece>`): gate, cistern, plate shop, Oil Chapel, mast, cages, Declaration Post, picket line, sand bed.
- **Sub-camps** (12-30 each): Godsgate highway foot (not the saddle), Lasso, the Qiblai-Locus road.
  `KCAMP.CULTURES.tinskull` on `KCAMP.outlawCamp`.

## The HQ programme in the wreck

| Place | Slot | Sized by |
|---|---|---|
| The Bridge, a terrace gallery on the HQ segment's top | boss | boss + guard 2-4 |
| Sealed bays behind original bulkhead doors | vault | kilograms held by drawn containers (`godot/krator/CARGO.md`) |
| The crater cistern (cracked propellant tank) and the galley larder | store | water, food, by kind |
| The Charging Racks, bays 3-12 | beds | census |
| Unassigned Units, a bay with grilles and plate doors | cages | ransom count |
| The Plate Shop, under a torn terrace | forge | one smith per 20 |
| The Oil Chapel, in an upturned engine bell on the crater rim | `ts_chapel` | census |
| The Declaration Post, at the engines, 6 km from the water | fence, tribute | one fence + 2 guards |
| The Listening Mast, the shroud's pilot mast | `ts_mast` (lookouts in cover nearby) | `KCAMP.lookout` |
| Picket line on the crater rim | mounts | herd count |

## TSMOD

- Frames: `lean` (hull panels against a wreck piece or yardang), `panel` (panel box on tamarisk posts), `dugout` (dune or
  yardang face, hull-skin roof), `ribtent` (hide and felt over hull ribs or poles), `wingshade` (open bay under a torn
  terrace or body plate, hide screens). Cells span at most 3.6 m on a 0.6 m grid, 1-3 cells.
- Slots: footing, wall per face, roof, door, vent/window, plating, yard dress. Every draw keyed by slot id (`KRAND`).
- Ranks in place of wealth: `unit`, `senior`, `prime`; plus `shattered` (a cleared camp, watched by `core/ruins`).
- Interior: a `kits/interiors` item from the record.

## Rules this kit keeps

- No black void doors or windows (owner, 2026-12-10): Ancient hatches, plate doors, hide flaps on rails through
  `core/door`; surviving Ancient glazing, plate shutters, slit hide screens.
- New families (machine-wax gloss, hull panel) live on this kit's page only until the all-builds rebuild (owner,
  2026-12-10, for the Yuni frontier).
- Every wreck piece and every shattered shanty is a ruin: `KRUINS.watch`, seated by rotated extents.
- Every piece registered in `core/tags` before it is drawn. Placement on `core/rand`, never draw order.
- The SE basin's salvage is scarce: the Qiblai-Locus sub shows plates only on helmets and totems. The Catch keeps
  Ancient metal (`biomes/catch/PLAN.md` 6a), so the HQ and the Godsgate sub are plate-rich (the HQ more than any: it lives in an Ancient city).
- Reuse, do not redraw: Tin-Skull and Unit Zero-Nine outfits and the wax pot
  (`godot/tools/godot_native_garments/bandits_cluster2_native.py`, `bandits_screamers_mercs_props_native.py`); the gate
  matches Godot setpiece 18 (`godot/tools/build_frontier_trailside_setpieces.py`); Stalker parts from `kits/mechs`.

## Shared base (with the BF-04, BF-05, BF-06 and Xanadui highland kits)

The contract is `core/camp/PLAN-OUTLAW-HQ.md` (branch `claude/project-thread-z373z2`, written by the BF-04 thread):
`KCAMP.outlawHQ`, `site.form` `shell` with `o.shell` bays for the wreck's HQ segment, the fixed required slots (boss, vault, store,
cages, fence, forge, beds, mounts, lookouts, gate, tribute) and kit slots under the `ts_` prefix. Cite it; ask that thread
for changes. This kit fills `store` with the crater cistern (water) and the Wax Galley's larder (food), `tribute` with
the Declaration Post's "cargo declaration" toll, and adds kit slots `ts_galley`, `ts_chapel`, `ts_plateshop` (beside the
required forge) and `ts_mast`.

## Steps

- **T0** (shared) done elsewhere: `core/camp/52-camp-outlaw-hq.js` and its test, PR 38 (branch
  `claude/project-thread-mycddp`); its defaults are section 7 of `core/camp/PLAN-OUTLAW-HQ.md`. This kit builds on it
  and writes no second copy. Its store default (water 10 kg a head a day for 14 days: 21 t at 150) sizes the crater
  cistern. `kits/tents` reads all of `core/camp`: a new `core/camp` fragment rebuilds and re-baselines the tents page.
- **T1** `TSMOD` (record, `[G data]`) and `tests/test-tsmod.js`, a pinned digest over many records.
- **T2** the drawer, defs `ts-<frame>-<rank>`, the sheet, `build.py`, `verify.py --assert`; `tools/new_build/`
  templates; listed in `tools/checks_optin.json`; `Core adoption` written here first; `check_core_use` clean.
- **T3a** the crash, in `kits/ancients`: a fragment beside `87-launch.js` that breaks the same measured vehicle (its
  profile, stringers, storeys, terraces, bells, shroud) into the trail above, each piece on `core/ruins` and seated by
  its rotated extents, the HQ segment's bays exported as `o.shell` records; its own sheet row; the existing launch pages
  unchanged (`tools/port_baseline.py`). Ask the Ancients kit's owners before claiming a seed block (87 notes the
  9500/9510 clashes).
- **T3b** `TSFIX` and the nine `tsf-` defs.
- **T4** interiors for the HQ segment's bays and the shanties; `tools/asbuilt`, `asbuilt/REVIEW.md`,
  `ASBUILT_NIGHTLY`, budgets, every door cut (`KDOORCUT`).
- **T5** `KCAMP.CULTURES.tinskull` (band 12-30, keys `ts_tent_chief`, `ts_tent`, `ts_leanto`, `ts_cache`, `ts_forge`,
  `ts_mount_line`, `ts_sandbed`), the HQ laid into the wreck's bays, the `tinskull` dress in `kits/tents`, the oasis as
  a record on the scale model, the scope docs' "near Stair" corrected; tests.
- **T6** Godot: a row in `tools/modhouse/captured.json` and a pack via `tools/modhouse/kit_capture.js`.

Placing the camps on the Catch's ground is the region's job (`openworld/catch-bowl/PLAN-RAIDS.md` R4).

## Open questions (the owner's answers, 2026-12-14: the wreck and its site as above; "otherwise agree with defaults")

1. The HQ: decided, a crashed Launch arcology.
2. The site: decided, by an oasis far off the trail; the default spot is the Catch floor east of the crossing.
3. The Godsgate sub at the highway's foot on the Catch side. Agreed.
4. They do not live in Stair; traders deal at the Declaration Post at the shroud. Agreed.
5. Working Ancient tech is rare: dead cells as rank badges, live ones sold; the mast is dead. Agreed.
6. Water: the crater spring into a cracked propellant tank.
7. Mounts: taken caravan beasts on a picket line. Agreed.
8. New families stay off the shared palettes until the all-builds rebuild. Agreed.
9. Shattered camps are drawn, on `core/ruins`. Agreed.
10. The sand-bed pits copy the Stalkers' ambush. Agreed.
11. New: what brought it down. Decided (2026-12-14): an open mystery.
12. New: the oasis's name. Default a name in the Catch's four tongues at the build; the band calls it by a serial.
13. New: who knows of it. Decided (2026-12-14): a semi-open secret that a wreck is out there; the Tin-Skulls have always
    driven looters away.
