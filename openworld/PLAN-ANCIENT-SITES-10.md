# Ten more Ancient sites (plan, proposal, 2026-12-15)

Asked 2026-12-15 (the owner): "Let's scope some more ancient sites, give me 10 proposals". Scope only: short pitches to
pick from, nothing built. The proposal, with every pitch and the open questions, is the doc "Ten more Ancient sites
(proposals)" (https://claude.ai/artifact/W5RMBJp4THNoN6MLaD6XWk). This file is the plan they would be built on if picked.
Every name is a working name.

They follow the five guarded ruins (`openworld/xanadu-sphere/PLAN-GUARDED-RUINS.md`) and the two extraplanar sites
(`PLAN-EXTRAPLANAR-SITES.md`), but are spread across the crater, and each is a building type `LORE.md` section 4 lists
("What they left") that no site on the map shows yet. **None is extraplanar**: the agreed rule keeps visitors from
elsewhere to Ancient's Valley, the Begging Bowl, the Long Minute and the Tethered Storm, and a new one needs the owner's OK.

## 0. Status

| Step | What | State |
|---|---|---|
| A0 | this plan, the proposal doc | done |
| A1 | the owner picks: all ten, with the doc's defaults (2026-12-21, "build the 10 proposed stations") | done |
| A2 | the records, `core/delve/sites/32-delve-world.js` (`KDELVE.SITES.world()`); `core/delve/test-delve-world.js` (43) | done |
| A3 | the presets, `core/hazard/27-core-hazard-world.js` (sedate, arrest, inertFlood, flashFire, foamDrone, tideGate, lineRestart, sledRun) | done |
| A5 | **built in Godot, not as a `kits/ancients` page**: main retired the HTML pages on 2026-12-15 (CLAUDE.md). See section 4 | done |
| A4 | the `KDELVE.DRESS` rows and setpieces as catalog pieces | owed (the Godot set pieces stand in) |
| A6 | `ruin` pins on the scale model, `RELICS-SCOPE.md` rows; `LORE.md` lines done (6.13) | pins and rows owed |

## 1. The sites

Points are scale model 5.1 pixels (2 km a pixel); heights decoded from `model/data/h.png` with `smodel.page.heights`
(through `page.grid`/`page.gpx`), regions from `defRegs`, neighbours from `defSetts`, read 2026-12-15. Each point was
checked against the 99 ruins, ruined and inhabited arcologies and caverns already in `defSetts`: none is within 40 km.

| Id (proposed) | Name | What it was | px | Height | Region | Nearest on the map | Main danger | Guardians |
|---|---|---|---|---|---|---|---|---|
| `as-ward` | the Ward | hospital | 660,640 | 3,381 m | Iron Republic, n highlands | Irongate 73 km, Lipp 75 km, Roketstad 162 km | the house "admits" intruders: sedation, restraint, quarantine seals; mould in the isolation wing | `an_mender` x3, `an_courier`, `an_watcher` |
| `as-stacks` | the Cold Stacks | data vault | 667,290 | 6,564 m | NW outer wall (sasquatch tribes' polygon) | Frost-Jaw Camp 166 km | inert-gas flood on heat at a door; thin air, cold | `an_sweeper` archivists, `an_watcher` |
| `as-drywell` | the Dry Well | missile silo field | 870,1040 | 756 m | crater drylands S (Talovolci, Iziz) | Pylon tin outpost 51 km, Pylon 76 km | shaft, pooling propellant gas, the lid's dawn cycle, blast doors | `an_trooper` x2, `an_lifter` |
| `as-candles` | the Candles | fuel depot (tank farm) | 1320,1120 | 3,600 m | e badlands, Yuni Emirate | Upsprings 85 km, Yuni 130 km, Locus 187 km | vapour pockets, flash fires, tar | foam drones (`an_lifter` dress), `an_watcher` |
| `as-pens` | the Pens | submarine pens in a sea cliff | 829,961 | cliff, ~0.7-1.4 km over the Ring Sea | Ring Sea shore, crater drylands S | Hook 86 km | the tide floods the galleries twice a day | hull crawlers (`an_sweeper` dress), `an_watcher` |
| `as-nest` | the Nest | crashed aerial drone carrier | 940,690 | -988 m | hyperjungle N, Shell Province | Port Goto 48 km, Kautoa 85 km | falls, shifting hull, centipedes | `an_wasp` x6, `an_watcher` |
| `as-lockup` | the Lockup | police station, detention block | 420,660 | 935 m | Eternal State, NW lowlands | Ling-Kou 58 km, Fulcrum 81 km | arrest and lock-in, restraint foam, hunger | `an_trooper` x2 (restrain, not kill), `an_watcher`, `an_courier` |
| `as-crib` | the Crib | robotics works | 1095,1010 | 2,540 m | Hill Talei, Empire of Iziz | Samarfera 40 km, Talia 108 km | the line restarts and finishes guardians; presses, welders | `an_porter` (crane), `an_mender` x2, what the line makes |
| `as-larder` | the Larder | seed and gene vault | 400,1150 | 6,601 m | SW outer wall, Realm of Dalab | Rokwal 127 km, Dalab 175 km | cold, thin air, scheduled doors that trap, ice falls | `an_gardener` x2 |
| `as-rail` | the Long Rail | mass-driver launch rail, 43 km | breech 1400,300; muzzle 1380,308 | 2,575 m to 9,637 m | NE outer wall, Outland Gate | The Gate 92 km | charged capacitors, running sleds, near vacuum at the muzzle | track crawlers (`an_porter` dress), `an_watcher` |

Lore proposals the pitches make (each an open question in the doc, default given there): the Nest makes one of the lore's
"drone carriers" an aircraft (Q3); the Dry Well's missile has an empty payload bay (Q2); the Lockup's register gives
Ancient names and charges only (Q4); the Crib makes keeper-class bots, never a 9 m mech (Q5); the Long Rail fed the
Station (Q6); the Larder is the sister site of Dalab's God (Q8).

Kept clear of: every `ruin`, `ruined arcology`, `inhabited ruin`, `arcology` and `cavern` in `defSetts`; Hub 01 and the
Stalker Peaks; the SE basin (the frontier kits' ground, where Ancient salvage is scarce by decision); the owner's rule
(2026-12-10) of no black void doors or windows.

## 2. Core adoption (written first, as the README asks)

| Module | Taken for |
|---|---|
| `core/rand` (`KRAND`) | every seeded choice: which tank still holds fuel, which bed holds bones, the line's finished walkers |
| `core/tags` | every site, room, hazard, guardian and find registered before it is drawn |
| `core/delve` (`KDELVE`) | the site records (a new `sites/32-delve-world.js`), the audit, the dressing (`22-core-delve-dress.js`) |
| `core/hazard` (`KHAZ`) | `sentry`, `blastDoor`, `discharge` (`25`), `gas` pooling (`21`), `crush`, `fall`; new presets owed: `tideGate` (from `core/water/tide`), `inertFlood`, `foamDrone`, `arrest` |
| `core/ruins` (`KRUINS`) | `watch` on every ruined shell and wreck (the Nest's three sections, the Rail's fallen viaducts) |
| `core/water/tide` (`KTIDE`) | the Pens' flooding cycle |
| `core/terrain` | `KRUBBLE` for scree, carve patches for the rooms cut into rock (Stacks, Larder, Pens, Dry Well) |
| `core/space` (`KSPACE`) | the guardians' and hazards' index |
| `core/atmos` | the shared sky; the thin air at the Stacks, the Larder and the Rail's muzzle |
| `core/cavelight` | the dark inside, the dead cyan strips |
| `core/door` | every door, hatch, shutter and grille (no voids) |
| `kits/ancients` | the shells, as one target (`worldruins`) with a row a site, like `guarded` |
| `kits/interiors` | the rooms (`ROOM()`), doors counted in `KDOORCUT`; `tools/asbuilt` on the page |
| `kits/mechs` (`KratorMechs`) | the guardians by key; the three new dresses (hull crawler, track crawler, foam drone) on existing frames |
| `kits/catalog` | finds as cargo with mass and density; the Candles' fuel bounded by the tanks drawn (`CARGO.md`) |
| `kits/crops` | the Larder's seed lines, if the owner wants new crops from it |

## 3. Steps (once sites are picked)

- **A2 records.** `core/delve/sites/32-delve-world.js`: one `KDELVE` record per picked site; `test-delve.js` grows a
  case per site (audit passes; a negative per new rule).
- **A3 hazards.** The new presets in `core/hazard/27-core-hazard-world.js` with a `tools/ktest.js` test (`T.neg` with a
  fault and a fix each).
- **A4 dressing.** `KDELVE.DRESS` rows and setpieces per site; new catalog pieces staged as the ruins' were.
- **A5 page.** One `kits/ancients` target, `worldruins`, a row a site, read from the records; `verify.py --assert`
  (nothing floats, doors cut, tells first, budgets); `tools/asbuilt` and its `REVIEW.md`.
- **A6 map and lore.** `ruin` pins on the scale model (an edit edition), `LORE.md` lines, `RELICS-SCOPE.md` rows,
  Godot after.

Suggested first three: the Candles (Yuni's sphere, a real economic good), the Ward and the Dry Well, which need only
built mechs and existing hazard presets.

## 4. As built (2026-12-21, Godot)

- `core/delve/export-godot.js` writes `godot/data/delve/world_sites.json` (`krator-delve-set` v1, the ten records). Rerun it after
  changing `32-delve-world.js` or the presets.
- `godot/krator/delve/kdelve_site.gd` draws any delve record: each inside cell a room with an opening cut in its wall for each
  link (door, blast-door, pressure-door, shutter, grille, gate, hatch, ladder, breach: a frame and leaf, bars or rubble, never a
  void), a covered passage where two rooms' openings do not meet (sloping between decks), a third of the roofs fallen by hash
  (none under rock), light strips and lamps by the cell's `light`, each hazard's tell outlined on the floor in its colour, each
  guardian as its Mechs-kit walker (`an_*`, with the dress drawn on: foam-drone, hull-crawler, track-crawler, crane), each
  find as crates sized by mass. It is generic: the guarded ruins and the extraplanar sites can use it (R8, X6).
- `godot/krator/delve/kdelve_world_specials.gd`: each site's set pieces (section 1), standing on the record's cells.
- `godot/ancient_sites.tscn`: the ten on a 5 x 2 grid 400 m apart (a station, not the map), `--at=<id>` and `--at=<id>-in`.
- `godot/tests/ancient_sites_test.gd`: every site drawn, every inside cell a room, every link's openings, open ones walkable
  and shut ones solid, passages clear, guardians resolved and standing on what is drawn, finds laid; negative pairs.
- Simplifications, owed: cells deeper than 1 m (the Dry Well's capsule level, 30 m down) are drawn at grade; ladders are drawn,
  not climbable; hazards are drawn as tells, not run live (`KHazardSet`); the sites are not yet placed on the open world at
  their `px` (the record carries `px`, `elev`).

### 4a. Quality pass (2026-12-21, the owner: "do quality pass")

- Every room is furnished: `core/delve/sites/33-delve-world-dress.js` adds `KDELVE.DRESS` and `SETPIECES` rows for the ten sites
  (197 pieces: the ruins' own `anr_*` fittings and the delvers' `dv_*` camps, fallen ceiling panels and remains), laid by
  `KDELVE.dress` clear of every opening's lane, the guardians' stands and the finds' rows, and audited (`dressAudit`) in the
  export. Rooms the station dresses with its own set pieces (the Ward's beds and theatre, the Crib's line, the Lockup's cells,
  the Rail's halls, the Larder's first two vaults) take no rows. The Godot drawer instantiates each from the ruins prop kit
  (`KratorRuinProps`); the test checks every record drawn and none floating. The prop GLBs (`godot/data/props/ruins`) are LFS.
- Finds and guardians stand where the records put them (`findRows`, the guardians' ring), not at the cell's centre.
- Ground: each site stands on its own patch (snow, jungle litter, badland, gravel) reaching past every yard.
- Shells: a plinth round each room, a cornice and roof plant on standing roofs; the Stacks' and Larder's rock no longer cuts
  through their portal rooms.
- Light: each roofed room has an interior reflection probe; the scene's fill light takes less of the sky (`sky.gd`
  `ambient_sky_scale` and `ambient_tint`, opt-in, default unchanged: the sky rewrites the environment's ambient every update,
  so it is set there); poured floors are matt.
- Rock (the owner: "we may want to pull in 3rd party rock assets"): six CC0 scans from Poly Haven
  (`godot/assets/third-party/polyhaven-rocks`, read at run time by `krator/rocks/kph_rocks.gd` with generated LODs, on
  `kph_rock.gdshader`: tint, snow on what faces up, dust in the hollows). The Stacks' and Larder's massifs are scanned cliffs
  (flanks on the ground, a crown laid over the buried rooms' roofs, cliffs across the portal face) round a hidden core; every
  site has rocks strewn round it in groups, clear of its cells. The test checks none floats and none reaches into a room. The
  owner's licensed rock packs (the open-world scatter) are not in a cloud checkout; a station could take them where present.
