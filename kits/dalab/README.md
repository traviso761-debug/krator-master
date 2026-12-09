# kits/dalab

The Realm of Dalab's building kit, extracted from `settlements/dalab/src` (`PLAN-REVAMP.md` D-R0, owner ruling #15, 2026-12-05).

## Structure

- `src/` (`dalab.FILES`): `69d-dalab-mat.js` (`DPAL`, textures, materials, `dalab-bevel` `KHOOK`, sculpted Eye/biogel/Thracian kit items), `69e-dalab-helpers.js` (`dn*` helpers, including Thracian *crepis*, Doric *echinus* columns, Sveshtari four-armed Giant Telamon piers, *pelta* shields, and pediments), `70-dalab-dwellings.js`, `71-dalab-trade.js`, `71c-dalab-town.js`, `72-dalab-civic.js`, `72b-dalab-marks.js`, `73-dalab-sacred.js`, `74-dalab-ranch.js`, `74b-dalab-grown.js`, `74c-dalab-clinics.js`, `74d-dalab-giants.js`, `74e-dalab-logistics.js`, `74f-dalab-census-trades.js`, `77-dalab-trades.js`.
- `extra/`:
  - `75-dalab-lake-works.js` (`dalab.LAKE`, Nulab's lakefront and breeding-vat pieces).
  - `88o-dalab-hollow-drum.js`, `88p-dalab-mod-record.js` (`DMOD` on `core/modhouse`), `88q-dalab-mod-parts.js` (`DMOD_DRAW`), `88r-dalab-mod-houses.js` (`dalab_mod_poor`, `dalab_mod_middle`, `dalab_mod_rich`).
  - `87hr-dal-hall-record.js` (`DAHALL` on `core/hall`, `[G data]`) and `87hs-dal-halls.js` (Dalab's dress for `vncDraw`, `kits/iziz-vernacular/extra/87hc`, and the def `dalab_hall_chapter`): the Order's regional chapter (HM-17; `core/hall/PLAN-CHAPTERHOUSES.md`, C2), cream render on andesite, shingle hips, the gate's pylons in grey andesite with relief, a Thracian crepis round the drum, the tower a plain stone stele-tower; no red and no teal. `dalab.HALLS`; settlements/dalab's `set` target shows it whole and cut (row at z -660) and `verify.py --assert` runs the halls' checks on it. The old `dalab_chapterhouse` (the port's drifted copy) stays until C5.
- `tests/`: `test-modular.js`, `test-modular-draw.js`, `test-modular-interiors.js`.

## Sheet & Consumers

The kit's showcase page is built by `settlements/dalab/build.py` (`dist/dalab-set.html`), where Dalab's library pack (`materials.json`, `tex/`) lives. Downstream settlements (`span`, `ledge`, `shelf`, `nulab`, `blakhed`, `thalaba`) read `kits/dalab` fragments in place.
