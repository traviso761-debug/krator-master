# targets/guarded: the guarded ruins of Greater Xanadu

The page `dist/guarded.html`: the five small Ancient ruins of `openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md` (steps R3-R7), each
drawn from its `core/delve` record (`core/delve/sites/30-delve-xanadu.js`), one row a site, ruins only.

| File | Tag | What |
|---|---|---|
| `89z-rows.js` | `[data]` | the rows (one a site, 350 m apart) and the builders by row |
| `8gr0-guarded-draw.js` | `[draw]` | `grBuild`: registers a site (`KDELVE.register`, core/tags) then draws its cells, every link's opening, the hazards with a body, the guardians (`KratorMechs`, `KratorExtraplanar`), the portal and the finds; `KRUINS.watch` on each |
| `8gr2-guarded-dress.js` | `[draw]` | the dressing (2026-12-15): core/delve's `KDELVE.dress` records drawn as one catalog furniture batch a site (`KratorFurniture`, bundled by build.py `RUIN_FURN_TARGETS` with the staged `furniture/krator-master-furniture-ancient-ruins.js`), registered in core/tags first; a find a piece holds is not drawn again as a crate |
| `91z-views.js` | `[host]` | the presets |

## What the page simplifies (owed)

- Every room is laid at grade on the kit's flat ground. The site files' heights are the as-built levels (the Gun Prow's rooms 6 m
  down, the Stack's platform and sump 1.1 km down). Cells more than 40 m down are not drawn; their guardians and finds are counted in
  `GR.stat.deep`. The real levels come with the 1:1 ground (R8, Godot) and the interiors pass.
- Rooms are dressed (2026-12-15: consoles, racks, docks, benches, tanks, placards; the setpieces) from core/delve's records, but they
  are still not `kits/interiors` rooms: no `tools/asbuilt` pass (no planned interiors on this page, so no `ASBUILT_NIGHTLY` row).
- The ruins' forty pieces are STAGED in `kits/ancients/furniture/` (a new catalog culture file reaches about 700 pages): they move to
  `kits/catalog` at the next all-builds rebuild (TODO.md, "Ride along"), and come under `kits/catalog/verify.py --assert` there.
- The Begging Bowl's tear is drawn open, as it is on a Station pass; the record's state is shut and `KDELVE.portalState(alt)` opens it.
- Nowt's rooms are drawn behind its cliff face without the rock over them (a cut-away).
- The ground is the kit's flat plane: the prow's 3.5 km drop, the Stack's saddle and the Bowl's road are not modelled.

## Checks

`node core/delve/test-delve.js`, `node core/delve/test-delve-dress.js`, `node core/hazard/test-hazard-ancient.js`; `python3 verify.py dist/guarded.html --assert`.
