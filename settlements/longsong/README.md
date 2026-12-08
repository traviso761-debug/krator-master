# Longsong

The History Monks' monastery in the Oidong Valley (LORE.md 6.15): the Order of Historians' training, research,
archival and containment house, built **in situ** on the scale model's land, on its own rock over the Longsong stream.
`BLUEPRINT.md` is the programme (the owner's brief of 2026-10-15, the Potala study, the floors); `ROOMS.md` the plan of
every room and outbuilding before the interiors, and the exterior's revision toward the chapterhouses; `PLAN.md` is how the
build reads it (the site, the decisions of 2026-10-19, the order of work); `KNOWN_ISSUES.md` is what is open.

Published as its own artifact (2026-10-20), linked from every part of the Krator Worlds gallery:
https://claude.ai/artifact/H8dwc8PQetUMZBHo5NkJUY (`gallery/README.md`, "Longsong: its own artifact", says how to update it).

```
python3 build.py                                   # dist/longsong.html (+ its three texture sidecars: the library pack splits at its size cap)
python3 verify.py dist/longsong.html --assert [--views "Longsong from across the stream (north),The Procrastinator"] [--out shots]
python3 ../../tools/harness.py lock --lane arc -- python3 ../../tools/asbuilt/asbuilt.py dist/longsong.html --adapter longsong --out asbuilt   # the as-built sheets (KRATOR_GL=gpu)
```

Query switches: `?noflora=1` (no Oidong kit: a quick look at the architecture, ~50 s headless), `?q=0.5` (the kit at
half quality), `?mat=proc` (the procedural maps instead of the library's), `?hour=6` (another hour: the people, the sun on its arc, and by night the stars, the generator's bulbs and the butter
lamps in the windows; `89x`).

## What the page is

- **The site is the scale model's** (5.1). `region/` holds the cut round it (a 120 km square at 500 m cells, from
  `tools/cut_region.py`, which runs `tools/scale-model/extract_region.py` on the model's data round the model's pin),
  decoded at build time by Pinnacle Rock's `tools/world_data.py` (read in place, with this page's kit line). The kit grows
  on the model's 'Oidong Valley' overlay. The page's origin is the foot of the rock, at px 1228.88,1621.23 (`LS.SITE`), on
  the south bank of the Bīruk al-Ghaym (the model's r105, ~550 m³/s; the owner moved the pin onto it on 2026-11-11, model
  edit 5.1e7), its frame turned 28.6 degrees so the river runs along its x axis (PLAN.md, section 1). Before, on map 4.21,
  the page stood at 954,1296 by a ~40 m³/s stream, where the owner had moved the model's Longsong
  marker (2026-10-19; it had stood 7 km east-north-east, at 957,1294 on the medial swell; PLAN.md, section 1).
  The floor IS the model's land (WORLD.H), with what the plan shapes finer than its 500 m cells: the rock, the ward's
  terraces, the building pads, the lotus pond. The far terrain draws the cut to 60 km.
- **The plan is data** (`src/40-ls-plan.js`, `[G data]`): the rock (`LS.ROCK`, `rockY`), the grounds and the ward,
  the Great Stair, the 30 buildings as records (kind, footprint, base, storeys, core/tags types, the blueprint's
  sheet), the chortens, the prayer-wheel rows, the flags, the lamps, the gardens the kit may plant, the Vault's ten
  rooms, the Procrastinator and the eight sealed things (the register: designation, class, what it is, the procedure),
  the relics, the people (faction, sub-faction, job, a 24-hour schedule by role) and the places their activities go to;
  `LS.whereAt`, `LS.zoneAt`, `LS.plantable`. Nothing in the drawing fragments decides where a thing goes.
- **The architecture** (`62-ls-arch.js`, `64-ls-monastery.js`): Tibetan massing in the chapterhouses' vocabulary,
  **stone and lime only** (the owner, 2026-10-19: no Sahelian mud or rammed earth). Battered whitewashed walls on a
  granite plinth, black trapezoid windows under corbelled lintels, the maroon twig band with gold roundels, flat roofs;
  the Red Palace over the White; the gilded hip roofs; and the Order's own forms: the parabolic Great Gate between
  banded pylons, the Lower Gate between paired drums, the Great Assembly Hall a drum under a blue tile cone and lantern,
  the Hall of Hours (its dial facing the valley) and the Observatory on the roof, the Debate Court's arcaded galleries
  curving round its corners, round relief-ringed windows on the archive's storeys, the blue-and-white string course,
  the Eastern Watch a granite spire with the Order's bell, electric lamps along the avenue. One merged mesh per
  material on the library's maps (`materials.json`, `tex/`).
- **The containment's dress** (`63-ls-signs.js`): the Order as Buddhist keepers of an SCP-like register. The Order's
  sigil (a wheel of eight spokes round an hourglass), register plaques in the Order's book hand (designation, class in
  the keepers' words: STILL, SLOWED, HELD, UNWRITTEN; the procedure), seal strips on every sealed door, the Closed Ward's
  "one door, one warden", the great thangka of the register hung on the White Palace's face, the Lower Gate's and the
  Warden's gate's boards.
- **The forbidden depths** (`66-ls-vault.js`): under the rock, by one stair from the Red Palace: the Warden's gate
  and its register, the open vault's shelves, the closed vault's eight lead doors, the three quiet cells, the
  Unmaking Room, the Oath Room, the Sealed Library; and down the Long Stair, **the Procrastinator**: a prayer wheel the
  size of a tower (7.2 m across, 19 m tall) turning once in three minutes in a drum-shaped hall 62 m under the ward,
  its glyph bands burning and pulsing, three keepers walking it round; in the eight seals round the hall the sealed
  things stand in a field where time runs at a ten-thousandth of ours (the Hungry Hour, the Bell That Rings Backward,
  the Unfinished Fire, the Moth of Many Eyes, the Falling Drop, the Second Sun, the Smiling Door, and an eighth seal
  left blank and open). The depths are lit only by their own lamps (a shader that ignores the sun); the layer
  'the ground (see the Vault)' hides the ground to see them in place.
- **The Order's own buildings** (ROOMS.md section 1, revised 2026-10-19): the chapterhouses' neo-African forms, not
  Yuni's Sahelian earth. The drum halls (the Assembly, the Hall of Hours, the Observatory, the Lower Gate's pair) are red
  fired brick under terracotta cones, with round relief-ringed windows, the mosaic course and a row of carved glyph panels
  under the eaves, the Assembly's eight-post lantern lit; the Debate Court's galleries are brick arcades with
  pointed-parabolic heads; the Great Gate's pylons are carved glyph panels banded in mosaic; the Printing House is a small
  Archive (brick fins, dark glazing, a wavy pale roof on timber slats, a second raised one); the Eastern Watch is the
  Archive's louvre tower (a brick drum, eight wavy rings, the bell in the top ring); the Hall of Forms is the School
  (undulating brick on a white dado, parabolic windows, a warped conoid roof). Inside the gate, the Chapterhouse Court:
  the curved glyph-panel wall, two mosaic-lined reflecting pools, the tea rotunda and the stele of the vow. Outside: the
  mani wall along the road (prayers and the containment's glyphs), the chorten garden by the east postern. Behind the
  masters' cells, the Garden of Held Water (a fountain whose drops hang where they were; the held cherry, its petals
  stopped as they fall). The Red Palace is the red-ochre limewash; the cones are terracotta (no blue tile).
- **The farms and gardens** (`40b-ls-farms.js`, `[G data]`; `85-ls-farms.js`; ROOMS.md section 5): every crop a Crops kit
  id the Oidong Valley allows (`kits/crops`, read in place; checked). The east and west fields in strips (frost oat, emmer,
  helix bean, frostroot, flax, fallow in rotation) inside dry-stone walls, their threshing floors and field shrines; the
  south terraces behind the rock (with a saffron terrace) and the tea garden above; the rice pools, the willow beds, the
  bamboo grove and the chalice-grass beds for the paper; the leat to the tsampa mill and the paper mill's wheel; the yak
  pastures with the herders' black tents and pens (placeholder yaks). Inside the wall: the orchard and the bee wall, the
  kitchen gardens, the dye garden (saffron, woad for the Order's blue, broom) and its dye house, the physic terraces, the
  upper orchards. `LS.FARMS.provision()`: the house's own fields grow about a quarter of its grain; the valley's tithe
  the rest. The herds are the Fauna kit's yak and highland cow (`kits/fauna`, its farm group bundled; each kind baked in
  its pose, and at six phases of its walk for a walker's legs, and drawn instanced). **The year** (`LS.FARMS.YEAR`: 84
  days, three weeks a season; `F.stage`): each annual crop is ploughed, sown, grows, ripens, is cut and lies in stubble
  over the winter, a few days from the next crop; `85` draws the day's stage (the cards' height and straw, the earth
  showing), and the clock panel's season button jumps to the next quarter.
- **The people** (`68-ls-life.js`): 1,344 records (the owner, 2026-10-19: a house of a thousand of the Order: 600
  monks, 160 novices, 40 elders, 80 operatives from Keepwell, 8 masters of arms, 12 keepers, 100 wardens; its town in
  the ward: 120 lay servants, 50 lay scholars, 80 artisans, 20 market keepers; a caravan of 24 from Xanadu; 50
  pilgrims; and 150 of the valley's folk, who come only on the festival day) on their schedules (the monks on three
  variants, so the courts are not all asked for at once); at noon the operatives drill at lightning speed in the ward
  (every strike leaves three afterimages), the master of arms stands in the drill ground's middle and every few seconds
  is simply somewhere else, and the petals falling round him stop in the air within his reach; monks debate in the
  court, pilgrims walk the kora clockwise, the keepers walk the wheel. They live on `core/simulation` (`40d-ls-sim.js`:
  the walk graph, the ward's cells round the buildings, the Great Stair's flights, the Debate Court's floor and the
  rooms: every room of the palaces and the ward a node, joined by the doors `40c` records, its stair rooms stacked; the
  places from `LS.PLACES`, the indoor ones rooms with spots on their floors; a role per `LS.ROLES`): SIM steps a world
  minute at a time as the clock runs, each person walks between places on the graph (through the rooms and up their
  stairs, seen where the rooms' floor is drawn: the cutaway's, the eye's), and the hour slider jumps them
  (`SIM.jump`). `node tests/test-sim.js` runs a whole day headless (every route found, the stair climbed, no one stood
  in a wall, every room reached from the gate and the rooms and their stairs walked; a cut stair, a graph without its
  rooms must fail). The nearest 24 to the eye are drawn dressed (`69-ls-figures.js`; `?dressed=N`):
  `core/charactermodels` figures (KCharFigure, read in place) in their own records (`40e-ls-kchar.js`: KCHAR.stranger
  on each one's seed, so each has a face, a build and an ancestry of its own; the Order in its standing's set, the town
  in Xanadu's dress, a fifth of the visitors wealthy and turbaned), playing the clip their activity wants; the rest are
  placeholder figures. The pieces are sidecars beside the page (`dist/kchar/`, 52 scripts, about 48 MB, in LFS), each
  loaded the first time a figure needs it; `build.py` remakes them from `core/charactermodels/dist/pieces/` when that is
  built. `people-kchar.json` (`tools/kchar_people.js`) is every record, for Godot.
- **Every core module that fits the build** (2026-10-20, the owner: "make sure all core modules are present and
  integrated"): core/walk (the stair walked), core/atmos's weather (auto: the dawn fog and the evening shower; the
  selector beside the clock), hearth smoke, fireflies and culling (`89z`), core/biome's walker (the herds walk their
  pastures, `85`) and its stage (KSTAGE: the export's light and sky), core/lod (the finished scene chunked and banded: `l` toggles it), core/sched (the
  Procrastinator's burn as a timeline, `66`), core/hazard (2026-10-26, the Procrastinator's time fields, `66`: each
  closed seal's niche a `time` field at `P.slow` (1e-4), and the hall's slowing at each seal's bars (a quarter of our
  time, ours again 8 m out; the keepers at the wheel are clear of it). The sealed figures and the dust run at
  `KHAZ.timeScale` where they stand; LS-008's open seal is at our time. The `hazards` layer shows the fields, and the
  inspector says how fast time runs at the point, `99`), core/sockets (the culture marks, `63s` and `65`: the Order's saffron
  banners and scroll-and-wheel emblems on the Great Gate, the Lower Gate and the Order's works; Xanadu's rose and lotus
  on the valley's lay buildings, their awnings and trade signs), core/hamlet (the valley's three lay villages outside
  the wall: Shar and Nub by the east and west fields, Dzo-ling at the head of the yak pastures, `40h` and `85h`, on
  core/hamlet's `xanadu` row: the Xanadu building kit's houses, temple, guild hall, bazaar row, teahouse, granaries,
  farmsteads, windmills, pens, corrals and dairies, sealed as XAK by `settlements/xanadu/kit_bundle.py` with the 20
  library sets they draw, each village merged by material; the windmills' rotors drawn turning, `XAK.rotors`, and a lamp
  at each house's door after dusk), and
  core/export (`94`: the buildings, the depths and the villages as buckets; 'export site' writes the biome export over
  the monastery's ground, sampled, with its stage). Checked in Godot 4.7.2 (2026-10-20: a 240 x 260 m box over the
  palaces, the stair and the ward through `tools/harness.py export` and `krator/world_import.gd`): every record, uid
  and bucket resolves, 174,764 triangles on both sides, every named map drawn with its image, the ground through every
  sample. core/sockets are read in place but wrapped in a closure with the
  host they expect (`sockets/head.js`, `tail.js`: the page's own `P`, `box` and `W` are other things). Not taken, and
  why: core/mask (placement here reads no canvas), core/ports, core/furnish and core/materials (other building
  lineages: Longsong furnishes on kits/interiors), core/terrain's field (KFIELD: the platforms, the terrace walls
  and the Rock's cliffs are vertical steps a bilinear field cannot carry; at 3 m it missed the page's ground by up to
  12.7 m, so the export samples terrainH as Iziz's does), core/terrain's carve, stacks and cavern (no overhangs; the
  depths export as closed rooms), core/city (the ward: exempt while the export carries it, the owner), the host's polytool
  (the marks tool, which supersedes it, is in), core/atmos's street, dress, sewer and cloud deck, core/biome's variants
  and traps, core/simulation's debug fragment.
- **The interiors, a second pass** (2026-10-20, the owner: "work on interiors"): every storey the shells draw has its
  rooms (`40c`: 653 records, from 320): the White Palace's fourth storey in every range (the Correspondence Office, the
  copyists' hall, the operatives' record room, the Secretary; the senior monks' cells; the Restorers' drawing office,
  the library's closed stacks, the guest scholars) and the inner ranges' fifth (the masters' cells), the service stairs
  up the back range; the Red Palace's second storey round the Founders' hall (the upper kora, the Treasury of offerings,
  the seal makers), its fourth and fifth (the Archive's reading hall, stacks III and IV, the illuminators, the repair
  bindery, the cold store); the wings on every storey, each with its stair. The ward's buildings have interiors too
  (ROOMS.md 2.2: the printing house's press hall, composing room, woodblock store, bindery and drying loft; the paper
  mill's vat room, press and loft; the forge, the founders' pit, the lens grinders and the glass furnace round the
  smithy's court; the barracks, the caravanserai and the Geomancers' lodge round theirs; the hostel, the infirmary, the
  granaries, the market, the servants' houses, the carpenters, the dye house, the dairy), each a unit of the cutaway; the
  Hall of Forms has its drill hall, the masters' room and **the Room of Slow Water** (a basin, and its falling water held
  in the air, `87`). A room behind a facade has its **windows** (`87`: every window ARCH draws, `LS_WINS`, cut through
  its inner wall, the reveal to the face, a lattice, and the hour's sky in the pane; `89x`: by day the light comes in at
  the nearest windows, and indoors the walls shut out the sun and most of the sky). The depths: **the Cistern of the
  rock** (its basin cut in the floor, the steps down, the seams' gutter), and the depths' pieces are the placer's
  (`57a`: the `lv-` room kinds, the catalog's vault, quiet-cell and unmaking pieces, round what `66` builds into the
  rooms, handed over as fixtures). `bake_interiors.py`: 642 furnished rooms, 8,599 pieces, every required piece placed, and each room's walks on the
  placer's free cells (a hub, a path from each door round the furniture, standing spots: the walk graph's, `40d`). The
  ward's courts have a gallery round each upper storey and a stair down to the yard (`40c` records them, `64` draws them),
  and a stair room's flight (`r.flight`) is the one its walkers climb.
  **Order of a rebuild** (2026-12-07): `bake_interiors.py` (about 7 minutes under the rtx lock) before the build, or verify
  fails "the interiors from the bake: none" (0 of 696 rooms); then `export-godot-sim.js`, whose walk graph is the bake's free
  cells (`B.w`); then the Godot tests, or they test the old walks.
- **The crowd** (2026-10-20, the owner: "the crowd detail issues"): past the 24 nearest people (figures), everyone out to
  170 m is drawn in one of the 16 commonest outfits, a figure baked still standing, at four frames of the walk and sitting
  (`69`, on core/charactermodels' new `KCharCrowd`) and drawn instanced, one draw a look and pose; people are kept
  apart where they are drawn (`68`: a shoulder's width, on core/space's grid); each activity plays the library's nearest
  clip (prayer, study and the camp cross-legged, tea sitting, the wardens with their arms folded, the keepers with a
  lantern, work at a bench, trade talking).
- **The Great Stair, walked** (2026-10-20, the owner's notes): each flight is solid masonry from its front edge back
  into the base's battered face (the slots behind them are gone), its parapet one sloped wall standing on its edge, the
  landings' parapets on the landings; the base's windows are not cut where a ramp covers them. ARCH's wedge and slab wind
  every face outward (the wedge's sides had been wound inward: a ramp's front was culled and its inner back face showed
  through). Walking (F) takes the flights, the landings and the base's top as core/walk floors and their masonry as blocks
  (`64`, `KWALK`, handed to the camera by `99`): F walks up the stair from the forecourt to the Lower Gate. Elsewhere the
  walker keeps to the ground (the buildings are not blocks yet). The Red Palace's roof walk ends at its **stair house**
  (`64`: the stair's head out of the top storey, its curtained door on the walk).
- **The festival of the register** (`89y-ls-festival.js`; `?festival=1` opens on it, and the **next festival** button after the hour slider jumps to it: 99): every seventh day (core/simulation's
  week is the festival's four-week cycle: each role carries its day's schedule and each week's festival programme,
  `LS.FEST_SCHEDULES` turned by `LS.festVariant`: the cham, the procession first, the great debate, the valley's day;
  the valley comes in by each one's turnout and the camp is pitched to match, `LS.CAMP.pitched`). At dawn the great thangka (the
  wheel and its eight seals) is unrolled on the White Palace's base, on the blind wall under its windows, and the house
  gathers on the forecourt to see it; the elders hold the great debate, the procession walks the kora, the thangka is
  rolled up at dusk. The valley comes in at five (from the Great Gate) and the pilgrims' camp is pitched in the ward
  between the Geomancers' lodge and the infirmary: up to twenty white tents with blue knots, their cook fires, the
  trough. The cham's dancers wear the dance's three masks (the black hat, the deer, the skull) and the butter lamps that
  night burn in brass bowls.
- **The plants**: the Oidong kit (`biomes/oidong`, read in place) on the model's land, its fields bound here
  (`45-host-stage.js`: wet from the rain and the water, flow on the stream's banks, upland and cold over the floor,
  rock on the steeps and Longsong's rock, three raked gravel fans the stream left, a little mist over the stream);
  inside the wall only in the gardens, on the rock's faces and, thinly, on its top away from the buildings.
- **The water** (`89w-ls-water.js`, on core/water and core/atmos; no water shader of the page's own): the Longsong
  stream a flow down the model's river line on a level that only falls downstream, its bed cut under it (`45`:
  `STREAM`, `streamCut`); the canal (the leat from the stream to the tsampa mill and the paper mill, the tail race to the
  Mirror) a flow on levels falling all the way, cut into the land or carried in a raised stone race, an undershot wheel
  standing in it at each mill; the Mirror, the rice pools (level basins cut into the slope, bunded), the court's
  reflecting pools, the reservoir and the held fountain still water (one record each, one mesh). The page checks that
  the water only falls, that each wheel stands in it and that the banks hold it.
- **The depths' doors**: the Vault's rooms join by doorways cut in their shared walls (`LS.VAULT_DOORS`) and two passages
  (to the Unmaking Room; from the Long Stair's foot into the Procrastinator's hall); the eye walks through them. Its lamps
  are a float texture the shader loops over (no silent ceiling).
- **The interiors** (PLAN.md P4, 2026-10-19; ROOMS.md sections 3-4): **the rooms are data** (`40c-ls-rooms.js`, `[G data]`):
  320 records (`LS.ROOMS`), every room ROOMS.md names fitted inside the shell the page draws (the base's two storeys under
  the rock top, the Lower Gate, the White Palace's ranges storey by storey, the Assembly drum, the Red Palace and its wings,
  the roof's drums; the depths are the Vault's rooms by reference), each with its doors on the walls it shares, its tier,
  its kind and, where the Order arranges a room itself, its layout. **Their pieces are data too** (`57a-ls-interiors.js`):
  kits/interiors furnishes each room (`ROOM()`, `furnishRoom`, the catalog's runtime adapter) from the catalog's Xanadu
  sets, the Order's own set (Yuni's, harvested into the catalog) and the generic goods, under Longsong's programmes; the
  layouts come first (the Assembly's ring of twelve skylight columns and its cushion rows for 300 facing the throne, the
  founders' nine chortens and the altar, the archive's ranks of scroll racks, the catalogue's card cabinets, the pupils'
  desks before the board, the council's round table with its empty place, the Chronicle on its stand before 108 desks,
  the clocks, the armillary, the Watch's three instruments; 2026-10-20: the bath house's sunken pool, wall fountain and
  basins, the laundry's and its drying room's racks of robes, the bindery's woodblock presses, its paper store's vats and
  racks of sheets). The NEW pieces FURNITURE.md listed are in the catalog (`kits/catalog/krator-master-furniture-xanadu.js`,
  2026-10-19 and 2026-10-20); the depths' (the closed vault's sealed crates, the quiet cells' lead cases, the unmaking
  furnace) stand in `66` on the depths' shader, and the wells (`LS.WELLS`) in the courts that draw water and at the camp. The records are baked headless (`bake_interiors.py` ->
  `interiors-bake.json`, inlined by build.py with the kit hash and each room's fingerprint; README "Furniture that is not
  always drawn is data first"). **The drawing** (`87-ls-interiors.js`) is a floor of one building at a time: the cutaway
  (X; ] [ a storey up, down: core/host's, over the White Palace, the Red Palace and the Eastern Watch) or the eye in a
  room shows that floor's rooms (their walls' inner faces with framed doorways, floors, ceilings, the Hall of Pillars'
  forty columns, the stairs' flights) and its pieces in one catalog batch. The library's pictures are on them (2026-10-20):
  the columns painted from `column-paint` (the shaft and the wheel bracket each from its part of the picture), the
  Cataclysm's chronology (`mural-cataclysm`) along its lecture hall's wall, and two kinds of piece drawn by `87` itself from
  their records rather than the batch: the rugs and carpets (`rug`, the whole rug to its edge) and the bookcases (their
  carcass and the `book-spines` picture laid to their shelves, in place of the catalog's hundreds of little books). Views: 'Inside the Great Assembly Hall', 'The
  Hall of the Founders', 'Archive Stacks I', 'The Chronicle Hall' and the rest. The rooms corrected the shells they sit in: the
  White Palace's back range is two wings either side of the Assembly drum (one block had filled the drum's hall), the
  Red Palace's wings two blocks outside its walls (one block ran its face through the palace's rooms), the Assembly drum
  2 m north (it ran into the Red Palace's front), the Hall of Hours and the Observatory on the wings' roofs (their drums
  stood in the palace's walls).
- **The sky**: the Oidong kit's, drawn from Longsong's place (`LS.SKY`, from the model: the Throne at 334 degrees, the valley's
  head at 118 with the cascade the owner places at the valley's end (2026-10-19: below the horizon from the rock, 190 km
  off), the pass down-valley at 280).
- **The host**: core/host's whole interface (camera, inspector, marks and the polygon tool, minimap, editor), with
  this page's camera clamp (the eye may go under the ground only inside a room of the Vault).

## Checks (`verify.py --assert`)

The shared invariants (registered volumes, NaN, budgets, the export profile) and the page's own (`99-host-take.js`,
`monasteryChecks` in 64, `vaultChecks` in 66): the land is the model's away from the grounds; the stream crosses in
front of the gate and none lies inside the walls; the rock is 40 m with a steep north face; every building is a
core/tags record of the Order; stone and lime only (no earth in the plan or the materials); the monastery faces north,
to the sun; the climb is the rank (gate, ward, stair's foot, Lower Gate, White Palace, Red Palace, each higher); the
Vault is under the rock with the Procrastinator deepest; the Procrastinator turns and its seals are slowed; one stair
down; the farms sow only the Oidong Valley's crops, lie dry, outside the wall and off the track, and grow a share of the
house's grain with the rest's source named. Each has a negative control (a 25 m rock, an unrecorded building, a
rammed-earth granary, a Red Palace of one storey, a vault room above ground, a wheel that does not slow its seals, a
second way down, a field of cotton, a field across the stream, a house that grows all its grain, the model's own stream levels (which
rise downstream), a wheel set off the canal). The water: the stream only falls, the canal falls from the stream to the
Mirror, each mill's wheel stands in the canal's water, the stream's banks hold it. The rooms (`LS.ROOMS.check`, pure): every room ROOMS.md
names is a record; every room inside its range's walls at its storey; no two rooms of a floor overlap; each door between
rooms on both rooms' walls; every room reached through doors from a stair, a court or a landing. The interiors: every
room's required pieces placed; the rooms that must hold what ROOMS.md lists hold it (the columns and cushions, the
chortens, the name walls, the card cabinets, the map table, the council's table, the clocks ...); every piece inside its
room; the interiors come from the bake. Negatives: a room ROOMS.md names that is not recorded, a room through the Red
Palace's wall, two rooms on one floor, a door on one room's wall only, a room with no way in, a room lacking what it
must hold, a piece outside its room.


## As built (`tools/asbuilt`)

`asbuilt/` is the page read back into plans (`tools/asbuilt/README.md`): a sheet per storey of every unit the cutaway
knows (SVG and PNG, the rooms from `LS.ROOMS` coloured by use over a top-down picture of the drawn storey, the cut walls,
the doors), sheets for heights no storey is recorded at where the drawing encloses space, and `FINDINGS.md`: enclosed
space no room claims, rooms whose drawn floor or ceiling is off their record, doors into walls or onto no room, pieces
over voids, overlaps, unfurnished rooms. `asbuilt/REVIEW.md` is the first run's findings read by hand (2026-12-07, the
drum branch's page): which are faults and which the tool's reading. Rerun it after a change to the ranges, the rooms or
the interiors; it only reads the page.
