# core/names: the people's names (`KNAMES`)

Culturally correct names for every NPC of Krator, drawn the same way on every page and in Godot. The rules, culture by culture, and the
owner's rulings are in `core/simulation/PROPOSAL-NAMES.md`; samples in `core/simulation/NAMES-SAMPLES.md`. All of it is plain data and
plain functions (`[G data]`): no three.js, no DOM, no `Math.random`.

```js
KNAMES.person(culture, world, id, {sex, rank, kin})
  -> {name, typed, key, given, gloss, parts, culture, sex, rank, pattern}
```

- `name` is the tongues page's spelling; **`typed` is what players see** (special letters as digraphs: the owner, 2026-11-30); `key` is the
  search and sort key (marks stripped). `gloss` says what each part means.
- The draw is `KRAND`, seeded by the world, the culture and the person's **stable id**: the same person has the same name everywhere, and
  naming one person moves no one else's. A name is never stored; a save keeps only changes, as deltas by id.

## Files

| File | What | Written by |
|---|---|---|
| `10-names-core.js` | `KNAMES.person`, `KNAMES.gen`, `KNAMES.typed`, `KNAMES.key`, the string operations | hand |
| `20-gen-<culture>.js` | the long generated lists (`KNAMES.GEN[culture]`) | `python3 tools/names/build.py` |
| `30-names-cultures.js`, `32-`, `34-` | the culture records: hand lists (canon and checked forms), patterns, ranks | hand |
| `36-names-for.js` | `KNAMES.forCulture(id)`: a kit's, faction's or actor's culture id (or a `peoples.json` id) to its naming record | hand |
| `names.json`, `golden-names.json` | the records for Godot, and the vectors both engines are tested against | `node core/names/export.js` |
| `knames.gd`, `knames_test.gd` | the GDScript twin on `core/rand/krand.gd`, and its test | hand |
| `audit.js`, `test-audit.js` | the audit: every raw special letter in the repo's text files, sorted into player-facing (a), docs (b), canon (c) and generated (g), each word's typed form proposed by its record's own `typed` table (`node core/names/audit.js --out <dir>`; `--apply <hits.json>` rewrites the group (a) hits marked apply) | hand |
| `test-names.js` | the node test (draws stable, the Kimr mutation, typing, the Yusar taboo, the export current); `write` redraws the samples | hand |

## Changing names

1. The rules of a tongue live in `tools/names/tongues/<id>.py` (`tools/names/tongues/BRIEF.md`, `tools/names/tongue.py`), checked against
   the tongues page's own examples; the English they wear is `tools/names/source/`.
2. `python3 tools/names/build.py` rewrites the `20-gen-*.js` files; `node core/names/export.js` rewrites `names.json` and the golden;
   `node core/names/test-names.js` checks; `python3 godot/tools/sync_core.py` copies the Godot files.
3. A canon form the rules do not make goes in the tongue module's `CANON`, never into a generated file.

## On the sim

`core/names/40-names-sim.js` names the sim's actors (opt-in: a page loads `core/rand`, `core/names` and that fragment after the
sim's). A name is drawn on demand, never stored: `SIM.nameOf(actor)` is `KNAMES.person` on the actor's culture (its own, its role's, its
org's, its faction's, its town's, through `KNAMES.forCulture`), the page's world and the actor's stable id, so it is the same at every sim
level, on reload and in Godot. `SIM.sexOf` reads the same draw, for the crowd builder's bodies; `SIM.rename` keeps an event's change as a
delta on the actor; `SIM.findByName` searches by key; `SIM.exportNames` gives a port the inputs for `knames.gd`. In a private home the
first man and woman placed are the household's father and mother, so a patronym names them. Test: `node core/simulation/test-names-sim.js`.
