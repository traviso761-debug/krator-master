> **A second draft, kept beside `PLAN.md` (integration, 2026-12-17).** It came in with the master checkout's leftover
> docs (`325832bf2`, "Ancients Valley notes") and differs from `PLAN.md` (revised 2026-11-03, the Stilled Ground
> after it). Nothing here is settled; fold what the owner wants into `PLAN.md` and delete this file.

# The Ancient's Valley: an overlay (plan)

The third of Krator's major **overlays** (`biomes/WORLD.md`, lines 42-43; `biomes/nsemiarid/PLAN.md`, section 3; `biomes/swhighlands/PLAN.md`, section 2). An overlay owns no ground: it lies over whatever biome is beneath it (the SW lowlands, the SW highlands rain-wall ramp, and the West Outer Wall's slump foot), shapes the terrain with ancient architectural geometry, writes fields that regional kits read, places relics, machines, and mutant hazards, and introduces its own acoustic profile to the audio engine.

---

## 1. Topography & Setting

- **Location & Elevation**: A massive rift basin wedged between the loess slump terraces of the **West Outer Wall** (west) and the towering 2.5–3.5 km rampart of the **SW Highlands** (east). The valley floor sinks to **17 m above the western sea** around the **Ancient's Valley Lake**.
- **Hydrology**: Fed by thunderous cataracts dropping off the SW Highlands rain wall (annual precipitation 2,600–4,000 mm on the crest):
  - **Kaskejt Rivr** (Cascade River, 760 m³/s): Plunges over a 1,200 m multi-tiered hanging canyon.
  - **Ancient's Valley River 2** (604 m³/s) and **River 3** (268 m³/s): Carve sheer red-sandstone defiles into the basin floor.
  - **The 17 m Valley Lake**: A brackish, deep, steam-shrouded terminal lake with submerged arcology foundations.
- **The Relics & Ruin Front**: The historical line where Ancient civilization fortified against rogue biomechanical constructs and mutated predators (`LORE.md` 6.1; `swhighlands/PLAN.md:206`). Massive titanium-carbon arcology pylons, breached canal aqueducts, and collapsed transit tubes span the valley.

---

## 2. Overlay Fields & Kits

In Krator's terrain pipeline (`WORLD.landHook`), the Ancient's Valley overlay writes scalar fields onto the terrain grid:

| Field | Range | Meaning | Visual & Gameplay Impact |
|---|---|---|---|
| `ruin` | `0.0..1.0` | Proximity to Ancient arcology superstructures | Exposes tiled carbon-composite decking, collapsed bulkheads, rebar ribs |
| `machine` | `0.0..1.0` | Density of derelict machines and power conduits | Electrical spark hazards, automated turret chassis, servo hums |
| `toxic` | `0.0..1.0` | Ancient chemical / digestive runoff in low basins | Caustic sludge pools, discolored yellow/green foam, atmospheric haze |
| `lake` | `0.0..1.0` | Proximity to 17 m terminal lake shoreline | Silt beds, wave-washed concrete rubble, stranded barges |
| `canyon` | `0.0..1.0` | Sheer gorge depth off the rampart walls | Wind draft velocity, echo delay, shadow depth |

---

## 3. Acoustic Profile & Soundscape Matrix (`core/audio`)

The Ancient's Valley soundscape blends deep synthetic infrastructure, howling wind, turbulent water, and predatory mutant wildlife.

### Soundscape Layers

1. **Relic Infrastructure Beds**:
   - `adobe-drone-production-element-imaging-alien-bed-01` (`Extraterrestrial Relic Resonance Bed`): Continuous 40 Hz harmonic carrier wave emitted by subterranean power coils.
   - `adobe-drone-production-element-imaging-flange-low-tones-electrical-hum-01` (`Flanged Plasma Reactor Harmonic Hum`): Modulated phase hum near breached generator halls.
2. **Atmospheric & Water Beds**:
   - `adobe-ambience-ocean-shore-01` (`17m Valley Lake Shore Wash`): Dense lake water lapping against concrete wharves and gravel strandlines.
   - `adobe-ambience-nature-field-windy-02` (`Outer Wall Slump Canyon Wind`): Heavy gusts funneled through slot canyons off the West Outer Wall.
   - `mixkit-calm-thunderstorm-jungle-2415` (`Highland Cascade Roar`): Low distant roar of Kaskejt Rivr falling from the plateau.
3. **Timed Calls & Machine Relics**:
   - `pixabay-pneumatic-screwdriver-6844` / `mixkit-air-zoom-vacuum-2608` (`Pneumatic Relief Valve`): Periodic high-pressure air bursts and hydraulic servo twitches (every 7–14s).
   - `sfxmint-war-horn-02` (`Distant Ancient War Horn`): Resonant wind singing through hollow structural pipes (every 20–35s).
   - `adobe-horror-beast-screech-01` (`Valley Mutant Cry`): Guttural territorial shriek of valley carnivores stalking the ruins (every 18–30s).

---

## 4. Multi-Biome Integration

In the Audio Lab and game mixer (`24-core-audio-soundscape.js` & `26-core-audio-music.js`):
- **Biome Tag**: `ancients-valley`
- **Blend Relationships**:
  - Walking from **SW Highlands** down the cascade stairs crossfades `swhighlands` $\leftrightarrow$ `ancients-valley`.
  - Moving west into the loess dunes crossfades `ancients-valley` $\leftrightarrow$ `wouterwall`.
  - Ambient music transitions from solitary highland horns to dissonant flutes and heartbeat drums (`combat.hyperjungle.cadence` or `combat.savannah.drums`).
