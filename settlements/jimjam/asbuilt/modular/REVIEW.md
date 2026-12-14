# Jimjam's modular houses, as built: review (2026-12-14)

`tools/asbuilt` (adapter `jimjam-modular`) on `settlements/jimjam/dist/jimjam-modular.html` (`?interiors=1`;
`python3 tools/build.py settlements/jimjam --modular`): the 43 JJMOD houses of the modular page, every one lived in. Each
interior is `JJMOD.interior`'s item (`extra/88p`): one body per range (a haveli's four, a gallery house's two, one for the
rest), a storey a level, the record's programme per level (a chawl's household rooms, a shophouse's shop and store below its
flats, a tower's room a storey). The drawer (`extra/88r`) draws each body as the Vernacular's hollow `vnBody`, cut by its
`vnDoor` and `vnWin`; 69e `vnIxStructure` draws the planned floors, partitions and stairs, and Iziz's `95i` furnishes the rooms.
`FINDINGS.md` lists every finding. Jimjam's city page has its own review (`../REVIEW.md`).

```
python3 tools/asbuilt/asbuilt.py settlements/jimjam/dist/jimjam-modular.html --adapter jimjam-modular --out settlements/jimjam/asbuilt/modular --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 208 | 211 |
| door (into a wall) | 5 | 0 |
| door (not opened) | 2 | 0 |
| piece (over a void) | 12 | 0 |
| reach (cut off) | 5 | 0 |
| sparse | 2 | 0 |
| height (no ceiling) | 8 | 0 |
| height (shell inside) | 96 | 72 |
| height (taller) | 0 | 8 |
| door (onto unclaimed) | 7 | 7 |
| unclaimed (enclosed) | 36 | 38 |

Every gated count is 0 (`budgets.json`). Every planned door is cut (`KDOORCUT['jimjam-modular']`: 70 planned, 70 cut).

## What the first run found, and the fixes

- **Furniture in the stairwells (piece over a void 12, door into a wall and not opened 2, reach 1).** The interiors planner
  draws from a stream seeded by the plan's id (`kits/interiors/src/46-planner.js`, `hash(prefix + key)`). The Vernacular plans
  the drawn storeys under the prefix `local.` (69e `vnIxStructure`) and furnishes a second plan made under
  `iziz.<def>.<job>.` (95i): where the stream picks the stair, the two plans differ, and the furniture stood in a stairwell the
  drawing does not have. The drawer now makes the drawn plan under 95i's own prefix before `vnIxStructure` reads it (88r,
  `VHOLLOW.plans`). The same mismatch can hit any page on 69e and 95i whose plans draw from the stream: not fixed in the shared
  files here (they reach every Vernacular page), noted in `KNOWN_ISSUES.md`.
- **The gallery houses' workshop wing cut off (door into a wall 4, reach 4).** The court's side wall stood against the wing's
  court face, across its door. A court side a body stands along is no longer walled (88q).
- **A haveli's upper front study, 67 to 71 m2, sparse (2).** The front range's upper storey is a study and a bedroom (88p).
- **Yard and kiln houses with no ceiling (8, ungated).** The barrel vault was one-sided: from the room it was not there. The
  vault's item takes a two-sided copy of its material (88r).

## Still open (ungated)

- `height: shell inside` (72) and `taller` (8): the parapet, dome drum and chhatri stand above the top room's ceiling, as they
  should; the counts are the review's to watch, not faults.
- `door: onto unclaimed` (7): a chawl's or yard house's street door comes out under its gallery deck or into its walled yard,
  space no room claims.
- `unclaimed: enclosed` (38): the courts of the havelis and gallery houses and the yards, walled and open to the sky.
