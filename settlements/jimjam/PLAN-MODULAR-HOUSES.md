# Jimjam modular houses (JJMOD): the plan (2026-12-14)

**Status (2026-12-14): J0-J3 built, J4's hamlet row built (the city infill open)** (the owner took every default in section 6, then "go ahead and commence builds").
The proposal is the owner's doc "Jimjam modular houses (JJMOD): proposal" (https://claude.ai/artifact/Ss8i6VVg2mWBoRC9zQevHn).
The page is `dist/jimjam-modular.html` (`python3 tools/build.py settlements/jimjam --modular`): 43 houses in nine rows, every
house hollow and furnished, `verify.py --assert --interiors` and the as-built (`asbuilt/modular/REVIEW.md`) clean.

**One change from the plan below:** the drawer is not on the kit sheet's JJ helpers (`src/61-jj-helpers.js`). The kit sheet
has no hollow walls, door cuts or furnishing, so the page is on the Iziz Vernacular's sheet contract instead (as Dilihan's
modular and frontier pages are), with Jimjam's own texture pack bound onto it (`modular.py`).

JJMOD is a spec on `core/modhouse` (`KMODHOUSE.create`) for the ordinary houses of Jimjam, the brick city of 50,000 on
the Great Trough Lake (`PLAN.md` section 2), and its hanḍu farm belt (zone 6). The 18 fixed houses on the kit sheet
(`src/70-jj-housing.js`, `70b-jj-housing-more.js`) stay as landmarks; modular houses fill the streets round them
(the owner, 2026-12-05). The dam-bed settlers are the Dilihan frontier kit's (`kits/dilihan/PLAN-FRONTIER.md`, DLFMOD).

## 1. Ground rules from the lore

- No scrap and no Ancient salvage on any JJMOD house (`LORE.md` 6.14: the flood scoured the ruins away).
- Brick: red silt, yellow marl, over-fired dark clinker; gypsum-ochre plaster on the poor; alabaster jalis; white marble
  only as rich trim, never wall mass (`PLAN.md` 1.5: marble = 0 within 50 km).
- Monsoon (1,176 mm) and 1.5 atm heat: thick walls, arcades, roof terraces slept on, spouts on every flat roof.
- No black voids: every opening is a door leaf, shutter, jali or pane (owner, 2026-12-10).

## 2. Files

| File | What |
|---|---|
| `extra/88p-jj-mod-record.js` | JJMOD: parts, menus, frames, styles, rules, interior (`[G data]`) |
| `extra/88q-jj-mod-plan.js` | planner: lots, rooms, stairs, party walls (`[G data]`) |
| `extra/88r-jj-mod-draw.js` | drawer on the Iziz Vernacular's helpers (hollow `vnBody`, `vnDoor`, `vnWin`), Jimjam's packed sets |
| `modular.py`, `modular_verify.py`, `targets/modular/` | the page (`build.py --modular` hands over to `modular.py`) and its checks (`verify.py` hands a jimjam-modular page to `modular_verify.py`) |
| `tests/test-jj-mod.js` | record tests on `tools/ktest.js` |
| `dist/jimjam-modular.html` | `python3 tools/build.py settlements/jimjam --modular` |

Not in `src/`: Dilihan reads Jimjam's `src/` in place, and its pages must stay byte-identical.

## 3. The record

Module 0.6 m; storey 3.2 m (3.6 m rich).

Frames: `chawl` (poor, 2-4 storeys, 3-8 households, party walls, outside stair to a gallery), `yard` (poor, vault or
terracotta dome), `kiln` (potter or brickmaker's yard, clamp and drying hack), `strand` (cove ward, net loft, boat shed,
ghat steps), `shophouse` (middle, arcaded shop below), `tower` (middle, 3-5 storeys), `gallery` (middle, gallery haveli
round a small court), `haveli` (rich courtyard house, jharokhas, marble podium, dome), `villa` (rich, lotus tank,
chhatris), `handu` (farmstead outside the walls).

Styles: `banded`, `red`, `yellow`, `clinker`, `plaster`, `marble` (rich only).

Axes: `wealth`, `ward` (lotus, avenue, kiln, strand, handu), `trade` (the 15 census trades of `PLAN.md` 2.3),
`storeys`, `state` (new, kept, worn), `fired` (the household's birth-reading: Rust red, Crown yellow, Ash black, Veil
marble; tints banding and the door's painted wheel, no geometry).

Slots: plinth, walls, door, windows, oriel, roof, roof life, chimney (clustered Tudor stacks from `jjChimneyStack`),
stair, court, shrine (almanac or count-wheel niche), gutters. The parts by wealth are in the proposal doc.

Rules: party walls only on chawl, shophouse and tower in a row; spouts on every flat roof; a dome only over a planned
room, never a stair; marble never as wall mass.

## 4. Interiors

A `kits/interiors` item from the record (hollow by construction), furnished from the catalog's `jimjam` culture
chained to `order`, `iziz`, `generic`. Roof terraces furnished for sleeping. Doors cut and counted in
`KDOORCUT`; an as-built adapter `jimjam-modular` in `ASBUILT_NIGHTLY` with counts in `tools/asbuilt/budgets.json`.

## 5. Steps

1. **J0** (done) the record and its tests; `tools/fragment_needs.json`; a row in `core/modhouse/README.md`.
2. **J1** (done) planner, drawer, the page (a seeded street per ward, seed controls); `verify.py --assert`; Jimjam's and
   Dilihan's other pages byte-identical.
3. **J2** (done) interiors, doors, as-built.
4. **J3** (done) trades, the `strand`, `kiln` and `handu` frames, `fired`, the worn state.
5. **J4** (the hamlet row done: `core/hamlet/ext/30-hamlet-jimjam-handu.js`; the city infill open, KNOWN_ISSUES.md) a core/hamlet row `jimjam_handu`; JJMOD as a core/city infill class for the city build (`PLAN.md` 4.1).

## 6. Open questions (defaults in brackets)

1. Capital and farm belt only, the dam beds left to DLFMOD? [yes]
2. Keep the `fired` axis? [yes, colour only]
3. Households per poor chawl? [3-8]
4. Who has glass? [rich, and middle shop fronts; poor get shutters and gut or paper panes]
5. Houses grow by edit (a storey, a room over the yard)? [yes]
6. Izani orange stucco on JJMOD houses? [no; it stays on the Governor's House and Factor Row]
7. Worn or abandoned state? [worn only]
8. Strand frame with ghats and boat sheds? [yes]
