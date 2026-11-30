# Forking a finished world into a sibling settlement (lessons from Girder)

Girder (four ruined 30-storey towers squatted by the Mav's Refuge culture) was built in one session by
forking the Mav's Refuge tree: ~2.7M tris, 59 draw calls, 7 invariants, four subagent leaves. What made
it fast, and what bit.

## Procedure
1. `cp -r` the finished world. Keep the engine fragments (head, palette, core, stage/sky, kit, texture,
   lights, terrain, camera, glow, daynight, probe, inspector, pathviz, start). Delete the leaves that are
   about the OLD place (architecture, levels, trails, special populations). Move the leaves worth
   adapting (trees, jungle, flyers, life) to `hold/` so the build runs without them.
2. Rewrite only the layout fragment and the structure (massing) fragment. **Keep the old contract names
   even when the thing shrank** — Girder's brook still answers to the `RIVER` API, roost decks are still
   `PLATS` with `platXZ`, lifts are still `LIFTS`. Every adapted leaf then needs edits only where the
   place truly differs.
3. Replace the invariants in verify with the new brief's sentences ("four towers in a perfect square",
   "bottom 6 / top 5 inhabited, thinning", "farms inside the palisade"). Get massing clean, THEN write
   the new API.md, THEN fan out.
4. Each adapting agent gets the old fragment as `ref/<name>.js` in its own copy, and one instruction
   that catches most breakage: *grep your file for any global not in API.md and remove the assumption*.
5. **Save every brief to disk** (`briefs/<agent>.md`). Agents can die on a rate limit before writing a
   byte (all four did, once); relaunching is then one command rather than re-composition.

## What bit
- **Preset views rot at every step of a fork.** They sat at the old ground datum (fix: define every
  view relative to a `VIEW_G` settlement datum); after merge one was inside a tower slab and one behind
  a shrub. Re-shoot ALL views after the merge, and publish viewpoints from the layout so the vegetation
  pass can keep them clear instead of hard-coding camera coordinates.
- **"Walk graph connected" is too weak an invariant.** Road nodes were 12 m apart with a 3.5 m merge
  radius, so crossing roads never joined; the graph was still connected *through a tower and its lift*,
  and a ground-floor farmer commuted for 23 minutes. Join crossings explicitly, and assert route sanity:
  no ground-to-ground path may use a lift/stair edge; path length ≤ ~1.6 × straight-line for sample pairs.
- **Terrain cell size vs feature size.** A 6.5 m brook on 6.7 m terrain cells is mush. Give small
  water its own fine strip mesh (bed + banks, outer edge laid on the coarse surface's interpolated
  height and colour so there is no seam) and press the coarse vertices down under it.
- **Planner geometry vs a leaf's feature at the same spot.** Planner road slabs dammed the brook where
  the forest pass built the footbridge. The leaf published the crossing (`JUNGLE_BROOK.bridge`); the
  planner skipped its slabs there. Anything two passes both touch needs one published owner.
- **Human-scale checks on defensive works.** Palisade stakes stood 2.9 m above the wall-walk: sentries
  could not see out. Parapets 1.2–1.6 m above any walkway people are meant to look over.
- **Scheduled life vs a fast demo clock.** With a 2-minute day a 4-minute commute cannot happen. The
  life pass needs three modes: walk for real when the clock is paused/slow; fade between schedule
  states when it is fast; and *re-place everyone from the schedule* on any clock jump (slider, --hour,
  test hook) with a share caught mid-trip.
- **Landing bays are not all equal.** Classify each roost by whether a legal approach exists (outer:
  straight in; slot: small species only; court-side behind a bridge: static residents) rather than
  letting the planner's bay list imply every bay has traffic. Prove it with a long `skip(sec)` audit
  that samples every flyer against every obstacle test (Girder: 198k samples, 0 hits).
- **Parallel headless runs starve each other** on SwiftShader; two all-view runs at once took longer
  than two in sequence.

## Keep a KNOWN_ISSUES.md beside build.py, and make build.py print it
Open issues live with the source, not in chat. Every build prints the list, so whoever next touches
the world (you, next month) is reminded before changing anything. Strike items as they are fixed.

## Vendored fragments between sibling kits (Highlands ← Ancients/Iziz)
- Record in a KNOWN_ISSUES line where every vendored fragment came from. Copies taken from one sibling drift from the canonical kit, so re-vendor verbatim from the canonical source after merging main, never piecemeal.
- Before copying, list the column-0 declarations (`function x`, `const X`, `kdef('name'`) in the new versions and grep the target for each outside the vendored files. A new global in the canonical kit can collide with one the target defined itself.
- Grep the new versions for globals they now depend on (`biomeN`, `BIOME`, `setNight`). A function that moved between files upstream may no longer be in the set you copy.
- Build both targets and run `--assert` before calling it reconciled. Then close the KNOWN_ISSUES line with what was copied and what it brought.
- Run `--vendor-check` on every merge from main, not only when you touch a vendored file. Dalab's labels fragment showed DRIFT for several rounds while an upstream fix for misaddressed atlas cells sat in `../iziz/src`; the symptom (a cream bar in overview shots) was logged as a mystery until the re-vendor removed it.

## Sharing instead of forking (lessons from Mungo, Oct 2026)
Mungo (a reed village on a salt lake joined to an Eastern Abyssal town) runs on the Locus engine without a copy of it.
- **Read the parent's `src/` by name.** `build.py` collects the parent's fragments, lets a file of the same name in the
  child's `src/` override one, and leaves out a `SKIP` set (the parent's own world: its life layer, its crossings).
  A fix to the parent reaches the child on its next build; `--list` prints where every fragment came from.
- **A second engine in the same page:** wrap the whole kit (its core, materials, builders and a small glue file whose
  last statement is `return {build, setNight, ...}`) in ONE function, `REEDKIT_MAKE(host)`, in its own `<script>`
  before the strict `BUILD()`. No global meets another; the kit's registry and builders run unchanged. Hand it what it
  needs (`onerror`, a water level, the inspector's register, the night-light hook) through `host`.
- **Data as a virtual fragment:** `world/*.json` (roles, events, factions) is inlined by `build.py` as one generated
  fragment, so the page stays one file and the data stays hand-editable.
- **A parent's fragment you override silently forks.** Keep overrides few and say in `KNOWN_ISSUES.md` why each exists;
  when the parent moves to a shared core module, move the child in the same change.


## Reading another build's fragments in place, with a shim (the isle demo's site planner, Oct 2026)

When another session owns a build (Voth's site editor) and you need its tool on your own ground:

- **Read its files by path in your `build.py`; never copy or edit them.** Swap its page shell's words with exact
  find-and-replace pairs that must each match once (the build fails loudly when the shell changes).
- **A shim object stands in for what the fragments ask of their home** (`VOTH.terrainH`, `SEA`, `groundTone`, the
  canton lists as empty arrays, primitive collectors), and a later fragment overrides only what is the home's own
  (save route, draft key, views, the home's words in hints).
- **Record the hashes of the files read** (line ends normalised) and have the build print which changed; re-check, then
  accept, or vendor the file and track its drift. The first merge after this caught two changes at once, one of them
  harmless (a walk-mode near plane).
- **Leave out what you cannot satisfy and stub its interface** (the canton plan: `relayCauseways` returns the lines with
  no canton ends).
- **When a mid-merge regeneration rewrites every build's tables**, restore every file outside your builds whose working
  copy differs from the staged one (status `MM`, not only ` M`).
