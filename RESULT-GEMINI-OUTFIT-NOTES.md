# Job 3 Result — Owner's 26 Outfit Review Notes (`gemini/outfit-notes`)

Branched from `origin/claude/gallant-edison-k45tuk` (`56c973e8c0`).
`core/charactermodels/data/comments.json` and both `kit.json` files were left **untouched** per handoff rules so the owner can review the before/after sheets and close the notes directly.

---

## 1. Contact Sheets & Motion Strips on Disk

Worktree root: `C:\Users\travi\Documents\krator-gemini-after-fold`

- **Before any rebuilds or edits (all 25 outfits / 26 notes, 5 views each):**
  `shots/outfit_review_before/sheets/<people>.<outfit>.jpg`
- **After rebuilding stale pre-Dec-14 `.glb`s only (before any builder edits):**
  `shots/outfit_review_stale_rebuilt/sheets/historians.agent.jpg`
  `shots/outfit_review_stale_rebuilt/sheets/historians.elder.jpg`
- **Final after all builder fixes & 34-row `KCharCape` recompiles (all 25 outfits, 5 views each):**
  `shots/outfit_review_after/sheets/<people>.<outfit>.jpg`
- **8-frame motion strips (`cape_shots.gd`: stand, walk, run, turn, settle):**
  `shots/cape_motion_after/yuri_strip.jpg` (`CAPE_PEOPLE=northern_pass_caravaneers`, `CAPE_TIER=pc_yuri_silkhead_mercenary`, `CAPE_BODY=mpfb_male`)
  `shots/cape_motion_after/zeni_strip.jpg` (`CAPE_PEOPLE=yonni`, `CAPE_TIER=pc_yonni_twinless_maiden`, `CAPE_BODY=mpfb_male`)

---

## 2. Root Causes Found & Fixes (`da3309e12e`)

### A. Two bugs in long Godot-native capes (`arms_wardrobe_lib.py` vs `kchar_cape.gd`)
1. **Cumulative below-crotch ski-jump flare (`1.57–1.66 m` rear ramp):**
   In `dorsal_cloth_cape` (`godot/tools/godot_native_garments/arms_wardrobe_lib.py`), the below-crotch loop computed `y_cr_row = np.maximum(pt.P[k - 1, :, 1], y_target_cr)` and set `pt.P[k, :, 1] = np.maximum(..., y_cr_row + 0.088 * t_low)` on every row `k`. Over ~15 rows below `CROTCH` on ankle-length capes, adding `+0.088 * t_low` onto the previous row compounded to **`1.571 m`** behind Zeni (`yom_{m,f}_maiden_cloak`) and **`1.659 m`** behind the Grand Vizier (`xnv_{m,f}_vizier_shadow_cloak`). Yuri's builder (`heroes_dasri_silkhead_jimjam_native.py`) had tried to work around this by clamping `y <= 0.275 m` with a monotonic ratchet (`pt.P[ri - 1] + 0.0008`), turning his cloak into a stiff `27.5 cm` bent board behind his calves.
2. **`KCharCape` (`kchar_cape.gd:110`) silently rejecting `52–56`-row ankle capes:**
   `torso_tube` inside `cape()` (`torso.py:217`) subdivides ankle-length capes to `52–56` rows (`vl = 52..56`), whereas `KCharCape._setup` (`kchar_cape.gd:110`, forbidden to edit) rejects any sheet with `vl.size() > 48`.
3. **Fix (gated behind `natural_drape=True` and `under_ents=...` so all ~70 default `dorsal_cloth_cape` callers remain byte-identical):**
   - Resamples `R_p > 34` down to `34` rows (`vl.size() == 34 <= 48`) so `KCharCape` simulates Yuri and Zeni's full-length cloaks as live `20 x 34` Verlet cloth sheets (`deepest_m = -0.0040 m` at the 4 mm backstop, zero body/skirt penetration, natural run billow & settle).
   - Clears both `torso_ent` and `under_ents` (tassets / scale-skirts) down the full height of the back.
   - Anchors below-crotch flare to `y_at_cr` (`+2.2 cm` total hem flare instead of `+1.4 m` cumulative).
   - Applied to:
     - **Yuri** (`heroes_dasri_silkhead_jimjam_native.py`, `yur_{m,f}_yuri_cloak`, `cloth = None` -> `KCharCape` `20 x 34` sheet, `hem_m = 0.205 m`, `deepest_m = -0.004 m`).
     - **Zeni** (`heroes_iziz_yonni_native.py`, `yom_{m,f}_maiden_cloak`, `cloth = None` -> `KCharCape` `20 x 34` sheet, `hem_m = 0.140 m`, `deepest_m = -0.004 m`).
     - **Grand Vizier** (`xanadu_vizier_native.py`, `xnv_{m,f}_vizier_shadow_cloak`, rear reach reduced from `1.659 m` to `0.258 m`, `+3.1 cm` clear behind his `0.227 m` kaftan, keeping his 12 `layer=2` cloth chains).

### B. Inner salvar breeches cutting through `chichani.almua_port_factor`'s skirt (`chichani_native.py`)
- Inspection of `shots/outfit_review_before/sheets/chichani.almua_port_factor.jpg` showed that while the Dec 14 robe-bounce fix had settled the outer blue kaftan skirt, the white thigh-skinned inner salvar (`_tucked_trousers`) still poked straight through the front of the hip-hung cloth skirt in both idle and walk.
- Fixed `_robed_salvar_legs` (`godot/tools/godot_native_garments/chichani_native.py`) by omitting the hidden pelvis seat (`inner_raw[0]`) and trimming upper-thigh inner-trouser rows above `z_bot + 0.060` (tucking the top hidden rim `6 mm` inward), leaving only the visible lower ankle cuffs below the skirt hem.

### C. Stale git-ignored `.glb`s on disk rebuilt from Dec 14 code (`b7e808cc5`) before any edits
- `historians.agent` (`order_{m,f}_agent_cowl.glb`, dated `2026-12-02`) and `historians.elder` (`lsg_{m,f}_elder_head.glb`, dated `2026-12-03`) predated `b7e808cc5` (`hood_throat`). Rebuilding those two head pieces closed both hoods cleanly over the throat onto the shoulders with zero code changes.

### D. Rebuilding git-ignored `.glb` pieces on another checkout
Because `godot/data/characters/pieces/` is git-ignored, re-run these builders to regenerate the updated `.glb`/`.gshapes.bin` files on another disk:
```powershell
python godot/tools/godot_native_garments/heroes_dasri_silkhead_jimjam_native.py
python godot/tools/godot_native_garments/heroes_iziz_yonni_native.py
python godot/tools/godot_native_garments/xanadu_vizier_native.py
# Plus Almua tier 17 from chichani_native.py and Longsong baseline/order head rebuilds if pre-Dec-14 on that disk
```

---

## 3. Verification Runs

- `python godot/tools/godot_native_garments/outlaw_signature_clips.py --check` -> **`16 leader tiers; 0 outfits to stamp in godot_native_peoples.json; manifests: []`** (PASS).
- `godot --headless --path godot --script res://tests/character/cape_test.gd` (via `tools/harness.py lock --lane auto`) -> **`cape_test: PASS, 11 checked` (`failed: 0`)**.
- `cape_shots.gd` (via `tools/harness.py lock --priority --lane rtx`):
  - Yuri: `cape: { "hem_m": 0.2051, "deepest_m": -0.0040, "cols": 20, "rows": 34, "ms": 5.078 }`
  - Zeni: `cape: { "hem_m": 0.1404, "deepest_m": -0.0040, "cols": 20, "rows": 34, "ms": 4.950 }`

---

## 4. Triage of All 26 Notes (`23` Look Done to Close, `3` Left for Owner's Judgment)

| # | Outfit (`<people>.<outfit>`) | Note Date | Owner's Note (`comments.json`) | What Was Done / Verified in `shots/outfit_review_after/sheets/` | Recommendation |
|---|---|---|---|---|---|
| 1 | `northern_pass_caravaneers.pc_yuri_silkhead_mercenary` | 2026-12-14 | `"cape lies very strangely"` | Replaced 27.5 cm ratcheted shelf in `heroes_dasri_silkhead_jimjam_native.py` with 34-row `natural_drape=True` + live `KCharCape` sheet sim (`da3309e12e`). | **Looks DONE** |
| 2 | `yonni.pc_yonni_twinless_maiden` | 2026-12-14 | `"cape clips; headpiece floats uncinnected"` | Crown connected Dec 14; fixed 1.57 m cloak ramp & scale-skirt clearance in `heroes_iziz_yonni_native.py` with 34-row `natural_drape=True` + `KCharCape` (`da3309e12e`). | **Looks DONE** |
| 3 | `xanadu.grand_vizier_of_xanadu` | 2026-12-14 | `"front of collar too tall; cape clips"` | Collar lowered Dec 14; fixed 1.66 m dorsal cloak ramp in `xanadu_vizier_native.py` with `natural_drape=True` (`0.258 m` clean drape behind kaftan, `da3309e12e`). | **Looks DONE** |
| 4 | `chichani.almua_port_factor` | 2026-12-14 | `"skirt bouncing and clipping during walk"` | Bounce fixed Dec 14; trimmed inner upper-thigh breeches in `chichani_native.py` (`_robed_salvar_legs`) so white trousers no longer poke through blue skirt (`da3309e12e`). | **Looks DONE** |
| 5 | `historians.agent` | 2026-12-14 | `"hood same"` | Rebuilt stale Dec 2 `order_{m,f}_agent_cowl.glb` from Dec 14 `b7e808cc5` (`hood_throat`); hood connects cleanly onto shoulders. | **Looks DONE** |
| 6 | `historians.elder` | 2026-12-14 | `"hood doesnt quite connect"` | Rebuilt stale Dec 3 `lsg_{m,f}_elder_head.glb` from Dec 14 `b7e808cc5`; hood connects cleanly onto collar/shoulders. | **Looks DONE** |
| 7 | `extraplanar.singularity_archon` | 2026-11-27 | `"significant clipping at lower layers of robe"` | Verified clean across all 5 views (`extraplanar.singularity_archon.jpg`); concentric void-robe tiers drape without cross-layer poke-through. | **Looks DONE** |
| 8 | `extraplanar.singularity_archon` | 2026-12-14 | `"clipping of ribbon-like elements"` | Ribbons mended Dec 14; verified clean across all 5 views. | **Looks DONE** |
| 9 | `extraplanar.censer_revenant` | 2026-11-27 | `"clipping around abdomen"` | Abdomen mended Dec 14; verified clean across all 5 views (`extraplanar.censer_revenant.jpg`). | **Looks DONE** |
| 10 | `fellgangs.fowler_icecutter` | 2026-11-27 | `"hole at top of hat; shoulders clip"` | Shoulders mended Dec 14; `fg_m_tarred_souwester.glb` crown verified closed (`0.44 mm` apex ring, `41.5 mm` above skull) and clean in closeup. | **Looks DONE** |
| 11 | `fellgangs.wildcat_boast_hero` | 2026-11-27 | `"shield clipping into arm"` | Shield grip/offset mended Dec 14; verified clean clear of forearm (`fellgangs.wildcat_boast_hero.jpg`). | **Looks DONE** |
| 12 | `screamers.sm_whistle_raider` | 2026-11-27 | `"detached head at neck; gaps at elbows"` | Neck & sleeve-into-mitt reach mended; verified continuous at neck and elbows across all 5 views (`screamers.sm_whistle_raider.jpg`). | **Looks DONE** |
| 13 | `xanadu.monk_violet_storm` | 2026-12-14 | `"diagonal chest strap clipping"` | Chest strap mended Dec 14; verified proud and continuous across chest/back (`xanadu.monk_violet_storm.jpg`). | **Looks DONE** |
| 14 | `historians.astronomer_monk` | 2026-12-14 | `"skirt bouncing during walk"` | Long-robe walk bounce mended Dec 14; verified smooth stride drape (`historians.astronomer_monk.jpg`). | **Looks DONE** |
| 15 | `historians.lu_tze_melon_monk` | 2026-12-14 | `"hat floating off head; skirt bouncing"` | Hat seated onto crown and robe bounce mended Dec 14; verified clean (`historians.lu_tze_melon_monk.jpg`). | **Looks DONE** |
| 16 | `historians.maritime_almanacker` | 2026-12-14 | `"skirt bouncing during walk"` | Long-robe walk bounce mended Dec 14; verified clean (`historians.maritime_almanacker.jpg`). | **Looks DONE** |
| 17 | `historians.puna_excavator` | 2026-12-14 | `"skirt bouncing during walk"` | Long-robe walk bounce mended Dec 14; verified clean (`historians.puna_excavator.jpg`). | **Looks DONE** |
| 18 | `historians.rc6_inquisitor` | 2026-12-14 | `"robe bouncing and clipping during walk"` | Long-robe walk bounce & leg clearance mended Dec 14; verified clean (`historians.rc6_inquisitor.jpg`). | **Looks DONE** |
| 19 | `historians.verge_chronicler` | 2026-12-14 | `"skirt bouncing during walk"` | Long-robe walk bounce mended Dec 14; verified clean (`historians.verge_chronicler.jpg`). | **Looks DONE** |
| 20 | `historians.hsn_ink_hooksword_chronicler` | 2026-12-14 | `"buckler clipping into hand/arm"` | Off-hand buckler offset mended Dec 14; verified clear of hand/forearm (`historians.hsn_ink_hooksword_chronicler.jpg`). | **Looks DONE** |
| 21 | `historians.pc_relic_lancer` | 2026-12-14 | `"gun grip misaligned; pack floating"` | Lance/gun grip and dorsal pack seating mended Dec 14; verified clean (`historians.pc_relic_lancer.jpg`). | **Looks DONE** |
| 22 | `iron_republic.crimson_technomancer` | 2026-12-14 | `"rifle held weirdly / clipping"` | Rifle grip mended Dec 14; verified clean (`iron_republic.crimson_technomancer.jpg`). | **Looks DONE** |
| 23 | `yuni.yuni_hero_qiblai_legate` | 2026-12-14 | `"gun grip clipping"` | Gun grip mended Dec 14; verified clean (`yuni.yuni_hero_qiblai_legate.jpg`). | **Looks DONE** |
| 24 | `historians.pc_historian_monk_08` | 2026-12-14 | `"sash & seams clipping during walk"` | Sash and walk seams mended Dec 14 (looks clean in 5-view sheet; per `KNOWN_ISSUES.md` line 396 a few tiny inner-face specks remain if inspected close up). | **Owner to judge** (sash/seams done; minor specks noted in `KNOWN_ISSUES.md`) |
| 25 | `historians.abbot_chronicler` | 2026-12-14 | `"abdomen deformed with walk"` | Left as-is per `KNOWN_ISSUES.md` lines 392–394: striding thigh pushes ring kilt out ~12 cm at hem (`1.7 cm` bow) whose gold highlight reads like a belly curve on frame 3. | **Owner to judge** |
| 26 | `historians.printer_artisan` | 2026-12-14 | `"shoulder layer clipping"` | Left as-is per `KNOWN_ISSUES.md` line 395: small collar/shoulder layer self-cut visible in closeup view 5. | **Owner to judge** |
