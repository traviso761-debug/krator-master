# Star Arcology (`kits/star-arcology`)

An Ancient arcology of terraced, layered star-plan halls in a twelve-point star fort: the Grand Star (five tiers of folded
faceted roofs, 200 m to its spire), three chevron spines of five stars each, four satellite stars, sixteen garden kiosks,
the Star Gate with its wing stars, and a processional of reflecting pools. Dark Ancient metal, gold string courses and
ridges, cyan gem diamonds on every facet. `PLAN.md` is the design and the core adoption.

## Build, test, verify

```bash
python3 tools/build.py kits/star-arcology
node kits/star-arcology/tests/test-star-arcology.js
python3 kits/star-arcology/verify.py kits/star-arcology/dist/star-arcology.html --assert --all-views
```

After changing `materials.json`: `python3 tools/textures/pack.py kits/star-arcology` (commit `tex/`).

## Fragments

| Fragment | Tag | What |
|---|---|---|
| `40-sa-geom.js` | `[G data]` | star outlines, point-in-polygon, areas, nesting, ear clipping, the gate's notched gable |
| `41-sa-plan.js` | `[G data]` | `SA.plan({seed, edits})`: every star, plinth, the fort, gate, portal, stairs, pools, lamps, beds, decks; ground and water heights; slots and portals |
| `43-sa-audit.js` | `[G data]` | `SA.audit(plan)` |
| `45-host-stage.js` | `[web]` | renderer, lights, `BIO.init` |
| `50-sa-kit.js` | `[draw]` | materials (library families) and the merged-bucket builder |
| `52-sa-star.js` | `[draw]` | `SA.drawStar`, `SA.drawGate`, `SA.drawTurret`; `SA.wallWithDoors`, `SA.doorsOn`, `SA.span`: a wall cut for doorways (jambs, lintel, a leaf), which `SA.drawStar(st, B, seed, doors)` uses on a star's ground tier when a host gives it doors (the Forbidden City does; this page gives none and is unchanged) |
| `55-sa-site.js` | `[draw]` | the ground, terraces, paved ways, parapet, stairs, pools' copings, lamps, beds, the gardens' trees, the walk records |
| `70-sa-stage.js` | `[web]` | registers every star in core/tags, then draws |
| `89-host-sky.js`, `89w-host-water.js` | `[G native]`, `[draw]` | the sky; the pools on core/water |
| `99-host-take.js` | `[web]` | views, inspector, `hostChecks` / `hostNegatives`, `KHOST.take` |

## For a host settlement

- `SA.plan({seed})` is a pure function of its seed and edits; ids are stable (`sa.grand`, `sa.spine.e.2`, `sa.sat.ne`, `sa.kiosk.7`, `sa.gate`, ...).
- `SA.settlementSlots(plan)`: about 970 households (3,000 people) and jobs by use, for `core/simulation`.
- `SA.portals(plan)`: the gate (road), three posterns (paths) and the Grand Star's door.
- `SA.recordAt(plan, x, z)`: which star and tier stands at a point (the inspector uses it).
