# Hand-off: what the Sandial packs teach, as work for Krator (2026-12-16)

**To:** the master build session. **From:** the asset-pack review (`claude/handoff-asset-packs-review-42d97e`).

The owner, 2026-12-16: "make handoff on this and results of the sandial analysis and send to master build session to
start sessions with proper worktree". "This" is job A below, which was the open question when the owner answered.

**In short:** two of our arena pieces have seats that cannot see the fight, so fix those first (job A). Then try
composed, lamp-lit rooms (B) and dressed streets and squares (C) in Erewhon, and build one working arena in Godot (D).
A is running. B can start. C waits for B, and D waits for A. Four ideas from the World Menagerie (M1 to M4) were added later.

## Read first

- The full study is `ASSET-PACK-NOTES.md`, in this worktree only. It and this file are committed on this
  review's branch, not on `claude/merge-1205`. Read them at
  `C:\Users\travi\Documents\krator-master\.claude\worktrees\handoff-asset-packs-review-42d97e\`. The sections wanted are
  "Five more of Sandial's packs", "Rome and Meridian-9" and "Outdoor scenes, and arenas" (ideas 20 to 39).
- Ideas 1 to 19 are a separate job: the build-quality session did waves 1 to 4, and the rest are in
  `ASSET-PACK-QUALITY-PLAN.md` on `claude/merge-1205`. Nothing here repeats them.

## Worktrees

- **Branch from `claude/merge-1205`**, at 38ed9b737 when this was written. `origin/main` is 51 commits behind it. Do not
  branch from this review's branch: it is 178 commits behind.
- **Watch the disk.** C: has 56.9 GB free and the floor is 20 GB. Two recent light worktrees are about 5.4 GB each. Create any new one pointer-only (`GIT_LFS_SKIP_SMUDGE=1`) and pull only the sets a job needs; a full one is about 18.6 GB.
- **Job A needs no new worktree.** Build-quality-checks (`local_1d6cf82c-c4b5-4575-a248-08eeeb156b5f`, worktree
  `gallant-joliot-46263a`) is idle, its work is merged, and it wrote the checks job A extends. Its branch is 72 commits
  behind `claude/merge-1205` with none of its own, so it fast-forwards.
- The kit packs are ignored by git. The 98 current ones are in `C:\Users\travi\Documents\krator-stage8\godot\data\kits`.
  Hard-link the ones a job needs instead of copying them. The exporter on `claude/merge-1205` is safe with that (733d55ef0);
  older copies of `tools/kit_pack.py` write through the link into every other worktree.
- `C:\Users\travi\Documents\krator-integration-2` is not a git checkout now. Do not start work from it.

## What the study found

The scenes are made by AI-written scripts. Rules build the walls and ground, and nearly every piece of furniture and street
dressing is a written position, improved by rendering, looking and changing the numbers.

1. **Krator does not lack pieces; it lacks composition and light.** Our placer puts 17.9 pieces in 100 m2, and the packs
   12 to 31. Ours stand alone at fractions of the room, all square to it. Theirs come as groups in metres (table, two
   benches, the meal, a lamp above) round one focus seen from the door.
2. **Light does more than furniture.** The packs have 6 to 14 lights per 100 m2 in the medieval and steampunk rooms, and
   our placer 2.7. Nine pieces look like a finished room once each lamp gives light.
3. **Godot rooms miss a layer:** nothing is placed on table tops or hung from ceilings, and two rooms of a kind match.
4. **Streets are dressed in bands** from the house front (wall, stools and kiosks, stalls, kerb, road), then in layers
   above head height. Squares are rings round an open middle, with a landmark ending the view.
5. **Where Krator is ahead:** terrain and distance, reachable rooms, doors that open, beds for sleepers, real crowds and
   fights. Keep all of those.

## The jobs

### A. Arena seats, and a sight-line check (ideas 34, 33). Running in build-quality-checks.

| Piece | Places with a view of the sand | Cause |
|---|---|---|
| `voth_bldg_arena` | 10 of 297 | `kits/catalog/krator-master-buildings-voth.js` line 846: tiers step inwards as they rise |
| `iz_anc_arena` | 4 of 130 | line 260 of `77z-iziz-style.js`: each tier is 2 m high at its inner edge and drops behind |
| `voth_scrap_arena` | 52 of 52 | sound; thin wedge gaps between bench blocks |
| post-apoc `arena` | 57 of 72 | mostly sound |

- **Voth:** turn the bowl over, low at the sand and high outside, and close the gaps between blocks. Keep the pavilions,
  flags and 77 m lot.
- **Iziz:** raising the outer edge of each tier instead of the inner should do it; that has not been tried. The line is in
  both `kits/ancients/src` and `settlements/iziz/src`, so change both. `settlements/iziz/src/78u-iziz-arena-ix.js` reads
  the present shape (`tierAt`, the aisles, the gate passages), so it must change with it.
- **The check:** along several lines from the sand outwards, find each flat spot with headroom, put an eye 1.2 m above it,
  and cast to three points at chest height over the sand. Fail a piece where most cannot see. Leave out roofs and ledges,
  which my count included. Mesh fencing counts as clear. Ratchet it like the other checks. Cover the other places people
  watch from: `iz_alt_amphitheater`, `iz_amphitheater`, `xa_amphitheatre`, `jj_amphitheater`, `abyss_amphitheater`,
  `yn-arena-ringcourt`, `mc_elder_council_pit`, `hyk_amphitriton`. None of these was measured.
- **Done when:** both pieces pass, packs `voth` and `iziz-capital` are exported again, the other checks hold
  (`iz_anc_arena` has entries in `kits/below-floor.json` and the coplanar baseline), and shots from a seat and from the
  sand have been looked at. Both sources reach many HTML pages (`tools/reach.py`): do not rebuild those; tell the rebuild-triage
  session (`local_467985bd-0749-436c-8f13-c1fbe48506ca`).

### B. One composed room kind in Erewhon (ideas 20, 21, 22, 25, 27). Can start.

- Take **one** room kind; the teahouse (`TEAHOUSE_ROOM` in `godot/xanadu/xa_furnish.gd`) suits it. Give table rows an
  "attached to" form: metres from a host piece, with each group's own rug. Add a seed from the lot's id that picks between
  layouts, and a few degrees of turn on loose pieces.
- Add table-top and ceiling pieces. Xanadu's catalog has few, so a laid table, a tea service and hanging lanterns are needed
  first, each as one mesh. Build them from the catalog. Meshy costs credits and needs the owner's yes.
- Light it from a small table: piece, flame height, strength, colour. `godot/krator/lamp_pool.gd` already shares 48 lights
  among the nearest lamps. Measure the frame cost.
- **Keep** the records the sim reads (`plan_lot(...)["beds"]` in `godot/erewhon/er_sim_layer.gd`), and doors and walking
  lines clear.
- **Overlap:** `claude/theodiga-province-6f9ec8` adds six lines to `_rooms_into` in the same file and is still working. Tell it.
- **Done when:** the owner has the same two eye-level shots before and after (from the door, and from the focus looking
  back), and `xa_furnish_test.gd` and `erewhon_test.gd` pass. Other room kinds wait for the owner's view of these.

### C. One dressed street and its square in Erewhon (ideas 31, 32, 38). After B.

- It edits the same file as B (`plan_streets`), so give it to B's session.
- First measure one street as it stands: pieces per 10 m of frontage, by band. The kits' own buildings already carry awnings
  and stalls. The packs' market streets ran from 2.2 to 11 pieces per 10 m of one side.
- Then a written list for each trade: what stands at the wall, in front and at the kerb. Goods come from the lot's trade and
  follow `godot/krator/CARGO.md` (real amounts in real containers). Signs use Krator's scripts, with no English. Both ends
  of every line or cable are fixed to a real wall.
- The square: one landmark to end the view, an open middle, seats and lamps round it, stalls facing in.
- Keep the sim's spots clear: `plan_streets` takes them as an argument (`SIM_SPOTS`).

### D. One working arena in Godot (ideas 35, 36, 37). After A.

- Use `voth_scrap_arena` (`kits/sw-arcology/voth-scrap.js`): its seats work and its sand is 18 m across. Build a
  scene of its own. Putting it in a town is the owner's choice.
- **Bring the crowd and timetable first**, from Voth's old build: `settlements/voth/src/78j-life-arena.js` has eight
  weighted match-ups, beasts, and a crowd that fills, reacts and empties. Empty stands look dead however well decorated.
- Godot already has the fights (`godot/creature_arena.gd`, `godot/krator/kdojo.gd`), a crowd module
  (`godot/krator/sim_crowd.gd`), the beast cage (`ironwood_arena_beast_cage`), the portcullis and gong
  (`drum_cauldron_arena_portcullis_rig`) and gladiator clothes.
- **Each fight sets its own stage:** a beast hunt brings up rocks and brush, a duel clears the floor. Pieces arrive by lift
  or gate before the bout and leave after, outside a clear fighting circle.
- From Rome's arena: two gates facing each other, the box midway and the only thing in its colour, a layered sand wall,
  banners at even steps. Add what it lacked: real stairs to the seats.

### Later, not for a session yet

Ideas 23 (room focus), 24 (walls planned in bays), 26 (signs of use), 28 (composition checks in `tools/asbuilt`), 29 (wall
run test), 30 (soft ground seams) and 39 (roofs by use). Take them up once the owner has judged B and C.

## Added later: four ideas from the World Menagerie

The owner, 2026-12-16, after my review of its last nine commits (15 November to 15 December): "send the ideas to the
master session". The pages were read, not run. Their source is under `host/WorldMenagerie/` on `origin/main`. Take the idea
and rewrite it for Godot; nothing in Krator may import from `host/` (`tools/check_insulation.py`).

### M1. Props that follow the hour, weather and season. Part of job C.

- `src/paradise/props.js`: one row a prop, giving where it goes, when it shows, how it moves and its parts. "When" is a
  list of conditions (night, rain, winter, market day) that must all hold. Each placement is seeded from (row, index), so
  adding a row moves nothing else.
- I found no general system like it in Krator's Godot towns. For C: awnings while the market is open, lanterns from dusk,
  covers in rain.
- Goods on show still come from the sim, never from a row. Use `core/rand`'s Godot twin for the seed, and show or hide whole
  groups rather than rebuilding them.

### M2. Seasons that show. A job of its own.

- `src/mthood/season.js`: one day of the year drives the snow line, flowers, autumn colour, leaf fall, lake ice, sunrise
  and the odds of each weather.
- Krator has the parts but nothing joins them. `godot/shaders/foliage.gdshader` reads the globals `season_dry` and
  `season_flush`, and no game script sets either (checked at ee668e400; `SHADER-PARITY.md` says the same). The setter is
  `KSeason.set_globals` in `godot/tests/clock/kseason.gd`, a copy of `core/clock`'s made by `godot/tools/sync_core.py`. The
  game needs it outside `tests/`.
- Only three exported stations carry leaf season options (Firebliss east, glass and vale), so plants need them too. The
  Xanadu flora export carries none.
- `k_snow_line`, set by `xanadu_open.gd` since ee668e400, is a ready place for a moving snow line.
- Start with one biome. The shader-parity session owns these files: ask it first.

### M3. Every street lamp lights what stands near it. A job of its own, in the open-world towns.

| Town | Street lamps | Lamps given a light |
|---|---|---|
| Pher | 115 | 23 |
| Erehwon City | 89 | 28 |
| Thalaba | 69 | 23 |

- The counts are from each `town-laid.json` and its `add_lamp_lights`, not from a running game.
- `src/paradise/town.js` and `paradise.js` paint every lamp as a soft disc into one map of the town. Walls, trees and ground
  read it at night for about one texture lookup. It ignores walls and casts no shadow, so fade it out with height and keep
  real lights near the player.
- It does not belong in C: the standalone Erewhon scene (`godot/erewhon.gd`) has no street lamps. C needs some first.

### M4. A street check for every town. A small job of its own.

- `src/paradise/town.js` counts buildings standing on a road and streets that end in nothing. Both must be zero.
- `audit` in `godot/isles/is_wards.gd` already finds dead ends. Make it shared, add the building test, and ratchet it like
  the other checks, so today's faults are recorded and only new ones fail. A street may end at a door, a gate or the
  town's edge.

### For reference

- `src/silo/levels.js` has a concrete list for idea 26, signs of use: floors worn pale towards doors, walls dark at hand
  height, soot over lamps, patched panels.
- `src/dyson/yard.js`: one product can be followed through every machine, which suits `godot/krator/CARGO.md`.
- `src/undertow/`: one storm record drives the waves, foam, waterspouts and drifting rafts. It could suit the Ring Sea.

## Rules that bind every job

- **Ideas only.** No code, mesh, texture or picture from a bought pack goes into the repo, and no session needs to open
  one. The archives and my renders of them stay outside.
- Godot is the target; no HTML twin. Every Godot run, headless too, goes through `python tools/harness.py lock --lane <arc|rtx|auto>`,
  at most two at once. The GPU queue was long when this was written.
- Judge looks from GPU shots that someone has looked at, never from a passing test alone.
- If a surface has no good texture, ask the owner. Commit with `tools/commit.py`; merging and pushing follow the usual route
  through the integration session and the owner.

## What was not checked

- The sight lines were measured on the packs in `nifty-turing-11112c`, by a Blender script of mine that can be cleared at any time
  (`C:\Users\travi\AppData\Local\Temp\claude\s\010514363726\scratchpad\tools\sight.py`). The two faulty source lines were
  confirmed on `claude/merge-1205`.
- No Krator room or street was rendered beside the packs', and no frame cost was measured.
- Drum's Cauldron, the finished Iziz and Voth city arenas and Ys's arena were not measured.
- Several outdoor scripts of the packs were counted but not read; the notes list them.
