# The Dust-Devils pieces, as built: review (2026-12-14)

`tools/asbuilt` (adapter `dust-devils`) on `kits/dust-devils/dist/dust-devils.html` (`?interiors=1`): the five pieces with rooms
(the wickiup, Old Woman Crow's black tent, the shelter that is the vault, the captives' lodge in two cells, the trade jacal;
`DDVFIX.item`, 30), planned and furnished at their placement by core/engine's `91i-interiors.js` through core/furnish, the
furniture chain `nomad, dasri, generic` (39j). The open pieces, the shattered ones and the two HQ camps carry no rooms (`skip`).
`FINDINGS.md` lists every finding.

```
python3 tools/asbuilt/asbuilt.py kits/dust-devils/dist/dust-devils.html --adapter dust-devils --out kits/dust-devils/asbuilt --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 6 | 6 |
| reach (cut off) | 0 | 0 |
| height (shell inside the room) | 3 | 1 |
| height (taller: a dome or a pitch over a flat record top) | 0 | 2 |
| unclaimed (enclosed) | 1 | 1 |

Every gated count is 0 (`budgets.json`). Every planned door is cut (`KDOORCUT.dustdevil`: 6 planned, 6 cut).

## What the first run found, and the fixes

- **The wickiup's dome stood inside its room** at 1.9 m: the room (r 2.2, 2.1 high) ran past the lining where the dome turns
  in. The room is now r 1.9 and 1.65 high, inside the lining to its top. What is left is the dome's crown above the record's
  top, a taller ceiling (not gated).
- **The black tent's roof came down into the room** at its eaves. The eaves rose from 1.4 to 1.75 m (the ridge 2.4 to 2.7) and
  the room's top is the eave. Left: the pitch over the flat record (taller, not gated) and the door flap drawn ajar into the room
  (the "outer architecture" finding at 0.9 m: a leaf, open).
- **The shelter's boulder hung over the ground behind the room**, and its rock roof ran past the walls, enclosing space no room
  claims. The boulder is sunk (its foot under the ground) and the roof covers only the room and its walls. About 5 m2 behind the
  back wall, under the boulder's flank, is still counted as enclosed (unclaimed: not gated).
