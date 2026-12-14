# The Tin-Skulls kit, as built: review (2026-12-14)

`tools/asbuilt` (adapter `tin-skulls`) on `kits/tin-skulls/dist/tin-skulls.html` (`?interiors=1`): the 25 shanties of the
sheet, 20 of them standing (5 shattered have no rooms, their item a `skip`), the HQ segment's bays and gangway passages, and
the three band pieces with rooms (the Oil Chapel, the yard cages, the Declaration Post; `TSFIX.item`, 88q), and the 13
shanties under the hull vault (`tsw-overhang`, 16 rooms in one item, `TSFIX.overhang()`). Planned and
furnished at placement by core/engine's `91i-interiors.js` through core/furnish; classify generic. `FINDINGS.md` lists
every finding.

```
python3 tools/asbuilt/asbuilt.py kits/tin-skulls/dist/tin-skulls.html --adapter tin-skulls --out kits/tin-skulls/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 56 | 68 |
| door (out into the hall, no room) | 4 | 0 |
| unfurnished (the vault) | 1 | 0 |
| sparse (guard, cell, kitchen bays) | 3 | 0 |
| reach | 0 | 0 |
| height (not gated: vault curves, the open chapel) | 7 | 7 |
| unclaimed (not gated: the hall over the bays) | 141 | 161 |

Every gated count is 0 (`budgets.json`). Every planned door is cut (`KDOORCUT.tinskull`).

## What the first run found, and the fixes

- The bay doors opened onto the gangway, which no room claimed: the gangway is now ten passage rooms (kind `court`, not
  furnished), one a bay, each entered through the hatch in its front slab's arch, the first from the mouth.
- The vault (`strongroom`) drew no piece from the culture's chain: it is a `store` room.
- The 12 m bays were sparse for a guard room, a cell and a kitchen: the bays are 8 m, and the cages' bay is three cells.
