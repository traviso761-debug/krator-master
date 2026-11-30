# Build stories: lessons from sister projects

A sister project of procedural scenes (detail in borrowed-lessons.md) and a code-only game remake.

Moved out of `SKILL.md` on 2026-10-27 (CORE-IMPROVEMENTS item 18) with their original section
letters, so "skill 5p" and the like still resolve. Text unchanged. The lessons they hold are in `SKILL.md`'s
checks catalogue and short rules; read a story when you work on that kind of build.

## 5e. Lessons from a sister project, sorted by how they port (Oct 2026)

A review of a separate project of about thirty procedural scenes is in `references/borrowed-lessons.md`. Read it
before a new world, an underground or interior pass, a landscape pass, or a life layer. The points that change how you
build:

- **Tag every system by how it reaches the game engine**: [data] (exports as it is: do these first, as data), [shader]
  (rewrites directly), [native] (the engine has it: preview only), [web] (browser only). Prefer [data].
- **The builder registers where you can walk as it builds** (Krator: `core/walk`), so the walker, the minimap and the
  engine's collision read one list; build walls round their openings instead of cutting them.
- **Motion is a function of the clock** (Krator: `core/sched`): timetables, formations, queued approaches. A
  runtime random pick or an avoidance nudge cannot be replayed by a port.
- **One land-cover map drives the ground and the planting**; ranges, volcanoes, fields and rivers come from small pure
  functions (Krator: `core/terrain/38-core-relief.js`).
- **Every page handles a lost WebGL context, isolates each update in its frame loop, guards its input, and compiles
  its shaders behind the loading text.**
- **A minimap is drawn from data, not from the render** (Krator: `core/minimap`).
- **Underground: draw it only when you are under; fade the sky's light and bring up a lantern; never add or remove a
  light or a clip plane at run time (park them).**

## 5f. Lessons from a code-only game remake: test the data layer without a browser (Oct 2026)

A separate project (a Pokémon Red remake generated entirely as code: every sprite, tile and song drawn or played
by script, plain `<script>` tags, no build step) has nothing to teach about scenes, but its `tools/` are the model
for testing a world whose data is kept apart from its drawing. Krator already draws that line (`[G data]` fragments,
`core/rand`, `core/sched`, `core/walk` and their Node tests). What it adds:

- **A Node-only harness for the data fragments, no Chromium.** Theirs builds a bare `vm` context with only
  `localStorage` and `performance.now` stubbed, evaluates the page's script tags in order, and steps the engine by
  hand (`step(); draw()`). A run over every map takes seconds; a software-GL screenshot here costs 20-40 s and a load
  takes minutes. Every build should get a Node smoke test that loads its data fragments and runs its placement and
  simulation passes without three.js (`core/simulation/PLAN.md`'s `test-sim.js` is the pattern), and keep the
  Chromium pass for what only a GPU shows. The harness is an addition, not a replacement: our drawing is WebGL,
  theirs is a raw framebuffer array, so Node can run their renderer and never ours.
- **Fuzz the life layer and detect hangs.** Their talk fuzzer visits every map, triggers every NPC and sign under
  random input, and flags any interaction that runs past a frame budget as a softlock, naming the scene it stuck
  in. Once `SIM` is seeded and deterministic: run 24 simulated hours headless, assert every agent changed node at
  least once per hour window, and dump the stuck, destination-less and oscillating ones. Route sweeps and
  clearance checks do not catch this class; screenshots never do.
- **A passive step auditor, on by default under the harness.** Their path audit wraps the move function and logs
  a JSON line (map, actor, from, to, reason) whenever a scripted actor steps into an impassable or occupied cell.
  The same hook on `core/walk` turns every headless run into a collision audit for free, instead of a sweep run
  once before shipping.
- **Lockstep determinism as a test.** Their link-battle fuzzer runs two instances from one seed and asserts
  identical turns through a checksum. The port's equivalent, two `SIM` instances from one seed and a checksum of
  agent state per tick, is the test that proves Godot will replay the same world. Put it beside `test-sim.js`.
- **Contact sheets for kits.** Their monster, character and effect sheets render every asset of a kind into one
  PNG grid. For the catalog's furniture (one sheet per culture) and the Ring Sea vessels, one headless sheet shows a
  broken piece at a glance and fits "one screenshot per meaningful change" better than named views do.
