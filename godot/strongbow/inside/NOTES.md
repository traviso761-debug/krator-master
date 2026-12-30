# Strongbow Arcology Interiors — Engineering & Craft Notes (`godot/strongbow/inside/`)

**Branch:** `gemini/strongbow-interior`  
**Owner Handoff:** `HANDOFF-STRONGBOW-INTERIOR-2026-12-30.md` (executed under §18 defaults + owner's 2026-12-30 `quest.gihon_messenger` flag ruling)

---

## 1. Architecture & Scale Contract

All four zones are built directly to the measured Strongbow shell (`settlements/strongbow/SHELL-AS-BUILT.md`, `K = 0.6919444`, verified via `stand_in_cliff.tscn --map` and `layout_dump.js`) as pure data in `sbi_plan.gd`, rendered by a standalone host (`godot/strongbow_inside.tscn` / `.gd` extending `sanctum.gd`) AND mounted turned inside the real open-world cliff (`xa_strongbow_mount.gd` via `sbi_mounted.gd` + `sbi_lent.gd`):

1. **Zone 1 — Terrace Three & Rare Devisers Guildhouse (`sbi_z_t3.gd`):**
   - Western Deck (`r = 39.7..48.2`, wedges `0..17`) with taut cable balustrade & Scrap Xanadu arcade (`kits/xanadu/PLAN-SCRAP.md`).
   - Upper Ring (`r = 27.3..39.7`): Garrison Permit Post (`1–2`), Licence Gate (`3`, 9 oil lamps, mask & cold-lamp pledge, barrier rail, bookcase), Sorting Floor (`4`), Assay Hall (`5`, 3 brass balances + open-hearth masonry/iron Assay Furnace with 3D ember firebox & bronze ceiling collar), Register (`6`), **Hall of the Device (`7–8`)**, Vitrines (`9`), Workshop (`10–11`), Factor's Room (`12`, opt-in `quest.gihon_messenger` delivery hook), Millstone Tea House (`13–14`, 6-groove tuff millstone + woven lotus carpet), Lift Crew & Toll (`15–17`), tended `LastLamp_T3` border + Gutted Ruin Arc (`18–24`).
   - **Hall of the Device (`7–8`):** 12-ribbed bronze glass dome (`9.4 m`) framed by exact mathematically clipped coffered spandrels (zero sky corners, zero exterior poke-through), morning 47° 9-mirror sunbeam (`HallMirrorBeam`) with jerky L3 lift-car dip, un-thawing sculpted Frosted Ancient Vessel (`sbi_frost_vessel.gdshader`), hour-driven frost-tide travertine floor shader (`sbi_frost_tide.gdshader`, retreats to `1.65 m` midday, creeps to `4.55 m` at night) with 9 chalk rings + 10th unmarked ring & interactive slatted 10th Mirror Crate.
   - **East Cloister & Sunken Garden (`y = -3.18 m`):** Continuous coffered cloister arcade, Monks' palm-polished pier (`wedge 10`), stone garden stair with sloped timber/cable handrails, pole beans strictly in the bright western mirror strip (`wedges 7.3..10.6`), ferns in shade, framed bolted door in the pale leaning neck, and curved retaining walls sealing the lower courtyard.
   - **Lower Storey (`y = -3.18 m`, wedges `4..12`) & Cellar (`y = -5.90 m`, wedges `7..9`):** Sealed Store, Archive of Old Books, Members' Hall (dressed 2.6 m central shaft, hanging brass lanterns, sideboards), Strongroom with stair hatch down to the Cellar, new-coursed sandstone breach with iron threshold plate and `LastLamp_Cellar` opening directly onto the Burned Run.
   - **Exterior 9 Brink Mirrors:** Mounted high above SSE brink (`y = +74 m`), visible from the Deck & Sunken Garden.

2. **Zone 2 — The Burned Run, Delve #6 (`sbi_z_burned.gd`, `sbi_delve.gd`):**
   - Shares T3's exact shell centre frame (`0.000 m` seam alignment at the Cellar breach `z = +24.8 m, y = -5.90 m`).
   - **Upper Burned Drum 4.0 (`y = -19.79..-3.18 m`, `r = 24.9 m`):** Swept plank bridge with hanging oil lanterns & scorched abyss truss silhouettes; intact 6-floor smooth white Ancient stack (`r = 3.08 m`) that did not burn (spotless top floor, single wooden table + interactive inverted celadon cup, floor vessel scar ring, bolted neck bulkhead, 72-step `k.helix` spiral stair); scorched ash floor with collapsed mud walls, 42 pairs of burnt iron door hinges, burst bean sack, and fire-breached floor hole with 18.7 m knotted yak-hair hauling rope.
   - **Lower Burned Drum 4.1 (`y = -38.47..-21.87 m`):** Solid Hearth + Chalk Rhyme Mark I + brass delve lantern; **95 kg Charred Crust Span** wired live to `70.0 + KInventory.gross_kg()` (light entry ~75.3 kg holds; loaded return with Gihon Hoard >130 kg snaps the mover mesh and drops the player 4 m into a non-softlocking ash pit with climb-out ladder); **CO2 Stale Gallery** (Chalk Mark II; brass oil lantern visibly dims low `flame_k < 0.20` while hired Devisers' cold lamp stays steady `1.00`; vinegar-steeped Devisers' felt mask protects player); **Gihon Refuge Vault** beneath the one surviving recessed glowing Ancient strip (`90.5 kg` hoard: 42 kg bullion box, 14.5 kg silver ewer, 22 kg bronze standard, 12 kg cold-cell); **240 kg Stone Rib Return** barred from outside and unlatched from inside the Vault (`burned.rib_unbarred`).

3. **Zone 3 — Grand Lobby Bazaar (`sbi_z_lobby.gd`):**
   - 83 m rotunda (`r = 41.5 m`, central pale Ancient core `r = 9.7 m` with maroon handprint frieze + `[E]` custom, ceiling `25.8 m`).
   - Translucent sand & teal stained west glass front (`sbi_stained_glass.gdshader`, hour-driven `day_lit` darkening cleanly to midnight indigo at night), exterior stone entry terrace outside West Gate, Electric Avenue lamps ONLY along gate→core axis (flame oil lanterns everywhere else).
   - 6 grounded 2-storey Scrap Xanadu bazaar shops + 10 diverse market stalls (4 distinct merchandise variants: celadon pottery/amphorae, silk/cloth bolts, brass kettles/lockboxes, spice boxes/crates), King's Rope timber winch derrick, bolted Flooded Vault grate, First Gallery with support columns & Rare Devisers' Sealing Window + Board of Pictures, and the solid-masonry **Great Stair ending in mid-air** bridged by the interactive cedar draw-up ladder.

4. **Zone 4 — Terminus Hall & Crushed-End Delve #1 (`sbi_z_terminus.gd`):**
   - 79.7 m vaulted underground railway hall (`sky: false, sun: false`), 3 raised travertine platforms, twin sunken trackbeds with steel rails, 38 timber sleepers & iron buffer stops, 3D ember-heaped caravan braziers, recessed serai alcove stalls, `LastLamp_Terminus` border + unique Crushed-End plaque.
   - Crushed End (`x = -79.7..-130.5 m`): collapsed concrete hull ribs & spilled rubble inside the breach, **130 kg Shifting-Rib floor span** with continuous white plaster dust tell + solid north sleeper bypass, and the pinned Ancient Carters' Freight Carriage (grounded wheel bogies, recessed interior light fixture, Waybill + 4.5 kg Brass Stamp).

---

## 2. Lighting, Script & Economy Laws Enforced

- **6-VoxelGI VRAM Cap (`bn_bounce.gd`):** Active from day 1; consolidated T3 upper ring into 1 seamless `128×16×128` VoxelGI + 1 lower `32×8×24` VoxelGI, Lobby into 1 full-rotunda `96×32×96` VoxelGI, eliminating all cross-box GI floor/column seams.
- **Canonical Xanadui Abugida Script (`sbi_script.gd`):** 0 English `Label3D` nodes; 8 distinct normal-mapped Xanadui abugida plaques (each `Last Lamp` border carries unique text: T3 Gutted Ring, Cellar Burned Run, Terminus Crushed End).
- **Opt-In `quest.gihon_messenger` Flag (Owner 2026-12-30 Ruling):** Default `false` (neutral traveller — never assumes Gihon messenger by default). Settable via `--flag=quest.gihon_messenger` or `set_gihon_messenger(true)` for future quest hooks; grants `sb_gihon_dispatch` and unlocks the Factor's delivery interaction in Wedge 12. Persisted in save state and verified with negative-paired assertions.
- **Turned Open-World Mount & Switch (`sbi_mounted.gd`, `sbi_lent.gd`, `xa_strongbow_mount.gd`, `sb_rooms.gd`):** Clean turned handoff of T3 + Burned Run beneath T3 (`skip_parts = ["T3"]`, `zone_list = "t3,burned"` in open-world mount so the open-world shell's Lobby/Core/`L1`/West-East-Back blocks stay 100% unobstructed; all 4 zones live in `strongbow_inside.tscn` standalone), `--legacy-strongbow-rooms` CLI fallback preserved 100%, `-12 km` origin-shift stability verified, `SbiLent` bit-exact air/exposure restore, save-load `distance_to`/`mount_now` hook, persistent delve state across unmount/remount, and Burned Drum 4.1 outer wall cleared `+0.61 m` above T2's ring headroom (`-39.02 m` vs `-39.63 m`).
- **Strongbow Resident Simulation (`sbi_sim_plan.gd`, `sbi_sim_layer.gd`, `tests/sim/adapters/strongbow.gd`):** 48 residents, 25/25 `town_audit.gd` rules PASS.

---

## 3. RTX 5060 Performance & Visual Critique Progression

Measured on NVIDIA GeForce RTX 5060 Laptop GPU (`1280×720`, Forward+, `KRATOR_COOK=0`, `KRATOR_SHADOW_MESH=0`):

| Perf Spot | Pass 1 FPS / Draws / VRAM | Pass 3 FPS / Draws / VRAM |
| :--- | :---: | :---: |
| `t3_hall_device` | 60.0 FPS · 744 draws · 1848 MB | **60.0 FPS** · 801 draws · 1923 MB |
| `t3_licence_gate` | 60.0 FPS · 300 draws · 1816 MB | **60.0 FPS** · 324 draws · 1923 MB |
| `burned_hoard` | 60.0 FPS · 123 draws · 1816 MB | **60.0 FPS** · 128 draws · 1831 MB |
| `lobby_bazaar` | 60.0 FPS · 208 draws · 1784 MB | **60.0 FPS** · 361 draws · 1800 MB |
| `terminus_hall` | 60.0 FPS · 122 draws · 1847 MB | **60.0 FPS** · 115 draws · 1830 MB |

**Independent Pixels-Only Blind Critique Progression:**
- **Pass 1 (`3.8 / 10`):** Exposed upside-down Xanadui UV flip, floral brocade on furniture, Assay balance un-translated pans, underground sky leaks in Terminus, un-dimmed twilight at `21h`, floating Hall spandrels, Cellar chord-vs-arc floor void, and Lobby floating First Gallery.
- **Pass 2 (`4.0 / 10`):** Verified night sky, upright script, grounded Assay balances & open-hearth furnace, and solid Lobby/Terminus; caught fragmented VoxelGI seams (`01`/`05`/`07`/`18`/`20`), Hall dome corner triangles (`02`–`04`), glossy `sn_floor` `+` specular grid on dark flagstones, night-glowing Lobby stained glass (`19`), White Stack vertical seam Z-fighting (`15`), and Terminus ceiling black crush (`21`).
- **Pass 3 (`5.7 / 10`; T3 `5.8`, Burned `4.8`, Lobby `5.9`, Terminus `6.0`):** Cured VoxelGI floor/column seams across T3 & Lobby, sealed Hall dome coffered spandrels, closed Sunken Garden lower retaining walls & continuous East Cloister roof, eliminated dark-flagstone `+` gridlines, darkened night stained glass, rebuilt smooth White Stack cylinder, brightened Terminus vaulted trusses & sunken rails, varied all 10 Bazaar stalls, and added 3 distinct Last Lamp plaques.

---

## 4. Honest Open Items for Future Passes

1. **Remaining Pass 3 Blind-Critic Micro-Polish Items (non-blocking for functional vertical slice, worth a focused Pass 4 dressing sprint):**
   - `01`: Exterior facade panel vertical seam gap left of the Register sign & tiny interior plinth edge visible at deck corner.
   - `06`: Right-hand dark-timber lancet arch soffit still grazes adjacent room's coffered ceiling height (`h` can drop `0.25 m` further).
   - `08`: Nearest bean planter (`bw = 7.3`) foliage leaves slightly touch the stone stair railing (`shift to 7.6` clears 100%); tiny rim slit under neck cylinder base on far right.
   - `10`: Right-wall tea bookcase overlaps an east cloister window cutout (skip east window on `wi == 13` or shift bookcase to solid south/north wall).
   - `12` / `22`: Hairline corner sliver at far-left of Cellar (`12`) and small coplanar polygon peek right inside the Terminus Crushed-End sill (`22`).
   - `20`: Bazaar stall #10 canopy slightly touches the left cheek of the Great Stair (`shift stall 1.2 m west`), and West Gate stepped glass arch wants a heavy cast-bronze doorframe casing.
   - `23`: Carters' Carriage wheel bogies slightly offset relative to the track rails (align carriage `z = 0, yaw = 0°` or curve rails underneath).
   - `t3_hall_device` draw calls (`801` at full T3 load vs `350` room target): `k.apart` room AABBs can be split finer per wedge (and non-visible lower-storey/cellar props culled behind portal occlusion) to bring T3 Hall down below `350` draws while keeping 60 FPS!
2. **Additional Strongbow Levels & Delves (deferred beyond §18 flagship scope):**
   - Terrace 1 (Upper Bazaar & Governor's seat), Terrace 2 (History Monks' Scriptorium & Garrison), Lower Burned Vault extensions, and Delves #2–#5 remain planned in `settlements/strongbow/PLAN.md` for follow-up chapters.
3. **3 Citadel-Branch Lore Notes (§17 isolation):** Cross-branch `LORE.md` entries living solely on sibling branches were left untouched per strict worktree isolation; only this branch's `LORE.md`, `kits/qiblai/PLAN.md`, and `kits/ancients/NOTES.md` were updated to the owner's 2026-12-30 canon.
