# Fauna Gaits, Limbs & Terrestrial Head Quality Pass — Handoff (2026-12-15)

- **Branch**: `fauna-gaits-and-heads`
- **Verified on Commit**:
  - `python3 tools/build.py kits/fauna` — PASS (`syntax OK (node)`)
  - `python3 tools/check_source.py` — PASS (`0 over the baseline`)
  - `python3 tools/vehicles_pack.py --export-glb fauna && python3 tools/vehicles_pack.py --manifest` — PASS (`godot/data/vehicles/fauna.glb` & `vehicles-manifest.json` freshly exported)
  - `godot --headless --path godot --script res://tests/fauna_autorig_test.gd` — **PASS (`119 checks, 0 failed`)**

## Summary of Completed Work on This Branch

### 1. Godot 4.7.2 Procedural Fauna Autorig & Gait Engine
- **`godot/krator/fauna_autorig.gd`** & **`godot/tests/fauna_autorig_test.gd`** (wired into `tools/test_all.py` `--nightly`):
  - Procedural `Skeleton3D` skinning and locomotion clips (`idle`, `walk`, `run`) across all terrestrial locomotion archetypes:
    - **`hexapod`**: alternating tripod (`walk`) and metachronal wave (`run`) with stride/splay clearance preventing self-foot clipping on `dunewalker` and `dune-runner`.
    - **`centaur`**: decoupled raptorial/manipulator fore-arms (`armL`, `armR`) from walking legs (`leg0..leg3`), grounded middle feet on `hookstalker` and `burden-beast`, and damped vertical hip bob / lateral roll.
    - **`quadruped`**: stance-aware articulation (`plantigrade`, `digitigrade`, `unguligrade`, `tylopod`, `hopper`) and gait patterns (`walk`, `amble`, `pace`, `stalk`, `trot`, `gallop`, `bound`).
    - **`biped`**: avian/theropod `digitigrade` stride and `waddle` gaits with counter-phase head bob and tail balance.
    - **`sprawl`**: lateral spinal S-wave undulation paired with diagonal sprawling limb swing for lizards, monitors, and amphibians.
  - Headless test suite: `/home/antigravity/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path godot --script res://tests/fauna_autorig_test.gd` (**119 checks, 0 failed**).

### 2. Limb, Haunch, Knee/Elbow & Foot/Paw/Hoof/Claw Pass
- Lateral shoulder/hip haunches (`horse`, `lowland-aurochs`, `cattle`, `bison`, `riding-tiger`, etc.) and smooth overlapping joint capsules at knees, elbows, stifles, and hocks to remove polygon divots.
- Smooth ankle-to-metapodial foot cuffs (eliminating the sharp foot/leg step on `hookstalker` and sibling hexapods/quadrupeds).
- Separated `riding-raptor` forelimb (`armL`/`armR`) feathers from hind knees so zero flap stretches across the knee during stride.
- Upgraded paws, digital/metacarpal `'skin'` pads, curved `'horn'` claws, coronet-to-wall cloven/solid `'hoof'` capsules + dewclaws, and split tylopod pads across terrestrial fauna.

### 3. Terrestrial Head Quality Pass, Solid-Mode Eyes, Frost Trunker Snout & Riding Tiger Collar
- **Core Skull & Orbital Socket Sculptors (`kits/fauna/fauna-core.js`)**:
  - `A.sculptSkull(fam, spec)`: multi-station Catmull-Rom `[z, hw, topY, mouthY]` cranial/rostral mesh builder modeled after `core/charactermodels/tools/heads.py` (`COYOTE`) and `core/charactermodels/tools/reptile.py` (`Lizardman`).
    - Superellipse `nTop` flat cranial table and *canthus rostralis* nasal bridge; opt-in `perp: true` and `dome: 0.85` for steeply sloped ungulate heads.
    - Overhanging upper labial margin / flews so narrower hinged `jaw` mandibles tuck cleanly underneath.
    - Zygomatic `cheek` bosses, flared alar `nostril` bosses, **concave carved almond orbital sockets** (`(P - E) · G <= -0.24 * er * (1 - r2 / 0.90)`), supraorbital brow arches, subocular jugal rims, and palpebral `liner` vertex shading.
  - `A.sculptEyes(lidFam, spec)`: seats proud multi-layer glossy eyes (`sclera` globe at `E + 0.06 * er * G`, `rG = 0.86 * er`, oriented coloured `iris`, ecology-matched `'slit' | 'horiz' | 'round'` `pupil`, white corneal `catchlight`, and almond upper/lower eyelids) **outside** the carved socket so eyes gleam in opaque solid mode (`X-Ray` OFF) and never disappear under skull geometry.
- **Frost Trunker Snout-to-Head Taper (`faWdHex` in `kits/fauna/krator-fauna-wild.js`)**:
  - Replaced the pinched `round: [0.1, 0.18]` muzzle end with a monotonic rostral station (`muzEndZ = hz + Math.min(hb.l * 0.70, hb.l * 0.32 + probLen * 0.48)`, `round: [0.10, 0.02]`) matched in cross-section and centerline height to `prob` Row 0/1 -> `probTip` across `frost-trunker`, `badland-digger`, `rim-glider`, `sail-skimmer`, and `rift-sailwing`.
- **Riding Tiger Collar Gap Fix (`kits/fauna/krator-fauna-riders.js`)**:
  - Sealed `riding-tiger`'s anterior trunk (`round: [0.12, 0.12]`, anterior brisket station `[1.18, 1.46, 0.98, 0.22]`, pectoral collar cushion, and deep neck root `z = 0.76..1.56`) so zero transparent see-through gap appears in the collar/throat region in solid mode. Also capped anterior trunks on `threehorn` (`[0.08, 0.12]`) and `jungle-mammoth` (`[0.10, 0.12]`).
- **Upgraded Heads & Proud Solid-Mode Eyes Across All Fauna Files**:
  - `kits/fauna/krator-fauna-wild.js` (`faWdQuad`, `faWdHex`, `faWdGlider`)
  - `kits/fauna/krator-fauna-riders.js` (`riding-tiger`, `riding-raptor`, `threehorn`, `hardshell`, `jungle-mammoth`)
  - `kits/fauna/krator-fauna-mounts.js` (`salamander`)
  - `kits/fauna/krator-fauna-livestock.js` (`goat`)
  - `kits/fauna/krator-fauna-outlands.js` (`ostrich`)
  - `kits/fauna/krator-fauna-desert.js` (`coyote`, `mule-deer`, `sand-strider`, `rock-lizard`)
  - `kits/fauna/krator-fauna-farm.js` (`faFmHoofed`, `pig`, `faFmBird` [`hen`, `duck`], `dalab-lizard`)
  - `kits/fauna/krator-fauna-abyss.js` (`flamingo`, `frilled-lizard`, `marsh-emu`, `pack-lizard`, `riding-lizard`, `dromedary`)
  - `kits/fauna/krator-fauna-ash.js` (`ash-runner`)
  - `kits/fauna/krator-fauna-voth.js` (`arena-tiger`, `pit-lizard`, plus proud eye protrusion/catchlights on `seagull`, `cliff-racer`, `elephant-bug`, `giant-beetle`, `staghorn-beetle`)

---

## Next Steps to Resume & Merge

1. **Run Chromium Fauna Kit Assertions (`verify.py --assert`)**:
   ```bash
   python3 kits/fauna/verify.py kits/fauna/dist/fauna.html --assert --no-cache
   ```
   Confirm all 13 kit assertions (`inside-declared-box`, `on-the-ground`, `triangle-budget`, etc.) and universal assertions pass after the final head/eye edits in `farm`, `abyss`, `ash`, and `voth`.

2. **Rebuild All Reached Downstream Pages**:
   The final head/eye edits touched `kits/fauna/{fauna-core,krator-fauna-wild,krator-fauna-riders,krator-fauna-mounts,krator-fauna-livestock,krator-fauna-outlands,krator-fauna-desert,krator-fauna-farm,krator-fauna-abyss,krator-fauna-ash,krator-fauna-voth}.js`. Run:
   ```bash
   python3 tools/reach.py \
     kits/fauna/fauna-core.js \
     kits/fauna/krator-fauna-wild.js \
     kits/fauna/krator-fauna-riders.js \
     kits/fauna/krator-fauna-mounts.js \
     kits/fauna/krator-fauna-livestock.js \
     kits/fauna/krator-fauna-outlands.js \
     kits/fauna/krator-fauna-desert.js \
     kits/fauna/krator-fauna-farm.js \
     kits/fauna/krator-fauna-abyss.js \
     kits/fauna/krator-fauna-ash.js \
     kits/fauna/krator-fauna-voth.js \
     --commands
   ```
   Execute every printed `python3 tools/build.py <build>` command so all vendoring biome/settlement/openworld pages match the latest `kits/fauna` sources.

3. **Visual Solid-Mode (`X-Ray` OFF) Head & Collar Audit + Viewer Refresh**:
   - Inspect close-up opaque (`X-Ray` OFF) head renders for `frost-trunker` (snout-to-head taper), `riding-tiger` (collar seal + head), `coyote`, `grey-highland-wolf`, `riding-raptor`, `riding-lizard`, `dalab-lizard`, `horse`, `lowland-aurochs`, `dromedary`, `shore-bear`, `rabbit`, `ostrich`, `salamander`, and `jungle-mammoth`.
   - If the user wants updated side-pane 3D gait viewers, re-export the Godot preview JSONs and pack self-contained HTML artifacts following `.agents/skills/krator-3d-preview/SKILL.md`.

4. **Final Repo Gate Before Merging to `main`**:
   - Run `python3 tools/test_all.py --no-build` (and `python3 tools/port_baseline.py` only when intentionally updating the baseline for the rebuilt pages), then remove or archive `kits/fauna/HANDOFF.md` if desired.
