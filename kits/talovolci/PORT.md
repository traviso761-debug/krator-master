# kits/talovolci: port audit

*Written for `tools/check_port.py` (GODOT-PLAN.md, section 3).*

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.0 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 4.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-tv-mat.js` | 1.2 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | material hooks |
| `src/40-tv-kit.js` | 14.2 | [draw] | 3 | 0 | 0 | 0 | 0 | 48 | 0 | 0 | 0 | 0 | 0 | architectural toolkit |
| `src/41-tv-spiral.js` | 5.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | spiral, triskele & Ogham builders |
| `src/50-tv-dwell-poor.js` | 5.4 | [draw] | 1 | 0 | 0 | 0 | 0 | 10 | 0 | 0 | 0 | 0 | 0 | poor roundhouses & cots |
| `src/51-tv-dwell-mid.js` | 7.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 8 | 0 | 0 | 0 | 0 | 0 | clan steadings & Godstep court |
| `src/52-tv-dwell-rich.js` | 6.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 8 | 0 | 0 | 0 | 0 | 0 | Gallo-Izani villas & dun-hall |
| `src/53m-tv-mod-record.js` | 6.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | pure KMODHOUSE record |
| `src/54m-tv-mod-draw.js` | 6.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 12 | 0 | 0 | 0 | 0 | 0 | modular house drawer |
| `src/56-tv-spiral-village.js` | 4.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 10 | 0 | 0 | 0 | 0 | 0 | Spirladunon spiral village |
| `src/60-tv-cult.js` | 7.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | fanum, nemeton & Ogham monuments |
| `src/61-tv-civic.js` | 9.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | basilica, thermae & civic halls |
| `src/62-tv-defence.js` | 7.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | murus gallicus & garrisons |
| `src/64-tv-works.js` | 9.8 | [draw] | 1 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | bloomery, sawmill, ropewalk & mines |
| `src/65-tv-trades.js` | 9.6 | [draw] | 1 | 0 | 0 | 0 | 0 | 18 | 0 | 0 | 0 | 0 | 0 | macellum, dyeworks, trades & quay |
| `src/66-tv-farms.js` | 6.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 | watermill, comb-press & farms |
| `src/68-tv-trades.js` | 7.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 44-row Voth census trade mapping |
| `src/89-rows.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | sheet row families |
| `src/90s-tv-ground.js` | 2.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | KDRAWN, KSPACE & site aprons |
| `src/92s-tv-views.js` | 2.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | camera views |
| `src/93b-bio-45-tv-init.js` | 2.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | flora fields & BIO.init |
| `src/93b-bio-80-tv-flora.js` | 3.8 | [web] | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | flora build & texture hook |
| `src/93e-tv-export.js` | 2.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | core/export adapter |

## Notes

(none)
