# As-built fixes still to do (hand-off, 2026-12-08)

## What is already done or in flight (not part of this hand-off)

- **On origin/main:** Longsong; the monasteries (the Red Monastery, the Azure Dream, the Beacon, the Tempest); Erewhon's citadel;
  Arckibuz's 66 doorways (c3a23b153); the as-built checks K1-K6 and N1-N6.
- **Waiting for integration** (local_b0cec2bc, queued, awaiting the owner's yes):
  - Drum, Torus, Strongbow and Theodiga today: `claude/quizzical-heisenberg-e025de` 6f5265dbc, which contains da5827759.
  - The Iziz governor's palaces (Talia, Marr, Pylon, the Vernacular, Iziz's own): `claude/iziz-palaces-asbuilt-83a1b1` 554ca2a6d.

## Common to every session below

- **Start from origin/main** (ab63cb262 or later), in a fresh worktree:
  1. Turn its LFS files back into pointers: `powershell -File C:\Users\travi\.claude\krator-mods\stale-jobs\Repoint-Lfs.ps1 -Path <worktree>`.
  2. `git lfs pull --include=` only what the build needs.
- **Rerun the tool first and work from what is still there.** The reviews were read on dfee8f43c or e28e98461. Run
  `$env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc -- python tools/asbuilt/asbuilt.py <page> --adapter <name> --out <build>/asbuilt`.
  The adapter is named in each review.
- **Fix in `src/` and `targets/` only.** Rebuild every build a shared change reaches, then:
  - `python tools/port_baseline.py`;
  - `verify.py --assert`;
  - rerun the tool.

  A fault is done when its findings are gone from the rerun. Rewrite REVIEW.md as fixed or still open, with reasons. Commit
  only REVIEW.md, findings.json and FINDINGS.md from `asbuilt/`, never the sheets.
- **Add a build-time check where one fits,** so the fault cannot come back: KDOORCUT for uncut doors, the N2 storey-y check.
  Expected failures go in `tools/asbuilt/checks_expected.json`.
- **Machine rules:**
  - One build, browser or Godot job at a time, on the local lanes only (arc or rtx; the cloud lanes are off).
  - Stop if C: has under 20 GB free.
  - Kill processes by PID only.
  - Don't run the full test_all.
  - Commit only your own files, with the Co-Authored-By line, via `-F` from a BOM-free file.
  - Don't push. Report the branch and tip to integration and to the Master Build Session (local_1d4ea2d9).
- **Questions for the owner** go through the Master Build Session, as one question with options.
- **Run the sessions one at a time,** for disk: each fresh worktree is about 3 GB after the re-point.

---

## Session A: Voth's cantons (DONE 2026-12-08: `claude/voth-asbuilt-fixes` 564bb78c2, unpushed, sent to integration)

Left open: 28 Palace rooms cut off, and 8 terrace exit tunnels through raised garden bands, which wait for the owner's word.
See `settlements/voth/asbuilt/REVIEW.md` ("The rerun") and `settlements/voth/KNOWN_ISSUES.md`.

The brief is `C:\Users\travi\AppData\Roaming\Claude\side-session-notes\local_00c15f93-c833-427f-8c39-db2f9ce2e74a\asbuilt-voth-brief.md`.
It covers:
- the dado band crossing 5,083 doorways in the Palace and the Temple;
- the Ancestry's 53 doorless rooms;
- ceilings 0.68 m low;
- the Palace blueprint overlapping its halls;
- the N1 and N2 hooks to wire.

Keep out of `core/city/` and Voth's layout fragments `15` and `30`-`35`. Check the page against the 16 MB cap after the
rebuild.

## Session B: the towns. Highlands, Opal Ford, Jimjam, Dalab, Qiblai, Strongwall

In order of what a player meets:

1. **Opal Ford's page does not load** (`settlements/opal-ford/asbuilt/REVIEW.md`). It throws `require is not defined` at
   `kits/qiblai/src/89q6a-qb-mod-record.js:12`: the page takes `kits/qiblai/src` whole but not core/modhouse. Xanadu's
   `build.py` adds core/modhouse only to the `scrap` and `modular` targets (`TARGET_FILES`). As a result `OF_IX` is never
   defined and the town has no interiors.
   - Check origin/main first: this may be fixed already.
   - The fix is either core/modhouse on Opal Ford's target, or a fragment that does not fall back to `require` in a browser.
   - Then run the tool on the page for a first real review.
2. **Highlands: the street doors are not cut in the drawn outer wall** (`kits/highlands/asbuilt/REVIEW.md` section 0). 252 doors
   run "into a wall", 233 of them ways out, meeting mesh 0.15-0.82 m beyond (median 0.35). Only 19 of 829 rooms are reached.
   - Affected: the Republic and Rus houses, inns and izbas, and their `_reclaimed` twins.
   - Cut the shell at every planned door, as Xanadu's 69e6 does.
   - Highlands takes core/furnish: after the change run `node core/furnish/test-furnish.js` and
     `python core/furnish/fingerprint.py` on the five builds that take it.
3. **Jimjam's landmarks** (`settlements/jimjam/asbuilt/REVIEW.md`). These doors are not cut:
   - the Court of the Sun's door between the benches;
   - the School of the Eye's lecture-hall street door;
   - the poor house `lot.17513`, which cannot be entered;
   - the caravanserai's taproom.

   Check 90-jj-interiors' door placement against the landmarks' drawn walls (0.3 m off the line). Also: drawn ceilings far
   under the records, from the zenana and the oracle to the Raja's Eye's rotunda and vault.
4. **Dalab's storey heights** (`settlements/dalab/asbuilt/REVIEW.md`). The drawn storeys miss the plan: 9.26 against 7.8,
   upper 13.21 against 12.2. 38 of 41 "over a void" pieces sit there. The N2 check should catch it once fixed.
5. **Qiblai's city** (`settlements/qiblai/asbuilt/REVIEW.md`). Some types' shells are read as not drawn on their lots. The
   review splits this into the tool's part (classify) and the build's part (a type whose exterior is never drawn). Settle which
   it is before fixing.
6. **Strongwall** is sound: 57 of 57 rooms reached, no uncut doors. Only a few spots on the keep's upper floors read 0.7-2.55 m
   off. Low priority.

## Session C: the Ancients kit's sites, Arcoforte and Cascade

These sites are big and their pages are slow. Rerun with `--index-per-unit`.

1. **Stonebow: the plan has no way between storeys** (`kits/ancients/targets/stonebow/asbuilt/REVIEW.md` section 1).
   - 5,808 of 5,912 rooms are cut off. Each plate's `core` room (35-ai-plates.js `ends`) stands over no other core.
   - Either stack the cores, or record stairs between plates in `AIK.sites[].plan`.
   - `kits/ancients-interiors` plates are shared: rebuild every build they reach.
2. **Arcoforte: whole blocks with no way in** (`kits/arcoforte/asbuilt/REVIEW.md` section 1).
   - Only 155 of 788 rooms are reached, mostly the rotunda; the west and east cities are cut off whole.
   - The plates keep no stairs, so core links are inferred; check whether the fix is in the plan or in the adapter.
   - Also the door gap at `75-af:323` (kits/arcoforte KNOWN_ISSUES).
3. **Arcodiga: every plate's door to the corridor** (`>corr`) sits 0.06 m off the record's door line. This is Arckibuz's section
   1 fault: reuse the pattern of Arckibuz's fix c3a23b153.
4. **Arckibuz, the 130 findings left after c3a23b153** (kits/ancients KNOWN_ISSUES):
   - The pit's crop bays and stores hall have 106 ways out onto the unplanned pit: record the pit as a room or route.
   - The community ring's corridor `akb.comm.ring0.corr` has its drawn floor 2.25 m under the record.
   - The 366 "shell inside" findings are the kit's columns and machinery, not faults.
5. **Hill** (`kits/ancients/targets/hill/asbuilt/REVIEW.md`):
   - 241 ways out onto the unclaimed gallery (the open double-height street): record the gallery as a room.
   - Sparse fittings (2,526): about one per 10-21 m², against the catalog targets of 7-12.
   - The 3,672 "shell inside" findings are the deck.
6. **Cascade** (`kits/cascade/asbuilt/REVIEW.md`):
   - 60 ways out onto unclaimed space under the upper decks or glass roofs (decks 5, 6, 7, 9, 11 and 13).
   - The apse rooms of deck 1 under a 2.4 m void.
   - The door gap at `56-av:175`.
   - The 39 corner overlaps are planner rounding; low priority.

## Session D: what Brief 2 left open (after integration merges 6f5265dbc)

Start from the merged tip, not from origin/main, until the merge lands.

- **Drum:** 73 "not opened" doors are left. 60 cuts were held back where a cut would leave the wall in pieces: those need a
  different shell piece.
- **Torus:**
  - The catwalks and hoist landings are still drawn about 1 m over the plan (review section 5).
  - Sections 3 and 4 are open.
  - The plan's named rooms (the 44 tether decks, the foot arcade flats) are not laid as slabs. **This is the owner's call on
    how far to go:** ask first.

## Suggested order

A (Voth), then B (towns), then C (the Ancients sites), then D once Brief 2 is on main.
