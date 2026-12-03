# The Sim master: first handout

A **domain session**, not under the Xanadu sphere master: it serves every region (architecture doc, section 2c, which
is its charter; read that first). It is here because the Xanadu sphere is its first big customer.

## State

- Done: nothing under this charter yet. Built before it: `core/simulation` (Voth's stocks proof, `test-sim.js`, the isle
  demo as the tuning bed), `XAN_TUNE` and `lz-tune.js` with the south joins, the Godot game systems (items, party,
  hauling, carts, captives, KNews, crime, unrest, governance archetypes), combat and hazards in `godot/krator/`.
- Next three steps: the parameter table and tuning ledger as one registry; the peer check; start the four sub-sessions.

## First work

1. **One parameter table** for every quantity (needs rates, output per worker, yield per resource grade, prices,
   spoilage, damage and recovery), as `[G data]` both runtimes read; inventory where numbers live today (JS tunes,
   Godot constants, Skywatch's and Esper's layers) and move them in, a module at a time, each move byte-neutral or
   explained.
2. **The tuning ledger:** every per-place difference, with its reason. Start with the ones already in the tunes.
3. **The peer check** (`test_all --nightly`, ratcheted): every settlement's sim run headless for a set number of days,
   per-head output, consumption, needs met, surplus and shortage, flagged against its kind's range unless a ledger entry
   explains it.
4. **The parity test:** the same records through the JS sim and the Godot sim give the same week.
5. **The shared harm model** (damage, wounds, morale) that combat and hazards both use. Its first input is
   `claude/zealous-wiles-500c7d` (unmerged at 2026-12-03): morale and leadership, stamina and consciousness, stealth,
   wounds as records, the party's needs. Review it as proposed mechanics and fold it in; the Xanadu sphere's 06 wants
   it.

## Sub-sessions (2c)

1. Needs and daily life. 2. Economy, trade and diplomacy (contracts, treaties, offices: wanted by the sphere's 04).
3. Combat (Lizardman warriors: the sphere's 05). 4. Hazards and weather (ecology rules and weather effects: the
sphere's 08).

## Rules it keeps

Sign-off by its next turn (rule 10.8); a build exploring may change the sim on its branch, and the master generalises,
turns into data, or refuses before integration; outcomes follow from inputs, never a per-town multiplier.
