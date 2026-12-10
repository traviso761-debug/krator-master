# kits/highlands: known issues

- [x] (2026-12-08) **The kit sheet's interiors stood inside solid blocks** (as-built sbuilt/REVIEW.md: 19 of 829 rooms reached).
      uild.py never took the Vernacular's hollow walls (69e, 69e6), so ?interiors=1 furnished rooms the street doors
      could not reach and KDOORCUT stayed empty. paths.update(khl.HOLLOW) in uild.py: 642 of 829 reached.
      sheet_verify.py --interiors checks the page as furnished (the hollow defs' leaves are unlocked there by design).
- [ ] **25 planned doors not cut** (	ools/asbuilt/doors_expected.json, auto): 8 on the arcaded tenement
      hl_rep_house_mid_c and its reclaimed twin (69e6 aPlanDoors reads .poly, not the first level's footprint:
      TODO.md ride-along), 17 on no hollow face (the farmstead's byre, poor house B's lean-to, the arsenal's fronts, the
      scavengers' depot, the wall towers, the koshki towers, the saltpeter mill). 187 rooms still cut off.
- [x] (2026-11-21) **Full Voth census trade coverage for the Slavic / Carpathian / Novgorodian `rustic` Highland set (`src/81c-rus-trades.js`, `src/81d-rus-water.js`, `src/89-hl-trades.js`).**
      Added 33 `hl_rus_*` craft, food, hospitality, civic, sacred, *ostrog* defence, agricultural, and highland lake/fjord/riverfront buildings (`80-rus-dwell.js` and `81-rus-village.js` kept untouched so vendored copies in `settlements/dalab` and `settlements/reedlake` incur zero vendor drift). `HL_TRADES` now carries 41 of 44 Voth census trades across `republican` and `rustic` with **0 gaps and 0 partial rows**, leaving `na` only on the 3 non-highland tropical/arthropod rows (`chinampa growers`, `beetle herders`, `elephant bug handlers and station hands`).
- [x] (2026-11-19) **Painted Men (`tribal`) separated into standalone `kits/painted-men/`.**
      `kits/highlands` holds purely the `republican` and `rustic` sets with Slavic / Rus' / Carpathian woodcarving, *rospis'*, *nalichniki*, *prichelina*, *okhlupen'*, and solar *rozetka* / *kolovrat* motifs.

See `settlements/highlands/KNOWN_ISSUES.md` for settlement-level notes on Roketstad's terrain doors and `?interiors=1` hollow-wall reachability.
