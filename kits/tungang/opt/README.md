# kits/tungang/opt: Opt-in Tungang (`tg`) loj fragments

Opt-in fragments defining `TG.tg` (the Rift Line tunnel-folk's carved loj set, `kits/tungang/PLAN.md` sections 3.1-3.2, from `claude/loj-twenny-059a5e`), kept in `opt/` so `kits/tungang/dist/` and `settlements/lightwall/dist/` stay byte-identical until the Tungang hold branch merges:

- `44-tg-kit.js`: `TG.tg.BOX`, `TG.tg.LAMP` (lamp code: red, green, amber, glow, hooded white, wax), `TG.tg.plan` void plans, `tgFront`, `tgFurn` (at 0.94 scale).
- `46-tg-homes.js`: `tg-cut`, `tg-set`, `tg-carriage-house`, `tg-last-stop`.
- `48-tg-civic.js`: `tg-loj-hall` (count wall, banner wall, Book lectern), `tg-signal-box`, `tg-doors`, `tg-night-mouth`.
- `56-tg-works.js`: `tg-dark-beds`, `tg-cistern`, `tg-bath`, `tg-fan-house`.
- `82-tg-host.js`: `TG.tg.draw`, `TG.tg.voids`, `TG.tg.carve` (for `KCAVERN`), `TG.tg.dims`, `TG.tg.proto`, `TG.tg.check`.

Fell-fires (the raider bands, `kits/tungang/PLAN-FELLBANDS.md`, 2026-12-14), drawn on the sheet:

- `51r-fg-ff-pieces.js`: ten `fg-ff-*` pieces (fire ring, cellar, sledges, pen, cairn post, gate, featherpost, wrestling ring, Deeds stones, trophies), seeds 9501-9510.
- `51s-fg-ff-camp.js`: `TG.fg.fellFireRecords` (a band's `KCAMP.fellBand` record laid out as pieces), `TG.fg.fellFireCheck`, `TG.fg.fellFire`.
- `89f-ff-rows.js`, `91f-ff-sheet.js`, `96f-ff-views.js`: the rows, the three fell-fires on the sheet (world 8530) with their checks, seven "Fell-fires" views. `91f` also has `window._ffExport()`, the fell-fires and legs as data for Godot (`../export_fellfires.py` writes `godot/data/fellgangs/fellfires.json`; `godot/fell_fires.tscn` draws it).

Used by `settlements/nulab` (Step N6: Loj Faiv at Station 5).
