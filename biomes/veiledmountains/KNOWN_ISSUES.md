# biomes/veiledmountains: known issues & ride-along items

## Ride along with the next all-builds rebuild

- [ ] **Shared `core/world`, `kits/crops`, `kits/fauna` & `biomes/botany_census.json` sync:** Left untouched during parallel workspace-isolated build so zero outside builds become stale (`AGENTS.md`). On the next all-builds rebuild:
  1. Add `STYLES.veiled`, `PAL.veiled`, and `BIOME_GROUND` keys (`'veiled mountains'`, `'veilpass'`, `'mist valley'`, `'mist valley 2'`, `'region 174'`, `'region 175'`, `'region 177'`) into `core/world/41-world-fields.js` (`PLAN.md` §3.1).
  2. Lift `CROPS.BIOMES.veiledmountains` and the `crimson-chalice` / `mire-sporespike` endemic records from `src/22-veil-crops.js` into `kits/crops/src/10-crop-core.js` & `22-crop-material.js`.
  3. Lift the `6` `VEIL_FAUNA` species from `src/24-veil-fauna.js` into `kits/fauna` (`KratorFauna`) and refresh `biomes/botany_census.json` via `python3 tools/check_botany.py`.
- [ ] **`kits/timpar-kuran` (`TKK`) settlement integration:** Stations hold registered `site:timpar-kuran-*` reserves (`landmark`, zero `class: 'building'`) ready for `core/hamlet` / `openworld/` clan plank-houses and *chasi-noow* ridge forts.
- [ ] **`southvale` moved into the polygon (2026-11-29; `HANDOFF-REBUILD.md` B3, the owner: "move the stations").** Its pin, 5.1 px 228,948,
      lay 9.7 km inside `SW outer wall` (`rmwvsqhhqyk3f`), citing `Region 177` (`rmwzq42zszc94`), which edit 537 annealed into that wall. It
      stands now at **px 210,940** (legacy sky px -62,610), 28.1 km inside `Veiled Mountains` (`rmwzq1pa88m7q`) in the `Timpar-Kuran` homeland,
      38 km NW of the old pin: the nearest ground in the polygon of the same character. The model there: **2,865 m, Dfb, ~612 mm a year,
      mean +7 C (warm month 17, cold -3), crystalline** (the old pin read 8,430 m, HF, on today's heights). The station keeps every feature;
      its height is the model's (2,865 m, was 2,880) and its rain record the model's 612 mm (was 2,940; nothing reads it but the docs): the
      perpetual fog is the Veil's own (`VEIL_PHYS.mistAt`), fog-fed here rather than rain-fed. **The model has moved under the whole kit**:
      today's heights put `kanopi` (242,752) at 4,610 m ET and `veilpass` (278,842) at 6,421 m ET, against their 2,650 m and 3,520 m; only the
      south vale was re-read (the owner's ask was the polygon slips).
