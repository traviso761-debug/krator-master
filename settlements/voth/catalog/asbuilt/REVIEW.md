# Throne colonies as built (2026-12-10)

`python3 tools/asbuilt/asbuilt.py settlements/voth/catalog/colony-interiors.html --adapter voth-colony --out
settlements/voth/catalog/asbuilt` (SwiftShader, cloud session). The page draws every catalog row's colony houses hollow
with their interiors: 29 houses, 675 room records (rooms, annex rooms, verandas, yards, the space under posts, lofts),
every one reached from 605 entrances, every planned door cut (`KDOORCUT['voth-colony']`). **3 findings** (`FINDINGS.md`),
each expected. The budget in `tools/asbuilt/budgets.json` holds every gated kind at 0.

| kind | first run | this run |
|---|---|---|
| U unclaimed | many (the generic classify saw no building: `userData.furniture = []` is truthy) | 0 |
| H height | most of 140 | 3 |
| D door | 4+ | 0 |
| O overlap | 39 (after the veranda records) | 0 |

## The 3 left: expected

Each is "the outer architecture stands inside the room", and each is the fallen roof of an abandoned house lying inside
its walls, the `state` axis's ruin, watched by `core/ruins` (nothing floats, every wreck on its lowest points):

- `vc_poor@2892348021` (clearing, abandoned): `house.cottage`, a roof panel at y 2.3.
- `vc_middle@995760684` (bahay, abandoned): `house.cottage`, a roof panel at y 3.6.
- `vc_rich@1196477393` (blockhouse, abandoned): `c0.barracks`, the range's roof at y 7.1.

## Fixed on the way

- Bands (plinth, batter, string course, sill, plate) ran across doorways and shared cell walls: they run on free wall runs
  only and break at planned doors (`ring`).
- Dress (patches, scales, a salvage plank) covered doorways: `wallSpot` keeps off them.
- Roof spaces read as rooms with their roof as a too-tall ceiling: a ceiling slab over every body, and the loft as a record.
- The hip roof's underside lay 0.6 m down inside the upper rooms: it sits on the wall head.
- A roof end buried under a taller neighbour's roof (the chapel's sacristy, a rich house's wing) hung its strips and the
  ridge web down into the neighbour's upper rooms: they start at that neighbour's wall head.
- The arcade and the wrap veranda's posts stood in the kitchen wing: the arcade on the S free run only, a wrap side only where
  no cell stands before it; the decks no longer lie on one another.
- The annex kitchen, servants' quarters and boiling house were solid blocks: they are planned rooms with doors on the S face.
- The labour lines' bay doors opened 0.9 m up onto nothing: a front gallery (`v_front`), the ladder at its end.
