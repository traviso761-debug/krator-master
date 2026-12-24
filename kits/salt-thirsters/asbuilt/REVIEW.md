# The Salt-Thirsters' shacks and court, as built: review (2026-12-14)

`tools/asbuilt` (adapter `salt-thirsters`) on `kits/salt-thirsters/dist/salt-thirsters.html` (`?interiors=1`): the 30 shacks of
the sheet, 25 of them lived in (5 failing shacks have no rooms, their item a `skip`), and the one fixed piece with a room (Dry-Tongue's
court, `STHFIX.item`, 88q). Each shack's interior is `STHMOD.interior`'s item (one rect room a cell), planned and furnished at its
placement by core/engine's `91i-interiors.js` through core/furnish; xanadu.init.js keeps the sets (classify generic).
`FINDINGS.md` lists every finding (none now).

```
python3 tools/asbuilt/asbuilt.py kits/salt-thirsters/dist/salt-thirsters.html --adapter salt-thirsters --out kits/salt-thirsters/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 30 | 30 |
| height (structure in a room) | 10 | 0 |
| door (not cut, onto enclosed space) | 5 | 0 |
| reach (cut off) | 2 | 0 |

## What was fixed

- The barrel section under every bay drew the wash's silt bank inside the bay's room: the bank is left out under a bay.
- A grille door drew its bars and the hide behind it as loose geometry in the doorway (the court bays' doors read as not cut):
  the trash-rack's iron is now the leaf itself.
- A lean-to's and a salt-mud hut's roof ran 0.35 m past the front wall on a row of poles, so the way out came out under a
  porch the review counts as enclosed: the roof now stops 0.15 m out, carried on two corner posts.
- The court: its room now keeps off the dais (an L round it), the fallen piece of vault and the blown sand are cleared from its
  floor, its water jars moved out (they stand by the sluice), and the vault's rim and grille sit flush with the floor.
