# Result: Lacquerware for Xanadu and the Eternians (2026-12-05)

Branch: `gemini/lacquerware` in worktree `C:\Users\travi\Documents\krator-gemini-lacquer` (branched from `origin/main` at `eba52cffb`; not pushed or merged).

## 1. Commits

| Part | Commit | Scope |
|---|---|---|
| **Part 1** | `0d39f5219` | `kits/crops`: enriched existing `lacquer-tree` (*Lacquer sumac*, *Toxicodendron vernicifluum*) with urushiol skin-blister `hazard`, added explicit Vale (`xanadu`) + NW-lowlands (`nwlowlands`) vs `eastabyss` (`abyss-lac`) test, logged `card.tree.lacquer` prompt (#92) in `core/materials/PROMPTS-NEEDED.md`, rebuilt and verified `kits/crops/dist/crops.html`. |
| **Part 2** | `c6ee402eb` | `kits/xanadu` & `kits/eternian`: added `xa_lacquer_works` (2 variants, Tibetan-Persian battered humid curing chamber + exterior slatted damp-curing cabinets, tapping pots & sap casks, 0.90 m wet-polishing bench under awning, bounded 3-tier shelves of full-size bowls/boxes/trays) and `et_lacquer_works` (seed 7406, hexagonal State hall under celadon ogee roof with 6 catalog interior pieces, west tapping pots & sap cisterns, north monumental damp-curing cabinets over water pans, east 0.90 m wet-polishing bench under celadon canopy, bounded 3-tier iron-and-timber display racks). Registered in `XA_TRADES`, `ET_TRADES`, `FAMILIES`, and `91v-xasheet-views.js`. Rebuilt, GPU-verified on `arc`, and updated `PORT-BASELINE.json` for only the 3 changed pages (`kits/crops/dist/crops.html`, `kits/xanadu/dist/xanadu.html`, `kits/eternian/dist/eternian.html`). |
| **Part 3** | `89fe06b6f` | `core/region/data/xan-tune.js`, `core/region/data/jj-tune.js`, `core/simulation/test-sim.js`, `core/region/tests/test-xan-economy.js`: added `lacquersap` (`crop: 'lacquer-tree'`, `kg_m3: 1020`) → `lacquer` (`kg_m3: 1080`) → `lacquerware` (`kg_m3: 380`) goods and batch recipes (`lacquerRefine` 1.25→1 kg in 6 h; `lacquerWork` 0.5→1 kg in 32 h). Wired Xanadu sap tapping (`p1` 4 t/yr, `p2` 6 t/yr), Erehwon workshops (`er.lacquer_refine`, `er.lacquer_works` using `xa_lacquer_works`), internal roads (`road.er-th`, `road.er-qb`, `road.qb-ks`, `road.ks-sb`), and gateway exports (`gate.dalab`, `gate.yuni`, `gate.iziz` via the Twins). Wired Eternian production at `pw.palewharf` (`et_tea_garden` + `et_lacquer_works`). Zero overlap with `claude/sim-master-1203` (`p3` `cookingoil`, `lake.cross` honey, `road.ks-sb` `cookingoil` lines left untouched). |

## 2. Tests Run and Counts

- **`node core/names/test-names.js`**: 11 passed, 0 failed (no new native-language names invented; see open canon questions).
- **`node kits/crops/tests/test-crops.js`**: 50 passed, 0 failed (including new `lacquer-tree` Vale / NW-lowlands vs `abyss-lac` check).
- **`python kits/crops/verify.py kits/crops/dist/crops.html --assert`**: all passed (50 node tests + 5 sheet checks + all universal asserts).
- **`python tools/harness.py lock --lane arc -- python kits/xanadu/verify.py kits/xanadu/dist/xanadu.html --assert --views "Lacquer workshop (new)"`** (`KRATOR_GL=gpu`): OK — all 14 kit invariants (`651 sites of 192 defs`, `tags-vocabulary unknown 0`, `XA_TRADES 19 carried`, `showcase-budget 8.55M / 8.80M`) and all universal asserts passed on Intel Arc 140T.
- **`python tools/harness.py lock --lane arc -- python kits/eternian/verify.py kits/eternian/dist/eternian.html --assert --views "The works (P6)"`** (`KRATOR_GL=gpu`): OK — all 16 kit invariants (`104 sites`, `et_lacquer_works 6 furniture pieces`, `tags-vocabulary unknown 0`, `ET_TRADES 41 carried, 0 gaps`) and all universal asserts passed on Intel Arc 140T.
- **`python tools/port_baseline.py`**: 559 pages, 0 differ from baseline, 0 LFS pointers (updated only the 3 intentionally rebuilt pages).
- **`node core/simulation/test-sim.js`**: all passed (including new 3-stage `lacquersap -> lacquer -> lacquerware` zero-sum ledger test).
- **`node core/region/tests/test-jj-economy.js`**: 18 passed, 0 failed.
- **`node core/region/tests/test-five-tunes.js`**: 14 passed, 0 failed.
- **`node core/region/tests/test-region-guards.js`**: 4 passed, 0 failed.
- **`node core/region/tests/test-ambush.js`**: 15 passed, 0 failed.
- **`node core/region/tests/test-xan-economy.js`**: 75 passed, 1 failed (all 75 economy, ledger, and new lacquerware checks passed — Erehwon imported 8.5 t `lacquersap`, made 7.0 t `lacquer` and 13.7 t `lacquerware`, exported 1.7 t `lacquerware` by caravan; the single failure is the pre-existing wall-clock timing check `388 s` vs `< 240 s` under concurrent host load, which already measured `356 s` on unmodified `origin/main`).

## 3. Screenshots (Inspected)

- Xanadu lacquer workshop (`xa_lacquer_works`, both variants):
  `C:\Users\travi\.gemini\antigravity\brain\602ff9ab-353e-4793-adc1-e43f59b504fb\scratch\shots\xanadu\00-Lacquer_workshop__new_.png`
- Eternian Works row (`The works (P6)`):
  `C:\Users\travi\.gemini\antigravity\brain\602ff9ab-353e-4793-adc1-e43f59b504fb\scratch\shots\eternian\00-The_works__P6_.png`
- Eternian lacquer workshop close-up (`et_lacquer_works`):
  `C:\Users\travi\.gemini\antigravity\brain\602ff9ab-353e-4793-adc1-e43f59b504fb\scratch\shots\eternian\cam.png`

## 4. Open Canon Questions

1. **Tree name & native spellings:** `kits/crops` already held `lacquer-tree` named `"Lacquer sumac"` (*Toxicodendron vernicifluum*) with `home: ['xanadu', 'nwlowlands']`. Should Xanadu and the Eternians share this single species or split into two regional cultivars? And what are their native Xanadui and Eternian names (using `core/names` typed spellings)?
2. **Card & Godot cargo props:** `card.tree.lacquer` has been logged in `core/materials/PROMPTS-NEEDED.md` (#92). For Godot's `CANONICAL_TRADE_GOOD_MAP` (`godot/krator/item_catalog.gd`) and `cargo_amounts.json`, `lacquersap` (`1020 kg/m³`), `lacquer` (`1080 kg/m³`), and `lacquerware` (`380 kg/m³`) are currently tagged on the sim goods tables only; dedicated `.glb` trade cargo props (sap cask, sealed lacquer jar, padded lacquerware crate) can be added in the next props pass.
3. **Workshop look & regional craft details:** Xanadu's `xa_lacquer_works` uses crimson, jet-black, and turquoise-inlaid wares with gilt rims in a Tibetan-Persian battered curing chamber + open polishing portico; Eternian's `et_lacquer_works` uses obsidian-black, vermilion, and celadon-inlaid wares with brass/gilt stringing in a hexagonal State hall under celadon tile. Confirm if either culture prefers a different palette, decorative motif, or indoor-only curing room.
4. **Price, domestic consumption, and trade volume:** Current provisional volumes are 10 t/yr raw sap in Xanadu (`p1` 4 t + `p2` 6 t) yielding ~7 t refined lacquer and ~13.7 t finished lacquerware with `T.gateWant.lacquerware = 14 kg/day` (~5.1 t/yr export demand across Dalab, Yuni, and Iziz/Twins) and 6 t/yr sap at Eternian `pw.palewharf`. Confirm target annual trade tonnage, qud/credit pricing once priced gateways land, and whether the Citadel (`T.diet.court`) and Pleasure Dome (`T.diet.dome`) should consume `lacquerware` directly. Also note that `PROPOSAL-ETERNIANS.md` does not yet have its own `eternian-tune.js` region file (`pw.palewharf` in `jj-tune.js` is the Eternians' current active sim settlement).

---

## 5. Fix Round & Owner Rulings (2026-12-05)

Addresses both the owner's answers to the open questions and [HANDOFF-GEMINI-LACQUERWARE-FIX.md](file:///C:/Users/travi/Documents/krator-master/HANDOFF-GEMINI-LACQUERWARE-FIX.md) (still on `gemini/lacquerware`, not pushed or merged).

### New Commits

| Commit | Scope |
|---|---|
| `f9bb6faaa` | **Per-culture lacquer trees, prompt #94, and workshop motifs:** split into `vale-lacquer` (Vale lacquer tree, `home: ['xanadu']`) and `lacquer-tree` (Eternian lacquer sumac, `home: ['nwlowlands']`), keeping `abyss-lac` (`eastabyss`) untouched; renumbered `card.tree.lacquer` from #92 to #94 and updated the count line to 8 (`tools/textures/check_prompts.py` passes); added Coleridgean/literary gilded display screen & doorway cartouche to `xa_lacquer_works` and gold-on-black-lacquer `core/script` ideogram display boards (`look: 'heir'`) to `et_lacquer_works`; rebuilt, GPU-verified on `arc`, and updated `PORT-BASELINE.json` for only the 3 changed pages (`0 differ`). |
| `a0a824561` | **Trade cargo props (`godot/data/props/trade/`):** added 3 socketed 1K PBR `.glb` props (`min_y = 0.00000 m`) via `godot/tools/build_trade_goods_wave.py` — `lacquer_sap_tapping_cask.glb` (1,044 tris, 0.36×0.36×0.44 m, holds 0.028 m³ / 40 kg), `refined_lacquer_jar_crate.glb` (2,312 tris, 0.48×0.40×0.36 m, holds 0.024 m³ / 38 kg), and `lacquerware_padded_chest.glb` (1,712 tris, 0.54×0.42×0.34 m, holds 0.048 m³ / 28 kg) — wired into `cargo_amounts.json` and `CANONICAL_TRADE_GOOD_MAP` (`godot/krator/item_catalog.gd`) with densities `1020`, `1080`, and `380 kg/m³`. |
| `5abf3926d` | **Fix 1 (mass-balanced timber core) & Fix 2 (demand matching, bounded stock):** updated `T.chain.lacquerWork` (`xan-tune.js`) and `pw.lacquer_works` (`jj-tune.js`), wired `timber` to Erehwon via `road.er-qb` (`expect.s57bkv9741.timber = 16`), added `lacquerware` relay `expect` on `road.er-qb` (`9.5`), `road.qb-ks` (`4.7`), `road.ks-sb` (`4.7`), `road.er-th` (`lacquersap: 1.2`), and continuous off-map gateway demand (`feeds: { lacquerware: exp.lacquerware }`) on `gate.dalab.blakhed`, `gate.yuni`, and `gate.iziz` (keeping `people === 0` and zero-sum ledger). `T.diet.court`, `T.diet.dome`, and `claude/sim-master-1203` lines remain untouched. |

### Recipe As Written

```js
lacquerRefine: { in: { lacquersap: 1.25 }, out: { lacquer: 1 }, hours: 6 },             // 1.25 kg -> 1.00 kg (0.25 kg water/dross lost)
lacquerWork:   { in: { timber: 1.0, lacquer: 0.12 }, out: { lacquerware: 1 }, hours: 32 } // 1.12 kg -> 1.00 kg (0.12 kg turning shavings/offcuts)
```

### Xanadu Tonnages Before vs. After (1-Year Run, `T.gateWant.lacquerware = 14 kg/day` = `5.11 t/yr`)

| Metric | Before (`89fe06b6f`) | After (`5abf3926d`) |
|---|---|---|
| Raw `lacquersap` tapped (`p1` + `p2`) | ~10.0 t (`p1` 4 t, `p2` 6 t) | **0.87 t** (`p1` 420 kg, `p2` 450 kg) |
| Refined `lacquer` made (Erehwon) | 7.0 t | **0.595 t** (595 kg) |
| `timber` core imported (Erehwon via `road.er-qb`) | 0 (no core) | **4.9 t** |
| Finished `lacquerware` made (Erehwon) | 13.7 t | **5.1 t** |
| `lacquerware` landed at gateways (Dalab + Yuni + Iziz/Twins) | 1.7 t | **4.7 t** (within 8% of 5.11 t want) |
| Erehwon end-of-year `lacquerware` stock | ~12.0 t (unbounded buildup) | **544 kg** (< half a season's output; steady-state production 5.1 t/yr matches 5.11 t/yr demand) |

*Root cause of the original 1.7 t export cap:* `road.er-qb` lacked a `lacquerware` relay `expect` for Qiblai, and off-map gateways (`eats: {}`, `people: 0`) stopped importing once their one-time `want * expect` buffer filled (`448 kg` Yuni + `598 kg` Iziz + `1,703 kg` Dalab = `2.75 t`). Adding relay floors on `road.er-qb` / `road.qb-ks` / `road.ks-sb` and `feeds: { lacquerware: exp.lacquerware }` on those three off-map gateways resolved both without altering population or ledger balance.

### Updated Screenshots (Inspected)

- Xanadu (`xa_lacquer_works` with Coleridgean gilded display screen & doorway cartouche):
  `C:\Users\travi\.gemini\antigravity\brain\602ff9ab-353e-4793-adc1-e43f59b504fb\scratch\shots\xanadu-v2\00-Lacquer_workshop__new_.png`
- Eternian (`et_lacquer_works` with gold-on-black-lacquer `core/script` ideogram display boards):
  `C:\Users\travi\.gemini\antigravity\brain\602ff9ab-353e-4793-adc1-e43f59b504fb\scratch\shots\eternian-v2\cam.png`

### Fix-Round Test Counts

- **`python tools/textures/check_prompts.py`**: PASS (8 prompts, 8 fenced blocks, 0 table rows).
- **`node kits/crops/tests/test-crops.js`**: 50 passed, 0 failed (227 crops).
- **`python kits/crops/verify.py kits/crops/dist/crops.html --assert`**: all passed.
- **`python tools/harness.py lock --lane arc -- python kits/xanadu/verify.py kits/xanadu/dist/xanadu.html --assert`** (`KRATOR_GL=gpu`): OK (all 14 kit invariants + universal asserts).
- **`python tools/harness.py lock --lane arc -- python kits/eternian/verify.py kits/eternian/dist/eternian.html --assert`** (`KRATOR_GL=gpu`): OK (all 16 kit invariants + universal asserts).
- **`python tools/port_baseline.py`**: 559 pages, 0 differ from baseline, 0 LFS pointers.
- **`node core/simulation/test-sim.js`**: all passed (including `lacquerware mass conservation: 1.12 kg >= 1.00 kg` and zero-sum ledger).
- **`node core/region/tests/test-xan-economy.js`**: 75 passed, 1 failed (all 75 economy, ledger, mass-balance, demand-match, and bounded-stock checks passed; only pre-existing 240 s wall-clock timing check exceeded under host load).
- **`node core/region/tests/test-jj-economy.js`**: 18 passed, 0 failed.
- **`node core/region/tests/test-five-tunes.js`**: 14 passed, 0 failed.
- **`node core/region/tests/test-region-guards.js`**: 4 passed, 0 failed.
- **`node core/region/tests/test-ambush.js`**: 15 passed, 0 failed.

