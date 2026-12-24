# Hand-off for Gemini: four test failures on main (2026-12-05)

Each bug below already fails on `origin/main`. A fix is done when its test passes and nothing else that passed before now fails.

## Setup

1. **Wait for the rebuild.** Don't start until the coordinator says the integration session's all-builds rebuild has finished. You share this PC's memory and disk with it.
2. **Make your own worktree from `origin/main`.**
   ```powershell
   git fetch origin
   git worktree add -b gemini/main-test-fixes ..\krator-gemini-bugs origin/main
   ```
   - Leave every `.claude/worktrees/*` folder and `krator-stage8` alone. Claude sessions are working in them.
   - Leave `krator-master` alone as well. It's on a stale branch with others' uncommitted files.
3. **Import once.** In the new worktree, run Godot's import step once before any test:
   ```powershell
   & "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot --import
   ```
4. **Running a test:**
   ```powershell
   & "$env:USERPROFILE\Downloads\Godot_v4.7.2-stable_win64_console.exe" --headless --path godot --script res://tests/<name>.gd
   ```
5. **Before you change anything,** run each test once to record the failure you start from.

## Rules on this PC

- **Memory:** run only one Godot or browser job at a time. On 2026-12-05 the PC blue-screened (an NVIDIA driver crash) when several GPU jobs ran together. Later that day RAM ran out and the Windows page file grew to 47 GB.
- **GPU lock:** any GPU render goes through `python tools/harness.py lock --lane arc -- <command>`.
- **Disk:** check free space on C: before big writes. Stop if it falls under 20 GB.
- **Killing processes:** kill a stuck process by its PID only. Never kill by name or by a session id; other sessions' processes look the same.
- **Git:** commit on your branch, one commit per bug. Don't push, and don't merge into main. The coordinator merges.
- **Repo rules:** read `CLAUDE.md` first. In particular:
  - write numeric defaults as `x == null ? d : x`;
  - draw randomness from `KRAND`;
  - don't copy infrastructure into a build.

## The bugs

### 1. The royal howdah turns 11 degrees in one step
- **Test:** `godot/tests/wheeled_test.gd`. On main it passes 61 checks and fails 1: "most turned in a step 11.05 deg".
- **Where:** `godot/krator/wheeled.gd` and `godot/krator/caravan_spawner.gd`.
- **What happens:** `jimjam_royal_howdah` swings 11 degrees in a single step at a square corner of its route. The test sets a lower limit for the most a vehicle may turn per step.
- **What to fix:** look at how the caravan route's corners are smoothed, or at the turn rate for long-wheelbase vehicles. Bound the turn per step for this vehicle without slowing every other vehicle.
- **Do not** raise the test's limit.

### 2. Skywatch news and unrest each fail one check
- **Tests:** `godot/tests/skywatch_news_test.gd` (12 pass, 1 fail) and `godot/tests/skywatch_unrest_test.gd` (14 pass, 1 fail).
- **Start by:** reading the failing check's message, then the Skywatch sim layer it exercises (`sw_sim_layer.gd` and the news and unrest code beside it).
- **What to fix:** first decide whether the test or the code is out of date. If it's the test, change it only when a recent commit clearly moved the behaviour on purpose; say which commit in your commit message. Otherwise fix the code.

### 3. Encounter rate on the Qiblai road
- **Tests:** `godot/tests/xanadu_party_test.gd` (76 pass, 1 fail) and `godot/tests/xanadu_travel_test.gd` (74 pass, 1 fail).
- **What happens:** the failing check reads "Tin-Skulls met now and then on the Qiblai road". Over 200 hours the party meets them only once.
- **What to fix:** find where road encounters are rolled for the Qiblai road and why the Tin-Skulls' rate is so low. It could be a weight, a road id that doesn't match, or a time-scale mistake: needs secPerMinute is the day's seconds per minute times timeScale 6. Bring the rate back to "now and then", which is what the test asserts.

### 4. Mech crew: four walker-pilot checks
- **Test:** `godot/tests/mech_crew_test.gd`. It passes 18 checks and fails 4, all about walker pilots.
- **What to fix:** read the four failures, find whether the walker-pilot seat or mount moved (riding and party code changed recently), and fix the cause.

## When you're done

- **Re-run:** each fixed test, plus the neighbouring tests you might have touched (`party`, `party_combat`, `mount`, `ride_cars` and `game_mode`, run one at a time).
- **Write up** a short note beside this file, `HANDOFF-GEMINI-BUGS-RESULT.md`. Give:
  - each commit id;
  - each test's pass and fail counts before and after;
  - anything you couldn't fix, and why.
