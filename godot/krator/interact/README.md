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
| `kinput.gd` (`KInput`) | the action map: `k_interact` (E / pad X), `k_reveal` (Alt / LB), `k_goods` (Ctrl / RB), `k_bag` (I / D-pad up), `k_throw`, `k_drop`, `k_cancel`, `k_pick_turn`; saved bindings in `user://krator_input.cfg`; `glyph(action)` for the prompt, by the device used last |
| `khighlight.gd`, `shaders/khl_*.gdshader` | **hold Alt, hold Ctrl** (2026-12-24): what [E] works on, outlined while the key is down; its header has the record's shape |
| `kreading.gd` | what is read (a page) and what is observed (a caption at the foot of the screen); no clock, it stays until the key is pressed again or one walks off |
| `../items/kbag.gd` | one walker's bag on the party yard's windows and `KInventory`: a chest beside it, things dragged across, put down in the world |

The last three have no `class_name`: `preload` them. None knows a town; the Sanctum (`sanctum/sn_touch.gd`) is the worked example of all of them together.

## Alt and Ctrl, for a host

```gdscript
const KHighlight := preload("res://krator/interact/khighlight.gd")
var hl := KHighlight.new()
add_child(hl)
hl.gain = func() -> float: return 1.0 / env.tonemap_exposure      # an outline is as bright in every room
hl.add("nodes", KHighlight.nodes_provider(get_tree()))            # every KInteractable, by its parent's meshes
hl.add("mine", func(ctx: Dictionary) -> Array: return [{"id": "well", "kind": "use", "at": p, "name": "The well", "shapes": [node]}])
# each frame, with the ctx the picker gets:
hl.step(dt, ctx, KHighlight.asked())
```

Alt outlines everything [E] works on; Ctrl only what holds things (`store`) and what can be taken (`take`). Colours are by kind: gold to use, celadon to
read or look at, ivory to speak to, ice-blue for what holds things, apricot for what can be taken; a line at the foot of the screen says so. What is
behind a wall is not drawn, what is far is faint, and while no key is held it costs nothing. Off for a picture: `--fx-off=khighlight`.

- **A thing with a node of its own** gives the node: it is followed as it moves, and hidden with it.
- **A thing built into one large mesh** (a door leaf in a wall, one mirror of a row) needs its triangles cut out. The Sanctum's way: `sanctum/tools/outline_boxes.gd`
  works out a box for each beforehand into `things.json`, and `tools/outline_sheet.py` draws every one of them on a contact sheet. **Look at the sheet before
  trusting the numbers**: most wrong outlines were a few centimetres of box, and only a picture shows it.
- **A figure that poses itself** gives `make`, a Callable that returns a posed twin.

## What is said about a thing

A thing worth looking at, or a sign or a book, is a `look` or a `read`: `rd.observe(title, text)` or `rd.read({title, pages, note, hand})`. The words are those of
somebody in that world; which character reads is the host's business. In the Sanctum it is a high official on a special dispensation (`sanctum/sn_lore.gd`), and the
rules for writing them are in the skill `grand-interiors`, `references/stories.md`.

The quest runtime that runs `core/quest` hooks is `krator/quest/kquest_run.gd` (`KQuestRun`).

## Who is on it

- `walk.gd` (every world on the walk host): door, wayside shrine, trailside setpiece, hero station, talkable NPC, and
  KInteractable nodes, one provider each, with the scores they had. The pad's X acts too; the prompt shows the bound key.
- `skywatch.gd`: door, telescope, NPC, the moot's barter slabs, a store, a hero station, and KInteractable nodes.
- `oidong/ov_monastery_interact.gd`: Longsong's seven stations as one provider (`candidates`), `update` and `interact`
  through the picker (their API unchanged).
- `krator/kdojo.gd`: `candidate(ctx)` for a host's picker; its prompt shows the bound key.
- `sanctum.gd` (2026-12-24): everything a hand can do there is a `use` of its zone, offered by one provider (`sanctum/sn_touch.gd`); Alt, Ctrl, the
  notes, the bag, chests and what lies about. `tests/sanctum_walk_test.gd --part=things` presses the keys.

## Not yet

- The hosts' other keys are still key constants (the action map starts with the interaction's actions; move them over a
  few at a time). `krator/kgame_session.gd`'s E chain (furniture, the dojo, talk) still reads KEY_E.
- No scene uses KInteractable, KCarry, KLock's picking or KLoot in a world yet: a host wires the HUD for picking (the
  `on_lockpick` callable) and the carry's hold point; no quest giver calls `KQuestRun.accept` yet.
