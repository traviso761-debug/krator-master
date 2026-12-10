# kits/north-basin

The north basin's shared kit (2026-12-10; `kits/dilihan/PLAN-FRONTIER.md` sections 4 and 5): what every frontier kit of the
basin north of the Republic shares. The Dilihan/Jimjam frontier (`kits/dilihan`, `build.py --frontier`) and the highlander
frontier (`kits/highlands`, `PLAN-FRONTIER.md` there) read it in place. It has no page of its own.

| File | What | Tag |
|---|---|---|
| `materials.json` | the basin's material table: adobe, brick, clinker, plaster, reed, poplar, salvage, tarp, dung, basalt, rammed, turf, wattle, felt, salt; `diatomite` and `turfWall` optional until their sets are made | data |
| `tex/` | the packed sets (`python3 tools/textures/pack.py kits/north-basin`; Git LFS) | data |
| `src/40-nb-hulk-record.js` | `NBHULK`: the shared hulk parts as records and plain primitives | `[G data]` |

## The hulk parts (`NBHULK`)

Every hull is steel (the owner, 2026-12-09): the stranded lake boats of `biomes/dambasins` (trawler, tug, barge), cut up by
the boat-breakers. `NBHULK.PARTS[key]` is a part's record (slot, tris, name); `NBHULK.part(key, {at:{x,y,z,ry}, w, h, d})`
gives it as primitives:

```js
{k:'box'|'cyl'|'vault'|'dome'|'jali'|'hip'|'windCatcher', m:family, x, y, z, w, h, d, ry, rx?, c?, leaf?}
```

`x, y, z` the base centre (y the bottom) in metres, `w, h, d` the extents before the turn, `ry` then `rx` the turn, `m` a
family of `materials.json` or a host colour key (dark, glass, brass, orange, terracotta, ochre, timber, vine), `c` a tint,
`leaf` a door's leaf (a host with core/door draws it as a door). A kit's host turns them into meshes (the Dilihan frontier:
`kits/dilihan/extra/88u`); a Godot importer can read the same list. `NBHULK.P` builds them, `NBHULK.tris` and
`NBHULK.bounds` measure them, `NBHULK.valid` checks one.

Parts: `hullSection` (a stand-in block until step D2 draws the wrecks' own hull), `wheelhouse`, `plateLean`, `plateLeaf`,
`plateShutter`, `plateFence`, `platePalisade`, `porthole`, `hatch`, `funnelChimney`, `boilerStove`, `gangway`, `crowsNest`.

## Rules

- Change a family's set or scale here, then rebuild every page that binds it (`tools/reach.py kits/north-basin/materials.json`).
- A part's primitives come only from `NBHULK.P`, and draw only through `core/rand` (`KRAND`), order-free.
- The diatomite and sod-block sets are owed (`core/materials/PROMPTS-NEEDED.md` sections 98 and 99, made with Meshy where the
  connector is): until then nothing draws those two families.
