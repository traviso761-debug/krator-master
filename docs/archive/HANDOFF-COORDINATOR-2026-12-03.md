# Coordinator hand-over, 2026-12-03

From the build coordinator (`local_30a719b9`), closing on the owner's word ("wrap everything up with a bow so I can
start a new coord session, clean up and start with a fresh worktree"). Read `HANDOFF-SESSION-ARCHITECTURE.md` first;
its section 11 is the state of the project. This note is the state of the sessions and branches.

## The lines

| Branch | Tip | On origin? | What |
|---|---|---|---|
| `main` | `af55b100f` | yes | Stage 8 (gallery republished from it, 22 parts) |
| `godot-unity` | see `git log` (after `94d192fa5`) | origin is behind | every Godot branch so far: Battered Isle, zealous-wiles' combat (`cdd953abb`), the Xanadu sphere master's work (`94d192fa5`), this note, the architecture doc |
| `claude/merge-godot-unity` | `1c51a7fb9`+ | no | Integration 2 merging `godot-unity` into `main`, in `C:\Users\travi\Documents\krator-stage8` |
| `claude/salvage-main-checkout-1203` | `649666171` | no | the main checkout's loose files (294) at wrap-up, on `a1e202d37`; most have equal or newer copies on the merge line. Compare before taking any |

## Sessions

- **Integration 2** (`local_b0cec2bc`, works in `krator-stage8`): test_all running on the godot-unity merge. Then:
  merge `godot-unity` again (`cdd953abb` combat, `94d192fa5` Xanadu sphere, this note); the **four region re-cuts**
  after scale-model edits 46-48 (xanadu-lake-shore, xanadu-north-shore, xanadu-oidong-highrift, the Azure Dream's
  region); then ask the owner, in that session, to push `main`. Known Godot fails on `godot-unity`'s own tip:
  `seats_test` (4), `godot_native_kits_test` (2), likely git-ignored data.
- **Xanadu sphere master** (`local_c6d0c1ee`): paused; its work is in `godot-unity`. Restart the sphere from
  `openworld/xanadu-sphere/handoffs/00-MASTER.md` (State at the top) and `HANDOVER-2026-12-03.md`. Antigravity's audits
  and the Abora report are in `handoffs/notes/`.
  - **Sub-session 06** (party, combat, modes): the owner said start; not started (a session started by another session
    cannot start sessions over Remote Control). Brief: `handoffs/briefs/06-brief.md`. Start it from a session the owner
    opened. **01** (terrain) is held by the owner; its brief is `briefs/01-brief.md`.
- **Map edit session** (`local_bf163a02`): edits 46-48 done and merged (`claude/abora-1203`). Next free key 5.1e49.
- **scifi** (`local_5a54bc3f`, worktree `zealous-wiles-500c7d`): merged into `godot-unity`; nothing left.
- **sim + host** (`local_6bdc9861`, worktree `bowl-site-plans-ed1578`, `claude/esper-godot`, merged): two uncommitted
  files, `godot/data/characters/comments.json` and `core/charactermodels/donors/anims/t2m_draw_water.glb`.
- **Battered Isle open world port** (`local_fa56e65f`): merged (`e24fec4a6`); worktree `krator-batteredisle` clean.
- **Gemini garments** (`krator-garments`, `gemini-garments`): Gemini's; leave it alone. One uncommitted file
  (`MASTER-SCOPE-INDEX.md`).
- **Animation posture adjustments** (`local_282077e5`): pinned; the owner unpins it to archive it.

## Knowledge sweep

`SWEEP-2026-12-03.md` holds the tips, bugs and pitfalls of the seven sessions closed at this wrap-up, with the short
list of open bugs at its top. Folding them into the skills and docs (its table says where) is owed.

## Not yet decided by the owner

- No Sim master or audio design session exists yet (architecture doc 2c, 2e). Their first handouts:
  `openworld/xanadu-sphere/handoffs/10-SIM-MASTER.md`, `11-AUDIO-DESIGN.md`.
- Xanadu sphere, for later: save/load and a fast-travel rule in game mode (06).

## Machine

- All six vast.ai instances are stopped (never destroy them).
- Folders git no longer sees as worktrees (empty, locked): `C:\Users\travi\Documents\krator-integration-2`,
  `.claude\worktrees\dreamy-davinci-30f3c1`. Safe to delete by hand once no session uses them as a working folder.
- The coordinator's older notes (reports, shot sheets) stay in
  `C:\Users\travi\AppData\Roaming\Claude\side-session-notes\local_30a719b9-d82f-4715-95f6-757d7eb76af5\`.
- Memory (`~/.claude/projects/C--Users-travi-Documents-krator-master/memory/`) is current to this note.
