# Xanadu sphere 07: ruins and dungeons

A sub-session of the Xanadu sphere master (`00-MASTER.md`). Milestone **X7**. **Basic** exploration in this stage: a
handful of places worth going into, a small shared framework for them, and loot that means something in 04's economy.

## Goal

The party can find, enter and explore ruins and underground places in the sphere: dark spaces, dangers, collapsing
floors, something to find (relics, salvage, a record for the History Monks), and a way out. One framework all of them
use, so later regions get dungeons by adding data.

## What exists (no dungeon system anywhere yet)

- Godot: `godot/krator/hazard/kruin.gd` (collapsing floors), `krator/kcavern.gd` (used only by Tiguantin), the Longsong
  Vault 62 m down (`godot/oidong/ov_monastery_vault.gd`, the one real underground space), the Caves of Ice walk point in
  `godot/erewhon.gd`, `KHazardWorld` (traps, mires, perception of hidden things), `kparty_combat.add_ruin`.
- JS: `core/ruins/` (`KRUINS`), `core/terrain/37c-core-rubble.js` (KRUBBLE), lava tubes WTUBES
  (`core/world/42k-world-caverns.js`, `88k-world-caverns.js`, `openworld/xanadu-oidong-highrift/src/48k-world-tubes.js`:
  Twins Route A and the Hall), `core/terrain/39-core-cavern.js` (KCAVERN), `core/city/cavern` (KCITY.cavern, unused),
  Theodiga's sealed levels and descent (`settlements/theodiga/src/41-th-descent.js`), ruin states in the Xanadu kit
  (`91u-xasheet-ruins.js`, the fort's states `80g-xa-fort.js`, `settlements/marches/targets/forts/91u-mr-ruins.js`,
  `settlements/tempest/targets/states/91u-tp-ruins.js`, the Pleasure Dome of the Bay ruin), the scrap Xanadu set.
- `core/region/RELICS-SCOPE.md` (planned).

## Owns

`godot/krator/dungeon/` (a small framework: a place record with entrances, rooms or cells, light, hazards, encounters,
finds and an exit; generated from the JS records where they exist), the sphere's first dungeons, finds as items in the
shared item catalog, `tests/dungeon_*_test.gd`.

## Steps

1. **The framework** on records (`[G data]`, keyed by stable ids): rooms or cave cells, portals, light (the interiors'
   `KInteriorsLight` for built spaces), hazards from `KHazardWorld`, encounter slots, finds; `kruin` for unstable
   floors. Test it in the Party Yard first (a `--demo=dungeon`).
2. **First places,** by the master's priority. Suggested: **Theodiga's sealed levels** (Ancients; the JS descent
   exists), **the Twins' lava tubes** (WTUBES Route A and the Hall, ported on `kcavern`), **a ruined Marches fort**
   (the kit's ruined state), **the Caves of Ice** under Erehwon, **the Pleasure Dome of the Bay ruin**.
3. **Finds that matter:** relics (the relics scope: who wants them, what they're worth, the law on them in 04),
   salvage for the scrap economy, records the History Monks pay for.
4. **Dangers:** collapse, dark, gas or water, and inhabitants (08's fauna in caves; 05's raiders using a ruin;
   bandits).

## Done when

A dungeon run in the Party Yard and one in the sphere, in game mode, with a headless test of the framework (enter,
light, hazard, find, exit, with negatives) and GPU shots inspected (dark places are where untextured surfaces and
light leaks hide).

## Hands to

The Sim master: finds' values and relic law as data or proposed mechanics. 09: textures for the underground, props for
finds, audio for dark spaces. The master: the knowledge sweep.
