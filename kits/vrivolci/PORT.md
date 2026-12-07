# kits/vrivolci: port audit

*Written for `tools/check_port.py` (GODOT-PLAN.md, section 3).*

| Fragment | KB | Tag | THREE | canvas | DOM | events | loop | geom | shader | inst | ray | store | net | Note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `src/00-head.html` | 1.0 | [web] | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | page shell |
| `src/26k-kit.js` | 5.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | no three.js, no geometry, no DOM |
| `src/28-vr-mat.js` | 1.2 | [draw] | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | material hooks |
| `src/40-vr-kit.js` | 14.8 | [draw] | 3 | 0 | 0 | 0 | 0 | 52 | 0 | 0 | 0 | 0 | 0 | hybrid substrate + Gaulish roof & dual-scale toolkit |
| `src/41-vr-hybrid.js` | 5.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 20 | 0 | 0 | 0 | 0 | 0 | defaced-Eye spirals, Torcs & Ogham-folk steles |
| `src/50-vr-dwell-poor.js` | 5.8 | [draw] | 1 | 0 | 0 | 0 | 0 | 10 | 0 | 0 | 0 | 0 | 0 | Giant drums & runaway freedman cots |
| `src/51-vr-dwell-mid.js` | 6.2 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | dual-scale steadings & shop-houses |
| `src/52-vr-dwell-rich.js` | 4.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 4 | 0 | 0 | 0 | 0 | 0 | Torc-captain bayt & trilithon dun |
| `src/53m-vr-mod-record.js` | 6.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | pure KMODHOUSE record |
| `src/54m-vr-mod-draw.js` | 5.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | modular house drawer |
| `src/55-vr-freedmen.js` | 6.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 | Nazari, Wingman, Dalabi & Tungang freedmen houses |
| `src/56-vr-terrace-street.js` | 4.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 10 | 0 | 0 | 0 | 0 | 0 | Tallwalls terrace & rille street |
| `src/60-vr-cult.js` | 7.6 | [draw] | 0 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 | Hall of the Unchained & shrines |
| `src/61-vr-civic.js` | 9.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 | Council of Torcs, bath & truce halls |
| `src/62-vr-defence.js` | 8.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 20 | 0 | 0 | 0 | 0 | 0 | Tallwalls gate, ramparts & bastions |
| `src/62b-vr-citadel.js` | 7.9 | [draw] | 0 | 0 | 0 | 0 | 0 | 22 | 0 | 0 | 0 | 0 | 0 | citadel trilithon gate, clan roundhall & gorge bridges |
| `src/64-vr-works.js` | 9.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | four-arm rille-forge, dyeworks & mines |
| `src/64c-vr-undergate.js` | 7.4 | [draw] | 0 | 0 | 0 | 0 | 0 | 20 | 0 | 0 | 0 | 0 | 0 | Undergate 12.4 m wheel forge, nitre works & wall cells |
| `src/65-vr-trades.js` | 9.6 | [draw] | 1 | 0 | 0 | 0 | 0 | 16 | 0 | 0 | 0 | 0 | 0 | truce bazaar, trades & rille quay |
| `src/66-vr-farms.js` | 7.8 | [draw] | 0 | 0 | 0 | 0 | 0 | 14 | 0 | 0 | 0 | 0 | 0 | paddy mill, millipede barn & farms |
| `src/68-vr-trades.js` | 7.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 44-row Voth census trade mapping |
| `src/89-rows.js` | 2.2 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | sheet row families |
| `src/90s-vr-ground.js` | 2.1 | [draw] | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 0 | 0 | 0 | KDRAWN, KSPACE & site aprons |
| `src/92s-vr-views.js` | 2.4 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | camera views |
| `src/93b-bio-45-vr-init.js` | 2.6 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | flora fields & BIO.init |
| `src/93b-bio-80-vr-flora.js` | 3.8 | [web] | 0 | 0 | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | flora build & texture hook |
| `src/93e-vr-export.js` | 2.8 | [G data] | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | core/export adapter |

## Notes

(none)
