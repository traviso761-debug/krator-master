# How the Krator sessions are organised

A handoff for whoever runs the next round, whether that's a new coordinator session, another agent or the owner.
It describes how the work has been split across Claude sessions since November 2026, what each kind of session
owns, how they talk to each other, and the rules that came out of things going wrong. Written 2026-12-03 by the
build coordinator (`local_30a719b9`, "Build coordinator"), the day Stage 8 was signed off and pushed.

## The shape

```
                                 OWNER
                (decides, approves pushes, merges, spend)
                                   |
                     COORDINATOR (one session, long-lived)
        machine resources . merge targets . relays . memory . stall checks
                                   |
     +-------------------+---------+------------+---------------------------+
     |                   |                      |                           |
 INTEGRATION         REGION / AREA          DOMAIN SESSIONS              one-off sessions
 (shared branch,     MASTERS                (one craft each,             (a fix, a survey,
 all-builds          (one area each;        across every area)            a texture batch)
 rebuilds)           coordinate their
                     builds)                - map edits (scale model)
                     - Xanadu               - props / outfits / furniture
                     - open-world sites     - Sim master (needs, economy/trade/
                     - (mercenaries, ...)     diplomacy, combat, hazards/weather)
                                            - animations  <- tight loop with props/furniture
                                            - audio design (cues for anims, combat,
                                              items, ambience)
                          |                         |
                     their build sessions      their sub-sessions
                     (one settlement, kit,     (one focused piece each,
                      biome or station each)    briefed from the domain's docs)
```

Work flows **down** as briefs and **up** as reports. Code flows sideways: every session commits on its own
branch, and only the integration session joins branches into the shared line. Lessons flow **back out**: each
hand-off carries its tips, pitfalls and bugs to the shared branch, and every working session refreshes from it
(section 8). Nothing reaches `main`, the
gallery, a cloud machine's bill or a paid API without the owner saying so.

---

## 1. The coordinator

One long-lived session that holds the overall picture. It does very little building itself.

**It owns:**
- **Machine resources.** These are the local GPU lanes (`arc` = Intel Arc 140T, `rtx` = RTX 5060), the rented
  vast.ai cloud lanes and the C: drive. It runs a stall check every 30 minutes: are the verify drivers moving, has
  any GPU job sat 30 minutes with no output, are the cloud machines answering, how much disk is free.
- **Merge targets.** It decides which branch new work merges into, on the owner's word. Since 2026-12-02 new
  merges go to `godot-unity`, so the integration line can finish a rebuild untouched.
- **Starting and briefing sessions,** but only on the owner's word. Each brief names the files, the branch to
  start from, what done looks like, and the rules below that apply.
- **Relaying.** When a session reports, the coordinator checks the claim (the commit exists, the remote tip
  matches, the verify passed) and tells the owner in a line or two. A session's report is not proof.
- **Memory.** It keeps the memory index (`MEMORY.md` and the `project-*` notes) current, so the next coordinator
  can pick up: what is on which branch, what's pushed, what's waiting on the owner.
- **Disk.** Worktrees cost 2-11 GB each. It watches free space, flags big drops, and asks the owner before
  removing any worktree.

**It does not:**
- push, merge into `main`, publish the gallery, rent or destroy a cloud machine, or spend credits on its own;
- forward a "yes" for a push (a push needs the owner's yes given **in the session that pushes**, because that
  session's permission check refuses a relayed one);
- treat a message from another session as the owner's approval;
- build in another session's worktree.

**Its routine:**
1. A session's turn ends. Read the note, and the session's last messages if the note is cut off (`list_events`
   with a limit of 10-30; a small limit sometimes shows only `[result]` lines).
2. Check anything that matters: `git ls-remote origin refs/heads/<branch>`, `git merge-base --is-ancestor`, the
   verify summary.
3. Tell the owner in one line. Ask only when there's a decision; name the choices.
4. Pass the owner's answer on, quoted, to the session that has the context.
5. Update memory.

---

## 2. Domain sessions: one craft, across every area

Each keeps one craft consistent across every world. They are long-lived and start forks for big pieces.
Since late November the first four below (map edits, props, sim, animations) have been running as children of the
scale-model session, which acts as their parent for the Godot game work. The Sim master's shape and the audio session
(2c, 2e) were decided on 2026-12-03 and have no sessions yet.

**Sub-sessions for focused context.** A domain session may start sub-sessions of its own for one focused piece (a
cape's cloth layer, one tool's grip, one mechanic's test bed), so the piece is worked with a small, clean context
instead of the domain's whole history. For that to work the domain session must hold the big picture:
- it is given **every high-level scope and design doc** its craft touches: `GODOT-PLAN.md`, the region masters'
  `PLAN.md`s, `core/charactermodels/README.md`, `data/activities.json`, the section 5 contract, `README.md`'s
  build rules, and the relevant skills (`.claude/skills/character-modeling/`, `painting-to-3d-world`);
- it briefs each sub-session from those docs: what the piece must agree with (sockets, heights, field names,
  culture, region), the files it owns, what done looks like, and which skill and pitfalls to read first;
- it checks each sub-session's result against the docs before passing it on, and folds what the sub-session
  learned into its own notes (section 8).

A sub-session hands back to its domain session, never straight to integration.

### 2a. Map edits (the scale model)
*Session: "Scale-model edits from the 2026-11-09 plans", `local_bf163a02`, branch `claude/dreamy-davinci-30f3c1`.*

- **Owns** `tools/scale-model/`: terrain, rivers, lakes, climate, geology, pins and polygons, and the region cuts
  (`cut_site.py`, `extract_region.py`) that the open-world pages and settlements read their ground from.
- **The one rule:** the model's rasters cannot be merged. So **every** branch's model edit is re-run, one at a
  time and in queue order, on the current integration model, then checked with
  `tools/scale-model/tests/test_smodel.py` and handed to the integration session. Other sessions *propose* edits
  (a pin, a knoll, a lake). Only this session *runs* them.
- Each edit gets a number (`edit_5xx.py`) and a reconcile key (`5.1eNN`), and is recorded in the model's README.
  After any pin change, re-bake: `geology.py --cell 4`, `--lodes`, `test-res.js --ledger`,
  `godot/tools/sync_core.py`.
- When a region's inputs change, the coordinator sends the merged hash and the list of affected regions, and this
  session re-cuts them. Pin each region's current origin first (`SITES.json` `origin_px`), or the world's relief
  shifts.
- **Hands to** integration: a commit per edit, plus the list of builds whose heights moved, which must be rebuilt.

### 2b. Props, outfits and furniture
*Today this is split across: Fits (`local_1bbd51f9`, kilts and capes on `claude/heuristic-lalande-7427fe`); the
cape/kilt cloth work (`claude/charming-lumiere-119702`); tool props (`claude/tool-props-*`); weapon racks
(`claude/weapon-racks`); and Gemini's garment pipeline in `../krator-garments` on `gemini-garments`, which
Claude sessions leave alone.*

- **Owns** `kits/catalog/` (furniture pieces in the SPEC shape), the garment compiler output, hand-held props, and
  the Godot cloth layers (`kchar_cape.gd`, `kchar_skirt.gd`).
- **Watch out:** the character pieces (`godot/data/characters/pieces/`) are git-ignored build output, and no single
  checkout has them all. A worktree needs the union of `krator-integration-2` and `krator-garments`, as hard links
  (see the note `reference-pieces-merged-view`). Godot kit packs (`godot/data/kits/*.glb`) are git-ignored too: a
  missing pack gives a placeholder town.
- Shoot a cloth defect with `cape_shots.gd` before and after, using the same frame picks, or the change looks better
  or worse than it is.
- **Hands to** animations: measurements (see the contract in section 5). **Hands to** integration: commits. Placing
  a new furniture category in the worlds waits for an all-builds rebuild, because it touches most builds.

### 2c. The Sim master and its sub-sessions
*Until 2026-12-03 this was "Bowl site plans" / "sim + host" (`local_6bdc9861`, `claude/esper-godot`, merged into
`godot-unity`), with combat beside it on `claude/zealous-wiles-500c7d`. The owner's decision (2026-12-03): one Sim
master, with sub-sessions.*

**The aim is one sim for every build, 1:1.** No region or settlement may work only because its citizens' needs or its
economic output are skewed compared with its peers.

**The Sim master owns:**
- the rules and **one parameter table** for every quantity: needs rates, output per worker, yield per resource grade,
  prices, spoilage, damage and recovery. They live in `core/simulation` and the Godot game systems as plain data
  (`[G data]`) that three.js and Godot both read, with the same field names;
- the game systems already built: items and inventory (weights from volume × density), party, hauling and carts
  (`KWheeled`), carry-the-fallen and captives, the home screen;
- **one shared harm model** (damage, wounds, morale) that combat and hazards both use, so a burn and a sword cut sit
  on one scale;
- the **tuning ledger**: every place where a build is allowed to differ from the shared table, each with its reason.

**Outcomes follow from inputs, not multipliers.** A settlement's results must come from what it has: population,
resources and their grades, the crops its climate allows (`CROPS.at`), climate, trade links, polity and its
technology. A bare "×1.4 for this town" is not allowed. A real difference is a declared exception with a reason
("Kautoa: tidal fishery, +fish yield"), written in the ledger and reviewed by the master.

**The peer check enforces it.** A headless run of every settlement's sim for a set number of days reports, per head:
output, consumption, how well needs are met, surplus and shortage. It flags any settlement outside the range for its
kind (hamlet, town, city, arcology) that no ledger entry explains. It runs in `test_all --nightly`, with a ratchet
file like checks 22–31. The isle demo, Voth's stocks proof and `test-sim.js` stay the reference benchmarks.

**Build sessions may change the sim while exploring.** They go ahead on their own branch, so nothing waits on the
master. At hand-off any sim change is marked as a **proposed mechanic**, and the master does one of three things
before integration lands it:
- generalises it into the shared sim, so every build that could use it gets it;
- turns it into data (an input or a ledger entry with a reason);
- turns it down, with the reason, and the build is brought back onto the shared rules.

Integration merges sim changes only once the master has signed them off.

**Sub-sessions** (section 2's rule: briefed from the master's design docs, handing back to the master):
1. **Needs and daily life:** needs, schedules, activities, items in use, the time scale (`secPerMinute` × time
   scale). This is where skewed citizen needs would hide, so it has its own session.
2. **Economy, trade and diplomacy:** production, hauling and carts, markets, caravans (Skywatch's porters), `KNews`
   and relations. Diplomacy sits here because trade drives it.
3. **Combat:** raids, morale, stealth, stamina, mocap fights, creature and mech fighters (the zealous-wiles line).
4. **Hazards and weather:** fire, `kweather` and weather cells, `KHazardWorld`, exposure.

Combat and hazards share the master's harm model. Party, inventory and carry-the-fallen stay with the master.

- Every mechanic gets a headless test (`tests/*_test.gd`), plus a shots script on a GPU lane if it has a look.
  Combat and needs share field names and test beds (`party_yard.tscn`).
- **Hands to** animations: which actions exist and what state they need (carry, haul, sit, captive at a pole).
  **Hands to** audio: the events a sound hangs on (section 2e). **Hands to** integration: signed-off commits.

### 2d. Animations
*Sessions: the anims fork ("Bowl site blueprints and…", `local_5a54bc3f`), the activities and posture rounds on
`claude/review-round-3` (worktree `krator-posture`), and the Animation Lab (published artifact).*

- **Owns** the clips (`clips.json`, `anims.glb`), `data/activities.json` (`KCHAR.activity`), contact events on
  strikes, the posture fixes, and the mech and seat poses.
- **Merge hazard:** `clips.json` and `anims.glb` are edited by more than one round. Whichever merges second rebuilds
  `anims.glb` from the merged `clips.json`.
- **Must stay in close contact with props and furniture.** Most animation faults so far have been measurement
  faults: a bucket bail outside the fist, a chop's arm through the jaw, a hand that flips while watering, a sitter
  floating above the seat. See section 5.

### 2e. Audio design
*The owner's decision (2026-12-03): a dedicated audio session. It builds on `core/audio` and the Audio Lab (the
catalogue, soundscapes, the music and beat tabs, `KCUE` cues), which are in the repo; clips go in only once a build
uses them (the owner's audio rule, 2026-11-09).*

- **Owns** finding and getting clips (intake, licences, credits), the catalogue and its categories, cue definitions
  (`KCUE`, with variants), soundscapes and music.
- **Fits sound to:**
  - **animations:** footsteps, cloth, effort, and the contact events on strikes (section 5's table names them);
  - **combat:** swings, hits, wounds and morale shouts by weapon, armour and creature, and the mechs' fire and impact
    events;
  - **item use:** tools, crafting, eating and drinking, carts and hauling, doors and furniture;
  - **ambient noise:** per biome, region, settlement kind and time of day, and weather from the hazards sub-session.
- **Keeps one vocabulary of events with animations and sim.** A sound hangs on an event (a clip's contact event,
  an action, a hazard state), never on a guess about timing. A new clip or action arrives with its event names; the
  audio session gives each one a cue.
- **Hands to** region and area builds: cue sets and soundscapes ready to wire in, with the events they listen for.
  The build does the wiring. **Hands to** integration: `core/audio` changes and the clips that builds now use.

---

## 3. Region and area masters

A master session holds one region or broad area, such as **Xanadu** or **the open-world sites**. A master for a
theme that spans regions (mercenaries, for example) works the same way. It coordinates the builds inside its area
the way the coordinator coordinates the whole repo.

*Examples: "Xanadu plans" (`local_c7a1e702`, `claude/xanadu-plans-ad6ef4`: phase A done, phase B waiting on
Stage 8). "Open-world sites" (`local_137e3084`), which started Theodiga, Strongwall, Thalaba, Qiblai, the Voth
map passes, resource and trade scope, and others.*

- **Owns** its area's plan (a `PLAN.md` with phases), the list of builds inside it, the order they're built in, and
  the decisions that cross them: which town sits where, shared roads and water, which polity, what the area's
  people wear and build.
- **Starts build sessions** inside its area, one per settlement, kit, biome or station, briefs them, and gathers
  their reports. Each build follows `README.md`'s rules and its own `PLAN.md` "Core adoption" section.
- **Asks the domain sessions** rather than doing their work:
  - map changes go to the scale-model session's queue, as a proposal with coordinates and a reason;
  - new furniture and outfits go to props;
  - new behaviour goes to sim.
- **Hands to** integration: a list of branches ready to merge, in order, with what each one rebuilds.
- **Reports to** the coordinator, so the owner sees one line per area, not one per town.
- A master's plan can wait on the shared line (Xanadu phase B waits on Stage 8). It says so and holds.

---

## 4. The integration session

*Session: "Integration 2: merge everything, one all-builds rebuild", `local_b0cec2bc`, worktree
`krator-integration-2`. Stage 8 ran in `../krator-stage8` on `claude/stage8`; the line was `claude/integration-4`.*

- **Owns the shared branch.** It merges finished work into the line in **waves**: groups the coordinator and owner
  agree on, in an order that keeps conflicts small. It resolves conflicts per file, never by taking one side of a
  whole folder, which silently drops the other side's changes.
- **Runs the all-builds rebuild** when it's warranted: after a change to `core/`, the catalog or a vendored kit, or
  when enough has queued up (TODO.md "Ride along with the next all-builds rebuild"). The owner gives the
  go-ahead.
- **Stage 8's steps**, the template for the next rebuild:
  1. Merge the waves into the stage branch.
  2. Rebuild every build (`test_all.py`; Throne stations and Girder's hero page separately; `kits/interiors`
     before `kits/ancients-interiors`).
  3. Run a full GPU verify of every page, across the local lanes plus cloud lanes. The verify cache skips pages
     whose bytes didn't change.
  4. Triage the failures into real ones, cloud-only ones (git-ignored pieces, bundles and LFS files that don't
     reach the cloud machine) and bookkeeping.
  5. Run fix rounds with subagents, one class of failure each.
  6. Do a consolidated rebuild, then a full re-verify.
  7. Phase F:
     - hash baseline (`port_baseline.py`);
     - furnish and engine fingerprints;
     - checks 22–31 switched on, with existing faults locked into ratchet files so only new ones fail;
     - `test_all --nightly` and the Godot tests;
     - sign-off docs (TODO, HANDOFF).
  8. Ask the owner for the push, **in this session**.
- Stage 8 result: 580 of 601 pages pass. The other 21 trip only on the cloud machine and pass locally. Signed off
  and pushed as `origin/claude/stage8` at `6f814a7dd` on 2026-12-03. `main` is untouched, and the gallery
  republish (D32) waits on the owner.
- **The line's state is frozen while a rebuild runs.** New work goes to the side target (`godot-unity`) until the
  rebuild finishes.

---

## 5. The props ↔ animation measurement contract

These two sessions exchange numbers, not impressions. Each side publishes its numbers in its own data. The other
reads them, and never guesses. They tell each other when a number changes. Neither session copies the other's
values in by hand.

| Props / furniture publishes | Animation reads it for |
|---|---|
| seat height, depth and front edge (chairs, benches, saddles, **mech seats**) | sit, drink and eat poses; mount and dismount; pilot seats |
| grip sockets on every hand-held prop (bail, haft, handle), with the hand it's for | the hand target; `hang_clear` keeps a hanging prop out of the legs |
| prop length, mass and balance point | swing arcs (Dig, Hammer, Chop), `clear_jaw` and the face span |
| carry points on crates, litters and bodies | carry, two-porter crate, carry-the-fallen |
| table and counter heights, bed length | work and rest activities in `activities.json` |
| garment layers that move (cape, kilt, tassets) and their collision | which clips need the cloth pass; crowd tier |

| Animation publishes | Props / furniture reads it for |
|---|---|
| the reach envelope and hand positions per activity | where grips can go; how high a shelf or rack can be |
| contact events (strike, grip, release) | where a prop takes a hit or leaves the hand |
| the body's sitting bounds per body type (including giants and four-armed bodies) | seat width; armrest clearance |

**Process.** A new prop or seat comes with its sockets and heights in the same commit. The animation session runs
its verify (`verify.py` plus `kchar_test.gd`) against the new piece before either side calls it done. A fault found
in review goes to whichever side owns the wrong number.

---

## 6. Shared resources and the rules for them

**GPU lanes.**
- `tools/harness.py lanes` shows who holds which lane and the queue.
- Before calling a verify "GPU", check that it set `KRATOR_GL=gpu` and that the log's `gpu-renderer` line names the
  real GPU. A lane on its own still renders in SwiftShader.
- The harness has a stall watchdog (25 minutes, exit 124). A job with no output for 30 minutes is hung: stop it
  **by PID or script name, never by session id** (`claude.exe` carries the session id), and release its lock.
  Never stop a job that is slow but still moving.

**Cloud lanes (vast.ai).**
- Machines go on and off with demand. Keep one on while verifies are queued or due within the hour, and stop it in
  a real lull: `harness.py cloud off --machine N`, then `vastai stop instance N`. **Never destroy a machine.**
- Renting needs the owner's yes with the price.
- Git-ignored pieces and bundles don't reach the cloud machine. A cloud-only failure gets re-run locally before
  anyone calls it real.

**Disk.**
- Worktrees cost 2-11 GB each. Ask the owner before removing one.
- **Never message a session whose worktree was removed.** Waking it re-creates a 5-8 GB worktree: a broadcast to
  25 sessions once filled the disk mid-verify. Check `get_session` and `Test-Path` on its folder first.
- For read-only work, a `GIT_LFS_SKIP_SMUDGE=1` worktree takes about a minute. Pull only the LFS files the task
  needs.
- Fresh worktrees hold LFS pointer files, so textures build black. Run `git lfs pull` on `tex/` first.

**Branches.**
- Every session commits on its own branch, in its own worktree.
- Never `git switch` the main checkout: other sessions are editing it.
- Stage only your own files.

**Approvals.**
- A push needs the owner's yes in the pushing session.
- A merge into `main` or a gallery publish needs the owner's word.
- Meshy or OpenAI credits: confirm the spend before each run.
- Archiving a session or deleting anything: confirm first.

---

## 7. Starting, briefing and closing a session

- **Start** only on the owner's word.
  - Use a fresh session for a self-contained task. Use a fork when the task leans on a short conversation.
  - Read-only work can share a checkout. Anything that writes gets its own worktree.
- **Brief:**
  - the files and area, the branch to start from, and what done looks like;
  - which verify to run, on which lane, with `KRATOR_GL=gpu`;
  - "don't push";
  - who to hand to (integration, the master, the coordinator).
- **Report:** what's true now, the commit or branch, what's unverified, and any decision for the owner, as one
  question with its choices.
- **Follow-ups** go to the session that has the context (`SendMessage` to its `local_…` id), not to a new session.
- **Close:** when its branch is merged and nothing is pending, archive it, but only once the owner agrees.

---

## 8. Handing off to integration: the knowledge sweep

Bugs found in one region are usually waiting in the others. So a hand-off carries what was learned, not only
commits, and the sessions still at work pick it up from the shared branch while their own work is in flight.

**When a session hands work to integration, it also collects:**
- **tips:** what worked (a check, a probe, a tool flag, a faster loop);
- **pitfalls:** what wasted time or nearly shipped a fault;
- **bugs:** each one found, with its cause, the fix (commit), and *where else it could live* (other builds, kits
  or regions with the same pattern), even if it only fixed it in its own area.

It writes them where every session will read them, in the same hand-off commit:
- the relevant **skill's** reference (`.claude/skills/character-modeling/references/pitfalls.md`, the
  `painting-to-3d-world` skill's notes; rebuild the `.skill` zip when a skill changes);
- the **area's** docs: a module's `README.md` or `KNOWN_ISSUES.md`, a build's `KNOWN_ISSUES.md`, `TODO.md`
  ("Ride along with the next all-builds rebuild") for a fix that should reach every build;
- a short **"Learned"** list in the hand-off note, so integration can check each item lands.

**Integration** merges these with the code, resolves duplicates between sessions (one entry per bug, listing every
place it was seen), and says in its wave report which lessons came in.

**Every session still working refreshes from the integration branch** after each merge wave it is told about, and
when it starts a new phase:
- fetch the shared branch and read what changed in the skills, `KNOWN_ISSUES.md`, `TODO.md` and the module READMEs
  it uses (a `git diff <last-seen>..<branch> -- .claude/skills '**/KNOWN_ISSUES.md' TODO.md` is enough);
- check its own in-flight work for each new bug pattern, fix what applies, and say so in its next report;
- record the commit it last refreshed from, so the next refresh reads only what's new.

The coordinator tells every working session when a wave with new lessons lands. Sub-sessions get the lessons
through their domain session's brief.

---

## 9. Lessons, in short

- A rebuild of one build after a `core/` change left 29 pages stale. Rebuild everything that takes a shared change.
- Taking one side of a folder in a merge dropped the other side's work. Replay changes file by file.
- A relayed "yes" doesn't authorise a push. The owner answers in the pushing session.
- Watchdog timeout lines counted as "progress", so hung jobs looked alive. Progress means a page finished or a file
  changed.
- `clips.json` and `anims.glb` collide between animation rounds. The second to merge rebuilds `anims.glb`.
- Git-ignored outputs (character pieces, kit packs, gen bundles) are the usual cause of "works here, fails there".
- Scale-model edits never merge. They queue and re-run.
- A session that has been idle for hours may have been cut off mid-turn by an app restart. Check `isRunning` and
  `lastActivityAt`, and send a "resume" with the next steps written out.
- A session started by another session can't start sessions while the owner is on Remote Control, even when the owner
  types "start X" in it. A turn begun by another session's message can't start one either. A region master that must
  start sub-sessions should be one the owner opened; otherwise the owner starts them in the desktop app.
- A merge can silently drop scale-model edits from the rasters: d2fb77100 lost edit 44 and 5.1e45. After every merge
  that touches `tools/scale-model`, check the model's edit ledger against the rasters and `node --check` its `src/`.
  Binary and one-line files (rasters, `model.json`, `defRegs`/`defSetts`) take one side whole: check each against both
  parents (`git rev-parse <rev>:<path>`). The repair that held (3adc14964): cell-by-cell raster repair, a by-id three-way
  merge of record lists, a separate key. `tools/scale-model/README.md`, "Pitfalls and tips", has the rest.
- Check a distance-based request against the model before passing it on as an edit: "15-19 km north" of Erehwon is an
  island, not the shore.
- The full set of Godot kit packs (79) is in `krator-stage8\godot\data\kits`, not `krator-integration-2`. A fresh
  worktree that runs Godot tests needs them and the character pieces hard-linked in.
- Two systems reacting to one combat signal (`fighter_down`) need one owner per phase: the fight while it runs, the
  captives keeper after.

**From the 2026-12-03 sweep** (`docs/archive/SWEEP-2026-12-03.md`):

*Merging.*
- Generated files (dist pages, tex packs, `build-inputs.json`, `page-packs.json`) take either side, then rebuild. Never
  hand-merge them.
- `git merge --no-edit` skips `tools/commit.py`, so the merge commit has no Co-Authored-By line. Use `git merge
  --no-commit`, then `commit.py -F`. `commit.py` takes 2+ minutes on a merge commit: run it in the background.
- The merge into `godot-unity` was clean; onto Integration 2's line the same branch had 33 conflicts. Recipe: rebuild the
  generated pages, re-record page packs, replay the scale-model edits.
- Git can miss a semantic conflict: the limb branch deleted `depth()` that the props branch's bow code still called, and
  two branches declared `fV` in one scope. After merging parallel animation branches, run both labs' `verify.py --assert`.
- In conflicts on `pitfalls.md`, `clips.json` or `make_pieces.py`, keep both sides and widen the rule; regenerate the
  anims once, after every branch is in. Write conflict output as UTF-8 on Windows.
- An earlier merge can keep a stale copy of work brought over by hand (the Bus Wizard's slider smile instead of the Grin
  morph from b050c8aef). When work was copied across before the real merge, compare those files key by key.
- The lab the owner reviews is built from `origin/main`; local `main` was 278 commits behind. Branch from `origin/main`,
  or from the branch the published lab was built from. A branch behind `main` needs `main` merged before a PR.

*Page packs, test_all and the baseline.*
- `page_pack.py record-drawn` rewrites `page-packs.json`, a build input, so the page goes stale again. Order: build,
  record-drawn, build again, `check_stale` (1c51a7fb9).
- `test_all` modifies `godot/data/sim/south_integration_sim.json` while it runs: `git checkout` it before committing.
  `test_all.py --from <step or text>` resumes a run; stopping its PID gives exit 255, not a test failure.
- `port_baseline --write` refuses on a dirty tree. When the only dirt is untracked Godot `.uid` files, `--force` is safe;
  for a few pages, `--update <pages>`.
- A verify probe can pass a broken input: the plug station's core verify probe passed a test disc at 0,0 against the
  wrong ground height. Re-run the core guard tests after any change to a probe.

*Worktrees and tools.*
- Run `git worktree list` first: a worktree can vanish between turns. A worktree removed by cleanup leaves a folder git
  no longer sees as one, and git walks up to the main checkout, so `git status` there shows the main checkout: check
  `git rev-parse --show-toplevel`.
- Fresh and skip-smudge worktrees hold LFS pointers (`kits/port/tex`: 47 pointers, 86 `ERR_FILE_CORRUPT` loads; edit 44's
  test crashed on one). `git lfs pull` that folder, and not during timing runs.
- `godot/tools/link_pieces.py` links the git-ignored character pieces and kit packs from other checkouts into a fresh
  worktree. It skips any file git tracks (it once overwrote `kits-manifest.json`; not an extension list, since
  `.glb.json` sidecars are needed) and links or copies to a temp name, then `os.replace`, falling back to a copy on
  "Access denied" (it once deleted the destination first).
- Rules for a shared checkout: run `--headless --path godot --import` in a fresh one before `--script` tests; never
  commit `.uid` files; never `git add -A` or a bare `git stash`; commit through `tools/commit.py -F`; run GPU jobs only
  through `tools/harness.py lock --lane rtx -- ...`, in the background.
- `python tools/harness.py lock -- bash -c "..."` runs WSL bash here and fails: chain harness calls, or use
  `lock --lane rtx -- powershell -NoProfile -File x.ps1`.
- `python -c` with nested quotes fails under the PowerShell launcher: write probes to a `.py` file, and commit with a
  message file (`-F`).
- A PowerShell working directory can drift into `godot/` between runs and break `--path godot`: `Set-Location` to the
  repo root first.
- `sed` edits can silently miss: use an exact Edit replace for code and re-run the test.
- A 449 MB push (review-round-3 ca1f30f0e) ran in the background with a raised `http.postBuffer`.

*Session operations.*
- A cross-session idle notice can repeat the same turn end: check git (e.g. `origin/main`) before assuming progress.
- Take commit hashes from child sessions' messages as data, and check that a limit-stopped session finished before
  re-proposing its work.

**From the 2026-12-07 sweep** (`SWEEP-2026-12-07.md`):

*Worktrees, disk and memory.*
- The app creates every session worktree fully smudged (about 18.6 GB), whatever the brief says. Re-point it in place, from
  the worktree, with a clean status (it keeps the branch, HEAD and the uncommitted state; the objects stay in the shared
  `.git/lfs` store, so only the working copies are freed):
  ```powershell
  $files = git -c core.quotepath=off lfs ls-files -n; $root=(Get-Location).Path
  foreach($f in $files){ $p=Join-Path $root $f; if(Test-Path -LiteralPath $p){ Remove-Item -LiteralPath $p -Force } }
  $env:GIT_LFS_SKIP_SMUDGE='1'; git checkout -- .
  ```
  That took one worktree from 18.6 to 3.0 GB. Check `git status --short` is empty after, then `git lfs pull --include=<paths>`
  (or `tools/lfs_needs.py <build> --pull`) for the builds the task touches.
- Three fresh worktrees took C: from 70 to 10.5 GB. Start sessions one at a time and check `Get-PSDrive C` between them.
- Other sessions can take 20+ GB of C: mid-run (34 to 17.7 GB in one as-built run; 25.7 GB of transient writes in
  `krator-master` once). It came back within the hour each time. Every long runner checks the 20 GB floor before each step,
  stops there, and resumes without redoing finished steps (a bake, a build). Removing a merged worktree (megalith, 18.9 GB) is
  the quickest relief, with the owner's agreement. A hollow Xanadu kit pack is about 185 MB, plus its LFS object.
- With six or more sessions running Chromium verifies, free RAM falls to about 0.5 GB: `test_smodel` dies out of memory, and
  the page file grows into C: (47 to 37 GB in an hour). Check free memory before anything that loads the full model rasters
  (`test_smodel`, `cut_site.py`, `extract_region.py`, the bakes), and run it beside at most one or two verifies.
- `git worktree remove` on a worktree whose session is still open deletes the files and unregisters it, but the empty folder
  stays while that session holds it as its working directory.

*Lanes.*
- Two lanes is not two free lanes: other sessions' as-built runs, verifies and Godot jobs queue on the same locks. A 10-minute
  as-built run took 70 with the wait; a 44-page verify took over 2 hours. Budget for it, and run `tools/harness.py lanes`
  before deciding a job is stuck. The 25-minute stall watchdog is per job, not per wait.
- Chromium verifies take `--lane auto` (`KRATOR_GPU_LANE=auto`) unless the timing must be comparable: an `arc` queue waited
  behind a 45-minute as-built job while `rtx` was nearly free. Keep `rtx` for the Godot runs that need it; Godot shots can take
  `arc` with `--gpu-index 1`.
- Before asking for a GPU probe while the queue is long, read the source: most "why is it empty" questions are answered by the
  programme and the catalog's `rooms` and `type`. A small `harness.py` probe that rays named meshes answers "is the slab at the
  plan's height" in about 2 minutes, against about 20 for an as-built rerun.
- The harness's page `size` is a string (`'800x600'`), not a tuple: a probe that died on it after taking the lock lost a
  lane slot.

*Rebuilds and reach.*
- Run `python tools/reach.py <file>` before changing a shared file, and believe it over your guess: `kits/interiors/src/30-programs.js`
  and `kits/interiors/sets/post-apoc.js` each reach 99 builds (546 pages), `kits/qiblai/src/89q5f` 8 builds and 45 pages,
  `biomes/xanadu`'s 55 16 builds, `kits/xanadu/extra/88r` six build commands (the default `settlements/xanadu` build alone is
  four pages). A fix inside the kit, or a world-side wrapper (core/world's `49` reaches 3 builds), keeps the reach small.
  `reach.py` under-reports what a bundle's glue reaches (it named a few pages; Hook, Screamers and Span grew too).
- To see which pages hold a shared piece, `Select-String -List -Quiet` its key over `*/dist/*.html`, printing names only, never
  the text (the tea table: 43 of 1,713 pages, against 90 builds that read the catalog).
- Run a rebuild list through one runner, one build at a time: it logs exit and time per build, checks C: free space before each,
  and stops at the 20 GB floor (101 builds took about 2 hours). Feed it `check_stale --commands` minus the deliberate holds, then
  run `check_stale` again for the dependents (a second pass caught one or two each round). Then
  `python tools/verify_all.py --all --workers 2 @list`. Order matters: Longsong's `bake_interiors.py` (about 7 minutes under the
  rtx lock) before its build, then `export-godot-sim.js`, then the Godot tests. Edit a shared catalog source before a round
  starts: an edit while a bake runs makes it stale before it is written.
- `python tools/check_stale.py` prints "N findings, M over the baseline" and each FAIL's cause; `--commands` lists every finding,
  baselined or not. DOCS-ONLY findings are not failures.
- Editing a build's `build.py` after building makes every verify of its pages print STALE PASS: rebuild before verifying.
- Regenerate `PORT.md`/`INDEX.md` only where they exist (`if (Test-Path "$b/INDEX.md") { make_index.py $b }`): a new INDEX.md
  is a listing change and makes the build STALE (nine kits, 12-07).
- A kits/ancients rebuild in a skip-smudge or CRLF worktree shows about 150 modified files, most of them pointer or CRLF noise:
  diff each one and stage only the pages whose sources you changed.
- A page's diff may be `main`'s staleness, not your change: Voth's page grew 47 KB on a rebuild with no Voth change. Check the
  page against its sources on `main` before blaming your change. When the committed page is an LFS pointer, compare with
  `git show HEAD:<page> | git lfs smudge > $env:TEMP\x.html` (a plain `git show` gives the pointer).
- Merging `main` can push a page over its cap without the branch adding much (Beacon: from 40 KB under to 50 KB over). Restore
  the page from HEAD and report it rather than raising a cap on someone else's build.

*Merging.*
- Generated conflicts: check every unmerged path is generated (`/dist/`, `build-inputs`, `build-manifest`, `PORT-BASELINE`,
  `PORT.md`, `INDEX.md`, `interiors-bake.json`), take one side (`git checkout --ours -- <paths>`), and rebuild once. When several
  branches that reach the same shared sources are queued, merge them all, then run one consolidated rebuild.
- Find real source collisions against the last `main` both sides merged, not the merge base: `git diff --name-only <main> HEAD`
  and `git diff --name-only <main> MERGE_HEAD`, then `git diff HEAD MERGE_HEAD -- <overlap>` (empty: the same bytes).
- Check a peer branch's stated base before merging (`git merge-base --is-ancestor <base> origin/main`): the hero-outfit branch's
  "on origin/main 3b0f25237" was an unpushed branch six commits on.
- `PORT-BASELINE.json` after several `-X ours` merges: merge it key by key, three ways (merge base, ours, theirs:
  `git show <rev>:PORT-BASELINE.json`); where both sides changed a page, the committed page's sha256 decides. Then
  `--update` only the pages rebuilt on purpose.
- Bringing in another session's scale-model edit by cherry-pick: take this branch's side of the generated pages, build-inputs
  and PORT-BASELINE, and take a data commit's files whole (`git checkout <sha> -- $(git show --name-only --format= <sha>)`) so a
  generated `region.json` is never auto-merged.
- Fragment numbers clash when two branches add fragments in parallel (`85i` twice in Longsong; `88v` in kits/xanadu/extra):
  the build order then hangs on the name. List the folder on `main` before naming a fragment, and rename with `git mv`.
- `git checkout HEAD -- <path>` during a merge also resets that path in the index: copy files aside to A/B a test instead.
- After a merge of `main`, the commit-time staleness test for kit packs dates every kit (82 of 87 read stale). Re-export only
  the kits whose sources the merge diff names (`tools/kit_pack.py --export-glb <kits> --variants 1`).
- `.uid` files: `main` tracks 401 of them. A branch that commits its own script's `.uid` follows the repo's practice; "never
  commit `.uid`" is about the stray untracked ones Godot writes. Don't strip a branch's tracked ones out of a merge.
- `git add` of a long file list in one call can stage only part of it: count `git diff --cached --stat` before committing.

*PowerShell and tools.*
- PowerShell variable names ignore case: `$r` in a loop overwrote `$R` (the root) and two verifies silently didn't run; `$L`
  and `$l` nulled a loop's own array. Use distinct names (`$reg`, `$Root`).
- Monitor commands run under bash, not PowerShell (a PowerShell command exits 2 at once). Don't `tail -f` a log a PowerShell
  runner appends to: Windows locks it, every `Add-Content` fails, and the log shows line 1 though the builds ran.
- PowerShell 5.1 `Set-Content -Encoding utf8` writes a BOM: write a message file with
  `[IO.File]::WriteAllText($path, $text, (New-Object Text.UTF8Encoding $false))` and a full path.
- `ConvertTo-Json -InputObject @(@{...})` with one element writes an object, not an array: a one-shot `--shot-batch` then
  sat idle until the watchdog killed it (two lost runs, about 1.5 h). Write `"[" + (ConvertTo-Json $h) + "]"`.

*Session operations.*
- The owner's rule of 2026-12-07: a branch session runs targeted checks (the lints, its node tests, rebuild and verify of
  what it reaches, `port_baseline.py`); only the integration session runs the full `test_all`, which is serial, has no partial
  mode and runs every node test even with `--no-build` (five sessions running it at once spent hours each).
- A message to a busy session can time out (300 s) undelivered: write the brief to a file too.

**From the 2026-12-08 sweep** (`SWEEP-2026-12-08.md`):

*Rebuilds, reach and the baseline.*
- `python tools/port_baseline.py` lists the CHANGED pages: `--update` exactly those, then run it again for 0 differ. In a
  skip-smudge worktree filter its output for `CHANGED|updated|differ` (it prints hundreds of "NOT BUILT HERE (LFS pointer)" lines).
- Find a change's real reach from the built pages (`Select-String -List -Quiet` over `*/dist/*.html`, names only) and from the
  builds' `build-inputs.json` (`core/hamlet/rooms/rooms.json` is read only by settlements/longsong and openworld/oidong-highrift).
  To list the builds that take a file but not its dependency, diff two `tools/reach.py` outputs.
- Some builds have extra page commands a plain `build.py` skips (kits/xanadu `--halls` and `--temples`, the kits/ancients
  targets): list the pages you expect to change and diff the list against `git diff --name-only` after the round.
- A kits/ancients `--target` build writes `build-inputs.json` short, and its verify reads STALE PASS until one full kit build:
  do a full build before committing. `python tools/build.py kits/ancients --help` runs the full build.
- `check_stale` UNRECORDED on a build whose two targets write one page: compare the page's hash after each target before
  assuming the record is stale.
- `tools/lfs_needs.py <build> --pull` fetches a build's inputs, not its built page: a skip-smudge worktree rebuilds before a
  verify or an as-built run.
- After a history rewrite on `main`, re-base in a new worktree (`git worktree add -b <new> <dir> origin/main`), re-apply only the
  source edits and rebuild there; pages built on the old base are stale wherever `main` moved a shared input.

*Runs and lanes.*
- One background chain script per round: probes on `harness.py lock --lane arc`, then the verifies on `auto`, each step to its
  own log, with a summary log of exit codes and a done-file; a second chain can wait on the first's `DONE` line. A step can exit 1
  with no output: check each step's log length and the output files' timestamps, not just the last exit code. A Voth cycle
  (build, query, verify, as-built, baseline) is about an hour.
- A probe's `harness.verify_page(query=...)` takes the query as given: it needs its leading `?`.
- Run `python tools/harness.py` from the worktree root: a PowerShell `Set-Location` into `godot/` persists, and the harness then
  exits 2 with no output.
- Godot shot runs exit 255 for leaked RIDs at exit even when every shot saved: read the "Saved" lines.
- Hold `window._hostPending` while a page's bakes run so the harness waits for them.
- The 20 GB floor tripped twice mid-round and free RAM sat at 0.7-1.1 GB through an edit 52 round: gate every step, check free RAM
  before test_smodel and each build, resume with `-From`.

*Merging and committing.*
- Before handing a branch over, `git merge-base --is-ancestor <yours> <theirs>`: Theodiga's branch already held the arcologies
  one, so integration needed only one branch.
- Restore many generated files in one `git checkout -- <list>` (one call per file: about 4 minutes for 177).
- A merge refused because of untracked files `main` now tracks: `git diff --no-index` them first; if identical, move them aside.
- After a commit, `git status` can still list about 64 files as modified (CRLF `build-manifest-*.json`, LFS pages from stale stat
  data): `git diff --numstat` / `git diff --name-only` is the truth. `git add -u` normalises the CRLF-only manifests; `git checkout`
  the ones with no numstat diff.
- A commit that takes an LFS page can outrun the 2-minute tool timeout and finish in the background: check `git log -1` before
  retrying.
- Auto mode refuses a `git checkout <file>` that drops uncommitted work: revert by edit.

*PowerShell and tools.*
- `>` and `*>` write UTF-16 (or a BOM): a patch saved that way fails `git apply` ("patch does not apply"), and logs break grep
  monitors and `json.load`. Write patches with `git diff --output=<file>`; redirect logs through `cmd /c "... > log 2>&1"`, or read
  with utf-8-sig.
- `git archive | tar` fails in PowerShell: use `--format=zip` and Expand-Archive.
- `python -c "..."` with nested quotes (an apostrophe in the text) breaks under PowerShell 5.1: write a scratch `.py`, or use Edit.
- Measuring a worktree with `robocopy /L` took over 10 minutes; `[IO.Directory]::EnumerateFiles` took seconds (3.8 GB).
- An archived session cannot be messaged, by name or id, and unarchiving re-creates its worktree: send the note to the brief's
  author.

*From the integration round (2026-12-08, `claude/merge-1205`).*
- Prove whose red it is before fixing: smudge `main`'s page beside yours (`git show origin/main:<page>` piped to
  `git lfs smudge <page>`, in Python for bytes, saved as `dist/_main_<page>`), run its verify (about 20 s), delete the copy.
- Merge a peer's scale-model branch by bytes: where `main`'s file equals the branch's own base commit's
  (`git rev-parse HEAD:<f>` against `<base>:<f>`), take the branch side whole; a region re-cut of the same edit takes the branch
  side too; README, test and `.gitignore` conflicts that are two independent additions resolve as a union.
- A push that uploads GBs of LFS objects can fail "cannot lock ref" because `main` moved meanwhile: merge `main` and push again
  (the objects are already up, so the retry is quick).
- `openworld/east-abyss`'s `build-inputs.json` carries a local edit no branch commits: leave it out of rebuild lists, and save and
  restore it around `git merge` (the merge refused to start over it).
- `Get-Content -Raw` in PowerShell 5.1 reads UTF-8 as cp1252: a round trip mangles every non-ASCII character (commit.py's
  MOJIBAKE check caught it in `kits/zeijani/src/99-host-take.js`). Edit with Python `open(p, encoding='utf-8', newline='')` or Edit.
- A command that `cd`s outside the session's folders resets the shell's directory for the next one: `Set-Location` to your
  worktree at the start of each command.
- The arc lane takes jobs beside rtx (the owner, 2026-12-08: "we can also use arc lane"): `harness.py lock --lane arc` with
  `KRATOR_GPU_LANE=arc`; to move a queued job, stop its waiter and requeue it on arc.
- A "ready to merge" message says how the owner opens the work (which scene, page or flag).

**From the 2026-12-16 sweep** (`SWEEP-2026-12-16.md`):

*Committing in a shared checkout.*
- `tools/commit.py` commits whatever is staged, including another session's staging: fd99774b3 (bandit outfits) swept in
  32 staged files (a Twins merge resolution), and d540e2d31 (the fx-shaders merge) swept in civic-orders files. Abort unless
  the index is empty before you stage; stage explicit paths; compare `git diff --cached --name-only` with your list (after
  `git merge --no-commit`, with the merge's own files, `git diff --name-only <merge-base> <branch>`) and abort on anything
  extra; grep the staged diff for the secret pattern; stage, check and commit in one command. (sweep 2026-12-16,
  bandit-outfits, rebuild-triage, integration)
- Other sessions' merges and aborts reset uncommitted edits: the kit-port session lost five files twice (12-14, 23:09-23:12)
  and the water rollout 15 edits; both replayed them from the transcript. Commit after each change and before any long run.
  (sweep 2026-12-16, kit-ports, water-rollout)
- `.git/index.lock` held by another session's git clears in about a minute: wait and retry. In a worktree the lock is in its
  gitdir (`krator-master/.git/worktrees/krator-stage8/`), not in `krator-stage8/.git`. (sweep 2026-12-16, bandit-props)
- Before a hand-off, look for stray root files (`git status --short | Select-String '^\?\? [^/]+$'`): a helper's
  output-redirection slip left an empty `build_outlaw_trailside_kits.py` in the repo root. (sweep 2026-12-16, bandit-props)
- Detect a file's line ending before a scripted edit: Python `open(p, 'w')` writes CRLF on Windows, while the water files
  are LF. Write with `newline=''` or bytes (godot-worldbuilding pitfalls §42). (sweep 2026-12-16, rebuild-triage, water-rollout)

*Merging.*
- Preview a merge without touching the tree: `git merge-tree --write-tree --name-only HEAD <branch>` (exit 0 = clean), plus an
  overlap check of the branch's files against `git status --porcelain`. (sweep 2026-12-16, integration)
- "Is this branch already in?" by content, not subject: `git cherry HEAD <branch>`, and per file `git rev-parse <branch>:<f>`
  against `HEAD:<f>`. claude/bandit-outfits' W0-W3a had landed squashed as ec3ce2c38 under another subject. (sweep 2026-12-16,
  integration)
- A merge that adds a `class_name` (fx-shaders' KAurora..., build-quality's KratorGltfNames, shader parity's
  KratorHorizonMarch) breaks every session's Godot runs ("Identifier KFoo not declared" in dependants; xanadu_open for about an
  hour) until `godot --headless --path godot --import` refreshes the untracked `.godot/global_script_class_cache.cfg`. Queue the
  import on a lane in the same breath as the merge. (sweep 2026-12-16, integration)
- Build a ratchet baseline from the union of the worktree's and krator-stage8's git-ignored exports, and run the full check on
  krator-stage8 before calling a branch mergeable: build-quality's first baselines came from its own worktree's GLBs, and wave
  3, spot-checked on 3 kits, missed viridian. If a ratchet jumps on one kit, check `fsutil hardlink list <file>` and the mtime
  first: hard-linked kit GLBs were written through from other worktrees until 733d55ef0 (godot-worldbuilding pitfalls §42).
  (sweep 2026-12-16, integration)

*Lanes, processes and parallel agents.*
- The GPU lanes queue behind other sessions: a head-render job waited about 3.5 h on rtx, and rtx often queues up to an hour.
  Commit the sources before queuing renders, budget shot rounds for the wait, stop a stale queued job of yours by its id rather
  than let it hold a slot, and never wrap a lane job in `timeout` (it kills the job while it is still queued). (sweep
  2026-12-16, bandit-outfits, rebuild-triage, water-rollout)
- `python tools/harness.py lock --help` does not print help: it queues for a lock. Stop it by its task id. (sweep 2026-12-16,
  bandit-outfits)
- Before stopping a process a peer names ("pid 9224, if it's yours"), walk its parent chain (`Win32_Process` ParentProcessId
  and CreationDate, up to the launching shell): that one was another session's test. (sweep 2026-12-16, kit-ports)
- Briefing many parallel builders: a shared scratch brief kit (`native-common-rules.md`: lanes, one-command commit, manifest =
  HEAD + own entry, scratch prefixes; `native-kernel-api.md`; a follow-ups file every report appends to, worked later as one
  fix pass) let 10+ agents run at once. Prefix scratch files with the pack name (two agents' `manifest_mine.py` collided and
  one was lost), and brief "run_in_background; never a foreground wait over 2 minutes" (a pack agent was cut off mid-run by a
  10-minute foreground wait). (sweep 2026-12-16, rebuild-triage)
- Two sessions sharing a registry: a props contract in the shared notes folder (each leader's hold, every id, grips, the files
  each session owns) let the outfits session wire four leaders to the props session's ids with no renames; and each helper
  wrote its own files (two part modules plus a driver that merges their manifests and registers once), so no two writers
  touched `godot_native_props.json`. (sweep 2026-12-16, bandit-props)
- Time the old default with an env override in the same session before claiming a perf change: `KRATOR_VRAM=bptc` 49 s
  against the new default's 14 s. (sweep 2026-12-16, rebuild-triage)

*The sweep and the skills (section 8).*
- A sub-session may be unable to write `.claude`, `.agents` or `.codex/skills` (its permission mode refused them), and a skill
  edit a peer asks for goes through only on the owner's word in the writing session, not a relayed request. Write the lessons
  into a root `HANDOFF-*.md` with a ready-made skill section and let a session the owner answers in fold them (69523188a did
  for the kit ports). (sweep 2026-12-16, bandit-props, kit-ports)

*The exe.*
- After copying packs into the exe folder, check parity by MD5 against krator-stage8, pairing each `.glb` with its
  `.glb.json`; don't trust file dates. (sweep 2026-12-16, kit-ports)
- A kit pack re-exported before its kit's last commit ships stale (metropolis 4 minutes before b6fc9bfbc; salt-thirsters
  before its textures were wired): before an exe build compare each kit's `git log -1 -- kits/<k>` time with its GLB's mtime.
  (sweep 2026-12-16, integration)
- In the exe folder `git checkout` refuses over local edits even when they equal the target: compare `git hash-object <f>`
  with `git rev-parse <target>:<f>`, and where equal `git checkout -- <those paths>` first. Never `git checkout -- godot`
  there (the owner's local mods). (sweep 2026-12-16, integration)
*Disk and worktrees (sweep 2026-12-17).*
- Start worktrees pointer-only (`GIT_LFS_SKIP_SMUDGE=1`): a light worktree is about 5.4 GB, a full one about 24 GB, and two
  full ones on 12-16 left C: at 22.9 GB. To shrink one, delete its unmodified LFS files, then check them out with the smudge
  skipped (`git -c "filter.lfs.smudge=git-lfs smudge --skip -- %f" -c "filter.lfs.process=git-lfs filter-process --skip"
  checkout -- <paths>`, the master's `repoint-lfs.ps1`, to move into `tools/`); a plain checkout skips stat-matching files
  and frees nothing. Then `git lfs pull --include=` only the sets a shot needs. (master-handover)
- Removing a worktree can leave an empty folder ("Permission denied") while a process holds it; `git worktree prune` clears
  the record and the folder goes once the holder closes. (master-handover)

*Merging (sweep 2026-12-17).*
- A branch holding a checkout's leftover work is cut from current main and handed over within days: the master's holding
  branch, based 11-09, hit 140 conflicts, nearly all older snapshots or regenerated outputs (PORT.md, retired pages) where
  main's side was right. Sort a wide conflict set by three-way content first (does the branch add lines main lacks, line
  endings ignored?), then hand-merge only what is left. Rules files (CLAUDE.md, GODOT-PLAN.md) merge line by line, never
  one side whole. (master-handover, integration)
- A private pack's files must never enter a public branch's history, not only its tip: before merging a branch that moved
  packs into the submodule, scan every blob the range adds against `tools/licensed_manifest.json` and the packs' folder names
  (the 12-17 scan: 2,655 blobs, 0 hits). A bought addon vendored in place (`slash_vfx`) is rebuilt out of the branch's
  history before the merge. (integration)
- Every merged branch brings its learned note (this section's format) and proposed skill updates; the integration session
  folds them before the push. (owner, 2026-12-17)

*Rebuilding a branch without a path (sweep 2026-12-17).*
- To take a private pack out of a branch's history without touching the checkout: per commit, `read-tree` into a temporary
  index, `git rm --cached` the path, `write-tree`, then `commit-tree` with the same author and dates; compare the tip trees
  outside the path. Then delete the old branch locally so it can never be pushed. (fx-shaders)
- A source change ships with its kit's own page only: a branch that also commits every rebuilt downstream page from an old
  base turns them into dozens of conflicts (the fauna branch: 56 of 58). `reach.py` lists the rest for whoever rebuilds
  them. (fauna-gaits)

*Briefs (sweep 2026-12-17).*
- A camera spot in a brief is the HUD's region name and `Scene` x/z (the shot job's frame), with height, time of day and a
  screenshot path; a spot in the local `Cam` frame sent the dusk-mist session to the wrong valley. (master-handover,
  dusk-mist)

---

## 10. Rules added 2026-12-03 (owner-approved)

These came from what went wrong while coordinating Stage 8. They apply to every session from now on.

1. **Git-ignored build output lives in one shared store.** Character pieces, Godot kit packs and gen bundles are
   written to one store outside the worktrees, filed by content hash, and every worktree hard-links from it (or the
   output goes into LFS, decided per kind). Removing a worktree must never lose work. Until the store exists, a
   session that makes such output names where it is in its hand-off, and the coordinator checks for outputs held in
   only one worktree before any cleanup. (2026-12-03's cleanup deleted 1.9 GB of pieces held only in
   `zealous-wiles`.)
   A reader of git-ignored output falls back to tracked data when it is missing, never to nothing; a test that needs
   the output says so in its first failure. Example: Esper's furniture subset `godot/data/esper/props/` (rebuild with
   `python tools/vehicles_pack.py --export-glb catalog-props --only <keys> --out godot/data/esper/props`, keys in
   settlements/esper/PLAN.md) is optional; `es_interiors.gd` and `party_yard.gd` read the tracked
   `godot/data/vehicles/catalog-props.glb` without it. (Before 2026-12-04 `party_yard.gd` had no fallback: a fresh
   checkout's eating corner was empty, and seats_test and captives_test failed and hung.)
2. **Integrate in small, frequent waves on one trunk.** `main` is the only trunk. Side lines (`godot-unity`, a
   stage branch) merge into it at the next wave and don't live on for weeks; Stage 8 ended 1,500 commits ahead,
   which made its merge a project of its own. Waves run every week or two. An all-builds rebuild is kept for changes
   to `core/`, the catalog or a vendored kit.
3. **Closing a session is part of finishing it.** A session is archived at hand-off, once its branch is merged
   (with the owner's agreement as standing practice). A registry file, `SESSIONS.md` at the repo root, kept by the
   coordinator, lists what is running: session, branch, worktree, the files it owns, its state. The coordinator
   prunes against it every week. (2026-12-03 found 314 open sessions and 181 worktrees.)
4. **Long jobs outlive their session.** Verifies, rebuilds and cloud runs start as their own processes, writing a log
   and a heartbeat file (`harness.py` lanes already do). A watchdog script, not a session, stops a cloud machine after
   a set idle time. An app restart can then neither kill nor hide a job. (Integration 2 once sat dead mid-turn for
   7 h while a cloud machine billed.)
5. **Contracts are data, and checks enforce them.** The measurement table (section 5), the one event vocabulary
   shared by animation, sim and audio, and the sim's parameter table and tuning ledger (2c) are each one registry
   file. `test_all` fails on: an action with no clip; a clip event with no cue; a prop or seat with no socket; a
   settlement off its peers without a ledger entry. A **parity test** checks that three.js and Godot, reading the
   same records, give the same results.
6. **Standing approvals for low-risk steps.** The owner may grant standing approval for named low-risk steps (for
   example, "merge into godot-unity once its tests pass"), written down in this file with the date. `main`, the
   gallery, pushes, and anything that costs money stay one yes at a time, given in the session that acts.
7. **State lives in files; models fit the work.** A long-lived master keeps a short **State** section at the top of
   its `PLAN.md` (what's done, what's in flight, the next three steps, open decisions), updated at every milestone,
   because its conversation will be summarised and lose detail. Mechanical work (archiving, rebuild triage, verify
   sorting, inventories) runs on a smaller model; design and integration stay on the strongest one.
8. **Sign-off has a deadline.** The Sim master (and any master asked to sign off) answers by its next turn. If it
   hasn't, the build goes ahead with the mechanic behind a switch, and the master settles it at integration.

---

## 11. Where things stand, 2026-12-03

- **Stage 8:** on `origin/main` at `af55b100f` (merged with main's 26 Menagerie commits). The gallery is republished
  from it as 22 parts (`gallery/README.md` on `claude/stage8`, `51ae8d856`).
- **The machine, cut to four jobs on the owner's word:** Antigravity on Oidong/Xanadu, Gemini's garments folding into
  `godot-unity`, Integration 2, and the Battered Isle open-world port. 305 sessions archived.
- **Next goal: the Xanadu sphere,** fully playable in Godot. Its master and sub-session handouts are in
  `openworld/xanadu-sphere/handoffs/`. The master (`local_c6d0c1ee`) is **paused** on the owner's word ("fold all the
  work back upstairs"); its branch `claude/xanadu-sphere-master-599cdb` (`edcb9ce92`, unpushed) holds `00-MASTER.md`'s
  State and Answers, the briefs and `HANDOVER-2026-12-03.md`. Sub-session 06 is owed a start (owner said start;
  `briefs/06-brief.md`), 01 is held. Integration owes four region re-cuts after scale-model edits 46-48.
- **Later on 2026-12-03:** local `godot-unity` is `cdd953abb` (Battered Isle, then zealous-wiles' combat: morale,
  stamina, stealth, wounds, needs, the ability bar, the Test Wizard), unpushed. Integration 2 has taken Battered Isle and
  edits 46-48 onto `claude/merge-godot-unity` and merges `cdd953abb` after its test_all. Known Godot fails on
  `godot-unity`'s own tip: `seats_test` (4) and `godot_native_kits_test` (2), likely git-ignored data.
- **Left open for the next all-builds rebuild:**
  - the hamlet test's ~40 new wood-use words (the fix would reach 609 pages);
  - the missing biome fragments on 206 pages (MINSET);
  - `check_cells --strict`;
  - the 64 dependencies between builds listed in `MODULARITY-PLAN.md`.
- **godot-unity:** carries the mech seats, the crater fire, carry-the-fallen and captives (wired into Esper), the
  kilt fixes and the Bus Wizard. The owner asked on 2026-12-03 for it to be merged into `main`; that merge is
  Integration's (about 106 conflicts, 66 of them generated pages and builds' records, plus the scale model's twelve
  rasters and `model.json`, which re-run rather than merge).
- **Already in `godot-unity`** (checked 2026-12-03): Fits' kilt hem fix `c8d214e30`, the cape and kilt crowd tier
  `claude/charming-lumiere-119702`, the Oidong valley `claude/oidong-godot`, combat `claude/zealous-wiles-500c7d`.
  Other unpushed branches are listed in the coordinator's memory index.
