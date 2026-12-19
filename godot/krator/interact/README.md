# krator/interact: what [E] does (2026-12-17)

One contract for every host's interaction key, with what rides on it. The ideas are COGITO's (MIT, (c) 2023 Phazorknight;
`godot/THIRD_PARTY_NOTICES.md`); none of its code or assets is here. Tested by `tests/kinteract_test.gd` (headless).

| File | What |
|---|---|
| `kinteract.gd` (`KInteract`) | the contract: a candidate `{kind, score, prompt, sub, act}`, the lowest score wins; `Picker` asks a host's providers (`Callable(ctx)` giving a candidate, an Array of them or `{}`); `ctx`, `facing`, `score`, `ray_meta`; `nodes_provider(tree)` offers every `KInteractable` in reach |
| `kinteractable.gd` (`KInteractable`) | a Node3D a scene puts beside what it acts for: prompt, reach, gates (strength, an item, a lift), a lock, a readable, carry, loot, or any `act` Callable; says why it refuses |
| `klock.gd` (`KLock`) | locks as records, the key an item (`key:<lock id>`), and the lockpicking model (`KLock.Pick`: the pin's spot hashed from the lock's id, its width from difficulty and skill; open, stuck, broke) |
| `kloot.gd` (`KLoot`) | loot tables rolled from a hash of (world, container, index), laid into a KInventory; what does not fit is reported and stays |
| `kcarry.gd` (`KCarry`) | a RigidBody3D lifted by KInventory's lift rule, held toward the hand by its velocity, set down or thrown with the strength's energy |
| `kinput.gd` (`KInput`) | the action map: `k_interact` (E / pad X), `k_throw`, `k_drop`, `k_cancel`, `k_pick_turn`; saved bindings in `user://krator_input.cfg`; `glyph(action)` for the prompt, by the device used last |

The quest runtime that runs `core/quest` hooks is `krator/quest/kquest_run.gd` (`KQuestRun`).

## Who is on it

- `walk.gd` (every world on the walk host): door, wayside shrine, trailside setpiece, hero station, talkable NPC, and
  KInteractable nodes, one provider each, with the scores they had. The pad's X acts too; the prompt shows the bound key.
- `skywatch.gd`: door, telescope, NPC, the moot's barter slabs, a store, a hero station, and KInteractable nodes.
- `oidong/ov_monastery_interact.gd`: Longsong's seven stations as one provider (`candidates`), `update` and `interact`
  through the picker (their API unchanged).
- `krator/kdojo.gd`: `candidate(ctx)` for a host's picker; its prompt shows the bound key.

## Not yet

- The hosts' other keys are still key constants (the action map starts with the interaction's actions; move them over a
  few at a time). `krator/kgame_session.gd`'s E chain (furniture, the dojo, talk) still reads KEY_E.
- No scene uses KInteractable, KCarry, KLock's picking or KLoot in a world yet: a host wires the HUD for picking (the
  `on_lockpick` callable) and the carry's hold point; no quest giver calls `KQuestRun.accept` yet.
