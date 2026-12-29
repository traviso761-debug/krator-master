# The Xanadu sphere's perf gate (`tests/xanadu_open_perf.gd`)

The gate measures the open Xanadu sphere (`xanadu_open.tscn`) at five stops (city_block, water_ground, forest_edge,
door_transition, meadow), each at three hours (12:00, 16:20, 22:00), and passes at 50 fps or more (frame-time p50) at every
one. Run it on the RTX lane, never headless:

    python tools/harness.py lock --lane rtx --desc "xanadu: frame times" -- <godot> --path godot --script res://tests/xanadu_open_perf.gd -- --drawn --out=<dir>

## The jump settle (a test-only artifact of teleporting)

The gate teleports the camera kilometres from one stop to the next. Players never do: travel is walking, riding or the
clock (the owner's travel rule: no teleport). For about 15 s after such a jump the engine loses about 16 ms of the main
thread on a third of the frames, and the stop measured in that window fails (the meadow at 12:00 after the door stop:
38.7 to 42.4 fps; on its own, 65 to 69).

What it is not (xs01, 2026-12-11; side-session note `xs01-perf-split-2026-12-11.md`):
- not script work: Godot's script profiler (`-d --profiling`) shows 0.05 ms of script a frame there;
- not the plants' main thread: `xa_flora.gd`'s `_process` takes 3 to 6 us a frame;
- not a lattice recompute, physics bodies (none active), video memory (1.6 of 8 GB), the trees' shadows or SDFGI (off).

It follows from the plants' tiles drawn round the jump, inside the render server or the driver. Naming it would take a
native profiler (Windows Performance Recorder, or a Tracy build).

So after each jump to a new stop, once the ground and the plants have settled, the gate waits `JUMP_SETTLE_S` (20 s) before
its warm-up. `--jump-settle=<s>` changes it; `--jump-settle=0` shows the stall. The hours at one stop are not jumps.

## The checks beside the frame rate

- **The plants' main-thread work.** `FLORA_US_MAX` (3 ms): a stop fails if `xa_flora.gd`'s `_process` takes longer in any
  measured frame. The negative: `--flora-stall-test=5000` makes the plants busy-wait 5 ms a frame, and the stop fails.
- **Frames drawn.** At least 95% of the measured frames: a window that stops drawing measures nothing.
- **The plants are there.** A stop measured before the plants' library was read has no tree in it: it fails and says so ("PLANTS ..."). A stop
  waits for the library up to half an hour (`--lib-wait=<s>`), and its 90 s for the rings count from then. The negative: `--lib-wait=0`.

## The new ground on foot (`--soils`), against the old

What `--soils` brings (`openworld/xanadu-sphere/PLAN-TERRAIN-ROLLOUT.md`) is off by default until it has been timed on the owner's laptop. The
gate takes the switch as the game does: the same two stops in the open country, once with it and once without (the quotes are for PowerShell):

    python tools/harness.py lock --priority --lane rtx --desc "ground with soils" '--' godot --path godot --resolution 1920x1080 --script res://tests/xanadu_open_perf.gd '--' --drawn --soils --hours=12 '--only=meadow,forest_edge' '--out=shots/perf_soils'
    python tools/harness.py lock --priority --lane rtx --desc "ground without soils" '--' godot --path godot --resolution 1920x1080 --script res://tests/xanadu_open_perf.gd '--' --drawn --hours=12 '--only=meadow,forest_edge' '--out=shots/perf_old'

The first run after an update takes some minutes longer: the plants' library is built and the trees' far stand-ins are painted again. The gate
waits for that ("waiting for the plants' library").

## Hunting a cost

- `--only=<stop>[,<stop>]`, `--hours=<h>[,<h>]`: a narrower run.
- `--ablate`: at the last stop, each group, render setting and scene part switched off in turn, with GPU time, render CPU,
  frame time and primitives recorded for each; `--ablate=settings` keeps only the settings.
- `--hide=<group>` hides a group for the whole run and stops its processing; `--hide-vis=` only hides, `--hide-proc=` only
  stops it.
- `--hide-tiles=<part>[;<part>]`: the plants' tiles whose key holds a part ("ug|" the floor's clusters, "@s" the near heroes,
  "@h" the hero ring, "@0".."@3" the far quadrants).
- `--groups`: primitives, draws and lights per group (it runs headless for the counts).
- Each spike over the frame budget records its phases, the physics server's counts, nodes, video memory and the plants'
  lattice.
