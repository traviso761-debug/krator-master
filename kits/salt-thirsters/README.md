# The Salt-Thirsters kit (BF-05)

The Salt-Thirsters (the Dust-Cloaks; boss Dry-Tongue): ruined caravaneers and Solta salt-pan debtors who hold a fallen Ancient
triple-barrel culvert in the scarp above the salt lake's south shore (about 1149,1142 on the scale model) and rob the
Yuni-Mantis road and the salt trains for water, grain and salt. `PLAN.md` is the plan of record (the owner's answers,
2026-12-14); `core/region/BANDITS-PIRATES-BOUNTIES-SCOPE.md` BF-05 is the faction.

```
python3 tools/build.py kits/salt-thirsters                         # dist/salt-thirsters.html
python3 kits/salt-thirsters/verify.py kits/salt-thirsters/dist/salt-thirsters.html --assert [--interiors]
node kits/salt-thirsters/tests/test-sth.js                          # the shack record, every rule over 1,500 seeds a site and standing
node core/camp/outlaws/test-camp-salt-thirsters.js                  # the sub-camp rows and the culvert HQ
```

| file | what |
|---|---|
| `src/88p-sth-mod-record.js` | `STHMOD` ([G data]): the band's shacks on `core/modhouse`: frames bay, lean-to, cart shack, tent shack, salt-mud hut; standing raider, sworn, court; site culvert, highway, solta; wear sound, patched, failing; the rules (no black voids, the bay fits the barrel, the court carries the cracked waterskin, containers hold what the annex says) |
| `src/88q-sth-fixed-record.js` | `STHFIX` ([G data]): the HQ's fixed pieces (the culvert, court, vault, stores, cistern, cages, forge, market, pen, gate, hide, cairn, barricade), the store's stock for a census, the court's room |
| `src/40-sth-kit.js` | the toolkit: straight walls with door gaps, leaves (hide, canvas, cart planks, plank, trash-rack grille), covered vents, jars and sacks that hold what they say, the band's dress |
| `src/88r-sth-mod-houses.js` | the shacks' drawer and the defs `sth-<site>-<standing>` |
| `src/88s-sth-fixed.js` | the fixed pieces' drawer and the defs `sthf-<piece>`; a chamber piece takes `o.inShell` to draw its contents in the culvert |
| `core/camp/outlaws/54-camp-salt-thirsters.js` | opt-in: `KCAMP.CULTURES.saltthirster_solta` and `_road`, `KCAMP.saltThirsters.hq()` (the culvert's chambers allotted to the HQ's slots), `.sub()` |

Prefixes: `sth_` (camp keys), `STHMOD`, `STHFIX`, defs `sth-*` and `sthf-*` (`st_` is the Stalkers' in `kits/mechs`).
Culture `saltthirster` (added to core/tags at load, `53z`); interiors take the Dasri, nomad, scrap and generic furniture.
