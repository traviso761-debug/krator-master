# Theodiga province in Greater Xanadu (Godot, sphere 01): the plan

Written 2026-12-14 by the theodiga-province session for the owner's approval, before any building. Branch
`claude/theodiga-province-6f9ec8`, cut from the integration tip `claude/merge-1205` (e07ba10b0), with
`claude/theodiga-port-ee8ddd` (d17d656af) merged onto it (d5d99b96f).

The owner's request (2026-12-14), in order:
1. move Theodiga's town onto the shelf beside the dam and terrace it up the slope, on the Xanadu modular kits, with a hill
   adaptation for the Scrap Xanadu kit like the Atitlan kit's;
2. a shrine at the Dome to every monastic order of Xanadu;
3. a dock village at the Āis Drāi's mouth, with a trail to the city;
4. one or two more villages (`core/hamlet`);
5. Misṭ-Gārḍan and its hinterland;
6. the flora bugs (flower cards drawn as squares, plank branches).

Every frame below is **the dam's frame at scale 1**, as `godot/data/theodiga/town-ground.json` has it:
- x runs east across the span from the axis;
- z runs downstream;
- y is metres over the dam's foot. The foot is -720.9 m (sphere), the crest +280 (-440.9), Lake Theodiga +191 (-530).

The Ālph's way at the axis is (0.389, 0.921) in drawn x, z, so in the owner's first screenshot (camera at u -237, w +164,
looking east) the green shelf is the east side's crest terrace.

## 1. The site as it is

| | where (dam frame) | height over the foot | notes |
|---|---|---|---|
| **The shelf** (the owner's `1.webp`) | x 228-480, z -248 to +520 | +280 (crest level), 95% under +304 | 0.09 km², level. This is xs01's crest terrace (`xa_region_ground.gd` `TH_TERRACE_*`): it is cut, but nothing stands on it |
| The slope behind it | x 500-800 | +290 to +600 | slope about 1.0 (45 degrees). A gully crosses it at z about +200 (the bench's stream) |
| The east bench (today's town) | x 700-1,900, z -500 to +300 | +620 to +690 | 0.83 km² of level ground. The town of 423 lots and 3,941 people stands here now |
| The east shore of Lake Theodiga, at the Āis Drāi's mouth | x about 290-380, z -950 to -650 | +191 (the water) rising to +350-500 by x 450 | shore wall slope 0.8-1.5; no flat ground except the river's own notch. The drawn river runs on under the reservoir to x -247, z -707 |
| The gorge floor below the dam | (option D of 2026-12-08) | | 0.05 km²: the salvage yards and silt fields, as before |

The page's own geometry (BLUEPRINT.md):
- the Dome on the Water stands on its piers in the lake, just upstream of the crest;
- the pilgrims come along the crest and walk into the Dome.

## 2. Theodiga city on the shelf (request 1)

### 2a. The ground: one numbered model edit
The shelf is 0.09 km² and the town needs about 0.6 km², so the ground has to change. I propose one records-only scale-model
edit, keyed next in the queue. It is **5.1e54** if that key is still free; the coordinator assigns it. It works like
edit 53 (records only, no raster change: the shelf is under one model pixel) and Viridian's `lf_viridian_bench`: two
`core/world` landform records (`41l-world-landforms.js`, kind `bench`, plus a new kind `terraced`), which xs01's region
code applies in Godot in place of today's hand-placed `TH_TERRACE_*` box.

- **`lf_theodiga_shelf`** (bench): the shelf widened to about x 220-700, z -420 to +620, level at +280 to +300, falling 1-2%
  to the gorge for drainage. That gives about 0.45 km² gross. The fill comes from the cut in the slope behind it, so cut and
  fill roughly balance. Its north end meets the lake's shore wall at about z -420.
- **`lf_theodiga_terraces`** (terraced): the slope above the shelf, x 700-950 over the same z span, laid back from about
  1.0 to a mean of about 0.45 (+300 to +420). It is graded as treads for terrace rows, about 12-15 m deep with 4-6 m risers,
  so a row of houses stands on each tread and its retaining wall is the row below's back wall. That gives about 0.25 km².
- **Above +420 the slope stays natural** (laid back from 1.0 to about 0.8 where the road needs it) up to the bench at +620.
  The road climbs it in switchbacks, with the cliff stair and the counterweight hoist (`kits/warden-cliff`) from the old plan.
- **A quay terrace at the Āis Drāi's mouth** (bench, about 120 x 60 m at +193, by the river's notch) for the dock village
  (section 4). It goes in the same edit.

Checks after the re-bake:
- the shelf's level within ±1 m of the record;
- the terrace treads' rise and run within 10%;
- no lot of the new town on ground steeper than its form takes;
- the dam's block, the reservoir and its clip unchanged (`xanadu_dam_test` 41/41);
- Lake Theodiga's level and outline unchanged.

Each check has a negative case.

### 2b. Water ("where water is much easier to reach")
The shelf is 89 m over the reservoir, so the reservoir's water has to be lifted. Two sources:
- **the dam's own works:** the BLUEPRINT already has the old penstock and the rising main under the crest, which turn the
  Great Wheel. Their tail feeds a cistern chain under Gate Square;
- **a leat off the Āis Drāi,** taken above the crest's height upstream and run along the contour to the shelf's north end, as
  a stone channel with sluices. It gives running water by gravity to the fountains, the bath, the dyers and the terraces' rills.

Water in the town is drawn as real water (core/water), not decals.

### 2c. The layout, from low to high
The census is kept at about 3,900 (the page's 4,019, within 35% a quarter, as `test-th-town-world.js` checks), with the
page's quarters re-sited:

| zone | where | what |
|---|---|---|
| **Gate Square and the crest's head** | the shelf's west edge at the dam's east abutment, crest level | the A+ crest terrace's programme, finally on its ground: Gate Square, the Warden's House, the rich hostels (Qiblai `qb_hostel`, `qb_row_rich`), the Pilgrims' Gate onto the crest and the Dome. The middle kora starts here |
| **The bazaar and the square quarter** | the shelf's centre | Bazaar Street along the shelf (z), the serai, the guild halls, the bath, the stores and granaries with real capacity (godot/krator/CARGO.md) |
| **The water quarter** | the shelf's north end, by the lake | the leat's head, the cisterns, the dyers and washers, and the stair and trail down to the dock village |
| **The terraces** (the farmers' and poor quarters, the salvage workers' rows) | the treads x 700-950 | rows on contours stepping up, Atitlan-style: undercrofts on the downhill side, a battered retaining wall a row, stairs between bays. The outer kora runs round the top tread |
| **The salvage quarter's yards** | the gorge floor below the dam (option D), reached by the Salvage Road and a hoist | as the old plan |
| **The bench** (the old site) | x 800-1,500 | the town's fields, and a farming village (section 5) |

### 2d. The kits: modular, and a hill adaptation for Scrap Xanadu
- **Houses come from the scrap modular records** (`kits/xanadu/extra/88s`-`88u`, XSMOD `xa_scrap_mod_poor/middle/rich` on
  core/modhouse), plus 25% fixed houses by the owner's 12-07 ruling. This is `PLAN-MODULAR-CITIES.md` MC6, which waited
  on Theodiga's design. The lot seeds stay in Theodiga's code (XMODCITY `lotPick` with the town's world seed). Civic,
  sacred and trade buildings stay as the fixed Scrap Xanadu and Qiblai defs.
- **The Scrap Xanadu hill adaptation,** like the Atitlan kit's (`88ob-xat-record.js` `XATMOD.DROPS`):
  - XSMOD gets slope forms: `flat`, `cellar`, `one`, `one-tall`, `two`, i.e. undercroft storeys under the street floor on
    the downhill side, in salvage stone and Ancient panels, never a tall plinth. It also gets a `takes(wealth)` range for
    each form, and the skirt and plinth material;
  - a `terrace` frame: a row of houses sharing one retaining wall;
  - a scrap `row` frame, which MC6 needs.

  These are records on core/modhouse with the P1-P11 checks; e07ba10b0 activated those on all 24 modular kits.
- **The web layout:** Theodiga's `40-th-town.js` / `world/lay_town.js` gets the Atitlan plan's passes:
  - lots cut into the ground (`xlCutLots`);
  - slope houses (`xlSlopeHouses`: base, drop, form);
  - terrace runs (`xlTerraceLots`).

  It stays on core/city, and lays the town on the new ground bake.
- **The Godot drawing:** the town drawer reuses xs02's `godot/xsphere/xs_lake_plinths.gd` by preload, not a copy:
  - flush skirts;
  - one battered retaining wall per terrace row;
  - stairs between bays and along the walls;
  - house stoops.

  It also fixes `es_town`'s known gap. `lay_town.js` writes each lot's `ground {lo, hi}`, but no Godot code draws the
  downhill plinth, so 9 steep lots now float on their downhill side.
- **A Godot menu for the scrap modular houses:** `tools/kit_pack.py` gets a `mod_menu` for `xanadu-scrap`, like the
  `xanadu` pack's (`xa_scrap_mod_<wealth>#0..N`), and `tools/kit_rooms.py` gets their rooms. The pack is rebuilt.

### 2e. The sim
The town's census, walking and economy move with the records. The Godot town sim (`godot/krator/sim/town/`, on Skywatch's
model: containers and carriers, a game day of 72 real minutes) is **not on the integration line yet**. It is on
`claude/skywatch-sim-audit`. When it lands, Theodiga is hooked to it from the laid records (people per lot, stores with
their containers). Until then the census and stores are written so the sim can read them.

## 3. The Shrine of the Eight Spokes, at the Dome (request 2)
The Dome is already the shrine (BLUEPRINT.md). The new **Hall of the Eight Spokes** goes in the Dome's drum, round the
inner kora:
- an octagon of eight chapels, one to each Prismarch's order, round the Great Wheel;
- each chapel faces its spoke, so the wheel's spokes point at them.

Theodiga's own clergy (the Keeper of the Dome) are the hosts. The History Monks' delegation keeps the saffron chapel and the
Record's niche.

| spoke | order | its chapel: altar and venerated object, emblem, furniture (catalog keys where they exist) |
|---|---|---|
| 0 crimson | the Flashing Eye (the Red Monastery) | the Eye (rock crystal in a gilt eye; **new piece**), the Ember hearth (`xanadu_ember_hearth`), `xanadu_crimson_banner`, a scout's bearing table, signal mirrors |
| 1 saffron | the History Monks (Longsong) | the Record's niche (a sealed case; **new**), `order_lectern` and `order_bookcase`, the hourglass-in-wheel sigil, electric lamps |
| 2 gold | the Order of the Beacon (the Yellow Monastery) | the Lamp (`xanadu_court_relic_lamp`), `xanadu_court_gold_banner`, `xanadu_register_of_lights`, a lens-cleaning rack |
| 3 green | Viridian Thought (the tea Order, Misṭ-Gārḍan) | the Mother Bush in a gilt tub (**new**), the tea copper, a tea table and cushions, **a new green banner** |
| 4 turquoise | the Iridescent Order | the Prism (`xanadu_court_prism_stand` with a great opal, **new**), `xanadu_court_bow_banner`, a spectrum window screen of moonglass |
| 5 blue | the Azure Dream | the Sleeper (**new**), `xanadu_common_azure_lamp`, a dream cot pair, the dream cup, **a new blue banner** |
| 6 violet | the Violet Storm (House of the Tempest) | the Unstrung Bow over a sword (**new**), `xanadu_court_oath_stone`, `xanadu_court_storm_banner`, the Tempest arms rack |
| 7 white | the White Lily | the Lily in a basin and the healer's bowl (**new**), a hospital bed for the sick pilgrim, **a new white banner** |

At the centre:
- the Great Wheel;
- the Damsel's image (`xanadu_court_damsel_image`);
- the honey and milk altars (`xanadu_court_honey_altar`, `_milk_altar`);
- the dulcimer shrine, prayer wheels and a mani wall round the drum;
- incense burners;
- the reliquary wall;
- the eight `qiblai_court_spoke_banner`s;
- a Prismarch's seat (`qiblai_court_prismarch_seat`) for a visiting abbot.

The Tear stays open, by doctrine.

- **Optional, the owner's call:** a guest niche for Dalab's mission (Dagod's Tokens, the eye in the sun). It is another
  faith, so I would leave it out unless the owner wants Theodiga to be ecumenical.
- **New catalog pieces:** seven venerated objects and three banners. They are the gaps `kits/qiblai/PLAN-GRAND-CHAPELS.md`
  section 6 lists, so they serve Qiblai's grand chapels too. They go in `kits/catalog/krator-master-furniture-xanadu.js`. A
  catalog change reaches every build that takes the catalog: I will run `tools/reach.py` and rebuild and verify what it
  names.
- **How it is built:** the hall is records (rooms, doors, furniture through KFURN's indexed batch) in the clergy's levels'
  pipeline (`xa_theodiga.gd`), not a procedural pavilion. It is lit by the drum's glazing and lamps, and checked by the
  as-built tools and `xa_theodiga_test`.

## 4. The dock village at the Āis Drāi's mouth (request 3)
- **Where:** the east shore of Lake Theodiga at the river's notch, about x 290-380, z -900 to -680, on the quay terrace of
  section 2a at +193.
- **Who:** about 120-150 boatmen, fishermen and porters. It is a `core/hamlet` fishing village (`KHAMLET.village`, its census
  from the hamlet rules) with a trade role: it lands the lake's cargo for the city.
- **What:**
  - the quay;
  - two or three jetties;
  - boat sheds;
  - a warehouse whose stock is bounded by the containers drawn for it (CARGO.md);
  - a net yard;
  - a small shrine;
  - houses stepping up the shore wall on the same Scrap Xanadu hill forms, with some on piles over the water where the wall
    is sheer.

  Boats come from the Ring Sea or the longtail ferry kit, and lake craft are already in the sphere.
- **The trail:** from the quay south and up 90 m to the city's water quarter (the shelf's north end, about x 320, z -420),
  about 550 m of switchback trail at about 1:5, with a porters' stair beside it. It is drawn as a way in the town's records,
  so walking and carriers use it. A cargo hoist beside it is optional.

## 5. One or two more villages (request 4)
Both are on `core/hamlet`, placed with what they work:
- **A. The bench village** (farming, about 200-300 people): on the old town site on the east bench (x 800-1,500, +620-690),
  whose level 0.83 km² is now free. It holds the town's fields (barley, pulses, fodder; `kits/crops` `CROPS.forBiome` for the
  place), threshing floors and granaries. It is joined to the city by the switchback road, the cliff stair and the hoist.
- **B. One of these, the owner's choice:**
  - **B1, the Notch quarry and salvage hamlet** (about 100), on the west plateau by the History Monks' gate (option B's
    flat, +370 over the crest). It works the Ancient spoil and stone for the terraces' retaining walls;
  - **B2, a reed and fishing hamlet** on Lake Theodiga's quiet north-west shore (core/hamlet fishing), ferried to the dock
    village.

  I recommend **B1**: it gives the terraces their stone and the Notch's bridge a life.

## 6. Misṭ-Gārḍan and its hinterland (request 5)
`claude/viridian-plan-134f8b` is already on the integration line (`settlements/viridian/`):
- the plan;
- the survey;
- V3, the record sheet;
- V4, the estate's records;
- V6, a first page, GPU-verified.

Not done:
- V2, the sim;
- V5, the interiors;
- V7, the grange, the hermitages and the village;
- **V8, the open world and Godot**.

**Its site is not in Theodiga's neighbourhood.** The survey chose px 962,1562 on the scarp's apron. That is a mist belt
(Cfb, 813 m, 2,322 mm of rain), ranked third of 9,313 cells for mist tea, in province p5 Siqārp under Kirstabal. In the town
table that is **about 84 km from Theodiga** (`towns.json` `sviridian001` at x 4000, z 44000 against Theodiga's x -65908,
z -2376). The owner has to choose:
- **(a) Build it at its surveyed site** as its own mount in the sphere (`towns.json` already has the entry, with no scene).
  The estate's records (V4) are laid on the 1:20 ground by a `lay_viridian.js` like Theodiga's: the bench, the head house,
  the tea factory, the terraced gardens, the valley village. Theodiga gets a Viridian tea house and the tea chapel, and the
  trade road links them. **I recommend this.** The survey's site is the reason the tea is good.
- (b) Move the estate into Theodiga's province, on the scarp's flank above the Āis Drāi. This throws away the survey (no mist
  belt there, a different climate) and needs a new site study.
- (c) Do (a), and give the province a small Viridian grange or herb garden near Theodiga (a hamlet on the Order's records).

This is the largest part. I propose to do it last, after the city, the shrine and the villages, and to scope V8's Godot
export when we get there.

## 7. The flora bugs (request 6)
Findings so far (a code read; **still to be confirmed with a GPU shot at the owner's three positions**):
- **No biome mask covers this ground.** It is 6.7 km outside Oidong's box and outside God's Hearth's and Opal's. The plants
  come from the generic Xanadu placer (`xa_flora.gd` with its native species in `xa_oriental_flora.gd` and
  `xa_station_flora.gd`). Gemini's biome pass (Oidong and the High Rift) does not grow here, and since 2026-12-08 no web
  kit's flora changed that the Godot import missed. So **this is a Godot-side bug**, not a lagging import.
- **The flower cards drawn as squares (`2.webp`).** `foliage.gdshader` declares `has_tex = true`. `xa_oriental_flora.gd`
  `make_fol` sets the albedo only when the texture loads, so a card whose texture fails to load draws with the default
  white, alpha 1. The scissor never cuts, and the card is a full vertex-coloured quad. The same goes for
  `oh_flora.gd` `mk_foliage`, which turns on the scissor over an opaque fallback grain.
  - Fix: `has_tex = false` and skip the card, with a warning, when the texture is missing.
  - Then find which texture fails in the owner's build: a missing set, an LFS pointer, or a wrong slot. That is the real
    fault. The fix above only stops it hiding.
- **The plank branches with floating sprays (`3.webp`).** The likely sources:
  - `xa_station_flora.gd`: the station conifers build bough rods only for hero trees, as 4-sided tubes, so they read as
    planks, and the pads of non-hero trees float;
  - the peacockfan in `xa_oriental_flora.gd`: its fans are anchored off the curved bough.

  Fix: always build the rod, round, with 6+ sides; anchor the sprays on the rod's own points.
- **The files.** These two have no other session's commits since 2026-12-09. `xa_flora.gd`, `foliage.gdshader` and
  `biome_import.gd` are shared with the Xanadu biome quality pass (local_43eb39d8). If the fix needs them, I ask that session
  first.

## 8. Phases
Each phase ends in its targeted tests, a rebuild and verify of what it reaches, RTX shots judged by eye, and a commit.

| phase | what | done when |
|---|---|---|
| **P0** | flora fix (section 7): GPU shots at the owner's three positions, then the fix | the cards are cut and the branches round and attached in shots at `2.webp`'s and `3.webp`'s cameras; the xs01 perf test unchanged |
| **P1** | model edit 5.1e54 (the shelf, the terraces, the quay), sent to the coordinator's queue; xs01's region applies the landforms in place of `TH_TERRACE_*` (asked of xs01 first) | the checks of 2a with negatives; `xanadu_dam_test` 41/41 |
| **P2** | the Scrap Xanadu hill forms and the terrace and row frames (XSMOD records, P1-P11 checks), the `xanadu-scrap` mod menu in Godot | the modhouse node tests; a kit sheet verify; `xa_furnish_test` on the menu |
| **P3** | the city re-laid on the new ground (lay_town passes, the census kept), drawn with the plinths and terrace walls, the water | `test-th-town-world.js`, `xa_theodiga_town_test`, as-built; shots of the shelf from `1.webp`'s camera and from the terraces |
| **P4** | the Hall of the Eight Spokes (new catalog pieces, the hall's records, furnished and lit) | the catalog verify and what it reaches; `xa_theodiga_test`; as-built REVIEW; shots of each chapel |
| **P5** | the dock village and its trail; the bench village; village B | `core/hamlet` tests; the walking test over the trail; shots |
| **P6** | Misṭ-Gārḍan by the owner's choice in section 6 | scoped when we reach it |

**State (2026-12-15).** P2 is committed (9a92d19ce). P3's layout is `world/hill_town.js` (from `lay_town.js`; `--bench`
lays the old bench town): Bazaar Street and Gate Square on the strip, contour streets every 13 m of height with stair lanes
up the fall line, the fixed buildings where their podium is lowest, the houses row by row on each street's downhill side.
Each slot takes the first of the next 12 queued houses that fits (a rich house 14 m deep cannot stand on the 0.8 band and
waits for a gentler row instead of holding the queue), and a house takes the deepest undercroft form its drop allows with
at most 2.4 m of terrace-stone base below it (`BASE_MAX`, shared with the world test; the drawer's plinth skirt). On the
present ground and on a node estimate of the stamped one, all 423 buildings place (3,941 people, every quarter within
35%); because rows 1-6 lie on the 0.78-0.8 band, about 85% of the houses are `two-tall`.

**The town laid compactly (2026-12-17, the owner: "many rows might not have populated").** The slope under the terraces is 0.78
from the strip to +550 and eases only on the shoulder above it, so the civic and work buildings (13 to 21 m deep) and the rich
houses (14 m) had fit only there: 27 rows were cut and walled, rows 7 to 17 stood empty, and the town's civic heart stood 200 m
above its houses. Now the rows are 20 m of height apart (19 m clear between streets), a fixed building on a row stands on a
battered podium up to `PODIUM_ROW` (civic 17, work 13 m), a rich house on up to 5 m of terrace stone (`baseMax`), each fixed
building takes the lowest row that holds it, and no row is cut above the highest built one: 8 rows and the strip hold all 420
buildings. `test-th-town-world.js` checks that no terrace street stands empty. The town's own ways (terrace streets, stair lanes,
Bazaar Street) are held to the ground they are drawn on in the region's cut, as the villages' are (`_cut_fields`).
**Fronts outward (2026-12-19, the owner: "re-arrange the streets so the facades point outward rather than toward the hills").**
A row's buildings had stood on its street's downhill side, fronts to the street and the hill, and the town showed only its
undercrofts' plain backs from below. Now they stand on the uphill side, fronts and street doors on the street and the valley:
the bench is cut level back from the street under them (every house a flat form), and its wall stands behind them. The verge is
set per bench point (`pts[6]`): `APRON` (5 m, so the region's 4 m cells fall on level ground) where nothing stands, else past
the building's back and `BACK_GAP` (1.6 m) to the wall's foot, held to its deepest over a stair flight's run so the flight climbs
straight behind the houses. A house is not set where its wall would stand over `WALL_MAX` (16 m), a fixed building over
`WALL_MAX_FIXED` (19 m), or within `ROW_CLEAR` of another row's street; a row nothing stands on is not cut. On the 0.78 band
the walls behind the houses run 14 to 16 m, those behind the halls and stores on rows 1-2 up to 19 m. 420 buildings, 3,796
people, 9 rows.
**The walls broken up (2026-12-20, the owner: "break up the walls").** A wall that would rise over `STEP_MIN` (9 m) is two
courses: the lower to a ledge's level (`pts[7]`), a level ledge behind its coping (`LEDGE` 4.5 m, so the region's 4 m cells lie
on it and draw it as grassed ground; 3 m where that does not fit; a 1.5 m paved `SETBACK` shelf where even that does not), and
the upper course from its foot (`pts[8]`) to the ground, its back kept `STEP_CLEAR` from the next row's street. Limewashed
counterforts (`rubble_limewash`) stand against every course's face every 9 m, the copings are flagstone, and where a stair lane
crosses, the upper flight turns back over the ledge. 1,014 of 1,197 bench points are stepped, no course over 11.2 m (22.4 m in
one before). **The ledges planted (2026-12-20, the owner: "plant the ledges").** `xa_theodiga_town.gd build_planting`: shrubs along
every ledge (the sward's own near bushes, `xa_bushes.gd`'s shapes and colours), and creepers hanging over each course's coping
down its face, a curtain of the same leaf cards following the batter, kept off the flights and counterforts; placed by a hash
of (bench, step). 357 shrubs, 1,297 creepers.
**The region's cut was being dropped.** `xs_lake_towns_mount.gd` replaced the region's town cuts with its own after the dam's
town had added its benches' and fields' cuts, so in the open world the terrace streets lay under the slope (they read as
grass) and the fields under its 4 m detail. It now adds to the cuts; a probe found the region's ground within 0.24 m of the
town's under all 344 houses (7 to 11 m over them before).

**P3 (2026-12-15).** The ground is re-baked with the shelf and terraces stamped (`theodiga_town_ground.gd`, the distant sites
skipped; it also moved where other sessions' carves landed since 12-13: the lake basins upstream, the gorge's fillet). On it the
hill town lays 420 buildings, 3,796 people, none unplaced, on 27 terrace streets.
- **The benches** (`hill_town.js` `benches`): each terrace street is cut level into the slope at its downhill edge's ground, a
  battered dry-laid retaining wall (batter 1:8, coping 0.6 m) up its uphill cut, at most 4.6 m; a flight along the wall's face
  where a stair lane crosses. A building keeps 1.6 m clear of a street's uphill edge (`BENCH_KEEP`, the wall's foot and cut).
  `lay_town.js` writes the cut ground (`town-cut.bin`: the bake's ground with every bench cut in, float32 at 1 m on the bake's
  nodes, so it is the bake's own ground exactly wherever no bench is); Godot draws the town on it and the mount cuts the region's
  ground with it through the lake towns' cut (`set_town_cuts`, key `theodiga_benches`, weighted in within 24 m of a bench); the
  ground bake leaves it out.
- **The leat** (`world/leat.js`, 2b): taken off the Āis Drāi at +316 where the river leaves the bake's grid (x 652, z -992) and
  run 1.2 km along the contour, its channel's uphill edge clear of the ground, falling 4.5 m (0.37%) to the head cistern on the
  shelf's north end (x 272, z 19, water +311.45); drawn by Guari's stone canal and basin, core/water's still surface.
- **Checked:** `test-th-town-world.js` 24 of 24 (benches level, no building on a cut, the cut ground the bake's but for the
  benches, the leat falling joined over the ground and clear of the town, each with a negative).
- **Not yet:** the cistern chain under Gate Square from the dam's works, the leat's sluices and the town's fountains, rills, bath
  and dyers (2b); the stair lanes are still ramps on the 0.8 slope between benches; a stair-lane flight's first step is on
  the deck; classic Xanadu's tenth is drawn from the Atitlan stone houses, which have the slope forms, not XMOD `xa_mod_*`.
- **The mix (P3b, 2026-12-15):** QMOD (`kits/qiblai/src/89q6a`) has the slope forms (cellar, one, one-tall, two, two-tall:
  undercroft storeys under the street floor with a back door onto the terrace below, a shallower hill depth `Dhill`, the
  cap allowance `UNDER_CAP` per undercroft storey; drawn in `89q6c`, menu `kits/qiblai/mod-menu.json`, rooms in
  `mod-record.json`), and the hill town takes the second and seventh of every ten houses as Qiblai row houses: 69/20/11 by
  lots (238 scrap, 70 Qiblai, 36 Atitlan of 344 houses; test-th-town-world checks it within 4 points, with a negative). The
  look-ahead is 40 (at 12 the deep houses held the salvage and farmers' quarters' rows and they climbed 250 m). The scrap
  slope forms no longer get the Xanadu wrapper's generic undercroft as well (`72-xa-helpers.js` ownSlope). **Owed:** the
  qiblai and xanadu-scrap packs and xanadu-rooms.json rebuilt with the menus (C: was under 20 GB free), then the Godot
  town test and RTX shots.

Throughout, the xs01 performance test is held at Theodiga with no fps loss. The town and villages are gated by distance
as the stations are (d17d656af).

**P6, part 1 (2026-12-15): the estate in the drawn world.** Misṭ-Gārḍan's estate (`settlements/viridian`, its V4 records)
stands in the gallery's sphere 01 (`--drawn`), mounted by distance like Thalaba (`godot/xanadu/xa_viridian_mount.gd`, the
table's `sviridian001`, mount 4 km, drop 7.1 km):
- `godot/tools/viridian_ground.gd` bakes the region's ground round the pin (8 m, x -3..5 km, z +-3 km;
  `godot/data/viridian/estate-ground.*`);
- the pin itself is the scarp's face at 1:20 (the drawn world shrinks distance about 20 times and height far less), where the
  page's 208 m bench cannot stand, so `settlements/viridian/world/lay_estate.js` sets the estate's core down as a rigid
  placement, a centre and a turn chosen by `--search` for the least cut and fill under its 15 core pads: 830 m south-west of
  the pin, turned -10 degrees, a tenth of the earthwork the pin would need (257k against 2.48M m^3);
- `lay_estate.js` runs the page's own estate fragments (89z rows, 89zva, 89zvb) unchanged on that ground and writes
  `estate-laid.json` (52 places, 27 pads, 234,784 tea hedges, the ways) and `estate-placed.*` (the bake in the placed frame);
- `godot/xanadu/xa_viridian_estate.gd` draws it on the laid-town drawer: every place from the Qiblai and Viridian packs, the pads
  levelled (a pad's level stands inside it; skirts blend only between pads), the tea as MultiMesh cells, colliders, ways,
  furniture; the mount cuts the region's ground to the pads;
- `godot/tests/xa_viridian_estate_test.gd`: 12/12, with negatives.

**P6, part 2 (2026-12-16): the estate's villages and grange.** The owner: the estate and its environs upscaled to about 1,200
people, at the estate's own site and in its own mount. `settlements/viridian/world/lay_villages.js` lays, on the estate's bake
in the pin's frame:
- the valley village (V7, PLAN.md section 11): a `core/hamlet` farming village of 449 on the valley floor south of the hollow
  (about 520 m under the pin), its road up to the foot of the estate's road;
- the tea-road village: a hamlet of 280 (its teahouse the caravans' halt) at the foot of the estate's road, its roads to the
  estate, to the valley village and down to the drawn world's trail (the road to Qiblai);
- the dry garden's grange (`qb_vt_grange`, 10 brothers) on its pad and terrace on the south-west spur, 2 km out, its path to the
  estate's road.
With the estate's 440 that is 1,179. The houses keep the 70/20/10 mix (Theodiga's row: the shared parts moved into
`settlements/theodiga/world/village_kit.js`; Theodiga's villages rebuild to the same bytes). `godot/tools/viridian_ground.gd
--features` adds the region's lakes, streams and trails round the pin (`estate-ground-features.json`, `-lakes.bin`): no
building or road stands in a lake or a stream's bed, nor on ground under a lake's level within 300 m of its water (a small lake
is drawn as a sheet flooded over every joined hollow under its level: the first shots had the valley village's lanes awash
between the two upper ponds, at -507 and -510 over a floor at -530, so it moved east onto the dry floor). The mount draws the villages with Theodiga's village drawer (pin frame)
and the grange with the estate's (placed frame); `--no-viridian-villages` leaves them out. Tests:
`settlements/viridian/world/test-vt-villages.js` 28/28, `godot/tests/xa_viridian_villages_test.gd` 14/14 (with negatives).
Open: (the rice paddies are drawn now: "Fields" below); the grange stands lower
than the plan's 700 m, there being no flat ground on the drawn spur at that height.

**Interiors (2026-12-16).** Every walled building of the town, its villages, the estate (the monastery) and the new villages
and grange is hollow and furnished in Godot, but for the scrap pieces below. Before this, two gaps:
- the scrap drum houses (`xa_scrap_mod_poor` #1, #2: 38 in Theodiga's villages, 24 in Viridian's) were hollow and empty:
  a round room's rects are slices 0.3-1.3 m deep, none of which takes a piece. `XaRooms.inscribed_box` is the largest box
  inside a run of slices; `XaFurnish._rooms_into` takes it only for a room none of whose slices takes a piece, so no other
  house's furniture moved;
- the estate's works and the grange had no rooms (`qb_vt_*`, 13 lots and the grange): `kits/interiors/sets/viridian.js`
  plans ten of them on their builders' own stacks (the withering floor, the rolling and firing halls with their drawn tables and
  stove bench kept clear, the packing house, the still-room, the curing house, the drying house's store, the spring house, the
  grange's lodge with its two dormitories, the pluckers' shelter, the hermitage). The Viridian kit is sealed hollow
  (`tools/skipped_kits_sealers.py`: `needs_hollow_xak`, `interior_sets`), its pack re-exported (`kit_pack.py --export-glb
  viridian`: git-ignored, re-export it in a fresh checkout) and the rooms merged into `xanadu-rooms.json` (all ten hollow in
  the pack). Two builder changes: the firing hall's stoke door on its east end (its only way in), the curing house's door
  on its floor with two steps up (it stood 1.4 m under the floor). Open pieces stay open: the shade house, log yard, tasting
  pavilion, physic garden, tea terrace, chortens, wheel houses, quays, racks, boat sheds, teahouses, wayside shrines.
  The floors stand 1.5 cm over their plinths (the seating rule; laid at the plinth's top they put 1,566 m2 of wood flush on
  ashlar in the withering loft alone, `tools/check_coplanar.py` on the integration branch), the two pieces on bare ground (the
  grange's lodge, the shelter) 15 cm up over a filled base. The grange's pad is now cut into the open world's ground with the
  estate's (`_make_cuts`: before, only the estate's own pads were cut, and the lodge's ground storey was full of the uncut slope).
  What check_coplanar still finds over its baseline: the grange's and the shelter's doorway sills at y 0 (1.6 and 1.4 m2) and
  0.03 m2 of glass on paint in the loft. The meadow sward grew inside the estate's buildings (waist-high in the lodge): the
  mount now registers the estate's, the villages' and the grange's lots and ways with the sampler (`paving_sets`), as
  Theodiga's mount does. `xa_viridian_estate_test`'s walkers now meet hollow buildings at their back walls (eight buildings
  in range; the open pieces left out) and start 1.5 m outside the lot.
Still solid inside: the scrap kit's bath, arcade, silo court and tower in Theodiga's market (21 lots; `kit_rooms` finds their
rooms in a solid mass in the lake scrap pack, as it does the court, serai, shacks, hull and tank house): a fix in the scrap
kit's hollow pass and a re-export of the 464 MB lake scrap pack, left for its own session.

**Fields (2026-12-16).** The farming villages had no farmland: core/hamlet laid their farmhouses in the village and nothing
drew a field (nor the town's 13: nothing in the Godot Xanadu drew one). Now:
- `village_kit.js` `layFarmland` lays a farming village's farmland on core/hamlet's `KHAMLET.farmland` after the roads: the land
  its people need in crop (`farmNeed`, permanent fields in rotation as the town's: grain, pulse, root, each named from
  kits/crops' Xanadu vale), 40 m parcels out from its fields' centre (its resource point) over dry ground clear of the lakes and
  their brim, the rivers, the trails, every building, lane, road and other village's field; the village holds its farmhouses
  out (`worksOut`), and they stand on their holdings, squared to the parcel grid (a yard over a drop moves to the nearest level
  parcel: the falls village's stood on 23 m of relief). The valley
  village's floor grows rice in paddy (the lake zone's rice) wherever it is at most 10% steep. Theodiga's bench, falls and Dhom
  villages: 500 parcels, 35 farmhouses; Misṭ-Gārḍan's valley and tea-road villages: 320 parcels (84 paddies), 23 farmhouses.
  Each village's need is met but for its yards (about 31.5 of 33.7 ha for 449 people).
- **The farm tracks** (the owner: "here the road runs thru an orchard and over a stream with no bridge", "here the road gets
  covered by a field"): core/hamlet joins each farmhouse with a straight line, which crossed fields, ran through the farmhouse it
  left from and over the streams. `routeTracks` lays them on the parcel grid's lines, between the fields: the cheapest way from
  the network so far to the middle of the yard's front edge (slope at most 0.35, never within 2.5 m of a building or on a
  lake's water, a stream crossed only where no detour of 300 m is), then a leg to the door; a field beside a track stands back
  2.1 m from its line. No field lies under any way's tread and no track crosses a building.
- **Bridges** (`village_kit.js` `bridges`, `godot/xanadu/xa_bridges.gd`): every way that crosses a stream (lanes, roads, farm
  tracks) gets a timber bridge where it crosses, its span the stream and 5 m of bank each side: plank deck on two log
  stringers, a trestle every 4 m down past the bed, rails, a deck collider; the way's strip stops at the decks' ends.
  Theodiga's villages 9, Misṭ-Gārḍan's 2.
  The crossings are found on the streams as the open world draws them (each bake's `rivers`: region_streams joined and
  meandered, the line `carve_rivers` cuts its bed on), not the index's lines (`idx_rivers`), which run up to 20 m off them:
  the first bridges stood on dry ground beside the stream, and a falls farm's field lay over it (the owner, 2026-12-16). The
  villages' keep-out takes both lines. The road router never opens a building's own footprint round a road's end, checks the
  cells a diagonal step crosses, and its thinning keeps a corner a straightened line would cut through a footprint (the falls
  village's road had run through its granary).
  A deck reaches at least 11.5 m from its stream's line (`BRIDGE.keep`): the open world keeps its own carved bank within 10 m
  (`RIV_BED_KEEP`), and a strip (on the bake) that started inside it was stepped by the bank (the owner: "weird kinks in the road
  by the bridge"). The mounts hold the open world's ground to the bake under every village way too, not only the fields
  (`XaFields.cut_records(..., ways)`: 4 m weight cells, held to the tread and 2 m past, eased out by 12 m from the way's middle,
  in 512 m tiles; the cut never fills a stream's bed). The lane by the falls bridges had been cut off by bare ground.
  Within 20 m of a stream the region keeps its own carved bed and bank, past any cut, and its bank's shoulder stood up to
  0.5 m over the bake 12-16 m out. There, off the decks, the mounts sample the open world's own height on the main thread
  before the drawer's worker (`XaBridges.bank_heights`, 1 m nodes), and the strips take the higher of the two (the owner,
  "you missed the green gap": the falls lane and its farm track were eaten at their junction, 8 m from the stream). Decks
  walked along a way until it cleared the bank were tried and dropped: the falls lane's ran 56 m, over two junctions.
- **The dam's breach and cascade widened** (the owner, 2026-12-16: "ok to widen breach and cascade"; the fall was narrower
  than the stream at its foot): `kits/ancients/targets/theodiga/77-dam.js` `notchW` from `14+46*t` to `18+42*t` (+-6 noise),
  the top edge unchanged; the cascade's lip (`77c`, `2*wN`) 26.9 to 34.9 page units (19 to 24 m at DAM_S 0.7), the river
  at its foot 30 to 40. Rebuilt `theodiga-today` only (the HTML twins are retired) and re-exported `godot/data/theodiga/dam`.
- `godot/xanadu/xa_fields.gd` draws them in the town drawer (`build_fields`, the town's fields too): a field laid over the ground
  in the library's tilled soil, tinted toward its crop so it reads past the plants' range, with its crop's card in rows (grain
  head, bean, yam, greens; MultiMeshes in 120 m cells, to 260 m, alpha-hashed so a far row keeps its cover); a paddy cut into
  plots, halved along its steeper fall until each drops at most 0.5 m, each plot a floor of wet paddy mud under core/water's still
  surface ringed by a grassed bund run down to the ground, its rice the rice card (a plot still steeper at 5 m is a soil bank,
  under 5% of them). No collider (a paddy's water is wading depth). Both mounts keep the sward and the wild plants off the fields,
  and hold the open world's ground under them to the bake they are laid on (`XaFields.cut_records`: a cut a village, its mask
  the fields and 24 m round; the open world draws 4 m levels and gullies the 8 m bake has not, which buried the first fields).
- Tests: `xa_theodiga_villages_test.gd` (fields drawn, none on a building or under the lake, each its farmhouse's; every stream
  crossing bridged, no strip under a deck, no field under a way, no track through a building; negatives),
  `xa_viridian_villages_test.gd` (paddies drawn, every plot level over its ground and none deeper than a step, the same ways'
  checks; negatives).

Not yet: the terraces are not shaped in Godot, so the tea stands on the slope; the tea is a box per hedge with `card.crop.tea`
(albedo only), not the clipped-bush set (`foliage.tea.clipped` is owed); the green-spoke dress (`sp`) has no pack form.

**P4 and P5, part 1 (2026-12-15): the dock village and the bench village.** `settlements/theodiga/world/lay_villages.js` lays
both on core/hamlet (`KHAMLET.village`, the Xanadu row with its houses at the owner's 70/20/10: scrap modular, Qiblai modular,
Atitlan stone) on the town's ground, clear of the town's lots, ways and fields, and writes `godot/data/theodiga/villages-laid.json`
in the town's lot format:
- the dock village (120 people, fishing): its quay hall, shrine, shops, teahouse, granary, boatsheds and fish racks on the quay
  bench (+193), its landing out over Lake Theodiga at the water's level (`fixed_y`), slid along the shore to the wall's foot; the
  bench holds no houses, so they stand up the wall on contour lanes (every 12 m of height; only the lanes that take houses are
  kept, a stair down the fall line from the highest), each house in the deepest of its kit's slope forms its drop takes (a
  lighter copy of `hill_town.js`'s placer: that one is bound to the town's programme and terraces). The wall is near 1:1, so
  all 13 take the first lane above the bench, a terrace row in two-tall undercrofts over the quay. At 140 two fish racks found
  no ground, so the village is 120, the plan's low end;
- the bench village (240 people, farming) on the high bench upstream of the town (toward the lake, about +650), its fields' farmhouses the scrap farm;
- Godot: the mount builds the villages with the town (`xa_theodiga_mount.gd`: a second `xa_theodiga_town.gd` on the villages'
  records, its plants kept off them); `godot/tests/xa_theodiga_villages_test.gd` 14/14, `test-th-villages.js` 18/18.

**P5, part 2 (2026-12-15): B1, B2, C, D, and the roads.** The province's ground is baked at 8 m past the town's (x -3000..3000,
z -5000..1000: `godot/tools/theodiga_town_ground.gd --out res://data/theodiga/province-ground --features`), with its lakes (a grid of
lake ids and levels), rivers and the drawn world's trails (Erehwon to Theodiga, Theodiga to Qiblai: the province's roads, which
meet at the bench, (921, -313)). `lay_villages.js` reads the town's bake inside it and the province's outside, and lays:
- **B1, the Notch hamlet** (100, quarry: the quarry yard and smithy) on the west plateau (+725, about (-1150, 150));
- **B2, the reed hamlet** (100, fishing with the shallows' mat shed) on the north-west shore at Lake Theodiga's head, west of the
  Alph's fall (about (-680, -2440)), its landing out over the lake;
- **D, the falls village** (449, farming with watermills for the windmill) on the head's basin floor where the Alph falls in
  (about (150, -2620)), on the Erehwon road;
- **C, the Dhom village** (449, farming) on the Dhom Drai's valley floor (about (1050, -3080)), upstream of D.
Every lane now runs on to its village's green, so the lanes meet in a crossroads (the owner: "bench village is missing its
crossroads"). **The roads** (the owner: "the streets in the hamlets are disconnected and need to be hooked up to each other and the
provincial road network"): each village joined from its nearest lane end to the nearest dry point of a trail, to a neighbour, to
the town or to the Monks' gate, as the least-cost path on the 8 m grid (slope at most 0.45, a stepped path to 0.8 where nothing
gentler goes; never through water, its 0.8 m brim or a building; a river forded): the dock to trail.1 (52 m), the bench village
to the trail (182 m) and the town (113 m), the Notch down to the Monks' gate on the west rim (1,781 m), the reed hamlet across
the Alph to D (402 m), D to the Erehwon road (16 m), C to the trail (575 m) and to D (625 m). Six villages, 1,458 people; the
houses 137 scrap, 33 Qiblai, 18 Atitlan (73/18/10). The village drawer reads the province's ground past the town's bake
(`TownGround.outer`).

Not yet: the wall lanes are not benched (the town's terrace streets are); the roads are drawn as strips on the ground (each ford now
bridged: "Fields" above); the classic Xanadu pack adds some 30 s to the worker's build.

## 9a. The owner's rulings (2026-12-14)
- **No Dalab mission niche.** The Hall of the Eight Spokes is the eight orders only.
- **Theodiga's architecture is about 70% Scrap Xanadu, 20% Qiblai and 10% classic Xanadu.** The lot picker draws the three
  kits in that mix, by lot count, within each quarter's wealth. Classic Xanadu means the `xanadu` kit's own houses and modular
  records (XMOD `xa_mod_*`), beside XSMOD's scrap and the Qiblai `qb_*` defs. The town's `kit_order` takes the `xanadu` pack too.
- **Villages: B1 and B2 both, plus two large villages:**
  - **B1:** the Notch quarry and salvage hamlet on the west plateau;
  - **B2:** the reed and fishing hamlet on Lake Theodiga's north-west shore;
  - **C:** a large village along the Ḍhom Ḍrāi, on its valley floor between the 4th lake and Lake Theodiga, sited by a
    slope and water study. "Large" is `core/hamlet`'s top size, about 400-500 people;
  - **D:** a large village where the Ālph meets the lake. I read this as where the Ālph falls the 10 m from Erehwon's arm
    into Lake Theodiga's head: mills on the fall, fishing and fields on the basin's floor.

  With the dock village and the bench village, the province has six villages.
- **Misṭ-Gārḍan is built where it is** (px 962,1562), as its own mount, **upscaled to about 1,200 people in all**, the estate
  and its environs. The plan has 440 on the estate. The rest go to:
  - the valley village (V7), grown to a large `core/hamlet`;
  - the dry-garden grange;
  - the lay lines;
  - a second village on the tea road.

  The estate's records (V4) and the tune (V2) are re-scaled to match.
- **The bench village is agreed.**
- **The ground (question 1): approved as proposed**, relayed by the coordinator. But section 2a's slope figures misread the
  ground: the hill behind the shelf stands at +500 to +640, not +300 to +420, so laying it back to 0.45 would cut about 77 Mm³,
  up to 240 m deep. On the corrected figures the owner chose **"cap at 0.8"** (about 39°): only the bands steeper than 0.8
  (1.0-1.5 between x 560 and 800) are laid back, cut only, about 8.5 Mm³ and 106 m at the deepest; the houses take the rest of
  the drop in Atitlan-style undercrofts. The shelf is about 0.24 km² (x 292-552, its west edge on the canyon's rim), not 0.45.
  The records are `settlements/theodiga/world/landforms.json` (edit 5.1e54, `tools/scale-model/edit_554_theodiga_shelf.py`
  for the queue), stamped in Godot by `xa_region_ground.gd` in place of the old `TH_TERRACE_*` box (xs01's choice (a)).
- **The ground, measured again (2026-12-14).** The 8.5 Mm³ above was measured on the town-ground bake, which held the old
  crest terrace's cut. On the drawn ground with no records the hillside rises from the canyon's rim at about 0.75 (+45 m over
  the crest at x 320, +200 m by x 500), so a level 0.24 km² at the crest's level dug into it: about 61 Mm³ in all and 291 m at
  the deepest, and the dam test's walls check failed where it filled the rim's dip. Asked through the coordinator, **the owner
  chose (b): "shrink the shelf"**: the rim strip, the quay kept, the town terraced up the natural slope in Atitlan-style
  undercrofts with the 0.8 cap as a backstop.
- **The shelf as built (option b).** Measured on the bare drawn ground, the rim's flat is a strip 26-30 m over the crest, about
  40-60 m wide, running from x 265-300 at w 40 (just downstream of the dam's east end) to x 355-410 at w 480. The shelf is that
  strip, set at **+28 over the crest** (the flat's own level, so it costs a few metres of cut and fill, not a bench dug down to
  the crest: that would cut 28 m across all of it), rising 1.5% away from the gorge. The terraces' layback covers the slope east
  of it (x 265-700, w 20-560), floored at the shelf's level: it cuts about 2.6 Mm³, 31 m at the deepest, mostly the toe of the
  hillside where it meets the flat at about 1.15. The town climbs that slope; P3 moves it from the old bench onto the strip and
  the terraces above. The quay is unchanged. The dam test (53 checks) and the shelf test (10) pass on these records.

## 9. Questions for the owner (answered: 9a)
1. **The ground:** widen the shelf to about 0.45 km² and lay the slope above back to about 0.45 for the terrace rows, as one
   records-only model edit. Yes, or a different extent?
2. **Shrine:** eight chapels, one to each order. Add a guest niche for Dalab's mission, or not?
3. **Village B:** B1, the Notch quarry and salvage hamlet (recommended), or B2, the reed and fishing hamlet?
4. **Misṭ-Gārḍan:** (a) at its surveyed site 84 km away (recommended), (b) moved into the province, or (c) (a) plus a
   small grange here?
5. **The bench:** the old town site becomes the farming village and the town's fields. Agreed?

## 10. Constraints and risks
- **The machine (2026-12-14 night).** C: had 4.1 GB free, and 0.6 GB at worst while this branch was being checked out.
  Memory was 591 MB available. No Godot job starts until 2 GB of memory is free and at most one other Godot job runs; GPU
  shots run one at a time.
  - This worktree is skip-smudged. It pulls only the LFS sets each step needs (the flora cards for P0, the kit packs by
    hard link).
- **Other sessions' files.** Section 7 lists the shared flora files. `xa_region_ground.gd` and `xa_dam.gd` are xs01's:
  the landform hook is asked of xs01. `xs_lake_plinths.gd` is xs02's: it is reused, not changed. Changes to core/modhouse
  and the catalog are rebuilt where they reach.
- **The town sim** is on another branch (section 2e).

## 11. Checks so the road and layout faults do not come back (proposed 2026-12-16, for the next province)

The faults the owner found on site this round, and the check that would have caught each one before a shot:

| fault seen | cause | proposed check |
|---|---|---|
| a field over a stream; bridges on dry ground | the layout kept off the index's stream lines (`idx_rivers`), up to 20 m from the drawn ones | **C1, one stream line.** Every lay script takes its streams from the bake's `rivers` (the line `carve_rivers` cuts). A shared `VK.audit(out, rivers)` in `village_kit.js` that every province's node test calls: fields 6 m and lots 5 m clear of a drawn stream, every way crossing a stream bridged. Negative: the same audit on the index's lines fails |
| a road through a granary | the router opened cells inside footprints round a road's end, and its thinning cut corners | **C2, ways against footprints, checked on the laid points and between them** (every 0.5 m along a segment, not only at its knots), for every way class, with a negative |
| a road under a field; a track through an orchard | the tracks were straight lines from the hamlet core | **C3, fields against ways** (in place: `xa_*_villages_test`). Keep it, and add farm tracks to the footprint check (C2) |
| a lane cut off by bare ground; kinks at a bridge's ends | the strips follow the 8 m bake, and the open world's 4 m ground stands through them | **C4, drawn strip against drawn ground (the open world).** After the mount, sample every way strip every 2 m (centre and both edges) against `region.height_at`: ground over the strip by more than 5 cm (buried) or more than 0.4 m under it (floating) fails. The same goes for fields and footings. Negative: the mount without the ways' cut. This is the check that ties a drawer's data to the world it is drawn in |
| (the same) | a way's strip and its bridge's deck drawn apart | **C5, continuity.** Each way's strip pieces and decks form one chain: a strip's end within 0.3 m of its deck's end, and heights within 0.15 m |
| the cascade narrower than the river at its foot | two layers sized apart | **C6, water continuity.** A fall's lip width is at least the width of the river it feeds, at the pool (dam export: `lipW` against the river's first width) |

**C7, one shot list for each province** (each bridge, each village crossroads, a farm track, each fall): taken and read after every layout change, the shots named after the place, not the run.

**C8, as-built for the Godot interiors.** `godot/tests/xa_asbuilt_probe.gd` reads the drawn packs against `xanadu-rooms.json`
and the furnisher, with tools/asbuilt's codes (H, D, R, U, P, F); the first run is `asbuilt/godot/REVIEW.md`. A province's new interiors run it before they are called done,
with their counts in a budgets file (a count may only fall), as `ASBUILT_NIGHTLY` does for the HTML pages.
