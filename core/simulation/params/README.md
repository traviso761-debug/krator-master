# core/simulation/params: one parameter table, one tuning ledger

`[G data]`. The Sim master's registry (HANDOFF-SESSION-ARCHITECTURE.md 2c, rule 10.5). **The aim is one sim for every
build, 1:1:** a quantity has one value and one name, here; a place differs from it only through its inputs, or through
a ledger entry with a reason.

| File | What |
|---|---|
| `params.json` | the **parameter table**: one entry per quantity (`needs.rate`, `travel.run_ms`, ...) |
| `ledger.json` | the **tuning ledger**: every place a build differs from the table, with its kind and reason |
| `kparams.js` | the JS reader, `KPARAMS` (pure; node or a page), and `KPARAMS.gap`, the travel pacing arithmetic |
| `../../../godot/krator/sim/kparams.gd` | the Godot reader (`preload`, `KParams.value(id)`), over `godot/krator/sim/params.json` |
| `test-params.js` | the checks (run by `test_all`: every `core/**/test-*.js`) |
| `INVENTORY.md` | where the numbers lived on 2026-12-03, and the order they move in |

## An entry

```json
"needs.rate": {
  "value": {"eat": 4.0, "drink": 5.0, "sleep": 4.2, "warmth": 3.4},
  "unit": "meter points per world hour", "domain": "needs", "owner": "needs", "status": "moved", "range": [0, 20],
  "source": "Voth TUNE.sim.needs.rate ...", "readers": ["godot/krator/combat/kcombat_needs.gd"],
  "mirrors": [{"file": "settlements/voth/targets/voth-city/15-vc-tune.js", "expr": "TUNE.sim.needs.rate", "keys": ["eat", "drink", "sleep"], "stub": {"SL": {}}}],
  "note": "..."
}
```

- **id**: dotted, lower case; the first part the domain's prefix, the rest the field names `SIM.needs` (and its siblings)
  already use. Both runtimes use the same id and field names; a reader may build its own shape from them (KCombatNeeds
  builds its `[min, label]` bands from the table's `{label, min, eff}`), never its own numbers.
- **unit**: always, in words. **domain**: needs, harm, clock, movement, encounter, economy, items, hazard, morale, crime.
  **owner**: master, or the sub-session that will tune it (needs, economy, combat, hazards).
- **status**: `moved` (the reader takes it from here: the check proves each `.gd` reader calls `KParams.value("<id>")`),
  `mirrored` (the code keeps an equal copy until its build is rebuilt onto the table), `proposed` (a default a build is
  about to take; not yet in code on this line).
- **mirrors**: JS tunes that still hold a copy. `expr` is evaluated in a sandbox (`stub` supplies the globals the file
  touches); `keys` picks members; `at` names the part of the value it mirrors; `grep` reads a literal where the file
  cannot run alone. A mirror that drifts fails `test-params.js`.

## The ledger

Each entry: `id`, `scope {kind, ref}`, `param`, `value`, `kind`, `status`, `reason`, `source`, `by`, `date`.

- **input**: the difference is an input the place has (a giant's body, no water on the road). Accepted.
- **proxy**: a constant that stands for an input not yet modelled (a province's yield for its soil and climate). Accepted
  only with the input named, and marked to be derived.
- **culture**: a people's way, in the same units (a fungus meal, a potato diet), checked against its peers by the peer check.
- **exception**: none of those. Never accepted without a written reason; the check fails an accepted exception.

**A bare multiplier is never accepted** ("×1.4 for this town"). It becomes an input, or it is refused and the build
comes back to the table.

## Moving a module in

1. Add its entries here (`status: moved`), with the field names its JS twin uses.
2. Change the reader to take each from `KParams.value(id)` (Godot) or `KPARAMS.get(id)` (JS), building any local
   shape from the table's. Keep the old constant names, so nothing else changes.
3. Prove it byte-neutral: its tests give the same output on the same seed before and after (or explain each change).
4. Run `python godot/tools/sync_core.py` (it copies `params.json` beside `kparams.gd`) and `node core/simulation/params/test-params.js`.

The JS pages are not moved yet: a page inlines its tune, and moving one changes its bytes. JS copies stay as `mirrors`
(checked equal) until the all-builds rebuild takes `kparams.js` (TODO.md, the ride-along list).

## Worked example: the party's needs (2026-12-03)

`godot/krator/combat/kcombat_needs.gd` (KCombatNeeds, the party's needs on the road) held fourteen tables copied by hand
from Voth, Blakhed and the isle demo. It now reads every number from here (`needs.*`, `harm.want`); the JS tunes it
came from are mirrors, checked equal. Proof: `godot/tests/params_test.gd` holds the digest of 120 cases (activities,
temperatures, labours, a fire), which the old constants gave before the move. The tables themselves are also equal
in value and type. Found on the
way, in the ledger or the table's notes: the traits `restless` and `steady` mean sleep in the party and relax in Voth;
the isle demo thirsts at 3 where Voth and the party thirst at 5; Blakhed's vital hunger line is 68 against 60.

## Travel pacing (the owner, 2026-12-03)

Fast travel speeds up the clock (steps pause / 1x / 2x / 5x), and a party can ride; there is no teleport. Numbers:
`clock.day_real_min`, `clock.steps`, `travel.walk_ms`, `travel.run_ms`, `travel.compress`, `travel.labour`,
`encounter.road_per_h`, all `proposed` for 06. `KPARAMS.gap(km, {athletics, burden, step, walk, perH})` gives a trip's
ground metres, real seconds, game hours, needs at the end and the chance of an encounter. `test-params.js` holds a 55 km
gap (the median between major Xanadu towns) to the owner's band: 8-12 real minutes and 4-6 game hours at the median run,
no need at its second line for the slowest runner, an encounter chance of 0.15-0.40, and a 5x step that changes real
time only.
