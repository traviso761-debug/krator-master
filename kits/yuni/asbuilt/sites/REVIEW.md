# Ranger HQ and Lasso, as built: review (2026-12-15)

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

## What is left, and why

- **Unclaimed (16)**: 14 are inside the fort wall's 2.8 m banco next to a tower or the gate (the wall is drawn as a skin round
  solid earth, and the tower's unit takes in 4 m round it); one is the space under the Rangers' hall's portal and one a 1 m
  strip between two buildings in the sheet's rows. None is a missing room.
- **Door onto unclaimed (3)**: the hall's two street doors come out under its portal (open air under the attic), and the
  caravanserai's dormitory door under its lantern bracket.
- **No rooms yet**: the cistern (a water tank), the civic bell tower (the kit's fixed piece) and the compounds' small gates;
  7 doors stay locked on the page.
