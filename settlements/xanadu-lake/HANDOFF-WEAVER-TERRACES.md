# Hand-off: Weaver's terraces and its fit to the open world (2026-12-09)

From Xanadu sphere 02 (Claude, branch `claude/xs02-settlements-8fe870`, unpushed) to Gemini. The owner wants two things carried on:
1. **Terrace the regular houses** on Weaver's steep flanks: each row standing on one continuous stepped retaining wall,
   not a separate stone wedge under every house.
2. **Keep refining Weaver's fit** to the drawn open world (`godot/xanadu_open.tscn -- --drawn --start=weaver`).

Read first: `CLAUDE.md` (repo rules), `settlements/xanadu-lake/README.md` (the bullets "Contour rows (layout.hug...)" and "The
mount"), `godot/CLAUDE.md`, `kits/xanadu/ATITLAN.md` (the Atitlan houses, their slope forms and their retaining walls).

## Where Weaver stands

Weaver (Thrais-Wibh, `XL.SPECS.weaver` in `targets/town/89zl-xl-specs.js`) is the one lake town fitted to the drawn world
(`frame.fit: "drawn"`); the other 20 still carry the sphere's (`xs01`) or the region's fit and are not mounted there.

Its layout, in order of the commits on this branch:
- **b4cf14209** `layout.hug`: the rows follow the canyon's contours (`xlDw`, `xlDwInv`, `xlRowZ`, `xlRowSl` in `89zp-xl-site.js`).
- **72b22a602** `hug.fill`: canyon lanes split the deep bands (`xlCanyonLanes`, `xlBandW` in `89zq-xl-plan.js`).
- **107382222** `layout.halfE`: the east edge trimmed to its houses.
- **f6accfbfe** `layout.omit`, `hug.skip`: regular blocks two rows deep (row 4, 208 m, left out from x -420 to 300).
- **2e479bd53** `hug.snapIn`, `layout.remnant`: the canyon's east side one packed block of Atitlan houses.
- **342686d62** the merge of `claude/atitlan-modhouse`: the Atitlan kit's new palette (pink and coral) in the lake towns.
- **this commit**: `xlTerraceLots` (`layout.terrace`) and the Godot podium that reads it. Started, not yet good (below).

Weaver now: 454 houses, every quarter within 15% of its share, 16% regular (the census floor is 15%, `XL.FIXED` 25% +- 10).
`test-xl-site` 181/0, `test-xl-towns` 458/0, `test-xl-life` 39/0, `godot/tests/xs_lake_towns_mount_test.gd` 19/0.

## The problem: the regular houses on the flanks

Atitlan houses (`xa_atl_*`) step down the slope in their own undercroft storeys and stand wall to wall. Regular Xanadu houses
(`xa_poor_*`, `xa_andean_poor`, `xa_mid_*`) have one flat floor, so on Weaver's flank each stands on its own podium
(`godot/xsphere/xs_lake_plinths.gd`: coursed stone, three strips stepping down the depth, battered faces), 4-12 m tall. Seen
from the street or the crest they read as a field of separate white wedges.

Measured (scratch scripts, node; see "How to measure"):
- 73 regular houses, all on slope. Their drop after the cut (`layout.cut {k:.7, max:5.5}`): median 4.3 m, p90 6.8 m.
- Their nearest neighbour is usually the house **behind** them (back to back across a merged block, 18-22 m away, turned by
  pi). Along their own row the next house is farther: the census caps how many regular houses stand, not the room.
- Packing them tighter does nothing (tried `XL.GAPS` for the regular kind: same census, same count).
- Moving regular blocks onto gentle ground only (`fixedGrade` 0.45 or lower) leaves 3% regular: under the census floor.

So the owner chose terraces: keep the regular houses where they are, give each row one wall.

## What is in place (this commit)

**Data** (`89zq-xl-plan.js`, `xlTerraceLots`, called after `xlCutLots` in `xlRun`; `XL_TOWN.terraces`):
regular houses on slope join a run when turned within `ry` of each other, their fronts (or backs) within `lat` m, and the gap
between their footprints at most `gap` m. Each house keeps its own floor; its podium is widened across half the gap to each
run neighbour: `P.pod = {w, du}` (podium width, and its centre's offset along the house's width), `P.terrace` the run's id.
Weaver's spec: `terrace:{gap:6,step:1.5}` (`step` is no longer read).

**Export** (`tools/export_godot_lake_towns.js`): a lot in a run carries `terrace`, `pw`, `pdu`. The page's u axis is Godot's
basis x after the half-turn, so `pdu` needs no sign change.

**Godot** (`godot/xsphere/xs_lake_plinths.gd`): a lot with `pw` gets a podium `pw` wide, offset `pdu` along its basis x, no pad
and no batter across its width (so neighbours abut); its ground sampled under the widened strip.

**Result:** too little. With `gap:6`, 35 of 73 join, in pairs, widened about 1 m: the RTX shots look unchanged. Wider joins:

| terrace option | in runs | runs (by size) | widened: median, max |
|---|---|---|---|
| gap 6 | 35 | 15 (mostly pairs) | ~1 m |
| gap 12 | 46 | 17 (2:10, 3:4, 4:1, 5:2) | 1.7 m, 11.2 m |
| gap 18 | 52 | 16 (up to 7) | 2.4 m, 15.0 m |
| gap 18, lat 5, ry 0.25 | 55 | 15 (up to 8) | 3.4 m, 15.0 m |

## Suggested next steps

1. **Join along the row, not to the nearest house.** Try `gap:18, lat:5, ry:.25` first and look at the GPU shots. The joins
   test fronts in line (`lat`) and turns within `ry`; a curving row needs a looser `ry`, a stair (houses stepping down the fall
   line, `dy` 3-7 m between neighbours) is joined already since floors are not compared.
2. **One wall face per run, not abutting boxes.** Abutting podiums of different heights leave each one's end face showing where
   its neighbour is lower: a stepped wall is right, but its top should read as a walkable terrace (a ledge in front of each
   house, `PAD`), and its front face one line. If boxes look wrong, draw a run as one strip along its houses' fronts (a polyline
   through their front corners, each segment down to the ground under it), the houses' own podiums kept only behind it.
3. **Back-to-back pairs** (two rows of a merged block, `layout.omit`) could share one terrace across the block: the uphill row's
   front and the downhill row's back. Not tried.
4. **The Atitlan kit's own retaining walls** (`xa_atl_wall~<len>m+<hgt>m+<fin>`, `kits/xanadu/ATITLAN.md` step 4, packed in
   `xanadu-atitlan.glb`) may be the right look for the terrace's face: one material with the Atitlan houses. Ask the Atitlan kit's
   session (`claude/atitlan-modhouse`) before changing the kit.
5. **The fit:** the census, the quarters and `XL.FIXED` must hold (`test-xl-towns`). Remaining look issues: the plinths under
   the regular houses (this hand-off); the white undercroft wedges on some Atitlan houses' flanks (the kit's, not the layout's);
   the other 20 towns are not refitted to the drawn world yet (Saffron next, `tools/fit_lake_town.py --ground drawn`).

## How to build, test and look (PowerShell; Godot 4.7.2)

```
python tools/build.py settlements/xanadu-lake
node settlements/xanadu-lake/tests/test-xl-site.js
node settlements/xanadu-lake/tests/test-xl-towns.js
node settlements/xanadu-lake/tests/test-xl-life.js
node settlements/xanadu-lake/tools/export_godot_lake_towns.js
python tools/port_baseline.py --update settlements/xanadu-lake/dist/xanadu-lake.html
& $godot --headless --path godot --script res://tests/xs_lake_towns_mount_test.gd
python tools/harness.py lock --lane rtx '--' $godot --path godot res://xanadu_open.tscn '--' --drawn --start=weaver "--shot-batch=<batch.json>"
```

- `$godot` is `C:\Users\travi\Downloads\Godot_v4.7.2-stable_win64_console.exe`. GPU runs only through `harness.py lock --lane rtx`,
  one at a time. Never judge looks from a `--headless` run: open every PNG.
- A shot batch is a JSON array of `{lake_town:"weaver", eye:[x,y,z], at:[x,y,z], hour, wait:90, out}`; the camera is in the town's
  Godot frame (the lots' x, z as in `towns.json`; the lake at y -520). Useful eyes: water `[40,-488,-380]`->`[40,-430,300]`,
  street `[-59,-484.5,140]`->`[120,-470,215]`, crest `[85,-318,430]`->`[40,-512,40]`, at hours 8, 14.5, 18.2.
- The Godot kit packs are git-ignored, in `godot/data/xanadu-lake/kits`. After a kit change re-export them:
  `python tools/kit_pack.py --export-glb xanadu-atitlan --out godot/data/xanadu-lake/kits`, and
  `python tools/kit_pack.py --export-glb xanadu --variants 4 --only <towns.json xanadu_keys, base keys before "~", comma list> --out godot/data/xanadu-lake/kits`
  (without `--only` the pack is 1 GB).
  Erehwon City also draws the Qiblai pack (its temple quarters) and the Scrap Xanadu pack (the Artificers' District):
  `python tools/kit_pack.py --export-glb qiblai --out godot/data/xanadu-lake/kits` and
  `python tools/kit_pack.py --export-glb xanadu-scrap --variants 3 --out godot/data/xanadu-lake/kits`.
- `godot/data/xanadu-lake/towns.json` and `ground/weaver.f32` are committed with each change; only Weaver's entry should move
  (compare the other towns before committing).
- Commit with `python tools/commit.py -F <message file>`; never commit `.uid` files; stop if C: has under 20 GB free.

## How to measure (node, from the repo root)

```js
const XLN = require(process.cwd() + '/settlements/xanadu-lake/tools/xl_node.js');
Object.assign(XL.SPECS.weaver.layout.terrace, {gap: 18, lat: 5, ry: .25});   // try options without editing the spec
const T = XLN.run('weaver');
const R = T.place.filter(p => p.kind === 'house' && !/^xa_atl/.test(p.key));  // the regular houses
// p.x, p.z, p.ry, p.w, p.d, p.o.y (floor), p.drop, p.pod, p.terrace; T.terraces; T.census
```
