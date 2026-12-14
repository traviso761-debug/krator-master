# core/quest: quest hooks as records (`KQUEST`)

A **quest hook** is a premise a place offers the player: who gives it, where, what it asks, where each step is done,
what it needs and what it pays. It is not a quest engine (no state machine, no dialogue, no journal): those come later
and read these records. Started 2026-12-14 at the owner's request ("add some quest hooks while we're in the files and
keep track of them in a new core/quest").

**The hooks files are the one place hooks are tracked.** Every hook for a site goes in `hooks/<site>.json`; a world, a
sim or a doc that wants a site's hooks reads that file, and no build keeps its own list.

Everything here is `[G data]`: plain records and pure functions, no three.js, no DOM, no `Math.random`. Godot reads the
same JSON (`godot/krator/quest/kquest_hooks.gd`). Test: `node core/quest/test-quest.js` (each check with a negative);
Godot: `godot/tests/quest_hooks_test.gd`.

| File | What |
|---|---|
| `quest.js` | `KQUEST`: `KINDS`, `validate(hook)`, `validateAll(list, resolve?)`, `bySite(list, site)`, `resolveAt(at, plan)`, `atKey(at)`, `ats(hook)` |
| `hooks/<site>.json` | a site's hooks, an array of records. So far `pinnacle-rock.json` (12) |
| `test-quest.js` | validates every hooks file, resolves Pinnacle Rock's against `godot/data/pinnacle_rock/plan.json` |

## The record

| Field | |
|---|---|
| `id` | stable, `q-<site>-<slug>`, lower case; never renamed once a save can hold it |
| `site` | the settlement id (`pinnacle-rock`) |
| `title` | English, for the HUD only |
| `kind` | one of `fetch`, `deliver`, `escort`, `hunt`, `investigate`, `rescue`, `diplomacy`, `craft`, `explore`, `bounty`, `rite` |
| `giver` | `{role, at}`: the giver's role in the town (`stage master`, `root keeper`) and where they stand |
| `premise` | two or three sentences |
| `steps` | `[{do, at}]`: what to do and where |
| `needs` | optional: conditions as plain strings (`skill: climbing 3`, `time: night`, `season: ...`, `standing: <faction> n or more`, `carry: 200 kg of grain (a cart)`) |
| `rewards` | `{money_talent?, goods?: {good: kg}, standing?: {faction: n}, item?}`; goods by the town's own good ids |
| `refs` | lore and scope docs, repo-relative paths (the test checks each exists) |
| `tags` | free strings for search and grouping |

### `at`: a plan reference

An `at` names exactly one reference into the site's plan:

| Key | Pinnacle Rock resolves it against |
|---|---|
| `{lot: 'town.43'}` | `plan.town.lots[].id` |
| `{deck: 'deck-fin-n0'}` | `plan.roost.decks[].id` |
| `{camp: '<camp id>'}` | `plan.camps[].id` (y the mean of its tents') |
| `{body: 'garden-mesa'}` | `plan.rock[].id` (y its top) |
| `{house: 'bld_00818'}` | `plan.garden.houses[].tag` |
| `{farm: 'farmhouse.3'}` | `plan.farms.houses[].id` or `plan.farms.fields[].id` |
| `{lift: 'lift-north', end?: 'top' \| 'foot'}` | `plan.roost.lifts[].id`: its capstan, or its foot |
| `{cavern: 'door' \| 'hall' \| 'well'}` | `plan.cavern` (the Deep Root): its door, its hall's floor, the foot of its light well |
| `{xyz: [x, y, z]}` | as given |

**The rule: a hook references plan ids, never coordinates, when a plan id exists.** `xyz` is for a place the plan has
no record for yet, and such a hook should move to an id when the plan grows one (the test fails a Pinnacle hook that
uses `xyz`). Nothing in the world is written in English: a world places a bare marker at the giver and keeps the title
as metadata for the HUD.

## Adding a site's hooks

1. Read the site's plan export for its ids (for Pinnacle Rock, `godot/data/pinnacle_rock/plan.json`: lots with
   `key`, `name`, `role`, `district`; decks; camps; rock bodies; garden houses; farms; lifts).
2. Write `hooks/<site>.json`, each giver and step on a real id, goods from the town's own list, money in talents.
3. Give `resolveAt` the site's plan shape if it differs from Pinnacle's (add a key; keep it a plain function on records).
4. Extend `test-quest.js` to resolve the new site's hooks against its plan, and run it.

## Godot

`KQuestHooks` (`godot/krator/quest/kquest_hooks.gd`): `load_site(site)` reads `core/quest/hooks/<site>.json` from the
repo (the globalized `res://` path joined with `..`); `resolve(at, resolver)` takes the site's resolver,
`(at: Dictionary) -> Vector3 or null`; `place_markers(parent, hooks, resolver)` adds one `Marker3D` per giver, named
`QuestHook_<id>` (dashes as underscores), with metadata `quest_id`, `quest_title`, `quest_kind`, `quest_site`, in the
group `quest_hooks`. No `Label3D`. The test's `resolve_pinnacle` is the resolver a Pinnacle port supplies.
