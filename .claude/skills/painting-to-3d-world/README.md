# painting-to-3d-world

A Claude skill for turning a painting or reference image of a place into an explorable, procedurally generated 3D world
(Three.js, single self-contained HTML). Distilled from building three worlds — Iziz, Voth and Mav's Refuge. It began with "Iziz" — a walled sandstone city with a palace, temple,
arena, spaceport, day/night cycle, shadows, ~400 townsfolk and scheduled events — over many revision rounds.

Contents
- SKILL.md                      workflow, interview, build order, the checks catalogue (each lesson and the tool that
                                enforces it), short rules by topic, the story index
- references/working-rules-detail.md  the long form of the working rules, with every incident
- references/stories-*.md        the build stories (biomes, terrain-water, settlements, interiors, kits,
                                sister-projects), under their original section letters 5b-5u
- references/threejs-pitfalls.md  engine traps that cost hours
- references/placement.md         mask-as-truth, two-phase lots, OBB relaxation, facing, audits
- references/scene-recipes.md     compact code recipes
- references/schedule-and-life.md day/night, lighting schedules, pedestrians, crowds, vehicles, events
- scripts/verify.py               headless Chromium harness (errors, stats, screenshots, route sweep)
- scripts/audit_props.py          oriented-footprint overlap audit
- scripts/score_view.py           score the sanity view against the painting, for close-match requests only
- references/scoring.md           how to use it: camera first, the gates, the loop, what it cannot see
- references/vertical-settings.md  stacked worlds: layout-first, polar frames, light volume, walk graph
- references/subagent-briefs.md    planner/subagent procedure and brief template
- references/open-world.md         a region at 1:1: streaming, cell-seeded flora, baking built settlements in, highways
- references/example-api-contract.md, example-world-notes.md   a real contract + notes (Mav's Refuge)
- scripts/build_fragments.py      fragment build with shared-scope guards
- scripts/verify_heavy.py         harness for 4M-triangle worlds (--hour --cam --eval --assert)
- examples/voth.html              canal city, ~4.3M tris
- examples/mavs-refuge.html       tree city, ~4.1M tris; source in examples/mavs-refuge-src/
- examples/iziz.html              the finished reference world (open in any desktop browser; needs internet for Three.js)

Install: save the .skill file in Claude, or drop the folder into your skills directory.
Harness: pip install playwright && python3 -m playwright install chromium
Scoring: pip install numpy pillow

Tricks worth knowing before you start (each cost a session):
- Rooms put inside a finished exterior show every block that was drawn through another building (a range drawn across
  a drum's hall, a wing's facade through a palace's rooms): invisible outside, a wall with windows inside. Look from
  inside every big room and split the blocks (story 5s, Longsong: references/stories-interiors.md).
- `kits/interiors`' optional fill in a big room full of laid-out fixtures can take minutes (a walk-grid check per
  candidate slot). Skip it for rooms a layout fills and add their decor by layout; time each room before baking all.
- three.js r128 leaves `instanceColor` out of its program cache key, and caches programs by material PARAMETERS: an
  InstancedMesh without per-instance colours can get a program built for another material's mesh with them and throw
  "reading 'isInterleavedBufferAttribute'" every frame, far from the mesh that caused it (cloning the material does not
  help). Give every InstancedMesh an `instanceColor` (white where none). (`references/threejs-pitfalls.md`, line 4.)
- Returning one very large string from Playwright's `page.evaluate` is pathologically slow (100 MB: 28 minutes). Keep
  the result on `window` and read it back in 8 MB slices (one minute).
