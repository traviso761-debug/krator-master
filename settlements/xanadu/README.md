# Xanadu building kit

The architecture of the remote southern Sultanate of Xanadu: a rich valley like Shangri-La, its houses stepping up
the hillsides. The general forms and massing are **Tibetan** — battered whitewashed masses, flat roofs with
parapets, the maroon twig band, black trapezoid windows under corbelled lintels, gilded roof pavilions — with
detailing from **India** (jharokha bay windows on carved brackets, jali screens, chhatri hoods), **Turkey**
(painted ornament, the cumba — an upper storey overhanging the street on raked struts) and **Persia** (pointed
arches and iwans, tile mosaics, bulbous turquoise domes, the baths and the chahar bagh gardens). Gold is on
everything wealthy, religious or civic: the valley's mines pay for it.

**The kit's files are `kits/xanadu/src` since 2026-11-03** (`kits/xanadu/README.md`; MODULARITY-PLAN.md step 4), with
`kit_bundle.py`. This folder is the page that shows them (the `xanadu` target, the kit's sheet) and the city of Erewhon;
its build reads the kit in place, so everything below holds.

Built on the Ancients kit fragment contract and the Iziz Vernacular helpers (vendored through `../highlands`), so
the kit drops into a settlement target the same way the Highlands and Iziz sets do.

```
python build.py                                              # dist/xanadu.html
PW_CHROME=/path/to/chrome python verify.py dist/xanadu.html --assert --views "Overview,Sacred" --out shots
python jscheck.py .syntax-xanadu.js                         # parse check when node is missing
```

* `DESIGN.md` — the brief: the vocabulary, the slope rule, tags, the building list.
* `API.md` — the contract: registry, palette, kit items, helpers, rules for package work.
* `NOTES.md` — round by round. `KNOWN_ISSUES.md` — what is open.

**Adding a fragment to a kit that `--kit` worlds take whole** (the 2026-12-07 integration round, fixed in 68e0c3da3). Every
`--kit` world that takes `kits/xanadu/src` or `kits/qiblai/src` whole gets the new file:
- a heavy fragment goes to the targets that want it by a per-target list (`SHRINE_TARGETS`: the prismatic shrines' 77a, 823 KB of
  packed statues, and 77b put seven pages over the 16 MB cap until only the kit sheet and Erewhon took them);
- a new generative fragment is listed in this `build.py`'s `DETERMINISTIC`, not only in a kit.json (Qiblai's 89q6a/89q6b were
  refused by the build rules in every `--kit` world);
- the default build (`python build.py`) makes four pages (erewhon, xanadu, scrap, modular): `tools/reach.py <file>` lists every
  command a kit file reaches (`kits/xanadu/extra/88r`: six).

## Scrap Xanadu (the `scrap` target)

`python3 build.py --target scrap` writes `dist/xanadu-scrap.html`, the sheet of Scrap Xanadu (`kits/xanadu/PLAN-SCRAP.md`):
the kit's foundation and the opt-in scrap package only (`TARGET_KIT`), every def at its three variants, and its pools on
core/water through the kit page's `90-xa-still.js`, read in place.

```
python3 verify.py dist/xanadu-scrap.html --assert --views "Overview,Scrap: civic,Terminus Serai — eye level" --out shots/scrap
```

## Erewhon, Pearl of Xanadu (round 9)

The city: `python3 build.py --target erewhon` → `dist/erewhon.html`. Its terrain is Travis's MS-paint map run through
`tools/erewhon-map.py` (see NOTES round 9); the districts, walls, gates, streets and every building are laid out in
`targets/erewhon/`. The Vale of Xanadu biome is vendored (`src/86-bio-*`) from `../../biomes/xanadu/` and plants the
gardens of the kit page too. The city's budget is 25 M triangles; buildings bake per 480 m chunk and the chunks are
culled by range and view each frame (the runtime LOD), the biome's own chunk LOD beside them.

**Its place in the open world** (the owner, 2026-11-11, after scale-model edit 5.1-512 moved Erehwon onto its caldera
lake's south shore): the page faces as the world does, with the lake north. It stands with its centre on Erehwon's pin,
841,1507.9 since 2026-11-23 (805,1516 till the vale ring moved the lake; re-seated on the 11-23 re-run's dry shore),
unturned, and its lake is the world's -520 m (`ER_WORLD`, `targets/erewhon/84-er-geo.js`). Its island (`ISLAND_C`) is
the scale model's landform `lf_pleasure_dome_isle`, which `openworld/xanadu-oidong-highrift` stamps at 1:1.
`verify.py --assert` checks that the two stand within 10 m. Its negative turns the page a quarter turn, which puts the
island 870 m off. The world's own ground there holds none of the page's relief (`openworld/xanadu-oidong-highrift/KNOWN_ISSUES.md`).
Moving the island or turning the page means moving the record too.

```
python3 tools/erewhon-map.py <map.png> [--preview out.png]     # regenerate targets/erewhon/83-er-data.js
python3 verify.py dist/erewhon.html --assert --views "Overview,The palace precinct" --out shots/er   # ~2 min a shot in SwiftShader
```

## Doors and glass (core/door)

The kit's doors are real leaves and its windows real glass (`kits/xanadu/README.md`, "Doors and glass"): the build reads
core/door's `10`, `20` and `90` and the Vernacular's `69e5-iziz-openings.js` in place (`DOOR_FILES`), `src/90-xa-doors.js` hands
each bake's leaves to `KDOORHOST` (Erewhon bakes chunk by chunk: `90b-er-build.js` calls `xaDoorsBind()` after each) with the
frame tick, and `99-start.js` gives E and its tip. Every door is locked (the kit's bodies are solid; the pages have no core/walk
and no interiors). `window._doors` counts the doors, the panes and the `vDarkB` left (wells, a shaft, ovens and kilns).

## Level of detail (core/lod)

The page takes the shared LOD from `core/lod/` (read `core/lod/README.md`): `build.py` adds `09-lod.js` and
`97-lod-auto.js` to the fragment list, and 97 applies it to the finished scene. Big merged meshes are cut into chunks
that switch to clustered proxies with distance and are drawn combined (one draw per level in view); instanced sets keep
one draw call, drop their smallest instances by screen size and switch detailed shapes to a simplified version far off.
The originals stay the raycast targets, so the inspector and `_api` see full detail (checked: the inspector names the
same thing at nine screen points per view with LOD on and off). The panel (`l`, `measure`) reads draw calls and
triangles; `LOD.enabled=false` or `?lod=0` puts back the exact scene. `verify.py --assert` passes with LOD on.

The Erewhon target takes it as the kit sheet does; nothing in the Erewhon placement code changed.

Measured 2026-10-01, 1000x640, SwiftShader (`LOD.flush()` then `LOD.measure()`: one render of the main scene, so
calls and triangles as three.js counts them; sky passes not included):

| View | LOD off: calls / triangles | LOD on: calls / triangles |
|---|---|---|
| xanadu: first preset (opening) | 173 / 5.30 M | 86 / 787k |
| xanadu: second preset | 180 / 5.41 M | 140 / 1.12 M |
| xanadu: third preset | 175 / 5.40 M | 113 / 1.22 M |
| erewhon: opening | 1186 / 11.18 M | 880 / 4.95 M |
| erewhon: Overview | 1089 / 10.86 M | 646 / 2.47 M |
| erewhon: Main market, the square | 1100 / 10.57 M | 744 / 5.01 M |
