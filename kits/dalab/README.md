# kits/dalab

The Realm of Dalab's building kit, extracted from `settlements/dalab/src` (`PLAN-REVAMP.md` D-R0, owner ruling #15, 2026-12-05).

## Structure

- `src/` (`dalab.FILES`): `69d-dalab-mat.js` (`DPAL`, textures, materials, `dalab-bevel` `KHOOK`, sculpted Eye/biogel/Thracian kit items), `69e-dalab-helpers.js` (`dn*` helpers, including Thracian *crepis*, Doric *echinus* columns, Sveshtari four-armed Giant Telamon piers, *pelta* shields, and pediments), `70-dalab-dwellings.js`, `71-dalab-trade.js`, `71c-dalab-town.js`, `72-dalab-civic.js`, `72b-dalab-marks.js`, `73-dalab-sacred.js`, `74-dalab-ranch.js`, `74b-dalab-grown.js`, `74c-dalab-clinics.js`, `74d-dalab-giants.js`, `74e-dalab-logistics.js`, `74f-dalab-census-trades.js`, `77-dalab-trades.js`.
- `extra/`:
  - `75-dalab-lake-works.js` (`dalab.LAKE`, Nulab's lakefront and breeding-vat pieces).
  - `88o-dalab-hollow-drum.js`, `88p-dalab-mod-record.js` (`DMOD` on `core/modhouse`), `88q-dalab-mod-parts.js` (`DMOD_DRAW`), `88r-dalab-mod-houses.js` (`dalab_mod_poor`, `dalab_mod_middle`, `dalab_mod_rich`).
- `tests/`: `test-modular.js`, `test-modular-draw.js`, `test-modular-interiors.js`.

## Sheet & Consumers

The kit's showcase page is built by `settlements/dalab/build.py` (`dist/dalab-set.html`), where Dalab's library pack (`materials.json`, `tex/`) lives. Downstream settlements (`span`, `ledge`, `shelf`, `nulab`, `blakhed`, `thalaba`) read `kits/dalab` fragments in place.
