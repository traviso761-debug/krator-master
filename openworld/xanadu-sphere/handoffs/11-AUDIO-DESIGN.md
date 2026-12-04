# The audio design session: first handout

A **domain session**, not under the Xanadu sphere master: it serves every region (architecture doc, section 2e, its
charter; read that first). The Xanadu sphere is its first big customer; its asks are in `09-CONTENT-ASKS.md`, "Audio".

## State

*Updated 2026-12-03 by the audio design session (branch `claude/audio-design-398b7e`).*

- **Done:**
  - **The directors in Godot** (step A7): `core/audio/kcue.gd`, `ksoundscape.gd`, `kmusic.gd` read the same records as the JS
    (combat-cues.json, `data/soundscapes.json`, `data/music.json`) and match it bit for bit. `kaudio_test.gd` (headless, silent,
    about 2 s, in `tools/test_all.py`'s Godot list) checks 78 cue runs, 128 blends, 39 call sequences and 6 seeded music days
    against `golden-audio.json` (written by `export-godot.js`), each part with a negative. `kcombat_audio.gd` is untouched and its
    suite passes (112/112).
  - **The event vocabulary, draft 1** (`core/audio/data/events.json`): 106 events (fight, contact, hazard, weather, raid, zone,
    world) and all 165 activities, each with a cue or a named reason; 26 wired combat cues and 93 planned ones with catalogue
    candidates or a gap. `test-events.js` enforces it. **Co-owned: waiting on the Sim master and the animation side.**
  - **Erehwon's first soundscape** (`xanadu.erehwon.lake`, `xanadu.erehwon.bazaar` in `data/soundscapes.json`), catalogue clips
    only, by hour, rain and wind; listens to `zone.erehwon.lake` / `zone.erehwon.bazaar`, `world.hour`, `weather.*`.
  - **Procurement list** (`core/audio/PROCUREMENT.md`): 23 gaps (crowds, voices, chant, temple, foley, beasts, weather, Xanadu
    music). Nothing bought.
- **In flight:** nothing.
- **Next three:** (1) the animation side's answers on contact marks (foot plant, tool strike, grip/release), the Sim master's on
  fight/raid/morale signals; (2) a Godot audio host (players and buses for KCue, the soundscape mixer, the music commands) and
  wiring Erehwon's soundscape into 02's build with the clips it names; (3) procurement with the owner (P-CROWD-1, P-VOICE-2,
  P-TEMPLE-1, P-MUSIC-1 first).
- **Open decisions (owner):** procurement and licences; whether `kcombat_audio.gd` moves onto `KCue` (its own hash and a
  `r <= 0` pick give different variants from the JS on the same records); whether Xanadu has a call to prayer.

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
