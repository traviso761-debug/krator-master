# Lifting Xanadu into a world region: what Stage 8 found (for the Gemini session, 2026-12-02)

From Integration 2 (Stage 8, the all-builds rebuild, on `claude/stage8`, tip 3d8dfb760, not pushed). Every fact below was
read off the Stage 8 tree. Paths are repo-relative.

## 0. First: which code base

The Xanadu family moved a lot after `origin/main`: **175 non-merge commits** on `claude/stage8` touch `settlements/xanadu`,
`kits/xanadu` or the three Xanadu regions and are not on `origin/main`. If you work on the old code base, expect to
re-find bugs Stage 8 has already fixed (section 4). Take `claude/stage8`, or `claude/integration-4` (the line Stage 8 merges
from), as the base if you can. If you can't, cherry-pick the section 4 commits that touch what you change.

## 1. Xanadu's page is a host: 18 builds are built on it

`settlements/xanadu/build.py --kit <folder>` builds a folder's `kit.json` and `targets/` on Xanadu's page, with no copy of
the page (`build.py` lines 174-200). Each of these folders' `build.py` calls it with `subprocess.call([... 'settlements',
'xanadu', 'build.py'), '--kit', HERE] ...)`:

azure-dream, beacon, blakhed, flashing-eye, gihon, kirstabal, lightwall, marches, nulab, opal-ford, pher, qiblai,
strongwall, tempest, thalaba, viridian, xanadu-lake, xanadu-works (all under `settlements/`).

So **a change to `settlements/xanadu/build.py` or its `src/` rebuilds 18 more builds' pages.** Before you edit, run
`python tools/reach.py <file>`, and rebuild and verify what it lists. Without `--kit`, Xanadu's own pages must come out
byte-identical: the build promises this at line 184, and `tools/port_baseline.py` proves it.

kit.json keys the host reads:
- `targets`, `ext`, `scoped` (closures that skip the shared-scope rules)
- `interiors`, `furniture`, `furnitureTex`, `interiorSets`
- `pack` (a kit's own library families, packed into its `tex/`)

## 2. What the open-world regions read from Xanadu today

`openworld/xanadu-lake-shore` and `openworld/xanadu-north-shore` (`build.py` lines 38-160) read these in place:
- **The Xanadu building kit as `XAK`** (`kits/xanadu/kit_bundle.py`, the `xak_bundle()` call).
- **The kit's library pack, which still comes from `settlements/xanadu`** (`XA = settlements/xanadu`; only the families the
  village buildings draw, the same `XA_FAMS` list as `settlements/longsong/build.py`).
- **`openworld/xanadu-oidong-highrift/src/43` and `49`**: the 'xanadu' overlay's greening and the kit's pass table.
- **`settlements/isle-demo/src/58-isle-protos.js`**: the kit-piece flattener.
- **`openworld/towns`**: the lake towns' ground (`core/world/bake_towns.py`).
- **core/camp and the Tents kit** for the pitched camps.

Stage 8's dependency check (`tools/dep_graph.py`) lists all of these as owed settlement-to-settlement edges (allow-listed in
`tools/dep_allowlist.json`; `MODULARITY-PLAN.md`, "Edges found at Stage 8"). The rule is that builds read downward only:
settlements, then kits and biomes, then `core/`. **A region lift is the moment to fix them, not add to them:**
- Move the library pack's families into `kits/xanadu` (its own `materials.json` and `tex/`), and read the pack from there.
- Make Xanadu's `--kit` host engine a kit or `core/` module, not a settlement's `build.py`. That one move clears about 20 of
  the 64 edges.
- Take the overlay's pass table from `core/world` or `kits/xanadu`, not from another region's `src/`.
- When you remove an edge, delete its line from `tools/dep_allowlist.json`. A new edge fails `test_all`.

The backwards edges run the other way: `kits/ancients` reads Xanadu through `kits/xanadu/kit_bundle.py` for Strongbow's
town (`kits/ancients/build.py` lines 136-185). If you change the bundle's API, rebuild the Ancients kit's targets too.

## 3. Bugs found and NOT fixed (yours to take)

1. **xanadu-oidong-highrift: "shvo49k0y2/way/expedition: no route".** The site-plan bake has printed this on every run since
   before Stage 8's round 5. Nothing checks it or fails on it, so an expedition way gets no route. Find the site `shvo49k0y2`
   in `openworld/SITES.json` / the region's plan and see why `core/world`'s router finds no path. Then make
   `bake_sites.py --check` fail on "no route".
2. **cut_site.py drops `relief.micro` and `relief.world_tiles` from `region.json` on every re-cut.** Each re-cut must write
   them back. Otherwise the region silently loses its micro relief and its world-tile stream bake. The fix is to carry the
   existing `relief` keys over in `tools/scale-model/cut_site.py`. Stage 8's workaround after every re-cut:
   1. Write back `relief.micro` 2 and `world_tiles` true.
   2. Run `bake_streams --world-tiles`, then `--check`.
   3. Run `bake_sites`, then `--check`, then `--resources`.
3. **Azure Dream's `floors/` sheets** (`export_records.py`, `azure_blueprint.py`) are still drawn on the 11-16 cut, after the
   isle move onto the current one (e313621d4).
4. **Lāiṭwāl, the Hall of the Tally-Marks, is drawn lower than its floor** (`openworld/xanadu-oidong-highrift/KNOWN_ISSUES.md`,
   a64a5fb97).
5. **The hamlet wood words.** `node core/hamlet/test-hamlet.js` fails on about 40 `harvest.wood` phrases from the biome
   expansion (kindling, seasoning, chinking, soda-ash, ...). It is parked in `TODO.md` ("Ride along with the next all-builds
   rebuild") because the fix reaches 609 pages. A region that takes `core/hamlet` will see this test red; it is not yours.

## 4. Fixed in Stage 8 (re-fix only if your base lacks the commit)

| Commit | What |
|---|---|
| 0ecf67011 | A site takes in the streams through its core (walled channels, culverts, a footbridge: `KSITES.coreOf` / `channelAt` in `core/world` 48s and 88s). The site check fails a stream the design hasn't taken in. Don't steer the tracer off sites |
| 537ad86bb | `core/world` 41: no older terraces in a relief region. This was the vertical step round every lake. Lightwall's ground bake is at 8 m |
| 644aaff01 | Lāiṭwāl's roads join a 1300 m ring, not 900 (owner) |
| de3a8c7ca, 02254fe36, 7f0e5b13f | Lake towns moved apart and along the shore: Phish-Markit 2.6 km east of Sitaq, Plēzhar-Dōm to the east end, Milk-Pāradāis, Hani-Dyū and Wēning-Mūn onto gentle foreshore (owner) |
| a6278f1c6 | `kits/xanadu`: the city gate's rear guard stair is a switchback on its lot (owner) |
| 7feb31374 | `core/world` 42k: in a hall, the walker stands on the floor KCAVERN draws |
| e51f091f4, 96c8d385f | A small stream leaves a named river's bed alone; overlapping towns; a tarn judged at its drawn basin |
| c5d6f9e20 | A kept link holds its ruling grade across its hops' joins |
| dff47b9d8 | Water masks drawn without the roads; the sites check reads records to their rounding |
| 12b457af7, 6410b6ef5 | Scale model edits 45 and 45b: the Rim Post volcano restored. North-shore and oidong-highrift re-cut; Beacon and Lightwall rebuilt |
| 7ebd1e859 | xanadu-oidong-highrift's rasters sit beside the page, not inside it (16.75 MB -> 11.14 MB: under the page cap) |
| c44dfe90d | `VENDOR.json` and Xanadu's build manifests written with LF on every machine |
| 6925ace42, af790177d | Per-page texture packs for the Xanadu family. `matlib_pack` now refuses a page with no row in its `page-packs.json` whose shared sidecar is cut. After adding a page, run `python tools/textures/page_pack.py record-drawn <page>` |
| b55fe5f37 | Xanadu's Iziz Vernacular helpers re-vendored from `kits/iziz-vernacular` |

## 5. Practical notes

- **Build with `python tools/build.py <build>`,** not a plain `build.py`. Stage 8 switched the `recorded` check on for every
  build (`tools/checks_optin.json` is `"*"` everywhere), so `tools/check_port.py` refuses a plain run.
- **The GPU verify now runs four more universal asserts on every page:** `samplers` (fails at 16), `drawn-ground` (the eye
  measured against the drawn ground), `water-mouths` and `leaf-stems`. A region page with many ground layers can hit 16
  samplers: the oidong-highrift route showed 14. `KRATOR_GL=gpu` is required on a lane.
- **`gen/` intermediates** (such as `settlements/pher/gen/69p-kcity-bundle.js`) are git-ignored. `tools/dep_graph.py` and
  `--list-sources` failed on them before Stage 8, and cloud-lane verifies print "STALE PASS" for pages that use them (not a
  real staleness). Build a town before baking its towns (`core/world/bake_towns.py pher --check` needs
  `settlements/pher/gen/89zf-ph-far.js`).
- **Two sessions re-baking one region collide.** Check `git log -3 -- openworld/<region>` and `git status` before a bake.
- **Use relative paths only inside your own worktree.** Two agents wrote into another checkout through a bare relative path.
