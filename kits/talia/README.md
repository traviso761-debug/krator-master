# kits/talia: the Talia kit

Talia: Iziz's vassal university and caravan city at the foot of the eastern passes, founded by the Talei; Greek and
Byzantine forms with baroque, neoclassical and Indian dress on the civic and the rich, white with Iziz orange accents
(built on the Iziz Vernacular contract).

The design is `PLAN.md`; what this kit shares with the Iziz Vernacular and Pylon is `settlements/iziz/VASSAL-KITS.md`;
the governor's palace blueprint is `palace/`; the owner's reference pictures are in `refs/`.

```
cd kits/talia && python3 build.py                     # dist/talia.html: the kit sheet, with the Vernacular beside it
python3 verify.py dist/talia.html --assert --views "Overview,Mixed street — middle — eye level" --out shots
```

**How it builds.** The kit is written on the Vernacular's contract (`VERN.def`, the `vn*` helpers, the `v*` kit items;
`settlements/iziz/API.md`), so it is built on the Vernacular's own page with no copy of it: `build.py` runs the port
lint here, then `settlements/iziz/build.py --kit kits/talia`, which merges `src/` into Iziz's one fragment order (a
fragment name that clashes stops the build), takes `targets/` and `kit.json`, and applies Iziz's build rules (a
`reseed(N)` per builder, no seed collisions, no shared-scope name clashes) to these fragments too. `verify.py` runs
`settlements/iziz/verify.py` on the page (its probe and invariants are Iziz's).

**Writing a building.** A named `function buildTal*(G,o){reseed(94xx+(o.v|0)); ...}` in a `src/7?t-tal-*.js`
fragment, then `VERN.def({key:'tal_*', ..., tags:TA_TAG(style, wealth, type, lit), w, d, h, build})`. Seeds 9401-9799
(dwellings 9401-9499, trade 9501-9599). Walls through `vnBody` (a hollow body once the kit has an interior set), doors through `vnDoor`,
so they match the Vernacular's sizes; windows are arches (`tanArch`). Colours from `TAPAL` (`src/69t-tal-mat.js`); the
orange is the Vernacular's own; gilt (`TAPAL.gilt`, the `taGilt*` items) only on rich and civic work. Talia's helpers
are `tan*` (`src/69u-tal-helpers.js`). Add the key to a row in `targets/kit/89z-rows.js` and, at its tier, to the
mixed street.

## What is in it

| Row | Keys (the reference pictures in `refs/`) |
|---|---|
| Poor, whitewash | `tal_cube_house` (talia2), `tal_lane_row` (talia2, talia5: `o.len` houses), `tal_hill_stack` (talia2, talia fancy: three tiers on a white retaining mass; on a slope the site's terrain carries it) |
| Middle | `tal_loggia_house` (talia), `tal_dome_house`, `tal_tenement` (talia14: the orange quarter, the bridge to the Vernacular), `tal_arcade_block` (talia13) |
| Rich (lit, gilt) | `tal_palazzo` (talia (2): the imperial stair), `tal_jharokha_house` (talia3), `tal_peristyle_villa` |
| Trade — civic (lit, gilt) | `tal_customs_house` (the Emperor's customs on the east road: a baroque front up an imperial stair, the weighing court with its beam balance between two vaulted bonded stores, the road gate), `tal_bourse` (the caravan exchange: a square hall in a Corinthian arcade under the great drum-dome; taliaint3 inside, P6), `tal_bath` (talia hall: the domed hall, two wings of small domes, the pool court in its colonnade) |
| Trade — the caravan road | `tal_caravanserai` (a two-storey gallery round a court, the gate under a jharokha, corner towers, camel bays off the back walk, crawler bays through the back wall), `tal_agora_stoa` (a Doric-and-Ionic stoa before a row of shops; `o.len`), `tal_warehouse` (four barrel vaults over the stores, a walled loading court) |
| Trade — the street | `tal_shop_arcade` (shops under an arcade on piers, two storeys of flats over), `tal_inn` (a merchants' inn round a galleried court, a carriage gate, the tap room), `tal_press` (printers and bookbinders: the screw press in an open bay, a drying loft of printed sheets on the roof) |
| University — the core (lit, gilt) | `tal_uni_hall` (talia (3): eleven bays, an ochre ground storey, cobalt oculi, the clock tower under a gilt onion), `tal_uni_cloister` (talia-cloisters: two storeys of galleries round a court, orange coffered walks, a ring-and-meander floor, the gate passage under an orange vault), `tal_uni_library` (taliaint: a rotunda of two arcaded storeys under a ribbed dome and a lantern, a Corinthian portico), `tal_uni_senate` (a baroque front, paired columns, the imperial stair, a cupola) |
| University — faculties and the rest | `tal_uni_faculty` (`o.v` 0, 1, 2: 5, 7 or 9 bays; a cupola from 7, domed end pavilions at 9), `tal_uni_anatomy` (a three-storey drum under a tile cone and a skylight lantern), `tal_uni_hospital` (the Innocenti's loggia: Corinthian columns, cobalt roundels, ranges round a court, the chapel dome), `tal_observatory` (a banded tower, a gallery, a verdigris dome with its slot open), `tal_uni_college` (`o.wealth` 'rich' or 'poor'; place a poor one with `o.lit` false: a court, the hall under a tile roof, the chapel dome, the gate tower) |
| The arts | `tal_odeon` (a half-round cavea under a low ribbed dome, an Ionic portico), `tal_academy` (a classical front of niches and windows, the studios under a sawtooth of north lights), `tal_theatre` (open air: twelve tiers, five aisles, an arcaded outer wall, the scaenae frons; it stands on its wall on flat ground), `tal_uni_gallery` (the Glyptothek: blind walls of statue niches, glass clerestories, an Ionic portico, a domed rotunda), `tal_glasshouse` (talia hall: a glass dome with gilt ribs on a drum of glazed arches, two glass wings, a pool) |
| Civic | `tal_temple` (talia fancy, talia-temple: a Byzantine cluster on a podium, the axial stair, the pointed portal with the Sun and the Giant on its leaves, the star rose, four towers under melon domes, the egg dome on a drum of cobalt windows, the apse; a landmark, about 38 m), `tal_chapel` (talia3 (2): a white egg dome and rib spire), `tal_council_house` (a Corinthian temple front on a podium), `tal_fountain` (a nymphaeum: three statue niches, an aedicule, gilt spouts, a basin), `tal_memorial_spire` (talia-memorial: gadrooned domes, a lotus ring, the lathe spire, a reflecting pool), `tal_sky_bridge` (talia11: `o.len` span, `o.deck` deck height (not `o.y`, the placer's base); `o.piers` false in a city, where its ends meet two buildings) |
| The city wall | `tal_wall` (one segment `o.len` long, default 12: round-topped merlons capped in orange), `tal_wall_tower` (w 8: walls butt it at x = +-4), `tal_east_gate` (talia ornament: the Gate of the Passes, lotus roofs over two drum towers, a cusped arch under a sunburst, the road 5 m clear along z; walls butt it at x = +-10). On the sheet laid with no gaps, as a wall is built |
| The governor's palace (`src/74t-tal-palace.js`, lit, gilt) | `tal_governor_palace`: the govpalace massing on its blueprint (`palace/BLUEPRINT.md`; the building's x = -v, z = 1 - u, so every pavilion, court and stair stands where the sheets put it): a white marble terrace on a moulded base, the imperial front stair with an orange runner and lions on its newels, the hall block's two storeys of white arcades (Corinthian columns and a gilt frieze below, a balustraded gallery and a lit Ionic arcade above), the great drum of lit arches between pilasters under an orange-tiled dome with sixteen gilt ribs and a white lantern with an orange cupola, seven chhatri pavilions (melon domes in tile or verdigris with gilt ribs; the two rear residence pavilions jali-screened above), the straight outside stair on the chancery flank landing under a small pediment, the walled forecourt with its gate piers under chhatris, the round kitchen, the garden. One row on the sheet (views "Governor's palace", "Governor's palace — eye level"); the guard's barracks stand outside the grounds, not in this def |
| The mixed street, six rows | each tier's Talia buildings between Vernacular ones of the same tier (`vern_house_poor_*`, `vern_house_mid_*`, `vern_shops` and `vern_tavern`, `vern_market`, `vern_shops`, `vern_tavern` and `vern_warehouse` for the trade row, `vern_house_rich_*`); `vern_school`, `vern_watch_house` and `vern_hospital` for the civic row) |

**The helpers** (`src/69u-tal-helpers.js`): `tanArch` (round, pointed, cusped or flat; a fill of dark, glass, lit, blind,
marble or cobalt; a band of boxes in segments, `tanArcBand`, so the band keeps its width on any span; jambs, keystone,
sill, rail, reveal), `tanArcade`, `tanLoggia` (70t: a real recess to the springing, a dark head above), `tanColumn` (a
lathe with entasis; Doric, Ionic, Corinthian or plain capitals, gilt on the rich), `tanColonnade`, `tanBalustrade` and
`tanParapet` (instanced balusters), `tanEntablature` (architrave, frieze, dentils, cornice), `tanString`, `tanPilaster`,
`tanPediment`, `tanScrollGable`, `tanDome` (hemisphere, egg, melon with ribs, onion), `tanDrum`, `tanLantern`,
`tanDrumDome`, `tanKiosk` (the chhatri), `tanJharokha`, `tanJali`, `tanWallStair`, `tanImperialStair`, `tanMosaicRing`,
`tanMeander`, `tanRoundBox` (rounded vertical edges), `tanParapetWall`, `tanPot`, `tanTrail`, `tanVault` (a barrel vault with closed ends), `tanCourtGallery` (one storey of an
arcaded gallery round a court, each corner column once, a gate's bay kept clear), `tanShopFront` (an opening, a folded
door leaf, a counter of goods, an awning and a sign). P4 adds `tanArcRun` (boxes round a horizontal arc: a theatre's tiers,
a ring), `tanLotus` and `tanLotusRoof` (petals edged in gilt), `tanSunburst`, `tanCoffers` (a coffered soffit),
`tanStatue` and `tanNiche`, `tanSpandrel` (closes the face between an arch and a level line), `tanOculus` (a round
window in a ring band), and `tanDrum` takes `round` (the 24-sided drum) and the windows' size. Kit items (`src/69t-tal-mat.js`,
prefix `ta`): marble, gilt, tile, cobalt boxes; discs; ribs and rings; the column and baluster lathes; echinus and bell;
domes in tile, marble, plaster and gilt; egg and onion lathes; the tile cone and hip; pointed heads in the fill materials.

**No dark voids** (the owner, 2026-10-19). Every opening is a door, a window or an open portal, never a black plate:
`tanArch` takes a dark fill (or none) as a DOOR when it is door-shaped (2 m or more, taller than wide, no sill or rail;
`o.door` overrides) and as a WINDOW otherwise.

**Real doors and real glass** (the owner, 2026-11-03; `core/door`). A door is walnut leaves under a glazed fanlight
(`tanArchDoor`, `tanDoorLeaves`): real leaves through the Vernacular's `IZDOOR.leaf` (records in `KDOOR`, stable ids
`<def key>@x,z.n`; two, mirrored, over 1.4 m wide), which open with E or by an NPC (`KDOOR.open`) on a hollow body, standing in
the cut wall's middle, and stand shut and locked on a solid one. A window is core/door's glass (`KGLASS`: `taWinB` is the
clear pane, `MAT.izGlass`, the Vernacular's own; the lit fill the warm pane; the cobalt the `stained` kind) with glazing bars
(`tanGlaze`): on a hollow body in the cut (the room behind it), elsewhere over the room card (`taRoomB`, `taDiscD`,
`taGableD`, `taHalfD`: the room's dim back, `KGLASS.SPEC.room`). A round head and a door's fanlight are half discs
(`taHalfG`, `taHalfL`, `taHalfC`), so two panes never lie over one another and the card leaves the doorway clear.
`tanDoor` and `tanWin` stand in for the Vernacular's `vnDoor` and `vnWin` (on a hollow face they are those). The loggias open their heads into the
recess under orange vaults; the court galleries alternate doors and windows; the slits are glazed between stone lips; the
observatory's slot shows its shutters drawn back and the telescope; the palace's light courts are glazed over.

**Interiors and furniture (P6).** `kits/catalog/krator-master-furniture-talia.js` is Talia's culture: 27 pieces (tub
armchairs and ottomans in orange, the white sofa, brass and walnut tables, the plaster bench and wall niche, the painted
chest and the jar stand, bookcase, map and specimen cases, the plaster and canopy beds, the hearth, the lectern, the
scholar's desk, the slate, the globe, the easel, the modelling stand, the kilim and the meander rug, the palm planter, the
brass lantern, the aedicule). `kits/interiors/sets/talia.js` furnishes 35 of the kit's 45 items (one per key, the faculty's
three sizes each; the caravanserai and the stoa since 2026-11-09) and registers Talia's room kinds, `lecture` and `studio`; the rest say why they are skipped. The page
bundles them through `kit.json` (`furniture`, `interiorSets`). With an item, a body is hollow: `tanRoundBox` then draws one
hollow body with round corner piers. Check: `cd kits/interiors && python3 verify.py dist/interiors-sets.html --sets
--assert --query set=talia`.

**The governor's palace's rooms** (2026-11-09). The palace's item in the set is not planned but explicit: 49 rooms from the
blueprint's sheets G and U (`palace/`), and the item's `plan` (the cells in the blueprint's (u, v), the edges between them, the
doors, the pavilions) is what the builder draws inside (`talpInterior`, 74t): partitions with their doors on core/door, rails
round the hall's well, glass to the light courts, the upper floor, the private and back stairs, the dais and the hall's
coffered ceiling, and the seven pavilions as hollow drums (`talpRing`, `talpDisc`). Walkable (F): the upper floor, the
pavilions' upper floors and the stairs are core/walk records. X cuts it away like any building. With `?interiors=0` the
palace is the solid exterior it was.

**Next** (PLAN.md section 8): the interiors the set still skips (the library's rotunda, the anatomy theatre, the glasshouse:
KNOWN_ISSUES.md), the palace's undercroft, the owner's eye-level review of P2.

## Keepwell (the Order of Historians' second house; 2026-12-07)

`python3 build.py --target keepwell` writes `dist/keepwell.html`; `python3 verify.py dist/keepwell.html --assert` checks it;
`node tests/test-keepwell.js` checks the plan. The house the owner scoped (`core/region/KEEPWELL-SCOPE.md`: about 800 residents, a
mixed Talia, Order and Oidong style, on the rise in Talia where the pass road leaves): `targets/keepwell/87kw-kw-plan.js` is the plan
(`KEEPWELL`: the 800 by role; the core, the School of Operatives, the lay ward and the Gate Court set out by `core/hall`, the Command
on its terrace; the house's rules), `87kx-kw-draw.js` draws it (the Talei dress for the Vernacular layer's hall and chapter drawers,
read in place from `kits/iziz-vernacular/extra/87ha`, `87hc` through `kit.json`'s `targetExternal`; the Oidong Command and the
switchboard's tower; the precinct wall). `core/hall` comes in as this target's core module. The kit sheet does not take any of it.
