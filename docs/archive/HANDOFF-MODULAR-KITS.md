# Hand-off: modular houses for the next kits (2026-12-05)

For Gemini, starting the modular houses of the kits after Xanadu: **Qiblai, Yuni, the Fellgangs (`kits/tungang`), the
Lizardmen, and Dalab** (as part of its revamp). Xanadu is done through M4 and is the worked example. The shared engine is
`core/modhouse`. This note says what exists, what the owner has decided, where to start, and what went wrong on Xanadu so it
does not go wrong again.

Read first, in this order: `CLAUDE.md` (the working rules, especially "CORE MODULES ARE NOT OPTIONAL" and the commit rules),
`core/modhouse/README.md`, `kits/xanadu/PLAN-MODULAR-HOUSES.md`, then the plan for the kit you take (table below).

## 1. What exists

| What | Where | State |
|---|---|---|
| The engine, `KMODHOUSE` | `core/modhouse/10-core-modhouse.js`, `README.md`, `test-modhouse.js` | built, 18 checks pass. `[G data]`: plain records, draws through `core/rand` only |
| Xanadu's spec on it (`XMOD`) | `kits/xanadu/extra/88p-xa-mod-record.js` | M0-M4: parts, menus by wealth, frames, style sheet, slots, rules, interior, roof stair hut |
| Xanadu's parts and drawer | `kits/xanadu/extra/88q-xa-mod-parts.js`, `88r-xa-mod-houses.js` | hollow walls, balconies, roof decks, the stair hut |
| Xanadu's page and its interiors | `settlements/xanadu/targets/modular/` (`89x`, `89z-rows`, `91z-views`), `settlements/xanadu/src/89y-xa-interiors.js` | the modular page with the interiors on; views stand in the largest room, off every stair |
| Xanadu's tests | `kits/xanadu/tests/test-modular.js`, `test-modular-draw.js`, `test-modular-interiors.js` | copy their shape for your kit |
| The five kits' plans | see section 3 | docs only; nothing built |

The engine's contract, in one call:

```js
const E = KMODHOUSE.create({ name, idPrefix, defaultWealth, parts, wealth, cap, frameTris,
  frameOf, styleOf, fill, needOf, extraTris, interior, rules, signature });
const H = E.house({ id, world, wealth, seed });  // {id, world, wealth, seed, lot, frame, style, slots, need, tris, interior}
E.validate(H); E.edit(H, {slot, part}); E.signature(H); E.setFit(item => plansClean(item));
```

A kit writes only its spec (the catalogue of parts, the menus by wealth, the frame, the style, how slots are filled, the rules,
the interior). It does **not** write its own `house`, `validate`, `edit` or draws: take them from the engine
(`KMODHOUSE.u`, `pickW`, `rng`, `irng`, `r2`, `r3`, `rect`, `clone`). Xanadu's `88p` shows how, and loads the engine in node
with `typeof KMODHOUSE !== 'undefined' ? KMODHOUSE : require('../../../core/modhouse/10-core-modhouse.js')`.

## 2. The owner's decisions (2026-12-05)

Each plan carries these in a block under its title.

- **(a) One engine.** Every kit's record is a spec on `core/modhouse`. **This overrides older steps in the plans:** Qiblai's
  Q-M0 ("split `88p` into `88o` XMOD_ENGINE") and the Lizardmen's L-M6 ("the shared spine to a core module") are already done.
  Skip them, and start each kit's M0 directly on `KMODHOUSE.create`.
- **(b) Mix, don't replace.** Modular houses fill the ordinary streets. Each kit's fixed houses stay, as landmarks and variety.
- **(c) `core/engine/91i-interiors.js`'s `rec.ix` line** (the Fellgangs' and Lizardmen's plans need it) is parked in `TODO.md`,
  "Ride along with the next all-builds rebuild", because it changes the bytes of every `core/engine` kit. Write the line when
  your kit needs it, but do not rebuild every engine kit for it: say so to the coordinator.
- **Doors lock and unlock** (the owner's ruling on Scrap Xanadu, the same day). A door record keeps its own `locked`. Never
  force `locked:false` in a bundle. A host that cuts every doorway through (the Godot pack, `tools/kit_pack.py`) asks for
  `{carved: true}`; Godot's `KratorKitDoors` honours the lock (`is_locked`, `set_locked`). Other kits' bundlers still hard-code
  `locked:false`: when you touch one, fix it the same way (`kits/xanadu/kit_bundle.py` is the example).
- **Canon questions come first.** Every plan ends with a section 9 of questions for the owner. They are not answered yet.
  **Ask the owner the kit's section 9 before its M0**; do not guess the culture. Some answers change the record shape (the
  Lizardmen have no rich and no poor: their "wealth" is caste x standing).

## 3. The kits, and where each starts

| Kit | Plan | Steps | Size | First step |
|---|---|---|---|---|
| Qiblai | `kits/qiblai/PLAN-MODULAR-HOUSES.md` | Q-M0 to Q-M5 | about 4-5 sessions | the spec `QSPEC` on `KMODHOUSE.create`, Qiblai's rules, `tests/test-modular.js` (skip the `88o` split) |
| Yuni | `kits/yuni/PLAN-MODULAR-HOUSES.md` | Y-M0 to Y-M5 | 3-4 sessions to Y-M3 | `59m-yu-mod-record.js` on the engine; Y-M1's helper lift changes the bytes of Yuni, Locus, Mungo and Verge: ride-along |
| Fellgangs | `kits/tungang/PLAN-MODULAR-HOUSES.md` | F-M0 to F-M5 | about 4 sessions | `opt/51m-fg-mod-record.js` (`FGMOD`); files in `opt/` so `dist/tungang.html` stays byte-identical until a build asks |
| Lizardmen | `kits/lizardmen/PLAN-MODULAR-HOUSES.md` | L-M0 to L-M5 (L-M6 done) | about 4 sessions | `extra/88p-lz-mod-record.js` (`LMOD`); wealth is caste x standing; opt-in page `build.py --modular` |
| Dalab | `settlements/dalab/PLAN-REVAMP.md` | D-R0 to D-R11 (modular houses D-R2 to D-R4) | 8-10 sessions for the revamp | D-R0: the canon answers, the kit's home, the vendor drift; D-R1 the language sheet the owner signs off; only then `DMOD` |

Suggested order: Qiblai first (it is Xanadu's vassal kit, shares Xanadu's helpers and `vnBody`, so it is the shortest step from
the worked example), then Yuni or the Fellgangs, then the Lizardmen, with Dalab as its own longer track behind the owner's
answers. Take one kit at a time; each kit's M0 and M1b are the careful parts.

## 4. What every kit's modular houses must do (Xanadu's bar)

- **A record, then a drawing.** The record is `[G data]` (no three.js, no DOM); every draw keyed by the slot id
  (`KRAND.child(seed, slotId)` or the draw's name), never by draw order. `check_port.py` enforces the tag.
- **Hollow by construction, with real interiors.** The interior is a `kits/interiors` set item made from the same record, key
  `<def>@<seed>` unique per house. **No dark-void doorway or window** (the owner's standing ask): every door opens into a planned
  room, every window has a room behind it or is shut or glazed with the room drawn.
- **Doors on the outline,** each street door into a ground-storey room; every planned room reached (the planner's own route
  check); a residence by its rooms (a living room or kitchen with a bedroom, or a cottage); a shop front opens into a shop.
- **Rules as plain functions** in the spec, checked over 10 000 seeds a wealth in the record test, with `T.neg` negatives (a
  fault and its fix) from `tools/ktest.js`.
- **Triangle caps per wealth**, measured against the kit's fixed houses, checked by the test and the verify.
- **Mixed on the street** with the fixed houses; a city lot passes its lot id as the seed (the M4 steps).

## 5. Lessons from Xanadu (do not repeat these)

1. **The walls and the furniture must plan the same house.** The interiors planner seeds its stair choice from the item's id,
   which is prefix + key + body id. The hollow walls planned with prefix `local.`, the furnishing with `xa.N.`, so in about 75%
   of houses the stairs differed and furniture stood in walls. Fix: give the furnishing a seed that cancels the prefix
   (`xafPlanSeed` in `settlements/xanadu/src/89y-xa-interiors.js`). Plan both with the same options.
2. **Test with the page's ids.** A checker that built houses with other ids and prefixes than the page passed while the page was
   wrong. Build the test's items exactly as the page does.
3. **Stairs need room.** A ladder with two landings needs 3 m; the planner runs a stair along an outer wall of the lower storey,
   so a roof hut must sit flush with an outer wall, clear of the stair below. Where the record must pick among positions only the
   planner can judge, use the **fit hook**: the spec tries candidates in order and keeps the first `E.fits(item)` accepts (Xanadu
   tries seven hut spots; under 10% stand shut). The page and the test set the same hook.
4. **`KWALK.poly` points are `[x, z, y]`.** The wrong order gives "degenerate polygon".
5. **A balcony deck must cross the wall band** back through the doorway, and the doorway's walk blocks (tagged
   `built:` + prefix + key) switched off, or the balcony is unreachable. Take the storey's own front from the record, not the
   lot's, or roof-court decks come out inside out.
6. **Reach checks need a fine grid.** At 0.4 m the flood fill missed real balconies; at 0.2 m all were reached. Do not loosen a
   check to pass: refine it.
7. **Number new fragments before the rows and sheet fragments** (Xanadu had to rename `88p`-`88r` for this).
8. **Views** stand in the largest room, 0.5 m in from its walls and 0.6 m off every stair footprint, as `91z-views.js` does.
9. **Prove a refactor moved nothing.** The engine lift was proven by a digest over 30 000 Xanadu houses (records, edits, rules,
   signatures) before and after. Do the same whenever you change the engine or a shared helper.
10. **Line endings.** New docs and fragments are LF (`commit.py` checks for CRLF, BOM and mojibake).

## 6. Working rules for this work

- **Work on your own branch.** Commit with `python3 tools/commit.py -F <msgfile>`; stage your own files only, never
  `git add -A`. No push, no merge unless asked.
- **Node tests run anytime.** `node core/modhouse/test-modhouse.js`, your kit's `tests/test-modular*.js`, and
  `python3 tools/test_all.py --no-build` before you hand a branch over.
- **Page rebuilds and GPU verifies wait for the coordinator's go** (the rebuild slot and the GPU lanes are shared:
  `CLAUDE.md`, "Two GPU lanes"). Write the steps that need them, then ask.
- **A change to `core/modhouse`** reaches Xanadu: run its three modular tests and the digest, and rebuild what
  `python3 tools/reach.py core/modhouse/10-core-modhouse.js` names (on the go).
- **Textures:** each plan's section 7 lists the sets owed. Do not paper over a missing one with a procedural stand-in; add it to
  `core/materials/PROMPTS-NEEDED.md` with its prompt and tell the owner.
- **Add your kit to the table** in `core/modhouse/README.md` ("Kits on it") when its M0 lands.

## 7. Still open on Xanadu (not yours, for context)

On the coordinator's go: rebuild the Xanadu kit sheet, `xanadu-modular.html` and Erewhon; one GPU verify with interiors on and
interior re-shots; re-seal the Xanadu Godot packs with the door locks. M5 (Godot's `KBuild` reading the record) is planned in
Xanadu's plan and is the reader the other kits' Godot steps reuse.
