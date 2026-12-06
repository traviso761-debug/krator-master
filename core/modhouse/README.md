# core/modhouse: modular houses as records (`KMODHOUSE`)

`[G data]`: plain records and pure functions, no three.js, no DOM. Draws only through `core/rand` (`KRAND`), order-free.

A modular house is a **record**: a frame (its bays, storeys and faces) cut into **slots**, a **style** chosen first, and one
**part** per slot chosen from the style's menus by wealth. Rules are plain functions on the record; an edit is a delta by
slot id; the interior is a `kits/interiors` set item made from the same record, so the walls are hollow by construction and
never matched to a shell afterwards. A kit's drawer (its own three.js fragments) turns a record into a house; nothing here
decides geometry beyond what the kit's spec computes.

This module is the engine every kit's modular houses share (the owner's ruling, 2026-12-05: one engine before a second kit
starts). It was lifted from `kits/xanadu/extra/88p-xa-mod-record.js`, which is now Xanadu's spec on it: the lift changed no
Xanadu record (a digest over 30 000 houses, their edits, rules and signatures, the same before and after).

## Use

```js
const E = KMODHOUSE.create({
  name: 'XMOD', idPrefix: 'xmod-', defaultWealth: 'middle',
  parts, wealth, cap, frameTris,            // the catalogue's metadata, the menus by wealth (frame: [[kind, weight]] required)
  frameOf, styleOf, fill, needOf,           // (seed, wealth, kind) -> {lot, frame}; (seed, wealth, frame) -> style; ... -> slots; H -> need
  extraTris, interior, rules, signature     // optional
});
const H = E.house({ id, world, wealth, seed });   // {id, world, wealth, seed, lot, frame, style, slots, need, tris[, interior]}
E.validate(H); E.edit(H, { slot, part }); E.edit(H, { style, value }); E.signature(H); E.trisOf(H);
E.setFit(item => plansClean(item)); E.fits(item);   // the page sets the planner as the fit hook; no hook: every candidate fits
```

The draws for a spec (the engine's own): `KMODHOUSE.u(seed, name, salt)`, `pickW(seed, name, [[v, w]...])`,
`rng(seed, name, a, b)`, `irng(seed, name, a, b)`, `r2`, `r3`, `rect(w, d, cx, cz)`, `clone`. Key every draw by the slot id
(`KRAND.child(seed, slotId)` or the name), never by draw order: a slot's part must not move when another slot's menu does.

**The fit hook.** Where the record has to choose among candidates that only the interiors planner can judge (Xanadu's roof
stair hut: which spot leaves room for the ladder), the spec tries them in order and keeps the first `E.fits(item)` accepts.
A page that carries the interiors core sets the hook to the planner, planning as its hollow walls do; a page without it (a
kit sheet with no interiors) gets the first candidate. The record stays plain data.

## Loading

One file, `10-core-modhouse.js`; it sorts before every kit fragment. A build lists it by path (`kits/xanadu/build.py`
`paths`, `settlements/xanadu/build.py` `TARGET_FILES['modular']`); in node a kit's record `require`s it when the global is
absent. It draws nothing, so a build lists it as deterministic.

## Kits on it

| Kit | Spec | Status |
|---|---|---|
| Xanadu | `kits/xanadu/extra/88p-xa-mod-record.js` (`XMOD`) | M0-M4 (`kits/xanadu/PLAN-MODULAR-HOUSES.md`) |
| Scrap Xanadu | `kits/xanadu/extra/88s-xs-mod-record.js` (`XSMOD`) | Live on `xanadu-scrap.html` & `XAK` (`kits/xanadu/PLAN-SCRAP.md` §6) |
| Qiblai | `kits/qiblai/src/89q6a-qb-mod-record.js` (`QMOD`) | Q-M0 to Q-M4 live on `kits/qiblai` sheet & `settlements/qiblai` (`kits/qiblai/PLAN-MODULAR-HOUSES.md`) |
| Yuni | `kits/yuni/src/59m-yu-mod-record.js` (`YMOD`) | Y-M0 to Y-M4 live on `kits/yuni` sheet (`kits/yuni/PLAN-MODULAR-HOUSES.md`) |
| Fellgangs (`kits/tungang`) | `kits/tungang/opt/51m-fg-mod-record.js` (`FGMOD`) | F-M0 to F-M4 + Raider pueblos (`Wildcat`, `Skalphorn`, `Kraghoul` across `line`, `L`, `U`, `rect` on `KPUEBLO`) live on `kits/tungang` sheet |
| The Lizardmen | `kits/lizardmen/extra/88p-lz-mod-record.js` (`LMOD`) | L-M0 to L-M3 live on `lizardmen-modular.html` (`kits/lizardmen/PLAN-MODULAR-HOUSES.md`); `rec.ix` in `core/engine/91i-interiors.js` |
| The Kimr | `kits/kimr/extra/88p-km-mod-record.js` (`KMMOD`) | Hollow furnished `KPUEBLO` pueblos (`lesser`, `haws`, `greidhaws` & plinth-free mesa-bench blocks) live on `kimr-modular.html` (`kits/kimr/PLAN-MODULAR-HOUSES.md`) |
| Warden Cliff | `kits/warden-cliff/extra/88p-wd-mod-record.js` (`WDMOD`) | Hollow furnished South Rim cliff-pueblos (`ledge`, `alcove`, `civic` & world-riser blocks) live on `warden-cliff-modular.html` (`kits/warden-cliff/PLAN-MODULAR-HOUSES.md`) |
| Dalab | planned: `settlements/dalab/PLAN-REVAMP.md` | not started |

Modular houses **mix** with each kit's fixed houses (the owner, 2026-12-05): they fill ordinary streets, the fixed houses stay
as landmarks and variety.

## Sheet seed controls (`host/`)

Modular kit sheets include `host/11-modhouse-seed.js` (`?modseed=<uint32>`) and `host/96m-modhouse-host.js` (`Randomize seed` and
`Copy seed` in `#bar`), paired with `KMODHOUSE.seedFor(base, a, b)` (identical to `KRAND.hash` when `batchSeed === 0`, shifted
deterministically on reroll, and preserving camera pose via `&modcam=`).

## Test

`node core/modhouse/test-modhouse.js`: a toy kit on the engine (determinism, order-free draws, weights, edit as a delta,
validate, signature, the fit hook) and Xanadu's record as a spec on it, with negatives. Each kit keeps its own record tests
(`kits/xanadu/tests/test-modular*.js`).
