# kits/ringsea-pirates: port audit

*Written for `tools/check_port.py` (GODOT-PLAN.md, section 3). Edit the **Tag** and **Note** cells and the text under "Notes": a rerun keeps them and refreshes the numbers.*

Tags: `[G data]` engine-neutral, port or export · `[G shader]` rewrite once as a .gdshader · `[G native]` Godot has it, keep for the preview · `[web]` host code, quarantine in `core/host/` · `[draw]` a three.js builder whose output crosses over as meshes.

| | [G data] | [G shader] | [G native] | [web] | [draw] |
|---|---|---|---|---|---|
| KB | 34 (26%) | 0 (0%) | 0 (0%) | 1 (1%) | 96 (73%) |

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.3 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 4.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-pr-mat.js` | 1.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | PBR tuning + local pirates catalog alias |
| `src/40-pr-kit.js` | 34.0 | [draw] | 1 | 0 | 0 | 0 | 0 | 90 | 0 | 0 | 0 | 0 | 0 | upturned hulls, stern-castles, Marr/Hykkousoi/Islander builders |
| `src/50-pr-landmarks.js` | 18.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 45 | 0 | 0 | 0 | 0 | 0 | 4 fixed pirate settlement landmarks (38011..38014) |
| `src/68-pr-trades.js` | 4.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/88p-pr-mod-record.js` | 24.0 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | PIRMOD KMODHOUSE record & hollow KratorInteriors; no three.js, no DOM |
| `src/88q-pr-mod-parts.js` | 15.0 | [draw] | 0 | 0 | 0 | 0 | 0 | 42 | 0 | 0 | 0 | 0 | 0 | PIRMOD_DRAW socketed parts & prDrawGrafts (tri-cultural donor accents) |
| `src/88r-pr-mod-houses.js` | 28.0 | [draw] | 1 | 0 | 0 | 0 | 0 | 68 | 0 | 0 | 0 | 0 | 0 | prModDraw 12-frame drawer & 7 pir-mod-* defs (38001..38007) |
| `src/89-rows.js` | 1.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/90s-pr-ground.js` | 1.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | split: KDRAWN/KSPACE audit + beach/boardwalk sheet aprons |
| `src/92s-pr-views.js` | 2.1 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |

## Notes

- `[G data]` fragments (`26k-kit.js`, `68-pr-trades.js`, `88p-pr-mod-record.js`, `89-rows.js`, `92s-pr-views.js`) carry zero Three.js/DOM calls and zero `||` numeric defaults.
