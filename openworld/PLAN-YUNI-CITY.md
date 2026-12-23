# Rebuilding Yuni on the open world: custom assets (scope, 2026-12-23)

Travis asked (2026-12-23): "scope out some custom assets for the planned re-building of Yuni city on the open world", with
eight groups (the Vault, the Aggonmekki Campus, the Rangers' compound, industry, street dressing with electric streetlights, a
vehicle yard, a dozen captured Stalkers, and Archie's tavern), then: "make the city Erewhon sized and plan to build it using a
combo of the modular and original yuni set; and give it some more colorful and flamboyant gaudi-inspired modular components to
throw in the mix".

This is a scope: nothing is built. Godot is the only target (CLAUDE.md, 2026-12-15), so every piece below is either a `[G data]`
record Godot draws natively (core/modhouse, core/city, core/tags) or a Godot-native generator under `godot/yuni/`. Nothing new needs
an HTML twin. The existing `settlements/yuni` page and `kits/yuni` stay as the source to port from and bake out of.

Rules every piece keeps: no black void doors or windows (every opening a door, shutter or pane); glass is common in the city
(`kits/yuni/PLAN-MODULAR-HOUSES.md` question 4); Gaudi is the newer fashion of the Order and the rich, Sahel the old and poor way
(same plan, question 2); placement on `core/rand`, `core/space`, `core/tags` before drawing; goods in drawn containers
(`godot/krator/CARGO.md`); every ruin watched by `core/ruins`; every Godot run in a lane.

## 0. Summary

| # | Group | New pieces (about) | Interiors | Reuses |
|---|---|---|---|---|
| 1 | **The Vault** under the butte, its sealed lowest door, the tunnels to the Starfish | 34 | all (it is an interior) | the Vault facade (`settlements/yuni/src/52-vault.js`), the antechamber (`54-under.js`), `kits/ancient-transit` |
| 2 | **The Aggonmekki Campus** (inner city): quads, elite residences, the Geomancers' compound on the Engineering quad, the Emmo's government, the Great Library | 46 | the public rooms of each | the Cloisters quad (`61b`), the library (`kits/yuni/src/59b`), Ancient kit buildings, `core/hall` |
| 3 | **The Rangers' compound** and recruiting hall, caravan staging | 14 | 6 buildings | Ranger HQ site blocks (`kits/yuni/extra/59s`-`59v`), `kits/tents` Ranger tent |
| 4 | **Industry**: petrol, rare earths, metals, energy cells | 28 | works floors | `kits/locus` (stills, tanks, pumpjacks), `godot/data/locus` rigs |
| 5 | **Street dressing**, electric streetlights | 40 | none | `godot/krator/lamp_pool.gd`, the Lamplighter mech (`an_lamplighter`) |
| 6 | **Vehicle yard**: refurbished Ancient vehicles, cruder new-built ones | 10 vehicles + 12 yard pieces | the shed | `kits/motor-vehicles` `anc_*`, `geo_*`; `godot/krator/vehicles_loader.gd` |
| 7 | **Twelve captured Stalkers** (guards of the Vault, patrols of the inner city) | 2 retrofits x 3 states, 4 posts | none | `kits/mechs` `st_blade`, `st_harpooner`; `godot/data/mechs/stalker_rigs.glb` |
| 8 | **Archie's**, the hero tavern, with memorabilia and an interactive pool table | 1 building, ~30 props, 1 game | the whole building | `godot/krator/interact/`, catalog tavern pieces |
| 9 | **The Flamboyant set**: colourful, extravagant Gaudi-style modular parts for YMOD | ~36 parts, 2 frames | per house, as YMOD | `kits/yuni` YMOD (`59m`-`59o`), `godot/krator/modhouse/kmod_draw.gd` |

About **260 new pieces** in all, plus the city layout (section 1). Section 11 gives a build order and section 12 the open
questions, each with the default I'd take.

## 1. The city: Erewhon-sized, on the modular and the original sets

### 1a. Size

Erewhon's grand-capital plan (`openworld/xanadu-sphere/ref/erehwon-grand-capital-plan.md`, the owner, 2026-12-03) sets the bar:
**35,000 people in the city, about 1,800 to 2,000 buildings, 12 to 15 a hectare in the town tiers**. Yuni today is 10,000 people in
LORE 6.11 and 1,479 district buildings on the HTML page. Taking Erewhon's numbers:

| Measure | Yuni now (HTML page) | Target |
|---|---|---|
| People | 10,000 (LORE 6.11) | **35,000** inside the walls (LORE 6.11 and `PLAN-YUNI-SITES.md` row 1 to be updated) |
| Buildings | 1,479 district + the superblocks | **about 1,900**: about 1,500 houses, 250 shops, works and civic, 150 campus and landmark pieces |
| Area | radial town round the butte's north foot | about 160 ha inside the wall: campus 35 ha, town tiers 105 ha, industry and yards 20 ha outside the River and Potters' gates |
| Relief | the valley floor, the butte 400 m | the town climbs about 60 m from the river to the butte's foot; the campus on the top bench; the Starfish on the summit |

**Wealth climbs with height** (LORE section 2): the river, industry and the Thatch low; the middle town on the mid benches; the
oligarchs' tower-houses and the campus on the top bench against the butte, the Vault's throat behind them.

### 1b. Districts (the radial grid kept round the Ancient superblocks)

The page's clock layout is kept (the butte at 6 o'clock, due south; `settlements/yuni/src/30-layout.js`), scaled up:

| District | Where | Fabric |
|---|---|---|
| **Aggonmekki Campus** (inner city) | the top bench, 4 to 8 o'clock, under the butte and round the Vault's throat | the Ancient campus (section 3), rebuilt and added to; elite residences |
| **The Towers** | a ring outside the campus wall | fixed rich tower-houses (`58-rich`), Flamboyant and Gaudi YMOD rich houses |
| **Emmo's Way** | the boulevard from the North Gate to the campus gate | Flamboyant set's shopfronts, arcades, streetlights at their densest |
| **Middle town** | 9 to 3 o'clock, mid benches | YMOD middle (mixed and Gaudi), fixed `56-mid` houses, guild halls, the market |
| **Caravanserai and Caravan Gate** | 2 o'clock | fixed serai and market (`56`), the Rangers' compound (section 4) beside it |
| **River quarter** | 11 to 1 o'clock, by the river | YMOD poor and middle (Sahel), mills, the vehicle yard (section 7) |
| **The Thatch** | 6 to 9 o'clock against the talus | fixed `57-poor` mud, Musgum and Mandara pieces, YMOD poor compounds |
| **The Works** | outside the River and Potters' gates | industry (section 5), worker housing on YMOD poor |
| **Summit** | the butte top | the Starfish ruin (`ancient_starport_ruin`), the tunnel heads |

### 1c. The mix of modular and original pieces

| Use | Original set (fixed `kits/yuni` ASSETs) | Modular (YMOD) |
|---|---|---|
| Landmarks, civic, the campus | all | none |
| Rich tower-houses (the families' height race) | about 60, the tallest | about 90 rich YMOD, of which the Flamboyant set dresses about half |
| Middle houses | about 200 (`56-mid`, the Djenne and blue-wash houses) | about 500 |
| Poor houses | about 250 (`57-poor`: mud, Musgum, thatch cones) | about 400 YMOD poor compounds and row houses |
| Shops and trades | the serai, market hall, smithy, tavern | YMOD shop-houses (about 250) |

So about **35% original and 65% modular** by count, with the original pieces carrying the skyline and the identity and the
modular ones the street. The Flamboyant set (section 10) goes on about **12% of houses**, gathered on Emmo's Way, round the
campus wall and in the Towers, thinning out into the middle town; never in the Thatch or the Works.

### 1d. How it is built

- **Layout**: a Godot-side layer as Erewhon's is (`tools/lay_erewhon.js` writes `godot/data/erewhon/erewhon-laid.json` for
  `godot/erewhon.gd`): a new `tools/lay_yuni.js` writes `godot/data/yuni/yuni-laid.json` (lots keyed by stable ids, each lot a fixed
  key or a YMOD record) for `godot/yuni.gd` and `godot/yuni/yu_*.gd`. The radial streets come from the page's `30-layout.js` scaled
  to the new area; lots and infill on `core/space`.
- **Fixed pieces**: the Yuni lineage through `tools/kit_pack.py` (`_seal_yuni_family`), packed to `godot/data/yuni/kits/`.
- **Modular houses**: YMOD records drawn natively by `KModDraw` from `godot/data/modhouse/yuni.json` (it exists today); the
  Flamboyant parts are added to YMOD and the pack recaptured (`tools/modhouse/kit_capture.js`).
- **New one-off pieces** (Vault, campus additions, works, Archie's): Godot-native GDScript generators in `godot/yuni/`, using
  Godot-only methods where they help (CSG for the Vault's cut rooms, shaders for trencadis and glow).
- **Host**: Yuni's pin (`ss0il0ejb7`, px 1263,1089, 636 m) sits in the Yuni Valley, inside the East Abyss cut
  (`openworld/east-abyss`), which lists 16 sites but not Yuni. The city goes in as a station on that region's ground, with the
  butte sculpted into the bake as Erewhon's cones are.
- **Sim**: the town key stays `ss0il0ejb7`; the city is brought to Skywatch's rules (`.claude/skills/sim-integration`) after the
  buildings stand, as its own later step.

## 2. The Vault (group 1)

**What canon says.** The Grand Vault is one of the only working Ancient power plants, geothermal; its output is faltering, and
some fear it was built "to keep something else *in*" (LORE, section 4 list). Its antechamber has six sealed doors, "the first room
of a whole complex" (LORE 6.11). Only the Order's monks and the Geomancers may enter (LORE 6.15). The page already draws the facade
(the squircle throat and the Brasilia crown, `52-vault.js`) and the round antechamber with its six doors (`54-under.js`).

**The plan: four levels down and one shaft up.**

| Level | Depth under the throat | Rooms |
|---|---|---|
| **V0 Throat and gatehouse** | 0 | the existing facade; inside the 16 m door a guard hall (gate guns, two Stalker cradles, a Geomancer checkpoint, the Order's register desk) |
| **V1 Antechamber** | -20 m | the existing round room and its six doors. Two are opened and kept: the **plant door** (to V2) and the **lift door** (to the Starfish shaft). Four stay sealed (no one knows what is behind them) |
| **V2 The Plant** | -60 to -90 m | the working geothermal plant: a turbine hall (three Ancient turbines, one stopped and half torn down for parts), a control gallery the Geomancers run with bolted-on brass gauges beside dead Ancient screens, a heat-exchanger hall, a cable gallery carrying the city's power up to the surface |
| **V3 The Deep Works** | -150 m | the bore heads: the well casings and their manifolds, steam everywhere, pumps the Order has kept going for a thousand years; the Order's archive of the Vault (logs, a wall of tally marks of the output) |
| **V4 The Sealed Floor** | -220 m | one long descending hall to **the Lowest Door**: a single great sealed door, far older-looking and heavier than the six above, never opened. The hall shows signs of what the scholars fear: the heat is wrong, the frost on one side, hairline cracks in the floor's glaze that radiate from the door, a line of monks' wards and Geomancer strain gauges bolted round the frame, a brazier never let go out |

**The tunnels to the Starfish** (the summit is 400 m above the plain; `BUTTE.H` 400):

- **The lift shaft**: from V1's lift door, a 420 m vertical shaft with a dead Ancient lift car parked at the bottom and a
  Yuni counterweight cage hung in the second bore beside it (the working way up, slow and loud), stair landings every 30 m.
- **The ramp gallery**: a spiral service ramp cut round the shaft for when the cage fails, wide enough for a hand cart, lit by
  every third Ancient fitting still working, with a Ranger supply cache halfway.
- **The summit head**: the shaft breaks out under the Starfish's apron in a domed head house; one blast door rusted half open
  onto the ruined port.
- **The cable tunnel**: a second, lower tunnel from V2 towards the campus, carrying the power mains to the Engineering quad; walkable,
  with Geomancer junction rooms.

**Pieces** (about 34): guard hall, Stalker cradle (shared with group 7), Geomancer checkpoint, two opened antechamber doors and
four sealed ones (one style), the plant door, turbine (whole, stopped, stripped), turbine hall shell, control gallery and its desk
run, Yuni gauge board, Ancient dead-screen bank, heat exchanger, cable gallery segment (straight, bend, junction), bore-head
manifold, steam vent, the Order's archive room, tally wall, the Sealed Floor hall, **the Lowest Door** (hero piece: a 24 m round
door in a stepped frame, glyphs no one reads), ward strings, strain gauges, the brazier, lift shaft segment, dead lift car, Yuni
counterweight cage and winding house, stair landing, ramp segment, supply cache, summit head house, blast door.

**Godot**: one scene per level, streamed as the player descends; CSG for the cut rock, a heat-haze and steam shader on V2 and V3, a
frost decal and cold light on one side of V4. The facade is baked from `52-vault.js` once (or rebuilt natively: question 3).

## 3. The Aggonmekki Campus (group 2)

**What it is.** The Ancients' agricultural and mechanical college (*Aggonmekki*, "Ag and Mech", the town's name *UNIV.* off the
gate: LORE 6.11), the inner city of Yuni. A thousand years of occupancy: Ancient buildings kept, others gutted and rebuilt in
Yuni mud and Gaudi stone, gaps filled with new halls. The old departments became the families and the guilds. It holds:

| Precinct | Contents | Pieces |
|---|---|---|
| **The Engineering quad** (the Geomancers' compound and HQ) | the Ancient engineering quad (the Cloisters, `61b`), the Geomancers' Chapterhouse (rock relief-map table, drill cores, brass gnomon: LORE 6.9), drawing office, assay and test lab, a heavy workshop in the old machine hall with a gantry crane, a motor bay, a store of drill strings, the Geomancers' barracks for their lizard-rider sixes, a stable for their great lizards | 12 |
| **The Emmo's government** (*the Admo*) | the Emmo's chancery in the old administration block (a rebuilt Ancient office tower), a council hall where the families choose the Emmo (a ring of tiered benches, each family's banner), the treasury vault, the records office, the guard house, a reception court | 9 |
| **The Great Library** (*the Libbo*) | the Ancient library (`buildLibrary` in `61b`) kept as its core, wrapped in new Gaudi reading halls: a domed main reading room, stack towers, a scriptorium where the Order copies the Ancients' books, a map room, a restricted cage of Ancient media no one can read, a reading garden | 8 |
| **The old departments' houses** (the elite) | the families' residences in former department buildings: the Agronomy house (glasshouses turned into a family's winter garden), the Veterinary house, the Chemistry house (a guild of dyers and apothecaries), the Mechanics house; each an Ancient block with Yuni floors and courts inserted | 8 (4 houses x 2 states of rebuilding) |
| **The quads and grounds** | the great lawn (the old quad, now a formal garden with a canal), the clock tower, the campus gate (the Ancient gate with *UNIV.* in stencil capitals), the campus wall (Yuni, newer), a bell court, an amphitheatre, Ancient statues re-carved as Yuni worthies | 9 |

**Rebuilt in portions over a thousand years**: each Ancient building takes a **rebuild state**: *kept* (Ancient skin, Yuni
furniture), *patched* (Ancient frame, Yuni mud infill where the glass went, timber floors), *wrapped* (a Gaudi or Sahel shell built
round a gutted Ancient core), *replaced* (only the Ancient footing; a Yuni building on it). That gives the patchwork look with few
pieces: one Ancient shell plus a state. The states are a record field, so a later pass can change them by id.

**Godot**: the Ancient shells from the HTML page's Ancients kit (`61a*`, `61b`) baked once through `kit_pack.py`, or rebuilt
natively from `core/shell`'s baked heightfields (question 3); the Yuni wraps and the new halls as GDScript generators; interiors for
the Chapterhouse, the council hall, the library's reading room and stacks, the chancery, and one residence per house (the rest
lit but closed). Guild and office rooms through `core/hall`'s programmes (`KHALL`, the Order's chapter and the guild halls).

## 4. The Rangers' compound (group 3)

The Rangers keep their HQ on Lake Vapora (`openworld/PLAN-YUNI-SITES.md` row 8, built on PR 57) and a compound in the city to
recruit and to stage their supply caravans to it.

**Where**: by the Caravan Gate, so caravans form up outside the wall.

**Pieces** (about 14): the gatehouse with the Ranger standard; a recruiting hall (a long room with a counter, enlistment
ledger, a board of Stalker bounties and their prices, salvaged Stalker blades and a harpoon gun on the wall: LORE 6.11, the
bounty), a drill yard with targets, a barracks block for recruits, an armoury, a quartermaster's store laid with real containers
(sacks, crates, water casks, oil drums: CARGO rules), a wagon shed, a stable and a raptor or lizard pen for the caravan beasts, a
farrier and wainwright's shop, a muster ground outside the gate with a loading ramp, the caravan master's office, and a small
memorial wall of the Rangers lost on the Stalker Gate road.

**Reuse**: the Ranger HQ site blocks (`kits/yuni/extra/59s` to `59v`, cell blocks drawn hollow and furnished by `66`), the Ranger
ochre-oilskin tent (`tn-dress-yuni`) for the muster ground, KCAMP's caravan records for the caravan that forms up there.

## 5. Industry (group 4)

Outside the River and Potters' gates, downwind. Four works, each with its flows drawn as real containers and carriers:

| Works | What it does | Pieces |
|---|---|---|
| **The Still-house** (petrol) | crude comes up from Locus and Bissa by tank wagon; distilled into lamp oil, petrol and tar | tank-wagon siding, receiving tanks, a fractional column (the Locus retort rig, `godot/data/locus/locus_fractional_cracking_retort_rig.glb`), a boiler house, a drum-filling shed, a drum yard, a tar pit, a flare stack (7) |
| **The Rare-earth works** | ore from the Ancients' tailings and the rift carbonatites crushed, leached and settled | an ore bin and crusher, leach vats under a shed, settling ponds in stepped lime, a roasting kiln, a drying floor, an assay hut (6) |
| **The Foundry** (metals) | salvage and ore melted and cast | a cupola furnace and charging ramp, a casting floor, a rolling shed, a scrap yard of sorted Ancient salvage, a pattern shop (5) |
| **The Cell works** (energy cells) | the Geomancers build new cells and recharge Ancient ones from the Vault's power | a clean hall (a rebuilt Ancient building, the only one with whole glass), winding benches for coils, a cell-filling line, a charging hall with racks of cells on Vault power (cables from the cable tunnel), a test bay with arc gaps, a guarded store (they are worth more than gold), a reject pile (10) |

The cell works lean on the Vault: when the Vault's output falters, the charging hall goes dark first (a hook for the sim and
for quests). Worker housing round the works on YMOD poor (Sahel), with a works canteen.

## 6. Street dressing and electric streetlights (group 5)

Yuni is the one lit city (the Vault's electric light, `52-vault.js`). The streetlights show it: **electric where the Vault's
cables reach** (the campus, Emmo's Way, the Towers, the market), **oil lamps** on the middle streets, **none** in the Thatch.

**Streetlights** (8): an Ancient lamp standard salvaged and rewired (tall, slender, white metal); a Yuni cast-iron
Gaudi standard (a twisted stem, a cluster of three bulbs in glass, a hyperboloid finial, the Yuni sign); a wall bracket lamp;
a hanging catenary lamp strung across a narrow street; an oil lantern post; a lamp on a bollard; a junction box with its cables;
a lamplighter's ladder cart. Each light is a `lamp_pool.gd` light at night; electric ones flicker together when the Vault falters.
The Ancient **Lamplighter** mech (`an_lamplighter`) can walk the electric line at dusk (one or two, tame, as part of group 7's
patrol paths).

**Dressing** (about 32): power poles and overhead cables (straight, corner, house drop), a substation kiosk, stencil street
name plates (Latin stencil capitals, the ampersand), guild signs, water fountains (one Gaudi), benches (a serpentine trencadis bench
for the campus, plank benches elsewhere), planters and street trees in pits, bollards, a tram-stop shelter on the old guideway
(dead), market stalls and awnings, carts, a public clock, notice boards, gutters and drain grates, stepping stones on the river
quarter's lanes, refuse middens in the Thatch, laundry lines, flags and banners of the families, gate-gun mounts (shared with
group 7).

## 7. The vehicle yard (group 6)

Where the Geomancers and the wealthy keep and mend motor vehicles. By the River Gate beside the Works.

**Refurbished Ancient vehicles** (from `kits/motor-vehicles` `anc_*`, each given a Yuni refit: mud-guard patches, a roof rack, a
wood-gas or petrol conversion box, the yellow hyperboloid on the door): `anc_utility` (the six-wheeler, the commonest), `anc_hauler`
(flatbed), `anc_van`, `anc_saloon` (an oligarch's car), `anc_police` (the Emmo's guard). Five, each in two states: running and
stripped for parts.

**New-built crude ones** (five new defs, culture `yuni`): a tractor on a salvaged axle with iron wheels, a steam lorry, a
three-wheeled delivery trike, a tank wagon (towed, for the Still-house), and a petrol buggy the Geomancers build from their own dune
buggy (`geo_dune_buggy`) pattern.

**Yard pieces** (about 12): a vehicle shed with roll doors, an inspection pit, a chain hoist gantry, an engine bench, a tyre and
wheel rack, a fuel pump on a drum, a body-panel heap, a parts store, a paint shed, a wash slab, the yard's gate and fence, a
foreman's hut.

**Godot**: the vehicles through `godot/krator/vehicles_loader.gd` and `tools/vehicles_pack.py`; the refits as a dress applied by
the loader (a part list on each def), not new meshes per car.

## 8. The captured Stalkers (group 7)

**Twelve** captured and reprogrammed Stalkers. Yuni's methods are crude: they are slower, stiffer and dimmer than the wild
ones, and it shows.

**The retrofit** (one dress, applied to both of the kit's Stalkers, `st_blade` and `st_harpooner`): a riveted control box bolted
to the back with its cable harness spliced into the hull, a cage over the sensor head with one lens taped or painted over, Yuni
yellow paint on the hull with a stencilled number (*01* to *12*), a chain tag, a welded handler's grab bar. Three states: on patrol,
standing down in a cradle, and **out of service** (opened up on a bench in the Geomancers' workshop).

**Behaviour** (the lobotomy): a patrol walk on fixed paths at about 60% of a wild Stalker's pace, a stiff turn on the spot at
each waypoint, a twitch idle, no stalking, no burying in sand, no pairs or triads hunting: they keep station. The harpoon guns are
a gate gun's job now, so the tame harpooners carry theirs **disarmed** (the tubes plugged) except the two at the Vault (question 6).

**Where**: four at the Vault (two in the gatehouse cradles, two at the Sealed Floor), six on patrol in the inner city in
pairs with a Geomancer handler, two in the workshop. Pieces: the cradle (a charging stand on Vault power), a patrol waypoint
post (a painted bollard with a contact plate), a handler's control wand (hand prop), a workshop bench rig.

**Godot**: from `godot/data/mechs/stalker_rigs.glb`; the retrofit as attached nodes on the rig, the behaviour as a small state
machine on the existing walk clip with its speed scaled.

## 9. Archie's (group 8)

**The hero tavern**, run by Archie, a retired Geomancer. In the middle town on a corner near the campus gate, where Geomancers,
Rangers and students drink.

**The building**: a two-storey Flamboyant corner house (section 10), the ground floor one long bar room with a back room, a
snug, a kitchen and a yard; Archie's rooms above. A hanging sign: a pick crossed with a dowsing rod.

**Memorabilia of his travels** (about 20 wall pieces, each with an `interact` read): a mounted Stalker blade (the bounty paid for
it), a drill core from Locus framed in a case, a Xanadu prayer flag, an Izani legionary's helmet, a Lizardman feathered shield,
a Kautoan rover's carved paddle, a jar of Siphon machine-wax, a map of the crater with his routes pinned in red thread, a faded
photograph-like Ancient print, a ship-in-a-bottle of a Ring Sea trader, Ifrilen red-frill lacquer, a Hall of Heroes ochre
handprint, a stuffed glyptodont head, a Ranger's oilskin with a harpoon hole, a brass gnomon he never returned to the
Chapterhouse, and an Izani Talent nailed to the bar (his first wage). Each prop says where it came from in one line (the lines from LORE's sections).

**The interactive pool table**: a full billiards game in Godot. Physics balls on a `RigidBody3D` table (or a small custom solver
for stable rolling), a cue the player aims and powers, pockets, a rack; NPC opponents (Archie, a Ranger, a Geomancer) with a
simple shot picker; a wager in KMoney. The table itself is a hero prop (Gaudi turned legs, green baize, brass pockets). Through
`godot/krator/interact/` (sit, play, leave).

**Other props**: a bar with a brass rail, a back bar of bottles and casks (CARGO rules), a dartboard, a piano or a Yuni string
band corner, tables and benches, an electric lamp over the pool table (the one bright light) and oil lamps elsewhere.

## 10. The Flamboyant set: colourful Gaudi-style modular parts (Travis's addition)

YMOD already has a `gaudi` form (round frame, parabolic openings, round windows, wavy parapet, trencadis on money, iron rails:
`kits/yuni/PLAN-MODULAR-HOUSES.md` section 3). The Flamboyant set goes further: **a fourth form, `flamboyant`**, loud, colourful and
playful, Barcelona modernisme rather than the restrained Gaudi of the Order. It is the newest fashion of the rich and the guilds
who want to be seen, and the tavern-keepers and showmen copying them.

**New frames** (2): `bone` (the facade stands on bone-like piers with the openings between them, as Casa Batllo's ground
storey), and `wave` (the whole front undulates in plan and in height, as La Pedrera).

**New parts** (about 36):

| Slot | Parts |
|---|---|
| roof | the **dragon-scale roof** (a humped ridge of glazed scale tiles in a run from green to blue to purple, a cross-topped turret at one end); a **trencadis dome** in polychrome broken tile; a **gingerbread roof** (a steep, curved roof with a mushroom-cap finial, as Park Guell's lodges) |
| roofline | an **undulating cornice** in coloured tile; a **crown of finials** (fruit-basket pinnacles, as Sagrada Familia's: grapes, oranges, wheat in coloured glaze); a **serpent parapet** (a trencadis serpent running along the top) |
| roof top | **warrior chimneys** (helmet-shaped chimney clusters, as La Pedrera's roof) in two sets; a **mushroom chimney** with a spotted cap; a **hyperboloid ventilator** (the Yuni sign, in yellow tile) |
| bay | a **bone balcony** (a bony railing, mask-like, as Casa Batllo); a **wrought-iron seaweed balcony** (iron tangled like kelp); a **shell oriel** (a scalloped bay in coloured glass) |
| window | a **stained-glass round window** in a colour set; a **teardrop window**; a **window with a ceramic eyebrow** (a hood of coloured tile) |
| door | a **dragon gate** (a wrought-iron gate with a coiled dragon, as Finca Guell's); a **parabolic door in a tile surround**; a **mosaic shopfront** with a glazed tile fascia and lettering |
| wall | **polychrome trencadis panels**, **ceramic disc dress** (coloured discs set in the render, as Casa Batllo's facade), **ribbon tile bands** (stripes of glazed tile), **sgraffito** panels |
| ground | **tree columns** (branching columns carrying a loggia, as Sagrada Familia's nave); a **hypostyle porch** of fat Doric columns with a tiled soffit (Park Guell); a **serpentine bench** along a front court |
| ornament | **a salamander fountain** (a trencadis riding lizard for a court, the Yuni answer to Park Guell's dragon); **coloured-glass lanterns**; **ceramic sun medallions** |

**Colour sets** (5), drawn as a style axis: *sea* (blues, greens, white), *fire* (orange, red, yellow, the Yuni sign), *orchard*
(greens, ochre, plum), *night* (deep blue, gold, purple), *sugar* (pinks, mint, cream). Each set fixes the tile colours, the
glass and the iron's paint, so a house is harmonious and a street varied.

**Rules** (plain functions on the record, beside YMOD's): flamboyant needs money (rich, or middle with `dress: tile` on Emmo's
Way and round the campus); at most two loud slots on a middle house (roof plus one); finials and warrior chimneys only on a used
roof with a reach; the dragon-scale roof only on the corner lot of a block; the colour set agrees across a house's tile, glass and
iron; two flamboyant houses side by side take different colour sets.

**Godot**: the parts go into `59n` (`YMOD_DRAW`) and the rules into `59m` (the record, `[G data]`); recapture
`godot/data/modhouse/yuni.json`; the trencadis and the scale tiles take a Godot shader (a broken-tile Voronoi in the set's colours)
rather than a texture per colour, which is the Godot-only method CLAUDE.md now prefers. Textures owed: section 13.

## 11. Build order

| Step | What | Why first |
|---|---|---|
| **Y0** | The host: the station on the East Abyss ground, the butte sculpted, `lay_yuni.js` with the districts and lots, fixed Yuni pack and YMOD pack loading in `godot/yuni.gd` | everything sits on it |
| **Y1** | The Flamboyant set (YMOD form, parts, rules, shader, recapture) | the street fabric; it lets Y0 fill in |
| **Y2** | Street dressing and streetlights | makes the city read at once, and the lights at night |
| **Y3** | The Aggonmekki Campus (shells with states, the Engineering quad, the Admo, the Library, the houses) | the biggest group, and the inner city |
| **Y4** | The Vault, V0 to V2, then the tunnels, then V3 and V4 | a dungeon; most of it unseen from the street |
| **Y5** | Industry | the outskirts |
| **Y6** | The Rangers' compound and the vehicle yard | small, reuse-heavy |
| **Y7** | The captured Stalkers (retrofit, cradles, patrols) | needs the Vault and the campus paths |
| **Y8** | Archie's and the pool table | a hero piece; needs Y1's corner house |
| **Y9** | Sim integration (Skywatch's rules), LORE 6.11 and `PLAN-YUNI-SITES.md` updated | after the buildings stand |

Each step ends with shots in a lane, the as-built read-back for any build with interiors (`tools/asbuilt`), and a Godot test.

## 12. Open questions (with the default I'd take)

1. **Population**: Erewhon's 35,000 in the walls (LORE 6.11 says 10,000, to be changed), or Erewhon's building count with a
   smaller crowd? *Default: 35,000, LORE updated.*
2. **The Lowest Door and the six doors**: LORE gives six sealed doors in the antechamber. I've kept them (two opened, four still
   sealed) and put the one great sealed door at the bottom. *Default: as above.*
3. **The Ancient shells**: bake the page's Ancients kit buildings into Godot once (`kit_pack.py`), or rebuild them as
   Godot-native generators? *Default: bake once, then improve only the ones the player enters (the library, the Engineering
   quad, the Admo).*
4. **The Great Library**: the Ancient library wrapped in new Gaudi halls, or a wholly new Yuni building beside the Ancient one?
   *Default: wrapped.*
5. **The Geomancers' HQ**: LORE puts them in the Cloisters; the ask puts them on the Engineering quad. *Default: the Cloisters is
   the Engineering quad (one place), and the page's Cloisters is its starting shape.*
6. **The tame Stalkers' guns**: disarmed except the two at the Vault? *Default: yes.*
7. **Archie**: a named NPC with a backstory written here (where he travelled is what the memorabilia says), or does Travis have
   one in mind? *Default: I write a short one from the props and keep it editable.*
8. **The Flamboyant set's reach**: Yuni only, or also offered to Locus, Verge and the valley towns (the YMOD mix answer was "Yuni
   and all its satellites")? *Default: Yuni only for now; the satellites can opt in.*
9. **The pool table**: full physics billiards (eight-ball rules) or a simpler bar game? *Default: eight-ball, with KMoney wagers.*

## 13. Textures owed (to add to `core/materials/PROMPTS-NEEDED.md` when built)

- glazed dragon-scale roof tile (a scale set, albedo neutral so the shader tints it);
- Ancient turbine housing, worn white enamel with stencilled warnings;
- Yuni cast iron (black, with gilding worn off the high points) for the streetlights and iron balconies;
- billiard baize, and the pool table's polished timber;
- the Vault's frosted glaze on the Sealed Floor.

The trencadis, ceramic discs and stained glass are shader-made (section 10) and need no images.

## 14. Rough size

About 260 new pieces, a new YMOD form, the city layout and one minigame. By step: Y0 and Y1 the biggest (the city at 1,900
buildings, the new form), Y3 next, Y4 a dungeon of four levels, the rest small and reuse-heavy.

## 15. Built (2026-12-23)

The assets of groups 1 to 8 and the Flamboyant set are built natively for Godot (the rule of 2026-12-15: no HTML twin).

| Group | What | Where | Test |
|---|---|---|---|
| 1 Vault | 16 pieces: gatehouse, antechamber (six doors, two opened), turbine, control, exchanger, cable galleries, bore hall, archive, the sealed floor and the Lowest Door, lift foot, shaft landing, ramps, the summit head; `vault_layout.json` stacks V0-V4 | `godot/tools/build_yuni_vault.py` -> `godot/data/buildings/yuni-vault.glb` | `native_buildings_test --pack=yuni-vault` 212/212 |
| 2 Campus | 25 pieces in four rebuild states (kept, patched, wrapped, replaced): the Engineering quad (Geomancers), the Admo, the Great Library, four department houses, the grounds (UNIV. gate, clock tower, bell court, amphitheatre, wall) | `build_yuni_campus.py` -> `yuni-campus.glb` | 341/341 |
| 3 Rangers | recruiting hall, bunkhouse, quartermaster, caravan shed and dock, stable, muster gate, infirmary | `build_yuni_rangers_works.py` -> `yuni-rangers.glb` | 106/106 |
| 4 Industry | petrol still-house and tank farm, rare-earth stamp mill and leach house, foundry, rolling shed, cell works, charging house, works office (each with an io record) | same -> `yuni-works.glb` | 135/135 |
| Flamboyant | 13 parts as functions on any shell, 11 houses and courts in the five colour sets; `godot/data/yuni/flamboyant_parts.json` is the slot/part/colour library | `build_yuni_flamboyant.py` -> `yuni-flamboyant.glb` | 156/156 |
| 8 Archie's | the tavern (bar, pool room, kitchen, Archie's rooms, two rooms to let, the memorabilia) and the beer yard; eight-ball as plain rules and physics (`krator/games/keightball.gd`) and the table node with [E] and KMoney wagers (`kpool_table.gd`) | `build_yuni_archies.py` -> `yuni-archies.glb` | 46/46; `eightball_test` 24/24 |
| 5, 6, 7 | street props (three electric streetlights), vehicle-yard gear and refit dress, five crude vehicles with turning wheels, the Stalkers' collar, cell pack, cradle, patrol post and wand; `krator/yuni/ystreetlights.gd` (hour and Vault load), `ytame_stalker.gd` + `godot/data/yuni/tame_stalkers.json` (twelve, the Vault pair armed) | `build_yuni_city_props.py` -> `godot/data/props/yuni/`, loader `krator/yuni/yuni_props.gd` | `yuni_city_props_test` 30/30 |

Still owed: the Flamboyant form as YMOD records (the parts exist as native functions), the city's layout (Y9) and so
the Stalkers' real routes (theirs are in campus-plan coordinates for now), the trencadis shader (a tinted library set
stands in), and GPU shots on the owner's RTX (these were taken on the container's software renderer).
