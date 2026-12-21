# The Yuni sites (Ranger HQ, Lasso; Upsprings, Downback, Spindle Fan), as built: review (2026-12-15, 2026-12-21)

`tools/asbuilt` (adapter `yuni-sites`) on `kits/yuni/dist/yuni-sites.html` (`build.py --sites`): the 29 buildings with rooms on
the sites page at first, 44 after the known-issues pass (the 15 in the sheet's rows, 21 at Ranger HQ with its six towers and
gate, 8 at Lasso with its four hired hands' huts). Each is a block of rectangular cells
(`extra/59u-yu-sites-rooms.js`, `YSROOMS`), one room a cell, drawn by `extra/59v` with hollow banco walls cut at every street
door, doorway and window, and its rooms planned and furnished by core/furnish (`extra/66-yu-sites-furnish.js`, `YSF`) from
`YSROOMS.interior`: one kits/interiors body a cell, as the frontier's. `FINDINGS.md` lists every finding.

```
python3 tools/asbuilt/asbuilt.py kits/yuni/dist/yuni-sites.html --adapter yuni-sites --out kits/yuni/asbuilt/sites --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

First run (29 buildings), then the known-issues pass (44 buildings, the same day):

| | count |
|---|---|
| | first run | known-issues pass |
|---|---|---|
| buildings | 29 | 44 |
| rooms | 104 (761 pieces) | 126 (every one furnished) |
| reach | 104 of 104, none cut off | 126 of 126, none cut off |
| door (into a wall, not opened, wrong room) | 0 | 0 |
| height, piece, overlap, unfurnished, sparse | 0 | 0 |
| door (onto unclaimed) | 11 | 3 |
| unclaimed (enclosed) | 7 | 16 |

Every planned door is cut (`KDOORCUT['yuni-sites']`: 144 planned, 144 cut).

## What the first run found, and the fixes

1. **The Geomancers' workshop was sparse** (2): 77 m² of floor for 8 or 9 pieces, over the workshop's 7 m² a piece. Its store
   took the back half of the bench room (59u).
2. **The infirmary's ward stood empty** (on the page's own count, before the probe): no catalog culture the page bundles lists a
   piece for kits/interiors' `clinic` kind, which has no alias. The ward is a `dormitory` (beds and a chest).

3. **The known-issues pass** (Travis, "work on known issues"): the Rangers' muster hall had a table and benches in 95 m²; it is
   the fort's mess and muster hall now (kits/interiors `tavern`: a serving counter, tables, benches). The six watch towers and
   the gate have guard rooms in their feet (59u `site_watch_tower`, `site_fort_gate`; the solid upper masses over them; a
   tower's door is at its back, 2.5 m off the middle, so it opens into the fort at every corner: `test-site-rooms.js` checks
   it). Lasso's hired hands live in four mud huts with a brush ramada (59u `site_hands_hut`, the `dasri` furniture culture),
   in place of the Yuni poor huts. The adapter stops reading the shades (thatch, brush, sheet iron, canvas) as roofs, and
   passes `onlyLevels` (a new opt-in in `xanadu.base.js`) so the solid masses over the guard rooms are not read as storeys.

## S2 and S3 (2026-12-21, Travis: "do s2 and s3")

Upsprings, Downback and Spindle Fan joined the page (`openworld/PLAN-YUNI-SITES.md` 3.2, 3.3, 5.1): 125 buildings with rooms, 372
rooms, every one reached and furnished (2,460 pieces). The new blocks: the Order's well-house, the muster serai range, the shop
house (four trades), the middling and the poor Yuni house, the Tabisti house (the `tabisti` furniture chain; `eastabyss` bundled),
the toll gate, the frontier waystation, the rope store, the salt shed, the granary, the homestead and the claim's dugout (bermed on
three sides: `blind` edges get no windows). Downback's buildings stand on benches at 8 and 16 m, furnished at their own height.

The first run found, against the budgets: **three shop doors into a wall** (the cask maker's casks stood in front of the shop's
door: the trade signs moved beside it) and **the rope walk sparse** (two of them: 108 m² for a workshop's few pieces; the walk is
three cells now, the walk, a hemp store and the coil store). The second run is within every budget.

| | known-issues pass | S2 and S3 |
|---|---|---|
| buildings | 44 | 125 |
| rooms | 126 | 372 (every one furnished) |
| reach | 126 of 126 | 372 of 372, none cut off |
| door (into a wall, not opened, wrong room) | 0 | 0 |
| height, piece, overlap, unfurnished, sparse | 0 | 0 |
| door (onto unclaimed) | 3 | 4 (the sheet's watch tower's door, at its foot: the tower's unit reads its own skirt) |
| unclaimed (enclosed) | 16 | 21 (4 new in the waystation: 1 m probe strips in the 0.9 m back-to-back walls at x 6, where the 6.8 m hall meets the 4.6 m wings; no missing room) |

## S4 to S6 (2026-12-21, Travis: "do s4-6")

Darling, Ostrukh-on-Water, Sista Riba, Bissa and Pit-Head 04 joined the page (`openworld/PLAN-YUNI-SITES.md` 3.4, 3.5, 5.2 to
5.4): 233 buildings with rooms, 731 rooms (724 read by the as-built pass), every one reached and furnished (5,044 pieces). Sixteen
new blocks: the basalt homestead (sod roof), the basalt gate with its guard room, the factor's house, the frontier hall (civic,
Gaudi), the ghaunt-ox byre, the Order's priory and the small chapter house (civic), the courtyard house, the mill, the Geomancers'
still, the workers' line (four homes), the Roper's felt claim (the `nomad` chain), the ingot and fodder stores, the windlass house
and the rim bothy.

The first run found **14 rooms sparse**, all large single rooms holding a whole trade (the chapter rooms, the mill floor, the
still, the byre, the windlass drum room). Each is split now: the priory's chapter has a vestry, the chapter house a library behind
its chapter, the windlass house a rope store; the mill and still give the miller's and the office's side a metre more, and the byre
gives the herder a metre. The second run is within every budget.

| | S2 and S3 | S4 to S6 |
|---|---|---|
| buildings | 125 | 233 |
| rooms | 372 | 724 (every one furnished) |
| reach | 372 of 372 | 724 of 724, none cut off |
| door (into a wall, not opened, wrong room), height, piece, sparse, unfurnished | 0 | 0 |
| door (onto unclaimed) | 4 | 3 (the hall's two and the caravanserai's, as before) |
| unclaimed (enclosed) | 21 | 36 (the 12 new in the courtyard houses are probes under the court's pergola and shrub and beside the gate piers, open air; the 3 new at Darling's basalt gates are inside the solid piers; no missing room) |

## What is left, and why

- **Unclaimed (16)**: 14 are inside the fort wall's 2.8 m banco next to a tower or the gate (the wall is drawn as a skin round
  solid earth, and the tower's unit takes in 4 m round it); one is the space under the Rangers' hall's portal and one a 1 m
  strip between two buildings in the sheet's rows. None is a missing room.
- **Door onto unclaimed (3)**: the hall's two street doors come out under its portal (open air under the attic), and the
  caravanserai's dormitory door under its lantern bracket.
- **No rooms yet**: the cistern (a water tank), the civic bell tower (the kit's fixed piece) and the compounds' small gates;
  7 doors stay locked on the page.
