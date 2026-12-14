# Islanders modular houses (ISMOD): the plan (2026-12-14)

**Status: proposed, nothing built.** The proposal with open questions is the owner's doc
"Islanders modular houses (ISMOD): proposal" (https://claude.ai/artifact/8v7kvjAGnkQHjrFddeja2m). Steps start once the
owner answers or accepts the defaults (section 6).

ISMOD is a spec on `core/modhouse` (`KMODHOUSE.create`) for the Ring Sea Islanders' ordinary houses, in both styles
(`README.md`): the West (rumah) and the East (Kautoa). One spec with a `style` axis, since the lore makes them one people
(`LORE.md` 6.17). The 22 fixed houses on the sheet stay as landmarks. It draws through the kit's toolkit on
`core/engine`, as the Lizardmen's LMOD does (`kits/lizardmen/PLAN-MODULAR-HOUSES.md`).

Where it is used: Kautoa and Valapo (`settlements/isle-demo`, East), Hook's Strand and Point (`settlements/hook`, West,
the Hukoa), Zey'danin's Islander quarter (West), the Region 87 tributary villages and the W-Throne (Vai Pou) hamlets
(`core/region/RING-SEA-SCOPE.md`). Pirate anchorages stay with `kits/ringsea-pirates`.

## 1. Ground rules

- Carved posts, painted gables and the white island moon in both styles; scrap on the poor in both.
- No black voids: every opening is a door leaf, shutter, blind or pane (owner, 2026-12-10).
- Abandoned houses are watched by `core/ruins` (`KRUINS.watch`).
- The painted motifs stay canvas stand-ins until the owner's sheets come (`core/materials/PLAN.md`, Islanders).

## 2. Files

| File | What |
|---|---|
| `extra/88p-is-mod-record.js` | ISMOD: parts, menus, frames, styles, rules, interior (`[G data]`) |
| `extra/88q-is-mod-plan.js` | planner: bays, rooms, ladders, walkways over water (`[G data]`) |
| `extra/88r-is-mod-draw.js` | drawer passing slot choices to `iwHouse`, `ieHouse` and the toolkit `40`-`42` |
| `tests/test-is-mod.js` | record tests on `tools/ktest.js` |
| `dist/islanders-modular.html` | `python3 build.py --modular` |

## 3. The record

Bay 2.3 m (the pile spacing); floor 0.4-2.4 m by setting; wall 2.1-2.2 m.

Frames: `hut`, `longhut` (both styles, poor); West `rumah`, `batak`, `tongkonan`, `gadang` (rich, a horn per wing),
`hull` (Hook: an old hull turned over as the roof); East `uma`, `twin`, `clan`, `hipped` (new, the owner's brief for
Kautoa), `compound` (rich, houses round a tomb yard).

Style: `west`, `east`, `mixed`.

Axes: `wealth`, `setting` (inland, shore, over water), `scrap` (0-1), `state` (new, kept, worn, patched, abandoned),
`trade` (the kit's census trades as an under-house workplace), `rank` (East: spire height and tomb by clan rank).

Slots: piles, under-house, deck and veranda, stair, walls, door, windows, roof, gable, finial, scrap, yard. The parts
by wealth are in the proposal doc.

Rules: no roof horn over a neighbour's lot; 1.8 m clear under a house over water; a tomb before the steps, never
under the eaves; no scrap on a rich roof; every pile reaches ground or sea bed.

## 4. Interiors

A `kits/interiors` item from the record, through `core/engine/91i-interiors.js` (`rec.ix`). West: one long hall with a
hearth and sleeping bays, a loft under the horns, the pen, loom and canoes under the deck. East: Sumba's three levels,
animals under, people in the middle round the hearth, the clan's heirlooms in the closed tower loft (a room with a
ladder hatch). Furniture from the catalog's `islander` sets. Doors in `KDOORCUT`; an as-built adapter
`islanders-modular` in `ASBUILT_NIGHTLY`.

## 5. Steps

1. **I0** (done 2026-12-14) the record and its tests; `tools/fragment_needs.json`; a row in `core/modhouse/README.md`.
2. **I1** (done 2026-12-14; the planner is the record's `roomPlan`) planner, drawer, the page (a West village, a Kautoan street, a Hook strand over water; seed controls);
   `verify.py --assert`, `--vendor-check`; Islanders, Hook and isle demo pages byte-identical.
3. **I2** (done 2026-12-14; `asbuilt/REVIEW.md`) interiors, doors, as-built.
4. **I3** (done 2026-12-14: drawn on the page and checked by `verify.py`) the `hipped` and `hull` frames; worn, patched, abandoned; walkways over water.
5. **I4** (the rows done 2026-12-14: `core/hamlet/ext/29-hamlet-islanders-mod.js`, `islander_west` and `islander_east_mod`, the kit's own `islander_east` left as it is; the city infill waits for the isle demo's P6 and the kit's `bundle()`) core/hamlet rows `islander_west` and `islander_east`; ISMOD as a core/city infill class for the isle demo's
   city plan (its P6, which also owes the kit's `bundle()`).

## 6. Open questions (defaults in brackets)

1. One kit with a `style` axis? [yes]
2. West houses grow by bays as daughters marry (a bay and a horn)? [yes, as an edit]
3. East spire and tomb by clan rank? [yes]
4. Hook's `hull` frame? [yes, West and Hook, poor]
5. Who has glass? [rich only, one or two panes]
6. Abandoned state? [yes, rare]
7. Vothic stone on Zey'danin's West houses? [no; VCMOD covers the mixed house]
8. Build on the stand-in gable motifs? [yes]
