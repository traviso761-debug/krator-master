# kits/dalab: port audit

*Written for `tools/check_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes".*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes.

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/69d-dalab-mat.js` | 25.4 | [draw] | 34 | 12 | 0 | 0 | 0 | 20 | 0 | 0 | 0 | 0 | 0 | DPAL, painters, materials, kit items |
| `src/69e-dalab-helpers.js` | 27.3 | [draw] | 4 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | dn* building blocks |
| `src/70-dalab-dwellings.js` | 11.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/71-dalab-trade.js` | 18.4 | [draw] | 6 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 |  |
| `src/71c-dalab-town.js` | 17.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/72-dalab-civic.js` | 20.9 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/72b-dalab-marks.js` | 4.3 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | hold gate, banners, posts |
| `src/73-dalab-sacred.js` | 20.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/74-dalab-ranch.js` | 5.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/77-dalab-trades.js` | 5.3 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | Voth census table: plain data |
| `extra/75-dalab-lake-works.js` | 21.0 | [draw] | 4 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | Nulab lakefront & vat works |
| `extra/88o-dalab-hollow-drum.js` | 4.2 | [draw] | 2 | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | dnDrumBody hollow N-gon drum shell |
| `extra/88p-dalab-mod-record.js` | 16.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | DMOD spec on core/modhouse; no three.js, no DOM |
| `extra/88q-dalab-mod-parts.js` | 8.5 | [draw] | 2 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | DMOD_DRAW part wrappers |
| `extra/88r-dalab-mod-houses.js` | 7.5 | [draw] | 1 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | dmodDraw & dalab_mod_poor/middle/rich defs |

## Notes

Extracted from `settlements/dalab/src` (`PLAN-REVAMP.md` D-R0, 2026-12-05).
