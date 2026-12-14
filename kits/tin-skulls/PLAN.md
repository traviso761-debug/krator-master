# kits/tin-skulls: plan (proposed, not built)

The Tin-Skulls (BF-07, `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` section 2), boss "Unit Zero-Nine": scavengers
who rivet Stalker scrap-plates to their heads and smear themselves in machine-wax, believing Hub 01's mechs take them
for machines. The proposal doc holds the full design and the open questions:
https://claude.ai/artifact/2bRZ1JaGtgm2NsJqmLGfkh (2026-12-14). Nothing here is built until the owner says so.

## Shape

- Folder `kits/tin-skulls`, culture `tinskull`, prefix `ts`, on `core/engine` (as `kits/archmen`, `kits/islanders`).
- **HQ** (60-150): one fixed piece, a half-buried Ancient heavy transport (~64 m x 8 m, two decks, broken tail as the
  cargo-ramp door, a wing stub roofing the yard) near Stair (scale model 5.1 px 1106,1442), on the interior hills' east
  ridge above the spring hollow. The shared HQ programme is laid into its bays first, then into the lee yard.
- **Shanties**: `TSMOD` on `core/modhouse` for everything outside the hull and in the sub-camps.
- **Fixed pieces**: `TSFIX` (`tsf-<piece>`): fuselage, gate, cistern, plate shop, Oil Chapel, Listening Mast, cages,
  Declaration Post, picket line, sand bed.
- **Sub-camps** (12-30 each): Godsgate highway foot (not the saddle: `openworld/catch-bowl/PLAN-RAIDS.md` R4), Lasso,
  the Qiblai-Locus road. `KCAMP.CULTURES.tinskull` on `KCAMP.outlawCamp`.

## The HQ programme in the fuselage

| Bay | Deck | Slot kind | Sized by |
|---|---|---|---|
| The Cockpit | flight deck | boss | boss + guard 2-4 |
| The Manifest Hold | hold, forward 3-4 bays | vault | kilograms held by drawn containers (`godot/krator/CARGO.md`) |
| The Charging Racks | cabin deck, 8-10 bays | beds (triple bunks from seat frames) | census; overflow to TSMOD shanties |
| Unassigned Units | hold, aft 2 bays | cages | ransom count |
| The Wax Galley | cabin deck, mid | kitchen (kit slot) | census |
| The Plate Shop | yard, under the wing | forge | one smith per 20 |
| The Declaration Post | yard, gate | fence | one fence + 2 guards |
| The Oil Chapel | yard, on the hull | shrine (kit slot) | census |
| The Listening Mast | yardang top | lookout (kit slot) | `KCAMP.lookout` |
| Picket line | lee yard | mounts | herd count |

## TSMOD

- Frames: `lean` (hull panels against hull or yardang), `panel` (panel box on tamarisk posts), `dugout` (dune or
  yardang face, hull-skin roof), `ribtent` (hide and felt over hull ribs or poles), `wingshade` (open bay under a wing
  or tail, hide screens). Cells span at most 3.6 m on a 0.6 m grid, 1-3 cells.
- Slots: footing, wall per face, roof, door, vent/window, plating, yard dress. Every draw keyed by slot id (`KRAND`).
- Ranks in place of wealth: `unit`, `senior`, `prime`; plus `shattered` (a cleared camp, watched by `core/ruins`).
- Interior: a `kits/interiors` item from the record.

## Rules this kit keeps

- No black void doors or windows (owner, 2026-12-10): Ancient hatches, plate doors, hide flaps on rails through
  `core/door`; surviving Ancient glazing, plate shutters, slit hide screens.
- New families (machine-wax gloss, hull panel) live on this kit's page only until the all-builds rebuild (owner,
  2026-12-10, for the Yuni frontier).
- The fuselage and every shattered shanty are ruins: `KRUINS.watch`, seated by rotated extents.
- Every piece registered in `core/tags` before it is drawn. Placement on `core/rand`, never draw order.
- The SE basin's salvage is scarce: the Qiblai-Locus sub shows plates only on helmets and totems. The Catch keeps
  Ancient metal (`biomes/catch/PLAN.md` 6a), so the HQ and the Godsgate sub are plate-rich.
- Reuse, do not redraw: Tin-Skull and Unit Zero-Nine outfits and the wax pot
  (`godot/tools/godot_native_garments/bandits_cluster2_native.py`, `bandits_screamers_mercs_props_native.py`); the gate
  matches Godot setpiece 18 (`godot/tools/build_frontier_trailside_setpieces.py`); Stalker parts from `kits/mechs`.

## Shared base (with the BF-04, BF-05, BF-06 and Xanadui highland kits)

The contract is `core/camp/PLAN-OUTLAW-HQ.md` (branch `claude/project-thread-z373z2`, written by the BF-04 thread):
`KCAMP.outlawHQ`, `site.form` `shell` with `o.shell` bays for the fuselage, the fixed required slots (boss, vault, store,
cages, fence, forge, beds, mounts, lookouts, gate, tribute) and kit slots under the `ts_` prefix. Cite it; ask that thread
for changes. This kit fills `store` with the wing-tank cistern (water) and the Wax Galley's larder (food), `tribute` with
the Declaration Post's "cargo declaration" toll, and adds kit slots `ts_galley`, `ts_chapel`, `ts_plateshop` (beside the
required forge) and `ts_mast`.

## Steps

- **T0** (shared) `KCAMP.outlawHQ` with shell mode and its test, unless another bandit kit has written it.
- **T1** `TSMOD` (record, `[G data]`) and `tests/test-tsmod.js`, a pinned digest over many records.
- **T2** the drawer, defs `ts-<frame>-<rank>`, the sheet, `build.py`, `verify.py --assert`; `tools/new_build/`
  templates; listed in `tools/checks_optin.json`; `Core adoption` written here first; `check_core_use` clean.
- **T3** `TSFIX` and the ten `tsf-` defs; the fuselage on `core/ruins`.
- **T4** interiors for the bays and the shanties; `tools/asbuilt`, `asbuilt/REVIEW.md`, `ASBUILT_NIGHTLY`, budgets,
  every door cut (`KDOORCUT`).
- **T5** `KCAMP.CULTURES.tinskull` (band 12-30, keys `ts_tent_chief`, `ts_tent`, `ts_leanto`, `ts_cache`, `ts_forge`,
  `ts_mount_line`, `ts_sandbed`), the HQ laid into the fuselage's bays, the `tinskull` dress in `kits/tents`; tests.
- **T6** Godot: a row in `tools/modhouse/captured.json` and a pack via `tools/modhouse/kit_capture.js`.

Placing the camps on the Catch's ground is the region's job (`openworld/catch-bowl/PLAN-RAIDS.md` R4).

## Open questions (defaults taken unless the owner says otherwise)

1. The fuselage: an Ancient heavy transport aircraft (alternatives: an airship gondola, the alt-04 starport craft).
2. "High-altitude": the hills above Stair at ~1.6-1.8 km, not the Stalker Range or the Godsgate saddle.
3. The Godsgate sub at the highway's foot on the Catch side.
4. They do not live in Stair; Stair's merchants fence at the Declaration Post.
5. Working Ancient tech is rare: dead cells as rank badges, live ones sold; the mast is dead.
6. Water: the wing-tank cistern, carted from Stair's spring and raided skins.
7. Mounts: taken caravan beasts on a picket line.
8. New families stay off the shared palettes until the all-builds rebuild.
9. Shattered camps are drawn, on `core/ruins`.
10. The sand-bed pits copy the Stalkers' ambush.
