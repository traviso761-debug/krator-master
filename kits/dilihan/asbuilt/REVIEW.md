# Dilihan frontier homesteads, as built: review (2026-12-10)

`tools/asbuilt` (adapter `dilihan-frontier`) on `kits/dilihan/dist/dilihan-frontier.html` (`python3 tools/build.py kits/dilihan
--frontier`). The 46 houses, towers and civic buildings of the sheet are hollow (`DLFPLAN.plan(H, {hollow})`, 88t): each cell
four walls cut at its doors and windows, each hull's plating cut at its door with a board floor and ceiling in the hold; the
storeys, stairs and ladders drawn by the Vernacular's `vnIxStructure` (69e) and the rooms furnished by `95i`. Boatmurder's and
the wreck camps' houses are still solid (their rooms are records), so they make no unit.

The run (SwiftShader, no GPU lane): 125 rooms, about 400 pieces, 49 s. Budget accepted in `tools/asbuilt/budgets.json`
(gated counts may only fall).

| kind | count | what it is | |
|---|---|---|---|
| door: into a wall | 14 | the hulls' doors (8): the door part's straps and the steps stand in the ray's path a metre out, where the plating is (the hull's room is inset from the plating); five brick and adobe ones on cells: a neighbour's wall or a yard wall 0.45 m out | to fix: the hull's door parts drawn open, and the yard kept clear of the doors |
| reach | 14 | the rooms behind those doors | follows the doors |
| unclaimed | 24 | the front sails (orange) over the yard, the ends of the hulls past the hold's room, a tiled porch | not gated; the sails are porches, the hull ends could take a store each |
| door: onto unclaimed | 8 | a way out under a sail or a porch roof | not gated, follows the above |
| height: shell inside | 5 | the ladders' rungs (vWood) in the towers | not gated |

Fixed on the way (this run's first pass had 63 doors and 174 height findings): the ochre and gypsum bands were solid slabs
through the rooms (now rings outside the walls, above the doors), the curtain hung across the doorway (now tied aside), the
barring beam across the door (now stood by it), the vaults had no ceiling seen from inside (a plastered ceiling at the
spring), the rooms' tops sat 0.3 m over the walls (the record's ground storey now starts on the plinth), and the civic
buildings shared one interior key (each building now has its own, `DLFMOD.interior`).
