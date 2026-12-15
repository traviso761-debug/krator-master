# Ranger HQ and Lasso, as built: review (2026-12-15)

`tools/asbuilt` (adapter `yuni-sites`) on `kits/yuni/dist/yuni-sites.html` (`build.py --sites`): the 29 buildings with rooms on
the sites page (the 12 in the sheet's rows, 13 at Ranger HQ, 4 at Lasso). Each is a block of rectangular cells
(`extra/59u-yu-sites-rooms.js`, `YSROOMS`), one room a cell, drawn by `extra/59v` with hollow banco walls cut at every street
door, doorway and window, and its rooms planned and furnished by core/furnish (`extra/66-yu-sites-furnish.js`, `YSF`) from
`YSROOMS.interior`: one kits/interiors body a cell, as the frontier's. `FINDINGS.md` lists every finding.

```
python3 tools/asbuilt/asbuilt.py kits/yuni/dist/yuni-sites.html --adapter yuni-sites --out kits/yuni/asbuilt/sites --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The run

| | count |
|---|---|
| buildings | 29 |
| rooms | 104 (every one furnished; 761 pieces) |
| reach | 104 of 104 reached from 104 entrances, none cut off |
| door (into a wall, not opened, wrong room) | 0 |
| height, piece, overlap, unfurnished, sparse | 0 |
| door (onto unclaimed) | 11 |
| unclaimed (enclosed) | 7 |

Every planned door is cut (`KDOORCUT['yuni-sites']`: 122 planned, 122 cut).

## What the first run found, and the fixes

1. **The Geomancers' workshop was sparse** (2): 77 m² of floor for 8 or 9 pieces, over the workshop's 7 m² a piece. Its store
   took the back half of the bench room (59u).
2. **The infirmary's ward stood empty** (on the page's own count, before the probe): no catalog culture the page bundles lists a
   piece for kits/interiors' `clinic` kind, which has no alias. The ward is a `dormitory` (beds and a chest).

## What is left, and why

- **Door onto unclaimed (11) and unclaimed (7)** are the porches: the barracks' gallery, the family homes', the caravanserai's
  and the workshop's shades, and the space under the Rangers' hall's portal. Each is roofed and the probe finds walls within
  80 m on every side (the fort's, the next range's), so it reads as enclosed; it is open air under a shade, and the doors
  that come out under it are the buildings' street doors. The tool's own README, "What it cannot see", names this.
- **The towers, gate, cistern, bell tower and the hired hands' huts have no rooms**: their doors stay locked (17 on the
  page). The kit's town pieces still on the sites (the bell tower, the poor huts at Lasso) are the kit's fixed houses.
