# Archaic Shim & Chichani Homelands Kit (`kits/chichani`)

Self-contained `core/engine` architectural kit and `KMODHOUSE` modular-house engine (`CHICMOD`) for the ancestral Chichani homelands around Lake of Shim and the SW Vothic lowlands (`LORE.md` §6.12, `settlements/shim/PLAN.md`).

## Architectural Grammar & Material Pack

- **Zero-Binary Texture Pack (`materials.json` -> `dist/chichani.tex.chichani.js`):** Packs committed `.webp` PBR families in place from `settlements/voth/catalog/tex/pack.json`, `settlements/voth/tex/pack.json`, and `kits/catalog/tex/pack.json` with zero new binary files.
- **Core Kit Builders (`src/40-ch-kit.js`, `// prefix: ch`):**
  - `chHollowBlock` & `chBatteredBlock`: hollow rooms cut cleanly around doorways and windows with exterior rounded-arris corner piers and battered masonry skirts.
  - `chMossDress(x, y, z, w, d, mossAmt, seed)`: continuous `0..1` moss/lichen/fern dressing (`0.45` default *"a little moss-grown"*; `0.80+` on shrines, *kunds*, and old-capital compounds).
  - `chKeyholePortal` & `chKeyFretBand`: inward-battered basalt/bronze keyhole portals with vertical slit-sconces, 3-strip *Blïtrit* crimson clan banners, operable `KDOOR` leaves, and recessed blood-crimson geometric key-fret friezes.
  - `chCuspedArch`, `chChaityaArch`, `chHoysalaPillar`: moss-streaked Deccan multifoil arches, Lomas-Rishi horseshoe arches, and lathe-turned multi-flanged basalt/sandstone columns.
  - `chHornedRoof`, `chScallopVault`, `chRadialOculus`, `chRekhaSpire`, `chKundBasin`: swooping concave horned roofs, scalloped verdigris-copper nymphaeum vaults with giant radial stained-glass oculi, curvilinear *rekha-amalaka* Sun spires, and stepped *kund* water-courts with carved bull/makara spouts.

## Registered Buildings & Seed Range (`8801–8813`)

| Key | Seed | Declared `w × d × h` | Wealth | Description |
|---|---:|---:|---|---|
| `chic-mod-poor` | `8801` | `11.6 × 12.0 × 6.8` | `poor` | `horned_pile_hut`, `battered_fret_cottage`, `moss_basalt_cell` |
| `chic-mod-middle` | `8802` | `15.6 × 16.4 × 10.4` | `middle` | `tapered_drum_court`, `kund_courtyard_house`, `ribbed_vault_hall`, `keyhole_rowhouse` |
| `chic-mod-rich` | `8803` | `21.0 × 22.0 × 15.0` | `rich` | `nymphaeum_oculus_manor`, `mandapa_oculus_compound`, `rekha_clan_sanctuary`, `lotus_terrace_villa` |
| `chic-mod-moss-shrine` | `8804` | `15.6 × 16.4 × 10.4` | `middle` | High-moss (`0.80`) & `PRESET_POLICIES.shim_old_capital` Vothic `detailMix` showcase |
| `chic-planter-manor` | `8811` | `18.0 × 18.8 × 11.6` | `rich` | Fortified Chichani planter manor with keyhole gate, *Blïtrit* frieze & Hoysala watch-loggia |
| `chic-slave-lines` | `8812` | `19.6 × 14.8 × 6.2` | `poor` | Low mossed basalt & iron-barred slave barracks + guard post inside a stone-and-stake stockade |
| `chic-overseer-post` | `8813` | `14.8 × 15.6 × 12.8` | `middle` | Tapered battered basalt watch & bell tower + purple *Blïtrit* blood-reed dye-vats & drying racks |

## Build & Verification

```powershell
$env:KRATOR_ALLOW_PLAIN_BUILD="1"; python kits/chichani/build.py
python tools/check_port.py kits/chichani
python tools/check_trades.py kits/chichani
python tools/check_views.py kits/chichani
node kits/chichani/tests/test-modular.js
node kits/chichani/tests/test-modular-draw.js
node kits/chichani/tests/test-modular-interiors.js
python kits/chichani/verify.py kits/chichani/dist/chichani.html --assert --cut --no-cache
```
