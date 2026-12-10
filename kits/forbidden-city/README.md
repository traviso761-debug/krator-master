# The Forbidden City of Fulcrum (`kits/forbidden-city`)

The True Heirs' walled court city at the centre of the Eternian capital, at the foot of the Sanctum: a fork of the Star
Arcology (`kits/star-arcology`, read in place). The Sanctum's six faces, drawn outward, close into a six-pointed star.
Each point is a great hexagonal court on a gate axis, for one function of the State or of the Heirs; each valley stands
under one of the Six Ministries and holds its two bureau yards; six islands of the Heirs stand in the Mirror Moat. Fifty-one
six-pointed star halls in five strata of building, a thousand years, in a style midway between the Star Arcology's dark
hull and the Sanctum's white and bronze. The heads and statues are the Eternian kit's cast work (MakeHuman heads,
deco-robed statues); every storey of every star and range is rooms (2,830 on five storeys, 88 stairs, a doorway cut in
the shell for each way out), furnished from the Eternian catalogue and shown roofs off, a storey at a time (the Interiors
control, key I; Storey, key U), the furniture by distance (`FC.LOD`); the Sanctum at the centre is drawn in its star
form. The as-built tool's findings and what was done about them are `asbuilt/REVIEW.md`.

**This is a scope with a first drawn pass.** `PLAN.md` is the scope: what is canon and what is proposed, the core
adoption, the programme, the strata, the style, the props, the sizing, and the open forks for the owner. `AREAS.md` has
the numbers. `floors/forbidden-city-functions.png` and `floors/forbidden-city-strata.png` are the sheets.

## Build, test, verify

```bash
python3 tools/build.py kits/forbidden-city
```

```bash
node kits/forbidden-city/tests/test-forbidden-city.js
```

```bash
python3 kits/forbidden-city/verify.py kits/forbidden-city/dist/forbidden-city.html --assert --all-views
```

```bash
python3 kits/forbidden-city/fc_blueprint.py
```

The last writes the two sheets and `AREAS.md` from the plan (it needs node). After changing `materials.json`:
`python3 tools/textures/pack.py kits/forbidden-city` (commit `tex/`).

## Fragments

| Fragment | Tag | What |
|---|---|---|
| `42-fc-style.js` | `[G data]` | the five strata (`FC.ERAS`), the two source palettes and their mix (`FC.palette(t)`, `FC.midway`), the seven drawn styles |
| `42b-fc-plan.js` | `[G data]` | `FC.plan({seed, edits})`: the hexagram, courts, yards, barbicans, stars, ranges, gates, walls, towers, bridges, islands, heads, trees, lamps, terraces, stairs, floors, waters, the access graph; `FC.PROGRAMME`, `FC.BUREAUS`, `FC.ISLANDS`, `FC.FUNCTIONS`; ground and water heights; `FC.portals` |
| `42c-fc-rooms.js` | `[G data]` | `FC.rooms(plan)`: every storey's rooms as `kits/interiors` `ROOM` records (chamber, aisles and points of a star's tier; a room to a bay of a range, a gallery on its upper storeys; stairs as fixtures with `links`; a roof space over each); `FC.openings` (the doorways the shells are cut for); `FC.PROGRAMS`, `FC.HALL`, `FC.auditRooms` |
| `43-fc-audit.js` | `[G data]` | `FC.sizing`, `FC.reach`, `FC.housed`, `FC.audit` (the statues too) |
| `45-host-stage.js` | `[web]` | renderer, lights, `BIO.init` |
| `51-fc-kit.js` | `[draw]` | materials: library families tinted per stratum (`FC.mat`), `FC.finish` (a style resolves the Star Arcology's bucket names), `FC.xf` |
| `53-fc-parts.js` | `[draw]` | ranges, walls, towers, lamps, masts, scaffolds, bridges, the Clock, the Sanctum's stand-in (the star, from `SANCTUM.plan`'s records) |
| `54-fc-cast.js` | `[draw]` | `FC.drawHead`, `FC.drawStatue`: the Eternian kit's cast heads and statues into the builder's buckets |
| `55-fc-site.js` | `[draw]` | the plain, floors, moats' banks, islands, terraces, the court trees, the walk records |
| `57-fc-interiors.js` | `[draw]` | `FC.initInteriors`, `FC.furnish(room)`, `FC.drawInteriors(court)`, `FC.setInteriors(on, court, storey)`: the rooms on `kits/interiors`, `core/furnish` and the catalogue, drawn whole and cut at a storey; `FC.LOD` / `FC.interiorsLod` (furniture in 36 m cells, by distance); `FC.asbuilt*` (what `tools/asbuilt/adapters/forbidden-city.js` reads) |
| `70-fc-stage.js` | `[web]` | registers everything in core/tags, then draws one merged builder per style |
| `89-host-sky.js`, `89w-host-water.js` | `[G native]`, `[draw]` | the sky at Fulcrum's pin; the two moats on core/water |
| `99-host-take.js` | `[web]` | seventeen views (six roofs off), the Interiors and Storey controls, inspector, `hostChecks` / `hostNegatives`, `KHOST.take` |

Read in place, before these: `kits/star-arcology/src/40-sa-geom.js`, `41-sa-plan.js`, `50-sa-kit.js`, `52-sa-star.js`;
`kits/ancients/targets/sanctum/8ar0-sanctum-plan.js`; the Eternian statuary (`kits/eternian/src/42-et-head.js`, `42b-et-head-cast.js`, `43b-et-statue-cast.js`); `core/furnish`; the Northwestern Lowlands flora (`biomes/nwlowlands`). The page also bundles `kits/interiors` and the catalogue's `eternian`, `generic` and `generic-goods` furniture (a checkout with LFS pointers runs `python3 tools/lfs_needs.py kits/forbidden-city --pull` first). A change to
any of them reaches this page: `python3 tools/reach.py <file>`.

## For a host settlement

- `FC.plan({seed})` is a pure function of its seed and edits; ids are stable (`fc.s.hall`, `fc.nw.bureau.justice`, `fc.ne.gate`, `fc.island.names`, ...).
- `FC.sizing(plan)`: floor, people by day and residents, by use, stratum and court, for `core/simulation`.
- `FC.portals(plan)`: six ramp feet outside the outer moat, each with a direction, a width and its traffic (the north one is out only).
- `FC.reach(plan, 'all' | 'heirs')`: how many gates deep each place is, and what a subject cannot reach.
- `FC.recordAt(plan, x, z)`: what stands at a point (the inspector uses it).
- `FC.rooms(plan)`: every storey's rooms as `ROOM` records for the host's own furnisher (`level`, `tier`, `fixtures`, `links`; `roof: true` a roof space), and `FC.openings(plan, rooms)` the doorways a shell must be cut for; `FC.PROGRAMS` are the four room kinds it must register (`IX.PROGRAMS`, `IX.KIND_ALIAS`), as `FC.initInteriors` does.
- `plan.heads`, `plan.statues`: records with a rank's metal, closed eyes, and for a statue its pose, sex and seed (`etHeadGeo`, `etFigureGeo` draw them).
