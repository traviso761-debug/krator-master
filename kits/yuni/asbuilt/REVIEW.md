# The Yuni frontier homesteads, as built: review (2026-12-10)

`tools/asbuilt` (adapter `yuni-frontier`) on `kits/yuni/dist/yuni-frontier.html` (`build.py --frontier`): the 32 houses of the
frontier sheet (eight claims, homesteads, big houses and civic buildings), each interior planned from its record (59f
`YFMOD.interior`: one kits/interiors body a cell, the cells of a block joined by doorways, `YFMOD.links`) and furnished at its
placement by core/furnish (`src/66-yf-frontier-furnish.js`) inside 59h's hollow cell walls. `FINDINGS.md` lists every finding.

```
python3 tools/asbuilt/asbuilt.py kits/yuni/dist/yuni-frontier.html --adapter yuni-frontier --out kits/yuni/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 89 | 89 |
| pieces | 430 | 430 |
| reach (cut off) | 89 | 0 (89 of 89 reached from 78 entrances) |
| door (into a wall, not opened) | 106 | 0 |
| height (no ceiling) | 47 | 0 |
| piece (over a void) | 40 | 0 |
| height (shell inside) | | 11 |
| unclaimed (enclosed) | 10 | 10 |
| door (onto unclaimed) | | 1 |
| unfurnished | 2 | 2 |

Every planned door is cut (`KDOORCUT['yuni-frontier']`: 81 planned, 81 cut).

## What the first run found, and the fixes

1. **The door leaves read as walls** (every door, so every room cut off): the Yuni engine's leaves are instanced buckets
   (`leaf|<family>`, `rvl|dark`) the generic classify did not know. The adapter leaves them out (they are unlocked doors).
2. **No ceiling over a pitched roof** (47): a gable's faces look up and out, so nothing over a room looked down. 59h draws a
   reed-mat ceiling at the wall top of every cell under a pitched, vaulted, banked or corbelled roof when the interiors are on.
3. **Pieces over a void** (40): the towers' upper storeys had a plank strip, not a floor. 59h now draws the plan's upper floors
   (66 `YFF.local`: plank decks inside the walls, open at the stairwell) and the plan's ladder or stair where it put it.
4. **A bar across the barred door** (8) and **a salvage sheet nailed over its leaf** (1): the drop-bar now leans beside the
   door, and the Ancient sheet is the leaf itself.
5. **A repair patch over the door** (2): the patch dress now keeps clear of every opening on the front wall.

## What is left (not faults)

- **Shell inside** (11): the towers' ground rooms (`t0`), about 1.1 to 1.4 m² of faces at 1.2 to 1.6 m: the ladder's rails and
  rungs, which stand a little outside the stair footprint the check leaves out.
- **Unclaimed, enclosed** (10): the annexes (a lean-to, a byre, a granary on its posts) between the house and the yard wall,
  roofed and walled but no room: open sheds, not rooms.
- **Onto unclaimed** (1): the salt worker's door opens under its own lean-to.
- **Unfurnished** (2): two byre cells (`stable`, 5.4 and 6.5 m²) on homesteads take no piece: the yuni culture chains hold no
  stable furniture small enough. The budget holds them at 2 (it may only fall).
