# Shumari modular houses: the plan & implementation (`SMMOD`)

Built on `core/modhouse` (`10-core-modhouse.js` + `20-modhouse-donors.js`, `KMODHOUSE.create`), adding procedural street-fabric dwellings across Shumar's mandatory grammatical castes (`-ko`, `-ra`, `-šu`) and regional lowland *Dōriyan* / South-Dalab borderlands without altering `dist/shumari.html` or `build-manifest.json`.

## 1. Files (`kits/shumari/extra/` & `tests/`)

| File | Tag | Role |
|---|---|---|
| `extra/88p-sm-mod-record.js` | `[G data]` | `SMMOD = KMODHOUSE.create(...)` (`kitId: 'shumari'`). Pure order-free `KRAND` record, 11 procedural frames across `cadet`, `hearth`, and Giant-cleared `sword`, regional `place` (`'highland'` vs `'doriyan'` / `'south_dalab'`), hollow `KratorInteriors` `bodies` item (`H.interior`), canon `RULES`, `lockedSlots`, and `graftSlots`. |
| `extra/88q-sm-mod-parts.js` | `[draw]` | `/* prefix: sm */`. Socketed modular parts built on `40-sm-kit.js` & `41-sm-dome.js` (`SMMOD_DRAW`, `smModDressMasonry`, `smModRoof`, `smModDomeUnit`, `smModPortal`, `smModGallery`, `smModTowerTurrets`), plus `smDrawGrafts(H, ctx)` for Dalab border accents (`dalab:biolum_coldlamp`, `dalab:hedgerow_planter`). |
| `extra/88r-sm-mod-houses.js` | `[draw]` | `/* prefix: sm */`. `smModDraw(H)` and four `defBuilding` registrations (`sm-mod-cadet` `8281`, `sm-mod-hearth` `8282`, `sm-mod-sword` `8283`, `sm-mod-doriyan` `8284`), binding `CURREC.ix = H.interior` for `91i-interiors.js` (`?interiors=1`) and placing Shumari / Free-Giant `Gēdu-šu` fallback catalog pieces otherwise. |
| `extra/89m-sm-mod-rows.js` | `[G data]` | Appends four 6-seed modular showcase rows onto `FAMILIES` under `--modular` (`dist/shumari-modular.html`), including the *Dōriyan* / South-Dalab row with `KMODHOUSE.PRESET_POLICIES.south_dalab_border.detailMix`. |
| `tests/test-modular.js` | test | 30,000-seed `[G data]` verification across `cadet`, `hearth`, `sword`, and `doriyan`/`south_dalab`: Giant clearance (`doorH >= 4.4`, `vaultH >= 5.2`), dome handedness (`+1` highland vs `-1` *Dōriyan*), locked slots, Dalab grafts, determinism, edit isolation, and `T.neg` negatives. |
| `tests/test-modular-draw.js` | test | Headless Three.js `SMK` + `extra/88p..88r` draw test across all frames, slots, and Dalab grafts, verifying zero errors, zero NaNs, and strict `w x d x h` bounding boxes. |
| `tests/test-modular-interiors.js` | test | Plans and furnishes `H.interior` through `KratorInteriors` (`shumari`) and `KFURN` + `KratorFurniture`, checking 0 planner warnings, 0 unreached rooms, outline-aligned doors, and Giant `Gēdu-šu` pieces on `sword`. |

## 2. Procedural Frames & Regional Modes

1. **`cadet` (`-ko` probationers & upland herders — `sm-mod-cadet`, seed `8281`):**
   - `basalt_cell` — `1 st` compact thermal-mass dark basalt cell on battered plinth with octagonal basalt stove stack.
   - `ishigaki_split` — stepped split-level gorge-ledge cottage on dual battered polygonal basalt plinths with slate lean-to shed.
   - `gedu_cadet_hall` — tall single-vault `Gēdu-ko` Free-Giant initiate hall (`giant: true`, `doorH >= 4.4 m`, `vaultH >= 5.2 m`, compound dual-scale `KWALK` stair).
2. **`hearth` (`-ra` commons — `sm-mod-hearth`, seed `8282`):**
   - `hearth_townhouse` — `2–3 st`, `2–4` bays, variable aspect and bay width, upper winter *mashrabiya* bay.
   - `gorge_cantilever` — tall battered *ishigaki* plinth + cantilevered crimson-lacquered *mashrabiya*/*engawa* winter gallery.
   - `artisan_ell_court` — `2 st` rear dwelling + `1 st` craft ell framing an enclosed cobblestone court (`copper_still`, `smith_forge`, or `ash_cistern`).
   - `sabil_corner_house` — street-corner cast-bronze *sabil* snowmelt fountain niche under an upper *kuttab* recitation loggia.
3. **`sword` (`-šu` elite, STRICTLY GIANT-CLEARED — `sm-mod-sword`, seed `8283`):**
   - Every seed enforces `giant: true`, `doorH >= 4.4 m` (`smPishtaq` soaring portal), `vaultH >= 5.2 m`, and compound Free-Giant + human dual-tread `KWALK` stairs (`>= 2.4 m` wide).
   - `domed_qa_a_villa` — central pointed *qubba* dome hall flanked by unequal side wings.
   - `twin_qubba_compound` — paired spiral or star-carved *qubba* domes flanking a recessed central `smPishtaq`.
   - `mamluk_bayt_court` — walled courtyard *bayt* with dual-scale stair, snowmelt basin, crimson upper gallery, and domed blade-shrine wing.
   - `kars_tower_house` — `3–4 st` battered black-basalt & *kars_quoins*/*ablaq* tower-keep with four corbelled corner turrets.
4. **Assimilated Lowland *Dōriyan* & South-Dalab Mode (`o.place === 'doriyan' | 'south_dalab'` — `sm-mod-doriyan`, seed `8284`):**
   - Replaces snow-load parapets and wind-slit lancets with overhanging timber-corbelled pitched tile eaves (`doriyan_tile_eave`) and wider travertine/plaster arcaded loggias (`doriyan_travertine_loggia`).
   - Spiral *qubba* domes wind mirror-handed (`hand: -1`) in mourning for lost *Dōriyan*.
   - Opt-in `detailMix` grafts Dalab border accents (`G.light -> dalab:biolum_coldlamp`, `G.yard -> dalab:hedgerow_planter`) while `lockedSlots: ['frame', 'caste', 'F.roof', 'dome', 'portal']` keeps host massing and Giant clearances invariant.

## 3. Build & Verification Commands

```powershell
# Record, draw & interior tests
node kits/shumari/tests/test-sm-kit.js
node kits/shumari/tests/test-modular.js
node kits/shumari/tests/test-modular-draw.js
node kits/shumari/tests/test-modular-interiors.js

# Port lint & builds
python tools/check_port.py kits/shumari
$env:KRATOR_ALLOW_PLAIN_BUILD='1'; python kits/shumari/build.py
$env:KRATOR_ALLOW_PLAIN_BUILD='1'; python kits/shumari/build.py --modular
```
