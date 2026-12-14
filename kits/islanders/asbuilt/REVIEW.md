# The Islanders' modular houses, as built: review (2026-12-14)

`tools/asbuilt` (adapter `islanders-modular`) on `kits/islanders/dist/islanders-modular.html` (`?interiors=1`; `build.py --modular`):
the 40 ISMOD houses of the modular page, 37 of them lived in (3 abandoned houses have no rooms, their item a `skip`). Each
interior is `ISMOD.interior`'s item (`extra/88p`): one room a hut or a hull house, a row of family rooms a longhut, a rumah or a
gadang's bays, a hall with rooms off it an uma, twin, clan house or compound. The drawer (`extra/88r`) cuts every partition and
its door from the same plan; core/engine's `91i-interiors.js` plans and furnishes the rooms through core/furnish (classify generic).
`FINDINGS.md` lists every finding. The sheet (`dist/islanders.html`) has no modular houses and is not read here.

```
python3 tools/asbuilt/asbuilt.py kits/islanders/dist/islanders-modular.html --adapter islanders-modular --out kits/islanders/asbuilt --no-snap --no-png --assert tools/asbuilt/budgets.json
```

## The runs

| | first run | after the fixes |
|---|---|---|
| rooms | 85 | 85 |
| door (not opened) | 1 | 0 |
| door (into a wall) | 4 | 0 |
| reach (cut off) | 4 | 0 |
| height (shell inside) | 61 | 2 |
| height (taller) | 46 | 85 |
| door (onto unclaimed) | 1 | 2 |
| unclaimed (enclosed) | 20 | 20 |

Every gated count is 0 (`budgets.json`). Every planned door is cut (`KDOORCUT.islanders`: 131 planned, 131 cut).

## What the first run found, and the fixes

- **A rice barn under a gadang's floor.** The `riceBarn` part stood under the house like the other under-floor parts, and its
  roof came up through the floor into the end room (the room's door read as uncut, the room as cut off). The barn now stands
  beside the house, past the end wall (88r), as the part's name always said.
- **A veranda post in front of a door.** `ieHouse` spaces the front veranda's posts evenly, and on three Kautoan houses one
  stood in front of the door (the doorway ran into it 0.8 to 1.1 m out). A Kautoan hut's veranda always carries a post on its
  middle line, so the hut's door now stands off to the side, a quarter of the way along (88p, `roomPlan`), its window on the
  other side, and `ieHouse`'s facade panels (drawn for a middle door) are left off a house whose door is not in the middle. On
  the larger houses the drawer moves the side verandas' depth in 5 cm steps (`ismClearVer`, 88r) until no post stands within
  0.75 m of a door. `ieHouse` itself is unchanged, so the sheet, Hook and the isle demo are untouched.
- **Rooms taller than the walls.** The rooms reached 0.7 to 0.9 m over the wall plate, and the roofs' undersides come down
  below that toward the walls (61 rooms with the roof inside them). A room now stops at the wall plate, and a gadang's end
  rooms 0.6 m under it, beneath the wings' eaves. The roof space over every room is open (the 85 "taller" findings: a roof,
  not a ceiling, and never gated).

## What is left, and why

- **2 shell inside**: under a square metre each, at the top of two gadangs' halls (one house, before and after it grows a bay):
  the edge of a wing's eave reaching just over the hall's end. Not gated; seen and left.
- **2 doors onto unclaimed space**: the front door of a twin-peak house and of a Kautoan hut opens onto the veranda under the
  skirt roof, which the tool reads as enclosed (a roof over it, the rails and posts round it). That is the veranda, as drawn.
- **19 unclaimed**: the roof spaces over the halls, and the space under the skirts. Not rooms, never gated.

## The rovers' houses (PF-02, `islanders-rovers`, 2026-12-14)

`dist/islanders-rovers.html` read with the `islanders-rovers` adapter (the modular one's settings): 8 houses, 17 rooms, every
room reached from its entrance, every gated count 0 (`budgets.json`), every planned door cut (`KDOORCUT.islanders`: 43 of 43,
the whole cove's houses included). What is left is what the modular houses leave: 17 "taller" (the open roof space over each
room, never gated), 4 unclaimed (the roof spaces of the uma and clan house, under the twin's skirt) and 1 door onto unclaimed space
(a Kautoan hut's door onto its veranda under the skirt roof). Seen and left.
