# The audio design session: first handout

A **domain session**, not under the Xanadu sphere master: it serves every region (architecture doc, section 2e, its
charter; read that first). The Xanadu sphere is its first big customer; its asks are in `09-CONTENT-ASKS.md`, "Audio".

## State

*Updated 2026-12-03 by the audio design session (branch `claude/audio-design-398b7e`).*

- **Done:**
  - **The directors in Godot** (step A7): `core/audio/kcue.gd`, `ksoundscape.gd`, `kmusic.gd` read the same records as the JS
    (combat-cues.json, `data/soundscapes.json`, `data/music.json`) and match it bit for bit. `kaudio_test.gd` (headless, silent,
    about 2 s, in `tools/test_all.py`'s Godot list) checks 78 cue runs, 128 blends, 39 call sequences and 6 seeded music days
    against `golden-audio.json` (written by `export-godot.js`), each part with a negative.
  - **`kcombat_audio.gd` on `KCue`** (owner, 2026-12-03): the game picks variants, pitch, gain and voice caps through
    `KCue.fire`, so the lab and the game choose the same. New check 7f in `test_combat_headless.gd` holds it to the golden
    (26 cues x 24 plays, 0 off); the suite passes 113/113. Variant choices changed: 289 of 520 picks (20 plays a cue) differ
    from the old hash; one-variant cues are unchanged, except that voice-capped long clips (`energy_burst_charge`: 11 of 20)
    now refuse a play over their record's `maxVoices`.
  - **The event vocabulary, draft 1.2** (`core/audio/data/events.json`): 108 events and all 165 activities, each with a cue or a
    named reason; 26 wired combat cues and the planned ones with catalogue candidates or a gap. `test-events.js` (15 checks)
    enforces it. **Co-owned: waiting on the Sim master and the animation side.**
  - **Erehwon's soundscape** (`data/soundscapes.json`): the lake, the bazaar, and `xanadu.erehwon.city`, the city's **public
    signal** (owner: no voiced call, "bells or horns instead"): `world.hours.signal` fires `sfx.city.signal` at dawn (6, seven
    strokes), noon (12, three), dusk (18, seven) and the night watch (21, one), heard across the city.
  - **Procurement list** (`core/audio/PROCUREMENT.md`): 24 gaps (P-TEMPLE-4 is the signal's great bell and horns). Free clips
    (CC0 / CC BY) found for most of them and held in the intake folder, **not ingested**: the list for the owner is
    `krator-audio/intake/2026-12-03-claude-audio-design/FINDS.md`.
  - **The owner's audition (2026-12-04):** 59 of 63 kept, 105 catalogue clips after cutting multi-sound takes into their
    sounds and levelling every clip to -20 LUFS; wired as candidates in 32 cues and in Erehwon's soundscapes (the bazaar's
    crowd, the city's bells; `sfx.city.signal` now the great bells). `PROCUREMENT.md`, "Kept 2026-12-04", says what each gap
    still owes. Intake allows cuts of one take to share its source page (`cutFrom`, `cut` in `catalog.js`). The walking,
    shuttle and vendor takes are cut too (48 one-shots by onset, the cleanest kept, parts needing over +28 dB dropped).
- **Known failures, not this branch's:** `node core/audio/test-audio.js` "source page and creator" (five clips without them)
  fails on origin/main too; its "known category" check fails here only until origin/main's 2ba46901d (the owner's category
  mapping) is merged. `morale_test` and `combat_status_test` stop on script errors on this branch's base as well.
  `kparty_combat.gd` plays `punch_heavy`, a key combat-cues.json lacks (silent).
- **In flight:** nothing.
- **Next three:** (1) the owner's ear on the boosted, hissy clips (PROCUREMENT.md) and on the cut one-shots;
  (2) the emitters: the Sim master agreed all five (2026-12-04, in `events.json` draft 1.2 with payloads: `morale.routed` once per
  band, `raid.alarm`, `raid.gate.shut` on the gate's own close, `armour` on the hit report with the harm model, `door.opened` /
  `door.closed` from KDoor on the Godot worldbuilding line; the sim owns the hours signal's schedule, the soundscape its sound),
  none emitted yet; the animation side's contact marks are still owed (no animation session exists yet); (3) a Godot audio host (players and buses for KCue,
  the soundscape mixer and signals, the music commands) and wiring Erehwon's soundscape into 02's build.
- **Open decisions (owner):** none open; the hissy boosted clips (PROCUREMENT.md) are worth a listen.

## First work

1. **The directors in Godot** (plan step A7): KCUE, KSOUNDSCAPE and KMUSIC read the same exported data as the JS ones;
   a parity test on cue choice; silent and fast headless.
2. **One event vocabulary** (rule 10.5's registry) with the animation session and the Sim master: clips' contact
   events, actions, hazard and weather states, raid and fight states. Every event has a cue or a named reason not to.
3. **Gaps in the catalogue:** crowds, markets, chant, temple, monks; Xanadu music presets (none in `music.json`).
   Procure through intake with licences and credits; clips go into the repo only once a build uses them.
4. **Hand cue sets and soundscapes to the region builds** with the events they listen for; the builds wire them in.

## Rules it keeps

A sound hangs on an event, never a timing guess; the owner's audio rule (2026-11-09: the lab and `core/audio` in the
repo, the clips only when wired).
