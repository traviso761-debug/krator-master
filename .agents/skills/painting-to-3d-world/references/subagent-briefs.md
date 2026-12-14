# Running a world build with subagents

Worked example: Mav's Refuge — 8 leaf fragments written in parallel against one contract
(`references/example-api-contract.md`), merged into a planner-owned core.

## Order
1. Planner alone: core fields, layout, kit, structure, camera, harness, a stub for anything others
   will call (stage/clock, `TICKS`, `PATHVIZ`, `REGISTER`, lamps). Get a clean massing build with
   all invariants passing and save a baseline.
2. Write `API.md`. If you cannot write it, the contract is not settled — do not fan out.
3. `cp -r` the tree once per agent. Launch. Each agent edits only its owned fragment(s).
4. Merge: copy owned fragments back, diff everything else, build, run the full harness.
5. Read every report's "known gaps" for defects that are the planner's (layout) to fix.

## Brief template
```
WORKING COPY   /path/to/copy           (do all work here)
READ FIRST     API.md, then the named source files
YOU OWN        src/NN-name.js          (the only file you may edit)
GOAL           the user's own words, then the concrete list
INPUT          layout objects / functions you consume (read only)
INVARIANTS     what must still be true (clear lanes, contract surfaces, no kit calls after the drain)
BUDGET         triangles, instances, draw calls, generation ms, per-frame ms
RULES          reseed(N) unique; one IIFE, prefixed names; palette read-only; nlMaterial on own materials
DONE WHEN      build passes; verify --assert clean on named views; close-up --cam shots LOOKED at;
               a night shot; numeric proof for behaviour (--eval with your own hooks)
REPORT         what was built + counts, cost, verify line, which shots show what, known gaps. No code.
```
Ask moving-population agents for test hooks up front: `list()`, `focus(i)`, `timeScale`, `force…()`,
`skip(sec)` — the headless page runs in real time and cannot otherwise catch a leap or a landing.

## When agents die
Usage limits and API errors kill agents mid-file. Tell them to create the fragment early and grow it.
Afterwards: diff each copy against master, run its build. Complete → merge. Truncated ("Unexpected end
of input") → a fresh agent told to READ and FINISH it. Finished file with an unstarted goal → a second,
narrower brief. Refresh the copy with the merged world first.

## Build-script guards (`scripts/build_fragments.py`)
reseed(N) at each generative fragment head, N unique · no colour arrays outside the palette ·
no column-0 name declared in two fragments, none short/generic, unless the fragment is one IIFE ·
`node --check` on the concatenated body · sha1 manifest per fragment.

## Parallel sessions on one integration branch (5v)
The settlement-kits round (2026-11-09/10) ran 14 local agents, then 15 cloud sessions, into one branch. What held:
- **Where they run.** Local agents in worktrees share one machine: 14 at once on 4 cores was too slow. A cloud session per
  workstream gets its own container; brief it with the branch, its own `<branch>-<topic>` outcome branch, and "send the
  coordinator a final report with the head SHA". Clean finishes do not report back by themselves: schedule check-ins.
- **Ownership.** One owner per folder or kit; shared files (core/, `kits/interiors/src`, `TODO.md`, `PROMPTS-NEEDED.md`)
  edited line-locally, as additions. Name the overlaps in each brief ("another session owns X: read only").
- **One rebuild per heavy page.** When several sessions change the same world (Xanadu/Erewhon: four of them), they commit
  sources only, each lists what the combined rebuild must check, and one session rebuilds and verifies once after all merge.
  Name every build that bundles the kit (Longsong took XAK). An all-builds rebuild with the parked ride-alongs comes last.
- **Shared fixes travel fast.** A one-character core fix (stemClump) went onto the integration branch and every running
  session was told to merge it before its next rebuild.
- **Merging.** Built pages, manifests and build-inputs that clash take either side (the rebuild redoes them); source files
  and `tools/*baseline*.json` are merged by hand; two sessions' versions of one fix keep the lint-clean one. After each
  merge: markers, duplicate keys, the fast lints, a push.
- **Stopping and resuming.** On a usage limit, stop agents, commit each worktree as "WIP (stopped before verification)",
  merge, push; resume in cloud sessions told to finish and verify that WIP, treating its claims as unproven.
- **Cross-session messages can arrive hours late**: put the rules that bind every session (sources only, one rebuild) in
  the first brief, not a later message.
- **Ask each session for tips and pitfalls at the end** (that is how this section was written).
- **Leave a handoff** at the branch root for the integration session: merged, in flight, how conflicts were resolved, known
  failures, owner decisions, what is owed (`docs/archive/HANDOFF-KITS-2026-11-10.md` is the example).
