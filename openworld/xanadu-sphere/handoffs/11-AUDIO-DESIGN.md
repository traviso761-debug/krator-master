# The audio design session: first handout

A **domain session**, not under the Xanadu sphere master: it serves every region (architecture doc, section 2e, its
charter; read that first). The Xanadu sphere is its first big customer; its asks are in `09-CONTENT-ASKS.md`, "Audio".

## State

- Built: `core/audio` and the Audio Lab (about 1,063 clips: amb.bed 81, amb.element 160, music.ambient 153,
  music.combat 82, sfx.combat 136, sfx.creature 162; KCUE, KSOUNDSCAPE, KMUSIC in `core/audio/2x-*.js`, JS only).
  Godot plays only `kcombat_audio.gd` (`data/combat-cues.json`) and Longsong's synthesised bells, hum and drum.
- Next three steps: the Godot twin of the directors; the event vocabulary with animations and sim; Xanadu's first
  soundscape (Erehwon's lake and bazaar).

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
