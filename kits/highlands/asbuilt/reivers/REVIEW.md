# The Red-Chalk Reivers page, as built: review (2026-12-14)

`tools/asbuilt` (adapter `highlands-reivers`: the Xanadu base with `classify: 'generic'`, as the frontier page's) on
`kits/highlands/dist/highlands-reivers.html`: the shielings, bastles and half-peels the Reivers page draws (`RVMOD`,
PLAN-REIVERS.md R1-R4), on the sheet's rows and inside the holds and lie-ups (`RVHOLD`), and the rooms
`targets/reivers/94f-hlrv-furnish.js` furnishes (`KratorInteriors.sets.instantiate`, `furnishRoom`). A half-peel's storeys
are joined by its ladder: 94f lists each pair in `window.__ASB_STAIRS`, and the ladders are their own kit item,
`rv_box_ladder`, marked `probeSkip`. A shattered house has no rooms (`RVMOD.interior` gives null: burnt out); its shell is
watched by core/ruins instead. `FINDINGS.md` lists every finding; the sheets are not committed.

The run (SwiftShader, 63 s): 75 rooms in 36 houses, every room reached from 63 entrances. Gated counts (budget in
`tools/asbuilt/budgets.json`): every gated kind 0.

## What stays, and why

- **Unclaimed volume (1, not gated).** Beside a foothold half-peel in the hold: about 8 m² under a timber deck 3.9 m up,
  over the rammed gorge floor. A piece of the hold's camp gear stands there with a roof and no rooms planned.

Fixed on the way (the first run, 17 height findings): the half-peel's top storey now stops under its roof deck or
hoarding floor (0.2 m), the lean-to guardroom has a boarded ceiling at its wall head (the roof's wedge above is a loft),
and the ransom bastle's lantern hangs on a bracket over the undercroft door, lighting the yett, not inside the captives'
room. Before that, a shieling's inner doorway sat on the shared wall's line, 0.9 m from the first room's face: each room
now lists the doorway on its own face of the wall.
